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
local Theme = require(script.Parent.Parent.Theme)
local Kit = require(script.Parent.Parent.Kit)
local Pieces = require(script.Parent.Parent.Pieces)
local UIBus = require(script.Parent.Parent.UIBus)
local Layout = require(script.Parent.Parent.Layout)
local UIFonts = require(script.Parent.Parent.UIFonts)
local Icons = require(script.Parent.Parent.Icons)
local HudIcons = require(script.Parent.Parent.Parent.Config.HudIcons)
local Features = require(script.Parent.Parent.Parent.Config.Features)
local New, Colors = Theme.New, Theme.Colors

local SideMenu = {}

SideMenu.HideLocked = true
SideMenu.TileSize = 70 -- (16 Dec GUI pass, both blind reviewers: tiles too small; was 52)
SideMenu.Gap = 8
SideMenu.Left = 20
SideMenu.Top = 52       -- never higher than this: under Roblox's top bar (set from Kit.UnderTopbar)
SideMenu.BottomRoom = 12
SideMenu.Lip = 4
SideMenu.NavScale = 1 -- the whole nav is drawn at this share, but a tile is never under MinTapPx screen px
SideMenu.MinTapPx = 44
SideMenu.ReserveBottom = 0 -- (10 Dec) while seated: room kept under the column for the machine's card (units)
SideMenu.MaxColumn = 4  -- tiles in the column, the MENU tile included
SideMenu.ColumnIds = { Store = true, Inventory = true, Muscles = true } -- (10 Dec, owner: MUSCLES takes STATS' side slot; STATS lives in the MENU drawer) -- (8 Dec) the only tiles ever in the column (Config/HudIcons order 1-4)
SideMenu.DrawerColumns = 2 -- (review r3: a deliberate 2 x 2, not 3 + 1)
SideMenu.DrawerHead = 20  -- the drawer's title row
SideMenu.DrawerPad = 10
SideMenu.Arrow = Vector2.new(0, 0) -- (the fold tab is gone; kept for scripts that read it)
SideMenu.Shape = { Gap = 5 / 52, Corner = 10 / 52, Icon = 0.7, IconTop = 0.03, Label = 0.24, LabelBottom = 0.07 } -- (16 Dec GUI pass: icon and word INSIDE the HUD plate; was Icon 1.0 / IconTop -0.18 / Label 0.27 / LabelBottom -0.03, the TDS break-out) -- (30 Nov, TDS: the icon breaks out of the top, the word sits across the bottom edge)

-- the overhaul bible's colours
local NAVY = Color3.fromHex("#1B1B1E")
local NAVY_TOP = Color3.fromHex("#333338")
local FACE = Color3.fromHex("#2A2A2E")
local EDGE = Color3.fromHex("#424248")
local DEPTH = Color3.fromHex("#101012")
local INK = Color3.fromHex("#0F0F11")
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
local UserInputService = game:GetService("UserInputService")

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
	-- (10 Dec, owner: keep the side buttons while seated, like Power Lifters) lifting no longer folds the column; a window still does
	return windowOpen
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
	-- (8 Dec, owner: "after the tutorial, my side buttons are trainers, items, genetics, poses and the shop, stats, muscles,
	-- crew are in menu") the column is FIXED: SHOP, TRAINERS, ITEMS, STATS (SideMenu.ColumnIds), then MENU. A NEW tile or one
	-- a guide points at no longer jumps into the column (that pushed SHOP and STATS into the drawer when GENETICS and POSES
	-- unlocked); every other tile lives in the drawer. A hidden / locked column tile leaves its slot empty (the others keep
	-- their order); when it shows again it goes back into its own slot.
	local column, rest = {}, {}
	for _, entry in ipairs(list) do
		local pinned = SideMenu.ColumnIds[entry.id]
		table.insert(if pinned then column else rest, entry)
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
	local viewport = root.AbsoluteSize
	local compact = math.min(viewport.X, viewport.Y) <= Kit.PhoneShort
		or UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local column, rest = split()
	local size, gap = SideMenu.TileSize, SideMenu.Gap
	local s = navScale()
	if navScaler then Layout.Set(navScaler, "Scale", s) end
	local needMenu = #rest > 0 or anyFooter()
	for _, entry in ipairs(entries) do
		entry.inDrawer = false
		if entry.hidden or entry.placeholder or (SideMenu.HideLocked and entry.locked) then entry.button.Visible = false end
	end
	-- On compact screens the drawer takes the fourth slot and holds Trainers.
	for _, entry in ipairs(column) do
		if entry.button.Parent ~= bar then entry.button.Parent = bar end
		entry.button.Visible = true
	end
	local tiles = table.clone(column)
	menuEntry.button.Visible = needMenu
	if needMenu then table.insert(tiles, menuEntry) end
	local cols = if compact then 2 else 1 -- (22 Dec, GUI redo round 2: 2 x 2 on a phone, clear of the thumbstick)
	local colGap = gap
	for i, entry in ipairs(tiles) do
		Layout.Set(entry.button, "Position", UDim2.fromOffset(((i - 1) % cols) * (size + colGap), ((i - 1) // cols) * (size + gap)))
	end
	local rows = math.max(1, math.ceil(#tiles / cols))
	local barH = rows * size + (rows - 1) * gap
	local barW = cols * size + (cols - 1) * colGap
	Layout.Set(bar, "Size", UDim2.fromOffset(barW, barH))
	local isFolded = folded()
	if isFolded or SideMenu.IsHidden() or not needMenu then drawerOpen = false end
	local rootScale = Kit.Scale()
	local screenH = viewport.Y / rootScale
	local screenW = viewport.X / rootScale
	if compact and screenW > 2 * SideMenu.Left then
		s = math.min(s, (screenW - 2 * SideMenu.Left) / barW)
	end
	local topLimit = SideMenu.Top
	local bottomLimit = screenH - SideMenu.BottomRoom
	local boostHeight = tonumber(Players.LocalPlayer:GetAttribute("BoostRowHeight")) or 0
	bottomLimit -= boostHeight
	local walkRoom = if compact then 96 else 0
	local available = math.max(0, bottomLimit - topLimit - walkRoom)
	if available > 0 then s = math.min(s, available / barH) end
	if navScaler then Layout.Set(navScaler, "Scale", s) end
	local topY = if compact then topLimit + 6 else math.clamp((screenH - barH * s) / 2, topLimit, math.max(topLimit, bottomLimit - barH * s))
	gridTop = topY
	topY += barH * s / 2
	-- (10 Dec) a badge that sticks out of a tile's right side (SHOP's DEAL tag) would sit on the next tile in the 2-wide
	-- grid: there it sits centred on its tile's top edge instead
	for _, entry in ipairs(column) do
		local tag = entry.button:FindFirstChild("DealTag")
		if tag and tag:IsA("GuiObject") then
			if tag:GetAttribute("HomeAnchor") == nil then
				tag:SetAttribute("HomeAnchor", tag.AnchorPoint)
				tag:SetAttribute("HomePos", tag.Position)
			end
			if compact then
				tag.AnchorPoint = Vector2.new(0.5, 0.5)
				tag.Position = UDim2.new(0.5, 0, 0, 2)
			else
				tag.AnchorPoint = tag:GetAttribute("HomeAnchor")
				tag.Position = tag:GetAttribute("HomePos")
			end
		end
	end
	local barPos = UDim2.new(0, isFolded and (-barW * s - SideMenu.Left - 4) or SideMenu.Left, 0, topY)
	bar.Visible = not SideMenu.IsHidden()
	if animate then
		Theme.Tween(bar, { Position = barPos }, 0.25)
	else
		Layout.Set(bar, "Position", barPos)
	end
	-- the drawer: the other tiles in a grid, the footer rows under them
	local drawerCols = SideMenu.DrawerColumns
	local gridW = drawerCols * size + (drawerCols - 1) * gap
	local scrollTop = 8
	for index, entry in ipairs(rest) do
		entry.inDrawer = true
		if entry.button.Parent ~= drawerBody then entry.button.Parent = drawerBody end
		Layout.Set(entry.button, "Position", UDim2.fromOffset(((index - 1) % drawerCols) * (size + gap), scrollTop + ((index - 1) // drawerCols) * (size + gap)))
		entry.button.Visible = true
	end
	local rowsD = math.ceil(#rest / drawerCols)
	local bodyH = scrollTop + (if rowsD > 0 then rowsD * size + (rowsD - 1) * gap else 0)
	for _, f in ipairs(footers) do
		if f.frame.Visible and f.frame.Parent == drawerBody then
			if bodyH > 0 then bodyH += gap end
			Layout.Set(f.frame, "Position", UDim2.fromOffset(0, bodyH))
			Layout.Set(f.frame, "Size", UDim2.fromOffset(gridW, f.height))
			bodyH += f.height
		end
	end
	local pad = SideMenu.DrawerPad
	local chrome = 2 * pad + SideMenu.DrawerHead + SideMenu.Lip
	local preferredTop = if compact then gridTop else topY + barH * s / 2 - (bodyH + chrome) * s
	local drawerTop = math.max(topLimit, preferredTop)
	local drawerBottom = if compact then math.min(bottomLimit, screenH - 58) else bottomLimit
	local maxBody = math.max(0, math.floor((drawerBottom - drawerTop) / math.max(0.01, s) - chrome))
	local bodyView = math.min(bodyH, maxBody)
	Layout.Set(drawerBody, "CanvasSize", UDim2.fromOffset(0, bodyH))
	Layout.Set(drawerBody, "Size", UDim2.fromOffset(gridW + 5, bodyView))
	Layout.Set(drawerBody, "ScrollingEnabled", bodyH > bodyView)
	Layout.Set(drawer, "Size", UDim2.fromOffset(gridW + 2 * pad + 5, bodyView + chrome))
	local drawerX = SideMenu.Left + barW * s + 10
	Layout.Set(drawer, "Position", UDim2.new(0, drawerX, 0, drawerTop))
	-- (the drawer's one UIScale is the nav's share; opening pops it up from a little smaller)
	local show = drawerOpen and not SideMenu.IsHidden()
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
	-- (owner, 5 Dec: "when i open menu ... i cant move my camera around and also when i click somewhere that is not the menu ... the
	-- menu closes") no full-screen shield: the world stays live under the open drawer; MENU closes it (and a window, a
	-- machine or a top card)
	shield.Visible = false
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
-- is open) gets its colour as the outline. One badge at the top-right corner: NEW (yellow tag) > "!" (red).
local function makeTile(id, labelText, iconFactory, cfg, parent)
	do return require(script.Parent.Parent.GlowHud).Tile(id, labelText, iconFactory, cfg, parent, cfg.size or SideMenu.TileSize) end
	local size = cfg.size or SideMenu.TileSize
	local shape = cfg.shape or SideMenu.Shape
	local accent = cfg.accent or HudIcons.DefaultAccent
	-- (30 Nov, icon study) the tile's own face and edge colours (Config/HudIcons.TileColors); else from its accent
	local tileColors = cfg.colors or (HudIcons.TileColors and HudIcons.TileColors[id])
	local faceColor = if tileColors then tileColors.face else FACE
	local edgeColor = if tileColors then tileColors.edge else Color3.fromHex("#9AA0AE")
	local radius = math.floor(size * shape.Corner + 0.5)
	local button = New("TextButton", { Name = id, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size), Parent = parent })
	New("Frame", { Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = DEPTH, BackgroundTransparency = 0.8, Parent = button }, { -- (review r2: no coloured strips; the icons carry the colour)
		New("UICorner", { CornerRadius = UDim.new(0, radius) }),
		New("UIStroke", { Color = INK, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local border = New("UIStroke", { Name = "Outline", Color = edgeColor, Thickness = 2.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, {
		-- (liquid glass) light caught on the tile's top edge, fading down its sides
		New("UIGradient", { Name = "Light", Rotation = 90, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.2) }) }), -- (TDS: the bright edge goes all the way round)
	})
	local face = New("Frame", { Name = "Face", Size = UDim2.new(1, 0, 1, -SideMenu.Lip), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.08, ZIndex = 2, Parent = button }, {
		New("UICorner", { CornerRadius = UDim.new(0, radius) }),
		border,
		New("UIGradient", { Name = "Fill", Rotation = 90, Color = ColorSequence.new(faceColor:Lerp(edgeColor, 0.22), faceColor:Lerp(Color3.new(0, 0, 0), 0.62)), Transparency = NumberSequence.new(0, 0.28) }) -- (TDS: a glass tile in its own colour, bright at the top) -- (30 Nov: tinted with the tile's colour),
	})
	-- (owner, 4 Dec: "the side buttons look like an another game and not gym arc because the difference in ui") the tile is
	-- the HUD's own glass card (Theme "hud_box", like NEXT GOAL, the item bar, the boost row, the top bar): no colour tint;
	-- the icon carries the colour, and an open tile still lights its outline in its own colour
	do
		local fill = face:FindFirstChild("Fill")
		if fill then fill:Destroy() end
		border:Destroy()
		Theme.SetPiece(face, "calm_hud")
		-- (16 Dec, GUI pass) the HUD plate draws its own lip and shadow: the old round Lip behind the tile would show past the clipped corner
		local oldLip = button:FindFirstChild("Lip")
		if oldLip then oldLip.Visible = false end
		local corner = face:FindFirstChildOfClass("UICorner")
		if corner then corner.CornerRadius = UDim.new(0, radius) end
		border = face:FindFirstChild("Border")
		edgeColor = border.Color
		border:SetAttribute("BaseThickness", border.Thickness)
		border:SetAttribute("BaseTransparency", border.Transparency)
	end
	local shade = New("Frame", { Name = "LockShade", BackgroundColor3 = INK, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 3, Parent = face }, { New("UICorner", { CornerRadius = UDim.new(0, radius) }) })
	local content = New("Frame", { Name = "Content", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4, Parent = face })
	local grow = New("UIScale", { Parent = content })
	local iconSize = math.floor(size * shape.Icon)
	local iconTop = math.floor(size * shape.IconTop + 0.5)
	local iconSlot = New("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, iconTop),
		Size = UDim2.fromOffset(iconSize, iconSize), BackgroundTransparency = 1, ZIndex = 4, Parent = content })
	if cfg.image and cfg.image ~= "" then
		-- (3 Dec, owner: "the hud button icons look bad"; beside TDS ours had no outline and melted into their own-colour
		-- tile) a dark ink outline: the same picture as a silhouette, 8 ways round, just behind it
		-- (owner, 4 Dec: "the outline of the new icons are so much") about 1 px now (was 4.5% of the icon, ~2-3 px)
		local ring = math.max(1, math.floor(iconSize * 0.02 + 0.5))
		for k = 0, 7 do
			local a = k * math.pi / 4
			New("ImageLabel", { Name = "Outline", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(math.floor(math.cos(a) * ring + 0.5), math.floor(math.sin(a) * ring + 0.5)),
				BackgroundTransparency = 1, Image = cfg.image, ImageColor3 = Color3.fromHex("#14121A"), ScaleType = Enum.ScaleType.Fit, ZIndex = 4, Parent = iconSlot }):SetAttribute("KeepColor", true)
		end
		New("ImageLabel", { Name = "Picture", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = cfg.image, ScaleType = Enum.ScaleType.Fit, ZIndex = 5, Parent = iconSlot })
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
	local label = New("TextLabel", { Name = "Label", BackgroundTransparency = 1, Text = string.upper(cfg.label or labelText), FontFace = LABEL_FONT, TextSize = 16,
		TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -math.floor(size * shape.LabelBottom + 0.5)),
		Size = UDim2.new(1, -5, 0, math.floor(size * shape.Label + 0.5)), ZIndex = 5, Parent = content })
	-- (30 Nov, icon study: "the label is too timid") a dark stroke round the tile's word
	New("UIStroke", { Color = Color3.fromHex("#26262B"), Thickness = 2.2, Parent = label })
	-- (the tile word fits under its icon: an exception to the 13 px minimum, as before)
	label:SetAttribute("AllowSmall", true)
	Kit.Fit(label, 16, 9) -- (30 Nov, TDS: the word is as big as the tile lets it be)
	-- (owner, 30 Nov: "vfx art + animations + motion vfx + sfx") the tile is alive: its icon floats and tilts a little, a
	-- light band sweeps across the glass now and then, and on hover the icon pops with a soft tick. Reduced motion: still.
	local shine = New("Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = face }, {
		New("UICorner", { CornerRadius = UDim.new(0, radius) }),
	})
	local band = New("UIGradient", { Rotation = 24, Offset = Vector2.new(-1.3, 0), Parent = shine, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.72), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) })
	local hoverPop = New("UIScale", { Name = "HoverPop", Parent = iconSlot })
	local phase = math.random() * 6
	task.spawn(function()
		local nextSweep = os.clock() + 2 + phase
		while button.Parent do
			-- (30 Nov, fps) slid off the screen (on a machine the column sits at x -71): the icon rests, 4 looks a second
			local showing = button.Visible and button.AbsolutePosition.X > -button.AbsoluteSize.X
			if showing and not Theme.ReducedMotion() then
				local now = os.clock() + phase
				iconSlot.Rotation = math.sin(now * 1.5) * 2.5
				iconSlot.Position = UDim2.new(0.5, 0, 0, iconTop + math.sin(now * 2.2) * 1.5)
				if os.clock() >= nextSweep then
					nextSweep = os.clock() + 6 + math.random() * 5
					band.Offset = Vector2.new(-1.3, 0)
					Theme.Tween(band, { Offset = Vector2.new(1.3, 0) }, 0.75, Enum.EasingStyle.Quad)
				end
			end
			task.wait(if showing then 1 / 30 else 0.25)
		end
	end)
	button.MouseEnter:Connect(function()
		Theme.Tween(hoverPop, { Scale = 1.14 }, 0.12, Enum.EasingStyle.Back)
		pcall(function() require(script.Parent.Parent.Parent.Audio).PlayUI("TabTick") end)
	end)
	button.MouseLeave:Connect(function() Theme.Tween(hoverPop, { Scale = 1 }, 0.12) end)
	local newTag = New("Frame", { Name = "NewTag", BackgroundColor3 = YELLOW, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3),
		Size = UDim2.fromOffset(28, 13), Visible = false, ZIndex = 6, Parent = face }, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		New("UIStroke", { Color = INK, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	New("TextLabel", { BackgroundTransparency = 1, Text = "NEW", FontFace = LABEL_FONT, TextSize = 8, TextColor3 = INK, Size = UDim2.fromScale(1, 1),
		ZIndex = 7, Parent = newTag })
	local badge = New("Frame", { Name = "Badge", BackgroundColor3 = RED, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 1, 0, 1),
		Size = UDim2.fromOffset(16, 16), Visible = false, ZIndex = 6, Parent = face }, {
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
		Theme.Tween(face, { BackgroundColor3 = (lit or entry.hover) and Color3.fromHex("#353A3E") or Color3.fromHex("#1C1F22") }, 0.15)
		Theme.Tween(border, { Color = if lit then accent:Lerp(Color3.new(1, 1, 1), 0.25) else edgeColor, Thickness = if lit then 3.2 else (border:GetAttribute("BaseThickness") or 1.5),
			Transparency = if lit then 0 else (border:GetAttribute("BaseTransparency") or 0.4) }, 0.15)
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

-- (30 Nov) the same glass tile for the top-right row (Shared/UI/TopBar): cfg = { label, image, colors = { face, edge }, size }
function SideMenu.MakeTile(id, cfg, parent)
	return makeTile(id, cfg.label, nil, cfg, parent)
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
	-- the drawer: one navy panel on a darker lip
	drawer = New("Frame", { Name = "Drawer", BackgroundColor3 = INK, AnchorPoint = Vector2.new(0, 0), Visible = false, ZIndex = 3, Parent = root }, {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIScale", { Name = "Pop", Scale = 1 }),
	})
	local panel = New("Frame", { Name = "Panel", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 1, -SideMenu.Lip), ZIndex = 3, Parent = drawer }, {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIStroke", { Color = INK, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#252529"), NAVY) }),
	})
	-- (owner, 30 Nov: "every frame in the game") the drawer is black glass with the painted rim
	panel.BackgroundTransparency = 0.26
	panel:SetAttribute("Glass", false)
	drawer.BackgroundTransparency = 1

	-- (the panel swallows taps, so one between the tiles doesn't reach the shield and close the drawer)
	New("TextButton", { Name = "Swallow", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = panel })
	New("TextLabel", { Name = "Title", BackgroundTransparency = 1, Text = "MORE", FontFace = UIFonts.Section or LABEL_FONT, TextSize = 13, TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(SideMenu.DrawerPad + 1, SideMenu.DrawerPad - 3), Size = UDim2.new(1, -2 * SideMenu.DrawerPad, 0, 16),
		ZIndex = 4, Parent = panel })
	drawerBody = New("ScrollingFrame", {
		Name = "Body", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromHex("#ACADB7"),
		Position = UDim2.fromOffset(SideMenu.DrawerPad, SideMenu.DrawerPad + SideMenu.DrawerHead), ZIndex = 4, Parent = panel,
	})
	require(script.Parent.Parent.GlowHud).Drawer(drawer, panel, panel:FindFirstChild("Title"))
	-- an invite or a reward card taking the top of the screen closes the drawer (one cluster at a time)
	UIBus.TopCardShown.Event:Connect(function() setDrawer(false) end)
	-- MENU: opens the drawer
	menuEntry = makeTile("Menu", "More", nil, HudIcons.Menu or { label = "More", accent = Color3.fromHex("#5C7399") }, bar)
	menuEntry.button.Visible = false
	menuEntry.button.Activated:Connect(function() setDrawer(not drawerOpen) end)
	Layout.OnViewport(relayout)
	local function layoutChanged() Layout.Dirty(relayout) end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layoutChanged)
	Players.LocalPlayer:GetAttributeChangedSignal("BoostRowHeight"):Connect(layoutChanged)
	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal("WindowOpen"):Connect(function()
		local open = player:GetAttribute("WindowOpen") == true
		if open ~= windowOpen then
			windowOpen = open
			layout(true)
		end
	end)
	Kit.OnTopbar(function()
		SideMenu.Top = math.max(Kit.UnderTopbar(root), 54) -- (always under the money plate)
		layout()
	end)
	Kit.OnScale(function() Layout.Dirty(relayout) end)
	return bar
end

-- a row in the drawer, under its tiles, as wide as them (INVITE, FREE 1,000, PLUS, CODES, ADMIN ...), lower order first
function SideMenu.AddFooter(frame: GuiObject, height: number, order: number?)
	ensure()
	frame.Parent = drawerBody
	-- (owner, 4 Dec: "the invite and roll ready button should be same size with admin and icon+text centered") every row is
	-- exactly the drawer's width: the kit button's AutomaticSize grew it with its words (INVITE 170, ROLL 167, ADMIN 157 px)
	if frame:IsA("GuiObject") then
		frame.AutomaticSize = Enum.AutomaticSize.None
		local list = frame:FindFirstChildOfClass("UIListLayout")
		if list then list.HorizontalAlignment = Enum.HorizontalAlignment.Center list.VerticalAlignment = Enum.VerticalAlignment.Center end
	end
	table.insert(footers, { frame = frame, height = height, order = order or 1, rotate = false }) -- (owner, 4 Dec: rows never take turns; other scripts may still write RotatingFooters, it is ignored)
	table.sort(footers, function(a, b) return a.order < b.order end)
	frame:GetPropertyChangedSignal("Visible"):Connect(function() Layout.Dirty(relayout) end)
	layout()
	return frame
end

-- the offer rows (INVITE 5, FREE 7, PLUS 8) take turns in ONE slot: each row's own Visible says it wants to show; the
-- one on screen changes every RotateSeconds. A row taking a break is unparented, so its script can still change it.
-- (owner, 4 Dec: "the invite button sometimes turns into another one, like admin, and more") no more taking turns: every
-- row that wants to show stays in its own place, in order (INVITE, CODES / ADMIN / ROLL, FREE, PLUS)
SideMenu.RotatingFooters = {}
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
	return math.floor((SideMenu.Left + (bar.Size.X.Offset + SideMenu.Gap) * navScaler.Scale) * s)
end

function SideMenu.VisibleRight()
	ensure()
	if SideMenu.IsHidden() then return 0 end
	return SideMenu.Right()
end

-- Screen px (from the top of the safe area) of the column's bottom edge.
function SideMenu.Bottom()
	ensure()
	return math.floor((gridTop + bar.Size.Y.Offset * navScaler.Scale) * Kit.Scale())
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

-- (founder, 5 Dec) the same "!" when SEVERAL screens own a reason for it (Trainers: the Hall of Fame Agency, a free roll):
-- each source sets its own flag, the dot shows while any is on
function SideMenu.SetDotFrom(id, source: string, on: boolean)
	local entry = entryOf(id)
	if not entry then return end
	entry.dotFrom = entry.dotFrom or {}
	entry.dotFrom[source] = (on and true) or nil
	SideMenu.SetDot(id, next(entry.dotFrom) ~= nil)
end

-- the tile's button, for a guide that points at it: that tile then stays in the column (never inside the drawer)
-- (8 Dec) a tile in the drawer is never moved into the column for a guide: the guide gets the MENU tile instead
function SideMenu.Button(id): GuiObject?
	local entry = entryOf(id)
	if entry and not SideMenu.ColumnIds[entry.id] and menuEntry then return menuEntry.button end
	return entry and entry.button
end

function SideMenu.VisibleButton(id): GuiObject?
	local entry = entryOf(id)
	if not entry or not entry.button.Visible or SideMenu.IsHidden() then return nil end
	if entry.inDrawer and not drawerOpen then return nil end
	return entry.button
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
function SideMenu.SetReserve(units: number)
	ensure()
	units = math.max(0, math.floor(units + 0.5))
	if SideMenu.ReserveBottom == units then return end
	SideMenu.ReserveBottom = units
	layout()
end

function SideMenu.SetHidden(on)
	ensure()
	hiddenAll = on
	layout()
end

-- Training closes open panels and hides navigation until the player gets off.
function SideMenu.SetTraining(on)
	ensure()
	if training == on then return end
	training = on
	UIBus.Training = on
	if on then UIBus.CloseAllPanels() end
	layout(true)
	UIBus.TrainingChanged:Fire(on)
end

function SideMenu.IsTraining()
	return training
end

function SideMenu.IsHidden(includeTraining: boolean?)
	return hiddenAll or (includeTraining ~= false and training)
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

-- (30 Nov, store r2: the tiles were blank for the first seconds after spawn) the toy icons start loading as soon as this
-- module is required, long before the HUD shows
task.spawn(function()
	local list = {}
	for _, tile in pairs(HudIcons.Tiles) do
		if type(tile) == "table" and tile.image then table.insert(list, tile.image) end
	end
	if HudIcons.Menu and HudIcons.Menu.image then table.insert(list, HudIcons.Menu.image) end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync((function(l) local o = {} for _, id in ipairs(l) do if type(id) == "string" then local i = Instance.new("ImageLabel") i.Image = id table.insert(o, i) else table.insert(o, id) end end return o end)(list)) end) -- (6 Dec founder shift: a bare id string makes PreloadAsync fail at once without fetching; load ImageLabels)
end)
do -- HUD_SHOWN: UIBus.SetHudShown(id, shown) hides / shows a tile by id (no gap left)
	local function apply(id: string, on: boolean)
		local entry = entryOf(id)
		if entry and entry.hidden ~= not on then
			entry.hidden = not on
			layout()
		end
	end
	if UIBus.HudShownChanged then UIBus.HudShownChanged.Event:Connect(apply) end
	local oldAdd = SideMenu.Add
	function SideMenu.Add(id, ...)
		local api = oldAdd(id, ...)
		if UIBus.HudHidden and UIBus.HudHidden[id] then task.defer(apply, id, false) end
		return api
	end
end
return SideMenu
