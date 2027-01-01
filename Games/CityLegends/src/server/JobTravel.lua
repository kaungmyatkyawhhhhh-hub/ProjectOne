--[[
	JobTravel (server, 1 Jan 2027, owner: "when a player selects their job, it will teleport them to the job location, for
	example as police, to the main police base, and cafe at central's cafe"): taking a job on the JOBS page takes you to it.
	It asks through FastTravel ("job:<id>"). This part only says who may go and how often, and brings your own car to the jobs
	on foot; taking the job and standing at its base is server/Jobs.lua's (Jobs.start), the places are shared/JobBases and
	server/Work.base.
	  JobTravel.take(player, id) -> { ok, message?, base (he stands there now), foot, at }
	Your own car comes to the kerb of the road by that base: a stretch of a road place the game already drives to (TravelSpots),
	tried 24 studs at a time, only where nothing solid and no car stands. No such stretch: no car, the Cars button brings it.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local JobRules = require(Shared:WaitForChild("JobRules"))
local TravelSpots = require(Shared:WaitForChild("TravelSpots"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Jobs = require(script.Parent:WaitForChild("Jobs"))
local Work = require(script.Parent:WaitForChild("Work"))

local JobTravel = {}
JobTravel.WAIT = 20 -- s between two
local FAR = 900 -- studs from the base to its stretch of road
local TRIES = { 0, -24, 24, -48, 48, -72, 72 } -- studs along the road
local ROOM = Vector3.new(8.5, 5, 21) -- a car and a little

local ctx: any = nil
local lastAt: { [Player]: number } = {}

-- why he can't go to a job's place now (nil: he can)
function JobTravel.refusal(player: Player): string?
	if player:GetAttribute("Lockup") then
		return "You're in the lockup"
	elseif ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then
		return "Lose the police first"
	elseif player:GetAttribute("Loot") then
		return "Not while you carry the loot"
	elseif player:GetAttribute("Rope") or player:GetAttribute("InBlackout") or player:GetAttribute("InTrolley") then
		return "Not during a robbery"
	elseif ctx.isBusy(player) or ctx.onCarJob(player) then
		return "Finish your race or job first"
	end
	return nil
end

---------------------------------------------------------------------
-- Your own car, for the jobs on foot
---------------------------------------------------------------------
local function free(cf: CFrame): boolean
	local cars = workspace:FindFirstChild("PlayerCars")
	for _, c in if cars then cars:GetChildren() else {} do
		if c:IsA("Model") and (c:GetPivot().Position - cf.Position).Magnitude < 22 then
			return false
		end
	end
	local op = OverlapParams.new()
	op.RespectCanCollide = true
	op.MaxParts = 1
	return #workspace:GetPartBoundsInBox(cf + Vector3.new(0, ROOM.Y / 2 + 1, 0), ROOM, op) == 0
end
-- the ground under a place, nil when it isn't level with the road there
local function ground(p: Vector3): Vector3?
	local rp = RaycastParams.new()
	rp.RespectCanCollide = true
	rp.IgnoreWater = true
	local hit = workspace:Raycast(p + Vector3.new(0, 5, 0), Vector3.new(0, -14, 0), rp)
	return if hit and hit.Normal.Y > 0.97 then hit.Position else nil
end
-- a free piece of kerb near `base`: out of the lane towards the kerb as far as the road is flat and empty
function JobTravel.kerb(base: Vector3): CFrame?
	local road: CFrame?, best = nil, FAR
	for _, s in TravelSpots.list() do
		local d = (Vector3.new(s.cf.Position.X, 0, s.cf.Position.Z) - Vector3.new(base.X, 0, base.Z)).Magnitude
		if not s.look and s.icon ~= "fuel" and d < best then
			road, best = s.cf, d
		end
	end
	for _, j in (require(Shared:WaitForChild("RobData")) :: any).Jump do -- (lanes checked for the cars that come out there)
		local d = (Vector3.new(j[1].X, 0, j[1].Z) - Vector3.new(base.X, 0, base.Z)).Magnitude
		if d < best then
			road, best = CFrame.lookAt(j[1], j[1] + j[2]), d
		end
	end
	if not road then
		return nil
	end
	local look = Vector3.new(road.LookVector.X, 0, road.LookVector.Z).Unit
	local right = look:Cross(Vector3.yAxis)
	for _, along in TRIES do
		local lane = ground(road.Position + look * along)
		if lane then
			local at: CFrame? = nil
			for side = 0, 6 do
				local p = lane + right * side
				local wheel = ground(p + right * 3.6) -- (the kerb's side: a kerb stands 0.6 high)
				local cf = CFrame.lookAt(p, p + look)
				if wheel and math.abs(wheel.Y - lane.Y) < 0.25 and free(cf) then
					at = cf
				else
					break
				end
			end
			if at then
				return at
			end
		end
	end
	return nil
end
local function bringCar(player: Player, carId: string, base: Vector3, job: string)
	local t0 = os.clock()
	while not player.Character and os.clock() - t0 < 12 do
		task.wait(0.2)
	end
	local char = player.Character
	if not char or ctx.getCar(player) or JobTravel.refusal(player) or not player.Parent then
		return
	end
	local at = JobTravel.kerb(base)
	if at then
		ctx.spawnCar(player, carId, { wait = true, at = at })
	else
		warn("[CityLegends] JobTravel: no free kerb at " .. job)
	end
end

---------------------------------------------------------------------
-- Taking a job
---------------------------------------------------------------------
function JobTravel.take(player: Player, id: string): { [string]: any }
	local job = JobRules.byId((Config :: any).Jobs, id)
	if not job or not ctx then
		return { ok = false, message = "Unknown place" }
	end
	local no = JobTravel.refusal(player)
	if no then
		return { ok = false, message = no }
	end
	local left = JobTravel.WAIT - (os.clock() - (lastAt[player] or -math.huge))
	if left > 0 then
		return { ok = false, message = string.format("The next job in %d s", math.ceil(left)) }
	end
	lastAt[player] = os.clock()
	local car = ctx.getCar(player)
	local char = player.Character
	local here = if char and char.PrimaryPart then char.PrimaryPart.Position elseif car then car:GetPivot().Position else nil
	local foot = Work.base(id, here)
	local inGame = car ~= nil or char ~= nil
	local r = Jobs.start(player, id)
	if not r.ok then
		lastAt[player] = nil
		return { ok = false, message = r.message }
	end
	if inGame and id ~= "delivery" then
		ctx.track.once(player, "Onboarding", 6) -- (as server/Jobs.lua: a delivery counts at the dispatch)
	end
	if r.base and foot then
		local profile = PlayerData.get(player) :: any
		local own = profile and profile.Selected
		if own and profile.Owned[own] then
			task.spawn(bringCar, player, own, foot.Position, id)
		end
	end
	return { ok = true, base = r.base == true, foot = foot ~= nil, at = if foot then foot.Position else nil, state = r.state }
end

function JobTravel.init(c: any)
	ctx = c
	Players.PlayerRemoving:Connect(function(player)
		lastAt[player] = nil
	end)
end

return JobTravel
