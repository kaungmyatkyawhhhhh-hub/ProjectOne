-- Paint: the steel look (owner's yes, 24 Dec; calmer since 25 Dec: the colours of our own weight plates, brushed steel, no repeated pattern: Art/UIKit/calm_steel_25dec): brushed steel, a glowing rim, a black foot, a weight plate pressed in behind the
-- picture, a black rubber window, chunky letters. Drawings and numbers: Art/UIKit/gym_steel_24dec. IconMenus draws the new windows with it and
-- IconMenus.Dress dresses every older window with it. ANOTHER LOOK FOR THE WHOLE GAME = CHANGE THE TABLE `LOOK` (and M.Steel under it).
-- It may require only the two configs (Loadline, Theme and Kit reach it while they load).
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared:WaitForChild("Config"):WaitForChild("GlowUI"))
local IconArt = require(Shared.Config:WaitForChild("IconArt"))
local M = {} -- (named M: the pieces read the same as in IconMenus)
local LOOK = {
	Ink = "#06070A", -- every outline, and the block under every plate
	-- THE COLOURS, light, main, deep (owner, 25 Dec: "we need to have like a colorstyle", "Use A": dark steel + gold; Art/UIKit/calm_steel_25dec). Two for everything; the icons bring the rest
	Colors = { Steel = { "#6B7386", "#343A47", "#14171E" }, Gold = { "#F3D25E", "#D79F1C", "#6B4906" }, Green = { "#4FE06A", "#149A3C", "#0A5A25" }, Red = { "#DF5645", "#A8221A", "#4E0E0A" } },
	Rim = "#D9A93A", Ready = "#FFE27A", -- the thin gold line in the edge of steel; the bright one of a thing you can take now
	-- THE STYLE: what a thing means -> its colour. title = the bar of a window, xmas = the bar of a Christmas window (red until the event ends), best = the ONE best thing in a window
	Style = { title = "Gold", xmas = "Red", best = "Gold", money = "Steel", reward = "Steel", train = "Steel", you = "Steel", plain = "Steel", slot = "Steel", go = "Green", bar = "Gold" },
	-- what every window, card, tile and bar means (Paint.Of). A new thing = a new word here, never a colour in its own script
	Things = {
		-- the walking screen
		Store = "money", Muscles = "you", Inventory = "train", Menu = "plain", TopAdvent = "xmas", TopDaily = "reward", Grow = "plain", Slot = "slot", Boost = "slot", Skate = "plain", Me = "best", Row = "plain",
		-- More
		Daily = "reward", Xmas = "reward", Pass = "reward", Top = "reward", Trainers = "you", Genes = "you", Crew = "you", Stats = "you", Poses = "you", Codes = "reward", Sound = "plain", Settings = "plain", ["Free 1K"] = "money", Admin = "plain", Other = "plain",
		-- Daily, Items, Poses
		Day = "reward", LastDay = "best", Streak = "plain", Task = "train", AllTasks = "best", Week = "train", Snack = "train", Bars = "train", Ranks = "you", Picked = "plain", Pose = "you",
		-- Shop (the keys of Config/Monetization; a key that is not here = money)
		VIP = "best", DoubleGains = "train", Pumped = "train", AutoLift = "train", AutoGainsPack = "train", ServerBoost = "train", LiftBoost2x = "train", EndlessStamina = "train", Supp_ElitePreWorkout_1 = "train", VipCoinsPack = "best", TrainerOwned = "you", SuppLink = "train", ShakePack = "train", ExtraTrainer = "you", ExtraTrainer2 = "you",
		DnaToken = "you", DnaTokenPack = "you", DnaTokenPack10 = "you", StarterPack = "reward", PremiumPack = "best", XPass_Premium = "best",
		-- Christmas
		Prize = "reward", CanePack = "money", BigPass = "best", StarPresent = "best", Calendar = "reward", BigDay = "best",
		-- results
		Win = "best", Lose = "plain", Draw = "plain",
	},
	-- colours that tell something: how rare (the rim and the word, on steel), how hard (light, main)
	Rarity = { Common = "#AEB6C8", Rare = "#4AA3FF", Epic = "#C07BFF", Legendary = "#FFD23D" },
	Hard = { Light = { "#52CC70", "#14923E" }, Working = { "#4A8FEA", "#1152B8" }, Heavy = { "#F0A24A", "#CF6A14" }, PR = { "#DF5645", "#A8221A" } },
	Buttons = { green = { "#4FE06A", "#149A3C", "#0A5A25" }, red = { "#FF5A3A", "#E31212", "#980614" }, glass = { "#5A6072", "#2F3440", "#1A1D26" }, white = { "#FFFFFF", "#E8ECF4", "#C2CAD8" },
		off = { "#3C4250", "#262A34", "#181B22" }, gold = { "#F3D25E", "#D79F1C", "#6B4906" } },
	Window = { "#363B49", "#1A1D26" }, Steel = "#8A93A8", -- the window and the thin steel line in it
	Well = { "#08090D", "#14171F" }, -- a dark dip: bars, lists
	Tab = { on = { "#FFFFFF", "#DFE5F1" }, foot = "#AEB8CC", word = "#12151C", off = { "#15171F", "#0A0B10" } },
	-- px of the 844 x 390 drawing. Down = how far the black block comes out under a plate
	Corner = 4, Line = { card = 3.5, window = 4, button = 3, tab = 3 }, Down = { big = 5, small = 3, button = 4, window = 5 },
	Turn = 65, -- (the light comes from the top left)
	Brushed = { tile = 256, card = 0.75, bar = 0.6, button = 0.5 }, Rubber = 190, Edge = { card = 1, dim = 0.33, button = 0.6 }, Light = 0.4, Foot = 0.85,
	Button = { brushed = 0.32, light = 0.6, size = 1.25, foot = 0.64 }, -- the walking screen's buttons: calm behind the icon (no weight plate, a soft white light, faint brushed steel, dark only behind the word)
	Dim = 0.62, DimInk = "#0A0C12", -- done, waiting and the growth card: mixed this much with this
	-- letters: Line = TextSize for letters of 1 px (Montserrat: 1.219), Down = how much lower the word sits than Montserrat did (this font has its empty room under the letters)
	Letters = { Family = "rbxasset://fonts/families/LuckiestGuy.json", Line = 1, Top = 0.268, Middle = 0.155, Edge = 0.085, Least = 12 },
}
-- (26 Dec, switch IconLookA: the calm look on the same metal; its table is in LookA. Off = the file is not even read)
local A = if GlowUI.On("IconLookA") then require(script.Parent:WaitForChild("LookA")) else nil
M.A = A ~= nil
if A then LOOK = A.Look(LOOK :: any) end
M.Look = LOOK
local INK = Color3.fromHex(LOOK.Ink)
M.Ink = INK
-- colours of words and small marks. A plate, card, bar or band never takes one of these: it asks Paint.Of
M.Color = { Red = Color3.fromHex("#FF5A4A"), Blue = Color3.fromHex("#4AA3FF"), Purple = Color3.fromHex("#A878FF"), Gold = Color3.fromHex("#FFC23D"),
	Orange = Color3.fromHex("#FF8A3A"), Green = Color3.fromHex("#3DDC97"), Coin = Color3.fromHex("#FFD84A"), Warm = Color3.fromHex("#FFB35C"), Sky = Color3.fromHex("#8FD0FF"),
	White = Color3.new(1, 1, 1), Quiet = Color3.fromHex("#C3C8D2") }
M.Font = if A then Font.new(LOOK.Letters.Family, (LOOK.Letters :: any).Weight) else Font.new(LOOK.Letters.Family)
M.Caps = if A then A.Caps else function(text: string): string return text end

-- (one counter for the layers: IconMenus hands over Glow.New, so plates and words of a card stay in the order they are made)
local order = 0
local make = function(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class)
	if item:IsA("GuiObject") then
		order += 1
		item.ZIndex, item.BackgroundTransparency, item.BorderSizePixel = order % 30000 + 1, 1, 0
	end
	for key, value in pairs(props) do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
local function New(class: string, props: { [string]: any }, parent: Instance?): any return make(class, props, parent) end
M.New = New
function M.Use(fn) make = fn end

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local function three(t): { Color3 } return { Color3.fromHex(t[1]), Color3.fromHex(t[2]), Color3.fromHex(t[3]) } end
local PLATE = {} -- main colour -> light, main, deep, rim
for name, t in pairs(LOOK.Colors) do
	local c = three(t) :: any
	if name == "Steel" then c.rim = Color3.fromHex(LOOK.Rim) end
	PLATE[c[2]:ToHex()] = c
end
local STEEL = three(LOOK.Colors.Steel)
-- the colour of a thing (LOOK.Things) or of a meaning (LOOK.Style)
function M.Of(thing: string): Color3 return Color3.fromHex(LOOK.Colors[LOOK.Style[LOOK.Things[thing] or thing] or LOOK.Style.plain][2]) end
function M.Knows(thing: string?): boolean return LOOK.Things[thing or ""] ~= nil end
function M.Rare(rarity: string): Color3 return Color3.fromHex(LOOK.Rarity[rarity] or LOOK.Rarity.Common) end
-- a colour that tells something, bright enough for a word or a rim
function M.Tell(color: Color3): Color3
	local h, sat, v = color:ToHSV()
	return Color3.fromHSV(h, math.min(sat, 0.72), math.max(v, 0.95))
end
-- light, main, deep and rim of a colour. A colour that is not one of ours (an aura, how rare a thing is) = a steel plate with a wide rim in it
local function tones(color: Color3, dim: boolean?): any
	local t = PLATE[color:ToHex()] or { STEEL[1], STEEL[2], STEEL[3], rim = M.Tell(color), wide = if A then 1.1 else 1.7 }
	if not dim then return t end
	local ink = Color3.fromHex(LOOK.DimInk)
	return { t[1]:Lerp(ink, LOOK.Dim), t[2]:Lerp(ink, LOOK.Dim), t[3]:Lerp(ink, LOOK.Dim), rim = t.rim, wide = t.wide }
end
-- the fill of a bar: gold in the whole game, green when it is full of something you can take
function M.Fill(go: boolean?): ColorSequence
	local t = tones(M.Of(if go then "go" else "bar"))
	if A and not go then return ColorSequence.new(t[1], t[2]:Lerp(t[3], 0.55)) end -- (look A: deep gold, so a white number on the bar reads)
	return ColorSequence.new(t[1]:Lerp(WHITE, 0.15), t[2])
end
M.Tones = tones
local function seq(...): ColorSequence -- colour, or { at, colour }
	local list, points = { ... }, {}
	for i, c in ipairs(list) do table.insert(points, if type(c) == "table" then ColorSequenceKeypoint.new(c[1], c[2]) else ColorSequenceKeypoint.new((i - 1) / (#list - 1), c)) end
	return ColorSequence.new(points)
end
local function hex(a: string, b: string): ColorSequence return seq(Color3.fromHex(a), Color3.fromHex(b)) end
local function fillOf(t: { Color3 }): ColorSequence return seq(t[1], { 0.42, t[2] }, t[3]) end
-- one of our pictures with 16 empty px round it (so an edge stays smooth when the window tilts), stretched over `parent`: left, top, right, bottom = how far in from its edges
-- flat windows (they never tilt) go without that empty edge: a button that is as wide as its word would count it and grow for ever
local flat = false
function M.Flat(fn: () -> ())
	flat = true
	fn()
	flat = false
end
local function stretch(parent: Instance, name: string, id: string, mid: Rect, k: number, l: number, t: number, r: number, b: number, m: number): ImageLabel
	if flat then
		local side = (if id == IconArt.Shape.rim then 176 else 256) - 32
		return New("ImageLabel", { Name = name, Image = id, ImageRectOffset = Vector2.new(16, 16), ImageRectSize = Vector2.new(side, side), ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(mid.Min.X - 16, mid.Min.Y - 16, mid.Max.X - 16, mid.Max.Y - 16),
			SliceScale = k, Position = UDim2.fromOffset(l, t), Size = UDim2.new(1, -l - r, 1, -t - b) }, parent)
	end
	return New("ImageLabel", { Name = name, Image = id, ScaleType = Enum.ScaleType.Slice, SliceCenter = mid, SliceScale = k, Position = UDim2.fromOffset(l - m, t - m), Size = UDim2.new(1, 2 * m - l - r, 1, 2 * m - t - b) }, parent)
end
-- one plain plate: hard corners = the slab picture (corner 16), round ones = the plate picture (corner 64)
local function plate(parent: Instance, name: string, radius: number, l: number, t: number, r: number, b: number, color: Color3 | ColorSequence, clear: number?, turn: number?): ImageLabel
	local hard = radius <= 8
	local k = radius / (if hard then 16 else 64)
	local item = stretch(parent, name, if hard then IconArt.Shape.slab else IconArt.Shape.plate, if hard then Rect.new(40, 40, 216, 216) else Rect.new(84, 84, 172, 172), k, l, t, r, b, 16 * k)
	item.ImageTransparency = clear or 0
	if typeof(color) == "ColorSequence" then New("UIGradient", { Rotation = turn or 90, Color = color }, item) else item.ImageColor3 = color end
	return item
end
-- the outline (with its block below) and the colour in it. spec: r, line, fill, down, turn
local function box(parent: Instance, spec): ImageLabel
	local r, e = spec.r, spec.line
	plate(parent, "Ink", r, 0, 0, 0, -(spec.down or 0), INK)
	return plate(parent, "Fill", math.max(r - e, 1.5), e, e, e, e, spec.fill, nil, spec.turn)
end
local function tile(parent: Instance, name: string, id: string, size: number, clear: number): ImageLabel
	return New("ImageLabel", { Name = name, Image = id, ImageTransparency = clear, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(size, size), Size = UDim2.fromScale(1, 1) }, parent)
end
-- a plate of steel w x h. look: k (size of its lines), r, line, down, brushed, dim (done or waiting), rim, at = { cx, cy } of the picture on it (nil = no weight plate behind it), foot (true = it gets dark at the bottom), button (true = LOOK.Button)
local function steel(face: Instance, t: any, w: number, h: number, look)
	local k = look.k or 1
	local e = (look.line or LOOK.Line.card) * k
	box(face, { r = look.r or LOOK.Corner * k, line = e, fill = fillOf(t), turn = LOOK.Turn, down = (look.down or 0) * k })
	local inside = New("Frame", { Name = "Inside", ClipsDescendants = true, Position = UDim2.fromOffset(e, e), Size = UDim2.new(1, -2 * e, 1, -2 * e) }, face)
	tile(inside, "Brushed", IconArt.Shape.brushed, LOOK.Brushed.tile * math.clamp(k, 0.7, 1.2), 1 - (look.brushed or (if look.button then LOOK.Button.brushed else LOOK.Brushed.card)) * (if look.dim then 0.5 else 1))
	if look.button then
		New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - LOOK.Button.light, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(w * 0.46 - e, h * 0.4 - e), Size = UDim2.fromOffset(w * LOOK.Button.size, w * LOOK.Button.size) }, inside)
	elseif look.at then
		local cx, cy, big = look.at[1], look.at[2], math.min(w, h)
		local R = big * (if big < 200 then 0.46 else 0.43)
		if cx < w * 0.4 then R = math.min(R, cx + 12) end
		if h < 76 and w > 200 then R = h * 0.46 end
		local mid = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx - e, cy - e) }
		local calm = (LOOK :: any).Calm -- (look A: a soft pool of light behind the picture, no weight plate)
		if calm then
			New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - calm.pool * (if look.dim then 0.4 else 1), AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2 * calm.size, R * 2 * calm.size) }, inside)
		elseif not look.dim then New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - LOOK.Light, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2.9, R * 2.9) }, inside) end
		if not calm then New("ImageLabel", { Name = "Relief", Image = IconArt.Shape.relief, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2, R * 2) }, inside) end
	end
	if look.foot and (h / k >= 76 or look.button) then
		local from = if look.button then LOOK.Button.foot elseif w < h * 1.35 and math.min(w, h) < 170 then 0.56 elseif w > h then 0.62 else 0.6
		local foot = New("Frame", { Name = "Foot", BackgroundColor3 = INK, BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1) }, inside)
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(from, 1), NumberSequenceKeypoint.new(from + 0.3, 1 - LOOK.Foot), NumberSequenceKeypoint.new(1, 1 - LOOK.Foot) }) }, foot)
	end
	local rk = (look.rimK or 0.25) * k * (if look.ready then 2 else t.wide or 1)
	local rim = stretch(face, "Rim", IconArt.Shape.rim, Rect.new(80, 80, 96, 96), rk, e, e, e, e, 16 * rk)
	local quiet = (LOOK :: any).Calm and not look.ready and not look.picked and t.rim and not t.wide and LOOK.Calm.rim or nil -- (look A: a plain card's gold line is dim)
	rim.ImageColor3, rim.ImageTransparency = if look.ready then Color3.fromHex(LOOK.Ready) else t.rim or t[1]:Lerp(WHITE, 0.25), 1 - (if look.dim then LOOK.Edge.dim else look.rim or quiet or LOOK.Edge.card)
end
M.SteelPlate = steel
-- a card in one of the colours
function M.Card(face: Instance, color: Color3, w: number, h: number, look)
	steel(face, tones(color, look.dim), w, h, { k = look.k, r = look.r, dim = look.dim, at = look.at, foot = look.foot ~= false, button = look.button, ready = look.ready, picked = look.picked, down = look.down or (if math.min(w, h) > 90 then LOOK.Down.big else LOOK.Down.small) })
end
-- a button: green, red, glass (quiet), off (does nothing), white, gold
function M.Plate(face: Instance, art: string, h: number)
	face:SetAttribute("Go", if art == "green" then true else nil) -- (Motion looks for the one main button)
	local k = math.clamp(h / 40, 0.55, 1)
	steel(face, three(LOOK.Buttons[art] or LOOK.Buttons.glass), h * 3, h, { k = k, line = LOOK.Line.button, down = LOOK.Down.button, brushed = LOOK.Brushed.button, rim = if art == "off" then 0.3 else LOOK.Edge.button, rimK = 0.15 })
end
-- the thick white cross on the X button: two bars with a dark edge (plates, so it stays smooth when the window tilts)
local function cross(face: Instance)
	for _, p in ipairs({ { 33, 13, INK }, { 26, 6.5, WHITE } }) do
		for _, turn in ipairs({ 45, -45 }) do
			local bar = New("Frame", { Name = "Cross", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(p[1], p[2]), Rotation = turn }, face)
			plate(bar, "Bar", 1.5, 0, 0, 0, 0, p[3])
		end
	end
end
-- the title bar, over the whole width
function M.Band(parent: Instance, color: Color3) steel(parent, tones(color), 728, 56, { line = LOOK.Line.window, down = LOOK.Down.window, brushed = LOOK.Brushed.bar }) end
-- the black rubber window behind everything, a thin steel line in its edge
function M.Window(parent: Instance)
	local e = LOOK.Line.window
	plate(parent, "Ink", LOOK.Corner, 0, 0, 0, -LOOK.Down.window, INK)
	plate(parent, "Steel", 1.5, e, e, e, e, Color3.fromHex(LOOK.Steel))
	plate(parent, "Fill", 1.5, e + 2, e + 2, e + 2, e + 2, hex(LOOK.Window[1], LOOK.Window[2]))
	local rubber = tile(parent, "Rubber", IconArt.Shape.rubber, LOOK.Rubber, if A then (LOOK :: any).Calm.rubber else 0)
	rubber.Position, rubber.Size = UDim2.fromOffset(e + 2, e + 2), UDim2.new(1, -2 * e - 4, 1, -2 * e - 4)
end
-- a tab: the picked one white, the others black
function M.Tab(face: Instance, on: boolean)
	local e, t = LOOK.Line.tab, LOOK.Tab
	plate(face, "Ink", LOOK.Corner, 0, 0, 0, 0, INK)
	plate(face, "Foot", 1.5, e, e, e, e, if on then Color3.fromHex(t.foot) else Color3.fromHex("#4B4F5B"))
	if on then plate(face, "Fill", 1.5, e, e, e, e + 4, hex(t.on[1], t.on[2])) else plate(face, "Fill", 1.5, e + 1.2, e + 1.2, e + 1.2, e + 1.2, hex(t.off[1], t.off[2])) end
end
-- how much smaller than drawn this is shown (a phone: about 0.7)
local function zoom(item: any): number
	local k, at = 1, item.Parent
	while at and not at:IsA("LayerCollector") do
		local scale = at:FindFirstChildOfClass("UIScale")
		if scale then k *= scale.Scale end
		at = at.Parent
	end
	return math.max(k, 0.2)
end
-- Measuring words is slow (each look makes Roblox lay the text out again). So: once, a moment after the last change, only in a screen
-- that is open, and at most 1.5 ms per frame. (24 Dec: measuring on every frame of the opening froze a window for seconds.)
local RunService = game:GetService("RunService")
local asked: { [any]: { at: number, go: () -> () } } = {}
local closed: { [any]: { [any]: () -> () } } = {}
local runs = false
local ask
local function work()
	local start, now, left = os.clock(), os.clock(), false
	for label, job in pairs(asked) do
		if os.clock() - start > 0.0015 then return end
		if job.at > now then left = true continue end
		asked[label] = nil
		local screen = label:FindFirstAncestorWhichIsA("LayerCollector")
		if not screen then continue end
		if screen.Enabled then
			job.go()
		else
			if not closed[screen] then
				closed[screen] = {}
				screen:GetPropertyChangedSignal("Enabled"):Connect(function()
					if not screen.Enabled then return end
					local list = closed[screen]
					closed[screen] = {}
					for item, go in pairs(list) do ask(item, go) end
				end)
				screen.Destroying:Connect(function() closed[screen] = nil end)
			end
			closed[screen][label] = job.go
		end
	end
	if not left and next(asked) == nil then runs = false end
end
ask = function(label, go)
	asked[label] = { at = os.clock() + 0.12, go = go }
	if runs then return end
	runs = true
	task.spawn(function()
		while runs do
			RunService.Heartbeat:Wait()
			work()
		end
	end)
end
-- letters 1 px high -> TextSize. An older label (made for Montserrat, at any time any size) gets the chunky letters: as high as before, in the same place;
-- on a phone bigger if its box has room, and smaller (never cut) if it does not fit
function M.Write(label: any)
	label:SetAttribute("KeepFont", true) -- (Kit's own rules would put the old font back)
	if label.FontFace ~= M.Font then label.FontFace = M.Font end
	if label:GetAttribute("Chunky") then return end
	label:SetAttribute("Chunky", true)
	local times = 0
	label:GetPropertyChangedSignal("FontFace"):Connect(function() -- (a script that puts its old letters back, like the pack windows)
		if label.FontFace == M.Font or times > 20 then return end
		times += 1
		label.FontFace = M.Font
		local stroke = label:GetAttribute("EdgeWatch") and label:FindFirstChild("TextStroke")
		if stroke then stroke.Transparency = 0 end
	end)
	local L = LOOK.Letters :: any
	local PAD = L.Pad or 0.27 -- (LuckiestGuy has its empty room under the letters, Oswald sits in the middle of its line)
	local base, mine = nil, nil -- the size asked for (in these letters), the size it has now
	local pad, top = nil, 0
	local seen, asked = nil, nil -- (asked: the size a script wrote last)
	local own, grown = nil, nil -- (look A: the cap a script gave this word, and the cap it has now)
	if label:IsA("TextLabel") and not label:FindFirstChildWhichIsA("GuiObject") and label.TextYAlignment ~= Enum.TextYAlignment.Bottom then
		pad = label:FindFirstChildOfClass("UIPadding")
		if pad then top = pad.PaddingTop.Offset else pad = New("UIPadding", { Name = "Chunky" }, label) end
	end
	local function set(size: number)
		size = math.floor(size + 0.01) -- (Roblox keeps whole sizes only: 20.5 came back as 20, looked like someone else's change and shrank the word twice)
		mine = size
		if math.abs(label.TextSize - size) > 0.01 then label.TextSize = size end
		if pad then pad.PaddingTop = UDim.new(0, top + math.floor(size * PAD + 0.5)) end
	end
	local function settle()
		if label.Text == "" or label.AbsoluteSize.X < 4 or label.AbsoluteSize.Y < 4 then return end
		local k, auto = zoom(label), label.AutomaticSize
		local wide, high = label.AbsoluteSize.X, label.AbsoluteSize.Y / k
		local key = `{label.Text}|{math.floor(wide)}|{math.floor(high)}|{math.floor(k * 50)}|{base}|{label.TextScaled}`
		if key == seen then return end
		seen = key
		if label.TextScaled then
			local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
			if limit and high <= 18 and k < 0.95 and label:IsA("TextLabel") and auto == Enum.AutomaticSize.None then
				-- (one short line that shrinks to a low box: the box is what made it tiny; from here on it is sized by its width)
				base = math.min(limit.MaxTextSize, high) / 1.219 * L.Line
				limit:Destroy()
				label.TextWrapped = false
				set(base)
				label.TextScaled = false
			else
				if limit and limit.MinTextSize > 8 then limit.MinTextSize = 8 end
				if A and limit then
					-- (these letters are narrow: there is room. And Roblox does not grow a cap with its window: on a phone 426 words stayed small in big boxes)
					if limit.MaxTextSize ~= grown then own = limit.MaxTextSize end
					grown = math.floor(math.max(own, math.min(17, math.floor(high * 0.92))) * math.max(k, 1) + 0.01)
					if limit.MaxTextSize ~= grown then limit.MaxTextSize = grown end
				end
				if pad and auto == Enum.AutomaticSize.None then
					pad.PaddingTop = UDim.new(PAD * 2 / 3, top)
					-- (two lines need all the room)
					if label.TextFits == false or label.TextBounds.Y > label.AbsoluteSize.Y * 0.8 then pad.PaddingTop = UDim.new(PAD * 4 / 27, top) end
				end
				return
			end
		end
		if not mine or not label:IsA("TextLabel") then return end
		local size = math.max(base, math.min(base * 1.85, math.ceil(L.Least / k)))
		if auto == Enum.AutomaticSize.X then
			-- (the word on a button: bigger while the button has room)
			local button = label:FindFirstAncestorWhichIsA("GuiButton")
			if not button or size < mine + 0.4 or label.TextBounds.X < 2 or button.AbsoluteSize.X < 4 then return end
			local other = 0
			for _, item in ipairs(label.Parent:GetChildren()) do if item ~= label and item:IsA("GuiObject") and item.Visible and item.Name ~= "SteelFace" and item.AbsoluteSize.X < button.AbsoluteSize.X * 0.5 then other += item.AbsoluteSize.X + 4 * k end end
			size = math.floor(math.min(size, mine * (button.AbsoluteSize.X - other - 8 * k) / label.TextBounds.X, button.AbsoluteSize.Y / k * (L.ButtonHigh or 0.74)) * 2) / 2
			if size > mine + 0.4 then set(size) end
		elseif auto == Enum.AutomaticSize.None then
			if label.TextTruncate ~= Enum.TextTruncate.None then label.TextTruncate = Enum.TextTruncate.None end
			if not label.TextWrapped then
				size = math.max(math.min(size, math.max(base, high / (L.High or 0.72))), math.min(base, 9 * L.Line))
				local bounds = label.TextBounds.X
				if bounds > 1 then size = math.min(size, mine * (wide + 1) / bounds) end
				if size < 9 * L.Line and base > 9 * L.Line then
					size = 9 * L.Line
					label.TextTruncate = Enum.TextTruncate.AtEnd
				end
				set(math.floor(size * 2) / 2)
			else
				-- (more lines: the biggest of a few sizes that fits)
				local keep = pad and pad.PaddingTop
				for _, try in ipairs({ size, math.max(size - 1, base), base, base * 0.9, base * 0.8, base * 0.7 }) do
					set(math.max(math.floor(try * 2) / 2, math.min(base, 8.5 * L.Line)))
					if label.TextFits ~= false then break end
					-- (one line that only misses the room for its padding is drawn all the same)
					if pad then
						keep = pad.PaddingTop
						pad.PaddingTop = UDim.new(0, 0)
						local ok = label.TextFits ~= false and label.TextBounds.Y < mine * k * 1.6
						pad.PaddingTop = keep
						if ok then break end
					end
				end
			end
		end
	end
	local function fit()
		if label.TextScaled then
			if pad and label.AutomaticSize == Enum.AutomaticSize.None then pad.PaddingTop = UDim.new(PAD * 2 / 3, top) end
			seen, asked = nil, nil
		else
			local size = label.TextSize
			if mine and math.abs(size - mine) < 0.6 then return end
			if mine and size == asked then return set(mine) end -- (25 Dec: the same size again, some scripts write it every 0.2 s: the word keeps the size that fits)
			asked = size
			base = math.max(math.floor(size / 1.219 * L.Line + 0.5), math.min(math.floor(size * L.Line), L.Least))
			set(base)
			seen = nil
		end
		ask(label, settle)
	end
	local function again() ask(label, settle) end
	fit()
	label:GetPropertyChangedSignal("Text"):Connect(again)
	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(again)
	label:GetPropertyChangedSignal("TextSize"):Connect(fit)
	label:GetPropertyChangedSignal("TextScaled"):Connect(fit)
end
M.Seq, M.Hex, M.Plate1, M.Box, M.Cross = seq, hex, plate, box, cross
M.TabWord = Color3.fromHex(LOOK.Tab.word) -- the word on the picked tab
M.OnBar = if A then M.TabWord else WHITE -- a word on the title bar
if A then A.Hands(M, { plate = plate, New = New, WHITE = WHITE }) end
return M
