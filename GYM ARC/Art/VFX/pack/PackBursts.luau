-- PackBursts (ReplicatedStorage.Shared.VFX.PackBursts), 25 Dec 2026. Client only. Short bursts round a lifter's body, made
-- from layers of the bought VFX pack (vault: Art/Bought packs/VFX Pack TU; owner: "just do before christmas publish").
--   PackBursts.Play(name, character, { others = true? })   Upgrade | Collect | MoneyCollect | Rebirth | ElectricShock
-- WHEN each one plays: StarterPlayerScripts.PackBurstClient (Rebirth: GrowthFX, on top of its own burst).
-- Rules: every layer is drawn BEHIND the body (ZOffset), so the face and the bar stay clear; Emit only, no Rate; half the
-- pieces on phones, low graphics and other players; Reduced Motion: the `calm` layers only; the holder destroys itself.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local PackBursts = {}
PackBursts.Count = {} -- [name] = times played (the checks read it)

local C = Color3.fromRGB
local GOLD, PALE = C(255, 200, 70), C(255, 244, 205)

-- one line per layer: tex, n = pieces, grid = flipbook, life, speed (a body 5 studs tall), size = { {time, studs} },
-- fade = { {time, transparency} }, colors, le = LightEmission, br = Brightness, from = "body" (feet to shoulders) or "chest"
PackBursts.Layers = {
	Upgrade = {
		{ tex = 14164156363, n = 6, grid = 4, life = { 0.7, 1.2 }, speed = { 20, 32 }, drag = 10, up = 13.7, spread = 8, from = "body", calm = true,
			size = { { 0, 0 }, { 0.5, 0.77 }, { 1, 0.94 } }, fade = { { 0, 1 }, { 0.2, 0.3 }, { 0.75, 0 }, { 1, 1 } }, colors = { C(165, 255, 47), C(60, 255, 60), GOLD }, le = 0.2, br = 2.5 },
		{ tex = 15268170416, n = 4, grid = 4, life = { 0.8, 1.4 }, speed = { 20, 34 }, drag = 10, up = 13.7, spread = 14, from = "body",
			size = { { 0, 0 }, { 0.5, 0.6 }, { 1, 0.8 } }, fade = { { 0, 1 }, { 0.2, 0.4 }, { 0.75, 0 }, { 1, 1 } }, colors = { GOLD, C(120, 255, 110) }, le = 0.4, br = 3 },
	},
	Collect = {
		{ tex = 120290933969332, n = 7, life = { 1.1, 1.8 }, speed = { 14, 30 }, drag = 1.5, up = -42, spread = 60, spin = 250, from = "chest", calm = true,
			size = { { 0, 0 }, { 0.12, 0.5 }, { 0.7, 0.7 }, { 1, 0 } }, colors = { C(255, 40, 48) }, br = 1.6 },
		{ tex = 120290933969332, n = 7, life = { 1.1, 1.8 }, speed = { 14, 30 }, drag = 1.5, up = -42, spread = 60, spin = 250, from = "chest",
			size = { { 0, 0 }, { 0.12, 0.5 }, { 0.7, 0.7 }, { 1, 0 } }, colors = { GOLD }, br = 1.6 },
		{ tex = 16879822194, n = 6, life = { 1.1, 1.8 }, speed = { 16, 32 }, drag = 1.5, up = -42, spread = 60, spin = 250, from = "chest",
			size = { { 0, 0 }, { 0.12, 0.4 }, { 0.6, 0.55 }, { 1, 0 } }, colors = { C(40, 220, 80) }, br = 1.6 },
		{ tex = 15580440964, n = 5, life = { 0.5, 0.9 }, speed = { 10, 24 }, drag = 1.5, up = -10, spread = 80, from = "chest", calm = true,
			size = { { 0, 0 }, { 0.2, 1.5 }, { 0.5, 0.8 }, { 1, 0 } }, colors = { PALE, GOLD }, le = 0.6, br = 2 },
	},
	MoneyCollect = {
		{ tex = 14221318481, n = 12, grid = 4, life = { 0.7, 1.3 }, speed = { 28, 80 }, drag = 13, up = -29, spread = 80, spin = 55, from = "body", calm = true,
			size = { { 0, 0 }, { 0.15, 0.85 }, { 0.7, 0.75 }, { 1, 0 } }, colors = { C(255, 214, 70) }, br = 1.8 },
		{ tex = 17451596749, n = 6, grid = 4, life = { 0.7, 1.2 }, speed = { 28, 80 }, drag = 13, up = -20, spread = 80, spin = 55, from = "body",
			size = { { 0, 0 }, { 0.15, 0.7 }, { 0.7, 0.6 }, { 1, 0 } }, colors = { C(97, 200, 50) }, le = 0.3, br = 1.8 },
		{ tex = 14006783533, n = 4, life = { 0.5, 0.8 }, speed = { 15, 55 }, drag = 7.5, up = 2.6, spread = 90, from = "body",
			size = { { 0, 0 }, { 0.17, 1.8 }, { 0.5, 0.2 }, { 0.73, 1.6 }, { 1, 0 } }, colors = { PALE }, le = 0.8, br = 2 },
	},
	-- (the Growth Spurt has its own rings, light and sparks: only three layers, gold where the pack is purple)
	Rebirth = {
		{ tex = 76655342066208, n = 2, grid = 4, life = { 0.45, 0.55 }, speed = { 0, 0 }, spinAt = 180, from = "chest", lock = true,
			size = { { 0, 3.4 }, { 1, 7 } }, fade = { { 0, 0.6 }, { 0.4, 0 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 3 },
		{ tex = 83841937662573, n = 12, grid = 4, life = { 0.6, 1.2 }, speed = { 8, 23 }, drag = 2, up = -7.7, spread = 90, spinAt = 45, from = "body", calm = true,
			size = { { 0, 1 }, { 1, 0.9 } }, fade = { { 0, 0.6 }, { 0.3, 0 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 0.8, br = 2.5 },
		{ tex = 11200374925, n = 14, life = { 0.35, 0.8 }, speed = { 14, 31 }, drag = 2, up = -7.7, spread = 180, along = true, from = "chest",
			size = { { 0, 1.7 }, { 1, 0.05 } }, fade = { { 0, 0.6 }, { 0.3, 0 }, { 1, 1 } }, colors = { PALE, GOLD }, le = 1, br = 3 },
	},
	ElectricShock = {
		{ tex = 14582813693, n = 3, waves = 3, every = 0.13, grid = 4, life = { 0.3, 0.45 }, speed = { 0, 0 }, spinAt = 360, from = "body", lock = true,
			size = { { 0, 2.9 }, { 1, 2.1 } }, fade = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } }, colors = { C(255, 216, 76) }, le = 0.5, br = 4 },
	},
}

local function keys(list, scale: number)
	local k = {}
	for _, p in ipairs(list) do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2] * scale)) end
	return NumberSequence.new(k)
end
local function colours(list)
	if #list == 1 then return ColorSequence.new(list[1]) end
	local k = {}
	for i, c in ipairs(list) do table.insert(k, ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)) end
	return ColorSequence.new(k)
end
local OPEN = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } }

local function low(): boolean
	local ok, LowEnd = pcall(require, Shared.LowEnd)
	if ok and LowEnd.IsLowEnd() then return true end
	local okQ, q = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
	return okQ and q > 0 and q <= 3
end

function PackBursts.Images(): { string }
	local seen, list = {}, {}
	for _, layers in pairs(PackBursts.Layers) do
		for _, L in ipairs(layers) do
			if not seen[L.tex] then
				seen[L.tex] = true
				table.insert(list, "rbxassetid://" .. string.format("%d", L.tex))
			end
		end
	end
	return list
end

function PackBursts.Play(name: string, character: Model?, opts: { others: boolean? }?): boolean
	local layers = PackBursts.Layers[name]
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not layers or not root or not root:IsA("BasePart") then return false end
	local others = opts ~= nil and opts.others == true
	local camera = workspace.CurrentCamera
	if others and camera and (camera.CFrame.Position - root.Position).Magnitude > 60 then return false end
	local okT, Theme = pcall(require, Shared.UI.Theme)
	local calm = okT and Theme.ReducedMotion and Theme.ReducedMotion() or false
	local share = (if low() then 0.5 else 1) * (if others then 0.5 else 1)

	-- the body only: feet to shoulders. (A pet, wings or a name tag must not stretch it: the root and the height decide)
	local hum = character:FindFirstChildOfClass("Humanoid")
	local tall = math.clamp((if hum then hum.HipHeight else 2) + root.Size.Y * 1.5 + 0.6, 3.5, 9)
	local s = tall / 5
	local feet = -((if hum then hum.HipHeight else 2) + root.Size.Y / 2)
	local holder = Instance.new("Part")
	holder.Name = "PackBurst"
	holder.Transparency = 1
	holder.CanCollide, holder.CanQuery, holder.CanTouch, holder.CastShadow, holder.Massless = false, false, false, false, true
	holder.Size = Vector3.new(math.max(root.Size.X * 1.9, 2.6 * s), tall * 0.7, math.max(root.Size.Z * 1.2, 1.4 * s))
	holder.CFrame = root.CFrame * CFrame.new(0, feet + tall * 0.38, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = root, holder
	weld.Parent = holder
	local chest = Instance.new("Attachment")
	chest.Position = Vector3.new(0, tall * 0.22, 0)
	chest.Parent = holder
	holder.Parent = workspace

	local behind = -(math.max(root.Size.Z, 1.4 * s) + 1)
	local longest = 0
	for _, L in ipairs(layers) do
		if calm and not L.calm then continue end
		local e = Instance.new("ParticleEmitter")
		e.Enabled, e.Rate = false, 0
		e.Texture = "rbxassetid://" .. string.format("%d", L.tex)
		e.LightInfluence, e.LightEmission, e.Brightness = 0, L.le or 0, L.br or 1
		e.Color = colours(L.colors)
		e.Size = keys(L.size, s)
		e.Transparency = keys(L.fade or OPEN, 1)
		e.Lifetime = NumberRange.new(L.life[1], L.life[2])
		e.Speed = NumberRange.new(L.speed[1] * s, L.speed[2] * s)
		e.Drag = L.drag or 0
		e.Acceleration = Vector3.new(0, (L.up or 0) * s, 0)
		e.SpreadAngle = Vector2.new(L.spread or 0, L.spread or 0)
		e.EmissionDirection = Enum.NormalId.Top
		e.LockedToPart = L.lock == true
		if L.spinAt then e.Rotation = NumberRange.new(-L.spinAt, L.spinAt)
		elseif L.spin then e.Rotation = NumberRange.new(-180, 180) end
		if L.along then
			e.Orientation = Enum.ParticleOrientation.VelocityParallel
			e.Rotation = NumberRange.new(90)
		end
		if L.spin then e.RotSpeed = NumberRange.new(-L.spin, L.spin) end
		if L.grid == 4 then
			e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		end
		e.ZOffset = behind
		if L.from == "chest" then
			e.Parent = chest
		else
			e.Shape, e.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
			e.Parent = holder
		end
		local n = math.max(1, math.floor(L.n * share + 0.5))
		local waves = L.waves or 1
		e:Emit(n)
		for w = 2, waves do
			task.delay((w - 1) * L.every, function() if e.Parent then e:Emit(n) end end)
		end
		longest = math.max(longest, L.life[2] + (waves - 1) * (L.every or 0))
	end
	PackBursts.Count[name] = (PackBursts.Count[name] or 0) + 1
	task.delay(longest + 0.2, function() holder:Destroy() end)
	return true
end

return PackBursts
