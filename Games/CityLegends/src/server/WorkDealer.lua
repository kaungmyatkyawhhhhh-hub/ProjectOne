--!strict
--[[
	WorkDealer (server, 1 Jan 2027): selling a car (numbers: shared/WorkData.dealer). A guest says what he wants; walk to the car in
	the hall that fits and show it. Half of them want to drive it first: the car stands on the street, he says what he wants to
	feel (go, brake, home again), every knock makes him less patient. Then the price: every time you ask for more the commission grows, and nobody tells you how
	often he puts up with it (his face gives a hint). Works in every showroom with cars, for one player alone.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.dealer
local Rules = require(Shared:WaitForChild("WorkRules"))
local Showrooms = require(Shared:WaitForChild("Showrooms"))
local Cars = require(Shared:WaitForChild("Cars"))

local Dealer = {}

local function room(id: string): any
	for _, r in Showrooms.List do
		if r.id == id then
			return r
		end
	end
	return nil
end

local function roundTo(n: number, step: number, up: boolean): number
	return (if up then math.ceil(n / step) else math.floor(n / step)) * step
end

-- what he says about the car he wants: true for it, and together for no other one here (2 to 4 things)
function Dealer.clues(specs: { any }, want: any, roll: (number, number) -> number): { any }
	local all = {
		{ k = "class", v = want.Class },
		-- (with room: "not over 85,000" and "at least 85,000" together is no wish)
		{ k = "under", v = roundTo(want.Price * 1.2, 5000, true) },
		{ k = "over", v = roundTo(want.Price * 0.8, 5000, false) },
		{ k = "fast", v = roundTo(want.TopSpeed, 5, false) },
		{ k = "quick", v = roundTo(want.ZeroToSixty, 0.5, true) },
	}
	for i = #all, 2, -1 do
		local k = roll(1, i)
		all[i], all[k] = all[k], all[i]
	end
	local clues, left = {}, specs
	for _, c in all do
		local fit = {}
		for _, s in left do
			if Rules.fits(s, c) then
				table.insert(fit, s)
			end
		end
		if #fit < #left then
			table.insert(clues, c)
			left = fit
		end
		if #left == 1 then
			break
		end
	end
	-- (near prices here: then he says the price closer)
	for _, c in { { k = "under", v = roundTo(want.Price, 5000, true) }, { k = "over", v = roundTo(want.Price, 5000, false) } } do
		if #left > 1 then
			local fit = {}
			for _, s in left do
				if Rules.fits(s, c) then
					table.insert(fit, s)
				end
			end
			if #fit < #left then
				for i = #clues, 1, -1 do
					if clues[i].k == c.k then
						table.remove(clues, i)
					end
				end
				table.insert(clues, c)
				left = fit
			end
		end
	end
	if #clues < 2 then -- (one was enough: another one for the talk)
		for _, c in all do
			if c ~= clues[1] then
				table.insert(clues, c)
				break
			end
		end
	end
	return clues
end

function Dealer.new(w: any, e: any)
	local r = (e.pos and Showrooms.near(e.pos, 20)) or w.room or room(D.Room)
	w.room = r
	local specs = {}
	for i, id in r.cars do
		if (not e.low or i <= D.Low) and Cars.ById[id] then
			table.insert(specs, Cars.ById[id])
		end
	end
	local want = specs[e.roll(1, #specs)]
	if want.Id == w.lastCar and #specs > 1 then
		want = specs[e.roll(1, #specs)]
	end
	w.lastCar = want.Id
	w.task = { phase = "find", specs = #specs, clues = Dealer.clues(specs, want, e.roll), t0 = e.now, wrong = 0, patience = D.Patience[e.roll(1, #D.Patience)], asks = 0, guest = e.roll(1, 1000000) }
end

local function face(t: any, e: any): number -- 3 glad, 2 thinking, 1 looks at the door. One time in four it is wrong by one
	local left = t.patience - t.asks
	local f = if left >= 3 then 3 elseif left >= 1 then 2 else 1
	return if e.roll(1, 4) == 1 then math.clamp(f + (if e.roll(1, 2) == 1 then 1 else -1), 1, 3) else f
end

local function toDeal(t: any, e: any)
	t.phase = "deal"
	t.face = face(t, e)
end

local function sum(t: any): number
	local s = D.Pay.base + (t.drove or 0)
	for i = 1, t.asks do
		s += D.Pay.push[math.min(i, #D.Pay.push)]
	end
	return s
end

function Dealer.act(w: any, e: any, what: any, _arg: any): any
	local t = w.task
	if t.phase == "drive" or t.phase == "rest" then
		return { ok = false }
	elseif not e.pos or Showrooms.near(e.pos, 20) ~= w.room then
		return { ok = false, say = "work.dealer.back" }
	end
	if what == "show" and t.phase == "find" then
		local best, bestD = nil, D.Reach
		for i, at in Showrooms.slots(w.room) do
			local d = Rules.flat(at.Position, e.pos)
			if i <= t.specs and d < bestD then
				best, bestD = i, d
			end
		end
		local spec = best and Cars.ById[w.room.cars[best]]
		if not spec then
			return { ok = false, say = "work.dealer.near" }
		elseif not Rules.fitsAll(spec, t.clues) then
			t.wrong += 1
			if t.wrong >= D.Wrong then
				w.task = { phase = "rest", untilAt = e.now + D.Rest, lost = true }
				e.send({ kind = "walked" })
			end
			return { ok = false, wrong = true }
		end
		t.car, t.took = spec.Id, e.now - t.t0
		if w.room.arrive and e.roll(1, 10) <= D.Drive.inTen then
			t.phase, t.goal, t.driveAt, t.bumps = "drive", "in", e.now, 0
			e.spawn(spec.Id, w.room.arrive)
		else
			toDeal(t, e)
		end
		return { ok = true }
	elseif what == "ask" and t.phase == "deal" and e.now > (t.askAt or 0) then
		t.askAt = e.now + 0.6
		t.asks += 1
		if t.asks > t.patience then
			e.pay(D.Pay.walked, "work.dealer.walked")
			e.send({ kind = "walked" })
			w.task = { phase = "rest", untilAt = e.now + D.Rest, lost = true }
			return { ok = false, wrong = true }
		end
		t.face = face(t, e)
		return { ok = true }
	elseif what == "deal" and t.phase == "deal" then
		e.pay(sum(t) + D.Pay.quick * Rules.quick(t.took, D.Quick), "work.dealer.done")
		w.task = { phase = "rest", untilAt = e.now + D.Rest }
		return { ok = true }
	end
	return { ok = false }
end

function Dealer.drives(w: any): boolean
	return w.task ~= nil and w.task.phase == "drive"
end

-- the test drive: in -> fast -> brake -> home
function Dealer.step(w: any, e: any): boolean
	local t = w.task
	if t.phase ~= "drive" then
		return false
	end
	local G = D.Drive
	local car = e.ride
	local home = Dealer.home(w.room)
	if not car then
		if e.spawning or e.now - t.driveAt < 12 then
			return false -- (it is coming)
		end
		toDeal(t, e) -- (no place for it on the street: then without)
		return true
	elseif e.now - t.driveAt > G.time then
		e.drop(home)
		e.send({ kind = "walked" })
		w.task = { phase = "rest", untilAt = e.now + 4, lost = true }
		return true
	end
	local speed = (car.PrimaryPart :: BasePart).AssemblyLinearVelocity.Magnitude
	local was = t.speed or speed
	t.speed = speed
	if not e.inside then
		if t.goal ~= "in" and t.goal ~= "walk" then
			t.goal = "walk"
			return true
		end
		return false
	elseif t.goal == "in" or t.goal == "walk" then
		t.goal = if t.braked then "home" elseif t.fast then "brake" else "fast"
		return true
	end
	if was - speed > G.bump then
		t.bumps += 1
		t.patience = math.max(1, t.patience - 1)
		e.send({ kind = "bump" })
	end
	if t.goal == "fast" and speed > G.fast then
		t.fast, t.goal = true, "brake"
		return true
	elseif t.goal == "brake" then
		if speed > G.fast * 0.8 then
			t.slowFrom = e.now
		elseif speed < G.slow and t.slowFrom then
			if e.now - t.slowFrom < G.brake then
				t.braked, t.goal = true, "home"
				return true
			end
			t.slowFrom = nil
		end
	elseif t.goal == "home" and speed < G.slow and Rules.flat(e.car, w.room.arrive.Position) < G.home then
		t.drove = G.pay + (if t.bumps == 0 then G.clean else 0)
		toDeal(t, e)
		t.askAt = e.now + 2
		e.drop(home)
		return true
	end
	return false
end

-- just inside the door, looking in
function Dealer.home(r: any): CFrame
	return r.at * CFrame.new(r.door.X, 3.2, -r.size.Y / 2 + 7) * CFrame.Angles(0, math.pi, 0)
end

function Dealer.view(w: any): any
	local t = w.task
	if t.phase == "drive" then
		return { phase = t.phase, room = w.room.id, guest = t.guest, goal = t.goal, car = t.car, pos = if t.goal == "home" then w.room.arrive.Position else nil, ends = t.driveAt + D.Drive.time }
	elseif not t.clues then
		return { phase = t.phase, lost = t.lost, room = w.room.id }
	end
	return { phase = t.phase, room = w.room.id, clues = t.clues, specs = t.specs, car = t.car, sum = if t.phase == "deal" then sum(t) else nil, more = D.Pay.push[math.min(t.asks + 1, #D.Pay.push)], face = t.face, guest = t.guest, wrong = t.wrong }
end

return Dealer
