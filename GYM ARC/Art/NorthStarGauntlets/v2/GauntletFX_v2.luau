-- GauntletFX (8 Dec 2026, worker north-star-pack; v2 pieces + jewel pulse same day): the NORTH STAR GAUNTLETS' life on every client.
-- Shared/Gear builds the gauntlets (kinds NSGauntletR / NSGauntletL, CosmeticService while the player owns them).
-- This module:
--  * IDLE: the gold glow seams (NSG_Seams, Neon) breathe slowly, a soft warm light sits on each star.
--  * Rep(character): every rep's drive (MachineClient, the same moment LiftFX.Drive uses) flashes the seams and the star,
--    a ring of gold twinkles bursts off each fist, and the "lifting" glow (sparkles drifting off the knuckles) stays on for
--    LIFT_HOLD seconds after the last rep, so it runs the whole time someone is lifting.
--  * LOD: past LOD_FAR studs from the camera the small pieces (finger bands, seams, gems, cuff seam/band) are hidden and the
--    lights and emitters are off; a gauntlet off-screen far away costs almost nothing.
-- Textures: our own Blender renders (vault GYM ARC/Art/NorthStar/ids.json): twinkle 4x4 flipbook, glow, flare.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local GauntletFX = {}

local LOD_FAR = 60
local LIFT_HOLD = 1.6
local GOLD = Color3.fromHex("#FFD36A")
local GOLD_HOT = Color3.fromHex("#FFF4C9")
local TWINKLE = "rbxassetid://138694354534250" -- ns_twinkle_4x4
local GLOW = "rbxassetid://132807774735603"    -- ns2_glowA
local FLARE = "rbxassetid://95206565131392"    -- ns2_flareA

-- the pieces hidden far away (the silhouette stays: shell, knuckles, star, cuff)
local SMALL = { NSG_FingerRing = true, NSG_TipRing = true, NSG_Seams = true, NSG_ThumbRing = true, NSG_PalmStrap = true,
	NSG_CuffGemA = true, NSG_CuffGemB = true, NSG_CuffGemC = true, NSG_CuffGemD = true, NSG_CuffMountA = true,
	NSG_CuffMountB = true, NSG_CuffMountC = true, NSG_CuffMountD = true, NSG_Ruby = true }
-- (v2, founder 8 Dec: "the star/ruby/gems glow softly and pulse on each rep") the jewels: the ruby + emeralds flash to Neon
local JEWEL = { NSG_Ruby = true, NSG_CuffGemA = true, NSG_CuffGemB = true, NSG_CuffGemC = true, NSG_CuffGemD = true }
local PULSE = 0.32

local rigs = {} -- [gear Model] = { star, seams, light, burst, drift, small = {parts}, liftUntil, far }

local function baseName(name: string): string
	return (string.gsub(string.gsub(name, "%.%d+$", ""), "%d+$", ""))
end

local function rigOf(gear: Model)
	local rig = rigs[gear]
	if rig then return rig end
	local star = gear:FindFirstChild("NSG_Star")
	if not (star and star:IsA("BasePart")) then return nil end
	rig = { small = {}, jewels = {}, liftUntil = 0, far = false }
	for _, part in ipairs(gear:GetChildren()) do
		if part:IsA("BasePart") then
			local name = baseName(part.Name)
			if SMALL[name] or SMALL[part.Name] then table.insert(rig.small, part) end
			if part.Name == "NSG_Seams" then rig.seams = part end
			if JEWEL[part.Name] then table.insert(rig.jewels, { part = part, mat = part.Material }) end
		end
	end
	rig.star = star
	local at = Instance.new("Attachment")
	at.Name = "GauntletFXAt"
	at.Parent = star
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = GOLD, 6, 0.6, false
	light.Parent = at
	rig.light = light
	-- (founder 8 Dec, v2) the star's soft glow is a billboard flare, not mesh strands: sized to the fitted star, depth-tested
	-- (the fist hides it from the palm side), breathing when idle, bright on a rep
	local bb = Instance.new("BillboardGui")
	bb.Name = "GauntletGlow"
	bb.LightInfluence, bb.AlwaysOnTop, bb.MaxDistance = 0, false, LOD_FAR
	local s = math.max(star.Size.X, star.Size.Y, star.Size.Z) * 2.1
	bb.Size = UDim2.fromScale(s, s)
	-- (Play 8 Dec: centred in the star's plane the fist hid it; pulled toward the camera it shows on the star's side, and
	-- from the palm side the fist still hides it)
	bb.StudsOffset = Vector3.new(0, 0, s / 2.1 * 0.6)
	bb.Adornee = star
	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.Image = GLOW
	img.ImageColor3 = GOLD
	img.ImageTransparency = 0.6
	img.Parent = bb
	bb.Parent = star
	rig.glow = img
	-- the rep burst: a ring of twinkles thrown off the fist
	local burst = Instance.new("ParticleEmitter")
	burst.Name = "GauntletBurst"
	burst.Texture = TWINKLE
	burst.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	burst.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	burst.Color = ColorSequence.new(GOLD_HOT, GOLD)
	burst.LightEmission, burst.LightInfluence = 1, 0
	burst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.05) })
	burst.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
	burst.Lifetime = NumberRange.new(0.35, 0.6)
	burst.Speed = NumberRange.new(5, 8)
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Drag = 6
	burst.Rate = 0
	burst.Parent = at
	rig.burst = burst
	-- the flash on the star
	local flash = Instance.new("ParticleEmitter")
	flash.Name = "GauntletFlash"
	flash.Texture = FLARE
	flash.Color = ColorSequence.new(GOLD_HOT)
	flash.LightEmission, flash.LightInfluence = 1, 0
	flash.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.3, 1.6), NumberSequenceKeypoint.new(1, 0.4) })
	flash.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
	flash.Lifetime = NumberRange.new(0.22)
	flash.Speed = NumberRange.new(0)
	flash.LockedToPart = true
	flash.Rate = 0
	flash.Parent = at
	rig.flash = flash
	-- while lifting: soft gold motes drifting up off the fist
	local drift = Instance.new("ParticleEmitter")
	drift.Name = "GauntletDrift"
	drift.Texture = GLOW
	drift.Color = ColorSequence.new(GOLD)
	drift.LightEmission, drift.LightInfluence = 1, 0
	drift.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0) })
	drift.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	drift.Lifetime = NumberRange.new(0.6, 1.0)
	drift.Speed = NumberRange.new(0.6, 1.4)
	drift.SpreadAngle = Vector2.new(40, 40)
	drift.Acceleration = Vector3.new(0, 2, 0)
	drift.Rate = 14
	drift.Enabled = false
	drift.Parent = at
	rig.drift = drift
	rigs[gear] = rig
	gear.Destroying:Connect(function() rigs[gear] = nil end)
	return rig
end

local function gauntletsOf(character: Model?): { Model }
	local out = {}
	local folder = character and character:FindFirstChild("Cosmetics")
	if not folder then return out end
	for _, gear in ipairs(folder:GetChildren()) do
		local kind = gear:IsA("Model") and gear:GetAttribute("GearKind")
		if kind == "NSGauntletR" or kind == "NSGauntletL" then table.insert(out, gear) end
	end
	return out
end

-- one rep's drive: flash + burst on both fists, the lifting glow kept on
function GauntletFX.Rep(character: Model?)
	for _, gear in ipairs(gauntletsOf(character)) do
		local rig = rigOf(gear)
		if not rig or rig.far then continue end
		rig.liftUntil = os.clock() + LIFT_HOLD
		rig.burst:Emit(10)
		rig.flash:Emit(1)
		rig.light.Brightness = 3
		if rig.glow then
			rig.glow.ImageTransparency = 0.05
			TweenService:Create(rig.glow, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0.55 }):Play()
		end
		TweenService:Create(rig.light, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0.6 }):Play()
		-- the jewels pulse: Neon for a beat, then back to their own material
		rig.pulse = (rig.pulse or 0) + 1
		local my = rig.pulse
		for _, j in ipairs(rig.jewels) do j.part.Material = Enum.Material.Neon end
		task.delay(PULSE, function()
			if rig.pulse ~= my then return end
			for _, j in ipairs(rig.jewels) do if j.part.Parent then j.part.Material = j.mat end end
		end)
		if rig.seams then
			rig.seams.Color = GOLD_HOT
			TweenService:Create(rig.seams, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Color = GOLD }):Play()
		end
	end
end

-- idle breathing, lifting glow, LOD: every frame for the breathing, the LOD/scan 4x a second
local scanT = 0
RunService.Heartbeat:Connect(function(dt)
	scanT += dt
	local t = os.clock()
	if scanT >= 0.25 then
		scanT = 0
		local cam = workspace.CurrentCamera
		local eye = cam and cam.CFrame.Position or Vector3.zero
		for _, player in ipairs(Players:GetPlayers()) do
			for _, gear in ipairs(gauntletsOf(player.Character)) do rigOf(gear) end
		end
		for gear, rig in pairs(rigs) do
			if not gear.Parent then rigs[gear] = nil continue end
			local far = (rig.star.Position - eye).Magnitude > LOD_FAR
			if far ~= rig.far then
				rig.far = far
				for _, part in ipairs(rig.small) do part.LocalTransparencyModifier = if far then 1 else 0 end
				rig.light.Enabled = not far
			end
			rig.drift.Enabled = not far and t < rig.liftUntil
			if rig.glow then -- (the fit resizes the star when the body grows)
				local g = math.max(rig.star.Size.X, rig.star.Size.Y, rig.star.Size.Z) * 2.1
				rig.glow.Parent.Size = UDim2.fromScale(g, g)
				rig.glow.Parent.StudsOffset = Vector3.new(0, 0, g / 2.1 * 0.6)
			end
		end
	end
	-- the seams breathe (only near ones; a rep's flash tween wins while it runs)
	local glow = 0.5 + 0.5 * math.sin(t * 2.2)
	for _, rig in pairs(rigs) do
		if not rig.far and rig.light and t > rig.liftUntil - LIFT_HOLD + 0.5 then
			rig.light.Brightness = 0.45 + 0.35 * glow
			if rig.glow then rig.glow.ImageTransparency = 0.72 - 0.18 * glow end
		end
	end
end)

return GauntletFX
