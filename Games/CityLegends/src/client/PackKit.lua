--[[
	PackKit (client): the look of the Myanmar City screens = the "3D Ui Pack" (FREE KIT, made by SLICE, shared by CYBER;
	keep this line). Owner, 24 Dec 2026: "Pack GUI's beat yours", "no 3d effect like the 3d GUI pack?". Its colour fades,
	letters (Montserrat Heavy, white with a black line), sliding light in the title bar, tilted icons, sun rays, shadows and
	motions, with its own numbers (read from the pack file: vault "City Legends/2026-12-24 Whole UI in the bought pack -
	plan.md"), in our own code. No studs ("we are a jailbreak-type of game"). While driving everything stays flat.
	The windows stand in 3D: a sheet of glass in front of the camera carries them and turns to the cursor (PackKit.stage).
	One sheet holds the stretchable pieces (tools/ui_pack/pack_art.py -> imports/ui_pack/ui_pack3.png), so a button is one
	picture + one word, and phones draw the whole set in a few batches. Coloured icons: Free Icon Pack v3.1 (@gvesster) and
	our own car, on ui_picons.png (kept out of the public repo).

	PackKit.IDS            the uploaded pictures. "" = not uploaded: the piece shows as a flat colour, nothing breaks
	PackKit.piece(name, k, props, class?)   a stretchable piece; k = its outline in px
	PackKit.icon(kind, size, props)         a drawn icon (size = the 24-unit drawing's size in px)
	PackKit.text(words, size, outline, props)   outlined text. size / outline are the drawing's (CSS) px
	PackKit.button(style, words, size, props)   "go" (the one to press: green; "gold" is its old name) | "pick" / "tab" (the
	                                        picked tab: yellow) | "dark" (a tab that is not picked, the second choice: deep blue) | "off" (not now,
	                                        locked: grey) | "tile" (a dark row) | "red" | "money" (yellow) | an accent's name
	PackKit.slant(style, words, size, props)    a long bar with its words on the left: "gold" (the main one: green) | "dark" | "pick" | "band"
	PackKit.badge(parent, size, props)      the tilted red number: returns the frame and set(n)
	PackKit.classBadge(height, props)       the car class letter + number: returns the frame and set(letter, number)
	PackKit.bar(props, k)                   an outlined bar with a gold fill: returns the frame and the fill
	PackKit.card(look, props, class?)       a coloured card with rays (PackKit.LOOK); class "TextButton" makes it pressable
	PackKit.scaled(props, own?, px?)        a frame that grows with the screen: size, content AND the offsets of its Position are
	                                        drawing px (844 x 390 / 1600 x 900); own = an extra scale, px = real px added to Y
	PackKit.stage(parent, props)            a full screen on the glass, where `parent` is and as long as it lives and shows
	PackKit.open(parent, title, onClose)    a window on the glass, the game dark behind it: also returns `back` (destroy it to close)
	PackKit.drag(obj, move, stop)           a finger or the cursor held on obj: move(place in obj's px). On the glass a screen
	                                        px is not a gui px: never read input.Position or GetMouseLocation there (PackKit.at)
	PackKit.sheet(parent, title, sub, w, h, top, onClose)   an older card in that window: also `card` (its own px) and `sub`
	PackKit.skin(textButton, accent?)       an older screen's button in the kit's look (UI.kit.button and UIStyle use it)
	PackKit.window(props, title, onClose)   the shop's window: title bar, red X; returns { frame, page, x, title, w, h }.
	                                        props.Accent = "orange" | "blue" | "cyan" | "green" | "purple" | "grey" | "red" (none:
	                                        PackKit.HEADS by its title). open: 5th argument, sheet: 8th argument { Accent = ... }
	Motions (all stand still with Reduced Motion; weak phones keep the short ones):
	PackKit.pop(win) a window springs in; cards made with it pop in one after the other by themselves (after a tab change:
	call PackKit.fresh() before building them) | PackKit.hop(obj) | PackKit.fill(bar fill, share) | PackKit.shine(button) a light
	over the one button to press, every 3 s | PackKit.fly(from, to) coins to the money | PackKit.float(obj, px) moves against the
	cursor | PackKit.band(parent, words, accent, y) the big news band
]]

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local PackKit = {}

-- (the uploaded ids go here: imports/ui_pack/<file>)
PackKit.IDS = {
	sheet = "rbxassetid://83873023331744", -- ui_pack3.png
	picons = "rbxassetid://78328606035196", -- ui_picons.png (the coloured icons)
	picons2 = "rbxassetid://139667233689010", -- ui_picons2.png
	icons = "rbxassetid://91567266326988", -- ui_icons.png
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
PackKit.INK = rgb(0, 0, 0)
PackKit.WHITE = rgb(255, 255, 255)
PackKit.GOLD = rgb(255, 211, 84)
PackKit.SCROLL = rgb(150, 176, 216) -- (scroll bars: gold is for money and legendary only)
PackKit.PICKED = rgb(134, 220, 255) -- (the picked row or tile: line + a soft fill)
PackKit.MONEY = rgb(142, 246, 102)
PackKit.RED = rgb(255, 60, 60)
PackKit.ON_GOLD = PackKit.WHITE -- (the words on every coloured button are white with a black outline)
PackKit.DARK = rgb(44, 58, 84)
PackKit.BAR = rgb(14, 22, 40)
-- the pack's colours (the middle of each fade): windows, tabs, buttons
PackKit.ACCENTS = {
	orange = rgb(255, 154, 48),
	blue = rgb(63, 168, 242),
	cyan = rgb(61, 205, 214),
	green = rgb(92, 214, 58),
	purple = rgb(166, 92, 245),
	grey = rgb(138, 155, 180),
	pink = rgb(255, 95, 191),
	red = rgb(255, 48, 48),
	gold = rgb(255, 201, 58),
}
PackKit.last = nil :: any -- the window opened last (its money label is named "Cash": coins fly there)
PackKit.ACCENT = "blue" -- of the window that opened last ("pick" pieces wear it)
-- a window's colour and icon by its title
PackKit.HEADS = {
	["SHOP"] = { "orange", "shop" },
	["IMPORT CRATES"] = { "orange", "crate" },
	["NIGHT MARKET"] = { "purple", "bag" },
	["MY CARS"] = { "blue", "cars" },
	["MAP"] = { "blue", "pin" },
	["OPTIMA WERKZ"] = { "blue", "wheel" },
	["NUMBER PLATES"] = { "blue", "plate" },
	["PLATE OFFICE"] = { "blue", "plate" },
	["LEGENDS CHAUFFEUR"] = { "blue", "key" },
	["CHAUFFEUR"] = { "blue", "key" },
	["JOBS"] = { "cyan", "jobs" },
	["GOALS"] = { "cyan", "star" },
	["LEGENDS REWARDS"] = { "cyan", "gift" },
	["LEADERBOARD"] = { "cyan", "trophy" },
	["CHALLENGES"] = { "cyan", "flag" },
	["HOUSES"] = { "green", "house" },
	["HOUSE CATALOGUE"] = { "green", "house" },
	["GARAGE"] = { "green", "garage" },
	["CAR ON SHOW"] = { "green", "garage" },
	["SETTINGS"] = { "grey", "gear" },
	["MORE"] = { "grey", "scroll" },
	["LEGENDS VIP"] = { "purple", "vip" },
	["LEGENDS SERVICE"] = { "grey", "hammer" },
	["FUEL STATION"] = { "grey", "fuel" },
	["GEMS"] = { "purple", "gem" },
} :: { [string]: { string } }
PackKit.GOLD_FADE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(255, 240, 138)),
	ColorSequenceKeypoint.new(0.5, rgb(255, 201, 58)),
	ColorSequenceKeypoint.new(1, rgb(245, 154, 18)),
})

local FACE = "rbxasset://fonts/families/Montserrat.json"
PackKit.FONT = Font.new(FACE, Enum.FontWeight.Heavy)
PackKit.FONT_BOLD = Font.new(FACE, Enum.FontWeight.Bold)
PackKit.FONT_WIDE = Font.new("rbxasset://fonts/families/BuilderExtended.json", Enum.FontWeight.Bold) -- (the dial's speed, plates)
local TEXT = 1 -- Roblox TextSize for one px of the drawings (measured 24 Dec: Montserrat Heavy at 50 is as wide as Builder Sans at 60)
local LINE = 0.085 -- the letters' black line, of their size

-- the sheet: x, y, width, height, the part that stretches (printed by tools/ui_pack/pack_art.py)
local SHEET_K = 8 -- the outline as drawn in the sheet
local PIECE: { [string]: { any } } = {
	panel = { 422, 134, 112, 112, Rect.new(30, 30, 82, 82) },
	badge = { 538, 134, 48, 48, Rect.new(18, 18, 30, 30) },
	edge = { 590, 134, 48, 48, Rect.new(18, 18, 30, 30) },
	bands = { 538, 190, 100, 56 }, -- (the white light in a title bar)
	vip = { 2, 250, 176, 128, Rect.new(40, 40, 136, 88) },
	x = { 182, 250, 112, 112 },
	spark = { 298, 250, 64, 64 },
	rim = { 758, 2, 256, 256 },
	rays = { 758, 262, 248, 248 },
	shadow = { 640, 262, 114, 114, Rect.new(50, 50, 64, 64) }, -- (white and soft: takes any colour)
}
for i, name in { "green", "red", "gold", "blue", "orange", "purple", "cyan", "grey", "pink", "tab", "off", "tile" } do
	PIECE["b_" .. name] = { 2 + (i - 1) * 52, 2, 48, 128, Rect.new(20, 20, 28, 98) }
end
for i, name in { "orange", "blue", "cyan", "green", "purple", "grey", "pink", "red" } do
	PIECE["h_" .. name] = { 2 + (i - 1) * 52, 134, 48, 112, Rect.new(20, 20, 28, 92) }
end
-- the names the screens use -> the piece
local NAMES: { [string]: string } = {
	go = "b_green",
	gold = "b_green", -- (the main button's old name)
	money = "b_gold",
	pick = "b_gold",
	tab = "b_gold",
	dark = "b_tab",
	off = "b_off",
	tile = "b_tile",
	slant_gold = "b_green",
	slant_go = "b_green",
	slant_dark = "b_tab",
	slant_tile = "b_tile",
	slant_pick = "b_gold",
}
for name in PackKit.ACCENTS do
	NAMES[name] = NAMES[name] or "b_" .. name
end
-- without the picture: one flat colour (none = nothing)
local FLAT: { [string]: any } = {
	b_tab = rgb(31, 87, 168),
	b_off = rgb(67, 78, 102),
	b_tile = PackKit.DARK,
	panel = rgb(31, 48, 80),
	badge = PackKit.RED,
	x = PackKit.RED,
	vip = PackKit.INK,
}
for name, c in PackKit.ACCENTS do
	FLAT["b_" .. name] = c
	FLAT["h_" .. name] = c
end
-- the coloured icons (used wherever no colour is asked for), eight in a row
local COLOURED: { [string]: { number } } = {}
for i, name in string.split("cars shop jobs house gift gear trophy star pin crate bag key day clock coin cash gem crown lock bolt flame flag parcel garage swap check vip wheel stats medal info warn", " ") do
	COLOURED[name] = { (i - 1) % 8 * 128, (i - 1) // 8 * 128, 4 }
end
-- (never "card": that picture says Roblox)
for i, name in string.split("mystery ticket - shield scroll upgrade sound music chat player hammer find rocket ask skip news", " ") do
	COLOURED[name] = { (i - 1) % 8 * 128, (i - 1) // 8 * 128, 5 }
end
COLOURED["-"] = nil
-- the white ones (arrows, driving controls, car parts; also what a screen colours itself)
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
	coin = { 256, 256 },
	check = { 384, 256 },
	clock = { 512, 256 },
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
local SHEETS = { "icons", "icons2", "icons3", "picons", "picons2" }
local function iconSheet(cell: { number }): string
	return PackKit.IDS[SHEETS[cell[3] or 1]]
end
-- plain = a colour is asked for: the white drawing takes it
local function iconCell(kind: string, plain: boolean?): { number }
	return if plain then ICON[kind] or COLOURED[kind] else COLOURED[kind] or ICON[kind]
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

-- shows piece `name` on an ImageLabel / ImageButton (also to change one, e.g. dark -> go). accent: the title bar's colour
function PackKit.paint(img: any, name: string, k: number?, accent: string?)
	if name == "bar" or name == "slant_band" then
		name = "h_" .. (accent or PackKit.ACCENT)
	else
		name = NAMES[name] or name
	end
	local p = PIECE[name] or PIECE.b_blue
	img.ImageColor3 = PackKit.WHITE
	img.Image = PackKit.IDS.sheet
	img.ImageRectOffset = Vector2.new(p[1], p[2])
	img.ImageRectSize = Vector2.new(p[3], p[4])
	if p[5] then
		img.ScaleType = Enum.ScaleType.Slice
		img.SliceCenter = p[5]
		img.SliceScale = (k or PackKit.K) / SHEET_K
	end
	local flat = FLAT[name]
	img.BackgroundTransparency = if PackKit.IDS.sheet ~= "" or not flat then 1 else 0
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
	local cell = iconCell(kind, img.ImageColor3 ~= PackKit.WHITE)
	img.Image = iconSheet(cell)
	img.ImageRectOffset = Vector2.new(cell[1], cell[2])
end

-- coloured, unless props ask for a colour (ImageColor3): then the white drawing in that colour
function PackKit.icon(kind: string, size: number, props: { [string]: any }?): any
	local cell = iconCell(kind, props ~= nil and props.ImageColor3 ~= nil)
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

-- every word has the pack's black line; outline = 0: small words and sentences (thinner letters, a thinner line)
function PackKit.text(words: string, size: number, outline: number, props: { [string]: any }?): any
	local t = new("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = if outline > 0 or size > (if PackKit.phone then 15 else 28) then PackKit.FONT else PackKit.FONT_BOLD,
		Text = words,
		TextSize = PackKit.textSize(size),
		TextColor3 = PackKit.WHITE,
		Size = UDim2.fromScale(1, 1),
	})
	new("UIStroke", { Color = PackKit.INK, Thickness = math.max(0.7, size * (if outline > 0 then LINE else 0.065)), LineJoinMode = Enum.LineJoinMode.Round, Parent = t })
	for k, v in props or {} do
		t[k] = v
	end
	return t
end

-- the words get smaller instead of being cut: never bigger than `size` (Roblox size), nor smaller than `least`.
-- (a UITextSizeConstraint counts screen px, whatever the UIScales over the label: 24 Dec, letters came out too small
-- on every screen that is scaled up, so the limit follows the scale)
-- (Burmese needs nothing extra: measured 24 Dec, a scaled and an ordinary label draw it at the same height)
function PackKit.scaledSize(t: any, size: number): number
	local k, up = 1, t
	while up and not up:IsA("LayerCollector") do
		local s = up:FindFirstChildOfClass("UIScale")
		if s then
			k *= s.Scale
		end
		up = up.Parent
	end
	return size * k
end
function PackKit.fit(t: any, size: number, least: number?)
	local low = least or 7
	local c = new("UITextSizeConstraint", { MinTextSize = low, Parent = t })
	t.TextScaled = true
	local function set()
		c.MaxTextSize = math.clamp(math.floor(PackKit.scaledSize(t, size) + 0.5), low, 100)
	end
	t:GetPropertyChangedSignal("AbsoluteSize"):Connect(set)
	t:GetPropertyChangedSignal("Text"):Connect(set)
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
-- its own background colour, followed live. Grey words (off, wait) = the grey piece
---------------------------------------------------------------------
local function strong(c: Color3): boolean
	local _, s, v = c:ToHSV()
	return s > 0.45 and v > 0.5
end
local function styleOf(accent: Color3, words: Color3): string
	local _, s, v = words:ToHSV()
	if s < 0.25 and v > 0.3 and v < 0.75 then
		return "off"
	elseif not strong(accent) then
		return "dark"
	end
	local h = accent:ToHSV()
	return if h < 0.05 or h > 0.93 then "red" else "go"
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
		end
		word.Text = if close then "" else t
		word.TextColor3 = if look == "dark" or look == "off" then b.TextColor3 else PackKit.WHITE
		word.TextTransparency = b.TextTransparency
		art.ImageTransparency = b.TextTransparency
		word.TextXAlignment = b.TextXAlignment
		word.Size = UDim2.new(1, if b.TextXAlignment == Enum.TextXAlignment.Center then -8 else -20, 1, 0)
		ink.Thickness = math.clamp(b.TextSize * LINE, 0.8, 4)
		if b.TextWrapped then
			word.TextWrapped = true
			word.TextSize = b.TextSize
		elseif refit then
			refit()
		end
	end
	if not b.TextWrapped then
		refit = PackKit.fitLine(word, function()
			return b.TextSize * 0.94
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
	local word = PackKit.text(words, size, size * 0.25, {
		Name = "Word",
		ZIndex = b.ZIndex + 1,
		Parent = b,
	})
	return b, word
end

function PackKit.slant(style: string, words: string, size: number, props: { [string]: any }?): (any, any)
	local b = PackKit.piece("slant_" .. style, nil, props, "ImageButton")
	b.Name = if props and props.Name then props.Name else "Slant"
	local pad = math.floor(b.Size.Y.Offset * 0.3)
	local word = PackKit.text(words, size, size * 0.23, {
		Name = "Word",
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(pad, 0),
		Size = UDim2.new(1, -pad - math.floor(b.Size.Y.Offset * 0.2), 1, 0),
		ZIndex = b.ZIndex + 1,
		Parent = b,
	})
	return b, word
end

local function fade(top: Color3, mid: Color3, foot: Color3): ColorSequence
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, top), ColorSequenceKeypoint.new(0.5, mid), ColorSequenceKeypoint.new(1, foot) })
end

function PackKit.bar(props: { [string]: any }, k: number?): (any, any)
	local f = new("Frame", { BackgroundColor3 = PackKit.BAR, BorderSizePixel = 0 })
	new("UIStroke", { Color = PackKit.INK, Thickness = (k or PackKit.K) * 0.8, LineJoinMode = Enum.LineJoinMode.Miter, Parent = f })
	local fill = new("Frame", { Name = "Fill", BackgroundColor3 = PackKit.WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = f })
	-- (its colour: props.Accent, else the open window's)
	local c = PackKit.ACCENTS[props.Accent or (if PackKit.ACCENT == "grey" then "blue" else PackKit.ACCENT)]
	new("UIGradient", { Rotation = 90, Color = fade(c:Lerp(PackKit.WHITE, 0.5), c, c:Lerp(PackKit.INK, 0.22)), Parent = fill })
	for key, v in props do
		if key ~= "Accent" then
			f[key] = v
		end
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

-- the cards: the colour at the top, at the foot, the sun rays and how see-through they are (1 = none), the middle colour
PackKit.LOOK = {
	gold = { rgb(255, 240, 138), rgb(245, 154, 18), rgb(255, 224, 166), 0.35, rgb(255, 201, 58) },
	amber = { rgb(255, 196, 106), rgb(240, 102, 26), rgb(255, 224, 166), 0.4, rgb(255, 154, 48) },
	red = { rgb(255, 140, 140), rgb(186, 22, 32), rgb(255, 206, 206), 0.5, rgb(242, 58, 64) },
	grey = { rgb(150, 166, 192), rgb(70, 84, 112), rgb(226, 236, 255), 0.62, rgb(104, 120, 150) },
	blue = { rgb(134, 220, 255), rgb(34, 118, 212), rgb(189, 235, 255), 0.4, rgb(63, 168, 242) },
	green = { rgb(166, 245, 122), rgb(42, 154, 36), rgb(214, 255, 190), 0.45, rgb(76, 203, 58) },
	violet = { rgb(215, 166, 255), rgb(106, 40, 200), rgb(236, 212, 255), 0.45, rgb(156, 85, 240) },
	cyan = { rgb(158, 242, 245), rgb(21, 151, 168), rgb(206, 252, 255), 0.45, rgb(61, 205, 214) },
	pink = { rgb(255, 194, 236), rgb(216, 56, 154), rgb(255, 224, 244), 0.45, rgb(255, 122, 203) },
	dark = { rgb(58, 74, 102), rgb(34, 45, 68), rgb(255, 255, 255), 1, rgb(44, 58, 84) },
} :: { [string]: { any } }
-- its content goes into the returned frame with ZIndex 3 or more; it may stick out over the edge (the drawn cars do)
function PackKit.card(look: { any }, props: { [string]: any }, className: string?): any
	local c = new(className or "Frame", { BackgroundTransparency = 1, BorderSizePixel = 0 })
	if className == "TextButton" then
		c.Text = ""
		c.AutoButtonColor = false
	end
	-- (1 px inside the outline: on a window that stands turned, the colour peeped out past the black edge)
	local bg = new("Frame", { Name = "Bg", BackgroundColor3 = PackKit.WHITE, BorderSizePixel = 0, ClipsDescendants = true, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), Parent = c })
	new("UIGradient", { Rotation = 90, Color = if look[5] then fade(look[1], look[5], look[2]) else ColorSequence.new(look[1], look[2]), Parent = bg })
	if look[4] < 1 then
		PackKit.piece("rays", nil, { ImageColor3 = look[3], ImageTransparency = look[4], Position = UDim2.fromScale(-0.4, -0.4), Size = UDim2.fromScale(1.8, 1.8), Parent = bg })
	end
	PackKit.piece("edge", nil, { Name = "Edge", Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = c })
	for key, v in props do
		c[key] = v
	end
	PackKit.enter(c)
	return c
end

---------------------------------------------------------------------
-- motions
---------------------------------------------------------------------
local TILT = -6 -- how the pack's icons stand
local me = game:GetService("Players").LocalPlayer
local BACK = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local function calm(): boolean
	return GuiService.ReducedMotionEnabled
end
local function weak(): boolean
	return me ~= nil and me:GetAttribute("LowEnd") == true
end
local function play(o: any, info: TweenInfo, goal: { [string]: any }): any
	local t = TweenService:Create(o, info, goal)
	t:Play()
	return t
end
-- the scale a motion uses (a button's own press scale is the same one: client/UIStyle.lua)
local function scaleOf(o: any): any
	return o:FindFirstChildOfClass("UIScale") or new("UIScale", { Name = "Pop", Parent = o })
end

---------------------------------------------------------------------
-- the glass (24 Dec 2026, owner: "no 3d effect like the 3d GUI pack?"): a see-through sheet 6 studs in front of the camera
-- carries the windows (a SurfaceGui, always on top), turns to the cursor and sways on phones. The way and most numbers
-- are the pack's ("3D Ui Pack", SLICE / CYBER), the code is ours. What stands in the game's own ScreenGuis would lie over
-- it, so those are off while a window is up (messages, DisplayOrder 70 and more, stay)
---------------------------------------------------------------------
PackKit.flat = false -- true: the windows go straight on the screen (tools/ui_pack/preview.lua)
local Lighting = game:GetService("Lighting")
local DIST = 6 -- studs to the glass
local YAW, PITCH = math.rad(8), math.rad(5) -- with the cursor at the edge of the screen
local SWAY_YAW, SWAY_PITCH = math.rad(3.4), math.rad(2) -- phones and gamepads
local POP = 0.6 -- s
local studio = RunService:IsStudio()
local glass: any = nil -- { part, sg, dof, conns, born, pop, idle, yaw, pitch }
local stages: { any } = {}
local away: { [any]: boolean } = {} -- the screens that are off
local layer = 0
local finger = Vector2.zero -- the last touch or click, in px of the whole screen
local fingerAt = -99

-- the px of ScreenGuis start under Roblox's top bar: a screen without that inset says where the real corner is
local corner: any = nil
task.spawn(function()
	if me then
		corner = new("ScreenGui", { Name = "GlassCorner", ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 99, Parent = me:WaitForChild("PlayerGui") })
	end
end)
local function origin(): Vector2
	return if corner then corner.AbsolutePosition else Vector2.zero
end
local function inPx(input: any): Vector2 -- an InputObject's place in px of the whole screen
	local inset = GuiService:GetGuiInset()
	return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
end
local function touched(input: any)
	local t = input.UserInputType
	if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
		finger, fingerAt = inPx(input), os.clock()
	end
end
UserInputService.InputBegan:Connect(touched)

local function onGlass(o: any): boolean
	return glass ~= nil and o:IsDescendantOf(glass.sg)
end
-- p (px of the whole screen, as GetMouseLocation gives them) -> the same spot in the px of what stands around `o`
function PackKit.at(o: any, p: Vector2): Vector2
	if not onGlass(o) then
		return p + origin()
	end
	local ray = workspace.CurrentCamera:ViewportPointToRay(p.X, p.Y)
	local cf, size, canvas = glass.part.CFrame, glass.part.Size, glass.sg.CanvasSize
	local a, d = cf:PointToObjectSpace(ray.Origin), cf:VectorToObjectSpace(ray.Direction)
	local t = -a.Z / d.Z
	return Vector2.new(((a.X + d.X * t) / size.X + 0.5) * canvas.X, (0.5 - (a.Y + d.Y * t) / size.Y) * canvas.Y)
end
-- the other way: a place in the px around `o` -> px of the whole screen
local function seen(o: any, p: Vector2): Vector2
	if not onGlass(o) then
		return p - origin()
	end
	local size, canvas = glass.part.Size, glass.sg.CanvasSize
	local v = workspace.CurrentCamera:WorldToViewportPoint(glass.part.CFrame * Vector3.new((p.X / canvas.X - 0.5) * size.X, (0.5 - p.Y / canvas.Y) * size.Y, 0))
	return Vector2.new(v.X, v.Y)
end
-- a finger or the cursor held down on `o`: move(where, true) at the start, move(where, false) while it moves, stop() at the
-- end. `where` is in the px of o.AbsolutePosition
function PackKit.drag(o: any, move: (Vector2, boolean) -> (), stop: (() -> ())?)
	local held = false
	o.InputBegan:Connect(function(input: any)
		local t = input.UserInputType
		if not held and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
			held = true
			task.defer(function()
				if held then
					move(PackKit.at(o, if t == Enum.UserInputType.Touch then finger else UserInputService:GetMouseLocation()), true)
				end
			end)
		end
	end)
	local c1 = UserInputService.InputChanged:Connect(function(input: any)
		if held and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			move(PackKit.at(o, inPx(input)), false)
		end
	end)
	local c2 = UserInputService.InputEnded:Connect(function(input: any)
		if held and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			held = false
			if stop then
				stop()
			end
		end
	end)
	o.Destroying:Connect(function()
		c1:Disconnect()
		c2:Disconnect()
	end)
end

local function poseGlass()
	local g = glass
	local cam = workspace.CurrentCamera
	if g and cam then
		g.part.CFrame = cam.CFrame * CFrame.new(0, g.lift, -g.dist) * CFrame.Angles(g.pitch, g.yaw, 0)
	end
end

local function lowerGlass()
	local g = glass
	glass = nil
	for _, c in g.conns do
		c:Disconnect()
	end
	g.sg:Destroy()
	g.part:Destroy()
	g.dof:Destroy()
	for o in away do
		if o.Parent then
			o.Enabled = if o.Name == "TouchGui" then GuiService.TouchControlsEnabled else true
		end
	end
	table.clear(away)
end

local function stepGlass(dt: number)
	local g = glass
	local cam = workspace.CurrentCamera
	if not g or not cam then
		return
	end
	local vp = cam.ViewportSize
	local up, dark = 0, false
	for i = #stages, 1, -1 do
		local st = stages[i]
		if not st.back.Parent or not st.parent:IsDescendantOf(game) then
			table.remove(stages, i)
			st.back:Destroy()
		else
			local on = not st.off and (st.host.Enabled or away[st.host] == true)
			if st.back.Visible ~= on then
				st.back.Visible = on
			end
			if on then
				up += 1
				local at, size = st.parent.AbsolutePosition - origin(), st.parent.AbsoluteSize
				if studio and PackKit.phone and workspace:GetAttribute("PreviewPhone") == true then -- (tools/ui_pack/play_kit.luau: an 812 x 375 box blown up)
					size = Vector2.new(812, 375)
					local s = st.back:FindFirstChild("Preview") or new("UIScale", { Name = "Preview", Parent = st.back })
					s.Scale = math.min(vp.X / 812, vp.Y / 375)
					at = (vp - size * s.Scale) / 2
				end
				if st.at ~= at or st.size ~= size then
					st.at, st.size = at, size
					st.back.Position, st.back.Size = UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(size.X, size.Y)
				end
				dark = dark or (st.dim ~= nil and st.dim.Parent ~= nil)
			end
		end
	end
	if #stages == 0 then
		-- (a page that changes puts its next window up in the same moment: the glass stays)
		g.idle += 1
		if g.idle > 2 then
			lowerGlass()
		end
		return
	end
	g.idle = 0
	-- everything else off
	if up > 0 then
		for _, o in me.PlayerGui:GetChildren() do
			if o:IsA("ScreenGui") and o.Enabled and o.DisplayOrder < 70 then
				local own = false
				for _, st in stages do
					own = own or (st.host == o and o.Name ~= "CityLegendsUI") -- (that one holds the driving screen)
				end
				if not own then
					away[o] = true
					o.Enabled = false
				end
			end
		end
	end
	-- it springs up
	local pop, lift = 1, 0
	local age = os.clock() - g.born
	if not calm() and age < POP then
		local t = age / POP - 1
		pop = 0.3 + 0.7 * (1 + 2.70158 * t * t * t + 1.70158 * t * t)
		lift = -0.08 * math.max(0, 1 - age / 0.45) ^ 3
	end
	if pop ~= g.pop then
		g.pop = pop
		for _, st in stages do
			if st.dim then
				st.dim.Size = UDim2.fromScale(2 / pop, 2 / pop) -- (the dark covers the whole view from the start)
			end
		end
	end
	-- it turns: away from the cursor's corner; phones: a slow sway, and towards the last tap for a moment
	local tx, ty, most, high = 0, 0, YAW, PITCH
	if not calm() then
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not PackKit.phone then
			if age > POP then
				local m = UserInputService:GetMouseLocation()
				tx, ty = math.clamp((m.X / vp.X - 0.5) / 0.6, -1, 1), math.clamp((m.Y / vp.Y - 0.5) / 0.6, -1, 1)
			end
		else
			local now = os.clock()
			most, high = SWAY_YAW, SWAY_PITCH
			tx, ty = 0.6 * math.sin(now * 0.9), 0.5 * math.sin(now * 0.7 + 1)
			local near = math.clamp(1.2 - (now - fingerAt) / 1.5, 0, 1)
			if near > 0 then
				local fx, fy = math.clamp((finger.X / vp.X - 0.5) / 0.4, -1, 1), math.clamp((finger.Y / vp.Y - 0.5) / 0.4, -1, 1)
				tx, ty = tx + (fx - tx) * near, ty + (fy - ty) * near
			end
		end
	end
	local k = 1 - math.exp(-dt * 7)
	g.yaw += (tx * most - g.yaw) * k
	g.pitch += (ty * high - g.pitch) * k
	-- and steps back so its near edge stays inside the view (phones: always by the same bit, so it doesn't breathe)
	local tan = math.tan(math.rad(cam.FieldOfView) / 2)
	local wide = tan * vp.X / math.max(1, vp.Y)
	local a, b = math.abs(g.yaw), math.abs(g.pitch)
	if most == SWAY_YAW then
		a, b = SWAY_YAW * 0.8, SWAY_PITCH * 0.8
	end
	if calm() then
		a, b = 0, 0
	end
	local d = if studio and workspace:GetAttribute("GlassShot") == true then 1.2 else DIST -- (screen captures only see it when it is not "always on top": then it must be nearer than the car)
	g.dist = math.max(d, d * (0.95 * wide * math.sin(a) + 0.93 * tan * math.sin(b) + 0.955))
	g.lift = lift * d
	local h = 2 * d * tan * pop
	local size = Vector3.new(h * vp.X / math.max(1, vp.Y), h, 0.05)
	if g.part.Size ~= size then
		g.part.Size = size
	end
	if g.sg.CanvasSize ~= vp then
		g.sg.CanvasSize = vp
	end
	if g.part.Parent ~= cam then
		g.part.Parent = cam
	end
	g.sg.AlwaysOnTop = d == DIST
	g.sg.Brightness = 2 ^ (-0.15 - Lighting.ExposureCompensation)
	poseGlass()
	-- the game behind it goes out of focus
	local want = if dark and not weak() then 0.8 else 0
	g.dof.FocusDistance = d
	if g.dof.FarIntensity ~= want then
		local far = g.dof.FarIntensity + math.sign(want - g.dof.FarIntensity) * dt * 0.8 / 0.35
		g.dof.FarIntensity = if want > 0 then math.min(far, want) else math.max(far, want)
		g.dof.Enabled = g.dof.FarIntensity > 0
	end
end

local function raiseGlass()
	-- (CanQuery: Roblox's manual asks for it, else its buttons may get no taps. The driving camera's ray only sees parts that collide)
	local part = new("Part", { Name = "Glass", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = true, CastShadow = false, Transparency = 1, Size = Vector3.new(16, 9, 0.05), Parent = workspace.CurrentCamera })
	local sg = new("SurfaceGui", {
		Name = "Glass",
		Adornee = part,
		Face = Enum.NormalId.Back,
		AlwaysOnTop = true,
		LightInfluence = 0,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = workspace.CurrentCamera.ViewportSize,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		Parent = me.PlayerGui,
	})
	local dof = new("DepthOfFieldEffect", { Name = "GlassFocus", Enabled = false, FocusDistance = DIST, InFocusRadius = 3, NearIntensity = 0, FarIntensity = 0, Parent = workspace.CurrentCamera })
	glass = { part = part, sg = sg, dof = dof, conns = {}, born = os.clock(), pop = 0, idle = 0, yaw = 0, pitch = 0, dist = DIST, lift = 0 }
	table.insert(glass.conns, RunService.RenderStepped:Connect(stepGlass))
	-- (the driving camera may move after us in the same frame)
	table.insert(glass.conns, workspace.CurrentCamera:GetPropertyChangedSignal("CFrame"):Connect(poseGlass))
end

function PackKit.stage(parent: any, props: { [string]: any }?): any
	local back = new("Frame", { Name = "Screen", BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, Size = UDim2.fromScale(1, 1) })
	for key, v in props or {} do
		back[key] = v
	end
	local host = if parent:IsA("LayerCollector") then parent else parent:FindFirstAncestorWhichIsA("LayerCollector")
	if PackKit.flat or not host or not host:IsA("ScreenGui") or (studio and workspace:GetAttribute("FlatUi") == true) then
		back.Parent = parent
		return back
	end
	if not glass then
		raiseGlass()
	end
	layer += 1
	back.ZIndex = layer
	back.Parent = glass.sg
	table.insert(stages, { back = back, parent = parent, host = host, off = false })
	if studio then
		back:SetAttribute("Of", host.Name) -- (the test kit finds a screen by its gui's name)
	end
	stepGlass(0)
	return back
end
-- a stage out of sight for a while (the crate opening)
function PackKit.hide(back: any, off: boolean)
	for _, st in stages do
		if st.back == back then
			st.off = off
			return
		end
	end
	back.Visible = not off
end

local hopping: { [any]: any } = {} -- what stands on its middle right now -> how it stood before

-- grows from `from` to its size round its middle, after `wait` s
function PackKit.hop(o: any, from: number?, wait: number?)
	if calm() or not o then
		return
	end
	if o.Parent and o.Parent:FindFirstChildWhichIsA("UIGridStyleLayout") then
		return -- (its neighbours would move with it)
	end
	local s = scaleOf(o)
	-- a second hop before the first one ended: first back to how it stood (a message after a message landed half off its place)
	local before = hopping[o]
	if before then
		o.AnchorPoint = before.anchor
		if o.Position == before.mid then
			o.Position = before.home
		end
		hopping[o] = nil
	end
	-- a scale works round the AnchorPoint: the middle, only while it moves
	local anchor, home = o.AnchorPoint, o.Position
	local dx, dy = 0.5 - anchor.X, 0.5 - anchor.Y
	local mid = home
	if dx ~= 0 or dy ~= 0 then
		local z = o.Size
		mid = home + UDim2.new(z.X.Scale * dx, z.X.Offset * dx, z.Y.Scale * dy, z.Y.Offset * dy)
		o.AnchorPoint, o.Position = Vector2.new(0.5, 0.5), mid
	end
	local mine = { anchor = anchor, home = home, mid = mid }
	if mid ~= home then
		hopping[o] = mine
	end
	s.Scale = if wait then 0.001 else from or 0.86
	task.delay(wait or 0, function()
		if not s.Parent then
			hopping[o] = nil
			return
		end
		s.Scale = from or 0.86
		play(s, BACK, { Scale = 1 })
		if mid ~= home then
			task.wait(BACK.Time + 0.03)
			if hopping[o] == mine then
				hopping[o] = nil
				o.AnchorPoint = anchor
				if o.Position == mid then
					o.Position = home
				end
			end
		end
	end)
end

-- the cards of a window that has just opened (or a tab, after PackKit.fresh()) pop in one after the other
local freshAt = -1
local waiting: { any } = {}
function PackKit.fresh()
	freshAt = os.clock()
end
function PackKit.enter(c: any)
	if calm() or os.clock() - freshAt > 0.12 then
		return
	end
	table.insert(waiting, c)
	if #waiting > 1 then
		return
	end
	task.defer(function()
		local list = waiting
		waiting = {}
		for i, o in list do
			if o.Parent and i <= 14 then
				local first = if glass and os.clock() - glass.born < 0.2 then 0.28 else 0.02
				PackKit.hop(o, 0.8, first + 0.04 * math.min(i, 6) + 0.02 * math.max(0, i - 6))
			end
		end
	end)
end

-- a bar fills smoothly
function PackKit.fill(fill: any, share: number, time: number?)
	local goal = UDim2.fromScale(math.clamp(share, 0, 1), 1)
	if calm() then
		fill.Size = goal
	else
		play(fill, TweenInfo.new(time or 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = goal })
	end
end

-- a light runs over the one button to press, every 3 seconds
function PackKit.shine(b: any)
	if calm() or weak() or b:FindFirstChild("Shine") then
		return
	end
	local inset = math.ceil(PackKit.K)
	local f = new("Frame", { Name = "Shine", BackgroundColor3 = PackKit.WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset), ZIndex = b.ZIndex, Parent = b })
	local g = new("UIGradient", {
		Rotation = 18,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = f,
	})
	play(g, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 3), { Offset = Vector2.new(1, 0) })
end

-- coins jump from `from` (what was pressed) to `to` (the money): tick(i) as each one lands
function PackKit.fly(from: any, to: any, tick: ((number) -> ())?)
	if calm() or not (from and to and from.Parent and to.Parent) or to.AbsoluteSize.X < 2 then
		return
	end
	local sg = me.PlayerGui:FindFirstChild("Coins") or new("ScreenGui", { Name = "Coins", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 72, Parent = me.PlayerGui })
	local at = seen(from, from.AbsolutePosition + from.AbsoluteSize / 2)
	-- (the money's words may stand at either end of a wide label)
	local side = if to:IsA("TextLabel") and to.TextXAlignment == Enum.TextXAlignment.Right then 1 elseif to:IsA("TextLabel") and to.TextXAlignment == Enum.TextXAlignment.Left then 0 else 0.5
	local b = if to:IsA("TextLabel") then to.TextBounds.X else 0
	local goal = seen(to, Vector2.new(to.AbsolutePosition.X + side * to.AbsoluteSize.X + (0.5 - side) * b, to.AbsolutePosition.Y + to.AbsoluteSize.Y / 2))
	local d = if PackKit.phone then 20 else 34
	for i = 1, if weak() then 4 else 7 do
		local c = PackKit.icon("coin", d, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(at.X, at.Y), Parent = sg })
		local out = at + Vector2.new(math.random(-46, 46), math.random(-40, 18))
		play(c, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(out.X, out.Y) })
		task.delay(0.16 + i * 0.03, function()
			play(c, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(goal.X, goal.Y) })
			task.wait(0.28)
			c:Destroy()
			if tick then
				tick(i)
			end
		end)
	end
end

-- a picture stands a little in front of its card: it moves against the cursor (phones: a slow sway). by = px
local floats: { [any]: { any } } = {}
local floatConn: RBXScriptConnection? = nil
local rx, ry = 0, 0
local function floatStep(dt: number)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local v, tx, ty = cam.ViewportSize, 0, 0
	if PackKit.phone then
		local t = os.clock()
		tx, ty = 0.45 * math.sin(t * 0.9), 0.35 * math.sin(t * 0.7 + 1)
	else
		local m = UserInputService:GetMouseLocation()
		tx, ty = math.clamp((m.X / v.X - 0.5) * 2.4, -1, 1), math.clamp((m.Y / v.Y - 0.5) * 2.4, -1, 1)
	end
	local k = 1 - math.exp(-dt * 8)
	rx, ry = rx + (tx - rx) * k, ry + (ty - ry) * k
	for o, q in floats do
		if o.Parent == nil then
			floats[o] = nil
		else
			o.Position = q[1] + UDim2.fromOffset(-rx * q[2], -ry * q[2] * 0.7)
		end
	end
	if next(floats) == nil and floatConn then
		floatConn:Disconnect()
		floatConn = nil
	end
end
function PackKit.float(o: any, by: number)
	if calm() or weak() then
		return
	end
	floats[o] = { o.Position, by }
	if not floatConn then
		floatConn = RunService.RenderStepped:Connect(floatStep)
	end
end

-- a window springs in (mover = what slides; none: the window itself). The first one comes up with its glass
function PackKit.pop(win: any, mover: any?)
	PackKit.fresh()
	if calm() then
		return
	end
	if win.icon then
		win.icon.Rotation = -200
		play(win.icon, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.1), { Rotation = TILT })
	end
	if glass and os.clock() - glass.born < 0.1 then
		return
	end
	local m = mover or win.frame
	local home = m.Position
	m.Position = home + UDim2.fromOffset(0, if PackKit.phone then 18 else 34)
	play(m, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = home })
	if not weak() then -- (every word in it is measured again while its scale moves)
		local s = win.scale
		local k = s.Scale
		s.Scale = k * 0.9
		play(s, BACK, { Scale = k })
	end
end

-- big news: a band opens from the middle, the words land on it, it closes by itself. y = its place from the top (0..1)
function PackKit.band(parent: Instance, words: string, small: string?, accent: string?, y: number?, stay: number?): any
	local h = if PackKit.phone then 58 else 118
	local f = PackKit.scaled({ Name = "Band", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y or 0.3), Size = UDim2.fromOffset(if PackKit.phone then 470 else 980, h), ZIndex = 70, Parent = parent })
	local bar = PackKit.piece("bar", nil, { Name = "Bar", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ZIndex = 70, Parent = f })
	PackKit.paint(bar, "bar", nil, accent or "orange")
	local two = small ~= nil and small ~= ""
	local big = PackKit.text(words, h * (if two then 0.46 else 0.56), h * 0.11, { Size = UDim2.fromScale(1, if two then 0.62 else 1), Position = UDim2.fromScale(0, if two then 0.03 else 0), ZIndex = 72, Parent = f })
	local low = if two then PackKit.text(small :: string, h * 0.24, h * 0.07, { Size = UDim2.fromScale(1, 0.34), Position = UDim2.fromScale(0, 0.58), ZIndex = 72, Parent = f }) else nil
	if not calm() then
		bar.Size = UDim2.fromScale(0.2, 1)
		play(bar, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(1, 1) })
		local s = scaleOf(big)
		s.Scale = 1.5
		play(s, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 })
	end
	task.delay(stay or 1.8, function()
		if not f.Parent then
			return
		end
		if not calm() then
			big.Visible = false
			if low then
				low.Visible = false
			end
			play(bar, TweenInfo.new(0.12), { Size = UDim2.fromScale(0, 1) })
			task.wait(0.13)
		end
		f:Destroy()
	end)
	return f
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
	return 66, math.min(w, math.max(280, wide - 390)) -- (tiles to 254, the map from 116 before the right edge)
end

---------------------------------------------------------------------
-- a window: a dark panel, a title bar in its colour over the whole width, the red X in the corner. Returns { frame, page,
-- x, title, icon, bar, scale, w, h, free }: `page` is the room inside (w x h drawing px); in the bar, `frame` is free from
-- x = free to the X (112 / 60 px from the right)
---------------------------------------------------------------------
local WIN = if PackKit.phone
	then { w = 792, h = 352, y = 3, bh = 45, text = 25, side = 14, top = 51, low = 11 }
	else { w = 1400, h = 770, y = 9, bh = 98, text = 52, side = 32, top = 112, low = 28 }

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
	local head = PackKit.HEADS[title] or {}
	local accent = props.Accent or head[1] or "blue"
	PackKit.ACCENT = accent
	PackKit.fresh()
	local win = new("Frame", { Name = "Window", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, math.floor(WIN.y * k)), Size = UDim2.fromOffset(w, h) })
	win:SetAttribute("Accent", accent)
	PackKit.last = win
	local scale = new("UIScale", { Name = "Fit", Scale = k, Parent = win })
	local soft = line * 12.8
	local drop = PackKit.piece("shadow", nil, { Name = "Drop", ImageColor3 = rgb(5, 8, 26), ImageTransparency = 0.1, Position = UDim2.fromOffset(-soft, -soft + line * 2.8), Size = UDim2.new(1, 2 * soft, 1, 2 * soft), ZIndex = 0, Parent = win })
	drop.SliceScale = soft / 50
	PackKit.piece("panel", nil, { Name = "Body", Active = true, Size = UDim2.fromScale(1, 1), Parent = win }) -- (a press on the window stays in it)
	local bar = PackKit.piece("bar", nil, { Name = "Bar", Size = UDim2.new(1, 0, 0, WIN.bh), ZIndex = 2, Parent = win })
	PackKit.paint(bar, "bar", nil, accent)
	if not (calm() or weak()) then
		-- a light that keeps running over the bar
		local clip = new("Frame", { Name = "Light", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(line, line), Size = UDim2.new(1, -2 * line, 1, -2 * line), Parent = bar })
		local lit = PackKit.piece("bands", nil, { ImageTransparency = 0.74, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(-0.15, 0), Size = UDim2.fromOffset(WIN.bh * 1.8, WIN.bh), Parent = clip })
		play(lit, TweenInfo.new(6.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.fromScale(1.15, 0) })
	end
	-- (phones: Roblox's own buttons lie over the corner, so the title starts to the right of them)
	local pad = math.floor(WIN.bh * 0.32)
	if PackKit.phone then
		local cam = workspace.CurrentCamera
		pad = math.max(pad, math.floor((PackKit.freeLeft() - (if cam then cam.ViewportSize.X - w * k else 0) / 2) / k + 4))
	end
	local icon: any = nil
	local kind = props.Icon or head[2]
	if kind and (COLOURED[kind] or ICON[kind]) then
		local d = WIN.bh * (if COLOURED[kind] then 0.84 else 0.62)
		icon = PackKit.icon(kind, d, { AnchorPoint = Vector2.new(0.5, 0.5), Rotation = TILT, Position = UDim2.fromOffset(pad + d * 0.46, WIN.bh * 0.45), ZIndex = 3, Parent = win })
		pad += math.floor(d * 1.08)
	end
	local tw = math.min(math.floor(#title * WIN.text * 0.64 + WIN.bh * 0.3), w - pad - math.floor(WIN.bh * 1.24)) -- (never under the X)
	local word = PackKit.text(title, WIN.text, WIN.text * 0.23, { Name = "Title", TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(pad, 0), Size = UDim2.fromOffset(tw, WIN.bh - math.floor(line * 0.8)), ZIndex = 3, Parent = win })
	PackKit.fitLine(word, function()
		return PackKit.textSize(WIN.text)
	end, 12)
	local side = math.floor(WIN.bh * 0.76)
	-- (the finger's area is bigger than the picture)
	local x = new("ImageButton", { Name = "Close", BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -math.floor(WIN.bh * 0.55), 0, math.floor(WIN.bh * 0.5)), Size = UDim2.fromOffset(math.max(side, 52), math.max(side, 50)), ZIndex = 4, Parent = win })
	PackKit.piece("x", nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(side, side), Parent = x })
	if onClose then
		x.Activated:Connect(onClose)
	end
	local page = new("Frame", { Name = "Page", BackgroundTransparency = 1, Position = UDim2.fromOffset(WIN.side, WIN.top), Size = UDim2.new(1, -2 * WIN.side, 1, -WIN.top - WIN.low), ZIndex = 2, Parent = win })
	for key, v in props do
		if key ~= "Accent" and key ~= "Icon" then
			win[key] = v
		end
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
	return { frame = win, page = page, x = x, title = word, icon = icon, bar = bar, scale = scale, w = w - 2 * WIN.side, h = h - WIN.top - WIN.low, free = pad + tw }
end

-- a screen of its own (Goals, Rewards ...): the driving screen goes dark behind it, the window springs in. As `window`,
-- plus `back`: everything it made (destroy it to close). opts = { Accent = "green", Icon = "house" }
function PackKit.open(parent: Instance, title: string, onClose: () -> (), size: { w: number, h: number }?, opts: { [string]: any }?): any
	local back = PackKit.stage(parent, { ZIndex = 70 })
	local up = glass ~= nil and back.Parent == glass.sg
	local dim = new("Frame", { Name = "Dim", BackgroundColor3 = rgb(5, 8, 20), BackgroundTransparency = 0.5, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = if up then UDim2.fromScale(2 / math.max(0.3, glass.pop), 2 / math.max(0.3, glass.pop)) else UDim2.fromScale(1, 1), ZIndex = 0, Parent = back })
	if up then
		stages[#stages].dim = dim
	end
	-- (a holder moves, not the window: a screen may put its window somewhere else)
	local holder = new("Frame", { Name = "Holder", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = back })
	local props: { [string]: any } = { Parent = holder }
	for key, v in opts or {} do
		props[key] = v
	end
	local win = PackKit.window(props, title, onClose, size)
	win.back, win.dim = back, dim
	PackKit.pop(win, holder)
	if not calm() then
		dim.BackgroundTransparency = 1
		play(dim, TweenInfo.new(0.2), { BackgroundTransparency = 0.5 })
	end
	return win
end

-- an older card in the window: `card` keeps the card's own coordinates (w x h px, its first content at y = top, what stood
-- over that is the window's title and the grey line `sub`), drawn as big as the screen allows
function PackKit.sheet(parent: Instance, title: string, sub: string, w: number, h: number, top: number, onClose: () -> (), opts: { [string]: any }?): any
	local y0 = top - 24
	local up = math.min(if PackKit.phone then 1.06 else 1.7, (WIN.h - WIN.top - 4) / (h - y0))
	local win = PackKit.open(parent, title, onClose, { w = w * up, h = (h - y0) * up + WIN.top + 4 }, opts)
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
		if g:IsA("ScreenGui") and g.Enabled and g.DisplayOrder < 70 then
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
	win.dim:Destroy()
	win.back.Active = false
	win.frame.AnchorPoint = Vector2.new(1, 0.5)
	win.frame.Position = UDim2.new(1, -34, 0.5, 4)
end

-- is a window of the kit on the screen? (messages then get a dark back)
function PackKit.isUp(): boolean
	local win = PackKit.last
	return win ~= nil and win:IsDescendantOf(game:GetService("Players").LocalPlayer)
end
-- the middle of the open window's title bar, px of the whole screen (nil: no window of the kit)
function PackKit.headAt(): Vector2?
	local bar = PackKit.isUp() and PackKit.last:FindFirstChild("Bar")
	return if bar then seen(bar, bar.AbsolutePosition + bar.AbsoluteSize / 2) else nil
end


-- how far down Roblox's own buttons reach at the top left (0 in a console / hidden top bar)
function PackKit.topInset(): number
	local ok, inset = pcall(function()
		return GuiService:GetGuiInset()
	end)
	return if ok and inset then math.max(36, inset.Y) else 36
end

return PackKit
