-- LiftIron (ReplicatedStorage.Shared.VFX.LiftIron), 22 Dec 2026, worker lifting: the free CRITICAL and the NEW PR come from the
-- loaded iron itself, not from a glow around the lifter (the gold body shell and speed lines are gone).
--   Heat(model, character)          the CRITICAL's push: the rim of the biggest plate on each side heats to ember
--   Slam(model, character, mine)    the CRITICAL's lockout: rims flash hot and cool, the loaded ends whip, sparks off both ends
--   Record(model, character, band)  a NEW PR: a bigger whip, rims in the weight's own plate colour, chalk off the bar; the
--                                   two heaviest bands also get the three white GOOD LIFT lamps
--   Flex(model, side)               the whip as a turn of one loaded end at its collar (MachineClient's placeBar uses it)
-- Client only, one shared updater, everything cleans itself up. Reduce Motion: no whip, no sparks, rims only fade.
-- Studio test hook: workspace attribute TestFXSlow (e.g. 25) plays every effect here that many times slower.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Loadline = require(Shared.UI.Loadline)

local LiftIron = {}

local EMBER = Color3.fromRGB(255, 92, 22)
local HOT = Color3.fromRGB(255, 246, 236) -- (255,226,178 Neon read as lime yellow in Play)
local LAMP = Color3.fromRGB(255, 252, 244)
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local GLOW = "rbxassetid://108461610476976" -- (the aura's soft round glow)
local WHIP_HZ, WHIP_FADE, WHIP_TIME = 5.5, 5.5, 0.7

local function slow(): number
	local k = RunService:IsStudio() and workspace:GetAttribute("TestFXSlow")
	return if type(k) == "number" and k > 0 then k else 1
end
local function clock(): number return os.clock() / slow() end

local folder: Folder? = nil
local function getFolder(): Folder
	if folder and folder.Parent then return folder end
	local f = Instance.new("Folder")
	f.Name = "LiftIron"
	f.Parent = workspace
	folder = f
	return f
end

-- the part the load rides on and its loaded ends: { ref, hinge = the collar's distance, [1] / [-1] = { x, radius, width } }
local LOADS = { "Bar", "Sled", "Carriage" }
local function loadOf(model)
	local plates = model and model:FindFirstChild("Plates")
	local ref = nil
	for _, name in ipairs(LOADS) do ref = ref or (model and model:FindFirstChild(name)) end
	if not (plates and ref and ref:IsA("BasePart")) or model:GetAttribute("Stack") then return nil end
	local out = { ref = ref, hinge = math.huge }
	for _, part in ipairs(plates:GetDescendants()) do
		if part:IsA("BasePart") then
			local at = ref.CFrame:PointToObjectSpace(part.Position)
			local side = if at.X >= 0 then 1 else -1
			local size = ref.CFrame:VectorToObjectSpace(part.CFrame:VectorToWorldSpace(part.Size))
			local radius = math.max(math.abs(size.Y), math.abs(size.Z)) / 2
			-- (a little inside the collar; > 0.8: a helper part at the bar's middle made the whole bar hinge at its centre)
			if math.abs(at.X) > 0.8 then out.hinge = math.min(out.hinge, math.abs(at.X) * 0.85) end
			local best = out[side]
			if part.Transparency < 0.95 and (not best or radius > best.radius + 0.01) then
				out[side] = { x = at.X, radius = radius, width = math.clamp(math.abs(size.X), 0.08, 0.4) }
			end
		end
	end
	return if out[1] and out[-1] then out else nil
end

local whips = {} -- [model] = { t0, amp }
function LiftIron.Flex(model, side: number): CFrame?
	local w = whips[model]
	if not w then return nil end
	local t = clock() - w.t0
	if t >= WHIP_TIME then whips[model] = nil return nil end
	local angle = math.rad(w.amp) * math.exp(-WHIP_FADE * t) * math.sin(2 * math.pi * WHIP_HZ * t)
	local arm = CFrame.new(side * w.hinge, 0, 0)
	return arm * CFrame.Angles(0, 0, side * angle) * arm:Inverse()
end
function LiftIron.Flexing(model): boolean return whips[model] ~= nil end

local active = {}
local conn: RBXScriptConnection? = nil
local function step()
	local now = clock()
	for i = #active, 1, -1 do
		local e = active[i]
		if not e.part.Parent or e.update(now - e.t0) == false then
			e.part:Destroy()
			table.remove(active, i)
		end
	end
	if #active == 0 and conn then conn:Disconnect() conn = nil end
end
local function run(part: Instance, update)
	local e = { part = part, t0 = clock(), update = update }
	table.insert(active, e)
	if not conn then conn = RunService.RenderStepped:Connect(step) end
	return e
end

local function endCFrame(model, load, side: number): CFrame
	local flex = LiftIron.Flex(model, side)
	return load.ref.CFrame * (flex or CFrame.identity) * CFrame.new(load[side].x, 0, 0)
end

-- one glowing rim on each loaded end: a thin Neon disc a little wider than the plate, so only its edge shows. One pair per
-- machine: the lockout takes over the pair the push lit
local rims = setmetatable({}, { __mode = "k" })
local function rim(model, load, look) -- look(t) -> colour, alpha (0..1), or nil when over
	local old = rims[model]
	if old then for _, e in ipairs(old) do e.part:Destroy() end end
	local pair = {}
	for _, side in ipairs({ 1, -1 }) do
		local tip = load[side]
		local part = Instance.new("Part")
		part.Name = "HotRim"
		part.Shape = Enum.PartType.Cylinder
		part.Material = Enum.Material.Neon
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Size = Vector3.new(tip.width * 0.35, (tip.radius + 0.05) * 2, (tip.radius + 0.05) * 2)
		part.Transparency = 1
		part.Parent = getFolder()
		table.insert(pair, run(part, function(t)
			if not load.ref.Parent then return false end
			local color, alpha = look(t)
			if not color then return false end
			part.CFrame = endCFrame(model, load, side)
			part.Color, part.Transparency = color, 1 - alpha
			return true
		end))
	end
	rims[model] = pair
end

local function emitter(at: Instance, texture: string, count: number, props)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate = texture, 0
	for k, v in pairs(props) do (e :: any)[k] = v end
	e.TimeScale = 1 / slow()
	e.Parent = at
	e:Emit(count)
end
local function point(position: Vector3, life: number): Attachment
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = position
	Debris:AddItem(a, life * slow())
	return a
end
local function seq(a: number, b: number) return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b) }) end

local function sparks(model, load, color: Color3, count: number)
	for _, side in ipairs({ 1, -1 }) do
		local cf = endCFrame(model, load, side)
		local a = point((cf * CFrame.new(0, load[side].radius * 0.95, 0)).Position, 0.8) -- (off the top of the plate: from its outer face the plates hid them)
		a.WorldCFrame = CFrame.lookAt(a.WorldPosition, a.WorldPosition + cf.RightVector * side * 0.6 + Vector3.new(0, 1, 0))
		emitter(a, SPARK, count, { Color = ColorSequence.new(color:Lerp(HOT, 0.45), color), Size = seq(0.32, 0.06), Transparency = seq(0, 0.6),
			Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(9, 20), SpreadAngle = Vector2.new(65, 65),
			EmissionDirection = Enum.NormalId.Front, Acceleration = Vector3.new(0, -38, 0), Drag = 1.5, LightEmission = 0.9,
			Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = seq(1.6, 1.6) })
	end
end

local function chalk(load, count: number) -- off the bar where the hands are, falling
	for _, x in ipairs({ 1.1, -1.1 }) do
		local a = point((load.ref.CFrame * CFrame.new(x, 0, 0)).Position, 1.4)
		emitter(a, SMOKE, count, { Color = ColorSequence.new(Loadline.Colors.Chalk), Size = seq(0.35, 1.3), Transparency = seq(0.45, 1),
			Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(1.5, 3.5), SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, -5, 0), Drag = 3, LightInfluence = 0.5 })
	end
end

function LiftIron.Heat(model, _character): boolean
	local load = loadOf(model)
	if not load then return false end
	rim(model, load, function(t)
		if t > 1.6 then return nil end -- (a rep that never locked out)
		return EMBER, math.min(t / 0.3, 1) * 0.75 * math.clamp((1.6 - t) / 0.5, 0, 1)
	end)
	return true
end

function LiftIron.Slam(model, _character, mine: boolean?): boolean
	-- (Studio test hook: workspace attribute TestIronRecord = 1..4 plays that band's record on a CRITICAL's lockout)
	local test = RunService:IsStudio() and workspace:GetAttribute("TestIronRecord")
	if type(test) == "number" then return LiftIron.Record(model, _character, test) end
	local load = loadOf(model)
	if not load then return false end
	local calm = Loadline.Reduced()
	if not calm then whips[model] = { t0 = clock(), amp = 9, hinge = load.hinge } end
	rim(model, load, function(t)
		if t > 0.55 then return nil end
		return (if calm then EMBER else HOT:Lerp(EMBER, math.clamp(t / 0.14, 0, 1))), (1 - math.clamp((t - 0.12) / 0.43, 0, 1)) ^ 1.3
	end)
	if mine and not calm then sparks(model, load, EMBER, 12) end
	return true
end

-- the judges' three white lights, one after another along the record banner's bottom edge. On the banner, not in the world:
-- only the lifter sees a record, and the banner reaches down to the head on a phone, so world lamps hid behind it
local function lamps(banner: GuiObject)
	for i = -1, 1 do
		local glow, disc = Instance.new("ImageLabel"), Instance.new("Frame")
		glow.Name = "JudgeLamp"
		glow.AnchorPoint, glow.Position, glow.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, i * 34, 1, 0), UDim2.fromOffset(46, 46)
		glow.BackgroundTransparency, glow.Image, glow.ImageColor3, glow.ImageTransparency, glow.ZIndex = 1, GLOW, LAMP, 1, banner.ZIndex + 2
		disc.AnchorPoint, disc.Position, disc.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(18, 18)
		disc.BackgroundColor3, disc.BorderSizePixel, disc.BackgroundTransparency, disc.ZIndex = LAMP, 0, 1, banner.ZIndex + 3
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = disc
		disc.Parent, glow.Parent = glow, banner
		run(glow, function(t)
			t -= 0.25 + (i + 1) * 0.16
			if t > 1.9 then return false end
			local alpha = math.clamp(t / 0.06, 0, 1) * math.clamp((1.9 - t) / 0.3, 0, 1)
			disc.BackgroundTransparency, glow.ImageTransparency = 1 - alpha, 1 - alpha * 0.7
			return true
		end)
	end
end

-- (MachineClient, when the record banner shows; it may come later than the plates)
function LiftIron.Lamps(model, band: number, banner: GuiObject)
	if band >= 3 and loadOf(model) then lamps(banner) end
end

function LiftIron.Record(model, _character, band: number): boolean
	local load = loadOf(model)
	if not load then return false end
	local calm = Loadline.Reduced()
	local color = Loadline.PlateColor(band + 1) -- (green, yellow, blue, red: the weight's own plate colour)
	if not calm then
		whips[model] = { t0 = clock(), amp = 9 + band, hinge = load.hinge }
		sparks(model, load, color, 6 + 2 * band)
	end
	chalk(load, 3 + band)
	rim(model, load, function(t)
		if t > 1.1 then return nil end
		return (if calm then color else LAMP:Lerp(color, math.clamp(t / 0.16, 0, 1))), 1 - math.clamp((t - 0.55) / 0.55, 0, 1)
	end)
	return true
end

return LiftIron
