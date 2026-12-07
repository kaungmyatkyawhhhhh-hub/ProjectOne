-- FROST TITAN VFX install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("StarterPlayer")
local log = {}
-- 1. meshes: flatten the imported model into GymAssets.FrostTitanVFX (6 MeshParts FT_*)
local raw = SS:FindFirstChild("FrostTitanVFX_raw") or workspace:FindFirstChild("FrostTitanVFX_raw")
if raw then
	local lib = Instance.new("Folder"); lib.Name = "FrostTitanVFX"
	local n = 0
	for _, d in raw:GetDescendants() do
		if d:IsA("MeshPart") then
			local name = d.Name:gsub("_Node$", "")
			if not name:match("^FT_") and d.Parent and d.Parent:IsA("Model") then name = d.Parent.Name:gsub("_Node$", "") end
			if name:match("^FT_%a+$") and not lib:FindFirstChild(name) then
				local p = d:Clone()
				for _, c in p:GetChildren() do c:Destroy() end
				p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
				p.Parent = lib; n += 1
			end
		end
	end
	local old = RS.GymAssets:FindFirstChild("FrostTitanVFX"); if old then old:Destroy() end
	lib.Parent = RS.GymAssets
	raw:Destroy()
	table.insert(log, "meshes:" .. n)
end
-- 2. the client module + the LocalScript
local vfx = RS.Shared.VFX
local m = vfx:FindFirstChild("FrostTitanFX") or Instance.new("ModuleScript")
m.Name = "FrostTitanFX"; m.Source = [=====[-- FrostTitanFX (ModuleScript, ReplicatedStorage.Shared.VFX.FrostTitanFX). CLIENT ONLY. (7 Dec 2026, worker lift-fx)
-- Owner, 7 Dec: "frost titan needs 3d vfx". The FROST TITAN skin (Christmas grind showpiece, 750 canes / Advent day 24)
-- wears its own always-on Blender-mesh VFX, like the North Star (vault GYM ARC/Art/FrostTitanVFX: sheet/frosttitan_vfx_
-- sheet_chatgpt.png, sheet/build_spec.json, build_ft_vfx.py -> GymAssets.FrostTitanVFX, pieces FT_*):
--   SHARDS    faceted ice shards (FT_Shard, FT_Twin) orbit the body at varied heights (hips to chest, never the face),
--             each tumbling and bobbing, with a faint cyan Neon shell; 6 on you and the statue, 3 on others / phones
--   RING      (founder review 7 Dec) a small pale-cyan see-through frost patch (FT_FrostRing, ~1.5x the stance) ringed by
--             small ice crystals (FT_Cluster), flush on the floor; grows while you stand still, stays and fades over 3 s
--             when you walk off
--   MIST      frost breath: a light white-cyan see-through puff (FT_Mist, Neon) leaves the mouth going forward every few
--             seconds; fades in ~1.1 s
--   FLAKES    snowflakes (FT_Flake) drift up round the legs
--   RIM       a cold blue rim glow: a Highlight outline (yours + the statue) / a cold PointLight (others)
-- Lift effects: Config.LiftFX kit "FrostTitan" (the Frost Shatter kit in the skin's colours), chosen by the worn skin.
-- Reduced Motion: half speed, no breath pulse, never frozen. LOD: 0 full, 1 ring + 3 shards, 2 nothing.
-- Every piece is anchored, non-colliding, moved in ONE RenderStepped per handle; no particles, no ViewportFrames.
-- API: local h = FrostTitanFX.Build(model, { others = bool, still = bool }); h:SetLOD(0..2); h:Destroy()
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local FrostTitanFX = {}
FrostTitanFX.__index = FrostTitanFX
FrostTitanFX.Skin = "Alter_FrostTitan"

local C = Color3.fromHex
local ICE_L, ICE_M, ICE_D, GLOW, SNOW = C("#DDF3FF"), C("#A8E2FF"), C("#5FB4EE"), C("#4FE3FF"), C("#F4FBFF")
local FROST, BREATH = C("#BFEFFF"), C("#D8F6FF") -- (founder review 7 Dec) pale cyan, never pure white; breath never dark
local GLASS, NEON, FF, SP = Enum.Material.Glass, Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.SmoothPlastic

local SPEC = {
	shards = 6, shardsLow = 3, orbitPeriod = 7.5, orbitR = 0.62, -- orbit radius x body height (outside the arms)
	shardLen = 0.31, -- x body height ((founder review 7 Dec) 1.3x: the hip shards were hard to see)
	-- (founder review 7 Dec) the crust: a small pale-cyan see-through frost patch (diameter = 0.5 x body height, about 1.5x the
	-- stance) ringed by small raised ice crystals, flush on the floor; it stays where you stood and fades over ringFade s
	ringR = 0.5, ringGrow = 1.4, ringFade = 3, ringAlpha = 0.4,
	clusters = 6, clustersLow = 3, clusterH = 0.075,
	breathEvery = 3.2, mistLife = 1.1, mistSize = 0.07,
	flakes = 4, flakeRise = 2.6,
}

local LIB = nil
local function lib()
	if LIB and LIB.Parent then return LIB end
	local ga = ReplicatedStorage:FindFirstChild("GymAssets")
	LIB = ga and ga:FindFirstChild("FrostTitanVFX")
	return LIB
end

local THEME = nil
pcall(function() THEME = require(ReplicatedStorage.Shared.UI.Theme) end)
local function reducedMotion(): boolean -- the game's Reduce Motion (settings.reduceMotion or Roblox's own), via Theme
	if not THEME or not THEME.ReducedMotion then return false end
	local ok, v = pcall(THEME.ReducedMotion)
	return ok and v == true
end

-- a piece cloned from the mesh library, longest side = `longest` studs (keeps the Blender proportions)
local function piece(name: string, longest: number, colour: Color3, material, transparency: number?, parent)
	local L = lib()
	local t = L and L:FindFirstChild(name)
	local p
	if t then
		p = t:Clone()
		local m = math.max(t.Size.X, t.Size.Y, t.Size.Z)
		p.Size = t.Size / m * longest
	else
		p = Instance.new("Part")
		p.Size = Vector3.new(0.3, 1, 0.3) * longest
	end
	for _, c in p:GetChildren() do c:Destroy() end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
	p.Color, p.Material, p.Transparency = colour, material, transparency or 0
	p.Name = name
	p.Parent = parent
	return p
end

local function floorUnder(model, root): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model, Workspace.CurrentCamera }
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -14, 0), params)
	return hit and hit.Position
end

function FrostTitanFX.Build(model: Model, opts)
	opts = opts or {}
	local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	local head = model:FindFirstChild("Head")
	if not root then return nil end
	local self = setmetatable({}, FrostTitanFX)
	self.model, self.lod, self.others, self.still = model, 0, opts.others == true, opts.still == true
	local folder = Instance.new("Folder")
	folder.Name = "FrostTitanFX"
	folder.Parent = Workspace.CurrentCamera -- client-only, never replicated, never hit by rays
	self.folder = folder
	local size = model:GetExtentsSize()
	local H = math.clamp(size.Y, 4, 30)
	self.H = H
	local low = self.others or require(ReplicatedStorage.Shared.LowEnd).IsLowEnd()

	-- shards: alternating long / twin, spaced round the orbit at hip..chest heights
	self.shards = {}
	local n = low and SPEC.shardsLow or SPEC.shards
	for i = 1, n do
		local twin = i % 2 == 0
		local p = piece(twin and "FT_Twin" or "FT_Shard", H * SPEC.shardLen * (twin and 0.7 or 1), i % 2 == 0 and ICE_D or ICE_M, SP, 0.05, folder) -- (Play 7 Dec) Glass read as white blobs: flat ice blue
		-- (founder review 7 Dec) a faint cyan glow: a Neon shell of the same mesh round each shard (not on others / phones)
		local glow = nil
		if not low then
			glow = piece(twin and "FT_Twin" or "FT_Shard", H * SPEC.shardLen * (twin and 0.7 or 1) * 1.22, GLOW, NEON, 0.8, folder)
		end
		table.insert(self.shards, { part = p, glow = glow, phase = (i - 1) / n, h = 0.24 + 0.27 * ((i * 0.618) % 1), tilt = math.rad(20 + 25 * ((i * 0.37) % 1)),
			spin = Vector3.new(0.7 + i * 0.13, 1.1, 0.4) })
	end
	-- the frost ring + clusters on the floor
	self.ring = piece("FT_FrostRing", H * SPEC.ringR, FROST, SP, 1, folder) -- (founder review 7 Dec) small, pale cyan, see-through
	self.ringSize = self.ring.Size
	self.clusters = {}
	local nc = low and SPEC.clustersLow or SPEC.clusters
	for i = 1, nc do
		local c = piece("FT_Cluster", H * SPEC.clusterH * (i % 2 == 0 and 0.8 or 1), ICE_M, SP, 1, folder)
		table.insert(self.clusters, { part = c, a = (i - 1) / nc * math.pi * 2 + 0.3, base = c.Size })
	end
	-- flakes
	self.flakes = {}
	if not low then
		for i = 1, SPEC.flakes do
			local f = piece("FT_Flake", H * 0.07, SNOW, NEON, 0.2, folder)
			table.insert(self.flakes, { part = f, phase = i / SPEC.flakes, a = i * 2.1 })
		end
	end
	-- mist puffs (pooled)
	self.mist = {}
	for i = 1, (low and 1 or 2) do
		-- (founder review 7 Dec) light, white-cyan, see-through: Neon never shades dark (SmoothPlastic / ForceField read grey)
		local m = piece("FT_Mist", H * SPEC.mistSize, BREATH, NEON, 1, folder)
		table.insert(self.mist, { part = m, t = 1e9 })
	end
	self.nextBreath = os.clock() + 1
	-- rim glow
	if not self.others then
		local hl = Instance.new("Highlight")
		hl.FillTransparency, hl.OutlineTransparency, hl.OutlineColor = 1, 0.35, GLOW
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Adornee = model
		hl.Parent = folder
		self.highlight = hl
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = ICE_M, H * 0.9, 0.9, false
	light.Parent = root
	self.light = light

	self.grow = self.still and 1 or 0
	self.ringAt = nil -- where the crust lies (it stays there while you walk off)
	self.t0 = os.clock()
	self.conn = RunService.RenderStepped:Connect(function(dt) self:_step(dt, root, head) end)
	return self
end

local function puff(self, from: Vector3, vel: Vector3, size: number)
	for _, m in self.mist do
		if m.t > SPEC.mistLife then
			m.t, m.from, m.vel, m.size = 0, from, vel, size
			return
		end
	end
end

function FrostTitanFX:_step(dt, root, head)
	if not root.Parent then return end
	local calm = reducedMotion()
	local k = calm and 0.5 or 1
	local now = os.clock() - self.t0
	local H, lod = self.H, self.lod
	local rootCF = root.CFrame
	local base = rootCF.Position - Vector3.new(0, (root.Size.Y / 2) + H * 0.3, 0)
	local floor = floorUnder(self.model, root) or base
	-- shards: orbit outside the body; above chest height they swing wide so nothing passes in front of the face
	for i, s in self.shards do
		local show = lod == 0 or (lod == 1 and i <= 3)
		s.part.Transparency = show and 0.05 or 1
		if s.glow then s.glow.Transparency = show and 0.8 or 1 end
		if show then
			local a = (s.phase + now * k / SPEC.orbitPeriod) * math.pi * 2
			local y = floor.Y + H * (s.h + 0.04 * math.sin(now * k * 1.7 + i))
			local r = H * SPEC.orbitR * (1 + 0.08 * math.sin(now * k * 0.9 + i * 1.3))
			local pos = Vector3.new(rootCF.Position.X + math.cos(a) * r, y, rootCF.Position.Z + math.sin(a) * r)
			s.part.CFrame = CFrame.new(pos) * CFrame.Angles(s.tilt, a, 0) * CFrame.Angles(now * k * s.spin.X, now * k * s.spin.Y, now * k * s.spin.Z)
			if s.glow then s.glow.CFrame = s.part.CFrame end
		end
	end
	-- ring ((founder review 7 Dec)): a small frost patch + a ring of little ice crystals, flush on the floor. Standing still it
	-- grows where you stand; walk off and it stays behind and fades over SPEC.ringFade s; stop somewhere new and a new one grows.
	local moving = not self.still and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 2
	if not moving then
		if self.ringAt and (self.ringAt - floor).Magnitude > H * SPEC.ringR * 0.3 then self.grow = 0 end -- stopped somewhere new
		self.ringAt = floor
		self.grow = math.min(1, self.grow + dt / SPEC.ringGrow)
	else
		self.grow = math.max(0, self.grow - dt / SPEC.ringFade)
	end
	local g = self.grow * self.grow * (3 - 2 * self.grow) -- smooth
	local at = self.ringAt or floor
	local showRing = lod <= 1 and g > 0.02
	local ringCF = CFrame.new(at + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, now * k * 0.05, 0) -- (bottom face ~0.02 over the floor: no z-fight)
	self.ring.Transparency = showRing and SPEC.ringAlpha + (1 - SPEC.ringAlpha) * (1 - g) or 1
	if showRing then
		local sc = 0.85 + 0.15 * g
		self.ring.Size = self.ringSize * Vector3.new(sc, 1, sc)
		self.ring.CFrame = ringCF
	end
	for i, c in self.clusters do
		local cg = math.clamp(g * 1.4 - 0.2 - (i % 3) * 0.08, 0, 1)
		local on = (lod == 0 or (lod == 1 and i % 2 == 1)) and cg > 0.02
		c.part.Transparency = on and 0.1 or 1
		if on then
			c.part.Size = c.base * (0.25 + 0.75 * cg)
			local r = H * SPEC.ringR * 0.5 * 0.82
			local a = c.a + now * k * 0.05
			c.part.CFrame = CFrame.new(at + Vector3.new(math.cos(a) * r, c.part.Size.Y * 0.42, math.sin(a) * r)) * CFrame.Angles(0, -a + i, 0)
		end
	end
	-- flakes drift up round the legs and fade
	for _, f in self.flakes do
		local u = (f.phase + now * k / SPEC.flakeRise) % 1
		f.part.Transparency = lod == 0 and (0.2 + 0.8 * u) or 1
		if lod == 0 then
			local a = f.a + u * 2
			local r = H * 0.32
			f.part.CFrame = CFrame.new(floor + Vector3.new(math.cos(a) * r, H * (0.05 + 0.4 * u), math.sin(a) * r)) * CFrame.Angles(u * 4, u * 6, 0)
		end
	end
	-- breath ((founder review 7 Dec)): forward from the mouth, barely sinking, so it never hangs in front of the chest; no
	-- shoulder puffs; light white-cyan Neon, see-through
	local clock = os.clock()
	if lod == 0 and head and not calm and clock > self.nextBreath then
		self.nextBreath = clock + SPEC.breathEvery * (0.85 + math.random() * 0.3)
		local mouth = head.CFrame * CFrame.new(0, -head.Size.Y * 0.28, -head.Size.Z * 0.6)
		-- (founder review 7 Dec, round 2) seen from the front a puff read as a grey disc on the shirt: only breathe when the
		-- camera is beside or behind the face, where the puff shows against the world as a side-on plume
		local cam = Workspace.CurrentCamera
		local look = head.CFrame.LookVector * Vector3.new(1, 0, 1)
		local toCam = cam and (cam.CFrame.Position - head.Position) * Vector3.new(1, 0, 1)
		local fromFront = toCam and toCam.Magnitude > 0.01 and look.Magnitude > 0.01 and look.Unit:Dot(toCam.Unit) > 0.45
		if not fromFront then
			puff(self, mouth.Position, (mouth.LookVector * 2.4 - Vector3.new(0, 0.25, 0)) * (H / 10), H * SPEC.mistSize)
		end
	end
	for _, m in self.mist do
		m.t += dt * k
		local u = m.t / SPEC.mistLife
		if u >= 1 or lod > 0 then
			m.part.Transparency = 1
		else
			m.part.Transparency = 0.78 + 0.22 * u
			m.part.Size = m.part.Size.Unit * m.size * (0.6 + 1.2 * u) * math.sqrt(3)
			m.part.CFrame = CFrame.new(m.from + m.vel * m.t) * CFrame.Angles(0, m.t * 1.5, m.t * 0.6)
		end
	end
	if self.highlight then self.highlight.Enabled = lod < 2 end
	self.light.Enabled = lod < 2
end

function FrostTitanFX:SetLOD(lod: number)
	self.lod = lod
end

function FrostTitanFX:Destroy()
	if self.conn then self.conn:Disconnect() end
	if self.folder then self.folder:Destroy() end
	if self.light then self.light:Destroy() end
end

return FrostTitanFX
]=====]; m.Parent = vfx
local sps = SP.StarterPlayerScripts
local c = sps:FindFirstChild("FrostTitanClient") or Instance.new("LocalScript")
c.Name = "FrostTitanClient"; c.Source = [=====[-- FrostTitanClient (LocalScript, StarterPlayer.StarterPlayerScripts). (7 Dec 2026, worker lift-fx)
-- Owner: "frost titan needs 3d vfx". Builds Shared.VFX.FrostTitanFX on every character wearing the FROST TITAN skin
-- (Player attribute "Alter" = "Alter_FrostTitan", BodyService) and on the Winter Yard statue (a Model named
-- "FrostTitanStatue" with the same "Alter" attribute; it can move between the Yard and Workspace.NPCs).
-- Cap (cheap phones, crowded gyms): yours LOD 0; others LOD 0 only for the nearest MAX_FULL within FULL studs,
-- LOD 1 up to MID studs, else LOD 2 (nothing). Settings "Others' Auras" Off / Low Graphics / Roblox graphics <= 3:
-- others LOD 2. The statue: LOD 0 within STATUE studs, else 2.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FrostTitanFX = require(Shared:WaitForChild("VFX"):WaitForChild("FrostTitanFX"))
local ClientData = require(Shared.ClientData)
local LowEnd = require(Shared.LowEnd)

local player = Players.LocalPlayer
local SKIN = FrostTitanFX.Skin
local FULL, MID, STATUE = 45, 90, 160
local EVERY = 0.3

local handles = {} -- [key: Player | Model] = { handle, model }

local function drop(key)
	local e = handles[key]
	if e then
		pcall(function() e.handle:Destroy() end)
		handles[key] = nil
	end
end

local function build(key, model, opts)
	drop(key)
	local ok, h = pcall(FrostTitanFX.Build, model, opts)
	if ok and h then
		handles[key] = { handle = h, model = model, statue = opts.still == true }
	elseif not ok then
		warn("[FrostTitanClient] " .. tostring(h))
	end
end

-- players: rebuild when the skin or the character changes (after the muscle meshes settle)
local function refresh(other: Player)
	local character = other.Character
	local wearing = other:GetAttribute("Alter") == SKIN and character and character:FindFirstChild("HumanoidRootPart")
	local e = handles[other]
	if not wearing then drop(other) return end
	if e and e.model == character then return end
	task.delay(1.2, function() -- the skin's body meshes arrive a moment after the attribute / spawn
		if other:GetAttribute("Alter") == SKIN and other.Character == character and character.Parent then
			build(other, character, { others = other ~= player })
		end
	end)
end

local function watch(other: Player)
	other:GetAttributeChangedSignal("Alter"):Connect(function() refresh(other) end)
	other.CharacterAdded:Connect(function() drop(other) refresh(other) end)
	refresh(other)
end
for _, p in Players:GetPlayers() do watch(p) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(drop)

-- the statue
local function statueAdded(d)
	if d:IsA("Model") and d.Name == "FrostTitanStatue" and d:GetAttribute("Alter") == SKIN and not handles[d] then
		task.spawn(function() -- (streaming: the root part can stream in after the model)
			local root = d:WaitForChild("HumanoidRootPart", 30)
			task.wait(1)
			if root and d.Parent and not handles[d] then build(d, d, { still = true }) end
		end)
	end
end
for _, d in Workspace:GetDescendants() do statueAdded(d) end
Workspace.DescendantAdded:Connect(statueAdded)

-- Studio test hook (founder review 7 Dec, the crowd cap): workspace attribute TestFrostWearers = n puts n client-only copies of
-- your character in two rows in front of you as other wearers, so the LOD cap can be seen. Studio only.
if RunService:IsStudio() then
	local function fakes()
		for key, e in handles do
			if e.fake then drop(key) pcall(function() key:Destroy() end) end
		end
		local n = Workspace:GetAttribute("TestFrostWearers")
		local character = player.Character
		if type(n) ~= "number" or n <= 0 or not character then return end
		character.Archivable = true
		for i = 1, n do
			local m = character:Clone()
			if not m then return end
			for _, s in m:GetDescendants() do
				if s:IsA("BaseScript") then s:Destroy() elseif s:IsA("BasePart") then s.Anchored = true end
			end
			m.Name = "FrostFake" .. i
			m:PivotTo(character:GetPivot() * CFrame.new((i - (n + 1) / 2) * 7, 0, -12 - (i % 2) * 14))
			m.Parent = Workspace
			local ok, h = pcall(FrostTitanFX.Build, m, { others = true })
			if ok and h then handles[m] = { handle = h, model = m, fake = true } end
		end
	end
	Workspace:GetAttributeChangedSignal("TestFrostWearers"):Connect(fakes)
	task.delay(4, fakes)
end

-- LOD + clean-up
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < EVERY then return end
	elapsed = 0
	local data = ClientData.IsLoaded() and ClientData.Get() or nil
	local settings = data and data.settings or {}
	local quality = UserSettings().GameSettings.SavedQualityLevel
	local lowQuality = quality ~= Enum.SavedQualitySetting.Automatic and quality.Value <= 3
	local othersOn = settings.otherAuras ~= "Off" and settings.lowGraphics ~= "On" and not lowQuality
	local camera = Workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position or Vector3.zero
	local maxFull = LowEnd.IsLowEnd() and 1 or 3
	local ranked = {}
	for key, e in handles do
		if not e.model.Parent then
			drop(key)
		elseif (typeof(key) == "Instance" and key:IsA("Player") and key ~= player) or e.fake then
			local root = e.model:FindFirstChild("HumanoidRootPart")
			table.insert(ranked, { key = key, d = root and (root.Position - eye).Magnitude or math.huge })
		end
	end
	table.sort(ranked, function(a, b) return a.d < b.d end)
	for i, r in ranked do
		local e = handles[r.key]
		local lod = if not othersOn or r.d > MID then 2 elseif r.d > FULL or i > maxFull then 1 else 0
		e.handle:SetLOD(lod)
	end
	for key, e in handles do
		if e.statue then
			local root = e.model:FindFirstChild("HumanoidRootPart")
			local d = root and (root.Position - eye).Magnitude or math.huge
			e.handle:SetLOD(if d > STATUE then 2 else 0)
		end
	end
end)
]=====]; c.Parent = sps
table.insert(log, "fx+client")
-- 3. the lift kit by skin (Config.LiftFX FrostTitan + BySkin, LiftFX.ForPlayer)
RS.Shared.Config.LiftFX.Source = [=====[-- Config.LiftFX (7 Dec 2026, worker lift-fx). LIFT EFFECT KITS for LIMITED auras.
-- Owner correction 7 Dec: lift effects are NOT sold on their own. Every LIMITED-stock aura comes with its own custom
-- Blender lift effects (rep pop, heavy-lift aura, CRITICAL ground shockwave + spikes + debris, set-done burst) that play
-- while that aura is WORN. The perk stays on the aura itself; nothing here changes EXP, coins or the CRITICAL chance.
-- Which kit plays (ForPlayer): the worn aura (Player attribute "Aura") -> Config.Auras.ById[id].liftfx / ByAura[id]; else the
-- worn skin (Player attribute "Alter") -> BySkin.
-- Meshes: ReplicatedStorage.GymAssets.LiftFXSets, 30 MeshParts "<Set>_<Piece>" (vault Art/LiftFX, v4 from the sheets).
-- A kit may borrow pieces from other sets (pieces = { Ring = "Galaxy_Ring" }) and tint single pieces (tint = { Bit = c }).
-- Ready kits for the next limited auras: Frost, Inferno, Thunder, Galaxy, Gold (themes only; wire one by adding
-- liftfx = "<kit>" to that aura in Config.Auras).
local LiftFX = {}

LiftFX.OthersMaxActive = 4 -- others' kit effects playing at once on one client; more = the default effect (no spam)
LiftFX.OthersMaxDistance = 70 -- others further away get the default effect

-- c1 = hot core (Neon), c2 = outer body (ForceField / Glass), c3 = deep / floor groove
LiftFX.Sets = {
	-- (7 Dec, with worker north-star) North Star = the CHRISTMAS limited. Christmas: tree-top gold star, red + evergreen,
	-- snow white (owner: "the north star aura rn dont have christmas theme colors"; same values as the aura). Star-crest
	-- shockwave (Galaxy ring, 4 star crests) in red with a gold core, green floor glow, red crystal spikes, gold star sparks,
	-- red shell with a green inner shell, gold star burst.
	NorthStar = {
		name = "NORTH STAR", line = "star-crest shockwave + gold starfall sparks",
		c1 = Color3.fromHex("F4FBFF"), c2 = Color3.fromHex("D7263D"), c3 = Color3.fromHex("0B5A2B"),
		pieces = { Ring = "Galaxy_Ring", Floor = "Galaxy_Floor", Spike = "Frost_Spike", Bit = "Galaxy_Bit", Aura = "Frost_Aura", Emblem = "Galaxy_Emblem" },
		tint = { RingCore = Color3.fromHex("FFC94D"), Floor = Color3.fromHex("1E9E4A"), Bit = Color3.fromHex("FFC94D"),
			AuraInner = Color3.fromHex("23A455"), Emblem = Color3.fromHex("FFC94D") },
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Neon,
	},
	-- (7 Dec, owner: "frost titan needs 3d vfx") the FROST TITAN skin's kit = Frost Shatter in the skin's colours (ice body
	-- #3A72B8, glossy shells #B8D8FF, cyan bands #4FE3FF): chosen by the worn SKIN (BySkin), not an aura
	FrostTitan = {
		name = "FROST TITAN", line = "ice spikes, a frost crust and crystal shards on every CRITICAL",
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FD4FF"), c3 = Color3.fromHex("2A5C9E"),
		pieces = { Ring = "Frost_Ring", Floor = "Frost_Floor", Spike = "Frost_Spike", Bit = "Frost_Bit", Aura = "Frost_Aura", Emblem = "Frost_Emblem" },
		tint = { RingCore = Color3.fromHex("4FE3FF"), Floor = Color3.fromHex("A8E2FF"), AuraInner = Color3.fromHex("B8D8FF") },
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
	},
	Frost = {
		name = "FROST SHATTER", line = "Ice spikes burst from the floor on every CRITICAL",
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("3E86C8"),
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
	},
	Inferno = {
		name = "INFERNO STOMP", line = "Flames erupt and lava cracks the floor",
		c1 = Color3.fromHex("FFD27A"), c2 = Color3.fromHex("FF6A1A"), c3 = Color3.fromHex("B3201A"),
		spikes = 6, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Basalt,
	},
	Thunder = {
		name = "THUNDER SLAM", line = "Lightning strikes down on your lift",
		c1 = Color3.fromHex("F4FCFF"), c2 = Color3.fromHex("7FE6FF"), c3 = Color3.fromHex("6A5CFF"),
		spikes = 3, spikeMode = "strike", bits = 8, bitMaterial = Enum.Material.Neon,
	},
	Galaxy = {
		name = "GALAXY RIFT", line = "A star rift opens under your feet",
		c1 = Color3.fromHex("FFE9FF"), c2 = Color3.fromHex("A77BFF"), c3 = Color3.fromHex("3B1E7A"),
		spikes = 5, spikeMode = "rise", bits = 7, bitMaterial = Enum.Material.Neon,
	},
	Gold = {
		name = "GOLD TITAN", line = "Gold pillars and a crown for the strongest lifts",
		c1 = Color3.fromHex("FFF3C4"), c2 = Color3.fromHex("FFC94D"), c3 = Color3.fromHex("8A5A12"),
		spikes = 6, spikeMode = "rise", bits = 8, bitMaterial = Enum.Material.Metal,
	},
}

-- fallback map (aura id -> kit) for auras whose Config.Auras entry has no `liftfx` field yet
LiftFX.ByAura = { NorthStar = "NorthStar" }
-- (7 Dec) skins with their own kit: the player's "Alter" attribute (BodyService: "Alter_<variant id>") -> kit
LiftFX.BySkin = { Alter_FrostTitan = "FrostTitan" }

-- the kit a player shows: the worn limited AURA's kit first, else the worn SKIN's
function LiftFX.ForPlayer(player): string?
	if not player then return nil end
	local kit = LiftFX.ForAura(player:GetAttribute("Aura"))
	if kit then return kit end
	kit = LiftFX.BySkin[player:GetAttribute("Alter") or ""]
	return kit and LiftFX.Sets[kit] and kit or nil
end

function LiftFX.ForAura(auraId: string?): string?
	if not auraId or auraId == "" then return nil end
	local kit
	pcall(function()
		local Auras = require(script.Parent.Auras)
		local a = Auras.ById and Auras.ById[auraId]
		kit = a and (a.liftfx or a.LiftFX)
	end)
	kit = kit or LiftFX.ByAura[auraId]
	return kit and LiftFX.Sets[kit] and kit or nil
end

-- a kit's mesh name for a piece (its own "<Kit>_<Piece>" or a borrowed one) and a piece's colour
function LiftFX.Piece(set, key: string, piece: string): string
	return (set.pieces and set.pieces[piece]) or (key .. "_" .. piece)
end

function LiftFX.Tint(set, piece: string, default: Color3): Color3
	return (set.tint and set.tint[piece]) or default
end

return LiftFX
]=====]
RS.Shared.VFX.LiftFX.Source = [=====[-- LiftFX (6 Dec, owner: "put some vfx by modelling the vfx in blender with vfx animation")
-- The lift effects are meshes modelled AND animated in Blender (vault GYM ARC/Art/VFX/lift_vfx.py): the meshes live in
-- ReplicatedStorage.GymAssets.LiftVFX (asset 88403009026307), and each piece plays its own Blender keyframes (Curves,
-- sampled at 30 fps: scale x/y/up + alpha). Client only, short-lived parts in workspace.LiftVFX, one shared updater.
--   Critical(character, ignore)   the CRITICAL lockout: shock ring + ground crack + debris + a short camera kick
--   Drive(character, crit)        the drive of a heavy / CRITICAL rep: power aura (+ speed lines on a CRITICAL)
--   Sweat(character, n)           sweat drops flicked off the head (heavy / low-stamina lockouts)
--   Steam(character)              an exhale of steam at the end of a set
-- One grammar (K06): anticipation in the rep itself, the white-hot moment at lockout, a short fade. No sunburst rays.
-- v3 (7 Dec, worker lift-fx, owner: "exclusive vfx change these lifting vfx ... more 3d modeled vfx in blender"):
--   LIFT FX sets (Config.LiftFX). If the lifter's Player has attribute LiftFX = <set key>, Drive / Critical / Steam play
--   that set's own Blender meshes (GymAssets.LiftFXSets: <Set>_Ring/_Floor/_Spike/_Bit/_Aura/_Emblem, vault
--   Art/LiftFX/build_liftfx_sets.py) instead of the default ones. Rep(character) = a small set-coloured rep pop (yours
--   only). Preview(character, key) plays the whole set once (Store try-on). Others: max Config.LiftFX.OthersMaxActive
--   set effects at once and only within OthersMaxDistance; past that they get the default effect (no spam).
--   Reduce Motion (the game's setting, Theme.ReducedMotion): no camera kick, no Neon flash core, 0.65 size, slower
--   (0.7 speed), never frozen.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CURVES = require(script:WaitForChild("Curves"))
local LIB = ReplicatedStorage:WaitForChild("GymAssets"):WaitForChild("LiftVFX")
local PUFF = "rbxassetid://103857845686175" -- the toon puff flipbook (DrinkFX)

local GOLD = Color3.fromRGB(255, 214, 120) -- (a warm white-gold: pure gold Neon clipped to a flat yellow blob on screen)
local HOT = Color3.fromRGB(255, 110, 25) -- (255,150,50 Neon read as plain yellow in Play)
local AURA_HEAVY = Color3.fromRGB(70, 140, 255) -- (6 Dec, studio-queue: the pale 150/215/255 at 0.55 washed a row lifter white) a deeper blue
local SWEAT = Color3.fromRGB(138, 210, 245) -- (v2, design sheet: #8AD2F5)
-- v2 colours from the Gemini design sheet (vault Art/VFX/sheet/build_spec.json)
local RING_CORE = Color3.fromHex("FFFDF2")
local RING_OUTER = Color3.fromHex("F5D48E")
local CRACK_DARK = Color3.fromHex("3A1614")
local CRACK_CORE = Color3.fromHex("FF6A1A")
local SHARD = Color3.fromHex("676B72")
local AURA_CRIT = Color3.fromHex("F6C453")

-- v3: LIFT FX sets
local SETCFG = nil
pcall(function() SETCFG = require(ReplicatedStorage.Shared.Config.LiftFX) end)
local SETLIB = ReplicatedStorage:WaitForChild("GymAssets"):FindFirstChild("LiftFXSets")
local THEME = nil
pcall(function() THEME = require(ReplicatedStorage.Shared.UI.Theme) end)
-- extra curves (t, sx, sy, up, alpha), same format as the Blender ones
local EXTRA = {
	-- spikes / pillars / flames erupt from the floor, hold, sink and fade (gone by 0.62 s)
	Rise = { { 0, 1, 1, 0.05, 1 }, { 0.06, 1.05, 1.05, 1.15, 1 }, { 0.12, 1, 1, 0.95, 1 }, { 0.18, 1, 1, 1, 1 },
		{ 0.36, 1, 1, 0.98, 0.9 }, { 0.5, 0.92, 0.92, 0.55, 0.45 }, { 0.62, 0.85, 0.85, 0.2, 0 } },
	-- a bolt / emblem pops in, settles, fades (gone by 0.7 s)
	Pop = { { 0, 0.2, 0.2, 0.2, 1 }, { 0.07, 1.18, 1.18, 1.18, 1 }, { 0.14, 0.96, 0.96, 0.96, 1 }, { 0.2, 1, 1, 1, 1 },
		{ 0.45, 1.02, 1.02, 1.02, 0.85 }, { 0.7, 1.08, 1.08, 1.08, 0 } },
	-- a strike: full size at once, flickers, gone by 0.32 s
	Strike = { { 0, 1, 1, 1, 1 }, { 0.05, 1, 1, 1, 0.55 }, { 0.08, 1, 1, 1, 1 }, { 0.16, 1, 1, 1, 0.9 }, { 0.32, 1, 1, 1, 0 } },
	-- the small rep pop ring (0.35 s)
	RepPop = { { 0, 0.35, 0.35, 1.3, 0.9 }, { 0.08, 0.75, 0.75, 1, 0.8 }, { 0.2, 0.95, 0.95, 0.8, 0.35 }, { 0.35, 1.05, 1.05, 0.6, 0 } },
	-- debris: alpha only (the move function flies it)
	Bit = { { 0, 1, 1, 1, 1 }, { 0.45, 1, 1, 1, 1 }, { 0.6, 0.6, 0.6, 0.6, 0 } },
}

local LiftFX = {}
local active = {}
local folder: Folder? = nil
local conn: RBXScriptConnection? = nil

local function reducedMotion(): boolean
	if THEME and THEME.ReducedMotion then
		local ok, on = pcall(THEME.ReducedMotion)
		if ok and on then return true end
	end
	local ok, on = pcall(function() return GuiService.ReducedMotionEnabled end)
	return ok and on == true
end

local function getFolder(): Folder
	if folder and folder.Parent then return folder end
	folder = Instance.new("Folder")
	folder.Name = "LiftVFX"
	folder.Parent = workspace
	return folder
end

local function sample(curve, t: number)
	local n = #curve
	if t >= curve[n][1] then local k = curve[n] return k[2], k[3], k[4], k[5], true end
	for i = 2, n do
		local b = curve[i]
		if t < b[1] then
			local a = curve[i - 1]
			local f = (t - a[1]) / (b[1] - a[1])
			return a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f, a[5] + (b[5] - a[5]) * f, false
		end
	end
	local k = curve[1]
	return k[2], k[3], k[4], k[5], false
end

local function step()
	local now = os.clock()
	for i = #active, 1, -1 do
		local e = active[i]
		local t = (now - e.t0) * e.speed
		if t < 0 then continue end
		local sx, sy, sz, a, finished = sample(e.curve, t)
		local part = e.part
		if finished or not part.Parent then
			part:Destroy()
			table.remove(active, i)
			if e.onDone then e.onDone() end
			continue
		end
		-- Blender is Z-up: its x / y / up scale -> Roblox X / Z / Y
		part.Size = Vector3.new(math.max(e.base.X * sx, 0.01), math.max(e.base.Y * sz, 0.01), math.max(e.base.Z * sy, 0.01))
		part.Transparency = 1 - math.clamp(a, 0, 1) * e.alpha
		if e.move then part.CFrame = e.move(t, e) end
	end
	if #active == 0 and conn then
		conn:Disconnect()
		conn = nil
	end
end

local function spawn(name: string, cframe: CFrame, base: Vector3, color: Color3, alpha: number, opts)
	local template = LIB:FindFirstChild(name) or (SETLIB and SETLIB:FindFirstChild(name))
	if not template then return nil end
	local curve = CURVES[opts and opts.curve or name] or EXTRA[opts and opts.curve or name]
	if not curve then return nil end
	local part = template:Clone()
	part.Color = color
	part.CFrame = cframe
	part.Size = Vector3.new(0.01, 0.01, 0.01)
	part.Transparency = 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	if opts and opts.material then part.Material = opts.material end
	part.Parent = getFolder()
	local e = { part = part, curve = curve, base = base, alpha = alpha, t0 = os.clock() + (opts and opts.delay or 0),
		speed = opts and opts.speed or 1, move = opts and opts.move, cf = cframe }
	if opts then for k, v in pairs(opts) do if e[k] == nil then e[k] = v end end end
	table.insert(active, e)
	if not conn then conn = RunService.RenderStepped:Connect(step) end
	return e
end

local function bodyScale(character): number
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root and math.clamp(root.Size.Y / 2, 0.6, 3) or 1
end

-- the floor under the lifter's feet (every character ignored; a lifting platform counts as floor, so the crack is never
-- hidden under it), or the feet if nothing is hit
local function floorAt(character, ignore): Vector3?
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	ignore = nil
	local from = root.Position
	for _, name in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = character:FindFirstChild(name)
		if foot and foot.Position.Y < from.Y then from = foot.Position end
	end
	from += Vector3.new(0, 1, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list = { getFolder() }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(list, p.Character) end end
	if ignore then table.insert(list, ignore) end
	params.FilterDescendantsInstances = list
	local hit = workspace:Raycast(from, Vector3.new(0, -14, 0), params)
	return hit and hit.Position or (root.Position - Vector3.new(0, 3 * bodyScale(character), 0))
end

local kick = nil
local function cameraKick(power: number)
	if reducedMotion() then return end
	kick = { t0 = os.clock(), power = power }
	RunService:UnbindFromRenderStep("LiftFXKick")
	RunService:BindToRenderStep("LiftFXKick", Enum.RenderPriority.Camera.Value + 1, function()
		local camera = workspace.CurrentCamera
		local t = os.clock() - kick.t0
		if t > 0.3 or not camera then
			RunService:UnbindFromRenderStep("LiftFXKick")
			return
		end
		local d = (1 - t / 0.3) ^ 2 * kick.power
		camera.CFrame *= CFrame.new(math.sin(t * 61) * 0.12 * d, -math.abs(math.sin(t * 47)) * 0.18 * d, 0)
	end)
end

-- ===================================================================== v3: LIFT FX sets
local othersActive = 0
local forced = {} -- [character] = set key (Store preview)

local function setFor(character, isLocal: boolean?)
	if not SETCFG or not SETLIB then return nil end
	local key = forced[character]
	if not key then
		local player = Players:GetPlayerFromCharacter(character)
		key = player and SETCFG.ForPlayer(player) -- (7 Dec) the worn LIMITED aura's kit, else the worn skin's (Frost Titan)
	end
	local set = key and key ~= "" and SETCFG.Sets[key]
	if not set or not SETLIB:FindFirstChild(SETCFG.Piece(set, key, "Ring")) then return nil end
	return set, key
end

-- others' set effects: capped and only near the camera (else the default plays)
local function othersOk(character): boolean
	if not SETCFG then return false end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	if not root or not camera or (camera.CFrame.Position - root.Position).Magnitude > SETCFG.OthersMaxDistance then return false end
	return othersActive < SETCFG.OthersMaxActive
end

local function claimOther(seconds: number)
	othersActive += 1
	task.delay(seconds, function() othersActive -= 1 end)
end

-- a set piece's size with its Blender proportions (the template keeps the mesh's ratio), longest side = `longest`
local function dims(name: string, longest: number): Vector3
	local t = SETLIB and SETLIB:FindFirstChild(name)
	if not t then return Vector3.one * longest end
	local m = math.max(t.Size.X, t.Size.Y, t.Size.Z)
	return t.Size / m * longest
end

local function look()
	local calm = reducedMotion()
	return calm, (calm and 0.65 or 1), (calm and 0.7 or 1)
end

local function setCritical(character, set, key, isLocal)
	local ground = floorAt(character)
	if not ground then return end
	local calm, k, speed = look()
	local s = bodyScale(character) * k
	local flat = CFrame.new(ground)
	local turn = CFrame.Angles(0, math.random() * math.pi * 2, 0)
	-- ring: an outer ForceField body + a hot Neon core (no Neon core with Reduce Motion: no flash)
	spawn(SETCFG.Piece(set, key, "Ring"), flat * CFrame.new(0, 0.35 * s, 0) * turn, dims(SETCFG.Piece(set, key, "Ring"), 8 * s), set.c2, 0.85,
		{ curve = "ShockRing", material = Enum.Material.ForceField, speed = speed * 1.3 })
	if not calm then
		spawn(SETCFG.Piece(set, key, "Ring"), flat * CFrame.new(0, 0.25 * s, 0) * turn, dims(SETCFG.Piece(set, key, "Ring"), 5.6 * s) * Vector3.new(1, 0.22, 1), SETCFG.Tint(set, "RingCore", set.c1), 0.6, -- (north-star play 7 Dec) flat: a full-height crown core read as a yellow band at the hips
			{ curve = "ShockRing", material = Enum.Material.Neon, speed = 1.35 })
	end
	-- the floor mark: a dark groove under a set-coloured glow
	spawn(SETCFG.Piece(set, key, "Floor"), flat * CFrame.new(0, 0.04, 0) * turn, dims(SETCFG.Piece(set, key, "Floor"), 8.6 * s) + Vector3.new(0, 0.02, 0), set.c3, 0.9,
		{ curve = "CrackDark", material = Enum.Material.SmoothPlastic, speed = speed })
	spawn(SETCFG.Piece(set, key, "Floor"), flat * CFrame.new(0, 0.07, 0) * turn, dims(SETCFG.Piece(set, key, "Floor"), 8.2 * s) + Vector3.new(0, 0.05, 0), SETCFG.Tint(set, "Floor", set.c2), 1,
		{ curve = "GroundCrack", material = calm and Enum.Material.SmoothPlastic or Enum.Material.Neon, speed = speed })
	-- spikes: rise from the floor in a ring around the lifter (Thunder: bolts strike down)
	-- (owner eye) spikes and bolts fill the far 240 degrees only: nothing stands between the camera and the lifter
	local n = set.spikes or 5
	local camera = workspace.CurrentCamera
	local toCam = camera and (camera.CFrame.Position - ground) or Vector3.new(0, 0, 1)
	local camA = math.atan2(toCam.Z, toCam.X)
	for i = 1, n do
		local a = camA + math.rad(60) + ((i - 0.5) / n) * math.rad(240) + (math.random() - 0.5) * 0.25
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local at = ground + dir * (2.6 + math.random() * 0.6) * s
		if set.spikeMode == "strike" then
			local h = 7 * s
			at = ground + dir * 3.6 * s
			local cf = CFrame.lookAt(at, at - dir) * CFrame.new(0, h / 2, 0)
			spawn(SETCFG.Piece(set, key, "Spike"), cf, dims(SETCFG.Piece(set, key, "Spike"), h) * Vector3.new(0.6, 1, 1), set.c1, 0.95,
				{ curve = "Strike", material = calm and Enum.Material.SmoothPlastic or Enum.Material.Neon, delay = (i - 1) * 0.05, speed = speed })
		else
			local h = (1.5 + math.random() * 0.9) * s -- (founder 7 Dec) knee-to-waist high: never over the face
			local lean = CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, -0.32) -- lean outward
			local base = CFrame.new(at) * lean
			spawn(SETCFG.Piece(set, key, "Spike"), base * CFrame.new(0, h / 2, 0), dims(SETCFG.Piece(set, key, "Spike"), h), set.c2, 0.95,
				{ curve = "Rise", material = set.bitMaterial == Enum.Material.Metal and Enum.Material.Metal or Enum.Material.Glass,
					delay = (i % 2) * 0.03, speed = speed * 1.6, -- gone by ~0.39 s
					move = function(t, e) return base * CFrame.new(0, e.part.Size.Y / 2, 0) end })
		end
	end
	if isLocal ~= false then
		for i = 1, set.bits or 6 do
			local angle = (i / (set.bits or 6)) * math.pi * 2 + math.random() * 0.8
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local out, up = (7 + math.random() * 5) * s, (13 + math.random() * 6) * s
			local spin = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
			local origin = ground + dir * 1.2 * s
			spawn(SETCFG.Piece(set, key, "Bit"), CFrame.new(origin), dims(SETCFG.Piece(set, key, "Bit"), 0.9 * s), SETCFG.Tint(set, "Bit", set.c1), 1, {
				curve = "Bit", material = set.bitMaterial, speed = speed,
				move = function(t)
					local y = up * t - 0.5 * 60 * t * t
					return CFrame.new(origin + dir * out * t + Vector3.new(0, math.max(y, 0) + 0.3 * s, 0)) * spin * CFrame.Angles(t * 9, t * 5, 0)
				end,
			})
		end
		cameraKick(1)
	end
end

local function setDrive(character, set, key, crit)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local calm, k, speed = look()
	local s = bodyScale(character)
	local feet = function() return root.CFrame * CFrame.new(0, -3 * s, 0) end
	local alpha = crit and (calm and 0.4 or 0.55) or 0.3 -- (founder 7 Dec) the lifter stays readable through the shells
	for i, mul in ipairs({ 1, 0.86 }) do
		local dir = i == 1 and 1 or -1
		spawn(SETCFG.Piece(set, key, "Aura"), feet(), dims(SETCFG.Piece(set, key, "Aura"), 6.2 * s * mul * (crit and 1.1 or 1)), i == 1 and set.c2 or SETCFG.Tint(set, "AuraInner", set.c1), alpha * (i == 1 and 1 or 0.7), {
			curve = i == 1 and "AuraShellA" or "AuraShellB", material = Enum.Material.ForceField, speed = speed,
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, dir * t * 5, 0) end,
		})
	end
	if crit then
		spawn("SpeedLines", feet(), Vector3.new(6.5, 6, 6.5) * s, set.c1, calm and 0.45 or 0.8, { speed = speed,
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, t * 2, 0) end,
		})
	end
end

local function setFinish(character, set, key)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local calm, k, speed = look()
	local s = bodyScale(character) * k
	local above = function() return CFrame.new(head.Position + Vector3.new(0, 2.6 * s, 0)) end
	local face = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or head.Position + Vector3.new(0, 0, -5)
	spawn(SETCFG.Piece(set, key, "Emblem"), above(), dims(SETCFG.Piece(set, key, "Emblem"), 2.2 * s), SETCFG.Tint(set, "Emblem", set.c2), 1, {
		curve = "Pop", material = set.bitMaterial == Enum.Material.Metal and Enum.Material.Metal or Enum.Material.Glass, speed = speed,
		move = function(t)
			local p = above().Position + Vector3.new(0, t * 1.2 * s, 0)
			local flatFace = Vector3.new(face.X, p.Y, face.Z)
			return CFrame.lookAt(p, flatFace) * CFrame.Angles(0, if calm then 0 else math.sin(t * 6) * 0.5, 0)
		end,
	})
end

-- ===================================================================== public
-- the CRITICAL lockout. local = the lifter is you (camera kick + debris); others get the ring and the crack only
function LiftFX.Critical(character, ignore, isLocal: boolean?)
	local set, key = setFor(character)
	if set and (isLocal ~= false or othersOk(character)) then
		if isLocal == false then claimOther(0.8) end
		return setCritical(character, set, key, isLocal)
	end
	local ground = floorAt(character, ignore)
	if not ground then return end
	local s = bodyScale(character)
	local flat = CFrame.new(ground)
	-- (6 Dec key-pose sheet check: 15 / 10 studs read as a white disc; the build spec says 7.2 wide, crack 8)
	spawn("ShockRing", flat * CFrame.new(0, 0.3, 0), Vector3.new(7.6, 1.2, 7.6) * s, RING_OUTER, 0.7, { material = Enum.Material.ForceField })
	spawn("ShockRing", flat * CFrame.new(0, 0.2, 0), Vector3.new(5.4, 0.8, 5.4) * s, RING_CORE, 0.55, { speed = 1.35 })
	-- the crack is 3 layers (sheet): a dark scorched groove, a hot glowing core on top, a dented crater in the middle
	local turn = CFrame.Angles(0, math.random() * math.pi * 2, 0)
	spawn("Crater", flat * CFrame.new(0, 0.02, 0) * turn, Vector3.new(2.6, 0.12, 2.6) * s, CRACK_DARK, 0.85, { material = Enum.Material.SmoothPlastic })
	spawn("CrackDark", flat * CFrame.new(0, 0.03, 0) * turn, Vector3.new(8, 0.02, 8) * s, CRACK_DARK, 0.9, { material = Enum.Material.SmoothPlastic })
	spawn("GroundCrack", flat * CFrame.new(0, 0.05, 0) * turn, Vector3.new(8, 0.02, 8) * s, CRACK_CORE, 1)
	if isLocal ~= false then
		for i = 1, 5 do
			local angle = (i / 5) * math.pi * 2 + math.random() * 0.8
			local dir = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local out, up = (7 + math.random() * 5) * s, (13 + math.random() * 6) * s
			local spin = CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
			local origin = ground + dir * 1.2 * s
			spawn("Shard" .. (i % 3 + 1), CFrame.new(origin), Vector3.new(0.9, 0.3, 0.75) * s, SHARD, 1, {
				material = Enum.Material.Slate,
				move = function(t)
					local y = up * t - 0.5 * 60 * t * t
					return CFrame.new(origin + dir * out * t + Vector3.new(0, math.max(y, 0) + 0.3 * s, 0)) * spin * CFrame.Angles(t * 9, t * 5, 0)
				end,
			})
		end
		cameraKick(1)
	end
end

-- the drive of a heavy rep (a faint cool aura) or a CRITICAL (gold aura + speed lines), riding with the lifter
function LiftFX.Drive(character, crit: boolean?)
	local set, key = setFor(character)
	if set then
		local mine = character == (Players.LocalPlayer and Players.LocalPlayer.Character)
		if mine or othersOk(character) then
			if not mine then claimOther(0.6) end
			return setDrive(character, set, key, crit)
		end
	end
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local s = bodyScale(character)
	local feet = function() return root.CFrame * CFrame.new(0, -3 * s, 0) end
	local color = crit and AURA_CRIT or AURA_HEAVY
	local alpha = crit and 1 or 0.3 -- (6 Dec, studio-queue: 0.55 = the lifter's body went white through two ForceField shells)
	local spin = 0
	for i, name in ipairs({ "AuraShellA", "AuraShellB" }) do
		local dir = i == 1 and 1 or -1
		spawn(name, feet(), Vector3.new(5.2, 7.5, 5.2) * s * (crit and 1.1 or 1), color, alpha, {
			material = Enum.Material.ForceField,
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, dir * (t * 5 + spin), 0) end,
		})
	end
	if crit then
		spawn("SpeedLines", feet(), Vector3.new(6.5, 6, 6.5) * s, Color3.new(1, 1, 1), 0.8, {
			move = function(t, e) return feet() * CFrame.new(0, e.part.Size.Y / 2, 0) * CFrame.Angles(0, t * 2, 0) end,
		})
	end
end

-- (v3) a small set-coloured pop at the feet on each of YOUR reps (only with a set equipped; others never see it)
function LiftFX.Rep(character)
	local set, key = setFor(character)
	if not set then return end
	local ground = floorAt(character)
	if not ground then return end
	local calm, k, speed = look()
	local s = bodyScale(character) * k
	spawn(SETCFG.Piece(set, key, "Ring"), CFrame.new(ground) * CFrame.new(0, 0.2 * s, 0) * CFrame.Angles(0, math.random() * 6.28, 0),
		dims(SETCFG.Piece(set, key, "Ring"), 4.2 * s), set.c2, calm and 0.3 or 0.45, { curve = "RepPop", material = Enum.Material.ForceField, speed = speed })
end

-- sweat drops flicked off the head, arcing out and down
function LiftFX.Sweat(character, n: number?)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local s = bodyScale(character)
	for _ = 1, n or 3 do
		local angle = math.random() * math.pi * 2
		local dir = (head.CFrame.RightVector * math.cos(angle) + head.CFrame.LookVector * math.sin(angle) * 0.5).Unit
		local origin = head.Position + Vector3.new(0, 0.3 * s, 0)
		local out, up = (3 + math.random() * 2) * s, (6 + math.random() * 3) * s
		spawn("SweatDrop", CFrame.new(origin), Vector3.new(0.22, 0.42, 0.22) * s, SWEAT, 0.9, {
			material = Enum.Material.Glass,
			move = function(t)
				local vel = dir * out + Vector3.new(0, up - 40 * t, 0)
				local pos = origin + dir * out * t + Vector3.new(0, up * t - 20 * t * t, 0)
				return CFrame.lookAt(pos, pos + vel) * CFrame.Angles(-math.pi / 2, 0, 0)
			end,
		})
	end
end

-- a breath of steam out of the mouth (set done); (v3) with a set equipped, the set's emblem pops over the head too
function LiftFX.Steam(character)
	local head = character and character:FindFirstChild("Head")
	if not head then return end
	local set, key = setFor(character)
	if set then setFinish(character, set, key) end
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, -0.1, -0.6)
	attachment.Parent = head
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = PUFF
	emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	emitter.Color = ColorSequence.new(set and set.c1 or Color3.fromRGB(235, 240, 245))
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1.8) })
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	emitter.Lifetime = NumberRange.new(0.7, 0.9)
	emitter.Speed = NumberRange.new(3, 5)
	emitter.Acceleration = Vector3.new(0, 4, 0)
	emitter.Drag = 3
	emitter.EmissionDirection = Enum.NormalId.Front
	emitter.SpreadAngle = Vector2.new(20, 20)
	emitter.Rate = 0
	emitter.LightInfluence = 0.4
	emitter.Parent = attachment
	emitter:Emit(3)
	game:GetService("Debris"):AddItem(attachment, 1.2)
end

-- (v3) Store try-on (the aura card preview): plays kit `key` once on `character` (heavy drive, CRITICAL drive + impact, set-done emblem)
function LiftFX.Preview(character, key: string)
	if not (SETCFG and SETCFG.Sets[key]) then return { Destroy = function() end } end
	forced[character] = key
	task.spawn(function()
		LiftFX.Drive(character, false)
		task.wait(0.7)
		LiftFX.Rep(character)
		task.wait(0.5)
		LiftFX.Drive(character, true)
		task.wait(0.45)
		LiftFX.Critical(character, nil, true)
		task.wait(1.1)
		LiftFX.Steam(character)
		task.wait(0.8)
		if forced[character] == key then forced[character] = nil end
	end)
	-- stops by itself after ~3.6 s; :Destroy() ends the forced look early (pieces already spawned fade out on their own)
	return { Destroy = function() if forced[character] == key then forced[character] = nil end end }
end

return LiftFX
]=====]
table.insert(log, "liftkit")
local lib = RS.GymAssets:FindFirstChild("FrostTitanVFX")
table.insert(log, "lib:" .. (lib and #lib:GetChildren() or -1))
return table.concat(log, ", ")
