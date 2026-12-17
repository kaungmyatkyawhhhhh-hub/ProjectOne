-- NpcCullingClient: ONE manager for every NPC's visuals on this client (owner, 14 Oct: performance, mobile first). It visits
-- the NPCs in Workspace.NPCs round-robin, at most PER_FRAME a frame (no spikes), each one as often as its tier needs:
--   Near (< 40 studs and on screen)    every 0.1 s: everything on (animations, particles at full rate).
--   Mid  (40 - 100 studs, on screen)   every 0.5 s: animations on, particles at MID_RATE of their rate.
--   Far  (> 100 studs, or off screen)  every 2 s:   animations frozen on their current pose, particles / beams / trails off.
-- Off screen = Camera:WorldToViewportPoint outside the view by more than MARGIN (behind the camera counts as off screen).
-- (Name tags and the RIVAL tag already hide beyond 40 studs on their own: MaxDistance. The body LOD (plain body beyond 60
-- studs) is MuscleClient's. Personal trainers are drawn by TrainerFollowClient, which only draws other players' trainers
-- nearby and never freezes yours. An arm wrestling opponent, tag ArmWrestleRookie, is always Near.)
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local NEAR, FAR = 40, 100     -- studs from the camera
local MARGIN = 0.15           -- share of the viewport outside it that still counts as on screen
local INTERVAL = { Near = 0.1, Mid = 0.5, Far = 2 }
local PER_FRAME = 4           -- NPCs updated per frame at most
local MID_RATE = 0.35         -- particle rate share on Mid
local RESCAN = 1              -- seconds between looks for new / removed NPCs
local ALWAYS_NEAR = { "ArmWrestleRookie", "StoryShot" } -- tags: never culled (you're with them; StoryShot: the speaker in a story shot, StoryClient)
-- (owner, 27 Oct: "why im still lagging in fps"; measured at the beach: hiding the NPCs took 30 -> 55 FPS, most of them were
-- 100+ studs away inside the gyms) beyond HIDE studs an NPC isn't drawn at all on this client (every part and decal of it
-- fully see-through, also pieces added meanwhile), back the moment it's closer. Distance only (never just off screen, so
-- turning round never pops anyone in).
local HIDE = 110
-- (31 Oct, mobile pass) phones / tablets / low-end devices: NPCs past HIDE_LOW studs aren't drawn
local HIDE_LOW = 70
local LowEndModule = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("LowEnd"))
local lowCache, lowAt = false, 0
local function lowEnd(): boolean
	if os.clock() - lowAt > 2 then lowAt = os.clock() lowCache = LowEndModule.IsLowEnd() end
	return lowCache
end
-- (owner, 27 Oct: "do npc count by area except for the quest npcs like coral, dante") a gym regular (attribute Gym) is drawn
-- only while you're in its area (the music areas: Starter, Pro, Powerlifting, Strongman, Beach; from the town the beach's
-- regulars still show, it's open to the street), or within AREA_NEAR studs of you (standing at a gym door). Never hidden
-- for this: the rivals (quest NPCs, Config/Rivals: Benny, Coral, Dante), Coach Dex and the cat (no Gym attribute).
local AREA_NEAR = 35
local QUEST_NPCS = {}
do
	local ok, Rivals = pcall(require, game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Rivals"))
	if ok and type(Rivals) == "table" then
		for _, value in pairs(Rivals) do
			if type(value) == "table" then
				for _, rival in ipairs(value) do
					if type(rival) == "table" and type(rival.id) == "string" then QUEST_NPCS[rival.id] = true end
				end
			end
		end
	end
end
-- (the areas and their groups: Config/Town.AreaOf / AreaGroup; Starter + Pro are one group, they see into each other)
local Town = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Town"))
local function areaOf(p: Vector3): string
	return Town.AreaGroup(Town.AreaOf(p))
end
local Players = game:GetService("Players")
local function outOfArea(entry): boolean
	local gym = entry.model:GetAttribute("Gym")
	if type(gym) ~= "string" or QUEST_NPCS[entry.model.Name] then return false end
	if entry.model:GetAttribute("Bully") then return false end -- (1 Nov: the story's bullies, Config/Story; seen in its shots from afar)
	local character = Players.LocalPlayer.Character
	local me = character and character:FindFirstChild("HumanoidRootPart")
	if not me then return false end
	if (me.Position - entry.root.Position).Magnitude <= AREA_NEAR then return false end
	local mine = areaOf(me.Position)
	if mine == Town.AreaGroup(gym) then return false end
	if mine == "Town" and gym == "Beach" then return false end
	return true
end

local setHidden -- (below)
-- (owner, 1 Nov: "the npcs becoming headless and only their muscle meshes appears bug is back") an NPC forgotten while it
-- was hidden (its root / humanoid gone for a moment while the server rebuilds its body, or it left Workspace.NPCs) kept
-- every old part at LocalTransparencyModifier 1, and only the muscle meshes made afterwards showed: a headless body of
-- muscles. Now a hidden NPC is shown again before it's forgotten, and an NPC that (re)joins the list has any part left
-- fully hidden by this script shown again (not hair / hats: MuscleClient's low detail; not the inner skins: SafeFade).
local SafeFadeCull = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("SafeFade"))
local function heal(model: Model)
	for _, item in ipairs(model:GetDescendants()) do
		if (item:IsA("BasePart") or item:IsA("Decal")) and (item :: any).LocalTransparencyModifier >= 1 then
			local handle = item:IsA("BasePart") and item.Name == "Handle" and item.Parent and item.Parent:IsA("Accessory")
			local decalOnHandle = item:IsA("Decal") and item.Parent and item.Parent.Name == "Handle"
			if not handle and not decalOnHandle and not SafeFadeCull.IsInnerSkin(item) then (item :: any).LocalTransparencyModifier = 0 end
		end
	end
end

local entries = {}  -- [model] = { model, root, humanoid, tier, nextAt, frozen = { [track] = speed }, fx = { [emitter] = { rate, enabled } } }
local order = {}    -- the round-robin list
local cursor = 0
local lastScan = 0

local function scan()
	local npcs = Workspace:FindFirstChild("NPCs")
	local seen = {}
	for _, model in ipairs(npcs and npcs:GetChildren() or {}) do
		if model:IsA("Model") then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			local root = model:FindFirstChild("HumanoidRootPart")
			if humanoid and root and root:IsA("BasePart") then
				seen[model] = true
				if not entries[model] then
					pcall(heal, model) -- (1 Nov: nothing left hidden from before)
					entries[model] = { model = model, root = root, humanoid = humanoid, tier = "Near", nextAt = 0, frozen = {}, fx = {} }
				end
			end
		end
	end
	-- gone (streamed out, a legend that left): forget it (nothing to restore on a model that isn't here)
	for model, entry in pairs(entries) do
		if not seen[model] or not model.Parent then
			-- (1 Nov) shown again first, so nothing stays hidden on a model that comes back
			if entry.hidden then pcall(setHidden, entry, false) end
			entries[model] = nil
		end
	end
	table.clear(order)
	for model in pairs(entries) do table.insert(order, model) end
end

local function tierOf(entry, camera: Camera): string
	for _, tag in ipairs(ALWAYS_NEAR) do
		if CollectionService:HasTag(entry.model, tag) then return "Near" end
	end
	local position = entry.root.Position
	local distance = (position - camera.CFrame.Position).Magnitude
	if distance > FAR then return "Far" end
	local point, _ = camera:WorldToViewportPoint(position)
	local view = camera.ViewportSize
	local mx, my = view.X * MARGIN, view.Y * MARGIN
	local onScreen = point.Z > 0 and point.X > -mx and point.X < view.X + mx and point.Y > -my and point.Y < view.Y + my
	if not onScreen and distance > 12 then return "Far" end -- (right next to you it stays: you turn back to it at once)
	return if distance < NEAR then "Near" else "Mid"
end

-- Animations: frozen on Far (speed 0, the pose they're in), back to their speed otherwise.
local function applyAnimations(entry, tier: string)
	local animator = entry.humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end
	if tier == "Far" then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			if not entry.frozen[track] and track.Speed ~= 0 then
				entry.frozen[track] = track.Speed
				track:AdjustSpeed(0)
			end
		end
	else
		for track, speed in pairs(entry.frozen) do
			if track.IsPlaying then track:AdjustSpeed(speed) end
			entry.frozen[track] = nil
		end
	end
end

-- Particles / beams / trails: full on Near, a share of the rate on Mid, off on Far.
local function applyEffects(entry, tier: string)
	for _, item in ipairs(entry.model:GetDescendants()) do
		local isEmitter = item:IsA("ParticleEmitter")
		if isEmitter or item:IsA("Beam") or item:IsA("Trail") then
			local saved = entry.fx[item]
			if not saved then
				saved = { rate = isEmitter and (item :: ParticleEmitter).Rate or 0, enabled = (item :: any).Enabled }
				entry.fx[item] = saved
			end
			if tier == "Far" then
				(item :: any).Enabled = false
			else
				(item :: any).Enabled = saved.enabled
				if isEmitter then (item :: ParticleEmitter).Rate = if tier == "Mid" then saved.rate * MID_RATE else saved.rate end
			end
		end
	end
end

function setHidden(entry, hidden: boolean)
	if (entry.hidden == true) == hidden then return end
	entry.hidden = hidden
	if hidden then
		entry.saved = {}
		local function hide(item)
			if item:IsA("BasePart") or item:IsA("Decal") then
				if entry.saved[item] == nil then entry.saved[item] = (item :: any).LocalTransparencyModifier end
				(item :: any).LocalTransparencyModifier = 1
			end
		end
		for _, item in ipairs(entry.model:GetDescendants()) do hide(item) end
		entry.addedConn = entry.model.DescendantAdded:Connect(hide)
	else
		if entry.addedConn then entry.addedConn:Disconnect() entry.addedConn = nil end
		for item, value in pairs(entry.saved or {}) do
			if item.Parent then (item :: any).LocalTransparencyModifier = value end
		end
		entry.saved = nil
		-- (1 Nov) a value saved as fully hidden (hidden twice, or by the old bug) never sticks on the body
		if entry.model.Parent then pcall(heal, entry.model) end
	end
end

local lastArea = nil
RunService.Heartbeat:Connect(function()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local now = os.clock()
	-- you walked into another area: every NPC is looked at again right away (no 2 s wait for the far ones)
	local character = Players.LocalPlayer.Character
	local me = character and character:FindFirstChild("HumanoidRootPart")
	local area = me and areaOf(me.Position)
	if area ~= lastArea then
		lastArea = area
		-- (27 Oct: spread over half a second, not every NPC in one frame)
		local now = os.clock()
		for _, entry in pairs(entries) do entry.nextAt = now + math.random() * 0.5 end
	end
	if now - lastScan > RESCAN then
		lastScan = now
		scan()
	end
	local count = #order
	if count == 0 then return end
	local visited, updated = 0, 0
	while visited < count and updated < PER_FRAME do
		cursor = cursor % count + 1
		visited += 1
		local entry = entries[order[cursor]]
		if entry and entry.model.Parent and now >= entry.nextAt then
			updated += 1
			local tier = tierOf(entry, camera)
			-- (27 Oct, lag) the effects sweep only when the tier changes (it walked every far NPC's parts every 2 s)
			if tier ~= entry.tier then applyEffects(entry, tier) end
			if tier ~= entry.tier or tier ~= "Near" then applyAnimations(entry, tier) end
			local far = (entry.root.Position - camera.CFrame.Position).Magnitude > (if lowEnd() then HIDE_LOW else HIDE)
			local always = false
			for _, tag in ipairs(ALWAYS_NEAR) do if CollectionService:HasTag(entry.model, tag) then always = true end end
			setHidden(entry, (far or outOfArea(entry)) and not always)
			entry.tier = tier
			entry.nextAt = now + INTERVAL[tier]
		end
	end
end)

-- (1 Nov) a story shot cuts to someone far away: shown at once, not at his next 2 s look
CollectionService:GetInstanceAddedSignal("StoryShot"):Connect(function(model)
	local entry = entries[model]
	if entry then
		entry.nextAt = 0
		pcall(setHidden, entry, false)
	end
end)

-- Studio check: the Workspace attribute NpcCullingStats (any value) prints how many NPCs are in each tier
if RunService:IsStudio() then
	Workspace:GetAttributeChangedSignal("NpcCullingStats"):Connect(function()
		local tiers = { Near = 0, Mid = 0, Far = 0 }
		for _, entry in pairs(entries) do tiers[entry.tier] += 1 end
		print(string.format("[NpcCulling] near %d, mid %d, far %d", tiers.Near, tiers.Mid, tiers.Far))
	end)
end
