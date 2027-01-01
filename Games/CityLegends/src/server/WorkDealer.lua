--!strict
--[[
	WorkDealer (server, 1 Jan 2027): selling a car (numbers: shared/WorkData.dealer). A guest says what he wants; walk to the car in
	the hall that fits and show it. Then the price: every time you ask for more the commission grows, and nobody tells you how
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

local function sum(t: any): number
	local s = D.Pay.base
	for i = 1, t.asks do
		s += D.Pay.push[math.min(i, #D.Pay.push)]
	end
	return s
end

function Dealer.act(w: any, e: any, what: any, _arg: any): any
	local t = w.task
	if not e.pos or Showrooms.near(e.pos, 20) ~= w.room then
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
		t.phase, t.car, t.took = "deal", spec.Id, e.now - t.t0
		t.face = face(t, e)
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

function Dealer.step(_w: any, _e: any): boolean
	return false
end

function Dealer.view(w: any): any
	local t = w.task
	if not t.clues then
		return { phase = t.phase, lost = t.lost, room = w.room.id }
	end
	return { phase = t.phase, room = w.room.id, clues = t.clues, specs = t.specs, car = t.car, sum = if t.phase == "deal" then sum(t) else nil, more = D.Pay.push[math.min(t.asks + 1, #D.Pay.push)], face = t.face, guest = t.guest, wrong = t.wrong }
end

return Dealer
