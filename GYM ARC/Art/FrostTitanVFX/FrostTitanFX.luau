-- FrostTitanFX (ModuleScript, ReplicatedStorage.Shared.VFX.FrostTitanFX). CLIENT ONLY. (7 Dec 2026, worker lift-fx)
-- Owner, 7 Dec: "frost titan needs 3d vfx". The FROST TITAN skin (Christmas grind showpiece, 750 canes / Advent day 24)
-- wears its own always-on Blender-mesh VFX, like the North Star (vault GYM ARC/Art/FrostTitanVFX: sheet/frosttitan_vfx_
-- sheet_chatgpt.png, sheet/build_spec.json, build_ft_vfx.py -> GymAssets.FrostTitanVFX, pieces FT_*):
--   SHARDS    faceted ice shards (FT_Shard, FT_Twin) orbit the body at varied heights (hips to chest, never the face),
--             each tumbling and bobbing; 6 on you and the statue, 3 on others / phones
--   RING      a jagged frost crust (FT_FrostRing) spreads on the floor where it stands: grows while you stand still,
--             shrinks back while you walk; crystal clusters (FT_Cluster) grow out of it
--   MIST      frost breath: a small mist puff (FT_Mist) leaves the mouth going forward and DOWN every few seconds, and one
--             rolls off each shoulder; fades in ~1.2 s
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
local GLASS, NEON, FF, SP = Enum.Material.Glass, Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.SmoothPlastic

local SPEC = {
	shards = 6, shardsLow = 3, orbitPeriod = 7.5, orbitR = 0.62, -- orbit radius x body height (outside the arms)
	shardLen = 0.24, -- x body height
	ringR = 1.0, ringGrow = 1.4, ringShrink = 0.6, -- ring diameter x body height; seconds to spread / pull back
	clusters = 3, clusterH = 0.14,
	breathEvery = 3.2, shoulderEvery = 4.6, mistLife = 1.2, mistSize = 0.11,
	flakes = 4, flakeRise = 2.6,
}

local LIB = nil
local function lib()
	if LIB and LIB.Parent then return LIB end
	local ga = ReplicatedStorage:FindFirstChild("GymAssets")
	LIB = ga and ga:FindFirstChild("FrostTitanVFX")
	return LIB
end

local function reducedMotion(): boolean
	local ok, v = pcall(function()
		local ClientData = require(ReplicatedStorage.Shared.ClientData)
		local data = ClientData.IsLoaded() and ClientData.Get()
		return data and data.settings and data.settings.reducedMotion == "On"
	end)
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
		table.insert(self.shards, { part = p, phase = (i - 1) / n, h = 0.28 + 0.34 * ((i * 0.618) % 1), tilt = math.rad(20 + 25 * ((i * 0.37) % 1)),
			spin = Vector3.new(0.7 + i * 0.13, 1.1, 0.4) })
	end
	-- the frost ring + clusters on the floor
	self.ring = piece("FT_FrostRing", H * SPEC.ringR, ICE_M, SP, 0.35, folder) -- (Play 7 Dec) Glass 0.1 = a flat white starburst
	self.ringGlow = piece("FT_FrostRing", H * SPEC.ringR * 0.985, GLOW, NEON, 0.55, folder)
	self.ringSize = self.ring.Size
	self.clusters = {}
	if not low then
		for i = 1, SPEC.clusters do
			local c = piece("FT_Cluster", H * SPEC.clusterH, ICE_M, SP, 0.05, folder)
			table.insert(self.clusters, { part = c, a = (i - 1) / SPEC.clusters * math.pi * 2 + 0.4, base = c.Size })
		end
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
	for i = 1, (low and 1 or 3) do
		local m = piece("FT_Mist", H * SPEC.mistSize, SNOW, SP, 1, folder) -- (Play 7 Dec) ForceField read as a dark smoke ball
		table.insert(self.mist, { part = m, t = 1e9 })
	end
	self.nextBreath, self.nextShoulder = os.clock() + 1, os.clock() + 2.2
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
		if show then
			local a = (s.phase + now * k / SPEC.orbitPeriod) * math.pi * 2
			local y = floor.Y + H * (s.h + 0.04 * math.sin(now * k * 1.7 + i))
			local r = H * SPEC.orbitR * (1 + 0.08 * math.sin(now * k * 0.9 + i * 1.3))
			local pos = Vector3.new(rootCF.Position.X + math.cos(a) * r, y, rootCF.Position.Z + math.sin(a) * r)
			s.part.CFrame = CFrame.new(pos) * CFrame.Angles(s.tilt, a, 0) * CFrame.Angles(now * k * s.spin.X, now * k * s.spin.Y, now * k * s.spin.Z)
		end
	end
	-- ring: spreads while standing still, pulls back while moving
	local moving = not self.still and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 2
	if moving then self.grow = math.max(0, self.grow - dt / SPEC.ringShrink) else self.grow = math.min(1, self.grow + dt / SPEC.ringGrow) end
	local g = self.grow * self.grow * (3 - 2 * self.grow) -- smooth
	local showRing = lod <= 1 and g > 0.02
	local ringCF = CFrame.new(floor + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, now * k * 0.12, 0)
	self.ring.Transparency = showRing and 0.35 + 0.5 * (1 - g) or 1
	self.ringGlow.Transparency = showRing and (calm and 0.8 or 0.7 + 0.1 * math.sin(now * k * 2)) or 1
	if showRing then
		local sc = 0.35 + 0.65 * g
		self.ring.Size = self.ringSize * Vector3.new(sc, 1, sc)
		self.ring.CFrame = ringCF
		self.ringGlow.Size = self.ringSize * Vector3.new(sc * 0.985, 0.6, sc * 0.985)
		self.ringGlow.CFrame = ringCF * CFrame.new(0, -0.01, 0)
	end
	for _, c in self.clusters do
		local cg = math.clamp(g * 1.6 - 0.6, 0, 1)
		c.part.Transparency = (lod == 0 and cg > 0.02) and 0.05 or 1
		if lod == 0 and cg > 0.02 then
			c.part.Size = c.base * (0.2 + 0.8 * cg)
			local r = H * SPEC.ringR * 0.36 * (0.35 + 0.65 * g)
			local a = c.a + now * k * 0.12
			c.part.CFrame = CFrame.new(floor + Vector3.new(math.cos(a) * r, c.part.Size.Y * 0.42, math.sin(a) * r)) * CFrame.Angles(0, -a, 0)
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
	-- breath: forward and DOWN from the mouth (not over the eyes), and off the shoulders
	local clock = os.clock()
	if lod == 0 and head and not calm and clock > self.nextBreath then
		self.nextBreath = clock + SPEC.breathEvery * (0.85 + math.random() * 0.3)
		local mouth = head.CFrame * CFrame.new(0, -head.Size.Y * 0.28, -head.Size.Z * 0.55)
		puff(self, mouth.Position, (mouth.LookVector * 1.6 - Vector3.new(0, 0.9, 0)) * (H / 10), H * SPEC.mistSize)
	end
	if lod == 0 and head and clock > self.nextShoulder then
		self.nextShoulder = clock + SPEC.shoulderEvery * (0.85 + math.random() * 0.3)
		local side = math.random() < 0.5 and -1 or 1
		local sh = rootCF * CFrame.new(side * H * 0.2, H * 0.17, 0)
		puff(self, sh.Position, (rootCF.RightVector * side * 0.7 - Vector3.new(0, 0.5, 0)) * (H / 10) * k, H * SPEC.mistSize * 1.3)
	end
	for _, m in self.mist do
		m.t += dt * k
		local u = m.t / SPEC.mistLife
		if u >= 1 or lod > 0 then
			m.part.Transparency = 1
		else
			m.part.Transparency = 0.5 + 0.5 * u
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
