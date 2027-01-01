--!strict
--[[
	WorkValet (server, 1 Jan 2027, owner: "there could be a job in melia hotel and sedona hotel too"): the valet and porter of the two
	hotels (numbers and places: shared/WorkData.valet), for one player alone. Round and round: a guest's car stands at the porch, park
	it in the lit bay without a scratch and quickly, get out; push a loaded trolley to the door, too fast and the bags fall; a guest wants
	his car back: fetch it from its bay to the porch. The dearer the car the better the tip.
	The car is lent (spawnFor's stolen = not his, never saved, sold or tuned): gone when the task ends, when he takes it out of the
	hotel's streets, when the police want him, when he leaves the job (server/Work.drop). One car a player: his own goes home first.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local D = Data.valet
local Rules = require(Shared:WaitForChild("WorkRules"))
local Cars = require(Shared:WaitForChild("Cars"))

local Valet = {}

function Valet.hotel(from: Vector3?): any
	local best, bestD = D.Hotels[1], math.huge
	for _, h in D.Hotels do
		local d = if from then Rules.flat(from, h.porch.Position) else 0
		if d < bestD then
			best, bestD = h, d
		end
	end
	return best
end
function Valet.near(w: any, pos: Vector3): boolean
	local h = if w.hotel and w.task then w.hotel else Valet.hotel(pos)
	return Rules.flat(pos, h.porch.Position) < (if w.task then D.Far else 120)
end

-- a bay with nothing in it, and the ground it has now (the map decides, not the list)
local function look(bay: any): CFrame?
	local a = math.rad(bay[2])
	local way = Vector3.new(math.cos(a), 0, math.sin(a))
	local hit = workspace:Raycast(bay[1] + Vector3.new(0, 7, 0), Vector3.new(0, -16, 0))
	local y = if hit then hit.Position.Y else bay[1].Y
	local p = Vector3.new(bay[1].X, y, bay[1].Z)
	local cf = CFrame.lookAt(p, p + way)
	for _, part in workspace:GetPartBoundsInBox(cf * CFrame.new(0, 3.4, 0), Vector3.new(6.4, 3.6, 15)) do
		if part.CanCollide then
			return nil
		end
	end
	return cf
end
local function bay(w: any, e: any): CFrame
	local list = w.hotel.bays
	local first = e.roll(1, #list)
	for i = 0, #list - 1 do
		local k = (first + i - 1) % #list + 1
		local cf = if k ~= w.lastBay or #list == 1 then look(list[k]) else nil
		if cf then
			w.lastBay = k
			return cf
		end
	end
	local b = list[first]
	return CFrame.lookAt(b[1], b[1] + Vector3.new(math.cos(math.rad(b[2])), 0, math.sin(math.rad(b[2]))))
end

function Valet.new(w: any, e: any)
	if not w.hotel or e.pos and Rules.flat(e.pos, w.hotel.porch.Position) > D.Far then
		w.hotel, w.turn = Valet.hotel(e.pos), 0
	end
	w.turn = (w.turn or 0) % #D.Order + 1
	local what = D.Order[w.turn]
	local t: any = { what = what, t0 = e.now, guest = e.roll(1, 1000000), hotel = w.hotel, bumps = 0 }
	w.task = t
	if what == "bag" then
		t.phase, t.falls = "fetch", 0
		return
	end
	local spec
	repeat
		spec = Cars.List[e.roll(1, #Cars.List)]
	until spec.Id ~= w.lastCar
	w.lastCar = spec.Id
	t.car, t.price, t.phase = spec.Id, spec.Price, "key"
	t.bay = bay(w, e)
	t.from = if what == "in" then w.hotel.porch else t.bay
	t.to = if what == "in" then t.bay else w.hotel.porch
	t.long = Rules.flat(t.from.Position, t.to.Position)
	t.wait = true -- (the car comes when he is near: on the way to it the last one has gone from sight)
	if what == "in" then
		t.wait = nil
		e.spawn(t.car, t.from)
	end
end

function Valet.act(): any
	return { ok = false } -- (nothing to press: he drives, walks and stops)
end
function Valet.drives(w: any): boolean
	local t = w.task
	return t ~= nil and (t.phase == "key" or t.phase == "park")
end

-- what a car earns: how dear it is, how quick, how whole
function Valet.worth(t: any, took: number): number
	local P = D.Pay
	local dear = math.clamp(math.log10(math.max(t.price, 20000) / 20000), 0, 3) * P.dear
	local par = 9 + t.long / D.Speed
	return math.max(P.base * 0.4, P.base + dear + P.quick * Rules.quick(took, par) + (if t.bumps == 0 then P.clean else 0) - P.bump * t.bumps)
end

local function lost(w: any, e: any)
	e.drop(nil)
	e.send({ kind = "away" })
	w.task = { phase = "rest", untilAt = e.now + 4, lost = true }
	return true
end

function Valet.step(w: any, e: any): boolean
	local t = w.task
	if t.phase == "fetch" then
		if e.pos and Rules.flat(e.pos, if t.fell then t.fell else w.hotel.guest) < 5 and e.now > (t.fellAt or 0) then
			t.phase, t.lastPos, t.quick = "push", e.pos, 0
			return true
		end
		return false
	elseif t.phase == "push" then
		if not e.pos then
			return false
		end
		local v = if e.dt > 0 then Rules.flat(e.pos, t.lastPos) / e.dt else 0
		t.lastPos = e.pos
		t.quick = if v > D.Run then t.quick + 1 else 0
		if t.quick >= 2 then
			t.phase, t.fell, t.fellAt = "fetch", e.pos, e.now + 1.4
			t.falls += 1
			e.send({ kind = "fell" })
			return true
		elseif Rules.flat(e.pos, w.hotel.door) < 6 and e.now - t.t0 > Rules.flat(w.hotel.guest, w.hotel.door) / 40 then
			e.pay(D.Pay.bag + (if t.falls == 0 then D.Pay.dry else 0), "work.valet.bag")
			w.task = { phase = "rest", untilAt = e.now + D.Rest }
			return true
		end
		return false
	elseif t.phase ~= "key" and t.phase ~= "park" then
		return false
	end
	local car = e.ride
	if t.wait then
		t.wait = nil
		e.spawn(t.car, t.from)
		t.askedAt = e.now
		return false
	end
	if not car then
		if e.spawning or e.now - (t.askedAt or t.t0) < 12 then
			return false
		end
		return lost(w, e) -- (he took another car, or it never came)
	elseif car:GetAttribute("CarId") ~= t.car then
		return false
	end
	if e.now - t.t0 > D.Time then
		return lost(w, e)
	end
	local root = car.PrimaryPart :: BasePart
	local speed = root.AssemblyLinearVelocity.Magnitude
	local was = t.speed or speed
	t.speed = speed
	if t.phase == "key" then
		if e.inside then
			t.phase, t.inAt, t.speed = "park", e.now, 0
			return true
		end
		return false
	end
	if was - speed > D.Bump then
		t.bumps += 1
		e.send({ kind = "bump", n = t.bumps })
	end
	local into = t.to
	local fits = Rules.flat(root.Position, into.Position) < D.In and math.abs(root.CFrame.LookVector:Dot(into.LookVector)) > D.Straight
	if not fits or speed > 1.5 then
		local was2 = t.stillAt
		t.stillAt = nil
		return was2 ~= nil
	elseif not t.stillAt then
		t.stillAt = e.now -- (his clock stops here; now he gets out)
		return true
	elseif not e.inside and e.now - t.inAt > t.long / 130 then
		-- (the car stays where it is: the next one comes when he is away from it)
		e.pay(Valet.worth(t, t.stillAt - t.inAt), if t.what == "in" then "work.valet.parked" else "work.valet.back")
		w.task = { phase = "rest", untilAt = e.now + D.Rest }
		return true
	end
	return false
end

function Valet.view(w: any): any
	local t = w.task
	local h = w.hotel
	local v: any = { phase = t.phase, ready = t.stillAt ~= nil, what = t.what, hotel = h.id, guest = t.guest, lost = t.lost }
	if t.phase == "fetch" then
		v.pos, v.fell = if t.fell then t.fell else h.guest, t.fell ~= nil
	elseif t.phase == "push" then
		v.pos = h.door
	elseif t.phase == "key" or t.phase == "park" then
		v.car, v.pos, v.to, v.ends, v.price = t.car, if t.phase == "key" then t.from.Position else t.to.Position, t.to, t.t0 + D.Time, t.price
	end
	return v
end

return Valet
