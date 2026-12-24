--[[
	PackKit (client): the look of the Myanmar City screens (owner, 24 Dec 2026, "Ok good"; vault "City Legends/
	2026-12-24 Pack tricks GUI - drawings.md"): thick black outlines, square tiles, slanted gold bands, green money.
	Every picture is our own (tools/ui_pack/art.py -> imports/ui_pack). One sheet holds the stretchable pieces, so a
	button is one picture + one word, and phones draw the whole set in a few batches.

	PackKit.IDS            the uploaded pictures. "" = not uploaded: the piece shows as a flat colour, nothing breaks
	PackKit.piece(name, k, props, class?)   a stretchable piece; k = its outline in px
	PackKit.icon(kind, size, props)         a drawn icon (size = the 24-unit drawing's size in px)
	PackKit.text(words, size, outline, props)   outlined text. size / outline are the drawing's (CSS) px
	PackKit.button(style, words, size, props)   "gold" | "dark" | "red" | "green": returns the button and its word
	PackKit.slant(style, words, size, props)    a slanted bar: "gold" | "dark" | "band" (a window's title)
	PackKit.badge(parent, size, props)      the tilted red number: returns the frame and set(n)
	PackKit.classBadge(height, props)       the car class letter + number: returns the frame and set(letter, number)
	PackKit.bar(props, k)                   an outlined bar with a gold fill: returns the frame and the fill
	PackKit.card(look, props, class?)       a coloured card with rays (PackKit.LOOK); class "TextButton" makes it pressable
	PackKit.scaled(props, own?, px?)        a frame that grows with the screen: size, content AND the offsets of its Position are
	                                        drawing px (844 x 390 / 1600 x 900); own = an extra scale, px = real px added to Y
	PackKit.open(parent, title, onClose)    a window with the game dark behind it: also returns `back` (destroy it to close)
	PackKit.sheet(parent, title, sub, w, h, top, onClose)   an older card in that window: also `card` (its own px) and `sub`
	PackKit.skin(textButton, accent?)       an older screen's button in the kit's look (UI.kit.button and UIStyle use it)
	PackKit.window(props, title, onClose)   the shop's window: dots, title band, red X; returns { frame, page, x, title, w, h }
]]

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local PackKit = {}

-- (the uploaded ids go here: imports/ui_pack/<file>)
PackKit.IDS = {
	sheet = "rbxassetid://107848686949045", -- ui_pack.png
	icons = "rbxassetid://123121493652283", -- ui_icons.png
	icons2 = "rbxassetid://106015518948989", -- ui_icons2.png
	icons3 = "rbxassetid://92827040908184", -- ui_icons3.png
	window = "rbxassetid://83512803824407", -- ui_window.png
	dots = "rbxassetid://132294085548434", -- ui_dots.png
	dialFace = "rbxassetid://122780179582596", -- ui_dial_face.png
	dialGold = "rbxassetid://119711986651521", -- ui_dial_gold.png
	dialRed = "rbxassetid://107283910601552", -- ui_dial_red.png
}

-- (the same test as UI.isTouch: this module can't ask UI, UI asks it)
PackKit.phone = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) or (RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true)
PackKit.K = if PackKit.phone then 2.5 else 5 -- the usual outline

local rgb = Color3.fromRGB
PackKit.INK = rgb(7, 8, 12)
PackKit.WHITE = rgb(255, 255, 255)
PackKit.GOLD = rgb(255, 201, 63)
PackKit.MONEY = rgb(98, 232, 146)
PackKit.RED = rgb(224, 42, 53)
PackKit.ON_GOLD = rgb(23, 18, 10)
PackKit.DARK = rgb(28, 32, 44)
PackKit.BAR = rgb(27, 31, 43)
PackKit.GOLD_FADE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(255, 229, 140)),
	ColorSequenceKeypoint.new(0.52, rgb(255, 193, 46)),
	ColorSequenceKeypoint.new(1, rgb(240, 147, 15)),
})

local BUILDER = "rbxasset://fonts/families/BuilderSans.json"
PackKit.FONT = Font.new(BUILDER, Enum.FontWeight.ExtraBold)
PackKit.FONT_BOLD = Font.new(BUILDER, Enum.FontWeight.Bold)
PackKit.FONT_WIDE = Font.new("rbxasset://fonts/families/BuilderExtended.json", Enum.FontWeight.Bold) -- (the dial's speed, plates)
local TEXT = 1.2 -- Roblox TextSize for one CSS px of Builder Sans

-- the sheet: x, y, width, height, the part that stretches (printed by tools/ui_pack/art.py)
local SHEET_K = 8 -- the outline as drawn in the sheet
local PIECE: { [string]: { any } } = {
	tile = { 440, 2, 48, 128, Rect.new(20, 20, 28, 108) },
	red = { 492, 2, 48, 128, Rect.new(20, 20, 28, 108) },
	green = { 544, 2, 48, 128, Rect.new(20, 20, 28, 108) },
	gold = { 596, 2, 48, 128, Rect.new(20, 20, 28, 108) },
	dark = { 648, 2, 48, 128, Rect.new(20, 20, 28, 108) },
	slant_gold = { 2, 2, 420, 128, Rect.new(70, 0, 100, 128) },
	slant_dark = { 2, 134, 420, 128, Rect.new(70, 0, 100, 128) },
	slant_band = { 2, 266, 420, 128, Rect.new(70, 0, 100, 128) },
	badge = { 440, 136, 48, 48, Rect.new(18, 18, 30, 30) },
	x = { 492, 136, 112, 112 },
	edge = { 608, 136, 48, 48, Rect.new(18, 18, 30, 30) },
	vip = { 572, 256, 176, 128, Rect.new(40, 40, 136, 88) },
	rim = { 758, 2, 256, 256 },
	rays = { 758, 262, 248, 248 },
}
-- without the picture: one flat colour (false = nothing)
local FLAT: { [string]: any } = {
	tile = PackKit.DARK,
	dark = PackKit.DARK,
	slant_dark = PackKit.DARK,
	red = rgb(211, 40, 51),
	green = rgb(43, 183, 101),
	gold = rgb(255, 193, 46),
	slant_gold = rgb(255, 193, 46),
	slant_band = rgb(255, 193, 46),
	badge = PackKit.RED,
	x = PackKit.RED,
	vip = PackKit.INK,
}
local ICON: { [string]: { number } } = {
	cars = { 0, 0 },
	jobs = { 128, 0 },
	shop = { 256, 0 },
	menu = { 384, 0 },
	gift = { 512, 0 },
	camera = { 640, 0 },
	light = { 768, 0 },
	radio = { 896, 0 },
	dots = { 0, 128 },
	left = { 128, 128 },
	right = { 256, 128 },
	up = { 384, 128 },
	down = { 512, 128 },
	nitro = { 640, 128 },
	fuel = { 768, 128 },
	bolt = { 896, 128 },
	out = { 0, 256 },
	key = { 128, 256 },
	-- (the second sheet: ui_icons2.png)
	house = { 0, 0, 2 },
	gear = { 128, 0, 2 },
	trophy = { 256, 0, 2 },
	phone = { 384, 0, 2 },
	garage = { 512, 0, 2 },
	parcel = { 640, 0, 2 },
	bus = { 768, 0, 2 },
	star = { 896, 0, 2 },
	cup = { 0, 128, 2 },
	bag = { 128, 128, 2 },
	pin = { 256, 128, 2 },
	plan = { 384, 128, 2 },
	plate = { 512, 128, 2 },
	day = { 640, 128, 2 },
	crate = { 768, 128, 2 },
	flag = { 896, 128, 2 },
	-- (the third sheet: ui_icons3.png)
	engine = { 0, 0, 3 },
	turbo = { 128, 0, 3 },
	exhaust = { 256, 0, 3 },
	gearbox = { 384, 0, 3 },
	tyre = { 512, 0, 3 },
	coil = { 640, 0, 3 },
	feather = { 768, 0, 3 },
	swap = { 896, 0, 3 },
	flame = { 0, 128, 3 },
	wing = { 128, 128, 3 },
	steer = { 256, 128, 3 },
	gauge = { 384, 128, 3 },
	gem = { 512, 128, 3 },
	crown = { 640, 128, 3 },
	lock = { 768, 128, 3 },
	sliders = { 896, 128, 3 },
}
local function iconSheet(cell: { number }): string
	return if cell[3] == 3 then PackKit.IDS.icons3 elseif cell[3] == 2 then PackKit.IDS.icons2 else PackKit.IDS.icons
end

function PackKit.new(className: string, props: { [string]: any }?): any
	local inst = Instance.new(className)
	local parent = nil
	for k, v in props or {} do
		if k == "Parent" then
			parent = v
		else
			(inst :: any)[k] = v
		end
	end
	inst.Parent = parent
	return inst
end
local new = PackKit.new

-- shows piece `name` on an ImageLabel / ImageButton (also to change one, e.g. dark -> gold)
function PackKit.paint(img: any, name: string, k: number?)
	local p = PIECE[name]
	local on = PackKit.IDS.sheet ~= ""
	img.Image = PackKit.IDS.sheet
	img.ImageRectOffset = Vector2.new(p[1], p[2])
	img.ImageRectSize = Vector2.new(p[3], p[4])
	if p[5] then
		img.ScaleType = Enum.ScaleType.Slice
		img.SliceCenter = p[5]
		img.SliceScale = (k or PackKit.K) / SHEET_K
	end
	local flat = FLAT[name]
	img.BackgroundTransparency = if on or not flat then 1 else 0
	if flat then
		img.BackgroundColor3 = flat
	end
	img.BorderSizePixel = 0
end

function PackKit.piece(name: string, k: number?, props: { [string]: any }?, className: string?): any
	local img = Instance.new(className or "ImageLabel") :: any
	if className == "ImageButton" then
		img.AutoButtonColor = false
	end
	img.Name = name
	PackKit.paint(img, name, k)
	local parent = nil
	for key, v in props or {} do
		if key == "Parent" then
			parent = v
		else
			img[key] = v
		end
	end
	img.Parent = parent
	return img
end

-- another drawing on an icon that is already there
function PackKit.setIcon(img: any, kind: string)
	img.Image = iconSheet(ICON[kind])
	img.ImageRectOffset = Vector2.new(ICON[kind][1], ICON[kind][2])
end

function PackKit.icon(kind: string, size: number, props: { [string]: any }?): any
	local cell = ICON[kind]
	local d = size * 27.4 / 24 -- (the picture has room for the outline round the 24-unit drawing)
	local img = new("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Image = iconSheet(cell),
		ImageRectOffset = Vector2.new(cell[1], cell[2]),
		ImageRectSize = Vector2.new(128, 128),
		Size = UDim2.fromOffset(d, d),
	})
	for k, v in props or {} do
		img[k] = v
	end
	return img
end

function PackKit.textSize(size: number): number
	return math.max(1, math.floor(size * TEXT + 0.5))
end

-- outline = the drawing's stroke (half of it shows outside the letters); 0 = none
function PackKit.text(words: string, size: number, outline: number, props: { [string]: any }?): any
	local t = new("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = PackKit.FONT,
		Text = words,
		TextSize = PackKit.textSize(size),
		TextColor3 = PackKit.WHITE,
		Size = UDim2.fromScale(1, 1),
	})
	if outline > 0 then
		new("UIStroke", { Color = PackKit.INK, Thickness = outline / 2, LineJoinMode = Enum.LineJoinMode.Round, Parent = t })
	end
	for k, v in props or {} do
		t[k] = v
	end
	return t
end

-- the words get smaller instead of being cut: never bigger than `size` (Roblox size), nor smaller than `least`.
-- (a UITextSizeConstraint counts screen px, whatever the UIScales over the label: 24 Dec, letters came out too small
-- on every screen that is scaled up, so the limit follows the scale)
function PackKit.fit(t: any, size: number, least: number?)
	local low = least or 7
	local c = new("UITextSizeConstraint", { MinTextSize = low, Parent = t })
	t.TextScaled = true
	local function set()
		local k, up = 1, t
		while up and not up:IsA("LayerCollector") do
			local s = up:FindFirstChildOfClass("UIScale")
			if s then
				k *= s.Scale
			end
			up = up.Parent
		end
		c.MaxTextSize = math.clamp(math.floor(size * k + 0.5), low, 100)
	end
	t:GetPropertyChangedSignal("AbsoluteSize"):Connect(set)
	set()
end

-- one line that gets smaller instead of wrapping or being cut (`fit` wraps a long line into two small ones)
function PackKit.fitLine(t: any, size: () -> number, least: number?)
	local low = least or 8
	local busy = false
	local function set()
		if busy then
			return
		end
		busy = true
		local want = math.floor(size() + 0.5)
		t.TextScaled = false
		t.TextWrapped = false
		t.TextSize = want
		local room, long = t.AbsoluteSize.X, t.TextBounds.X
		if room > 2 and long > room then
			t.TextSize = math.max(low, math.floor(want * room / long))
		end
		busy = false
	end
	t:GetPropertyChangedSignal("AbsoluteSize"):Connect(set)
	t:GetPropertyChangedSignal("Text"):Connect(set)
	set()
	return set
end

---------------------------------------------------------------------
-- (24 Dec) the older screens' buttons: a plain TextButton gets the kit's picture and its words are drawn again over it
-- (a button's own words lie under everything inside it). The screens keep setting Text / TextColor3 / BackgroundColor3
-- as before. accent = what it is for (green money, red danger, any other strong colour = the gold main action); none =
-- its own background colour, followed live. Grey words (off, wait, not the picked tab) = the dark piece
---------------------------------------------------------------------
local function strong(c: Color3): boolean
	local _, s, v = c:ToHSV()
	return s > 0.45 and v > 0.5
end
local function styleOf(accent: Color3, words: Color3): string
	local _, s, v = words:ToHSV()
	if not strong(accent) or (s < 0.25 and v > 0.3 and v < 0.75) then
		return "dark"
	end
	local h = accent:ToHSV()
	return if h > 0.27 and h < 0.5 then "green" elseif h < 0.05 or h > 0.93 then "red" else "gold"
end

local MIRROR = { Text = true, TextColor3 = true, TextSize = true, TextTransparency = true, BackgroundColor3 = true, ZIndex = true, TextXAlignment = true }
function PackKit.skin(b: any, accent: Color3?)
	if b:GetAttribute("Skin") then
		return
	end
	b:SetAttribute("Skin", true)
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.MaxVisibleGraphemes = 0
	local art = PackKit.piece("dark", 2.5, { Name = "Art", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
	local word = PackKit.text("", 10, 2, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), RichText = b.RichText })
	word:SetAttribute("NoLang", true) -- (LangUI translates the button's own words; this copies them)
	local ink = word:FindFirstChildOfClass("UIStroke")
	-- a picked row: its own coloured outline stays, with a soft glow in it; a plain outline goes (the picture has one)
	local line = b:FindFirstChildOfClass("UIStroke")
	local glow: any = nil
	if line then
		line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		line.LineJoinMode = Enum.LineJoinMode.Miter
		glow = new("Frame", { Name = "Glow", BackgroundTransparency = 0.84, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = b })
		local function picked()
			local on = strong(line.Color) and line.Transparency < 0.35
			line.Enabled = on
			glow.Visible = on
			glow.BackgroundColor3 = line.Color
		end
		line:GetPropertyChangedSignal("Color"):Connect(picked)
		line:GetPropertyChangedSignal("Transparency"):Connect(picked)
		line.Thickness = 2
		picked()
	end
	art.Parent = b
	word.Parent = b
	local shown = ""
	local refit: (() -> ())? = nil
	local function refresh()
		local t = b.Text
		local close = t == "×" or t == "X" or t == "x"
		local look = if close then "x" else styleOf(accent or b.BackgroundColor3, b.TextColor3)
		if look ~= shown then
			shown = look
			PackKit.paint(art, look, 2.5)
			if close then
				art.ScaleType = Enum.ScaleType.Fit
			end
			ink.Enabled = look ~= "gold"
		end
		word.Text = if close then "" else t
		word.TextColor3 = if look == "gold" then PackKit.ON_GOLD elseif look == "dark" then b.TextColor3 else PackKit.WHITE
		word.TextTransparency = b.TextTransparency
		art.ImageTransparency = b.TextTransparency
		word.TextXAlignment = b.TextXAlignment
		word.Size = UDim2.new(1, if b.TextXAlignment == Enum.TextXAlignment.Center then -8 else -20, 1, 0)
		ink.Thickness = math.clamp(b.TextSize * 0.12, 1, 3)
		if b.TextWrapped then
			word.TextWrapped = true
			word.TextSize = b.TextSize
		elseif refit then
			refit()
		end
	end
	if not b.TextWrapped then
		refit = PackKit.fitLine(word, function()
			return b.TextSize * 1.12
		end)
	end
	-- (which of the two ways this ScreenGui stacks: inside a Sibling one the picture goes under the button's other children)
	local function layer()
		local g = b:FindFirstAncestorWhichIsA("LayerCollector")
		if not g then
			return
		end
		local inside = g.ZIndexBehavior == Enum.ZIndexBehavior.Sibling
		art.ZIndex = if inside then -2 else b.ZIndex
		word.ZIndex = if inside then 0 else b.ZIndex + 1
		if glow then
			glow.ZIndex = if inside then -1 else b.ZIndex
		end
		if not inside then
			for _, c in b:GetChildren() do
				if c:IsA("GuiObject") and c ~= art and c ~= glow and c.ZIndex <= b.ZIndex then
					c.ZIndex = b.ZIndex + 1
				end
			end
		end
	end
	b.Changed:Connect(function(p: string)
		if p == "ZIndex" then
			layer()
		elseif MIRROR[p] then
			refresh()
		end
	end)
	b.AncestryChanged:Connect(layer)
	layer()
	refresh()
end

-- the red number, tilted. set(n): 0 hides it, a word ("!") shows as it is
function PackKit.badge(parent: Instance, size: number, props: { [string]: any }?): (any, (any) -> ())
	local h = math.floor(size * 1.5 + 0.5)
	local f = PackKit.piece("badge", PackKit.K * 0.8, {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Rotation = -6,
		Size = UDim2.fromOffset(h, h),
		Visible = false,
		ZIndex = 4,
	})
	local t = PackKit.text("", size, 0, { ZIndex = 5, Parent = f })
	for k, v in props or {} do
		f[k] = v
	end
	f.Parent = parent
	local shown: any = 0
	return f,
		function(n: any)
			if n == shown then
				return
			end
			shown = n
			local s = if type(n) == "number" then (if n > 99 then "99" elseif n > 0 then tostring(n) else "") else tostring(n)
			f.Visible = s ~= ""
			t.Text = s
			f.Size = UDim2.fromOffset(if #s > 1 then h * 1.4 else h, h)
		end
end

function PackKit.button(style: string, words: string, size: number, props: { [string]: any }?): (any, any)
	local b = PackKit.piece(style, nil, props, "ImageButton")
	b.Name = if props and props.Name then props.Name else "Button"
	local gold = style == "gold"
	local plain = gold or style == "dark"
	local word = PackKit.text(words, size, if plain then 0 else size * 0.27, {
		Name = "Word",
		TextColor3 = if gold then PackKit.ON_GOLD elseif style == "dark" then PackKit.GOLD else PackKit.WHITE,
		ZIndex = b.ZIndex + 1,
		Parent = b,
	})
	return b, word
end

function PackKit.slant(style: string, words: string, size: number, props: { [string]: any }?): (any, any)
	local b = PackKit.piece("slant_" .. style, nil, props, "ImageButton")
	b.Name = if props and props.Name then props.Name else "Slant"
	-- the slant and the outline keep their shape: the ends scale with the height
	b.SliceScale = math.max(1, b.Size.Y.Offset) / 128
	local gold = style ~= "dark"
	local pad = math.floor(b.Size.Y.Offset * (if style == "band" then 0.44 else 0.4))
	local word = PackKit.text(words, size, if gold then 0 else size * 0.23, {
		Name = "Word",
		TextColor3 = if gold then PackKit.ON_GOLD else PackKit.WHITE,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(pad, 0),
		Size = UDim2.new(1, -pad - math.floor(b.Size.Y.Offset * 0.42), 1, 0),
		ZIndex = b.ZIndex + 1,
		Parent = b,
	})
	return b, word
end

function PackKit.bar(props: { [string]: any }, k: number?): (any, any)
	local f = new("Frame", { BackgroundColor3 = PackKit.BAR, BorderSizePixel = 0 })
	new("UIStroke", { Color = PackKit.INK, Thickness = (k or PackKit.K) * 0.8, LineJoinMode = Enum.LineJoinMode.Miter, Parent = f })
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = PackKit.WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = f })
	new("UIGradient", { Rotation = 90, Color = PackKit.GOLD_FADE, Parent = fill })
	for key, v in props do
		f[key] = v
	end
	return f, fill
end

function PackKit.classBadge(h: number, props: { [string]: any }?): (any, (string, number, Color3?) -> ())
	local edge = math.max(1, PackKit.K * 0.6)
	local f = new("Frame", { Name = "ClassBadge", BackgroundColor3 = rgb(20, 22, 30), BorderSizePixel = 0, Size = UDim2.fromOffset(math.floor(h * 2.75), h) })
	new("UIStroke", { Color = PackKit.INK, Thickness = edge, LineJoinMode = Enum.LineJoinMode.Miter, Parent = f })
	local chip = new("Frame", { BackgroundColor3 = rgb(92, 110, 245), BorderSizePixel = 0, Size = UDim2.new(0, math.floor(h * 1.15), 1, 0), Parent = f })
	local letter = PackKit.text("", h * 0.72, h * 0.16, { Parent = chip })
	local number = PackKit.text("", h * 0.68, 0, { Position = UDim2.fromOffset(math.floor(h * 1.15), 0), Size = UDim2.new(1, -math.floor(h * 1.15), 1, 0), Parent = f })
	for k, v in props or {} do
		f[k] = v
	end
	for _, d in { chip, letter, number } do
		d.ZIndex = f.ZIndex + (if d == chip then 0 else 1)
	end
	return f,
		function(l: string, n: number, color: Color3?)
			letter.Text = l
			number.Text = tostring(n)
			if color then
				chip.BackgroundColor3 = color
			end
		end
end

-- the shop's cards: the colour at the top, at the bottom, the rays and how see-through they are
PackKit.LOOK = {
	gold = { rgb(255, 215, 94), rgb(222, 128, 16), rgb(255, 255, 255), 0.8 },
	amber = { rgb(75, 58, 29), rgb(23, 19, 13), rgb(255, 201, 63), 0.82 },
	red = { rgb(90, 31, 38), rgb(24, 12, 16), rgb(255, 138, 138), 0.83 },
	grey = { rgb(61, 66, 82), rgb(18, 20, 27), rgb(255, 255, 255), 0.86 },
	blue = { rgb(29, 60, 114), rgb(12, 19, 34), rgb(134, 184, 255), 0.82 },
	green = { rgb(28, 78, 56), rgb(10, 23, 18), rgb(134, 240, 180), 0.85 },
	violet = { rgb(66, 40, 96), rgb(20, 13, 30), rgb(204, 160, 255), 0.84 },
} :: { [string]: { any } }
-- its content goes into the returned frame with ZIndex 3 or more; it may stick out over the edge (the drawn cars do)
function PackKit.card(look: { any }, props: { [string]: any }, className: string?): any
	local c = new(className or "Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 })
	if className == "TextButton" then
		c.Text = ""
		c.AutoButtonColor = false
	end
	local bg = new("Frame", { Name = "Bg", BackgroundColor3 = PackKit.WHITE, BorderSizePixel = 0, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), Parent = c })
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(look[1], look[2]), Parent = bg })
	PackKit.piece("rays", nil, { ImageColor3 = look[3], ImageTransparency = look[4], Position = UDim2.fromScale(-0.4, -0.4), Size = UDim2.fromScale(1.8, 1.8), Parent = bg })
	PackKit.piece("edge", nil, { Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = c })
	for key, v in props do
		c[key] = v
	end
	return c
end

---------------------------------------------------------------------
-- the size of the screen: phones are drawn at 390 high, PC at 900
---------------------------------------------------------------------
local scales: { [any]: { any } } = {} -- [UIScale] = { own scale, frame, Position in drawing px, real px on top of Y }
function PackKit.scaleNow(): number
	local cam = workspace.CurrentCamera
	local h = if cam then cam.ViewportSize.Y else 720
	if PackKit.phone then
		if RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true then
			h = 375 -- (tools/mobile/phone_preview.luau)
		end
		return math.clamp(h / 390, 0.85, 1.7)
	end
	return math.clamp(h / 900, 0.7, 1.5)
end

local function rescale()
	local k = PackKit.scaleNow()
	for s, d in scales do
		if s.Parent then
			local p = d[3]
			s.Scale = k * d[1]
			d[2].Position = UDim2.new(p.X.Scale, p.X.Offset * k, p.Y.Scale, p.Y.Offset * k + d[4])
		else
			scales[s] = nil -- (its screen is gone)
		end
	end
end

function PackKit.scaled(props: { [string]: any }, own: number?, px: number?): any
	local f = new("Frame", { BackgroundTransparency = 1 })
	local k, p = PackKit.scaleNow(), props.Position or UDim2.new()
	local s = new("UIScale", { Scale = k * (own or 1), Parent = f })
	scales[s] = { own or 1, f, p, px or 0 }
	for key, v in props do
		f[key] = if key == "Position" then UDim2.new(p.X.Scale, p.X.Offset * k, p.Y.Scale, p.Y.Offset * k + (px or 0)) else v
	end
	return f
end
task.spawn(function()
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
	end
	pcall(function()
		workspace:GetAttributeChangedSignal("PreviewPhone"):Connect(rescale)
	end)
end)

-- a card at the top middle, for `scaled`: phones have the four tiles left of it and the round map right of it, so it
-- stands in the middle of the room between them. Returns its sideways place and its width (drawing px)
function PackKit.mid(w: number): (number, number)
	if not PackKit.phone then
		return 0, w
	end
	local cam = workspace.CurrentCamera
	local wide = if cam then cam.ViewportSize.X / PackKit.scaleNow() else 844
	return 66, math.clamp(wide - 390, 280, w) -- (tiles to 254, the map from 116 before the right edge)
end

---------------------------------------------------------------------
-- a window (the approved shop): dark, dotted, sides leaning in, a gold title band sticking out at the top left and a red X
-- at the top right. Returns { frame, page, x, title, scale, w, h, free }: `page` is the room inside
-- (w x h drawing px); beside the title, `frame` is free from x = free to the X (112 / 60 px from the right)
---------------------------------------------------------------------
local WIN = if PackKit.phone
	then { w = 792, h = 352, y = 3, bw = 270, bh = 46, out = 8, text = 27, x = 46, side = 16, top = 48, low = 13 }
	else { w = 1400, h = 770, y = 9, bw = 560, bh = 98, out = 22, text = 56, x = 86, side = 34, top = 104, low = 30 }

-- where Roblox's own buttons end at the top left, in screen px (0 = not known)
function PackKit.freeLeft(): number
	local ok, x = pcall(function()
		return GuiService.TopbarInset.Min.X
	end)
	return if ok and type(x) == "number" then math.min(x, 200) else 0
end

-- its scale and width on this screen (a short phone gets a narrower one, never smaller letters). under = the screen it goes on
local function windowFit(under: any): (number, number)
	local k = PackKit.scaleNow()
	local cam = workspace.CurrentCamera
	local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	if not PackKit.phone then
		return math.min(k, vp.X / 1480, vp.Y / 830), WIN.w
	end
	local wide = if RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") == true then 812 else vp.X
	local gap = 48
	-- (a phone with a notch: the screen is narrower than the glass)
	if under and under.AbsoluteSize.X > 300 and under.AbsoluteSize.X < wide - 10 then
		wide, gap = under.AbsoluteSize.X, 20
	end
	local w = math.min(WIN.w, wide / k - gap)
	if w < 620 then
		return wide / (620 + gap), 620
	end
	return k, math.floor(w)
end

-- size (drawing px): a smaller window than the shop's
function PackKit.window(props: { [string]: any }, title: string, onClose: (() -> ())?, size: { w: number, h: number }?): any
	local k, w = windowFit(props.Parent)
	local h, line = WIN.h, PackKit.K
	if size then
		w, h = math.min(w, math.floor(size.w)), math.min(h, math.floor(size.h))
	end
	local win = new("Frame", { Name = "Window", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, math.floor(WIN.y * k)), Size = UDim2.fromOffset(w, h) })
	local scale = new("UIScale", { Name = "Fit", Scale = k, Parent = win })
	local lean = math.floor(w * 0.014)
	new("Frame", { Name = "Drop", BackgroundColor3 = PackKit.INK, BackgroundTransparency = 0.5, BorderSizePixel = 0, Position = UDim2.new(0, lean, 1, 0), Size = UDim2.new(1, -2 * lean, 0, line * 3), Parent = win })
	local body = new("ImageLabel", {
		Name = "Body",
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(22, 25, 34),
		BackgroundTransparency = if PackKit.IDS.window ~= "" then 1 else 0,
		Image = PackKit.IDS.window,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(44, 24, 84, 104),
		SliceScale = line / SHEET_K,
		Active = true, -- (a press on the window stays in it)
		Size = UDim2.fromScale(1, 1),
		Parent = win,
	})
	new("ImageLabel", {
		Name = "Dots",
		BackgroundTransparency = 1,
		Image = PackKit.IDS.dots,
		ImageTransparency = 0.92,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(line * 5, line * 5),
		Position = UDim2.fromOffset(lean + line, line),
		Size = UDim2.new(1, -2 * (lean + line), 1, -2 * line),
		Parent = body,
	})
	-- (phones: Roblox's own buttons lie over the corner, so the title starts to the right of them)
	local pad = math.floor(WIN.bh * 0.44)
	if PackKit.phone then
		local cam = workspace.CurrentCamera
		pad = math.max(pad, math.floor((PackKit.freeLeft() - (if cam then cam.ViewportSize.X - w * k else 0) / 2) / k + WIN.out + 4))
	end
	local bw = math.max(WIN.bw, math.floor(pad + #title * WIN.text * 0.68 + WIN.bh * 0.6))
	local _, word = PackKit.slant("band", title, WIN.text, { Name = "Title", Interactable = false, Selectable = false, Position = UDim2.fromOffset(-WIN.out, -WIN.out), Size = UDim2.fromOffset(bw, WIN.bh), ZIndex = 3, Parent = win })
	word.Position = UDim2.fromOffset(pad, 0)
	word.Size = UDim2.new(1, -pad - math.floor(WIN.bh * 0.42), 1, 0)
	local d = math.floor(WIN.x * 1.12) -- (the picture has room for the tilt round the drawn 46 / 86)
	local x = PackKit.piece("x", nil, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, WIN.out, 0, -WIN.out), Size = UDim2.fromOffset(d, d), ZIndex = 4, Parent = win }, "ImageButton")
	if onClose then
		x.Activated:Connect(onClose)
	end
	local page = new("Frame", { Name = "Page", BackgroundTransparency = 1, Position = UDim2.fromOffset(WIN.side, WIN.top), Size = UDim2.new(1, -2 * WIN.side, 1, -WIN.top - WIN.low), ZIndex = 2, Parent = win })
	for key, v in props do
		win[key] = v
	end
	local cam = workspace.CurrentCamera
	if cam then
		local conn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			scale.Scale = windowFit(win.Parent)
		end)
		win.Destroying:Connect(function()
			conn:Disconnect()
		end)
	end
	return { frame = win, page = page, x = x, title = word, scale = scale, w = w - 2 * WIN.side, h = h - WIN.top - WIN.low, free = bw - WIN.out + math.floor(WIN.out * 0.9) }
end

-- a screen of its own (Goals, Rewards ...): the driving screen goes dark behind it, the window pops in. As `window`,
-- plus `back`: everything it made (destroy it to close)
function PackKit.open(parent: Instance, title: string, onClose: () -> (), size: { w: number, h: number }?): any
	local back = new("Frame", { Name = "Screen", BackgroundColor3 = PackKit.INK, BackgroundTransparency = 0.45, BorderSizePixel = 0, Active = true, Size = UDim2.fromScale(1, 1), ZIndex = 70, Parent = parent })
	-- (a holder moves, not the window: a screen may put its window somewhere else)
	local holder = new("Frame", { Name = "Holder", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = back })
	local win = PackKit.window({ Parent = holder }, title, onClose, size)
	win.back = back
	if not GuiService.ReducedMotionEnabled then
		holder.Position = UDim2.fromOffset(0, 14)
		TweenService:Create(holder, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new() }):Play()
	end
	return win
end

-- an older card in the window: `card` keeps the card's own coordinates (w x h px, its first content at y = top, what stood
-- over that is the window's title and the grey line `sub`), drawn as big as the screen allows
function PackKit.sheet(parent: Instance, title: string, sub: string, w: number, h: number, top: number, onClose: () -> ()): any
	local y0 = top - 24
	local up = math.min(if PackKit.phone then 1.06 else 1.7, (WIN.h - WIN.top - 4) / (h - y0))
	local win = PackKit.open(parent, title, onClose, { w = w * up, h = (h - y0) * up + WIN.top + 4 })
	local card = new("Frame", { Name = "Card", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, WIN.top - math.floor(y0 * up)), Size = UDim2.fromOffset(math.floor((win.w + 2 * WIN.side) / up), h), ZIndex = 2, Parent = win.frame })
	new("UIScale", { Scale = up, Parent = card })
	win.card = card
	win.sub = PackKit.text(sub, 12, 0, { Name = "Sub", TextColor3 = rgb(190, 196, 210), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(20, y0 + 1), Size = UDim2.new(1, -40, 0, 18), Parent = card })
	PackKit.fitLine(win.sub, function()
		return 15
	end, 8)
	return win
end

-- a window on the right half with the car beside it (number plates, Optima Werkz): every other screen goes away, except
-- the messages. Returns what brings them back
function PackKit.alone(): () -> ()
	local away: { ScreenGui } = {}
	for _, g in game:GetService("Players").LocalPlayer.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "Toasts" then
			table.insert(away, g)
			g.Enabled = false
		end
	end
	return function()
		for _, g in away do
			if g.Parent then
				g.Enabled = true
			end
		end
	end
end
-- the same window on the right side: nothing dark or touchable beside it
function PackKit.side(win: any)
	win.back.BackgroundTransparency = 1
	win.back.Active = false
	win.frame.AnchorPoint = Vector2.new(1, 0.5)
	win.frame.Position = UDim2.new(1, -34, 0.5, 4)
end

-- how far down Roblox's own buttons reach at the top left (0 in a console / hidden top bar)
function PackKit.topInset(): number
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	return if ok and inset then math.max(36, inset.Y) else 36
end

return PackKit
