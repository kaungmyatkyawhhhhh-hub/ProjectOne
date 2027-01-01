--!strict
--[[
	WorkEpc (server, 1 Jan 2027): the man from the power company (numbers: shared/WorkData.epc). A street is dark: drive to its
	grey box, read the fuses, MAIN SWITCH OFF, change the dead fuse or join the wires by their colour, main switch on while the
	needle is in the green. Hands in the box with the switch on = a bang: three seconds gone and the clean bonus with them.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.epc
local Rules = require(Shared:WaitForChild("WorkRules"))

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
	local box = Rules.pick(Data.Boxes, e.pos or e.car or Data.Boxes[1].pos, D.Near[1], D.Near[2], w.lastBox, e.roll)
	w.lastBox = box
	local kind = e.roll(1, 10)
	w.task = {
		phase = "drive", pos = box.pos, far = Rules.flat(e.pos or e.car or box.pos, box.pos), main = true, bangs = 0, lock = 0,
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
		sum += (if t.bangs == 0 then P.clean else 0) + P.quick * Rules.quick(e.now - t.fixAt, D.Quick)
		e.pay(sum, "work.epc.done")
		w.task = { phase = "rest", untilAt = e.now + D.Rest, pos = t.pos }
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
	if t.phase == "drive" and e.pos and Rules.flat(e.pos, t.pos) < D.Reach then
		t.phase, t.fixAt = "fix", e.now
		return true
	end
	return false
end

function Epc.view(w: any): any
	local t = w.task
	if not t.left then
		return { phase = t.phase, pos = t.pos }
	elseif t.phase == "drive" then
		return { phase = t.phase, pos = t.pos }
	end
	local read, joined = {}, {} -- (as lists: a table with holes doesn't cross the network)
	for i = 1, D.Fuses do
		read[i] = t.read[i] or -1
	end
	for i = 1, D.Wires do
		joined[i] = t.joined[i] or 0
	end
	return {
		phase = t.phase, pos = t.pos, main = t.main, fuse = t.fuse, wires = t.wires, fused = t.fused == true, read = read, left = t.left, right = t.right, joined = joined,
		lock = t.lock, onAt = t.onAt, mid = t.mid,
	}
end

return Epc
