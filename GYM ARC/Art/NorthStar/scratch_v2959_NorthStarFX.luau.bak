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
-- burst, no spin (a still crown).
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
}
local SPEC = {
	headWidth = 1.2, crownUp = 0.95, haloDown = 0.40, crownSpin = 22, haloSpin = -45, haloTilt = 6,
	bob = 0.08, bobPeriod = 2.4, backZ = 1.15, backY = 0.45, backW = 3.4, backH = 1.45,
	charge = 0.25, burstLife = 0.95, spinPeak = 360,
}
-- piece -> material and colour (sheet tones; gold light is the glowing core)
local LOOK = {
	-- (Play check, 7 Dec: the sheet's pale ice read pure white in the gym light) one step deeper than the sheet, so the
	-- star reads ICE blue next to the gold gem
	Crown_IceL = { Enum.Material.SmoothPlastic, Color3.fromHex("#BDE6FF") },
	Crown_IceM = { Enum.Material.SmoothPlastic, Color3.fromHex("#7FC6F0") },
	Crown_IceD = { Enum.Material.SmoothPlastic, Color3.fromHex("#3E86C8") },
	Crown_GoldL = { Enum.Material.Neon, Color3.fromHex("#FFD04A") },
	Crown_GoldM = { Enum.Material.SmoothPlastic, Color3.fromHex("#FFB627") },
	Crown_GoldD = { Enum.Material.SmoothPlastic, Color3.fromHex("#C8740E") },
	Halo_Ring = { Enum.Material.Neon, Color3.fromHex("#FFC94D"), 0.15 }, -- (Play check: a paler gold blew out to a white bar)
	Halo_Stars = { Enum.Material.Neon, Color3.fromHex("#FFD86B") },
}
local GOLD, ICE, WHITE = Color3.fromHex("#FFE999"), Color3.fromHex("#A8E2FF"), Color3.new(1, 1, 1)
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

	-- CROWN + HALO: clones of the Blender meshes, anchored, moved every frame (never welded to the head: no physics, no
	-- extra assembly mass, and it can spin / bob freely)
	local rig = own(Instance.new("Model"))
	rig.Name = "NorthStarCrown"
	-- the crown's centre = the middle of the box round all Crown_* pieces (the star is symmetric about its centre in
	-- Blender; each tone piece's own pivot is its own box centre, so no single piece marks it)
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in src:GetDescendants() do
		if p:IsA("MeshPart") and string.sub(p.Name, 1, 5) == "Crown" then
			lo, hi = lo:Min(p.Position - p.Size / 2), hi:Max(p.Position + p.Size / 2)
		end
	end
	local crownParts, haloParts = {}, {}
	if lo.X == math.huge then return nil end
	local centre = CFrame.new((lo + hi) / 2)
	for _, p in src:GetDescendants() do
		if p:IsA("MeshPart") and LOOK[p.Name] then
			local look = LOOK[p.Name]
			local c = p:Clone()
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
			c.Material, c.Color, c.Transparency = look[1], look[2], look[3] or 0
			-- (Play check: the gold gem's tone pieces drew inside-out, only their rims showed) both sides drawn; 672 tris
			pcall(function() c.DoubleSided = true end)
			c.Size = p.Size * k
			local rel = centre:ToObjectSpace(p.CFrame)
			local entry = { part = c, rel = rel.Rotation + rel.Position * k }
			if string.sub(p.Name, 1, 4) == "Halo" then table.insert(haloParts, entry) else table.insert(crownParts, entry) end
			c.Parent = rig
		end
	end
	self._crown, self._halo = crownParts, haloParts
	local glow = crownParts[1] and crownParts[1].part
	for _, e in crownParts do if e.part.Name == "Crown_GoldL" then glow = e.part end end
	if glow and not self._others then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = GOLD, 7 * k, 1.1, false
		light.Parent = glow
		self._light = light
	end
	-- a few twinkles round the crown
	if glow then
		self._crownSparkle = emitter(glow, {
			Texture = NorthStarFX.Images.twinkle, LightEmission = 1, Brightness = 1.4,
			FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
			Color = ColorSequence.new(WHITE, GOLD), Size = NumberSequence.new(0.35 * k),
			Lifetime = NumberRange.new(0.6, 0.9), Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 90),
		})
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
			tr.Texture, tr.TextureMode, tr.TextureLength = NorthStarFX.Images.trail, Enum.TextureMode.Stretch, 1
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
		Texture = NorthStarFX.Images.burst, LightEmission = 1, Brightness = 3.2,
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

	-- (Play check, 7 Dec: the crown sat inside a Santa hat) hats / hair / antlers on the head: the crown floats over the
	-- tallest one. Measured in the head's space when accessories change, never per frame.
	self._hatTop = head.Size.Y / 2
	local function measureHats()
		local topY = head.Size.Y / 2
		for _, acc in character:GetChildren() do
			local h = acc:IsA("Accessory") and acc:FindFirstChild("Handle")
			if h and h:IsA("BasePart") then
				local rel = head.CFrame:ToObjectSpace(h.CFrame)
				local s = h.Size / 2
				local up2 = rel.Position.Y + math.abs(rel.XVector.Y) * s.X + math.abs(rel.YVector.Y) * s.Y + math.abs(rel.ZVector.Y) * s.Z
				topY = math.max(topY, math.min(up2, head.Size.Y / 2 + 2.5 * k))
			end
		end
		self._hatTop = topY
	end
	measureHats()
	local pending = false
	local function remeasure()
		if pending then return end
		pending = true
		task.delay(0.5, function() pending = false; if head.Parent then measureHats() end end)
	end
	table.insert(self._conns, character.ChildAdded:Connect(remeasure))
	table.insert(self._conns, character.ChildRemoved:Connect(remeasure))

	-- every frame: crown + halo follow the head (bob, spin, burst charge), the constellation sways
	local t0 = os.clock()
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 or not head.Parent then return end
		local now = os.clock() - t0
		local since = os.clock() - self._burstAt
		local scale, spinRate = 1, SPEC.crownSpin
		if since >= 0 and since < SPEC.charge then
			local x = since / SPEC.charge
			scale, spinRate = 1 + 0.25 * x, 90
		elseif since >= SPEC.charge and since < 1.6 then
			local x = (since - SPEC.charge) / (1.6 - SPEC.charge)
			scale = 1.25 - 0.25 * math.min(1, x * 1.5)
			spinRate = SPEC.spinPeak + (SPEC.crownSpin - SPEC.spinPeak) * x
		end
		if self._calm then spinRate = 0 end
		self._spin = (self._spin + spinRate * dt) % 360
		self._haloSpin = (self._haloSpin + (if self._calm then 0 else SPEC.haloSpin) * dt) % 360
		local bob = if self._calm then 0 else math.sin(now / SPEC.bobPeriod * 2 * math.pi) * SPEC.bob * k
		local top = head.CFrame * CFrame.new(0, head.Size.Y / 2, 0)
		local at = CFrame.new(top.Position) * CFrame.Angles(0, select(2, hrp.CFrame:ToEulerAnglesYXZ()), 0)
		-- over the head (spec 0.95 x head), or over the tallest hat with the halo (0.40 under the centre) clear of it
		local up = math.max(SPEC.crownUp * k, self._hatTop - head.Size.Y / 2 + 0.75 * k)
		local crownCF = at * CFrame.new(0, up + bob, 0)
		for _, e in self._crown do
			local rel = e.rel
			if scale ~= 1 then rel = rel.Rotation + rel.Position * scale end
			e.part.CFrame = crownCF * CFrame.Angles(0, math.rad(self._spin), 0) * rel
			if scale ~= 1 then e.part.Size = e.base and e.base * scale or e.part.Size end
		end
		local haloCF = crownCF * CFrame.Angles(math.rad(SPEC.haloTilt), math.rad(self._haloSpin), 0)
		for _, e in self._halo do
			e.part.CFrame = haloCF * e.rel
		end
		if self._lod == 0 then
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
	if self._crownSparkle then self._crownSparkle.Rate = if lod <= 1 and not calm then 2 * m + 0.5 else 0 end
	if self._beam then self._beam.Enabled = lod == 0 end
	for _, tr in self._trails do tr.Enabled = lod == 0 end
	if self._light then self._light.Enabled = lod <= 1 end
	for _, list in { self._crown, self._halo } do
		for _, e in list do e.part.Transparency = if lod >= 2 then 1 else ((e.part.Name == "Halo_Ring") and 0.15 or 0) end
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
