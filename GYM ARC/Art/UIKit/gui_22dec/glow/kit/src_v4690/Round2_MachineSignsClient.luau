local function run()
-- MachineSignsClient: the sign over the machine you stand next to, its prompt and floor outline (client only; owner's
-- brief 8 Oct night, replaces the flat card and Roblox's wide "Use" panel).
--  * A floating glass diamond: a square slab turned 45 degrees, dark tinted glass with a thin glowing white (Neon) border,
--    bobbing gently and turning smoothly toward the camera on both axes (a 3D object, not a flat label). Inside (a
--    SurfaceGui on an upright square face that turns with the glass, clipped to a safe square inside the border, the
--    text shrinking to fit): our own body icon (BodyFigure) in white with the main muscle in red, the
--    main muscle's name in bold white and its share in red ("53%"). Main muscle only.
--  * Above it the machine name (big bold white, dark stroke). Below it the prompt: a small square dark-glass key ("E",
--    the gamepad button, or a tap button on touch screens) and "Occupy" under it (machines are free,
--    owner 14 Oct: never a price). The machines' ProximityPrompts use the Custom style (MachineService), so this is their UI.
--  * A glowing white rectangle on the floor around the machine's footprint (thin Neon strips), brighter while you stand
--    inside it.
--  * Only the nearest machine within SIGN.Near studs shows all this; from there to BANG.Far studs, machines you never
--    did a rep on, or that have a heavier weight ready you never lifted (prompt 20), show the bouncing yellow "!" + "NEW"
--    (the save's `machinesUsed` / `machines`); nothing beyond. While you're on a
--    machine the diamond, prompt and outline are hidden. Hidden too while the camera is within SIGN.CameraMin studs.
--  * Cheap: one set of sign parts moved to the nearest machine; one invisible anchor part per machine for its "!".
--  * Arm wrestling tables (tag "ArmWrestleTable") are not lifting machines (owner, 14 Oct): no diamond, only a small
--    simple label (the name in gold on a dark pill, final kit) and the OCCUPY prompt. Sitting at one hides it.
--  * Every sign here: AlwaysOnTop off, MaxDistance 40, sized in studs; the diamond only within SIGN.Near (15) studs.
--  * (owner, 15 Oct) The floor outline's height is worked out ONCE per machine when its anchor is built: a ray straight
--    down that ignores every character (players, NPCs, trainers), the machine and the signs, and only hits collidable
--    floor; the strips are anchored there and never follow the occupant or the moving bar. The diamond keeps a fixed
--    height over the machine and drops lower when anything above (a ceiling lamp, a duct) would cut it.
--  * Someone on the machine (a player: the model's UserId attribute; an NPC: its "Occupant" value): the prompt shows
--    "OCCUPIED" in red with a dimmed key and does nothing.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Machines = require(Config.Machines)
local Muscles = require(Config.Muscles)
local ClientData = require(Shared.ClientData)
local UIBus = require(Shared.UI.UIBus)
local Theme = require(Shared.UI.Theme)
local Icons = require(Shared.UI.Icons)
local BodyFigure = require(Shared.UI.BodyFigure)
local UIConfig = require(Config.UI)
-- (10 Dec, NEEDED MUSCLE) a machine that trains a group the NEXT card needs: the double outline in warm gold, "+25% NEEDED"
local NeededMuscles = require(Shared.NeededMuscles)
local NEED_GOLD = Color3.fromRGB(255, 205, 95)
local setNeedTint -- (defined next to fill)

local player = Players.LocalPlayer
local New = Theme.New

local SIGN = {
	Near = 15,            -- studs from your character: the nearest machine this close shows its sign
	MaxDistance = 40,     -- studs: the sign's billboards never draw beyond this
	CameraMin = 4,        -- studs: the diamond hides when the camera is closer than this
	Side = 2.6,           -- studs: the diamond's square side (its diagonal is ~3.7)
	Safe = 1.68,          -- studs: the content's square in the middle (an upright square fits up to 0.707 x Side)
	Lift = 1.9,           -- studs from the machine's top to the diamond's centre
	Glass = Color3.fromRGB(22, 22, 25), GlassTransparency = 0.3,
	Edge = Color3.fromRGB(255, 255, 255), EdgeWidth = 0.07,
	Bob = 0.12, BobSpeed = 1.7, TurnRate = 5, -- studs, radians/s of the bob, how fast it turns toward the camera
	Red = Color3.fromRGB(255, 70, 70),
	Floor = 0.05,         -- studs: the floor outline's height above the floor
	ClearAbove = 0.25,    -- studs kept between the diamond's top corner and anything above it
	MinLift = 0.9,        -- studs: the lowest the diamond's centre may sit over the machine's top
	FloorPad = 0.5,       -- studs around the machine's footprint
	-- (10 Dec, owner: "double white outline, the inner outline must be less transparent and the outer outline must be more
	-- transparent. and they have to glow too") both markers: an inner line, an outer line a little outside it, a soft glow
	InnerT = 0.15, OuterT = 0.6,          -- the lines' transparency at full strength
	OuterGap = 0.16, OuterWidth = 0.045,  -- diamond: studs from the inner line to the outer one, its width
	GlowPad = 0.5,                        -- diamond: studs the soft glow reaches past the inner line
	FloorOuterGap = 0.24, FloorOuterWidth = 0.06, FloorGlowWidth = 0.8, -- floor: same, the glow band's width
}
-- (owner, 14 Oct: the floating "!" markers only show when you're close: Far 25 studs)
local BANG = { Far = 25, Color = Color3.fromRGB(255, 214, 64), Bounce = 0.25, Speed = 4, Height = 1.1, MinPx = 22, MaxPx = 62, TagPx = 50 }
local FADE = 0.2

local folder = Instance.new("Folder")
folder.Name = "MachineSigns"
folder.Parent = Workspace
local playerGui = player:WaitForChild("PlayerGui")

local anchors = {} -- [model] = { part, machine, bang, bangLabel, newTag, newLabel, bangAlpha, phase }
local pivots = {}
local localUsed = {} -- machine ids you did a rep on this session (the data catches up)

-- the arm wrestling tables' "machine" for the sign (not a real machine: no MachineId, no "!" / NEW)
local ARM_TABLE = { id = "ArmWrestle", name = "Arm Wrestling", armWrestle = true, action = "WRESTLE", muscles = {} } -- (5 Dec founder shift 5: it said TRAIN)
-- (prompt 16) a dumbbell spot: the same simple label ("DUMBBELLS"), TRAIN, no "!" / NEW (the spot changes exercise)
local DUMBBELL_SPOT = { id = "Dumbbells", name = "Dumbbells", armWrestle = true, action = "TRAIN", muscles = {} }
local SIGNED_TAGS = { "Machine", "ArmWrestleTable" }
-- (owner, 27 Oct: optimization) the machine lists are kept and only rebuilt when a machine / table is added or removed
-- (they were fetched from CollectionService every frame)
local machineList, signedList, listsDirty = {}, {}, true
for _, tag in ipairs({ "Machine", "ArmWrestleTable" }) do
	CollectionService:GetInstanceAddedSignal(tag):Connect(function() listsDirty = true end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function() listsDirty = true end)
end
local function refreshLists()
	if not listsDirty then return end
	listsDirty = false
	machineList = CollectionService:GetTagged("Machine")
	signedList = table.clone(machineList)
	for _, model in ipairs(CollectionService:GetTagged("ArmWrestleTable")) do table.insert(signedList, model) end
end
local function signedModels()
	refreshLists()
	return signedList
end

local function mainMuscle(machine)
	local entry = machine.muscles[1]
	return entry and Muscles.ById[entry.id]
end
local function lockText(machine, model): string?
	local need = Machines.GymOpenAt(machine, model)
	if Machines.GymLevel(ClientData.Get()) < need then return "Growth Spurt " .. need end
	return nil
end
local function isNew(machineId: string): boolean
	if localUsed[machineId] then return false end
	local data = ClientData.Get()
	if data.machinesUsed and data.machinesUsed[machineId] then return false end
	if data.machines and data.machines[machineId] then return false end -- (used before the tag existed)
	return true
end
-- (prompt 20, 21 Oct) a heavier weight is ready on a machine you used, but you haven't lifted it yet: the same "!" + "NEW"
local function hasNewWeight(machineId: string): boolean
	local data = ClientData.Get()
	local machine = Machines.ById[machineId]
	local progress = data.machines and data.machines[machineId]
	if not machine or not progress or machine.trains == "Stamina" or not data.muscles then return false end
	local level = data.muscles[machine.muscles[1].id].level
	return Machines.UsableTier(machine, progress, level, require(game:GetService("ReplicatedStorage").Shared.Config.PlateTiers).Access(data)) > math.max(progress.selected or 1, progress.best or 1)
end

------------------------------------------------------------------------
-- The sign's 3D parts (one set, moved to the nearest machine)
------------------------------------------------------------------------
local function signPart(name, size, color, material, transparency)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	part.Transparency = transparency
	part.Reflectance = 0
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Parent = folder
	return part
end
-- (matte, owner 9 Oct: the Glass material mirrored the room on the sign; the tint and see-through stay)
local glass = signPart("SignGlass", Vector3.new(SIGN.Side, SIGN.Side, 0.1), SIGN.Glass, Enum.Material.SmoothPlastic, 1)
local edges = {}
for i = 1, 4 do
	-- edges 1 / 2 are the top and bottom of the square, 3 / 4 its sides (in the square's own frame)
	local horizontal = i <= 2
	-- (10 Dec) the side edges stop at the top / bottom ones (they overlapped in the same plane at the corners: flicker)
	edges[i] = signPart("SignEdge", if horizontal then Vector3.new(SIGN.Side + SIGN.EdgeWidth, SIGN.EdgeWidth, 0.12) else Vector3.new(SIGN.EdgeWidth, SIGN.Side - SIGN.EdgeWidth, 0.12),
		SIGN.Edge, Enum.Material.Neon, 1)
end
-- (10 Dec, owner) the outer line: a thinner, more see-through square SIGN.OuterGap outside the inner one
local outerEdges = {}
local OUTER_SIDE = SIGN.Side + SIGN.OuterGap * 2
for i = 1, 4 do
	local horizontal = i <= 2
	outerEdges[i] = signPart("SignEdgeOuter", if horizontal then Vector3.new(OUTER_SIDE + SIGN.OuterWidth, SIGN.OuterWidth, 0.1) else Vector3.new(SIGN.OuterWidth, OUTER_SIDE - SIGN.OuterWidth, 0.1),
		SIGN.Edge, Enum.Material.Neon, 1)
end
-- the soft white glow: the kit's ReadyGlow (a blurred rounded square, 9-slice) on a plate just behind the glass
local glowPlate = signPart("SignGlow", Vector3.new(SIGN.Side + SIGN.GlowPad * 2, SIGN.Side + SIGN.GlowPad * 2, 0.02), SIGN.Edge, Enum.Material.SmoothPlastic, 1)
local glowGui = New("SurfaceGui", { Name = "MachineSignGlow", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	PixelsPerStud = 100, LightInfluence = 0, Brightness = 1.6, Enabled = false, Parent = glowPlate })
local glowImage = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = UIConfig.ReadyGlow, ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(110, 110, 146, 146), SliceScale = SIGN.GlowPad * 100 / 84, ImageColor3 = SIGN.Edge, ImageTransparency = 1, Parent = glowGui })
-- the name and the prompt (BillboardGuis) hang on an unrotated anchor at the diamond's centre
local signAnchor = signPart("SignAnchor", Vector3.new(0.1, 0.1, 0.1), SIGN.Edge, Enum.Material.SmoothPlastic, 1)
-- the content's face: an upright invisible square just in front of the glass, turned with it (one 3D object), so the
-- icon and the text can never reach the border at any camera angle
local signFace = signPart("SignFace", Vector3.new(SIGN.Safe, SIGN.Safe, 0.02), SIGN.Glass, Enum.Material.SmoothPlastic, 1)
local glow = Instance.new("PointLight")
glow.Color, glow.Range, glow.Brightness, glow.Shadows = SIGN.Edge, 6, 0, false
glow.Parent = glass
local floorStrips = {}
for i = 1, 4 do floorStrips[i] = signPart("SignFloor", Vector3.new(1, SIGN.Floor, 0.08), SIGN.Edge, Enum.Material.Neon, 1) end
-- (10 Dec, owner) the floor's outer line and a soft glow band between the two lines (a white strip fading out to both
-- sides, on a plate just above the floor and below the lines: nothing coplanar)
local floorOuter, floorGlow = {}, {}
for i = 1, 4 do
	floorOuter[i] = signPart("SignFloorOuter", Vector3.new(1, SIGN.Floor, SIGN.FloorOuterWidth), SIGN.Edge, Enum.Material.Neon, 1)
	local plate = signPart("SignFloorGlow", Vector3.new(1, 0.02, SIGN.FloorGlowWidth), SIGN.Edge, Enum.Material.SmoothPlastic, 1)
	local gui = New("SurfaceGui", { Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40,
		LightInfluence = 0, Brightness = 1.6, Enabled = false, Parent = plate })
	local band = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = SIGN.Edge, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gui }, {
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }),
	})
	floorGlow[i] = { plate = plate, gui = gui, band = band }
end

------------------------------------------------------------------------
-- The sign's screen parts: name above, content inside, prompt below (BillboardGuis sized in studs)
------------------------------------------------------------------------
local function stroked(label, thickness)
	New("UIStroke", { Color = Color3.fromHex("#080C14"), Transparency = 0.1, Thickness = math.max(thickness or 2, 2.4), LineJoinMode = Enum.LineJoinMode.Round, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label })
	return label
end
local function scaledText(props, minSize, maxSize)
	props.BackgroundTransparency = 1
	props.TextScaled = true -- (world-space UI sized in studs; the minimum keeps it >= 14 px)
	local label = New("TextLabel", props, { New("UITextSizeConstraint", { MinTextSize = minSize, MaxTextSize = maxSize }) })
	return label
end

local nameGui = New("BillboardGui", { Name = "MachineSignName", Size = UDim2.new(8, 0, 0.95, 0), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = SIGN.MaxDistance,
	Enabled = false, ResetOnSpawn = false, Parent = playerGui })
-- the simple label for things that aren't lifting machines (the arm wrestling tables): the name in gold on a dark pill
local simpleGui = New("BillboardGui", { Name = "SimpleSign", Size = UDim2.new(3.4, 0, 0.62, 0), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = SIGN.MaxDistance,
	Enabled = false, ResetOnSpawn = false, Parent = playerGui })
-- (9 Dec, founder: "a code-drawn pill ... breaks the kit rule") no plate behind the words any more: a bare holder
local simplePill = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = simpleGui }, {
	New("UIPadding", { PaddingLeft = UDim.new(0.08, 0), PaddingRight = UDim.new(0.08, 0), PaddingTop = UDim.new(0.16, 0), PaddingBottom = UDim.new(0.16, 0) }),
})
local simpleLabel = stroked(New("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", TextScaled = true, FontFace = Theme.Fonts.Bold,
	TextColor3 = Theme.Colors.Gold, Parent = simplePill }), 3)
local nameLabel = stroked(scaledText({ Size = UDim2.fromScale(1, 1), FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Parent = nameGui }, 16, 60), 3)

-- the content: a SurfaceGui on the face (it turns with the diamond), clipped to its square; text shrinks to fit the width
local inside = New("SurfaceGui", { Name = "MachineSignInside", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	PixelsPerStud = 110, LightInfluence = 0, Enabled = false, Parent = signFace })
local safe = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, Parent = inside })
local figureSlot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.02), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = safe },
	{ New("UIAspectRatioConstraint", { AspectRatio = 0.4 }) })
local lockSlot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.08), Size = UDim2.fromScale(0.38, 0.38), BackgroundTransparency = 1, Visible = false, Parent = safe })
Icons.Lock(Color3.new(1, 1, 1)).Parent = lockSlot
local muscleLabel = stroked(scaledText({ Position = UDim2.fromScale(0.03, 0.55), Size = UDim2.fromScale(0.94, 0.22), FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Parent = safe }, 1, 44), 2)
local shareLabel = stroked(scaledText({ Position = UDim2.fromScale(0.15, 0.78), Size = UDim2.fromScale(0.7, 0.18), FontFace = Theme.Fonts.Bold, TextColor3 = SIGN.Red, Parent = safe }, 1, 36), 2)
local needLabel = stroked(scaledText({ Position = UDim2.fromScale(0.1, 0.02), Size = UDim2.fromScale(0.8, 0.13), FontFace = Theme.Fonts.Bold, TextColor3 = Theme.Colors.Gold,
	Text = NeededMuscles.BonusText, Visible = false, Parent = safe }, 1, 26), 2)

-- (not AlwaysOnTop: those did not draw reliably; instead it is pulled toward the camera so the machine never hides it)
local promptGui = New("BillboardGui", { Name = "MachineSignPrompt", Size = UDim2.new(2.6, 0, 1.45, 0), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = SIGN.MaxDistance,
	Active = true, Enabled = false, ResetOnSpawn = false, Parent = playerGui })
local keyButton = New("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.36, 0.62),
	BackgroundColor3 = SIGN.Glass, BackgroundTransparency = 0.25, AutoButtonColor = false, Text = "", Parent = promptGui,
}, {
	New("UIAspectRatioConstraint", { AspectRatio = 1 }),
	New("UICorner", { CornerRadius = UDim.new(0.18, 0) }),
	New("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.25, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})
local keyLabel = stroked(scaledText({ Size = UDim2.fromScale(1, 1), FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Text = "E", Parent = keyButton }, 14, 40), 1)
local tapIcon = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.42, 0.42), BackgroundColor3 = Color3.new(1, 1, 1),
	Visible = false, Parent = keyButton }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
local actionLabel = stroked(scaledText({ Position = UDim2.fromScale(0, 0.66), Size = UDim2.fromScale(1, 0.34), FontFace = Theme.Fonts.Bold, TextColor3 = Color3.new(1, 1, 1), Text = "OCCUPY", Parent = promptGui }, 14, 32), 2)

------------------------------------------------------------------------
-- Which machine the sign is on, and its prompt
------------------------------------------------------------------------
local shown = { model = nil, machine = nil, alpha = 0, yaw = nil, inside = false }
local shownPrompts = {} -- [model] = { prompt, inputType } while Roblox shows that machine's prompt

local function machineOf(instance)
	local node = instance
	while node and node ~= Workspace do
		if node:IsA("Model") then
			for _, tag in ipairs(SIGNED_TAGS) do
				if CollectionService:HasTag(node, tag) then return node end
			end
		end
		node = node.Parent
	end
	return nil
end
ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
	local model = machineOf(prompt)
	if model and prompt.Style == Enum.ProximityPromptStyle.Custom then shownPrompts[model] = { prompt = prompt, inputType = inputType } end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	local model = machineOf(prompt)
	if model and shownPrompts[model] and shownPrompts[model].prompt == prompt then shownPrompts[model] = nil end
end)
-- (10 Dec, owner: walking past the Pull-Up Bar seated him) only a clean tap/click on the key enters: a camera swipe
-- that crossed the billboard used to fire Activated too
local keyPress = {}
keyButton.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then keyPress[input] = { t = os.clock(), p = input.Position } end
end)
local cleanTap = false
keyButton.InputEnded:Connect(function(input)
	local start = keyPress[input]
	keyPress[input] = nil
	if start then cleanTap = os.clock() - start.t < 0.3 and (input.Position - start.p).Magnitude < 12 end
end)
keyButton.Activated:Connect(function()
	task.wait() -- (InputEnded and Activated order varies: read the tap check after both)
	if not cleanTap then return end
	cleanTap = false
	local entry = shown.model and shownPrompts[shown.model]
	if not entry or not entry.prompt.Enabled then return end
	entry.prompt:InputHoldBegin()
	task.defer(function() entry.prompt:InputHoldEnd() end)
end)

-- the content for this machine: body icon, main muscle, share
-- (7 Dec, overlap audit) the hide step below lets go of the machine every frame while the sign is hidden (menu, cutscene,
-- a window, camera too close), and this took it back the next frame: the body icon was rebuilt ~30 times a second
-- (~1,700 new UI objects a second). The same machine with the same lock state now keeps the drawing it has.
local drawn = { model = nil, lock = nil, need = nil }
local tintGold = false
setNeedTint = function(on: boolean)
	if on == tintGold then return end
	tintGold = on
	local c = if on then NEED_GOLD else SIGN.Edge
	for _, p in ipairs(edges) do p.Color = c end
	for _, p in ipairs(outerEdges) do p.Color = c end
	for _, p in ipairs(floorStrips) do p.Color = c end
	for _, p in ipairs(floorOuter) do p.Color = c end
	for _, g in ipairs(floorGlow) do g.band.BackgroundColor3 = c end
	glowImage.ImageColor3 = c
	glow.Color = c
end
local function fill(model, machine)
	shown.model, shown.machine = model, machine
	local lockNow = if machine.armWrestle then nil else lockText(machine, model)
	local needNow = not machine.armWrestle and lockNow == nil and machine.trains ~= "Stamina" and not UIBus.InTutorial() -- (kid sims: off in the tutorial)
		and NeededMuscles.Helps(machine, NeededMuscles.FromText(player:GetAttribute("SpurtNeeds")))
	setNeedTint(needNow)
	if drawn.model == model and drawn.lock == lockNow and drawn.need == needNow then return end
	drawn.model, drawn.lock, drawn.need = model, lockNow, needNow
	needLabel.Visible = needNow
	-- (room for the line: the body figure moves down a little and shrinks while it shows)
	figureSlot.Position = UDim2.fromScale(0.5, if needNow then 0.15 else 0.02)
	figureSlot.Size = UDim2.fromScale(if needNow then 0.4 else 0.5, if needNow then 0.4 else 0.5)
	-- (prompt 47) every machine in the Pro Gym: a gold PRO before its name
	local proGym = workspace:FindFirstChild("ProGym")
	if proGym and model:IsDescendantOf(proGym) then
		nameLabel.RichText = true
		nameLabel.Text = '<font color="#F6C75A">PRO</font> ' .. (string.gsub(string.upper(machine.name), "^PRO ", ""))
	else
		nameLabel.RichText = false
		nameLabel.Text = string.upper(machine.name)
	end
	for _, child in ipairs(figureSlot:GetChildren()) do
		if not child:IsA("UIAspectRatioConstraint") then child:Destroy() end
	end
	local lock = lockNow
	local muscle = if machine.armWrestle then nil else mainMuscle(machine)
	figureSlot.Visible = lock == nil
	lockSlot.Visible = lock ~= nil
	if machine.armWrestle then
		BodyFigure.Draw(figureSlot, "Front", function(id) return if id == "Biceps" or id == "Forearms" then SIGN.Red else nil end, Color3.new(1, 1, 1), 0.05)
		muscleLabel.Text = "Biceps · Forearms"
		shareLabel.Text = "1 v 1"
	elseif lock then
		muscleLabel.Text = "Locked"
		shareLabel.Text = lock
	elseif machine.trains == "Stamina" then
		BodyFigure.Draw(figureSlot, "Front", function(id) return if id == "Quads" or id == "Calves" then SIGN.Red else nil end, Color3.new(1, 1, 1), 0.05)
		muscleLabel.Text = "Stamina"
		shareLabel.Text = "Cardio"
	else
		local view = if muscle and BodyFigure.Back[muscle.id] then "Back" else "Front"
		BodyFigure.Draw(figureSlot, view, function(id) return if muscle and id == muscle.id then SIGN.Red else nil end, Color3.new(1, 1, 1), 0.05)
		muscleLabel.Text = muscle and muscle.name or ""
		local share = Machines.SharePercents(machine)[1]
		shareLabel.Text = (share and share.pct or 100) .. "%"
	end
end

local shownSimple = false -- the shown sign is the simple label (not a lifting machine): no diamond
local function setAlpha(alpha: number)
	-- the simple label takes the sign's alpha; the diamond (and its name) stay hidden for it
	simpleGui.Enabled = shownSimple and alpha > 0
	simpleLabel.TextTransparency = 1 - alpha
	simpleLabel:FindFirstChildOfClass("UIStroke").Transparency = 1 - alpha * 0.9
	local a = if shownSimple then 0 else alpha
	local t = 1 - a
	glass.Transparency = 1 - a * (1 - SIGN.GlassTransparency)
	for _, edge in ipairs(edges) do edge.Transparency = 1 - a * (1 - SIGN.InnerT) end
	for _, edge in ipairs(outerEdges) do edge.Transparency = 1 - a * (1 - SIGN.OuterT) end
	glowImage.ImageTransparency = 1 - a * 0.45
	glowGui.Enabled = a > 0
	glow.Brightness = 0.6 * a
	for _, label in ipairs({ nameLabel, muscleLabel, shareLabel }) do
		label.TextTransparency = t
		label:FindFirstChildOfClass("UIStroke").Transparency = 1 - a * 0.8
	end
	for _, frame in ipairs(figureSlot:GetDescendants()) do
		if frame:IsA("Frame") then frame.BackgroundTransparency = math.max(t, if frame.ZIndex == 1 then 0.05 else 0) end
	end
	for _, item in ipairs(lockSlot:GetDescendants()) do
		if item:IsA("UIStroke") then item.Transparency = t end
	end
	nameGui.Enabled, inside.Enabled = a > 0, a > 0
end

-- everything a sign ray must ignore: every character (players, NPCs, personal trainers) and the signs themselves
local function ignoreList(model): { Instance }
	local list = { model, folder }
	for _, other in ipairs(Players:GetPlayers()) do if other.Character then table.insert(list, other.Character) end end
	for _, name in ipairs({ "NPCs", "LocalTrainers" }) do
		local holder = Workspace:FindFirstChild(name)
		if holder then table.insert(list, holder) end
	end
	return list
end

-- the floor outline's place, worked out once per machine: the footprint (the machine's box, padded) flat on the floor
local function measureFloor(model, boxCf: CFrame, boxSize: Vector3)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoreList(model)
	-- (10 Dec, owner: the outline "doesnt show up" on some machines) it was laid on the collidable floor only, so a
	-- non-collidable mat / trim (e.g. RackMatTrim at the dumbbell spots) covered it. Now: the top visible surface (not
	-- see-through, at most 0.6 above the machine's bottom: never a neighbour's bench), at the centre and the 4 outline corners
	params.RespectCanCollide = false
	local ignore = params.FilterDescendantsInstances
	local bottom = boxCf.Position.Y - boxSize.Y / 2
	local function surfaceAt(x: number, z: number): number?
		for _ = 1, 6 do
			local hit = Workspace:Raycast(Vector3.new(x, bottom + 1.5, z), Vector3.new(0, -6, 0), params)
			if not hit then return nil end
			if hit.Instance.Transparency < 0.9 and hit.Position.Y <= bottom + 0.6 then return hit.Position.Y end
			table.insert(ignore, hit.Instance)
			params.FilterDescendantsInstances = ignore
		end
		return nil
	end
	local floorY = nil
	local hx, hz = boxSize.X / 2 + SIGN.FloorPad, boxSize.Z / 2 + SIGN.FloorPad
	for _, o in ipairs({ Vector3.zero, Vector3.new(-hx, 0, -hz), Vector3.new(hx, 0, -hz), Vector3.new(-hx, 0, hz), Vector3.new(hx, 0, hz) }) do
		local p = boxCf * o
		local y = surfaceAt(p.X, p.Z)
		if y and (not floorY or y > floorY) then floorY = y end
	end
	floorY = floorY or bottom
	local flat = CFrame.new(boxCf.Position.X, floorY + SIGN.Floor + SIGN.Floor / 2, boxCf.Position.Z) * (boxCf - boxCf.Position)
	return { cf = flat, w = boxSize.X + SIGN.FloorPad * 2, d = boxSize.Z + SIGN.FloorPad * 2 }
end

-- the floor outline: 4 anchored strips around the footprint (from the machine's anchor: never moves with the occupant)
local function placeFloor(model)
	local anchor = anchors[model]
	local fp = anchor and anchor.floor
	if not fp then return end
	local flat, w, d = fp.cf, fp.w, fp.d
	floorStrips[1].Size, floorStrips[1].CFrame = Vector3.new(w + 0.08, SIGN.Floor, 0.08), flat * CFrame.new(0, 0, -d / 2)
	floorStrips[2].Size, floorStrips[2].CFrame = Vector3.new(w + 0.08, SIGN.Floor, 0.08), flat * CFrame.new(0, 0, d / 2)
	floorStrips[3].Size, floorStrips[3].CFrame = Vector3.new(0.08, SIGN.Floor, d - 0.08), flat * CFrame.new(-w / 2, 0, 0)
	floorStrips[4].Size, floorStrips[4].CFrame = Vector3.new(0.08, SIGN.Floor, d - 0.08), flat * CFrame.new(w / 2, 0, 0)
	-- (10 Dec, owner) the outer line SIGN.FloorOuterGap outside, the glow band centred between the two (side pieces stop
	-- at the end pieces: nothing overlaps in one plane)
	local g, ow, gw = SIGN.FloorOuterGap, SIGN.FloorOuterWidth, SIGN.FloorGlowWidth
	local turn = CFrame.Angles(0, math.pi / 2, 0)
	local W2, D2 = w + g * 2, d + g * 2
	floorOuter[1].Size, floorOuter[1].CFrame = Vector3.new(W2 + ow, SIGN.Floor, ow), flat * CFrame.new(0, 0, -D2 / 2)
	floorOuter[2].Size, floorOuter[2].CFrame = Vector3.new(W2 + ow, SIGN.Floor, ow), flat * CFrame.new(0, 0, D2 / 2)
	floorOuter[3].Size, floorOuter[3].CFrame = Vector3.new(D2 - ow, SIGN.Floor, ow), flat * CFrame.new(-W2 / 2, 0, 0) * turn
	floorOuter[4].Size, floorOuter[4].CFrame = Vector3.new(D2 - ow, SIGN.Floor, ow), flat * CFrame.new(W2 / 2, 0, 0) * turn
	local Wm, Dm = w + g, d + g -- (the band's middle: halfway between the lines)
	local gy = 0.03 - SIGN.Floor * 1.5 -- (plate centre 0.03 above the floor; the lines start at 0.05)
	floorGlow[1].plate.Size, floorGlow[1].plate.CFrame = Vector3.new(Wm + gw, 0.02, gw), flat * CFrame.new(0, gy, -Dm / 2)
	floorGlow[2].plate.Size, floorGlow[2].plate.CFrame = Vector3.new(Wm + gw, 0.02, gw), flat * CFrame.new(0, gy, Dm / 2)
	floorGlow[3].plate.Size, floorGlow[3].plate.CFrame = Vector3.new(math.max(0.1, Dm - gw), 0.02, gw), flat * CFrame.new(-Wm / 2, gy, 0) * turn
	floorGlow[4].plate.Size, floorGlow[4].plate.CFrame = Vector3.new(math.max(0.1, Dm - gw), 0.02, gw), flat * CFrame.new(Wm / 2, gy, 0) * turn
	shown.footprint = fp
end

-- the lowest bottom of anything visible above the machine within the diamond's column (lamps and ducts are often
-- CanQuery off, so a ray would miss them: their boxes are checked instead)
local function clearanceAbove(model, centre: Vector3, top: number, reach: number): number?
	local column = Vector3.new(SIGN.Side * 1.6, reach, SIGN.Side * 1.6)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoreList(model)
	local lowest = nil
	local region = CFrame.new(centre.X, top + reach / 2, centre.Z)
	for _, part in ipairs(Workspace:GetPartBoundsInBox(region, column, params)) do
		if part.Transparency < 1 then
			local cf, size = part.CFrame, part.Size
			local halfY = math.abs(cf.RightVector.Y) * size.X / 2 + math.abs(cf.UpVector.Y) * size.Y / 2 + math.abs(cf.LookVector.Y) * size.Z / 2
			local bottomY = cf.Position.Y - halfY
			if bottomY > top + 0.2 and (not lowest or bottomY < lowest) then lowest = bottomY end
		end
	end
	return lowest
end
local lastFloorVisible = -1
local function setFloorAlpha(a: number, bright: boolean)
	local visible = if bright then a else a * 0.85
	if math.abs(visible - lastFloorVisible) < 0.002 then return end
	lastFloorVisible = visible
	for _, strip in ipairs(floorStrips) do strip.Transparency = 1 - visible * (1 - SIGN.InnerT) end
	for _, strip in ipairs(floorOuter) do strip.Transparency = 1 - visible * (1 - SIGN.OuterT) end
	for _, band in ipairs(floorGlow) do
		band.gui.Enabled = visible > 0
		band.band.BackgroundTransparency = 1 - visible * 0.5
	end
end

------------------------------------------------------------------------
-- The anchors and the "!" + "NEW"
------------------------------------------------------------------------
local function build(model)
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	if not machine and CollectionService:HasTag(model, "ArmWrestleTable") then machine = ARM_TABLE end
	-- (10 Dec, owner: "on some machines or exercises, it doesnt show up") a dumbbell spot was the simple label with no
	-- diamond; it now gets the full diamond like every station (its config's main muscle), still named DUMBBELLS, TRAIN,
	-- no "!" (the action field). DUMBBELL_SPOT stays for reference. Arm wrestling tables keep the simple label (owner 14 Oct).
	if machine and machine.dumbbell then machine = setmetatable({ id = machine.id, name = DUMBBELL_SPOT.name, action = DUMBBELL_SPOT.action }, { __index = machine }) end
	if not machine then return nil end
	local boxCf, boxSize = model:GetBoundingBox()
	local top = boxCf.Position.Y + boxSize.Y / 2
	-- a fixed height over the machine, lower when something above (ceiling, lamp, duct) would cut the diamond or its name
	local diagonal = SIGN.Side * math.sqrt(2) / 2
	local lift = SIGN.Lift
	local above = clearanceAbove(model, boxCf.Position, top, SIGN.Lift + diagonal + 1.6)
	if above then lift = math.clamp(above - top - diagonal - SIGN.ClearAbove, SIGN.MinLift, SIGN.Lift) end
	local part = Instance.new("Part")
	part.Name = model.Name .. "Sign"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Transparency = 1
	part.Size = Vector3.new(0.1, 0.1, 0.1)
	part.CFrame = CFrame.new(boxCf.Position.X, top + lift, boxCf.Position.Z)
	-- (owner, 1 Nov: "the armwrestling prompt randomly moves") an arm wrestling table's label and OCCUPY sit still, low,
	-- right over the middle of the table top (not up where a machine's diamond floats)
	if machine == ARM_TABLE then
		local tableTop = model:FindFirstChild("Top") or model:FindFirstChild("TopFrame")
		if tableTop and tableTop:IsA("BasePart") then
			part.CFrame = CFrame.new(tableTop.Position + Vector3.new(0, tableTop.Size.Y / 2 + 2.1, 0))
		end
	end
	part.Parent = folder
	-- (owner, 30 Oct: "the arm wrestling thing is too big") an arm wrestling table's outline goes round the table top only,
	-- not the stools on both sides
	local floorCf, floorSize = boxCf, boxSize
	if machine == ARM_TABLE then
		local top = model:FindFirstChild("Edge") or model:FindFirstChild("TopFrame")
		if top and top:IsA("BasePart") then
			floorCf = CFrame.new(top.Position.X, boxCf.Position.Y, top.Position.Z) * (top.CFrame - top.Position)
			floorSize = Vector3.new(top.Size.X, boxSize.Y, top.Size.Z)
		end
	end
	local anchor = { part = part, machine = machine, top = top, bangAlpha = 0, phase = math.random() * math.pi * 2,
		floor = measureFloor(model, floorCf, floorSize) }
	anchor.bang = New("BillboardGui", {
		Size = UDim2.fromOffset(46, 62),
		StudsOffset = Vector3.new(0, -0.6, 0),
		AlwaysOnTop = false,
		LightInfluence = 0,
		MaxDistance = BANG.Far + 5,
		Enabled = false,
		Parent = part,
	})
	anchor.bangLabel = New("TextLabel", { Text = "!", FontFace = Theme.Fonts.SemiBold, TextScaled = true, TextColor3 = BANG.Color, BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0.66), Parent = anchor.bang }, { New("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.3, Thickness = 2 }) })
	anchor.newTag = New("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(40, 18), BackgroundColor3 = BANG.Color,
		BorderSizePixel = 0, Parent = anchor.bang }, { New("UICorner", { CornerRadius = UDim.new(0, 5) }) })
	anchor.newLabel = New("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "NEW", TextSize = 14, FontFace = Theme.Fonts.SemiBold,
		TextColor3 = Color3.fromRGB(22, 22, 25), Parent = anchor.newTag })
	return anchor
end

-- a model you're on: you did a rep there when its Reps count goes up
local repConnections = {}
local function watch(model)
	if repConnections[model] then return end
	repConnections[model] = model:GetAttributeChangedSignal("Reps"):Connect(function()
		if model:GetAttribute("UserId") == player.UserId then
			local id = model:GetAttribute("MachineId")
			if id then localUsed[id] = true end
		end
	end)
end
for _, model in ipairs(CollectionService:GetTagged("Machine")) do watch(model) end
CollectionService:GetInstanceAddedSignal("Machine"):Connect(watch)
CollectionService:GetInstanceRemovedSignal("Machine"):Connect(function(model)
	local connection = repConnections[model]
	if connection then
		connection:Disconnect()
		repConnections[model] = nil
	end
end)

local function approach(current: number, target: number, dt: number): number
	local step = dt / (if shownSimple then 0.75 else FADE) -- (9 Dec, founder: the simple label fades in / out slowly)
	if current < target then return math.min(target, current + step) end
	return math.max(target, current - step)
end

-- (owner, 14 Oct: instance streaming) A machine that streamed out comes back as a NEW instance with its own anchor: the old
-- one's anchor part, "!" and prompt entry go, and its sign lets go (checked twice a second).
local sweepClock = 0
local function sweepStreamedOut()
	for model, anchor in pairs(anchors) do
		if not model:IsDescendantOf(Workspace) then
			anchor.part:Destroy()
			anchors[model], pivots[model], shownPrompts[model] = nil, nil, nil
			if shown.model == model then shown.model = nil end
		end
	end
end

local tutorial, tutorialCheckedAt = false, -math.huge
local onMachineCached, onMachineAt = false, -math.huge
local lowEnd = require(game:GetService("ReplicatedStorage").Shared.LowEnd)
RunService.RenderStepped:Connect(function(dt)
	sweepClock += dt
	if sweepClock >= 0.5 then
		sweepClock = 0
		sweepStreamedOut()
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = Workspace.CurrentCamera
	if not root or not camera then return end
	local now = os.clock()
	local from = root.Position
	local cameraPosition = camera.CFrame.Position
	-- Studio test hook: a "TestSignCamera" Vector3 on Workspace = the point the sign turns to (screenshots from any angle)
	local testView = if RunService:IsStudio() then Workspace:GetAttribute("TestSignCamera") else nil
	if typeof(testView) == "Vector3" then cameraPosition = testView end
	local nearest, nearestDistance = nil, SIGN.Near
	local onMachine = false
	if now - tutorialCheckedAt > 1 then -- (the save's step: once a second is plenty)
		tutorialCheckedAt = now
		tutorial = UIBus.InTutorial()
	end
	-- (am I on a machine: 5 times a second is plenty)
	if now - onMachineAt > 0.2 then
		onMachineAt = now
		refreshLists()
		onMachineCached = false
		for _, model in ipairs(machineList) do
			if model:GetAttribute("UserId") == player.UserId then onMachineCached = true break end
		end
	end
	if onMachineCached then onMachine = true end
	-- sitting at an arm wrestling table counts as being on a machine (the sign steps aside)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if seat and machineOf(seat) then onMachine = true end
	-- photo mode (PhotoModeClient sets this local attribute): no signs in the picture either
	if player:GetAttribute("PhotoMode") == true then onMachine = true end
	local mobile = lowEnd.IsLowEnd()
	for _, model in ipairs(signedModels()) do
		local pivot = pivots[model]
		if not pivot then
			if not model:IsDescendantOf(Workspace) then continue end
			local ok, cf = pcall(function() return model:GetPivot() end)
			if not ok then continue end
			pivot = cf.Position
			pivots[model] = pivot
		end
		local distance = (Vector3.new(pivot.X, from.Y, pivot.Z) - from).Magnitude
		local anchor = anchors[model]
		if not anchor then
			if distance > BANG.Far + 5 then continue end
			anchor = build(model)
			if not anchor then continue end
			anchors[model] = anchor
		end
		-- (30 Nov, fps) a machine you walked past keeps its anchor: far away, with no "!" fading and not the signed one,
		-- there is nothing to work out for it this frame (it read 3 attributes per machine per frame)
		if distance > BANG.Far + 5 and anchor.bangAlpha <= 0 and model ~= shown.model then
			if mobile and distance > BANG.Far + 17 then
				anchor.part:Destroy()
				anchors[model] = nil
			end
			continue
		end
		local mine = model:GetAttribute("UserId") == player.UserId
		-- (22 Oct, owner: no machine labels during the tutorial) only its target machine signs, no "!" anywhere
		local tutorialOff = tutorial and model:GetAttribute("MachineId") ~= UIBus.TutorialTarget
		if not onMachine and not tutorialOff and distance < nearestDistance then nearest, nearestDistance = model, distance end
		-- the "!" + "NEW" (not on the machine whose sign shows: one thing per machine)
		local id = model:GetAttribute("MachineId")
		local signed = model == shown.model and shown.alpha > 0
		local showNotice = not mobile or (not onMachine and distance <= 18)
		local wantBang = if showNotice and not tutorial and not mine and not signed and id ~= nil and not anchor.machine.action and distance <= BANG.Far and (isNew(id) or hasNewWeight(id)) then 1 else 0
		local before = anchor.bangAlpha
		anchor.bangAlpha = approach(anchor.bangAlpha, wantBang, dt)
		local b = anchor.bangAlpha
		if b > 0 or before > 0 then
			anchor.bang.Enabled = b > 0
			local cameraDistance = math.max((anchor.part.Position - cameraPosition).Magnitude, 0.1)
			local pxPerStud = camera.ViewportSize.Y / (2 * cameraDistance * math.tan(math.rad(camera.FieldOfView) / 2))
			local px = math.clamp(BANG.Height * pxPerStud, BANG.MinPx, BANG.MaxPx)
			local tag = px >= BANG.TagPx
			anchor.bang.Size = UDim2.fromOffset(math.floor(px * 0.75), math.floor(if tag then px else px * 0.68))
			anchor.bangLabel.Size = UDim2.fromScale(1, if tag then 0.66 else 1)
			anchor.newTag.Visible = tag
			anchor.bang.StudsOffset = Vector3.new(0, -0.6 + math.abs(math.sin(now * BANG.Speed + anchor.phase)) * BANG.Bounce, 0)
			anchor.bangLabel.TextTransparency = 1 - b
			anchor.bangLabel:FindFirstChildOfClass("UIStroke").Transparency = 1 - b * 0.7
			anchor.newTag.BackgroundTransparency = 1 - b
			anchor.newLabel.TextTransparency = 1 - b
		end
	end

	-- the sign: only the nearest machine; a new one takes over once the old sign has faded out
	if nearest and nearest ~= shown.model and shown.alpha <= 0 then
		local anchor = anchors[nearest]
		fill(nearest, anchor.machine)
		shownSimple = anchor.machine.armWrestle == true
		simpleLabel.Text = string.upper(anchor.machine.name)
		nameGui.Adornee, promptGui.Adornee, simpleGui.Adornee = signAnchor, signAnchor, signAnchor
		placeFloor(nearest)
		shown.turn = nil
	end
	local anchor = shown.model and anchors[shown.model]
	local want, nameOff = 0, false
	if anchor and nearest == shown.model then
		want = 1
		-- bob, and turn smoothly toward the camera on both axes (like a billboard, so it never looks squashed): the glass,
		-- its border and the content's face move as one object, the square standing on a corner
		-- (owner, 1 Nov) the simple labels (arm wrestling, dumbbells) stand still: no bob
		local centre = if shownSimple then anchor.part.Position else anchor.part.Position + Vector3.new(0, math.sin(now * SIGN.BobSpeed) * SIGN.Bob, 0)
		local target = CFrame.lookAt(centre, cameraPosition).Rotation
		shown.turn = if shown.turn then shown.turn:Lerp(target, math.min(1, dt * SIGN.TurnRate)) else target
		local frame = CFrame.new(centre) * shown.turn
		glass.CFrame = frame * CFrame.Angles(0, 0, math.rad(45))
		signFace.CFrame = frame * CFrame.new(0, 0, -0.08) -- (a hair in front of the glass, toward the camera)
		signAnchor.CFrame = CFrame.new(centre)
		local half = SIGN.Side / 2
		edges[1].CFrame = glass.CFrame * CFrame.new(0, half, 0)
		edges[2].CFrame = glass.CFrame * CFrame.new(0, -half, 0)
		edges[3].CFrame = glass.CFrame * CFrame.new(-half, 0, 0)
		edges[4].CFrame = glass.CFrame * CFrame.new(half, 0, 0)
		local outerHalf = half + SIGN.OuterGap
		outerEdges[1].CFrame = glass.CFrame * CFrame.new(0, outerHalf, 0)
		outerEdges[2].CFrame = glass.CFrame * CFrame.new(0, -outerHalf, 0)
		outerEdges[3].CFrame = glass.CFrame * CFrame.new(-outerHalf, 0, 0)
		outerEdges[4].CFrame = glass.CFrame * CFrame.new(outerHalf, 0, 0)
		glowPlate.CFrame = glass.CFrame * CFrame.new(0, 0, 0.09) -- (just behind the glass, away from the camera)
		-- the name above and the prompt below, offset on the SCREEN (camera space): they stay clear of the diamond at any
		-- camera angle; the prompt is pulled toward the camera so the machine's frame doesn't hide it
		local diagonal = SIGN.Side * math.sqrt(2) / 2
		nameGui.StudsOffset = Vector3.new(0, diagonal + 0.7, 0)
		local pull = math.min(2.2, (cameraPosition - centre).Magnitude * 0.4)
		if shownSimple then
			-- the simple label where the diamond would be, the prompt right under it
			-- (owner, 1 Nov: it "randomly moved") the prompt right under the label, no pull toward the camera (that slid it
			-- around as the camera moved)
			simpleGui.StudsOffset = Vector3.new(0, 2.2, 0) -- (9 Dec: above the body, not across it)
			promptGui.StudsOffset = Vector3.new(0, -0.95, 0)
		else
			promptGui.StudsOffset = Vector3.new(0, -diagonal - 1.05, pull)
		end
		-- too close to the camera: hide the diamond (the floor outline stays)
		if (centre - cameraPosition).Magnitude < SIGN.CameraMin then want = 0 end
		-- (6 Dec, studio-queue: right after GROW at the Pro Flat Bench the camera stood under the sign and its name hung
		-- behind the coins / height pills, "PRO FL[4,346]BENCH"; at Dante a "DEADLIFT" name sat behind the left menu) a name
		-- in the top HUD band or under a side column = no sign (the machine's own prompt below still shows)
		do
			local cam = Workspace.CurrentCamera
			if cam then
				local namePoint, onScreen = cam:WorldToViewportPoint(centre + Vector3.new(0, diagonal + 0.7, 0))
				local size = cam.ViewportSize
				-- (10 Dec, owner: the diamond "doesnt show up" on some machines: over tall ones the name reached the top band
				-- and this hid the whole sign) only the name steps aside; the diamond goes only when its centre is there
				if onScreen and (namePoint.Y < size.Y * 0.16 or namePoint.X < size.X * 0.2 or namePoint.X > size.X * 0.8) then nameOff = true end
				-- (22 Dec, rating: "PRO BICEP CURL" ran under the boost strip) the word's own width counts under the top-right cards
				local half = 3 * size.Y / (2 * math.tan(math.rad(cam.FieldOfView / 2)) * math.max(namePoint.Z, 1))
				if onScreen and namePoint.Y < size.Y * 0.27 and namePoint.X + half > size.X * 0.68 then nameOff = true end
				local centrePoint, centreOn = cam:WorldToViewportPoint(centre)
				if centreOn and (centrePoint.Y < size.Y * 0.16 or centrePoint.X < size.X * 0.2 or centrePoint.X > size.X * 0.8) then want = 0 end
			end
		end
		-- (19 Dec, owner on a treadmill: the key overlapped the name and the diamond) one clean prompt: on the machine the
		-- key shows for (MachineKeyClient's Picked), the name steps aside, and the diamond too when it would sit on the key
		do
			local mk = playerGui:FindFirstChild("MachineKey")
			local picked = mk and mk:FindFirstChild("Picked")
			local keyHolder = mk and mk:FindFirstChild("Holder")
			local cam = Workspace.CurrentCamera
			if picked and picked.Value == shown.model and keyHolder and keyHolder.Visible and cam then
				nameOff = true
				local c, on = cam:WorldToViewportPoint(centre)
				local p, sz = keyHolder.AbsolutePosition, keyHolder.AbsoluteSize
				local insetY = game:GetService("GuiService"):GetGuiInset().Y
				local pad = 70
				if on and c.X > p.X - pad and c.X < p.X + sz.X + pad and c.Y > p.Y + insetY - pad and c.Y < p.Y + insetY + sz.Y + pad then want = 0 end
			end
		end
		-- (5 Dec, fresh-player playtest: Benny's arm-wrestle scene was shot through a giant "DEADLIFT" + diamond) no signs
		-- while a cutscene / story camera is running
		if Workspace.CurrentCamera and Workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable then want = 0 end
		-- (5 Dec founder shift 5: right after GROW the DEADLIFT sign's diamond sat on your body under Dex's box) no signs
		-- during any other moment either (a Dex box, a window, a reveal); the tutorial keeps its sign (Dex points at it)
		if not UIBus.InTutorial() and UIBus.MomentOn() then want = 0 end
		-- standing inside the outline makes it brighter
		local fp = shown.footprint
		if fp then
			local localPos = fp.cf:PointToObjectSpace(from)
			shown.inside = math.abs(localPos.X) <= fp.w / 2 and math.abs(localPos.Z) <= fp.d / 2
		end
	end
	local before = shown.alpha
	shown.alpha = approach(shown.alpha, want, dt)
	if shown.alpha ~= before then setAlpha(shown.alpha) end
	-- (22 Dec) it fades behind the HUD, never pops
	shown.nameAlpha = approach(shown.nameAlpha or 1, if nameOff then 0 else 1, dt)
	nameGui.Enabled = shown.alpha > 0 and not shownSimple and shown.nameAlpha > 0
	if nameGui.Enabled then
		for _, word in ipairs(nameGui:GetDescendants()) do
			if word:IsA("TextLabel") then
				word.TextTransparency = 1 - shown.alpha * shown.nameAlpha
				local ink = word:FindFirstChildOfClass("UIStroke")
				if ink then ink.Transparency = 1 - shown.alpha * shown.nameAlpha * 0.8 end
			end
		end
	end
	-- the floor outline follows the sign's machine (it stays while the camera is close)
	local floorWant = if anchor and nearest == shown.model and not (Workspace.CurrentCamera and Workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable) then 1 else 0
	shown.floorAlpha = approach(shown.floorAlpha or 0, floorWant, dt)
	setFloorAlpha(shown.floorAlpha, shown.inside)
	-- the prompt: while Roblox shows this machine's prompt (it decides distance / exclusivity); someone on it: OCCUPIED
	local entry = shown.model and shownPrompts[shown.model]
	local occupied = shown.model ~= nil and (shown.model:GetAttribute("UserId") ~= nil or shown.model:FindFirstChild("Occupant") ~= nil)
	local promptOn = shown.alpha > 0.5 and (occupied or (entry ~= nil and entry.prompt.Enabled))
	-- (15 Dec, owner: phones couldn't use the prompts) touch players tap TouchPromptButton's big TRAIN button instead;
	-- the small key stays only to show OCCUPIED
	promptGui.Enabled = false -- (15 Dec, owner: "on mobile i cant see the E to train") MachineKeyClient draws the key now, on every device
	keyButton.BackgroundTransparency = if occupied then 0.6 else 0.25
	keyLabel.TextTransparency = if occupied then 0.6 else 0
	actionLabel.TextColor3 = if occupied then SIGN.Red else Color3.new(1, 1, 1)
	if occupied then
		actionLabel.Text = "OCCUPIED"
		tapIcon.Visible = false
		keyLabel.Visible = true
	elseif promptOn and entry then
		local touch = entry.inputType == Enum.ProximityPromptInputType.Touch
		local gamepad = entry.inputType == Enum.ProximityPromptInputType.Gamepad
		tapIcon.Visible = touch
		keyLabel.Visible = not touch
		keyLabel.Text = if gamepad then string.gsub(entry.prompt.GamepadKeyCode.Name, "^Button", "") else entry.prompt.KeyboardKeyCode.Name
		actionLabel.Text = if shown.machine then (shown.machine.action or "TRAIN") else "OCCUPY" -- (5 Dec founder: "OCCUPY" is a hard word for a 9-year-old on a machine; TRAIN matches GO TRAIN) (machines are free, owner 14 Oct: never a price on the sign)
	end
	if shown.alpha <= 0 and want == 0 and (shown.floorAlpha or 0) <= 0 then shown.model = nil end
end)

end
run()
return true
