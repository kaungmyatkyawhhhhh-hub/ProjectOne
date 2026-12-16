-- LiftMoment (ReplicatedStorage.Shared.VFX.LiftMoment), 16 Dec 2026, core-loop feel pass (roblox-vfx-reveal): the two
-- bigger lift moments, louder the heavier the weight. `frac` = how far up the machine's weight list (0..1) -> band 1-4,
-- coloured like the plate tiers (green, yellow, blue, red: Loadline.PlateColors). One axis per band:
--   NEW PR        band 1: a spark burst in the band colour (10 + 4 per band, at most 26)
--                 band 2: + a chalk-dust ring at the feet
--                 band 3: + a soft halo behind the chest (fade only) and a warm light pulse
--                 band 4: + a second white glint wave and a low bell
--   HEAVIER PLATE (TierUp: the next weight unlocked) the same ladder one step smaller, at the bar
-- Calm: one moment at a time (a shared 1.5 s gate; a PR wins over a tier-up), particles stay phone-safe (Emit, no Rate),
-- nothing touches the camera (owner, 10 Dec: no FOV punches), Reduced Motion drops the halo's growth and the second wave.
-- Everything is client-only and cleans itself up (Debris).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Loadline = require(Shared.UI.Loadline)
local Audio = require(Shared.Audio)

local LiftMoment = {}

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local GLOW = "rbxassetid://108461610476976" -- (Config.UI.SoftGlow: the aura's soft round glow; flat discs read as target rings)
local GATE = 1.5
local lastAt, lastKind = 0, nil

function LiftMoment.Band(frac: number): number
	return math.clamp(math.floor((frac or 0) * 4) + 1, 1, 4)
end

local function colorOf(band: number): Color3
	return Loadline.PlateColor(band + 1) -- (PlateColors: 1 white, 2 green, 3 yellow, 4 blue, 5 red)
end

local function gate(kind: string): boolean
	local now = os.clock()
	if now - lastAt < GATE and not (kind == "PR" and lastKind ~= "PR") then return false end
	lastAt, lastKind = now, kind
	return true
end

local function burst(parent: Instance, color: Color3, count: number, speed: number, size: number)
	local a = Instance.new("Attachment")
	a.Parent = parent
	local e = Instance.new("ParticleEmitter")
	e.Texture = SPARK
	e.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.2), color)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.45, 0.85)
	e.Speed = NumberRange.new(speed * 0.6, speed)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 5
	e.Rate = 0
	e.LightEmission = 0.6
	e.Parent = a
	e:Emit(math.min(count, 26))
	Debris:AddItem(a, 1.3)
end

local function dust(root: BasePart, count: number)
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(0, -root.Size.Y * 0.5 - 2.6, 0)
	a.Parent = root
	local e = Instance.new("ParticleEmitter")
	e.Texture = SMOKE
	e.Color = ColorSequence.new(Loadline.Colors.Chalk)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.2) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.7, 1.1)
	e.Speed = NumberRange.new(4, 6)
	e.SpreadAngle = Vector2.new(5, 180) -- (flat: a ring along the floor)
	e.EmissionDirection = Enum.NormalId.Front
	e.Drag = 5
	e.Rate = 0
	e.LightInfluence = 0.4
	e.Parent = a
	e:Emit(count)
	Debris:AddItem(a, 1.6)
end

local function halo(part: BasePart, color: Color3, size: number)
	local reduced = Loadline.Reduced()
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(size, size)
	gui.LightInfluence = 0
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Adornee = part
	local discs = {}
	for i, k in ipairs({ 1, 0.8, 0.45 }) do -- (stacked soft glows: colour, colour, a paler core)
		local d = Instance.new("ImageLabel")
		d.AnchorPoint = Vector2.new(0.5, 0.5)
		d.Position = UDim2.fromScale(0.5, 0.5)
		d.Size = UDim2.fromScale(k * (if reduced then 1 else 0.6), k * (if reduced then 1 else 0.6))
		d.BackgroundTransparency = 1
		d.Image = GLOW
		d.ImageColor3 = if i == 3 then color:Lerp(Color3.new(1, 1, 1), 0.55) else color
		d.ImageTransparency = if i == 3 then 0.35 else 0.25
		d.ZIndex = i
		d.Parent = gui
		discs[i] = { d, k }
	end
	gui.Parent = part
	for _, pair in ipairs(discs) do
		local d, k = pair[1], pair[2]
		if not reduced then
			TweenService:Create(d, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(k, k) }):Play()
		end
		TweenService:Create(d, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.2), { ImageTransparency = 1 }):Play()
	end
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Shadows = color, 2, 9, false
	light.Parent = part
	TweenService:Create(light, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	Debris:AddItem(gui, 0.9)
	Debris:AddItem(light, 0.8)
end

local function torsoOf(character): BasePart?
	if not character then return nil end
	local t = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	return if t and t:IsA("BasePart") then t else nil
end

-- a NEW PR (MachineClient's record banner calls this in place of its old fixed gold burst)
function LiftMoment.PR(character, frac: number)
	local torso = torsoOf(character)
	if not torso or not gate("PR") then return end
	local band = LiftMoment.Band(frac)
	local color = colorOf(band)
	burst(torso, color, 10 + 4 * band, 9, 0.4)
	local root = character:FindFirstChild("HumanoidRootPart")
	if band >= 2 and root then dust(root, 6 + 2 * band) end
	if band >= 3 then halo(torso, color, 6 + band) end
	if band >= 4 then
		pcall(Audio.Play2D, "GoodLift", { volume = 0.4 })
		if not Loadline.Reduced() then
			task.delay(0.15, function() if torso.Parent then burst(torso, Loadline.Colors.Chalk, 10, 12, 0.3) end end)
		end
	end
end

-- the next weight unlocked on this machine (its TierUnlocked clank plays already): a smaller moment at the bar
function LiftMoment.TierUp(character, bar: BasePart?, frac: number)
	local at = bar or torsoOf(character)
	if not at or not gate("Tier") then return end
	local band = LiftMoment.Band(frac)
	local color = colorOf(band)
	burst(at, color, 6 + 3 * band, 7, 0.3)
	if band >= 3 then halo(at, color, 4 + band) end
end

-- a timed lockout (ActiveRep's GOOD / PERFECT, the server's grade): a small bright spark at the bar
function LiftMoment.Hit(bar: BasePart?, perfect: boolean)
	if not bar then return end
	burst(bar, if perfect then Loadline.Colors.Chalk else Loadline.Colors.Brass, if perfect then 10 else 6, if perfect then 8 else 6, 0.22)
end

return LiftMoment
