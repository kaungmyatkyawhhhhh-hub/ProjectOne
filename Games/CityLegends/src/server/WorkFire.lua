--!strict
--[[
	WorkFire (server, 1 Jan 2027): the Central Fire Station's job (numbers: shared/WorkData.fire). A bin, a frying stall or a cable
	burns on the pavement, nobody near it. Out of the engine, take water or powder from the item bar (water on oil or a cable makes it grow), aim
	at the flames one after the other. They grow, a dead one beside a big one comes back, the tank runs dry and fills beside your
	own vehicle. Four times in ten a gas bottle stands beside it: keep it cool with water or it goes off and the flames grow (nobody
	is near). What is not burnt is paid. Which fires burn now: WorkCalls; two at one fire share it. His game only says where he aims.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.fire
local Rules = require(Shared:WaitForChild("WorkRules"))
local Calls = require(script.Parent:WaitForChild("WorkCalls"))

local Fire = {}

local function begin(w: any)
	local c = w.call
	w.task = { phase = "drive", pos = c.spot.pos, kind = c.spot.kind, call = c }
end
function Fire.new(w: any, e: any)
	w.spray = nil
	Calls.new(w, e, "fire", D.Near)
	begin(w)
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
	if t.phase == "drive" then
		local ok = what == "go" and Calls.go(w, "fire", arg)
		if ok then
			begin(w)
		end
		return { ok = ok }
	elseif t.phase ~= "fight" then
		return { ok = false }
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

-- over for him: what he did is paid (two at the same fire: both, whoever only looked on gets nothing)
local function put(w: any, e: any)
	local t = w.task
	local c = t.call
	local saved = math.max(0, 100 - c.f.burnt)
	w.spray = nil
	if c.done == "out" and saved > 0 then
		local share = math.clamp(t.helped / D.Helped, 0.25, 1)
		e.pay((D.Pay.base + D.Pay.far * math.min(t.far, D.Near[2]) + D.Pay.saved * saved) * share, "work.fire.done")
	else
		e.send({ kind = "lost" })
	end
	w.task = { phase = "rest", untilAt = e.now + D.Rest, pos = t.pos, lost = c.done ~= "out" }
end

-- the first one there: the fire gets its flames. They belong to the fire, not to him
local function kindle(c: any, e: any)
	local f: any = { at = Fire.places(c.spot.pos, 0), hp = {}, again = {}, burnt = 0, last = e.now, bangs = 0, heat = 0 }
	for i = 1, D.Flames do
		f.hp[i] = if i == 1 then 1 else 0.75
	end
	if e.roll(1, 10) <= D.Gas.inTen then -- (on the far side of the flames, a little out of them)
		local out = Vector3.new(c.spot.pos.X - e.pos.X, 0, c.spot.pos.Z - e.pos.Z)
		f.gas, f.heat = c.spot.pos + (if out.Magnitude > 1 then out.Unit else Vector3.xAxis) * (D.Ring + 3), 0.1
	end
	c.f = f
end

function Fire.step(w: any, e: any): boolean
	local t = w.task
	-- what he has out of the item bar (server/WorkTools)
	local other = w.tool ~= e.tool
	if other then
		w.tool, w.spray = e.tool, nil
	end
	t.tool = e.tool
	if t.phase == "drive" then
		local c, moved = Calls.step(w, e, "fire", D.Near, D.See)
		if moved then
			begin(w)
			t = w.task
			t.tool = e.tool
		end
		if c then
			if not c.f then
				kindle(c, e)
			end
			t.phase, t.tank, t.helped, t.far, t.bangs = "fight", D.Tank, 0, Calls.far(w), c.f.bangs
			return true
		end
		return other or moved
	elseif t.phase ~= "fight" then
		return other
	end
	local c = t.call
	local f = c.f
	if c.done then
		if t.helped > 0 then
			put(w, e)
		else
			Fire.new(w, e)
		end
		return true
	end
	local dt = e.dt
	local grow = math.clamp(e.now - f.last, 0, 0.5) -- (since anybody looked last: two at one fire don't make it burn twice as fast)
	f.last, c.seen = e.now, e.now
	local s = w.spray
	local hit = nil
	t.on = false
	if s and e.now - s.at < 0.7 and e.pos and t.tank > 0 then
		t.on = true
		t.tank = math.max(0, t.tank - D.Use * dt)
		local marks = if f.gas then table.clone(f.at) else f.at
		if f.gas then
			marks[D.Flames + 1] = f.gas
		end
		hit = Rules.aim(e.pos + Vector3.new(0, 1.5, 0), s.dir, marks, D.Reach[1], D.Reach[2])
	elseif e.pos and e.car and Rules.flat(e.pos, e.car) < D.FillAt then
		t.tank = math.min(D.Tank, t.tank + D.Fill * dt)
	end
	if f.gas then
		local cools = hit == D.Flames + 1 and t.tool == "water"
		f.heat = math.max(0, f.heat + (if cools then -D.Gas.cool * dt else D.Gas.heat * grow))
		if cools then
			t.helped += dt
		end
		if f.heat >= 1 then
			f.gas = nil
			f.bangs += 1
			f.burnt += D.Gas.burnt
			for i, hp in f.hp do
				f.hp[i] = math.min(1, hp + D.Gas.grow)
			end
		end
	end
	if f.bangs > t.bangs then
		t.bangs = f.bangs
		e.send({ kind = "gasbang" })
	end
	if hit == D.Flames + 1 then
		hit = nil
	end
	t.wrong = hit ~= nil and t.tool ~= D.Right[t.kind]
	if hit and not t.wrong and f.hp[hit] > 0 then
		t.helped += dt
	end
	local big, sum = false, 0
	for i, hp in f.hp do
		if hp > 0 then
			if i == hit then
				hp += if t.wrong then D.Feed * dt else -D.Out * dt
			else
				hp += D.Grow * grow
			end
			hp = math.clamp(hp, 0, if t.wrong and i == hit then 1.5 else math.max(1, math.min(hp, 1.5)))
			f.hp[i] = hp
			if hp <= 0 then
				f.again[i] = e.now + D.Again
			end
		end
		sum += math.min(1, f.hp[i])
		big = big or f.hp[i] > 0.9
	end
	if big then
		for i, hp in f.hp do
			if hp <= 0 and e.now > (f.again[i] or 0) then
				f.hp[i] = 0.3
				f.again[i] = nil
			end
		end
	end
	f.burnt += D.Burn * sum / D.Flames * grow
	if sum <= 0 or f.burnt >= 100 then
		Calls.close(c, if sum <= 0 then "out" else "burnt")
		put(w, e)
		return true
	end
	local size = math.ceil(sum / D.Flames * 4) / 4 -- (what the others in the street see of it: client/CityFires)
	if f.size ~= size then
		f.size = size
		c.node:SetAttribute("Hp", size)
	end
	-- (five times a second, small: the flames, the tank, what is left)
	local hp = {}
	for i, k in f.hp do
		hp[i] = math.floor(k * 100)
	end
	e.send({ kind = "flames", hp = hp, tank = math.floor(t.tank), burnt = math.floor(f.burnt), wrong = t.wrong, heat = if f.gas then math.floor(f.heat * 100) else nil })
	return other
end

function Fire.view(w: any): any
	local t = w.task
	local f = if t.phase == "fight" then t.call.f else nil
	return { phase = t.phase, pos = t.pos, what = t.kind, call = t.call and t.call.id, at = f and f.at, tool = w.tool, gas = f and f.gas, lost = t.lost }
end

return Fire
