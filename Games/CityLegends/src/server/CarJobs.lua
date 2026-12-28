--[[
	CarJobs (server, 26 Dec 2026): the car jobs (numbers and places: shared/CarJobData.lua, screen: client/CarJobsClient.lua).
	One job at a time, one after the other:
	  offer  a message with two cars to choose from, only when you are free (no race, delivery, stars, lockup, police job)
	  find   six parked cars stand on the street for you alone (your own game draws them): the two from the message, for each
	         a twin (same car, same paint, another plate) and one in another paint. The wrong one costs time
	  open   three taps while the marker is on the green. The server knows where the marker is, the player only sends when
	         he tapped. A miss = the alarm: one star, police players are told, less time
	  drive  the car is yours until the garage. Hits cost pay, close passes add some
	The pay, the clock, the places, the hits and the taps are decided here; the player's game only asks. Quicker at the garage
	than any car can be: it waits until one could. What stops farming is D.Gap between two jobs and D.Hour, the cap
	(tools/market/money_holes/t10_carjobs.lua).
	Studio only: player attribute TestCarJob = true sends a message now, wherever you are.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Plates = require(Shared:WaitForChild("Plates"))
local FirstDrive = require(Shared:WaitForChild("FirstDrive"))
local D = require(Shared:WaitForChild("CarJobData"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Customs = require(script.Parent:WaitForChild("Customs"))
local Store = require(script.Parent:WaitForChild("Store"))

local CarJobs = {}

local STEP = 0.25
local rng = Random.new()
local ctx: any
local Police: any
local push: RemoteEvent

type Offer = { id: string, paint: number, plate: string, kind: number }
type Parked = { spot: number, id: string, paint: number, plate: string, tried: boolean? }
type Job = {
	phase: string, -- offer | find | open | drive
	offers: { Offer },
	ends: number, -- server time: the message's, then the job's
	kind: number,
	cars: { Parked },
	target: number,
	loud: boolean,
	hits: number,
	passes: number,
	lastHit: number,
	lock: { k: number, t0: number, zone: number, last: number }?,
	car: Model?,
	own: string?,
	left: number, -- when the drive began
	taken: number, -- os.clock
	speed: number,
	coming: boolean?, -- the car is on its way
}
local jobs: { [Player]: Job } = {}
local nextAt: { [Player]: number } = {}
local lastIds: { [Player]: { string } } = {}
local hours: { [number]: { at: number, paid: number } } = {} -- (by UserId: coming back doesn't start the hour again)

local function now(): number
	return workspace:GetServerTimeNow()
end

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function footRoot(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- free for a message: in your car or beside it (one you took too late is fine too), and nothing else going on
local function free(player: Player): boolean
	local car = ctx.getCar(player) :: Model?
	local root = car and car.PrimaryPart
	if not car or not root or car:GetAttribute("TestEnds") or car:GetAttribute("JobCar") then
		return false
	end
	if FirstDrive.running(player) or player:GetAttribute("Guide") or player:GetAttribute("Officer") or player:GetAttribute("Lockup") or player:GetAttribute("Loot") or player:GetAttribute("OnPost") then
		return false -- (OnPost: at work in a shop, its own card asks to go on)
	end
	if ((player:GetAttribute("Wanted") :: number?) or 0) > 0 or Activities.isBusy(player) or ctx.isTowing(player) then
		return false
	end
	return flat(root.Position, D.Street.mid) < D.Reach or (RunService:IsStudio() and player:GetAttribute("TestCarJob") == true)
end

local function show(o: { id: string, paint: number, plate: string, kind: number }): any
	return { id = o.id, paint = o.paint, half = string.sub(o.plate, 1, 5), pay = D.pay(o.kind, false, 0, 0) } -- (the pay with no alarm and no hit: yours to lose)
end

local function tell(player: Player, job: Job)
	push:FireClient(player, {
		kind = "job",
		phase = job.phase,
		ends = job.ends,
		car = show(job.offers[job.kind]),
		pay = D.pay(job.kind, job.loud, job.hits, job.passes),
		loud = job.loud,
		lock = if job.phase == "open" and job.lock
			then { k = job.lock.k, t0 = job.lock.t0, zone = job.lock.zone, half = D.Kinds[job.kind].half[job.lock.k], sweep = D.Kinds[job.kind].sweep[job.lock.k] }
			else nil,
		spot = if job.phase == "open" or job.phase == "drive" then job.target else nil,
	})
end

local function over(player: Player, why: string, wait: number?)
	jobs[player] = nil
	nextAt[player] = os.clock() + (wait or D.Rest)
	push:FireClient(player, { kind = "over", why = why })
end

---------------------------------------------------------------------
-- the message
---------------------------------------------------------------------
local function otherPlate(plate: string): string
	local p = plate
	while string.sub(p, 1, 5) == string.sub(plate, 1, 5) do
		p = Plates.roll(rng)
	end
	return p
end

local function offer(player: Player)
	local offers, ids = {}, {}
	local before = lastIds[player] or {}
	local paint = rng:NextInteger(1, #D.Paints)
	for kind, k in D.Kinds do
		local id
		repeat
			id = k.cars[rng:NextInteger(1, #k.cars)]
		until id ~= before[kind]
		ids[kind] = id
		offers[kind] = { id = id, paint = paint, plate = Plates.roll(rng), kind = kind }
		paint = (paint + rng:NextInteger(1, #D.Paints - 1) - 1) % #D.Paints + 1 -- (never the first one's)
	end
	lastIds[player] = ids
	local job: Job = { phase = "offer", offers = offers, ends = now() + D.Offer, kind = 0, cars = {}, target = 0, loud = false, hits = 0, passes = 0, lastHit = 0, left = 0, taken = 0, speed = 0 }
	jobs[player] = job
	local list = {}
	for i, o in offers do
		list[i] = show(o)
	end
	push:FireClient(player, { kind = "offer", cars = list, ends = job.ends })
end

local handlers: { [string]: (Player, any) -> any } = {}

handlers.no = function(player)
	local job = jobs[player]
	if job and job.phase == "offer" then
		over(player, "away", D.NotNow)
	end
	return true
end

handlers.take = function(player, i)
	local job = jobs[player]
	if not job or job.phase ~= "offer" or type(i) ~= "number" or not job.offers[i] or not free(player) then
		return false
	end
	-- six cars on six places, in no order
	local places = {}
	for k = 1, #D.Street.spots do
		places[k] = k
	end
	for k = #places, 2, -1 do
		local j = rng:NextInteger(1, k)
		places[k], places[j] = places[j], places[k]
	end
	local cars: { Parked } = {}
	for k, o in job.offers do
		local paint = (o.paint + rng:NextInteger(1, #D.Paints - 1) - 1) % #D.Paints + 1
		if k == i then
			job.target = #cars + 1
		end
		table.insert(cars, { spot = places[#cars + 1], id = o.id, paint = o.paint, plate = o.plate })
		table.insert(cars, { spot = places[#cars + 1], id = o.id, paint = o.paint, plate = otherPlate(o.plate) })
		table.insert(cars, { spot = places[#cars + 1], id = o.id, paint = paint, plate = otherPlate(o.plate) })
	end
	job.cars, job.kind, job.phase, job.ends = cars, i, "find", now() + D.Clock
	job.taken = os.clock()
	local list = {}
	for k, c in cars do
		list[k] = { spot = c.spot, id = c.id, paint = c.paint, plate = c.plate }
	end
	push:FireClient(player, { kind = "cars", cars = list })
	tell(player, job)
	return true
end

---------------------------------------------------------------------
-- the lock
---------------------------------------------------------------------
local function setLock(job: Job, k: number, wait: number)
	local half = D.Kinds[job.kind].half[k]
	-- (never at the very start: the marker has to travel to it)
	job.lock = { k = k, t0 = now() + wait, zone = rng:NextNumber(math.max(0.35, half + 0.02), 1 - half - 0.02), last = 0 }
end

handlers.open = function(player, i)
	local job = jobs[player]
	local root = footRoot(player)
	if not job or job.phase ~= "find" or type(i) ~= "number" or not root or not Police.mayRob(player) then
		return false
	end
	local parked = job.cars[i]
	if not parked or (root.Position - D.spot(parked.spot).Position).Magnitude > D.OpenAt + 3 then
		return false
	end
	if i ~= job.target then
		if not parked.tried then
			parked.tried = true
			job.ends -= D.Wrong
			tell(player, job)
		end
		return "wrong"
	end
	job.phase = "open"
	setLock(job, 1, 0.8)
	tell(player, job)
	return true
end

handlers.letgo = function(player)
	local job = jobs[player]
	if job and job.phase == "open" then
		job.phase, job.lock = "find", nil
		tell(player, job)
	end
	return true
end

-- three good taps: the car comes to life where it stands. The clock stands still while it loads
local function opened(player: Player, job: Job)
	local parked = job.cars[job.target]
	local at = D.spot(parked.spot)
	local clock = job.ends - now()
	local own = ctx.getCar(player) :: Model?
	local profile = PlayerData.get(player) :: any
	local id = own and own:GetAttribute("CarId") :: string?
	job.own = if id and profile and profile.Owned[id] then id else profile and profile.Selected -- (a test drive's or a stolen car isn't yours)
	job.phase, job.lock, job.coming = "drive", nil, true
	push:FireClient(player, { kind = "opened" })
	local ok, err = pcall(ctx.spawnCar, player, parked.id, { stolen = true, at = at })
	if not ok then
		warn("[CityLegends] CarJobs: no car:", err)
	end
	if jobs[player] ~= job then
		return
	end
	local car = ctx.getCar(player) :: Model?
	if not car or car:GetAttribute("CarId") ~= parked.id then
		over(player, "lost")
		return
	end
	car:SetAttribute("Plate", parked.plate)
	Customs.setOn(car, { paint = D.Paints[parked.paint].rgb } :: any)
	job.car, job.coming, job.speed = car, nil, 0
	job.left, job.ends = now(), now() + clock + 2 -- (2: the fade back in)
	tell(player, job)
end

local function alarm(player: Player, job: Job)
	job.loud = true
	job.ends -= D.Loud
	Police.setWanted(player, math.max(Police.getWanted(player), 1), "car theft")
	Police.robbed("carjob", player, D.Street.name, D.spot(job.cars[job.target].spot).Position)
end

-- t: when he tapped, by the server's clock (his game knows it too). Too old or from the future: not a tap
handlers.tap = function(player, t)
	local job = jobs[player]
	local lock = job and job.lock
	local root = footRoot(player)
	if not job or not lock or job.phase ~= "open" or not root then
		return false
	end
	if type(t) ~= "number" or t ~= t or t > now() + 0.15 or t < now() - 1.5 or t < lock.t0 or t <= lock.last then
		return false
	end
	if (root.Position - D.spot(job.cars[job.target].spot).Position).Magnitude > D.Leash + 3 then
		return false
	end
	local k = D.Kinds[job.kind]
	lock.last = t
	local good = math.abs(D.mark(t, lock.t0, k.sweep[lock.k]) - lock.zone) <= k.half[lock.k] + D.Slack
	if good and lock.k == #k.sweep then
		task.spawn(opened, player, job)
		return "good"
	elseif good then
		setLock(job, lock.k + 1, 0.55)
	else
		if job.loud then
			job.ends -= D.Miss
		else
			alarm(player, job)
		end
		setLock(job, lock.k, 0.9)
	end
	tell(player, job)
	return if good then "good" else "miss"
end

---------------------------------------------------------------------
-- the drive
---------------------------------------------------------------------
-- a hit: the player's game reports it (Main.server's Crash), and the loop below sees the hard ones by itself
function CarJobs.hit(player: Player)
	if not Config.Robberies.CrashCost then
		return -- (28 Dec, owner: a crash costs no money)
	end
	local job = jobs[player]
	if job and job.phase == "drive" and job.car and os.clock() - job.lastHit >= D.HitGap then
		job.lastHit = os.clock()
		job.hits += 1
		tell(player, job)
	end
end

-- a close pass that counted (Main.server's CutUp)
function CarJobs.pass(player: Player)
	local job = jobs[player]
	if job and job.phase == "drive" and job.car and job.passes < D.PassMax then
		job.passes += 1
		tell(player, job)
	end
end

function CarJobs.busy(player: Player): boolean
	local job = jobs[player]
	return job ~= nil and job.phase ~= "offer"
end

local function finish(player: Player, job: Job)
	jobs[player] = nil
	nextAt[player] = math.max(os.clock() + D.Rest, job.taken + D.Gap)
	local pay = D.pay(job.kind, job.loud, job.hits, job.passes)
	local hour = hours[player.UserId]
	if not hour or os.clock() - hour.at > 3600 then
		hour = { at = os.clock(), paid = 0 }
		hours[player.UserId] = hour
	end
	pay = math.floor(math.min(pay, math.max(pay * 0.1, D.Hour - hour.paid)))
	hour.paid += pay
	local mult = Store.earnMult(player, "job") * (if player:GetAttribute("DoublePay") == true then 2 else 1)
	local cash = math.floor(pay * mult)
	PlayerData.addCash(player, cash)
	ctx.grantXp(player, D.Xp, "job")
	push:FireClient(player, { kind = "done", base = D.Kinds[job.kind].pay, quiet = if job.loud then 0 else D.Quiet, hits = job.hits, passes = job.passes, pay = pay, cash = cash, swap = job.own ~= nil })
	-- the buyer keeps it: your own car waits at the garage (the screen is black by then)
	local own = job.own
	task.wait(0.7)
	if own and player.Parent and ctx.getCar(player) == job.car and not player:GetAttribute("Lockup") then
		ctx.spawnCar(player, own, { at = D.Garage.out })
	end
end

local function step(player: Player, job: Job)
	local t = now()
	if job.phase == "offer" then
		if t > job.ends then
			over(player, "away", D.Again)
		elseif not free(player) then
			over(player, "away")
		end
		return
	end
	if job.coming then
		return
	end
	if Activities.isBusy(player) or player:GetAttribute("Lockup") or player:GetAttribute("Officer") then
		over(player, "lost")
		return
	end
	if job.phase == "drive" then
		local car = job.car :: Model
		local root = car.PrimaryPart
		if ctx.getCar(player) ~= car or not car.Parent or not root then
			over(player, "lost")
			return
		end
		local vel = root.AssemblyLinearVelocity
		local v = Vector3.new(vel.X, 0, vel.Z).Magnitude
		if job.speed - v > D.HitDrop * STEP then
			CarJobs.hit(player)
		end
		job.speed = v
		if v < D.Garage.Sps and not player.Character and flat(root.Position, D.Garage.pos) < D.Garage.R and not player:GetAttribute("CopNear") and t - job.left >= D.minLeg(D.spot(job.cars[job.target].spot).Position) then
			task.spawn(finish, player, job)
			return
		end
	elseif job.phase == "open" then
		local root = footRoot(player)
		if not root or (root.Position - D.spot(job.cars[job.target].spot).Position).Magnitude > D.Leash then
			handlers.letgo(player)
		end
	end
	if t > job.ends then
		over(player, "late")
	end
end

function CarJobs.init(c: any, police: any)
	if not (Config.CarJobs and Config.CarJobs.On) or Config.activeMap() ~= "Yangon" then
		return
	end
	ctx, Police = c, police
	push = ctx.remote("RemoteEvent", "CarJobPush")
	local call: RemoteFunction = ctx.remote("RemoteFunction", "CarJobCall")
	call.OnServerInvoke = function(player: Player, what: any, arg: any)
		local fn = if type(what) == "string" then handlers[what] else nil
		return if fn then fn(player, arg) else false
	end
	table.insert(Police.onBusted, function(player: Player)
		if CarJobs.busy(player) then
			over(player, "lost")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		jobs[player], nextAt[player], lastIds[player] = nil, nil, nil
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(function()
					local job = jobs[player]
					if job then
						step(player, job)
					elseif not free(player) then
						nextAt[player] = math.max(nextAt[player] or 0, os.clock() + D.First)
					elseif os.clock() >= (nextAt[player] or 0) or (RunService:IsStudio() and player:GetAttribute("TestCarJob") == true) then
						offer(player)
					end
				end)
				if not ok then
					warn("[CityLegends] CarJobs:", err)
					jobs[player] = nil
					nextAt[player] = os.clock() + D.Rest
				end
			end
		end
	end)
end

return CarJobs
