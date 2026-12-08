-- NorthStarFX (ModuleScript, ReplicatedStorage.Shared.VFX.NorthStarFX). CLIENT ONLY. (7 Dec 2026, worker north-star)
-- The NORTH STAR limited aura's own layers, on top of AuraVFX's "north_star" preset. Made in Blender to a Gemini design
-- sheet (skill roblox-3d-model-from-sheet; vault GYM ARC/Art/NorthStar: sheet, build_spec.json, build_northstar.py,
-- render_flipbooks.py). Numbers from build_spec.json:
--   STAR CROWN     8-point ice star + gold gem (MeshParts, GymAssets.NorthStarVFX), 0.95 x head over the head top, spins
--                  22 deg/s, bobs 0.08 over 2.4 s; a soft warm light (your own only)
--   HALO RING      ring r 1.05 + 8 stars, 0.40 under the crown centre, spins -45 deg/s, tilted 6 deg
--   CONSTELLATION  6 stars + lines (Blender render) on a Beam behind the back (z +1.15, y +0.45 from the torso), sways
--   STAR TRAIL     a Trail on each hand (white -> gold -> ice blue), 0.45 s
--   STARDUST       twinkles / dots / 8-point stars rising round the body (2x2 atlas, random cell)
--   STARBURST      on Burst (a record, the pump at 100%, equipping): 0-0.25 s the crown charges (x1.25, spins 90/s), then
--                  the 16-frame starburst (0.95 s) + stardust flying out, the crown spins 360/s and slows back to 22/s
-- Budget (phones): 4 meshes + 4 small ones (672 tris), 1 beam, 2 trails, 2-3 emitters at 2-6 /s; others x0.5, phones x0.5.
-- LOD (same as AuraVFX): 0 full; 1 crown + halo only (no emitters, trails, constellation); 2 nothing.
-- Rules kept: nothing covers the face (the crown floats over the head, the constellation is behind the body), no ViewportFrames,
-- no flicker (no coplanar faces: the gold gem sits proud of the ice everywhere, checked in Blender), Reduced Motion = no
-- burst flash; the stars still orbit at half speed (owner: a still star "is just there physically solid").
-- v2 (owner, 7 Dec: "the vfx sucks. we gotta make all vfx in blender and not just the star"): North Star is now its
-- OWN whole aura (AuraClient builds this instead of AuraVFX for north_star): two different Blender stars (ice star A,
-- gold SUN star B, GymAssets.NorthStarVFX Sun_*) circling each other on a tilted path round the head, Blender glow +
-- flare per star, Blender comet trails, a Blender AURA FLAME loop round the body, a Blender GROUND SIGIL under the feet
-- and the Blender collide-flash STARBURST v2 (render_v2.py).
-- API: local h = NorthStarFX.Build(character, { others = bool }); h:SetPower(0..1); h:SetLOD(0..2); h:Burst(); h:Destroy()
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local NorthStarFX = {}
NorthStarFX.__index = NorthStarFX

local function id(n) return "rbxassetid://" .. n end
NorthStarFX.Images = {
	burst = id(73179600584856),         -- 4x4, 16 frames, 512 px
	twinkle = id(138694354534250),      -- 4x4, 16 frames, 512 px
	dust = id(86598969394455),          -- 2x2 atlas, 256 px
	trail = id(99644621298893),         -- 512 x 64
	constellation = id(136668341235927), -- 512 x 256
	-- v2 (owner, 7 Dec: "we gotta make all vfx in blender and not just the star"): every layer below is an EEVEE render
	-- with Blender bloom (render_v2.py; pack_v2.py only keys black to alpha and packs the 4x4 sheets)
	glowA = id(132807774735603), glowB = id(135048809444812),       -- ice / gold bloom round each star, 512
	flareA = id(95206565131392), flareB = id(104881386666180),   -- lens-flare cross + ring, 512
	trailA = id(79854317084537), trailB = id(130924528936066), -- comet strips with star specks, 512 x 128
	sigil = id(73015945377896),                           -- ground constellation ring, 512
	flame = id(100504434810060),                           -- AURA FLAME loop, 4x4 16 frames, 1024
	burst2 = id(84482610491136),                         -- the two stars collide, flash, ring + sparks, 4x4 16 frames
}
local SPEC = {
	headWidth = 1.2, crownUp = 0.95, haloDown = 0.40, crownSpin = 22, haloSpin = -45, haloTilt = 6,
	bob = 0.08, bobPeriod = 2.4, backZ = 1.15, backY = 0.45, backW = 3.4, backH = 1.45,
	charge = 0.25, burstLife = 0.95, spinPeak = 360,
	-- BINARY STARS (owner, 7 Dec): the pair's centre rides a ring of orbitR x head round the head centre (raised
	-- orbitUp), tilted `tilt` deg front-up, the tilt swinging +-`wobble` deg over wobblePeriod s; one lap = orbitPeriod s.
	-- The two stars circle each other pairR x head from that centre (one turn = pairPeriod s): each draws a coil.
	orbitR = 2.0, orbitUp = 0.35, tilt = 28, wobble = 14, wobblePeriod = 7, orbitPeriod = 3.4,
	pairR = 0.55, pairPeriod = 1.0, pairBias = 1.15, -- B (the small one) swings a little wider
	starA = 0.56, starB = 0.40, rollA = 40, rollB = -220, trailLife = 0.9, pathT = 0.55,
	glowA = 3.2, glowB = 2.4, flareA = 3.6, flareB = 2.6, -- glow / flare sprite sizes, x head
}
-- piece -> material and colour (sheet tones; gold light is the glowing core)
local LOOK = {
	-- (Play check, 7 Dec: the sheet's pale ice read pure white in the gym light) one step deeper than the sheet, so the
	-- star reads ICE blue next to the gold gem
	Crown_IceL = { Enum.Material.SmoothPlastic, Color3.fromHex("#BDE6FF") },
	Crown_IceM = { Enum.Material.SmoothPlastic, Color3.fromHex("#7FC6F0") },
	Crown_IceD = { Enum.Material.SmoothPlastic, Color3.fromHex("#3E86C8") },
	Crown_GoldL = { Enum.Material.Neon, Color3.fromHex("#FFD04A") },
	Crown_GoldM = { Enum.Material.Neon, Color3.fromHex("#FFB627") }, -- (owner: "dont glow or anything") the gem glows
	Crown_GoldD = { Enum.Material.SmoothPlastic, Color3.fromHex("#C8740E") },
	Halo_Ring = { Enum.Material.Neon, Color3.fromHex("#FFC94D"), 0.15 }, -- (Play check: a paler gold blew out to a white bar)
	Halo_Stars = { Enum.Material.Neon, Color3.fromHex("#FFD86B") },
}
local GOLD, ICE, WHITE = Color3.fromHex("#FFE999"), Color3.fromHex("#A8E2FF"), Color3.new(1, 1, 1)
-- star B: the gold SUN star (same Blender star, gold body, white-hot gem) so the two look different
local LOOK_B = {
	Crown_IceL = { Enum.Material.Neon, Color3.fromHex("#FFC23D") },
	Crown_IceM = { Enum.Material.SmoothPlastic, Color3.fromHex("#FFA514") },
	Crown_IceD = { Enum.Material.SmoothPlastic, Color3.fromHex("#D0690A") },
	Crown_GoldL = { Enum.Material.Neon, Color3.fromHex("#FFF6D8") },
	Crown_GoldM = { Enum.Material.Neon, Color3.fromHex("#FFE7A0") },
	Crown_GoldD = { Enum.Material.SmoothPlastic, Color3.fromHex("#FFD36A") },
}
local LOOK_SUN = {
	Sun_Core = { Enum.Material.Neon, Color3.fromHex("#FFE7A0") },
	Sun_Rays = { Enum.Material.SmoothPlastic, Color3.fromHex("#FFA514") },
	Sun_Ring = { Enum.Material.Neon, Color3.fromHex("#FF8A1A") },
}
local PATH_COLOUR = Color3.fromHex("#CFEBFF")
local function CS(list) local k = {} for _, c in list do table.insert(k, ColorSequenceKeypoint.new(c[1], Color3.fromHex(c[2]))) end return ColorSequence.new(k) end
local TRAIL_A = CS({ { 0, "#FFFFFF" }, { 0.35, "#A8E2FF" }, { 1, "#3A7BD5" } }) -- ice
local TRAIL_B = CS({ { 0, "#FFFFFF" }, { 0.35, "#FFE999" }, { 1, "#FF9A1F" } }) -- gold
local OTHERS_SHARE, PHONE_SHARE = 0.5, 0.5

local function NS(pts)
	local k = {}
	for _, p in pts do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)) end
	return NumberSequence.new(k)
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
local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightInfluence = 0
	e.Rate = 0
	for k, v in props do e[k] = v end
	e.Parent = parent
	return e
end
local function template(): Model?
	local assets = ReplicatedStorage:FindFirstChild("GymAssets")
	return assets and assets:FindFirstChild("NorthStarVFX") :: Model?
end

function NorthStarFX.Build(character: Model, opts)
	local head = character:FindFirstChild("Head") :: BasePart?
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local src = template()
	if not head or not hrp or not src then return nil end
	local self = setmetatable({ _owned = {}, _conns = {}, _power = 0.15, _lod = 0, _share = 1, _burstAt = -1, _spin = 0,
		_haloSpin = 0, _calm = reducedMotion() }, NorthStarFX)
	local function own(x) table.insert(self._owned, x); return x end
	if UserInputService.TouchEnabled then self._share = PHONE_SHARE end
	local okLow, LowEnd = pcall(require, Shared.LowEnd)
	if okLow and LowEnd.IsLowEnd() then self._share = PHONE_SHARE end
	self._others = opts and opts.others or false
	if self._others then self._share *= OTHERS_SHARE end

	-- size from the head (the spec's head is 1.2 wide); big alters have big heads
	local k = math.clamp(head.Size.X / SPEC.headWidth, 0.7, 3)
	self._k, self._head, self._hrp = k, head, hrp

	-- BINARY STARS (owner, 7 Dec 2026): "2 stars revolving around each other and the center of the pivot is the players
	-- head and it will show the path where it revolves around too and it has to look INSANE", then "it shouldnt revolve
	-- straightly, it should revolve curvely and also the path where it revolves will be tilted and the 2 stars should look
	-- different". So: the PAIR's centre rides a TILTED ring round the head (the path, drawn faint), and the two stars circle
	-- each other round that centre across the ring, so each draws a coil round the path (a double helix: their trails).
	--   star A = the ice North Star (the Blender star: ice body, gold gem), bigger, rolls slowly, ice trail
	--   star B = a gold sun star (same mesh, gold body, white-hot gem), smaller, spins fast, gold trail
	-- Anchored MeshPart clones moved every frame (never welded: no physics, they fly freely). Each star faces the camera.
	local rig = own(Instance.new("Model"))
	rig.Name = "NorthStarCrown"
	-- the star's centre = the middle of the box round all Crown_* pieces (each tone piece's pivot is its own box centre)
	local function centreOf(prefix: string): CFrame?
		local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		for _, p in src:GetDescendants() do
			if p:IsA("MeshPart") and string.sub(p.Name, 1, #prefix) == prefix then
				lo, hi = lo:Min(p.Position - p.Size / 2), hi:Max(p.Position + p.Size / 2)
			end
		end
		return if lo.X == math.huge then nil else CFrame.new((lo + hi) / 2)
	end
	if not centreOf("Crown") then return nil end
	-- prefix: which Blender pieces; turn: the piece's plane -> facing the camera (the sun was built flat in XY, which the
	-- glb's Y-up turns to lie flat, so it is stood up 90 deg)
	local function buildStar(scale: number, colours, prefix: string, turn: CFrame)
		local list = {}
		local centre = centreOf(prefix) :: CFrame
		for _, p in src:GetDescendants() do
			if p:IsA("MeshPart") and string.sub(p.Name, 1, #prefix) == prefix and colours[p.Name] then
				local look = colours[p.Name]
				local c = p:Clone()
				c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
				c.Material, c.Color, c.Transparency = look[1], look[2], 0
				-- (Play check: the gold gem's tone pieces drew inside-out, only their rims showed) both sides drawn
				pcall(function() c.DoubleSided = true end)
				c.Size = p.Size * k * scale
				local rel = turn * centre:ToObjectSpace(p.CFrame)
				local entry = { part = c, rel = rel.Rotation + rel.Position * k * scale }
				entry.base, entry.baseRel = c.Size, entry.rel
				table.insert(list, entry)
				c.Parent = rig
			end
		end
		return list
	end
	self._starA = buildStar(SPEC.starA, LOOK, "Crown", CFrame.new())
	-- star B = the Blender SUN star (round core + 12 curled flame rays + a ring); before its mesh is in, the gold crown
	if centreOf("Sun_") then
		self._starB = buildStar(SPEC.starB * 1.35, LOOK_SUN, "Sun_", CFrame.Angles(math.rad(90), 0, 0))
	else
		self._starB = buildStar(SPEC.starB, LOOK_B, "Crown", CFrame.new())
	end
	local crownParts = table.clone(self._starA)
	for _, e in self._starB do table.insert(crownParts, e) end
	-- the PATH: the Blender halo ring scaled to the orbit (thin, faint, tilted with the orbit)
	local haloParts = {}
	for _, p in src:GetDescendants() do
		if p:IsA("MeshPart") and p.Name == "Halo_Ring" then
			local c = p:Clone()
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
			c.Material, c.Color, c.Transparency = Enum.Material.Neon, PATH_COLOUR, SPEC.pathT
			pcall(function() c.DoubleSided = true end)
			local f = SPEC.orbitR * k / 1.05
			c.Size = Vector3.new(p.Size.X * f, p.Size.Y * k, p.Size.Z * f)
			table.insert(haloParts, { part = c, rel = CFrame.new() })
			c.Parent = rig
		end
	end
	self._crown, self._halo = crownParts, haloParts
	local function partOf(list, name) for _, e in list do if e.part.Name == name then return e.part end end return list[1] and list[1].part end
	local glowA, glowB = partOf(self._starA, "Crown_GoldL"), partOf(self._starB, "Sun_Core")
	local glow = glowA
	if glowA and not self._others then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = ICE:Lerp(GOLD, 0.5), 10 * k, 2, false
		light.Parent = glowA
		self._light = light
	end
	-- twinkles round each star
	self._sparkles = {}
	for _, g in { glowA, glowB } do
		if g then
			table.insert(self._sparkles, emitter(g, {
				Texture = NorthStarFX.Images.twinkle, LightEmission = 1, Brightness = 1.4,
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				Color = ColorSequence.new(WHITE, if g == glowA then ICE else GOLD), Size = NumberSequence.new(0.3 * k),
				Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 90),
			}))
		end
	end
	self._crownSparkle = self._sparkles[1]
	-- (owner, 7 Dec: "the north star rn dont glow or anything. it look just like a part floating") each star sits in a
	-- soft bloom + a slowly turning lens-flare cross (BillboardGui sprites: no ViewportFrame, drawn behind the star mesh
	-- by depth, LightInfluence 0 so the gym light never dims them)
	self._glows = {}
	for i, g in { glowA, glowB } do
		if g then
			local tint = if i == 1 then ICE else GOLD
			local bb = Instance.new("BillboardGui")
			bb.Name = "NorthStarGlow"
			local size = (if i == 1 then SPEC.flareA else SPEC.flareB) * k
			bb.Size = UDim2.fromScale(size, size)
			bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.ResetOnSpawn = 0, 2.2, false, false
			bb.MaxDistance = 160
			bb.Adornee = g
			local glowImg = Instance.new("ImageLabel")
			glowImg.BackgroundTransparency, glowImg.Image, glowImg.ImageColor3 = 1, if i == 1 then NorthStarFX.Images.glowA else NorthStarFX.Images.glowB, WHITE
			local gs = (if i == 1 then SPEC.glowA else SPEC.glowB) / size * k
			glowImg.AnchorPoint, glowImg.Position, glowImg.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(gs, gs)
			glowImg.ImageTransparency = 0.15
			glowImg.Parent = bb
			local flare = Instance.new("ImageLabel")
			flare.BackgroundTransparency, flare.Image, flare.ImageColor3 = 1, if i == 1 then NorthStarFX.Images.flareA else NorthStarFX.Images.flareB, WHITE
			flare.AnchorPoint, flare.Position, flare.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
			flare.Parent = bb
			bb.Parent = g
			table.insert(self._glows, { bb = bb, glow = glowImg, flare = flare, phase = (i - 1) * 0.5 })
		end
	end
	-- the TRAILS that draw each star's coil: carried by an invisible anchored part per star (its two attachments sit
	-- across the orbit plane; FaceCamera turns the ribbon to the viewer)
	self._starTrails = {}
	self._carriers = {}
	for i, colours in { TRAIL_A, TRAIL_B } do
		local carrier = Instance.new("Part")
		carrier.Name = "NorthStarTrail" .. i
		carrier.Size = Vector3.new(0.1, 0.1, 0.1)
		carrier.Transparency = 1
		carrier.Anchored, carrier.CanCollide, carrier.CanQuery, carrier.CanTouch, carrier.CastShadow = true, false, false, false, false
		local w = (if i == 1 then 0.34 else 0.26) * k
		local t0a, t1a = Instance.new("Attachment"), Instance.new("Attachment")
		t0a.Position, t1a.Position = Vector3.new(0, w / 2, 0), Vector3.new(0, -w / 2, 0)
		t0a.Parent, t1a.Parent = carrier, carrier
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = t0a, t1a
		tr.Texture, tr.TextureMode, tr.TextureLength = if i == 1 then NorthStarFX.Images.trailA else NorthStarFX.Images.trailB, Enum.TextureMode.Stretch, 1
		tr.Lifetime, tr.MinLength, tr.FaceCamera = SPEC.trailLife, 0.05, true
		tr.LightEmission, tr.LightInfluence, tr.Brightness = 1, 0, 2
		tr.WidthScale = NS({ { 0, 1 }, { 1, 0.15 } })
		tr.Transparency = NS({ { 0, 0 }, { 0.6, 0.45 }, { 1, 1 } })
		tr.Color = ColorSequence.new(WHITE) -- the colour is in the Blender strip
		tr.Parent = carrier
		carrier.Parent = rig
		table.insert(self._starTrails, tr)
		table.insert(self._carriers, carrier)
	end
	rig.Parent = localFolder()

	-- the body box (feet to shoulders, like AuraVFX) for the stardust; welded to the root, outside the character
	local ext = character:GetExtentsSize()
	-- (Play check: at 3.4 x head it read as a small print on a big lifter's shirt) the constellation spans past the
	-- shoulders and floats off the back
	self._backW = math.max(SPEC.backW * k, ext.X * 1.25)
	self._backH = self._backW * (SPEC.backH / SPEC.backW)
	self._backZ = math.max(SPEC.backZ * k, ext.Z * 0.5 + 0.9)
	local box = own(Instance.new("Part"))
	box.Name = "NorthStarBox"
	box.Size = Vector3.new(math.max(ext.X * 0.8, 1) + 1.2, ext.Y * 0.62, math.max(ext.Z * 0.8, 1) + 1.2)
	box.Transparency = 1
	box.CanCollide, box.CanQuery, box.CanTouch, box.Massless, box.CastShadow = false, false, false, true, false
	box.CFrame = hrp.CFrame * CFrame.new(0, -ext.Y * 0.12, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = hrp, box
	weld.Parent = box
	box.Parent = localFolder()
	self._dust = emitter(box, {
		Texture = NorthStarFX.Images.dust, LightEmission = 1, Brightness = 1.2,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookFramerate = NumberRange.new(0), FlipbookStartRandom = true,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, GOLD), ColorSequenceKeypoint.new(1, ICE) }),
		Size = NS({ { 0, 0.05 * k }, { 0.25, 0.26 * k }, { 1, 0 } }),
		Transparency = NS({ { 0, 0.1 }, { 1, 0.6 } }),
		Lifetime = NumberRange.new(0.9, 1.6), Speed = NumberRange.new(0.3, 0.6),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(20, 20), Drag = 0.5,
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-35, 35),
	})

	-- AURA FLAME (Blender loop): ice-to-gold flame tongues with star specks licking up round the body. It replaces the
	-- generic AuraVFX frost layers (North Star is its own whole aura since v2)
	self._flame = emitter(box, {
		Texture = NorthStarFX.Images.flame, LightEmission = 1, Brightness = 1.6,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		FlipbookFramerate = NumberRange.new(18, 22), FlipbookStartRandom = true,
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Color = ColorSequence.new(WHITE),
		Size = NS({ { 0, 1.3 * k }, { 0.4, 2.1 * k }, { 1, 1.2 * k } }),
		Transparency = NS({ { 0, 1 }, { 0.15, 0.25 }, { 0.7, 0.45 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.7, 1.1), Speed = NumberRange.new(1.6, 2.6),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(6, 6), Drag = 0.6,
		Rotation = NumberRange.new(-8, 8), ZOffset = -0.4,
	})
	-- GROUND SIGIL (Blender): the constellation ring under the feet, a SurfaceGui on a thin invisible plate that a
	-- downward ray keeps 0.09 over the floor (never coplanar with it: no flicker); turns slowly
	local plate = own(Instance.new("Part"))
	plate.Name = "NorthStarSigil"
	local sig = math.max(ext.X * 2.4, 6 * k)
	plate.Size = Vector3.new(sig, 0.1, sig)
	plate.Transparency = 1
	plate.Anchored, plate.CanCollide, plate.CanQuery, plate.CanTouch, plate.CastShadow = true, false, false, false, false
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.LightInfluence, sg.Brightness, sg.AlwaysOnTop = Enum.NormalId.Top, 0, 1.6, false
	sg.SizingMode, sg.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
	sg.MaxDistance = 140
	local sigImg = Instance.new("ImageLabel")
	sigImg.BackgroundTransparency, sigImg.Image, sigImg.ImageTransparency = 1, NorthStarFX.Images.sigil, 0.1
	sigImg.AnchorPoint, sigImg.Position, sigImg.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	sigImg.Parent = sg
	sg.Parent = plate
	plate.Parent = localFolder()
	self._sigil, self._sigilImg = plate, sigImg
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character, localFolder() }
	self._ray = rayParams

	-- CONSTELLATION: one flat beam behind the back (FaceCamera off: a fixed plane, so it never turns over the face)
	local back = own(Instance.new("Attachment"))
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	back.Name = "NorthStarBack"
	back.Parent = hrp
	a0.Parent, a1.Parent = hrp, hrp
	self._a0, self._a1 = own(a0), own(a1)
	local beam = own(Instance.new("Beam"))
	beam.Texture = NorthStarFX.Images.constellation
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength, beam.TextureSpeed = 1, 0
	beam.LightEmission, beam.LightInfluence, beam.Brightness = 1, 0, 1.6
	beam.FaceCamera = false
	beam.Segments = 1
	beam.Width0, beam.Width1 = self._backH, self._backH
	beam.Color = ColorSequence.new(WHITE)
	beam.Transparency = NumberSequence.new(0.1)
	beam.Attachment0, beam.Attachment1 = a0, a1
	beam.Parent = hrp
	self._beam = beam

	-- STAR TRAILS on the hands (R15 hands, else R6 arms)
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
			tr.WidthScale = NS({ { 0, 1 }, { 1, 0.07 } })
			tr.Transparency = NS({ { 0, 0 }, { 0.7, 0.4 }, { 1, 1 } })
			tr.Color = ColorSequence.new(WHITE)
			tr.Parent = hand
			table.insert(self._trails, tr)
		end
	end

	-- STARBURST: chest attachment, one-shot flipbook + a stardust ring flying out
	local core = own(Instance.new("Attachment"))
	core.Name = "NorthStarCore"
	core.Position = Vector3.new(0, SPEC.backY * k * 0.75, 0)
	core.Parent = hrp
	self._burst = emitter(core, {
		Texture = NorthStarFX.Images.burst2, LightEmission = 1, Brightness = 2.6,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Color = ColorSequence.new(WHITE), Speed = NumberRange.new(0), LockedToPart = true, Rotation = NumberRange.new(0, 45),
		-- (Play check: at body height it read as a faint chest flash) the record moment fills more than the body
		Size = NumberSequence.new(math.max(9 * k, ext.Y * 1.7) / 2), Lifetime = NumberRange.new(SPEC.burstLife),
		ZOffset = ext.Z * 0.5 + 0.5,
	})
	self._burstDust = emitter(core, {
		Texture = NorthStarFX.Images.dust, LightEmission = 1, Brightness = 1.4,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookFramerate = NumberRange.new(0), FlipbookStartRandom = true,
		Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Color = ColorSequence.new(WHITE, ICE), Size = NS({ { 0, 0.3 * k }, { 1, 0 } }),
		Lifetime = NumberRange.new(0.5, 0.8), Speed = NumberRange.new(4, 5), Drag = 3,
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90),
	})

	-- every frame: the pair rides the tilted path round the head and the two stars circle each other across it (curvy:
	-- each star draws a coil round the path), the constellation sways
	local t0 = os.clock()
	self._orbit, self._pair, self._rollA, self._rollB = 0, 0, 0, 0
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 or not head.Parent then return end
		local now = os.clock() - t0
		local since = os.clock() - self._burstAt
		-- burst: charge (0-0.25 s: the pair pulls in tight and speeds up), then it flies wide and settles back
		local speed, pairR, starScale = 1, SPEC.pairR, 1
		if since >= 0 and since < SPEC.charge then
			local x = since / SPEC.charge
			speed, pairR, starScale = 1 + 2 * x, SPEC.pairR * (1 - 0.6 * x), 1 + 0.25 * x
		elseif since >= SPEC.charge and since < 1.6 then
			local x = (since - SPEC.charge) / (1.6 - SPEC.charge)
			local e = 1 - (1 - x) ^ 3
			speed = 3 - 2 * e
			pairR = SPEC.pairR * (0.4 + 1.6 * math.sin(math.min(1, x * 1.4) * math.pi) + 0.6 * e)
			starScale = 1.25 - 0.25 * e
		end
		-- (owner, 7 Dec: "rn the star dont even move. its just there physically solid": his account has the game's Reduce
		-- Motion On, which froze it) Reduced Motion only calms it: half speed, no burst flash; it never stands still
		if self._calm then speed = 0.5 end
		self._orbit = (self._orbit + dt * speed * 2 * math.pi / SPEC.orbitPeriod) % (2 * math.pi)
		self._pair = (self._pair + dt * speed * 2 * math.pi / SPEC.pairPeriod) % (2 * math.pi)
		self._rollA = (self._rollA + dt * SPEC.rollA * (if self._calm then 0.5 else 1)) % 360
		self._rollB = (self._rollB + dt * SPEC.rollB * (if self._calm then 0.5 else 1)) % 360
		local R = SPEC.orbitR * k
		-- the path: tilted (front up, over the eyes), and the tilt itself slowly swings round so the path breathes in 3D
		local yaw = select(2, hrp.CFrame:ToEulerAnglesYXZ())
		local wob = math.sin(now / SPEC.wobblePeriod * 2 * math.pi)
		local orbitRot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(SPEC.tilt), 0, math.rad(SPEC.wobble * wob))
		local c = head.Position + Vector3.new(0, SPEC.orbitUp * k, 0)
		local th = self._orbit
		local radial = orbitRot:VectorToWorldSpace(Vector3.new(math.cos(th), 0, math.sin(th)))
		local normal = orbitRot.UpVector
		local pairC = c + radial * R
		local ph = self._pair
		local off = (radial * math.cos(ph) + normal * math.sin(ph)) * (pairR * k)
		local posA, posB = pairC + off, pairC - off * SPEC.pairBias
		local cam = workspace.CurrentCamera
		local camPos = if cam then cam.CFrame.Position else c + Vector3.new(0, 0, 10)
		local pulse = math.sin(now * 2 * math.pi / 1.3)
		local cfA = CFrame.lookAt(posA, camPos) * CFrame.Angles(0, 0, math.rad(self._rollA))
		local cfB = CFrame.lookAt(posB, camPos) * CFrame.Angles(0, 0, math.rad(self._rollB))
		local sA, sB = starScale * (1 + 0.05 * pulse), starScale * (1 - 0.08 * pulse)
		for _, e in self._starA do
			e.part.CFrame = cfA * (e.baseRel.Rotation + e.baseRel.Position * sA)
			e.part.Size = e.base * sA
		end
		for _, e in self._starB do
			e.part.CFrame = cfB * (e.baseRel.Rotation + e.baseRel.Position * sB)
			e.part.Size = e.base * sB
		end
		for _, e in self._halo do
			e.part.CFrame = CFrame.new(c) * orbitRot
		end
		self._carriers[1].CFrame = CFrame.new(posA) * orbitRot
		self._carriers[2].CFrame = CFrame.new(posB) * orbitRot
		-- the glow breathes and the flare cross turns (faster while bursting)
		for i, gl in self._glows do
			local b = math.sin((now / 1.1 + gl.phase) * 2 * math.pi)
			gl.glow.ImageTransparency = 0.2 - 0.12 * b
			gl.flare.Rotation = (now * (if i == 1 then 25 else -40) * speed) % 360
			gl.flare.ImageTransparency = 0.1 - 0.08 * b
		end
		if self._lod == 0 then
			local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -12 * k, 0), self._ray)
			if hit then
				self._sigil.CFrame = CFrame.new(hit.Position + Vector3.new(0, 0.04, 0)) * CFrame.Angles(0, now * 0.35 * speed, 0)
				self._sigilImg.ImageTransparency = 0.15 - 0.1 * pulse
			else
				self._sigilImg.ImageTransparency = 1
			end
			local sway = if self._calm then 0 else math.sin(now / 3.6 * 2 * math.pi) * 0.06 * k
			local y = SPEC.backY * k + sway
			-- the beam runs left -> right across the back; its width is up / down (attachment axes: X along, Y up)
			self._a0.CFrame = CFrame.new(-self._backW / 2, y + self._backH * 0.25, self._backZ)
			self._a1.CFrame = CFrame.new(self._backW / 2, y + self._backH * 0.25, self._backZ)
			-- twinkle: the constellation breathes a little brighter and dimmer (1.8 s)
			self._beam.Brightness = 1.4 + 0.4 * math.sin(now / 1.8 * 2 * math.pi)
		end
	end))
	for _, e in crownParts do e.base = e.part.Size end
	self:_apply()
	return self
end

function NorthStarFX:_apply()
	local lod, m, p = self._lod, self._share, self._power
	local calm = self._calm
	local full = lod == 0 and not calm
	if self._dust then self._dust.Rate = if full then (3 + 3 * p) * m else 0 end
	-- the flame is the aura itself: it burns calmly under Reduced Motion too, never off unless LOD'd
	if self._flame then self._flame.Rate = if lod == 0 then (5 + 5 * p) * m * (if calm then 0.5 else 1) else 0 end
	if self._sigil then self._sigil:FindFirstChildOfClass("SurfaceGui").Enabled = lod == 0 end
	for _, sp in self._sparkles or {} do sp.Rate = if lod <= 1 then 2 * m + 0.5 else 0 end end
	for _, tr in self._starTrails or {} do tr.Enabled = lod == 0 end
	for _, gl in self._glows or {} do gl.bb.Enabled = lod <= 1 end
	if self._beam then self._beam.Enabled = lod == 0 end
	for _, tr in self._trails do tr.Enabled = lod == 0 end
	if self._light then self._light.Enabled = lod <= 1 end
	for _, list in { self._crown, self._halo } do
		for _, e in list do e.part.Transparency = if lod >= 2 then 1 else ((e.part.Name == "Halo_Ring") and SPEC.pathT or 0) end
	end
end

function NorthStarFX:SetPower(p)
	self._power = math.clamp(p, 0, 1)
	self:_apply()
end

function NorthStarFX:SetLOD(level)
	if level == self._lod then return end
	self._lod = level
	self:_apply()
end

-- the spec's 4 beats: charge (0-0.25 s, crown), open + peak (the flipbook), fade (crown spin slows)
function NorthStarFX:Burst()
	if self._lod > 0 or self._calm then return end
	self._burstAt = os.clock()
	task.delay(SPEC.charge, function()
		if not self._burst or not self._burst.Parent then return end
		self._burst:Emit(2) -- two copies a few degrees apart: denser rays, still one flipbook
		self._burstDust:Emit(math.max(6, math.floor(14 * self._share)))
	end)
end

function NorthStarFX:Destroy()
	for _, c in self._conns do c:Disconnect() end
	for _, x in self._owned do if x.Parent then x:Destroy() end end
end

NorthStarFX.Preset = "north_star"
return NorthStarFX
