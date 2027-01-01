--!strict
--[[
	WorkFire (server, 1 Jan 2027): the Central Fire Station's job (numbers: shared/WorkData.fire). A bin, a frying stall or a cable
	burns on the pavement, nobody near it. Out of the engine, choose water or powder (water on oil or a cable makes it grow), aim
	at the flames one after the other. They grow, a dead one beside a big one comes back, the tank runs dry and fills beside your
	own engine. Four times in ten a gas bottle stands beside it: keep it cool with water or it goes off and the flames grow (nobody
	is near). What is not burnt is paid. Two calls to choose from: WorkCalls. His game only says where he aims; the flames live here.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.fire
local Rules = require(Shared:WaitForChild("WorkRules"))
local Calls = require(script.Parent:WaitForChild("WorkCalls"))

local Fire = {}

function Fire.new(w: any, e: any)
	w.spray = nil
	Calls.new(w, e, Data.Fires, D.Near)
end
local function begin(w: any, e: any, c: any)
	w.task = { phase = "drive", pos = c.spot.pos, kind = c.spot.kind, far = c.far, extra = c.extra, due = e.now + (c.secs or 0) }
end

-- the flames: a big one in the middle, the others round it
function Fire.places(pos: Vector3, turn: number): { Vector3 }
	local list = { pos }
	for i = 1, D.Flames - 1 do
		local a = turn + i * 2 * math.pi / (D.Flames - 1)
		local r = D.Ring * (if i % 2 == 0 then 0.7 else 1)
		table.insert(list, pos + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r))
	end
	return list
end

function Fire.act(w: any, e: any, what: any, arg: any): any
	local t = w.task
	if t.phase == "call" then
		local c = Calls.act(w, what, arg)
		if c then
			begin(w, e, c)
		end
		return { ok = c ~= nil }
	elseif t.phase ~= "fight" then
		return { ok = false }
	elseif what == "tool" and (arg == "water" or arg == "powder") then
		t.tool = arg
		w.spray = nil
		return { ok = true, good = arg == D.Right[t.kind] }
	elseif what == "spray" and t.tool then
		if typeof(arg) ~= "Vector3" or arg.Magnitude ~= arg.Magnitude or arg.Magnitude < 0.5 or arg.Magnitude > 2 then
			w.spray = nil
		else
			w.spray = { dir = arg.Unit, at = e.now }
		end
		return { ok = true }
	end
	return { ok = false }
end

local function put(w: any, e: any)
	local t = w.task
	local saved = math.max(0, 100 - t.burnt)
	w.spray = nil
	if saved > 0 then
		e.pay(D.Pay.base + D.Pay.far * math.min(t.far, D.Near[2]) + D.Pay.saved * saved + (t.bonus or 0), "work.fire.done")
	else
		e.send({ kind = "lost" })
	end
	w.task = { phase = "rest", untilAt = e.now + D.Rest, pos = t.pos, lost = saved <= 0 }
end

function Fire.step(w: any, e: any): boolean
	local t = w.task
	if t.phase == "call" then
		local c = Calls.step(w, e)
		if c then
			begin(w, e, c)
		end
		return c ~= nil
	elseif t.phase == "drive" then
		if e.pos and Rules.flat(e.pos, t.pos) < D.See then
			t.phase, t.at, t.hp, t.again, t.burnt, t.tank = "fight", Fire.places(t.pos, e.roll(0, 628) / 100), {}, {}, 0, D.Tank
			for i = 1, D.Flames do
				t.hp[i] = if i == 1 then 1 else 0.75
			end
			t.bonus = Calls.extra(t, e)
			if e.roll(1, 10) <= D.Gas.inTen then -- (on the far side of the flames, a little out of them)
				local out = Vector3.new(t.pos.X - e.pos.X, 0, t.pos.Z - e.pos.Z)
				t.gas, t.heat = t.pos + (if out.Magnitude > 1 then out.Unit else Vector3.xAxis) * (D.Ring + 3), 0.1
			end
			return true
		end
		return false
	elseif t.phase ~= "fight" then
		return false
	end
	local dt = e.dt
	local s = w.spray
	local hit = nil
	t.on = false
	if s and e.now - s.at < 0.7 and e.pos and t.tank > 0 then
		t.on = true
		t.tank = math.max(0, t.tank - D.Use * dt)
		local marks = if t.gas then table.clone(t.at) else t.at
		if t.gas then
			marks[D.Flames + 1] = t.gas
		end
		hit = Rules.aim(e.pos + Vector3.new(0, 1.5, 0), s.dir, marks, D.Reach[1], D.Reach[2])
	elseif e.pos and e.car and Rules.flat(e.pos, e.car) < D.FillAt then
		t.tank = math.min(D.Tank, t.tank + D.Fill * dt)
	end
	if t.gas then
		local cools = hit == D.Flames + 1 and t.tool == "water"
		t.heat = math.max(0, t.heat + (if cools then -D.Gas.cool else D.Gas.heat) * dt)
		if t.heat >= 1 then
			t.gas = nil
			t.burnt += D.Gas.burnt
			for i, hp in t.hp do
				t.hp[i] = math.min(1, hp + D.Gas.grow)
			end
			e.send({ kind = "gasbang" })
		end
		if hit == D.Flames + 1 then
			hit = nil
		end
	end
	t.wrong = hit ~= nil and t.tool ~= D.Right[t.kind]
	local big, sum = false, 0
	for i, hp in t.hp do
		if hp > 0 then
			if i == hit then
				hp += if t.wrong then D.Feed * dt else -D.Out * dt
			else
				hp += D.Grow * dt
			end
			hp = math.clamp(hp, 0, if t.wrong and i == hit then 1.5 else math.max(1, math.min(hp, 1.5)))
			t.hp[i] = hp
			if hp <= 0 then
				t.again[i] = e.now + D.Again
			end
		end
		sum += math.min(1, t.hp[i])
		big = big or t.hp[i] > 0.9
	end
	if big then
		for i, hp in t.hp do
			if hp <= 0 and e.now > (t.again[i] or 0) then
				t.hp[i] = 0.3
				t.again[i] = nil
			end
		end
	end
	t.burnt += D.Burn * sum / D.Flames * dt
	if sum <= 0 or t.burnt >= 100 then
		put(w, e)
		return true
	end
	-- (five times a second, small: the flames, the tank, what is left)
	local hp = {}
	for i, k in t.hp do
		hp[i] = math.floor(k * 100)
	end
	e.send({ kind = "flames", hp = hp, tank = math.floor(t.tank), burnt = math.floor(t.burnt), wrong = t.wrong, heat = if t.gas then math.floor(t.heat * 100) else nil })
	return false
end

function Fire.view(w: any): any
	local t = w.task
	if t.phase == "call" then
		return Calls.view(t)
	end
	return { phase = t.phase, pos = t.pos, what = t.kind, at = t.at, tool = t.tool, gas = t.gas, lost = t.lost, due = if t.phase == "drive" and t.extra then t.due else nil }
end

return Fire
