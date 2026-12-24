-- IconMenus (after Christmas 2026): the menus with the owner's bought icons (owner's yes, 24 Dec). Shared/UI/IconMenus.
-- It only DRAWS. Each old window keeps every rule (what you own, prices, claims) and hands over ctx; a switch that is off = this is never loaded.
-- One layout, 844x390 (phone px); a PC shows the same one 1.4x in the middle. Drawings: Art/UIKit/icons_24dec. Pictures: Config/IconArt.
-- Switches: Config/GlowUI IconMore, IconDaily, IconItems, IconShop, IconXmas, IconWalk, and Tilt3D. In Studio: workspace attribute TestIconMore = true ...
-- IconSkin = the bright look (coloured cards in one dark window; drawings and numbers: Art/UIKit/pack_tricks_24dec). Off = the look of v4841, to the pixel.
-- EVERY card, button, tab, title, window, pill and the growth card is drawn here, for all screens: change the look in this file only.
local TweenService = game:GetService("TweenService")
local Shared = script.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local IconArt = require(Shared.Config.IconArt)
local Glow = require(script.Parent.Glow)
local Layout = require(script.Parent.Layout)
local Kit = require(script.Parent.Kit)
local New = Glow.New
local CENTER, LEFT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Left
local INK = Color3.fromHex("#0B0D12")

local M = {}
M.W, M.H = 844, 390
M.Big = 1.4 -- a PC
M.Touch = 59 -- the smallest tap area: 44 real px on the smallest phone (667 x 375)
M.Color = { Red = Color3.fromHex("#FF5A4A"), Blue = Color3.fromHex("#4AA3FF"), Purple = Color3.fromHex("#A878FF"), Gold = Color3.fromHex("#FFC23D"),
	Orange = Color3.fromHex("#FF8A3A"), Green = Color3.fromHex("#3DDC97"), Coin = Color3.fromHex("#FFD84A"), Warm = Color3.fromHex("#FFB35C"), Sky = Color3.fromHex("#8FD0FF"),
	White = Color3.new(1, 1, 1), Quiet = Color3.fromHex("#C3C8D2") }
M.Rays, M.Dots = true, true -- (bright look) light rays in a card, dots on the window: false = without
function M.On(screen: string): boolean return GlowUI.On(if screen == "Tilt" then "Tilt3D" else "Icon" .. screen) end

-- where the 844x390 stage goes on this screen (all in Glow.Root's units). A notch makes it a little smaller, so nothing sits under it
function M.Fit(screen)
	local k = if screen.phone then math.min(1, (screen.size.X - 2 * math.max(screen.left, screen.right) - 8) / (M.W - 40)) else M.Big
	return k, (screen.size.X - M.W * k) / 2, (screen.size.Y - M.H * k) / 2
end

function M.Skin(): boolean return M.On("Skin") end

------------------------------------------------------------------ the bright look's plates (no strokes: a picture's edge stays smooth when the window tilts)
local BLACK, BROWN = Color3.fromHex("#0D0F14"), Color3.fromHex("#2A0A00")
local function seq(...): ColorSequence -- colour, or { at, colour }
	local list, points = { ... }, {}
	for i, c in ipairs(list) do table.insert(points, if type(c) == "table" then ColorSequenceKeypoint.new(c[1], c[2]) else ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)) end
	return ColorSequence.new(points)
end
local function hex(a: string, b: string): ColorSequence return seq(Color3.fromHex(a), Color3.fromHex(b)) end
local function bright(c: Color3): ColorSequence return seq(c:Lerp(M.Color.White, 0.16), { 0.38, c }, c:Lerp(BROWN, 0.36)) end
local function brown(c: Color3): ColorSequence return seq(c:Lerp(Color3.fromHex("#10131C"), 0.1), { 0.45, c:Lerp(Color3.fromHex("#10131C"), 0.3) }, c:Lerp(Color3.fromHex("#0A0C12"), 0.56)) end
local function calm(c: Color3): ColorSequence return seq(c:Lerp(Color3.fromHex("#14171E"), 0.38), c:Lerp(BLACK, 0.74)) end
local function top1(colors: ColorSequence): Color3 return colors.Keypoints[1].Value end
-- one plain rounded plate inside `parent`: left, top, right, bottom = how far in from its edges
local function plate(parent: Instance, name: string, radius: number, l: number, t: number, r: number, b: number, color: Color3 | ColorSequence, clear: number?): ImageLabel
	local id = IconArt.Shape.plate
	local own = id ~= ""
	-- (our plate has 16 empty px round it, corner 64; without its id the game's older plate stands in: corner 32, no empty edge)
	local k = radius / (if own then 64 else 32)
	local m = if own then 16 * k else 0
	local item = New("ImageLabel", { Name = name, Image = if own then id else Glow.Art.solid, ScaleType = Enum.ScaleType.Slice, SliceCenter = if own then Rect.new(84, 84, 172, 172) else Rect.new(36, 36, 124, 124), SliceScale = k,
		Position = UDim2.fromOffset(l - m, t - m), Size = UDim2.new(1, 2 * m - l - r, 1, 2 * m - t - b), ImageTransparency = clear or 0 }, parent)
	if typeof(color) == "ColorSequence" then New("UIGradient", { Rotation = 90, Color = color }, item) else item.ImageColor3 = color end
	return item
end
-- outline, colour, light line on top, lip at the bottom, shadow. spec: r, line, fill, light 0-1, down (shadow), lip { height, colour }
local function box(parent: Instance, spec): ImageLabel
	local r, e, lip = spec.r, spec.line, spec.lip and spec.lip[1] or 0
	if spec.down then plate(parent, "Shadow", r, 0, spec.down, 0, -spec.down, INK, spec.dim or 0.5) end
	plate(parent, "Ink", r, 0, 0, 0, 0, INK)
	local inner = math.max(r - e, 2)
	if spec.lip then plate(parent, "Lip", inner, e, e, e, e, spec.lip[2]) end
	if spec.light then plate(parent, "Light", inner, e, e, e, e + lip, top1(spec.fill):Lerp(M.Color.White, spec.light)) end
	return plate(parent, "Fill", inner, e, e + (if spec.light then 2 else 0), e, e + lip, spec.fill)
end
-- light rays from behind the icon at cx, cy (the card is w x h; only the shape counts, so any unit does)
local function rays(parent: Instance, e: number, r: number, w: number, h: number, cx: number, cy: number)
	local id = IconArt.Shape.rays
	if not M.Rays or id == "" then return end
	local far = math.max(cx, w - cx, cy, h - cy)
	local k = 512 / far -- (the picture is 1024 x 1024, its middle is the light)
	local item = New("ImageLabel", { Name = "Rays", Image = id, ImageTransparency = 0.83, ImageRectOffset = Vector2.new(512 - cx * k, 512 - cy * k), ImageRectSize = Vector2.new(w * k, h * k),
		Position = UDim2.fromOffset(e, e + 2), Size = UDim2.new(1, -2 * e, 1, -2 * e - 2) }, parent)
	New("UICorner", { CornerRadius = UDim.new(0, math.max(r - e, 2)) }, item)
end
-- the whole card: look { calm = done or waiting, brown = the quieter orange of the growth card, picked, at = { cx, cy }, w, h, k = size of its outline }
local function paint(face: Instance, color: Color3, w: number, h: number, look)
	local k = look.k or 1
	if look.picked then
		Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = M.Color.White, ImageTransparency = 0.35 })
		plate(face, "Ring", 17 * k, -4 * k, -4 * k, -4 * k, -4 * k, M.Color.White)
	end
	box(face, { r = 13 * k, line = 4 * k, fill = if look.calm then calm(color) elseif look.brown then brown(color) else bright(color), light = if look.calm then 0.22 else 0.44, down = 5 * k })
	if not look.calm and not look.brown and look.at ~= false then
		local at = look.at or { w * 0.5, h * 0.38 }
		rays(face, 4 * k, 13 * k, w, h, at[1], at[2])
	end
end
-- a layer under what an older script drew in `parent`
function M.Under(parent: Instance, z: number?): Frame return New("Frame", { Name = "Skin", Size = UDim2.fromScale(1, 1), ZIndex = z or 0 }, parent) end
function M.Tile(face: Instance, color: Color3, w: number, h: number, look: { [string]: any }?) paint(face, color, w, h, look or {}) end
-- a small dark button (growth card) or a dark label
function M.Mini(face: GuiObject)
	face.BackgroundTransparency = 1
	box(M.Under(face), { r = 7, line = 2.5, fill = hex("#59627A", "#3A4256"), light = 0.2 })
end
-- a progress bar: colour in a dark track
function M.Bar(parent: Instance, color: Color3, x: number, y: number, w: number, h: number)
	if not M.Skin() then
		local track, set = Glow.Bar(parent, color, { Name = "Bar", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, h)
		return track, set
	end
	local track = New("Frame", { Name = "Bar", Position = UDim2.fromOffset(x, y - 2), Size = UDim2.fromOffset(w, h + 4) }, parent)
	local r, e = math.min(7, (h + 4) * 0.42), if h < 12 then 2 else 3
	plate(track, "Ink", r, 0, 0, 0, 0, INK)
	plate(track, "Well", math.max(r - e, 2), e, e, e, e, Color3.fromHex("#10131B"))
	local room = New("Frame", { Name = "Room", Position = UDim2.fromOffset(e, e), Size = UDim2.new(1, -2 * e, 1, -2 * e) }, track)
	local part = New("Frame", { Name = "Share", Size = UDim2.fromScale(0, 1) }, room)
	plate(part, "Fill", math.max(r - e, 2), 0, 0, 0, 0, if color == M.Color.Green then hex("#8DFFBD", "#16A957") elseif color == M.Color.Orange then hex("#FFD98A", "#FF7A1A") else seq(color:Lerp(M.Color.White, 0.45), color:Lerp(BLACK, 0.12)))
	local least = 2 * math.max(r - e, 2) / math.max(w - 2 * e, 1)
	return track, function(share: number)
		share = math.clamp(share, 0, 1)
		part.Visible = share > 0.004
		part.Size = UDim2.fromScale(math.max(share, least), 1)
	end
end
-- a line beside the tabs (Daily): two rows where the bright look has less room
function M.Hint(stage: Instance, text: string, from: number)
	local x = math.max(508, from + 4)
	if not M.Skin() then return M.Text(stage, text, 16, x, 20, 774 - x, M.Color.Warm) end
	x = from + 6
	return M.Text(stage, text, 14, x, 10, 780 - x, M.Color.Warm, nil, { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 38) })
end
-- buttons press in: 4 px smaller on each side and 12 % darker
local function press(button: GuiButton, face: GuiObject, w: number, r: number)
	local scale = New("UIScale", { Name = "Press" }, button)
	local dark = nil
	local function to(down: boolean)
		if down and not dark then dark = plate(face, "Down", r, 0, 0, 0, 0, INK, 0.88) end
		if dark then dark.Visible = down end
		TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = if down then math.max(1 - 8 / w, 0.86) else 1 }):Play()
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then to(true) end
	end)
	button.InputEnded:Connect(function() to(false) end)
	button.MouseLeave:Connect(function() to(false) end)
end
M.Press = press
-- a window fades in, the words' outlines with it
function M.Fade(root: Instance, seconds: number)
	if M.Skin() then
		for _, item in ipairs(root:GetDescendants()) do
			if item:IsA("UIStroke") and item.Name == "Edge" then
				item.Transparency = 1
				TweenService:Create(item, TweenInfo.new(seconds), { Transparency = 0 }):Play()
			end
		end
	end
	Glow.FadeIn(root, seconds)
end

------------------------------------------------------------------ pieces (x, y, w, h in stage px)
function M.Icon(parent: Instance, art: string?, x: number, y: number, s: number, props: { [string]: any }?): ImageLabel
	local p: { [string]: any } = { Name = "Icon", Image = "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s) }
	if art and art ~= "" then p.Image = if string.find(art, "rbx", 1, true) then art else IconArt.Get(art) or "" end
	for key, value in pairs(props or {}) do p[key] = value end
	return New("ImageLabel", p, parent)
end
-- (on bright cards: numbers yellow, light blue and light green words white)
local SKINWORD = { ffd84a = Color3.fromHex("#FFE14F"), ffb35c = Color3.fromHex("#FFD35C"), ["8fd0ff"] = Color3.new(1, 1, 1), ["7dffb0"] = Color3.new(1, 1, 1), c3c8d2 = Color3.fromHex("#DFE4EE") }
-- (the letters start at y, like the drawing; a long text shrinks)
function M.Text(parent: Instance, text: string, size: number, x: number, y: number, w: number, color: Color3?, align: Enum.TextXAlignment?, props: { [string]: any }?): TextLabel
	local p: { [string]: any } = { TextColor3 = color or M.Color.White, TextXAlignment = align or CENTER, TextStrokeColor3 = INK, TextStrokeTransparency = 0.35 }
	for key, value in pairs(props or {}) do p[key] = value end
	if not M.Skin() then return Glow.Text(parent, text, size, x, y - size * 0.085, w, p) end
	local edge = p.TextStrokeTransparency < 1
	p.TextColor3 = SKINWORD[string.lower(p.TextColor3:ToHex())] or p.TextColor3
	p.TextStrokeTransparency = 1
	local label = Glow.Text(parent, text, size, x, y - size * 0.085, w, p)
	if edge then M.Edge(label, size) end
	return label
end
-- the thick dark outline of a word
function M.Edge(label: TextLabel, size: number)
	local edge = New("UIStroke", { Name = "Edge", Color = INK, Thickness = math.max(1.3, size * 0.085), LineJoinMode = Enum.LineJoinMode.Round }, label)
	pcall(function() -- (a share of the letters' own size: right on every screen)
		edge.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		edge.Thickness = math.max(0.07, 1.3 / (size * 1.219))
	end)
end
-- the growth card's drawing. Gives back { word, big, todo, set(share) }; Walk.Strip fills them
function M.Grow(face: Frame, picture: string)
	local skin = M.Skin()
	if skin then
		paint(face, M.Color.Orange, 268, 78, { brown = true })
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
		_, set = M.Bar(face, M.Color.Orange, 72, 54, 160, 13)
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
	paint(M.Under(face), color, 48, 48, { k = 0.75, at = { 24, 20 } })
end
-- a tile behind an older button that is only a picture (Skate)
function M.Behind(button: GuiObject, color: Color3, size: number)
	local tile = New("Frame", { Name = "Tile", AnchorPoint = button.AnchorPoint, Position = button.Position, Size = button.Size, ZIndex = button.ZIndex - 1 }, button.Parent)
	New("UIAspectRatioConstraint", { AspectRatio = 1 }, tile)
	paint(tile, color, size, size, { k = size / 72 })
end
-- the frame of the bright look round an older window (Christmas: Prizes, Climb, Present, Saturday): the dark window and the coloured title band, under everything the old window draws
function M.OldFrame(modal, name: string)
	local panel = modal.panel
	local band = panel and panel:FindFirstChild("HeaderPlate")
	local group = panel and panel.Parent
	if not band or not group then return end
	band.BackgroundTransparency = 1
	for _, name1 in ipairs({ "HudPlateFace", "HudPlateTrim" }) do -- (the old frame: its corners stick out behind the new one)
		local old = panel:FindFirstChild(name1)
		if old then old.Visible = false end
	end
	local frame = New("Frame", { Name = "Skin", Position = UDim2.fromOffset(-6, -6) }, band)
	local function fit() -- (the panel is a share of its group: on a phone wider than the group)
		local g, p = group.Size, panel.Size
		frame.Size = UDim2.fromOffset(g.X.Offset * p.X.Scale + p.X.Offset, g.Y.Offset * p.Y.Scale + p.Y.Offset)
	end
	group:GetPropertyChangedSignal("Size"):Connect(fit)
	panel:GetPropertyChangedSignal("Size"):Connect(fit)
	fit()
	box(frame, { r = 17, line = 4.5, fill = hex("#333A49", "#171A22"), light = 0.25, down = 7, dim = 0.4 })
	local color = M.Color[name]
	local head = New("Frame", { Name = "Band", Size = UDim2.fromScale(1, 1) }, band)
	box(head, { r = 13, line = 3.5, fill = seq(color:Lerp(M.Color.White, 0.42), { 0.45, color }, color:Lerp(BROWN, 0.22)) })
end
-- the coins and EXP pills of Roblox's top row (TopBar.Style made them)
function M.Pill(icon, button: GuiObject, label: TextLabel?)
	local light, rim = button:FindFirstChild("HudFace"), button:FindFirstChild("PlateRim")
	if light then light.Color = hex("#3B4252", "#1C202A") end
	if rim then
		rim.Color, rim.Thickness, rim.Transparency = INK, 3, 0
		pcall(function() rim.BorderStrokePosition = Enum.BorderStrokePosition.Inner end) -- (the pill cuts off what is outside it)
	end
	icon:modifyTheme({ "IconImageScale", "Value", 0.8 })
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
	if skin and fn then press(b, face, w, 13) end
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
		local ring = plate(face, "Ring", 17 * s, -4 * s, -4 * s, -4 * s, -4 * s, M.Color.White, 1)
		paint(face, color, w, h, { k = s })
		return ring
	end
	Glow.Piece(face, "panel", k or 0.8)
	Glow.Solid(face, color, 14 * (k or 0.8) / 0.8, { Name = "Tint", ImageTransparency = 0.38, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2) })
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHex("#6E727C")) }, face:FindFirstChild("Tint"))
	return Glow.Piece(face, "ring", k or 0.8, { ImageColor3 = color, ImageTransparency = 0.05 })
end
-- a button's face in the bright look
local FACE = { green = { "#6BFAA9", "#17B45C", "#0A6E35", 0.56 }, red = { "#FF8A7E", "#E0303F", "#8C1322", 0.56 }, glass = { "#3A404E", "#1A1D26", "#08090C", 0.3 }, off = { "#59627A", "#3A4256", "#262C3A", 0.22 } }
function M.Plate(face: Instance, art: string, h: number)
	local f = FACE[art] or FACE.glass
	box(face, { r = math.min(h * 0.3, 12.4), line = 3.5, fill = hex(f[1], f[2]), light = f[4], lip = { math.min(5, h * 0.12), Color3.fromHex(f[3]) }, down = 3, dim = 0.55 })
end
-- art: green (do it now), red, glass (quiet), off (does nothing)
function M.Button(parent: Instance, name: string, art: string, text: string, size: number, x: number, y: number, w: number, h: number, fn: (() -> ())?): (GuiObject, TextLabel)
	local b, face = M.Tap(parent, name, x, y, w, h, if art == "off" then nil else fn)
	if M.Skin() then
		M.Plate(face, art, h)
		return b, M.Text(face, text, size, 0, 0, 10, if art == "off" then Color3.fromHex("#C3CAD8") else nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -2), Size = UDim2.new(1, -16, 0, math.ceil(size * 1.219) + 1) })
	end
	local k = math.clamp(h / 60, 0.5, 1)
	if art == "glass" or art == "off" then Glow.Glass(face, k) else Glow.Piece(face, art, k) end
	return b, M.Text(face, text, size, 0, 0, 10, if art == "off" then M.Color.Quiet else nil, nil, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.new(1, -16, 0, math.ceil(size * 1.219) + 1) })
end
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
-- (bright look) how wide a tab's word is, for letters 1 px high (Montserrat Black); an unknown word is guessed
local WORD = { Best = 2.42, Auras = 3.17, Boosts = 3.7, Packs = 3.3, Bag = 2.12, Bars = 2.42, Ranks = 3.38, Gifts = 2.55, Workout = 4.88, Days = 2.67, Prizes = 3.3, Climb = 3.12, Present = 4.2, Saturday = 4.92 }
local function wordOf(text: string): number return WORD[text] or #text * 0.62 end
-- a tab is as wide as its word: 4 px stay free on both sides
local function tabWidth(text: string, small: boolean?): number return if small then math.max(68, wordOf(text) * 14 + 19) else 46 + wordOf(text) * 15 end
-- the thick white cross on the X button: two bars with a dark edge (plates, so it stays smooth when the window tilts)
local function cross(face: Instance)
	for _, p in ipairs({ { 34, 14, INK, 6.5 }, { 27, 7.5, M.Color.White, 3.4 } }) do
		for _, turn in ipairs({ 45, -45 }) do
			local bar = New("Frame", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -2), Size = UDim2.fromOffset(p[1], p[2]), Rotation = turn }, face)
			plate(bar, "Bar", p[4], 0, 0, 0, 0, p[3])
		end
	end
end
-- the bright look: the dark window behind everything, the title on its coloured band, the tabs, what you have (coins), X
-- spec as in M.Window, and: color = the band's name in M.Color, have() -> "251K" (yours, beside the tabs)
local function brightTop(stage: Frame, screen, k: number, left: number, spec, api)
	local color = M.Color[spec.color or "Orange"]
	local window = New("Frame", { Name = "Window", Position = UDim2.fromOffset(10, 34), Size = UDim2.fromOffset(826, 350) }, stage)
	box(window, { r = 17, line = 4.5, fill = hex("#333A49", "#171A22"), light = 0.25, down = 7, dim = 0.4 })
	if M.Dots and IconArt.Shape.dots ~= "" then
		New("ImageLabel", { Name = "Dots", Image = IconArt.Shape.dots, ImageTransparency = 0.92, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(15, 15), Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(810, 330) }, window)
	end
	-- (Roblox's own buttons are top left: on a phone the band starts after them, and gives room to the tabs: no room for the word = the picture alone)
	local x = if screen.phone then math.max(112, (screen.barLeft - left) / k + 6) else 112
	local last = if spec.have then 698 elseif spec.small then 680 elseif spec.hint then 640 else 780
	local tabs = spec.tabs or {}
	local wide, first = -3, x + 192
	for _, tab in ipairs(tabs) do wide += tabWidth(tab.text, spec.small) + 3 end
	local thin = 1
	if #tabs > 0 then
		first = math.max(x + 70, math.min(first, last - wide))
		thin = math.min(1, (last - first) / wide)
	end
	local w = first - 8 - x
	local word = w - 68 >= 62
	if not word then x, w = first - 70, 62 end
	local band = New("Frame", { Name = "Band", Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(w, 56) }, stage)
	box(band, { r = 13, line = 4, fill = seq(color:Lerp(M.Color.White, 0.42), { 0.45, color }, color:Lerp(BROWN, 0.22)) })
	if word then -- two streaks of light
		local shine = plate(band, "Shine", 9, 4, 4, 4, 4, M.Color.White, 0.65)
		local points = {}
		for _, p in ipairs({ { 0, 1 }, { 0.66, 1 }, { 0.661, 0 }, { 0.77, 0 }, { 0.771, 1 }, { 0.81, 1 }, { 0.811, 0 }, { 0.855, 0 }, { 0.856, 1 }, { 1, 1 } }) do table.insert(points, NumberSequenceKeypoint.new(p[1], p[2])) end
		New("UIGradient", { Rotation = 16, Transparency = NumberSequence.new(points) }, shine)
	end
	M.Icon(stage, spec.art, x + (if word then 2 else 4), 1, 54, { Name = "TitleIcon" })
	if word then M.Text(stage, spec.title, 32, x + 60, 11, w - 68, nil, LEFT, { Name = "Title" }) end
	local on, tx = spec.tabs and spec.tab(), first
	for _, tab in ipairs(tabs) do
		local id = tab.id
		local tw = tabWidth(tab.text, spec.small) * thin
		local y, th = if spec.small then 3 elseif on == id then 7 else 10, if spec.small then 52 elseif on == id then 44 else 40
		local _, face = M.Tap(stage, spec.tabName and id or "Tab" .. id, tx, y, tw, th, function() api.click() spec.pick(id) end)
		if on == id then box(face, { r = 13, line = 3.5, fill = hex("#FFFFFF", "#E3E8F2"), lip = { 4, Color3.fromHex("#B9C2D3") }, down = 3, dim = 0.55 }) else box(face, { r = 13, line = 3, fill = hex("#66738F", "#3D475C"), light = 0.35 }) end
		local color1, clear = if on == id then Color3.fromHex("#12151C") else nil, { TextStrokeTransparency = if on == id then 1 else 0.35 }
		if spec.small then
			M.Icon(face, tab.art, tw / 2 - 16.5, -1, 33)
			M.Text(face, tab.text, math.min(14, (tw - 19) / wordOf(tab.text)), 1, 33, tw - 2, color1, nil, clear)
		else
			local s = if thin < 0.97 then 21 else 28 -- (the smallest phone: the word needs the room)
			M.Icon(face, tab.art, 5, 13 - y + (29 - s) / 2, s)
			M.Text(face, tab.text, math.min(15, (tw - s - 18) / wordOf(tab.text)), s + 8, 21 - y, tw - s - 8, color1, LEFT, clear)
		end
		tx += tw + 3
	end
	api.tabsEnd = tx
	if spec.have then
		M.Icon(stage, "coins", tx + 1, 14, 30)
		api.have = M.Text(stage, spec.have(), 17, tx + 32, 20, 783 - tx - 32, M.Color.Coin, LEFT, { Name = "Amount" })
	end
	local close, face = M.Tap(stage, "Close", 787, 3, 52, 50, function() api.click() api.shut() end)
	M.Plate(face, "red", 50)
	cross(face)
	return close
end
function M.Top(stage: Frame, screen, k: number, left: number, spec, api) return (if M.Skin() then brightTop else calmTop)(stage, screen, k, left, spec, api) end

------------------------------------------------------------------ a window: the old Kit.Modal opens and closes it, this draws it
-- spec: name, title, art, tabs { { id, text, art } }, tab() -> id, pick(id), key() -> string (what is shown: a change draws again), draw(stage, api), old() -> show the old window now?
-- small tabs = true: the word under the picture (five tabs)
function M.Window(modal, spec)
	local holder = New("Frame", { Name = "Icon" .. spec.name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 5 }, modal.gui)
	local api, opened, drawn, dirty, root, busy, turn = {}, false, nil, false, nil, {}, 0
	local tilt = require(script.Tilt).Attach(modal, holder, function() api.shut() end)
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
		if not tilt.active() then
			New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex("#07080A"), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 1) }, root).Activated:Connect(api.shut)
			Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) })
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
		turn += 1
		local mine = turn
		build()
		if root then
			task.defer(M.Fade, root, 0.2)
			local icon = api.stage and api.stage:FindFirstChild("TitleIcon")
			if icon and not Glow.Still() then
				icon.Rotation = -90
				TweenService:Create(icon, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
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
