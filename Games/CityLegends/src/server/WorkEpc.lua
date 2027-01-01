--!strict
--[[
	WorkEpc (server, 1 Jan 2027): the man from the power company (numbers: shared/WorkData.epc). A call, a dark street: drive to its
	grey box, read the fuses, MAIN SWITCH OFF, change the dead fuse or join the wires by their colour, main switch on while the
	needle is in the green. Hands in the box with the switch on = a bang: three seconds gone and the clean bonus with them.
	One time in three a lamp post of that street stays dark: walk there and hit it. Which one his own game says (lamps exist
	only there); here it must lie round the box and he must stand at it.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.epc
local Rules = require(Shared:WaitForChild("WorkRules"))
local Calls = require(script.Parent:WaitForChild("WorkCalls"))

local Epc = {}

local function shuffled(e: any, n: number): { number }
	local list = {}
	for i = 1, n do
		list[i] = i
	end
	for i = n, 2, -1 do
		local k = e.roll(1, i)
		list[i], list[k] = list[k], list[i]
	end
	return list
end

function Epc.new(w: any, e: any)
	Calls.new(w, e, Data.Boxes, D.Near)
end

local function begin(w: any, e: any, c: any)
	local box = c.spot
	local kind = e.roll(1, 10)
	w.task = {
		phase = "drive", pos = box.pos, yaw = box.yaw, far = c.far, extra = c.extra, due = e.now + (c.secs or 0), main = true, bangs = 0, lock = 0,
		fuse = kind <= 7, wires = kind >= 5, -- (fuse 4 of 10, wires 3, both 3)
		dead = e.roll(1, D.Fuses), read = {}, left = shuffled(e, D.Wires), right = shuffled(e, D.Wires), joined = {}, joins = 0, volt = 226 + e.roll(0, 8),
	}
end

local function bang(t: any, e: any): any
	t.bangs += 1
	t.lock = e.now + D.BangWait
	return { ok = false, bang = true }
end

function Epc.act(w: any, e: any, what: any, arg: any): any
	local t = w.task
	if t.phase == "call" then
		local c = Calls.act(w, what, arg)
		if c then
			begin(w, e, c)
		end
		return { ok = c ~= nil }
	elseif t.phase == "kick" then
		-- arg = the foot of the lamp post; false: no lamp there in his game
		if arg == false or typeof(arg) ~= "Vector3" or arg ~= arg then
			w.task = { phase = "rest", untilAt = e.now + 0.5, pos = t.pos }
			return { ok = false }
		end
		local far = Rules.flat(arg, t.pos)
		if what ~= "kick" or not e.pos or far < D.Kick.lo or far > D.Kick.hi or Rules.flat(e.pos, arg) > D.Kick.reach then
			return { ok = false }
		end
		e.pay(D.Kick.pay, "work.epc.kicked")
		w.task = { phase = "rest", untilAt = e.now + D.Rest, pos = t.pos }
		return { ok = true }
	end
	if (t.phase ~= "fix" and t.phase ~= "on") or not e.pos or Rules.flat(e.pos, t.pos) > D.Reach + 3 or e.now < t.lock then
		return { ok = false }
	end
	if t.phase == "on" then
		local at = if what == "tap" then Rules.tap(arg, e.now, t.onAt, Data.Early, Data.Late) else nil
		if not at then
			return { ok = false }
		end
		if math.abs(Rules.swing(at - t.onAt, D.On.time) - t.mid) > D.On.half then
			t.lock = e.now + 0.5
			return { ok = false, wrong = true }
		end
		local P = D.Pay
		local sum = P.base + P.far * math.min(t.far, D.Near[2]) + (if t.fuse then P.fuse else 0) + (if t.wires then P.wires else 0)
		sum += (if t.bangs == 0 then P.clean else 0) + P.quick * Rules.quick(e.now - t.fixAt, D.Quick) + (t.bonus or 0)
		e.pay(sum, "work.epc.done")
		if e.roll(1, D.Kick.one) == 1 then
			w.task = { phase = "kick", pos = t.pos, untilAt = e.now + D.Kick.time }
		else
			w.task = { phase = "rest", untilAt = e.now + D.Rest, pos = t.pos }
		end
		return { ok = true, lit = true }
	end
	if what == "main" then
		if t.main then
			t.main = false
		elseif (not t.fuse or t.fused) and (not t.wires or t.joins == D.Wires) then
			t.phase, t.onAt, t.mid = "on", e.now + 0.3, 0.3 + e.roll(0, 50) / 100
		else
			t.main = true
		end
		return { ok = true }
	elseif what == "read" and type(arg) == "number" and arg % 1 == 0 and arg >= 1 and arg <= D.Fuses and t.fuse then
		if not t.main then
			return { ok = false, say = "work.epc.noPower" } -- (nothing to read with the switch off)
		end
		if t.read[arg] == 0 then
			return bang(t, e) -- (he pulls at the dead one with the switch on)
		end
		t.read[arg] = if arg == t.dead then 0 else t.volt - arg % 3
		return { ok = true }
	elseif what == "fuse" and t.fuse and not t.fused then
		if t.main then
			return bang(t, e)
		elseif arg ~= t.dead then
			t.lock = e.now + D.WrongWait
			return { ok = false, wrong = true }
		end
		t.fused = true
		return { ok = true }
	elseif what == "wire" and type(arg) == "table" and t.wires then
		if t.main then
			return bang(t, e)
		end
		local a, b = arg[1], arg[2]
		if t.left[a] == nil or t.left[a] ~= t.right[b] or t.joined[a] then
			t.lock = e.now + 0.7
			return { ok = false, wrong = true }
		end
		t.joined[a] = b
		t.joins += 1
		return { ok = true }
	end
	return { ok = false }
end

function Epc.step(w: any, e: any): boolean
	local t = w.task
	if t.phase == "call" then
		local c = Calls.step(w, e)
		if c then
			begin(w, e, c)
		end
		return c ~= nil
	elseif t.phase == "kick" and e.now > t.untilAt then
		w.task = { phase = "rest", untilAt = e.now, pos = t.pos }
		return true
	elseif t.phase == "drive" and e.pos and Rules.flat(e.pos, t.pos) < D.Reach then
		t.phase, t.fixAt, t.bonus = "fix", e.now, Calls.extra(t, e)
		return true
	end
	return false
end

function Epc.view(w: any): any
	local t = w.task
	if t.phase == "call" then
		return Calls.view(t)
	elseif not t.left then
		return { phase = t.phase, pos = t.pos }
	elseif t.phase == "drive" then
		return { phase = t.phase, pos = t.pos, yaw = t.yaw, due = t.extra and t.due }
	end
	local read, joined = {}, {} -- (as lists: a table with holes doesn't cross the network)
	for i = 1, D.Fuses do
		read[i] = t.read[i] or -1
	end
	for i = 1, D.Wires do
		joined[i] = t.joined[i] or 0
	end
	return {
		phase = t.phase, pos = t.pos, yaw = t.yaw, main = t.main, fuse = t.fuse, wires = t.wires, fused = t.fused == true, read = read, left = t.left, right = t.right, joined = joined,
		lock = t.lock, onAt = t.onAt, mid = t.mid,
	}
end

return Epc
