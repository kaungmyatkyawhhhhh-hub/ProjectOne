-- TopBar (client): our icons on Roblox's own top bar, made with TopbarPlus (owner, 14 Oct: TopbarPlus v3.4.0 by
-- ForeverHD, ReplicatedStorage.Packages.Icon, the official Creator Store model 92368439343389, unedited so it can be
-- updated). TopbarPlus draws them like Roblox's buttons (same height, line and theme) and moves icons that don't fit
-- into its overflow menu.
--   left (TopBarClient): coins | height ("6'0"" + "MAX" when capped) | level ("LVL 60", caption: progress to the next)
--   right (TopBar.AddPill): Daily | Quests | Settings
-- Hidden on the main menu, the genetics screen and full-width screens (Icon.setTopbarEnabled; Roblox's own buttons
-- stay). Anything under the top bar starts at GuiService.TopbarInset.Max.Y + 8 (Kit.UnderTopbar).
-- TopBar.AddPill(id, text, iconFactory, order): (prompt 46, owner 22 Oct: the HUD mockup 05 again) "Daily" (calendar +
-- DAILY, a red "!" chip for a reward) and "Settings" (the gear) are right-hand icons; any other id ("Quests") gets an
-- inert stand-in (the Today's Quest card opens Quests). The icons keep TopbarPlus' own look (no outlines).
-- The POSING SHOW pill (PosingCompClient) sits in the same row, left of DAILY (TopBar.RightEdge). Returns { button, icon, SetActive(on), SetDot(on), SetBadge(n), SetText(text), Activated }.
-- TopBar.NewIcon(name, order): a left-hand icon (TopBarClient).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIBus = require(script.Parent.Parent.UIBus)
local SideMenu = require(script.Parent.Parent.SideMenu)
local UIConfig = require(script.Parent.Parent.Parent.Config.UI)
local Icon = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Icon"))

local TopBar = {}
TopBar.Icon = Icon

-- the right-hand icons: id -> look (left to right)
-- (owner, 30 Nov, with a TDS screenshot: "they put the settings and stuff with an icon on the top right, i like that")
-- a row of small glass tiles (icon + word), the same tile as the left menu, drawn by us, not by TopbarPlus
local PILLS = {
	-- (18 Dec, gui-modern r3: HomeClient's pill had no entry here, so HOME could not be opened) the athlete card first;
	-- it steps aside into the MENU drawer before PASS on a small phone
	Home = { order = -1, aside = 3.5, menu = true, text = "HOME", icon = "biceps-flexed", face = "#A8461F", edge = "#FF9A6B" },
	Players = { order = 0, aside = 1, menu = true, text = "TOP", icon = "trophy", face = "#A87A1C", edge = "#FFD76B" }, -- (LeaderboardClient)
	Advent = { order = 1, aside = 2, menu = true, text = "XMAS", icon = "gift", face = "#A32633", edge = "#FF6F7D" },
	XPass = { order = 1.5, aside = 4, menu = true, text = "PASS", icon = "star", face = "#1E7A3C", edge = "#5BE38A" }, -- (9 Dec, CHRISTMAS PASS)
	-- (6 Dec, phone test: the POSING SHOW timer pill covered DAILY on a 667 px phone) the show's countdown is a tile here,
	-- its word = the time (PosingCompClient); TOP and XMAS step aside for it first
	Show = { order = 2, aside = 3, text = "SHOW", icon = "medal", face = "#5B3A9E", edge = "#B996FF" },
	Daily = { order = 3, aside = 0.5, menu = true, text = "DAILY", icon = "calendar-days", face = "#2767B8", edge = "#74B7FF" },
	Settings = { order = 4, aside = 9, menu = true, text = "SETTINGS", icon = "settings", face = "#596274", edge = "#B4BDCF" },
}
-- (9 Dec, founder: on a small phone PASS keeps its slot) aside = the order tiles step aside in when the row is too full
-- (lowest first; none = never); menu = the tile then shows in the MENU drawer
local HudIcons = require(script.Parent.Parent.Parent.Config.HudIcons)
local menuMirrors = {} -- top tile name -> its MENU drawer copy (SideMenu.Add api)
local TILE = 70
local TILE_SHAPE = { Gap = 5 / 52, Corner = 9 / 52, Icon = 0.72, IconTop = 0.02, Label = 0.22, LabelBottom = 0.05 } -- (the icon stays inside: the screen edge is right above)
local tileGui, tileRow
local function ensureRow()
	if tileRow then return tileRow end
	local GuiService = game:GetService("GuiService")
	tileGui = Instance.new("ScreenGui")
	tileGui.Name, tileGui.ResetOnSpawn, tileGui.IgnoreGuiInset, tileGui.DisplayOrder = "TopTiles", false, true, 5
	tileGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	tileGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	tileRow = Instance.new("Frame")
	tileRow.Name, tileRow.BackgroundTransparency = "Row", 1
	tileRow.AnchorPoint, tileRow.Position = Vector2.new(1, 0), UDim2.new(1, -10, 0, 8)
	tileRow.Size, tileRow.AutomaticSize = UDim2.fromOffset(0, TILE), Enum.AutomaticSize.X
	local list = Instance.new("UIListLayout")
	list.FillDirection, list.HorizontalAlignment = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right
	list.SortOrder, list.Padding = Enum.SortOrder.LayoutOrder, UDim.new(0, 10) -- (16 Dec GUI pass r4: 6 -> 10, reviewers: cramped)
	list.Parent = tileRow
	-- the row fits Roblox's top bar, whatever its height on this device
	local scale = Instance.new("UIScale")
	scale.Parent = tileRow
	local function fit()
		-- (22 Dec, GUI redo round 2) as tall as the growth card it stands beside
		local base = require(script.Parent.Parent.Kit).Scale()
		scale:SetAttribute("Base", base)
		scale.Scale = base
	end
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	require(script.Parent.Parent.Kit).OnScale(fit)
	fit()
	tileRow.Parent = tileGui
	tileGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	return tileRow
end

-- (owner, 22 Oct: no outlines on the top bar; the icons keep Roblox's / TopbarPlus' own look) kept so callers still work.
-- (owner, 23 Oct, chrome reset) their words in the clean heavy italic font
function TopBar.Style(icon)
	-- (30 Nov, overhaul) the pills in the kit's navy, not Roblox's black
	pcall(function()
		icon:modifyTheme({ { "IconButton", "BackgroundColor3", Color3.fromHex("#0B0C10") }, { "IconButton", "BackgroundTransparency", 0.3 } })
	end)
	icon:modifyTheme({ "IconLabel", "FontFace", require(script.Parent.Parent.UIFonts).Number })
	icon:modifyTheme({ "IconLabel", "TextSize", 19 }) -- (30 Nov: the numbers 15% bigger; TopbarPlus draws 16)
	-- (owner, 4 Dec, later: "they should have same corners with the roblox menu ones") fully round ends like Roblox's own
	-- menu pill beside them (a 10 px plate was tried the same day)
	pcall(function() icon:modifyTheme({ "IconCorners", "CornerRadius", UDim.new(1, 0) }) end)
	-- (30 Nov, text look, both reviewers: "unstyled dark pills") the kit's pill plate: a lit top band, the body, a dark
	-- bottom lip, a lit rim, and a dark outline on the words
	pcall(function()
		icon:modifyTheme({ { "IconButton", "BackgroundColor3", Color3.new(1, 1, 1) }, { "IconButton", "BackgroundTransparency", 0.06 },
			{ "IconGradient", "Enabled", false } })
		task.defer(function()
			local widget = icon.widget
			local button = widget and widget:FindFirstChild("IconButton", true)
			if button then button:SetAttribute("Glass", false) end
			-- (16 Dec, GUI pass) the HUD plates' graphite face (same stops as Loadline.HudPlate); the round ends stay (owner, 4 Dec)
			if button and not button:FindFirstChild("HudFace") then
				button.BackgroundColor3 = Color3.new(1, 1, 1)
				local g = Instance.new("UIGradient")
				g.Name, g.Rotation = "HudFace", 90
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromHex("#393D41")), ColorSequenceKeypoint.new(0.25, Color3.fromHex("#272A2E")),
					ColorSequenceKeypoint.new(0.65, Color3.fromHex("#191B1E")), ColorSequenceKeypoint.new(1, Color3.fromHex("#101214")) })
				g.Parent = button
			end
			if button and not button:FindFirstChild("PlateRim") then
				local rim = Instance.new("UIStroke")
				rim.Name, rim.Color, rim.Thickness, rim.ApplyStrokeMode = "PlateRim", Color3.new(1, 1, 1), 1.2, Enum.ApplyStrokeMode.Border
				rim.Transparency = 0.78 -- (30 Nov: a faint glass edge)
				rim.Parent = button
				-- (the POSING SHOW pill came out see-through: TopbarPlus cleared its backing; the plate stays solid)
				local function solid() if button.BackgroundTransparency > 0.5 then button.BackgroundTransparency = 0.10 end end
				button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(solid)
				solid()
			end
			local label = widget and widget:FindFirstChild("IconLabel", true)
			if label and not label:FindFirstChild("TextStroke") then
				local ink = Instance.new("UIStroke")
				ink.Name, ink.Color, ink.Thickness, ink.LineJoinMode = "TextStroke", Color3.fromHex("#080C14"), 1.4, Enum.LineJoinMode.Round
				ink.Parent = label
			end
		end)
	end)
	return icon
end

-- (prompt 46) the small red "!" chip in an icon's top-right corner (the side menu's badge)
local function chip(icon)
	local chipFrame = Instance.new("Frame")
	chipFrame.Name = "AlertChip"
	chipFrame.AnchorPoint = Vector2.new(1, 0)
	chipFrame.Position = UDim2.new(1, 3, 0, -3)
	chipFrame.Size = UDim2.fromOffset(16, 16)
	chipFrame.BackgroundColor3 = Color3.fromHex("#E8343C")
	chipFrame.ZIndex = 20
	chipFrame.Visible = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = chipFrame
	local edge = Instance.new("UIStroke")
	edge.Color = Color3.fromHex("#2A0505")
	edge.Thickness = 1.5
	edge.Parent = chipFrame
	local bang = Instance.new("TextLabel")
	bang.BackgroundTransparency = 1
	bang.Size = UDim2.fromScale(1, 1)
	bang.Text = "!"
	bang.TextColor3 = Color3.new(1, 1, 1)
	bang.TextSize = 13
	bang.FontFace = require(script.Parent.Parent.UIFonts).Chunky
	bang.ZIndex = 21
	bang.Parent = chipFrame
	chipFrame.Parent = icon.widget
	return chipFrame
end

-- Screen px of the left edge of the right-hand icons (the POSING SHOW pill ends here), or nil while they're hidden.
function TopBar.RightEdge(): number?
	if tileRow and tileGui.Enabled and tileRow.Visible and tileRow.AbsoluteSize.X > 0 then return tileRow.AbsolutePosition.X end
	return nil
end

local geneticsOpen = false
local shown = nil

-- (prompt 53) while the tutorial runs only coins and LVL stay in the bar: DAILY and settings come back when it ends
local tutorialShown = nil
local function refreshVisible()
	local me = game:GetService("Players").LocalPlayer
	-- (22 Dec, GUI redo round 2) lifting (MachineHud's LiftHud attribute): the whole top row steps aside, STOP stands there
	local on = not UIBus.MenuOpen and not geneticsOpen and not SideMenu.IsHidden(false) and me:GetAttribute("LiftHud") ~= true
	if TopBar.Currency then TopBar.Currency.Enabled = on and me:GetAttribute("WindowOpen") ~= true and me:GetAttribute("MusicOpen") ~= true end
	-- (owner, 30 Oct: "sometimes the topbarplus glitches and doesnt show") self-heal: don't trust the cached state alone.
	-- If any TopbarPlus ScreenGui is in the wrong state (something else toggled it, or it was made after our last call)
	-- or has lost its parent, set it again.
	if game:GetService("GuiService").MenuIsOpen then return end -- (Roblox's own menu: leave TopbarPlus' handling alone)
	local wrong = on ~= shown
	local playerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, screenGui in pairs(Icon.container or {}) do
		if typeof(screenGui) == "Instance" then
			if screenGui.Parent == nil and playerGui then screenGui.Parent = playerGui end
			if screenGui.Enabled ~= on then wrong = true end
		end
	end
	if wrong then
		shown = on
		Icon.setTopbarEnabled(on)
	end
	if tileGui then tileGui.Enabled = on end
	local tutorial = UIBus.InQuietStart() -- (29 Oct: CODES / INVITE / FREE wait for the first Growth Spurt)
	if tutorial ~= tutorialShown then
		tutorialShown = tutorial
		if tileRow then tileRow.Visible = not tutorial else tutorialShown = nil end -- (not made yet: try again)
	end
end

-- (6 Dec, owner screenshot: the CANDY CANES pill, and later the POSING SHOW timer, ran past the left row and covered the
-- TOP tile) the left pills and the tile row never overlap: while a left pill would reach the tiles, the leftmost tiles
-- (TOP first, then XMAS ...) step aside, and come back as soon as there is room. A tile another script hid stays hidden.
-- (22 Dec, GUI redo round 2, rated 7.5 against 5.5) ONE event tile stays up here, left of the growth card: the posing
-- show's countdown, else DAILY while its reward waits, else XMAS. HOME, TOP, PASS, SETTINGS and the waiting ones live in
-- MORE with the same dots (their menu copies).
local EVENTS = { "Show", "Daily", "Advent" }
local function makeRoom()
	if not (tileRow and tileGui and tileRow.Visible) then return end
	local function wants(t: GuiObject): boolean
		if UIBus.HudHidden ~= nil and UIBus.HudHidden[string.sub(t.Name, 4)] == true then return false end
		return t.Visible or t:GetAttribute("SteppedAside") == true
	end
	local pick = nil
	for _, id in ipairs(EVENTS) do
		local t = tileRow:FindFirstChild("Top" .. id)
		if not pick and t and wants(t) and (id ~= "Daily" or t:GetAttribute("Ready") == true) then pick = t end
	end
	for _, t in ipairs(tileRow:GetChildren()) do
		if t:IsA("GuiObject") then
			local aside = t ~= pick and wants(t)
			if (t:GetAttribute("SteppedAside") == true) ~= aside then
				t:SetAttribute("SteppedAside", aside or nil)
				local mirror = menuMirrors[t.Name]
				if mirror then mirror:SetShown(aside) end
				if t == pick then t.Visible = true end
			end
			if aside and t.Visible then t.Visible = false end
		end
	end
	-- left of the card in the right column (or of its fold tab), else at the edge
	local x = require(script.Parent.Parent.RightColumn).CardLeft()
	local screen = tileGui.AbsoluteSize.X
	local right = if x then math.max(10, screen - (x - tileGui.AbsolutePosition.X) + 10) else 10
	local position = UDim2.new(1, -math.floor(right + 0.5), 0, 8)
	if tileRow.Position ~= position then tileRow.Position = position end
	-- the money plate never runs under the tile: a narrow phone draws it a little smaller
	local fitLeft = TopBar.FitCurrency
	if fitLeft then fitLeft(if pick then tileRow.AbsolutePosition.X else (x or screen)) end
end
task.spawn(function() while true do task.wait(0.25) pcall(makeRoom) end end)

UIBus.MenuClosed.Event:Connect(refreshVisible)
task.spawn(function() while true do task.wait(2) refreshVisible() end end) -- (29 Oct)
UIBus.GeneticsVisible.Event:Connect(function(open)
	geneticsOpen = open
	refreshVisible()
end)
SideMenu.Changed:Connect(refreshVisible)
task.spawn(function() -- (MenuClient raises UIBus.MenuOpen when it starts, which can be after this runs)
	while true do
		refreshVisible()
		task.wait(0.4)
	end
end)

-- A left-hand icon (TopBarClient: coins, height, level). Not selectable.
function TopBar.NewIcon(name: string, order: number)
	return TopBar.Style(Icon.new():setName(name):setOrder(order):lock())
end

function TopBar.AddPill(id, labelText, _iconFactory, _order)
	local cfg = PILLS[id]
	local activated = Instance.new("BindableEvent")
	local api = { Activated = activated.Event }
	if not cfg then
		api.button = Instance.new("Frame")
		function api.SetActive() end
		function api.SetDot() end
		function api.SetBadge() end
		function api.SetText() end
		return api
	end
	local entry = SideMenu.MakeTile("Top" .. id, { label = cfg.text or labelText, order = cfg.order, size = TILE, shape = TILE_SHAPE,
		image = (UIConfig.Icon3D and UIConfig.Icon3D[cfg.icon]) or UIConfig.Icons[cfg.icon],
		colors = { face = Color3.fromHex(cfg.face), edge = Color3.fromHex(cfg.edge) }, accent = Color3.fromHex(cfg.edge) }, ensureRow())
	entry.button.LayoutOrder = math.round(cfg.order * 10) -- (9 Dec) x10: PASS's 1.5 was cut to 1 and tied with XMAS
	entry.button.Activated:Connect(function() activated:Fire() end)
	if cfg.aside then entry.button:SetAttribute("AsideRank", cfg.aside) end
	local mirror = nil
	if cfg.menu then
		-- (9 Dec) its copy in the MENU drawer: hidden until the top tile steps aside (makeRoom)
		local key = "More" .. id
		local image = (UIConfig.Icon3D and UIConfig.Icon3D[cfg.icon]) or UIConfig.Icons[cfg.icon]
		HudIcons.Tiles[key] = HudIcons.Tiles[key] or { order = 20 + cfg.aside, label = cfg.text, accent = Color3.fromHex(cfg.edge), image = image }
		HudIcons.TileColors[key] = HudIcons.TileColors[key] or { face = Color3.fromHex(cfg.face), edge = Color3.fromHex(cfg.edge) }
		mirror = SideMenu.Add(key, cfg.text)
		mirror:SetShown(entry.button:GetAttribute("SteppedAside") == true)
		mirror.Activated:Connect(function() activated:Fire() end)
		menuMirrors[entry.button.Name] = mirror
		api.menuButton = mirror.button
	end
	api.button = entry.button
	api.label = entry.label -- (6 Dec: the XMAS tile shows the Candy Canes count in its word)
	function api.SetActive(_, on) entry.active = on == true; entry.paint() end
	function api.SetDot(_, on) entry.button:SetAttribute("Ready", on == true); entry.dot = on == true; entry.paintBadge(); if mirror then mirror:SetDot(on == true) end end
	function api.SetBadge(_, n) entry.count = tonumber(n) or 0; entry.paintBadge(); if mirror then mirror:SetBadge(tonumber(n) or 0) end end
	function api.SetText() end -- (the tiles keep their own words)
	refreshVisible()
	return api
end

-- (22 Dec, GUI redo round 2) the money plate: the coin and its count, a thin line, the dumbbell and the muscle EXP on one HUD
-- plate right of Roblox's own buttons (the two round pills and the height left). A tap on a half opens its window.
-- Its gui's name starts with "Topbar", so every "hide the HUD but keep the top bar" rule keeps it.
function TopBar.CurrencyPlate(onCoins: () -> (), onExp: () -> ())
	local GuiService = game:GetService("GuiService")
	local Theme, Kit, Loadline, Layout = require(script.Parent.Parent.Theme), require(script.Parent.Parent.Kit), require(script.Parent.Parent.Loadline), require(script.Parent.Parent.Layout)
	local New = Theme.New
	local H = 40
	local gui = New("ScreenGui", { Name = "TopbarCurrency", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") })
	local plate = New("Frame", { Name = "Plate", BackgroundTransparency = 1, Size = UDim2.fromOffset(200, H), Parent = gui })
	local scale = New("UIScale", { Parent = plate })
	require(script.Parent.Parent.GlowHud).Plate(plate, true)
	local function words(name: string, color: Color3, size: number)
		local l = New("TextLabel", { Name = name, BackgroundTransparency = 1, Text = "", RichText = true, FontFace = require(script.Parent.Parent.Glow).Black, TextSize = size, TextColor3 = color,
			AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 3, Parent = plate },
			{})
		l:SetAttribute("KeepColor", true)
		l:SetAttribute("KeepFont", true)
		return l
	end
	local function picture(name: string, image: string)
		return New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(25, 25), ZIndex = 3, Parent = plate })
	end
	local coin, coins = picture("Coin", require(script.Parent.Parent.Glow).Art.i_coin), words("Coins", Color3.new(1, 1, 1), 22)
	local bell, exp = picture("Dumbbell", require(script.Parent.Parent.Glow).Art.i_exp), words("Exp", Color3.new(1, 1, 1), 22)
	local line = New("Frame", { Name = "Divider", BorderSizePixel = 0, BackgroundColor3 = Color3.fromHex("#59616A"), AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 1, 1, -20), ZIndex = 3, Parent = plate })
	line.Visible = false
	local function half(name: string, fn: () -> ())
		local b = New("TextButton", { Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 5, Parent = plate })
		b.Activated:Connect(function()
			pcall(function() require(script.Parent.Parent.Parent.Audio).PlayUI("Click") end)
			fn()
		end)
		return b
	end
	local coinsButton, expButton = half("CoinsButton", onCoins), half("ExpButton", onExp)
	local width, limit = 200, nil
	local function place()
		local base = math.clamp(Kit.Scale(), 0.85, 1.5)
		local left = GuiService.TopbarInset.Min.X + 6
		local s = if limit then math.clamp((limit - 8 - left) / width, 0.6 * base, base) else base
		Layout.Set(scale, "Scale", s)
		Layout.Set(plate, "Position", UDim2.fromOffset(left, math.max(8, math.floor((GuiService.TopbarInset.Max.Y - H * s) / 2))))
	end
	local function lay()
		local k = math.max(scale.Scale, 0.01)
		local x = 12
		for _, item in ipairs({ { coin, 25, 7 }, { coins, coins.AbsoluteSize.X / k, 24 }, { line, 1, 0 }, { bell, 25, 7 }, { exp, exp.AbsoluteSize.X / k, 14 } }) do
			Layout.Set(item[1], "Position", UDim2.new(0, math.floor(x), 0.5, 0))
			if item[1] == line then
				Layout.Set(coinsButton, "Size", UDim2.new(0, math.floor(x), 1, 0))
				Layout.Set(expButton, "Position", UDim2.fromOffset(math.floor(x), 0))
			end
			x += item[2] + item[3]
		end
		width = math.ceil(x)
		Layout.Set(plate, "Size", UDim2.fromOffset(width, H))
		Layout.Set(expButton, "Size", UDim2.new(1, -expButton.Position.X.Offset, 1, 0))
		place()
	end
	coins:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(lay) end)
	exp:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(lay) end)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	Kit.OnScale(place)
	lay()
	TopBar.Currency, TopBar.CoinPicture = gui, coin
	function TopBar.FitCurrency(rightLimit: number)
		if limit ~= rightLimit then
			limit = rightLimit
			place()
		end
	end
	local me = game:GetService("Players").LocalPlayer
	for _, name in ipairs({ "WindowOpen", "LiftHud", "MusicOpen" }) do me:GetAttributeChangedSignal(name):Connect(refreshVisible) end
	refreshVisible()
	return {
		SetCoins = function(text: string) coins.Text = text end,
		SetExp = function(text: string) exp.Text = text end,
	}
end

-- Screen px (from the top of the screen) just under the top bar.
function TopBar.Bottom()
	return game:GetService("GuiService").TopbarInset.Max.Y
end

-- Screen px from the right edge where right-hand panels line up.
function TopBar.Edge()
	return 12
end

-- Screen position of the coins icon (coins fly to it), or nil.
function TopBar.CoinsPosition(): Vector2?
	local coin = TopBar.CoinPicture
	if coin and coin.AbsoluteSize.X > 0 then return coin.AbsolutePosition + coin.AbsoluteSize / 2 end
	return nil
end

refreshVisible()
do -- HUD_SHOWN: UIBus.SetHudShown(id, shown) for the top-right tiles too
	local tiles = {}
	local function hiddenNow(id: string): boolean
		return UIBus.HudHidden ~= nil and UIBus.HudHidden[id] == true
	end
	local oldAdd = TopBar.AddPill
	function TopBar.AddPill(id, ...)
		local api = oldAdd(id, ...)
		local button = api.button
		if button and button:IsA("GuiObject") then
			tiles[id] = button
			button:GetPropertyChangedSignal("Visible"):Connect(function()
				if hiddenNow(id) and button.Visible then button.Visible = false end
			end)
			if hiddenNow(id) then button.Visible = false end
		end
		return api
	end
	if UIBus.HudShownChanged then
		UIBus.HudShownChanged.Event:Connect(function(id, on)
			local button = tiles[id]
			if button then button.Visible = on end
		end)
	end
end
return TopBar
