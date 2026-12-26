--[[
	Crime (server, 24 Dec 2026; owner: cops and robbers in Yangon). Numbers in shared/CrimeData.lua.
	  * police players: the Police job (server/Jobs.lua sets the player attribute Officer = police rank). Close to a
	    wanted player their catch meter fills (attribute Catch on the wanted player, decided here); full = arrested:
	    every officer there is paid, the bag is lost, the robber goes to the lockup
	  * the lockup: wait, pay bail (the player's choice, no automatic fine), or pick the back door lock while the lamp is
	    green (out with 2 stars). Attributes: Lockup = server time of release, Bail, Picks
	  * street ATMs: a small robbery on foot, 1 star each
	  * what can be robbed now: workspace attribute Rob_<id> = the server time it opens again (Minimap reads it);
	    officers hear about every robbery (CrimeEvent)
	Remotes: CrimeEvent (to the client), CrimeCall ("bail").
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CD = require(Shared:WaitForChild("CrimeData"))
local RD = require(Shared:WaitForChild("RobData"))
local HandData = require(Shared:WaitForChild("HandData"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local LK = CD.Lockup
local DT = 0.2

local Crime = {}

local ctx: any
local Police: any
local Luxe: any
local OnFoot: any
local Rob: any
local Guns: any
local CrimeEvent: RemoteEvent

type Inmate = { free: number, bail: number, picks: number, holding: boolean, moving: boolean }
local inmates: { [Player]: Inmate } = {}
local catch: { [Player]: number } = {}
-- (24 Dec, cheats) a friend arrested again and again: the same officer and robber get the star part once in PAIR_SECONDS
-- (CrimeData.SameRobber, 180, isn't read any more). By UserId: a rejoin doesn't start it again
local PAIR_SECONDS = 60 * 60
local paidFor: { [string]: number } = {} -- "officer's UserId:robber's UserId" -> when the star part was last paid

local function flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- the player's body or car, and whether they are in a car
local function rootOf(player: Player): (BasePart?, boolean)
	local character = player.Character
	local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if hrp then
		local humanoid = (character :: Model):FindFirstChildOfClass("Humanoid")
		local seat = humanoid and humanoid.SeatPart
		return hrp, seat ~= nil -- (riding along counts as in a car)
	end
	local car = ctx.getCar(player)
	return if car then car.PrimaryPart else nil, true
end

---------------------------------------------------------------------
-- The lockup
---------------------------------------------------------------------
local spawns: { CFrame } = {}
local lamp: BasePart? = nil
local lampState = "green" -- "green" | "warn" | "red"

local function setLamp(state: string)
	lampState = state
	local l = lamp
	if l then
		l.Material = Enum.Material.Neon
		l.Color = if state == "red" then Color3.fromRGB(255, 40, 36) elseif state == "warn" then Color3.fromRGB(255, 176, 32) else Color3.fromRGB(70, 220, 110)
	end
end

local function cell(player: Player): CFrame
	return spawns[player.UserId % #spawns + 1]
end

-- on your feet in the lockup, no car
local function putIn(player: Player, m: Inmate)
	if m.moving then
		return
	end
	m.moving = true
	ctx.despawn(player)
	if inmates[player] == m and player.Parent then
		OnFoot.standUp(player, cell(player))
	end
	m.moving = false
end

local function lock(player: Player)
	if inmates[player] or #spawns == 0 then
		return
	end
	local profile = PlayerData.get(player)
	-- (24 Dec: at most 5,000. A tenth of a full wallet took more than a bought cash pack from one arrest)
	local bail = math.min(math.floor((if profile then profile.Cash else 0) * LK.BailFrac), 5000)
	local m: Inmate = { free = workspace:GetServerTimeNow() + LK.Seconds, bail = bail, picks = 0, holding = false, moving = true }
	inmates[player] = m
	player:SetAttribute("Bail", bail)
	player:SetAttribute("Picks", 0)
	player:SetAttribute("Lockup", m.free)
	task.wait(1.5) -- (the BUSTED banner over the street first; the client fades out in this time)
	m.moving = false
	putIn(player, m)
end

-- out on the street in your own car
local function release(player: Player, how: string)
	if not inmates[player] then
		return
	end
	inmates[player] = nil
	player:SetAttribute("Lockup", nil)
	player:SetAttribute("Bail", nil)
	player:SetAttribute("Picks", nil)
	CrimeEvent:FireClient(player, { kind = "free", how = how })
	local profile = PlayerData.get(player)
	local id = profile and (if profile.Owned[profile.Selected] then profile.Selected else next(profile.Owned))
	if id then
		local spot = ctx.startSpawn(player) -- (26 Dec: without the player it broke off here: no car after the lockup)
		if spot then
			ctx.setSpawnAt(player, spot)
		end
		ctx.spawnCar(player, id)
	end
	if how == "breakout" and player.Parent then
		Police.setWanted(player, LK.BreakoutStars, "breakout")
		ctx.note(player, "breakouts", 1)
	end
end

local function spotted(player: Player, m: Inmate)
	m.picks = 0
	m.holding = false
	player:SetAttribute("Picks", 0)
	CrimeEvent:FireClient(player, { kind = "spotted" })
end

local function buildLockup()
	local kit = ServerStorage:FindFirstChild("CrimeKit")
	local template = kit and kit:FindFirstChild("Lockup")
	if not template then
		warn("[CityLegends] Crime: ServerStorage.CrimeKit.Lockup is missing: arrests only clear the stars")
		return
	end
	local room = template:Clone() :: Model
	room:PivotTo(LK.At)
	for i = 1, 6 do
		local s = room:FindFirstChild("Spawn" .. i, true) :: BasePart?
		if s then
			table.insert(spawns, CFrame.new(s.Position + Vector3.new(0, 3.2, 0)) * s.CFrame.Rotation * CFrame.new(0, 0, -4)) -- (4 toward the back door: the camera stays off the bars)
		end
	end
	lamp = room:FindFirstChild("Lamp", true) :: BasePart?
	local door = room:FindFirstChild("DoorSpot", true) :: BasePart?
	if door then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PickLock"
		prompt.ActionText = "Pick the lock"
		prompt.ObjectText = "Back door"
		prompt.HoldDuration = LK.PickSeconds
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.Parent = door
		prompt.PromptButtonHoldBegan:Connect(function(who: Player)
			local m = inmates[who]
			if m then
				if lampState == "red" then
					spotted(who, m)
				else
					m.holding = true
				end
			end
		end)
		prompt.PromptButtonHoldEnded:Connect(function(who: Player)
			local m = inmates[who]
			if m then
				m.holding = false
			end
		end)
		prompt.Triggered:Connect(function(who: Player)
			local m = inmates[who]
			if not m or lampState == "red" then
				return
			end
			m.picks += 1
			who:SetAttribute("Picks", m.picks)
			if m.picks >= LK.Picks then
				release(who, "breakout")
			end
		end)
	end
	setLamp("green")
	room.Parent = workspace
	-- the lamp's round, only while someone is in there
	task.spawn(function()
		while true do
			if next(inmates) == nil then
				task.wait(0.5)
				continue
			end
			setLamp("green")
			task.wait(LK.Green[1] + math.random() * (LK.Green[2] - LK.Green[1]))
			setLamp("warn")
			task.wait(LK.Warn)
			setLamp("red")
			for player, m in inmates do
				if m.holding then
					spotted(player, m)
				end
			end
			task.wait(LK.Red)
		end
	end)
	-- the time, and nobody leaves any other way (a fall, a teleport, a car from a menu, a respawn elsewhere)
	task.spawn(function()
		while true do
			task.wait(1)
			local now = workspace:GetServerTimeNow()
			for player, m in inmates do
				if now >= m.free and not m.moving then
					task.spawn(release, player, "time")
				elseif not m.moving then
					local character = player.Character
					local hrp = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
					if hrp and (hrp.Position - LK.At.Position).Magnitude > LK.Leash then
						(character :: Model):PivotTo(cell(player))
					end
					if not hrp or ctx.getCar(player) then
						task.spawn(putIn, player, m)
					end
				end
			end
		end
	end)
end

---------------------------------------------------------------------
-- Arrests
---------------------------------------------------------------------
type Near = { player: Player, root: BasePart }

local function arrest(robber: Player, near: { Near })
	local stars = Police.getWanted(robber)
	if stars <= 0 then
		return
	end
	-- one share of the bag for all the officers there (each had 25%: five of them got more than the bag held)
	local share = math.floor(((robber:GetAttribute("Loot") :: number?) or 0) * CD.BagShare / #near)
	local now = os.clock()
	for key, at in paidFor do
		if now - at > PAIR_SECONDS then
			paidFor[key] = nil
		end
	end
	for _, o in near do
		local key = o.player.UserId .. ":" .. robber.UserId
		local fresh = paidFor[key] == nil
		if fresh then
			paidFor[key] = now
		end
		ctx.jobs.officerPay(o.player, if fresh then CD.ArrestPay[stars] else 0, share, if fresh then CD.ArrestXp * stars else 0, robber.DisplayName)
	end
	Police.bust(robber, near[1].player)
end

local function setIf(inst: Instance, name: string, value: any)
	if inst:GetAttribute(name) ~= value then
		inst:SetAttribute(name, value)
	end
end

local function step()
	local officers: { Near } = {}
	local robbers: { { player: Player, root: BasePart, inCar: boolean } } = {}
	for _, player in Players:GetPlayers() do
		local officer = player:GetAttribute("Officer") ~= nil
		if officer or Police.getWanted(player) > 0 then
			local root, inCar = rootOf(player)
			if root and officer then
				table.insert(officers, { player = player, root = root })
			elseif root then
				table.insert(robbers, { player = player, root = root, inCar = inCar })
			end
		elseif catch[player] then
			catch[player] = nil
			setIf(player, "Catch", nil)
			setIf(player, "CopNear", nil)
		end
	end
	-- Studio only: workspace attribute TestCop (Vector3) = a stand-in officer there, for testing alone
	local cop = if RunService:IsStudio() then workspace:GetAttribute("TestCop") else nil
	if typeof(cop) == "Vector3" and robbers[1] then
		table.insert(officers, { player = robbers[1].player, root = { Position = cop } :: any })
	end
	local C = CD.Catch
	for _, r in robbers do
		local near: { Near } = {}
		local closest = math.huge
		for _, o in officers do
			if math.abs(o.root.Position.Y - r.root.Position.Y) < C.Height then
				local d = flat(o.root.Position, r.root.Position)
				closest = math.min(closest, d)
				if d <= (if r.inCar then C.CarRange else C.FootRange) and not o.player:GetAttribute("Dazed") then -- (Dazed: hit too often, server/Guns)
					table.insert(near, o)
					ctx.jobs.officerBusy(o.player)
				end
			end
		end
		-- an officer could still see you: the stars don't run out and the loot can't be cashed in
		setIf(r.player, "CopNear", if closest < Config.Police.LoseRange then true else nil)
		if closest < Config.Police.LoseRange then
			Police.officerSaw(r.player)
		end
		local k = catch[r.player] or 0
		if #near > 0 then
			local still = r.root.AssemblyLinearVelocity.Magnitude < C.StopSps
			k += DT / (if not r.inCar then C.FootSeconds elseif still then C.StopSeconds else C.CarSeconds)
		else
			k -= DT / C.DrainSeconds
		end
		k = math.clamp(k, 0, 1)
		catch[r.player] = k
		setIf(r.player, "Catch", if k > 0 then math.ceil(k * 20) / 20 else nil)
		if k >= 1 and #near > 0 then
			catch[r.player] = 0
			setIf(r.player, "Catch", nil)
			arrest(r.player, near)
		end
	end
	-- a patrol car's lights and siren: by themselves near a wanted player
	for _, o in officers do
		local car = ctx.getCar(o.player)
		if car and car:GetAttribute("JobCar") == "police" then
			local on = false
			for _, r in robbers do
				on = on or flat(o.root.Position, r.root.Position) < CD.SirenRange
			end
			setIf(car, "Siren", if on and not car:GetAttribute("Parked") then true else nil)
		end
	end
end

---------------------------------------------------------------------
-- What can be robbed, and who hears about it
---------------------------------------------------------------------
-- a robbery began: officers get a word and the place on their map
local function robbed(id: string, who: Player, name: string?, pos: Vector3?)
	for _, p in CD.Places do
		if p.id == id then
			name, pos = p.name, p.pos
		end
	end
	for _, player in Players:GetPlayers() do
		if player ~= who and player:GetAttribute("Officer") then
			CrimeEvent:FireClient(player, { kind = "robbery", id = id, name = name, pos = pos, by = who.DisplayName })
		end
	end
end

-- a police player's shot: the catch bar goes up, but the arrest itself needs him close by
local function shotAt(_officer: Player, robber: Player)
	catch[robber] = math.max(catch[robber] or 0, math.min((catch[robber] or 0) + Guns.CatchBy, 0.95))
end

local function buildAtms()
	local kit = ServerStorage:FindFirstChild("VenueKit")
	local template = kit and kit:FindFirstChild("ATM")
	if not template then
		warn("[CityLegends] Crime: VenueKit.ATM is missing: no street ATMs")
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "StreetAtms"
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { ctx.playerCars }
	for _, a in CD.Atms do
		local hit = workspace:Raycast(a.pos + Vector3.new(0, 5, 0), Vector3.new(0, -12, 0), params)
		local at = if hit then hit.Position else a.pos
		local m = template:Clone() :: Model
		m.Name = a.id
		m:PivotTo(CFrame.lookAt(at, at + a.face))
		local glow: { BasePart } = {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.CanCollide = false
				if d.Material == Enum.Material.Neon then
					table.insert(glow, d)
				end
			elseif d:IsA("Light") then
				d.Shadows = false
				d:AddTag("LODLight")
				d:AddTag("DayOff") -- (24 Dec: by day it painted the pavement and your legs cyan)
			end
		end
		-- one plain box to bump into; the street people walk round it (PedBlock)
		local cf, size = m:GetBoundingBox()
		local box = Instance.new("Part")
		box.Name = "Box"
		box.Size = size
		box.CFrame = cf
		box.Transparency = 1
		box.Anchored = true
		box.CastShadow = false
		CollectionService:AddTag(box, "PedBlock")
		box.Parent = m
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "RobAtm"
		prompt.ActionText = "Break it open"
		prompt.ObjectText = "ATM"
		prompt.HoldDuration = CD.Atm.Hold
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.Parent = box
		local alarm = Instance.new("Sound")
		alarm.SoundId = Config.Sounds.RobAlarm -- (another one than the bank's bell)
		alarm.Looped = true
		alarm.Volume = 0.4
		alarm.RollOffMaxDistance = 250
		alarm.Parent = box
		local function light(on: boolean)
			for _, g in glow do
				g.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end
		-- (26 Dec) quiet: three taps, all of the money and no star. A miss or a gun: the alarm, a star, and a part of the
		-- money is gone. One at a time
		local closed, loud, left, lastShot = false, false, RD.AtmShots, 0
		local user: Player? = nil -- at its slot now
		local share = 1 -- of the money that is still in it
		local heard: { [Player]: boolean } = {} -- who made the noise: a star each, once
		local lastNoise = 0
		local function calm()
			task.delay(RD.Quiet, function()
				if closed then
					return
				elseif user or os.clock() - lastNoise < RD.Quiet - 0.5 then
					calm()
					return
				end
				loud, left, share = false, RD.AtmShots, 1
				table.clear(heard)
			end)
		end
		local function noise(who: Player)
			lastNoise = os.clock()
			if not heard[who] then
				heard[who] = true
				local stars = Police.getWanted(who)
				Police.setWanted(who, math.max(stars, math.min(stars + 1, CD.Atm.StarsMax)), "atm")
			end
			if loud then
				return
			end
			loud = true
			alarm:Play()
			calm()
			robbed(a.id, who, "ATM · " .. a.name, at)
			CrimeEvent:FireAllClients({ kind = "alarm", pos = at })
			task.delay(8, function()
				alarm:Stop()
			end)
		end
		-- mine = what he took out by hand already (nil: shot open, all that is left in it falls out)
		local function broken(who: Player, mine: number?)
			if closed then
				return
			end
			closed = true
			prompt.Enabled = false
			if user then
				Rob.letgo(user) -- (somebody shot it open under his hands)
			end
			light(false)
			workspace:SetAttribute("Rob_" .. a.id, workspace:GetServerTimeNow() + CD.Atm.Closed)
			local total, added = (who:GetAttribute("Loot") :: number?) or 0, mine or 0
			if not mine then
				local worth = math.random(CD.Atm.Min, CD.Atm.Max) * (if loud and Rob.on("Locks") then RD.LoudPay else 1) * share
				total, added = Rob.addLoot(who, Luxe.levelBoost(who, worth), Config.Bank.MaxLoot, loud)
			end
			CrimeEvent:FireClient(who, { kind = "atm", amount = added, total = total, quiet = not loud })
			task.delay(CD.Atm.Closed, function()
				workspace:SetAttribute("Rob_" .. a.id, nil)
				light(true)
				closed, loud, left, share = false, false, RD.AtmShots, 1
				table.clear(heard)
				prompt.Enabled = true
			end)
		end
		local function may(who: Player): boolean
			if closed or not Police.mayRob(who) then
				return false
			end
			if ((who:GetAttribute("Loot") :: number?) or 0) >= Config.Bank.MaxLoot then
				Luxe.fire(who, { kind = "full" })
				return false
			end
			return true
		end
		if Rob.on("Locks") then
			prompt.HoldDuration = 0
		end
		prompt.Triggered:Connect(function(who: Player)
			if not prompt.Enabled or not may(who) then
				return
			end
			if not Rob.on("Locks") then
				noise(who)
				broken(who)
				return
			end
			user = who
			-- every note he snatches is his at once; what falls down is gone
			local each, mine = Luxe.levelBoost(who, math.random(CD.Atm.Min, CD.Atm.Max)) / HandData.Notes, 0
			local function stops()
				user = nil
				if mine > 0 then
					broken(who, mine)
				else
					prompt.Enabled = not closed
				end
			end
			prompt.Enabled = not Rob.openLock(who, {
				kind = "atm",
				at = box.Position,
				part = box,
				dir = a.face,
				good = function(): boolean
					if closed or not Police.mayRob(who) then
						return false
					end
					local total, added = Rob.addLoot(who, math.ceil(each * (if loud then RD.LoudPay else 1)), Config.Bank.MaxLoot, loud)
					mine += added
					share -= 1 / HandData.Notes
					return total < Config.Bank.MaxLoot
				end,
				miss = function()
					noise(who)
				end,
				done = stops,
				letgo = stops,
			})
			if prompt.Enabled then -- (it didn't open)
				user = nil
			end
		end)
		Guns.target(box, {
			at = function()
				return if closed then nil else box.Position
			end,
			radius = 2.5,
			model = m,
			may = function(who: Player): boolean
				return not who:GetAttribute("Officer") and ((who:GetAttribute("Loot") :: number?) or 0) < Config.Bank.MaxLoot
			end,
			hit = function(who: Player, power: number): (number, number)
				if not may(who) then
					return left, RD.AtmShots
				end
				if os.clock() - lastShot > 20 then
					left = RD.AtmShots
				end
				lastShot = os.clock()
				noise(who)
				left -= power
				if left <= 0 then
					broken(who)
				end
				return math.max(0, left), RD.AtmShots
			end,
		})
		box:SetAttribute("GunTarget", "Rob_" .. a.id) -- (the player's game aims at it while that attribute isn't set)
		CollectionService:AddTag(box, "GunTarget")
		m.Parent = folder
	end
	folder.Parent = workspace
end

---------------------------------------------------------------------
function Crime.init(c: any, police: any)
	if Config.activeMap() ~= "Yangon" then
		return
	end
	ctx, Police = c, police
	Luxe = require(script.Parent:WaitForChild("Luxe"))
	OnFoot = require(script.Parent:WaitForChild("OnFoot"))
	Rob = require(script.Parent:WaitForChild("Rob"))
	Guns = require(script.Parent:WaitForChild("Guns"))
	Guns.onOfficerHit = shotAt
	CrimeEvent = ctx.remote("RemoteEvent", "CrimeEvent")
	local call: RemoteFunction = ctx.remote("RemoteFunction", "CrimeCall")
	call.OnServerInvoke = function(player: Player, what: any)
		local m = inmates[player]
		if what == "bail" and m and not m.moving then
			local profile = PlayerData.get(player)
			if not profile or profile.Cash < m.bail then
				return { ok = false }
			end
			PlayerData.addCash(player, -m.bail)
			task.spawn(release, player, "bail")
			return { ok = true }
		end
		return { ok = false }
	end
	buildLockup()
	buildAtms()
	Police.lock = lock
	Police.robbed = robbed
	Players.PlayerRemoving:Connect(function(player)
		inmates[player], catch[player] = nil, nil
	end)
	task.spawn(function()
		while true do
			task.wait(DT)
			local ok, err = pcall(step)
			if not ok then
				warn("[CityLegends] Crime step:", err)
				task.wait(1)
			end
		end
	end)
end

return Crime
