--[[
	CITY LEGENDS - server entry point
	  * builds the city
	  * spawns player cars (client-owned physics)
	  * pays passive driving income + validates "cut up" rewards
	  * XP / levels (earned with the same events as cash) + the daily gift
	  * garage purchases + saving
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local CityLayout = require(Shared:WaitForChild("CityLayout"))
local RivieraTraffic = require(Shared:WaitForChild("RivieraTraffic"))
local FirstDrive = require(Shared:WaitForChild("FirstDrive")) -- (25 Dec) a new player's first drive

local CityBuilder = require(script.Parent:WaitForChild("CityBuilder"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
-- (21 Nov, "make the loading screen load fast") start-up times in the Output: the systems (guard) and each profile
-- load (the client's menu waits on it through GetData)
local serverT0 = os.clock()
local OnFoot = require(script.Parent:WaitForChild("OnFoot"))
local Police = require(script.Parent:WaitForChild("Police"))
local Bank = require(script.Parent:WaitForChild("Bank"))
local Activities = require(script.Parent:WaitForChild("Activities"))
local Houses = require(script.Parent:WaitForChild("Houses"))
local Hotel = require(script.Parent:WaitForChild("Hotel"))
local Towers = require(script.Parent:WaitForChild("Towers"))
local Chauffeur = require(script.Parent:WaitForChild("Chauffeur"))
local Goals = require(script.Parent:WaitForChild("Goals"))
local Brands = require(script.Parent:WaitForChild("Brands"))
local CarLevels = require(script.Parent:WaitForChild("CarLevels"))
local Store = require(script.Parent:WaitForChild("Store")) -- (18 Nov) passes, products, the only ProcessReceipt
-- (24 Dec) before the map is built: a receipt that comes while nothing is set here counts as done for Roblox, paid and never given
game:GetService("MarketplaceService").ProcessReceipt = Store.processReceipt

Players.CharacterAutoLoads = false

---------------------------------------------------------------------
-- Remotes (created before the slow city build so clients can connect)
---------------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(className: string, name: string): any
	-- (one remote per name: several systems share some, like HouseFx for Houses, Realty and the
	-- Summit gate; a second one of the same name would never reach the client's listener)
	local existing = remotes:FindFirstChild(name)
	if existing and existing:IsA(className) then
		return existing
	end
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotes
	return r
end
local GetData: RemoteFunction = remote("RemoteFunction", "GetData")
local BuyCar: RemoteFunction = remote("RemoteFunction", "BuyCar")
local SpawnCar: RemoteEvent = remote("RemoteEvent", "SpawnCar")
local DespawnCar: RemoteEvent = remote("RemoteEvent", "DespawnCar")
local CutUp: RemoteEvent = remote("RemoteEvent", "CutUp")
local Crash: RemoteEvent = remote("RemoteEvent", "Crash")
local Earned: RemoteEvent = remote("RemoteEvent", "Earned")
local Progress: RemoteEvent = remote("RemoteEvent", "Progress") -- server -> client XP / level updates
local ClaimDaily: RemoteFunction = remote("RemoteFunction", "ClaimDaily")
local SaveSettings: RemoteEvent = remote("RemoteEvent", "SaveSettings") -- client -> server: speed units, gearbox
workspace:SetAttribute("DayZero", workspace:GetServerTimeNow()) -- (the day's clock starts with the server: DayCycle)
local CarSignals: RemoteEvent = remote("RemoteEvent", "CarSignals") -- client -> server: blinkers + lights, shown to everyone
local Knock: RemoteEvent = remote("RemoteEvent", "Knock") -- a prop knocked down (Knockables): passed on to everyone else
local TestDrive: RemoteFunction = remote("RemoteFunction", "TestDrive") -- a dealer car for a few minutes
remotes.Parent = ReplicatedStorage

-- (19 Nov, owner: stuck with no GUI) each system starts in its own guard: one that errors is
-- reported and the rest still start, so the remotes and handlers made after it (SpawnCar,
-- ClaimStarter, FastTravel, MenuFocus) always exist and no client waits on them forever
local guardTimes: { string } = {} -- (21 Nov) each system's start time, printed once the server is up
local breath = os.clock() -- (27 Dec) the whole start is one long run: on a slow machine Roblox stopped it half way ("Script timeout") and
-- no save ever loaded. A start that takes long pauses for one frame now and then; a quick one never does.
local function guard(name: string, fn: () -> ())
	local t0 = os.clock()
	if t0 - breath > 2.5 then
		warn(string.format("[CityLegends] slow server start: %.1f s before %s", t0 - breath, name))
		task.wait()
		breath = os.clock()
		t0 = breath
	end
	local ok, err = pcall(fn)
	if not ok then
		warn(string.format("[CityLegends] server start: %s failed: %s", name, tostring(err)))
	end
	table.insert(guardTimes, string.format("%s %.2f", name, os.clock() - t0))
end

-- the car stock market (its own remotes, MarketCall / MarketPush)
-- (31 Dec) the market and the map in the guard too: an error in one of them stopped the script before any save was loaded
guard("Market", function()
	if Config.Market.Enabled then
		require(script.Parent:WaitForChild("Market")).start(remotes)
	end
end)

local playerCars = Instance.new("Folder")
playerCars.Name = "PlayerCars"
playerCars.Parent = workspace

local RoomsNear = require(script.Parent:WaitForChild("RoomsNear"))
local cityStart = os.clock()
guard("City", CityBuilder.build)
do -- (31 Dec) the map broke half way: say Ready all the same, or every player's game waits a minute for it (Main.client)
	local city = workspace:FindFirstChild("City")
	if city and not city:GetAttribute("Ready") then
		city:SetAttribute("Ready", true)
	end
end

-- (owner, 2026-11-06) no two faces of a venue in the same place: one pass when all is built (the drives
-- come a moment after the venues)
task.delay(8, function()
	local SurfaceFix = require(script.Parent:WaitForChild("SurfaceFix"))
	for _, name in { "City", "IslandLots" } do
		local root = workspace:FindFirstChild(name)
		if root then
			SurfaceFix.run(root, { rounds = 8 })
		end
	end
	-- (27 Dec: RoomsNear.start() stood here. Measured: no shorter freezes, so it is off; without it RoomsNear.ready does nothing)
end)
print(string.format("[CityLegends] city built in %.2fs", os.clock() - cityStart))

---------------------------------------------------------------------
-- Per-player runtime state
---------------------------------------------------------------------
type Session = {
	car: Model?,
	combo: number,
	lastCut: number,
	cutTimes: { number },
	firstCuts: number?, -- (25 Dec) passes counted on a new player's first drive
	incomeCarry: number,
	xpCarry: number,
	milesCarry: number,
	cutMinute: number?,
	cutPaid: number?,
}
local sessions: { [Player]: Session } = {}

local function getSession(player: Player): Session
	local s = sessions[player]
	if not s then
		s = { car = nil, combo = 0, lastCut = 0, cutTimes = {}, incomeCarry = 0, xpCarry = 0, milesCarry = 0 }
		sessions[player] = s
	end
	return s
end

local function horizontalSpeed(part: BasePart): number
	local v = part.AssemblyLinearVelocity
	return Vector3.new(v.X, 0, v.Z).Magnitude
end

---------------------------------------------------------------------
-- XP / levels
---------------------------------------------------------------------
local function grantXp(player: Player, amount: number, source: string)
	-- (2026-11-03) the car they're driving earns its share (CarLevels: driving sources only)
	if amount > 0 then
		CarLevels.onPlayerXp(player, amount, source)
	end
	local result = PlayerData.addXp(player, amount)
	if not result then
		return
	end
	Progress:FireClient(player, {
		level = result.level,
		xp = result.xp,
		need = result.need,
		gained = math.floor(amount),
		source = source,
		levelUp = result.levels > 0,
		reward = result.reward,
	})
	if result.levels > 0 then
		PlayerData.saveSoon(player)
	end
end

---------------------------------------------------------------------
-- Car spawning
---------------------------------------------------------------------
local graph = CityLayout.buildGraph()
local spawnRng = Random.new()

local function findSpawnCFrame(): CFrame
	local candidates = {}
	for _, seg in graph.lanes do
		local mid = (seg.p0 + seg.p2) / 2
		if mid.Magnitude < 520 then
			table.insert(candidates, seg)
		end
	end
	for _ = 1, 30 do
		local seg = candidates[spawnRng:NextInteger(1, #candidates)]
		local s = spawnRng:NextNumber(30, seg.length * 0.6)
		local pos, dir = CityLayout.sample(seg, s)
		local free = true
		for _, car in playerCars:GetChildren() do
			if car:IsA("Model") and (car:GetPivot().Position - pos).Magnitude < 45 then
				free = false
				break
			end
		end
		if free then
			return CFrame.lookAt(pos, pos + dir)
		end
	end
	local seg = candidates[1]
	local pos, dir = CityLayout.sample(seg, 40)
	return CFrame.lookAt(pos, pos + dir)
end

-- the start block (Config.Spawn): its middle at ground level and the edge players start on
local function startBlock(): (Vector3, Vector3, number)
	local bi, bj = Config.Spawn.Block[1], Config.Spawn.Block[2]
	local c = Vector3.new((CityLayout.roadCoord(bi) + CityLayout.roadCoord(bi + 1)) / 2, 0, (CityLayout.roadCoord(bj) + CityLayout.roadCoord(bj + 1)) / 2)
	return c, Config.Spawn.Side, Config.City.BlockSize - Config.City.RoadWidth
end

local function carNear(pos: Vector3, range: number): boolean
	for _, car in playerCars:GetChildren() do
		if car:IsA("Model") and (car:GetPivot().Position - pos).Magnitude < range then
			return true
		end
	end
	return false
end

-- Monaco's start spots (Config.Spawn.Riviera): the outer lane of Harbour Street and the Coast Road
-- near the harbour, mid-piece (never in a junction's turn)
local rivieraSpots: { CFrame }? = nil
local function rivieraStartSpots(): { CFrame }
	if rivieraSpots then
		return rivieraSpots
	end
	local list = {}
	-- (Yangon first when it is in the place: the loop by Optima Werkz, build step 9)
	local yangon = Config.activeMap() == "Yangon"
	if Config.Spawn.Riviera and (yangon or workspace:FindFirstChild("Riviera")) then
		local g = RivieraTraffic.build()
		local near = if yangon then Config.Spawn.YangonNear else Config.Spawn.RivieraNear
		local roads = if yangon then Config.Spawn.YangonRoads else Config.Spawn.RivieraRoads
		local radius = if yangon then Config.Spawn.YangonRadius else Config.Spawn.RivieraRadius
		for _, seg in (if g then g.lanes else {}) do
			local s = seg :: any
			-- (the outer lane; a street's one lane since the streets went 1+1, 2026-11-04. Yangon v5: its roads
			-- have 2 or 3 lanes a side, so the lane graph marks the outer one, `outer`; Monaco's lanes have no mark)
			local outer = if s.outer ~= nil then s.outer == true else s.lane == 2
			if (outer or not s.route) and roads[s.road] and seg.length > 12 then
				local pos, dir = CityLayout.sample(seg, seg.length / 2)
				if Vector2.new(pos.X - near.X, pos.Z - near.Z).Magnitude < radius and math.abs(dir.Y) < 0.08 then
					table.insert(list, CFrame.lookAt(pos, pos + Vector3.new(dir.X, 0, dir.Z)))
				end
			end
		end
	end
	rivieraSpots = list
	return list
end

-- (2026-11-04) the spawn waiting on streaming for each player: a request in that time (a double tap)
-- takes over from it at the same spot, so a player never ends up with two cars and only one tracked
local spawning: { [Player]: { cf: CFrame } } = {}

-- a first car: on the street along the start block's edge, in a lane clear of other players' cars
-- (in Monaco when it is in the place)
local baseCar: ((Player) -> CFrame?)? = nil -- (1 Jan 2027, server/CriminalBase) a robber who starts at his base
local baseFoot: ((Player?) -> CFrame?)? = nil
local function startSpawnCFrame(player: Player): CFrame?
	-- (25 Dec) a new player's first drive starts on its own stretch of road (shared/FirstDrive)
	if Config.activeMap() == "Yangon" and FirstDrive.running(player) then
		for _, cf in FirstDrive.starts() do
			local free = not carNear(cf.Position, 7) -- (side by side, a lane each)
			for other, wait in spawning do -- (26 Dec: and nobody whose car is still on its way to it)
				if other ~= player and (wait.cf.Position - cf.Position).Magnitude < 7 then
					free = false
				end
			end
			if free then
				return cf
			end
		end
	end
	local own = if baseCar then baseCar(player) else nil
	if own then
		return own
	end
	-- (owner, 2026-11-04: "Make it so that player actually spawn at the garden of the casino") a first
	-- car waits on the drive in front of the casino's steps
	for _, p in (if Config.activeMap() == "Yangon" then {} else CollectionService:GetTagged("CasinoCarStart")) do
		local cf = (p :: BasePart).CFrame
		if not carNear(cf.Position, 18) then
			return cf
		end
	end
	local riv = rivieraStartSpots()
	if #riv > 0 then
		-- (every spot once, in a shuffled order; when all are taken, the least crowded one: never the
		-- old city's start block, which isn't built on Monaco or Yangon, 2026-11-14)
		local order = table.create(#riv, 0)
		for i = 1, #riv do
			order[i] = i
		end
		for i = #order, 2, -1 do
			local j = spawnRng:NextInteger(1, i)
			order[i], order[j] = order[j], order[i]
		end
		for _, i in order do
			if not carNear(riv[i].Position, 30) then
				return riv[i]
			end
		end
		for _, i in order do
			if not carNear(riv[i].Position, 12) then
				return riv[i]
			end
		end
		return riv[order[1]]
	end
	local c, side, inner = startBlock()
	local edge = c + side * (inner / 2 + Config.City.RoadWidth / 2) -- the road's centre line
	local along = side:Cross(Vector3.yAxis)
	local spots = {}
	for _, seg in graph.lanes do
		for s = 30, seg.length - 30, 12 do
			local pos, dir = CityLayout.sample(seg, s)
			local off = pos - edge
			-- on this road (the lanes on the block's side, not a crossing street), beside the block, not in a junction
			if off:Dot(side) < 0 and off:Dot(side) > -Config.City.RoadWidth / 2 and math.abs(off:Dot(along)) < inner * 0.4 and math.abs(dir:Dot(along)) > 0.9 then
				table.insert(spots, CFrame.lookAt(pos, pos + dir))
			end
		end
	end
	for _ = 1, #spots do
		local cf = spots[spawnRng:NextInteger(1, #spots)]
		if not carNear(cf.Position, 30) then
			return cf
		end
	end
	return nil
end

-- the start block's sidewalk, by the streetscape, facing the road (OnFoot: on foot with no car)
local function startFootCFrame(player: Player?): CFrame
	local own = if baseFoot then baseFoot(player) else nil
	if own then
		return own
	end
	-- the casino's garden, facing the palace
	local garden = if Config.activeMap() == "Yangon" then {} else CollectionService:GetTagged("CasinoGardenSpawn")
	if #garden > 0 then
		local cf = (garden[spawnRng:NextInteger(1, #garden)] :: BasePart).CFrame
		local pos = cf.Position + Vector3.new(0, 3.2, 0)
		return CFrame.lookAt(pos, pos - Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z))
	end
	-- Monaco: on the pavement beside a start spot, facing the road
	local riv = rivieraStartSpots()
	if #riv > 0 then
		local cf = riv[spawnRng:NextInteger(1, #riv)]
		local at = cf.Position + cf.RightVector * 13
		local ray = RaycastParams.new()
		ray.FilterType = Enum.RaycastFilterType.Include
		local map = workspace:FindFirstChild(Config.activeMap() or "Riviera") or workspace.Riviera
		local roads = map:FindFirstChild("Roads")
		ray.FilterDescendantsInstances = { roads or map }
		local hit = workspace:Raycast(at + Vector3.new(0, 20, 0), Vector3.new(0, -40, 0), ray)
		local y = if hit then hit.Position.Y else at.Y + 0.5
		local pos = Vector3.new(at.X, y + 3.2, at.Z)
		return CFrame.lookAt(pos, pos - cf.RightVector)
	end
	local c, side, inner = startBlock()
	local along = side:Cross(Vector3.yAxis)
	-- between the planters and the bench, a few studs in from the curb
	local pos = c + side * (inner / 2 - 11) - along * (inner * 0.04) + Vector3.new(0, Config.City.CurbHeight + 3.2, 0)
	return CFrame.lookAt(pos, pos + side)
end

-- a car called while on foot: on the ground right in front of you when there's room for it
local function frontSpawnCFrame(player: Player, size: Vector3): CFrame?
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if not hrp then
		return nil
	end
	local look = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
	if look.Magnitude < 0.1 then
		return nil
	end
	look = look.Unit
	local right = look:Cross(Vector3.yAxis)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = { character, playerCars }
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Exclude
	overlap.FilterDescendantsInstances = { character }
	overlap.RespectCanCollide = true
	-- the car stands across your path (side on), close first, then a little further or to a side
	for _, d in { size.X / 2 + 5, size.X / 2 + 9, Config.Spawn.FrontRange } do
		for _, sideOff in { 0, -6, 6 } do
			local at = hrp.Position + look * d + right * sideOff
			local hit = workspace:Raycast(at + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), ray)
			if hit and hit.Normal.Y > 0.9 then
				local cf = CFrame.lookAt(hit.Position, hit.Position + right)
				local blocked = workspace:GetPartBoundsInBox(cf + Vector3.new(0, size.Y / 2 + 0.6, 0), size + Vector3.new(1, 0, 1), overlap)
				if #blocked == 0 and not carNear(hit.Position, 12) then
					return cf
				end
			end
		end
	end
	return nil
end

-- one-off spawn spots for a player's next car (the hotel valet brings it round to the door)
local spawnAt: { [Player]: CFrame } = {}

-- what the gameplay modules (on foot, police, bank) get from here
local ctx = {
	remote = remote,
	getCar = function(player: Player): Model?
		local car = getSession(player).car
		return if car and car.Parent then car else nil
	end,
	grantXp = grantXp,
	playerCars = playerCars,
	-- the next car this player drives out starts here (ground level, facing the way to go)
	spawnAt = spawnAt,
	-- the start block's sidewalk (a player on foot with no car stands up there)
	startFootCFrame = startFootCFrame,
	startSpawn = startSpawnCFrame, -- (24 Dec) a free lane spot on the start street (out of the lockup: Crime)
	setSpawnAt = function(player: Player, cf: CFrame)
		spawnAt[player] = cf
	end,
	-- hands the player's car over (the hotel valet drives it away): it stops being their car
	releaseCar = function(player: Player): Model?
		local s = getSession(player)
		local car = s.car
		s.car = nil
		s.combo = 0
		return if car and car.Parent then car else nil
	end,
	-- something a goal counts happened (Goals: Legends Path, daily tasks)
	note = Goals.note,
	track = require(script.Parent:WaitForChild("Track")) :: any, -- (24 Dec) Analytics: the only door to it
	-- (2026-11-06) maybe a free part, after the daily streak, a race gold or a bank job
	dropPart = function(player: Player, source: string)
		return CarLevels.rollDrop(player, source)
	end,
	goals = Goals,
	care = nil :: any, -- (Care, set below)
	jobs = nil :: any, -- (Jobs, set below)
}
breath = os.clock() -- (the map is up: count from here)
guard("StreamAhead", function() require(script.Parent:WaitForChild("StreamAhead")).init() end) -- (2026-11-26) the road ahead of fast cars streams in first
guard("Explore", function() require(script.Parent:WaitForChild("Explore")).init() end) -- (2026-11-26) map cells visited (shared/Explore)
guard("Goals", function() Goals.init(ctx) end)
guard("CarLevels", function() CarLevels.init(ctx) end)
guard("OnFoot", function() OnFoot.init(ctx) end)
guard("Doors", function() require(script.Parent:WaitForChild("Doors")).init(ctx) end) -- (2026-11-08) scissor doors (Config.Doors)
guard("Hop", function() require(script.Parent:WaitForChild("Hop")).init(ctx) end) -- (1 Jan 2027) the big Tri-Stars' bounce key
guard("CarRadio", function() require(script.Parent:WaitForChild("CarRadio")).init(ctx) end) -- (1 Jan 2027) the radio is the car's
guard("Police", function() Police.init(ctx) end)
local Rob = require(script.Parent:WaitForChild("Rob"))
guard("Rob", function() Rob.init(ctx, Police) end) -- (26 Dec 2026) what every robbery shares: taps, bag, shutter, streak (before them all)
guard("Bank", function() Bank.init(ctx, Police) end)
guard("Activities", function() Activities.init(ctx) end)
guard("Houses", function() Houses.init(ctx) end)
guard("Realty", function() require(script.Parent:WaitForChild("Realty")).init(ctx) end) -- Legends Realty: the house catalogue
guard("HairpinHotel", function() require(script.Parent:WaitForChild("HairpinHotel")).init() end) -- the Grand Hairpin Hotel's roof terrace
-- the Summit's gate on Legends Isle (residents only)
guard("Gate", function() require(script.Parent:WaitForChild("Gate")).init(ctx) end)
guard("Hotel", function() Hotel.init(ctx) end)
guard("Chauffeur", function() Chauffeur.init(ctx) end)
-- Rider Auto: new cars are bought there only (owner, 2026-10-23)
local Dealership = require(script.Parent:WaitForChild("Dealership"))
guard("Dealership", function() Dealership.init(ctx) end)
-- drift scoring, speed traps, jumps and the leaderboard
guard("Challenges", function() require(script.Parent:WaitForChild("Challenges")).init(ctx) end)
-- (2026-11-17) GG Gaming Fest at YCC: the screens' countdown and the GG Quest's place steps (Config.GGFest)
guard("GGFest", function() require(script.Parent:WaitForChild("GGFest")).init(ctx) end)
local Customs = require(script.Parent:WaitForChild("Customs"))
guard("Customs", function() Customs.init(ctx) end)
local PlateShop = require(script.Parent:WaitForChild("PlateShop"))
guard("PlateShop", function() PlateShop.init(ctx) end) -- (2026-11-19) Myanmar number plates, the Plate Office
-- the Myanmar Gems Museum, Downtown (VIP cards, flex items, the smash-and-grab), and Legends
-- Rewards (the daily reward, gifts, the wheels; it replaced the casino, 2026-11-03)
local Luxe = require(script.Parent:WaitForChild("Luxe"))
guard("Luxe", function() Luxe.init(ctx) end)
local Rewards = require(script.Parent:WaitForChild("Rewards"))
guard("Rewards", function() Rewards.init(ctx, { Goals = Goals, Towers = Towers, Hotel = Hotel, Luxe = Luxe, CarLevels = CarLevels, PartData = require(Shared:WaitForChild("PartData")) }) end)
guard("Store", function()
	Store.init(ctx, { Rewards = Rewards, Houses = Houses, Cars = Cars, notify = function(player: Player, msg: string)
		Towers.send(player, { kind = "toast", text = msg, color = "accent" })
	end, sold = function(player: Player, id: number)
		local offers: any = require(script.Parent:WaitForChild("Offers"))
		offers.bought(player, id)
	end, wear = function(player: Player, carId: string) -- (the Launch Edition: its look on the car you are in, if it is that one)
		local car = ctx.getCar(player)
		if car and car:GetAttribute("CarId") == carId then
			Customs.applyTo(player, car, carId)
		end
	end })
end)
-- (19 Nov) the Starter Pack card at a right moment, the STORE's "!", Seen / Prompted / Bought events
guard("Offers", function() require(script.Parent:WaitForChild("Offers")).init(ctx) end)
-- (24 Nov) the new-player guide: its step, save and onboarding funnel (client/Guide.lua shows it)
guard("Guide", function() require(script.Parent:WaitForChild("Guide")).init(ctx) end)
guard("Track", function() ctx.track.init(ctx) end)
guard("GemShowcase", function() require(script.Parent:WaitForChild("GemShowcase")).init(ctx, Police, Luxe) end)

local function despawn(player: Player)
	local s = getSession(player)
	if s.car then
		s.car:Destroy()
		s.car = nil
	end
	s.combo = 0
end

Players.PlayerRemoving:Connect(function(player)
	spawning[player] = nil
end)

-- opts.stolen: a car taken from a garage (Parking): not theirs, never saved or selected;
-- opts.test: a dealer test drive (not theirs either, for Config.Dealership.TestSeconds);
-- opts.at: where it starts (ground level, facing the way out);
-- opts.wait (1 Jan 2027): out of the prison on foot: it stands there empty, he walks to it and gets in himself (server/Jail.lua)
-- opts.job / opts.look (19 Nov): a job vehicle (server/Jobs.lua): its job id and its livery (a Customs look)
local function spawnFor(player: Player, carId: string, opts: { stolen: boolean?, test: boolean?, at: CFrame?, job: string?, look: any?, wait: boolean? }?)
	local profile = PlayerData.get(player)
	local stolen = opts and opts.stolen
	local test = opts and opts.test
	if not profile or not (profile.Owned[carId] or ((stolen or test) and Cars.ById[carId])) then
		return
	end
	if player:GetAttribute("Lockup") then
		return -- (24 Dec) no car in the lockup (server/Crime.lua)
	end
	if player:GetAttribute("Rope") or player:GetAttribute("InBlackout") or player:GetAttribute("InTrolley") then
		return -- (30 Dec) on the rope of the Sedona Drop (server/SedonaDrop.lua)
	end
	if ctx.holdCar and ctx.holdCar(player, opts) then
		return -- (27 Dec) out of the prison without a first car: he picks it now (server/Round.lua)
	end
	if player:GetAttribute("Loot") and player.Character then
		-- (26 Dec) with the bag on foot a car comes out right here or not at all: it was a free ride out of the bank
		local here = Rob.rootOf(player)
		local near = if opts and opts.at then here and (opts.at.Position - here.Position).Magnitude < 150 else frontSpawnCFrame(player, Vector3.new(7, 5, 17))
		if Rob.trapped(player) or not near then
			Rob.tell(player, { kind = "noroom" })
			return
		end
	end
	if not stolen and not test then
		profile.Selected = carId
	end
	if opts and opts.at then
		spawnAt[player] = opts.at
	end
	-- swapping cars while driving: the new one comes out where the old one was
	local oldCar = getSession(player).car
	local swapCF: CFrame? = nil
	if oldCar and oldCar.Parent and not player.Character then
		local at = oldCar:GetPivot()
		local ray = RaycastParams.new()
		ray.FilterType = Enum.RaycastFilterType.Exclude
		ray.FilterDescendantsInstances = { playerCars }
		local hit = workspace:Raycast(at.Position + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), ray)
		local look = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
		if hit and look.Magnitude > 0.1 then
			swapCF = CFrame.lookAt(hit.Position, hit.Position + look.Unit)
		end
	end
	despawn(player)
	local onFoot = player.Character ~= nil
	local waits = onFoot and opts ~= nil and opts.wait == true

	local spec = Cars.get(carId)
	local model = CarBuilder.build(spec, { interior = true, lights = true, anchored = false })
	PlateShop.applyTo(player, model, carId, opts) -- (2026-11-19) its Myanmar number plate
	Customs.applyTo(player, model, carId) -- the car's Optima Werkz look (an event plate goes over it)
	if opts and opts.job then
		Customs.setOn(model, opts.look or {})
		model:SetAttribute("JobCar", opts.job)
		PlateShop.applyJob(model, opts.job, player:GetAttribute("Callsign")) -- (taxis / YBS: red hire plates)
	end
	if not stolen and not test then
		CarLevels.applyTo(player, model, carId) -- its performance parts (Driving drives them)
	end
	model.Name = player.Name
	model:SetAttribute("Owner", player.UserId)
	model:SetAttribute("Electric", spec.Electric == true)
	if stolen then
		model:SetAttribute("Stolen", true)
	end
	if test then
		-- (server time, so the client's countdown matches)
		model:SetAttribute("TestEnds", workspace:GetServerTimeNow() + Config.Dealership.TestSeconds)
	end

	if ctx.care then
		ctx.care.applyTo(player, model, carId)
	end

	local root = model.PrimaryPart :: BasePart
	local att = Instance.new("Attachment")
	att.Name = "DriveAttachment"
	att.Parent = root

	-- Velocity is controlled in the ground plane only, so gravity still works
	local lv = Instance.new("LinearVelocity")
	lv.Name = "Drive"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.PrimaryTangentAxis = Vector3.xAxis
	lv.SecondaryTangentAxis = Vector3.zAxis
	lv.PlaneVelocity = Vector2.zero
	lv.MaxForce = 1e6
	lv.Parent = root

	local ao = Instance.new("AlignOrientation")
	ao.Name = "Steer"
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.MaxTorque = 1e9
	ao.MaxAngularVelocity = 40
	ao.Responsiveness = 60
	ao.Parent = root

	-- (a house's "Drive" prompt and the hotel valet ask for their own spot; on foot: in front of
	-- you; otherwise the street by the start block)
	local h = model:GetAttribute("Height") :: number
	local earlier = spawning[player]
	local spawnCF = spawnAt[player] or (if earlier then earlier.cf else nil) or swapCF or (if onFoot then frontSpawnCFrame(player, Vector3.new(model:GetExtentsSize().X, h, model:GetExtentsSize().Z)) else nil) or startSpawnCFrame(player) or findSpawnCFrame()
	spawnAt[player] = nil
	local mine = { cf = spawnCF }
	spawning[player] = mine
	if not waits then -- a car from the garage: straight in, off your feet
		OnFoot.removeCharacter(player)
	end
	-- (streaming: the ground there reaches the player's game before the car does)
	RoomsNear.ready(spawnCF.Position)
	pcall(function()
		player:RequestStreamAroundAsync(spawnCF.Position, 6)
	end)
	if spawning[player] ~= mine or waits and player:GetAttribute("Lockup") then
		if spawning[player] == mine then
			spawning[player] = nil
		end
		model:Destroy() -- (a newer request took over, or the player left)
		return
	end
	spawning[player] = nil
	-- (owner, 2026-11-21: "u cant see other people car when they spawn outside of ur render distance") Persistent:
	-- every player's car reaches every client whole and stays, wherever it is (was Atomic: streamed out past the
	-- streaming radius, so far cars and their headlights vanished); one car per player keeps it cheap
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model:PivotTo(spawnCF + Vector3.new(0, h / 2 + 0.3, 0))
	ao.CFrame = spawnCF.Rotation
	-- a big car reaches clients in pieces: they wait for this many before putting the body on
	model:SetAttribute("Pieces", #model:GetDescendants())
	-- (2026-11-04) when it came out: the client gets straight in (it can't always ask: a test drive
	-- ends on the server's clock)
	-- (a car that waits has no such time: nobody is put in it)
	if waits then
		model:SetAttribute("Parked", true)
	else
		model:SetAttribute("SpawnedAt", workspace:GetServerTimeNow())
	end
	model.Parent = playerCars

	lv.MaxForce = root.AssemblyMass * 400
	if not waits then
		root:SetNetworkOwner(player)
		player.ReplicationFocus = root
	end
	getSession(player).car = model
end

---------------------------------------------------------------------
-- Remotes
---------------------------------------------------------------------
print(string.format("[CityLegends] server: GetData answers from %.2fs", os.clock() - serverT0))
GetData.OnServerInvoke = function(player: Player)
	local timeout = os.clock() + 60 -- (a load waits for the last server's lock and tries again; a failed one kicks)
	while not PlayerData.get(player) and player.Parent and os.clock() < timeout do
		task.wait(0.1)
	end
	if game:GetService("RunService"):IsStudio() and player:GetAttribute("TestNewPlayer") then
		local profile = PlayerData.get(player)
		if profile then
			profile.Claimed = false -- (Studio only: shows the claim screen again)
		end
		player:SetAttribute("TestNewPlayer", nil)
	end
	local snap = PlayerData.snapshot(player) :: any
	if snap then
		local day, readyIn = Goals.streak(player)
		snap.DailyIn = readyIn
		snap.StreakDay = day
	end
	return snap
end

-- the daily streak (it replaced the flat daily gift, 2026-10-30): Goals pays it
ClaimDaily.OnServerInvoke = function(player: Player)
	return Goals.claimStreak(player)
end

-- (the dealer menu, 2026-10-31: `colour` is a Config.Customs.Palette index picked before buying;
-- the new car gets it as its Customs paint. `buying` stops a second charge from a spam click)
local buying: { [Player]: boolean } = {}
Players.PlayerRemoving:Connect(function(player)
	buying[player] = nil
end)
BuyCar.OnServerInvoke = function(player: Player, carId: any, colour: any)
	if type(carId) ~= "string" or not Cars.ById[carId] then
		return { ok = false, message = "Unknown car" }
	end
	if buying[player] or require(script.Parent:WaitForChild("Crates")).saving(player) then
		return { ok = false, message = "One moment..." }
	end
	local profile = PlayerData.get(player)
	if not profile then
		return { ok = false, message = "Profile not loaded" }
	end
	if profile.Owned[carId] then
		return { ok = true, message = "Already owned", data = PlayerData.snapshot(player) }
	end
	local spec = Cars.ById[carId]
	if not Cars.forSale(carId) then
		return { ok = false, message = "Not for sale" }
	end
	-- (owner, 19 Nov 2026) an Import-only car is never sold for cash: crates only
	if Cars.isImport(carId) then
		return { ok = false, message = "Import only: from crates" }
	end
	if require(script.Parent:WaitForChild("Crates")).isWaiting(profile, carId) then
		return { ok = false, message = "This car already waits for you at the airport" }
	end
	-- (19 Nov, owner: the HUD's DEALER button opens the dealer from anywhere) bought anywhere now;
	-- the server still checks the car, the level, the price and the cash
	-- (2026-11-03) cars cost money only; class X also needs a player level (CarStats.requiredLevel)
	local need = CarStats.requiredLevel(carId)
	if (profile.Level or 1) < need then
		return { ok = false, message = "Class X opens at level " .. need }
	end
	-- the brand discount for this brand's level-50 cars (CarLevels)
	local price = CarLevels.priceFor(player, carId)
	if profile.Cash < price then
		return { ok = false, message = "Not enough cash" }
	end
	buying[player] = true
	PlayerData.addCash(player, -price, "Shop", "Car/" .. carId)
	profile.Owned[carId] = true
	ctx.care.onBought(player, carId)
	local swatch = if type(colour) == "number" then Config.Customs.Palette[math.floor(colour)] else nil
	if swatch then
		local all = profile.Customs
		if type(all) ~= "table" then
			all = {}
			profile.Customs = all
		end
		local look = if type(all[carId]) == "table" then all[carId] else {}
		look.paint = { swatch[2], swatch[3], swatch[4] }
		all[carId] = look
	end
	buying[player] = nil
	PlayerData.saveSoon(player)
	return { ok = true, message = "Purchased " .. spec.Name, price = price, data = PlayerData.snapshot(player) }
end

-- a test drive at Rider Auto (owner, 2026-10-30): a dealer car you don't own, once each per
-- visit, out of the drive-out bay
local tested: { [Player]: { [string]: boolean } } = {}
local lastTest: { [Player]: number } = {}
-- where a test from afar started: your own car comes back there
local testHome: { [Player]: CFrame? } = {}
-- a test car beside you (19 Nov): on the ground under your car, in front of you on foot, else on
-- the nearest lane of the map
local function testSpot(player: Player): CFrame?
	local car = getSession(player).car
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if car and car.Parent and not player.Character then
		local at = car:GetPivot()
		local ray = RaycastParams.new()
		ray.FilterType = Enum.RaycastFilterType.Exclude
		ray.FilterDescendantsInstances = { playerCars }
		local hit = workspace:Raycast(at.Position + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), ray)
		local look = Vector3.new(at.LookVector.X, 0, at.LookVector.Z)
		if hit and look.Magnitude > 0.1 then
			return CFrame.lookAt(hit.Position, hit.Position + look.Unit)
		end
	end
	local front = frontSpawnCFrame(player, Vector3.new(8, 5, 18))
	if front then
		return front
	end
	local pos = if hrp then hrp.Position elseif car and car.Parent then car:GetPivot().Position else nil
	if pos and Config.activeMap() then
		local ok, cf = pcall(RivieraTraffic.nearestCFrame, pos)
		if ok and cf then
			return cf
		end
	end
	return nil
end
TestDrive.OnServerInvoke = function(player: Player, carId: any)
	if type(carId) ~= "string" or not Cars.ById[carId] then
		return { ok = false, message = "Unknown car" }
	end
	local profile = PlayerData.get(player)
	if not profile then
		return { ok = false, message = "Profile not loaded" }
	end
	if profile.Owned[carId] then
		return { ok = false, message = "You own it: drive it" }
	end
	if player:GetAttribute("Lockup") then
		return { ok = false, message = "You're in the lockup" }
	end
	if not Cars.forSale(carId) then
		return { ok = false, message = "Not for sale" }
	end
	-- (19 Nov) from anywhere (the HUD's DEALER button): at the dealership out of the drive-out bay,
	-- elsewhere beside you (where your car is, in front of you on foot, else the nearest road);
	-- at the end your own car comes back there (testHome)
	local atDealer = Dealership.near(player, ctx.getCar)
	if not atDealer and ctx.isBusy and ctx.isBusy(player) or ctx.onCarJob and ctx.onCarJob(player) then
		return { ok = false, message = "Finish your race or job first" }
	end
	if player:GetAttribute("Loot") then
		return { ok = false, message = "Not while you carry the loot" }
	end
	local done = tested[player] or {}
	tested[player] = done
	if done[carId] then
		return { ok = false, message = "You've test driven this one already: buy it to keep it" }
	end
	if lastTest[player] and os.clock() - lastTest[player] < Config.Dealership.TestCooldown then
		return { ok = false, message = "One test drive at a time" }
	end
	done[carId] = true
	lastTest[player] = os.clock()
	local at = if atDealer then Dealership.doorSpot(player, ctx.getCar) else testSpot(player)
	local car = getSession(player).car
	if not atDealer and not (car and car:GetAttribute("TestEnds")) then
		testHome[player] = at
	elseif atDealer then
		testHome[player] = nil
	end
	spawnFor(player, carId, { test = true, at = at })
	return { ok = true, seconds = Config.Dealership.TestSeconds }
end
Players.PlayerRemoving:Connect(function(player)
	tested[player] = nil
	lastTest[player] = nil
	testHome[player] = nil
end)

-- the luxury towers' garages: parked cars to steal, paid VIP bays (after spawnFor, which a theft uses)
ctx.spawnCar = spawnFor
ctx.despawn = despawn
-- (2026-11-07) trailers
ctx.isRacing = Activities.isRacing
local Trailers = require(script.Parent:WaitForChild("Trailers"))
ctx.isTowing = Trailers.isTowing
-- (26 Dec 2026) car jobs: find, open and drive off the car from the message (Config.CarJobs)
local CarJobs = require(script.Parent:WaitForChild("CarJobs"))
ctx.isBusy = Activities.isBusy -- (Jobs pays deliverers by it: a car job is no delivery)
ctx.onCarJob = CarJobs.busy -- (no fast travel, trip home or test drive meanwhile)
guard("Trailers", function() Trailers.init(ctx) end)
-- (2026-11-18) jobs with ranks and paychecks (the Job Center); Activities' delivery reports to it
local Jobs = require(script.Parent:WaitForChild("Jobs"))
ctx.jobs = Jobs
guard("Jobs", function() Jobs.init(ctx) end)
-- (2026-11-07) mileage, wear, fuel, the service book
local Care = require(script.Parent:WaitForChild("Care"))
ctx.care = Care
guard("Care", function() Care.init(ctx) end)
guard("Places", function() require(script.Parent:WaitForChild("Places")).init(ctx, require(script.Parent:WaitForChild("Luxe"))) end) -- (1 Jan 2027) the shop fronts of the malls
guard("Parking", function() require(script.Parent:WaitForChild("Parking")).init(ctx, Police, Towers) end)
guard("Crime", function() require(script.Parent:WaitForChild("Crime")).init(ctx, Police) end) -- (24 Dec) cops and robbers: arrests, the lockup, street ATMs
guard("CarJobs", function() CarJobs.init(ctx, Police) end)
guard("Guns", function() require(script.Parent:WaitForChild("Guns")).init(ctx, Police) end) -- (26 Dec 2026) the two guns, Config.Guns
guard("Doing", function() require(script.Parent:WaitForChild("Doing")).init() end) -- (1 Jan 2027) what somebody's hands do, for the others' screens
guard("Punch", function() require(script.Parent:WaitForChild("Punch")).init(ctx) end) -- (27 Dec 2026) the fist, Config.Punch
guard("Trolley", function() require(script.Parent:WaitForChild("Trolley")).init(ctx, Police) end) -- (1 Jan 2027) the CB Bank in The Central, Config.Robberies.Trolley
guard("SedonaDrop", function() require(script.Parent:WaitForChild("SedonaDrop")).init(ctx, Police) end) -- (30 Dec 2026) the robbery on the front of the Sedona, Config.Robberies.Sedona
guard("CashTruck", function() require(script.Parent:WaitForChild("CashTruck")).init(ctx, Police) end) -- (26 Dec 2026) Config.Robberies.Truck
guard("Round", function() require(script.Parent:WaitForChild("Round")).init(ctx) end) -- (27 Dec 2026) the side picked at the start, Config.SideStart
guard("CriminalBase", function() -- (1 Jan 2027) the robbers' own warehouse, shared/BaseData.On
	local Base = require(script.Parent:WaitForChild("CriminalBase"))
	Base.init(ctx)
	baseCar, baseFoot = Base.carStart, Base.footStart
end)
guard("PlayerDots", function() require(script.Parent:WaitForChild("PlayerDots")).init(ctx) end) -- (27 Dec 2026) every player on both maps, Config.PlayerDots
guard("NightMarket", function() require(script.Parent:WaitForChild("NightMarket")).init(ctx) end) -- (24 Dec) the dealer's Night Market: 4 things, new every 3 hours
guard("Crates", function() require(script.Parent:WaitForChild("Crates")).init(ctx) end) -- (24 Dec) import crates for cash, the airport pick-up
task.defer(function() guard("VenueLooks", function() require(script.Parent:WaitForChild("VenueLooks")).apply() end) end) -- (2026-11-21) real places' colours on the venues beside them

-- (24 Dec audit) one car a second at most: each one is built whole and sent to everybody. A quick second pick still
-- comes (the last one wins)
local lastSpawn: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
local spawnDue: { [Player]: string } = setmetatable({}, { __mode = "k" }) :: any
SpawnCar.OnServerEvent:Connect(function(player: Player, carId: any)
	if type(carId) ~= "string" then
		return
	end
	if spawnDue[player] then
		spawnDue[player] = carId
		return
	end
	local left = 1 - (os.clock() - (lastSpawn[player] or -1))
	if left > 0 then
		spawnDue[player] = carId
		task.wait(left)
		carId = spawnDue[player]
		spawnDue[player] = nil
		if not player.Parent then
			return
		end
	end
	lastSpawn[player] = os.clock()
	if ctx.jobs and ctx.jobs.firstDrive and ctx.jobs.firstDrive(player, carId) then
		return -- (26 Dec) the first drive of a visit starts at the job's base, in its car
	end
	spawnFor(player, carId)
end)

-- the driver's blinkers and lights go on their car as attributes, so every player sees them
local steerSentAt: { [Player]: number } = {}
local engSentAt: { [Player]: number } = {}
CarSignals.OnServerEvent:Connect(function(player: Player, raw: any)
	local car = getSession(player).car
	if not car or not car.Parent or type(raw) ~= "table" then
		return
	end
	if raw.blinker == "" or raw.blinker == "L" or raw.blinker == "R" or raw.blinker == "H" then
		car:SetAttribute("Blinker", raw.blinker)
	end
	if type(raw.lights) == "boolean" then
		car:SetAttribute("Lights", raw.lights)
	end
	-- (2026-11-07) the new models' beam (CarLamps)
	if raw.beam == "off" or raw.beam == "drl" or raw.beam == "low" or raw.beam == "high" then
		car:SetAttribute("Beam", raw.beam)
	end
	-- (2026-11-07) a towing car's brake and reverse: the trailer's lamps show them
	if type(raw.brake) == "boolean" then
		car:SetAttribute("Brake", raw.brake)
	end
	if type(raw.rev) == "boolean" then
		car:SetAttribute("Rev", raw.rev)
	end
	-- (2026-11-03) tyre smoke for the other players: 0 / 1 / 2
	if raw.smoke == 0 or raw.smoke == 1 or raw.smoke == 2 then
		car:SetAttribute("Smoke", raw.smoke)
	end
	-- (2026-11-08) the steering, so the other players see the front wheels turn (tenths, a few a second at most)
	local st = raw.steer
	if type(st) == "number" and st == st then
		local now = os.clock()
		local last = steerSentAt[player] or 0
		if now - last >= 0.1 then
			steerSentAt[player] = now
			car:SetAttribute("Steer", math.clamp(math.floor(st * 10 + 0.5) / 10, -1, 1))
		end
	end
	-- (2026-11-09) the engine's revs (0..1.1 of the redline), throttle, gear and on / off, so the other
	-- players hear the car (rounded, a few a second at most)
	local eng = raw.eng
	if type(eng) == "table" then
		local r, t, g, on = eng[1], eng[2], eng[3], eng[4]
		local now = os.clock()
		if type(r) == "number" and math.abs(r) < 10 and type(t) == "number" and math.abs(t) < 10 and type(g) == "number" and math.abs(g) < 20 and type(on) == "boolean" and now - (engSentAt[player] or 0) >= 0.1 then
			engSentAt[player] = now
			car:SetAttribute("EngRpm", math.floor(math.clamp(r, 0, 1.1) * 40 + 0.5) / 40)
			car:SetAttribute("EngThr", math.floor(math.clamp(t, 0, 1) * 4 + 0.5) / 4)
			car:SetAttribute("EngGear", math.clamp(math.floor(g + 0.5), -1, 10))
			car:SetAttribute("EngOn", on)
		end
	end
end)
Players.PlayerRemoving:Connect(function(player: Player)
	steerSentAt[player] = nil
	engSentAt[player] = nil
end)

-- a street light, tree or traffic pole knocked down: the other games drop it too (only from a
-- player whose car is right there, a few a second at most)
local lastKnock: { [Player]: { number } } = {}
Knock.OnServerEvent:Connect(function(player: Player, id: any, dir: any, speed: any)
	if type(id) ~= "string" or #id > 40 or typeof(dir) ~= "Vector3" or dir.Magnitude < 1 or dir.Magnitude ~= dir.Magnitude or type(speed) ~= "number" then
		return
	end
	local car = getSession(player).car
	local x, y, z = string.match(id, "^(-?%d+),(-?%d+),(-?%d+)$")
	if not (car and car.Parent and x) then
		return
	end
	if (car:GetPivot().Position - Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number)).Magnitude > 60 then
		return
	end
	local now = os.clock()
	local recent = lastKnock[player] or {}
	while recent[1] and now - recent[1] > 1 do
		table.remove(recent, 1)
	end
	if #recent >= 6 then
		return
	end
	table.insert(recent, now)
	lastKnock[player] = recent
	for _, other in Players:GetPlayers() do
		if other ~= player then
			Knock:FireClient(other, id, dir.Unit * math.min(dir.Magnitude, 400), math.clamp(speed, 0, 400))
		end
	end
end)
Players.PlayerRemoving:Connect(function(player)
	lastKnock[player] = nil
end)

SaveSettings.OnServerEvent:Connect(function(player: Player, raw: any)
	PlayerData.setSettings(player, raw) -- kept with the profile, saved with it
end)

---------------------------------------------------------------------
-- The main menu (2026-11-02): the first car, fast travel
---------------------------------------------------------------------
local TravelSpots = require(Shared:WaitForChild("TravelSpots"))
local ClaimStarter: RemoteFunction = remote("RemoteFunction", "ClaimStarter")
local FastTravel: RemoteFunction = remote("RemoteFunction", "FastTravel")

-- a new player picks 1 of the 3 starter cars, once: it becomes their only car
local claiming: { [Player]: boolean } = {}
ClaimStarter.OnServerInvoke = function(player: Player, carId: any)
	local profile = PlayerData.get(player)
	if not profile or type(carId) ~= "string" then
		return { ok = false, message = "Try again" }
	end
	local pick = nil
	for _, c in Config.Menu.StarterChoices do
		-- (a car still waiting for its model is offered as its stand-in)
		local offered = if Cars.forSale(c.id) or not c.fallback then c.id else c.fallback
		if offered == carId then
			pick = c
		end
	end
	if not pick or not Cars.ById[carId] then
		return { ok = false, message = "Pick one of the three" }
	end
	-- (18 Nov) the Robux Starter Pack's car: one more pick of the three, one you don't own yet
	local rd = if profile.Claimed and profile.Loaded then Rewards.data(profile) else nil
	local packPick = rd ~= nil and rd.StarterPick == true
	if packPick and require(script.Parent:WaitForChild("Crates")).saving(player) then
		return { ok = false, message = "One moment..." }
	end
	if packPick and (profile.Owned[carId] or require(script.Parent:WaitForChild("Crates")).isWaiting(profile, carId)) then
		return { ok = false, message = "You own that one: pick another" }
	end
	if profile.Claimed and not packPick and profile.Owned[carId] then
		return { ok = true, data = PlayerData.snapshot(player) } -- (26 Dec: the answer to the first tap got lost: on you go)
	end
	if (profile.Claimed and not packPick) or claiming[player] then
		return { ok = false, message = "Your first car is already claimed" }
	end
	claiming[player] = true
	if packPick then
		profile.Owned[carId] = true
		profile.Selected = carId
		rd.StarterPick = false
		player:SetAttribute("StarterPick", false)
		claiming[player] = nil
		PlayerData.saveSoon(player)
		return { ok = true, data = PlayerData.snapshot(player) }
	end
	-- (a new profile holds only the default starter: swap it for the one picked)
	if carId ~= Cars.StarterId then
		local others = 0
		for id in profile.Owned do
			if id ~= Cars.StarterId then
				others += 1
			end
		end
		if others == 0 then
			profile.Owned[Cars.StarterId] = nil
		end
	end
	profile.Owned[carId] = true
	profile.Selected = carId
	profile.Claimed = true
	player:SetAttribute("PickCar", nil)
	claiming[player] = nil
	ctx.track.once(player, "Onboarding", 3)
	ctx.track.once(player, "Levels", 1)
	ctx.track.cash(player, Config.Economy.StartingCash, profile.Cash, "Onboarding", "Starting cash")
	PlayerData.saveSoon(player)
	return { ok = true, data = PlayerData.snapshot(player) }
end

-- fast travel from the world map: only home (1 Jan 2027, owner: "u shouldnt make almost everything fast travelable"), and a robbery's NEXT
-- (rob). Everywhere else you drive: the map draws the way
local JobTravel = require(script.Parent:WaitForChild("JobTravel"))
guard("JobTravel", function() JobTravel.init(ctx) end)
local lastTravel: { [Player]: number } = {}
local function travel(player: Player, spotId: string, rob: { Vector3 }?): any -- (rob = the place Rob.jump gave)
	if not rob and ((player:GetAttribute("Wanted") :: number?) or 0) > 0 then
		return { ok = false, message = "Lose the police first" }
	end
	if player:GetAttribute("Lockup") then
		return { ok = false, message = "You're in the lockup" }
	end
	if player:GetAttribute("Loot") then
		return { ok = false, message = "Not while you carry the loot" }
	end
	if Activities.isBusy(player) or CarJobs.busy(player) then
		return { ok = false, message = "Finish your race or job first" }
	end
	if not rob then
		if player:GetAttribute("Rope") or player:GetAttribute("InBlackout") or player:GetAttribute("InTrolley") then
			return { ok = false, message = "Not during a robbery" }
		elseif player:GetAttribute("WorkJob") or player:GetAttribute("Officer") then
			return { ok = false, message = "Finish your race or job first" }
		end
		-- (tests in Studio may still jump to any place: workspace attribute TravelAnywhere)
		if spotId ~= "home" and not (game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TravelAnywhere") and TravelSpots.get(spotId)) then
			return { ok = false, message = "Drive there: set a route" }
		end
	end
	local wait = Config.Menu.FastTravelCooldown - (os.clock() - (lastTravel[player] or -1e9))
	if wait > 0 and not rob then
		return { ok = false, message = string.format("Fast travel again in %d s", math.ceil(wait)) }
	end
	local car = getSession(player).car
	local inCar = car ~= nil and car.Parent ~= nil and player.Character == nil
	local cf: CFrame? = nil
	if rob then
		if not inCar then
			return { ok = false, message = "Get in your car first" }
		end
		local at = rob[1]
		for _ = 1, 3 do -- (a car still stands there: 24 studs further back)
			if carNear(at, 18) then
				at -= rob[2] * 24
			end
		end
		cf = CFrame.lookAt(at, at + rob[2])
	elseif spotId == "home" then
		local drive, door = Houses.homeSpot(player)
		cf = if inCar then drive else door
		if not cf then
			return { ok = false, message = "Place a house first (Menu > Houses)" }
		end
	else
		local spot = TravelSpots.get(spotId)
		cf = spot and spot.cf
	end
	if not cf then
		return { ok = false, message = "Unknown place" }
	end
	if not rob then
		lastTravel[player] = os.clock()
	end
	-- the ground there reaches the player's game first
	RoomsNear.ready(cf.Position)
	-- (1 Jan 2027) not waited for: the game there looks for the ground itself before it moves anybody (Main.client, settle)
	task.spawn(pcall, player.RequestStreamAroundAsync, player, cf.Position, 8)
	if rob and (player.Character or player:GetAttribute("Lockup") or player:GetAttribute("Loot")) then
		return { ok = false, message = "Drive there this time" } -- (he got out, or was caught, while the streets came)
	end
	-- no car and not on foot (the start screen): their car comes out there
	local spawn = not inCar and player.Character == nil
	if spawn then
		spawnAt[player] = cf
	end
	return { ok = true, cf = cf, inCar = inCar, spawn = spawn }
end
FastTravel.OnServerInvoke = function(player: Player, spotId: any)
	if type(spotId) ~= "string" or #spotId > 40 then
		return { ok = false, message = "Unknown place" }
	end
	-- (1 Jan 2027) "job:cafe": taking a job takes you to its place (server/JobTravel.lua)
	local job = string.match(spotId, "^job:(%w+)$")
	if job then
		return JobTravel.take(player, job)
	end
	-- (27 Dec) NEXT on a robbery's pay card: "rob:bank"; "near:bank" = the card is up, the ground there may start to come
	local how, robId = string.match(spotId, "^(%l+):(%w+)$")
	local rob = if how == "rob" or how == "near" then Rob.jump(player, robId :: string, how == "rob") else nil
	if how and not rob then
		return { ok = false, message = "Drive there this time" }
	end
	if rob and how == "near" then
		RoomsNear.ready(rob[1])
		pcall(function()
			player:RequestStreamAroundAsync(rob[1], 8)
		end)
		return { ok = true }
	end
	local answer = travel(player, spotId, rob)
	if rob and not answer.ok then
		Rob.jumpBack(player) -- (31 Dec: a refused NEXT was used up)
	end
	return answer
end
Players.PlayerRemoving:Connect(function(player)
	lastTravel[player] = nil
	claiming[player] = nil
end)

DespawnCar.OnServerEvent:Connect(function(player: Player)
	despawn(player)
end)

Crash.OnServerEvent:Connect(function(player: Player)
	-- (28 Dec, owner: "remove losing money when crashing") the combo and the job's pay stay too
	Rob.hit(player)
end)

local E = Config.Economy
local CUT_MINUTE = 8000
-- (24 Dec) and this much an hour in full, then a tenth. A grinder makes about 27,000 an hour from cut-ups and 124,000 from
-- everything. Before 2x Cash and VIP, so they never bring it closer; by UserId: a rejoin doesn't start the hour again
local CUT_HOUR = 200000
local cutHours = require(Shared:WaitForChild("HourCap")).new(CUT_HOUR)
CutUp.OnServerEvent:Connect(function(player: Player, info: any)
	if type(info) ~= "table" then
		return
	end
	local s = getSession(player)
	local car = s.car
	if not car or not car.PrimaryPart then
		return
	end
	local now = os.clock()
	-- (25 Dec: the second car of a THREAD THE NEEDLE goes by at the same moment as the first, and was always thrown away here)
	if now - s.lastCut < E.CutCooldown and (info.thread ~= true or now - (s.lastThread or 0) < 0.5) then
		return
	end
	-- no more than 30 cuts in 10 seconds
	local recent = {}
	for _, t in s.cutTimes do
		if now - t < 10 then
			table.insert(recent, t)
		end
	end
	if #recent >= 30 then
		s.cutTimes = recent
		return
	end
	table.insert(recent, now)
	s.cutTimes = recent

	local spec = CarStats.tunedSpec(car:GetAttribute("CarId") :: string, CarStats.decodeParts(car:GetAttribute("Parts")))
	local mph = math.min(Config.spsToMph(horizontalSpeed(car.PrimaryPart)), spec.TopSpeed * 1.2) -- (nitro boosts past the top speed)
	-- (25 Dec) the first drive: they count from the first seconds, and pay more
	s.firstCuts = (s.firstCuts or 0) + 1
	local first = FirstDrive.running(player) and s.firstCuts <= FirstDrive.CUTS
	-- a little slack for replication lag (the first drive's THREAD comes in slow motion: a third of the speed)
	if mph < (if first then FirstDrive.CUT_MPH * 0.25 else E.CutMinMph * 0.8) then
		return
	end

	local closeness = math.clamp(tonumber(info.closeness) or 0, 0, 1)
	local oncoming = info.oncoming == true
	local thread = info.thread == true

	if now - s.lastCut <= E.ComboWindow then
		s.combo = math.min(s.combo + 1, E.ComboMax)
	else
		s.combo = 1
	end
	s.lastCut = now
	if thread then
		s.lastThread = now
	end

	local speedFactor = math.clamp(mph / 100, 0.6, 2.6)
	local comboFactor = 1 + E.ComboStep * (s.combo - 1)
	local amount = E.CutBase * (0.6 + 0.8 * closeness) * speedFactor * comboFactor
	if oncoming then
		amount *= E.OncomingBonus
	end
	if thread then
		amount *= E.ThreadBonus
	end
	if first then
		amount *= FirstDrive.CUT_PAY
	end
	if car:GetAttribute("TestEnds") then
		amount *= Config.Dealership.TestPay -- (a test drive pays less)
	end
	-- (24 Dec audit) the traffic is on each player's own device, so the server can't check a pass. A minute's cut-ups pay
	-- CUT_MINUTE in full (a very good minute is about 6,000), after that a tenth: a cheater gains next to nothing
	if not s.cutMinute or now - s.cutMinute > 60 then
		s.cutMinute, s.cutPaid = now, 0
	end
	amount = math.min(amount, math.max(amount * 0.1, CUT_MINUTE - (s.cutPaid or 0)))
	s.cutPaid = (s.cutPaid or 0) + amount
	amount = cutHours:take(player.UserId, amount, now)
	local xpBase = if first then amount / FirstDrive.CUT_PAY else amount -- (XP from the cut itself: the passes multiply cash only)
	amount = math.floor(amount * Store.earnMult(player, "cut")) -- (2x Cash, VIP, Premium)
	PlayerData.addCash(player, amount, "Gameplay", "Cut-up")

	local label = if thread then "THREAD THE NEEDLE" elseif oncoming then "ONCOMING CUT" elseif closeness > 0.75 then "INSANE CUT" elseif closeness > 0.4 then "CLOSE CUT" else "CUT UP"
	Earned:FireClient(player, { amount = amount, combo = s.combo, kind = "cut", label = label })
	ctx.note(player, "cuts", 1)
	CarJobs.pass(player)
	ctx.note(player, "combo", s.combo)
	Brands.add(player, car:GetAttribute("CarId") :: string, Config.Brands.XpPerCut)

	local P = Config.Progression
	grantXp(player, math.clamp(math.floor(xpBase * P.CutXpPerCash + 0.5), 1, P.CutXpMax), "cut")
end)

---------------------------------------------------------------------
-- Passive driving income
---------------------------------------------------------------------
local incomeTimer = 0
RunService.Heartbeat:Connect(function(dt)
	incomeTimer += dt
	if incomeTimer < 0.5 then
		return
	end
	local step = incomeTimer
	incomeTimer = 0
	for player, s in sessions do
		local car = s.car
		if car and car.PrimaryPart then
			local spec = CarStats.tunedSpec(car:GetAttribute("CarId") :: string, CarStats.decodeParts(car:GetAttribute("Parts")))
			local mph = math.min(Config.spsToMph(horizontalSpeed(car.PrimaryPart)), spec.TopSpeed * 1.2) -- (nitro boosts past the top speed)
			-- a test drive that's over: back to your own car, where the test car was
			local ends = car:GetAttribute("TestEnds")
			if type(ends) == "number" and workspace:GetServerTimeNow() > ends then
				local profile = PlayerData.get(player)
				-- (2026-11-04: any car you own if the selected one is gone, or you'd be left with none)
				local back = if profile then (if profile.Owned[profile.Selected] then profile.Selected else next(profile.Owned)) else nil
				if back then
					-- (a test from afar: back where you were when it started)
					local home = testHome[player]
					testHome[player] = nil
					task.defer(spawnFor, player, back, if home then { at = home } else nil)
				else
					task.defer(despawn, player)
				end
				car:SetAttribute("TestEnds", nil)
			end
			if mph >= E.DriveMinMph then
				s.incomeCarry += mph * E.DrivePerSecond * step * (if ends then Config.Dealership.TestPay else 1) * Store.earnMult(player, "drive")
				local whole = math.floor(s.incomeCarry)
				if whole >= 1 then
					s.incomeCarry -= whole
					PlayerData.addCash(player, whole, "Gameplay", "Driving")
				end
				-- miles driven (Goals), a tenth of a mile at a time
				s.milesCarry += mph * step / 3600
				if s.milesCarry >= 0.1 then
					ctx.note(player, "miles", s.milesCarry)
					Brands.add(player, car:GetAttribute("CarId") :: string, s.milesCarry * Config.Brands.XpPerMile)
					s.milesCarry = 0
				end
				-- driving XP mirrors the driving income
				s.xpCarry += mph * Config.Progression.DriveXpPerSecond * step
				local xp = math.floor(s.xpCarry)
				if xp >= 1 then
					s.xpCarry -= xp
					grantXp(player, xp, "drive")
				end
			end
			-- drop combos that expired
			if s.combo > 0 and os.clock() - s.lastCut > E.ComboWindow then
				s.combo = 0
			end
		end
	end
end)

---------------------------------------------------------------------
-- Player lifecycle
---------------------------------------------------------------------
--[[
	Console money hook (server side only: Studio command bar, or the F9
	Developer Console's server command line in a live game, which only the
	game's owner / editors can use). Players can't trigger it: attributes they
	set on themselves don't replicate to the server.
	  game.Players.NAME:SetAttribute("SetCash", 1000000)  -- set to an amount
	  game.Players.NAME:SetAttribute("AddCash", 50000)    -- add (negative takes)
	  game.Players.NAME:SetAttribute("UnlockAllCars", true) -- own every car (testers)
	  game.Players.NAME:SetAttribute("UnlockEverything", true) -- cars, level, homes, VIP, items
]]
local function watchConsoleCash(player: Player)
	for _, attr in { "SetCash", "AddCash" } do
		player:GetAttributeChangedSignal(attr):Connect(function()
			local v = player:GetAttribute(attr)
			if type(v) ~= "number" then
				return
			end
			player:SetAttribute(attr, nil)
			local profile = PlayerData.get(player)
			if not profile then
				return
			end
			PlayerData.addCash(player, if attr == "SetCash" then v - profile.Cash else v, false)
			PlayerData.saveSoon(player)
			print(("[CityLegends] %s now has $%d"):format(player.Name, profile.Cash))
		end)
	end
end

-- testers (owner, 2026-10-22): own every car in the roster at once
local function watchConsoleUnlock(player: Player)
	player:GetAttributeChangedSignal("UnlockAllCars"):Connect(function()
		if player:GetAttribute("UnlockAllCars") ~= true then
			return
		end
		player:SetAttribute("UnlockAllCars", nil)
		local profile = PlayerData.get(player)
		if not profile then
			return
		end
		local n = 0
		for _, spec in Cars.List do
			if not profile.Owned[spec.Id] then
				profile.Owned[spec.Id] = true
				n += 1
			end
		end
		PlayerData.saveSoon(player)
		print(("[CityLegends] %s now owns every car (%d new)"):format(player.Name, n))
	end)
end

-- testers (2026-11-03): game.Players.NAME:SetAttribute("CarXp", n) gives the car they're driving n
-- car XP (level-ups, CP and the brand discount as if driven)
local function watchConsoleCarXp(player: Player)
	player:GetAttributeChangedSignal("CarXp"):Connect(function()
		local n = player:GetAttribute("CarXp")
		if type(n) ~= "number" then
			return
		end
		player:SetAttribute("CarXp", nil)
		local car = getSession(player).car
		local carId = car and car:GetAttribute("CarId")
		if type(carId) == "string" then
			CarLevels.add(player, carId, n)
		end
	end)
end

-- testers (owner, 2026-10-23: "a server command line to unlock everything"): every car, the
-- level every car needs, every penthouse and hotel suite, every house, every chauffeur contract,
-- the top VIP card and every flex item
local function watchConsoleEverything(player: Player)
	player:GetAttributeChangedSignal("UnlockEverything"):Connect(function()
		if player:GetAttribute("UnlockEverything") ~= true then
			return
		end
		player:SetAttribute("UnlockEverything", nil)
		local profile = PlayerData.get(player) :: any
		if not profile then
			return
		end
		local need = 1
		for _, spec in Cars.List do
			profile.Owned[spec.Id] = true
			need = math.max(need, CarStats.requiredLevel(spec.Id))
		end
		if (profile.Level or 1) < need then
			profile.Level = need
			profile.XP = 0
		end
		Progress:FireClient(player, { level = profile.Level, xp = profile.XP or 0, need = Config.xpForLevel(profile.Level), gained = 0, source = "console", levelUp = false })
		profile.Penthouses = profile.Penthouses or {}
		for _, t in Config.Towers.List do
			profile.Penthouses[t.id] = true
		end
		-- the hotel: one suite you upgrade, so the top one (the penthouse)
		for k, t in Config.Hotel.Suites do
			profile.Penthouses[t.id] = if k == #Config.Hotel.Suites then true else nil
			if profile.Home == t.id and k < #Config.Hotel.Suites then
				profile.Home = Config.Hotel.Suites[#Config.Hotel.Suites].id
			end
		end
		profile.Houses = profile.Houses or {}
		for kind in Config.Houses.Types do
			profile.Houses[kind] = true
		end
		profile.Chauffeur = profile.Chauffeur or {}
		for id in Config.Chauffeur.Fleet do
			profile.Chauffeur[id] = true
		end
		profile.Trailers[Config.Towing.Trailer.Id] = true
		if profile.Home == "" or profile.Home == nil then
			profile.Home = Config.Towers.List[1].id
		end
		Towers.refresh(player)
		Houses.refresh(player)
		Luxe.unlockAll(player)
		PlayerData.saveSoon(player)
		print(("[CityLegends] %s has everything unlocked"):format(player.Name))
	end)
end

-- Streaming (owner, 2026-10-29: "i cant even load it up"): players get the map around them, not
-- all of it. Until their car or avatar is out, the city's middle streams in, where the menu and
-- the intro fly.
local focusFolder = Instance.new("Folder")
focusFolder.Name = "StreamFocus"
focusFolder.Parent = workspace
local function menuFocus(player: Player)
	local p = Instance.new("Part")
	p.Name = player.Name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.one
	-- (the menu flies over Monaco when the Riviera is in the place: owner, 2026-11-02, "switch it to
	-- monaco now"; Main.client's startOrbit)
	-- (Yangon: over Optima Werkz, where players start, build step 9)
	p.Position = if Config.activeMap() == "Yangon"
		then Vector3.new(34897, 90, 27549) -- (1:1: Myanmar Plaza, 2026-11-17)
		elseif workspace:FindFirstChild("Riviera") then Vector3.new(13700, 40, 700)
		else Vector3.new(500, 30, 0)
	p.Parent = focusFolder
	if not player.ReplicationFocus then
		player.ReplicationFocus = p
	end
	-- (19 Nov) stream in the loading / menu shots' spots (Shared.MenuShots, checked at start below), so a
	-- phone sees the city there and not empty ground
	if Config.activeMap() == "Yangon" then
		task.spawn(function()
			local MenuShots = require(Shared.MenuShots)
			for _ = 1, 100 do
				if workspace:GetAttribute("MenuShots") ~= nil then
					break
				end
				task.wait(0.2)
			end
			for _, s in MenuShots.good() do
				if not player.Parent then
					return
				end
				pcall(player.RequestStreamAroundAsync, player, s.at, 8)
			end
		end)
	end
end
-- (owner, 19 Nov: "the scenes are inside of the buildings") check every loading / menu shot in open air once
-- on the whole map; the clients take the good ones from workspace attribute MenuShots
if Config.activeMap() == "Yangon" then
	task.spawn(function()
		local ok, err = pcall(require(Shared:WaitForChild("MenuShots")).publish)
		if not ok then
			warn("[CityLegends] menu shot check failed: " .. tostring(err))
			workspace:SetAttribute("MenuShots", "")
		end
	end)
end

local function onPlayerAdded(player: Player)
	menuFocus(player)
	getSession(player)
	watchConsoleCash(player)
	watchConsoleUnlock(player)
	watchConsoleEverything(player)
	watchConsoleCarXp(player)
	local loadT0 = os.clock()
	PlayerData.load(player)
	print(string.format("[CityLegends] profile of %s loaded in %.2fs (%.2fs after the server script started)", player.Name, os.clock() - loadT0, os.clock() - serverT0))
	Brands.publish(player)
	CarLevels.publish(player)
	-- Studio play tests start with everything unlocked and the test cash (owner, 2026-10-23:
	-- "always make me unlock all in the testing"); never in a live server
	if RunService:IsStudio() and Config.Testing.StudioUnlockAll then
		task.spawn(function()
			local timeout = os.clock() + 15
			while player.Parent and not PlayerData.get(player) and os.clock() < timeout do
				task.wait(0.2)
			end
			if player.Parent and PlayerData.get(player) then
				player:SetAttribute("UnlockEverything", true)
				player:SetAttribute("SetCash", Config.Testing.StudioCash)
			end
		end)
	end
end

-- (25 Dec) a PC on Render distance High or more keeps the long view; phones load half as far (StreamAhead)
remote("RemoteEvent", "FarView").OnServerEvent:Connect(function(player: Player, on: any)
	require(script.Parent:WaitForChild("StreamAhead")).wide(player, on == true)
end)

-- back in the menu: stream the menu's part of the map again
remote("RemoteEvent", "MenuFocus").OnServerEvent:Connect(function(player: Player)
	local f = focusFolder:FindFirstChild(player.Name)
	if f and not getSession(player).car then
		player.ReplicationFocus = f
	end
end)

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayerAdded, p)
end

print(string.format("[CityLegends] server start: %.2fs (%s)", os.clock() - serverT0, table.concat(guardTimes, ", ")))
Players.PlayerRemoving:Connect(function(player)
	local f = focusFolder:FindFirstChild(player.Name)
	if f then
		f:Destroy()
	end
	despawn(player)
	sessions[player] = nil
	PlayerData.release(player)
end)

task.spawn(function()
	while true do
		task.wait(120)
		PlayerData.saveAll()
	end
end)

-- (2026-11-04) every player's last save at once, then wait for those and for any already on their
-- way (the last player's, started by PlayerRemoving): the server closes when this returns
game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		task.spawn(PlayerData.release, player)
	end
	PlayerData.waitForSaves(27)
end)
