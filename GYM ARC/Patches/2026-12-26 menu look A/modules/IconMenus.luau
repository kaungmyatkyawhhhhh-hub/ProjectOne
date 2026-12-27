-- IconMenus (after Christmas 2026): the menus with the owner's bought icons (owner's yes, 24 Dec). Shared/UI/IconMenus.
-- It only DRAWS. Each old window keeps every rule (what you own, prices, claims) and hands over ctx; a switch that is off = this is never loaded.
-- One layout, 844x390 (phone px); a PC shows the same one 1.4x in the middle. Drawings: Art/UIKit/icons_24dec. Pictures: Config/IconArt.
-- Switches: Config/GlowUI IconMore, IconDaily, IconItems, IconShop, IconXmas, IconWalk, and Tilt3D. In Studio: workspace attribute TestIconMore = true ...
-- IconSkin = the steel look (coloured steel cards in one black rubber window; drawings and numbers: Art/UIKit/gym_steel_24dec). Off = the look of v4841, to the pixel.
-- EVERY card, button, tab, title, window, pill and the growth card is drawn here, for all screens: the look itself (colours, plates) is in IconMenus.Paint: change it there, nowhere else.
local TweenService = game:GetService("TweenService")
local Shared = script.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local IconArt = require(Shared.Config.IconArt)
local Glow = require(script.Parent.Glow)
local Layout = require(script.Parent.Layout)
local Kit = require(script.Parent.Kit)
local New = Glow.New
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left

local M = {}
M.W, M.H = 844, 390
M.Big = 1.4 -- a PC
M.Touch = 59 -- the smallest tap area: 44 real px on the smallest phone (667 x 375)
M.Color = require(script.Paint).Color
function M.On(screen: string): boolean return GlowUI.On(if screen == "Tilt" then "Tilt3D" else "Icon" .. screen) end

-- where the 844x390 stage goes on this screen (all in Glow.Root's units). A notch makes it a little smaller, so nothing sits under it
function M.Fit(screen)
	local k = if screen.phone then math.min(1, (screen.size.X - 2 * math.max(screen.left, screen.right) - 8) / (M.W - 40)) else M.Big
	return k, (screen.size.X - M.W * k) / 2, (screen.size.Y - M.H * k) / 2
end

function M.Skin(): boolean return M.On("Skin") end

------------------------------------------------------------------ the steel look's plates (no strokes: a picture's edge stays smooth when the window tilts)
local Paint = require(script.Paint)
Paint.Use(Glow.New)
local Motion = require(script.Motion)
local INK, LETTERS = Paint.Ink, Paint.Look.Letters
local seq, hex, plate, box = Paint.Seq, Paint.Hex, Paint.Plate1, Paint.Box
-- the whole card: look { calm = done or locked, ready = you can take it now: a bright gold rim and a soft glow, bare = the growth card: no weight plate, no dark foot, picked, at = { cx, cy } of its picture (false = none), w, h, k = size of its lines, r = its corner }
local function paint(face: Instance, color: Color3, w: number, h: number, look)
	local k = look.k or 1
	local down = Paint.Look.Down[if math.min(w, h) > 90 then "big" else "small"]
	face:SetAttribute("Pop", true) -- (it jumps up when the window opens)
	if look.picked then
		if not Paint.A then Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = M.Color.White, ImageTransparency = 0.35 }) end
		plate(face, "Ring", 7 * k, -4 * k, -4 * k, -4 * k, -(4 + down) * k, if Paint.A then Color3.fromHex(Paint.Look.Colors.Gold[1]) else M.Color.White)
	end
	if look.ready and not look.picked and not Paint.A then Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = Color3.fromHex(Paint.Look.Ready), ImageTransparency = 0.4 }) end
	local at = look.at
	if at == nil and not look.bare then at = { w * 0.5, h * 0.38 } end
	Paint.Card(face, color, w, h, { k = k, r = look.r, dim = look.calm, ready = look.ready, picked = look.picked, at = at or nil, foot = not look.bare, down = down, button = look.walk })
end
-- a layer under what an older script drew in `parent`
function M.Under(parent: Instance, z: number?): Frame return New("Frame", { Name = "Skin", Size = UDim2.fromScale(1, 1), ZIndex = z or 0 }, parent) end
M.A, M.Caps, M.OnBar = Paint.A, Paint.Caps, Paint.OnBar -- (look A: LookA.luau)
M.Of, M.Rare, M.Knows, M.Tell = Paint.Of, Paint.Rare, Paint.Knows, Paint.Tell -- (the colour of a thing by its meaning: the one table is Paint.Look)
function M.Tile(face: Instance, color: Color3, w: number, h: number, look: { [string]: any }?) paint(face, color, w, h, look or {}) end
-- a small dark button (growth card) or a dark label
function M.Mini(face: GuiObject)
	face.BackgroundTransparency = 1
	box(M.Under(face), { r = Paint.Look.Corner, line = 2.5, fill = hex(Paint.Look.Buttons.glass[1], Paint.Look.Buttons.glass[2]) })
end
-- a progress bar in a dark track; go = green: you can take it
function M.Bar(parent: Instance, go: boolean?, x: number, y: number, w: number, h: number)
	if not M.Skin() then
		local track, set = Glow.Bar(parent, if go then M.Color.Green else M.Color.Orange, { Name = "Bar", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, h)
		return track, set
	end
	local track = New("Frame", { Name = "Bar", Position = UDim2.fromOffset(x, y - 2), Size = UDim2.fromOffset(w, h + 4) }, parent)
	local r, e = Paint.Look.Corner, if h < 12 then 2 else 3
	plate(track, "Ink", r, 0, 0, 0, 0, if M.A then Color3.fromHex((Paint.Look :: any).Track) else INK)
	plate(track, "Well", 1.5, e, e, e, e, hex(Paint.Look.Well[1], Paint.Look.Well[2]))
	local room = New("Frame", { Name = "Room", Position = UDim2.fromOffset(e, e), Size = UDim2.new(1, -2 * e, 1, -2 * e) }, track)
	local part = New("Frame", { Name = "Share", Size = UDim2.fromScale(0, 1) }, room)
	plate(part, "Fill", 1.5, 0, 0, 0, 0, Paint.Fill(go))
	local least = 2 * 1.5 / math.max(w - 2 * e, 1)
	local key = (if parent.Parent then parent.Parent.Name else "") .. "|" .. x .. "|" .. y
	return track, function(share: number)
		share = math.clamp(share, 0, 1)
		part.Visible = share > 0.004
		Motion.Fill(part, key, share, least)
	end
end
-- a line beside the tabs (Daily): two rows where the bright look has less room
-- (look A: a tab and a picked card have their own sound, Config/Sounds; every other tap clicks. The shop hands in its own api)
function M.Sound(api, name: string) if M.A then require(Shared.Audio).PlayUI(name) else api.click() end end
function M.Hint(stage: Instance, text: string, from: number)
	local x = math.max(508, from + 4)
	if not M.Skin() then return M.Text(stage, text, 16, x, 20, 774 - x, M.Color.Warm) end
	x = from + 6
	if M.A then -- (big enough for a phone: one line, or two short ones)
		local one = #text < 16
		return M.Text(stage, text, if one then 20 else 16, x, if one then 18 else 5, 780 - x, if M.A then nil else M.OnBar, nil, if one then nil else { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 48) })
	end
	return M.Text(stage, text, 14, x, 10, 780 - x, if M.A then nil else M.OnBar, nil, { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 38) })
end
-- buttons answer: under the mouse they come 4 % nearer and get a white edge, pressed they go in and get darker, let go they spring back
local function press(button: GuiButton, face: GuiObject, w: number)
	local scale = New("UIScale", { Name = "Press" }, button)
	local dark, light, over = nil, nil, false
	local function to(down: boolean)
		if down and not dark then dark = plate(face, "Down", Paint.Look.Corner, 0, 0, 0, 0, INK, 0.8) end
		if over and not light then
			light = New("ImageLabel", { Name = "Over", Image = IconArt.Shape.rim, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = 0.15, ImageTransparency = 0.25, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2) }, face)
		end
		if dark then dark.Visible = down end
		if light then light.Visible = over and not down end
		local want = if down then Motion.Press elseif over then math.min(1 + 8 / w, 1.05) else 1
		TweenService:Create(scale, TweenInfo.new(if down then 0.06 else 0.22, if down then Enum.EasingStyle.Quad else Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = want }):Play()
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then to(true) end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then to(false) end
	end)
	button.MouseEnter:Connect(function()
		over = game:GetService("UserInputService").MouseEnabled
		if over then to(false) end
	end)
	button.MouseLeave:Connect(function()
		over = false
		to(false)
	end)
end
M.Press = press
-- the cards of a window jump up one after the other, left to right (0.05 s apart, taps work at once)
function M.PopIn(root: Instance)
	local n = 0
	for _, face in ipairs(root:GetDescendants()) do
		if face:IsA("GuiObject") and face:GetAttribute("Pop") and n < 40 then
			local scale = face:FindFirstChildOfClass("UIScale") or New("UIScale", { Name = "Pop" }, face)
			scale.Scale = 0.8
			TweenService:Create(scale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, math.min(n * 0.05, 0.4)), { Scale = 1 }):Play()
			n += 1
		end
	end
end
-- a window fades in, the words' outlines with it
function M.Fade(root: Instance, seconds: number)
	if M.Skin() then
		for _, item in ipairs(root:GetDescendants()) do
			if item:IsA("UIStroke") and item.Name == "Edge" then
				item.Transparency = 1
				TweenService:Create(item, TweenInfo.new(seconds), { Transparency = 0 }):Play()
			end
		end
		if not Glow.Still() then M.PopIn(root) end
	end
	Glow.FadeIn(root, seconds)
end

------------------------------------------------------------------ pieces (x, y, w, h in stage px)
function M.Icon(parent: Instance, art: string?, x: number, y: number, s: number, props: { [string]: any }?): ImageLabel
	local p: { [string]: any } = { Name = "Icon", Image = "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s) }
	if M.A and art == "coins" and s < 60 then art = "coin" end -- (small: one coin reads better than two piles)
	if art and art ~= "" then p.Image = if string.find(art, "rbx", 1, true) then art else IconArt.Get(art) or "" end
	for key, value in pairs(props or {}) do p[key] = value end
	local icon = New("ImageLabel", p, parent)
	if s >= 40 and p.Name ~= "TitleIcon" and M.Skin() then Motion.Float(icon, math.min(s / 20, 5)) end -- (stands a little in front of its card)
	return icon
end
-- (on bright cards: numbers yellow, light blue and light green words white)
local SKINWORD = { ffd84a = Color3.fromHex("#FFE14F"), ffb35c = Color3.fromHex("#FFD35C"), ["8fd0ff"] = Color3.new(1, 1, 1), ["7dffb0"] = Color3.new(1, 1, 1), c3c8d2 = Color3.fromHex("#DFE4EE") }
if Paint.A then for key, hexa in pairs((Paint.Look :: any).Words) do SKINWORD[key] = Color3.fromHex(hexa) end end
-- (the letters start at y, like the drawing; a long text shrinks)
function M.Text(parent: Instance, text: string, size: number, x: number, y: number, w: number, color: Color3?, align: Enum.TextXAlignment?, props: { [string]: any }?): TextLabel
	local p: { [string]: any } = { TextColor3 = color or M.Color.White, TextXAlignment = align or CENTER, TextStrokeColor3 = INK, TextStrokeTransparency = 0.35 }
	for key, value in pairs(props or {}) do p[key] = value end
	if not M.Skin() then return Glow.Text(parent, text, size, x, y - size * 0.085, w, p) end
	-- (the chunky letters: as high as the old ones and in the same place, their font has its empty room below)
	local edge = p.TextStrokeTransparency < 1 and p.TextColor3 ~= Paint.TabWord
	if Paint.A and p.Size and not p.TextWrapped then -- (this font's line is higher than its letters: a low box would shrink the word)
		local more = math.max(math.ceil(size * LETTERS.Line) + 1 - p.Size.Y.Offset, 0)
		if p.Size.Y.Scale == 0 and more > 0 then
			p.Size += UDim2.fromOffset(0, more)
			if p.AnchorPoint == nil or p.AnchorPoint.Y == 0 then p.Position = (p.Position or UDim2.fromOffset(x, y - size * 0.085)) - UDim2.fromOffset(0, more / 2) end
		end
	end
	p.TextColor3 = SKINWORD[string.lower(p.TextColor3:ToHex())] or p.TextColor3
	p.TextStrokeTransparency = 1
	p.FontFace = p.FontFace or Paint.Font
	local middle = (p.Size ~= nil and p.TextYAlignment ~= Enum.TextYAlignment.Top) or (p.AnchorPoint ~= nil and p.AnchorPoint.Y == 0.5)
	local lower = UDim2.fromOffset(0, size * (if middle then LETTERS.Middle else LETTERS.Top))
	p.Position = (p.Position or UDim2.fromOffset(x, y - size * 0.085)) + lower
	local label = Glow.Text(parent, M.Caps(text), size * LETTERS.Line / 1.219, x, y, w, p)
	if Paint.A then label:GetPropertyChangedSignal("Text"):Connect(function() local caps = M.Caps(label.Text) if caps ~= label.Text then label.Text = caps end end) end
	if Paint.A and p.TextColor3 == Paint.TabWord then return label end
	if edge then
		M.Edge(label, size)
		if size >= 26 and not Paint.A then M.Deep(label, size) end
	end
	return label
end
-- big words stand on a black copy of themselves, a little lower
function M.Deep(label: TextLabel, size: number)
	local under = label:Clone()
	under.Name, under.TextColor3, under.ZIndex = "Deep", INK, label.ZIndex - 1
	under.Parent = label.Parent
	local function same() under.Text, under.Size, under.Visible, under.Rotation, under.Position = label.Text, label.Size, label.Visible, label.Rotation, label.Position + UDim2.fromOffset(0, size * 0.09) end
	same()
	for _, what in ipairs({ "Text", "Size", "Visible", "Rotation", "Position" }) do label:GetPropertyChangedSignal(what):Connect(same) end
end
-- the thick dark outline of a word
function M.Edge(label: TextLabel, size: number)
	local edge = New("UIStroke", { Name = "Edge", Color = INK, Thickness = math.max(1.3, size * LETTERS.Edge), LineJoinMode = Enum.LineJoinMode.Round }, label)
	pcall(function() -- (a share of the letters' own size: right on every screen)
		edge.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		edge.Thickness = math.max(LETTERS.Edge / LETTERS.Line, 1.3 / (size * LETTERS.Line))
	end)
end
-- the growth card's drawing. Gives back { word, big, todo, set(share) }; Walk.Strip fills them
function M.Grow(face: Frame, picture: string)
	local skin = M.Skin()
	if skin then
		paint(face, Paint.Of("Grow"), 268, 78, { bare = true, r = 7 })
		local d = 64
		local round = New("ImageLabel", { Name = "You", Image = Glow.Art.pill, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -8, 0.5, 0), Size = UDim2.fromOffset(d, d) }, face)
		local you = New("ImageLabel", { Name = "Face", Image = picture, BackgroundColor3 = Color3.fromHex("#20242E"), BackgroundTransparency = 0, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8) }, round)
		New("UICorner", { CornerRadius = UDim.new(1, 0) }, you)
	else
		Glow.Glass(face, 0.8, M.Color.Orange)
		-- (your Roblox head picture, never a live copy of the body: a copy taken before the clothes had loaded showed a bare chest)
		M.Icon(face, picture, 0, 0, 62, { Name = "You", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0) })
	end
	local word = M.Text(face, "", 19, 72, 7, if skin then 82 else 90, nil, LEFT, { Name = "Word" })
	local big = M.Text(face, "", if skin then 28 else 26, 0, 6, if skin then 71 else 66, if skin then M.Color.Coin else M.Color.Warm, Enum.TextXAlignment.Right, { Name = "Big", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -34, 0, if skin then 3 else 4) })
	local todo = M.Text(face, "", 15.5, 72, 32, 162, M.Color.Warm, LEFT, { Name = "Needs" }) -- (what to train: "Needs legs")
	local set
	if skin then
		local _
		_, set = M.Bar(face, false, 72, 54, 160, 13)
	else
		local _
		_, set = Glow.Bar(face, M.Color.Orange, { Name = "Bar", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 72, 1, -10), Size = UDim2.new(1, -108, 0, 14) }, 14)
	end
	return { word = word, big = big, todo = todo, set = set }
end
-- a slot of the item bar in its item's colour (the old plate under it is put away; the gold edge of the one you hold stays)
function M.Slot(face: GuiObject, color: Color3)
	face.BackgroundTransparency = 1
	for _, d in ipairs(face:GetDescendants()) do
		if d.Name == "HudPlateFace" or d.Name == "HudPlateTrim" then d.Visible = false end
	end
	paint(M.Under(face), color, 48, 48, { k = 0.75, r = 6, at = { 24, 20 } })
end
-- a tile behind an older button that is only a picture (Skate)
function M.Behind(button: GuiObject, color: Color3, size: number)
	local tile = New("Frame", { Name = "Tile", AnchorPoint = button.AnchorPoint, Position = button.Position, Size = button.Size, ZIndex = button.ZIndex - 1 }, button.Parent)
	New("UIAspectRatioConstraint", { AspectRatio = 1 }, tile)
	paint(tile, if M.A then M.Of("Skate") else color, size, size, { k = size / 72, r = 7 * size / 72 })
end
-- the coins and EXP pills of Roblox's top row (TopBar.Style made them)
function M.Pill(icon, button: GuiObject, label: TextLabel?)
	local light, rim = button:FindFirstChild("HudFace"), button:FindFirstChild("PlateRim")
	if light then light.Color = hex(Paint.Look.Window[1], Paint.Look.Window[2]) end
	if rim then
		rim.Color, rim.Thickness, rim.Transparency = INK, 3, 0
		pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end) -- (the pill cuts off what is outside it)
	end
	icon:modifyTheme({ "IconImageScale", "Value", 0.8 })
	if label then
		icon:modifyTheme({ "IconLabel", "FontFace", Paint.Font })
		if Paint.A then icon:modifyTheme({ "IconLabel", "TextSize", 27 }) end -- (narrow letters: taller, as easy to read as the old ones)
		if not label:FindFirstChild("Lower") then New("UIPadding", { Name = "Lower", PaddingTop = UDim.new(0, if Paint.A then 0 else 4) }, label) end -- (this font has its empty room below)
	end
	if label and (icon.name == "Coins" or icon.name == "Level") then icon:modifyTheme({ "IconLabel", "TextColor3", Color3.fromHex(if icon.name == "Coins" then "#FFE14F" else "#9FD8FF") }) end
end
M.Boost = { coin = "coins", zap = "bolt", timer = "bolt", ["biceps-flexed"] = "star_blue", ["heart-pulse"] = "treadmill", flame = "flame", dumbbell = "dumbbell", sparkles = "star_blue" } -- the small boost labels' pictures

-- a tap area (never under M.Touch) with its picture frame `face` inside
function M.Tap(parent: Instance, name: string, x: number, y: number, w: number, h: number, fn: (() -> ())?): (GuiObject, Frame)
	local tw, th = math.max(w, M.Touch), math.max(h, M.Touch)
	local at = { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w / 2, y + h / 2), Size = UDim2.fromOffset(tw, th) }
	local b
	local skin = M.Skin()
	if fn then
		at.Text, at.AutoButtonColor = "", false
		b = New("TextButton", at, parent)
		if not skin then Glow.Press(b) end
		b.Activated:Connect(fn)
	else
		at.Size = UDim2.fromOffset(w, h)
		b = New("Frame", at, parent)
	end
	local face = New("Frame", { Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h) }, b)
	if skin and fn then press(b, face, w) end
	return b, face
end
-- calm glass with one soft light of its colour; hot = the one strong card. look (bright look only): calm = done or waiting, picked, at = { x, y } of the rays
function M.Card(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3, hot: boolean?, fn: (() -> ())?, look: { [string]: any }?): (Frame, GuiObject)
	local b, face = M.Tap(parent, name, x, y, w, h, fn)
	if M.Skin() then
		paint(face, color, w, h, look or {})
		return face, b
	end
	Glow.Glass(face, 0.8, color, hot)
	local inside = New("Frame", { Name = "Inside", ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4) }, face)
	Glow.Image(inside, "soft", { ImageColor3 = color, ImageTransparency = if hot then 0.3 else 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(1.5, 1.45) })
	return face, b
end
-- a tap between two cards does nothing (a tap beside the window closes it, like the old one)
function M.Floor(stage: Frame)
	New("TextButton", { Name = "Floor", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, stage)
end
-- a plain plate has stair steps along its edge when a window is tilted: the ring picture in its own colour hides them
function M.Soft(plate: ImageLabel, radius: number): ImageLabel
	Glow.Piece(plate, "ring", radius / 16, { Name = "Soft", ImageColor3 = plate.ImageColor3 })
	return plate
end
-- the coloured tile of the walking screen and of More (w, h: its size, for the bright look; gives back what lights up when it is on)
function M.Tint(face: GuiObject, color: Color3, k: number?, w: number, h: number): ImageLabel
	if M.Skin() then
		local s = if k then w / 68 else 1
		local ring = plate(face, "Ring", (if k then 10 else 7) * s, -4 * s, -4 * s, -4 * s, -(if k then 7 else 9) * s, M.Color.White, 1)
		paint(face, color, w, h, { k = s, r = if k then 7 * s else nil, walk = k ~= nil })
		return ring
	end
	Glow.Piece(face, "panel", k or 0.8)
	Glow.Solid(face, color, 14 * (k or 0.8) / 0.8, { Name = "Tint", ImageTransparency = 0.38, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2) })
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("#6E727C")) }, face:FindFirstChild("Tint"))
	return Glow.Piece(face, "ring", k or 0.8, { ImageColor3 = color, ImageTransparency = 0.05 })
end
-- a button's face in the bright look
M.Plate = Paint.Plate
-- art: green (do it now), red, glass (quiet), off (does nothing)
function M.Button(parent: Instance, name: string, art: string, text: string, size: number, x: number, y: number, w: number, h: number, fn: (() -> ())?): (GuiObject, TextLabel)
	local b, face = M.Tap(parent, name, x, y, w, h, if art == "off" then nil else fn)
	if M.Skin() then
		M.Plate(face, art, h)
		return b, M.Text(face, text, size, 0, 0, 10, if art == "off" then Color3.fromHex("#C3CAD8") else nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, math.ceil(size) + 1) })
	end
	local k = math.clamp(h / 60, 0.5, 1)
	if art == "glass" or art == "off" then Glow.Glass(face, k) else Glow.Piece(face, art, k) end
	return b, M.Text(face, text, size, 0, 0, 10, if art == "off" then M.Color.Quiet else nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.new(1, -16, 0, math.ceil(size * 1.219) + 1) })
end
-- a green button drawn on a card that is one big button itself
function M.Go(face: Instance, text: string, size: number, x: number, y: number, w: number, h: number)
	local b = New("Frame", { Name = "Go", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, face)
	M.Plate(b, "green", h)
	M.Text(b, text, size, 0, 0, w, nil, nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, math.ceil(size) + 1) })
end
-- the lock on something you do not have yet (its card is dimmed)
function M.Lock(face: Instance, x: number, y: number, s: number) M.Icon(face, "lock", x, y, s, { Name = "Lock", ImageColor3 = M.Color.Quiet }) end
-- the red mark: something new or waiting
function M.Dot(parent: Instance, x: number, y: number, text: string?, s: number?): ImageLabel
	local d = s or 24
	local e = if M.Skin() then 2 else 0 -- (its dark edge)
	local dot = New("ImageLabel", { Name = "Dot", Image = Glow.Art.pill, ImageColor3 = if e > 0 then INK else Color3.fromHex("#FF3D4F"), Position = UDim2.fromOffset(x - e, y - e), Size = UDim2.fromOffset(d + 2 * e, d + 2 * e) }, parent)
	if e > 0 then New("ImageLabel", { Name = "Red", Image = Glow.Art.pill, ImageColor3 = Color3.fromHex("#FF3D4F"), Position = UDim2.fromOffset(e, e), Size = UDim2.fromOffset(d, d) }, dot) end
	M.Text(dot, text or "!", d * 0.62, 0, 0, d + 2 * e, nil, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.48) })
	return dot
end

------------------------------------------------------------------ the top row of a window: picture, title, tabs, X
local function calmTop(stage: Frame, screen, k: number, left: number, spec, api)
	-- (Roblox's own buttons are top left: the title starts after them)
	local x = if screen.phone then math.max(122, (screen.barLeft - left) / k + 8) else 24
	x = math.max(x, spec.from or 0)
	local first = if spec.small then 276 elseif spec.tabs then 300 else 760
	-- (the smallest phone: Roblox's buttons reach far, so the tabs step aside for the picture; no room for the word = no word, no room for the picture = no picture)
	if spec.tabs and not spec.small then
		local wide = -4
		for _, tab in ipairs(spec.tabs) do wide += (if #tab.text < 7 then 92 else 116) + 4 end
		first = math.max(first, math.min(x + 58, 776 - wide))
	end
	if first - x >= 52 then M.Icon(stage, spec.art, x, 2, 54, { Name = "TitleIcon" }) end
	if first - x - 64 >= 40 then M.Text(stage, spec.title, 32, x + 58, 12, first - x - 64, nil, LEFT, { Name = "Title" }) end
	local on, tx = spec.tabs and spec.tab(), first
	for _, tab in ipairs(spec.tabs or {}) do
		local w = if spec.small then 76 elseif #tab.text < 7 then 92 else 116
		local id = tab.id
		local _, face = M.Tap(stage, "Tab" .. id, tx, if spec.small then 3 else 8, w, if spec.small then 54 else 42, function() api.click() spec.pick(id) end)
		if on == id then M.Soft(Glow.Solid(face, M.Color.White, 13, { Name = "On" }), 13) end
		local color = if on == id then Color3.fromHex("#12151C") else nil
		local clear = { TextStrokeTransparency = if on == id then 1 else 0.35 }
		if spec.small then
			M.Icon(face, tab.art, 22, 0, 33)
			M.Text(face, tab.text, 14, 2, 35, w - 4, color, nil, clear)
		else
			M.Icon(face, tab.art, 3, 4, 32)
			M.Text(face, tab.text, 14.5, 36, 14, w - 40, color, LEFT, clear)
		end
		tx += w + 4
	end
	api.tabsEnd = tx -- (what a page writes beside its tabs starts here)
	local close, face = M.Tap(stage, "Close", 784, 8, 44, 42, function() api.click() api.shut() end)
	Glow.Piece(face, "red", 0.7)
	Glow.Image(face, "x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.fromOffset(18, 18) })
	return close
end
-- (bright look) how wide a tab's word is, for letters 1 px high (LuckiestGuy); an unknown word is guessed
local WORD = { Best = 2.25, Auras = 3, Boosts = 3.48, Packs = 2.87, Bag = 1.85, Bars = 2.36, Ranks = 3.02, Gifts = 2.48, Workout = 4.55, Days = 2.35, Prizes = 3.1, Climb = 2.75, Present = 4.08 }
if Paint.A then WORD = (Paint.Look :: any).Wide end
local function wordOf(text: string): number return WORD[text] or #text * (WORD.Other or 0.6) end
-- a tab is as wide as its word: 4 px stay free on both sides
local function tabWidth(text: string, small: boolean?): number return if Paint.A then wordOf(text) * 20 + 22 elseif small then math.max(68, wordOf(text) * 14 + 19) else 53 + wordOf(text) * 15.5 end
-- the steel look: the rubber window behind everything, one title bar in the window's colour over the whole width; the title, the tabs, what you have (coins) and X lie in it
-- spec as in M.Window, and: color = what its bar means (Paint.Of), title unless said, have() -> "251K" (yours, beside the tabs)
local function steelTop(stage: Frame, screen, k: number, left: number, spec, api)
	local edge = spec.from or 10
	Paint.Window(New("Frame", { Name = "Window", Position = UDim2.fromOffset(edge, 34), Size = UDim2.fromOffset(836 - edge, 351) }, stage))
	-- (Roblox's own buttons are top left: on a phone the bar starts after them, and gives room to the tabs: no room for the word = the picture alone)
	local x = math.max(if screen.phone then math.max(108, (screen.barLeft - left) / k + 6) else 108, spec.from or 0)
	local last = if spec.have then 698 elseif spec.small then 680 elseif spec.hint then 640 else 776
	local tabs = spec.tabs or {}
	local wide, first = -3, x + (if Paint.A then 150 else 196)
	for _, tab in ipairs(tabs) do wide += tabWidth(tab.text, spec.small) + 3 end
	local thin = 1
	if #tabs > 0 then
		first = if Paint.A then math.max(x + 14, last - wide) else math.max(x + 70, math.min(first, last - wide)) -- (look A: the tabs stand at the right, words only)
		thin = math.min(1, (last - first) / wide)
	elseif Paint.A then first = last end -- (no tabs: the word has the whole bar)
	local room = if Paint.A then first - x - 28 else first - x - 74
	Paint.Band(New("Frame", { Name = "Band", Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(836 - x, 56) }, stage), Paint.Of(if Paint.A then "title" else spec.color or "title"))
	if Paint.A then
		if room >= 56 then M.Text(stage, spec.title, 42, x + 16, 6, room, M.OnBar, LEFT, { Name = "Title" }) end
	else M.Icon(stage, spec.art, x + 4, -2, 58, { Name = "TitleIcon", Rotation = -6 }):SetAttribute("Lean", -6) end
	if room >= 56 and not Paint.A then M.Text(stage, spec.title, 36, x + 65, 9, room, if M.A then M.OnBar else nil, LEFT, { Name = "Title" }) end
	local on, tx = spec.tabs and spec.tab(), first
	for _, tab in ipairs(tabs) do
		local id = tab.id
		local tw = tabWidth(tab.text, spec.small) * thin
		local y, th = if spec.small and not Paint.A then 3 else 7, if spec.small and not Paint.A then 49 else 41
		local _, face = M.Tap(stage, spec.tabName and id or "Tab" .. id, tx, y, tw, th, function() M.Sound(api, "TabTick") spec.pick(id) end)
		Paint.Tab(face, on == id)
		local color1, clear = if on == id then Paint.TabWord else nil, { TextStrokeTransparency = if on == id then 1 else 0.35 }
		if Paint.A then
			M.Text(face, tab.text, math.min(20, (tw - 10) / wordOf(tab.text)), 2, 18 - y, tw - 4, color1, nil, clear)
		elseif spec.small then
			M.Icon(face, tab.art, tw / 2 - 16.5, -1, 33)
			M.Text(face, tab.text, math.min(14, (tw - 19) / wordOf(tab.text)), 1, 31, tw - 2, color1, nil, clear)
		else
			local s = if thin < 0.97 then 21 else 28 -- (the smallest phone: the word needs the room)
			M.Icon(face, tab.art, 5, 13 - y + (29 - s) / 2, s)
			M.Text(face, tab.text, math.min(15.5, (tw - s - 19) / wordOf(tab.text)), s + 8, 21 - y, tw - s - 13, color1, LEFT, clear)
		end
		tx += tw + 3
	end
	api.tabsEnd = tx
	if spec.have then
		if M.A then M.Icon(stage, "coins", tx + 3, 14, 27) else M.Icon(stage, "coins", tx + 1, 12, 32) end
		api.have = M.Text(stage, spec.have(), if M.A then 20 else 18, tx + 32, if M.A then 19 else 20, 778 - tx - 32, if M.A then nil elseif M.Skin() then M.OnBar else M.Color.Coin, LEFT, { Name = "Amount" })
		Motion.Money(api.have)
	end
	local close, face = M.Tap(stage, "Close", 782, 0, 54, 54, function() api.click() api.shut() end)
	M.Plate(face, "red", 54)
	Paint.Cross(face)
	return close
end
function M.Top(stage: Frame, screen, k: number, left: number, spec, api) return (if M.Skin() then steelTop else calmTop)(stage, screen, k, left, spec, api) end

------------------------------------------------------------------ a window: the old Kit.Modal opens and closes it, this draws it
-- spec: name, title, art, tabs { { id, text, art } }, tab() -> id, pick(id), key() -> string (what is shown: a change draws again), draw(stage, api), old() -> show the old window now?
-- small tabs = true: the word under the picture (five tabs). from = its left edge (a window on the right half), flat = never tilted, opening() -> true: you see the game beside it, no dim
function M.Window(modal, spec)
	local holder = New("Frame", { Name = "Icon" .. spec.name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 5 }, modal.gui)
	local api, opened, drawn, dirty, root, busy, turn = {}, false, nil, false, nil, {}, 0
	local tilt = if spec.flat then { active = function() return false end, start = function() end, stop = function() end } else require(script.Tilt).Attach(modal, holder, function() api.shut() end)
	local clear = false
	modal.root.Visible = false

	local function build()
		local old = spec.old ~= nil and spec.old() == true
		modal.root.Visible = old
		if old then
			holder:ClearAllChildren()
			root, drawn = nil, nil
			tilt.stop()
			return
		end
		local screen = Glow.Screen()
		local key = table.concat({ screen.size.X, screen.size.Y, screen.barLeft, screen.left, tostring(spec.tab and spec.tab()), spec.key() }, "|") -- (the look cannot change while the game runs)
		if root and key == drawn then return end
		local fresh = drawn == nil
		drawn = key
		-- (a controller keeps the button it stands on when the window is drawn again)
		local GuiService = game:GetService("GuiService")
		local on = GuiService.SelectedObject
		on = if on and root and on:IsDescendantOf(root) then on.Name else nil
		tilt.start(fresh, spec.tab and spec.tab())
		local k, x, y = M.Fit(screen)
		holder:ClearAllChildren()
		root = Glow.Root(holder, screen)
		api.free = (x + (spec.from or 0) * k) / screen.size.X
		if not tilt.active() then
			New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex("#07080A"), BackgroundTransparency = if clear then 1 else 0.3, Size = UDim2.fromScale(1, 1) }, root).Activated:Connect(api.shut)
			if not clear and not Paint.A then Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) }) end
		end
		local stage = New("Frame", { Name = "Stage", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(M.W, M.H) }, root)
		New("UIScale", { Scale = k }, stage)
		M.Floor(stage)
		api.stage = stage
		M.Top(stage, screen, k, x, spec, api)
		-- (a fault in one screen must not leave a window without its X)
		local ok, fault = pcall(spec.draw, stage, api)
		if not ok then warn("IconMenus " .. spec.name .. ": " .. tostring(fault)) end
		if on then GuiService.SelectedObject = stage:FindFirstChild(on, true) or stage:FindFirstChild("Main", true) or stage:FindFirstChild("Close", true) end
	end
	function api.click() require(Shared.Audio).PlayUI("Click") end
	function api.shut() (spec.close or modal.close)() end
	function api.refresh()
		if not opened or dirty then return end
		dirty = true
		task.defer(function()
			dirty = false
			if opened then build() end
		end)
	end
	-- (a claim: that button waits for the server's answer, a second tap in that time does nothing)
	function api.once(id: string, fn: () -> ())
		if busy[id] and os.clock() - busy[id] < 1.5 then return end
		busy[id] = os.clock()
		api.click()
		fn()
	end
	function api.open()
		if opened then return end
		opened, drawn, busy = true, nil, {}
		clear = spec.opening ~= nil and spec.opening() == true
		Motion.Fresh()
		turn += 1
		local mine = turn
		build()
		if root then
			task.defer(M.Fade, root, 0.2)
			local icon = api.stage and api.stage:FindFirstChild("TitleIcon")
			if icon and not Glow.Still() then
				icon.Rotation = -90
				TweenService:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = icon:GetAttribute("Lean") or 0 }):Play()
			end
		end
		if Kit.UsingGamepad() then
			task.delay(0.3, function()
				local b = opened and api.stage and (api.stage:FindFirstChild("Main", true) or api.stage:FindFirstChildWhichIsA("GuiButton"))
				if b then game:GetService("GuiService").SelectedObject = b end
			end)
		end
		task.spawn(function()
			while opened and mine == turn do
				task.wait(1)
				api.refresh()
			end
		end)
	end
	function api.close()
		if not opened then return end
		opened = false
		tilt.stop(true)
		holder:ClearAllChildren()
		root, drawn, api.stage = nil, nil, nil
		if spec.closed then spec.closed() end
	end
	Layout.OnViewport(function() if opened then Layout.Dirty(api.refresh) end end)
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function() if modal.isOpen() then api.open() else api.close() end end)
	if modal.isOpen() then api.open() end
	return api
end
return M
