-- NorthStarFX (ModuleScript, ReplicatedStorage.Shared.VFX.NorthStarFX). CLIENT ONLY. v3 MESH (7 Dec 2026, worker north-star)
-- NORTH STAR, the 799 R$ numbered limited aura, is its OWN whole aura (AuraClient builds this instead of AuraVFX).
-- Owner, 7 Dec: "2 stars revolving around each other and the center of the pivot is the players head and it will show the
-- path ... it has to look INSANE", "it should revolve curvely ... the path will be tilted and the 2 stars should look
-- different", "it look just like a part floating", "the vfx sucks. we gotta make all vfx in blender", and on the lift VFX:
-- "these vfx made in blender (the lifting vfx) was so good, i rate it the best one in game rn".
-- So, like the lift VFX, every layer is a low-poly Blender MESH (vault GYM ARC/Art/NorthStar: sheet/northstar_meshvfx_sheet_
-- chatgpt.png, sheet/meshvfx_build_spec.json, build_ns_meshvfx.py; star A = build_northstar.py), tinted Neon / ForceField,
-- animated by the spec's timing keys:
--   STAR A    the ice 8-point North Star with its gold gem (Crown_*), rolls 40 deg/s, a small Blender glow behind it
--   STAR B    the gold SUN: faceted core + 12 curled flame rays (NS_SunCore / NS_SunRays), spins -220 deg/s
--   BINARY    the pair's centre rides a TILTED path round the head; the two stars circle each other across it (each draws a
--             coil); the PATH is drawn: a crested ring with 8 mounted gold stars (NS_PathRing / NS_PathStars), turning 20/s
--   TAILS     a curved crystal comet blade behind each star (NS_Tail), aimed along its real motion, ice / gold
--   SHELLS    two open-front crystal flame shells round the body (NS_ShellA 3 tongues, NS_ShellB 5) with gold star crests,
--             ForceField, faint (opacity 0.22 / 0.14) and breathing; the face and body stay visible
--   SIGIL     a raised ring under the feet with 8 gold star nodes and 8 ticks (NS_Sigil*), kept 0.11 over the floor by a ray
--   COLLIDE   on Burst (a record, the pump at 100%, equipping) and every 9 s: the stars spiral in and MEET ABOVE AND BEHIND
--             the head (v4, founder 7 Dec: the flat spiky crystal flash sat on the face and read old): soft GLOW layers, a
--             white-hot bloom core, a red then a gold halo ring with gradient fade, 10 thin tapered rays and gold/white
--             sparkles (images ns4_bloom / ns4_halo / ns4_ray, make_burst_v4.py); the stars re-form. Same spec timing.
-- Budget: ~3,000 tris (v4: the crystal flash / shard / blade meshes are gone), 1 burst emitter (Emit only), 1 light (your own),
-- 2 glow sprites + 1 burst card, 2 hand trails.
-- Phones and others' auras: no ShellB, 6 blades, 6 shards (the spec's reduced quality).
-- LOD (same as AuraVFX): 0 full; 1 stars + path + tails only; 2 nothing.
-- Reduced Motion: half speed, no collide burst; it never freezes (owner: a still star "is just there physically solid").
-- No ViewportFrames; no coplanar faces (every piece is a closed solid, the sigil floats 0.11 over the floor).
-- API: local h = NorthStarFX.Build(character, { others = bool }); h:SetPower(0..1); h:SetLOD(0..2); h:Burst(); h:Destroy()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local NorthStarFX = {}
NorthStarFX.__index = NorthStarFX

local function id(n) return "rbxassetid://" .. n end
NorthStarFX.Images = {
	glowA = id(132807774735603), -- Blender EEVEE bloom (render_v2.py), ice
	glowB = id(135048809444812), -- gold
	trailA = id(79854317084537), -- Blender comet strip, for the hand trails
	bloom = id(88882361217312), halo = id(100313864898946), ray = id(138772716366346), -- burst v4 glow layers (white, tinted)
	spark = id(81650896887745),
}
local SPEC = {
	headWidth = 1.2, bodyHeight = 5.0, bodyWidth = 2.2,
	-- the binary orbit (owner's design; path radius / tilt in head units)
	orbitR = 2.4, orbitUp = 0.45, tilt = 28, wobble = 14, wobblePeriod = 7, orbitPeriod = 3.4,
	pairR = 0.75, pairPeriod = 1.0, pairBias = 1.15,
	starA = 0.95, starB = 1.6, rollA = 40, rollB = -220, pathSpin = 20,
	glowA = 3.8, glowB = 3.4,
	shellBreathe = 0.035, shellPeriod = 1.8, shellSway = 5, sigilSpin = 12, sigilUp = 0.11,
	charge = 0.55, autoEvery = 9,
	burstUp = 1.75, burstBack = 0.55, burstSize = 6.5, -- v4: the meet point (head units) and the glow card size (studs / k)
}
local C = Color3.fromHex
local NEON, FF, SP = Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.SmoothPlastic
-- piece -> { material, colour }: one step deeper than the spec's pale tones (Play check 7 Dec: pale Neon reads white)
-- (7 Dec, CHRISTMAS palette, owner: "the north star aura rn dont have christmas theme colors"): the North Star is the
-- gold tree-top star (its old ice facets are gold now, its gem red); the second star is a red sun with a snow-white core;
-- path, tails, shells and sigil are evergreen + deep red; the sparkle is snow white. (was ice-blue + gold)
local LOOK_A = {
	Crown_IceL = { SP, C("#FFE28A") }, Crown_IceM = { SP, C("#F2B630") }, Crown_IceD = { SP, C("#B87412") },
	Crown_GoldL = { NEON, C("#FF5A66") }, Crown_GoldM = { NEON, C("#D21E34") }, Crown_GoldD = { SP, C("#7E0E1C") },
}
local LOOK_B = { NS_SunCore = { NEON, C("#FFF4E6") }, NS_SunRays = { NEON, C("#C8102E") },
	-- (7 Dec v3, founder: "if it's North Star FX it must be the mesh star"): the flat camera-facing sun read as a sprite
	-- disc; star B is now a true 3D faceted sun (Art/NorthStar/build_sun3d.py) that tumbles, with no glow sprite.
	NS_Sun3DCore = { NEON, C("#FFF4E6") }, NS_Sun3DRays = { NEON, C("#C8102E") } }
local GOLD, RED, GREEN, SNOW, WHITE = C("#FFD45A"), C("#C8102E"), C("#1E9E4A"), C("#F4FBFF"), Color3.new(1, 1, 1)
local PIECE = {
	NS_PathRing = { NEON, C("#1E9E4A") }, NS_PathStars = { NEON, C("#FFC94D") },
	NS_ShellA = { FF, C("#E0263A") }, NS_ShellAStars = { NEON, C("#FFC94D") },
	NS_ShellB = { FF, C("#23A455") }, NS_ShellBStars = { NEON, C("#FFC94D") },
	NS_SigilRing = { NEON, C("#1E9E4A") }, NS_SigilStars = { NEON, C("#FFC94D") }, NS_SigilTicks = { NEON, C("#F4FBFF") },
	NS_CrownRing = { NEON, C("#FFC94D") }, NS_Shard = { NEON, C("#FFC94D") }, NS_Blade = { NEON, C("#F4FBFF") },
	NS_ShardRed = { NEON, C("#C8102E") },
	NS_Flash = { NEON, WHITE },
}
local TAIL_A, TAIL_B = { NEON, C("#C8102E") }, { NEON, C("#1E9E4A") } -- gold star: red tail; red sun: green tail
local OTHERS_SHARE, PHONE_SHARE = 0.5, 0.5

-- the spec's timing keys {t, sx, sy, sz, opacity}; t on the spec's clock (collide at 1.0 s)
local K = {
	star = { { 0, 1, 1, 1, 1 }, { 0.65, 1.05, 1.05, 1.05, 1 }, { 0.92, 1.16, 1.16, 1.16, 1 }, { 1.0, 1.22, 1.22, 1.22, 1 }, { 1.08, 0.35, 0.35, 0.35, 0 },
		{ 1.55, 0.35, 0.35, 0.35, 0 }, { 1.72, 0.8, 0.8, 0.8, 0.75 }, { 1.95, 1, 1, 1, 1 } },
	path = { { 0, 1, 1, 1, 0.8 }, { 0.7, 1, 1, 1, 0.95 }, { 1.0, 1, 1, 1, 1 }, { 1.12, 1.08, 1.08, 1.08, 0.25 }, { 1.55, 1.08, 1.08, 1.08, 0.1 }, { 1.95, 1, 1, 1, 0.8 } },
	tail = { { 0, 0.65, 0.85, 0.85, 0.65 }, { 0.4, 1, 1, 1, 0.85 }, { 0.92, 1.25, 1.1, 1.1, 1 }, { 1.0, 0.65, 1, 1, 0.85 }, { 1.12, 0.1, 0.3, 0.3, 0 },
		{ 1.55, 0.1, 0.3, 0.3, 0 }, { 1.72, 0.4, 0.7, 0.7, 0.4 }, { 1.95, 0.65, 0.85, 0.85, 0.65 } },
	shellA = { { 0, 0.9, 0.92, 0.9, 0.22 }, { 0.65, 0.96, 1, 0.96, 0.4 }, { 0.95, 1, 1.05, 1, 0.65 }, { 1.06, 1.08, 1.12, 1.08, 0.85 }, { 1.3, 1.12, 1.08, 1.12, 0.5 },
		{ 1.55, 1.05, 1, 1.05, 0.28 }, { 2.2, 0.9, 0.92, 0.9, 0.22 } },
	shellB = { { 0, 0.92, 0.9, 0.92, 0.14 }, { 0.65, 1, 0.98, 1, 0.25 }, { 0.95, 1.02, 1.05, 1.02, 0.42 }, { 1.06, 1.08, 1.1, 1.08, 0.6 }, { 1.3, 1.18, 1.03, 1.18, 0.35 },
		{ 1.55, 1.1, 0.98, 1.1, 0.18 }, { 2.2, 0.92, 0.9, 0.92, 0.14 } },
	sigil = { { 0, 1, 1, 1, 0.65 }, { 0.7, 1.025, 1, 1.025, 0.85 }, { 1.0, 1.05, 1, 1.05, 1 }, { 1.12, 1.1, 1, 1.1, 1 }, { 1.55, 1.04, 1, 1.04, 0.8 }, { 2.2, 1, 1, 1, 0.65 } },
	flash = { { 0.98, 0.05, 0.05, 0.05, 0 }, { 1.0, 0.5, 0.5, 0.5, 1 }, { 1.04, 1.5, 1.5, 1.5, 1 }, { 1.08, 1.8, 1.8, 1.8, 0.65 }, { 1.12, 2, 2, 2, 0 } },
	crown = { { 1.08, 0.08, 0.35, 0.08, 0 }, { 1.12, 0.18, 0.65, 0.18, 1 }, { 1.25, 0.7, 1, 0.7, 1 }, { 1.4, 1, 0.85, 1, 0.8 }, { 1.55, 1.3, 0.5, 1.3, 0.4 }, { 1.78, 1.5, 0.2, 1.5, 0 } },
	shard = { { 1.08, 0.05, 0.05, 0.05, 0 }, { 1.12, 0.4, 0.4, 0.4, 1 }, { 1.28, 1, 1, 1, 1 }, { 1.45, 0.85, 0.85, 0.85, 0.9 }, { 1.55, 0.65, 0.65, 0.65, 0.65 }, { 1.82, 0.1, 0.1, 0.1, 0 } },
	blade = { { 1.08, 0.05, 0.05, 0.05, 0 }, { 1.12, 0.6, 0.35, 0.6, 1 }, { 1.24, 1, 1, 1, 1 }, { 1.4, 0.75, 1.3, 0.75, 0.8 }, { 1.55, 0.4, 0.85, 0.4, 0.35 }, { 1.7, 0.05, 0.2, 0.05, 0 } },
}
local function sample(keys, t: number): (Vector3, number)
	if t <= keys[1][1] then local k = keys[1] return Vector3.new(k[2], k[3], k[4]), k[5] end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t <= b[1] then
			local x = (t - a[1]) / (b[1] - a[1])
			x = x * x * (3 - 2 * x)
			return Vector3.new(a[2] + (b[2] - a[2]) * x, a[3] + (b[3] - a[3]) * x, a[4] + (b[4] - a[4]) * x), a[5] + (b[5] - a[5]) * x
		end
	end
	local k = keys[#keys]
	return Vector3.new(k[2], k[3], k[4]), k[5]
end
local function reducedMotion(): boolean
	local ok, Theme = pcall(require, Shared.UI.Theme)
	return ok and Theme.ReducedMotion and Theme.ReducedMotion() or false
end
local function localFolder(): Folder
	local f = workspace:FindFirstChild("AuraLocal")
	if not f then
		f = Instance.new("Folder")
		f.Name = "AuraLocal"
		f.Parent = workspace
	end
	return f :: Folder
end
local function template(): Model?
	local assets = ReplicatedStorage:FindFirstChild("GymAssets")
	return assets and assets:FindFirstChild("NorthStarVFX") :: Model?
end
local function ease(x) return 1 - (1 - x) ^ 3 end

function NorthStarFX.Build(character: Model, opts)
	local head = character:FindFirstChild("Head") :: BasePart?
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local src = template()
	if not head or not hrp or not src or not src:FindFirstChild("NS_SunCore", true) then return nil end
	local self = setmetatable({ _owned = {}, _conns = {}, _power = 0.15, _lod = 0, _share = 1, _burstAt = -100,
		_calm = reducedMotion() }, NorthStarFX)
	local function own(x) table.insert(self._owned, x); return x end
	if UserInputService.TouchEnabled then self._share = PHONE_SHARE end
	local okLow, LowEnd = pcall(require, Shared.LowEnd)
	if okLow and LowEnd.IsLowEnd() then self._share = PHONE_SHARE end
	self._others = opts and opts.others or false
	if self._others then self._share *= OTHERS_SHARE end
	local reduced = self._share < 1

	-- sizes: head things from the head (spec head 1.2), body things from the body (spec 5 x 2.2)
	-- (Play check 7 Dec: big muscled avatars keep a small head, so head-sized stars read as fists) the head things grow
	-- with the body height too
	local ext = character:GetExtentsSize()
	local k = math.clamp(math.max(head.Size.X / SPEC.headWidth, ext.Y / SPEC.bodyHeight * 0.85), 0.7, 3)
	local kb = math.clamp(math.max(ext.Y / SPEC.bodyHeight, ext.X / SPEC.bodyWidth), 0.7, 3)
	self._k, self._kb = k, kb

	local rig = own(Instance.new("Model"))
	rig.Name = "NorthStarAura"
	local function piece(name: string, look, size: number?): BasePart?
		local p = src:FindFirstChild(name, true)
		if not (p and p:IsA("MeshPart")) then return nil end
		local c = p:Clone()
		c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
		c.Material, c.Color, c.Transparency = look[1], look[2], 0
		pcall(function() c.DoubleSided = true end)
		c.Size = p.Size * (size or 1)
		c:SetAttribute("BaseX", c.Size.X); c:SetAttribute("BaseY", c.Size.Y); c:SetAttribute("BaseZ", c.Size.Z)
		c.Parent = rig
		return c
	end
	local function base(p: BasePart): Vector3 return Vector3.new(p:GetAttribute("BaseX"), p:GetAttribute("BaseY"), p:GetAttribute("BaseZ")) end

	-- STAR A: the Blender ice star (tone pieces around their shared centre), STAR B: the Blender sun
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in src:GetDescendants() do
		if p:IsA("MeshPart") and string.sub(p.Name, 1, 5) == "Crown" then lo, hi = lo:Min(p.Position - p.Size / 2), hi:Max(p.Position + p.Size / 2) end
	end
	local centreA = CFrame.new((lo + hi) / 2)
	self._starA = {}
	for _, p in src:GetDescendants() do
		if p:IsA("MeshPart") and LOOK_A[p.Name] then
			local c = piece(p.Name, LOOK_A[p.Name], k * SPEC.starA) :: BasePart
			local rel = centreA:ToObjectSpace(p.CFrame)
			table.insert(self._starA, { part = c, rel = rel.Rotation + rel.Position * k * SPEC.starA })
		end
	end
	-- the sun was built flat in Blender XY (Roblox XZ: facing up): stood up to face -Z (the camera, after lookAt)
	local STAND = CFrame.Angles(math.rad(90), 0, 0)
	self._starB = {}
	self._sun3d = src:FindFirstChild("NS_Sun3DCore", true) ~= nil
	for _, n in (if self._sun3d then { "NS_Sun3DCore", "NS_Sun3DRays" } else { "NS_SunCore", "NS_SunRays" }) do
		local c = piece(n, LOOK_B[n], k * SPEC.starB)
		if c then table.insert(self._starB, { part = c, rel = if self._sun3d then CFrame.identity else STAND }) end
	end
	-- the PATH (the spec ring is r 1.4: scaled to the orbit) and the two comet tails
	local pathScale = SPEC.orbitR * k / 1.4
	self._path = { piece("NS_PathRing", PIECE.NS_PathRing), piece("NS_PathStars", PIECE.NS_PathStars) }
	for _, p in self._path do
		local b = base(p)
		p.Size = Vector3.new(b.X * pathScale, b.Y * k * 3, b.Z * pathScale) -- (Play: the spec ring read as a hairline)
		p:SetAttribute("BaseX", p.Size.X); p:SetAttribute("BaseY", p.Size.Y); p:SetAttribute("BaseZ", p.Size.Z)
	end
	self._tails = { piece("NS_Tail", TAIL_A, k * 1.2), piece("NS_Tail", TAIL_B, k * 1.0) }
	-- glow behind each star (Blender bloom sprites) + a soft light (your own only)
	self._glows = {}
	for i, carrier in { self._starA[1] and self._starA[1].part, (not self._sun3d) and self._starB[1] and self._starB[1].part or nil } do
		if carrier then
			local bb = Instance.new("BillboardGui")
			bb.Name = "NorthStarGlow"
			local size = (if i == 1 then SPEC.glowA else SPEC.glowB) * k
			bb.Size = UDim2.fromScale(size, size)
			bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.ResetOnSpawn, bb.MaxDistance = 0, 1.6, false, false, 160
			bb.Adornee = carrier
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency, img.Size, img.Image = 1, UDim2.fromScale(1, 1), NorthStarFX.Images.glowB -- (Christmas: the gold bloom; red-tinted behind the red sun)
			img.ImageColor3 = if i == 1 then Color3.new(1, 1, 1) else C("#FF6A78")
			img.ImageTransparency = 0.3
			img.Parent = bb
			bb.Parent = carrier
			table.insert(self._glows, { bb = bb, img = img })
		end
	end
	if not self._others and self._starA[1] then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = GOLD:Lerp(RED, 0.25), 10 * k, 1.6, false
		light.Parent = self._starA[1].part
		self._light = light
	end

	-- body: the two crystal flame shells (ShellB not on phones / others) and the ground sigil
	self._shellA = { piece("NS_ShellA", PIECE.NS_ShellA, kb), piece("NS_ShellAStars", PIECE.NS_ShellAStars, kb) }
	self._shellB = if reduced then {} else { piece("NS_ShellB", PIECE.NS_ShellB, kb), piece("NS_ShellBStars", PIECE.NS_ShellBStars, kb) }
	self._sigil = { piece("NS_SigilRing", PIECE.NS_SigilRing, kb), piece("NS_SigilStars", PIECE.NS_SigilStars, kb), piece("NS_SigilTicks", PIECE.NS_SigilTicks, kb) }
	-- every NS_ piece shares the Blender origin (the feet / ring centre; NS_Blade sits exactly on it): each piece's offset
	-- from that origin places it (the shells are not centred on the body: their petals stand at the back and sides)
	local function offsets(list, ref: string)
		local r = src:FindFirstChild(ref, true) :: BasePart
		local out = {}
		for _, p in list do
			local o = src:FindFirstChild(p.Name, true) :: BasePart
			out[p] = (o.Position - r.Position) * kb
		end
		return out
	end
	self._offA = offsets(self._shellA, "NS_Blade")
	self._offB = offsets(self._shellB, "NS_Blade")
	self._offS = offsets(self._sigil, "NS_Blade")

	-- the COLLIDE burst (v4): one camera-facing glow card on an invisible anchor, hidden until a burst
	local anchor = Instance.new("Part")
	anchor.Name, anchor.Size, anchor.Transparency = "NS_BurstAnchor", Vector3.new(0.2, 0.2, 0.2), 1
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
	anchor.Parent = rig
	local bb = Instance.new("BillboardGui")
	bb.Name = "NorthStarBurst"
	bb.Size = UDim2.fromScale(SPEC.burstSize * k, SPEC.burstSize * k)
	bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.ResetOnSpawn, bb.MaxDistance, bb.Enabled = 0, 1.8, false, false, 160, false
	bb.Adornee, bb.Parent = anchor, anchor
	local function layer(name, img, col, scale, z)
		local l = Instance.new("ImageLabel")
		l.Name, l.BackgroundTransparency, l.Image, l.ImageColor3, l.ImageTransparency, l.ZIndex = name, 1, img, col, 1, z
		l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(scale, scale)
		l.Parent = bb
		return l
	end
	self._b = {
		haloR = layer("HaloRed", NorthStarFX.Images.halo, C("#E0263A"), 0.3, 1),
		haloG = layer("HaloGold", NorthStarFX.Images.halo, GOLD, 0.2, 2),
		warm = layer("Warm", NorthStarFX.Images.bloom, C("#FFB347"), 0.6, 3),
		core = layer("Core", NorthStarFX.Images.bloom, WHITE, 0.3, 6),
		rays = {},
	}
	local nRays = if reduced then 6 else 10
	for i = 1, nRays do
		local holder = Instance.new("Frame") -- a full-card frame turned about the centre: the ray's base sits on the centre
		holder.BackgroundTransparency, holder.Size, holder.Rotation = 1, UDim2.fromScale(1, 1), (i - 1) * 360 / nRays + (if i % 2 == 0 then 9 else 0)
		holder.Parent = bb
		local r = Instance.new("ImageLabel")
		r.BackgroundTransparency, r.Image, r.ImageTransparency, r.ZIndex = 1, NorthStarFX.Images.ray, 1, 4
		r.ImageColor3 = if i % 2 == 0 then GOLD else Color3.fromHex("#FFF1E0")
		r.AnchorPoint, r.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.5)
		r.Parent = holder
		table.insert(self._b.rays, { img = r, len = if i % 2 == 0 then 0.32 else 0.46 })
	end
	self._bb = bb
	local att = Instance.new("Attachment"); att.Parent = anchor
	local sp = Instance.new("ParticleEmitter")
	sp.Texture, sp.Rate, sp.Enabled, sp.LightEmission, sp.LightInfluence = NorthStarFX.Images.spark, 0, true, 1, 0
	sp.Lifetime, sp.Speed, sp.Drag, sp.SpreadAngle = NumberRange.new(0.6, 1.1), NumberRange.new(3 * k, 7 * k), 4, Vector2.new(180, 180)
	sp.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35 * k), NumberSequenceKeypoint.new(1, 0) })
	sp.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	sp.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, GOLD), ColorSequenceKeypoint.new(1, RED) })
	sp.RotSpeed, sp.Rotation = NumberRange.new(-120, 120), NumberRange.new(0, 360)
	sp.Parent = att
	self._anchor, self._sparks = anchor, sp
	rig.Parent = localFolder()

	-- STAR TRAILS on the hands (Blender comet strip)
	self._trails = {}
	for _, handName in { "RightHand", "LeftHand", "Right Arm", "Left Arm" } do
		local hand = character:FindFirstChild(handName)
		if hand and hand:IsA("BasePart") and #self._trails < 2 then
			local lowY = if handName:find("Arm") then -hand.Size.Y * 0.45 else 0
			local t0, t1 = Instance.new("Attachment"), Instance.new("Attachment")
			t0.Position, t1.Position = Vector3.new(0, lowY + 0.14 * k, 0), Vector3.new(0, lowY - 0.14 * k, 0)
			t0.Parent, t1.Parent = hand, hand
			own(t0); own(t1)
			local tr = own(Instance.new("Trail"))
			tr.Attachment0, tr.Attachment1 = t0, t1
			tr.Texture, tr.TextureMode, tr.TextureLength = NorthStarFX.Images.trailA, Enum.TextureMode.Stretch, 1
			tr.Lifetime, tr.MinLength, tr.FaceCamera = 0.45, 0.1, true
			tr.LightEmission, tr.LightInfluence, tr.Brightness = 1, 0, 1.3
			tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })
			tr.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, SNOW), ColorSequenceKeypoint.new(0.35, RED), ColorSequenceKeypoint.new(1, GREEN) })
			tr.Parent = hand
			table.insert(self._trails, tr)
		end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character, localFolder() }

	local t0 = os.clock()
	local orbit, pair, rollA, rollB, pathSpin, sigilSpin = 0, 0, 0, 0, 0, 0
	local tumX, tumY = 0, 0 -- (3D sun: two slow unbounded spins = a tumble with no wrap jump)
	local prevA, prevB = nil, nil
	local nextAuto = os.clock() + 2 + math.random() * SPEC.autoEvery
	local function setT(p: BasePart?, opacity: number) if p then p.Transparency = 1 - math.clamp(opacity, 0, 1) end end
	local function setS(p: BasePart?, s: Vector3) if p then p.Size = base(p) * s end end
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 or not head.Parent or not hrp.Parent then return end
		local now = os.clock()
		local tl = now - t0
		-- the burst clock: the spec's 0-1.0 s charge is squeezed into SPEC.charge s, the rest runs at the spec's pace
		if self._lod == 0 and not self._calm and now >= nextAuto then
			nextAuto = now + SPEC.autoEvery
			self:Burst()
		end
		local since = now - self._burstAt
		local ts = 3 -- idle: past every key
		if since >= 0 and since < SPEC.charge then ts = since / SPEC.charge
		elseif since >= SPEC.charge and since < SPEC.charge + 1.3 then ts = 1 + (since - SPEC.charge) end
		local bursting = ts < 3
		local speed = if self._calm then 0.5 else 1
		local pairR = SPEC.pairR
		if bursting and ts < 1 then -- charge: the pair spirals in and speeds up, they meet at 1.0
			speed *= 1 + 2 * ts
			pairR *= (1 - ts) ^ 1.5
		elseif bursting and ts < 1.95 then
			pairR *= ease(math.clamp((ts - 1.55) / 0.4, 0, 1))
		end
		orbit = (orbit + dt * speed * 2 * math.pi / SPEC.orbitPeriod) % (2 * math.pi)
		pair = (pair + dt * speed * 2 * math.pi / SPEC.pairPeriod) % (2 * math.pi)
		rollA = (rollA + dt * SPEC.rollA * speed) % 360
		rollB = (rollB + dt * SPEC.rollB * speed) % 360
		tumX, tumY = (tumX + dt * 0.9 * speed) % (2 * math.pi), (tumY + dt * 1.7 * speed) % (2 * math.pi)
		pathSpin = (pathSpin + dt * SPEC.pathSpin * speed) % 360
		sigilSpin = (sigilSpin + dt * SPEC.sigilSpin * speed) % 360

		-- the tilted path round the head (front up), its tilt slowly swinging so it breathes in 3D
		local yaw = select(2, hrp.CFrame:ToEulerAnglesYXZ())
		local wob = math.sin(tl / SPEC.wobblePeriod * 2 * math.pi)
		local orbitRot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(SPEC.tilt), 0, math.rad(SPEC.wobble * wob))
		local c = head.Position + Vector3.new(0, SPEC.orbitUp * k, 0)
		local radial = orbitRot:VectorToWorldSpace(Vector3.new(math.cos(orbit), 0, math.sin(orbit)))
		local normal = orbitRot.UpVector
		local pairC = c + radial * SPEC.orbitR * k
		-- v4: the stars meet ABOVE AND BEHIND the head (never on the face): pull the pair there in the charge, back after
		local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local burstAt = head.Position + Vector3.new(0, SPEC.burstUp * k, 0) - look * SPEC.burstBack * k
		if bursting then
			local w = if ts < 1 then ease(ts) elseif ts < 1.55 then 1 else 1 - ease(math.clamp((ts - 1.55) / 0.4, 0, 1))
			pairC = pairC:Lerp(burstAt, w)
		end
		local off = (radial * math.cos(pair) + normal * math.sin(pair)) * (pairR * k)
		local posA, posB = pairC + off, pairC - off * SPEC.pairBias
		local cam = workspace.CurrentCamera
		local camPos = if cam then cam.CFrame.Position else c + Vector3.new(0, 0, 10)
		local sS, oS = sample(K.star, ts)
		local pulse = math.sin(tl * 2 * math.pi / 1.3)
		local sA, sB = sS.X * (1 + 0.05 * pulse), sS.X * (1 - 0.06 * pulse)
		local cfA = CFrame.lookAt(posA, camPos) * CFrame.Angles(0, 0, math.rad(rollA))
		local cfB = if self._sun3d then CFrame.new(posB) * CFrame.Angles(tumX, 0, 0) * CFrame.Angles(0, tumY, 0)
			else CFrame.lookAt(posB, camPos) * CFrame.Angles(0, 0, math.rad(rollB))
		for _, e in self._starA do
			e.part.CFrame = cfA * (e.rel.Rotation + e.rel.Position * sA)
			e.part.Size = base(e.part) * sA
			setT(e.part, oS)
		end
		for _, e in self._starB do
			e.part.CFrame = cfB * e.rel
			e.part.Size = base(e.part) * sB
			setT(e.part, oS)
		end
		for _, g in self._glows do g.img.ImageTransparency = 1 - oS * (0.62 + 0.12 * pulse) end
		-- the path (turning) and its keys
		local sP, oP = sample(K.path, ts)
		for _, p in self._path do
			p.CFrame = CFrame.new(c) * orbitRot * CFrame.Angles(0, math.rad(pathSpin), 0)
			setS(p, sP)
			setT(p, oP)
		end
		-- comet tails: head on the star, laid along its real motion, curving toward the pair's centre
		local sT, oT = sample(K.tail, ts)
		for i, tail in self._tails do
			local pos, prev = if i == 1 then posA else posB, if i == 1 then prevA else prevB
			if tail and prev and (pos - prev).Magnitude > 1e-4 then
				local X = (pos - prev).Unit
				local toC = pairC - pos
				toC -= X * X:Dot(toC)
				local Z = if toC.Magnitude > 1e-3 then -toC.Unit else normal
				local Y = Z:Cross(X)
				local b = base(tail) * sT
				tail.Size = b
				tail.CFrame = CFrame.fromMatrix(pos - X * 0.12 * k, X, Y, Z) * CFrame.new(-b.X / 2, 0, -b.Z / 2)
				setT(tail, oT)
			end
		end
		prevA, prevB = posA, posB
		if self._lod ~= 0 then return end

		-- body: the shells stand on the feet, face where the lifter faces, breathe and sway
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -8 * kb, 0), rayParams)
		local floorY = if hit then hit.Position.Y else hrp.Position.Y - ext.Y * 0.5
		local feet = Vector3.new(hrp.Position.X, floorY, hrp.Position.Z)
		local breathe = 1 + SPEC.shellBreathe * math.sin(tl * 2 * math.pi / SPEC.shellPeriod) * (if self._calm then 0.5 else 1)
		local sway = math.rad(SPEC.shellSway) * math.sin(tl * 2 * math.pi / 4.2)
		for i, list in { self._shellA, self._shellB } do
			local sK, oK = sample(if i == 1 then K.shellA else K.shellB, ts)
			local s = sK * breathe
			local rot = CFrame.Angles(0, yaw + sway * (if i == 1 then 1 else -1) + (if i == 2 then math.rad(15) else 0), 0)
			local root = CFrame.new(feet) * rot
			for _, p in list do
				local o = (if i == 1 then self._offA else self._offB)[p]
				p.Size = base(p) * s
				p.CFrame = root * CFrame.new(o * s)
				setT(p, if p.Material == FF then oK else math.min(1, oK * 2.2 + 0.25))
			end
		end
		-- the sigil: on the floor (0.11 over it), turning; hidden in the air
		local sG, oG = sample(K.sigil, ts)
		local rootS = CFrame.new(feet + Vector3.new(0, SPEC.sigilUp * kb, 0)) * CFrame.Angles(0, math.rad(sigilSpin), 0)
		for _, p in self._sigil do
			p.Size = base(p) * sG
			p.CFrame = rootS * CFrame.new(self._offS[p] * sG)
			setT(p, if hit then oG else 0)
		end

		-- COLLIDE (v4): soft glow layers at the meet point, timed on the spec's keys (flash / crown / blade)
		if bursting and ts >= 0.98 then
			if not self._meet then
				self._meet = burstAt
				if self._lod == 0 then self._sparks:Emit(if self._share < 1 then 10 else 18) end
			end
			self._anchor.CFrame = CFrame.new(self._meet)
			self._bb.Enabled = true
			local b = self._b
			local _, oF = sample(K.flash, ts)
			local sC, oC = sample(K.crown, ts)
			local sL, oL = sample(K.blade, ts)
			local hot = math.max(oF, oC * 0.85) -- the core blooms on the flash and fades with the ring
			b.core.Size = UDim2.fromScale(0.22 + 0.16 * oF, 0.22 + 0.16 * oF)
			b.core.ImageTransparency = 1 - hot
			b.warm.Size = UDim2.fromScale(0.45 + 0.25 * sC.X / 1.5, 0.45 + 0.25 * sC.X / 1.5)
			b.warm.ImageTransparency = 1 - hot * 0.75
			local ring = math.clamp(sC.X / 1.5, 0, 1)
			b.haloR.Size = UDim2.fromScale(0.25 + 0.75 * ring, 0.25 + 0.75 * ring)
			b.haloR.ImageTransparency = 1 - oC * 0.9
			local ring2 = math.clamp((sC.X - 0.18) / 1.32, 0, 1)
			b.haloG.Size = UDim2.fromScale(0.18 + 0.55 * ring2, 0.18 + 0.55 * ring2)
			b.haloG.ImageTransparency = 1 - oC * 0.8
			for _, r in b.rays do
				local len = r.len * math.clamp(sL.Y, 0, 1.3)
				r.img.Size = UDim2.fromScale(0.05 * math.clamp(sL.X * 1.4, 0.2, 1), len)
				r.img.ImageTransparency = 1 - oL * 0.95
			end
		elseif self._meet then
			self._bb.Enabled = false
			self._meet = nil
		end
	end))
	self:_apply()
	return self
end

function NorthStarFX:_apply()
	local lod = self._lod
	local function show(list, on)
		for _, p in list do if p then p.LocalTransparencyModifier = if on then 0 else 1 end end
	end
	local stars = {}
	for _, e in self._starA do table.insert(stars, e.part) end
	for _, e in self._starB do table.insert(stars, e.part) end
	show(stars, lod <= 1); show(self._path, lod <= 1); show(self._tails, lod <= 1)
	show(self._shellA, lod == 0); show(self._shellB, lod == 0); show(self._sigil, lod == 0)
	if lod ~= 0 and self._bb then self._bb.Enabled = false end
	for _, g in self._glows do g.bb.Enabled = lod <= 1 end
	for _, tr in self._trails do tr.Enabled = lod == 0 end
	if self._light then self._light.Enabled = lod <= 1 end
end

function NorthStarFX:SetPower(p)
	self._power = math.clamp(p, 0, 1)
end

function NorthStarFX:SetLOD(level)
	if level == self._lod then return end
	self._lod = level
	self:_apply()
end

-- the spec's 4 frames: charge (the pair spirals in), collide flash, ring + shards out, fade (the stars re-form)
function NorthStarFX:Burst()
	if self._lod > 0 or self._calm then return end
	local now = os.clock()
	if now - self._burstAt < SPEC.charge + 1.3 then return end -- one at a time (spec: max 1 burst per character)
	self._burstAt = now
end

function NorthStarFX:Destroy()
	for _, c in self._conns do c:Disconnect() end
	for _, x in self._owned do if x.Parent then x:Destroy() end end
end

NorthStarFX.Preset = "north_star"
return NorthStarFX
