-- NorthStarFX (ModuleScript, ReplicatedStorage.Shared.VFX.NorthStarFX). CLIENT ONLY. v5 LIGHT (8 Dec 2026, worker north-star)
-- NORTH STAR, the 799 R$ numbered limited aura, is its OWN whole aura (AuraClient builds this instead of AuraVFX).
-- Owner, 7 Dec: "2 stars revolving around each other and the center of the pivot is the players head and it will show the
-- path ... it has to look INSANE", "it should revolve curvely ... the path will be tilted and the 2 stars should look different".
-- Owner, 8 Dec (v4 was Blender meshes): "in bladeball, u see those crazy vfx and stuff like those. but in our gym arc, it just
-- look like parts and not vfx". So v5 keeps the owner's DESIGN (the binary pair on a tilted path round the head, the burst
-- where they meet) and renders every layer as LIGHT, the way Blade Ball's limiteds do (study: Research/2026-12-08 Blade Ball
-- aura VFX layers): additive glow (LightEmission 1, LightInfluence 0), soft gradient edges, see-through layers, motion.
--   STAR A    the gold North Star as a sprite stack on a camera-facing card: warm halo, the 8-point flare (ns5_flare, long
--             top/bottom rays), a white-hot core; slow pulse and roll. The Blender star stays only as a faint ForceField
--             shape inside the light. A gold-to-red light trail follows it.
--   STAR B    the red sun: red halo, 8 thin rays turning, a pink-white flare, white core. A red-to-green trail.
--   PATH      the tilted orbit drawn as a ring of 16 Beams with a scrolling stardust ribbon (ns5_ribbon), brightest just
--             behind the pair and fading round the ring (a comet path), plus a thin gold core line (own aura).
--   BODY      two light ribbons spiralling up round the body (Trails on orbiting attachments, red and snow-white),
--             gold/white twinkle glints through the body volume, red/white sparks rising from the feet, a soft body light.
--   GROUND    a soft evergreen ring + faint gold sigil glowing on the floor (SurfaceGui, turning), 0.11 over the floor.
--   COLLIDE   unchanged v4: on Burst (a record, the pump at 100%, equipping) and every 9 s the pair spirals in and meets
--             above and behind the head: bloom core, red then gold halo, 10 thin rays, sparkles.
--   HANDS     light trails off the hands (they show while lifting).
-- Not blown out (owner 8 Dec: "the neon material is so bright"): card Brightness <= 1.4, halos at 50-60% transparency,
-- one light per wearer (yours only) at Brightness 1.
-- Budget (yours): 3 cards, 16+16 beams, 6 trails, 3 emitters (rates 6-10/s), 1 light, ~600 tris (the faint star). Others /
-- phones: 12 beams, no core line, 1 spiral, half rates. LOD 0 full; 1 stars + path + star trails; 2 nothing.
-- Reduced Motion: half speed, no collide burst; it never freezes.
-- API: local h = NorthStarFX.Build(character, { others = bool }); h:SetPower(0..1); h:SetLOD(0..2); h:Burst(); h:Destroy()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local NorthStarFX = {}
NorthStarFX.__index = NorthStarFX

local function id(n) return "rbxassetid://" .. n end
NorthStarFX.Images = {
	trailA = id(79854317084537), -- Blender comet strip, for the hand trails
	bloom = id(88882361217312), halo = id(100313864898946), ray = id(138772716366346), -- v4 glow layers (white, tinted)
	spark = id(81650896887745),
	flare = id(73381503218353), ribbon = id(118368275246545), ground = id(93281957837273), -- v5 (make_v5_textures.py)
	sigil = id(73015945377896), twinkle = id(138694354534250),
}
local SPEC = {
	headWidth = 1.2, bodyHeight = 5.0, bodyWidth = 2.2,
	orbitR = 2.4, orbitUp = 0.45, tilt = 28, wobble = 14, wobblePeriod = 7, orbitPeriod = 3.4,
	pairR = 0.75, pairPeriod = 1.0, pairBias = 1.15,
	cardA = 3.8, cardB = 3.2, rollA = 25, rollB = -60,
	segs = 16, pathW = 0.42, coreW = 0.1,
	spiralPeriod = 1.7, spiralRise = 2.9, groundSpin = 14, groundUp = 0.11,
	charge = 0.55, autoEvery = 9,
	burstUp = 1.75, burstBack = 0.55, burstSize = 6.5,
}
local C = Color3.fromHex
-- (8 Dec, owner: "why my aura look so bad") no green on North Star: peppermint red / white + gold + ice only
local GOLD, RED, ICE, SNOW, WHITE = C("#FFD45A"), C("#E0263A"), C("#A8E6FF"), C("#F4FBFF"), Color3.new(1, 1, 1)
local SOFT = 0.3 -- every trail starts at least this see-through; beams peak at 60% (nothing reads as a solid strip)
local OTHERS_SHARE, PHONE_SHARE = 0.5, 0.5

-- timing keys {t, sx, sy, sz, opacity}; collide at 1.0 on the spec clock
local K = {
	star = { { 0, 1, 1, 1, 1 }, { 0.65, 1.05, 1.05, 1.05, 1 }, { 0.92, 1.16, 1.16, 1.16, 1 }, { 1.0, 1.22, 1.22, 1.22, 1 }, { 1.08, 0.35, 0.35, 0.35, 0 },
		{ 1.55, 0.35, 0.35, 0.35, 0 }, { 1.72, 0.8, 0.8, 0.8, 0.75 }, { 1.95, 1, 1, 1, 1 } },
	path = { { 0, 1, 1, 1, 0.8 }, { 0.7, 1, 1, 1, 0.95 }, { 1.0, 1, 1, 1, 1 }, { 1.12, 1.08, 1.08, 1.08, 0.25 }, { 1.55, 1.08, 1.08, 1.08, 0.1 }, { 1.95, 1, 1, 1, 0.8 } },
	body = { { 0, 1, 1, 1, 0.75 }, { 0.95, 1, 1, 1, 1 }, { 1.06, 1.1, 1.1, 1.1, 1 }, { 1.55, 1, 1, 1, 0.85 }, { 2.2, 1, 1, 1, 0.75 } },
	flash = { { 0.98, 0.05, 0.05, 0.05, 0 }, { 1.0, 0.5, 0.5, 0.5, 1 }, { 1.04, 1.5, 1.5, 1.5, 1 }, { 1.08, 1.8, 1.8, 1.8, 0.65 }, { 1.12, 2, 2, 2, 0 } },
	crown = { { 1.08, 0.08, 0.35, 0.08, 0 }, { 1.12, 0.18, 0.65, 0.18, 1 }, { 1.25, 0.7, 1, 0.7, 1 }, { 1.4, 1, 0.85, 1, 0.8 }, { 1.55, 1.3, 0.5, 1.3, 0.4 }, { 1.78, 1.5, 0.2, 1.5, 0 } },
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
local function seq(a, b) return NumberSequence.new(a, b) end
local function cseq(...)
	local cols, ks = { ... }, {}
	for i, c in cols do table.insert(ks, ColorSequenceKeypoint.new((i - 1) / (#cols - 1), c)) end
	return ColorSequence.new(ks)
end

function NorthStarFX.Build(character: Model, opts)
	local head = character:FindFirstChild("Head") :: BasePart?
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not head or not hrp then return nil end
	local src = template()
	local self = setmetatable({ _owned = {}, _conns = {}, _power = 0.15, _lod = 0, _share = 1, _burstAt = -100,
		_calm = reducedMotion() }, NorthStarFX)
	local function own(x) table.insert(self._owned, x); return x end
	if UserInputService.TouchEnabled then self._share = PHONE_SHARE end
	local okLow, LowEnd = pcall(require, Shared.LowEnd)
	if okLow and LowEnd.IsLowEnd() then self._share = PHONE_SHARE end
	self._others = opts and opts.others or false
	if self._others then self._share *= OTHERS_SHARE end
	local reduced = self._share < 1

	local ext = character:GetExtentsSize()
	local k = math.clamp(math.max(head.Size.X / SPEC.headWidth, ext.Y / SPEC.bodyHeight * 0.85), 0.7, 3)
	local kb = math.clamp(math.max(ext.Y / SPEC.bodyHeight, ext.X / SPEC.bodyWidth), 0.7, 3)
	local boost = opts and opts.scale or 1 -- (8 Dec, stand v7) the showcase stand wears it at Gym League size; players stay 1
	k, kb = k * boost, kb * boost
	self._k, self._kb = k, kb

	local rig = own(Instance.new("Model"))
	rig.Name = "NorthStarAura"
	local function anchorPart(name: string, size: Vector3?): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency = name, size or Vector3.new(0.2, 0.2, 0.2), 1
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
		p.Parent = rig
		return p
	end
	local function att(parent: Instance, pos: Vector3?): Attachment
		local a = Instance.new("Attachment")
		a.Position = pos or Vector3.zero
		a.Parent = parent
		return a
	end
	local function card(name: string, adornee: BasePart, size: number, brightness: number): BillboardGui
		local bb = Instance.new("BillboardGui")
		bb.Name, bb.Size = name, UDim2.fromScale(size, size)
		bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.ResetOnSpawn, bb.MaxDistance = 0, brightness, false, false, 180
		bb.Adornee, bb.Parent = adornee, adornee
		return bb
	end
	local function layer(bb: Instance, name, img, col, scale, transp, z)
		local l = Instance.new("ImageLabel")
		l.Name, l.BackgroundTransparency, l.Image, l.ImageColor3, l.ImageTransparency, l.ZIndex = name, 1, img, col, transp, z
		l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(scale, scale)
		l.Parent = bb
		return l
	end
	local function trail(a0: Attachment, a1: Attachment, tex: string, life: number, colour: ColorSequence, t0: number): Trail
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Texture, tr.TextureMode, tr.TextureLength = tex, Enum.TextureMode.Stretch, 1
		tr.Lifetime, tr.MinLength, tr.FaceCamera = life, 0.05, true
		tr.LightEmission, tr.LightInfluence, tr.Brightness = 1, 0, 1.4
		tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, math.max(t0, SOFT)), NumberSequenceKeypoint.new(0.6, 0.55), NumberSequenceKeypoint.new(1, 1) })
		tr.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15) })
		tr.Color = colour
		tr.Parent = a0.Parent
		return tr
	end

	-- STAR A: the gold North Star as light (+ the Blender star as a faint ForceField shape inside it)
	local aA = anchorPart("NS_StarA")
	local bA = card("StarA", aA, SPEC.cardA * k, 1.4)
	self._a = {
		halo = layer(bA, "Halo", NorthStarFX.Images.bloom, C("#FFB347"), 0.42, 0.3, 1), -- v5c: tight warm core, no orb
		flare = layer(bA, "Flare", NorthStarFX.Images.flare, C("#FFE6A0"), 0.95, 0.05, 2),
		core = layer(bA, "Core", NorthStarFX.Images.bloom, WHITE, 0.32, 0.1, 3),
	}
	self._starMesh = {}
	if src then
		local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		for _, p in src:GetDescendants() do
			if p:IsA("MeshPart") and string.sub(p.Name, 1, 5) == "Crown" then lo, hi = lo:Min(p.Position - p.Size / 2), hi:Max(p.Position + p.Size / 2) end
		end
		local centre = CFrame.new((lo + hi) / 2)
		local s = k * 0.62
		for _, p in src:GetDescendants() do
			if p:IsA("MeshPart") and string.sub(p.Name, 1, 5) == "Crown" then
				local c = p:Clone()
				c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
				c.Material, c.Color = Enum.Material.ForceField, if string.find(p.Name, "Gold") then RED else GOLD
				c.Size = p.Size * s
				c:SetAttribute("BaseX", c.Size.X); c:SetAttribute("BaseY", c.Size.Y); c:SetAttribute("BaseZ", c.Size.Z)
				c.Parent = rig
				local rel = centre:ToObjectSpace(p.CFrame)
				table.insert(self._starMesh, { part = c, rel = rel.Rotation + rel.Position * s })
			end
		end
	end
	-- STAR B: the red sun as light
	local aB = anchorPart("NS_StarB")
	local bB = card("StarB", aB, SPEC.cardB * k, 1.6)
	self._bS = {
		halo = layer(bB, "Halo", NorthStarFX.Images.bloom, RED, 0.4, 0.5, 1), -- v5c: tight, the rays carry the size
		rays = {},
		flare = layer(bB, "Flare", NorthStarFX.Images.flare, C("#FFD0D4"), 0.7, 0.15, 3),
		core = layer(bB, "Core", NorthStarFX.Images.bloom, WHITE, 0.3, 0.1, 4),
	}
	for i = 1, 8 do
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency, holder.Size, holder.Rotation = 1, UDim2.fromScale(1, 1), (i - 1) * 45
		holder.Parent = bB
		local r = Instance.new("ImageLabel")
		r.BackgroundTransparency, r.Image, r.ZIndex = 1, NorthStarFX.Images.ray, 2
		r.ImageColor3, r.ImageTransparency = if i % 2 == 0 then C("#FF8A96") else SNOW, 0.05
		r.AnchorPoint, r.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.5)
		r.Size = UDim2.fromScale(0.05, if i % 2 == 0 then 0.34 else 0.46)
		r.Parent = holder
		table.insert(self._bS.rays, holder)
	end
	-- light trails behind both stars
	local w = 0.3 * k
	self._starTrails = {
		trail(att(aA, Vector3.new(0, w, 0)), att(aA, Vector3.new(0, -w, 0)), NorthStarFX.Images.ribbon, 0.55, cseq(WHITE, GOLD, C("#FF4D5E")), 0),
		trail(att(aB, Vector3.new(0, w, 0)), att(aB, Vector3.new(0, -w, 0)), NorthStarFX.Images.ribbon, 0.5, cseq(WHITE, C("#FF4D5E"), ICE), 0),
	}
	if not self._others then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = GOLD:Lerp(RED, 0.3), 5 * k, 0.6, false -- v5c: no red blob on walls
		light.Parent = aA
		self._light = light
	end

	-- PATH: a ring of beams (stardust ribbon) + a thin gold core line (yours, full quality)
	local nSeg = if reduced then 12 else SPEC.segs
	local aP = anchorPart("NS_Path")
	self._pathAtt, self._pathBeams, self._coreBeams = {}, {}, {}
	for i = 1, nSeg do self._pathAtt[i] = att(aP) end
	for i = 1, nSeg do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = self._pathAtt[i], self._pathAtt[i % nSeg + 1]
		b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = NorthStarFX.Images.ribbon, Enum.TextureMode.Wrap, 2.5 * k, 0.5
		b.Width0, b.Width1, b.FaceCamera, b.Segments = SPEC.pathW * k, SPEC.pathW * k, true, 1
		b.LightEmission, b.LightInfluence, b.Brightness = 1, 0, 1.4
		b.Color = cseq(GOLD, C("#FFE6A0"))
		b.Parent = aP
		table.insert(self._pathBeams, b)
		if not reduced then
			local c = Instance.new("Beam")
			c.Attachment0, c.Attachment1 = b.Attachment0, b.Attachment1
			c.Texture, c.TextureMode = NorthStarFX.Images.bloom, Enum.TextureMode.Stretch
			c.Width0, c.Width1, c.FaceCamera, c.Segments = SPEC.coreW * k, SPEC.coreW * k, true, 1
			c.LightEmission, c.LightInfluence, c.Brightness = 1, 0, 1.2
			c.Color = ColorSequence.new(C("#FFE9A8"))
			c.Parent = aP
			table.insert(self._coreBeams, c)
		end
	end

	-- BODY: spiral light ribbons, twinkle glints in the volume, sparks rising from the feet, soft light
	local aS = anchorPart("NS_Spiral")
	self._spirals = {}
	for i = 1, (if reduced then 1 else 2) do
		local hw = 0.22 * kb
		local a0, a1 = att(aS), att(aS)
		local col = if i == 1 then cseq(WHITE, C("#FF4D5E"), C("#FF2A3D")) else cseq(C("#FFF3C4"), GOLD, C("#FF8A3D")) -- (8 Dec) warm all the way: pale white/ice at low alpha read as grey paper on a dark floor
		self._spirals[i] = { a0 = a0, a1 = a1, hw = hw, tr = trail(a0, a1, NorthStarFX.Images.ribbon, 0.8, col, 0) }
	end
	local body = anchorPart("NS_Body", Vector3.new(ext.X * 0.9, ext.Y * 0.85, math.max(ext.Z, ext.X * 0.6)))
	local glint = Instance.new("ParticleEmitter")
	glint.Texture, glint.LightEmission, glint.LightInfluence = NorthStarFX.Images.twinkle, 1, 0
	glint.FlipbookLayout, glint.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
	glint.Shape, glint.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	glint.Rate = 14 * self._share
	glint.Lifetime, glint.Speed, glint.Acceleration = NumberRange.new(0.7, 1.2), NumberRange.new(0.2, 0.6), Vector3.new(0, 0.8, 0)
	glint.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25 * kb), NumberSequenceKeypoint.new(0.5, 0.45 * kb), NumberSequenceKeypoint.new(1, 0.2 * kb) })
	glint.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
	glint.Color = cseq(WHITE, GOLD)
	glint.Rotation, glint.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-40, 40)
	glint.Parent = body
	local feet = anchorPart("NS_Feet", Vector3.new(ext.X * 1.1, 0.1, ext.X * 1.1))
	local ember = Instance.new("ParticleEmitter")
	ember.Texture, ember.LightEmission, ember.LightInfluence = NorthStarFX.Images.spark, 1, 0
	ember.Shape, ember.ShapeStyle, ember.EmissionDirection = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Enum.NormalId.Top
	ember.Rate = 8 * self._share
	ember.Lifetime, ember.Speed, ember.Drag = NumberRange.new(1.2, 2), NumberRange.new(2.5 * kb, 4.5 * kb), 1.2
	ember.SpreadAngle = Vector2.new(12, 12)
	ember.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16 * kb), NumberSequenceKeypoint.new(1, 0) })
	ember.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	ember.Color = cseq(SNOW, RED, RED)
	ember.Parent = feet
	self._emitters = { glint, ember }
	if not self._others then
		local bl = Instance.new("PointLight")
		bl.Color, bl.Range, bl.Brightness, bl.Shadows = RED:Lerp(GOLD, 0.4), 7 * kb, 0.6, false
		bl.Parent = body
		self._bodyLight = bl
	end

	-- GROUND: soft evergreen ring + faint gold sigil, glowing on the floor
	local D = math.max(ext.X, 2.2) * 1.55
	local gp = anchorPart("NS_Ground", Vector3.new(D, 0.05, D))
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.LightInfluence, sg.Brightness, sg.AlwaysOnTop = Enum.NormalId.Top, 0, 1.1, false
	sg.SizingMode, sg.CanvasSize, sg.ResetOnSpawn = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(512, 512), false
	sg.Adornee, sg.Parent = gp, gp
	self._ground = {
		ring = layer(sg, "Ring", NorthStarFX.Images.ground, RED, 1, 0.35, 1),
		sigil = layer(sg, "Sigil", NorthStarFX.Images.sigil, GOLD, 0.82, 0.6, 2),
	}
	self._groundPart, self._groundGui = gp, sg

	-- COLLIDE (v4): one camera-facing glow card on an invisible anchor, hidden until a burst
	local anchor = anchorPart("NS_BurstAnchor")
	local bb = card("NorthStarBurst", anchor, SPEC.burstSize * k, 1.6)
	bb.Enabled = false
	self._b = {
		haloR = layer(bb, "HaloRed", NorthStarFX.Images.halo, RED, 0.3, 1, 1),
		haloG = layer(bb, "HaloGold", NorthStarFX.Images.halo, GOLD, 0.2, 1, 2),
		warm = layer(bb, "Warm", NorthStarFX.Images.bloom, C("#FFB347"), 0.6, 1, 3),
		core = layer(bb, "Core", NorthStarFX.Images.bloom, WHITE, 0.3, 1, 6),
		rays = {},
	}
	local nRays = if reduced then 6 else 10
	for i = 1, nRays do
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency, holder.Size, holder.Rotation = 1, UDim2.fromScale(1, 1), (i - 1) * 360 / nRays + (if i % 2 == 0 then 9 else 0)
		holder.Parent = bb
		local r = Instance.new("ImageLabel")
		r.BackgroundTransparency, r.Image, r.ImageTransparency, r.ZIndex = 1, NorthStarFX.Images.ray, 1, 4
		r.ImageColor3 = if i % 2 == 0 then GOLD else C("#FFF1E0")
		r.AnchorPoint, r.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.5)
		r.Parent = holder
		table.insert(self._b.rays, { img = r, len = if i % 2 == 0 then 0.32 else 0.46 })
	end
	self._bb = bb
	local sp = Instance.new("ParticleEmitter")
	sp.Texture, sp.Rate, sp.Enabled, sp.LightEmission, sp.LightInfluence = NorthStarFX.Images.spark, 0, true, 1, 0
	sp.Lifetime, sp.Speed, sp.Drag, sp.SpreadAngle = NumberRange.new(0.6, 1.1), NumberRange.new(3 * k, 7 * k), 4, Vector2.new(180, 180)
	sp.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35 * k), NumberSequenceKeypoint.new(1, 0) })
	sp.Transparency = seq(0, 1)
	sp.Color = cseq(WHITE, GOLD, RED)
	sp.RotSpeed, sp.Rotation = NumberRange.new(-120, 120), NumberRange.new(0, 360)
	sp.Parent = att(anchor)
	self._anchor, self._sparks = anchor, sp
	rig.Parent = localFolder()

	-- HAND trails (show while lifting)
	self._trails = {}
	for _, handName in { "RightHand", "LeftHand", "Right Arm", "Left Arm" } do
		local hand = character:FindFirstChild(handName)
		if hand and hand:IsA("BasePart") and #self._trails < 2 then
			local lowY = if handName:find("Arm") then -hand.Size.Y * 0.45 else 0
			local t0, t1 = own(att(hand, Vector3.new(0, lowY + 0.14 * k, 0))), own(att(hand, Vector3.new(0, lowY - 0.14 * k, 0)))
			-- (8 Dec) the hard-edged trailA strips read as grey paper on the back: soft ribbon, warm gold-to-red, and only
			-- drawn when the hand really moves (MinLength), not as still slabs on an idle pose
			local tr = own(trail(t0, t1, NorthStarFX.Images.ribbon, 0.35, cseq(C("#FFE6A0"), RED, C("#B0122A")), 0))
			tr.MinLength = 0.3
			table.insert(self._trails, tr)
		end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character, localFolder() }

	local t0 = os.clock()
	local orbit, pair, rollA, rollB, spiral, groundSpin = 0, 0, 0, 0, 0, 0
	local nextAuto = os.clock() + 2 + math.random() * SPEC.autoEvery
	local TAU = 2 * math.pi
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 or not head.Parent or not hrp.Parent then return end
		local now = os.clock()
		local tl = now - t0
		if self._lod == 0 and not self._calm and now >= nextAuto then
			nextAuto = now + SPEC.autoEvery
			self:Burst()
		end
		local since = now - self._burstAt
		local ts = 3
		if since >= 0 and since < SPEC.charge then ts = since / SPEC.charge
		elseif since >= SPEC.charge and since < SPEC.charge + 1.3 then ts = 1 + (since - SPEC.charge) end
		local bursting = ts < 3
		local speed = if self._calm then 0.5 else 1
		local pairR = SPEC.pairR
		if bursting and ts < 1 then
			speed *= 1 + 2 * ts
			pairR *= (1 - ts) ^ 1.5
		elseif bursting and ts < 1.95 then
			pairR *= ease(math.clamp((ts - 1.55) / 0.4, 0, 1))
		end
		orbit = (orbit + dt * speed * TAU / SPEC.orbitPeriod) % TAU
		pair = (pair + dt * speed * TAU / SPEC.pairPeriod) % TAU
		rollA = (rollA + dt * SPEC.rollA * speed) % 360
		rollB = (rollB + dt * SPEC.rollB * speed) % 360
		spiral = (spiral + dt * speed * TAU / SPEC.spiralPeriod) % TAU
		groundSpin = (groundSpin + dt * SPEC.groundSpin * speed) % 360

		local yaw = select(2, hrp.CFrame:ToEulerAnglesYXZ())
		local wob = math.sin(tl / SPEC.wobblePeriod * TAU)
		local orbitRot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(SPEC.tilt), 0, math.rad(SPEC.wobble * wob))
		local c = head.Position + Vector3.new(0, SPEC.orbitUp * k, 0)
		local radial = orbitRot:VectorToWorldSpace(Vector3.new(math.cos(orbit), 0, math.sin(orbit)))
		local normal = orbitRot.UpVector
		local pairC = c + radial * SPEC.orbitR * k
		local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
		local burstAt = head.Position + Vector3.new(0, SPEC.burstUp * k, 0) - look * SPEC.burstBack * k
		if bursting then
			local wgt = if ts < 1 then ease(ts) elseif ts < 1.55 then 1 else 1 - ease(math.clamp((ts - 1.55) / 0.4, 0, 1))
			pairC = pairC:Lerp(burstAt, wgt)
		end
		local off = (radial * math.cos(pair) + normal * math.sin(pair)) * (pairR * k)
		local posA, posB = pairC + off, pairC - off * SPEC.pairBias
		local sS, oS = sample(K.star, ts)
		local pulse = math.sin(tl * TAU / 1.3)
		local twinkle = 0.5 + 0.5 * math.sin(tl * TAU / 0.45)

		-- stars: the cards ride invisible anchors; the trails follow them
		aA.CFrame, aB.CFrame = CFrame.new(posA), CFrame.new(posB)
		bA.Size = UDim2.fromScale(SPEC.cardA * k * sS.X * (1 + 0.06 * pulse), SPEC.cardA * k * sS.X * (1 + 0.06 * pulse))
		bB.Size = UDim2.fromScale(SPEC.cardB * k * sS.X * (1 - 0.06 * pulse), SPEC.cardB * k * sS.X * (1 - 0.06 * pulse))
		local a, b = self._a, self._bS
		a.flare.Rotation = math.sin(math.rad(rollA)) * 12 -- the North Star stays upright, it only rocks
		a.halo.ImageTransparency = 1 - oS * (0.5 + 0.08 * pulse)
		a.flare.ImageTransparency = 1 - oS * (0.78 + 0.12 * twinkle)
		a.core.ImageTransparency = 1 - oS * 0.9
		b.halo.ImageTransparency = 1 - oS * (0.5 - 0.08 * pulse)
		b.flare.Rotation = 22.5 + rollB * 0.25
		b.flare.ImageTransparency = 1 - oS * 0.9
		b.core.ImageTransparency = 1 - oS * 0.9
		for i, h in b.rays do h.Rotation = (i - 1) * 45 + rollB end
		for _, tr in self._starTrails do tr.Enabled = oS > 0.2 end
		local cam = workspace.CurrentCamera
		local camPos = if cam then cam.CFrame.Position else c + Vector3.new(0, 0, 10)
		local cfA = CFrame.lookAt(posA, camPos) * CFrame.Angles(0, 0, math.rad(math.sin(math.rad(rollA)) * 12))
		for _, e in self._starMesh do
			e.part.CFrame = cfA * (e.rel.Rotation + e.rel.Position * sS.X)
			e.part.Size = Vector3.new(e.part:GetAttribute("BaseX"), e.part:GetAttribute("BaseY"), e.part:GetAttribute("BaseZ")) * sS.X
			e.part.Transparency = 1 - oS * 0.55
		end

		-- path: the tilted ring, brightest just behind the pair (a comet path), the ring slowly turning its texture
		local sP, oP = sample(K.path, ts)
		local R = SPEC.orbitR * k * sP.X
		local n = #self._pathAtt
		aP.CFrame = CFrame.new(c)
		local function bright(ang)
			local d = (orbit - ang) % TAU -- how far behind the pair this point is
			return 0.45 + 0.55 * math.exp(-d / 1.6)
		end
		for i = 1, n do
			local ang = (i - 1) / n * TAU
			self._pathAtt[i].WorldPosition = c + orbitRot:VectorToWorldSpace(Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
		end
		for i, bm in self._pathBeams do
			local a0, a1 = (i - 1) / n * TAU, i / n * TAU
			local t0b, t1b = 1 - oP * 0.6 * bright(a0), 1 - oP * 0.6 * bright(a1)
			bm.Transparency = seq(t0b, t1b)
			local cb = self._coreBeams[i]
			if cb then cb.Transparency = seq(1 - oP * 0.6 * bright(a0), 1 - oP * 0.6 * bright(a1)) end
		end
		if self._lod ~= 0 then return end

		-- body: spirals, emitters, ground
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -8 * kb, 0), rayParams)
		local floorY = if hit then hit.Position.Y else hrp.Position.Y - ext.Y * 0.5
		local feetPos = Vector3.new(hrp.Position.X, floorY, hrp.Position.Z)
		local sB, oB = sample(K.body, ts)
		local rad = (math.max(ext.X, ext.Z) * 0.5 + 0.35 * kb) * sB.X
		for i, s in self._spirals do
			local ang = spiral + (i - 1) * math.pi
			local phase = (tl / SPEC.spiralRise + (i - 1) * 0.5) % 1
			local hgt = floorY + ext.Y * (0.08 + 0.9 * phase)
			local p = Vector3.new(hrp.Position.X + math.cos(ang) * rad, hgt, hrp.Position.Z + math.sin(ang) * rad)
			s.a0.WorldPosition, s.a1.WorldPosition = p + Vector3.new(0, s.hw, 0), p - Vector3.new(0, s.hw, 0)
			s.tr.Enabled = phase > 0.03 and phase < 0.97 -- no streak when it wraps from the head back to the feet
		end
		body.CFrame = CFrame.new(Vector3.new(hrp.Position.X, floorY + ext.Y * 0.5, hrp.Position.Z)) * CFrame.Angles(0, yaw, 0)
		feet.CFrame = CFrame.new(feetPos + Vector3.new(0, 0.1, 0))
		local g = self._ground
		self._groundGui.Enabled = hit ~= nil
		gp.CFrame = CFrame.new(feetPos + Vector3.new(0, SPEC.groundUp * kb, 0))
		g.sigil.Rotation = groundSpin
		g.ring.Rotation = -groundSpin * 0.5
		g.ring.ImageTransparency = 1 - oB * (0.62 + 0.08 * pulse)
		g.sigil.ImageTransparency = 1 - oB * 0.4

		-- COLLIDE (v4)
		if bursting and ts >= 0.98 then
			if not self._meet then
				self._meet = burstAt
				self._sparks:Emit(if self._share < 1 then 10 else 18)
			end
			self._anchor.CFrame = CFrame.new(self._meet)
			self._bb.Enabled = true
			local bz = self._b
			local _, oF = sample(K.flash, ts)
			local sC, oC = sample(K.crown, ts)
			local sL, oL = sample(K.blade, ts)
			local hot = math.max(oF, oC * 0.85)
			bz.core.Size = UDim2.fromScale(0.22 + 0.16 * oF, 0.22 + 0.16 * oF)
			bz.core.ImageTransparency = 1 - hot
			bz.warm.Size = UDim2.fromScale(0.45 + 0.25 * sC.X / 1.5, 0.45 + 0.25 * sC.X / 1.5)
			bz.warm.ImageTransparency = 1 - hot * 0.75
			local ring = math.clamp(sC.X / 1.5, 0, 1)
			bz.haloR.Size = UDim2.fromScale(0.25 + 0.75 * ring, 0.25 + 0.75 * ring)
			bz.haloR.ImageTransparency = 1 - oC * 0.9
			local ring2 = math.clamp((sC.X - 0.18) / 1.32, 0, 1)
			bz.haloG.Size = UDim2.fromScale(0.18 + 0.55 * ring2, 0.18 + 0.55 * ring2)
			bz.haloG.ImageTransparency = 1 - oC * 0.8
			for _, r in bz.rays do
				local len = r.len * math.clamp(sL.Y, 0, 1.3)
				r.img.Size = UDim2.fromScale(0.05 * math.clamp(sL.X * 1.4, 0.2, 1), len)
				r.img.ImageTransparency = 1 - oL * 0.95
			end
		elseif self._meet then
			self._bb.Enabled = false
			self._meet = nil
		end
	end))
	self._cards = { bA, bB }
	self:_apply()
	return self
end

function NorthStarFX:_apply()
	local lod = self._lod
	for _, cd in self._cards do cd.Enabled = lod <= 1 end
	for _, e in self._starMesh do e.part.LocalTransparencyModifier = if lod <= 1 then 0 else 1 end
	for _, tr in self._starTrails do tr.Enabled = lod <= 1 end
	for _, bm in self._pathBeams do bm.Enabled = lod <= 1 end
	for _, bm in self._coreBeams do bm.Enabled = lod <= 1 end
	for _, s in self._spirals do s.tr.Enabled = lod == 0 end
	for _, em in self._emitters do em.Enabled = lod == 0 end
	self._groundGui.Enabled = lod == 0
	if lod ~= 0 and self._bb then self._bb.Enabled = false end
	for _, tr in self._trails do tr.Enabled = lod == 0 end
	if self._light then self._light.Enabled = lod <= 1 end
	if self._bodyLight then self._bodyLight.Enabled = lod == 0 end
end

function NorthStarFX:SetPower(p)
	self._power = math.clamp(p, 0, 1)
end

function NorthStarFX:SetLOD(level)
	if level == self._lod then return end
	self._lod = level
	self:_apply()
end

function NorthStarFX:Burst()
	if self._lod > 0 or self._calm then return end
	local now = os.clock()
	if now - self._burstAt < SPEC.charge + 1.3 then return end
	self._burstAt = now
end

function NorthStarFX:Destroy()
	for _, c in self._conns do c:Disconnect() end
	for _, x in self._owned do if x.Parent then x:Destroy() end end
end

NorthStarFX.Preset = "north_star"
return NorthStarFX
