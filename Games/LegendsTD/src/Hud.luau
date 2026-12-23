--!strict
-- Hud: every button, bar and window. Sizes are points on a 760 x 400 screen, scaled to the real one.
local Players, UIS, Gui, Tween, Lighting = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("GuiService"), game:GetService("TweenService"), game:GetService("Lighting")
local LTD = script.Parent
local Cfg, Art, World, Boss, Home = require(LTD:WaitForChild("Config")) :: any, require(LTD:WaitForChild("Art")) :: any, require(LTD:WaitForChild("World")) :: any, require(LTD:WaitForChild("BossScene")) :: any, require(LTD:WaitForChild("Home")) :: any
local Reveal = require(LTD:WaitForChild("Reveal")) :: any
local Goals, FX, Store = require(LTD:WaitForChild("Goals")) :: any, require(LTD:WaitForChild("FX")) :: any, require(LTD:WaitForChild("Store")) :: any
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
	local g = new("ScreenGui", me:WaitForChild("PlayerGui"), { Name = name, ResetOnSpawn = false, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, ClipToDeviceSafeArea = false })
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
-- one finish for all plates: the colour is lit at the top and falls to nearly black, a bright rim in the same colour, a dark line around it.
-- "go" = the one thing to press: it stays bright and its rim is white. "glass" = only a dark plate you can see through
local DEEP = rgb(12, 11, 20)
local function paint(o: any, color: Color3, look: string?)
	look = look or o:GetAttribute("Look") or ""
	o:SetAttribute("Look", look)
	local go, glass = look == "go", look == "glass"
	o.BackgroundColor3 = WHITE
	o.Fill.Color = if go
		then ColorSequence.new({ ColorSequenceKeypoint.new(0, color:Lerp(WHITE, 0.24)), ColorSequenceKeypoint.new(0.5, color), ColorSequenceKeypoint.new(1, color:Lerp(DEEP, 0.28)) })
		elseif glass then ColorSequence.new(DEEP:Lerp(color, 0.35), DEEP)
		else ColorSequence.new({ ColorSequenceKeypoint.new(0, color:Lerp(WHITE, 0.06)), ColorSequenceKeypoint.new(0.45, color:Lerp(DEEP, 0.32)), ColorSequenceKeypoint.new(1, color:Lerp(DEEP, 0.8)) })
	o.Rim.Color = if go then WHITE else color:Lerp(WHITE, if glass then 0.3 else 0.5)
end
local function plate(o: any, color: Color3, look: string?)
	o.BorderSizePixel, o.BackgroundTransparency = 0, if look == "glass" then 0.16 else 0.04
	new("UICorner", o, { CornerRadius = UDim.new(0, 7) })
	new("UIGradient", o, { Name = "Fill", Rotation = 90 })
	new("UIStroke", o, { Name = "Edge", Color = INK, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, ZIndex = 1 })
	new("UIStroke", o, { Name = "Rim", Thickness = if look == "go" then 2.6 else 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderStrokePosition = Enum.BorderStrokePosition.Inner, ZIndex = 2 })
	paint(o, color, look or "")
end
local function button(parent: Instance, color: Color3, size: UDim2, props: any, press: () -> (), look: string?): any
	local b = new("TextButton", parent, { AutoButtonColor = false, Text = "", Size = size, ZIndex = 3 })
	plate(b, color, look)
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
local function mine(k: string): any
	return me:GetAttribute(k)
end
local function first(): boolean -- nothing played yet: home shows only PLAY
	return me:GetAttribute("Played") == false
end
-- small finishes. Notch = a white corner, line = a thin second line inside, strip = a dark band behind words that fades out at both ends
local function notch(o: any)
	local n = new("Frame", o, { Name = "Notch", BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = U2(4, 4), Size = U2(11, 11), ZIndex = 3 })
	new("UIGradient", n, { Rotation = 45, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.49, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }) })
end
local function line(o: any)
	local f = new("Frame", o, { Name = "Line", BackgroundTransparency = 1, Position = U2(5, 5), Size = UDim2.new(1, -10, 1, -10), ZIndex = 2 })
	new("UICorner", f, { CornerRadius = UDim.new(0, 4) })
	new("UIStroke", f, { Color = WHITE, Transparency = 0.72, Thickness = 1 })
end
local function strip(parent: Instance, props: any): any
	local f = new("Frame", parent, { BackgroundColor3 = DEEP, BorderSizePixel = 0, ZIndex = 1 })
	new("UIGradient", f, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.86), NumberSequenceKeypoint.new(0.24, 0.52), NumberSequenceKeypoint.new(0.36, 0.26), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(0.64, 0.26), NumberSequenceKeypoint.new(0.76, 0.52), NumberSequenceKeypoint.new(0.88, 0.86), NumberSequenceKeypoint.new(1, 1) }) })
	for k, v in props do
		f[k] = v
	end
	return f
end
local function glass(parent: Instance, x: number, y: number, w: number, h: number): any
	local f = new("Frame", parent, { Position = U2(x, y), Size = U2(w, h) })
	plate(f, NAVY, "glass")
	return f
end
local function shine(o: any) -- a light runs over it now and then: only for the thing to press
	if Gui.ReducedMotionEnabled then
		return
	end
	local f = new("Frame", o, { Name = "Shine", BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = U2(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 3 })
	new("UICorner", f, { CornerRadius = UDim.new(0, 5) })
	local g = new("UIGradient", f, { Rotation = 18, Offset = V2(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) })
	Tween:Create(g, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 3), { Offset = V2(1, 0) }):Play()
end
local function badge(parent: Instance, s: string, color: Color3, w: number): any
	local d = new("Frame", parent, { AnchorPoint = V2(0.5, 0.5), Size = U2(w, 22), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 6 })
	new("UICorner", d, { CornerRadius = UDim.new(0, 6) })
	new("UIStroke", d, { Color = INK, Thickness = 2 })
	text(d, s, 13, { Size = UDim2.fromScale(1, 1), ZIndex = 7 })
	return d
end
local function mark(parent: Instance, sign: string): any -- a small sign on the top right corner of a card
	return icon(parent, sign, 24, { Name = sign, AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, -5, 0, 5), ZIndex = 6 })
end
-- a unit card: rarity colour, the picture breaks out of the top, a dark foot. bare = only the picture
local function card(parent: Instance, kind: string, w: number, h: number, press: () -> (), bare: boolean?): any
	local def = Cfg.Units[kind]
	local b = button(parent, Cfg.Rarity[def.Rarity].Color, U2(w, h), { Name = kind }, press)
	local size = math.min(w, h) * 0.98
	local clip = new("Frame", b, { BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, if bare then -3 else -22), Size = U2(w - 6, h), ZIndex = 2 })
	local pic = icon(clip, kind, size, { AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1) })
	if bare then
		return { b = b, pic = pic, kind = kind }
	end
	line(b)
	local foot = new("Frame", b, { BackgroundColor3 = DEEP, BorderSizePixel = 0, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3), Size = UDim2.new(1, -6, 0, 24), ZIndex = 3 })
	new("UICorner", foot, { CornerRadius = UDim.new(0, 4) })
	new("UIGradient", foot, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(0.35, 0.15), NumberSequenceKeypoint.new(1, 0) }) })
	return { b = b, pic = pic, foot = foot, kind = kind }
end

-- TOP: wave, base, boss, speed, gold
local top = new("Frame", root, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = U2(370, 80), Visible = false })
local MID = 226
local function side3(x: number, word: string): (any, any) -- a small word over a big number, left and right of the bar
	return text(top, word, 11, { Position = U2(x, 0), Size = U2(68, 13), FontFace = BOLD, TextColor3 = rgb(214, 220, 240) }), text(top, "", 20, { Position = U2(x, 12), Size = U2(68, 24) })
end
local _, waveText = side3(0, "Wave")
local leftWord, leftText = side3(302, "Enemies")
text(top, "Base Health", 11, { Position = U2(72, 0), Size = U2(MID, 13), FontFace = BOLD, TextColor3 = rgb(214, 220, 240) })
local function bar(y: number, color: Color3, h: number): (any, any)
	local back = new("Frame", top, { BackgroundColor3 = DEEP, BackgroundTransparency = 0.1, BorderSizePixel = 0, Position = U2(72, y), Size = U2(MID, h) })
	new("UICorner", back, { CornerRadius = UDim.new(0, 5) })
	new("UIStroke", back, { Color = INK, Thickness = 2 })
	new("UIStroke", back, { Name = "Rim", Color = color:Lerp(WHITE, 0.55), Thickness = 1.2, Transparency = 0.25, BorderStrokePosition = Enum.BorderStrokePosition.Inner, ZIndex = 2 })
	local fill = new("Frame", back, { BackgroundColor3 = color, BorderSizePixel = 0, Position = U2(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 2 })
	new("UICorner", fill, { CornerRadius = UDim.new(0, 4) })
	new("UIGradient", fill, { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.5, rgb(236, 232, 240)), ColorSequenceKeypoint.new(1, rgb(150, 140, 166)) }) })
	return back, fill
end
local HP = rgb(70, 206, 92)
local baseBack, baseFill = bar(15, HP, 20)
local baseText = text(baseBack, "40", 14, { Size = UDim2.fromScale(1, 1) })
icon(baseBack, "Shield", 32, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
local baseScale = new("UIScale", baseBack, {})
function Hud.hpColor(): Color3
	local share = (State:GetAttribute("BaseHP") or 0) / Cfg.BaseHP
	return if share > 0.6 then HP elseif share > 0.3 then rgb(255, 178, 40) else rgb(240, 66, 74)
end
function Hud.hurt() -- an enemy got in: the bar jumps and flashes
	baseScale.Scale, baseFill.BackgroundColor3 = 1.1, WHITE
	Tween:Create(baseScale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	Tween:Create(baseFill, TweenInfo.new(0.3), { BackgroundColor3 = Hud.hpColor() }):Play()
end
local bossBack, bossFill = bar(46, rgb(166, 96, 255), 20)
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
		local gem = new("Frame", bossBack, { AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = GOLD, BorderSizePixel = 0, Position = UDim2.new(share, 2 - 4 * share, 1, 6), Size = U2(9, 9), Rotation = 45, ZIndex = 5 })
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
local speedBtn = button(root, BLUE, U2(64, 42), { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -12, 0, 8), Visible = false }, function()
	Act:FireServer("Speed")
end)
local askLeave: () -> ()
local ended: any = nil -- how the last match went, as long as its window can come back
local leaveBtn = button(root, RED, U2(42, 42), { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -132, 0, 8), Visible = false }, function()
	if State:GetAttribute("Phase") == "Result" then -- came in when it was already over
		Act:FireServer("Home")
	else
		askLeave()
	end
end)
icon(leaveBtn, "Exit", 32, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 1, 0.5, -5) })
text(leaveBtn, "Leave", 10, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, 1), Size = U2(50, 12), FontFace = BOLD })
icon(speedBtn, "Bolt", 26, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0, 15, 0.5, -5) })
local speedText = text(speedBtn, "1x", 18, { Position = U2(22, -1), Size = UDim2.new(1, -22, 1, -10) })
text(speedBtn, "Speed", 10, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, 1), Size = U2(50, 12), FontFace = BOLD })
local musicBtn = button(root, BLUE, U2(42, 42), { AnchorPoint = V2(1, 0) }, function()
	Act:FireServer("Music")
end)
local musicIcon = icon(musicBtn, "Note", 32, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -5) })
text(musicBtn, "Music", 10, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, 1), Size = U2(50, 12), FontFace = BOLD })
-- your gold: no box, just the picture, the word and the number
local goldPill = new("Frame", root, { BackgroundTransparency = 1, Position = U2(14, 232), Size = U2(140, 40) })
icon(goldPill, "Gold", 40, { Position = U2(0, 0) })
text(goldPill, "Gold", 13, { Position = U2(46, 2), Size = U2(90, 15), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD })
local goldText = text(goldPill, "", 19, { Position = U2(46, 16), Size = U2(90, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rgb(255, 206, 70) })

-- BOTTOM: cards, coins, hint
local tray = new("Frame", root, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = U2(430, 88) })
new("UIListLayout", tray, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local coins = new("Frame", root, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -106), Size = U2(178, 32), Visible = false })
plate(coins, NAVY, "glass")
local coinText = price(coins, "Coin", 18, { Position = U2(0, 2), Size = U2(100, 28) })
new("Frame", coins, { BackgroundColor3 = WHITE, BackgroundTransparency = 0.75, BorderSizePixel = 0, Position = U2(100, 7), Size = U2(1, 18) })
text(coins, "Units", 9, { Position = U2(101, 3), Size = U2(77, 11), FontFace = BOLD, TextColor3 = rgb(200, 208, 228) })
Hud.room = text(coins, "", 15, { Position = U2(101, 13), Size = U2(77, 16) })
local hint = text(root, "", 16, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -146), Size = U2(520, 24), TextColor3 = rgb(255, 232, 150) })
local hintStrip = strip(root, { AnchorPoint = V2(0.5, 1), Size = U2(520, 26) })
-- the Kappa is hurt and polite: one big button, its light runs out with the time you have
local function bow()
	if (State:GetAttribute("Bow") or 0) > 0 then
		Act:FireServer("Bow")
	end
end
local bowBtn = button(root, GREEN, U2(232, 76), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -150), Visible = false, ZIndex = 8 }, bow)
text(bowBtn, "BOW!", 36, { Position = U2(0, 6), Size = UDim2.new(1, 0, 0, 38), ZIndex = 10 })
shine(bowBtn)
local bowBack = new("Frame", bowBtn, { AnchorPoint = V2(0.5, 1), BackgroundColor3 = INK, BackgroundTransparency = 0.35, BorderSizePixel = 0, Position = UDim2.new(0.5, 0, 1, -15), Size = UDim2.new(1, -28, 0, 9), ZIndex = 9 })
new("UICorner", bowBack, { CornerRadius = UDim.new(0, 3) })
local bowFill = new("Frame", bowBack, { BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 10 })
new("UICorner", bowFill, { CornerRadius = UDim.new(0, 3) })
State:GetAttributeChangedSignal("Bow"):Connect(function()
	local left = State:GetAttribute("Bow") or 0
	if left > 0 and not bowBtn.Visible then
		bowFill.Size = UDim2.fromScale(1, 1)
		bowBtn.Squish.Scale = 0.6
		Tween:Create(bowBtn.Squish, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	bowBtn.Visible = left > 0
	Tween:Create(bowFill, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(left, 1) }):Play()
end)
new("ImageLabel", root, { Name = "Warm", BackgroundTransparency = 1, Image = Art.Bodies, ImageTransparency = 0.99, AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = U2(340, 340), ZIndex = 0 }) -- never let go of: else your team came seconds after the result page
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
yes = button(root, GREEN, U2(112, 50), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 66, 1, -20), Visible = false }, confirm, "go")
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
local function rebuildTray() -- small in the lobby, big with prices in a match
	for _, c in cards do
		c.b:Destroy()
	end
	cards = {}
	local small = phase() == "Ready"
	for i, kind in Cfg.UnitOrder do
		if me:GetAttribute("E_" .. kind) then
			local c
			c = card(tray, kind, if small then 54 else 76, if small then 54 else 80, function()
				if phase() == "Ready" then
					openUnits()
				elseif phase() ~= "Result" then
					startPlacing(kind)
				end
			end, small)
			c.b.LayoutOrder = i
			if not small then
				c.price = price(c.foot, "Coin", 14, { Size = UDim2.fromScale(1, 1) })
				c.price.Text = tostring(Cfg.Units[kind].Cost)
			end
			c.pick, c.rim = c.b.Rim, c.b.Rim.Color
			table.insert(cards, c)
			c.key = new("Frame", c.b, { BackgroundColor3 = Cfg.Rarity[Cfg.Units[kind].Rarity].Color, BorderSizePixel = 0, Position = U2(-3, -3), Size = U2(17, 17), ZIndex = 5 }) -- its number in a corner of its own colour
			new("UICorner", c.key, { CornerRadius = UDim.new(0, 5) })
			new("UIStroke", c.key, { Color = INK, Thickness = 1.5 })
			text(c.key, tostring(#cards), 12, { Size = UDim2.fromScale(1, 1), ZIndex = 6 })
		end
	end
end

-- UNIT PANEL: opens when you tap a unit
local panel = new("Frame", root, { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -12, 0, 76), Size = U2(210, 230), Visible = false, Active = true })
plate(panel, NAVY, "glass")
panel.BackgroundTransparency = 0.06
local pName = text(panel, "", 18, { Position = U2(10, 7), Size = U2(160, 20), TextXAlignment = Enum.TextXAlignment.Left })
local pStage = new("Frame", panel, { Position = U2(10, 32), Size = U2(84, 78) }) -- the unit on a small stage of its own colour
plate(pStage, NAVY)
notch(pStage)
local pClip = new("Frame", pStage, { BackgroundTransparency = 1, ClipsDescendants = true, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = U2(80, 90), ZIndex = 2 })
local pIcon = icon(pClip, "Llanero", 80, { AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1) })
local pStars, setStar = starBar(panel, 14, { Position = U2(12, 114) })
local rows = {}
for i, q in { { "Damage", "Sword" }, { "Speed", "Bolt" }, { "Range", "Target" } } do
	local y = 32 + (i - 1) * 27
	icon(panel, q[2], 24, { Position = U2(101, y) })
	rows[q[1]] = text(panel, "", 15, { Position = U2(128, y), Size = U2(78, 24), TextXAlignment = Enum.TextXAlignment.Left, RichText = true })
end
local pMax = text(panel, "", 12, { Position = U2(100, 113), Size = U2(100, 16), TextXAlignment = Enum.TextXAlignment.Right, FontFace = BOLD, TextColor3 = rgb(196, 204, 230) })
local upBtn = button(panel, GREEN, U2(190, 50), { Position = U2(10, 134) }, function()
	local id = World.selected
	if id then
		local u = World.units[id]
		local cost = u and Cfg.Units[u.kind].Up[u.level]
		if cost and coinsNow() < cost then
			deny("Not enough coins!")
		elseif cost then
			Act:FireServer("Upgrade", id)
		end
	end
end)
local upWord = text(upBtn, "UPGRADE", 16, { Position = U2(10, 7), Size = U2(100, 22), TextXAlignment = Enum.TextXAlignment.Left })
local upPrice, upRow = price(upBtn, "Coin", 16, { Position = U2(100, 7), Size = U2(86, 22) })
local steps = {} -- one piece for every level
for i = 1, 4 do
	steps[i] = new("Frame", upBtn, { BorderSizePixel = 0, Position = U2(10 + (i - 1) * 43.5, 35), Size = U2(39.5, 6), ZIndex = 4 })
	new("UIStroke", steps[i], { Color = INK, Thickness = 1.2 })
end
local sellBtn = button(panel, RED, U2(190, 34), { Position = U2(10, 188) }, function()
	if World.selected then
		Act:FireServer("Sell", World.selected)
		Art.sound("sell", 0.45)
	end
end)
local sellText = price(sellBtn, "Coin", 14, { Position = U2(0, 7), Size = UDim2.new(1, 0, 0, 20) }, "SELL")
local x = button(panel, RED, U2(36, 36), { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, -13, 0, 11) }, function()
	World.select(nil)
end)
text(x, "X", 16, { Size = UDim2.fromScale(1, 1) })
local function short(n: number): string
	return if n % 1 < 0.05 then tostring(math.floor(n + 0.5)) else string.format("%.1f", n)
end
local shownUnit, shownStage = 0, ""
local function drawPanel()
	local id = World.selected
	local u = id and World.units[id]
	local on = u ~= nil and phase() ~= "Result" and not windowOpen
	if on and (not panel.Visible or shownUnit ~= id) then -- it comes in from the side
		shownUnit = id
		panel.Position = UDim2.new(1, 30, 0, 76)
		Tween:Create(panel, TweenInfo.new(if Gui.ReducedMotionEnabled then 0 else 0.18, Enum.EasingStyle.Quad), { Position = UDim2.new(1, -12, 0, 76) }):Play()
	end
	panel.Visible = on
	if not u then
		return
	end
	local def, lv = Cfg.Units[u.kind], u.level
	local mine, cost = u.owner == me.UserId, def.Up[lv]
	if shownStage ~= u.kind then
		shownStage = u.kind
		Art.icon(pIcon, u.kind)
		paint(pStage, Cfg.Rarity[def.Rarity].Color)
	end
	pName.Text, pName.TextColor3 = def.Name, Cfg.Rarity[def.Rarity].Color:Lerp(WHITE, 0.4)
	setStar(u.star, 0)
	pMax.Text = if cost then `Level {lv}` else "Max level"
	local boost = 1 + Cfg.StarPower * (u.star - 1)
	local function row(n: string, a: number, b: number?)
		rows[n].Text = if b and short(b) ~= short(a) then `{short(a)}<font color="#6CF08A"> > {short(b)}</font>` else short(a)
	end
	row("Damage", def.Damage[lv] * boost, cost and def.Damage[lv + 1] * boost)
	row("Speed", 1 / def.Rate[lv], cost and 1 / def.Rate[lv + 1])
	row("Range", def.Range[lv] / Cfg.Scale, cost and def.Range[lv + 1] / Cfg.Scale)
	upBtn.Visible, sellBtn.Visible, upRow.Visible = mine, mine, cost ~= nil
	upWord.Text = if cost then "UPGRADE" else "FULLY UPGRADED!"
	upWord.Size = U2(if cost then 100 else 172, 22)
	if cost then
		upPrice.Text = tostring(cost)
	end
	paint(upBtn, if not cost then rgb(40, 150, 84) elseif coinsNow() >= cost then GREEN else GREY, if cost and coinsNow() >= cost then "go" else "")
	for i, s in steps do
		s.BackgroundColor3 = if i <= lv then rgb(126, 255, 140) else rgb(34, 40, 52)
	end
	panel.Size = U2(210, if mine then 230 else 138)
	sellText.Text = tostring(math.floor(u.spent * (if (State:GetAttribute("Wave") or 0) == 0 then 1 else Cfg.SellBack)))
end

-- WORDS on screen, one at a time
local toastBox = new("Frame", root, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 1), Size = U2(600, 30), ZIndex = 5 })
local toastStrip = strip(toastBox, { AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 })
local toastText = text(toastBox, "", 18, { Size = UDim2.fromScale(1, 1), TextTransparency = 1 })
local toastScale = new("UIScale", toastBox, {})
local toastStroke, toastId = toastText:FindFirstChildOfClass("UIStroke"), 0
toastStroke.Transparency = 1
function Hud.toast(s: string, color: Color3?, stay: number?)
	toastId += 1
	local id = toastId
	toastText.Text, toastText.TextColor3 = s, color or WHITE
	toastText.TextTransparency, toastStroke.Transparency, toastStrip.BackgroundTransparency = 0, 0, 0
	toastStrip.Size = UDim2.new(0, toastText.TextBounds.X / root.UIScale.Scale + 170, 1, 0)
	toastScale.Scale = 0.9
	Tween:Create(toastScale, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(stay or 1.6, function()
		if id == toastId then
			Tween:Create(toastText, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			Tween:Create(toastStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
			Tween:Create(toastStrip, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		end
	end)
end
-- a band across the middle: opens from the centre, the words land on it
local banner = new("Frame", root, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.33), Size = U2(600, 58), Visible = false })
local band = strip(banner, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
local edges = {}
for i = 0, 1 do
	edges[i] = new("Frame", band, { BorderSizePixel = 0, AnchorPoint = V2(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.new(1, 0, 0, 2), ZIndex = 2 })
	new("UIGradient", edges[i], { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) }) })
end
local bannerText = text(banner, "", 42, { Size = UDim2.fromScale(1, 1) })
local bannerScale, bannerId = new("UIScale", bannerText, {}), 0
function Hud.banner(s: string, color: Color3)
	bannerId += 1
	local id = bannerId
	bannerText.Text, bannerText.TextColor3, banner.Visible, bannerScale.Scale = s, color, true, 1.5
	edges[0].BackgroundColor3, edges[1].BackgroundColor3 = color, color
	band.Size = UDim2.fromScale(0.2, 1)
	Tween:Create(band, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, 1) }):Play()
	Tween:Create(bannerScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	task.delay(1.4, function()
		if id == bannerId then
			Tween:Create(band, TweenInfo.new(0.12), { Size = UDim2.fromScale(0, 1) }):Play()
			task.wait(0.12)
			banner.Visible = banner.Visible and id ~= bannerId
		end
	end)
end

-- WINDOWS
local blur = new("BlurEffect", Lighting, { Name = "LTD_Blur", Size = 0 })
local dim = new("TextButton", popGui, { Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(10, 8, 22), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 0 })
pop.ZIndex = 1
local current: any = nil
local purse: any = nil -- your gold in the head of the window, in the lobby
local function closeWindow(on: boolean?)
	if on ~= true and Reveal.On then
		Reveal.stop()
	end
	if current then
		current:Destroy()
		current = nil
	end
	purse = nil
	windowOpen, dim.Visible = false, false
	Tween:Create(blur, TweenInfo.new(0.15), { Size = 0 }):Play()
end
local function window(w: number, h: number, title: string?, stay: boolean?): any -- stay = no X, you have to choose
	closeWindow()
	windowOpen, dim.Visible, dim.BackgroundTransparency = true, true, 0.45
	Tween:Create(blur, TweenInfo.new(0.15), { Size = 14 }):Play()
	local f = new("Frame", pop, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = U2(w, h), BackgroundTransparency = 1 })
	local s = new("UIScale", f, { Scale = 0.88 })
	Tween:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if title then
		local rich = not stay and phase() == "Ready" and me:GetAttribute("Gold") ~= nil
		if rich then
			local l, row = price(f, "Gold", 20, { Position = UDim2.new(1, -196, 0, 5), Size = U2(148, 28) })
			row:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Right
			l.TextColor3 = rgb(255, 206, 70)
			purse = { label = l, shown = me:GetAttribute("Gold") }
			l.Text = comma(purse.shown)
		end
		local head = text(f, title, 27, { Position = U2(4, 0), Size = U2(0, 34), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Left })
		local line = new("Frame", f, { BackgroundColor3 = WHITE, BackgroundTransparency = 0.55, BorderSizePixel = 0, Position = U2(0, 18), Size = U2(0, 2), ZIndex = 2 }) -- a thin rule runs on after the words
		task.defer(function()
			local at = head.TextBounds.X * w / math.max(1, f.AbsoluteSize.X) + 18 -- TextBounds are screen pixels, a phone shows everything smaller
			line.Position, line.Size = U2(at, 18), UDim2.new(1, -at - (if stay then 150 elseif rich then 156 else 52), 0, 2)
			line.Visible = w - at - (if stay then 150 elseif rich then 156 else 52) > 40 -- a short stub looks like a mistake
		end)
		if not stay then
			local c = button(f, RED, U2(38, 38), { AnchorPoint = V2(1, 0), Position = UDim2.new(1, 0, 0, 0) }, closeWindow, "go")
			c.Rim.Color, c.Rim.Thickness = rgb(255, 160, 150), 1.8
			text(c, "X", 18, { Size = UDim2.fromScale(1, 1) })
		end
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
-- YOUR UNITS. Left: all of them. Right: the one you touched, what he does, and the button
local openChest: () -> ()
function openUnits()
	local f = window(700, 336, "YOUR UNITS")
	local left = glass(f, 0, 46, 396, 290)
	local count = text(left, "", 13, { Position = U2(14, 7), Size = U2(360, 18), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
	local R = 414
	local name = text(f, "", 28, { Position = U2(R, 44), Size = U2(280, 32), TextXAlignment = Enum.TextXAlignment.Left })
	local kindOf = text(f, "", 14, { Position = U2(R, 76), Size = U2(280, 18), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD })
	local stage = new("Frame", f, { Position = U2(540, 86), Size = U2(160, 146), ZIndex = 1 }) -- he stands on a stage in his colour, his head breaks out of it
	plate(stage, GREY)
	line(stage)
	notch(stage)
	local big = icon(f, "Llanero", 178, { AnchorPoint = V2(0.5, 1), Position = U2(620, 230), ZIndex = 2 })
	local bigScale = new("UIScale", big, {})
	local vals = {}
	for i, q in { { "Cost", "Coin" }, { "Damage", "Sword" }, { "Speed", "Bolt" }, { "Range", "Target" } } do
		local y = 121 + (i - 1) * 28
		icon(f, q[2], 25, { Position = U2(R, y) })
		text(f, q[1], 12, { Position = U2(R + 29, y), Size = U2(56, 25), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
		vals[q[1]] = text(f, "", 18, { Position = U2(R + 82, y), Size = U2(44, 25), TextXAlignment = Enum.TextXAlignment.Left })
	end
	local starRow, setStars_ = starBar(f, 19, { Position = U2(R, 96) })
	local foot = glass(f, R, 238, 286, 44)
	local what = text(foot, "", 15, { Position = U2(10, 4), Size = U2(266, 18), TextXAlignment = Enum.TextXAlignment.Left })
	local how = text(foot, "", 12, { Position = U2(10, 23), Size = U2(266, 16), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(255, 214, 120) })
	local list, picked = {} :: any, ""
	local go
	local function show()
		local n = 0
		for _, k in Cfg.UnitOrder do
			n += if me:GetAttribute("E_" .. k) then 1 else 0
		end
		count.Text = `In your team: {n}/{Cfg.slots(mine)}`
		for k, c in list do
			local have, on = me:GetAttribute("U_" .. k), me:GetAttribute("E_" .. k)
			c.pic.ImageColor3 = if have then WHITE else rgb(86, 90, 128)
			c.name.TextColor3 = if have then WHITE else rgb(190, 196, 222)
			c.stars.Visible = have ~= nil and Cfg.more(k)
			c.setStars(have or 0, 0)
			paint(c.b, if have then Cfg.Rarity[Cfg.Units[k].Rarity].Color else GREY)
			c.lock.Visible, c.on.Visible = not have, have and on == true
			if k == picked then
				c.b.Rim.Color, c.b.Rim.Thickness = rgb(255, 220, 70), 3
			else
				c.b.Rim.Thickness = 1.8
			end
		end
		local def, have, on = Cfg.Units[picked], me:GetAttribute("U_" .. picked), me:GetAttribute("E_" .. picked)
		local boost = 1 + Cfg.StarPower * ((have or 1) - 1)
		name.Text, kindOf.Text, kindOf.TextColor3 = def.Name, def.Rarity, Cfg.Rarity[def.Rarity].Color:Lerp(WHITE, 0.3)
		Art.body(big, picked)
		big.ImageColor3 = if have then WHITE else rgb(86, 90, 128)
		paint(stage, if have then Cfg.Rarity[def.Rarity].Color else GREY)
		vals.Cost.Text, vals.Damage.Text, vals.Speed.Text, vals.Range.Text = tostring(def.Cost), short(def.Damage[1] * boost), short(1 / def.Rate[1]), short(def.Range[1] / Cfg.Scale)
		starRow.Visible = have ~= nil and Cfg.more(picked)
		setStars_(have or 0, 0)
		local legend = Cfg.Legends[picked]
		what.Text = def.Line
		how.Text = if not have then chance(picked) elseif have >= Cfg.MaxStars then "All stars!" elseif legend or not Cfg.more(picked) then chance(picked) else `Get another {def.Name}: +{math.round(Cfg.StarPower * 100)}% damage`
		local word, color, look = "BRING", GREEN, "go"
		if not have then
			word, color, look = if legend then "LOCKED" else "OPEN CHEST", if legend then GREY else GOLD, if legend then "" else "go"
		elseif on then
			word, color, look = "REMOVE", BLUE, ""
		end
		go.TextLabel.Text = word
		paint(go, color, look)
	end
	go = button(f, GREEN, U2(286, 46), { Position = U2(R, 290) }, function()
		local have, on = me:GetAttribute("U_" .. picked), me:GetAttribute("E_" .. picked)
		if have then
			local n = 0
			for _, k in Cfg.UnitOrder do
				n += if me:GetAttribute("E_" .. k) then 1 else 0
			end
			if not on and n >= Cfg.slots(mine) then
				deny("Your team is full. Remove one first!")
			elseif on and not Cfg.mayTakeOut(picked, function(k)
				return me:GetAttribute(k)
			end) then
				deny(`Keep one unit that costs {Cfg.StartCoins} or less!`)
			else
				Act:FireServer("Equip", picked)
			end
		elseif Cfg.Legends[picked] then
			deny(chance(picked))
		else
			openChest()
		end
	end, "go")
	text(go, "", 20, { Size = UDim2.fromScale(1, 1) })
	for i, kind in Cfg.UnitOrder do
		local c = card(left, kind, 86, 120, function()
			picked = kind
			bigScale.Scale = 0.86
			Tween:Create(bigScale, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			show()
		end)
		c.b.Position = U2(14 + (i - 1) % 4 * 94, 32 + (i - 1) // 4 * 128)
		c.lock, c.on = mark(c.b, "Lock"), mark(c.b, "Check")
		notch(c.b)
		c.name = text(c.foot, Cfg.Units[kind].Name, 12, { Size = UDim2.fromScale(1, 1) })
		c.stars, c.setStars = starBar(c.b, 12, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -28) })
		list[kind] = c
		c.b.Visible = false
		task.delay(0.02 + 0.025 * i, function()
			c.b.Visible, c.b.Squish.Scale = true, 0.8
			Tween:Create(c.b.Squish, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end)
		if picked == "" and me:GetAttribute("E_" .. kind) then
			picked = kind
		end
	end
	picked = if picked == "" then Cfg.UnitOrder[1] else picked
	show()
	local wait = me.AttributeChanged:Connect(show)
	f.Destroying:Once(function()
		wait:Disconnect()
	end)
end
-- the prize card used by the chest and by winning a legend
local function prize(f: any, kind: string, y: number, isNew: boolean, star: number, full: boolean): any
	local def = Cfg.Units[kind]
	local c = card(f, kind, 128, 158, function() end)
	c.b.AnchorPoint, c.b.Position = V2(0.5, 0), UDim2.new(0.5, 0, 0, y)
	notch(c.b)
	strip(f, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, y + 30), Size = U2(560, 96), ZIndex = 0 })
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
local opening, tookTime = false, 0
local askChest: () -> boolean
function openChest()
	local f = window(660, 336, "CHEST")
	local left, right = glass(f, 0, 46, 262, 290), glass(f, 276, 46, 384, 290)
	local ray = new("Frame", left, { BackgroundColor3 = rgb(255, 176, 60), BorderSizePixel = 0, AnchorPoint = V2(0, 1), Position = UDim2.new(0, 3, 0, 262), Size = UDim2.new(1, -6, 0, 200), ZIndex = 1 }) -- warm light from the floor
	new("UIGradient", ray, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.65, 0.55), NumberSequenceKeypoint.new(1, 1) }) })
	new("ImageLabel", left, { BackgroundTransparency = 1, Image = FX.Pic.glow, ImageColor3 = rgb(255, 170, 60), ImageTransparency = 0.35, AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 104), Size = U2(256, 200), ZIndex = 1 })
	local pic = icon(left, "Chest", 196, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4) })
	text(right, "What can be inside", 16, { Position = U2(14, 10), Size = U2(220, 20), TextXAlignment = Enum.TextXAlignment.Left })
	for i, o in Cfg.CrateOdds do
		local have = me:GetAttribute("U_" .. o[1])
		local c = card(right, o[1], 84, 172, function()
			Hud.toast(Cfg.Units[o[1]].Line)
		end)
		c.b.Position = U2(14 + (i - 1) * 91, 40)
		notch(c.b)
		local _, set = starBar(c.b, 13, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -29) })
		set(have or 0, 0)
		text(c.foot, Cfg.Units[o[1]].Name, 11, { Size = UDim2.fromScale(1, 1) })
		text(c.b, `{o[2]}%`, 22, { Position = U2(0, 14), Size = UDim2.new(1, 0, 0, 24) })
		if not have then
			badge(c.b, "NEW", RED, 42).Position = UDim2.new(1, -16, 0, 2)
		end
	end
	local tail = strip(right, { Position = U2(3, 222), Size = UDim2.new(1, -6, 0, 60) })
	text(tail, "One you already have gives +1 star", 15, { Position = U2(0, 9), Size = UDim2.new(1, 0, 0, 20) })
	text(tail, `Every star: +{math.round(Cfg.StarPower * 100)}% damage`, 13, { Position = U2(0, 31), Size = UDim2.new(1, 0, 0, 18), FontFace = BOLD, TextColor3 = rgb(255, 214, 120) })
	local b
	b = button(left, GOLD, U2(234, 80), { Name = "OPEN", AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 198) }, function()
		if not askChest() then
			return
		end
		task.spawn(function() -- the chest shakes until the server has answered
			local t = os.clock()
			while opening and pic.Parent and os.clock() - t < 3 do
				pic.Rotation = if Gui.ReducedMotionEnabled then 0 else 7 * math.sin((os.clock() - t) * 42)
				task.wait()
			end
			opening = false
		end)
	end, "go")
	text(b, "OPEN", 30, { Position = U2(0, 8) })
	price(b, "Gold", 20, { Position = U2(0, 45) }).Text = tostring(Cfg.CrateCost)
	shine(b)
end
local function openIt(): boolean
	if opening then
		return false
	end
	if (me:GetAttribute("Gold") or 0) < Cfg.CrateCost then
		Hud.toast(`You need {Cfg.CrateCost} gold. Win gold by playing!`)
		Art.sound("deny", 0.4)
		return false
	end
	opening = true
	Act:FireServer("Crate")
	Art.sound("creak", 0.5)
	task.delay(5, function() -- no answer: you can press again
		opening = false
	end)
	return true
end
askChest = openIt
-- his name under him: rarity, name, new or one star more
local function nameUnder(e: any)
	local def = Cfg.Units[e.kind]
	local color = Cfg.Rarity[def.Rarity].Color
	local f = new("Frame", pop, { Name = "Won", AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = U2(640, 150), BackgroundTransparency = 1 })
	current = f
	local floor = new("Frame", f, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, 40), Size = U2(3000, 270), ZIndex = 0, BackgroundColor3 = color:Lerp(DEEP, 0.8), BorderSizePixel = 0 }) -- the picture gets dark towards the lower edge: words read on any floor
	new("UIGradient", floor, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.8), NumberSequenceKeypoint.new(0.45, 0.3), NumberSequenceKeypoint.new(0.7, 0.12), NumberSequenceKeypoint.new(1, 0.05) }) })
	local word = if e.new then "NEW!" elseif e.full then `+{Cfg.CopyGold} GOLD` else "+1 STAR"
	local wide = if e.new then 74 else 100
	badge(f, def.Rarity:upper(), color, 118).Position = UDim2.new(0.5, -(wide + 8) / 2, 0, 8)
	local news = badge(f, word, if e.new then rgb(40, 168, 70) else rgb(222, 146, 24), wide) -- what you got, before the name
	news.Position = UDim2.new(0.5, (118 + 8) / 2, 0, 8)
	local pop_ = new("UIScale", news, { Scale = 0 })
	Tween:Create(pop_, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.14), { Scale = 1 }):Play()
	local name = text(f, def.Name, 38, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 41), Size = U2(460, 42) })
	local big = new("UIScale", name, { Scale = if Gui.ReducedMotionEnabled then 1 else 1.7 })
	Tween:Create(big, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	if e.new or e.full then
		text(f, if e.new then def.Line else "You have all 5 stars already", 17, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 63), Size = U2(420, 22), FontFace = BOLD, TextColor3 = color:Lerp(WHITE, 0.6) })
	else
		local _, set = starBar(f, 24, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 61) })
		set(e.star - 1, 0)
		task.delay(0.3, function()
			set(e.star, 0, 0.35)
			Art.sound("upgrade", 0.45)
		end)
	end
	local more = not e.gift and (me:GetAttribute("Gold") or 0) >= Cfg.CrateCost
	local ok = button(f, GREEN, U2(150, 48), { Name = "NICE", AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, if more then 98 else 0, 0, 98) }, closeWindow, "go")
	text(ok, "NICE!", 21, { Size = UDim2.fromScale(1, 1) })
	if more then
		local b = button(f, GOLD, U2(186, 48), { Name = "AGAIN", AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, -80, 0, 98) }, openIt, "go")
		price(b, "Gold", 19, { Position = U2(0, 11) }, "AGAIN").Text = tostring(Cfg.CrateCost)
	end
end
function Hud.crate(e: any)
	if phase() == "Ready" and Cfg.Map == "Lobby" and Reveal.box and not Art.Units[e.kind].Rig then
		closeWindow(true)
		windowOpen = true -- the buttons of the lobby step aside
		Reveal.play(e, function()
			opening = false
			if Reveal.On and windowOpen and not current then
				nameUnder(e)
			end
		end)
		return
	end
	task.wait(0.8)
	opening = false
	local f = window(340, 290)
	prize(f, e.kind, 6, e.new, e.star, e.full)
	Art.sound("prize", 0.55)
	local b = button(f, GREEN, U2(150, 46), { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 240) }, closeWindow, "go")
	text(b, "NICE!", 20, { Size = UDim2.fromScale(1, 1) })
end
function Hud.bought(e: any)
	for _, q in Cfg.Shop do
		if q.Key == e.key then
			Hud.toast(`{q.Title} is yours!`, rgb(130, 245, 150), 3)
			Art.sound("prize", 0.5)
		end
	end
	if e.key == "Life" and Store.PlayOn then
		Store.PlayOn = false
		Act:FireServer("Again")
	end
end
function Hud.finish(e: any, again: boolean?) -- again = the same window once more, the way home did not work
	stopPlacing()
	World.select(nil)
	ended = e
	if not again then
		World.look(e.win)
		task.wait(if e.win then math.max(1.8, 3.4 - (os.clock() - (World.FellAt or 0))) else 0.8) -- first he falls
	end
	if phase() ~= "Result" then
		return
	end
	local seen = again == true
	if e.drop and e.new and not again then -- the legend joins you: a scene of its own, only the first time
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
	if not again and (not seen or me:GetAttribute("NoMusic")) then -- the scene ends on its own last chord
		Art.sound(if e.win or e.best then "win" else "lose", 0.6)
	end
	-- your team stands on a ribbon, under it what you got and how it went
	local f = window(580, 352)
	f.Position = UDim2.fromScale(0.5, 0.548) -- the hats need the room above
	local good = e.win or e.best
	local mood = if good then rgb(236, 150, 24) elseif Cfg.Endless then rgb(112, 62, 196) else rgb(196, 44, 52)
	local team = {}
	for _, k in Cfg.UnitOrder do
		if me:GetAttribute("E_" .. k) then
			table.insert(team, k)
		end
	end
	for i, k in team do
		local p = icon(f, k, if Art.Units[k].Rig then 126 else 112, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, (i - (#team + 1) / 2) * 86, 0, 80), ZIndex = 2, ImageColor3 = if good or Cfg.Endless then WHITE else rgb(120, 116, 140) })
		Art.body(p, k)
		local s = new("UIScale", p, { Scale = 0 })
		Tween:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.15 + 0.06 * i), { Scale = 1 }):Play()
	end
	for k = -1, 1, 2 do -- the two ends hang behind
		local t = new("Frame", f, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, k * 236, 0, 84), Size = U2(84, 40), ZIndex = 1 })
		plate(t, mood:Lerp(DEEP, 0.45))
		t.BackgroundTransparency, t.Rim.Enabled = 0, false
	end
	local ribbon = new("Frame", f, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = U2(452, 50), ZIndex = 3 })
	plate(ribbon, mood, "go")
	ribbon.Rim.Color, ribbon.BackgroundTransparency = mood:Lerp(WHITE, 0.6), 0
	text(ribbon, if e.best then "NEW BEST!" elseif Cfg.Endless then "GOOD RUN!" elseif e.win then "YOU WIN!" else "BASE LOST", 36, { Size = UDim2.fromScale(1, 1) })
	if good then
		shine(ribbon)
	end
	local got, how = glass(f, 0, 138, 344, 154), glass(f, 358, 138, 222, 154)
	local have, miss = starsOf(Cfg.Legend)
	local him = Cfg.Units[Cfg.Legend]
	if Cfg.Endless then
		local big = text(got, `WAVE {e.wave}`, 46, { Position = U2(8, 14), Size = UDim2.new(1, -16, 0, 50), TextColor3 = if e.best then rgb(255, 222, 96) else WHITE })
		local s = new("UIScale", big, { Scale = if Gui.ReducedMotionEnabled then 1 else 1.7 })
		Tween:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.3), { Scale = 1 }):Play()
		local laps = (e.wave - 1) // Cfg.Lap
		text(got, if laps > 0 then `{Cfg.Units[Cfg.Legend].Name} beaten {laps}x` else `{Cfg.Units[Cfg.Legend].Name} comes in wave {Cfg.Lap}!`, 15, { Position = U2(4, 72), Size = UDim2.new(1, -8, 0, 20), FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
	elseif e.drop then
		local c = card(got, Cfg.Legend, 92, 130, function() end)
		c.b.Position = U2(12, 12)
		notch(c.b)
		text(c.foot, him.Rarity:upper(), 11, { Size = UDim2.fromScale(1, 1), TextColor3 = Cfg.Rarity[him.Rarity].Color:Lerp(WHITE, 0.3) })
		c.b.Squish.Scale = 0
		Tween:Create(c.b.Squish, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.3), { Scale = 1 }):Play()
		text(got, him.Name, 22, { Position = U2(118, 14), Size = U2(220, 26), TextXAlignment = Enum.TextXAlignment.Left })
		if e.new or e.full then
			text(got, if e.new then "NEW UNIT!" else `Already full: +{Cfg.CopyGold} gold`, 17, { Position = U2(118, 46), Size = U2(220, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = if e.new then rgb(120, 245, 140) else rgb(255, 206, 70) })
		else
			local _, set = starBar(got, 30, { Position = U2(118, 46) })
			set(e.star - 1, 0)
			task.delay(0.7, set, e.star, 0, 0.35)
		end
	else
		text(got, if not e.win then "Upgrade more and try again!" elseif have == 0 then Cfg.Away elseif have >= Cfg.MaxStars then `You beat {him.Name} again!` else `You beat {him.Name}!`, 18, { Position = U2(8, 10), Size = UDim2.new(1, -16, 0, 22) })
		local _, set = starBar(got, 34, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 38) })
		set(have, (if e.win then math.max(0, miss - Cfg.MissStep) else miss) / Cfg.DropSure)
		if e.win then -- this win counts: the next star fills up
			task.delay(0.7, set, have, miss / Cfg.DropSure, 0.5)
		end
		text(got, Cfg.nextStar(have, miss, Cfg.MissStep, him.Name), 13, { Position = U2(4, 78), Size = UDim2.new(1, -8, 0, 18), FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
	end
	local goldRow = new("Frame", got, { BackgroundColor3 = DEEP, BackgroundTransparency = 0.3, BorderSizePixel = 0, Position = U2(if e.drop then 118 else 72, 106), Size = U2(if e.drop then 212 else 200, 36), ZIndex = 2 })
	new("UICorner", goldRow, { CornerRadius = UDim.new(0, 5) })
	local sum = price(goldRow, "Gold", 21, { Position = U2(0, 4) })
	sum.TextColor3 = rgb(255, 214, 80)
	task.spawn(function() -- the gold counts up
		for i = 1, 14 do
			sum.Text = `+{math.round(e.gold * i / 14)} gold`
			task.wait(0.035)
		end
	end)
	if (e.extra or 0) > 0 then
		sum.Parent.Position = U2(0, -3)
		text(goldRow, `+{e.extra} for playing with friends`, 11, { Position = U2(0, 21), Size = UDim2.new(1, 0, 0, 13), FontFace = BOLD, TextColor3 = rgb(130, 245, 150) })
	end
	local long = math.floor(tookTime)
	for i, r in { { "Map", Cfg.Maps[Cfg.Map] and Cfg.Maps[Cfg.Map].Title or "" }, { "Gamemode", if Cfg.Endless then "ENDLESS" else Cfg.Title }, if Cfg.Endless then { if e.best then "Old best" else "Your best", if (e.was or 0) > 0 then `Wave {e.was}` else "None" } else { "Wave", `{e.wave}/{#Cfg.Waves}` }, { "Time", string.format("%d:%02d", long // 60, long % 60) } } do
		local y = 10 + (i - 1) * 34
		text(how, r[1], 12, { Position = U2(12, y), Size = U2(80, 26), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(196, 204, 230) })
		text(how, r[2], 14, { Position = U2(74, y), Size = U2(136, 26), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = if r[1] == "Gamemode" then Cfg.Modes[if Cfg.Endless then "ENDLESS" elseif Cfg.Hard then "HARD" else Cfg.Legends[Cfg.Legend].Mode]:Lerp(WHITE, if Cfg.Endless then 0.35 else 0) else WHITE })
		if i < 4 then
			new("Frame", how, { BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0, Position = U2(12, y + 29), Size = UDim2.new(1, -24, 0, 1), ZIndex = 2 })
		end
	end
	local life = nil -- a second chance: only when the base fell, once in a match
	for _, q in if e.can then Store.list() else {} do
		life = if q.Key == "Life" then q else life
	end
	life = if e.can and not life and (mine("Lives") or 0) > 0 then Cfg.Shop[#Cfg.Shop] else life
	if life then
		Store.PlayOn = false
		local b = button(f, GOLD, U2(196, 50), { Position = U2(384, 302) }, function()
			if (mine("Lives") or 0) > 0 then
				Act:FireServer("Again")
			else
				Store.PlayOn = true
				Store.buy(life)
			end
		end, "go")
		text(b, "KEEP PLAYING", 17, { Position = U2(0, 6), Size = UDim2.new(1, 0, 0, 20) })
		local lives = mine("Lives") or 0
		text(b, if lives > 0 then `You have {lives}` else Store.price(life), 14, { Position = U2(0, 26), Size = UDim2.new(1, 0, 0, 16), FontFace = BOLD })
	end
	local h = button(f, BLUE, U2(if life then 150 else 200, 50), { Position = U2(if life then 0 else 80, 302) }, function()
		closeWindow()
		Act:FireServer("Home")
	end)
	text(h, "LOBBY", 20, { Size = UDim2.fromScale(1, 1) })
	local a = button(f, if e.opens then GOLD else GREEN, U2(200, 50), { Position = U2(if life then 167 else 300, 302) }, function()
		closeWindow()
		Act:FireServer("Play")
	end, "go")
	shine(a)
	if e.opens then -- the next one is open now: on to the gamemodes
		icon(a, e.opens, 60, { Position = U2(4, -13) })
		text(a, "NEW LEGEND", 12, { Position = U2(62, 8), Size = U2(134, 14) })
		text(a, Cfg.Legends[e.opens].Title, 17, { Position = U2(62, 23), Size = U2(134, 20) })
	else
		text(a, "PLAY AGAIN", 20, { Size = UDim2.fromScale(1, 1) })
	end
end
function askLeave()
	local f = window(400, 176, "LEAVE THE MATCH?", true)
	local g = glass(f, 0, 44, 400, 128)
	text(g, if Cfg.Endless then "You keep the gold for your waves." else "You get no gold for it.", 17, { Position = U2(0, 16), Size = UDim2.new(1, 0, 0, 22) })
	text(button(g, RED, U2(174, 50), { Position = U2(16, 60) }, function()
		closeWindow()
		Act:FireServer("Home")
	end), "LEAVE", 20, { Size = UDim2.fromScale(1, 1) })
	text(button(g, GREEN, U2(174, 50), { Position = U2(210, 60) }, closeWindow, "go"), "STAY", 20, { Size = UDim2.fromScale(1, 1) })
end

-- GOALS: three for today. Left what to do and how far you are, right the gold
local goals: any = nil
local function goalsReady(): number
	local n = 0
	for i, g in Goals.list(me:GetAttribute("GDay") or 0) do
		n += if me:GetAttribute("G" .. i) == g.N then 1 else 0
	end
	return n
end
local function fly(f: any, from: Vector2, to: Vector2) -- the gold jumps from the button to your gold
	for i = 1, if Gui.ReducedMotionEnabled then 0 else 7 do
		local c = icon(f, "Gold", 26, { AnchorPoint = V2(0.5, 0.5), Position = U2(from.X, from.Y), ZIndex = 9 })
		local out = from + V2(math.random(-46, 46), math.random(-40, 18))
		Tween:Create(c, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Position = U2(out.X, out.Y) }):Play()
		task.delay(0.16 + i * 0.03, function()
			Tween:Create(c, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = U2(to.X, to.Y), Size = U2(18, 18) }):Play()
			task.wait(0.28)
			c:Destroy()
			Art.sound("pop", 0.25, 1 + i * 0.06)
		end)
	end
end
Hud.Quiet = 0 -- seconds you stand in the hall with nothing open
function Hud.gift(now: number) -- today's gift: seven in a row, one big button
	local w, gap = 82, 8
	local W = 7 * w + 6 * gap
	local f = window(W, 270, "TODAY'S GIFT")
	for i, g in Goals.Gifts do
		local x = (i - 1) * (w + gap)
		local b = glass(f, x, 48, w, 128)
		paint(b, if i < now then GREEN elseif i == now then GOLD elseif g.Unit then Cfg.Rarity[Cfg.Units[g.Unit].Rarity].Color else NAVY)
		local side_ = if g.Unit then 74 else 54
		local pic = icon(b, g.Unit or "Gold", side_, { AnchorPoint = V2(0.5, 0.5), Position = U2(w / 2, 62) })
		text(b, tostring(i), 15, { Position = U2(0, 6), Size = U2(w, 18) })
		text(b, if g.Unit then Cfg.Units[g.Unit].Name else tostring(g.Gold), if g.Unit then 13 else 18, { Position = U2(0, 100), Size = U2(w, 20), TextColor3 = if g.Unit then WHITE else rgb(255, 214, 90) })
		if i < now then
			pic.ImageTransparency = 0.55
			icon(b, "Check", 40, { AnchorPoint = V2(0.5, 0.5), Position = U2(w / 2, 62), ZIndex = 6 })
		elseif i == now then
			notch(b)
			shine(b)
			Hud.GiftTile = { frame = f, box = b, pic = pic, x = x + w / 2, w = w }
		end
	end
	local go: any
	go = button(f, GREEN, U2(210, 52), { Name = "TAKE", AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 190) }, function()
		if Goals.gift(me) then
			Act:FireServer("Gift")
		else
			closeWindow()
		end
	end, "go")
	Hud.GiftTile.word = text(go, "TAKE", 24, { Size = UDim2.fromScale(1, 1) })
	Hud.GiftTile.foot = text(f, "A new gift every day you play. Miss a day? You lose nothing.", 16, { Position = U2(0, 250), Size = U2(W, 22), FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
end
function Hud.gave(gold: number) -- the gold flies to yours, and you see what comes next
	local q = Hud.GiftTile
	if not (q and q.frame == current) then
		Hud.toast(`+{gold} gold!`, rgb(255, 214, 90), 3)
		return
	end
	fly(q.frame, V2(q.x, 110), V2(470, 18))
	Art.sound("prize", 0.45)
	paint(q.box, GREEN)
	q.pic.ImageTransparency = 0.55
	icon(q.box, "Check", 40, { AnchorPoint = V2(0.5, 0.5), Position = U2(q.w / 2, 62), ZIndex = 6 })
	local nxt = Goals.Gifts[(me:GetAttribute("GiftN") or 0) % #Goals.Gifts + 1]
	q.word.Text, q.foot.Text = "NICE!", `Next day you play: {if nxt.Unit then Cfg.Units[nxt.Unit].Name else nxt.Gold .. " gold"}!`
	q.foot.TextColor3, q.foot.TextSize = rgb(255, 224, 130), 19
end
local function openGoals()
	local W, day = 560, me:GetAttribute("GDay") or 0
	local f = window(W, 316, "TODAY'S GOALS")
	goals = { frame = f, day = day, rows = {} }
	for i, g in Goals.list(day) do
		local y = 46 + (i - 1) * 78
		local row = glass(f, 0, y, W, 70)
		notch(row)
		icon(row, g.Pic, 52, { Position = U2(14, 8) })
		text(row, g.Text, 18, { Position = U2(80, 8), Size = U2(300, 24), TextXAlignment = Enum.TextXAlignment.Left })
		local back = new("Frame", row, { BackgroundColor3 = rgb(8, 8, 16), BorderSizePixel = 0, Position = U2(80, 39), Size = U2(300, 18), ZIndex = 3 })
		new("UICorner", back, { CornerRadius = UDim.new(0, 5) })
		new("UIStroke", back, { Color = rgb(120, 126, 160), Thickness = 1.4 })
		local fill = new("Frame", back, { BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = U2(2, 2), Size = UDim2.new(0, 0, 1, -4), ZIndex = 3 })
		new("UICorner", fill, { CornerRadius = UDim.new(0, 4) })
		new("UIGradient", fill, { Rotation = 90, Color = ColorSequence.new(rgb(132, 238, 128), rgb(38, 150, 66)) })
		local q = { goal = g, row = row, fill = fill, state = "none", num = text(back, "", 12, { Size = UDim2.fromScale(1, 1) }) } :: any
		q.go = button(row, GREEN, U2(152, 48), { Position = U2(W - 164, 11), Visible = false }, function()
			Act:FireServer("Claim", i)
		end, "go")
		price(q.go, "Gold", 18, { Position = U2(0, 11) }, "CLAIM").Text = tostring(g.Gold)
		shine(q.go)
		local pay, payBox = price(row, "Gold", 22, { Position = U2(W - 164, 20), Size = U2(152, 28) })
		pay.Text, pay.TextColor3, q.pay = tostring(g.Gold), rgb(255, 214, 90), payBox
		q.got = new("Frame", row, { BackgroundTransparency = 1, Position = U2(W - 164, 11), Size = U2(152, 48), Visible = false })
		icon(q.got, "Check", 34, { Position = U2(20, 7) })
		text(q.got, "DONE", 18, { Position = U2(60, 0), Size = U2(70, 48), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rgb(130, 245, 150) })
		goals.rows[i] = q
	end
	goals.foot = text(f, "", 14, { Position = U2(4, 286), Size = U2(300, 24), TextXAlignment = Enum.TextXAlignment.Left, FontFace = BOLD, TextColor3 = rgb(206, 212, 236) })
	if State:GetAttribute("Codes") then -- a word from a video
		local b = new("TextBox", f, { Position = U2(W - 352, 286), Size = U2(260, 34), BackgroundColor3 = rgb(8, 8, 16), BorderSizePixel = 0, FontFace = BOLD, TextSize = 16, TextColor3 = WHITE, PlaceholderText = "Got a code?", PlaceholderColor3 = rgb(150, 156, 186), Text = "", ClearTextOnFocus = false, ZIndex = 3 })
		new("UICorner", b, { CornerRadius = UDim.new(0, 5) })
		new("UIStroke", b, { Color = rgb(120, 126, 160), Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		goals.code = b
		local function send()
			if b.Text ~= "" then
				Act:FireServer("Code", b.Text:sub(1, 40))
				b.Text = ""
			end
		end
		b.FocusLost:Connect(send) -- the first tap on USE only closes the keyboard, that has to be enough
		text(button(f, BLUE, U2(84, 34), { Position = U2(W - 84, 286) }, send), "USE", 16, { Size = UDim2.fromScale(1, 1) })
	end
end
function Hud.code(text_: string, good: boolean) -- the answer stands in the field you typed in
	local b = goals and goals.code
	if b and b.Parent then
		b.PlaceholderText, b.PlaceholderColor3 = text_, if good then rgb(130, 245, 150) else rgb(255, 160, 150)
	end
end
local function drawGoals()
	if goals.day ~= me:GetAttribute("GDay") then -- midnight
		openGoals()
	end
	for i, q in goals.rows do
		local n, all = me:GetAttribute("G" .. i) or 0, q.goal.N
		local state = if n < 0 then "got" elseif n >= all then "ready" else ""
		local share = if n < 0 then 1 else math.clamp(n / all, 0, 1)
		q.num.Text = `{if n < 0 then all else n}/{all}`
		q.fill.Visible, q.fill.Size = share > 0, UDim2.new(share, if share > 0.05 then -4 else 6, 1, -4)
		if state ~= q.state then
			if state == "got" and q.state == "ready" then
				local y = 46 + (i - 1) * 78 + 35
				fly(goals.frame, V2(476, y), V2(436, 18))
				Art.sound("upgrade", 0.5)
			end
			q.state, q.go.Visible, q.pay.Visible, q.got.Visible = state, state == "ready", state == "", state == "got"
			paint(q.row, if state == "ready" then GOLD elseif state == "got" then GREEN else NAVY)
		end
	end
	local left = math.max(0, math.ceil(((goals.day + 1) * 86400 - workspace:GetServerTimeNow()) / 60))
	goals.foot.Text = if left >= 60 then `New goals in {left // 60} h {left % 60} min` else `New goals in {left} min`
end

-- THE LOBBY. Left: what you have. Bottom: PLAY and your team. Right: the next star. The middle stays free
local home = new("Frame", root, { Name = "Home", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false })
local function open(what: any): boolean
	return Cfg.open(what, function(k)
		return me:GetAttribute(k)
	end)
end
local function side(y: number, color: Color3, picture: string, word: string, press: () -> ()): any
	local b = button(home, color, U2(116, 48), { Name = word, Position = U2(14, y) }, press)
	icon(b, picture, 54, { Position = U2(-9, -10) })
	text(b, word, 17, { Position = U2(45, 0), Size = UDim2.new(1, -49, 1, 0) })
	return b
end
local units = side(56, rgb(52, 150, 196), "Llanero", "UNITS", function()
	openUnits()
end)
local chest = side(116, rgb(214, 130, 40), "Chest", "CHEST", openChest)
local todo = side(176, rgb(126, 88, 214), "Target", "GOALS", openGoals)
local openShop: () -> ()
local shop = side(60, rgb(44, 158, 84), "Bolt", "SHOP", function()
	openShop()
end)
shop.AnchorPoint, shop.Position = V2(1, 0), UDim2.new(1, -12, 0, 60)
local invite = side(60, rgb(58, 116, 222), "Llanero", "INVITE", Store.invite) -- the picture is you
do
	local face = invite:FindFirstChildOfClass("ImageLabel")
	face.Image, face.ImageRectSize, face.ImageRectOffset = `rbxthumb://type=AvatarHeadShot&id={math.max(1, me.UserId)}&w=150&h=150`, V2(0, 0), V2(0, 0)
	badge(invite, `+{Cfg.Guest.Host} GOLD`, rgb(214, 130, 24), 82).Position = UDim2.new(1, -40, 0, 0)
end
local todoReady = badge(todo, "1", RED, 24)
todoReady.Position = UDim2.new(1, -4, 0, 2)
local ready = badge(chest, "1", RED, 24)
ready.Position = UDim2.new(1, -4, 0, 2)

-- a page of big cards: the picture fills the card, the words stand on a dark foot. Gives the cards
local function page(name: string, list: { any }, w: number, h: number, stay: boolean?): ({ any }, any)
	local gap, out = 14, {}
	w = math.min(w, (724 - gap * (#list - 1)) / #list)
	local wide = w * #list + gap * (#list - 1)
	local f = window(math.max(wide, 440), h + 54, name, stay)
	for i, q in list do
		local b = button(f, if q.open then q.color else GREY, U2(w, h), { Name = q.name, Position = UDim2.new(0.5, (i - 1) * (w + gap) - wide / 2, 0, 54), Visible = false }, function()
			if q.open then
				q.press()
			else
				Hud.toast(`Beat {Cfg.Units[q.need].Name} first!`, rgb(255, 120, 110))
				Art.sound("deny", 0.4)
			end
		end)
		local foot = new("Frame", b, { BackgroundColor3 = DEEP, BorderSizePixel = 0, AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(1, -4, 0, if q.two then 124 else 104), ZIndex = 3 })
		new("UICorner", foot, { CornerRadius = UDim.new(0, 6) })
		new("UIGradient", foot, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.25), NumberSequenceKeypoint.new(1, 0.05) }) })
		line(b)
		if not q.open then
			local l = mark(b, "Lock")
			l.Size, l.Position = U2(58, 58), UDim2.new(0.5, 0, 0.42, 0)
		end
		local up = if q.two and q.open then q.up or 20 else 0 -- room for a second small line
		text(foot, q.title, 23, { AnchorPoint = V2(0, 1), Position = UDim2.new(0, 0, 1, -31 - up), Size = UDim2.new(1, 0, 0, 26) })
		if q.open then
			q.foot = foot
		end
		if q.line or not q.open then
			text(foot, if q.open then q.line else `Beat {Cfg.Units[q.need].Name} first`, 14, { AnchorPoint = V2(0, 1), Position = UDim2.new(0, 8, 1, -10 - up), Size = UDim2.new(1, -16, 0, 18), FontFace = BOLD, TextColor3 = if q.open then rgb(214, 220, 240) else rgb(255, 206, 110) })
		end
		task.delay(0.03 + 0.05 * i, function() -- one after the other, each grows out of its corner
			b.Visible, b.Squish.Scale = true, 0.8
			Tween:Create(b.Squish, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end)
		out[i] = b
	end
	return out, f
end
function openShop()
	local list = {}
	for _, q in Store.list() do
		local full = false -- never sell a unit that has all its stars
		for _, k in q.Units or {} do
			full = full or (mine("U_" .. k) or 0) >= Cfg.MaxStars
		end
		if not full or mine("P_" .. q.Key) then
			table.insert(list, { name = q.Key, title = q.Title, line = q.Line, color = q.Color, open = true, two = true, up = 29, q = q, press = function()
				if q.Pass and mine("P_" .. q.Key) then
					Hud.toast("You own this already!", rgb(130, 245, 150))
				else
					Store.buy(q)
				end
			end })
		end
	end
	local cards_, f = page("SHOP", list, 168, 262)
	local tags = {}
	for i, b in cards_ do
		local q = list[i].q
		if q.Units then
			for n = 2, 1, -1 do -- whole figures: a cut one showed its edge
				Art.body(icon(b, q.Units[n], 140, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, if n == 1 then -30 else 32, 0, if n == 1 then 170 else 158), ZIndex = 2 }), q.Units[n])
			end
		elseif q.Key == "Slot" then
			Art.body(icon(b, "Chupacabra", 168, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 0, 172), ZIndex = 2 }), "Chupacabra")
		else
			icon(b, if q.Key == "Fast" then "Bolt" else "Heart", 124, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 84), ZIndex = 2 })
		end
		if q.Key == "Slot" or q.Key == "Fast" then
			local sign = badge(b, if q.Key == "Slot" then "+1" else "3x", INK, 50)
			sign.Size, sign.Position = U2(50, 30), UDim2.new(1, -34, 0, 26)
			sign.TextLabel.TextSize = 20
		end
		local tag = new("Frame", list[i] and b, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -16, 0, 26), ZIndex = 5 })
		plate(tag, GREEN)
		tags[i] = { q = q, tag = tag, word = text(tag, "", 16, { Size = UDim2.fromScale(1, 1), ZIndex = 7 }) }
	end
	local function show()
		for _, t in tags do
			local own = t.q.Pass and mine("P_" .. t.q.Key)
			t.word.Text = if own then "OWNED" elseif t.q.Key == "Life" and (mine("Lives") or 0) > 0 then `{Store.price(t.q)}   (you have {mine("Lives")})` else Store.price(t.q)
			paint(t.tag, if own then GREY else GREEN)
		end
	end
	show()
	local wait = me.AttributeChanged:Connect(show)
	f.Destroying:Once(function()
		wait:Disconnect()
	end)
end
-- which map: in the lobby
local function pickMap()
	local list = {}
	for _, name in Cfg.MapOrder do
		local m = Cfg.Maps[name]
		table.insert(list, { name = name, title = m.Title, line = m.Why, color = rgb(120, 132, 176), open = open(m), need = m.Need, press = function()
			closeWindow()
			Act:FireServer("Go", name)
		end })
	end
	for i, b in page("PICK A MAP", list, 290, 250) do
		local m = Cfg.Maps[list[i].name]
		local pic = new("ImageLabel", b, { BackgroundTransparency = 1, Image = Art.Maps[list[i].name], ScaleType = Enum.ScaleType.Crop, Position = U2(2, 2), Size = UDim2.new(1, -4, 1, -4), ImageColor3 = if list[i].open then WHITE else rgb(58, 54, 84), ZIndex = 2 })
		new("UICorner", pic, { CornerRadius = UDim.new(0, 6) })
		if list[i].open then
			local tag = badge(b, m.Tag, (if m.Tag == "HARDER" then Cfg.Modes.HARD else Cfg.Modes.EASY):Lerp(INK, 0.12), 92)
			tag.Position, tag.Size, tag.TextLabel.TextSize = U2(56, 20), U2(92, 25), 15
		end
		if m.Pay > 1 then
			local more = badge(b, `+{math.round(m.Pay * 100 - 100)}% GOLD`, rgb(230, 150, 30), 116)
			more.Position, more.Size, more.TextLabel.TextSize = UDim2.new(1, -68, 0, 20), U2(116, 25), 15
		end
	end
end
-- which gamemode: on the map
local modes: any = nil
local function pickMode()
	local offered = string.split(State:GetAttribute("Options") or "", ",")
	local list = {}
	for _, m in Cfg.ModeOrder do
		local name, hard, endless = Cfg.mode(m)
		local l = Cfg.Legends[name]
		local mode = if endless then "ENDLESS" elseif hard then "HARD" else l.Mode
		local title, small = Cfg.modeWords(m)
		table.insert(list, { name = m, legend = name, mode = mode, hard = hard, endless = endless, title = title, line = small, two = true, color = Cfg.Modes[mode], open = table.find(offered, m) ~= nil, need = if hard or endless then name else l.Need or name, press = function()
			Act:FireServer("Vote", m)
		end })
	end
	local cards_, f = page("CHOOSE A GAMEMODE", list, 212, 282, true)
	modes = { list = {}, frame = f, time = text(f, "", 17, { AnchorPoint = V2(1, 0), Position = UDim2.new(1, -4, 0, 1), Size = U2(140, 34), TextXAlignment = Enum.TextXAlignment.Right }) }
	for i, b in cards_ do
		local q, l = list[i], Cfg.Legends[list[i].legend]
		local dark = if q.open then WHITE else rgb(92, 88, 124)
		local stand = icon(b, q.legend, math.min(176, b.Size.X.Offset - 8), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -34), ZIndex = 2, ImageColor3 = dark }) -- until the big picture has arrived
		local face = new("ImageLabel", b, { Name = "Scene", BackgroundTransparency = 1, Image = Art.Cards[if q.endless then "Endless" .. q.legend else q.name], ScaleType = Enum.ScaleType.Crop, Position = U2(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 2, ImageColor3 = dark })
		new("UICorner", face, { CornerRadius = UDim.new(0, 6) })
		stand.Visible = not face.IsLoaded
		task.spawn(function() -- IsLoaded does not tell when it changes
			while face.Parent and not face.IsLoaded do
				task.wait(0.2)
			end
			stand.Visible = false
		end)
		local mode = badge(b, q.mode, q.color:Lerp(INK, 0.12), 84)
		mode.Position, mode.Size = UDim2.new(0, 50, 0, 18), U2(84, 25)
		mode.TextLabel.TextSize, mode.Visible = 15, q.mode ~= q.title -- HARD and ENDLESS say it already
		if q.open and q.endless then
			local best = me:GetAttribute("B_" .. q.legend) or 0
			text(q.foot, if best > 0 then `Best wave: {best}` else "How far can you get?", 14, { AnchorPoint = V2(0, 1), Position = UDim2.new(0, 0, 1, -10), Size = UDim2.new(1, 0, 0, 18), FontFace = BOLD, TextColor3 = rgb(224, 200, 255) })
			if best == 0 then
				badge(b, "NEW", RED, 50).Position = UDim2.new(1, -22, 0, 6)
			end
		elseif q.open then
			local waves = #l.Waves
			local gold = math.floor((Cfg.WaveGold * waves + (if q.hard then l.HardSide.WinGold else l.WinGold)) * Cfg.Pay / 5 + 0.5) * 5
			price(q.foot, "Gold", 15, { AnchorPoint = V2(0, 1), Position = UDim2.new(0, 0, 1, -8) }, "Win").Text = tostring(gold)
			if (me:GetAttribute((if q.hard then "H_" else "W_") .. q.legend) or 0) == 0 then
				badge(b, "NEW", RED, 50).Position = UDim2.new(1, -22, 0, 6)
			end
		end
		local n = badge(b, "", GREEN, 74)
		n.Position = UDim2.new(0.5, 0, 1, 2)
		modes.list[i] = { b = b, n = n, name = q.name, rim = b.Rim.Color }
	end
end
local function drawModes()
	local left = State:GetAttribute("VoteTime") or 0
	modes.time.Text = `Starts in {left}`
	modes.time.TextColor3 = if left <= 5 then rgb(255, 120, 110) else WHITE
	for _, q in modes.list do
		local votes = 0
		for _, p in Players:GetPlayers() do
			votes += if p:GetAttribute("Vote") == q.name then 1 else 0
		end
		local mine = me:GetAttribute("Vote") == q.name
		q.n.Visible = votes > 0
		q.n.TextLabel.Text = if votes == 1 then "1 VOTE" else `{votes} VOTES`
		q.b.Rim.Color, q.b.Rim.Thickness = if mine then WHITE else q.rim, if mine then 3.4 else 1.8
	end
end
local play = button(home, GREEN, U2(196, 54), { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -76) }, function()
	local only, n = nil, 0
	for _, name in Cfg.MapOrder do
		if open(Cfg.Maps[name]) then
			only, n = only or name, n + 1
		end
	end
	if n == 1 then -- nothing to choose yet
		Act:FireServer("Go", only)
	else
		pickMap()
	end
end, "go")
text(play, "PLAY", 30, { Size = UDim2.fromScale(1, 1) })
shine(play)
local tip = text(home, "Press PLAY or walk through a gate!", 18, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -138), TextColor3 = rgb(255, 232, 150) })
-- you stand on a pad: when it leaves, who is coming, and a button for going now
local gate = new("Frame", home, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -76), Size = U2(330, 92), Visible = false })
plate(gate, NAVY, "glass")
local gateName = text(gate, "", 19, { Position = U2(0, 6), Size = UDim2.new(1, 0, 0, 22) })
local function cell(x: number, word: string): any
	text(gate, word, 11, { Position = U2(x, 35), Size = U2(84, 14), FontFace = BOLD, TextColor3 = rgb(196, 204, 230) })
	return text(gate, "", 23, { Position = U2(x, 50), Size = U2(84, 28) })
end
local gateTime, gateMen = cell(8, "Leaves in"), cell(238, "Players")
text(button(gate, GREEN, U2(134, 46), { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 36) }, function()
	Act:FireServer("Start")
end, "go"), "START", 22, { Size = UDim2.fromScale(1, 1) })
-- the next star
local nextOne = new("Frame", home, { BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = U2(340, 50) }) -- top middle: there is only roof behind it
strip(nextOne, { AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = U2(420, 50) })
local nextIcon = icon(nextOne, "Silbon", 50, { Position = U2(36, -2) })
local nextBar, setStars = starBar(nextOne, 24, { Position = U2(94, 3) })
local starLine = text(nextOne, "", 13, { Position = U2(94, 29), Size = U2(240, 17), FontFace = BOLD, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rgb(255, 224, 150) })
local function drawHome()
	local goal = Cfg.LegendOrder[1]
	for _, n in Cfg.LegendOrder do -- the first legend you can fight that has a star missing
		if open(Cfg.Legends[n]) and (me:GetAttribute("U_" .. n) or 0) < Cfg.MaxStars then
			goal = n
			break
		end
	end
	local have, miss = starsOf(goal)
	setStars(have, miss / Cfg.DropSure)
	Art.icon(nextIcon, goal)
	starLine.Text = if have == 0 and miss == 0 and (me:GetAttribute("W_" .. goal) or 0) == 0 then `Beat {Cfg.Units[goal].Name}!` else Cfg.nextStar(have, miss, 1, Cfg.Units[goal].Name)
	local on = me:GetAttribute("Gate") or ""
	gate.Visible, play.Visible = on ~= "", on == ""
	if on ~= "" then
		gateName.Text, gateTime.Text, gateMen.Text = Cfg.Maps[on].Title, tostring(State:GetAttribute("T_" .. on) or 0), `{State:GetAttribute("N_" .. on) or 0}/{Cfg.PadMax}`
	end
end

-- TRAVEL: a picture of where you are going, over everything, until you stand there
local trip = new("ScreenGui", me.PlayerGui, { Name = "LTDTravel", ResetOnSpawn = false, DisplayOrder = 60, ScreenInsets = Enum.ScreenInsets.None, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
local tripAll = new("CanvasGroup", trip, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = DEEP, BorderSizePixel = 0 })
local tripPic = new("ImageLabel", tripAll, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop })
local tripFoot = new("Frame", tripAll, { AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = DEEP, BorderSizePixel = 0, ZIndex = 2 })
new("UIGradient", tripFoot, { Rotation = 90, Transparency = NumberSequence.new(1, 0) })
local tripName = text(tripAll, "", 44, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -62), Size = UDim2.new(1, 0, 0, 50) })
local tripLine = text(tripAll, "", 18, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -36), Size = UDim2.new(1, 0, 0, 24), FontFace = BOLD, TextColor3 = rgb(255, 224, 150) })
local trips = 0
function Hud.travel(place: string)
	trips += 1
	local id, m = trips, Cfg.Maps[place] or Cfg.Lobby
	closeWindow()
	tripPic.Image, tripName.Text, tripPic.Size = Art.Maps[place], m.Title, UDim2.fromScale(1, 1)
	trip.Enabled, tripAll.GroupTransparency = true, 1
	Tween:Create(tripAll, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
	Tween:Create(tripPic, TweenInfo.new(12, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1.12, 1.12) }):Play()
	if not game:GetService("RunService"):IsStudio() then -- the same picture stays up while the other server loads
		pcall(function()
			game:GetService("TeleportService"):SetTeleportGui(trip:Clone())
		end)
	end
	task.spawn(function()
		local t = 0
		while id == trips and trip.Enabled do
			tripLine.Text = "Travelling" .. string.rep(".", t % 4)
			t += 1
			task.wait(0.3)
			if t > 100 then -- half a minute: something is wrong, give the screen back
				Hud.stay()
			end
		end
	end)
end
function Hud.arrive()
	trips += 1
	local id = trips
	Tween:Create(tripAll, TweenInfo.new(0.35), { GroupTransparency = 1 }):Play()
	task.delay(0.36, function()
		if id == trips then
			trip.Enabled = false
		end
	end)
end
function Hud.stay() -- still here. After a match its window comes back, else there would be nothing to press
	Hud.arrive()
	if ended and phase() == "Result" then
		task.spawn(Hud.finish, ended, true)
	end
end
local came = game:GetService("TeleportService"):GetArrivingTeleportGui()
if came then
	came.Parent = me.PlayerGui
	task.spawn(function()
		local t = os.clock()
		while me:GetAttribute("Gold") == nil and os.clock() - t < 45 do -- after a crash the progress can take half a minute
			task.wait(0.1)
		end
		task.wait(0.8)
		came:Destroy()
	end)
end
function Hud.legend()
	bossName.Text = Cfg.Title
	bossName.TextColor3 = if Cfg.Hard then rgb(255, 120, 110) else WHITE
	Art.icon(bossIcon, Cfg.Legend)
	bossMarks()
end
Hud.legend()

-- INPUT on the map
local function tap(at: Vector2)
	if home.Visible and not first() then -- a legend in the lobby: yours greets you, the others say what to do
		local name = Home.pick(at)
		if name == "Team" or name == "Chest" then
			Art.sound("click", 0.35)
			if name == "Team" then
				openUnits()
			else
				openChest()
			end
		elseif name and (me:GetAttribute("U_" .. name) or 0) > 0 then
			if Home.greet(name) and Art.Home[name].Whistle then
				Hud.whistleSound()
			end
		elseif name then
			Hud.toast(Cfg.statueLine(name, function(k)
				return me:GetAttribute(k)
			end), rgb(255, 224, 150))
			Art.sound("click", 0.35)
		end
		return
	end
	if windowOpen or phase() == "Ready" or phase() == "Vote" or phase() == "Result" or Boss.Playing then
		return
	end
	local id = World.pick(at)
	if id and World.units[id].hat then -- his hat: off with it
		Act:FireServer("Unhat", id)
	elseif placing then
		placeAt = World.ground(at) or placeAt
		if not touch() then
			confirm()
		end
	else
		World.select(id)
	end
end
UIS.InputBegan:Connect(function(i, used)
	if used then
		return
	end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		tap(UIS:GetMouseLocation())
	elseif i.KeyCode == Enum.KeyCode.B then
		bow()
	elseif i.KeyCode == Enum.KeyCode.Q then
		stopPlacing()
		World.select(nil)
	elseif i.KeyCode.Value >= Enum.KeyCode.One.Value and i.KeyCode.Value <= Enum.KeyCode.Five.Value then
		local c = cards[i.KeyCode.Value - Enum.KeyCode.One.Value + 1]
		if c and tray.Visible and phase() ~= "Ready" and phase() ~= "Result" and not windowOpen then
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
		Hud.toast(if game:GetService("RunService"):IsStudio() then "Studio test: progress is not saved" else "Your progress is not being saved. Please join again!", rgb(255, 200, 120), 7)
	end
end
me:GetAttributeChangedSignal("Saves"):Connect(saveNote)
saveNote()
local tookFrom = os.clock()
local wasPhase, at, shownCoins, asked = "", 0, 0, ""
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
		if p == "Ready" or p == "Vote" or p == "Result" then
			stopPlacing()
			World.select(nil)
		end
		if wasPhase == "Result" or p == "Ready" or p == "Vote" or p == "Count" or p == "Result" then
			closeWindow()
			modes, asked = nil, ""
		end
		if p == "Count" and (wasPhase == "" or wasPhase == "Ready" or wasPhase == "Vote" or wasPhase == "Result") then
			tookFrom = os.clock()
		elseif p == "Result" then
			tookTime = os.clock() - tookFrom
		end
		if wasPhase == "Result" then
			ended = nil
		end
		local other = (p == "Ready") ~= (wasPhase == "Ready")
		wasPhase = p
		if other then
			rebuildTray()
		end
	end
	local offer = State:GetAttribute("Options") or ""
	if p == "Vote" and offer ~= "" and offer ~= asked and me:GetAttribute("Gold") ~= nil then
		asked = offer
		pickMode()
	end
	if modes and modes.frame == current then
		drawModes()
	end
	if goals and goals.frame == current then
		drawGoals()
	end
	if purse then
		local gold = me:GetAttribute("Gold") or 0
		purse.shown = if math.abs(gold - purse.shown) < 4 then gold else purse.shown + (gold - purse.shown) * 0.25
		purse.label.Text = comma(math.floor(purse.shown + 0.5))
	end
	if Gui.TouchControlsEnabled == windowOpen and not Boss.Playing then -- no stick and no jump button in front of a page
		Gui.TouchControlsEnabled = not windowOpen
	end
	local lobby, playing = p == "Ready", p ~= "Ready" and p ~= "Vote" and p ~= "Result"
	home.Visible, top.Visible, speedBtn.Visible, leaveBtn.Visible = lobby and not windowOpen, playing, playing, playing or p == "Result" and not ended and not windowOpen and not trip.Enabled
	local loaded = me:GetAttribute("Gold") ~= nil
	play.TextLabel.Text = if loaded then "PLAY" else "LOADING"
	play.TextLabel.TextSize = if loaded then 30 else 22
	local full = loaded and not first()
	chest.Visible, units.Visible, todo.Visible, nextOne.Visible, tip.Visible = full, full, full, full, loaded and not full
	shop.Visible, invite.Visible = full and #Store.list() > 0, full and Store.CanInvite
	invite.AnchorPoint, invite.Position = V2(1, 0), UDim2.new(1, -12, 0, if shop.Visible then 122 else 68)
	local claims = goalsReady()
	todoReady.Visible, todoReady.TextLabel.Text = claims > 0, tostring(claims)
	goldPill.Visible = lobby and full and not windowOpen
	if home.Visible and loaded then
		drawHome()
	end
	local gift = lobby and full and not trip.Enabled and not Reveal.On and (me:GetAttribute("Gate") or "") == "" and Goals.gift(me) or nil
	if not lobby then
		Hud.Quiet = 0
	elseif gift and not windowOpen then
		Hud.Quiet += 0.07
		if Hud.Quiet > 1.4 then
			Hud.Quiet = -1e9 -- closed without taking it: it comes back after your next match
			Hud.gift(gift)
		end
	end
	musicBtn.Visible, musicBtn.Position = loaded and (full or not lobby) and not Reveal.On, UDim2.new(1, if playing then -84 else -12, 0, 8)
	Art.icon(musicIcon, if me:GetAttribute("NoMusic") then "Mute" else "Note")
	toastBox.Parent = if windowOpen then pop else root
	toastBox.Position = if windowOpen and ended then UDim2.new(0.5, 0, 0, 40) elseif playing and bossBack.Visible and not windowOpen then UDim2.new(0.5, 0, 0, 118) else UDim2.new(0.5, 0, 1, if windowOpen then -14 elseif lobby then -186 else -170) -- his tricks are told under his bar
	local aiming = placing ~= nil and touch() -- on a phone the two buttons take the place of the cards
	coins.Visible, tray.Visible = playing and not aiming, (playing or lobby and full) and not windowOpen and not aiming
	hint.Position = UDim2.new(0.5, 0, 1, if aiming then -80 else -144)
	hintStrip.Position, hintStrip.Visible = hint.Position, hint.Text ~= ""
	local gold = me:GetAttribute("Gold") or 0
	goldText.Text = comma(gold)
	ready.Visible = gold >= Cfg.CrateCost
	ready.TextLabel.Text = tostring(gold // Cfg.CrateCost)
	local c = coinsNow()
	shownCoins = if math.abs(c - shownCoins) < 2 then c else shownCoins + (c - shownCoins) * 0.5
	coinText.Text = tostring(math.floor(shownCoins + 0.5))
	if coins.Visible then
		local n, most = 0, Cfg.UnitCaps[math.clamp(#game:GetService("Players"):GetPlayers(), 1, #Cfg.UnitCaps)]
		for _, u in State.Units:GetChildren() do
			n += if u:GetAttribute("owner") == me.UserId then 1 else 0
		end
		Hud.room.Text, Hud.room.TextColor3 = `{n}/{most}`, if n >= most then rgb(255, 176, 90) else WHITE
	end
	for _, q in cards do
		local can = lobby or c >= Cfg.Units[q.kind].Cost
		q.pic.ImageColor3 = if can then WHITE else rgb(184, 180, 200)
		if can ~= q.can then
			q.can = can
			paint(q.b, if can then Cfg.Rarity[Cfg.Units[q.kind].Rarity].Color else GREY)
			q.rim = q.pick.Color
		end
		q.pick.Color, q.pick.Thickness = if placing == q.kind then WHITE else q.rim, if placing == q.kind then 3.4 else 1.8
		if q.price then
			q.price.TextColor3 = if can then WHITE else rgb(255, 130, 120)
		end
	end
	if playing then
		local wave = State:GetAttribute("Wave") or 0
		waveText.Text = if Cfg.Endless then tostring(wave) else `{wave}/{#Cfg.Waves}`
		local left, soon = 0, State:GetAttribute("Count") or 0
		for _ in World.enemies do
			left += 1
		end
		leftWord.Visible = p ~= "Count" or soon > 0
		leftText.Visible = leftWord.Visible
		leftWord.Text, leftText.Text = if p == "Count" then "Starts in" else "Enemies", if p == "Count" then tostring(math.ceil(soon)) else tostring(left)
		waveText.TextColor3 = if wave > 0 and wave % Cfg.Lap == 0 then rgb(255, 92, 88) else WHITE
		local hp, boss = State:GetAttribute("BaseHP") or 0, State:GetAttribute("Boss") or -1
		baseFill.Size = UDim2.new(math.clamp(hp / Cfg.BaseHP, 0, 1), -4, 1, -4)
		if hp > (Hud.hpWas or 0) then -- filled again: a new match, or the second chance
			baseFill.BackgroundColor3 = Hud.hpColor()
		end
		Hud.hpWas = hp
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
