--!strict
-- ReplicatedStorage.Shared.VFX.AbsoluteZeroFX (8 Dec 2026, worker absolute-zero): the ABSOLUTE ZERO aura, a whole custom
-- aura like NorthStarFX (same API: Build(character, {others}), SetPower, SetLOD, Burst, Destroy; client-only parts in
-- workspace.AuraLocal). Meshes: GymAssets.AbsoluteZeroVFX (Art/AbsoluteZero/aura/build_aura.py, from the ChatGPT VFX
-- sheet, gated front 0.888 / side 0.841). Pieces:
--   frost shells A + B (ForceField, open front, swept back) that breathe; 6 ice shards (L/M/S x2) orbiting at 3 speeds;
--   the frost sigil on the floor (turning); ice dust rising; a cold glow at the chest; the FREEZE PULSE every 9 s
--   (sheet panel 5: 0-0.15 s pull in, 0.15-0.25 ring burst, 0.25-0.35 flash, 0.35-0.6 settle).
-- Preset "whiteout" = the WHITEOUT mini aura: snow-white/silver palette, one shell, 2 small shards, no pulse ring.
-- Theme.ReducedMotion: half speed, no pulse (never frozen). Phones / low-end / other players: ShellB, half the shards
-- and the dust go.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local AbsoluteZeroFX = {}
AbsoluteZeroFX.__index = AbsoluteZeroFX

local function id(n) return "rbxassetid://" .. n end
AbsoluteZeroFX.Images = {
	bloom = id(88882361217312), -- NorthStar's white bloom (tinted)
	halo = id(100313864898946), -- NorthStar's white ring glow (tinted)
	spark = id(81650896887745),
	snow = id(81209078865265), -- lift-fx AbsoluteZero kit glint (shared with the Frost lift kit)
	flash = id(119792313445119), -- lift-fx AbsoluteZero kit flash (one look across aura + kit)
}
local C = Color3.fromHex
local NEON, FF, SP = Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.SmoothPlastic
local PALETTE = {
	absolute_zero = {
		shellA = { FF, C("#6FD3F7") }, shellB = { FF, C("#BFEFFF") },
		ice = { SP, C("#3FA9E8"), 0.3 }, core = { NEON, C("#8FE6FF"), 0.42 },
		glow = C("#6FD3F7"), flash = C("#E8FCFF"), dust = C("#CFF4FF"), light = C("#7FD8FF"),
	},
	whiteout = {
		shellA = { FF, C("#E8F4FF") }, shellB = { FF, C("#FFFFFF") },
		ice = { SP, C("#B8C4D6"), 0.25 }, core = { NEON, C("#F4F8FF"), 0.5 },
		glow = C("#E8F4FF"), flash = C("#FFFFFF"), dust = C("#FFFFFF"), light = C("#E8F4FF"),
	},
}
local SPEC = {
	bodyHeight = 5.0, bodyWidth = 2.2,
	-- glTF import turns Blender's front (-Y) to the model's +Z: the shells are turned half round to stand at the back
	flip = math.pi,
	shellBreathe = 0.03, shellPeriod = 2.6, shellSway = 4,
	orbitR = { 2.2, 1.9, 2.5 }, orbitY = { 0.4, -0.9, 1.6 }, orbitPeriod = { 5.2, 6.4, 7.6 }, bob = 0.25,
	sigilSpin = -10, sigilUp = 0.08,
	autoEvery = 9, pulse = 0.6, pulseY = 0.6, pulseR = 3.2, glow = 4.2,
}
-- the freeze pulse keys (t in s, value): shard pull-in share, ring scale, ring opacity, flash opacity, shell scale
local K = {
	pull = { { 0, 0 }, { 0.15, 0.55 }, { 0.25, -0.15 }, { 0.6, 0 } },
	ring = { { 0.15, 0.25 }, { 0.25, 1 }, { 0.45, 1.25 } },
	ringO = { { 0.14, 0 }, { 0.16, 1 }, { 0.3, 0.8 }, { 0.45, 0 } },
	flash = { { 0.24, 0 }, { 0.27, 1 }, { 0.35, 0.6 }, { 0.5, 0 } },
	shell = { { 0, 1 }, { 0.15, 0.94 }, { 0.25, 1.08 }, { 0.6, 1 } },
}
local function key(keys, t: number): number
	if t <= keys[1][1] then return keys[1][2] end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t <= b[1] then
			local x = (t - a[1]) / (b[1] - a[1])
			x = x * x * (3 - 2 * x)
			return a[2] + (b[2] - a[2]) * x
		end
	end
	return keys[#keys][2]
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
	return assets and assets:FindFirstChild("AbsoluteZeroVFX") :: Model?
end

function AbsoluteZeroFX.Build(character: Model, opts)
	local hrp = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local src = template()
	if not hrp or not src or not src:FindFirstChild("AZ_ShellA", true) then return nil end
	local variant = (opts and opts.preset) or "absolute_zero"
	local pal = PALETTE[variant] or PALETTE.absolute_zero
	local white = variant == "whiteout"
	local self = setmetatable({ _owned = {}, _conns = {}, _power = 0.15, _lod = 0, _burstAt = -100, _calm = reducedMotion() }, AbsoluteZeroFX)
	local function own(x) table.insert(self._owned, x); return x end
	local reduced = UserInputService.TouchEnabled or (opts and opts.others) or false
	local okLow, LowEnd = pcall(require, Shared.LowEnd)
	if okLow and LowEnd.IsLowEnd() then reduced = true end
	self._others = opts and opts.others or false

	local ext = character:GetExtentsSize()
	local kb = math.clamp(math.max(ext.Y / SPEC.bodyHeight, ext.X / SPEC.bodyWidth), 0.7, 3)
	if white then kb *= 0.85 end -- the mini aura is a size smaller
	local rig = own(Instance.new("Model"))
	rig.Name = if white then "WhiteoutAura" else "AbsoluteZeroAura"
	local function piece(name: string, look, size: number): BasePart?
		local p = src:FindFirstChild(name, true)
		if not (p and p:IsA("MeshPart")) then return nil end
		local c = p:Clone()
		c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
		c.Material, c.Color, c.Transparency = look[1], look[2], look[3] or 0
		pcall(function() c.DoubleSided = true end)
		c.Size = p.Size * size
		c:SetAttribute("Base", c.Size)
		c:SetAttribute("BaseT", c.Transparency)
		c.Parent = rig
		return c
	end
	-- every AZ_ piece shares the Blender origin (= the HRP for a 5-stud body, the sigil centre is on it): each piece's
	-- offset from AZ_Sigil places it; the sigil itself goes on the floor
	local ref = (src:FindFirstChild("AZ_Sigil", true) :: BasePart).Position
	local function off(p: BasePart?): Vector3
		local o = p and src:FindFirstChild(p.Name, true) :: BasePart
		return if o then (o.Position - ref) * kb else Vector3.zero
	end
	self._shells = {}
	for i, n in { "AZ_ShellA", "AZ_ShellB" } do
		if i == 2 and (reduced or white) then continue end
		local p = piece(n, if i == 1 then pal.shellA else pal.shellB, kb)
		if p then table.insert(self._shells, { part = p, off = off(p), sway = if i == 1 then 1 else -1 }) end
	end
	self._sigil = { piece("AZ_Sigil", pal.ice, kb), piece("AZ_SigilCore", pal.core, kb) }
	-- shards: L L M M S S (whiteout: S S), each an ice body + a Neon core, on 3 orbits
	self._shards = {}
	local sizes = if white then { "S", "S" } elseif reduced then { "L", "M", "S" } else { "L", "L", "M", "M", "S", "S" }
	for i, sz in sizes do
		local body, core = piece("AZ_Shard" .. sz, pal.ice, kb * 1.1), piece("AZ_Shard" .. sz .. "Core", pal.core, kb * 1.1)
		local lane = (i - 1) % 3 + 1
		table.insert(self._shards, { body = body, core = core, lane = lane, phase = (i - 1) * 2 * math.pi / #sizes + (if i % 2 == 0 then math.pi else 0),
			tilt = math.rad(15 + 10 * lane), spin = (if i % 2 == 0 then -1 else 1) * (40 + 15 * lane) })
	end
	-- the pulse ring (not on whiteout): hidden until a pulse
	self._ring = if white then nil else piece("AZ_PulseRing", pal.core, kb)
	if self._ring then self._ring.Transparency = 1 end

	-- chest glow + flash card (camera-facing) on an invisible anchor
	local anchor = Instance.new("Part")
	anchor.Name, anchor.Size, anchor.Transparency = "AZ_Anchor", Vector3.new(0.2, 0.2, 0.2), 1
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow = true, false, false, false, false
	anchor.Parent = rig
	local bb = Instance.new("BillboardGui")
	bb.Name = "AbsoluteZeroGlow"
	bb.Size = UDim2.fromScale(SPEC.glow * kb, SPEC.glow * kb)
	bb.LightInfluence, bb.Brightness, bb.AlwaysOnTop, bb.ResetOnSpawn, bb.MaxDistance = 0, 1.4, false, false, 160
	bb.Adornee, bb.Parent = anchor, anchor
	local function layer(name, img, col, scale, z)
		local l = Instance.new("ImageLabel")
		l.Name, l.BackgroundTransparency, l.Image, l.ImageColor3, l.ImageTransparency, l.ZIndex = name, 1, img, col, 1, z
		l.AnchorPoint, l.Position, l.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(scale, scale)
		l.Parent = bb
		return l
	end
	local flashImg = if string.find(AbsoluteZeroFX.Images.flash, "//0$") then AbsoluteZeroFX.Images.halo else AbsoluteZeroFX.Images.flash
	self._glow = layer("Glow", AbsoluteZeroFX.Images.bloom, pal.glow, 0.7, 1)
	self._flash = layer("Flash", flashImg, pal.flash, 1, 2)
	self._anchor, self._bb = anchor, bb
	-- ice dust (sheet panel 6): small snowflakes drifting up round the body
	local att = Instance.new("Attachment"); att.Parent = anchor
	local snowImg = if string.find(AbsoluteZeroFX.Images.snow, "//0$") then AbsoluteZeroFX.Images.spark else AbsoluteZeroFX.Images.snow
	local dust = Instance.new("ParticleEmitter")
	dust.Texture, dust.Rate, dust.LightEmission, dust.LightInfluence = snowImg, if reduced then 3 else 7, 0.8, 0
	dust.Lifetime, dust.Speed, dust.Drag = NumberRange.new(1.6, 2.6), NumberRange.new(0.6 * kb, 1.4 * kb), 0.5
	dust.SpreadAngle, dust.Acceleration = Vector2.new(180, 180), Vector3.new(0, 0.8 * kb, 0)
	dust.Shape, dust.ShapeStyle = Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Volume
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.22 * kb), NumberSequenceKeypoint.new(1, 0) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.15), NumberSequenceKeypoint.new(1, 1) })
	dust.Color = ColorSequence.new(pal.dust)
	dust.RotSpeed, dust.Rotation = NumberRange.new(-60, 60), NumberRange.new(0, 360)
	dust.Parent = att
	-- the anchor is 0.2 studs: the cylinder emit shape is the anchor's size, so a separate body-sized emitter part carries it
	local vol = Instance.new("Part")
	vol.Name, vol.Size, vol.Transparency = "AZ_Dust", Vector3.new(3.2, 5, 3.2) * kb, 1
	vol.Anchored, vol.CanCollide, vol.CanQuery, vol.CanTouch, vol.CastShadow = true, false, false, false, false
	vol.Parent = rig
	att.Parent = vol
	self._dust, self._vol = dust, vol
	-- burst snow (the settle frame)
	local burst = dust:Clone()
	burst.Rate, burst.Speed, burst.Drag = 0, NumberRange.new(4 * kb, 8 * kb), 3
	burst.Shape = Enum.ParticleEmitterShape.Box
	burst.Parent = Instance.new("Attachment")
	burst.Parent.Parent = anchor
	self._burst = burst
	if not self._others then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Shadows = pal.light, 9 * kb, if white then 0.9 else 1.3, false
		light.Parent = anchor
		self._light = light
	end
	rig.Parent = localFolder()

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character, localFolder() }
	local t0 = os.clock()
	local ang = { 0, 0, 0 }
	local sigilSpin, roll = 0, 0
	local nextAuto = os.clock() + 2 + math.random() * SPEC.autoEvery
	local function setT(p: BasePart?, extra: number)
		if p then p.Transparency = 1 - (1 - (p:GetAttribute("BaseT") :: number)) * math.clamp(extra, 0, 1) end
	end
	table.insert(self._conns, RunService.RenderStepped:Connect(function(dt)
		if self._lod >= 2 or not hrp.Parent then return end
		local now = os.clock()
		local tl = now - t0
		if self._lod == 0 and not self._calm and not white and now >= nextAuto then
			nextAuto = now + SPEC.autoEvery
			self:Burst()
		end
		local since = now - self._burstAt
		local tp = if since >= 0 and since < SPEC.pulse then since else 9 -- 9 = idle: past every key
		local speed = if self._calm then 0.5 else 1
		for i = 1, 3 do ang[i] = (ang[i] + dt * speed * 2 * math.pi / SPEC.orbitPeriod[i]) % (2 * math.pi) end
		sigilSpin = (sigilSpin + dt * SPEC.sigilSpin * speed) % 360
		roll = (roll + dt * speed) % (2 * math.pi)

		local yaw = select(2, hrp.CFrame:ToEulerAnglesYXZ())
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -8 * kb, 0), rayParams)
		local floorY = if hit then hit.Position.Y else hrp.Position.Y - ext.Y * 0.5
		local feet = Vector3.new(hrp.Position.X, floorY, hrp.Position.Z)
		local body = feet + Vector3.new(0, 3 * kb, 0) -- the Blender origin (HRP of a 5-stud body)
		-- shards orbit (pulled in on the pulse, then thrown a little out), tumbling slowly
		local pull = 1 - key(K.pull, tp)
		for _, s in self._shards do
			local a = ang[s.lane] + s.phase
			local r = SPEC.orbitR[s.lane] * kb * pull
			local y = (SPEC.orbitY[s.lane] + SPEC.bob * math.sin(tl * 1.3 + s.phase)) * kb
			local pos = hrp.Position + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
			local cf = CFrame.new(pos) * CFrame.Angles(0, -a, 0) * CFrame.Angles(s.tilt, 0, 0) * CFrame.Angles(0, math.rad(s.spin) * tl, 0)
			if s.body then s.body.CFrame = cf end
			if s.core then s.core.CFrame = cf end
		end
		if self._lod ~= 0 then return end
		-- shells: stand on the feet at the back, breathe, sway; squeeze on the pull, bloom on the burst
		local breathe = (1 + SPEC.shellBreathe * math.sin(tl * 2 * math.pi / SPEC.shellPeriod) * speed) * key(K.shell, tp)
		local sway = math.rad(SPEC.shellSway) * math.sin(tl * 2 * math.pi / 4.6)
		for _, e in self._shells do
			local root = CFrame.new(body) * CFrame.Angles(0, yaw + SPEC.flip + sway * e.sway, 0)
			e.part.Size = (e.part:GetAttribute("Base") :: Vector3) * breathe
			e.part.CFrame = root * CFrame.new(e.off * breathe + Vector3.new(0, (breathe - 1) * 3 * kb, 0))
		end
		-- sigil on the floor, turning; hidden in the air
		local rootS = CFrame.new(feet + Vector3.new(0, SPEC.sigilUp * kb, 0)) * CFrame.Angles(0, math.rad(sigilSpin), 0)
		for _, p in self._sigil do
			if p then
				p.CFrame = rootS * CFrame.Angles(0, 0, 0) * CFrame.new(off(p))
				setT(p, if hit then 1 else 0)
			end
		end
		-- glow at the chest; flash + ring on the pulse
		local chest = hrp.Position + Vector3.new(0, SPEC.pulseY * kb, 0)
		self._anchor.CFrame = CFrame.new(chest)
		self._vol.CFrame = CFrame.new(feet + Vector3.new(0, 2.5 * kb, 0))
		local fl = key(K.flash, tp)
		self._glow.ImageTransparency = 1 - (0.32 + 0.06 * math.sin(tl * 2.2) + 0.4 * fl) * (0.5 + 0.5 * self._power)
		self._flash.ImageTransparency = 1 - fl
		self._flash.Size = UDim2.fromScale(0.6 + 0.6 * fl, 0.6 + 0.6 * fl)
		self._flash.Rotation = math.deg(roll) * 20
		if self._ring then
			local rs = key(K.ring, tp) * SPEC.pulseR
			self._ring.Size = (self._ring:GetAttribute("Base") :: Vector3) * Vector3.new(rs, 1, rs)
			self._ring.CFrame = CFrame.new(chest) * CFrame.Angles(0, roll, 0)
			self._ring.Transparency = 1 - key(K.ringO, tp) * 0.9
		end
		if tp >= 0.25 and not self._burstDone then
			self._burstDone = true
			self._burst:Emit(if reduced then 8 else 16)
		elseif tp > SPEC.pulse then
			self._burstDone = false
		end
	end))
	self:_apply()
	return self
end

function AbsoluteZeroFX:_apply()
	local lod = self._lod
	local function show(p, on) if p then p.LocalTransparencyModifier = if on then 0 else 1 end end
	for _, s in self._shards do show(s.body, lod <= 1); show(s.core, lod <= 1) end
	for _, e in self._shells do show(e.part, lod == 0) end
	for _, p in self._sigil do show(p, lod == 0) end
	show(self._ring, lod == 0)
	if self._bb then self._bb.Enabled = lod <= 1 end
	if self._dust then self._dust.Enabled = lod == 0 end
	if self._light then self._light.Enabled = lod <= 1 end
end

function AbsoluteZeroFX:SetPower(p) self._power = math.clamp(p, 0, 1) end

function AbsoluteZeroFX:SetLOD(level)
	if level == self._lod then return end
	self._lod = level
	self:_apply()
end

-- the FREEZE PULSE (sheet panel 5); also called on a critical rep by the AbsoluteZero lift kit
function AbsoluteZeroFX:Burst()
	if self._lod > 0 or self._calm then return end
	local now = os.clock()
	if now - self._burstAt < SPEC.pulse then return end
	self._burstAt = now
end

function AbsoluteZeroFX:Destroy()
	for _, c in self._conns do c:Disconnect() end
	for _, x in self._owned do if x.Parent then x:Destroy() end end
end

AbsoluteZeroFX.Presets = { absolute_zero = true, whiteout = true }
return AbsoluteZeroFX
