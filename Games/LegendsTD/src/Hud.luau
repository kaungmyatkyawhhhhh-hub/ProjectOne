--!strict
-- Hud: every button, bar and window. Sizes are points on a 760 x 400 screen, scaled to the real one.
local Players, UIS, Gui, Tween, Lighting = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("GuiService"), game:GetService("TweenService"), game:GetService("Lighting")
local LTD = script.Parent
local Cfg, Art, World, Boss, Home = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("World")) :: any, require(LTD:WaitForChild("BossScene")) :: any, require(LTD:WaitForChild("Home")) :: any
local Act, State = LTD:WaitForChild("Act") :: RemoteEvent, LTD:WaitForChild("State")
local me = Players.LocalPlayer
local rgb, V2, U2, WHITE = Color3.fromRGB, Vector2.new, UDim2.fromOffset, Color3.new(1, 1, 1)
local INK, NAVY, GREEN, RED, BLUE, GOLD, GREY = rgb(20, 14, 32), rgb(34, 38, 66), rgb(62, 184, 78), rgb(214, 58, 62), rgb(54, 118, 220), rgb(246, 178, 44), rgb(92, 96, 122)
local HEAVY, BOLD = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy), Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local Hud = {}

local function new(class: string, parent: Instance?, props: any): any
	local o = Instance.new(class) :: any
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function screen(name: string, order: number): (any, any)
	local g = new("ScreenGui", me:WaitForChild("PlayerGui"), { Name = name, ResetOnSpawn = false, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets })
	local root = new("Frame", g, { Name = "Root", BackgroundTransparency = 1 })
	local scale = new("UIScale", root, {})
	local function fit()
		local s = g.AbsoluteSize
		local k = math.clamp(math.min(s.X / 760, s.Y / 400), 0.72, 1.25)
		scale.Scale = k
		root.Size = U2(s.X / k, s.Y / k)
	end
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return g, root
end
local _, root = screen("Hud", 10)
local popGui, pop = screen("HudWindows", 20)

local function text(parent: Instance, s: string, size: number, props: any?): any
	local l = new("TextLabel", parent, { BackgroundTransparency = 1, FontFace = HEAVY, Text = s, TextSize = size, TextColor3 = WHITE, ZIndex = 4, Size = UDim2.new(1, 0, 0, size + 4) })
	new("UIStroke", l, { Color = INK, Thickness = math.max(1.3, size * 0.075), LineJoinMode = Enum.LineJoinMode.Round })
	for k, v in props or {} do
		l[k] = v
	end
	return l
end
local function icon(parent: Instance, name: string, size: number, props: any?): any
	local i = new("ImageLabel", parent, { BackgroundTransparency = 1, Size = U2(size, size), ZIndex = 4 })
	Art.icon(i, name)
	for k, v in props or {} do
		i[k] = v
	end
	return i
end
-- one finish for all plates: lit top, bright rim, dark lip
local function plate(o: any, color: Color3, soft: number?)
	o.BackgroundColor3, o.BorderSizePixel = color, 0
	new("UICorner", o, { CornerRadius = UDim.new(0, 8) })
	new("UIGradient", o, { Rotation = 90, Color = ColorSequence.new(WHITE, rgb(196, 196, 214)) })
	new("UIStroke", o, { Color = INK, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	new("ImageLabel", o, { Name = "Finish", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = Art.Plate, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(30, 30, 66, 66), SliceScale = 0.5, ImageTransparency = soft or 0, ZIndex = 1 })
end
local function button(parent: Instance, color: Color3, size: UDim2, props: any, press: () -> ()): any
	local b = new("TextButton", parent, { AutoButtonColor = false, Text = "", Size = size, ZIndex = 3 })
	plate(b, color)
	for k, v in props do
		b[k] = v
	end
	local s = new("UIScale", b, { Name = "Squish" })
	b.MouseButton1Down:Connect(function()
		s.Scale = 0.94
	end)
	b.MouseEnter:Connect(function()
		Tween:Create(s, TweenInfo.new(0.08), { Scale = 1.04 }):Play()
	end)
	b.MouseLeave:Connect(function()
		Tween:Create(s, TweenInfo.new(0.08), { Scale = 1 }):Play()
	end)
	b.Activated:Connect(function()
		Tween:Create(s, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		Art.sound("click", 0.35)
		press()
	end)
	return b
end
local function price(parent: Instance, name: string, size: number, props: any, word: string?): (any, any)
	local f = new("Frame", parent, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, size + 6), ZIndex = 4 })
	for k, v in props do
		f[k] = v
	end
	new("UIListLayout", f, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })
	if word then
		text(f, word, size, { LayoutOrder = 0, Size = U2(0, size + 4), AutomaticSize = Enum.AutomaticSize.X })
	end
	icon(f, name, size * 1.25, { LayoutOrder = 1 })
	return text(f, "", size, { LayoutOrder = 2, Size = U2(0, size + 4), AutomaticSize = Enum.AutomaticSize.X }), f
end
-- five stars. The next one fills up a third with every win, on the third it is sure. Gives the frame and set(stars, share of the next one, seconds)
local function starBar(parent: Instance, size: number, props: any): (any, (number, number, number?) -> ())
	local f = new("Frame", parent, { Name = "Stars", BackgroundTransparency = 1, Size = U2(Cfg.MaxStars * (size + 2) - 2, size), ZIndex = 4 })
	for k, v in props do
		f[k] = v
	end
	local clips = {}
	local function star(p: Instance, x: number, z: number): any
		return new("ImageLabel", p, { BackgroundTransparency = 1, Size = U2(size, size), Position = U2(x, 0), Image = Art.Stars, ImageRectSize = V2(256, 256), ImageRectOffset = V2(if z == 4 then 256 else 0, 0), ZIndex = z })
	end
	for i = 1, Cfg.MaxStars do
		local x = (i - 1) * (size + 2)
		star(f, x, 4)
		clips[i] = new("Frame", f, { BackgroundTransparency = 1, ClipsDescendants = true, Position = U2(x, 0), Size = U2(0, size), ZIndex = 5 })
		star(clips[i], 0, 5)
	end
	return f, function(n: number, share: number, time: number?)
		for i, c in clips do
			local to = U2(size * (if i <= n then 1 elseif i == n + 1 then math.clamp(share, 0, 1) else 0), size)
			if time and c.Size ~= to then
				Tween:Create(c, TweenInfo.new(time, Enum.EasingStyle.Quad), { Size = to }):Play()
			elseif not time then
				c.Size = to
			end
		end
	end
end
local function starsOf(name: string): (number, number)
	return me:GetAttribute("U_" .. name) or 0, me:GetAttribute("M_" .. name) or 0
end
local function first(): boolean -- nothing played yet: home shows only PLAY
	return me:GetAttribute("Played") == false
end
local function stars(n: number): string
	return string.rep("★", n) .. string.rep("☆", Cfg.MaxStars - n)
end
-- a unit card: rarity colour, the picture breaks out of the top
local function card(parent: Instance, kind: string, w: number, h: number, press: () -> ()): any
	local def = Cfg.Units[kind]
	local b = button(parent, Cfg.Rarity[def.Rarity].Color, U2(w, h), { Name = kind }, press)
	local clip = new("Frame", b, { BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = U2(w - 6, h), ZIndex = 2 })
	local pic = icon(clip, kind, w * 0.98, { AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1) })
	local foot = new("Frame", b, { BackgroundColor3 = INK, BackgroundTransparency = 0.2, BorderSizePixel = 0, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -8, 0, 20), ZIndex = 3 })
	new("UICorner", foot, { CornerRadius = UDim.new(0, 5) })
	return { b = b, pic = pic, foot = foot, kind = kind }
end

-- TOP: wave, base, boss, speed, gold
local top = new("Frame", root, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = U2(300, 80), Visible = false })
local waveText = text(top, "WAVE 1/8", 19, { Position = U2(0, 0) })
local function bar(y: number, color: Color3, h: number): (any, any)
	local back = new("Frame", top, { BackgroundColor3 = INK, BackgroundTransparency = 0.15, BorderSizePixel = 0, Position = U2(0, y), Size = UDim2.new(1, 0, 0, h) })
	new("UICorner", back, { CornerRadius = UDim.new(0, 6) })
	new("UIStroke", back, { Color = INK, Thickness = 2 })
	local fill = new("Frame", back, { BackgroundColor3 = color, BorderSizePixel = 0, Position = U2(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 2 })
	new("UICorner", fill, { CornerRadius = UDim.new(0, 5) })
	new("UIGradient", fill, { Rotation = 90, Color = ColorSequence.new(WHITE, rgb(190, 176, 196)) })
	return back, fill
end
local baseBack, baseFill = bar(24, rgb(240, 66, 74), 18)
local baseText = text(baseBack, "40", 14, { Size = UDim2.fromScale(1, 1) })
icon(baseBack, "Heart", 30, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
local baseScale = new("UIScale", baseBack, {})
function Hud.hurt() -- an enemy got in: the bar jumps and flashes
	baseScale.Scale, baseFill.BackgroundColor3 = 1.1, WHITE
	Tween:Create(baseScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	Tween:Create(baseFill, TweenInfo.new(0.3), { BackgroundColor3 = rgb(240, 66, 74) }):Play()
end
local bossBack, bossFill = bar(48, rgb(166, 96, 255), 20)
local bossName = text(bossBack, "", 14, { Position = U2(9, 0), Size = UDim2.new(1, -9, 1, 0), TextXAlignment = Enum.TextXAlignment.Left })
local bossHP = text(bossBack, "", 14, { Size = UDim2.new(1, -24, 1, 0), TextXAlignment = Enum.TextXAlignment.Right })
-- what a hit took stays bright for a moment, then runs after the bar
local bossLoss = new("Frame", bossBack, { BackgroundColor3 = rgb(255, 206, 246), BorderSizePixel = 0, Position = U2(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 1 })
new("UICorner", bossLoss, { CornerRadius = UDim.new(0, 5) })
local lossShown, lossWait, bossWas, marks = 1, 0, 1, {} :: any
local function bossMarks() -- one mark for every power that waits on the bar
	for _, m in marks do
		m.line:Destroy()
		m.gem:Destroy()
	end
	marks = {}
	for i, share in Cfg.Bag.At do
		local line = new("Frame", bossBack, { AnchorPoint = V2(0.5, 0), BackgroundColor3 = INK, BorderSizePixel = 0, Position = UDim2.new(share, 2 - 4 * share, 0, 2), Size = UDim2.new(0, 3, 1, -4), ZIndex = 3 })
		local gem = new("Frame", bossBack, { AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = GOLD, BorderSizePixel = 0, Position = UDim2.new(share, 2 - 4 * share, 1, 1), Size = U2(9, 9), Rotation = 45, ZIndex = 5 })
		new("UIStroke", gem, { Color = INK, Thickness = 1.5 })
		marks[i] = { line = line, gem = gem, share = share, scale = new("UIScale", gem, {}) }
	end
end
local function comma(n: number): string
	local s = tostring(math.ceil(n - 0.001))
	return if #s > 3 then `{s:sub(1, -4)},{s:sub(-3)}` else s
end
local function stepBoss(dt: number, share: number)
	if share < 0 then
		lossShown, bossWas, lossWait = 1, 1, 0
		return
	end
	bossHP.Text = comma(share * (State:GetAttribute("BossMax") or 0))
	if share < bossWas - 0.002 then
		lossWait = if lossShown - bossWas < 0.004 then 0.18 else lossWait
	end
	bossWas = share
	lossWait -= dt
	if lossWait <= 0 then
		lossShown = math.max(share, lossShown - math.max(0.12, (lossShown - share) * 7) * dt)
	end
	bossLoss.Size = UDim2.new(math.clamp(lossShown, 0, 1), -4, 1, -4)
	for _, m in marks do
		local open = share <= m.share
		if open ~= m.open then
			m.open = open
			m.gem.BackgroundColor3 = if open then rgb(120, 112, 140) else GOLD
			if open then -- the power comes now
				m.scale.Scale = 2.6
				Tween:Create(m.scale, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			end
		end
	end
end
local bossIcon = icon(bossBack, "Silbon", 40, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, 2, 0.5, 0) })
local speedBtn = button(root, BLUE, U2(64, 40), { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -12, 0, 8), Visible = false }, function()
	Act:FireServer("Speed")
end)
local speedText = text(speedBtn, "1x", 18, { Size = UDim2.new(1, 0, 1, -4) })
local musicBtn = button(root, BLUE, U2(40, 40), { AnchorPoint = V2(1, 0) }, function()
	Act:FireServer("Music")
end)
local musicIcon = icon(musicBtn, "Note", 30, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -2) })
local goldPill = new("Frame", root, { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = U2(112, 36) })
plate(goldPill, NAVY, 0.4)
local goldText = price(goldPill, "Gold", 18, { Position = U2(0, 4) })

-- BOTTOM: cards, coins, hint
local tray = new("Frame", root, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = U2(430, 88) })
new("UIListLayout", tray, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local coins = new("Frame", root, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -106), Size = U2(116, 32), Visible = false })
plate(coins, NAVY, 0.4)
local coinText = price(coins, "Coin", 18, { Position = U2(0, 2) })
local hint = text(root, "", 17, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -144), Size = U2(520, 22), TextColor3 = rgb(255, 232, 150) })
local placing: string?, placeAt: Vector3? = nil, nil
local windowOpen = false
local openUnits: () -> ()
local function coinsNow(): number
	return me:GetAttribute("Coins") or 0
end
local touch = function(): boolean
	return UIS.PreferredInput == Enum.PreferredInput.Touch
end
local yes, no: any, any
local function stopPlacing()
	placing, placeAt = nil, nil
	World.ghost(nil)
	yes.Visible, no.Visible = false, false
end
local function deny(why: string)
	Hud.toast(why, rgb(255, 120, 110))
	Art.sound("deny", 0.4)
end
local function confirm()
	if placing and placeAt then
		if not World.ghostAt(placeAt) then
			deny("Not here! Pick a green spot.")
			return
		end
		Act:FireServer("Place", placeAt, placing)
		stopPlacing()
	end
end
yes = button(root, GREEN, U2(112, 50), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 66, 1, -20), Visible = false }, confirm)
text(yes, "PLACE", 20, { Size = UDim2.new(1, 0, 1, -4) })
no = button(root, RED, U2(112, 50), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, -66, 1, -20), Visible = false }, function()
	stopPlacing()
end)
text(no, "CANCEL", 18, { Size = UDim2.new(1, 0, 1, -4) })
local function startPlacing(kind: string)
	if placing == kind then
		stopPlacing()
		return
	end
	if coinsNow() < Cfg.Units[kind].Cost then
		deny("Not enough coins!")
		return
	end
	stopPlacing()
	placing = kind
	World.ghost(kind)
	if touch() then
		yes.Visible, no.Visible = true, true
		local v = workspace.CurrentCamera.ViewportSize
		local mid = World.ground(V2(v.X * 0.5, v.Y * 0.45)) or Vector3.zero
		placeAt = mid
		for i = 0, 240 do -- the first free spot, going round from the middle of the screen
			local r, a = 0.9 * math.sqrt(i), i * 2.4
			local spot = Vector3.new(mid.X + r * math.cos(a), 0, mid.Z + r * math.sin(a))
			if World.ghostAt(spot) then
				placeAt = spot
				break
			end
		end
	end
end
local cards = {} :: any
local function phase(): string
	return State:GetAttribute("Phase") or "Ready"
end
local function rebuildTray()
	for _, c in cards do
		c.b:Destroy()
	end
	cards = {}
	for i, kind in Cfg.UnitOrder do
		if me:GetAttribute("E_" .. kind) then
			local c
			c = card(tray, kind, 76, 80, function()
				if phase() == "Ready" then
					openUnits()
				elseif phase() ~= "Result" then
					startPlacing(kind)
				end
			end)
			c.b.LayoutOrder = i
			c.price = price(c.foot, "Coin", 14, { Size = UDim2.fromScale(1, 1) })
			c.price.Text = tostring(Cfg.Units[kind].Cost)
			c.pick = c.b:FindFirstChildOfClass("UIStroke")
			table.insert(cards, c)
			c.key = text(c.b, tostring(#cards), 13, { Size = U2(16, 16), Position = U2(4, 3) })
		end
	end
end

-- UNIT PANEL: opens when you tap a unit
local panel = new("Frame", root, { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -12, 0, 56), Size = U2(206, 214), Visible = false, Active = true })
plate(panel, NAVY, 0.4)
panel.BackgroundTransparency = 0.06
local pIcon = icon(panel, "Llanero", 62, { Position = U2(6, 4) })
local pName = text(panel, "", 18, { Position = U2(70, 8), Size = U2(110, 20), TextXAlignment = Enum.TextXAlignment.Left, TextScaled = false })
local pLevel = text(panel, "", 13, { Position = U2(70, 30), Size = U2(130, 16), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD })
local pStar = text(panel, "", 14, { Position = U2(70, 47), Size = U2(130, 16), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rgb(255, 206, 70) })
local rows = {}
for i, n in { "Damage", "Speed", "Range" } do
	local y = 70 + (i - 1) * 21
	text(panel, n, 14, { Position = U2(12, y), Size = U2(70, 18), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(190, 198, 226) })
	rows[n] = text(panel, "", 14, { Position = U2(74, y), Size = U2(120, 18), TextXAlignment = Enum.TextXAlignment.Right, RichText = true, FontFace = BOLD })
end
local upBtn = button(panel, GREEN, U2(182, 40), { Position = U2(12, 136) }, function()
	local id = World.selected
	if id then
		local u = World.units[id]
		local cost = u and Cfg.Units[u.kind].Up[u.level]
		if cost and coinsNow() < cost then
			deny("Not enough coins!")
		else
			Act:FireServer("Upgrade", id)
		end
	end
end)
local upWord = text(upBtn, "UPGRADE", 15, { Position = U2(12, 8), Size = U2(90, 20), TextXAlignment = Enum.TextXAlignment.Left })
local upPrice, upRow = price(upBtn, "Coin", 16, { Position = U2(96, 7), Size = U2(84, 22) })
local sellBtn = button(panel, RED, U2(182, 34), { Position = U2(12, 180) }, function()
	if World.selected then
		Act:FireServer("Sell", World.selected)
		Art.sound("sell", 0.45)
	end
end)
local sellText = price(sellBtn, "Coin", 14, { Position = U2(0, 5), Size = UDim2.new(1, 0, 0, 20) }, "SELL")
local x = button(panel, RED, U2(40, 40), { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, -10, 0, 8) }, function()
	World.select(nil)
end)
text(x, "X", 16, { Size = UDim2.new(1, 0, 1, -4) })
local function short(n: number): string
	return if n % 1 < 0.05 then tostring(math.floor(n + 0.5)) else string.format("%.1f", n)
end
local function drawPanel()
	local id = World.selected
	local u = id and World.units[id]
	panel.Visible = u ~= nil and phase() ~= "Result"
	if not u then
		return
	end
	local def, lv = Cfg.Units[u.kind], u.level
	local mine, cost = u.owner == me.UserId, def.Up[lv]
	Art.icon(pIcon, u.kind)
	pName.Text, pName.TextColor3 = def.Name, Cfg.Rarity[def.Rarity].Color:Lerp(WHITE, 0.35)
	pLevel.Text, pStar.Text = if cost then `Level {lv} of 4` else "MAX LEVEL", stars(u.star)
	local boost = 1 + Cfg.StarPower * (u.star - 1)
	local function row(n: string, a: number, b: number?)
		rows[n].Text = if b and short(b) ~= short(a) then `{short(a)} <font color="#6CF08A">→ {short(b)}</font>` else short(a)
	end
	row("Damage", def.Damage[lv] * boost, cost and def.Damage[lv + 1] * boost)
	row("Speed", 1 / def.Rate[lv], cost and 1 / def.Rate[lv + 1])
	row("Range", def.Range[lv] / Cfg.Scale, cost and def.Range[lv + 1] / Cfg.Scale)
	upBtn.Visible, sellBtn.Visible = mine and cost ~= nil, mine
	if cost then
		upPrice.Text = tostring(cost)
		upBtn.BackgroundColor3 = if coinsNow() >= cost then GREEN else GREY
	end
	sellBtn.Position = U2(12, if cost and mine then 180 else 140)
	panel.Size = U2(206, if not mine then 140 elseif cost then 223 else 183)
	sellText.Text = tostring(math.floor(u.spent * Cfg.SellBack))
end

-- WORDS on screen, one at a time
local toastText = text(root, "", 18, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -170), Size = U2(600, 24), TextTransparency = 1 })
local toastStroke, toastId = toastText:FindFirstChildOfClass("UIStroke"), 0
toastStroke.Transparency = 1
function Hud.toast(s: string, color: Color3?, stay: number?)
	toastId += 1
	local id = toastId
	toastText.Text, toastText.TextColor3 = s, color or WHITE
	toastText.TextTransparency, toastStroke.Transparency = 0, 0
	task.delay(stay or 1.6, function()
		if id == toastId then
			Tween:Create(toastText, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			Tween:Create(toastStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
	end)
end
local banner = text(root, "", 44, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.33), Size = U2(600, 54), Visible = false })
local bannerScale, bannerId = new("UIScale", banner, {}), 0
function Hud.banner(s: string, color: Color3)
	bannerId += 1
	local id = bannerId
	banner.Text, banner.TextColor3, banner.Visible, bannerScale.Scale = s, color, true, 0.6
	Tween:Create(bannerScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(1.4, function()
		if id == bannerId then
			banner.Visible = false
		end
	end)
end

-- WINDOWS
local blur = new("BlurEffect", Lighting, { Name = "LTD_Blur", Size = 0 })
local dim = new("TextButton", popGui, { Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(10, 8, 22), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 0 })
pop.ZIndex = 1
local current: any = nil
local function closeWindow()
	if current then
		current:Destroy()
		current = nil
	end
	windowOpen, dim.Visible = false, false
	Tween:Create(blur, TweenInfo.new(0.15), { Size = 0 }):Play()
end
local function window(w: number, h: number, title: string?): any
	closeWindow()
	windowOpen, dim.Visible, dim.BackgroundTransparency = true, true, 0.45
	Tween:Create(blur, TweenInfo.new(0.15), { Size = 14 }):Play()
	local f = new("Frame", pop, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = U2(w, h), BackgroundTransparency = 1 })
	local s = new("UIScale", f, { Scale = 0.88 })
	Tween:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if title then
		text(f, title, 30, { Position = U2(4, 0), Size = U2(300, 34), TextXAlignment = Enum.TextXAlignment.Left })
		local c = button(f, RED, U2(38, 38), { AnchorPoint = V2(1, 0), Position = UDim2.new(1, 0, 0, -2) }, closeWindow)
		text(c, "X", 18, { Size = UDim2.new(1, 0, 1, -4) })
	end
	current = f
	return f
end
local function chance(kind: string): string
	for _, o in Cfg.CrateOdds do
		if o[1] == kind then
			return `{o[2]}% in the chest`
		end
	end
	return if Cfg.Legends[kind] then Cfg.statueLine(kind, function(k)
		return me:GetAttribute(k)
	end) else "Your first unit"
end
function openUnits()
	local f = window(660, 246, "YOUR UNITS")
	text(f, `Tap to bring or leave. You can bring {Cfg.Loadout}.`, 14, { Position = U2(230, 12), Size = U2(330, 18), FontFace = BOLD, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rgb(206, 212, 236) })
	for i, kind in Cfg.UnitOrder do
		local def, have = Cfg.Units[kind], me:GetAttribute("U_" .. kind)
		local c
		c = card(f, kind, 86, 122, function()
			if have then
				Act:FireServer("Equip", kind)
				task.delay(0.15, function()
					if current == f then
						c.show()
					end
				end)
			else
				Hud.toast(chance(kind))
			end
		end)
		c.b.Position = U2(4 + (i - 1) * 94, 70)
		local word = text(c.foot, "", 10, { Size = UDim2.fromScale(1, 1) })
		function c.show()
			local on = me:GetAttribute("E_" .. kind)
			word.Text = if not have then "LOCKED" elseif on then "IN TEAM" else "TAP TO BRING"
			word.TextColor3 = if on then rgb(120, 245, 140) else WHITE
		end
		c.show()
		if not have then
			c.b.BackgroundColor3, c.pic.ImageColor3 = GREY, rgb(26, 20, 40)
		end
		text(f, def.Name, 13, { Position = U2((i - 1) * 94, 196), Size = U2(94, 16) })
		text(f, if have then stars(have) else chance(kind), if have then 14 else 10, { Position = U2((i - 1) * 94 + 4, 213), Size = U2(86, 28), FontFace = BOLD, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = if have then rgb(255, 206, 70) else rgb(206, 212, 236) })
	end
end
-- the prize card used by the chest and by winning a legend
local function prize(f: any, kind: string, y: number, isNew: boolean, star: number, full: boolean): any
	local def = Cfg.Units[kind]
	local c = card(f, kind, 128, 150, function() end)
	c.b.AnchorPoint, c.b.Position = V2(0.5, 0), UDim2.new(0.5, 0, 0, y)
	text(c.foot, def.Rarity:upper(), 13, { Size = UDim2.fromScale(1, 1), TextColor3 = Cfg.Rarity[def.Rarity].Color:Lerp(WHITE, 0.3) })
	c.b.Squish.Scale = 0.2
	Tween:Create(c.b.Squish, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	text(f, def.Name, 26, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, y + 156), Size = U2(320, 30) })
	if isNew or full then
		text(f, if isNew then "NEW UNIT!" else `Already full: +{Cfg.CopyGold} gold`, 16, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, y + 186), Size = U2(320, 20), TextColor3 = if isNew then rgb(120, 245, 140) else rgb(255, 206, 70) })
	else
		local _, set = starBar(f, 26, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, y + 184) })
		set(star - 1, 0)
		task.delay(0.45, set, star, 0, 0.35)
	end
	return c
end
local opening = false
local function openChest()
	local f = window(430, 300, "CHEST")
	local pic = icon(f, "Chest", 190, { Position = U2(0, 50) })
	text(f, "What can be inside", 15, { Position = U2(206, 48), Size = U2(220, 18), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
	for i, o in Cfg.CrateOdds do
		local y, def = 72 + (i - 1) * 36, Cfg.Units[o[1]]
		local line = new("Frame", f, { Position = U2(204, y), Size = U2(222, 33) })
		plate(line, Cfg.Rarity[def.Rarity].Color:Lerp(NAVY, 0.55), 0.35)
		icon(line, o[1], 32, { Position = U2(4, -3) })
		text(line, def.Name, 15, { Position = U2(42, 4), Size = U2(110, 20), TextXAlignment = Enum.TextXAlignment.Left })
		text(line, `{o[2]}%`, 15, { Position = U2(150, 4), Size = U2(62, 20), TextXAlignment = Enum.TextXAlignment.Right })
	end
	local b
	b = button(f, GOLD, U2(200, 50), { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 240) }, function()
		if opening then
			return
		end
		if (me:GetAttribute("Gold") or 0) < Cfg.CrateCost then
			Hud.toast(`You need {Cfg.CrateCost} gold. Win gold by playing!`)
			Art.sound("deny", 0.4)
			return
		end
		opening = true
		Act:FireServer("Crate")
		Art.sound("creak", 0.5)
		task.spawn(function() -- the chest shakes until the server has answered
			local t = os.clock()
			while opening and pic.Parent and os.clock() - t < 3 do
				pic.Rotation = if Gui.ReducedMotionEnabled then 0 else 7 * math.sin((os.clock() - t) * 42)
				task.wait()
			end
			opening = false
		end)
	end)
	price(b, "Gold", 20, { Position = U2(0, 9) }, "OPEN").Text = tostring(Cfg.CrateCost)
	text(f, "Gold comes from playing. No Robux.", 13, { Position = U2(0, 294), Size = U2(430, 16), FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
end
function Hud.crate(e: any)
	task.wait(0.8)
	opening = false
	local f = window(340, 290)
	prize(f, e.kind, 6, e.new, e.star, e.full)
	Art.sound("prize", 0.55)
	local b = button(f, GREEN, U2(150, 46), { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 240) }, closeWindow)
	text(b, "NICE!", 20, { Size = UDim2.new(1, 0, 1, -4) })
end
function Hud.finish(e: any)
	stopPlacing()
	World.select(nil)
	World.look(e.win)
	task.wait(if e.win then math.max(1.8, 3.4 - (os.clock() - (World.FellAt or 0))) else 0.8) -- first he falls
	if phase() ~= "Result" then
		return
	end
	local seen = false
	if e.drop and e.new then -- the legend joins you: a scene of its own, only the first time
		local gone = State:GetAttributeChangedSignal("Phase"):Once(Boss.skip)
		World.look(false)
		seen = Boss.play(nil, true)
		gone:Disconnect()
		if phase() ~= "Result" then -- a friend has already gone on
			Hud.toast(`{Cfg.Units[e.kind].Name} is yours now!`, rgb(255, 214, 80), 4)
			return
		end
		local white = new("Frame", popGui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 248, 230), BorderSizePixel = 0, ZIndex = 50, BackgroundTransparency = if seen then 0 else 1 })
		Tween:Create(white, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
		task.delay(0.5, white.Destroy, white)
	end
	if not seen or me:GetAttribute("NoMusic") then -- the scene ends on its own last chord
		Art.sound(if e.win then "win" else "lose", 0.6)
	end
	local f = window(460, if e.drop then 372 else 278)
	text(f, if e.win then "YOU WIN!" else "BASE LOST", 46, { Size = UDim2.new(1, 0, 0, 52), TextColor3 = if e.win then rgb(255, 214, 80) else rgb(255, 120, 110) })
	local y = 58
	if e.drop then
		prize(f, Cfg.Legend, y, e.new, e.star, e.full)
		y += 212
	else
		local have, miss = starsOf(Cfg.Legend)
		text(f, if not e.win then `You reached wave {e.wave} of {#Cfg.Waves}. Upgrade more!` elseif have == 0 then Cfg.Away elseif have >= Cfg.MaxStars then `You beat {Cfg.Units[Cfg.Legend].Name} again!` else `You beat {Cfg.Units[Cfg.Legend].Name}! No new star this time.`, 18, { Position = U2(0, y), Size = UDim2.new(1, 0, 0, 22) })
		local _, set = starBar(f, 38, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, y + 28) })
		set(have, (if e.win then miss - 1 else miss) / Cfg.DropSure)
		if e.win then -- this win counts: the next star fills up
			task.delay(0.5, set, have, miss / Cfg.DropSure, 0.5)
		end
		text(f, `{Cfg.nextStar(have, miss)} {if have < Cfg.MaxStars and miss < Cfg.DropSure - 1 then `{math.floor(Cfg.DropChance * 100)}% each win.` else ""}`, 16, { Position = U2(0, y + 70), Size = UDim2.new(1, 0, 0, 18), FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
		y += 96
	end
	local g = price(f, "Gold", 24, { Position = U2(0, y) })
	g.Text = `+{e.gold} gold`
	y += 44
	local a = button(f, GREEN, U2(190, 52), { Position = U2(236, y) }, function()
		closeWindow()
		Act:FireServer("Play")
	end)
	text(a, "PLAY AGAIN", 20, { Size = UDim2.new(1, 0, 1, -4) })
	local h = button(f, if e.opens then GOLD else BLUE, U2(190, 52), { Position = U2(34, y) }, function()
		closeWindow()
		Act:FireServer("Home")
		if e.opens then -- straight to the map of the next legend
			Act:FireServer("Pick", e.opens)
		end
	end)
	if e.opens then
		icon(h, e.opens, 60, { Position = U2(4, -12) })
		text(h, "NEW LEGEND", 12, { Position = U2(62, 7), Size = U2(124, 14) })
		text(h, Cfg.Legends[e.opens].Title, 17, { Position = U2(62, 22), Size = U2(124, 20) })
	else
		text(h, "HOME", 20, { Size = UDim2.new(1, 0, 1, -4) })
	end
end

-- HOME
local home = new("Frame", root, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false })
-- one slim line on top: the legends stand below it
local title = text(home, "", 34, { Position = U2(0, 4), Size = UDim2.new(1, 0, 0, 38), TextColor3 = rgb(255, 236, 206) })
local under = text(home, "", 16, { Position = U2(0, 41), Size = UDim2.new(1, 0, 0, 20), TextColor3 = rgb(255, 196, 110) })
local starRow = new("Frame", home, { BackgroundTransparency = 1, Position = U2(0, 40), Size = UDim2.new(1, 0, 0, 22) })
new("UIListLayout", starRow, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local _, setStars = starBar(starRow, 22, { LayoutOrder = 1 })
local starLine = text(starRow, "", 14, { LayoutOrder = 2, Size = U2(0, 20), AutomaticSize = Enum.AutomaticSize.X, TextColor3 = rgb(255, 214, 130) })
local play = button(home, GREEN, U2(180, 62), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -112) }, function()
	Act:FireServer("Play")
end)
text(play, "PLAY", 32, { Size = UDim2.new(1, 0, 1, -5) })
local chest = button(home, GOLD, U2(116, 52), { AnchorPoint = V2(1, 1), Position = UDim2.new(0.5, -104, 1, -114) }, openChest)
icon(chest, "Chest", 58, { Position = U2(-8, -12) })
text(chest, "CHEST", 17, { Position = U2(44, 14), Size = U2(68, 20) })
local ready = new("Frame", chest, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, -4, 0, 2), Size = U2(24, 24), BackgroundColor3 = RED, ZIndex = 6 })
new("UICorner", ready, { CornerRadius = UDim.new(1, 0) })
new("UIStroke", ready, { Color = INK, Thickness = 2 })
text(ready, "1", 14, { Size = UDim2.fromScale(1, 1), ZIndex = 7 })
local units = button(home, BLUE, U2(116, 52), { AnchorPoint = V2(0, 1), Position = UDim2.new(0.5, 104, 1, -114) }, function()
	openUnits()
end)
text(units, "UNITS", 19, { Size = UDim2.new(1, 0, 1, -4) })

-- LEGENDS: one tile each on the left edge
local function choose(name: string)
	local need = Cfg.Legends[name].Need
	if need and (me:GetAttribute("W_" .. need) or 0) == 0 then
		deny(`Beat {Cfg.Units[need].Name} first!`)
	else
		Act:FireServer("Pick", name)
	end
end
local tiles = {}
for i, name in Cfg.LegendOrder do
	local l = Cfg.Legends[name]
	local b = button(home, NAVY, U2(148, 58), { Name = name, Position = U2(14, 62 + (i - 1) * 68) }, function()
		choose(name)
	end)
	local clip = new("Frame", b, { BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 3, 1, -5), Size = U2(56, 66), ZIndex = 2 })
	local pic = icon(clip, name, 60, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, 2) })
	text(b, l.Title, 14, { Position = U2(60, 10), Size = U2(84, 18), TextXAlignment = Enum.TextXAlignment.Left })
	local note = text(b, "", 11, { Position = U2(60, 29), Size = U2(86, 14), FontFace = BOLD, TextXAlignment = Enum.TextXAlignment.Left })
	local dot = new("Frame", b, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, -10, 0, 2), Size = U2(40, 20), BackgroundColor3 = RED, ZIndex = 6 })
	new("UICorner", dot, { CornerRadius = UDim.new(0, 6) })
	new("UIStroke", dot, { Color = INK, Thickness = 2 })
	text(dot, "NEW", 12, { Size = UDim2.fromScale(1, 1), ZIndex = 7 })
	tiles[name] = { b = b, pic = pic, note = note, dot = dot, edge = b:FindFirstChildOfClass("UIStroke") }
end
local function drawTiles()
	for name, q in tiles do
		local need, wins, on = Cfg.Legends[name].Need, me:GetAttribute("W_" .. name) or 0, Cfg.Legend == name
		local open = not need or (me:GetAttribute("W_" .. need) or 0) > 0
		q.b.Visible = me:GetAttribute("Gold") ~= nil and not first()
		q.b.BackgroundColor3 = if on then BLUE elseif open then NAVY else GREY
		q.edge.Color, q.edge.Thickness = if on then WHITE else INK, if on then 3 else 2.5
		q.pic.ImageColor3 = if open then WHITE else rgb(26, 20, 40)
		q.note.Text = if not open then `Beat {Cfg.Units[need].Name}` elseif wins > 0 then `Beaten {wins}x` else "Not beaten yet"
		q.dot.Visible = open and need ~= nil and wins == 0 and not on
	end
end
local curtain = new("Frame", me.PlayerGui:FindFirstChild("LTDCurtain") or new("ScreenGui", me.PlayerGui, { Name = "LTDCurtain", ResetOnSpawn = false, DisplayOrder = 5, ScreenInsets = Enum.ScreenInsets.None }), { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BackgroundTransparency = 1, BorderSizePixel = 0 })
function Hud.curtain() -- hides the moment the other map comes in and its shadows are worked out
	curtain.BackgroundTransparency = 0
	Tween:Create(curtain, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.9), { BackgroundTransparency = 1 }):Play()
end
function Hud.legend()
	bossName.Text, title.Text, under.Text = Cfg.Title, Cfg.Title, Cfg.Home
	Art.icon(bossIcon, Cfg.Legend)
	bossMarks()
end
Hud.legend()

-- INPUT on the map
local function tap(at: Vector2)
	if home.Visible and not first() then -- a legend at home: the chosen one greets you, another one takes you to its map
		local name = Home.pick(at)
		if name and name ~= Cfg.Legend then
			Art.sound("click", 0.35)
			choose(name)
		elseif name and (me:GetAttribute("U_" .. name) or 0) > 0 then
			if Home.greet(name) and Art.Home[name].Whistle then
				Hud.whistleSound()
			end
		end
		return
	end
	if windowOpen or phase() == "Ready" or phase() == "Result" or Boss.Playing then
		return
	end
	if placing then
		placeAt = World.ground(at) or placeAt
		if not touch() then
			confirm()
		end
	else
		World.select(World.pick(at))
	end
end
UIS.InputBegan:Connect(function(i, used)
	if used then
		return
	end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		tap(UIS:GetMouseLocation())
	elseif i.KeyCode == Enum.KeyCode.Q then
		stopPlacing()
		World.select(nil)
	elseif i.KeyCode.Value >= Enum.KeyCode.One.Value and i.KeyCode.Value <= Enum.KeyCode.Five.Value then
		local c = cards[i.KeyCode.Value - Enum.KeyCode.One.Value + 1]
		if c and phase() ~= "Ready" and phase() ~= "Result" and not windowOpen then
			startPlacing(c.kind)
		end
	elseif i.KeyCode == Enum.KeyCode.E and panel.Visible and upBtn.Visible and World.selected then
		Act:FireServer("Upgrade", World.selected)
	end
end)
UIS.TouchTapInWorld:Connect(function(at: Vector2, used: boolean)
	if not used then
		tap(at) -- already counts the top bar
	end
end)

local function saveNote()
	if me:GetAttribute("Saves") == false then
		Hud.toast(if game:GetService("RunService"):IsStudio() then "Studio test: progress is not saved" else "Your progress did not load. This visit is not saved.", rgb(255, 200, 120), 7)
	end
end
me:GetAttributeChangedSignal("Saves"):Connect(saveNote)
saveNote()
local wasPhase, at, shownCoins = "", 0, 0
function Hud.step(dt: number)
	stepBoss(dt, State:GetAttribute("Boss") or -1)
	if placing then
		if not touch() then
			placeAt = World.ground(UIS:GetMouseLocation()) or placeAt
		end
		if placeAt then
			World.ghostAt(placeAt)
		end
	end
	at += dt
	if at < 0.07 then
		return
	end
	at = 0
	local p = phase()
	if p ~= wasPhase then
		if p == "Ready" or p == "Result" then
			stopPlacing()
			World.select(nil)
		end
		if wasPhase == "Result" or p == "Ready" or p == "Count" then
			closeWindow()
		end
		wasPhase = p
	end
	local playing = p ~= "Ready" and p ~= "Result"
	home.Visible, top.Visible, speedBtn.Visible = p == "Ready" and not windowOpen, playing, playing
	local loaded = me:GetAttribute("Gold") ~= nil
	play.TextLabel.Text = if loaded then "PLAY" else "LOADING"
	play.TextLabel.TextSize = if loaded then 32 else 24
	local full = loaded and not first()
	chest.Visible, units.Visible = full, full
	goldPill.Visible = p == "Ready" and full
	under.Visible, starRow.Visible = not full, full
	if home.Visible then
		drawTiles()
		local have, miss = starsOf(Cfg.Legend)
		setStars(have, miss / Cfg.DropSure)
		starLine.Text = Cfg.nextStar(have, miss)
	end
	musicBtn.Visible, musicBtn.Position = loaded and (full or p ~= "Ready"), UDim2.new(1, if playing then -84 elseif p == "Ready" then -132 else -12, 0, if playing then 8 else 6)
	Art.icon(musicIcon, if me:GetAttribute("NoMusic") then "Mute" else "Note")
	toastText.Position = UDim2.new(0.5, 0, 1, if p == "Ready" and not windowOpen then -186 else -170)
	local aiming = placing ~= nil and touch() -- on a phone the two buttons take the place of the cards
	coins.Visible, tray.Visible = playing and not aiming, (playing or p == "Ready" and full) and not windowOpen and not aiming
	hint.Position = UDim2.new(0.5, 0, 1, if aiming then -80 else -144)
	local gold = me:GetAttribute("Gold") or 0
	goldText.Text = tostring(gold)
	ready.Visible = gold >= Cfg.CrateCost
	ready.TextLabel.Text = tostring(gold // Cfg.CrateCost)
	local c = coinsNow()
	shownCoins = if math.abs(c - shownCoins) < 2 then c else shownCoins + (c - shownCoins) * 0.5
	coinText.Text = tostring(math.floor(shownCoins + 0.5))
	for _, q in cards do
		local can = p == "Ready" or c >= Cfg.Units[q.kind].Cost
		q.pic.ImageColor3 = if can then WHITE else rgb(120, 116, 140)
		q.b.BackgroundColor3 = if can then Cfg.Rarity[Cfg.Units[q.kind].Rarity].Color else GREY
		q.pick.Color, q.pick.Thickness = if placing == q.kind then WHITE else INK, if placing == q.kind then 4 else 2.5
		q.key.Visible = playing and UIS.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		q.price.TextColor3 = if can then WHITE else rgb(255, 130, 120)
	end
	if playing then
		waveText.Text = if (State:GetAttribute("Wave") or 0) == 0 then "GET READY" else `WAVE {State:GetAttribute("Wave")}/{#Cfg.Waves}`
		waveText.TextColor3 = if State:GetAttribute("Wave") == #Cfg.Waves then rgb(255, 92, 88) else WHITE
		local hp, boss = State:GetAttribute("BaseHP") or 0, State:GetAttribute("Boss") or -1
		baseFill.Size = UDim2.new(math.clamp(hp / Cfg.BaseHP, 0, 1), -4, 1, -4)
		baseText.Text = `{hp}`
		bossBack.Visible = boss >= 0
		bossFill.Size = UDim2.new(math.clamp(boss, 0, 1), -4, 1, -4)
		speedText.Text = `{State:GetAttribute("Speed") or 1}x`
	end
	hint.Text = if not playing then "" elseif placing and touch() then "Tap the map to move it" elseif placing then "Click the ground to place.  Q = cancel" elseif next(World.units) == nil then (if touch() then "Tap a card to place your first unit!" else "Pick a card, then click the ground!") else ""
	drawPanel()
end
for _, k in Cfg.UnitOrder do
	me:GetAttributeChangedSignal("E_" .. k):Connect(rebuildTray)
end
rebuildTray()
function Hud.whistleSound()
	local s = new("Sound", game:GetService("SoundService"), { SoundId = Art.Whistle, Volume = 0.5 })
	s:Play()
	game:GetService("Debris"):AddItem(s, 5)
end
return Hud
