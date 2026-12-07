-- FROST TITAN HD install (worker lift-fx, 7 Dec 2026). Idempotent.
local RS, SS, SP = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("StarterPlayer")
local log = {}
local lib = RS.GymAssets:FindFirstChild("FrostTitanVFX")
local raw = SS:FindFirstChild("FrostTitanHD_raw") or workspace:FindFirstChild("FrostTitanHD_raw")
if raw and lib then
	local n = 0
	for _, d in raw:GetDescendants() do
		if d:IsA("MeshPart") then
			local name = d.Name:gsub("_Node$", "")
			if not name:match("^HD%u_") and d.Parent and d.Parent:IsA("Model") then name = d.Parent.Name:gsub("_Node$", "") end
			if name:match("^HD%u_%a+$") then
				local old = lib:FindFirstChild(name); if old then old:Destroy() end
				local p = d:Clone()
				for _, c in p:GetChildren() do c:Destroy() end
				p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = name, true, false, false, false, false
				p.Parent = lib; n += 1
			end
		end
	end
	raw:Destroy()
	table.insert(log, "hd meshes:" .. n)
end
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
-- Lift effects: none from the skin (owner rule 7 Dec: skins never carry lift VFX; only a worn aura picks a lift kit).
-- HD (owner rule 7 Dec: skins are rare, NOT low-poly): near the camera (SetDetail(true): within 60 studs) the shards and the
-- crust crystals are the HD set (hd/build_ft_hd.py, Gemini sheet hd/sheet_hd_gemini.jpg -> HDS_/HDT_/HDC_ Shell + Core +
-- Crack): bevelled clear ice, a dim cyan core, thin white cracks; farther away the low-poly FT_ pieces.
-- Reduced Motion: half speed, no breath pulse, never frozen. LOD: 0 full, 1 ring + 3 shards, 2 nothing.
-- Every piece is anchored, non-colliding, moved in ONE RenderStepped per handle; no particles, no ViewportFrames.
-- API: local h = FrostTitanFX.Build(model, { others = bool, still = bool }); h:SetLOD(0..2); h:SetDetail(bool); h:Destroy()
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

-- (HD) one HD piece = its Shell, Core and Crack meshes, kept in their Blender layout (offsets from the shell, scaled)
-- (Play 7 Dec) #A5F3FC at 0.45 read milky white and Glass read grey: a saturated ice cyan, more see-through, so the dim
-- core and the cracks show through it
local HD_LOOK = { -- colour, material, see-through (founder: the core is dim, never a tube light)
	Shell = { C("#6FD3F7"), SP, 0.58 }, Core = { C("#2FB8F5"), NEON, 0.42 }, Crack = { C("#E8F8FF"), NEON, 0.62 },
}
local function hdGroup(prefix: string, longest: number, parent)
	local L = lib()
	local shellT = L and L:FindFirstChild(prefix .. "_Shell")
	if not shellT then return nil end
	local s = longest / math.max(shellT.Size.X, shellT.Size.Y, shellT.Size.Z)
	local g = { parts = {}, offs = {}, sizes = {}, alpha = {} }
	for _, kind in { "Shell", "Core", "Crack" } do
		local t = L:FindFirstChild(prefix .. "_" .. kind)
		if t then
			local p = t:Clone()
			for _, c in p:GetChildren() do c:Destroy() end
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
			local look = HD_LOOK[kind]
			p.Color, p.Material, p.Transparency = look[1], look[2], 1
			p.Size = t.Size * s
			p.Name = prefix .. "_" .. kind
			p.Parent = parent
			local off = shellT.CFrame:ToObjectSpace(t.CFrame)
			table.insert(g.parts, p); table.insert(g.offs, off.Rotation + off.Position * s)
			table.insert(g.sizes, p.Size); table.insert(g.alpha, look[3])
		end
	end
	g.shell = g.parts[1]
	return g
end
local function hdShow(g, show: boolean)
	if not g then return end
	for i, p in g.parts do p.Transparency = show and g.alpha[i] or 1 end
end
-- place the group: cf = the shell's CFrame; f = grow factor (1 = full size)
local function hdPlace(g, cf: CFrame, f: number?)
	f = f or 1
	for i, p in g.parts do
		if f ~= 1 or p.Size ~= g.sizes[i] then p.Size = g.sizes[i] * f end
		local o = g.offs[i]
		p.CFrame = cf * (o.Rotation + o.Position * f)
	end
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
	self.hd = false
	local folder = Instance.new("Folder")
	folder.Name = "FrostTitanFX"
	folder.Parent = Workspace.CurrentCamera -- client-only, never replicated, never hit by rays
	self.folder = folder
	local size = model:GetExtentsSize()
	local H = math.clamp(size.Y, 4, 30)
	self.H = H
	local low = self.others or require(ReplicatedStorage.Shared.LowEnd).IsLowEnd()
	local hdOk = not (self.others and require(ReplicatedStorage.Shared.LowEnd).IsLowEnd()) -- (HD) never for others on cheap phones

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
		local hd = hdOk and hdGroup(twin and "HDT" or "HDS", H * SPEC.shardLen * (twin and 0.7 or 1), folder) or nil
		table.insert(self.shards, { part = p, glow = glow, hd = hd, phase = (i - 1) / n, h = 0.24 + 0.27 * ((i * 0.618) % 1), tilt = math.rad(20 + 25 * ((i * 0.37) % 1)),
			spin = Vector3.new(0.7 + i * 0.13, 1.1, 0.4) })
	end
	-- the frost ring + clusters on the floor
	self.ring = piece("FT_FrostRing", H * SPEC.ringR, FROST, SP, 1, folder) -- (founder review 7 Dec) small, pale cyan, see-through
	self.ringSize = self.ring.Size
	self.clusters = {}
	local nc = low and SPEC.clustersLow or SPEC.clusters
	for i = 1, nc do
		local c = piece("FT_Cluster", H * SPEC.clusterH * (i % 2 == 0 and 0.8 or 1), ICE_M, SP, 1, folder)
		local hd = hdOk and hdGroup("HDC", H * SPEC.clusterH * 1.25 * (i % 2 == 0 and 0.8 or 1), folder) or nil
		table.insert(self.clusters, { part = c, hd = hd, a = (i - 1) / nc * math.pi * 2 + 0.3, base = c.Size })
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
		local useHD = show and self.hd and s.hd ~= nil
		s.part.Transparency = (show and not useHD) and 0.05 or 1
		if s.glow then s.glow.Transparency = (show and not useHD) and 0.8 or 1 end
		hdShow(s.hd, useHD)
		if show then
			local a = (s.phase + now * k / SPEC.orbitPeriod) * math.pi * 2
			local y = floor.Y + H * (s.h + 0.04 * math.sin(now * k * 1.7 + i))
			local r = H * SPEC.orbitR * (1 + 0.08 * math.sin(now * k * 0.9 + i * 1.3))
			local pos = Vector3.new(rootCF.Position.X + math.cos(a) * r, y, rootCF.Position.Z + math.sin(a) * r)
			s.part.CFrame = CFrame.new(pos) * CFrame.Angles(s.tilt, a, 0) * CFrame.Angles(now * k * s.spin.X, now * k * s.spin.Y, now * k * s.spin.Z)
			if s.glow then s.glow.CFrame = s.part.CFrame end
			if useHD then hdPlace(s.hd, s.part.CFrame) end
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
		local useHD = on and self.hd and c.hd ~= nil
		c.part.Transparency = (on and not useHD) and 0.1 or 1
		hdShow(c.hd, useHD)
		if on then
			local f = 0.25 + 0.75 * cg
			c.part.Size = c.base * f
			local r = H * SPEC.ringR * 0.5 * 0.82
			local a = c.a + now * k * 0.05
			c.part.CFrame = CFrame.new(at + Vector3.new(math.cos(a) * r, c.part.Size.Y * 0.42, math.sin(a) * r)) * CFrame.Angles(0, -a + i, 0)
			if useHD then
				local sh = c.hd.sizes[1].Y * f
				hdPlace(c.hd, CFrame.new(at + Vector3.new(math.cos(a) * r, sh * 0.47, math.sin(a) * r)) * CFrame.Angles(0, -a + i, 0), f)
			end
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

-- (HD) true near the camera (FrostTitanClient: within 60 studs): the HD ice set; false: the low-poly FT_ pieces
function FrostTitanFX:SetDetail(hd: boolean)
	self.hd = hd == true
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
-- HD (owner rule 7 Dec: skins are not low-poly): the HD ice set within HD studs of the camera (others: only at LOD 0).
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
local FULL, MID, STATUE = 60, 150, 160 -- (HD, founder 7 Dec) full + HD ice within 60, low-poly to 150, then nothing
local HD = 60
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
		e.handle:SetDetail(lod == 0 and r.d <= HD)
	end
	for key, e in handles do
		if e.statue then
			local root = e.model:FindFirstChild("HumanoidRootPart")
			local d = root and (root.Position - eye).Magnitude or math.huge
			e.handle:SetLOD(if d > STATUE then 2 else 0)
			e.handle:SetDetail(d <= HD)
		elseif key == player then
			local root = e.model:FindFirstChild("HumanoidRootPart")
			e.handle:SetDetail(root ~= nil and (root.Position - eye).Magnitude <= HD)
		end
	end
end)
]=====]; c.Parent = sps
table.insert(log, "scripts ok")
return table.concat(log, " | ")
