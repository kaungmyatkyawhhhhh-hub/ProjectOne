--[[
	Crime (server, 24 Dec 2026; owner: cops and robbers in Yangon). Numbers in shared/CrimeData.lua.
	  * police players: the Police job (server/Jobs.lua sets the player attribute Officer = police rank). Close to a
	    wanted player their catch meter fills (attribute Catch on the wanted player, decided here); full = arrested:
	    every officer there is paid, the bag is lost, the robber goes to jail
	  * the jail (26 Dec: the real police station, server/Jail.lua): wait, pay bail or get out
	  * street ATMs: a small robbery on foot, 1 star each
	  * what can be robbed now: workspace attribute Rob_<id> = the server time it opens again (Minimap reads it);
	    officers hear about every robbery (CrimeEvent)
	Remotes: CrimeEvent (to the client), CrimeCall ("bail" and the prison's hand work: Jail.call).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CD = require(Shared:WaitForChild("CrimeData"))
local CrewData = require(Shared:WaitForChild("CrewData"))
local RD = require(Shared:WaitForChild("RobData"))
local HandData = require(Shared:WaitForChild("HandData"))
local RedPackData = require(Shared:WaitForChild("RedPackData"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Jail = require(script.Parent:WaitForChild("Jail"))
local RedPack = require(script.Parent:WaitForChild("RedPack"))
local Heat = require(script.Parent:WaitForChild("Heat"))

local DT = 0.2

local Crime = {}

local ctx: any
local Police: any
local Luxe: any
local Rob: any
local Guns: any
local CrimeEvent: RemoteEvent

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
	local head = math.floor(Heat.caught(robber) / #near) -- (1 Jan 2027) the bounty: shared, and only to who hasn't caught him within the hour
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
		ctx.jobs.officerPay(o.player, if fresh then CD.ArrestPay[stars] * (if Config.Jobs.Crew then CrewData.bonus(#near) else 1) else 0, share + (if fresh then head else 0), if fresh then CD.ArrestXp * stars else 0, robber.DisplayName)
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
		-- (and workspace attribute TestCuff = that officer's handcuffs are shut, as server/Guns says it)
		if workspace:GetAttribute("TestCuff") and not robbers[1].inCar then
			workspace:SetAttribute("TestCuff", nil)
			Guns.onCuffed(robbers[1].player, robbers[1].player)
			return
		end
	end
	local C = CD.Catch
	for _, r in robbers do
		local near: { Near } = {}
		local closest = math.huge
		local hid = r.player:GetAttribute("BaseSafe") -- (1 Jan 2027, server/CriminalBase: behind shut doors nobody catches him through the wall)
		for _, o in if hid == "cool" then {} else officers do
			if math.abs(o.root.Position.Y - r.root.Position.Y) < C.Height then
				local d = flat(o.root.Position, r.root.Position)
				closest = math.min(closest, d)
				if not hid and d <= (if r.inCar then C.CarRange else C.FootRange) and not o.player:GetAttribute("Dazed") and not o.player:GetAttribute("OffGuard") then -- (Dazed: hit too often, server/Guns; OffGuard: punched, server/Punch)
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
		-- (2 Jan 2027, owner) being near arrests nobody any more: a car close behind a wanted car makes its engine die
		local k = catch[r.player] or 0
		if not r.inCar or r.player.Character or r.player:GetAttribute("Stalled") then
			k = 0
		elseif #near > 0 then
			k += DT / C.CarSeconds * (if Config.Jobs.Crew then CrewData.chase(#near) else 1) -- (shared/CrewData: two cars stop him sooner)
		else
			k -= DT / C.DrainSeconds
		end
		k = math.clamp(k, 0, 1)
		catch[r.player] = k
		setIf(r.player, "Catch", if k > 0 then math.ceil(k * 20) / 20 else nil)
		if k >= 1 and #near > 0 then
			catch[r.player] = 0
			setIf(r.player, "Catch", nil)
			r.player:SetAttribute("Stalled", true)
			task.delay(C.Stall, function()
				r.player:SetAttribute("Stalled", nil)
			end)
			CrimeEvent:FireClient(r.player, { kind = "stalled", mine = true })
			for _, o in near do
				CrimeEvent:FireClient(o.player, { kind = "stalled", pos = r.root.Position })
			end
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
			on = on and not car:GetAttribute("Parked")
			if on ~= (car:GetAttribute("Siren") == true) then
				car:SetAttribute("Beacons", nil) -- (a chase began or ended: the switch on the dash starts again)
			end
			setIf(car, "Siren", if on then true else nil)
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
	Heat.live(id)
	for _, player in Players:GetPlayers() do
		if player ~= who and player:GetAttribute("Officer") then
			CrimeEvent:FireClient(player, { kind = "robbery", id = id, name = name, pos = pos, by = who.DisplayName })
		end
	end
end

-- a police player's shot: his car's bar goes up (by = how much: each gun its own)
local function shotAt(_officer: Player, robber: Player, by: number?)
	if robber:GetAttribute("BaseSafe") or robber.Character then
		return -- (through the wall of the base; on foot only the handcuffs arrest)
	end
	catch[robber] = math.max(catch[robber] or 0, math.min((catch[robber] or 0) + (by or Guns.CatchBy), 0.95))
end

-- the handcuffs are shut (server/Guns): the one way to arrest. Every officer close by shares, he is first
local function cuffed(officer: Player, robber: Player)
	local r = rootOf(robber)
	local o = rootOf(officer)
	if not r or not o or robber:GetAttribute("BaseSafe") then
		return
	end
	local near: { Near } = { { player = officer, root = o } }
	for _, p in Players:GetPlayers() do
		local root = if p ~= officer and p ~= robber and p:GetAttribute("Officer") and not p:GetAttribute("Dazed") then rootOf(p) else nil
		if root and flat(root.Position, r.Position) <= (if Config.Jobs.Crew then CrewData.Arrest else CD.Catch.FootRange) and math.abs(root.Position.Y - r.Position.Y) < CD.Catch.Height then
			table.insert(near, { player = p, root = root })
		end
	end
	catch[robber] = 0
	setIf(robber, "Catch", nil)
	arrest(robber, near)
end

local function buildAtms()
	local kit = ServerStorage:FindFirstChild("VenueKit")
	local template = kit and (kit:FindFirstChild("ATM") or kit:FindFirstChild("StreetATM_K"))
	if not kit or not template then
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
		-- (1 Jan) the real kinds of Yangon: K = bank kiosk, B = glass booth, C = portal (tools/yangon/Atm33.luau). They bring
		-- their own Box (the machine, not the whole booth), walls, and a safe door that hangs open after a robbery
		local m = (kit:FindFirstChild("StreetATM_" .. (a.kind or "")) or template):Clone() :: Model
		m.Name = a.id
		m:PivotTo(CFrame.lookAt(at, at + a.face))
		local glow: { BasePart } = {}
		local shut: { BasePart }, open: { BasePart }, lamps: { [Light]: number } = {}, {}, {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.CanCollide = d:GetAttribute("Wall") == true
				local show = d:GetAttribute("Show")
				if show then
					table.insert(if show == "open" then open else shut, d)
				elseif d.Material == Enum.Material.Neon then
					table.insert(glow, d)
				end
			elseif d:IsA("Light") then
				d.Shadows = false
				lamps[d] = d.Brightness
				d:AddTag("LODLight")
				d:AddTag("DayOff") -- (24 Dec: by day it painted the pavement and your legs cyan)
			end
		end
		-- one plain box to bump into; the street people walk round it (PedBlock)
		local box = m:FindFirstChild("Box") :: BasePart
		if not box then
			local cf, size = m:GetBoundingBox()
			box = Instance.new("Part")
			box.Name = "Box"
			box.Size = size
			box.CFrame = cf
			box.Transparency = 1
			box.Anchored = true
			box.CastShadow = false
			box.Parent = m
		end
		box.CanCollide = true
		CollectionService:AddTag(m:FindFirstChild("Ped") or box, "PedBlock")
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
		alarm.PlaybackRegionsEnabled = true
		alarm.LoopRegion = NumberRange.new(1, 20) -- (the steady part: the file ends in 7 s of silence)
		alarm.PlaybackSpeed = 1.2 -- a small bell
		alarm.Volume = 1.6 -- (a quiet recording)
		alarm.RollOffMaxDistance = 250
		alarm.Parent = box
		local function light(on: boolean)
			for _, g in glow do
				g.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
			for _, p in shut do
				p.Transparency = if on then 0 else 1
			end
			for _, p in open do
				p.Transparency = if on then 1 else 0
			end
			for l, bright in lamps do
				l.Brightness = if on then bright else 0
			end
		end
		-- (26 Dec) quiet: three taps, all of the money and no star. A miss or a gun: the alarm, a star, and a part of the
		-- money is gone. One at a time
		local closed, loud, left, lastShot = false, false, RD.AtmShots, 0
		local user: Player? = nil -- at its slot now
		local share = 1 -- of the money that is still in it
		local heard: { [Player]: boolean } = {} -- who made the noise: a star each, once
		-- (1 Jan 2027) into his cash the moment he has it in his hand: no bag, no drop-off. The hour's limit counts as for a bag
		local function pay(who: Player, worth: number): number
			local cash = Rob.pocket(who, math.ceil(worth))
			PlayerData.addCash(who, cash)
			return cash
		end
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
		-- his robbery is over: what it did besides the cash, once
		local function robbedIt(who: Player, sum: number)
			if sum <= 0 or not who.Parent then
				return
			end
			who:SetAttribute("Criminal", true) -- (quiet ones too: who robbed stays one)
			ctx.grantXp(who, CD.Atm.Xp, "bank")
			ctx.note(who, "heists", 1)
			Rob.pocketed(who, sum, "atm")
			PlayerData.saveSoon(who)
			CrimeEvent:FireClient(who, { kind = "atm", amount = sum, quiet = not heard[who] })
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
			local sum = mine
			if not sum then
				local worth = math.random(CD.Atm.Min, CD.Atm.Max) * (if loud and Rob.on("Locks") then RD.LoudPay else 1) * share
				sum = pay(who, Luxe.levelBoost(who, worth))
			end
			robbedIt(who, sum)
			task.delay(CD.Atm.Closed, function()
				workspace:SetAttribute("Rob_" .. a.id, nil)
				light(true)
				closed, loud, left, share = false, false, RD.AtmShots, 1
				table.clear(heard)
				prompt.Enabled = true
			end)
		end
		local function may(who: Player): boolean
			return not closed and Police.mayRob(who)
		end
		if Rob.on("Locks") then
			prompt.HoldDuration = 0
		end
		-- (1 Jan 2027) "The red pack" (server/RedPack): the notes fly into the street. Quiet or loud: two buttons
		local rip: ProximityPrompt? = nil
		local function fly(who: Player, hard: boolean)
			if user or not prompt.Enabled or not may(who) or RedPack.busy(who) then
				return
			end
			if hard then
				noise(who)
			end
			local all, mine = Luxe.levelBoost(who, math.random(CD.Atm.Min, CD.Atm.Max)), 0
			user = who
			prompt.Enabled = false
			if rip then
				rip.Enabled = false
			end
			local began = RedPack.open(who, {
				id = a.id,
				at = at,
				face = a.face,
				loud = hard,
				pay = function(part: number): (boolean, number?)
					if closed or not Police.mayRob(who) then
						return false, mine
					end
					share = math.max(0, share - part) -- (somebody may shoot the rest out of it)
					mine += pay(who, all * part)
					return true, mine
				end,
				painted = function()
					all *= 1 - RedPackData.Cost -- (what he has is his: the notes that still fly are worth less)
				end,
				done = function()
					user = nil
					if closed then -- (somebody shot the rest out of it)
						robbedIt(who, mine)
					else
						broken(who, mine)
					end
				end,
			})
			if not began then
				user = nil
				prompt.Enabled = true
				if rip then
					rip.Enabled = true
				end
			end
		end
		if Rob.on("RedPack") then
			prompt.ActionText = "Open it quietly"
			local r = prompt:Clone()
			r.Name, r.ActionText, r.KeyboardKeyCode, r.UIOffset = "RipAtm", "Rip it open: loud, more money", Enum.KeyCode.Q, Vector2.new(0, 90)
			prompt.Exclusivity, r.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton, Enum.ProximityPromptExclusivity.OnePerButton
			r.Triggered:Connect(function(who: Player)
				fly(who, true)
			end)
			r.Parent = box
			rip = r
			prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
				r.Enabled = prompt.Enabled
			end)
		end
		prompt.Triggered:Connect(function(who: Player)
			if Rob.on("RedPack") then
				fly(who, false)
				return
			end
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
				if closed then
					robbedIt(who, mine)
				elseif mine > 0 then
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
					mine += pay(who, each * (if loud then RD.LoudPay else 1))
					share -= 1 / HandData.Notes
					return true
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
			range = 170, -- (the rifle reaches 300: too far to see an ATM)
			model = m,
			may = function(who: Player): boolean
				return not who:GetAttribute("Officer")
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
	Rob = require(script.Parent:WaitForChild("Rob"))
	Guns = require(script.Parent:WaitForChild("Guns"))
	Guns.onOfficerHit = shotAt
	Guns.onCuffed = cuffed
	CrimeEvent = ctx.remote("RemoteEvent", "CrimeEvent")
	local call: RemoteFunction = ctx.remote("RemoteFunction", "CrimeCall")
	call.OnServerInvoke = Jail.call
	Jail.init(ctx, Police, CrimeEvent)
	RedPack.init(ctx)
	Heat.init(ctx, Police, CrimeEvent)
	buildAtms()
	Police.lock = Jail.lock
	Police.robbed = robbed
	require(script.Parent:WaitForChild("RobStates")).init() -- (1 Jan 2027) ReplicatedStorage.RobStates, for the maps
	Players.PlayerRemoving:Connect(function(player)
		catch[player] = nil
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
