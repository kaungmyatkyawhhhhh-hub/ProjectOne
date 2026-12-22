-- StatsClient: the Stats tile, the Muscles tile and the PHYSIQUE window (owner's final kit "BLACK + GOLD", mockup
-- gym_arc_ui_final/07_physique).
--  * Stats (menu tile): shows / hides your stats as labels around your character in the world (StatsLabelsClient does
--    the drawing; this script fires UIBus.StatsLabels). Hidden by default. The tutorial's "open Stats" step counts it.
--    The window has the same switch: a small eye button in the body card's corner (gold while the labels show).
--  * Muscles (menu tile), the GROW tile (UIBus.OpenStats) and the machine body map (UIBus.OpenMuscles) open the window.
--    Tabs in the header (MUSCLES / LIFTS / GENES):
--      Muscles   left: your body card (the muscle figure lit by level on a dark red glow, a big gold "71%" and
--                "PHYSIQUE / AESTHETIC"; when a Growth Spurt is ready the gold TAP TO GROW CTA takes the number's place);
--                right: the six groups, best first: a grade on a small gold plate, the name, a fat metallic bar in the
--                grade's color (S red, A gold, B teal, C steel, D dark gray) and the %.
--                (owner, 14 Oct) One number drives all of it: a group's % = its muscles' progress to the full aesthetic
--                look (Muscles.LookG, 1 = full; the mass monster beyond counts as 100%); its grade comes from that %
--                (S 90+, A 75+, B 55+, C 35+, D below); the big total = the average of the six groups.
--      Lifts     every open machine: its main muscle, the heaviest weight you lifted and the weights bought.
--      Genetics  (tab "GENES") the six grades with their multipliers, frame and body type, the overall grade, and a button to the
--                genetics screen (reroll there).
--  * The Growth Spurt moment (a line of text, a bell, a chalk burst) is played here too.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Muscles = require(Config.Muscles)
local Machines = require(Config.Machines)
local Genetics = require(Config.Genetics)
local GrowthSpurts = require(Config.GrowthSpurts)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local BodyFigure = require(Shared.UI.BodyFigure)
local Icons = require(Shared.UI.Icons)
local SideMenu = require(Shared.UI.SideMenu)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local New, Colors, Spacing = Theme.New, Theme.Colors, Theme.Spacing
local Vertical, Horizontal = Enum.FillDirection.Vertical, Enum.FillDirection.Horizontal

local W, H = 566, 290 -- the window (mockup px; clear of the left menu on a phone)
local BODY_W = 196 -- the body card on the Muscles tab
local ROW_H = 31 -- (5 Nov: 24-unit bars, >= 18 px on a phone)
local BAR_H = 24
local Alters = require(Config.Alters)

-- the six group rows (owner's final kit: the groups only, sorted best first)
local CARDS = {
	{ id = "Chest", group = "Chest" }, { id = "Back", group = "Back" }, { id = "Shoulders", group = "Shoulders" },
	{ id = "Arms", group = "Arms" }, { id = "Legs", group = "Legs" }, { id = "Core", group = "Core" },
}
-- the bar colors by grade (mockup 07: S red, A gold, B teal, C steel, D dark gray)
-- (prompt 40, mockup phys_muscles) each bar in its rank's metal (the RankBadge colours)
-- (owner, 5 Nov) the one grade ladder (Theme.GradeColors: D grey, C green, B blue, A purple, S gold)
local BAR_COLORS = Theme.GradeColors
-- a group's grade from its % (owner, 14 Oct)
local GRADE_FROM = { { 90, "S" }, { 75, "A" }, { 55, "B" }, { 35, "C" } }
local function gradeFor(pct: number): string
	for _, entry in ipairs(GRADE_FROM) do
		if pct >= entry[1] then return entry[2] end
	end
	return "D"
end
-- the physique word under the body card, by the average muscle look (1 = the full aesthetic look)
local PHYSIQUES = { { 0.15, "Beginner" }, { 0.4, "Getting Fit" }, { 0.7, "Athletic" }, { 1, "Aesthetic" }, { 1.25, "Shredded" }, { math.huge, "Mass Monster" } }
local OVERALL_WORD = { S = "Genetic Freak", A = "Blessed", B = "Gifted", C = "Average", D = "Hardgainer" }

------------------------------------------------------------------------
-- Tiles
------------------------------------------------------------------------
local statsButton = SideMenu.Add("Stats", "Stats", Icons.Flex, 1)
local musclesTile = SideMenu.Add("Muscles", "Muscles", Icons.Stats, 2)
local labelsOn = false
local musclesOpen = false

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------
local pages = {}
local currentTab = "Muscles"
local refreshScreen -- (below)
local modal = Kit.Modal({ name = "MusclesScreen", title = "Physique", width = W, height = H, displayOrder = 27,
	-- (15 Dec, simplify menus: the GENES tab showed the old six-grade genetics that the GENETICS screen replaced on 10 Dec;
	-- a request for it opens the GENETICS screen now. Its page is still built, never shown.)
	tabs = { { id = "Muscles", text = "Muscles" }, { id = "Glow", text = "Glow" }, { id = "Lifts", text = "Lifts" } }, -- (prompt 39b; 15 Dec: GLOW, Silver's Gym item 5)
	onTab = function(id)
		currentTab = id
		for name, page in pairs(pages) do page.Visible = name == id end
		refreshScreen()
	end })
for _, id in ipairs({ "Muscles", "Glow", "Lifts", "Genetics" }) do
	pages[id] = New("Frame", { Name = id, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = id == "Muscles", Parent = modal.body })
end
-- (owner, 5 Nov) the COIN BOOST total left the header: it is a HUD boost tile now (ActiveBoostsClient "CoinBoost")

-- the stats labels switch (the Stats tile does the same): a small eye button in the body card's corner (made below)
local labelsButton
local labelsToken = nil
local setLabels
function setLabels(on: boolean)
	labelsOn = on
	statsButton:SetActive(on)
	Kit.SetButton(labelsButton, on and "Green" or "Quiet", "") -- (gold without the ring: a toggle, not the main CTA)
	UIBus.StatsLabels:Fire(on)
	UIBus.StatsVisible:Fire(on) -- (the tutorial's "open Stats" step)
	-- (10 Nov playtest: the tutorial's STATS step turned the labels on and they followed the player for 20+ minutes,
	-- over every machine sign, prompt and name tag) turned on during the tutorial: they switch off by themselves after a look
	if on and UIBus.TutorialRunning() then
		local token = {}
		labelsToken = token
		task.delay(8, function()
			if labelsToken == token and labelsOn then setLabels(false) end
		end)
	end
end

------------------------------------------------------------------------
-- Muscles tab
------------------------------------------------------------------------
-- the body card: the muscle figure lit by level on a dark red glow, the big gold % and the physique word
local bodyCard = Kit.Card({ Name = "Body", Size = UDim2.new(0, BODY_W, 1, 0), Parent = pages.Muscles }, {})
bodyCard:FindFirstChild("Sheen").Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#3A1416")), ColorSequenceKeypoint.new(0.55, Color3.fromHex("#1E1416")), ColorSequenceKeypoint.new(1, Color3.fromHex("#141417")),
})
local figure = New("Frame", { Name = "Figure", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.new(1, -16, 1, -122), Parent = bodyCard }, { New("UIAspectRatioConstraint", { AspectRatio = 0.8 }) })
local front = New("Frame", { Name = "Front", BackgroundTransparency = 1, Size = UDim2.fromScale(0.5, 1), Parent = figure })
local back = New("Frame", { Name = "Back", BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), Parent = figure })
-- "71" big gold + "%" muted on the left; "PHYSIQUE" small muted over "AESTHETIC" in gold on the right
-- (owner, 5 Nov: the NEXT GOAL card at the bottom) the total % and the physique word on one line above it
local sizeRow = New("Frame", { Name = "SizeRow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -78),
	Size = UDim2.fromOffset(0, 36), AutomaticSize = Enum.AutomaticSize.X, Parent = bodyCard }, {
	Theme.List(Horizontal, 2, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom),
})
local sizeLabel = Kit.GoldText(Kit.Number({ Name = "Size", LayoutOrder = 1, Text = "0", TextSize = "BigNumber", Size = UDim2.fromOffset(0, 36),
	AutomaticSize = Enum.AutomaticSize.X, Parent = sizeRow }))
Kit.Number({ Name = "Percent", LayoutOrder = 2, Text = "%", TextSize = "Body", Size = UDim2.fromOffset(0, 18),
	AutomaticSize = Enum.AutomaticSize.X, Parent = sizeRow })
Kit.Body({ Name = "PhysiqueWord", Text = "PHYSIQUE", TextSize = "Small", AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -10, 1, -97), Size = UDim2.fromOffset(100, 15), TextXAlignment = Enum.TextXAlignment.Right, Parent = bodyCard })
local physiqueLabel = Kit.GoldText(Kit.Title({ Name = "Physique", Text = "", TextSize = "Tab", Upper = true, AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -10, 1, -78), Size = UDim2.fromOffset(110, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = bodyCard }))
Kit.Fit(physiqueLabel, Theme.FontSize.Tab, Theme.FitMinTextSize)
-- the NEXT GOAL card: "NEXT: GROWTH SPURT 3" (before 6'0") or "NEXT: ALTER 4", a bar, and what's missing (the real goal:
-- each group's EXP against the goal's EXP, GrowthSpurts.Progress / Alters.Progress)
local goalCard = Kit.Card({ Name = "NextGoal", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -16, 0, 64), Parent = bodyCard }, {})
local goalTitle = Kit.Title({ Name = "Title", Text = "", TextSize = "Label", Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -60, 0, 16),
	TextXAlignment = Enum.TextXAlignment.Left, Parent = goalCard })
Kit.Fit(goalTitle, Theme.FontSize.Label, Theme.FitMinTextSize)
local goalPct = Kit.Number({ Name = "Pct", Text = "", TextSize = "Body", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4),
	Size = UDim2.fromOffset(48, 16), TextXAlignment = Enum.TextXAlignment.Right, Parent = goalCard })
local _, setGoalBar, goalFill = Kit.Bar(Colors.Gold, { Name = "Bar", Position = UDim2.fromOffset(8, 23), Size = UDim2.new(1, -16, 0, 10), Parent = goalCard }, { outline = 1 })
local goalMissing = Kit.Body({ Name = "Missing", Text = "", TextSize = "Small", TextWrapped = true,
	Position = UDim2.fromOffset(8, 36), Size = UDim2.new(1, -16, 0, 26), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = goalCard })
Kit.Fit(goalMissing, Theme.FontSize.Small, Theme.FitMinTextSize, 2)
local _ = goalFill
-- (owner, 14 Oct) above the starting height the % is honest but lower: a taller frame has more muscle to fill
local tallerNote = Kit.Body({ Name = "TallerNote", Text = "Taller frame - more muscle to fill", TextSize = "Small",
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6), Size = UDim2.new(1, -20, 0, 13), TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd, Visible = false, Parent = bodyCard })
-- the labels switch: a small eye button in the card's top right corner (gold while the labels show)
labelsButton = Kit.Button("Quiet", "", { Name = "Labels", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 6), ZIndex = 4, Parent = bodyCard },
	{ width = 32, height = 32, icon = "eye" })
-- (owner, 5 Nov: "explain the eye button") its word under it, and a tooltip on hover
local labelsWord = Kit.Title({ Name = "LabelsWord", Text = "LABELS", TextSize = "Small", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(1, -32, 0, 39),
	Size = UDim2.fromOffset(54, 15), ZIndex = 4, Parent = bodyCard })
Kit.Fit(labelsWord, Theme.FontSize.Small, Theme.FitMinTextSize)
local labelsTip = Kit.Body({ Name = "LabelsTip", Text = "Show your stats around you in the world", TextSize = "Small", TextWrapped = true,
	BackgroundTransparency = 0.1, BackgroundColor3 = Color3.fromHex("#151518"), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 52),
	Size = UDim2.fromOffset(130, 30), ZIndex = 6, Visible = false, Parent = bodyCard })
New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = labelsTip })
labelsButton.MouseEnter:Connect(function() labelsTip.Visible = true end)
labelsButton.MouseLeave:Connect(function() labelsTip.Visible = false end)
-- (prompt 105) MY BUILD: your Run Cards and Legacy cards (RunCardsClient), top left of the body card; only once Run Cards
-- are on or you have one
-- (5 Nov fonts pass) an icon button like the eye, its word under it (the long button covered the figure's head)
local buildButton = Kit.Button("Quiet", "", { Name = "MyBuild", Position = UDim2.fromOffset(16, 6), ZIndex = 4, Visible = false, Parent = bodyCard },
	{ width = 32, height = 32, icon = "sparkles" })
local buildWord = Kit.Title({ Name = "BuildWord", Text = "BUILD", TextSize = "Small", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(32, 39),
	Size = UDim2.fromOffset(54, 15), ZIndex = 4, Visible = false, Parent = bodyCard })
Kit.Fit(buildWord, Theme.FontSize.Small, Theme.FitMinTextSize)
buildButton:GetPropertyChangedSignal("Visible"):Connect(function() buildWord.Visible = buildButton.Visible end)
buildButton.Activated:Connect(function()
	if UIBus.OpenRunBuild then UIBus.OpenRunBuild() end
end)
-- a Growth Spurt is ready: the gold TAP TO GROW CTA takes the number's place
local spurtButton = Kit.Button("Gold", "Tap to grow", { Name = "GrowthSpurt", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10),
	Visible = false, Parent = bodyCard }, { width = BODY_W - 20, height = 40 })

local looks = {} -- [muscleId] = look (0..monster) for the figure
local groupGrade = {} -- [groupId] = the group's grade on this tab (from its %)
-- (owner, 5 Nov) every muscle in its group's grade colour (the ladder), brighter the closer it is to its full look
local function muscleColor(muscleId: string)
	local g = looks[muscleId] or 0
	local muscle = Muscles.ById[muscleId]
	local color = Theme.GradeColor(muscle and groupGrade[muscle.group] or "D")
	return color, 0.82 - 0.72 * math.clamp(g, 0, 1)
end
local figureFrames = {} -- [muscleId] = { frames } (front + back)
local flashRow, pulseMuscles -- (below)
local function drawFigure()
	front:ClearAllChildren()
	back:ClearAllChildren()
	table.clear(figureFrames)
	local function tapped(id) if flashRow then flashRow(id) end end
	for _, side in ipairs({ { front, "Front" }, { back, "Back" } }) do
		local byId = BodyFigure.Draw(side[1], side[2], muscleColor, Color3.fromHex("#E8D9CF"), 0.82, tapped)
		for id, list in pairs(byId or {}) do
			figureFrames[id] = figureFrames[id] or {}
			for _, f in ipairs(list) do table.insert(figureFrames[id], f) end
		end
	end
end

local right = New("Frame", { Name = "Right", BackgroundTransparency = 1, Position = UDim2.fromOffset(BODY_W + 14, 0), Size = UDim2.new(1, -(BODY_W + 14), 1, 0),
	Parent = pages.Muscles }, {
	Theme.List(Vertical, 4, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top),
})
-- (owner, 5 Nov: "label what the % means once at the top") the % = how close the group is to its FULL LOOK (Muscles.LookG)
Kit.Label({ Name = "Meaning", LayoutOrder = 0, Text = "% = READY FOR YOUR NEXT GROWTH SPURT", TextSize = "Small",
	Size = UDim2.new(1, 0, 0, 15), TextXAlignment = Enum.TextXAlignment.Right, Parent = right })
local cards = {}
for index, spec in ipairs(CARDS) do
	local row = New("TextButton", { Name = spec.id, LayoutOrder = index, Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromHex("#1D1D20"),
	BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ROW_H), Parent = right }, { New("UICorner", { CornerRadius = UDim.new(0, 8) }),
	New("UIStroke", { Name = "Hilite", Color = Colors.Gold, Thickness = 2, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	-- (owner, 5 Nov) tapping a row pulses its muscles on the map
	row.Activated:Connect(function() if pulseMuscles then pulseMuscles(spec.group) end end)
	local badge = Kit.GradeBadge("B", 26, { Name = "Grade", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Parent = row })
	-- (owner, 27 Oct: "a bit higher", centred on the plate above its thick bottom edge; 5 Nov: every badge letter is the
	-- Display font now, from the kit)
	local letter = badge:FindFirstChild("Letter")
	if letter then letter.Position = UDim2.fromOffset(0, -3) end
	Kit.Title({ Name = "Label", Text = spec.id, TextSize = "Tab", Upper = true, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 36, 0.5, 0),
		Size = UDim2.fromOffset(96, ROW_H), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local _, setBar, fill = Kit.Bar(Colors.Teal, { Name = "Bar", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 136, 0.5, 0), Size = UDim2.new(1, -196, 0, BAR_H), Parent = row })
	local pct = Kit.Number({ Name = "Pct", Text = "", TextSize = "Body", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(52, ROW_H), TextXAlignment = Enum.TextXAlignment.Right, Parent = row })
	cards[spec.id] = { card = row, badge = badge, setBar = setBar, fill = fill, pct = pct, spec = spec }
end
-- (owner, 5 Nov) tap a muscle on the map: its row lights up (and its muscles pulse); tap a row: its muscles pulse
local TweenService = game:GetService("TweenService")
local FLASH = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
function pulseMuscles(groupId: string)
	for _, muscle in ipairs(Muscles.List) do
		if muscle.group == groupId then
			for _, f in ipairs(figureFrames[muscle.id] or {}) do
				local color, alpha = f.BackgroundColor3, f.BackgroundTransparency
				f.BackgroundColor3, f.BackgroundTransparency = Color3.new(1, 1, 1), 0
				TweenService:Create(f, FLASH, { BackgroundColor3 = color, BackgroundTransparency = alpha }):Play()
			end
		end
	end
end
function flashRow(muscleId: string)
	local muscle = Muscles.ById[muscleId]
	local c = muscle and cards[muscle.group]
	if not c then return end
	c.card.BackgroundTransparency = 0.2
	c.card.Hilite.Transparency = 0
	TweenService:Create(c.card, TweenInfo.new(1.6), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(c.card.Hilite, TweenInfo.new(1.6), { Transparency = 1 }):Play()
	pulseMuscles(muscle.group)
	pcall(Audio.PlayUI, "Click")
end

------------------------------------------------------------------------
-- Lifts tab
------------------------------------------------------------------------
local liftList = New("ScrollingFrame", { Name = "List", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 4, ScrollBarImageColor3 = Colors.Muted, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
	ScrollingDirection = Enum.ScrollingDirection.Y, Parent = pages.Lifts }, {
	New("UIGridLayout", { CellSize = UDim2.new(0.5, -8, 0, 44), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	New("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 2) }),
})
local liftRows = {}
for index, machine in ipairs(Machines.List) do
	if machine.trains == "Stamina" or not machine.tiers then continue end
	local card = Kit.Card({ Name = machine.id, LayoutOrder = index, Parent = liftList }, {})
	local mainId = machine.muscles and machine.muscles[1] and machine.muscles[1].id
	local group = mainId and Muscles.ById[mainId] and Muscles.ById[mainId].group
	Kit.IconTile(require(game:GetService("ReplicatedStorage").Shared.Config.RunCards).Art.Types[group or ""] or "dumbbell", Color3.fromHex("#2B2B2F"), 30, { Name = "Tile", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Parent = card })
	-- (5 Nov fonts pass) the name on up to two lines ("OVERHEAD TRICEP EXTENSION")
	local liftName = Kit.Title({ Name = "Name", Text = machine.name, TextSize = "Label", Position = UDim2.fromOffset(44, 2), Size = UDim2.new(1, -120, 0, 26),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = card })
	Kit.Fit(liftName, Theme.FontSize.Label, Theme.FitMinTextSize, 2)
	Kit.Body({ Name = "Muscle", Text = (if machine.dumbbell then "Dumbbells · " else "") .. (mainId and Muscles.ById[mainId].name or ""), TextSize = "Small",
		Position = UDim2.fromOffset(44, 28), Size = UDim2.new(1, -120, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
	local best = Kit.Number({ Name = "Best", Text = "", TextSize = "Body", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 5),
		Size = UDim2.fromOffset(80, 17), TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
	local tiers = Kit.Body({ Name = "Tiers", Text = "", TextSize = "Small", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 23),
		Size = UDim2.fromOffset(80, 14), TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
	liftRows[machine.id] = { card = card, best = best, tiers = tiers, machine = machine, group = group }
end

------------------------------------------------------------------------
-- Glow tab (15 Dec, Silver's Gym study item 5: per-muscle colour tiers, Config/MuscleTiers)
--   top: TORSO / ARMS / LEGS cards (glows <colour> · AVG n, lowest: <muscle>), the rule in one line, then the 18 muscle
--   cards (name in its colour, LV n, NEXT: GREEN at 35 (+8)). Your BODY GLOW outline is your best part's colour.
------------------------------------------------------------------------
local MuscleTiers = require(Config.MuscleTiers)
local glowParts, glowRows = {}, {}
do
	local page = pages.Glow
	local partsRow = New("Frame", { Name = "Parts", BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 56), Parent = page }, {
		New("UIListLayout", { FillDirection = Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, part in ipairs(MuscleTiers.Parts) do
		local card = Kit.Card({ Name = part.id, LayoutOrder = i, Size = UDim2.new(1 / 3, -6, 1, 0), Parent = partsRow }, {})
		local title = Kit.Title({ Name = "Part", Text = part.name, TextSize = "Label", Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -20, 0, 18),
			TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
		local glow = Kit.Body({ Name = "Glow", Text = "", TextSize = "Small", RichText = true, Position = UDim2.fromOffset(10, 21), Size = UDim2.new(1, -20, 0, 15),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
		local lowest = Kit.Body({ Name = "Lowest", Text = "", TextSize = "Small", Position = UDim2.fromOffset(10, 37), Size = UDim2.new(1, -20, 0, 15),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
		glowParts[part.id] = { part = part, title = title, glow = glow, lowest = lowest, plain = title.TextColor3 }
	end
	Kit.Body({ Name = "Rule", Text = "A body part glows once the AVERAGE of all its muscles reaches a colour, so one strong muscle isn't enough. Train the lowest one.",
		TextSize = "Small", TextWrapped = true, Position = UDim2.fromOffset(2, 60), Size = UDim2.new(1, -8, 0, 30), TextXAlignment = Enum.TextXAlignment.Left,
		Parent = page })
	local list = New("ScrollingFrame", { Name = "List", Position = UDim2.fromOffset(0, 94), Size = UDim2.new(1, 0, 1, -94), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = Colors.Muted, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y, Parent = page }, {
		New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -6, 0, 40), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		New("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 2) }),
	})
	for index, muscle in ipairs(Muscles.List) do
		local card = Kit.Card({ Name = muscle.id, LayoutOrder = index, Parent = list }, {})
		local name = Kit.Title({ Name = "Name", Text = muscle.name, TextSize = "Label", Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -66, 0, 18),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
		local level = Kit.Number({ Name = "Level", Text = "", TextSize = "Body", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 3),
			Size = UDim2.fromOffset(56, 17), TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
		local nextText = Kit.Body({ Name = "Next", Text = "", TextSize = "Small", RichText = true, Position = UDim2.fromOffset(8, 21), Size = UDim2.new(1, -16, 0, 15),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
		glowRows[muscle.id] = { name = name, level = level, nextText = nextText, plain = name.TextColor3 }
	end
end
local function tinted(text: string, index: number): string
	return string.format('<font color="#%s">%s</font>', MuscleTiers.ColorOf(index):ToHex(), text)
end
local function refreshGlow(data)
	local levels = MuscleTiers.Levels(data)
	for _, entry in pairs(glowParts) do
		local p = MuscleTiers.Part(levels, entry.part)
		entry.title:SetAttribute("KeepColor", true)
		entry.title.TextColor3 = if p.tier > 0 then MuscleTiers.ColorOf(p.tier) else entry.plain
		entry.glow.Text = (if p.tier > 0 then "glows " .. tinted(MuscleTiers.NameOf(p.tier), p.tier) else "no glow yet")
			.. " · AVG " .. math.floor(p.average)
		entry.lowest.Text = if p.lowest then ("lowest: " .. string.upper(p.lowest.name) .. " (" .. math.floor(p.lowestLevel) .. ")") else ""
	end
	for id, row in pairs(glowRows) do
		local level = levels[id] or 0
		local tier = MuscleTiers.TierOf(level)
		row.name:SetAttribute("KeepColor", true)
		row.name.TextColor3 = if tier > 0 then MuscleTiers.ColorOf(tier) else row.plain
		row.level.Text = "LV " .. math.floor(level)
		local nextTier = MuscleTiers.Get(tier + 1)
		row.nextText.Text = if nextTier then ("NEXT: " .. tinted(nextTier.name, tier + 1) .. " at " .. nextTier.at .. " (+" .. math.max(math.ceil(nextTier.at - level), 1) .. ")")
			else tinted("TOP COLOUR", tier)
	end
end

------------------------------------------------------------------------
-- Genetics tab
------------------------------------------------------------------------
-- (owner, 5 Nov) each group: the grade badge (ladder colour), the name, the multiplier BIG (green > 1, red < 1, white at 1)
-- and "grows 32% faster" under it
local GENE_H = 48
local geneGrid = New("Frame", { Name = "Grades", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 2 * GENE_H + 6), Parent = pages.Genetics }, {
	New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -6, 0, GENE_H), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
})
local geneCards = {}
for index, group in ipairs(Muscles.Groups) do
	local card = Kit.Card({ Name = group.id, LayoutOrder = index, Parent = geneGrid }, {})
	local badge = Kit.GradeBadge("B", 30, { Name = "Grade", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0), Parent = card })
	local name = Kit.Title({ Name = "Label", Text = group.name, TextSize = "Label", Upper = true, Position = UDim2.fromOffset(44, 5), Size = UDim2.new(1, -98, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	Kit.Fit(name, Theme.FontSize.Label, Theme.FitMinTextSize)
	local mult = Kit.Number({ Name = "Mult", Text = "", TextSize = "Value", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 1),
		Size = UDim2.fromOffset(54, 27), TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
	local speed = Kit.Body({ Name = "Speed", Text = "", TextSize = "Small", Position = UDim2.fromOffset(44, 26),
		Size = UDim2.new(1, -52, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	Kit.Fit(speed, Theme.FontSize.Small, Theme.FitMinTextSize)
	geneCards[group.id] = { badge = badge, mult = mult, speed = speed }
end
-- (owner, 5 Nov) BEST / WORST in one line under the frame and body cards
local bestWorst = Kit.Label({ Name = "BestWorst", Text = "", TextSize = "Small", RichText = true,
	Position = UDim2.fromOffset(4, 2 * GENE_H + 6 + 6 + 40 + 4), Size = UDim2.new(1, -8, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = pages.Genetics })
local function multColor(m: number): Color3
	if m > 1.005 then return Theme.TextColor.Positive elseif m < 0.995 then return Theme.TextColor.Negative end
	return Theme.TextColor.Primary
end
local function infoCard(name: string, order: number, x: number)
	local card = Kit.Card({ Name = name, Position = UDim2.new(x, x > 0 and 4 or 0, 0, 2 * GENE_H + 6 + 6), Size = UDim2.new(0.5, -4, 0, 40), Parent = pages.Genetics }, {})
	local title = Kit.Title({ Name = "Title", Text = "", TextSize = "Label", Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -20, 0, 17),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	local sub = Kit.Body({ Name = "Sub", Text = "", TextSize = "Small", Position = UDim2.fromOffset(12, 20), Size = UDim2.new(1, -20, 0, 16),
		TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
	Kit.Fit(sub, Theme.FontSize.Small, Theme.FitMinTextSize)
	return title, sub
end
local frameTitle, frameSub = infoCard("Frame", 1, 0)
local bodyTitle, bodySub = infoCard("BodyType", 2, 0.5)
local overall = Kit.Card({ Name = "Overall", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 48), Piece = "banner_gold", Parent = pages.Genetics }, {})
local overallBadge = Kit.GradeBadge("B", 32, { Name = "Grade", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Parent = overall })
local overallText = Kit.Title({ Name = "Word", Text = "", TextSize = "Tab", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 50, 0.5, 0),
	Size = UDim2.new(1, -330, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, Parent = overall })
Kit.Fit(overallText, Theme.FontSize.Tab, Theme.FitMinTextSize)
local geneticsButton = Kit.Button("Red", "Open Genetics", { Name = "OpenGenetics", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Parent = overall },
	{ width = 150, height = 32, icon = "star" })
-- (owner, 5 Nov) "DNA Tokens: n" next to OPEN GENETICS (the Genetics screen's gold token pill)
local _dnaChip, dnaLabel = Kit.PricePill("0 DNA TOKENS", { Name = "DnaTokens", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -166, 0.5, 0), Parent = overall })
Kit.GoldText(dnaLabel)

local function bonusText(entry): string
	if not entry then return "" end
	if not entry.bonus then return "No EXP bonus" end
	local parts = {}
	if entry.bonus.all then table.insert(parts, string.format("+%d%% EXP all", math.floor(entry.bonus.all * 100 + 0.5))) end
	-- (5 Nov) the same % once: "+15% Legs, Back, Traps"
	local byPct, order = {}, {}
	local function add(value, name)
		local pct = math.floor(value * 100 + 0.5)
		if not byPct[pct] then byPct[pct] = {} table.insert(order, pct) end
		table.insert(byPct[pct], name)
	end
	for _, group in ipairs(Muscles.Groups) do
		local value = entry.bonus.groups and entry.bonus.groups[group.id]
		if value then add(value, group.name) end
	end
	for id, value in pairs(entry.bonus.muscles or {}) do add(value, Muscles.ById[id] and Muscles.ById[id].name or id) end
	for _, pct in ipairs(order) do table.insert(parts, string.format("+%d%% %s", pct, table.concat(byPct[pct], ", "))) end
	-- (owner, 5 Nov: real numbers) "No EXP bonus" when there's none; the abs line with its %
	if #parts == 0 then table.insert(parts, "No EXP bonus") end
	local d = entry.detailLevelMult
	if d and d < 1 then table.insert(parts, string.format("abs show %d%% earlier", math.floor((1 - d) * 100 + 0.5))) end
	if d and d > 1 then table.insert(parts, string.format("abs show %d%% later", math.floor((d - 1) * 100 + 0.5))) end
	return table.concat(parts, " · ")
end

------------------------------------------------------------------------
-- Data
------------------------------------------------------------------------
local wasReady = nil
local glowBody = nil -- (look E, made below when Config/GlowUI says so)
function refreshScreen()
	local data = ClientData.Get()
	if not data or not data.muscles then return end
	buildButton.Visible = false -- (15 Dec: Run Cards removed, no MY BUILD)

	local trainable = Machines.TrainableMuscles(data.growthSpurts)
	local progress = GrowthSpurts.Progress(data, Muscles.Groups, trainable)
	if progress.ready and wasReady == false then
		statsButton:SetDot(true) -- something new: clears when the window opens
		musclesTile:SetDot(true)
	end
	wasReady = progress.ready
	if not modal.isOpen() then return end
	-- (23 Dec, look E) Config/GlowUI switch: Shared.UI.GlowBody draws this tab instead of the old panel
	if glowBody and currentTab == "Muscles" then glowBody.refresh(data, progress) return end

	local grades = data.genetics and data.genetics.grades or {}
	if currentTab == "Muscles" then
		-- every muscle's look (1 = the full aesthetic look; the figure and the physique word use it as is)
		local levels = {}
		for _, muscle in ipairs(Muscles.List) do levels[muscle.id] = Muscles.ExactLevel(data.muscles[muscle.id]) end
		local goal, alter = Muscles.LookGoal(data) -- (27 Oct: at 6'0" the next alter's goal)
		local sum, count, expShare = 0, 0, 0
		for _, muscle in ipairs(Muscles.List) do
			looks[muscle.id] = Muscles.LookG(muscle.id, levels[muscle.id], goal, alter)
			sum += looks[muscle.id]
			expShare += Muscles.CumXp(math.max(levels[muscle.id], 0)) / math.max(Muscles.CumXp(goal), 1)
			count += 1
		end
		expShare = count > 0 and expShare / count or 0
		if alter == "floor" then expShare = math.max(expShare, Muscles.AlterLook.MonsterAt) end -- (prompt 96: never looks smaller)
		local average = count > 0 and sum / count or 0
		-- the six rows from ONE number: the group's progress to the full look -> the %, the bar, the grade, its color
		-- (10 Nov playtest: after 3 Growth Spurts and 45 minutes the window said "0% BEGINNER" with every grade D: the % was
		-- the share of the END-GAME look, so it never moved for new players. Before 6'0" the rows now show the progress to
		-- the NEXT Growth Spurt (what you're working on, it fills up and resets with each spurt); after it, the full look.)
		-- (10 Dec, founder live v3433: rows/big number 62% vs "NEXT: ALTER 1 61%") ONE source with the NEXT GOAL card and the
		-- HUD strip: the goal's Shown-level share (GrowthSpurts.Share), floored. At 6'0" the goal is the next alter.
		-- (16 Dec, full audit) alters are off: at the last Growth Spurt there is no alter goal, the % is the full physique
		local altersOn = Alters.Enabled ~= false
		local spurtGoal = if progress and progress.maxed then (if altersOn then Alters.Progress(data, Muscles.Groups, trainable) else nil) else progress
		if not (spurtGoal and spurtGoal.groups and spurtGoal.required) then spurtGoal = nil end
		local spurtNeed = if spurtGoal then math.max(Muscles.Shown(spurtGoal.required), 1) else 1
		-- (9 Dec, founder: at 6'0" it still said "next Growth Spurt") the words follow the same goal as the %
		local meaning = right:FindFirstChild("Meaning")
		if meaning then
			local words = "% = READY FOR YOUR NEXT GROWTH SPURT"
			if progress and progress.maxed then
				if altersOn then
					words = "% = READY FOR YOUR NEXT ALTER"
				else
					-- the real next goal: the Hall of Fame (enter as a LEGEND, nothing resets), then the next training star
					local HallOfFame = require(Config.HallOfFame)
					local stars = HallOfFame.StarsOf(data)
					words = if HallOfFame.CanEnter(data) then "MAXED · NEXT: ENTER THE HALL OF FAME"
						elseif stars > 0 then "MAXED · NEXT: " .. HallOfFame.StarText(stars + 1) .. " ON THE STAR TRACK"
						else "% = YOUR FULL PHYSIQUE"
				end
			end
			if meaning.Text ~= words then meaning.Text = words end
		end
		local order, total = {}, 0
		for _, group in ipairs(Muscles.Groups) do
			local c = cards[group.id]
			local groupSum = 0
			for _, muscle in ipairs(group.muscles) do groupSum += math.clamp(looks[muscle.id] or 0, 0, 1) end
			local share = groupSum / math.max(#group.muscles, 1)
			if spurtGoal then
				share = math.clamp(Muscles.Shown(math.min(math.max(spurtGoal.groups[group.id] or 0, 0), spurtGoal.required)) / spurtNeed, 0, 1)
			end
			local pct = math.floor(share * 100)
			local grade = gradeFor(pct)
			groupGrade[group.id] = grade -- (the body map's colour)
			Kit.SetGrade(c.badge, grade)
			local gloss = c.fill:FindFirstChild("Gloss")
			if gloss then gloss.Color = Kit.Metal(BAR_COLORS[grade]) end
			c.setBar(share)
			c.pct.Text = pct .. "%"
			total += pct
			table.insert(order, { c = c, share = share })
		end
		table.sort(order, function(a, b) return a.share > b.share end)
		for i, entry in ipairs(order) do entry.c.card.LayoutOrder = i end
		-- the body card: the total = the average of the six groups
		sizeLabel.Text = tostring(if spurtGoal then math.floor(GrowthSpurts.Share(spurtGoal, Muscles.Groups) * 100) else math.floor(total / #Muscles.Groups))
		for _, entry in ipairs(PHYSIQUES) do
			if average < entry[1] then
				physiqueLabel.Text = entry[2]
				break
			end
		end
		-- (10 Nov) the word never says Beginner after you've grown: each Growth Spurt counts
		local spurts = tonumber(data.growthSpurts) or 0
		if physiqueLabel.Text == "Beginner" and spurts >= 1 then physiqueLabel.Text = if spurts >= 3 then "Athletic" else "Getting Fit" end
		if physiqueLabel.Text == "Getting Fit" and spurts >= 3 then physiqueLabel.Text = "Athletic" end
		-- (prompt 96) at 6'0": "Shredded" from 0.6x the alter goal, "Mass Monster" from 0.85x (Muscles.AlterLook)
		if alter and expShare >= Muscles.AlterLook.LabelAt then
			physiqueLabel.Text = "Mass Monster"
		elseif alter and expShare >= Muscles.AlterLook.AestheticAt then
			physiqueLabel.Text = "Shredded"
		end
		drawFigure()
		-- a Growth Spurt is ready: TAP TO GROW takes the NEXT GOAL card's place
		local ready = progress.ready and not progress.maxed
		local maxed = progress.maxed == true
		spurtButton.Visible = ready
		spurtButton.Active = ready
		Kit.SetButton(spurtButton, "Gold", "Tap to grow")
		goalCard.Visible = not ready
		-- (owner, 5 Nov) the NEXT GOAL card (replaces "MAX GROWTH SPURT REACHED"): before 6'0" the next Growth Spurt, then the
		-- next Alter; the bar = the groups' average share of the goal's EXP; the missing groups with their %
		if not ready then
			local goal = progress
			local title
			if maxed then
				goal = Alters.Progress(data, Muscles.Groups, trainable)
				title = if goal.locked then string.format("NEXT: ALTER %d (SOON)", goal.next) else string.format("NEXT: ALTER %d", goal.next)
			else
				title = string.format("NEXT: GROWTH SPURT %d", (data.growthSpurts or 0) + 1)
			end
			-- (9 Dec, live play: Physique 38% vs the strip's 37%) the same sum as ProgressClient.spurtProgress: Shown levels
			local needShown = math.max(Muscles.Shown(goal.required), 1)
			local sum, n, missing = 0, 0, {}
			for _, group in ipairs(Muscles.Groups) do
				local level = goal.groups[group.id] or 0
				local share = math.clamp(Muscles.Shown(math.min(math.max(level, 0), goal.required)) / needShown, 0, 1)
				sum += share
				n += 1
				if level < goal.required then table.insert(missing, { name = group.name, share = share }) end
			end
			table.sort(missing, function(a, b) return a.share < b.share end)
			local avg = GrowthSpurts.Share(goal, Muscles.Groups) -- (10 Dec: the one source, with overflow like Progress.ready)
			goalTitle.Text = title
			goalPct.Text = math.floor(avg * 100) .. "%"
			setGoalBar(avg)
			if goal.ready then
				goalMissing.Text = "Ready! Open Alters to transform"
			elseif #missing == 0 then
				goalMissing.Text = ""
			else
				-- (10 Dec, founder live v3465: "89% big, NEXT 95%, Needs 100%: Core 74%" = 3 numbers) ONE number on the
				-- screen (the goal's %): the line names the weakest groups, no second %
				local bits = {}
				for i = 1, math.min(#missing, 2) do table.insert(bits, missing[i].name) end
				goalMissing.Text = "Train next: " .. table.concat(bits, ", ") .. (if #missing > 2 then string.format(" +%d more", #missing - 2) else "")
			end
		end
		tallerNote.Visible = false -- (5 Nov: the NEXT GOAL card uses its place)
		if ready then Theme.Pulse(spurtButton, function() return modal.isOpen() and spurtButton.Visible end) end
	elseif currentTab == "Lifts" then
		for _, row in pairs(liftRows) do
			local machine = row.machine
			local open = Machines.GymOpenAt(machine) <= Machines.GymLevel(data)
			-- (3 Nov) the Gem Mine's lifts once the Gem Mine is open for you
			if machine.gem then open = require(game:GetService("ReplicatedStorage").Shared.Config.GemMine).Unlocked(data, game:GetService("Players").LocalPlayer) end
			row.card.Visible = open
			local state = data.machines and data.machines[machine.id]
			local bestTier = state and state.best and machine.tiers[state.best]
			row.best.Text = bestTier and Machines.WeightText(bestTier) or "-"
			row.tiers.Text = string.format("%d/%d weights", math.min(state and state.unlocked or 1, #machine.tiers), #machine.tiers)
		end
	elseif currentTab == "Glow" then
		refreshGlow(data)
	elseif currentTab == "Genetics" then
		local genetics = data.genetics
		local best, worst
		for _, group in ipairs(Muscles.Groups) do
			local c = geneCards[group.id]
			Kit.SetGrade(c.badge, grades[group.id] or "B")
			local m = Genetics.GetMultiplier(genetics, group.muscles[1].id)
			local shown = math.floor(m * 100 + 0.5) / 100
			c.mult.Text = string.format("x%.2f", shown)
			c.mult.TextColor3 = multColor(shown)
			local diff = math.floor(math.abs(shown - 1) * 100 + 0.5)
			c.speed.Text = if diff == 0 then "normal speed" elseif shown > 1 then string.format("grows %d%% faster", diff) else string.format("grows %d%% slower", diff)
			if not best or shown > best.m then best = { name = group.name, m = shown } end
			if not worst or shown < worst.m then worst = { name = group.name, m = shown } end
		end
		local function rich(entry)
			local c = multColor(entry.m)
			return string.format('%s <font color="#%s">x%.2f</font>', string.upper(entry.name), c:ToHex(), entry.m)
		end
		bestWorst.Text = if best then "BEST: " .. rich(best) .. "   ·   WORST: " .. rich(worst) else ""
		dnaLabel.Text = (data.dnaTokens or 0) .. (if data.dnaTokens == 1 then " DNA TOKEN" else " DNA TOKENS")
		local frame = genetics and Genetics.FrameById[genetics.frame]
		local bodyType = genetics and Genetics.BodyTypeById[genetics.bodyType] -- (prompt 68: also the starter "Standard")
		frameTitle.Text = "Frame: " .. (frame and frame.name or "-")
		frameSub.Text = bonusText(frame)
		bodyTitle.Text = "Body: " .. (bodyType and bodyType.name or "-")
		bodySub.Text = bonusText(bodyType)
		local overallGrade = next(grades) and Genetics.GetOverallGrade(grades) or "B"
		Kit.SetGrade(overallBadge, overallGrade)
		overallText.Text = "Overall: " .. (OVERALL_WORD[overallGrade] or "")
	end
end

------------------------------------------------------------------------
-- Open / close
------------------------------------------------------------------------
modal.prewarm = function() refreshScreen() end -- (loading screen warm-up, Kit.PrewarmAll)

-- (10 Dec, MASTER step 2, owner: "Physique shows grey mannequins, not my avatar"; founder: no ViewportFrame in GYM ARC UI,
-- "laggy and no good lighting") the window shows YOUR REAL character: the camera swings to a front 3/4 view of you (like the
-- TRY ON camera), the window slides to the right so you stand on the left, no dim / blur over you; the drawn grey figure
-- hides. Everything comes back on close. Not while on a machine (the lift camera owns it) or in a cutscene.
local showcase = nil
local function startShowcase()
	if showcase then return end
	local camera = workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not root or player:GetAttribute("OnMachine") == true or camera.CameraType == Enum.CameraType.Scriptable then return end
	local RunService = game:GetService("RunService")
	local size = character:GetExtentsSize()
	local facing = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	facing = if facing.Magnitude > 0.1 then facing.Unit else Vector3.new(0, 0, -1)
	-- front 3/4: 35 degrees off straight-on, toward the body's right side
	local dir = (CFrame.fromAxisAngle(Vector3.yAxis, math.rad(35)) * facing)
	local distance = math.max(size.Y, size.X) * 1.05 + 4
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local function clear(from: Vector3, to: Vector3): Vector3
		local hit = workspace:Raycast(from, to - from, params)
		return if hit then hit.Position + (from - to).Unit * 0.6 else to
	end
	showcase = { type = camera.CameraType, cframe = camera.CFrame, fov = camera.FieldOfView, figure = figure.Visible,
		anchor = modal.group.AnchorPoint, position = modal.group.Position }
	figure.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	modal.group.AnchorPoint = Vector2.new(1, 0.5)
	modal.group.Position = UDim2.new(1, -16, 0.5, 8)
	local function view(): CFrame?
		local r = character.Parent and character:FindFirstChild("HumanoidRootPart")
		if not r then return nil end
		local target = r.Position + Vector3.new(0, size.Y * 0.08, 0)
		local eye = clear(target, target + dir * distance + Vector3.new(0, size.Y * 0.05, 0))
		local look = CFrame.lookAt(eye, target)
		-- aimed a little to the right of you, so you stand in the left part of the screen, clear of the window
		local aim = target + look.RightVector * (eye - target).Magnitude * 0.42
		return CFrame.lookAt(eye, aim)
	end
	local first = view()
	if first then
		if Theme.ReducedMotion and Theme.ReducedMotion() then
			camera.CFrame = first
		else
			game:GetService("TweenService"):Create(camera, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = first }):Play()
		end
	end
	local started = os.clock()
	showcase.conn = RunService.RenderStepped:Connect(function()
		-- no dim, no blur over the body (the window's backdrop stays tappable to close)
		local backdrop = modal.gui:FindFirstChild("Backdrop")
		if backdrop and backdrop:IsA("GuiObject") then backdrop.BackgroundTransparency = 1 end
		local vignette = modal.root:FindFirstChild("Vignette")
		if vignette and vignette:IsA("CanvasGroup") then vignette.GroupTransparency = 1 end
		local blur = game:GetService("Lighting"):FindFirstChild("ModalBlur")
		if blur then blur.Size = 0 end
		if os.clock() - started > 0.45 then
			local cf = view()
			if cf then camera.CFrame = cf end
		end
	end)
end
local function stopShowcase()
	local s = showcase
	if not s then return end
	showcase = nil
	if s.conn then s.conn:Disconnect() end
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = if s.type == Enum.CameraType.Scriptable then Enum.CameraType.Custom else s.type
		camera.FieldOfView = s.fov
	end
	figure.Visible = s.figure
	modal.group.AnchorPoint, modal.group.Position = s.anchor, s.position
end
player:GetAttributeChangedSignal("OnMachine"):Connect(function() if player:GetAttribute("OnMachine") == true then stopShowcase() end end)

local function closeMuscles()
	if modal.isOpen() then modal.close() end
end
if require(Config.GlowUI).On("MyBody") then
	glowBody = require(Shared.UI.GlowBody).Attach({ modal = modal, pages = pages,
		currentTab = function() return currentTab end,
		pickTab = function(id)
			if currentTab ~= id then Audio.PlayUI("TabTick") end
			UIBus.OpenStats:Fire(id)
		end,
		train = function(group)
			Audio.PlayUI("Click")
			closeMuscles()
			UIBus.GoTrain(group)
		end,
		grow = function()
			if GrowthSpurts.IsMaxed(ClientData.Get().growthSpurts) then return end
			closeMuscles()
			require(Shared.VFX.GrowthFX).Play({ onGrow = function() Remotes.PlayerAction:FireServer("GrowthSpurt") end })
		end })
end
local function openTab(tab: string?)
	if UIBus.MenuOpen then return end
	if tab == "Genetics" or tab == "Genes" then -- (15 Dec: the GENES tab is gone; the GENETICS screen)
		if modal.isOpen() then modal.close() end
		UIBus.OpenGenetics:Fire()
		return
	end
	if currentTab == "Genetics" then currentTab = "Muscles" end
	tab = if tab and pages[tab] then tab else currentTab
	tab = Kit.OpenTab("Physique", { "Muscles", "Glow", "Lifts" }, tab) -- (prompt 39b: never a locked tab)
	modal.selectTab(tab)
	currentTab = tab
	for name, page in pairs(pages) do page.Visible = name == tab end
	if not modal.isOpen() then
		UIBus.PanelOpened("Muscles") -- (side panels close behind the window)
		musclesOpen = true
		musclesTile:SetActive(true)
		musclesTile:SetDot(false)
		statsButton:SetDot(false)
		modal.open()
		Audio.PlayUI("Whoosh")
		UIBus.MusclesVisible:Fire(true)
		if modal.isOpen() then
			if glowBody then glowBody.open() else startShowcase() end
		end
	end
	if glowBody then glowBody.tab(tab) end
	refreshScreen()
end
modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	-- (the X, the backdrop and Esc close the window inside Kit.Modal)
	if not modal.isOpen() then stopShowcase() end
	-- (look E) a window that waited for the end of a lift opens inside Kit.Modal, not through openTab
	if glowBody and modal.isOpen() and glowBody.open() then glowBody.tab(currentTab) refreshScreen() end
	if glowBody and not modal.isOpen() then glowBody.close() end
	if not modal.isOpen() and musclesOpen then
		musclesOpen = false
		musclesTile:SetActive(false)
		UIBus.MusclesVisible:Fire(false)
	end
end)

spurtButton.Activated:Connect(function()
	if GrowthSpurts.IsMaxed(ClientData.Get().growthSpurts) then return end
	closeMuscles()
	require(Shared.VFX.GrowthFX).Play({ onGrow = function() Remotes.PlayerAction:FireServer("GrowthSpurt") end })
end)
geneticsButton.Activated:Connect(function()
	closeMuscles()
	UIBus.OpenGenetics:Fire()
end)
labelsButton.Activated:Connect(function()
	Audio.PlayUI("Click")
	setLabels(not labelsOn)
end)
UIBus.RegisterPanel("Muscles", closeMuscles)
UIBus.OpenMuscles.Event:Connect(function() openTab("Muscles") end)
UIBus.OpenStats.Event:Connect(function(tab) openTab(tab or "Muscles") end)
-- Studio test hook (only in Studio, players can never trigger it): Workspace attribute TestOpenPanel = "Physique" opens the
-- window, "Stats" turns the stats labels on (the Device Emulator's clicks can miss the menu tiles)
if game:GetService("RunService"):IsStudio() then
	workspace:GetAttributeChangedSignal("TestOpenPanel"):Connect(function()
		local which = workspace:GetAttribute("TestOpenPanel")
		if which == "Physique" then openTab("Muscles") elseif which == "Genes" then openTab("Genetics") elseif which == "Stats" then setLabels(true) end
	end)
end
UIBus.GeneticsVisible.Event:Connect(function(visible)
	if visible and modal.isOpen() then closeMuscles() end
end)

musclesTile.Activated:Connect(function()
	Audio.PlayUI("Click")
	if modal.isOpen() then closeMuscles() else openTab("Muscles") end
end)
statsButton.Activated:Connect(function()
	statsButton:SetDot(false)
	Audio.PlayUI("Click")
	setLabels(not labelsOn)
end)

task.spawn(function()
	ClientData.Get()
	UIBus.WaitForMenu()
	refreshScreen()
end)

ClientData.Changed:Connect(function(path)
	local key = path[1]
	if key == "growthSpurts" or key == "muscles" or key == "genetics" or key == "machines" then
		refreshScreen() -- live while the window is open, and keeps the "ready" dot current
	end
end)

------------------------------------------------------------------------
-- Growth Spurt moment: a short line of text, a bell, a chalk burst (no pop-up window)
------------------------------------------------------------------------
local celebration = Theme.ScreenGui({ Name = "Celebration", DisplayOrder = 30, Parent = playerGui })
local function chalkBurst()
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	local attachment = New("Attachment", { Parent = rootPart })
	local emitter = New("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Color = ColorSequence.new(Colors.Chalk),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 3) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
		Lifetime = NumberRange.new(0.8, 1.4),
		Speed = NumberRange.new(4, 9),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 3,
		Rate = 0,
		Parent = attachment,
	})
	emitter:Emit(40)
	Debris:AddItem(attachment, 2)
end
local celebrationRoot = Kit.Root(celebration)
Remotes.PlayerEvent.OnClientEvent:Connect(function(kind, info)
	if kind ~= "GrowthSpurt" then return end
	closeMuscles()
	-- (28 Oct) the transformation (Shared.VFX.GrowthFX) showed the new height: no banner or toasts on top of it (owner: "so
	-- many texts")
	if require(Shared.VFX.GrowthFX).WaitDone() then
		-- (10 Dec, founder batch 3) the FLEX MOMENT right after the cutscene: camera to the front, a flex, skippable, ~2 s.
		-- It waits for the moment gate (a story call-out goes first) and is dropped if the screen stays busy.
		task.spawn(function()
			local okFlex, Flex = pcall(require, Shared.UI.FlexMoment)
			if okFlex then Flex.Play({ kind = "spurt" }) end
		end)
		return
	end
	-- the big gold line and what it gave, in the middle of the screen (clear of the toasts at the top)
	local banner = New("Frame", { Name = "GrowthSpurt", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, Spacing.XL), Size = UDim2.fromOffset(460, 76), Parent = celebrationRoot })
	Kit.Title({ Text = "Growth Spurt!", TextSize = "Title", TextColor3 = Colors.Gold, Size = UDim2.new(1, 0, 0, 50), Parent = banner })
	Kit.Title({ Text = string.format("You're now %s. Gains x%.2f forever!", GrowthSpurts.FormatHeight(info.height), info.bonus), TextSize = "Tab",
		Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 22), Parent = banner })
	-- (prompt 58) what this spurt opens, so a spurt without a new gym still feels big: "TRAINERS · ARM WRESTLING · ..."
	local unlocks = GrowthSpurts.UnlockText(info.spurts or 0)
	if unlocks then
		banner.Size = UDim2.fromOffset(460, 104)
		local line = Kit.Title({ Name = "Unlocks", Text = "NEW: " .. unlocks, TextSize = "Tab", TextColor3 = Colors.Gold,
			Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 0, 22), Parent = banner })
		Kit.Fit(line, 16, 11)
	end
	Theme.Fade(banner, true)
	Theme.Tween(banner, { Position = UDim2.fromScale(0.5, 0.5) })
	task.delay(if unlocks then 4 else 2.8, function()
		local tween = Theme.Fade(banner, false, 0.4)
		if tween then tween.Completed:Connect(function() banner:Destroy() end) else banner:Destroy() end
	end)
	Audio.Play2D("GrowthSpurt")
	chalkBurst()
	-- the free DNA token every Growth Spurt gives (Config/DNA)
	task.delay(1.2, function()
		require(Shared.UI.Notify).Toast("+1 DNA Token", "Reroll your genetics on the Genetics screen", "sparkles", Colors.Gold, "spurtdna")
	end)
	-- once per Growth Spurt, after the big line: why the % dropped (owner, 14 Oct)
	task.delay(3.4, function()
		require(Shared.UI.Notify).Show("You grew! Your muscles have more room to grow.", nil, "grewRoom")
	end)
end)
