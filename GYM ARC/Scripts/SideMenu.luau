-- The left menu (30 Nov 2026, overhaul "Toy Sports Arcade": rebuilt. It was ten small charcoal tiles with thin white line
-- icons in two columns, "an administrative dashboard" next to TDS's lobby.)
--  * ONE column of at most SideMenu.MaxColumn big tiles on the left, vertically centred. Each tile: a navy face, a bottom
--    lip in the tile's own colour, a chunky 3D toy icon (Config/HudIcons image, rendered from our Blender models:
--    vault GYM ARC/Art/HudIcons) and one upright bold word.
--  * More tiles than fit: the first MaxColumn - 1 (by Config/HudIcons order; a NEW tile or one a guide points at comes
--    first) stay in the column and the last tile is MENU. MENU opens a drawer beside the column with the other tiles in a
--    grid and the footer rows (INVITE, FREE, PLUS, CODES ...) under them. A tap outside, on a drawer tile, a window opening
--    or getting on a machine closes it. MENU carries the red "!" when a tile inside has one.
--  * No "<" fold tab any more (one less control on screen): the menu still steps aside by itself on a machine and while a
--    window is open (the WindowOpen attribute, Kit.Modal). The saved menuCollapsed setting is ignored.
--  * Locked tiles are hidden and pop in when they unlock (SideMenu.HideLocked).
-- The api is unchanged. SideMenu.Add returns { button, SetActive(on), SetDot(on), SetBadge(n), SetText, SetShown(on), Activated }.
--   SideMenu.SetLocked(id, locked, onLockedTap) / SideMenu.SetNew(id, on, onTapped) / SideMenu.Button(id) / SideMenu.SetDot(id, on)
--   SideMenu.AddFooter(frame, height, order) / SideMenu.SetHidden(on) / SideMenu.SetTraining(on) / SideMenu.Right() / .Bottom()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Pieces = require(script.Parent.Pieces)
local UIBus = require(script.Parent.UIBus)
local Layout = require(script.Parent.Layout)
local UIFonts = require(script.Parent.UIFonts)
local Icons = require(script.Parent.Icons)
local HudIcons = require(script.Parent.Parent.Config.HudIcons)
local Features = require(script.Parent.Parent.Config.Features)
local New, Colors = Theme.New, Theme.Colors

local SideMenu = {}

SideMenu.HideLocked = true
SideMenu.TileSize = 52
SideMenu.Gap = 5
SideMenu.Left = 12
SideMenu.Top = 52       -- never higher than this: under Roblox's top bar (set from Kit.UnderTopbar)
SideMenu.BottomRoom = 12
SideMenu.Lip = 4
SideMenu.NavScale = 0.9 -- the whole nav is drawn at this share, but a tile is never under MinTapPx screen px
SideMenu.MinTapPx = 44
SideMenu.MaxColumn = 5  -- tiles in the column, the MENU tile included
SideMenu.DrawerColumns = 2 -- (review r3: a deliberate 2 x 2, not 3 + 1)
SideMenu.DrawerHead = 20  -- the drawer's title row
SideMenu.DrawerPad = 10
SideMenu.Arrow = Vector2.new(0, 0) -- (the fold tab is gone; kept for scripts that read it)
SideMenu.Shape = { Gap = 5 / 52, Corner = 9 / 52, Icon = 0.74, IconTop = -0.05, Label = 0.2, LabelBottom = 0.05 }

-- the overhaul bible's colours
local NAVY = Color3.fromHex("#142239")
local NAVY_TOP = Color3.fromHex("#2A4163")
local FACE = Color3.fromHex("#223653")
local EDGE = Color3.fromHex("#3C5474")
local DEPTH = Color3.fromHex("#0C1424")
local INK = Color3.fromHex("#0A1322")
local WHITE = Color3.fromHex("#F5F7FC")
local RED = Color3.fromHex("#F04444")
local YELLOW = Color3.fromHex("#FFCA42")
local LOCK_GREY = Color3.fromHex("#7C8AA3")
local LABEL_FONT = UIFonts.Label or Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local changed = Instance.new("BindableEvent")
SideMenu.Changed = changed.Event -- fires when the menu's size or position changes

local gui, root, bar, drawer, drawerBody, shield
local entries = {}
local menuEntry = nil
local training = false
local hiddenAll = false
local windowOpen = false -- a window (Kit.Modal) is open
local drawerOpen = false
local gridTop = SideMenu.Top
local navScaler: UIScale? = nil
local popUntil = 0

local function screenScale(): number
	local phone = if game:GetService("RunService"):IsStudio() then workspace:GetAttribute("TestPhoneSize") else nil
	if typeof(phone) == "Vector2" and phone.X > 100 and phone.Y > 100 then return Kit.ScaleFor(phone) end
	return Kit.Scale()
end
local function navScale(): number
	local onScreen = SideMenu.TileSize * screenScale()
	return math.clamp(math.max(SideMenu.NavScale, SideMenu.MinTapPx / onScreen), SideMenu.NavScale, 1)
end

local function folded()
	return training or windowOpen
end

-- the tiles to show, split into the column and the drawer
local footers = {}
local function anyFooter(): boolean
	for _, f in ipairs(footers) do if f.frame.Visible then return true end end
	return false
end
local function split()
	local list = {}
	for _, entry in ipairs(entries) do
		if not entry.hidden and not entry.placeholder and not (SideMenu.HideLocked and entry.locked) then table.insert(list, entry) end
	end
	local function byOrder(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.id < b.id
	end
	if #list <= SideMenu.MaxColumn and not anyFooter() then
		table.sort(list, byOrder)
		return list, {}
	end
	-- a NEW tile and one a guide points at stay in the column
	table.sort(list, function(a, b)
		local pa, pb = (a.isNew or a.pinned) and 0 or 1, (b.isNew or b.pinned) and 0 or 1
		if pa ~= pb then return pa < pb end
		return byOrder(a, b)
	end)
	local column, rest = {}, {}
	for i, entry in ipairs(list) do
		table.insert(if i <= SideMenu.MaxColumn - 1 then column else rest, entry)
	end
	table.sort(column, byOrder)
	table.sort(rest, byOrder)
	return column, rest
end

local relayout
local function setDrawer(open: boolean)
	if drawerOpen == open then return end
	drawerOpen = open
	if relayout then relayout() end
end

local function layout(animate: boolean?)
	if not bar or not menuEntry then return end
	local column, rest = split()
	local size, gap = SideMenu.TileSize, SideMenu.Gap
	local s = navScale()
	if navScaler then Layout.Set(navScaler, "Scale", s) end
	local needMenu = #rest > 0 or anyFooter()
	for _, entry in ipairs(entries) do
		entry.inDrawer = false
		if entry.hidden or entry.placeholder or (SideMenu.HideLocked and entry.locked) then entry.button.Visible = false end
	end
	-- the column
	local row = 0
	for _, entry in ipairs(column) do
		if entry.button.Parent ~= bar then entry.button.Parent = bar end
		Layout.Set(entry.button, "Position", UDim2.fromOffset(0, row * (size + gap)))
		entry.button.Visible = true
		row += 1
	end
	menuEntry.button.Visible = needMenu
	if needMenu then
		Layout.Set(menuEntry.button, "Position", UDim2.fromOffset(0, row * (size + gap)))
		row += 1
	end
	local barH = math.max(size, row * size + (row - 1) * gap)
	Layout.Set(bar, "Size", UDim2.fromOffset(size, barH))
	local isFolded = folded()
	if isFolded or hiddenAll or not needMenu then drawerOpen = false end
	local screenH = root.AbsoluteSize.Y / Kit.Scale()
	gridTop = (screenH - barH * s) / 2
	local barPos = UDim2.new(0, isFolded and (-size * s - SideMenu.Left - 4) or SideMenu.Left, 0.5, 0)
	bar.Visible = not hiddenAll
	if animate then
		Theme.Tween(bar, { Position = barPos }, 0.25)
	else
		Layout.Set(bar, "Position", barPos)
	end
	-- the drawer: the other tiles in a grid, the footer rows under them
	local cols = SideMenu.DrawerColumns
	local gridW = cols * size + (cols - 1) * gap
	for index, entry in ipairs(rest) do
		entry.inDrawer = true
		if entry.button.Parent ~= drawerBody then entry.button.Parent = drawerBody end
		Layout.Set(entry.button, "Position", UDim2.fromOffset(((index - 1) % cols) * (size + gap), ((index - 1) // cols) * (size + gap)))
		entry.button.Visible = true
	end
	local rowsD = math.ceil(#rest / cols)
	local bodyH = if rowsD > 0 then rowsD * size + (rowsD - 1) * gap else 0
	for _, f in ipairs(footers) do
		if f.frame.Visible and f.frame.Parent == drawerBody then
			if bodyH > 0 then bodyH += gap end
			Layout.Set(f.frame, "Position", UDim2.fromOffset(0, bodyH))
			Layout.Set(f.frame, "Size", UDim2.fromOffset(gridW, f.height))
			bodyH += f.height
		end
	end
	local pad = SideMenu.DrawerPad
	Layout.Set(drawerBody, "Size", UDim2.fromOffset(gridW, bodyH))
	Layout.Set(drawer, "Size", UDim2.fromOffset(gridW + 2 * pad, bodyH + 2 * pad + SideMenu.DrawerHead + SideMenu.Lip))
	-- beside the column, its bottom level with the column's (never off the top of the screen)
	local drawerX = SideMenu.Left + size * s + 10
	Layout.Set(drawer, "Position", UDim2.new(0, drawerX, 0.5, barH * s / 2))
	-- (the drawer's one UIScale is the nav's share; opening pops it up from a little smaller)
	local show = drawerOpen and not hiddenAll
	local pop = drawer:FindFirstChild("Pop") :: UIScale
	if show and not drawer.Visible then
		drawer.Visible = true
		pop.Scale = 0.9 * s
		popUntil = os.clock() + 0.2
		Theme.Tween(pop, { Scale = s }, 0.16, Enum.EasingStyle.Back)
	elseif not show then
		drawer.Visible = false
	elseif os.clock() > popUntil then
		Layout.Set(pop, "Scale", s)
	end
	shield.Visible = show
	-- MENU: the "!" when a tile inside has one, lit while the drawer or one of its panels is open
	local inside, activeInside = false, false
	for _, entry in ipairs(rest) do
		if entry.count > 0 or entry.dot or entry.isNew then inside = true end
		if entry.active then activeInside = true end
	end
	-- (review r3) a footer row that is a reward waiting (ROLL READY: its MenuAlert attribute) lights MENU's dot too
	for _, f in ipairs(footers) do
		if f.frame.Visible and f.frame:GetAttribute("MenuAlert") then inside = true end
	end
	menuEntry.dot = inside
	menuEntry.active = drawerOpen or activeInside
	menuEntry.paintBadge()
	changed:Fire()
end

function relayout() layout(false) end

-- One tile: a navy face on a lip in the tile's own colour, a 3D toy icon, one upright bold word. The lit tile (its panel
-- is open) gets its colour as the outline. One badge inside the top-right corner: NEW (yellow tag) > "!" (red).
local function makeTile(id, labelText, iconFactory, cfg, parent)
	local size = SideMenu.TileSize
	local shape = SideMenu.Shape
	local accent = cfg.accent or HudIcons.DefaultAccent
	local radius = math.floor(size * shape.Corner + 0.5)
	local button = New("TextButton", { Name = id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size), Parent = parent })
	New("Frame", { Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = DEPTH, Parent = button }, { -- (review r2: no coloured strips; the icons carry the colour)
		New("UICorner", { CornerRadius = UDim.new(0, radius) }),
		New("UIStroke", { Color = INK, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local border = New("UIStroke", { Name = "Outline", Color = EDGE, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local face = New("Frame", { Name = "Face", Size = UDim2.new(1, 0, 1, -SideMenu.Lip), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = button }, {
		New("UICorner", { CornerRadius = UDim.new(0, radius) }),
		border,
		New("UIGradient", { Name = "Fill", Rotation = 90, Color = ColorSequence.new(NAVY_TOP, FACE) }),
	})
	local shade = New("Frame", { Name = "LockShade", BackgroundColor3 = INK, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 3, Parent = face }, { New("UICorner", { CornerRadius = UDim.new(0, radius) }) })
	local content = New("Frame", { Name = "Content", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4, Parent = face })
	local grow = New("UIScale", { Parent = content })
	local iconSize = math.floor(size * shape.Icon)
	local iconTop = math.floor(size * shape.IconTop + 0.5)
	local iconSlot = New("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, iconTop),
		Size = UDim2.fromOffset(iconSize, iconSize), BackgroundTransparency = 1, ZIndex = 4, Parent = content })
	if cfg.image and cfg.image ~= "" then
		New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = cfg.image, ScaleType = Enum.ScaleType.Fit, ZIndex = 4, Parent = iconSlot })
	elseif cfg.uiIcon then
		Pieces.Icon(cfg.uiIcon, WHITE, { Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = iconSlot }):SetAttribute("KeepColor", true)
	elseif cfg.icon and (Icons :: any)[cfg.icon] then
		local icon = (Icons :: any)[cfg.icon](WHITE)
		icon.Parent = iconSlot
	elseif iconFactory then
		local icon = iconFactory(WHITE)
		icon.Parent = iconSlot
	end
	local padlock = Pieces.Icon("lock", LOCK_GREY, { Name = "Padlock", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, iconTop + 4),
		Size = UDim2.fromOffset(iconSize - 8, iconSize - 8), Visible = false, ZIndex = 4, Parent = content })
	padlock:SetAttribute("KeepColor", true)
	local label = New("TextLabel", { Name = "Label", BackgroundTransparency = 1, Text = string.upper(cfg.label or labelText), FontFace = LABEL_FONT, TextSize = 10,
		TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -math.floor(size * shape.LabelBottom + 0.5)),
		Size = UDim2.new(1, -6, 0, math.floor(size * shape.Label + 0.5)), ZIndex = 4, Parent = content })
	-- (the tile word fits under its icon: an exception to the 13 px minimum, as before)
	label:SetAttribute("AllowSmall", true)
	Kit.Fit(label, 10, 8)
	local newTag = New("Frame", { Name = "NewTag", BackgroundColor3 = YELLOW, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3),
		Size = UDim2.fromOffset(28, 13), Visible = false, ZIndex = 6, Parent = face }, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		New("UIStroke", { Color = INK, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	New("TextLabel", { BackgroundTransparency = 1, Text = "NEW", FontFace = LABEL_FONT, TextSize = 8, TextColor3 = INK, Size = UDim2.fromScale(1, 1),
		ZIndex = 7, Parent = newTag })
	local badge = New("Frame", { Name = "Badge", BackgroundColor3 = RED, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -4),
		Size = UDim2.fromOffset(17, 17), Visible = false, ZIndex = 6, Parent = face }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = INK, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	New("TextLabel", { Name = "Bang", BackgroundTransparency = 1, Text = "!", FontFace = LABEL_FONT, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1),
		ZIndex = 7, Parent = badge })
	local badgeScale = New("UIScale", { Parent = badge })

	local entry = { id = id, order = cfg.order or 50, button = button, label = label, count = 0, dot = false, active = false, hover = false,
		face = face, border = border, isNew = false, locked = false, inDrawer = false }
	function entry.paint()
		local lit = not entry.locked and entry.active
		Theme.Tween(face, { BackgroundColor3 = (lit or entry.hover) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(226, 232, 244) }, 0.15)
		Theme.Tween(border, { Color = if lit then accent:Lerp(Color3.new(1, 1, 1), 0.25) else EDGE, Thickness = if lit then 2.5 else 1.5 }, 0.15)
		Theme.Tween(grow, { Scale = entry.hover and 1.07 or 1 }, 0.22, Theme.Motion.Bounce)
	end
	function entry.paintLock()
		shade.BackgroundTransparency = if entry.locked then 0.45 else 1
		iconSlot.Visible = not entry.locked
		padlock.Visible = entry.locked
		label.TextColor3 = if entry.locked then LOCK_GREY else WHITE
		entry.paint()
	end
	function entry.paintBadge()
		-- one badge: NEW > "!" (none while locked, none in the calm start: UIBus.InQuietStart)
		local calm = UIBus.InQuietStart()
		newTag.Visible = entry.isNew and not entry.locked and not calm
		badge.Visible = not entry.locked and not entry.isNew and (entry.count > 0 or entry.dot) and not calm
		entry.paint()
	end
	-- the "!" breathes gently (a drawer tile is re-parented, never destroyed, so the loop runs for the session)
	task.spawn(function()
		while true do
			if badge.Visible then badgeScale.Scale = 1 + 0.08 * math.sin(os.clock() * 4) end
			task.wait(0.05)
		end
	end)
	-- press: the face sinks onto its lip; letting go springs back
	Theme.BindPress(button)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Theme.Tween(face, { Position = UDim2.fromOffset(0, 3) }, 0.06)
		end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Theme.Tween(face, { Position = UDim2.fromOffset(0, 0) }, 0.2, Theme.Motion.Bounce)
		end
	end)
	button.MouseEnter:Connect(function() entry.hover = true; entry.paint() end)
	button.MouseLeave:Connect(function() entry.hover = false; entry.paint() end)
	entry.paint()
	return entry
end

local function ensure()
	if bar then return bar end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = Theme.ScreenGui({ Name = "MainHud", DisplayOrder = 4, Parent = playerGui })
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	root = Kit.Root(gui)
	-- a tap anywhere else closes the drawer
	shield = New("TextButton", { Name = "DrawerShield", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		Visible = false, ZIndex = 1, Parent = root })
	shield.Activated:Connect(function() setDrawer(false) end)
	bar = New("Frame", { Name = "MenuBar", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), ZIndex = 2, Parent = root })
	navScaler = New("UIScale", { Name = "NavScale", Scale = SideMenu.NavScale, Parent = bar })
	-- the drawer: one navy panel with a darker lip
	drawer = New("Frame", { Name = "Drawer", BackgroundColor3 = INK, AnchorPoint = Vector2.new(0, 1), Visible = false, ZIndex = 3, Parent = root }, {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIScale", { Name = "Pop", Scale = 1 }),
	})
	local scaleHolder = New("Frame", { Name = "Panel", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 1, -SideMenu.Lip), ZIndex = 3, Parent = drawer }, {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIStroke", { Color = INK, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#1C3050"), NAVY) }),
	})
	-- (a panel swallows taps, so one between the tiles doesn't reach the shield and close the drawer)
	New("TextButton", { Name = "Swallow", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = scaleHolder })
	New("TextLabel", { Name = "Title", BackgroundTransparency = 1, Text = "GYM MENU", FontFace = UIFonts.Section or LABEL_FONT, TextSize = 13, TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(SideMenu.DrawerPad + 1, SideMenu.DrawerPad - 3), Size = UDim2.new(1, -2 * SideMenu.DrawerPad, 0, 16),
		ZIndex = 4, Parent = scaleHolder })
	drawerBody = New("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(SideMenu.DrawerPad, SideMenu.DrawerPad + SideMenu.DrawerHead), ZIndex = 4, Parent = scaleHolder })
	-- an invite or a reward card taking the top of the screen closes the drawer (one cluster at a time)
	UIBus.TopCardShown.Event:Connect(function() setDrawer(false) end)
	-- MENU: opens the drawer
	menuEntry = makeTile("Menu", "Menu", nil, HudIcons.Menu or { label = "Menu", accent = Color3.fromHex("#5C7399") }, bar)
	menuEntry.button.Visible = false
	menuEntry.button.Activated:Connect(function() setDrawer(not drawerOpen) end)
	Layout.OnViewport(relayout)
	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal("WindowOpen"):Connect(function()
		local open = player:GetAttribute("WindowOpen") == true
		if open ~= windowOpen then
			windowOpen = open
			layout(true)
		end
	end)
	Kit.OnTopbar(function()
		SideMenu.Top = Kit.UnderTopbar(root)
		layout()
	end)
	Kit.OnScale(function() Layout.Dirty(relayout) end)
	return bar
end

-- a row in the drawer, under its tiles, as wide as them (INVITE, FREE 1,000, PLUS, CODES, ADMIN ...), lower order first
function SideMenu.AddFooter(frame: GuiObject, height: number, order: number?)
	ensure()
	frame.Parent = drawerBody
	table.insert(footers, { frame = frame, height = height, order = order or 1, rotate = SideMenu.RotatingFooters[order or 1] == true })
	table.sort(footers, function(a, b) return a.order < b.order end)
	frame:GetPropertyChangedSignal("Visible"):Connect(function() Layout.Dirty(relayout) end)
	layout()
	return frame
end

-- the offer rows (INVITE 5, FREE 7, PLUS 8) take turns in ONE slot: each row's own Visible says it wants to show; the
-- one on screen changes every RotateSeconds. A row taking a break is unparented, so its script can still change it.
SideMenu.RotatingFooters = { [5] = true, [7] = true, [8] = true }
SideMenu.RotateSeconds = 10
task.spawn(function()
	local turn = 0
	while true do
		local wanting = {}
		for _, f in ipairs(footers) do
			if f.rotate and f.frame.Visible then table.insert(wanting, f) end
		end
		turn += 1
		local pick = wanting[(turn - 1) % math.max(#wanting, 1) + 1]
		for _, f in ipairs(footers) do
			if f.rotate then
				local want = (f == pick) or not f.frame.Visible
				local parent = if want then drawerBody else nil
				if f.frame.Parent ~= parent then f.frame.Parent = parent end
			end
		end
		if bar then Layout.Dirty(relayout) end
		task.wait(SideMenu.RotateSeconds)
	end
end)

function SideMenu.Column()
	return ensure()
end

-- Screen px of the menu's right edge, for panels that open beside it.
function SideMenu.Right()
	ensure()
	local s = Kit.Scale()
	if folded() then return math.floor(SideMenu.Left * s) end
	return math.floor((SideMenu.Left + (SideMenu.TileSize + SideMenu.Gap) * navScale()) * s)
end

function SideMenu.VisibleRight()
	ensure()
	if hiddenAll then return 0 end
	return SideMenu.Right()
end

-- Screen px (from the top of the safe area) of the column's bottom edge.
function SideMenu.Bottom()
	ensure()
	return math.floor((gridTop + bar.Size.Y.Offset * navScale()) * Kit.Scale())
end

function SideMenu.Add(id, labelText, iconFactory, _order)
	ensure()
	local cfg = HudIcons.Tiles[id]
	local activated = Instance.new("BindableEvent")
	local entry
	if cfg then
		entry = makeTile(id, labelText, iconFactory, cfg, bar)
		if id == "Wardrobe" and not Features.Wardrobe then entry.hidden = true end
		entry.button.Activated:Connect(function()
			-- a locked tile: a shake and the "locked" toast instead
			if entry.locked then
				local face = entry.face
				task.spawn(function()
					for _, dx in ipairs({ -5, 5, -4, 4, -2, 2, 0 }) do
						face.Position = UDim2.fromOffset(dx, 0)
						task.wait(0.035)
					end
				end)
				if entry.onLockedTap then entry.onLockedTap() end
				return
			end
			if entry.isNew then
				SideMenu.SetNew(id, false)
				if entry.onNewTapped then entry.onNewTapped() end
			end
			if entry.inDrawer then setDrawer(false) end
			activated:Fire()
		end)
	else
		local button = New("TextButton", { Name = id, Text = "", Visible = false, Parent = bar })
		entry = { id = id, order = 99, button = button, placeholder = true, count = 0, dot = false,
			paint = function() end, paintBadge = function() end }
	end
	table.insert(entries, entry)
	local api = { button = entry.button, Activated = activated.Event }
	function api.SetActive(_, on)
		entry.active = on
		entry.paint()
		Layout.Dirty(relayout)
	end
	function api.SetDot(_, on)
		entry.dot = on and true or false
		entry.paintBadge()
		Layout.Dirty(relayout)
	end
	function api.SetBadge(_, count)
		entry.count = tonumber(count) or 0
		entry.paintBadge()
		Layout.Dirty(relayout)
	end
	function api.SetText() end -- (tiles keep their labels from Config/HudIcons)
	-- a tile that only shows sometimes (the Shop while nothing is for sale); never shows a switched-off feature
	function api.SetShown(_, on)
		entry.hidden = not on or (id == "Wardrobe" and not Features.Wardrobe)
		layout()
	end
	layout()
	return api
end

local function entryOf(id)
	for _, entry in ipairs(entries) do
		if entry.id == id and not entry.placeholder then return entry end
	end
	return nil
end

-- the red "!" of a tile by its id (the same as its api's SetDot), for a screen that doesn't own the tile
function SideMenu.SetDot(id, on: boolean)
	local entry = entryOf(id)
	if not entry then return end
	local want = on and true or false
	if entry.dot == want then return end
	entry.dot = want
	entry.paintBadge()
	Layout.Dirty(relayout)
end

-- the tile's button, for a guide that points at it: that tile then stays in the column (never inside the drawer)
function SideMenu.Button(id): GuiObject?
	local entry = entryOf(id)
	if entry and not entry.pinned then
		entry.pinned = true
		Layout.Dirty(relayout)
	end
	return entry and entry.button
end

function SideMenu.SetLocked(id, locked: boolean, onLockedTap)
	local entry = entryOf(id)
	if not entry then return end
	entry.onLockedTap = onLockedTap
	local wasLocked = entry.locked == true
	if wasLocked == locked then return end
	entry.locked = locked
	entry.paintLock()
	entry.paintBadge()
	if SideMenu.HideLocked then layout() end
	if wasLocked and not locked then
		-- the padlock breaks open: the tile pops
		local scale = entry.face:FindFirstChildOfClass("UIScale") or New("UIScale", { Parent = entry.face })
		scale.Scale = 1.15
		Theme.Tween(scale, { Scale = 1 }, 0.35, Theme.Motion.Bounce)
	end
end

-- the yellow NEW tag inside the top-right corner until the tile is tapped once (not while it's locked)
function SideMenu.SetNew(id, on: boolean, onTapped)
	local entry = entryOf(id)
	if not entry then return end
	if onTapped then entry.onNewTapped = onTapped end
	if entry.isNew == on then return end
	entry.isNew = on
	entry.paintBadge()
	layout()
end

-- SetHidden(true) hides the whole menu (a screen that needs the full width, like Genetics).
function SideMenu.SetHidden(on)
	ensure()
	hiddenAll = on
	layout()
end

-- SetTraining(true): on a machine the open menus close and the tiles step aside; they come back when you leave.
function SideMenu.SetTraining(on)
	ensure()
	if training == on then return end
	training = on
	if on then UIBus.CloseAllPanels() end
	layout(true)
end

function SideMenu.IsTraining()
	return training
end

function SideMenu.IsHidden()
	return hiddenAll
end

function SideMenu.IsCollapsed()
	return folded()
end

function SideMenu.IsCompact()
	return false
end

-- the badges come back when the calm start ends (Growth Spurt 2)
task.spawn(function()
	local was = nil
	while true do
		task.wait(1)
		local now = UIBus.InQuietStart()
		if now ~= was then
			was = now
			for _, entry in ipairs(entries) do if entry.paintBadge then pcall(entry.paintBadge) end end
			if bar then Layout.Dirty(relayout) end
		end
	end
end)

return SideMenu
