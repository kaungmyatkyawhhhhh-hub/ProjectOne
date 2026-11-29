-- DrinkFX (29 Nov, Christmas polish): the moment an item is used (BoostsClient "ItemUsed"). Toon layers rendered in
-- Blender (GYM ARC/Art/VFX/toon_flipbooks.py): a cel-shaded PUFF flipbook and a flat RING flipbook, plus sparkles and
-- rising motes, all tinted with the item's colour. Layer idea from the oddblockstudios firing VFX (puffs, rings,
-- sparkle, chips); no spiky star flash (owner rule). Ladder (owner: rarer = better looking):
--   tier 1 (everyday items)      : puff + ring
--   tier 2 (special)             : + sparkles + a second, wider ring
--   tier 3 (Titan / Monster / Beast): + bigger puffs + rising motes + a short light pulse
-- Local parts only (workspace.ClientVFX), cleaned up with Debris. Reduced motion: puff only, no light pulse.
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local PUFF = "rbxassetid://103857845686175" -- (review r2-r3: two hard bands, a 4 px ink outline, uneven lobes)
local RING = "rbxassetid://126172575414182" -- (review r2-r3: thinner, a 2 px ink outline)
local SPARKLE = "rbxassetid://122841645096125"
local GRID = Enum.ParticleFlipbookLayout.Grid4x4
local ONESHOT = Enum.ParticleFlipbookMode.OneShot

local DrinkFX = {}

local function folder()
	local f = Workspace:FindFirstChild("ClientVFX")
	if not f then
		f = Instance.new("Folder"); f.Name = "ClientVFX"; f.Parent = Workspace
	end
	return f
end

local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.LockedToPart = false
	for k, v in pairs(props) do e[k] = v end
	e.Parent = parent
	return e
end

function DrinkFX.Tier(item): number
	if type(item) ~= "table" then return 1 end
	if item.max or item.titan then return 3 end
	if item.special then return 2 end
	return 1
end

function DrinkFX.Play(character: Model, color: Color3, tier: number)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	tier = math.clamp(tier or 1, 1, 3)
	local reduced = GuiService.ReducedMotionEnabled
	local s = math.max(0.85, (hum.HipHeight + root.Size.Y / 2) / 3) -- bigger bodies get bigger puffs
	local light = color:Lerp(Color3.new(1, 1, 1), 0.2) -- (review r1) keep the item's hue; 0.45 read as plain white

	local anchor = Instance.new("Part")
	anchor.Name = "DrinkFX"; anchor.Anchored = true; anchor.CanCollide = false; anchor.CanQuery = false; anchor.CanTouch = false
	anchor.Transparency = 1; anchor.Size = Vector3.new(1, 1, 1)
	anchor.CFrame = CFrame.new(root.Position)
	anchor.Parent = folder()
	local feet = Instance.new("Attachment"); feet.Position = Vector3.new(0, -(hum.HipHeight + root.Size.Y / 2) + 0.15, 0); feet.Parent = anchor
	local chest = Instance.new("Attachment"); chest.Position = Vector3.new(0, 0.6 * s, 0); chest.Parent = anchor

	-- PUFF: cel-shaded cloud bursting out round the body
	local puff = emitter(chest, {
		Texture = PUFF, FlipbookLayout = GRID, FlipbookMode = ONESHOT,
		Color = ColorSequence.new(light, color), LightEmission = 0, LightInfluence = 0.35,
		Size = NumberSequence.new((tier == 3 and 4.4 or 3.4) * s), Lifetime = NumberRange.new(0.55, 0.7),
		Speed = NumberRange.new(4 * s, 7 * s), SpreadAngle = Vector2.new(180, 40), Drag = 6,
		Rotation = NumberRange.new(0, 360), Transparency = NumberSequence.new(0.38), -- (review r1/r4: the body stays visible through it)
		Shape = Enum.ParticleEmitterShape.Sphere, ZOffset = 0.5,
	})
	puff:Emit(({ 4, 6, 8 })[tier])

	if not reduced then
		-- RING: flat on the floor, widening
		local function ring(size, delay, tint)
			local r = emitter(feet, {
				Texture = RING, FlipbookLayout = GRID, FlipbookMode = ONESHOT,
				Color = ColorSequence.new(tint or color), LightEmission = 0.1, LightInfluence = 0.3,
				Size = NumberSequence.new(size * s), Lifetime = NumberRange.new(0.45),
				Speed = NumberRange.new(0.01), EmissionDirection = Enum.NormalId.Top,
				Orientation = Enum.ParticleOrientation.VelocityPerpendicular, Transparency = NumberSequence.new(0),
			})
			task.delay(delay, function() if r.Parent then r:Emit(1) end end)
		end
		ring(5, 0)
		if tier >= 2 then ring(7, 0.12) end
		if tier == 3 then ring(7, 0.26, Color3.new(1, 1, 1):Lerp(color, 0.6)) end -- (review r2/r4: a delayed blush ring, top tier only; near-white was the brightest thing on screen)

		-- SPARKLES (tier 2+): a few glints popping round the shoulders
		if tier >= 2 then
			-- (review r2: "only one sparkle visible") drawn in front of the puff, bigger, and slow enough to stay round the
			-- upper body (a shell round the chest instead of the centre)
			emitter(chest, {
				Texture = SPARKLE, Color = ColorSequence.new(Color3.new(1, 1, 1), light), LightEmission = 0.6, ZOffset = 2,
				Shape = Enum.ParticleEmitterShape.Sphere, ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.85 * s), NumberSequenceKeypoint.new(1, 0) }),
				Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(7 * s, 11 * s), Drag = 3, -- (r3-r4: slower/bigger ones bunched into a white patch on the chest)
				SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120),
			}):Emit(tier == 3 and 16 or 9)
		end

		-- MOTES + LIGHT (tier 3): rising specks in the item's colour and one short glow
		if tier == 3 then
			emitter(feet, {
				Texture = SPARKLE, Color = ColorSequence.new(color), LightEmission = 1,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5 * s), NumberSequenceKeypoint.new(1, 0) }),
				Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(5 * s, 9 * s), Acceleration = Vector3.new(0, 4, 0),
				SpreadAngle = Vector2.new(25, 25), Shape = Enum.ParticleEmitterShape.Cylinder, Drag = 1.5,
			}):Emit(16)
			-- a short FOV kick on the drinker's own screen (review r1, Gemini: +4-6 deg for 0.08 s)
			local cam = Workspace.CurrentCamera
			if cam and game:GetService("Players").LocalPlayer.Character == character then
				local fov = cam.FieldOfView
				local kick = game:GetService("TweenService"):Create(cam, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = fov + 5 })
				kick:Play()
				kick.Completed:Once(function()
					game:GetService("TweenService"):Create(cam, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { FieldOfView = fov }):Play()
				end)
			end
			local pl = Instance.new("PointLight"); pl.Color = color; pl.Range = 12 * s; pl.Brightness = 0; pl.Parent = chest
			game:GetService("TweenService"):Create(pl, TweenInfo.new(0.12), { Brightness = 3 }):Play()
			task.delay(0.15, function()
				game:GetService("TweenService"):Create(pl, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Brightness = 0 }):Play()
			end)
		end
	end
	Debris:AddItem(anchor, 2)
end

return DrinkFX
