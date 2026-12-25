-- The new modules and the seven switches, all OFF. Run in Studio (Edit) through MCP execute_luau, first of all. Safe to run again: it writes the modules anew (the switches only once).
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
local MODULES = {
	{ function() return S.Config end, "IconArt", [=[
-- IconArt (after Christmas 2026): every picture of the icon menus, one name = one asset id. Config/IconArt.
-- PACK: icons from the 3D UI pack the owner bought (24 Dec). Loaded by id, never the pack's files or scripts.
-- OWN: drawn by us in the same style (Art/UIKit/icons_24dec/own). "" = not uploaded yet: the game's older picture stands in.
local IconArt = {}
IconArt.Pack = {
	starwings = 100407563910767, bag = 100502433134221, clock = 109263089239848, dumbbell = 121134385003943, gear = 124331924736766,
	sound = 124496008605478, screen = 131389088670356, scroll = 132069584048529, gifts = 132412812403924, star_fire = 137928719725866,
	calendar = 76107714179216, coins = 78190095108772, chest_open = 79466628555036, bolt = 82448039577598, star_blue = 87525393024431,
	book = 88251876852077, wing = 124057758130514, chest_shut = 81851082928770, treadmill = 88613768130850, trophy = 94922324878489, star_purple = 90713783341736,
}
IconArt.Own = {
	basket = "rbxassetid://88678567800678", dumbbell_red = "rbxassetid://118330562502493", -- (25 Dec, owner "Use A": Shop and Body; Art/UIKit/hud_icons_25dec)
	fire = "rbxassetid://100026375807091", shield = "rbxassetid://104063002882105", heart = "rbxassetid://130616747285895", -- (25 Dec, with the three presents and the tick: plain pack objects; Art/UIKit/rework_25dec)
	flame = "rbxassetid://138753147129835", crown = "rbxassetid://106475518441645", whistle = "rbxassetid://79679174655903", gymbag = "rbxassetid://91344395472689", more = "rbxassetid://134464285953310", shaker = "rbxassetid://72630746139893", meal = "rbxassetid://120350631254071", serum = "rbxassetid://139278851957970", beast = "rbxassetid://123949741223280", mix = "rbxassetid://95014890992444", tub = "rbxassetid://109276063687982", pump = "rbxassetid://136886640116018", gains = "rbxassetid://105693003059343",
	gift_red = "rbxassetid://99974029251542", gift_green = "rbxassetid://132910470814027", gift_purple = "rbxassetid://94119058773433", check = "rbxassetid://139900005232766", cane = "rbxassetid://80170013914774", auto = "rbxassetid://135485636846721", skate = "rbxassetid://137445780553201", barbell = "rbxassetid://121403343115264", dna = "rbxassetid://137008641118642", flag = "rbxassetid://121084070089569", trash = "rbxassetid://138511590147155",
}
-- SHAPE: plain patterns of ours for the steel look (Art/UIKit/icons_24dec/own/shape_*.png): two plates, brushed steel (Art/UIKit/calm_steel_25dec), rubber grain, a weight plate pressed in, a line of light
IconArt.Shape = { plate = "rbxassetid://71849075510664", slab = "rbxassetid://136774272377782", brushed = "rbxassetid://105731980167091", rubber = "rbxassetid://98644574422674", relief = "rbxassetid://71779343487157", rim = "rbxassetid://104946949279924" }
-- the older pictures (Config/UI Icon3D, Glyphs) that stand in for an own icon without an id
IconArt.Old = { lock = "lock", basket = "shopping-bag", dumbbell_red = "dumbbell", flame = "flame", crown = "medal", whistle = "clipboard-list", gymbag = "backpack", more = "sparkles", shaker = "cup-soda", meal = "cup-soda", serum = "zap", beast = "flame",
	mix = "zap", tub = "heart-pulse", pump = "zap", gains = "zap", fire = "flame", shield = "medal", heart = "heart-pulse", gift_red = "gift", gift_green = "gift", gift_purple = "gift", check = "check", cane = "gift",
	auto = "timer", skate = "timer", barbell = "dumbbell", dna = "sparkles", flag = "users", trash = "list-checks" }
-- what a thing in the game looks like: item (Config/Boosts id), Store item (key), daily task (type)
IconArt.Item = { Shake = "shaker", GymMeal = "meal", TitanSerum = "serum", MonsterMix = "mix", BeastFormula = "beast", StaminaSupp = "tub",
	ElitePreWorkout = "pump", GainsSupp = "gains", Creatine = "tub", BcaaRecovery = "tub", WheyIsolate = "gains", MassGainer = "gains" }
IconArt.Store = { VIP = "crown", DoubleGains = "star_blue", DoubleCoins = "coins", AutoLift = "dumbbell", Pumped = "flame", AutoGainsPack = "star_blue", VipCoinsPack = "crown",
	CoinsSmall = "coins", CoinsMedium = "coins", CoinsLarge = "coins", CoinsHuge = "coins", StarterPack = "gifts", PremiumPack = "coins", ShakePack = "shaker", ServerBoost = "sound", EndlessStamina = "bolt", LiftBoost2x = "star_blue", Supp_ElitePreWorkout_1 = "pump",
	DnaToken = "dna", DnaTokenPack = "dna", DnaTokenPack10 = "dna", ExtraTrainer = "whistle", ExtraTrainer2 = "whistle", AuraPack = "star_fire", AuraRollsLink = "star_fire",
	SuppLink = "gymbag", XPass_Premium = "starwings", HolidayPass = "cane" }
IconArt.Task = { reps = "dumbbell", groupReps = "dumbbell", groups = "barbell", cardio = "treadmill", spots = "whistle", posing = "screen", armWins = "trophy", chores = "trash",
	prs = "star_blue", liftLb = "barbell" }
-- the walking screen's buttons; the window a button opens has the same picture in its title bar (Walk, More, Items, GlowStore and Dress all read this)
IconArt.Button = { Shop = "basket", Body = "dumbbell_red", Items = "chest_open", More = "book" }
function IconArt.Get(name: string): string?
	local id = IconArt.Pack[name]
	if id then return "rbxassetid://" .. id end
	local own = IconArt.Own[name]
	if own and own ~= "" then return own end
	local UI = require(script.Parent.UI)
	local old = IconArt.Old[name]
	return old and (UI.Icon3D[old] or UI.Glyphs[old]) or nil
end
return IconArt
]=] },
	{ function() return S.UI end, "IconMenus", [=[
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
		Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = M.Color.White, ImageTransparency = 0.35 })
		plate(face, "Ring", 7 * k, -4 * k, -4 * k, -4 * k, -(4 + down) * k, M.Color.White)
	end
	if look.ready and not look.picked then Glow.Piece(face, "halo", 0.8 * k, { ImageColor3 = Color3.fromHex(Paint.Look.Ready), ImageTransparency = 0.4 }) end
	local at = look.at
	if at == nil and not look.bare then at = { w * 0.5, h * 0.38 } end
	Paint.Card(face, color, w, h, { k = k, r = look.r, dim = look.calm, ready = look.ready, at = at or nil, foot = not look.bare, down = down, button = look.walk })
end
-- a layer under what an older script drew in `parent`
function M.Under(parent: Instance, z: number?): Frame return New("Frame", { Name = "Skin", Size = UDim2.fromScale(1, 1), ZIndex = z or 0 }, parent) end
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
	plate(track, "Ink", r, 0, 0, 0, 0, INK)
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
function M.Hint(stage: Instance, text: string, from: number)
	local x = math.max(508, from + 4)
	if not M.Skin() then return M.Text(stage, text, 16, x, 20, 774 - x, M.Color.Warm) end
	x = from + 6
	return M.Text(stage, text, 14, x, 10, 780 - x, M.Color.White, nil, { TextWrapped = true, Size = UDim2.fromOffset(780 - x, 38) })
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
	if art and art ~= "" then p.Image = if string.find(art, "rbx", 1, true) then art else IconArt.Get(art) or "" end
	for key, value in pairs(props or {}) do p[key] = value end
	local icon = New("ImageLabel", p, parent)
	if s >= 40 and p.Name ~= "TitleIcon" and M.Skin() then Motion.Float(icon, math.min(s / 20, 5)) end -- (stands a little in front of its card)
	return icon
end
-- (on bright cards: numbers yellow, light blue and light green words white)
local SKINWORD = { ffd84a = Color3.fromHex("#FFE14F"), ffb35c = Color3.fromHex("#FFD35C"), ["8fd0ff"] = Color3.new(1, 1, 1), ["7dffb0"] = Color3.new(1, 1, 1), c3c8d2 = Color3.fromHex("#DFE4EE") }
-- (the letters start at y, like the drawing; a long text shrinks)
function M.Text(parent: Instance, text: string, size: number, x: number, y: number, w: number, color: Color3?, align: Enum.TextXAlignment?, props: { [string]: any }?): TextLabel
	local p: { [string]: any } = { TextColor3 = color or M.Color.White, TextXAlignment = align or CENTER, TextStrokeColor3 = INK, TextStrokeTransparency = 0.35 }
	for key, value in pairs(props or {}) do p[key] = value end
	if not M.Skin() then return Glow.Text(parent, text, size, x, y - size * 0.085, w, p) end
	-- (the chunky letters: as high as the old ones and in the same place, their font has its empty room below)
	local edge = p.TextStrokeTransparency < 1
	p.TextColor3 = SKINWORD[string.lower(p.TextColor3:ToHex())] or p.TextColor3
	p.TextStrokeTransparency = 1
	p.FontFace = p.FontFace or Paint.Font
	local middle = (p.Size ~= nil and p.TextYAlignment ~= Enum.TextYAlignment.Top) or (p.AnchorPoint ~= nil and p.AnchorPoint.Y == 0.5)
	local lower = UDim2.fromOffset(0, size * (if middle then LETTERS.Middle else LETTERS.Top))
	p.Position = (p.Position or UDim2.fromOffset(x, y - size * 0.085)) + lower
	local label = Glow.Text(parent, text, size * LETTERS.Line / 1.219, x, y, w, p)
	if edge then
		M.Edge(label, size)
		if size >= 26 then M.Deep(label, size) end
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
	paint(tile, color, size, size, { k = size / 72, r = 7 * size / 72 })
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
		if not label:FindFirstChild("Lower") then New("UIPadding", { Name = "Lower", PaddingTop = UDim.new(0, 4) }, label) end -- (this font has its empty room below)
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
local function wordOf(text: string): number return WORD[text] or #text * 0.6 end
-- a tab is as wide as its word: 4 px stay free on both sides
local function tabWidth(text: string, small: boolean?): number return if small then math.max(68, wordOf(text) * 14 + 19) else 53 + wordOf(text) * 15.5 end
-- the steel look: the rubber window behind everything, one title bar in the window's colour over the whole width; the title, the tabs, what you have (coins) and X lie in it
-- spec as in M.Window, and: color = what its bar means (Paint.Of), title unless said, have() -> "251K" (yours, beside the tabs)
local function steelTop(stage: Frame, screen, k: number, left: number, spec, api)
	local edge = spec.from or 10
	Paint.Window(New("Frame", { Name = "Window", Position = UDim2.fromOffset(edge, 34), Size = UDim2.fromOffset(836 - edge, 351) }, stage))
	-- (Roblox's own buttons are top left: on a phone the bar starts after them, and gives room to the tabs: no room for the word = the picture alone)
	local x = math.max(if screen.phone then math.max(108, (screen.barLeft - left) / k + 6) else 108, spec.from or 0)
	local last = if spec.have then 698 elseif spec.small then 680 elseif spec.hint then 640 else 776
	local tabs = spec.tabs or {}
	local wide, first = -3, x + 196
	for _, tab in ipairs(tabs) do wide += tabWidth(tab.text, spec.small) + 3 end
	local thin = 1
	if #tabs > 0 then
		first = math.max(x + 70, math.min(first, last - wide))
		thin = math.min(1, (last - first) / wide)
	end
	local room = first - x - 74
	Paint.Band(New("Frame", { Name = "Band", Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(836 - x, 56) }, stage), Paint.Of(spec.color or "title"))
	M.Icon(stage, spec.art, x + 4, -2, 58, { Name = "TitleIcon", Rotation = -6 }):SetAttribute("Lean", -6)
	if room >= 56 then M.Text(stage, spec.title, 36, x + 65, 9, room, nil, LEFT, { Name = "Title" }) end
	local on, tx = spec.tabs and spec.tab(), first
	for _, tab in ipairs(tabs) do
		local id = tab.id
		local tw = tabWidth(tab.text, spec.small) * thin
		local y, th = if spec.small then 3 else 7, if spec.small then 49 else 41
		local _, face = M.Tap(stage, spec.tabName and id or "Tab" .. id, tx, y, tw, th, function() api.click() spec.pick(id) end)
		Paint.Tab(face, on == id)
		local color1, clear = if on == id then Paint.TabWord else nil, { TextStrokeTransparency = if on == id then 1 else 0.35 }
		if spec.small then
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
		M.Icon(stage, "coins", tx + 1, 12, 32)
		api.have = M.Text(stage, spec.have(), 18, tx + 32, 20, 778 - tx - 32, if M.Skin() then M.Color.White else M.Color.Coin, LEFT, { Name = "Amount" })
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
			if not clear then Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) }) end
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
]=] },
	{ function() return S.UI.IconMenus end, "Calm", [=[
-- IconMenus.Calm (25 Dec 2026, owner's yes on the drawing walking_screen/1_before_after): the calm WALKING screen. Off switch: Config.GlowUI.Switch.IconCalm.
-- One slim bar on the top row (your face, how far to the next growth, your height), one BOOSTS button with a number (a tap opens the list), Coach Dex as one line that
-- goes away by itself. The old scripts keep every rule and every number; on a machine (Calm.Walking() = false) they get their own cards back, so lifting looks as before.
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local player = Players.LocalPlayer
local Calm = {}
local on = GlowUI.On("IconCalm") and GlowUI.On("IconWalk") and GlowUI.On("IconSkin")
local changed = Instance.new("BindableEvent")
Calm.Changed = changed.Event -- (you sat down / got up)
Calm.Tile, Calm.Gap = 45, 7 -- a left button on a phone: px on the glass, and the room under it in the menu's own units
function Calm.On(): boolean return on end
function Calm.Walking(): boolean return on and player:GetAttribute("OnMachine") ~= true and player:GetAttribute("LiftHud") ~= true end
if not on then
	function Calm.Away() return false end
	function Calm.Boosts() end
	return Calm
end

local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local BAR_H, BAR_W, LEAST, EDGE, GAP = 44, 236, 156, 10, 8
local playerGui = player:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder, gui.Enabled = "CalmBar", false, true, 5, false
gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- which card of the right column waits while you walk: the growth card (it is the bar now) and everything that is also in MORE. A result toast still comes
function Calm.Away(card: GuiObject): boolean
	return Calm.Walking() and card.Name ~= "PosingToast"
end

------------------------------------------------------------------------ the slim bar
local strip, home, words = nil, nil, nil
local holder = Glow.New("Frame", { Name = "Bar", Size = UDim2.fromOffset(BAR_W, BAR_H) }, gui)
local face, faceKey, live = nil, "", nil
local function height(): string
	local data = require(Shared.ClientData).Get()
	if not data then return "" end
	local G = require(Shared.Config.GrowthSpurts)
	return G.FormatHeight(G.LiveHeight(data), true)
end
local function draw(w: number, ready: boolean)
	local key = w .. tostring(ready)
	if key == faceKey then return end
	faceKey = key
	if face then face:Destroy() end
	face = Glow.New("Frame", { Name = "CalmFace", Size = UDim2.fromOffset(w, BAR_H), Visible = Calm.Walking() }, strip) -- (ready while lifting: the old card stays)
	M.Tile(face, M.Of("Grow"), w, BAR_H, { k = 0.62, bare = true })
	local round = Glow.New("ImageLabel", { Name = "You", Image = Glow.Art.pill, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(34, 34) }, face)
	local you = Glow.New("ImageLabel", { Name = "Face", Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150", BackgroundColor3 = Color3.fromHex("#20242E"), BackgroundTransparency = 0, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4) }, round)
	Glow.New("UICorner", { CornerRadius = UDim.new(1, 0) }, you)
	local tall = 50 -- (room for the height at the right)
	local bw = w - 44 - tall - 8
	local _, set = M.Bar(face, ready, 43, 12, bw, 20)
	local over = Glow.New("Frame", { Name = "Words", Position = UDim2.fromOffset(43, 0), Size = UDim2.fromOffset(bw, BAR_H) }, face)
	local word = M.Text(over, "", 14, 8, 14, bw - 16, nil, if ready then Enum.TextXAlignment.Center else LEFT, { Name = "Word" })
	local pct = M.Text(over, "", 15, 8, 14, bw - 15, M.Color.Coin, RIGHT, { Name = "Pct" })
	local feet = M.Text(face, "", 16, w - tall - 6, 14, tall, Color3.fromHex("#9FD8FF"), RIGHT, { Name = "Height" })
	live = { wide = bw, thin = bw < 90, word = word, pct = pct, feet = feet, set = set }
end
local function said(): string return string.upper(words.title.Text) end -- (the kit writes TAP TO GROW as Tap To Grow)
local function isReady(): boolean return words ~= nil and (said() == "TAP TO GROW" or said() == "ALTER NOW") end
-- what to train next ("Tap to train legs", "Needs LEGS, CHEST"): the words that send a child from the full muscle to the next machine
local function nextUp(): string?
	local say = string.lower(words.needs.Text)
	local name = string.match(say, "train (%a+)$") or string.match(say, "^needs (%a+)")
	return name and "Train " .. name
end
-- before the first growth: "Tap to train legs" is a step, not a hint. The bar pulses, and the line under it stays until the bar is tapped
local asked, askedAt, tapped, saying, pulse = nil, 0, nil, false, nil
local function step(ready: boolean)
	local data = require(Shared.ClientData).Get()
	local name = not ready and Calm.Walking() and data and (data.growthSpurts or 0) == 0 and string.match(string.lower(words.needs.Text), "^tap to train (%a+)$") or nil
	if name ~= asked then asked, askedAt, tapped = name, os.clock(), nil end
	local wants = name ~= nil and tapped ~= name
	if wants ~= (pulse ~= nil) then
		local scale = holder:FindFirstChildOfClass("UIScale") or Glow.New("UIScale", {}, holder)
		if pulse then pulse:Cancel() pulse, scale.Scale = nil, 1 else
			pulse = game:GetService("TweenService"):Create(scale, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.03 })
			if not require(script.Parent.Parent.Theme).ReducedMotion() then pulse:Play() end
		end
	end
	-- (5 s later: the tutorial's own line stands there first)
	if wants and not saying and os.clock() - askedAt > 5 then saying = true Calm.Line("Tap the bar to train " .. string.upper(name) .. "!", math.huge)
	elseif saying and not wants then saying = false Calm.Line("", 0) end
end
local function write()
	if not (strip and words and live) then return end
	local text, ready = said(), isReady()
	local todo = if ready or text == "HALL OF FAME" or live.thin then nil else nextUp()
	local long = todo ~= nil and #todo * 8 + 50 > live.wide -- (no room for both: the bar itself shows how far)
	live.word.Text = if todo then todo elseif ready then (if live.thin then "Grow!" else "Tap to grow!") elseif live.thin then "" elseif text == "HALL OF FAME" then "Fame" else "Grow"
	live.pct.Text = if ready or long then "" else words.pct.Text
	live.feet.Text = height()
	step(ready)
	live.set(if ready then 1 else (tonumber((string.gsub(words.pct.Text, "%D", ""))) or 0) / 100)
end
-- Walk.Strip hands over the growth card's button (its tap, its rules and its words stay ProgressClient's)
function Calm.Strip(button: GuiObject, card: GuiObject, title: TextLabel, pct: TextLabel, needs: TextLabel)
	strip, home, words = button, button.Parent, { title = title, pct = pct, card = card, needs = needs }
	for _, label in ipairs({ title, pct, needs }) do label:GetPropertyChangedSignal("Text"):Connect(function() draw(holder.Size.X.Offset, isReady()) write() end) end
	;(button :: any).Activated:Connect(function() tapped = asked end)
	draw(BAR_W, isReady())
	write()
	changed:Fire()
end
local function seat()
	if not strip then return end
	local walk = Calm.Walking()
	words.card.Visible = not walk
	if face then face.Visible = walk end
	strip:SetAttribute("CalmAway", walk or nil)
	if walk then
		strip.AnchorPoint, strip.Position, strip.Size, strip.Parent = Vector2.zero, UDim2.new(), UDim2.fromScale(1, 1), holder
	else
		strip.AnchorPoint, strip.Position, strip.Size, strip.Parent = Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromOffset(268, 78), home
	end
end

------------------------------------------------------------------------ BOOSTS: one button, the list under it
local BW, BH, ROW_W, ROW_H = 54, 44, 176, 32
local boost = Glow.New("TextButton", { Name = "Boosts", Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(BW, BH), Visible = false }, gui)
M.Tile(Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1) }, boost), M.Of("Boost"), BW, BH, { k = 0.62, bare = true })
M.Icon(boost, "bolt", 3, 1, 27)
local count = M.Text(boost, "", 19, 28, 5, 21, M.Color.Coin, nil, { Name = "Count" })
M.Text(boost, "Boosts", 12, 0, 28, BW, nil, nil, { Name = "Word" })
Glow.Press(boost)
local list = Glow.New("Frame", { Name = "List", Size = UDim2.fromOffset(ROW_W, 0), Visible = false }, gui)
local rowsKey, rowCount, closeAt = "", 0, 0
function Calm.Boosts(rows)
	rows = rows or {}
	rowCount = #rows
	local key = ""
	for _, r in ipairs(rows) do key ..= r.art .. r.word .. r.value .. (r.time or "") .. "|" end
	if key == rowsKey then return end
	rowsKey = key
	count.Text = tostring(#rows)
	list:ClearAllChildren()
	for i, r in ipairs(rows) do
		local row = Glow.New("Frame", { Name = "Row", Position = UDim2.fromOffset(0, (i - 1) * (ROW_H + 5)), Size = UDim2.fromOffset(ROW_W, ROW_H) }, list)
		M.Tile(M.Under(row), M.Of("Boost"), ROW_W, ROW_H, { k = 0.62, bare = true })
		M.Icon(row, r.art, 4, 1, 30)
		M.Text(row, r.word .. (if r.time then "  " .. r.time else ""), 14, 40, 8, 86, nil, LEFT)
		M.Text(row, r.value, 15, ROW_W - 62, 8, 54, M.Color.Coin, RIGHT)
	end
end
boost.Activated:Connect(function()
	pcall(function() require(Shared.Audio).PlayUI("Click") end)
	list.Visible = not list.Visible
	closeAt = os.clock() + 6
end)

------------------------------------------------------------------------ Coach Dex in one line
Calm.Words = { Emotes = "Poses are open! Tap More.", Crew = "Crews are open! Tap More.", Genetics = "Genes are open! Tap More.", Trainers = "Trainers are open! Tap More.", Inventory = "Items are open! Tap Items.",
	SpurtReady = "You can grow! Tap the bar.", SpurtReadyAgain = "You can grow! Tap the bar.", Auras = "Your first aura! Tap Items." }
local lineGui = Instance.new("ScreenGui")
lineGui.Name, lineGui.ResetOnSpawn, lineGui.IgnoreGuiInset, lineGui.DisplayOrder = "CalmLine", false, true, 24
lineGui.ScreenInsets, lineGui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
lineGui.Parent = playerGui
local line, lineToken, rowBottom = nil, 0, 58
function Calm.Line(text: string, seconds: number?)
	lineToken += 1
	local mine = lineToken
	if line then line:Destroy() end
	if text == "" then line = nil return end
	local wide = math.ceil(game:GetService("TextService"):GetTextSize(text, 15, Enum.Font.GothamBold, Vector2.new(9999, 99)).X * 1.12) + 56
	line = Glow.New("Frame", { Name = "Line", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, rowBottom + 10), Size = UDim2.fromOffset(wide, 34) }, lineGui)
	M.Tile(M.Under(line), M.Of("Boost"), wide, 34, { k = 0.62, bare = true })
	M.Icon(line, "whistle", 6, 0, 33)
	M.Text(line, text, 15, 44, 9, wide - 50, nil, LEFT)
	local this = line
	local _, count = string.gsub(text, "%S+", "")
	task.spawn(function()
		local left = seconds or math.max(4, count * 0.7) -- (time to read it; a window over it stops the clock)
		while left > 0 and mine == lineToken do left -= task.wait(0.1) * (if lineGui.Enabled then 1 else 0) end
		if mine == lineToken and this.Parent then this:Destroy() end
	end)
end

------------------------------------------------------------------------ where they stand: right of the coins, left of the calendar
local function place()
	local rc, board = playerGui:FindFirstChild("RightColumn"), playerGui:FindFirstChild("Leaderboard")
	local show = Calm.Walking() and rc ~= nil and rc.Enabled and player:GetAttribute("WindowOpen") ~= true and player:GetAttribute("MenuTilted") ~= true and not (board and board.Enabled)
	if gui.Enabled ~= show then gui.Enabled = show end
	lineGui.Enabled = show
	if not show then list.Visible = false return end
	local origin, screen = gui.AbsolutePosition, gui.AbsoluteSize
	local pills = playerGui:FindFirstChild("TopbarStandard")
	pills = pills and pills:FindFirstChild("Holders")
	pills = pills and pills:FindFirstChild("Left")
	local from, top, tall = EDGE, 6, 44
	for _, c in ipairs(if pills then pills:GetChildren() else {}) do
		if c:IsA("GuiObject") and c.Visible and c.AbsoluteSize.X > 0 and c.AbsoluteSize.X < 260 and c:FindFirstChild("IconButton", true) then
			local x1 = c.AbsolutePosition.X + c.AbsoluteSize.X - origin.X
			if x1 < screen.X and x1 > from then from, top, tall = x1, c.AbsolutePosition.Y - origin.Y, c.AbsoluteSize.Y end
		end
	end
	local test = game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestPhoneSize")
	local to = (if typeof(test) == "Vector2" then math.min(test.X, screen.X) else screen.X) - EDGE
	local tiles = playerGui:FindFirstChild("TopTiles")
	local row = tiles and tiles.Enabled and tiles:FindFirstChild("Row")
	for _, t in ipairs(if row and row.Visible then row:GetChildren() else {}) do
		if t:IsA("GuiObject") and t.Visible and t.AbsoluteSize.X > 10 then to = math.min(to, t.AbsolutePosition.X - origin.X - GAP) end
	end
	boost.Visible = rowCount > 0
	if rowCount > 0 then
		boost.Position = UDim2.fromOffset(to - BW, top + (tall - BH) / 2)
		list.Position = UDim2.fromOffset(to - ROW_W, top + tall + 8)
		to -= BW + GAP
	elseif list.Visible then
		list.Visible = false
	end
	if list.Visible and os.clock() > closeAt then list.Visible = false end
	local room = to - from - GAP
	local data = require(Shared.ClientData).Get()
	local under = room < (if data and (data.growthSpurts or 0) == 0 then 200 else LEAST) -- (before the first growth the bar must have room for "Train legs")
	-- (a very narrow screen: the bar goes under the row)
	local w = if under then 200 else math.min(BAR_W, room // 4 * 4)
	rowBottom = top + tall + (if under then BAR_H + 6 else 0)
	if line then line.Position = UDim2.new(0.5, 0, 0, rowBottom + 10) end
	holder.Position = UDim2.fromOffset(if under then from - w else from + GAP, if under then top + tall + 6 else top + (tall - BAR_H) / 2)
	holder.Size = UDim2.fromOffset(w, BAR_H)
	if strip then draw(w, isReady()) write() end
end
local was = nil
task.spawn(function()
	while gui.Parent do
		if Calm.Walking() ~= was then was = Calm.Walking() seat() changed:Fire() end
		local ok, err = pcall(place)
		if not ok and not Calm.Told then Calm.Told = true warn("[Calm] " .. tostring(err)) end
		task.wait(0.15)
	end
end)
changed.Event:Connect(seat)
return Calm
]=] },
	{ function() return S.UI.IconMenus end, "Daily", [=[
-- IconMenus.Daily: the login gifts and today's tasks. DailyClient keeps every rule; a button here sends what the old button sent.
local M = require(script.Parent)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Daily = {}

-- "Clean up 10 trash or puddles" -> "Clean 10 trash": the same task in the fewest words
function Daily.Short(text: string): string
	for _, p in ipairs({ { "^Do ", "" }, { "(%d+) reps on (%a+) machines", "%1 %2 reps" }, { "^Clean up ", "Clean " }, { " or puddles", "" },
		{ " different muscle groups", " muscles" }, { " on the treadmill", "" }, { " total$", "" }, { "^Set a new PR$", "Lift a new best" } }) do text = string.gsub(text, p[1], p[2]) end
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end
-- "850.5K / 1.2M LB" is too long to read on a phone: then the share
function Daily.Count(progress: string, share: number): string
	local text = string.gsub(progress, " LB$", "")
	return if #text > 11 then math.floor(share * 100) .. "%" else text
end
-- ctx: modal, close, tab(), pickTab(id), days() -> { { coins, dna, item } x7 }, state() -> day, claimed, streak() -> number, trainer() -> name, picture; short(n), left() -> "8h 45m",
--      claimLogin(); tasks() -> { { text, type, state "go"/"claim"/"done", share, progress, coins, item } }, claim(i), go(i), bonus() -> { coins, dna, done, ready, taken }, claimBonus(),
--      week() -> nil / { done, share, text }, reroll() -> { show, picking, free }, pickReroll()
function Daily.Start(ctx)
	local function gifts(stage, api)
		local days, today, claimed = ctx.days(), ctx.state()
		M.Hint(stage, "Miss 2 days: back to day 1!", api.tabsEnd)
		-- the big card: today's gift; once taken, tomorrow's
		local show = if claimed then today % 7 + 1 else today
		local gift = days[show]
		local card = M.Card(stage, "Today", 24, 66, 206, 308, M.Of("Day"), not claimed, nil, { calm = claimed, ready = not claimed })
		M.Text(card, if claimed then "Tomorrow" else "Today", 28, 6, 12, 194)
		if show == 7 then
			local _, picture = ctx.trainer()
			M.Icon(card, if picture ~= "" then picture else "whistle", 28, 42, 150)
		elseif gift.item then
			M.Icon(card, "coins", 6, 84, 100)
			M.Icon(card, gift.item, 78, 48, 124)
			if gift.dna > 0 then M.Icon(card, "dna", 8, 44, 62) end
		elseif gift.dna > 0 then
			M.Icon(card, "coins", 6, 84, 100)
			M.Icon(card, "dna", 78, 48, 124)
		else
			M.Icon(card, "coins", 28, 42, 150)
		end
		M.Text(card, ctx.short(gift.coins), 42, 6, 190, 194, C.Coin)
		if claimed then M.Button(card, "Wait", "off", ctx.left(), 24, 14, 246, 178, 50)
		else M.Button(card, "Main", "green", "Get!", 30, 14, 246, 178, 50, function() api.once("login", ctx.claimLogin) end) end
		-- the other days of the week, day 7 big; then how long you have been coming
		local n = 0
		for day = 1, 6 do
			if day ~= show and n < 5 then
				local x, y = 244 + n % 3 * 126, 66 + n // 3 * 157
				n += 1
				local got = day < today or (day == today and claimed)
				local d = days[day]
				local extra = d.item or (if d.dna > 0 then "dna" else nil)
				local c = M.Card(stage, "Day" .. day, x, y, 116, 150, M.Of("Day"), nil, nil, { calm = got })
				M.Text(c, tostring(day), 24, 10, 9, 60, nil, LEFT)
				local clear = { ImageTransparency = if got then 0.45 else 0 }
				if extra then
					M.Icon(c, "coins", 2, 46, 64, clear)
					M.Icon(c, extra, 40, 18, 74, clear)
					if d.item and d.dna > 0 then M.Icon(c, "dna", 28, 6, 36, clear) end
				else M.Icon(c, "coins", 18, 28, 80, clear) end
				if got then M.Icon(c, "check", 34, 44, 48) end
				M.Text(c, ctx.short(d.coins), 24, 4, 116, 108, C.Coin)
			end
		end
		local streak = M.Card(stage, "Streak", 496, 223, 116, 150, M.Of("Streak"))
		local s = ctx.streak()
		if M.Skin() then M.Text(streak, tostring(s), 62, 11, 22, 94) else M.Text(streak, tostring(s), 62, 4, 22, 108) end
		M.Text(streak, if s == 1 then "day" else "days", 22, 4, 88, 108)
		M.Text(streak, "in a row", 18, 4, 116, 108, C.Coin)
		local name, picture = ctx.trainer()
		if show == 7 then -- (day 7 is the big card today: its place shows day 6)
			local six = M.Card(stage, "Day6", 622, 66, 206, 308, M.Of("Day"), nil, nil, { calm = true })
			M.Text(six, "6", 38, 12, 10, 60, nil, LEFT)
			M.Icon(six, "coins", 28, 62, 150, { ImageTransparency = 0.45 })
			M.Icon(six, "check", 58, 92, 90)
			M.Text(six, ctx.short(days[6].coins), 42, 8, 234, 190, C.Coin)
			return
		end
		local last = M.Card(stage, "Day7", 622, 66, 206, 308, M.Of("LastDay"), not (today == 7 and claimed), nil, { calm = today == 7 and claimed })
		M.Text(last, "7", 38, 12, 10, 60, nil, LEFT)
		if M.Skin() and #name > 11 then -- (a long name: two lines, clear of the card's sides)
			M.Icon(last, if picture ~= "" then picture else "whistle", 32, 28, 142)
			M.Text(last, name, 21, 18, 172, 170, nil, nil, { TextWrapped = true, Size = UDim2.fromOffset(170, 52) })
		else
			M.Icon(last, if picture ~= "" then picture else "whistle", 23, 34, 160)
			M.Text(last, name, 25, 14, 192, 178, if M.Skin() then nil else C.Coin)
		end
		M.Icon(last, "coins", 42, 224, 58)
		M.Text(last, ctx.short(days[7].coins), 34, 102, 240, 92, C.Coin, LEFT)
		if today == 7 and claimed then M.Icon(last, "check", 58, 64, 90) end
	end
	local asked = false -- (you tapped Get: the big band comes when the server says yes)
	local function workout(stage, api)
		M.Hint(stage, "New in " .. ctx.left(), api.tabsEnd)
		local re = ctx.reroll()
		for i, task in ipairs(ctx.tasks()) do
			local y = 66 + (i - 1) * 78
			local ready, done = task.state == "claim", task.state == "done"
			local card = M.Card(stage, if ready and not stage:FindFirstChild("Main") then "Main" else "Task" .. i, 24, y, 560, 72, M.Of("Task"), ready, if done then nil else function()
				if ready then api.once("task" .. i, function() ctx.claim(i) end) else
					api.click()
					ctx.go(i)
				end
				api.refresh()
			end, { calm = done, ready = ready, at = { 40, 35 } })
			local clear = { ImageTransparency = if done then 0.5 else 0 }
			M.Icon(card, task.art, 8, 3, 64, clear)
			M.Text(card, Daily.Short(task.text), 21, 84, 11, 306, if done then C.Quiet else nil, LEFT)
			local _, set = M.Bar(card, ready, 84, 41, 212, 19)
			set(if done or ready then 1 else task.share)
			if ready and M.Skin() then M.Go(card, "Get!", 22, 304, 30, 92, 34)
			elseif ready or done then
				M.Text(card, if ready then "Get!" else "Done!", 25, 304, 36, 88, if ready then Color3.fromHex("#7DFFB0") else C.Quiet)
			else
				M.Text(card, if re.picking then "Swap?" else Daily.Count(task.progress, task.share), 18, 304, 41, 92, if re.picking then C.Warm else nil)
			end
			M.Icon(card, "coins", 404, 12, 46, clear)
			M.Text(card, ctx.short(task.coins), 21, 450, 26, 50, C.Coin, LEFT)
			if task.item then M.Icon(card, task.item, 498, 9, 54, clear) end
		end
		local bonus = ctx.bonus()
		if asked and bonus.taken then
			asked = false
			if M.Skin() then require(script.Parent.Motion).Band("All done!", M.Of("best")) end
		end
		local card = M.Card(stage, if bonus.ready then "Main" else "Bonus", 598, 66, 230, 194, M.Of("AllTasks"), bonus.ready or not bonus.taken, if bonus.ready then function() api.once("bonus", function() asked = true ctx.claimBonus() end) end else nil, { calm = bonus.taken, ready = bonus.ready })
		M.Text(card, "Do all " .. bonus.of .. "!", 25, 8, 10, 214)
		M.Icon(card, "coins", 18, 42, 82)
		if bonus.dna > 0 then
			M.Icon(card, "dna", 126, 42, 82)
			M.Text(card, "x" .. bonus.dna, 28, 118, 130, 100, Color3.fromHex("#FF9AC0"))
		end
		M.Text(card, ctx.short(bonus.coins), 28, 8, 130, 100, C.Coin)
		if bonus.ready and M.Skin() then M.Go(card, "Get!", 24, 14, 150, 202, 34)
		elseif bonus.ready then M.Text(card, "Get!", 27, 8, 158, 214, Color3.fromHex("#7DFFB0"))
		else M.Text(card, if bonus.taken then "Done!" else bonus.done .. " / " .. bonus.of, 19, 8, 165, 214) end
		local week = ctx.week()
		if week then
			local face = M.Card(stage, "Week", 598, 268, 230, 46, M.Of("Week"), nil, nil, { at = false, calm = week.done })
			M.Icon(face, "trophy", 6, 2, 40)
			M.Text(face, if week.done then "Week goal: done!" else week.text, 17, 50, if week.done then 15 else 7, 162, nil, LEFT)
			if not week.done then
				local _, set = M.Bar(face, false, 50, 29, 168, 10)
				set(week.share)
			end
		end
		if re.show then
			M.Button(stage, "NewTasks", if re.free or re.picking then "green" else "off", if re.picking then "Tap a task" elseif re.free then "New task: free" else "New task: " .. ctx.left(), 21, 598, 322, 230, 50, function()
				api.click()
				ctx.pickReroll()
				api.refresh()
			end)
		end
	end
	local api
	api = M.Window(ctx.modal, { name = "Daily", title = "Daily", art = "gifts", hint = true, tabs = { { id = "Rewards", text = "Gifts", art = "coins" }, { id = "Daily", text = "Workout", art = "dumbbell" } },
		tab = ctx.tab, pick = function(id)
			ctx.pickTab(id)
			api.refresh()
		end, close = ctx.close, key = ctx.key,
		draw = function(stage, a) if ctx.tab() == "Rewards" then gifts(stage, a) else workout(stage, a) end end })
	return api
end
return Daily
]=] },
	{ function() return S.UI.IconMenus end, "Dress", [=[
-- IconMenus.Dress (24 Dec): the steel look on EVERY older window at once: rubber window, a title bar in its colour over the whole width, white / black tabs, red X, green
-- buttons, slate steel cards, chunky white words. Loadline, Theme and Kit call it at their very end, only with the switch IconRest.
-- It wraps the shared look functions (like GlowSkin did for look E): a window script changes nothing: same names, same clicks, same prices.
-- It may require only Paint (Kit -> Theme -> Loadline would be a circle). Paint holds the look: its table LOOK has every colour, fill, corner, line and the font.
local Paint = require(script.Parent:WaitForChild("Paint"))
local Shared = script.Parent.Parent.Parent
local IconArt = require(Shared:WaitForChild("Config"):WaitForChild("IconArt"))
local New, hex = Paint.New, Paint.Hex
local WHITE, INK, C = Color3.new(1, 1, 1), Paint.Ink, Paint.Color
local LOOK, LETTERS = Paint.Look, Paint.Font
local PLAIN = Paint.Tones(Paint.Of("plain")) -- (cards of older windows)
local CARD, WELL, WINDOW = ColorSequence.new(PLAIN[2], PLAIN[3]), hex(LOOK.Well[1], LOOK.Well[2]), hex(LOOK.Window[1], LOOK.Window[2])
local Dress = {}

-- a window's picture: the same as its card in More (Config/IconArt names), and what its bar means when it is not just a title (Paint.Of)
Dress.Look = {
	Christmas = { "calendar", "xmas" }, XmasPass = { "starwings", "xmas" }, Ranks = { "trophy" }, Trainers = { "whistle" }, Crew = { "flag" },
	Emotes = { "screen" }, Codes = { "scroll" }, Settings = { "gear" }, LikeReward = { "coins" }, MusclesScreen = { IconArt.Button.Body },
	ArmLadder = { "trophy" }, AuraRoll = { "star_fire" }, PumpShop = { "barbell" }, MealShop = { "shaker" }, SpurtNeeds = { "dumbbell" },
	Road = { "star_blue" }, StarTrack = { "star_blue" }, StarterPack = { "gifts" }, Profile = { "star_blue" }, Updates = { "scroll" },
	WinterLifts = { "cane", "xmas" }, GiftPicker = { "gifts" }, DumbbellPicker = { "dumbbell" }, LaunchInfo = { "crown" }, DailyQuests = { "gifts" },
	Inventory = { IconArt.Button.Items }, Store = { IconArt.Button.Shop }, AdminPanel = { "gear" },
}

------------------------------------------------------------------ writing: "CHRISTMAS PASS" -> "Christmas Pass" (short names stay: EXP, VIP, 2x)
local KEEP = { EXP = true, VIP = true, DNA = true, PR = true, LB = true, XP = true, OK = true, NPC = true, HP = true, UTC = true, PC = true, AFK = true, GYM = true, ARC = true, GS = true, ID = true, KG = true, RGB = true, BMI = true }
function Dress.Write(text: string): string
	if not string.find(text, "%u%u") then return text end
	local out = {}
	for tag, rest in string.gmatch("<>" .. text, "(<[^>]*>)([^<]*)") do -- (rich text: the marks stay as they are)
		table.insert(out, tag == "<>" and "" or tag)
		table.insert(out, (string.gsub(rest, "[%a']+", function(word)
			if #word < 2 or KEEP[word] or word ~= string.upper(word) then return word end
			return string.sub(word, 1, 1) .. string.lower(string.sub(word, 2))
		end)))
	end
	return table.concat(out)
end
-- (a player's name, a crew's tag and what somebody types stay as they are)
local OWN = { Tag = true, Player = true, PlayerName = true, UserName = true, Username = true, DisplayName = true, CrewName = true, CrewTag = true, Owner = true, Member = true }
local function write(label)
	if label:IsA("TextBox") or label:GetAttribute("Written") or OWN[label.Name] or label:GetAttribute("OwnWords") then return end
	label:SetAttribute("Written", true)
	local function fix()
		local nice = string.gsub(Dress.Write(label.Text), "#8E8B92", "#DFE4EE") -- (grey words on a gold card could not be read)
		nice = string.gsub(nice, "^Not [Ll]ifted [Yy]et$", "None yet") -- (Ranks: it ran into the lift's name)
		if label:FindFirstAncestor("MealShop") then nice = string.gsub(nice, "(%d) min", "%1\u{A0}min") end -- ("5 min" stays on one line)
		if nice ~= label.Text then label.Text = nice end
	end
	fix()
	label:GetPropertyChangedSignal("Text"):Connect(fix)
end

------------------------------------------------------------------ helpers
-- a frame's size in its own units (every UIScale above it taken out)
local function ownSize(frame: GuiObject): Vector2
	local k = 1
	local p: Instance? = frame
	while p and not p:IsA("LayerCollector") do
		local s = p:FindFirstChildOfClass("UIScale")
		if s then k *= s.Scale end
		p = p.Parent
	end
	return frame.AbsoluteSize / math.max(k, 0.01)
end
-- (the plates live in a Folder when the frame lays out its children)
local function homeOf(frame: GuiObject): Instance
	if frame:FindFirstChildWhichIsA("UIListLayout") or frame:FindFirstChildWhichIsA("UIGridLayout") then
		return frame:FindFirstChild("LoadlineLayers") or New("Folder", { Name = "LoadlineLayers" }, frame)
	end
	return frame
end
-- a button as wide as its words: Roblox also counts our plates and lets it grow for ever, so the width is worked out here from the words alone
local function hug(button: GuiObject)
	if button.AutomaticSize ~= Enum.AutomaticSize.X or button:GetAttribute("Hug") then return end
	button:SetAttribute("Hug", true)
	button.AutomaticSize = Enum.AutomaticSize.None
	local list = button:FindFirstChildOfClass("UIListLayout")
	local function fit()
		local k = if button.AbsoluteSize.X > 0 then button.AbsoluteSize.X / math.max(ownSize(button).X, 0.01) else 1
		local w = 0
		if list then w = list.AbsoluteContentSize.X / k else
			for _, item in ipairs(button:GetChildren()) do if item:IsA("TextLabel") and item.Visible then w = math.max(w, item.TextBounds.X / k) end end
		end
		if w <= 0 then return end
		local pad = button:FindFirstChildOfClass("UIPadding")
		if pad then w += pad.PaddingLeft.Offset + pad.PaddingRight.Offset end
		w = math.ceil(w - 0.05)
		local more = button.Size.X.Offset - w
		if more < -0.5 or more > 6 then button.Size = UDim2.new(0, w, button.Size.Y.Scale, button.Size.Y.Offset) end -- (25 Dec: a few px too wide is fine; shrinking by 1 to 5 px made the word and the button chase each other for ever)
	end
	local LayoutStep = require(script.Parent.Parent.Layout)
	local function later() LayoutStep.Dirty(fit) end -- (25 Dec: never write a size inside a size event)
	if list then list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(later) end
	local function watch(item) if item:IsA("TextLabel") then item:GetPropertyChangedSignal("TextBounds"):Connect(later) end end
	for _, item in ipairs(button:GetChildren()) do watch(item) end
	button.ChildAdded:Connect(function(item) watch(item) task.defer(fit) end)
	button:GetPropertyChangedSignal("Size"):Connect(later)
	button:GetPropertyChangedSignal("AutomaticSize"):Connect(function() if button.AutomaticSize ~= Enum.AutomaticSize.None then button.AutomaticSize = Enum.AutomaticSize.None end end)
	task.defer(fit)
end
-- a card as high as what is in it, for the same reason (25 Dec: the cards on the right became a panel down to the bottom of the screen)
local function stand(frame: GuiObject)
	if frame.AutomaticSize ~= Enum.AutomaticSize.Y or frame:GetAttribute("Stand") then return end
	local list, held = nil, false
	local function fit()
		if not list or list.Parent ~= frame then return end
		local k = if frame.AbsoluteSize.X > 0 then frame.AbsoluteSize.X / math.max(ownSize(frame).X, 0.01) else 1
		local h = list.AbsoluteContentSize.Y / k
		if h <= 0 then return end
		local pad = frame:FindFirstChildOfClass("UIPadding")
		if pad then h += pad.PaddingTop.Offset + pad.PaddingBottom.Offset end
		h = math.ceil(h)
		if math.abs(frame.Size.Y.Offset - h) > 0.5 then frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, h) end
	end
	local function take() -- (its list may come after its plate; a card without a list keeps its own way)
		if held then return end
		list = frame:FindFirstChildOfClass("UIListLayout")
		if not list then return end
		held = true
		frame:SetAttribute("Stand", true)
		frame.AutomaticSize = Enum.AutomaticSize.None
		list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
		frame:GetPropertyChangedSignal("Size"):Connect(fit)
		frame:GetPropertyChangedSignal("AutomaticSize"):Connect(function() if frame.AutomaticSize ~= Enum.AutomaticSize.None then frame.AutomaticSize = Enum.AutomaticSize.None end end)
		fit()
		task.defer(fit)
	end
	take()
	if not held then frame.ChildAdded:Connect(function() task.defer(take) end) end
end
-- the room for the plates: always the whole frame, whatever its padding is
local function room(home: Instance, frame: GuiObject, name: string, step: number): Frame
	local old = home:FindFirstChild(name)
	if old then old:Destroy() end
	local item = New("Frame", { Name = name, Size = UDim2.fromScale(1, 1) }, home)
	item:SetAttribute("KeepLook", true)
	local function place()
		local gui = frame:FindFirstAncestorWhichIsA("LayerCollector")
		local all = gui and (gui :: any).ZIndexBehavior == Enum.ZIndexBehavior.Global
		item.ZIndex = if all then frame.ZIndex else -step
		if all then for _, d in ipairs(item:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = frame.ZIndex end end end
	end
	place()
	item.AncestryChanged:Connect(place)
	item.DescendantAdded:Connect(function() if item.ZIndex >= 0 then place() end end) -- (the few windows that count layers over the whole screen)
	return item
end
local function unpad(item: GuiObject, l: number, r: number, t: number, b: number)
	item.Position = UDim2.fromOffset(-l, -t)
	item.Size = UDim2.new(1, l + r, 1, t + b)
end
local function hush(frame: Instance, names: { string })
	for _, name in ipairs(names) do
		local old = frame:FindFirstChild(name)
		if old and old:IsA("GuiObject") then old.Visible = false end
	end
end
local function edge(label: TextLabel, size: number, clear: number?)
	local stroke = label:FindFirstChild("TextStroke")
	if not (stroke and stroke:IsA("UIStroke")) then stroke = New("UIStroke", { Name = "TextStroke" }, label) end
	if not label:GetAttribute("EdgeWatch") then
		label:SetAttribute("EdgeWatch", true)
		-- (the word on the picked tab is dark: a dark edge would make it a blob)
		label:GetPropertyChangedSignal("TextColor3"):Connect(function() stroke.Enabled = label.TextColor3 ~= Paint.TabWord end)
	end
	stroke.Enabled, stroke.Color, stroke.Thickness, stroke.Transparency, stroke.LineJoinMode = label.TextColor3 ~= Paint.TabWord, INK, math.clamp(size * 0.08, 1, 2.6), clear or 0, Enum.LineJoinMode.Round
end

------------------------------------------------------------------ buttons
-- art = a name in LOOK.Buttons, "tabOn" or "tab"
local KIND = {
	primary = { art = "green", text = WHITE, stroke = INK }, danger = { art = "red", text = WHITE, stroke = INK }, close = { art = "red", text = WHITE, stroke = INK },
	ember = { art = "gold", text = WHITE, stroke = INK }, tabOn = { art = "tabOn", text = Paint.TabWord }, tab = { art = "tab", text = WHITE, stroke = INK },
	secondary = { art = "glass", text = WHITE, stroke = INK }, disabled = { art = "off", text = Color3.fromHex("#C3CAD8"), stroke = INK },
}
Dress.Kinds = KIND
local function paintButton(face: Instance, art: string, h: number)
	face:ClearAllChildren()
	Paint.Flat(function() if art == "tabOn" or art == "tab" then Paint.Tab(face, art == "tabOn") else Paint.Plate(face, art, h) end end)
end

function Dress.Loadline(L)
	local LC = L.Colors
	for key, h in pairs({ Carbon = "#12151D", Graphite = "#262C39", Raised = "#343C4D", Seam = "#0B0D12", Chalk = "#FFFFFF", Ash = "#DFE4EE", Ember = "#FF8A3A", Brass = "#FFE14F",
		Green = "#3DDC97", Hover = "#465067", Selected = "#465067", Deep = "#0B0D12", Steel = "#465067", Steel2 = "#A9B3C6", Blue = "#4AA3FF", Violet = "#A878FF", Boss = "#FF5A4A",
		EmberLight = "#FFB35C", EmberDeep = "#B4551A", EmberText = "#14161A" }) do LC[key] = Color3.fromHex(h) end
	LC.Text, LC.Muted, LC.Dim, LC.Gold, LC.Red, LC.Track, LC.Edge = LC.Chalk, LC.Ash, Color3.fromHex("#A9B3C6"), LC.Brass, C.Red, LC.Carbon, LC.Seam
	L.Fonts.Title, L.Fonts.Heading, L.Fonts.Value, L.Fonts.Label, L.Fonts.Body = LETTERS, LETTERS, LETTERS, LETTERS, LETTERS

	local oldText = L.Text
	function L.Text(props, kind)
		local label = oldText(props, kind)
		Paint.Write(label)
		return label
	end
	-- a surface: window (dark), card (slate, dark edge), well (a dark dip)
	function L.Skin(frame, tone, _clipped)
		tone = tone or "panel"
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("UIGradient") or child:IsA("UIStroke") or child:IsA("UICorner") or string.find(child.Name, "^Loadline") and child.Name ~= "LoadlineLayers" then child:Destroy() end
		end
		if frame:IsA("ImageLabel") or frame:IsA("ImageButton") then frame.Image = "" end
		frame.BorderSizePixel, frame.BackgroundColor3, frame.BackgroundTransparency = 0, WHITE, 0
		local well, major = tone == "well", tone == "window" or tone == "panel"
		local face = frame
		if frame:IsA("CanvasGroup") then -- (a gradient on a CanvasGroup darkens the words inside it too: the colour goes on its own layer)
			frame.BackgroundTransparency = 1
			face = room(homeOf(frame), frame, "Colour", 6)
			local pad = frame:FindFirstChildOfClass("UIPadding")
			if pad then unpad(face, pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset) end
			face.BackgroundColor3, face.BackgroundTransparency = WHITE, 0
			New("UICorner", { CornerRadius = UDim.new(0, LOOK.Corner) }, face)
		end
		New("UIGradient", { Name = "LoadlineFace", Rotation = if major or well then 90 else LOOK.Turn, Color = if well then WELL elseif major then WINDOW else CARD }, face)
		New("UIStroke", { Name = "LoadlineSeam", Color = INK, Thickness = if well then 2 else 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
		New("UICorner", { Name = "LoadlineCorner", CornerRadius = UDim.new(0, LOOK.Corner) }, frame)
		frame:SetAttribute("Loadline", tone)
		if not well and not major then Dress.Steel(frame) end
		return frame
	end
	-- the plate of a HUD card or a window
	function L.HudPlate(frame, _plain)
		if frame:GetAttribute("GlowPlate") then return end
		frame.BackgroundTransparency = 1
		local home = homeOf(frame)
		for _, child in ipairs(frame:GetChildren()) do if child:IsA("UIStroke") then child.Enabled = false end end
		hush(home, { "LoadlineFill", "LoadlineEdge", "LoadlineLit" })
		hush(frame, { "LoadlineFill", "LoadlineEdge", "LoadlineLit" })
		if frame:GetAttribute("HudPlate") then return end
		frame:SetAttribute("HudPlate", true)
		stand(frame)
		local face = room(home, frame, "HudPlateFace", 6)
		local drawn = nil
		local function fit()
			local size = ownSize(frame)
			local h = math.min(size.X, size.Y)
			if h <= 0 then return end
			local big = h > 150
			local pad = frame:FindFirstChildOfClass("UIPadding")
			if pad then unpad(face, pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset) end
			if drawn == big and (big or math.abs((face:GetAttribute("H") or 0) - h) < h * 0.15) then return end
			drawn = big
			face:SetAttribute("H", h)
			face:ClearAllChildren()
			if big then Paint.Flat(function() Paint.Window(face) end) else
				local k = math.clamp(h / 60, 0.5, 1)
				Paint.Flat(function() Paint.Card(face, Paint.Of("plain"), size.X, h, { k = k, foot = false }) end)
			end
			if big and frame:GetAttribute("BandTop") then unpad(face, 0, 0, -frame:GetAttribute("BandTop"), 0) end
		end
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		frame:GetAttributeChangedSignal("BandTop"):Connect(function() drawn = nil fit() end)
		fit()
	end

	local state = setmetatable({}, { __mode = "k" })
	function L.Finish(button, kind, home)
		kind = button:GetAttribute("GlowKind") or kind
		local spec = KIND[kind] or KIND.secondary
		home = home or button
		for _, parent in ipairs({ home, button }) do
			for _, name in ipairs({ "BtnFace", "BtnRim", "BtnLip", "BtnSheen", "BtnOutline", "BtnShine" }) do
				local old = parent:FindFirstChild(name)
				if old then old:Destroy() end
			end
		end
		local face = room(home, button, "BtnFace", 6)
		local pad = button:FindFirstChildOfClass("UIPadding")
		if pad and button:GetAttribute("FinishPadT") == nil then
			button:SetAttribute("FinishPadT", pad.PaddingTop.Offset)
			button:SetAttribute("FinishPadB", pad.PaddingBottom.Offset)
		end
		local drawn = 0
		local function refit(dy: number)
			local l, r, t, b = 0, 0, 0, 0
			local size = ownSize(button)
			local h = math.min(size.X, size.Y)
			if h <= 0 then h = 36 end
			if pad then
				-- (the words sit in the middle of the face, a bit above its lip)
				local spare = (button:GetAttribute("FinishPadT") or 0) + (button:GetAttribute("FinishPadB") or 0)
				l, r, t = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, math.floor(spare / 2)
				b = spare - t
				pad.PaddingTop, pad.PaddingBottom = UDim.new(0, t - 1 + dy), UDim.new(0, b + 1 - dy)
				t, b = t - 1 + dy, b + 1 - dy
			end
			if size.X > 0 and l + r > size.X then l, r = size.X / 2, size.X / 2 end -- (a slider's knob is narrower than its own padding)
			unpad(face, l, r, t, b)
			if math.abs(drawn - h) > 2 then
				drawn = h
				paintButton(face, spec.art, h)
			end
		end
		refit(0)
		state[button] = { refit = refit, face = face, kind = kind }
		button:SetAttribute("FinishKind", kind)
		if not button:GetAttribute("FinishWired") then
			button:SetAttribute("FinishWired", true)
			local function press(on: boolean)
				local st = state[button]
				if not st or st.kind == "disabled" or not st.face.Parent then return end
				st.refit(if on then 1 else 0)
				local dark = st.face:FindFirstChild("Down")
				if on and not dark then Paint.Flat(function() dark = Paint.Plate1(st.face, "Down", LOOK.Corner, 0, 0, 0, 0, INK, 0.8) end) end
				if dark then dark.Visible = on end
			end
			if button:IsA("GuiButton") then
				button.InputBegan:Connect(function(input)
					local t = input.UserInputType
					if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then press(true) end
				end)
				button.InputEnded:Connect(function() press(false) end)
			end
			-- (under the mouse: a white edge, like in the new windows)
			local function over(on: boolean)
				local st = state[button]
				if not st or st.kind == "disabled" or not st.face.Parent then return end
				local light = st.face:FindFirstChild("Over")
				if on and not light then
					light = New("ImageLabel", { Name = "Over", Image = IconArt.Shape.rim, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = 0.15, ImageTransparency = 0.25, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), ZIndex = 30000 }, st.face)
				end
				if light then light.Visible = on end
			end
			button.MouseEnter:Connect(function() over(game:GetService("UserInputService").MouseEnabled) end)
			button.MouseLeave:Connect(function()
				press(false)
				over(false)
			end)
			local LayoutStep = require(script.Parent.Parent.Layout)
			local function resized() local st = state[button] if st and st.face.Parent then st.refit(0) end end
			button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() LayoutStep.Dirty(resized) end) -- (25 Dec: as above)
			button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
				if button.BackgroundTransparency < 1 then button.BackgroundTransparency = 1 end
			end)
		end
		button.BackgroundTransparency = 1
		hug(button)
		return spec
	end
	local oldWords = L.FinishWords
	function L.FinishWords(label, spec)
		oldWords(label, spec)
		Paint.Write(label)
		if spec.stroke then edge(label, label.TextSize) else
			local stroke = label:FindFirstChild("TextStroke")
			if stroke then stroke.Enabled = false end
		end
	end
	function L.Close(props)
		props = props or {}
		props.Size = props.Size or UDim2.fromOffset(38, 38)
		props.Text, props.BackgroundTransparency, props.AutoButtonColor = "", 1, false
		props.FontFace, props.TextSize, props.TextColor3 = nil, nil, nil
		local parent = props.Parent
		props.Parent = nil
		local button = New("TextButton", props, parent)
		button:SetAttribute("GlowKind", "close")
		L.Finish(button, "close")
		Dress.Cross(button)
		return button
	end
	function L.TabPin(_row) return function() end end
	local oldTabs = L.Tabs
	function L.Tabs(list, onSelect, props)
		local row, setActive = oldTabs(list, onSelect, props)
		for _, button in ipairs(row:GetChildren()) do
			local label = button:IsA("TextButton") and button:FindFirstChild("Label")
			if label then
				for _, child in ipairs(button:GetChildren()) do if child:IsA("UIStroke") then child:Destroy() end end
				local was = nil
				local function paint()
					local on = button.BackgroundColor3 == LC.Chalk
					if on ~= was then
						was = on
						L.FinishWords(label, L.Finish(button, if on then "tabOn" else "tab"))
					end
					local want = if on then Paint.TabWord else WHITE
					if label.TextColor3 ~= want then label.TextColor3 = want end
				end
				button:GetPropertyChangedSignal("BackgroundColor3"):Connect(paint)
				label:GetPropertyChangedSignal("TextColor3"):Connect(paint)
				paint()
			end
		end
		return row, setActive
	end
	local oldBar = L.Bar
	function L.Bar(props, color, _segments)
		local track, set = oldBar(props, color or C.Orange, 0)
		Dress.Track(track)
		return track, set
	end
	-- picked: a white ring, like the picked card in Items
	function L.Select(frame, on: boolean)
		local seam = frame:FindFirstChild("LoadlineSeam")
		if seam then seam.Color, seam.Transparency, seam.Thickness = if on then WHITE else INK, 0, if on then 4 else 3 end
		local strip = frame:FindFirstChild("SelectStrip")
		if strip then strip:Destroy() end
	end
	function L.Well(props, color)
		props = props or {}
		props.ClipsDescendants = true
		local well = L.Panel(props, "well")
		New("ImageLabel", { Name = "PlateRing", Image = require(Shared.Config.GlowUI).Art.soft, ImageColor3 = color or LC.Ash, ImageTransparency = if color then 0.45 else 0.85,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.25, 1.25), ZIndex = well.ZIndex }, well)
		return well
	end
	-- "worn": the green check of Items, no tape
	function L.Tape(parent, _text: string, z)
		return New("ImageLabel", { Name = "Tape", Image = IconArt.Get("check") or "", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(26, 26),
			ZIndex = z or parent.ZIndex + 4 }, parent)
	end
	function L.TapeSlap(_tape, onContact) if onContact then onContact() end end
	function L.ChalkPuff() end
	L.Knurl = nil
	local oldStrip = L.Strip
	function L.Strip(parent, props)
		local strip = oldStrip(parent, props)
		strip.Visible = false -- (a thin coloured bar at a card's side: the old look)
		return strip
	end
	local oldModal = L.SkinModal
	function L.SkinModal(modal, tabs, onTab)
		local setActive = oldModal(modal, tabs, onTab)
		if modal.panel then Dress.Window(modal) end
		return setActive
	end
end
-- brushed steel and a line of light on an older card (its own frame keeps the colour)
function Dress.Steel(frame: GuiObject)
	local home = homeOf(frame)
	if home:FindFirstChild("SteelFace") then return end
	stand(frame) -- (the Updates cards were all 404 high: the plate counted itself)
	local face = room(home, frame, "SteelFace", 5)
	local pad = frame:FindFirstChildOfClass("UIPadding")
	if pad then unpad(face, pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset) end
	New("ImageLabel", { Name = "Brushed", Image = IconArt.Shape.brushed, ImageTransparency = 1 - LOOK.Brushed.card * 0.6, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(LOOK.Brushed.tile, LOOK.Brushed.tile), Size = UDim2.fromScale(1, 1) }, face)
	New("ImageLabel", { Name = "Rim", Image = IconArt.Shape.rim, ImageColor3 = PLAIN.rim or PLAIN[1], ImageTransparency = 0.35, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = 0.18, Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 1, 6) }, face)
end
-- a bar: a black track with a black edge, hard corners
function Dress.Track(track: GuiObject)
	track.BackgroundColor3, track.BackgroundTransparency = Color3.fromHex(LOOK.Well[1]), 0
	for _, item in ipairs({ track, track:FindFirstChild("Fill") }) do
		local corner = item:FindFirstChildOfClass("UICorner") or New("UICorner", {}, item)
		corner.CornerRadius = UDim.new(0, 3)
	end
	local stroke = track:FindFirstChildOfClass("UIStroke") or New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
	stroke.Color, stroke.Transparency, stroke.Thickness = INK, 0, 2
	-- (one colour for every bar; green stays green: you can take it, red stays red: danger)
	local fill = track:FindFirstChild("Fill")
	local light = fill and fill:FindFirstChildOfClass("UIGradient")
	if not light then return end
	local own
	local function tint()
		if light.Color == own then return end
		local h, sat = light.Color.Keypoints[1].Value:ToHSV()
		if sat > 0.5 and (h < 0.03 or h > 0.95) then own = light.Color return end -- (red = danger)
		light.Color = Paint.Fill(sat > 0.25 and h > 0.3 and h < 0.45)
		own = light.Color
	end
	tint()
	light:GetPropertyChangedSignal("Color"):Connect(tint)
end
-- a stop of Road or Star Track: locked = a dimmer card and a lock in its corner
local OPEN = { You = true, Reached = true, Earned = true, Open = true, Next = true }
function Dress.Lock(tile: GuiObject, locked: boolean)
	tile.Theme:SetAttribute("Locked", locked or nil)
	local rim, lock = tile.Theme:FindFirstChild("Rim", true), tile:FindFirstChild("Lock")
	if rim then rim.ImageTransparency = if locked then 0.8 else 0.35 end
	if locked and not lock then
		lock = New("ImageLabel", { Name = "Lock", Image = IconArt.Get("lock") or "", ImageColor3 = Color3.fromHex("#C3C8D2"), Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(20, 20), ZIndex = 7 }, tile)
		lock:SetAttribute("KeepLook", true)
	end
	if lock then lock.Visible = locked end
end
function Dress.Cross(button: GuiObject)
	local old = button:FindFirstChild("GlowX")
	if old then old:Destroy() end
	local s = New("Frame", { Name = "GlowX", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 40), ZIndex = button.ZIndex + 1 }, button)
	s:SetAttribute("KeepLook", true)
	New("UIScale", { Scale = 0.75 }, s)
	Paint.Cross(s)
end

------------------------------------------------------------------ a window: the rubber window starts under the title, the title, the tabs and the X lie in its coloured bar
local TOP = 24 -- (px of the header above the window's upper edge)
-- a small window fills the free screen (at most 1.6 times): on a phone its words can be read
local function grow(modal)
	local group, panel, root = modal.group, modal.panel, modal.root
	if not (group and root) or panel:FindFirstChildOfClass("UIScale") then return end
	local Layout, Kit = require(script.Parent.Parent.Layout), nil
	panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local scale = New("UIScale", { Name = "Grow" }, panel)
	-- (a window that fits itself, like the Christmas Pass: only the first UIScale of a frame counts, so ours goes)
	panel.ChildAdded:Connect(function(item) if item:IsA("UIScale") and item ~= scale then scale:Destroy() end end)
	local rootScale = root:FindFirstChildOfClass("UIScale")
	local function fit()
		if not Kit then Kit = require(script.Parent.Parent.Kit) end
		if panel.AnchorPoint.Y < 0.5 then
			if panel.Size ~= UDim2.fromScale(1, 1) then scale.Scale = 1 return end -- (the Agency: buttons hang under its panel)
			panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		end
		local k, screen = if rootScale then rootScale.Scale else 1, Layout.Screen()
		local size = Vector2.new(group.Size.X.Offset, group.Size.Y.Offset) * k * Kit.PanelScale
		if size.X < 10 or size.Y < 10 then return end
		local at, anchor = group.Position, group.AnchorPoint
		local x = at.X.Scale * screen.X + at.X.Offset * k + (0.5 - anchor.X) * size.X
		local y = at.Y.Scale * screen.Y + at.Y.Offset * k + (0.5 - anchor.Y) * size.Y
		local top = game:GetService("GuiService").TopbarInset.Max.Y + 4
		local wide, high = math.min(x, screen.X - x) - 12, math.min(y - top, screen.Y - y - 10)
		scale.Scale = math.clamp(math.min(wide * 2 / size.X, high * 2 / size.Y), 1, 1.6)
	end
	for _, name in ipairs({ "Size", "Position" }) do group:GetPropertyChangedSignal(name):Connect(fit) end
	panel:GetPropertyChangedSignal("AnchorPoint"):Connect(fit)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(fit)
	task.defer(fit)
end
function Dress.Window(modal)
	local panel, title = modal.panel, modal.title
	hush(panel, { "HeaderPlate" })
	local row = title and title:FindFirstAncestor("TitleRow")
	if not (row and row.Visible) or panel:GetAttribute("BandTop") then return end
	panel:SetAttribute("BandTop", TOP)
	local look = Dress.Look[modal.gui.Name] or {}
	local list = row:FindFirstChildOfClass("UIListLayout")
	if list then list.Padding = UDim.new(0, 8) end
	-- the picture: ours, bigger than the band
	local art = row:FindFirstChild("TitleArt")
	if look[1] then
		art = art or New("ImageLabel", { Name = "TitleArt", LayoutOrder = 1, ScaleType = Enum.ScaleType.Fit }, row)
		art.Image, art.Size = IconArt.Get(look[1]) or "", UDim2.fromOffset(46, 46)
	end
	if not row:FindFirstChild("BandGap") then New("Frame", { Name = "BandGap", LayoutOrder = 2, Size = UDim2.fromOffset(6, 1) }, row) end -- (a little room before the first tab)
	title.TextColor3 = WHITE
	Paint.Write(title)
	title.TextSize = 33
	edge(title, 26)
	row.Position = UDim2.new(row.Position.X.Scale, row.Position.X.Offset, 0, 3)
	local band = New("Frame", { Name = "Band", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 48), ZIndex = 0 }, panel)
	band:SetAttribute("KeepLook", true)
	Paint.Band(band, Paint.Of(look[2] or "title"))
	if modal.closeButton then modal.closeButton.Position = UDim2.new(1, -5, 0, 4) end
	grow(modal)
end

------------------------------------------------------------------ THEME
local BARE = { pill = true, chip = true }
local SURFACE = { card = true, card_selected = true, card_gold = true, banner_gold = true, well = true }
function Dress.Theme(Theme)
	-- (every button of the game: 5 % nearer under the mouse, 92 % when pressed; the cards of a window come one after the other)
	Theme.Motion.HoverScale, Theme.Motion.PressScale = 1.05, 0.92
	local fadeWindow = Theme.FadeWindow
	function Theme.FadeWindow(root, visible, time, cascade) return fadeWindow(root, visible, time, if visible and cascade == false and not Theme.ReducedMotion() then true else cascade) end
	function Theme.TextDepth() end
	function Theme.Uppercase(label) label:SetAttribute("Upper", true) end
	local setPiece = Theme.SetPiece
	function Theme.SetPiece(gui, name)
		local result = setPiece(gui, name)
		local picked = name == "card_selected" or name == "card_gold"
		for _, child in ipairs(gui:GetChildren()) do
			if child:IsA("UICorner") and child.CornerRadius.Scale == 0 then child.CornerRadius = UDim.new(0, LOOK.Corner)
			elseif child:IsA("UIStroke") and child.Name == "Border" then
				child.Color, child.Transparency, child.Thickness = if picked then WHITE else INK, 0, if picked then 3.5 elseif name == "well" then 2 else 3
				if BARE[name] then child.Enabled = false end
			elseif child:IsA("UIGradient") and child.Name == "Sheen" and SURFACE[name] then
				gui.BackgroundColor3 = WHITE
				child.Enabled, child.Color = true, if name == "well" then WELL else CARD
				if name ~= "well" then child.Rotation = LOOK.Turn end
			end
		end
		if SURFACE[name] and name ~= "well" then Dress.Steel(gui) end
		if BARE[name] then gui.BackgroundTransparency = 1 end -- (a count or a coin number stands by itself)
		return result
	end
	local setStyle = Theme.SetButtonStyle
	function Theme.SetButtonStyle(button, style)
		setStyle(button, style)
		if button:GetAttribute("TabButton") then
			for _, child in ipairs(button:GetChildren()) do if child:IsA("UIStroke") or child:IsA("UIGradient") then child.Enabled = false end end
			local Loadline = require(script.Parent.Parent.Loadline)
			local kind = if style == "Flat" then "tab" else "tabOn"
			local spec = Loadline.Finish(button, kind, homeOf(button))
			for _, item in ipairs(button:GetDescendants()) do
				if item:IsA("TextLabel") then
					item.TextColor3 = spec.text
					Loadline.FinishWords(item, spec)
					item.TextColor3 = spec.text
					if item:GetAttribute("TabInk") == nil then -- (Kit.Tabs paints the word after us)
						item:SetAttribute("TabInk", true)
						item:GetPropertyChangedSignal("TextColor3"):Connect(function()
							local want = (KIND[button:GetAttribute("FinishKind")] or KIND.tab).text
							if item.TextColor3 ~= want then item.TextColor3 = want end
						end)
					end
				elseif item:IsA("ImageLabel") and item.Name == "Icon" and not item:GetAttribute("KeepColor") then item.ImageColor3 = spec.text end
			end
		end
	end
end

------------------------------------------------------------------ KIT
-- price buttons: green; sold out or waiting = slate
local SLAB = { Gold = "primary", Green = "primary", Grey = "disabled", Navy = "secondary", Red = "primary" }
local TAG = { Red = "danger", Gold = "ember", Green = "primary" }
local function slabFace(slab: GuiObject, kind: string)
	local spec = KIND[kind]
	local face = slab:FindFirstChild("GlowFace")
	local function draw()
		local size = ownSize(slab)
		local h = math.min(size.X, size.Y)
		if h <= 0 then h = 32 end
		local art = slab:GetAttribute("SlabArt")
		local key = art .. math.floor(h / 3)
		if face:GetAttribute("Key") == key then return end
		face:SetAttribute("Key", key)
		paintButton(face, art, h)
	end
	slab:SetAttribute("SlabArt", spec.art)
	if not face then
		for _, name in ipairs({ "Lip", "Body", "Stripes12", "Stripes" }) do
			local old = slab:FindFirstChild(name)
			if old then
				old.Visible = false
				old:SetAttribute("FlatBar", true) -- (the words' box: no room kept for a slant)
			end
		end
		face = New("Frame", { Name = "GlowFace", Size = UDim2.fromScale(1, 1), ZIndex = slab.ZIndex }, slab)
		face:SetAttribute("KeepLook", true)
		slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	end
	draw()
	for _, item in ipairs(slab:GetDescendants()) do
		if item:IsA("TextLabel") then
			Paint.Write(item)
			item.TextColor3 = WHITE
			edge(item, item.TextSize)
		elseif item:IsA("ImageLabel") and item:GetAttribute("InkOf") then item.ImageColor3 = WHITE end
	end
end

-- one tidy pass over a window's own hand-made parts (and whatever is added later)
local OLD_PARTS = { Rays = true, Gloss = true, InnerRing = true, Lip = true, TopLight = true, ShineClip = true, Hex = true, Stripes = true, BadgeShade = true, Underline = true, Seam = true, Lit = true, Rings = true }
local function mine(item: Instance): boolean -- (our own plates and anything marked KeepLook)
	local at: Instance? = item
	while at and not at:IsA("LayerCollector") do
		if at:GetAttribute("KeepLook") == true then return true end
		at = at.Parent
	end
	return false
end
-- a card or a row that can be tapped answers like the buttons: a white edge under the mouse, darker while it is pressed
local function feel(button: GuiButton)
	if button:FindFirstAncestor("Figure") or button.Name == "Panel" or button.Name == "Backdrop" or button.Name == "TapCatch" then return end
	local light, dark
	local function piece(name: string, image: string, w: number, clear: number, color: Color3)
		return New("ImageLabel", { Name = name, Image = image, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = w, ImageTransparency = clear, ImageColor3 = color, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 1, -2), ZIndex = 30000 }, button)
	end
	local function show(over: boolean, down: boolean)
		if button:GetAttribute("FinishWired") or not button.Active or button:FindFirstChildOfClass("UIListLayout") or button:FindFirstChildOfClass("UIGridLayout") then over, down = false, false end
		if not (button:FindFirstChild("SteelFace") or button.BackgroundTransparency < 0.9 or (button:IsA("ImageButton") and button.Image ~= "" and button.ImageTransparency < 0.9)) then over, down = false, false end
		if over and not light then light = piece("Over", IconArt.Shape.rim, 0.15, 0.25, WHITE) end
		if down and not dark then
			dark = New("Frame", { Name = "Down", BackgroundColor3 = INK, BackgroundTransparency = 0.75, BorderSizePixel = 0, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 29999 }, button)
			New("UICorner", { CornerRadius = UDim.new(0, LOOK.Corner) }, dark)
		end
		if light then light.Visible = over and not down end
		if dark then dark.Visible = down end
	end
	local Input = game:GetService("UserInputService")
	button.MouseEnter:Connect(function() show(Input.MouseEnabled, false) end)
	button.MouseLeave:Connect(function() show(false, false) end)
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then show(false, true) end
	end)
	button.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then show(false, false) end
	end)
end
local function tidy(item: Instance)
	if mine(item) then return end
	if item.Name == "Free" and item:IsA("TextLabel") and item.Parent and item.Parent.Name == "Side" then item.TextYAlignment = Enum.TextYAlignment.Top end -- (Aura Roll on the smallest phone: clear of the buttons under it)
	if item.Name == "Total" and item:IsA("TextLabel") and item.Parent and item.Parent.Name == "Detail" and item:FindFirstAncestor("Trainers") then item.Size += UDim2.fromOffset(0, 10) end -- (Trainers: two lines of 12 px on a phone)
	if item.Name == "Body" and item.Parent and item.Parent.Name == "Muscles" and item:FindFirstAncestor("MusclesScreen") and not item:FindFirstChild("BigIcon") then -- (Physique: the empty box over the %)
		New("ImageLabel", { Name = "BigIcon", BackgroundTransparency = 1, Image = IconArt.Get("barbell") or "", ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromScale(0.07, 0.06), Size = UDim2.fromScale(0.52, 0.44), ZIndex = 5 }, item)
	end
	if item:IsA("GuiButton") then
		feel(item)
		if item.Name == "VsPlayer" and item.Parent then
			-- (Arm Wrestling: a gap between the two buttons)
			local function gap()
				local left = item.Parent and item.Parent:FindFirstChild("Wrestle")
				if left and item.Size.X.Offset > 80 and item.AbsolutePosition.X - left.AbsolutePosition.X - left.AbsoluteSize.X < 5 then item.Size -= UDim2.fromOffset(10, 0) end
			end
			task.delay(0.1, gap)
			item:GetPropertyChangedSignal("Size"):Connect(function() task.delay(0.1, gap) end)
		end
	end
	if item:IsA("ImageLabel") and item.Image == "rbxassetid://94964296498308" then item.Image = IconArt.Get("coins") or item.Image end -- (one coin picture in every window)
	local offer = item:IsA("GuiObject") and item.Parent and item:FindFirstAncestor("StarterPack") ~= nil
	if offer and (item.Name == "DealBg" or item.Name == "DealShade" or item.Name == "ArtGlow" or (item.Name == "Now" and item.Parent.Name == "Price")) then
		-- (the pack windows: no light rays, and the price once, on the button)
		local function off() if item.Visible then item.Visible = false end end
		off()
		item:GetPropertyChangedSignal("Visible"):Connect(off)
		if item.Name == "DealBg" then
			-- the picture gets a steel card like in the Shop: purple = Premium, gold = the others
			local card = New("Frame", { Name = "PackCard", Position = UDim2.fromOffset(-2, -2), Size = UDim2.new(0, 132, 1, 4), ZIndex = -2 }, item.Parent)
			card:SetAttribute("KeepLook", true)
			local function paint()
				card:ClearAllChildren()
				local premium = item.Image == "rbxassetid://104713053707852"
				Paint.Flat(function() Paint.Card(card, Paint.Of(if premium then "PremiumPack" else "StarterPack"), 132, 180, {}) end)
				local art = card:FindFirstAncestorOfClass("ScreenGui"):FindFirstChild("TitleArt", true) -- (each pack its own picture, as in the Shop)
				if art then art.Image = IconArt.Get(if premium then "coins" else "gifts") or art.Image end
			end
			paint()
			item:GetPropertyChangedSignal("Image"):Connect(paint)
		end
		return
	elseif offer and (item.Name == "Countdown" or item.Name == "Limited") then
		item.Position -= UDim2.fromOffset(0, 7)
	elseif offer and item.Name == "Was" then
		item.Position = UDim2.fromOffset(0, 14)
	end
	if item.Name == "Theme" and item:IsA("Frame") and item:FindFirstChildOfClass("UIGradient") then
		if item:GetAttribute("Lifted") then return end
		item:SetAttribute("Lifted", true)
		-- (Road, Star Track, Plates: steel like every card; the script paints it in its own colour, nearly black)
		local light, was = item:FindFirstChildOfClass("UIGradient"), nil
		local function lift()
			local now = light.Color
			if now == was or now.Keypoints[1].Value == WHITE then return end
			local t = if item:GetAttribute("Locked") then Paint.Tones(Paint.Of("plain"), true) else PLAIN
			was = ColorSequence.new(t[2], t[3])
			light.Color = was
			was = light.Color
		end
		lift()
		item:GetAttributeChangedSignal("Locked"):Connect(function() was = nil lift() end)
		light:GetPropertyChangedSignal("Color"):Connect(lift)
		Dress.Steel(item)
	elseif item.Name == "Rule" and item:IsA("TextLabel") and item.Parent and item.Parent:GetAttribute("BandTop") then
		-- (Ranks: one short line in the title bar)
		Paint.Write(item)
		item.Text, item.TextSize, item.TextColor3, item.TextWrapped = "Squat + Bench + Deadlift", 19, WHITE, false
		item.Position, item.Size = UDim2.fromOffset(172, 12), UDim2.new(1, -240, 0, 24)
		edge(item, 16)
	elseif item.Name == "Line" and item:IsA("TextLabel") and item.Parent and item.Parent.Name == "Detail" and item.Parent:FindFirstChild("Buttons") then
		-- (Supplements: the sentence stops before the price buttons)
		Paint.Write(item)
		write(item)
		local buttons = item.Parent.Buttons
		local function fit()
			local k = item.AbsoluteSize.Y / math.max(item.Size.Y.Offset, 1)
			local left = buttons.AbsolutePosition.X
			for _, b in ipairs(buttons:GetChildren()) do if b:IsA("GuiObject") and b.Visible then left = if left == buttons.AbsolutePosition.X then b.AbsolutePosition.X else math.min(left, b.AbsolutePosition.X) end end
			local w = (left - item.AbsolutePosition.X) / math.max(k, 0.01) - 10
			if w > 60 and math.abs(item.Size.X.Offset - w) > 1 then item.Size = UDim2.new(0, w, 0, item.Size.Y.Offset) end
		end
		task.delay(0.1, fit)
		item:GetPropertyChangedSignal("Text"):Connect(function() task.delay(0.05, fit) end)
		buttons:GetPropertyChangedSignal("AbsolutePosition"):Connect(fit)
	elseif item.Name == "Tile" and item:IsA("ImageLabel") and item.Parent and (item.Parent.Name == "SideChest" or item.Parent.Name == "AbsAndThigh") then
		item.Image = IconArt.Get(if item.Parent.Name == "SideChest" then "dumbbell" else "barbell") or item.Image -- (Poses: the old bar looked like a needle)
	elseif item:IsA("TextLabel") and string.find(item.Text, "%s+·%s+%d+ %a%a%a$") and item:FindFirstAncestor("Updates") then
		Paint.Write(item)
		item.Text = string.gsub(item.Text, "%s+·%s+%d+ %a%a%a$", "") -- (no old dates)
	elseif item.Name == "LvChip" and item:IsA("GuiObject") and item.Parent and item.Parent:FindFirstChild("Stage") and item.Parent:FindFirstChild("Level") then
		-- (trainer card: on a small one only the name and the level, big enough to read; the edge has the rarity's colour)
		local card = item.Parent
		local name, stage, level = card:FindFirstChild("Name"), card.Stage, card.Level
		if not name then return end
		local was = { name.Position, name.Size, level.Position, level.Size, item.Position, item.Size }
		local small, tall = false, false
		local function fit()
			local h = card.AbsoluteSize.Y
			if h < 40 then return end
			if h < 150 then
				small = true
				stage.Visible = false
				name.Position, name.Size = UDim2.fromScale(0.5, if h < 66 then 0.66 else 0.57), UDim2.fromScale(0.94, 0.2)
				level.Visible, item.Visible = h >= 66, h >= 66 -- (a tiny card has room for the name only)
				level.Position, level.Size = UDim2.fromScale(0.5, 0.79), UDim2.fromScale(0.6, 0.18)
				tall = card:FindFirstChild("QuickSell") ~= nil and card.AbsoluteSize.X < h * 0.85
				if tall then -- (26 Dec, the Trainer Agency on a flat phone: one row of tall cards, the name may take two lines)
					name.Position, name.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.98, 0.27)
					level.Size = UDim2.fromScale(0.86, 0.18)
					require(script.Parent.Parent.Kit).Fit(name, 15, 11, 2)
				end
				item.Position, item.Size = level.Position, level.Size
			elseif small then
				small = false
				stage.Visible = true
				name.Position, name.Size, level.Position, level.Size, item.Position, item.Size = table.unpack(was)
			end
		end
		fit()
		card:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		name:GetPropertyChangedSignal("Position"):Connect(function() if tall and name.Position ~= UDim2.fromScale(0.5, 0.5) then fit() end end) -- (the card puts it back at the top on every change)
		level:GetPropertyChangedSignal("Visible"):Connect(function() if small and level.Visible and card.AbsoluteSize.Y < 66 then level.Visible = false end end)
		stage:GetPropertyChangedSignal("Visible"):Connect(function() if small and stage.Visible then stage.Visible = false end end)
	elseif item.Name == "Figure" and item.Parent and item.Parent:FindFirstChild("SizeRow") then
		-- (Physique: the little body map. No pattern behind it, and a muscle that is not trained yet can still be seen)
		local function solid(part)
			if not part:IsA("GuiObject") or part:IsA("TextLabel") then return end
			local function fit() if part.BackgroundTransparency > 0.5 and part.BackgroundTransparency < 1 then part.BackgroundTransparency = 0.5 end end
			fit()
			part:GetPropertyChangedSignal("BackgroundTransparency"):Connect(fit)
		end
		for _, part in ipairs(item:GetDescendants()) do solid(part) end
		item.DescendantAdded:Connect(solid)
		task.delay(0.2, function()
			local face = item.Parent and item.Parent:FindFirstChild("SteelFace")
			for _, part in ipairs(if face then face:GetDescendants() else {}) do if part.Name == "Brushed" and part:IsA("GuiObject") then part.Visible = false end end
		end)
	elseif item.Name == "LikeGoalNote" then
		item.Visible = false -- (Codes: a tiny second line under "Next code at 300 likes")
	elseif item.Name == "Redeem" and item:IsA("GuiButton") and not item:GetAttribute("GlowKind") then
		item:SetAttribute("GlowKind", "primary")
		require(script.Parent.Parent.Theme).SetButtonStyle(item, "Red")
	elseif OLD_PARTS[item.Name] and item:IsA("GuiObject") then
		item.Visible = false
	elseif item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
		Paint.Write(item)
		if item.Name == "Free" and item.Parent and item.Parent.Name == "Side" then item.Size = UDim2.new(1, 0, 0, 32) -- (Aura Roll: two lines)
		elseif item.Name == "BarText" and item.Parent and item.Parent:FindFirstChild("Train") then item.Position -= UDim2.fromOffset(0, 4)
		elseif item.Name == "K" and item.Parent and item.Parent.Parent and item.Parent.Parent.Name == "Rewards" and item.TextScaled then
			if item.Text == "First win bonus" then item.Text = "Bonus" end
			item.TextScaled, item.TextWrapped, item.TextSize = false, false, 14 -- (Arm Wrestling, the prizes: sized by their width, not by the low box)
		elseif item.Parent and item.Parent.Name == "NextGoal" and (item.Name == "Title" or item.Name == "Missing") then
			-- (Physique, the small goal card: fewer words, so they can be big enough to read)
			local limit = item:FindFirstChildOfClass("UITextSizeConstraint")
			if limit then limit.MaxTextSize = 18 end
			local function short()
				local nice = string.gsub(string.gsub(item.Text, "^Next: Growth Spurt", "Next: Spurt"), "^Train next: ([^+]-)%s*%+%d+ more$", "Train: %1")
				if nice ~= item.Text then item.Text = nice end
			end
			short()
			item:GetPropertyChangedSignal("Text"):Connect(short)
		elseif item:FindFirstAncestor("Pill") and item:FindFirstAncestor("Pill").Parent:FindFirstChild("Theme") then
			-- (Road, Star Track: the card already says which spurt; a stop you have not reached is dimmed, with a lock. No tick on a reached one: owner, 4 Nov)
			local tile = item:FindFirstAncestor("Pill").Parent
			local function short()
				if string.find(item.Text, "^Reach Growth Spurt %d+$") then item.Text = "Locked" return end
				Dress.Lock(tile, not (OPEN[item.Text] or string.find(item.Text, "%%$")))
			end
			item:GetPropertyChangedSignal("Text"):Connect(short)
			short()
		end
		if item.TextTransparency > 0 and item.TextTransparency < 0.5 then item.TextTransparency = 0 end
		if item:IsA("TextLabel") and item.TextSize >= 14 and item.TextColor3 ~= Paint.TabWord then edge(item, item.TextSize) end
		write(item)
	elseif item:IsA("UICorner") then
		local r = item.CornerRadius
		if r.Scale == 0 and r.Offset > LOOK.Corner then
			local p = item.Parent
			if p and p:IsA("GuiObject") and not (p.AbsoluteSize.Y > 0 and math.abs(p.AbsoluteSize.X - p.AbsoluteSize.Y) < 2 and r.Offset * 2 >= p.AbsoluteSize.Y - 2) then item.CornerRadius = UDim.new(0, LOOK.Corner) end -- (round heads and dots stay round)
		end
	end
end

function Dress.Kit(Kit, Theme)
	require(script.Parent.Motion).Start(Kit)
	-- (a window on the tilted plate counts from the very top of the screen, a flat one from under Roblox's bar)
	local under = Kit.UnderTopbar
	function Kit.UnderTopbar(item, gap)
		if not item:FindFirstAncestor("MenuPlate") then return under(item, gap) end
		return math.max(0, (game:GetService("GuiService").TopbarInset.Max.Y + (gap or Kit.TopbarGap) - item.AbsolutePosition.Y) / Kit.Scale())
	end
	local you = game:GetService("Players").LocalPlayer
	if you then
		-- (Tilt needs Kit, and Kit is only being loaded now)
		local function names() require(script.Parent.Tilt).Names("window", you:GetAttribute("WindowOpen") == true) end
		you:GetAttributeChangedSignal("WindowOpen"):Connect(names)
	end
	local closeButton = Kit.CloseButton
	function Kit.CloseButton(props)
		local button = closeButton(props)
		button:SetAttribute("GlowKind", "close")
		Theme.SetButtonStyle(button, "Red")
		for _, item in ipairs(button:GetDescendants()) do
			if item:IsA("ImageLabel") and not mine(item) then item.Visible = false end
		end
		Dress.Cross(button)
		return button
	end
	local modalOf = Kit.Modal
	function Kit.Modal(spec)
		local modal = modalOf(spec)
		Dress.Window(modal)
		require(script.Parent.Tilt).Old(modal)
		return modal
	end
	local calm = Kit.Calm
	function Kit.Calm(root)
		calm(root)
		if root:GetAttribute("KeepLook") == true then return end
		for _, item in ipairs(root:GetDescendants()) do tidy(item) end
		if not root:GetAttribute("GlowWatch") then
			root:SetAttribute("GlowWatch", true)
			root.DescendantAdded:Connect(function(item) task.defer(function() if item.Parent then tidy(item) end end) end)
		end
	end
	local slabOf, slabStyle = Kit.Slab, Kit.SetSlabStyle
	function Kit.Slab(style, props, opts)
		local slab, setText = slabOf(style, props, opts)
		slab:SetAttribute("GlowTag", opts ~= nil and opts.tag12 == true)
		slabFace(slab, (if opts and opts.tag12 then TAG[style] else SLAB[style]) or "secondary")
		return slab, setText
	end
	function Kit.SetSlabStyle(slab, style)
		slabStyle(slab, style)
		if slab:FindFirstChild("GlowFace") then slabFace(slab, (if slab:GetAttribute("GlowTag") then TAG[style] else SLAB[style]) or "secondary") end
	end
	-- candy stripes and rainbow rings are the old look: the title stays white
	function Kit.FancyTitle(label)
		Paint.Write(label)
		label.TextColor3 = WHITE
		edge(label, label.TextSize)
		return nil
	end
	-- a rarity is its word in its colour, no plate
	local rarityOf = Kit.RarityTag
	function Kit.RarityTag(text, color, props, opts)
		local tag, word = rarityOf(text, color, props, opts)
		tag.BackgroundTransparency = 1
		for _, item in ipairs(tag:GetDescendants()) do
			if item:IsA("GuiObject") and not item:FindFirstAncestor("Content") and item.Name ~= "Content" then item.Visible = false end
		end
		for _, item in ipairs(tag:GetChildren()) do if item:IsA("UIStroke") or item:IsA("UIGradient") then item.Enabled = false end end
		Paint.Write(word)
		word.TextColor3 = color:Lerp(WHITE, 0.25)
		edge(word, word.TextSize)
		return tag, word
	end
	local barOf = Kit.Bar
	function Kit.Bar(color, props, opts)
		local track, set, fill0 = barOf(color, props, opts)
		Dress.Track(track)
		return track, set, fill0
	end
	local tileOf = Kit.IconTile
	function Kit.IconTile(icon, color, size, props)
		local tile = tileOf(icon, color, size, props)
		local corner = tile and tile:FindFirstChildOfClass("UICorner")
		if corner and corner.CornerRadius.Scale == 0 then corner.CornerRadius = UDim.new(0, LOOK.Corner) end
		return tile
	end
	-- screens that are no windows of Kit: the trainer you rolled, Coach Dex's box
	local SCREENS = { TrainerRoll = true, RarePullBanner = true, Guide = true, Tutorial = true, Tour = true, GeneticsScreen = true, StoryCard = true, ArmResult = true }
	-- everything else on the flat screen (tasks, prompts, chips, the lifting screen): the same letters and the same way of writing
	local LEAVE = { TopbarStandard = true, TopbarCentered = true, TouchGui = true, Chat = true, BubbleChat = true, Freecam = true, MenuPlate = true, AdminPanel = true }
	local function chip(stroke: UIStroke) -- a dark chip with a thin coloured line round it -> a slate steel card
		local p = stroke.Parent
		if not (p and p:IsA("Frame")) or stroke.Thickness > 2 or p.BackgroundTransparency > 0.5 or p:FindFirstChildOfClass("UIGradient") then return end
		local c = p.BackgroundColor3
		if math.max(c.R, c.G, c.B) > 0.3 or not p:FindFirstChildWhichIsA("TextLabel", true) then return end
		stroke.Color, stroke.Thickness, stroke.Transparency = INK, 3, 0
		p.BackgroundColor3, p.BackgroundTransparency = WHITE, 0
		New("UIGradient", { Name = "Slate", Rotation = LOOK.Turn, Color = CARD }, p)
		Dress.Steel(p)
		for _, bar in ipairs(p:GetChildren()) do if bar:IsA("Frame") and bar.Size.X.Scale == 0 and bar.Size.X.Offset <= 5 and bar.Size.Y.Scale == 1 then bar.Visible = false end end
	end
	-- the lifting screen's own buttons (Stop, Change: five plates and a word) -> the steel button
	local function plates(button: GuiButton)
		local face, edge2, lip = button:FindFirstChild("Face"), button:FindFirstChild("Edge"), button:FindFirstChild("Lip")
		if not (face and edge2 and lip and face:IsA("ImageLabel")) or button:FindFirstChild("SteelFace") then return end
		local g = face:FindFirstChildOfClass("UIGradient")
		local c = if g then g.Color.Keypoints[1].Value else face.ImageColor3
		local art = if c.R > 0.6 and c.G < 0.55 then "red" elseif c.G > 0.55 and c.R < 0.6 then "green" elseif c.R > 0.7 and c.G > 0.55 and c.B < 0.5 then "gold" else "glass"
		for _, name in ipairs({ "Under", "Edge", "Lip", "Face", "Top" }) do
			local old = button:FindFirstChild(name)
			if old and old:IsA("GuiObject") then
				old.Visible = false
				old:GetPropertyChangedSignal("Visible"):Connect(function() if old.Visible then old.Visible = false end end)
			end
		end
		local home = room(button, button, "SteelFace", 1)
		Paint.Flat(function() Paint.Plate(home, art, math.max(button.AbsoluteSize.Y, 30)) end)
		feel(button)
	end
	local function words(item: Instance)
		if mine(item) then return end
		if item:IsA("GuiButton") then task.delay(0.05, function() if item.Parent then plates(item) end end) end
		if item:IsA("TextLabel") or item:IsA("TextButton") then
			Paint.Write(item)
			write(item)
			local c = item.TextColor3
			if item:IsA("TextLabel") and not item.TextScaled and item.TextSize >= 12 and math.max(c.R, c.G, c.B) > 0.35 and not item:FindFirstChildOfClass("UIStroke") then edge(item, item.TextSize) end
		elseif item:IsA("UIStroke") then chip(item) end
	end
	-- the boss's card and the card after arm wrestling: a rubber window, its title in a steel band
	local function boxed(card: GuiObject, high: number, color: Color3)
		if card:GetAttribute("Boxed") then return end
		card:SetAttribute("Boxed", true)
		for _, home in ipairs({ card, card:FindFirstChild("LoadlineLayers") or card }) do
			for _, old in ipairs(home:GetChildren()) do
				if old:IsA("UIStroke") then old.Enabled = false elseif old:IsA("UIGradient") then old.Enabled = false
				elseif old:IsA("GuiObject") and (old.Name == "SteelFace" or old.Name == "LoadlineFill" or old.Name == "Overlay" or old.Name == "Lip") then old.Visible = false end
			end
		end
		card.BackgroundTransparency = 1
		card:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function() if card.BackgroundTransparency < 1 then card.BackgroundTransparency = 1 end end)
		local back = room(homeOf(card), card, "SteelWindow", 5)
		local pad = card:FindFirstChildOfClass("UIPadding")
		if pad then unpad(back, pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset) end
		local face = New("Frame", { Name = "Window", Size = UDim2.fromScale(1, 1), ZIndex = 1 }, back)
		local band = New("Frame", { Name = "Band", Size = UDim2.new(1, 0, 0, high), ZIndex = 3 }, back)
		Paint.Flat(function() Paint.Window(face) Paint.Band(band, color) end)
	end
	local function screen(item: Instance)
		if mine(item) then return end
		if item.Name == "Panel" and item.Parent and item.Parent.Name == "StoryCard" then boxed(item, 66, Paint.Of("title")) end
		if item:IsA("GuiButton") and not item:GetAttribute("GlowKind") and item:FindFirstAncestor("StoryCard") then -- (the fight is the one green button, the X is red like everywhere)
			if item.Name == "Wrestle" then item:SetAttribute("GlowKind", "primary") Theme.SetButtonStyle(item, "Red")
			elseif item.Name == "Close" then item:SetAttribute("GlowKind", "close") Theme.SetButtonStyle(item, "Red") end
		end
		if item.Name == "Card" and item:FindFirstAncestor("ArmResult") then
			local title = item:FindFirstChild("Title")
			boxed(item, 38, Paint.Of(if title and string.find(title.Text, "lose") then "Lose" elseif title and title.Text == "Draw" then "Draw" else "Win"))
			tidy(item)
			return
		end
		if item.Name == "Again" and item:IsA("GuiButton") and not item:GetAttribute("GlowKind") then
			item:SetAttribute("GlowKind", "primary")
			Theme.SetButtonStyle(item, "Red")
		elseif item.Name == "Bar" and item:IsA("Frame") and item.Parent and item.Parent.Name == "BarRoot" then
			for _, old in ipairs(item:GetChildren()) do if old:IsA("UIStroke") then old.Enabled = false elseif old.Name == "Overlay" then old.Visible = false end end
			local close, glow = item:WaitForChild("Close", 5), item:WaitForChild("AgainGlow", 5)
			if close then for _, old in ipairs(close:GetChildren()) do if old:IsA("UIStroke") then old.Enabled = false end end end
			if glow then
				local green = Color3.fromHex(LOOK.Colors.Green[1])
				local function tint() if glow.ImageColor3 ~= green then glow.ImageColor3 = green end end
				tint()
				glow:GetPropertyChangedSignal("ImageColor3"):Connect(tint)
			end
			item.BackgroundTransparency = 1
			Paint.Flat(function() Paint.Window(room(item, item, "SteelFace", 5)) end)
		elseif item.Name == "LoadlineFill" and item:FindFirstAncestor("CoachDialog") then
			item.Visible = false
			item:GetPropertyChangedSignal("Visible"):Connect(function() if item.Visible then item.Visible = false end end)
		elseif (item.Name == "Gene" or item.Name == "GetRolls") and item:IsA("ImageLabel") then
			-- (Genes: a window like the others, its title in a band)
			for _, name in ipairs({ "SteelFace", "Border", "Sheen" }) do local old = item:FindFirstChild(name) if old then old:Destroy() end end
			item.BackgroundTransparency = 1
			item:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function() if item.BackgroundTransparency < 1 then item.BackgroundTransparency = 1 end end)
			local back = room(item, item, "SteelFace", 5)
			local band = New("Frame", { Name = "Band", Size = UDim2.new(1, 0, 0, 38), ZIndex = 3 }, back)
			local face = New("Frame", { Name = "Window", Size = UDim2.fromScale(1, 1), ZIndex = 1 }, back)
			Paint.Flat(function() Paint.Window(face) Paint.Band(band, Paint.Of("title")) end)
			local title = item:WaitForChild("Title", 5)
			if title then
				title.Position, title.TextColor3 = UDim2.fromOffset(14, 5), WHITE
				Paint.Write(title)
				title.TextSize = 26
				edge(title, 22)
			end
			local rolls = item:FindFirstChild("Rolls")
			if rolls then rolls.Position = UDim2.new(1, -12, 0, 7) end
		elseif item.Name == "CoachDialog" then
			local face = item:WaitForChild("Face", 5)
			local line = face and face:WaitForChild("Text", 5)
			local foot = face and face:FindFirstChild("Continue")
			if line and item:FindFirstAncestor("Tour") then
				local place = line.Position
				line.TextWrapped, line.Position = false, place + UDim2.fromOffset(0, 7) -- (one whole line, clear of Skip)
				if foot then
					-- (the low box has no room for "Tap to continue" under the words: the arrow and Skip are enough)
					local function low() if foot.Visible and item.Size.Y.Offset < 115 then foot.Visible = false elseif not foot.Visible and item.Size.Y.Offset >= 115 then foot.Visible = true end line.Position = place + UDim2.fromOffset(0, if item.Size.Y.Offset < 115 then 18 else 7) end
					low()
					foot:GetPropertyChangedSignal("Visible"):Connect(low)
					item:GetPropertyChangedSignal("Size"):Connect(low)
				end
			end
			if not face or item:FindFirstChild("SteelFace") then return end
			hush(item, { "Lip" })
			hush(face, { "LoadlineFill" })
			face.ImageTransparency = 1
			face:GetPropertyChangedSignal("ImageTransparency"):Connect(function() if face.ImageTransparency < 1 then face.ImageTransparency = 1 end end)
			Paint.Flat(function() Paint.Window(room(face, face, "SteelFace", 5)) end)
		elseif item.Name == "Card" and item:IsA("Frame") then
			local brushed = New("ImageLabel", { Name = "Brushed", Image = IconArt.Shape.brushed, ImageTransparency = 0.45, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(LOOK.Brushed.tile, LOOK.Brushed.tile), Size = UDim2.fromScale(1, 1), ZIndex = item.ZIndex }, item)
			brushed:SetAttribute("KeepLook", true)
		end
		tidy(item)
	end
	local player = game:GetService("Players").LocalPlayer
	local gui = player and player:FindFirstChildOfClass("PlayerGui")
	local function dress(item: Instance)
		if not item:IsA("LayerCollector") or LEAVE[item.Name] or item:GetAttribute("Dressed") or item:GetAttribute("KitWindow") then return end
		item:SetAttribute("Dressed", true)
		local fix = if SCREENS[item.Name] then screen else words
		for _, d in ipairs(item:GetDescendants()) do task.spawn(fix, d) end
		if item.Name == "StoryMarker" then -- (the next boss's name in the world: outlined words, no plate)
			for _, d in ipairs(item:GetDescendants()) do
				if d:IsA("Frame") then
					d.BackgroundTransparency = 1
					if d.Name == "SteelFace" then d.Visible = false end
				elseif d:IsA("UIStroke") and not d.Parent:IsA("TextLabel") then d.Enabled = false end
			end
		end
		item.DescendantAdded:Connect(function(d) task.defer(function() if d.Parent then fix(d) end end) end)
	end
	if gui then
		for _, item in ipairs(gui:GetChildren()) do dress(item) end
		gui.ChildAdded:Connect(function(item) task.defer(dress, item) end)
	end
	-- (Studio only) Workspace attribute TestOpenWindow = a window's ScreenGui name opens it for a screenshot; "" closes the open one
	if game:GetService("RunService"):IsStudio() then
		workspace:GetAttributeChangedSignal("TestOpenWindow"):Connect(function()
			local want = workspace:GetAttribute("TestOpenWindow")
			-- (the game's own way in, so the window has what it shows)
			local ways = { HomeMenu = "OpenHome", Road = "OpenRoad", StarTrack = "OpenStarTrack", Trainers = "OpenAgency", MusclesScreen = "OpenMuscles", Ranks = "OpenRanks", AuraRoll = "OpenAuraRoll", Profile = "OpenProfile", SpurtNeeds = "OpenNeeds", Store = "OpenShop",
				Settings = "OpenSettings", Codes = "OpenCodes", PumpShop = "OpenBoostShop", GeneticsScreen = "OpenGenetics", Inventory = "OpenInventory", DailyQuests = "OpenQuests" }
			local way = ways[want] and require(script.Parent.Parent.UIBus)[ways[want]]
			if way then way:Fire(if want == "Profile" then player.UserId else nil) return end
			for _, modal in ipairs(Kit.Modals) do
				if want == "" and modal.isOpen() then modal.close() elseif modal.gui.Name == want then modal.open() end
			end
		end)
	end
end
return Dress
]=] },
	{ function() return S.UI.IconMenus end, "Items", [=[
-- IconMenus.Items: what you own. Tap a card = the big picture, its facts and its buttons on the right. InventoryClient makes the entries and does the work.
local M = require(script.Parent)
local Shared = script.Parent.Parent.Parent
local IconArt = require(Shared.Config.IconArt)
local C = M.Color
local Items = {}
local ACT = { Use = "Use!", Equip = "Wear", Unequip = "Take off", Hide = "Hide", Show = "Show" }
local STAT = { ["EXP"] = "star_blue", ["Coins"] = "coins", ["Rep speed"] = "bolt", ["Stamina regen"] = "treadmill", ["Max stamina"] = "treadmill", ["Luck"] = "gifts", ["Lasts"] = "clock", ["Time"] = "clock",
	["Holds up to"] = "barbell" }

local SHORT = { TitanSerum = "Titan", MonsterMix = "Monster", BeastFormula = "Beast", StaminaSupp = "Recover", ElitePreWorkout = "Pump", GainsSupp = "EXP mix", GymMeal = "Meal", Shake = "Shake" }
-- (bright look) each food has its own colour, here and in the item bar
local function boostOf(entry): string? return string.match(entry.key, "^boost:(.+)$") end
function Items.Name(entry): string return SHORT[boostOf(entry) or ""] or entry.name or "" end

-- a boost's three facts: { picture, word }
function Items.Facts(item): { { string } }
	local fx = item.effects or {}
	local out = {}
	local function add(art, text) if #out < 3 then table.insert(out, { art, text }) end end
	local function more(m) return if m >= 2 then "x" .. math.floor(m * 10 + 0.5) / 10 else "+" .. math.floor((m - 1) * 100 + 0.5) .. "%" end
	if item.refill or item.shake then add("treadmill", "Full") end
	if item.shake then add("star_blue", string.match(item.short or "", "[%+x][%d%.]+%%?") or "EXP") end
	if fx.gains then add("star_blue", more(fx.gains)) end
	if fx.coins then add("coins", more(fx.coins)) end
	if fx.repSpeed then add("bolt", more(fx.repSpeed)) end
	if fx.repAdd then add("bolt", "x" .. fx.repAdd) end
	if fx.staminaCost then add("treadmill", "-" .. math.floor((1 - fx.staminaCost) * 100 + 0.5) .. "%") end
	if fx.endless then add("treadmill", "No rest") end
	local lasts = item.duration and string.gsub(item.duration, " s$", " sec") or (item.seconds and math.floor(item.seconds / 60 + 0.5) .. " min")
	if lasts then
		while #out > 2 do table.remove(out) end
		add("clock", lasts)
	end
	return out
end

-- ctx: modal, close, tabs (Items, Auras, Bars, Ranks), tab(), pickTab(id), entries(tab) -> list, locked(tab), coach(), boost(id) -> Config/Boosts item, icon(entry, parent, props) for a picture of the kit
function Items.Start(ctx)
	local ART = { Items = "shaker", Auras = "star_fire", Bars = "barbell", Ranks = "trophy" }
	local WORD = { Items = "Bag" } -- (food and gear, skins, shirts)
	local picked = {} -- tab -> entry key
	local tabs = {}
	for _, tab in ipairs(ctx.tabs) do table.insert(tabs, { id = tab.id, text = WORD[tab.id] or tab.text, art = ART[tab.id] }) end

	local function colorOf(entry): Color3
		if boostOf(entry) then return M.Of("Snack") end
		if entry.glow then return entry.glow end -- (an aura keeps its own colour: it tells which one it is)
		if entry.tier then return M.Of("Bars") end
		if entry.rank then return M.Of("Ranks") end
		return M.Of("Snack")
	end
	local function picture(parent, entry, x, y, s)
		local art = IconArt.Item[boostOf(entry) or ""]
		local props = { ImageTransparency = if entry.dim then 0.5 else 0 }
		if art then return M.Icon(parent, art, x, y, s, props) end
		if entry.key == "roll" then return M.Icon(parent, "star_fire", x, y, s, props) end
		if M.Skin() and ctx.tab() == "Bars" then return M.Icon(parent, "barbell", x, y, s, props) end -- (the old bar pictures have specks round them that show on a bright card)
		if entry.image and entry.image ~= "" then return M.Icon(parent, entry.image, x, y, s, props) end
		if entry.rank or string.sub(entry.key, 1, 5) == "rank:" then return M.Icon(parent, "trophy", x, y, s, props) end
		return ctx.icon(entry, parent, { Name = "Icon", Position = UDim2.fromOffset(x + s * 0.1, y + s * 0.1), Size = UDim2.fromOffset(s * 0.8, s * 0.8) })
	end
	-- three facts, each one picture and one short word
	local function facts(entry): { { any } }
		local id = boostOf(entry)
		local out = {}
		if id then
			return Items.Facts(ctx.boost(id) or {})
		else
			for _, row in ipairs(entry.tip and entry.tip.rows or {}) do
				if #out < 3 then
					local art = STAT[row.label] or (if string.find(row.label, "strength", 1, true) then "dumbbell" else "star_blue")
					table.insert(out, { art, row.value })
				end
			end
			if entry.sub and not entry.rank and #out < 3 then table.insert(out, { "barbell", entry.sub }) end
		end
		return out
	end
	local function list(): { any } return ctx.entries(ctx.tab()) end
	local function chosen(entries)
		local key = picked[ctx.tab()]
		for _, entry in ipairs(entries) do if entry.key == key then return entry end end
		if ctx.tab() ~= "Items" then for _, entry in ipairs(entries) do if entry.equipped then return entry end end end
		return entries[1]
	end
	-- the one line worth reading: how long it still runs, its price, its number; without facts, what it does
	local function note(entry, count: number): string
		local tip = entry.tip or {}
		if entry.rank then return "" end
		for _, line in ipairs(tip.lines or {}) do
			local left, price = string.match(line, "^Running: (.+) left"), string.match(line, "^([%d,%.]+) coins at")
			if left then return "On for " .. left end
			if price then return "Price: " .. price .. " coins" end
		end
		local number = string.match(tip.title or "", "#%d+$")
		if number then return "Yours is " .. number end
		if count > 0 then return "" end
		for _, line in ipairs(tip.lines or {}) do if line ~= "" then return line end end
		return ""
	end
	local at = Vector2.zero
	local api
	api = M.Window(ctx.modal, { name = "Items", title = "Items", art = IconArt.Button.Items, tabs = tabs, tab = ctx.tab, close = ctx.close,
		pick = function(id)
			if ctx.locked(id) then return end
			at = Vector2.zero
			ctx.pickTab(id)
			api.refresh()
		end,
		key = function()
			local out = { tostring(picked[ctx.tab()]) }
			for _, e in ipairs(list()) do table.insert(out, table.concat({ e.key, tostring(e.count), e.main and e.main.text or "", e.chip and e.chip.text or "", tostring(e.equipped), tostring(e.dim), e.sub or "" }, "~")) end
			local now = chosen(list())
			if now then table.insert(out, note(now, 1)) end
			if ctx.tab() == "Ranks" then table.insert(out, (ctx.rank())) end
			return table.concat(out, "|")
		end,
		draw = function(stage)
			local entries = list()
			if #entries == 0 then
				M.Icon(stage, IconArt.Button.Items, 342, 78, 160)
				M.Text(stage, "Nothing here yet!", 34, 172, 244, 500)
				M.Button(stage, "Main", "green", "Go to Coach Dex", 24, 282, 302, 280, 54, function()
					api.click()
					ctx.coach()
				end)
				return
			end
			local now = chosen(entries)
			local cols, rows = 3, math.ceil(#entries / 3)
			local grid = require(script.Parent.Parent.Glow).New("ScrollingFrame", { Name = "Grid", Position = UDim2.fromOffset(14, 56), Size = UDim2.fromOffset(534, if M.Skin() then 323 else 332), ScrollBarThickness = if rows > 2 then 5 else 0,
				ScrollBarImageColor3 = C.Quiet, ScrollBarImageTransparency = 0.3, ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true, CanvasSize = UDim2.fromOffset(0, rows * 157 + (if M.Skin() then 9 else 12)) }, stage)
			for i, entry in ipairs(entries) do
				local face = M.Card(grid, entry.key, 10 + (i - 1) % cols * 174, 10 + (i - 1) // cols * 157, 164, 150, colorOf(entry), entry == now, function()
					api.click()
					picked[ctx.tab()] = entry.key
					at = grid.CanvasPosition
					api.refresh()
				end, { picked = entry == now, calm = entry.dim, at = { 82, 58 } })
				picture(face, entry, 30, 6, 104)
				M.Text(face, Items.Name(entry), 23, 11, 116, 142, if entry.dim then C.Quiet elseif entry.glow then M.Tell(entry.glow) else nil)
				if entry.dim and not entry.count then M.Lock(face, 126, 8, 30) end
				if entry.count then M.Text(face, "x" .. entry.count, 22, if M.Skin() then 94 else 96, 8, 60, nil, Enum.TextXAlignment.Right)
				elseif entry.equipped then M.Icon(face, "check", 122, 6, 36) end
			end
			grid.CanvasPosition = at
			-- the one you tapped
			local face = M.Card(stage, "Picked", 552, 66, 276, 307, if now.glow then now.glow else M.Of("Picked"), nil, nil, { at = { 138, 50 } })
			picture(face, now, 76, -12, 124)
			M.Text(face, Items.Name(now), 30, 16, 110, 244, if now.glow then M.Tell(now.glow) else nil)
			local f = facts(now)
			local line = note(now, #f)
			local x0 = 138 - #f * 42
			for i, fact in ipairs(f) do
				M.Icon(face, fact[1], x0 + (i - 1) * 84 + 21, 146, 42)
				M.Text(face, fact[2], 17, x0 + (i - 1) * 84 + 1, 190, 82)
			end
			if #f == 0 and line ~= "" then M.Text(face, line, 17, 16, 160, 244, C.Quiet, nil, { TextWrapped = true, Size = UDim2.fromOffset(244, 62) })
			elseif line ~= "" then M.Text(face, line, 17, 16, 218, 244, C.Coin) end
			if now.rank then
				-- (your total, and how far the next rank is: the old page's head)
				M.Text(face, "Lift " .. now.sub .. " total", 17, 16, 218, 244, C.Coin)
				local total, share, nextWords = ctx.rank()
				M.Text(face, "You: " .. total, 19, 16, 243, 244)
				local _, set = M.Bar(face, false, 20, 268, 236, 10)
				set(share)
				M.Text(face, nextWords, 14, 16, 282, 244, C.Quiet)
			end
			local main, chip = now.main, now.chip
			local wide = if main and chip then 142 else 248
			if main then
				local able = main.fn ~= nil and main.style ~= "Disabled"
				local art = if not able then "off" elseif main.style == "Quiet" or main.style == "Red" then "glass" else "green"
				M.Button(face, "Main", art, ACT[main.text] or main.text, if wide > 200 then 29 else 25, 14, 246, wide, 50, function()
					api.click()
					main.fn()
				end)
			end
			if chip then
				local word = if boostOf(now) then (if chip.text == "Equip" then "Carry" else "Put back") else ACT[chip.text] or chip.text
				M.Button(face, "Chip", "glass", word, 19, 14 + wide + 10, 246, 96, 50, function()
					api.click()
					chip.fn()
				end)
			end
		end })
	return api
end
return Items
]=] },
	{ function() return S.UI.IconMenus end, "Limited", [=[
-- IconMenus.Limited (25 Dec, owner on the drawing: "Yes, build it"; switch IconLimited): the page of a limited set (North Star now, the next set later). Drawing: Art/NorthStar/shop_page_25dec.
-- You on the left, what it gives in the middle, what you can buy on the right. It only DRAWS: LimitedShop hands over what is sold, owned and left, Roblox's prices and the one buy path (ctx).
-- Names and pictures come from Config/Limiteds, numbers from Config/Auras and Limiteds.Perks. The character in the frame is Shared/UI/LimitedLive (lifting's half).
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Pieces = require(script.Parent.Parent.Pieces)
local Auras = require(Shared.Config.Auras)
local Limiteds = require(Shared.Config.Limiteds)
local C, LEFT = M.Color, Enum.TextXAlignment.Left
local GREEN = Color3.fromHex("#7DFF9A")
local TOP, HIGH = 64, 308 -- the three columns, stage px
local Limited = {}

------------------------------------------------------------------ what it gives: { icon, big word, small line, one short line for a long list }
local function pct(x: number): string return "+" .. math.floor(x * 100 + 0.5) .. "%" end
local function times(x: number): string return (string.gsub(string.format("%.1f", x), "%.0$", "")) .. "x" end
function Limited.Perks(item): { any }
	local out = {}
	local function add(...) table.insert(out, { ... }) end
	if item.includes then
		for _, part in ipairs(Limiteds.PartsOf(item)) do
			for _, perk in ipairs(Limited.Perks(part)) do if perk[1] ~= "star_fire" then table.insert(out, perk) end end
		end
		return out
	end
	local looksOnly = Limiteds.NewSalesCosmetic and Limiteds.NewSalesCosmetic[item.key]
	local p = if looksOnly then nil else item.aura and Auras.Perks[item.aura] or Limiteds.Perks[item.key]
	local more = if looksOnly then nil else item.aura and (Auras :: any)[item.aura] -- (what an aura does besides its perks: coins that multiply, the light for people near you)
	if type(more) ~= "table" then more = nil end
	if p then
		-- (EXP is added to your other boosts, so it says +100%, never 2x)
		if p.exp then add("star_blue", pct(p.exp) .. " EXP", "every rep", pct(p.exp) .. " EXP") end
		if more and more.coins then add("coins", times(more.coins) .. " Coins", "always", times(more.coins) .. " Coins") elseif p.coins then add("coins", pct(p.coins) .. " Coins", "always", pct(p.coins) .. " Coins") end
		if p.all then add("star_blue", pct(p.all), "everything", pct(p.all) .. " Everything") end
		if p.progress then add("dna", pct(p.progress), "faster spurts", pct(p.progress) .. " Spurts") end
		if p.showPrize then add("trophy", pct(p.showPrize), "show prizes", pct(p.showPrize) .. " Prizes") end
		if more and more.starlight then add("heart", pct(more.starlight.exp) .. " EXP", "with friends", pct(more.starlight.exp) .. " Friends") end
		if p.maxStamina then add("treadmill", pct(p.maxStamina), "more stamina", pct(p.maxStamina) .. " Stamina") end
		if p.autoRep then add("auto", pct(p.autoRep), "faster Auto Rep", pct(p.autoRep) .. " Auto Rep") end
		if p.boostTime then add("clock", pct(p.boostTime), "longer boosts", pct(p.boostTime) .. " Boosts") end
	end
	if #out == 0 and not looksOnly then
		for _, line in ipairs(item.lines or {}) do if string.find(line[2], "%d") then add("star_blue", line[2], line[1], line[2] .. " " .. line[1]) end end
	end
	if #out < 5 then add("star_fire", "Glow", "on every rep", "Glow") end
	return out
end

------------------------------------------------------------------ words
local KIND = { Aura = "Aura", Gauntlets = "Gloves" }
local function nameOf(item): string return if item.includes then (if #item.includes == 2 then "Both" else "All " .. #item.includes) else item.page and item.page.name or item.name end
function Limited.Clock(sec: number): string
	local d, h, m = sec // 86400, sec % 86400 // 3600, sec % 3600 // 60
	return if d > 0 then `{d}d {h}h` elseif h > 0 then `{h}h {m}m` else math.max(m, 1) .. " min"
end
-- what an item's button says: text, with the Robux sign?, its look, may it be tapped?
function Limited.Button(ctx, item): (string, boolean, string, boolean)
	local state = ctx.state(item)
	if ctx.left(item) <= 0 or state == "ended" then return "Over", false, "off", false end
	if state == "soldout" then return "Sold out", false, "off", false end
	if state == nil then return "Loading", false, "off", false end
	if state ~= "on" then return "Not on sale", false, "off", false end
	local price = ctx.live(item)
	if price then return Kit.Format(price), true, "green", true end
	return "See price", false, "green", true -- (Roblox has not told the price yet: its own window shows it before you pay)
end

------------------------------------------------------------------ the window
-- ctx: items() -> the set (packs last), state(item), left(item) seconds, serial(item) -> your number, live(item), saving(item), art(item), buy(item)
function Limited.Start(ctx)
	local modal = Kit.Modal({ name = "LimitedPage", title = "Limited", icon = "star", width = 540, height = 262, displayOrder = 32, allowWhileTraining = true })
	local api, stage, page, picked = nil, nil, {}, nil
	local live = nil
	local function letGo()
		if live then pcall(function() live:Destroy() end) end
		live = nil
	end
	-- a pack is only for someone who has none of its parts
	local function shown(): { any }
		local list = {}
		for _, item in ipairs(ctx.items()) do
			local any = false
			for _, part in ipairs(if item.includes then Limiteds.PartsOf(item) else {}) do any = any or ctx.serial(part) ~= nil end
			if not any then table.insert(list, item) end
		end
		return list
	end
	local function pictureOf(parent: Instance, item, x: number, y: number, s: number, gone: boolean?): ImageLabel
		local image = M.Icon(parent, ctx.art(item), x, y, s, { Name = "Picture", ImageTransparency = if gone then 0.45 else 0, ImageRectOffset = Vector2.new(60, 60), ImageRectSize = Vector2.new(904, 904) }) -- (without the picture's own soft edge)
		Glow.New("UICorner", { CornerRadius = UDim.new(0, 5) }, image)
		return image
	end

	local paint
	local function pick(item)
		if picked == item then return end
		api.click()
		picked = item
		paint()
	end
	local function hero()
		letGo()
		page.you:ClearAllChildren()
		local parts = Limiteds.PartsOf(picked)
		Glow.New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = Color3.fromHex("#FFC27A"), ImageTransparency = 0.45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(161, 130), Size = UDim2.fromOffset(330, 330), ZIndex = 1 }, page.you)
		if picked.page and picked.page.snow or parts[1].page and parts[1].page.snow then
			for _, at in ipairs({ { 38, 22, 5 }, { 47, 30, 4 }, { 88, 60, 4 }, { 268, 34, 5 }, { 296, 76, 4 }, { 20, 120, 4 }, { 304, 150, 5 }, { 240, 14, 3 } }) do
				Glow.New("ImageLabel", { Name = "Snow", Image = Glow.Art.pill, ImageTransparency = 0.25, Position = UDim2.fromOffset(at[1], at[2]), Size = UDim2.fromOffset(at[3], at[3]), ZIndex = 2 }, page.you)
			end
		end
		local source = script.Parent.Parent:FindFirstChild("LimitedLive")
		local item, you = picked, page.you
		local function instead() -- no character: the item's own picture (also when drawing fails a moment later)
			if page.you ~= you or picked ~= item or you:FindFirstChild("Picture") then return end
			local words = you:FindFirstChild("Words")
			if words then words:Destroy() end
			pictureOf(you, item, 41, 12, 240).ZIndex = 3
		end
		local ok, made = false, "not in the game"
		if source then
			ok, made = pcall(function() return require(source).Show(page.you, parts, { still = Glow.Still(), phone = Glow.Screen().phone, failed = instead }) end)
		end
		if ok and made then live = made else
			if source then warn("IconMenus.Limited character: " .. tostring(made)) end
			instead()
			return
		end
		local dark = Glow.New("Frame", { Name = "Dark", BackgroundColor3 = Color3.new(), BackgroundTransparency = 0, Position = UDim2.new(0, 0, 1, -44), Size = UDim2.new(1, 0, 0, 44), ZIndex = 4 }, page.you)
		Glow.New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.45), NumberSequenceKeypoint.new(1, 0.25) }) }, dark)
		local word = Glow.New("Frame", { Name = "Words", Position = UDim2.new(0, 0, 1, -34), Size = UDim2.new(1, 0, 0, 34), ZIndex = 5 }, page.you)
		M.Text(word, "This is you!", 21, 0, 6, 322)
	end
	local function perks()
		page.perks:ClearAllChildren()
		local list = Limited.Perks(picked)
		local gap = if #list > 5 then 4 else 7
		local h = math.min((HIGH - gap * (#list - 1)) / math.max(#list, 1), 72)
		for i, perk in ipairs(list) do
			local y = (i - 1) * (h + gap)
			local s = if #list > 5 then 27 else 44
			local face = M.Card(page.perks, "Perk" .. i, 0, y, 186, h, M.Of("Row"), false, nil, { at = { 28, h / 2 }, calm = false })
			M.Icon(face, perk[1], if #list > 5 then 9 else 7, (h - s) / 2, s)
			if #list > 5 then
				M.Text(face, perk[4], 17, 42, h / 2 - 8.5, 140, C.Coin, LEFT, { Name = "Word" })
			else
				M.Text(face, perk[2], 22.5, 56, h / 2 - 19, 126, C.Coin, LEFT, { Name = "Word" })
				M.Text(face, perk[3], 15, 56, h / 2 + 5, 126, nil, LEFT, { Name = "Line" })
			end
		end
	end
	local function buyButton(face: Instance, item, x: number, y: number, w: number, h: number)
		local text, robux, art, can = Limited.Button(ctx, item)
		local size = if robux then 23 elseif #text > 8 then 19 else 21
		local button, label = M.Button(face, "Buy", art, text, size, x, y, w, h, if can then function()
			api.once("buy" .. item.key, function() ctx.buy(item) end)
		end else nil)
		if robux then
			label.Position += UDim2.fromOffset(13, 0)
			Pieces.Icon("robux", C.White, { Name = "Robux", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, 5 - #text * size * 0.27, 0.5, 0), Size = UDim2.fromOffset(23, 23), ZIndex = label.ZIndex, Parent = label.Parent }):SetAttribute("KeepColor", true)
		end
		return button
	end
	local function offers()
		page.offers:ClearAllChildren()
		local list = shown()
		local gap = 9
		local h = math.min((HIGH - gap * (#list - 1)) / math.max(#list, 1), 149.5)
		for i, item in ipairs(list) do
			local mine = ctx.serial(item)
			local gone = not mine and not select(4, Limited.Button(ctx, item))
			local face = M.Card(page.offers, item.key, 0, (i - 1) * (h + gap), 260, h, M.Of(if item.includes then "best" else "Row"), false, function() pick(item) end, { picked = item == picked, at = false, calm = gone })
			local s = math.min(h - 14, 112)
			pictureOf(face, item, 7, (h - s) / 2, s, gone)
			local x = s + 14
			local w = 260 - x - 9
			local bh = if h > 120 then 42 else 36
			local by = h - bh - 11
			local extra = math.max(by - 51, 0) / 2 -- (a high card: name and line in the middle of their room)
			M.Text(face, nameOf(item), 24, x, 7 + extra, w, nil, nil, { Name = "Name" })
			local save = item.includes and not gone and ctx.saving(item)
			if save then
				local tag = Glow.New("Frame", { Name = "Save", Position = UDim2.fromOffset(x + w / 2 - 48, 31 + extra), Size = UDim2.fromOffset(96, 19) }, face)
				M.Plate(tag, "red", 19)
				M.Text(tag, "Save " .. Kit.Format(save), 15, 0, 3, 96)
			else
				local names = {}
				for _, part in ipairs(if item.includes then Limiteds.PartsOf(item) else {}) do table.insert(names, nameOf(part)) end
				M.Text(face, if mine and mine ~= 0 then "Your number: " .. mine elseif #names > 0 then table.concat(names, " + ") else KIND[item.kind] or item.kind or "", 15, x, 33 + extra, w, nil, nil, { Name = "Line" })
			end
			if mine then M.Text(face, "Yours!", 25, x, by + 6, w, GREEN, nil, { Name = "Owned" }) else buyButton(face, item, x, by, w, bh) end
		end
	end
	local function head()
		local sec, left = ctx.left(picked), select(2, ctx.state(picked))
		page.time.Text = if sec > 0 then "Gone in " .. Limited.Clock(sec) else "Over"
		page.count.Text = if left and sec > 0 then Kit.Format(left) .. " left" else ""
	end
	-- draws only what changed (your character stays while a price or the number left changes)
	paint = function()
		if not stage or not stage.Parent then return end
		local list = shown()
		if #list == 0 then return end
		if not table.find(list, picked) then -- (you just bought a part of the pack: show what is still for sale)
			picked = list[1]
			for _, item in ipairs(list) do if not ctx.serial(item) then picked = item break end end
		end
		local GuiService = game:GetService("GuiService")
		local on = GuiService.SelectedObject
		local name = on and on:IsDescendantOf(page.offers) and (if on.Name == "Buy" then on:FindFirstAncestorWhichIsA("GuiButton") else on).Name
		head()
		if page.shows ~= picked then
			page.shows = picked
			perks()
			hero()
		end
		local sign = { picked.key }
		for _, item in ipairs(list) do
			local text = Limited.Button(ctx, item)
			table.insert(sign, `{item.key} {text} {ctx.serial(item)} {item.includes and ctx.saving(item)}`)
		end
		local now = table.concat(sign, "|")
		if now ~= page.sign then
			page.sign = now
			offers()
			local again = name and page.offers:FindFirstChild(name)
			if again then GuiService.SelectedObject = again end
		end
	end
	local function draw(on: Frame)
		letGo()
		stage, page = on, {}
		local first = ctx.items()[1]
		-- the gold bar: the set's picture, its name, how long and how many (they start after Roblox's own buttons on a phone)
		local band = stage:FindFirstChild("Band")
		local x = if band then band.Position.X.Offset else 108
		local icon = stage:FindFirstChild("TitleIcon")
		if icon then
			icon.Image = ctx.art(first)
			local crop = first.page and first.page.title
			if crop then icon.ImageRectOffset, icon.ImageRectSize = Vector2.new(crop[1], crop[2]), Vector2.new(crop[3], crop[3]) end
			Glow.New("UICorner", { CornerRadius = UDim.new(1, 0) }, icon)
		end
		local old = stage:FindFirstChild("Title")
		if old then old.Parent = nil end
		local from = math.max(x + 68 + 186, 438)
		local small = from > 520
		if small then from = math.max(x + 68 + 150, 520) end
		local wide = 774 - from
		M.Text(stage, first.dropName or first.name, if small then 28 else 36, x + 68, if small then 13 else 9, from - x - 78, nil, LEFT, { Name = "Title" })
		local dark = Glow.New("Frame", { Name = "Dark", Position = UDim2.fromOffset(from, 8), Size = UDim2.fromOffset(wide, 39) }, stage)
		M.Mini(dark)
		local size = if small then 16.5 else 20
		page.time = M.Text(dark, "", size, 10, 19.5 - size / 2, wide * 0.6 - 10, C.Coin, nil, { Name = "Time" })
		page.count = M.Text(dark, "", size, wide * 0.6, 19.5 - size / 2, wide * 0.4 - 10, nil, nil, { Name = "Left" })
		local frame = M.Card(stage, "You", 24, TOP, 330, HIGH, M.Of("Row"), false, nil, { at = false })
		page.you = Glow.New("Frame", { Name = "Hero", ClipsDescendants = true, Position = UDim2.fromOffset(4, 5), Size = UDim2.fromOffset(322, 298) }, frame)
		page.perks = Glow.New("Frame", { Name = "Perks", Position = UDim2.fromOffset(364, TOP), Size = UDim2.fromOffset(186, HIGH) }, stage)
		page.offers = Glow.New("Frame", { Name = "Offers", Position = UDim2.fromOffset(560, TOP), Size = UDim2.fromOffset(260, HIGH) }, stage)
		paint()
	end
	local first = ctx.items()[1]
	api = M.Window(modal, { name = "Limited", title = " ", art = ctx.art(first), key = function() return "" end, draw = draw, closed = function()
		letGo()
		stage, page = nil, {}
	end })
	task.spawn(function() -- (the time, and an item whose time is over)
		while true do
			task.wait(1)
			if modal.isOpen() then paint() end
		end
	end)
	local out = { modal = modal, paint = function() if modal.isOpen() then paint() end end }
	function out.open(key: string?)
		local list = shown()
		picked = list[1]
		for _, item in ipairs(list) do if item.key == key then picked = item end end
		if modal.isOpen() then paint() else modal.open() end
		if modal.isOpen() then api.open() end -- (does nothing when it is drawn; a title screen that switched this window's screen on by itself must not leave it empty)
	end
	return out
end
return Limited
]=] },
	{ function() return S.UI.IconMenus end, "More", [=[
-- IconMenus.More: the More screen (was the small MORE drawer and the row of tiles at the top right). A card does exactly what its old button did.
-- ctx (UI/SideMenu): entries, footers, taps (LikeReward, Admin), look (Config/HudIcons Tiles), invitePercent(), pinned(entry) = it stands on the walking screen
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local UI = script.Parent.Parent
local M = require(script.Parent)
local UIBus = require(UI.UIBus)
local Kit = require(UI.Kit)
local C = M.Color

local More = {}
-- pill = a tile of the top right row (TopBar), tile = a tile of the old drawer (SideMenu), foot = a row under it
More.Cards = {
	{ word = "Daily", art = "gifts", color = M.Of("Daily"), pill = "Daily", also = "Quests" },
	{ word = "Xmas", art = "calendar", color = M.Of("Xmas"), pill = "Advent", aside = true }, -- (only when its tile has no room on the walking screen)
	{ word = "Pass", art = "starwings", color = M.Of("Pass"), pill = "XPass" },
	{ word = "Top", art = "trophy", color = M.Of("Top"), pill = "Players" },
	{ word = "Trainers", art = "whistle", color = M.Of("Trainers"), tile = "Trainers", footDot = "RollReady" },
	{ word = "Genes", art = "dna", color = M.Of("Genes"), tile = "Genetics" },
	{ word = "Crew", art = "flag", color = M.Of("Crew"), tile = "Crew" },
	{ word = "Stats", art = "star_blue", color = M.Of("Stats"), tile = "Stats" },
	{ word = "Poses", art = "screen", color = M.Of("Poses"), tile = "Emotes" },
	{ word = "Codes", art = "scroll", color = M.Of("Codes"), pill = "Home", straight = "OpenCodes" }, -- (IconRest: the Codes window itself; the old HOME board in the world had words too small for a phone)
	{ word = "Sound", art = "sound", color = M.Of("Sound"), own = "Sound" },
	{ word = "Settings", art = "gear", color = M.Of("Settings"), pill = "Settings" },
	{ word = "Free 1K", art = "coins", color = M.Of("Free 1K"), foot = "LikeReward", tap = "LikeReward" },
	{ word = "Admin", art = "gear", color = M.Of("Admin"), foot = "Admin", tap = "Admin" }, -- (only the owner's row shows)
}

function More.Start(ctx)
	local modal = Kit.Modal({ name = "MoreMenu", title = "More", width = 600, height = 290, displayOrder = 26 })
	table.insert(UIBus.CoverGuis, "MoreMenu")
	UIBus.RegisterPanel("MoreMenu", function() if modal.isOpen() then modal.close() end end)
	local Audio = require(Shared.Audio)
	local rest = require(Shared.Config.GlowUI).On("IconRest")
	local lastOn, lastEffects = 1, 1

	local function tileOf(id)
		for _, entry in ipairs(ctx.entries) do if entry.id == id and not entry.placeholder then return entry end end
		return nil
	end
	local function footOf(name)
		for _, f in ipairs(ctx.footers) do if f.frame.Name == name then return f.frame end end
		return nil
	end
	-- after the window has closed: the next one opens on a free screen
	local function go(fn)
		return function()
			Audio.PlayUI("Click")
			modal.close()
			task.defer(fn)
		end
	end
	-- the cards to show now: { word, art, color, dot, count, fn }
	local function list()
		local TopBar = require(UI.TopBar)
		local pills = TopBar.Entries or {}
		local out, used = {}, {}
		for _, card in ipairs(More.Cards) do
			local item = nil
			if card.pill then
				local entry = pills[card.pill]
				local hidden = UIBus.HudHidden and UIBus.HudHidden[card.pill]
				local away = entry and (entry.button:GetAttribute("SteppedAside") or (entry.button.Parent and entry.button.Parent.Name == "IconAway"))
				if entry and not hidden and (away or not card.aside) and (entry.button.Visible or entry.button:GetAttribute("SteppedAside")) then
					local other = card.also and tileOf(card.also)
					local n = (entry.count or 0) + (other and other.count or 0)
					item = { dot = entry.dot or n > 0, count = n, fn = go(if card.straight and rest then function() UIBus[card.straight]:Fire() end else TopBar.Taps[card.pill]) }
				end
			elseif card.tile then
				local entry = tileOf(card.tile)
				used[card.tile] = true
				if entry and not entry.hidden and not entry.locked and not ctx.pinned(entry) then
					local foot = card.footDot and footOf(card.footDot)
					item = { dot = entry.dot or entry.isNew or (foot ~= nil and foot.Visible), count = entry.count or 0, fn = go(if foot and foot.Visible and ctx.taps[card.footDot] then ctx.taps[card.footDot] else entry.tap) }
				end
			elseif card.foot then
				local frame = footOf(card.foot)
				if frame and frame.Visible and ctx.taps[card.tap] then item = { dot = card.tap == "LikeReward", count = 0, fn = go(ctx.taps[card.tap]) } end
			else
				local music, effects = Audio.GetVolumes()
				local on = music > 0 or effects > 0
				item = { off = not on, fn = function()
					if on then lastOn, lastEffects = music, effects end
					local m, e = if on then 0 else lastOn, if on then 0 else lastEffects
					Audio.SetVolumes(m, e)
					ReplicatedStorage.Remotes.PlayerAction:FireServer("SetSettings", { music = m, effects = e })
					Audio.PlayUI("Click")
				end }
			end
			if item then
				item.id = card.word
				item.word, item.art, item.color = if item.off then "Muted" else card.word, card.art, card.color
				table.insert(out, item)
			end
		end
		-- anything else the old drawer had (a new tile nobody told this list about): never lost
		for _, entry in ipairs(ctx.entries) do
			if not entry.placeholder and not entry.hidden and not entry.locked and not ctx.pinned(entry) and not used[entry.id] and string.sub(entry.id, 1, 4) ~= "More" and entry.id ~= "Quests" then
				table.insert(out, { id = entry.id, word = (ctx.look[entry.id] or {}).label or entry.id, art = (ctx.look[entry.id] or {}).image or "star_blue", color = M.Of("Other"), dot = entry.dot or entry.isNew, count = entry.count or 0, fn = go(entry.tap) })
			end
		end
		return out
	end

	local api
	api = M.Window(modal, { name = "More", title = "More", art = require(Shared.Config.IconArt).Button.More,
		key = function()
			local out = {}
			for _, item in ipairs(list()) do table.insert(out, item.word .. tostring(item.dot) .. tostring(item.count)) end
			local invite = footOf("InviteFriends")
			return table.concat(out, ",") .. tostring(invite ~= nil and invite.Visible)
		end,
		draw = function(stage)
			local cards = list()
			local cols = if #cards > 12 then 7 else 6
			local w = if cols == 7 then 105 else 123
			for i, item in ipairs(cards) do
				local x, y = 28 + (i - 1) % cols * (w + 10), 80 + (i - 1) // cols * 122
				local _, face = M.Tap(stage, "Card" .. item.id, x, y, w, 108, function()
					item.fn()
					api.refresh()
				end)
				M.Tint(face, item.color, nil, w, 108)
				M.Icon(face, item.art, w / 2 - 42, -12, 84, { ImageTransparency = if item.off then 0.55 else 0 })
				M.Text(face, item.word, if cols == 7 then 19 else 22, if M.Skin() then 9 else 4, 80, if M.Skin() then w - 18 else w - 8)
				if item.dot then M.Dot(face, w - 17, -8, if (item.count or 0) > 0 then tostring(math.min(item.count, 99)) else nil) end
			end
			local invite = footOf("InviteFriends")
			if invite and invite.Visible then
				M.Button(stage, "Main", "green", "Invite a friend +" .. ctx.invitePercent() .. "%", 22, 262, 326, 320, 48, go(function() UIBus.InviteFriends:Fire() end))
			end
		end })
	Players.LocalPlayer:GetAttributeChangedSignal("OnMachine"):Connect(function() if modal.isOpen() then modal.close() end end)
	Audio.VolumesChanged.Event:Connect(api.refresh)
	return { open = function()
		Audio.PlayUI("Click")
		UIBus.PanelOpened("MoreMenu")
		modal.open()
	end, close = function() if modal.isOpen() then modal.close() end end, modal = modal }
end
return More
]=] },
	{ function() return S.UI.IconMenus end, "Motion", [=[
-- IconMenus.Motion: what moves in every window. The ideas are the owner's tower defense menus (24 Dec), the code is ours.
-- One light over the ONE main button every 3 s, pictures that float against the tilt, bars that fill, coins that fly from your tap to your money, a big band.
-- Reduced Motion: nothing moves by itself. Slow device (under 38 frames): only what answers a tap. One loop for the whole game.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UI = script.Parent.Parent
local IconArt = require(UI.Parent.Config.IconArt)
local Paint = require(script.Parent.Paint)
local INK, WHITE = Color3.fromHex(Paint.Look.Ink), Color3.new(1, 1, 1)

local Motion = { Every = 3, Coins = 7, Hover = 1.05, Press = 0.92 }
local beat = 1 / 60 -- (how long a frame takes, on average)
local function New(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class)
	if item:IsA("GuiObject") then item.BackgroundTransparency, item.BorderSizePixel = 1, 0 end
	for key, value in pairs(props) do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
function Motion.Still(): boolean return require(UI.Theme).ReducedMotion() == true end
function Motion.Rich(): boolean return beat < 1 / 38 and not Motion.Still() end
local function go(item: Instance, seconds: number, goal, style: Enum.EasingStyle?, way: Enum.EasingDirection?, wait: number?): Tween
	local tween = TweenService:Create(item, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out, 0, false, wait or 0), goal)
	tween:Play()
	return tween
end

-- the window that is open now: the tilted plate, or a flat one
function Motion.Open(): Instance?
	local player = Players.LocalPlayer
	local all = player and player:FindFirstChildOfClass("PlayerGui")
	if not all then return nil end
	local tilted = all:FindFirstChild("MenuPlate")
	if tilted then return tilted end
	if player:GetAttribute("WindowOpen") ~= true then return nil end
	for _, gui in ipairs(all:GetChildren()) do if gui:IsA("ScreenGui") and gui.Enabled and gui:GetAttribute("KitWindow") then return gui end end
	return nil
end
local function shown(item: Instance?, root: Instance): boolean
	while item and item ~= root do
		if item:IsA("GuiObject") and not item.Visible then return false end
		item = item.Parent
	end
	return item == root
end

------------------------------------------------------------------ the light over the one main button
-- the green button that is clearly the biggest (three equal ones, or a page of switches: none is the main one)
function Motion.Main(root: Instance): GuiObject?
	local best, most, second = nil, 0, 0
	for _, face in ipairs(root:GetDescendants()) do
		if face:GetAttribute("Go") == true and face:IsA("GuiObject") and shown(face, root) then
			if face.Parent and face.Parent.Name == "Main" then return face end
			local size = face.AbsoluteSize.X * face.AbsoluteSize.Y
			if size > most then best, most, second = face, size, most elseif size > second then second = size end
		end
	end
	return if most > second * 1.15 then best else nil
end
function Motion.Sweep(face: GuiObject)
	local light = New("Frame", { Name = "Shine", BackgroundColor3 = WHITE, BackgroundTransparency = 0, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 30001 }, face)
	local fade = New("UIGradient", { Rotation = 18, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) }, light)
	go(fade, 0.8, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Connect(function() light:Destroy() end)
end

------------------------------------------------------------------ pictures float against the tilt (Tilt asks each frame)
local floats = setmetatable({}, { __mode = "k" })
function Motion.Float(item: GuiObject, by: number) floats[item] = { by = by } end
function Motion.Drift(gui: Instance, x: number, y: number)
	for item, f in pairs(floats) do
		if item:IsDescendantOf(gui) then
			if item.Position ~= f.last then f.at = item.Position end -- (somebody else moved it: that is its place now)
			item.Position = f.at + UDim2.fromOffset(-x * f.by, -y * f.by * 0.7)
			f.last = item.Position
		end
	end
end

------------------------------------------------------------------ bars fill smoothly: from what they showed before; from nothing when the window opens
local shares, running = {}, setmetatable({}, { __mode = "k" })
function Motion.Fresh() table.clear(shares) end
function Motion.Fill(part: GuiObject, key: string, share: number, least: number)
	local from = shares[key] or 0
	shares[key] = share
	local goal = UDim2.fromScale(math.max(share, least), 1)
	if running[part] then running[part]:Cancel() running[part] = nil end
	if math.abs(share - from) < 0.01 or Motion.Still() then part.Size = goal return end
	part.Size = UDim2.fromScale(math.max(from, least), 1)
	running[part] = go(part, 0.45, { Size = goal })
end

------------------------------------------------------------------ money
-- where the last tap or click was, in pixels of the whole screen
local tap, tapped = Vector2.zero, -10
local function layer(): (Instance, Vector2)
	local open = Motion.Open()
	if open and open.Name == "MenuPlate" then return open, Vector2.zero end -- (it tilts with the window)
	local all = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = all:FindFirstChild("MenuMotion")
	if not gui then
		gui = New("ScreenGui", { Name = "MenuMotion", DisplayOrder = 90, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
		gui:SetAttribute("Dressed", true)
		gui.Parent = all
	end
	return gui, gui.AbsolutePosition
end
-- your money in the open window: the number in the title bar
local function purse(root: Instance?): Vector2?
	for _, name in ipairs({ "Amount", "Coins" }) do
		local item = root and root:FindFirstChild(name, true)
		if item and item:IsA("GuiObject") and shown(item, root :: Instance) and item.AbsoluteSize.X > 0 then
			local corner = if (root :: Instance).Name == "MenuPlate" then Vector2.zero else (root :: any).AbsolutePosition
			return item.AbsolutePosition - corner + Vector2.new(if name == "Amount" then -14 else 14, item.AbsoluteSize.Y / 2)
		end
	end
	return nil
end
local flew = -10
-- coins jump out of the place you tapped and fly to your money; a window that shows no money: they jump up and fade
function Motion.Fly(from: Vector2?)
	if os.clock() - flew < 1 then return end
	flew = os.clock()
	if Motion.Still() then return end
	local at, home, to = from or tap, layer(), purse(Motion.Open())
	local s = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 420, 1, 1.8)
	for i = 1, if beat < 1 / 38 then Motion.Coins else 3 do
		local coin = New("ImageLabel", { Name = "FlyCoin", Image = IconArt.Get("coins") or "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(at.X, at.Y), Size = UDim2.fromOffset(26 * s, 26 * s), ZIndex = 32000 }, home)
		local out = at + Vector2.new(math.random(-46, 46), math.random(-44, 14)) * s
		go(coin, 0.16, { Position = UDim2.fromOffset(out.X, out.Y) })
		task.delay(0.16 + i * 0.03, function()
			local last
			if to then last = go(coin, 0.3, { Position = UDim2.fromOffset(to.X, to.Y), Size = UDim2.fromOffset(16 * s, 16 * s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			else last = go(coin, 0.45, { Position = UDim2.fromOffset(out.X, out.Y - 60 * s), ImageTransparency = 1 }) end
			last.Completed:Connect(function() coin:Destroy() end)
		end)
	end
end
-- "+2K" rises from the tap
function Motion.Plus(text: string)
	local home = layer()
	local s = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 420, 1, 1.8)
	local word = New("TextLabel", { Name = "Plus", Text = text, FontFace = Paint.Font, TextSize = 30 * s, TextColor3 = Color3.fromHex("#FFE14F"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(tap.X, tap.Y - 34 * s), Size = UDim2.fromOffset(200, 40), ZIndex = 32001 }, home)
	word:SetAttribute("KeepLook", true)
	local edge = New("UIStroke", { Color = INK, Thickness = 2.4 * s, LineJoinMode = Enum.LineJoinMode.Round }, word)
	if not Motion.Still() then go(word, 0.8, { Position = UDim2.fromOffset(tap.X, tap.Y - 74 * s) }) end
	go(word, 0.3, { TextTransparency = 1 }, nil, nil, 0.7).Completed:Connect(function() word:Destroy() end)
	go(edge, 0.3, { Transparency = 1 }, nil, nil, 0.7)
end
-- the number in the title bar counts up from what it showed last
local last: number? = nil
function Motion.Money(label: TextLabel)
	local ok, now = pcall(function() return require(UI.Parent.ClientData).Get().coins end)
	if not ok or type(now) ~= "number" then return end
	local from, text = last, label.Text
	last = now
	if not from or from >= now or Motion.Still() then return end
	task.spawn(function()
		local short, began = require(UI.Kit).Short, os.clock()
		while label.Parent do
			local a = math.min((os.clock() - began) / 0.6, 1)
			if a >= 1 then break end
			label.Text = short(math.floor(from + (now - from) * (1 - (1 - a) ^ 2)))
			RunService.RenderStepped:Wait()
		end
		if label.Parent then label.Text = text end
	end)
end

------------------------------------------------------------------ the big band: opens from the middle, the word lands on it. Only for a big moment
local turn = 0
function Motion.Band(text: string, color: Color3)
	turn += 1
	local mine, all = turn, Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local old = all:FindFirstChild("MenuBand")
	if old then old:Destroy() end
	local gui = New("ScreenGui", { Name = "MenuBand", DisplayOrder = 95, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	gui:SetAttribute("Dressed", true)
	gui.Parent = all
	local s = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 420, 0.9, 1.8)
	local still = Motion.Still()
	local band = New("Frame", { Name = "Band", BackgroundColor3 = INK, BackgroundTransparency = 0.12, ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.44), Size = UDim2.new(if still then 1 else 0.2, 0, 0, 86 * s) }, gui)
	New("ImageLabel", { Name = "Brushed", Image = IconArt.Shape.brushed, ImageTransparency = 0.6, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(Paint.Look.Brushed.tile * s, Paint.Look.Brushed.tile * s), Size = UDim2.fromScale(1, 1) }, band)
	for _, y in ipairs({ 0, 1 }) do New("Frame", { Name = "Edge", BackgroundColor3 = color, BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.new(1, 0, 0, 5 * s), ZIndex = 2 }, band) end
	local word = New("TextLabel", { Name = "Word", Text = text, FontFace = Paint.Font, TextSize = 48 * s, TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.44, 5 * s), Size = UDim2.new(1, 0, 0, 60 * s), ZIndex = 3 }, gui)
	New("UIStroke", { Color = INK, Thickness = 4 * s, LineJoinMode = Enum.LineJoinMode.Round }, word)
	if not still then
		local size = New("UIScale", { Scale = 1.5 }, word)
		go(band, 0.2, { Size = UDim2.new(1, 0, 0, 86 * s) })
		go(size, 0.2, { Scale = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	task.delay(1.4, function()
		if mine ~= turn then return end
		word:Destroy()
		if not still then
			go(band, 0.12, { Size = UDim2.new(0, 0, 0, 86 * s) })
			task.wait(0.12)
		end
		gui:Destroy()
	end)
end

------------------------------------------------------------------ once, when Kit is ready
local started = false
function Motion.Start(Kit)
	if started or not RunService:IsClient() then return end
	started = true
	RunService.Heartbeat:Connect(function(dt) beat += (math.min(dt, 0.2) - beat) * 0.03 end)
	UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then tap, tapped = UserInputService:GetMouseLocation(), os.clock()
		elseif input.UserInputType == Enum.UserInputType.Touch then tap, tapped = Vector2.new(input.Position.X, input.Position.Y) - game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min, os.clock() end
	end)
	-- (a claim in an open window: the same coins, but to the money of that window)
	local burst = Kit.CoinBurst
	function Kit.CoinBurst(from)
		if not Motion.Open() then return burst(from) end
		Kit.LastCoinFly = os.clock()
		Motion.Fly(if os.clock() - tapped < 2.5 then nil else workspace.CurrentCamera.ViewportSize / 2)
	end
	task.spawn(function()
		local data = require(UI.Parent.ClientData)
		local had = nil
		data.Changed:Connect(function(path)
			if type(path) ~= "table" or path[1] ~= "coins" then return end
			local now = data.Get().coins
			local more = if type(now) == "number" and type(had) == "number" then now - had else 0
			had = now
			if more > 0 and os.clock() - tapped < 2.5 and Motion.Open() then
				Motion.Fly()
				Motion.Plus("+" .. Kit.Short(more))
			end
		end)
		local ok, now = pcall(function() return data.Get().coins end)
		if ok then had = now end
	end)
	task.spawn(function()
		while true do
			task.wait(Motion.Every)
			local root = if Motion.Rich() then Motion.Open() else nil
			local face = root and Motion.Main(root)
			if face then Motion.Sweep(face) end
		end
	end)
end
return Motion
]=] },
	{ function() return S.UI.IconMenus end, "Paint", [=[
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
M.Look = LOOK
local INK = Color3.fromHex(LOOK.Ink)
M.Ink = INK
-- colours of words and small marks. A plate, card, bar or band never takes one of these: it asks Paint.Of
M.Color = { Red = Color3.fromHex("#FF5A4A"), Blue = Color3.fromHex("#4AA3FF"), Purple = Color3.fromHex("#A878FF"), Gold = Color3.fromHex("#FFC23D"),
	Orange = Color3.fromHex("#FF8A3A"), Green = Color3.fromHex("#3DDC97"), Coin = Color3.fromHex("#FFD84A"), Warm = Color3.fromHex("#FFB35C"), Sky = Color3.fromHex("#8FD0FF"),
	White = Color3.new(1, 1, 1), Quiet = Color3.fromHex("#C3C8D2") }
M.Font = Font.new(LOOK.Letters.Family)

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
	local t = PLATE[color:ToHex()] or { STEEL[1], STEEL[2], STEEL[3], rim = M.Tell(color), wide = 1.7 }
	if not dim then return t end
	local ink = Color3.fromHex(LOOK.DimInk)
	return { t[1]:Lerp(ink, LOOK.Dim), t[2]:Lerp(ink, LOOK.Dim), t[3]:Lerp(ink, LOOK.Dim), rim = t.rim, wide = t.wide }
end
-- the fill of a bar: gold in the whole game, green when it is full of something you can take
function M.Fill(go: boolean?): ColorSequence
	local t = tones(M.Of(if go then "go" else "bar"))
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
		if not look.dim then New("ImageLabel", { Name = "Light", Image = GlowUI.Art.soft, ImageTransparency = 1 - LOOK.Light, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2.9, R * 2.9) }, inside) end
		New("ImageLabel", { Name = "Relief", Image = IconArt.Shape.relief, AnchorPoint = mid.AnchorPoint, Position = mid.Position, Size = UDim2.fromOffset(R * 2, R * 2) }, inside)
	end
	if look.foot and (h / k >= 76 or look.button) then
		local from = if look.button then LOOK.Button.foot elseif w < h * 1.35 and math.min(w, h) < 170 then 0.56 elseif w > h then 0.62 else 0.6
		local foot = New("Frame", { Name = "Foot", BackgroundColor3 = INK, BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1) }, inside)
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(from, 1), NumberSequenceKeypoint.new(from + 0.3, 1 - LOOK.Foot), NumberSequenceKeypoint.new(1, 1 - LOOK.Foot) }) }, foot)
	end
	local rk = (look.rimK or 0.25) * k * (if look.ready then 2 else t.wide or 1)
	local rim = stretch(face, "Rim", IconArt.Shape.rim, Rect.new(80, 80, 96, 96), rk, e, e, e, e, 16 * rk)
	rim.ImageColor3, rim.ImageTransparency = if look.ready then Color3.fromHex(LOOK.Ready) else t.rim or t[1]:Lerp(WHITE, 0.25), 1 - (if look.dim then LOOK.Edge.dim else look.rim or LOOK.Edge.card)
end
M.SteelPlate = steel
-- a card in one of the colours
function M.Card(face: Instance, color: Color3, w: number, h: number, look)
	steel(face, tones(color, look.dim), w, h, { k = look.k, r = look.r, dim = look.dim, at = look.at, foot = look.foot ~= false, button = look.button, ready = look.ready, down = look.down or (if math.min(w, h) > 90 then LOOK.Down.big else LOOK.Down.small) })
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
	local rubber = tile(parent, "Rubber", IconArt.Shape.rubber, LOOK.Rubber, 0)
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
	local L = LOOK.Letters
	local base, mine = nil, nil -- the size asked for (in these letters), the size it has now
	local pad, top = nil, 0
	local seen, asked = nil, nil -- (asked: the size a script wrote last)
	if label:IsA("TextLabel") and not label:FindFirstChildWhichIsA("GuiObject") and label.TextYAlignment ~= Enum.TextYAlignment.Bottom then
		pad = label:FindFirstChildOfClass("UIPadding")
		if pad then top = pad.PaddingTop.Offset else pad = New("UIPadding", { Name = "Chunky" }, label) end
	end
	local function set(size: number)
		size = math.floor(size + 0.01) -- (Roblox keeps whole sizes only: 20.5 came back as 20, looked like someone else's change and shrank the word twice)
		mine = size
		if math.abs(label.TextSize - size) > 0.01 then label.TextSize = size end
		if pad then pad.PaddingTop = UDim.new(0, top + math.floor(size * 0.27 + 0.5)) end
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
				base = math.min(limit.MaxTextSize, high) / 1.219
				limit:Destroy()
				label.TextWrapped = false
				set(base)
				label.TextScaled = false
			else
				if limit and limit.MinTextSize > 8 then limit.MinTextSize = 8 end
				if pad and auto == Enum.AutomaticSize.None then
					pad.PaddingTop = UDim.new(0.18, top)
					-- (two lines need all the room)
					if label.TextFits == false or label.TextBounds.Y > label.AbsoluteSize.Y * 0.8 then pad.PaddingTop = UDim.new(0.04, top) end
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
			size = math.floor(math.min(size, mine * (button.AbsoluteSize.X - other - 8 * k) / label.TextBounds.X, button.AbsoluteSize.Y / k * 0.74) * 2) / 2
			if size > mine + 0.4 then set(size) end
		elseif auto == Enum.AutomaticSize.None then
			if label.TextTruncate ~= Enum.TextTruncate.None then label.TextTruncate = Enum.TextTruncate.None end
			if not label.TextWrapped then
				size = math.max(math.min(size, math.max(base, high / 0.72)), math.min(base, 9))
				local bounds = label.TextBounds.X
				if bounds > 1 then size = math.min(size, mine * (wide + 1) / bounds) end
				if size < 9 and base > 9 then
					size = 9
					label.TextTruncate = Enum.TextTruncate.AtEnd
				end
				set(math.floor(size * 2) / 2)
			else
				-- (more lines: the biggest of a few sizes that fits)
				local keep = pad and pad.PaddingTop
				for _, try in ipairs({ size, math.max(size - 1, base), base, base * 0.9, base * 0.8, base * 0.7 }) do
					set(math.max(math.floor(try * 2) / 2, math.min(base, 8.5)))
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
			if pad and label.AutomaticSize == Enum.AutomaticSize.None then pad.PaddingTop = UDim.new(0.18, top) end
			seen, asked = nil, nil
		else
			local size = label.TextSize
			if mine and math.abs(size - mine) < 0.6 then return end
			if mine and size == asked then return set(mine) end -- (25 Dec: the same size again, some scripts write it every 0.2 s: the word keeps the size that fits)
			asked = size
			base = math.max(math.floor(size / 1.219 + 0.5), math.min(size, L.Least))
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
return M
]=] },
	{ function() return S.UI.IconMenus end, "Poses", [=[
-- IconMenus.Poses (25 Dec, owner's yes): eight big colour cards on the right, YOU on the left. The camera turns to your real character (like the Body window);
-- a tap = you hit the pose at once, the window stays open. No ViewportFrame and no body picture. EmoteClient keeps the poses themselves (ctx).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local ClearShot = require(script.Parent.Parent.ClearShot)
local C = M.Color
local Poses = {}
Poses.Look = { FrontDoubleBiceps = "bolt", FrontLatSpread = "wing", SideChest = "shield", AbsAndThigh = "fire",
	MostMuscular = "star_fire", BackDoubleBiceps = "dumbbell_red", HighFive = "heart", VictoryWave = "trophy" }
local FROM = 400 -- the window's left edge on the 844 px stage: you stand left of it
local WAIT = 1.05 -- (the server takes one pose a second: a faster tap waits its turn, the last one counts)

------------------------------------------------------------------ the camera
local player = Players.LocalPlayer
local cam = nil -- { type, cframe, dir, size, follow, conn }
local function rootOf(character: Model?): BasePart? return character and character:FindFirstChild("HumanoidRootPart") :: any end
-- where the camera stands: you fill the room left of the window (share = that room's part of the screen); while Coach Dex talks his box has the bottom of it
local function view(share: number): CFrame?
	local c = cam
	local root = rootOf(player.Character)
	local camera = workspace.CurrentCamera
	if not c or not root or not camera then return nil end
	local tall = math.tan(math.rad(camera.FieldOfView / 2))
	local wide = tall * camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
	local top, bottom = 0.14, if require(script.Parent.Parent.UIBus).TourRunning then 0.72 else 0.94
	local far = math.max(c.size.Y / (2 * tall * (bottom - top)), c.size.X * 1.55 / (2 * wide * share)) + c.size.Z / 2
	local target = root.Position + Vector3.new(0, c.size.Y * 0.03, 0)
	far = math.max(math.min(far, c.follow.free(target, target + c.dir * (far + 1)) - 0.6), 3)
	local at = CFrame.lookAt(target + c.dir * far, target)
	-- (turned a little to the right and up or down, so you stand in the middle of your room)
	return CFrame.lookAt(at.Position, target + at.RightVector * far * wide * (1 - share) + Vector3.yAxis * far * tall * ((top + bottom) - 1))
end
local function face()
	local root, humanoid = rootOf(player.Character), player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not cam or not root or root.Anchored or not humanoid or humanoid.Sit then return end
	root.CFrame = CFrame.lookAt(root.Position, root.Position + cam.dir)
end
function Poses.Hide()
	local was = cam
	if not was then return end
	cam = nil
	was.conn:Disconnect()
	was.follow.restore()
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Scriptable then
		camera.CFrame = was.cframe
		camera.CameraType = was.type
	end
	-- (the pose goes on after the window: its name and "Move or jump to stop" come back)
	local name = player.PlayerGui:FindFirstChild("PoseName")
	local held = player.Character and player.Character:GetAttribute("Pose")
	if name and was.name and held and held ~= "" then name.Enabled = true end
end
-- share() = the part of the screen left of the window
function Poses.Show(modal, share: () -> number): boolean
	local camera, root = workspace.CurrentCamera, rootOf(player.Character)
	if cam then return true end
	if not camera or not root or player:GetAttribute("OnMachine") == true or camera.CameraType == Enum.CameraType.Scriptable then return false end
	local character = player.Character :: Model
	local flat = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	flat = if flat.Magnitude > 0.1 then flat.Unit else Vector3.new(0, 0, -1)
	local size = character:GetExtentsSize()
	-- in front of you; a wall there = another side. A machine or person still in the way is not drawn on your screen while the window is open
	local reach = size.Y * 1.3 + 4
	local shots = {}
	for _, turn in ipairs({ 0, 40, -40, 80, -80, 130, -130, 180 }) do
		local dir = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(turn)) * flat
		table.insert(shots, { eye = root.Position + dir * reach, dir = dir })
	end
	local follow = ClearShot.Follow(character, shots, reach)
	local best = follow.shot.dir
	local before = { type = camera.CameraType, cframe = camera.CFrame, dir = best, size = size, follow = follow, name = false }
	cam = before
	camera.CameraType = Enum.CameraType.Scriptable
	face()
	local from, began, still = camera.CFrame, os.clock(), Glow.Still()
	local lastPose, looked = "", 0
	before.conn = RunService.RenderStepped:Connect(function()
		-- (another camera took over, or you are gone: let go)
		if camera.CameraType ~= Enum.CameraType.Scriptable or workspace.CurrentCamera ~= camera then return Poses.Hide() end
		local backdrop = modal.gui:FindFirstChild("Backdrop")
		if backdrop then backdrop.BackgroundTransparency = 1 end
		local blur = game:GetService("Lighting"):FindFirstChild("ModalBlur")
		if blur then blur.Size = 0 end
		local name = player.PlayerGui:FindFirstChild("PoseName")
		if name and name.Enabled then name.Enabled, before.name = false, true end -- (the picked card says it)
		local pose = player.Character and player.Character:GetAttribute("Pose") or ""
		if pose ~= lastPose then
			lastPose = pose
			if pose ~= "" then face() end -- (PoseClient turned you along the camera's line; look into it)
		end
		local want = view(share())
		if not want then return end
		if os.clock() - looked > 0.2 then
			looked = os.clock()
			follow.step(want.Position)
		end
		local t = if still then 1 else math.clamp((os.clock() - began) / 0.45, 0, 1)
		camera.CFrame = if t >= 1 then want else from:Lerp(want, 1 - (1 - t) ^ 2)
	end)
	return true
end
player.CharacterRemoving:Connect(Poses.Hide)

------------------------------------------------------------------ the window
-- ctx: modal, list (Config/ShowOff.Emotes), use(id)
function Poses.Start(ctx)
	local api
	local faces, picked, sent, waiting, turn = {}, nil, 0, nil, 0
	local function pick(id: string?)
		picked = id
		for name, card in pairs(faces) do
			for _, part in ipairs({ "Ring", "halo" }) do
				local item = card:FindFirstChild(part)
				if item then item.Visible = name == id end
			end
		end
	end
	local function send(id: string)
		sent = os.clock()
		ctx.use(id)
	end
	local function hit(emote)
		api.click()
		pick(emote.id)
		turn += 1
		local mine = turn
		local left = sent + WAIT - os.clock()
		if left <= 0 then send(emote.id) else
			local first = waiting == nil
			waiting = emote.id
			if first then
				task.delay(left, function()
					local id = waiting
					waiting = nil
					if id and ctx.modal.isOpen() then send(id) end
				end)
			end
		end
		if emote.seconds then task.delay(emote.seconds + math.max(left, 0), function() if turn == mine then pick(nil) end end) end
	end
	api = M.Window(ctx.modal, { name = "Poses", title = "Poses", art = "screen", from = FROM, flat = true,
		key = function() return "" end,
		opening = function() return Poses.Show(ctx.modal, function() return api.free or 0.48 end) end,
		closed = function()
			table.clear(faces)
			picked, waiting = nil, nil
			Poses.Hide()
		end,
		draw = function(stage)
			table.clear(faces)
			for i, emote in ipairs(ctx.list) do
				local look = Poses.Look[emote.id] or "star_blue"
				local x, y = FROM + 10 + (i - 1) % 2 * 212, 64 + (i - 1) // 2 * 79
				local card = M.Card(stage, emote.id, x, y, 204, 73, M.Of("Pose"), false, function() hit(emote) end, { at = { 38, 36 }, picked = true })
				faces[emote.id] = card
				M.Icon(card, look, 6, 5, 62)
				-- (two lines: the last word stands under the others)
				local words = string.gsub(emote.name, " (%S+)$", "\n%1")
				M.Text(card, words, 17.5, 74, 0, 126, nil, Enum.TextXAlignment.Left, { TextWrapped = false, Size = UDim2.fromOffset(126, 73), Position = UDim2.fromOffset(74, 0), TextYAlignment = Enum.TextYAlignment.Center })
			end
			pick(picked)
			Glow.New("Frame", { Name = "DexSpot", Position = UDim2.fromOffset(0, 288), Size = UDim2.fromOffset(FROM - 6, 100) }, stage) -- (his box: under you, never over the cards or the title)
		end })
	-- the pose let go (you walked, or its time was up): no card is lit
	local function watch(character: Model)
		character:GetAttributeChangedSignal("Pose"):Connect(function()
			local pose = character:GetAttribute("Pose")
			if (pose == nil or pose == "") and picked and not (Poses.Timed and Poses.Timed[picked]) and os.clock() - sent > 0.5 then pick(nil) end
		end)
		local humanoid = character:WaitForChild("Humanoid", 20)
		if humanoid then humanoid.Died:Connect(function() if ctx.modal.isOpen() then ctx.modal.close() end end) end
	end
	Poses.Timed = {}
	for _, emote in ipairs(ctx.list) do if emote.seconds then Poses.Timed[emote.id] = true end end
	if player.Character then task.spawn(watch, player.Character) end
	player.CharacterAdded:Connect(function(character)
		Poses.Hide()
		if ctx.modal.isOpen() then ctx.modal.close() end
		watch(character)
	end)
	player:GetAttributeChangedSignal("OnMachine"):Connect(function() if player:GetAttribute("OnMachine") == true then Poses.Hide() end end)
	return api
end
return Poses
]=] },
	{ function() return S.UI.IconMenus end, "Road", [=[
-- IconMenus.Road (25 Dec, owner on the drawing: "Yes, build it"; switch IconRoad): ONE road. Your Growth Spurts, then the Hall of Fame, then its stars (the old Star Track). Drawing: Art/UIKit/rework_25dec.
-- Before the last spurt no Hall and no star is on it; whoever has a star already keeps seeing them. It only DRAWS: what a stop opens comes from Config/Progression, the stars from Config/HallOfFame.
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Progression = require(Shared.Config.Progression)
local HallOfFame = require(Shared.Config.HallOfFame)
local C, LEFT = M.Color, Enum.TextXAlignment.Left
local Road = {}
local WIDE, STEP, HIGH = 141, 150, 214 -- a card, from card to card, how high (stage px): half a card looks out at the right, so you see it goes on

------------------------------------------------------------------ what is on the road
-- the picture of a thing that opens, best first: { part of its id, picture }
local KINDS = { { "^Gym", "barbell" }, { "^Beat", "shield" }, { "^Skin", "gifts" }, { "^Show", "trophy" }, { "^TrainerSlot", "whistle" }, { "^LockTrainer", "whistle" }, { "^LockGenetics", "dna" }, { "^LockAuras", "star_fire" }, { "^Division", "trophy" },
	{ "^LockSupp", "shaker" }, { "^LockItems", "gymbag" }, { "^LockDaily", "calendar" }, { "^LockCrew", "flag" }, { "^LockPoses", "screen" }, { "^StarterGym", "dumbbell" }, { "", "chest_open" } }
local GIFT = { "gift_red", "gift_green", "gift_purple" }
-- "Beat Benny (x1.10 strength)" -> "Beat Benny", "CLAY skin" -> "Clay skin"
local function plain(text: string): string
	text = string.gsub(text, "%s*%b()", "")
	return (string.gsub(text, "^(%u)(%u+) skin$", function(a, b) return a .. string.lower(b) .. " skin" end))
end
local function opens(stop): (string, string)
	local list, skins = {}, 0
	for order, item in ipairs(stop.items) do
		for rank, kind in ipairs(KINDS) do
			if string.find(item.id, kind[1]) then
				table.insert(list, { rank = rank, order = order, art = kind[2], text = plain(item.text) })
				if kind[1] == "^Skin" then skins += 1 end
				break
			end
		end
	end
	table.sort(list, function(a, b) return if a.rank ~= b.rank then a.rank < b.rank else a.order < b.order end)
	if #list == 0 then return "bolt", "You grow taller!" end
	local art = list[1].art
	if art == "gifts" and skins == 1 then art = GIFT[stop.n % 3 + 1] end
	return art, list[1].text .. (if list[2] then " and " .. list[2].text else "")
end
local function times(exp: number): string return (string.gsub(string.format("%.2f", 1 + exp), "%.?0+$", "")) .. "x EXP" end
local function star(n: number)
	local now, before = HallOfFame.Perks(n), HallOfFame.Perks(n - 1)
	local short, art, words = "More EXP", "star_blue", { times(now.exp) }
	if now.coins > before.coins then
		short = "+" .. math.floor(now.coins * 100 + 0.5) .. "% coins"
		table.insert(words, short)
	end
	for _, reward in ipairs(HallOfFame.TrackRow(n).rewards) do
		if string.find(reward.text, " aura$") then
			art, short = "star_fire", "New aura"
			table.insert(words, 2, reward.text)
		elseif not string.find(reward.text, "Alter") then table.insert(words, reward.text) end
	end
	return { id = "Star" .. n, star = n, name = "Star " .. n, line = short, art = art, says = table.concat(words, ", ", 1, math.min(#words, 2)) }
end
-- -> the stops in order, and the number of the one you are on. A stop: { id, name, line, art, says, spurt or star = its number }
function Road.List(data): ({ any }, number)
	local spurts, stars = tonumber(data.growthSpurts) or 0, HallOfFame.StarsOf(data)
	local list, at = {}, 1
	for _, stop in ipairs(Progression.Stops()) do
		if stop.kind == "start" or stop.kind == "spurt" then
			local art, says = opens(stop)
			table.insert(list, { id = stop.id, spurt = stop.n, name = if stop.kind == "start" then "Start" else "Spurt " .. stop.n, line = (string.gsub(Progression.HeightText(stop), " %(.+%)$", "")), art = art, says = says })
			if stop.n <= spurts then at = #list end
		end
	end
	if stars > 0 or HallOfFame.Qualified(data) then
		table.insert(list, { id = "HallOfFame", star = 1, hall = true, name = "Hall of Fame", line = "Star 1", art = "crown", says = "Your statue, " .. times(HallOfFame.Perks(1).exp) .. ", gold bars. You keep everything!" })
		for n = 2, math.max(HallOfFame.TrackLength, stars + 3) do table.insert(list, star(n)) end
		for i, one in ipairs(list) do if one.star and one.star <= stars then at = i end end
	end
	return list, at
end

------------------------------------------------------------------ the window
-- ctx: data(), share(spurt) -> 0..1 of the way to that spurt, train(), hall()
function Road.Start(ctx)
	local modal = Kit.Modal({ name = "RoadPage", title = "Your road", icon = "star", width = 770, height = 290 })
	local api, picked, place, toStars
	-- how far the next stop is, and what its button does: share or nil, state word, button word, button
	local function next_(one, data): (number?, string?, string?, (() -> ())?)
		if one.hall then
			if HallOfFame.CanEnter(data) then return nil, "Ready!", "Go", ctx.hall end
			return nil, nil, nil, nil
		end
		if one.star then
			if type(data.fame) == "table" and data.fame.legend == true then return (HallOfFame.TrainProgress(data)), nil, "Train", ctx.train end
			return nil, "Next", nil, nil
		end
		local share = ctx.share(one.spurt)
		if share >= 1 then return nil, "Ready!", "Grow", ctx.train end
		return share, nil, "Train", ctx.train
	end
	local function draw(stage: Frame)
		local data = ctx.data()
		if not data then return end
		local list, at = Road.List(data)
		local hallAt
		for i, one in ipairs(list) do if one.hall then hallAt = i end end
		local now = picked and list[picked] and picked or math.min(at + 1, #list)
		-- the road
		local grid = Glow.New("ScrollingFrame", { Name = "Road", Position = UDim2.fromOffset(16, 58), Size = UDim2.fromOffset(812, 240), ScrollBarThickness = 5, ScrollBarImageColor3 = C.Quiet, ScrollBarImageTransparency = 0.2,
			ScrollingDirection = Enum.ScrollingDirection.X, ClipsDescendants = true, CanvasSize = UDim2.fromOffset(#list * STEP + 14, 0) }, stage)
		local made = {}
		local function card(i: number)
			local one = list[i]
			local x = 10 + (i - 1) * STEP
			if i < #list then
				local link = Glow.New("Frame", { Name = "Link", BackgroundColor3 = Color3.fromHex("#06070A"), BackgroundTransparency = 0, Position = UDim2.fromOffset(x + WIDE - 2, 106), Size = UDim2.fromOffset(STEP - WIDE + 4, 12) }, grid)
				Glow.New("Frame", { Name = "On", BackgroundColor3 = if i < at then C.Gold else Color3.fromHex("#3A4152"), BackgroundTransparency = 0, Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 6) }, link)
			end
			local isNext = i == at + 1
			local far = i > at + 1
			local face = M.Card(grid, one.id, x, 8, WIDE, HIGH, M.Of(if isNext then "best" else "Row"), isNext, function()
				api.click()
				picked = if isNext then nil else i
				api.refresh()
			end, { at = { WIDE / 2, 66 }, picked = i == (picked or at), calm = far })
			M.Icon(face, one.art, (WIDE - 88) / 2, 18, 88, { Name = "Picture", ImageTransparency = if far then 0.45 else 0 })
			M.Text(face, one.name, if #one.name > 10 then 19 else 24, 5, 118, WIDE - 10, if far then C.Quiet else nil, nil, { Name = "Name" })
			M.Text(face, one.line, 18, 5, 146, WIDE - 10, if far then C.Quiet else C.Coin, nil, { Name = "Line" })
			if i < at then M.Text(face, "Reached", 20, 5, 176, WIDE - 10, C.Quiet, nil, { Name = "State" })
			elseif i == at then M.Text(face, "You!", 27, 5, 173, WIDE - 10, nil, nil, { Name = "State" })
			elseif far then M.Lock(face, WIDE / 2 - 14, 173, 28)
			else
				local share, word = next_(one, data)
				if share then
					local _, set = M.Bar(face, false, 12, 176, WIDE - 24, 22)
					set(share)
					M.Text(face, math.floor(share * 100) .. "%", 18, 12, 180, WIDE - 24, nil, nil, { Name = "State" })
				elseif word then M.Text(face, word, 25, 5, 174, WIDE - 10, nil, nil, { Name = "State" })
				else M.Lock(face, WIDE / 2 - 14, 173, 28) end
			end
		end
		-- (only the cards near the screen are made: the road with all its stars is long)
		local screen = Glow.Screen()
		local k = M.Fit(screen) * screen.unit
		local function scale(): number return if grid.AbsoluteSize.X > 0 then grid.AbsoluteSize.X / 812 else k end
		local function near()
			local from = math.floor(place / STEP)
			for i = math.max(1, from), math.min(#list, from + 7) do
				if not made[i] then
					made[i] = true
					card(i)
				end
			end
		end
		if not place then place = math.max(0, ((if toStars and hallAt then math.max(hallAt, at) else at) - 2) * STEP) end
		place = math.min(place, math.max(0, #list * STEP + 14 - 812))
		near()
		local ready = false
		grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if not ready or not grid.Parent then return end
			place = grid.CanvasPosition.X / scale()
			near()
		end)
		task.defer(function()
			if not grid.Parent then return end
			grid.CanvasPosition = Vector2.new(place * scale(), 0)
			ready = true
		end)
		-- below: what the picked stop gives, and the one button
		local one = list[now]
		local isNext = now == at + 1
		local _, _, word, go = nil, nil, nil, nil
		if isNext then _, _, word, go = next_(one, data) end
		local face = M.Card(stage, "Band", 26, 303, 792, 72, M.Of("Row"), false, nil, { at = { 42, 36 } })
		M.Icon(face, one.art, 10, 5, 62, { Name = "Picture" })
		local room = 792 - 88 - (if go then 190 else 16)
		M.Text(face, (if isNext then "Next: " else "") .. one.name, 26, 84, 10, room, nil, LEFT, { Name = "What" })
		M.Text(face, one.says, 19, 84, 42, room, C.Coin, LEFT, { Name = "Gives" })
		if go and word then
			M.Button(face, "Main", "green", word, 25, 792 - 178, 12, 166, 46, function()
				api.click()
				modal.close()
				go()
			end)
		end
	end
	api = M.Window(modal, { name = "Road", title = "Your Road", art = "star_blue", key = function()
		local data = ctx.data()
		if not data then return "" end
		local spurts = tonumber(data.growthSpurts) or 0
		local fame = type(data.fame) == "table" and data.fame.legend == true
		return `{spurts} {HallOfFame.StarsOf(data)} {HallOfFame.Qualified(data)} {HallOfFame.CanEnter(data)} {picked} {if fame then math.floor(HallOfFame.TrainProgress(data) * 100) else math.floor(ctx.share(spurts + 1) * 100)}`
	end, draw = draw, closed = function() picked, place = nil, nil end })
	return { modal = modal, refresh = api.refresh, open = function(stars: boolean?)
		if modal.isOpen() then return end
		picked, place, toStars = nil, nil, stars == true
		modal.open()
		api.open()
	end }
end
return Road
]=] },
	{ function() return S.UI.IconMenus end, "Shop", [=[
-- IconMenus.Shop: what Shared/UI/GlowStore draws differently with the bought icons (switch IconShop). Prices, products and the buying stay in StoreClient.
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(Shared.Config.IconArt)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Shop = {}
Shop.Tab = { Passes = { "Best", "crown" }, Auras = { "Auras", "star_purple" }, Boosts = { "Boosts", "bolt" }, Bundles = { "Packs", "gifts" } }
-- the fewest words: a big one, then a small one (the item's own page says it all)
Shop.Words = { DoubleGains = { "2x", "EXP", C.Sky }, DoubleCoins = { "2x", "Coins", C.Coin }, Pumped = { "Pumped", "+15% EXP" }, AutoLift = { "Auto Rep", "Lifts for you" }, VIP = { "VIP", "+25% coins" } }
-- (bright look) a card's colour (an aura keeps its own colour: it tells which one it is: the rim)
function Shop.Color(entry, other: Color3): Color3 return if entry.isSkin or string.find(entry.item.key or "", "^Aura") then other else M.Of(if M.Knows(entry.item.key) then entry.item.key else "money") end
function Shop.Icon(entry): string? return if entry.isSkin or entry.isAura then nil else IconArt.Store[entry.item.key] or (if entry.item.coins then "coins" else nil) end
-- the picture round (cx, cy); false = the pack has none, the Store's own picture stays
function Shop.Picture(parent: Instance, entry, cx: number, cy: number, box: number): ImageLabel?
	local art = Shop.Icon(entry)
	if not art then return nil end
	if entry.item.key == "VIP" and box > 120 then -- (the big card: your own head; never a flat crown on it, the crown stands on the word)
		local head = M.Icon(parent, "rbxthumb://type=AvatarHeadShot&id=" .. game:GetService("Players").LocalPlayer.UserId .. "&w=420&h=420", cx - box * 0.45, cy - box * 0.4, box * 0.9, { Name = "Picture" })
		require(script.Parent.Parent.Glow).New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.72, 0), NumberSequenceKeypoint.new(1, 1) }) }, head) -- (no hard edge under the shoulders)
		return head
	end
	local image = M.Icon(parent, art, cx - box / 2, cy - box / 2, box, { Name = "Picture" })
	if entry.item.key == "AutoLift" then M.Icon(image, "auto", box * 0.5, box * 0.46, box * 0.48) end
	return image
end
-- head and shoulders fill the picture: your hair (or hat) ends just under its top, a tall one makes you smaller, never cut
local function frame(view: ViewportFrame)
	local copy = (view:FindFirstChildOfClass("WorldModel") :: any):FindFirstChildOfClass("Model")
	local head = copy and copy:FindFirstChild("Head")
	if not head then return end
	local camera = view.CurrentCamera
	local h, at = head.Size.Y, head.Position
	local function topOf(part: BasePart): number
		local c, s = part.CFrame, part.Size
		return part.Position.Y + (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2
	end
	local top, chin = topOf(head), at.Y - h / 2
	for _, item in ipairs(copy:GetChildren()) do
		local handle = item:IsA("Accessory") and item:FindFirstChild("Handle")
		if handle and handle.Position.Y > chin and handle.Size.Y < h * 3 and (handle.Position - at).Magnitude < h * 2 then top = math.max(top, topOf(handle)) end
	end
	local tall = math.max(h * 3, (top - chin) / 0.55) -- (studs from the picture's top to its bottom)
	local up = top + tall * 0.07
	tall *= 278 / 250 -- (the last 28 px run on behind the price button to the card's rim, so big arms never stop in a cut beside it)
	local middle = Vector3.new(at.X, up - tall / 2, at.Z)
	camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(12), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(camera.FieldOfView / 2))), middle)
end
-- your own character, live, with its clothes on (bright look, the VIP card, switch IconLive: the only live 3D picture in the menus). One character, only while the Best tab shows; one idle clip, the same as in My Body. Until its clothes have loaded, and when anything is missing, your head picture stays
local function live(parent: Instance, instead: GuiObject, x: number, y: number, w: number, h: number)
	local Glow = require(script.Parent.Parent.Glow)
	local player = game:GetService("Players").LocalPlayer
	task.spawn(function()
		local since = nil
		while instead:IsDescendantOf(game) do
			local character = player.Character
			local dressed = character and player:HasAppearanceLoaded() and character:FindFirstChild("Head") and character:FindFirstChildOfClass("Shirt") and character:FindFirstChildOfClass("Pants")
			since = if dressed then since or os.clock() else nil
			if since and os.clock() - since > 1 then -- (the muscle parts get their cloth a moment after the shirt arrives)
				local view = Glow.New("ViewportFrame", { Name = "Live", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = instead.ZIndex }, parent)
				local ok = pcall(Glow.Avatar, view, character, 1, "bust")
				if ok and view:FindFirstChildOfClass("WorldModel") then
					frame(view)
					instead.Visible = false
				else view:Destroy() end
				return
			end
			task.wait(0.25)
		end
	end)
end
Shop.Live = live -- (IconMenus.ShopPages: the same character on the new BEST page)
-- a skin's picture: your own character wearing it on arms, hands and feet, clothes on, exactly as the game dresses it. badge = what stands there until the skin's pictures have come
local ARMS = { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local function wear(copy: Model, skin: Instance)
	local BodySkin, Body = require(Shared.VFX.BodySkin) :: any, require(Shared.Config.Body) :: any
	local shirt = copy:FindFirstChildOfClass("Shirt")
	local bare = shirt and Body.BareParts and Body.BareParts[Body.TemplateId(shirt.ShirtTemplate)]
	for _, name in ipairs(ARMS) do
		local part = copy:FindFirstChild(name)
		if part and part:IsA("MeshPart") then
			local covered = shirt ~= nil and string.find(name, "Arm") ~= nil and not (bare and bare[name])
			local stage = if part:GetAttribute("NewBody") then 1 else 0 -- (one sheet fits stages 1 to 25)
			local shape, size = BodySkin.Mesh(name, stage, covered), part.Size
			if shape then
				part:ApplyMesh(shape)
				part.Size = size
			end
			if BodySkin.Dress(skin, part, stage, covered) then part.TextureID = "" end
		end
	end
end
function Shop.Skin(parent: Instance, entry, badge: GuiObject, cx: number, cy: number, box: number)
	local variant = entry.item.variant
	local name = M.On("Live") and variant and require(Shared.Config.Alters).VariantSkinName(variant.id)
	local BodySkin, SkinReady = require(Shared.VFX.BodySkin) :: any, require(Shared.SkinReady) :: any
	if not name or not BodySkin.For(name) then return end
	local Glow = require(script.Parent.Parent.Glow)
	local player = game:GetService("Players").LocalPlayer
	task.spawn(function()
		local since = nil
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(BodySkin.Meshes()) end) -- (a cold shape freezes the game for a moment)
		while badge:IsDescendantOf(game) do
			local character = player.Character
			local ready = SkinReady.Is(name)
			local dressed = character and player:HasAppearanceLoaded() and character:FindFirstChild("Head") and character:FindFirstChildOfClass("Shirt") and character:FindFirstChildOfClass("Pants") and not character:GetAttribute("SkinDrawn")
			since = if dressed then since or os.clock() else nil
			local skin = BodySkin.For(name)
			if ready and skin and since and os.clock() - since > 1 then
				local h = box * 1.06 -- (the last bit runs on behind the button or the rim: no cut edge)
				local view = Glow.New("ViewportFrame", { Name = "Live", Position = UDim2.fromOffset(cx - box * 0.54, cy - box / 2), Size = UDim2.fromOffset(box * 1.08, h), ZIndex = badge.ZIndex }, parent)
				local ok, why = pcall(function()
					Glow.Avatar(view, character, 1, "bust")
					local copy = (view:FindFirstChildOfClass("WorldModel") :: any):FindFirstChildOfClass("Model")
					wear(copy, skin)
					-- from the hair to the hands: that is where the skin is
					local head, hand = copy.Head, copy.LeftHand
					local top, low = head.Position.Y + head.Size.Y * 0.95, hand.Position.Y - hand.Size.Y * 0.75
					local tall = (top - low) * 1.06
					local middle = Vector3.new(head.Position.X, top - tall / 2, head.Position.Z)
					local camera = view.CurrentCamera
					camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(12), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(camera.FieldOfView / 2))), middle)
				end)
				if ok then badge.Visible = false else view:Destroy() warn("[Shop] skin card " .. name .. ": " .. tostring(why)) end
				return
			end
			task.wait(0.25)
		end
	end)
end
-- THE ONE CALL for every offer card (the money session's Purchase funnel, Shared.UI.OfferLog, hangs on it): what = "shown", "card" (opens the item's page) or "buy" (the server opens Roblox's window next).
-- place = ShopBest, ShopAuras, ShopBoosts, ShopPacks or ShopPage (an item's own page). Nothing you own is ever reported
Shop.Place = { Passes = "ShopBest", Auras = "ShopAuras", Boosts = "ShopBoosts", Bundles = "ShopPacks" }
function Shop.Tapped(ctx, entry, what: string)
	if not ctx.offer or ctx.owned(entry) then return end
	ctx.offer(what, entry.isAura and entry.item.pass or entry.item.key, if what ~= "card" and ctx.picked() then "ShopPage" else Shop.Place[ctx.tab()] or "Other")
end
-- (bright look) the VIP card, 306 x 308
function Shop.Vip(card: GuiObject, entry, picture, buy)
	local head = picture(card, entry, 153, 160, 190)
	if M.On("Live") and head then live(card, head, 4, 26, 298, 278) end
	M.Text(card, "VIP", 50, 12, 24, 110, nil, LEFT, { Rotation = -6 })
	M.Icon(card, "crown", 2, -15, 50, { Name = "Crown", Rotation = -16 }) -- (on the V, over the card's edge)
	M.Icon(card, "coins", 222, 8, 58)
	M.Text(card, "+25%", 26, 204, 66, 94, C.Coin)
	if buy then buy(card, 14, 252, 278, 46) else M.Text(card, "Yours!", 32, 14, 256, 278) end
end
-- a small card, drawn 236 x 150 (or higher) and grown to its place. draw(parent, x, y, w, h) puts the Buy button; picture(parent, cx, cy, box)
function Shop.Card(card: GuiObject, entry, name: string, line: string, w: number, h: number, owned: boolean, picture, buy)
	local k = math.min(w / 236, h / 150)
	local more = math.clamp(h / k - 150, 0, 70) -- (a high card: the button sits at the bottom)
	local mid = more * 0.45
	local face = require(script.Parent.Parent.Glow).New("Frame", { Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(236, 150 + more) }, card)
	require(script.Parent.Parent.Glow).New("UIScale", { Scale = k }, face)
	local skin = M.Skin()
	local image = if skin then picture(face, if entry.item.key == "AutoLift" then 48 else 52, 48 + mid, if entry.item.key == "AutoLift" then 92 else 100) else picture(face, 57, 51 + mid, 104)
	if owned and image then image.ImageTransparency = 0.35 end
	local words = Shop.Words[entry.item.key]
	if skin then -- (the picture ends at 102, the words stand in the middle of the rest: 107 to 229)
		if words and words[3] then
			M.Text(face, words[1], 46, 107, 8 + mid, 122)
			M.Text(face, words[2], 24, 107, 60 + mid, 122)
		else
			local first = if words then words[1] else name
			local two = string.find(first, " ", 1, true) ~= nil and #first > 9
			M.Text(face, first, if two then 21 else 23, 108, (if two then 8 else 22) + mid, 116, nil, nil, if two then { TextWrapped = true, Size = UDim2.fromOffset(116, 52) } else nil)
			if words then M.Text(face, words[2], 16, 108, 55 + mid, 116)
			else M.Text(face, line, 14.5, 108, (if two then 60 else 52) + mid, 120, C.White, nil, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(120, 38) }) end
		end
	elseif words and words[3] then
		M.Text(face, words[1], 46, 108, 8 + mid, 122)
		M.Text(face, words[2], 24, 108, 60 + mid, 122, words[3])
	else
		local two = string.find(if words then words[1] else name, " ", 1, true) ~= nil and #(if words then words[1] else name) > 9
		M.Text(face, if words then words[1] else name, 24, 110, (if two then 8 else 20) + mid, 120, nil, LEFT, if two then { TextWrapped = true, Size = UDim2.fromOffset(120, 50) } else nil)
		M.Text(face, if words then words[2] else line, 16, 114, (if two then 62 else 52) + mid, 114, C.Warm, LEFT, { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(114, 38) })
	end
	if owned then M.Text(face, "Yours!", 24, 12, 110 + more, 212, C.Green) elseif skin then buy(face, 13, 101 + more, 210, 42) else buy(face, 12, 104 + more, 212, 38) end
end
return Shop
]=] },
	{ function() return S.UI.IconMenus end, "ShopPages", [=[
-- IconMenus.ShopPages (first update after the Christmas publish; switch IconShopPages): the Shop's BEST, BOOSTS and PACKS pages. Drawing: Monetization/2026-12-25 money swarm/NEW SHOP three pages.jpg.
-- It only DRAWS. What is sold, owned and restricted, and the one buy path stay in StoreClient; every number comes from the configs, every price from Roblox (ctx.live).
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local Shop = require(script.Parent.Shop)
local Glow = require(script.Parent.Parent.Glow)
local Config = Shared.Config
local Money = require(Config.Monetization)
local Boosts = require(Config.Boosts)
local Trainers = require(Config.Trainers)
local C = M.Color
local LEFT, TOP = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
local LINE = C.Coin -- (the one result line of a card)
local GREEN = Color3.fromHex("#7DFF9A")
local FOREVER = "Yours forever"
local Pages = {}

------------------------------------------------------------------ numbers from the configs
local function short(n: number): string -- 10000 -> 10K
	if n >= 1e6 then return (string.format("%.1f", n / 1e6):gsub("%.0$", "")) .. "M" end
	return if n >= 1e4 then (string.format("%.1f", n / 1e3):gsub("%.0$", "")) .. "K" else tostring(math.floor(n))
end
local function pct(x: number): string return "+" .. math.floor((x - 1) * 100 + 0.5) .. "%" end
local function minutes(id: string): string return math.floor(Boosts.ById[id].seconds / 60 + 0.5) .. " min" end
local function times(x: number): string return (string.format("%.1f", x):gsub("%.0$", "")) .. "x" end
local FX = Money.Effects
-- the next Growth Spurt that gives a trainer slot for free
local function freeSlotAt(spurts: number): number?
	local best = nil
	for _, at in ipairs({ Trainers.SpurtSlotAt, table.unpack(Trainers.EarnedSlotsAt or {}) }) do
		if at > spurts and (not best or at < best) then best = at end
	end
	return best
end
function Pages.AutoNote(): string? -- (the honest line on Auto Rep's own page; nil when auto reps pay in full)
	local share = require(Config.SetPay).AutoShare
	return if share >= 1 then nil elseif share == 0.5 then "Auto reps earn half the set pay" else "Auto reps earn " .. math.floor(share * 100 + 0.5) .. "% of the set pay"
end

------------------------------------------------------------------ what each card says: icons, name, yellow result line, small line
local function icon(art: string, size: number?, dx: number?, dy: number?) return { art, size or 104, dx or 0, dy or 0 } end
-- a card's words for `key`; nil = this page has no card for it
local WORDS: { [string]: (entry: any, ctx: any) -> any } = {
	DoubleGains = function() return { { icon("star_blue") }, "2x EXP", "+10 > +" .. 10 * FX.DoubleGains, FOREVER } end,
	AutoLift = function() return { { icon("dumbbell", 100), icon("auto", 48, 56, 48) }, "Auto Rep", "Lifts for you", FOREVER } end,
	DoubleCoins = function() return { { icon("coins") }, "2x Coins", "100 > " .. 100 * FX.DoubleCoins, FOREVER } end,
	Pumped = function() return { { icon("flame") }, "Pumped", pct(FX.PumpedGains) .. " EXP", FOREVER } end,
	EndlessStamina = function() return { { icon("bolt", 98, 2, 2) }, "Stamina", "Never runs out", FX.EndlessStaminaMinutes .. " min" } end,
	LiftBoost2x = function() local b = Boosts.ById.LiftBoost return { { icon("star_blue") }, times(b.effects.gains) .. " EXP", "+10 > +" .. 10 * b.effects.gains, minutes("LiftBoost") } end,
	Supp_ElitePreWorkout_1 = function() return { { icon("pump", 100, 2, 2) }, "Pump", pct(Boosts.ById.ElitePreWorkout.effects.repSpeed) .. " speed", minutes("ElitePreWorkout") } end,
	ServerBoost = function() return { { icon("sound", 100, 0, 2) }, "Party", times(FX.ServerBoostGains) .. " for all", FX.ServerBoostMinutes .. " min" } end,
	DnaToken = function() return { { icon("dna", 98, 2, 0) }, "DNA", "1 gene roll", "Chances" } end,
	DnaTokenPack = function(entry) return { { icon("dna", 98, 2, 0) }, "DNA x" .. entry.item.dnaTokens, entry.item.dnaTokens .. " gene rolls", "Chances" } end,
	AuraRollsLink = function() return { { icon("star_fire") }, "Aura Rolls", "10 auras" } end,
	SuppLink = function() return { { icon("gymbag") }, "More boosts", "Speed, stamina" } end,
}
WORDS.DnaTokenPack10 = WORDS.DnaTokenPack
local PILE = { CoinsSmall = 1, CoinsMedium = 1, CoinsLarge = 2, CoinsHuge = 3 } -- (the pile grows with the pack, so no two look the same)
local function pile(n: number)
	if n == 1 then return { icon("coins", 84, 10, 12) } end
	if n == 2 then return { icon("coins", 74, -6, 4), icon("coins", 74, 36, 26) } end
	return { icon("coins", 68, 18, -8), icon("coins", 68, -10, 34), icon("coins", 68, 44, 34) }
end
local function wordsOf(entry, ctx)
	local item = entry.item
	if item.coins then return { pile(PILE[item.key] or 1), short(ctx.coinsOf(item)), "Coins" } end
	local make = WORDS[item.key]
	return make and make(entry, ctx) or nil
end

------------------------------------------------------------------ pieces
local function draw(parent: Instance, list, x: number, y: number, k: number, gone: boolean?)
	for i, p in ipairs(list) do
		M.Icon(parent, p[1], x + p[3] * k, y + p[4] * k, p[2] * k, { Name = if i == 1 then "Picture" else "Picture" .. i, ImageTransparency = if gone then 0.35 else 0 })
	end
end
local function ownedWord(face: Instance, x: number, y: number, w: number, size: number) M.Text(face, "Owned", size, x, y, w, GREEN, nil, { Name = "Owned" }) end
-- one small card (238 x 151, 262 x 146): picture left, three lines, the button
local function small(parent: Instance, api, entry, words, x: number, y: number, w: number, h: number, owned: boolean)
	local face = M.Card(parent, entry and entry.item.key or "TrainerOwned", x, y, w, h, M.Of("DoubleGains"), false, if entry then function() api.pick(entry) end else nil, { calm = owned, at = { 52, 50 } })
	draw(face, words[1], 0, -8, 1, owned)
	local name, line, sub = words[2], words[3], words[4]
	local big = #name < 9
	local tx, tw = 100, w - 106
	M.Text(face, name, if big then 27 else 21, tx, if big then 11 else 14, tw, nil, nil, { Name = "Name" })
	M.Text(face, line, if #line < 12 then 18 else 16, tx, 43, tw, LINE, nil, { Name = "Line" })
	if sub and sub ~= "Chances" then M.Text(face, sub, 15.3, tx, if h < 145 then 65 else 67, tw, nil, nil, { Name = "Sub" }) end
	local by, bw, bx = h - (if h < 145 then 47 else 49), w - 27, 13
	if owned then ownedWord(face, 13, by + 9, bw, 24) return end
	local text, robux, kind = api.button(entry)
	if sub == "Chances" then -- (a random item: its chances are one tap away, before the price)
		-- (beside it, never above it: their finger rooms must not touch, or a tap on Chances could buy)
		api.press(face, "Chances", "Chances", false, "glass", bx, by, 102, 41, 17, function() api.chances(entry) end)
		bx, bw = bx + 110, bw - 110
	end
	if text then api.press(face, "Buy", text, robux, kind, bx, by, bw, 41, 23, function() api.buy(entry) end) end
end

------------------------------------------------------------------ BEST
local function vip(parent: Instance, api, entry, owned: boolean)
	local face = M.Card(parent, "VIP", 0, 0, 306, 308, M.Of("VIP"), false, function() api.pick(entry) end, { at = { 153, 140 } })
	-- you, on the left; the card's rim cuts the arms, never an edge in the middle of the card
	local room = Glow.New("Frame", { Name = "You", ClipsDescendants = true, Position = UDim2.fromOffset(4, 26), Size = UDim2.fromOffset(298, 278) }, face)
	local head = api.picture(room, entry, 117, 134, 190)
	if M.On("Live") and head then Shop.Live(room, head, -76, 0, 374, 278) end
	M.Text(face, "VIP", 50, 12, 24, 110, nil, LEFT, { Rotation = -6 })
	M.Icon(face, "crown", 2, -15, 50, { Name = "Crown", Rotation = -16 })
	for i, perk in ipairs({ { "coins", pct(FX.VIPCoins) }, { "star_blue", pct(FX.VIPGains) }, { "barbell", "VIP Gym" } }) do
		local y = 8 + (i - 1) * 66
		M.Icon(face, perk[1], 220, y, 54, { Name = "Perk" .. i })
		M.Text(face, perk[2], if i == 3 then 19 else 24, 196, y + 38, 102, LINE, nil, { Name = "PerkWord" .. i })
	end
	if owned then ownedWord(face, 14, 258, 278, 32) return end
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 14, 252, 278, 46, 28, function() api.buy(entry) end) end
end
local BEST = { "DoubleGains", "AutoLift", "DoubleCoins", "Pumped" }
local function best(body: Instance, api)
	local ctx = api.ctx
	local star = ctx.entry("VIP")
	if star and ctx.soldOut(star) then star = nil end
	local left = if star then 318 else 0
	if star then
		vip(body, api, star, ctx.owned(star))
		api.shown(star)
	end
	local n, w = 0, if star then 238 else 397
	for _, key in ipairs(BEST) do
		local entry = ctx.entry(key)
		if entry and not ctx.soldOut(entry) then
			small(body, api, entry, wordsOf(entry, ctx), left + n % 2 * (w + 8), n // 2 * 157, w, 151, ctx.owned(entry))
			api.shown(entry)
			n += 1
		end
	end
end

------------------------------------------------------------------ BOOSTS
-- the six of the first screen, then coins and the bigger packs under them
local FIRST = { "EndlessStamina", "LiftBoost2x", "Supp_ElitePreWorkout_1", "Trainer", "ServerBoost", "DnaToken" }
local COINS = { "CoinsSmall", "CoinsMedium", "CoinsLarge", "CoinsHuge" }
local MORE = { "DnaTokenPack", "AuraRollsLink", "DnaTokenPack10", "SuppLink" }
-- the trainer card: the next slot you can buy, or "Owned" with every slot open
local function trainer(ctx)
	local spurts, slots = ctx.spurts(), ctx.slots()
	local picture = { icon("whistle", 98, 2, 2) }
	if slots >= Trainers.MaxSlots then return nil, { picture, "Trainer", "All " .. Trainers.MaxSlots .. " slots" }, true end
	for _, key in ipairs(Trainers.SlotPasses) do
		local entry = ctx.entry(key)
		if not entry or ctx.soldOut(entry) and not ctx.owned(entry) then return nil, nil, false end
		if not ctx.owned(entry) then
			local at = freeSlotAt(spurts)
			return entry, { picture, "Trainer", "One more now", if at then "Free at Spurt " .. at else nil }, false
		end
	end
	return nil, { picture, "Trainer", "Both slots" }, true
end
local function boostList(ctx)
	local list, coinsAt = {}, nil
	local function add(key: string)
		local entry = ctx.entry(key)
		if entry and not ctx.soldOut(entry) then table.insert(list, { entry, wordsOf(entry, ctx), false }) return true end
		return false
	end
	for _, key in ipairs(FIRST) do
		if key == "Trainer" then
			local entry, words, owned = trainer(ctx)
			if words then table.insert(list, { entry or false, words, owned }) end
		else add(key) end
	end
	for _, key in ipairs(COINS) do
		local at = #list + 1
		if add(key) then coinsAt = coinsAt or at end
	end
	for _, key in ipairs(MORE) do add(key) end
	return list, coinsAt
end
local function scroller(body: Instance, x: number, w: number, rows: number, step: number): ScrollingFrame -- (12 px of room round the cards: icons and shadows stick out)
	return Glow.New("ScrollingFrame", { Name = "Grid", Position = UDim2.fromOffset(x - 12, -12), Size = UDim2.fromOffset(w + 22, 327), ScrollBarThickness = 5, ScrollBarImageColor3 = C.Quiet, ScrollBarImageTransparency = 0.2,
		ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true, CanvasSize = UDim2.fromOffset(0, rows * step + 20) }, body)
end
local STEP = 143 -- (the third row looks out from under the second: there is more below)
local function boosts(body: Instance, api)
	local list, coinsAt = boostList(api.ctx)
	local grid = scroller(body, 0, 802, math.ceil(#list / 3), STEP)
	for i, one in ipairs(list) do
		small(grid, api, one[1] or nil, one[2], 12 + (i - 1) % 3 * 268, 12 + (i - 1) // 3 * STEP, 262, 138, one[3])
	end
	local function seen(from: number, to: number) for i = from, math.min(to, #list) do if list[i][1] then api.shown(list[i][1]) end end end
	seen(1, 6)
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function() -- (a row counts as seen when half of it is up)
		seen(7, 3 * math.floor((grid.CanvasPosition.Y + 327 - 12 + STEP / 2) / STEP))
	end)
	if api.ctx.focus() == "Coins" and coinsAt then return grid, Vector2.new(0, (coinsAt - 1) // 3 * STEP) end -- (the coins "+" on the screen opens the Shop here)
	return grid, nil
end

------------------------------------------------------------------ PACKS
-- what is inside: { icon, amount, word }
local function inside(key: string, ctx)
	local out = {}
	local function add(n: number?, art: string, text: string, word: string) if (n or 0) > 0 then table.insert(out, { art, text, word }) end end
	local p = if key == "StarterPack" then Money.StarterPack else Money.PremiumPack
	add(1, "coins", short(ctx.packCoins(key)), "Coins")
	add(p.TrainerRolls, "whistle", "x" .. (p.TrainerRolls or 0), "Rolls")
	add(p.DnaTokens, "dna", "x" .. (p.DnaTokens or 0), "DNA")
	add(p.Shakes, "shaker", "x" .. (p.Shakes or 0), "Shakes")
	local b = p.BoostItem and Boosts.ById[p.BoostItem]
	local mins = if b then math.floor(b.seconds / 60 * (p.BoostItems or 1) + 0.5) else 0
	if b then add(1, "star_blue", if mins % 60 == 0 then mins // 60 .. (if mins == 60 then " hour" else " hours") else mins .. " min", times(b.effects.gains) .. " EXP") end
	if (p.RushHours or 0) > 0 and p.Rush.gains > 1 then add(1, "flame", pct(p.Rush.gains), p.RushHours .. " hours") end
	return out
end
local function slab(body: Instance, api, entry, w: number)
	local key = entry.item.key
	local face = M.Card(body, key, 0, 0, w, 308, M.Of("VIP"), false, function() api.pick(entry) end, { at = { w / 2, 120 } })
	M.Text(face, entry.item.name, 36, 10, 12, w - 20, nil, nil, { Name = "Name" })
	local list = inside(key, api.ctx)
	local cols = if #list > 3 then 3 else math.max(#list, 1)
	local rows = math.ceil(#list / cols)
	local tw, th = 106, if rows > 1 then 84 else 142
	local gap = 15
	local x0 = (w - cols * tw - (cols - 1) * gap) / 2
	for i, one in ipairs(list) do
		local x, y = x0 + (i - 1) % cols * (tw + gap), 60 + (i - 1) // cols * (th + 6)
		local tile = Glow.New("Frame", { Name = "Inside" .. i, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(tw, th) }, face)
		M.Tile(tile, M.Of("DoubleGains"), tw, th, { at = { tw / 2, th * 0.42 }, k = 0.8 })
		if rows > 1 then
			M.Icon(tile, one[1], 0, 10, 50)
			M.Text(tile, one[2], if #one[2] > 4 then 15.3 else 21, 51, if #one[2] > 4 then 26 else 22, 50)
			M.Text(tile, one[3], 16, 4, 62, tw - 8, LINE)
		else
			M.Icon(tile, one[1], 9, 4, 88)
			M.Text(tile, one[2], 26, 3, 84, tw - 6)
			M.Text(tile, one[3], 18, 3, 114, tw - 6, LINE)
		end
	end
	if rows == 1 then for i = 2, #list do M.Text(face, "+", 40, x0 + (i - 1) * (tw + gap) - gap / 2 - 19, 104, 38, GREEN, nil, { Name = "Plus" }) end end -- (last: over the tiles)
	if rows == 1 then M.Text(face, "One time only", 18, 10, 216, w - 20, nil, nil, { Name = "Sub" }) end
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 14, if rows == 1 then 246 else 252, w - 28, if rows == 1 then 50 else 46, 29, function() api.buy(entry) end) end
end
local PART = { AutoLift = { "Auto Rep", "dumbbell" }, DoubleGains = { "2x EXP", "star_blue" }, VIP = { "VIP", "crown" }, DoubleCoins = { "2x Coins", "coins" } }
-- the real sum of a bundle's parts, live from Roblox: nil when a part has no live price or is not for sale, or when it saves nothing
function Pages.Apart(ctx, entry): number?
	local sum, own = 0, ctx.live(entry)
	for _, key in ipairs(Money.BundleParts(entry.item) or {}) do
		local part = ctx.entry(key)
		local price = part and ctx.live(part)
		if not price or ctx.soldOut(part) then return nil end
		sum += price
	end
	return if own and sum > own then sum else nil
end
local function wide(parent: Instance, api, entry, x: number, y: number, w: number, h: number)
	local ctx = api.ctx
	local parts = Money.BundleParts(entry.item)
	local face = M.Card(parent, entry.item.key, x, y, w, h, M.Of("DoubleGains"), false, function() api.pick(entry) end, { at = if h > 200 then { w / 2, 100 } else { 100, 52 } })
	local name, line, sub, art = entry.item.name, nil, nil, {}
	if parts then
		local names = {}
		for _, key in ipairs(parts) do table.insert(names, PART[key][1]) table.insert(art, PART[key][2]) end
		name, line = table.concat(names, " + "), FOREVER
		local apart = Pages.Apart(ctx, entry)
		sub = if apart then "Apart: " .. apart else nil
	elseif entry.item.key == "PremiumPack" then
		local list = inside("PremiumPack", ctx)
		art, line, sub = { list[1][1], list[2][1] }, "One time only", list[1][2] .. " Coins + more"
	elseif entry.isXPass then
		art, name, line, sub = { "starwings", "gift_red" }, "Christmas Pass", "Until 7 January", "All premium gifts"
	end
	if h > 200 then -- (one row only: the card takes the whole height, big pictures on top)
		local text, robux, kind = api.button(entry)
		M.Icon(face, art[1], w / 2 - 160, 14, 132, { Name = "Picture" })
		if art[2] then
			M.Text(face, "+", 60, w / 2 - 25, 48, 50, GREEN, nil, { Name = "Plus" })
			M.Icon(face, art[2], w / 2 + 28, 14, 132, { Name = "Picture2" })
		end
		M.Text(face, name, 29, 8, 152, w - 16, nil, nil, { Name = "Name" })
		if sub then M.Text(face, sub, 23, 8, 188, w - 16, LINE, nil, { Name = "Line" }) end
		if line then M.Text(face, line, 18, 8, 217, w - 16, nil, nil, { Name = "Sub" }) end
		if text then api.press(face, "Buy", text, robux, kind, 14, 246, w - 28, 50, 29, function() api.buy(entry) end) end
		return
	end
	M.Icon(face, art[1], 12, 10, 82, { Name = "Picture" })
	if art[2] then
		M.Text(face, "+", 40, 84, 32, 38, GREEN, nil, { Name = "Plus" })
		M.Icon(face, art[2], 112, 10, 82, { Name = "Picture2" })
	end
	local tx, tw = 198, w - 204
	M.Text(face, name, if #name > 13 then 20 else 24, tx, 16, tw, nil, nil, { Name = "Name" })
	if sub then M.Text(face, sub, 19, tx, 43, tw, LINE, nil, { Name = "Line" }) end
	if line then M.Text(face, line, 15.3, tx, if sub then 71 else 48, tw, nil, nil, { Name = "Sub" }) end
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 14, 101, w - 28, 42, 24, function() api.buy(entry) end) end
end
local function packList(ctx)
	local list = {}
	for _, key in ipairs({ "StarterPack", "PremiumPack", "AutoGainsPack", "VipCoinsPack", "XPass_Premium" }) do
		local entry = ctx.entry(key)
		if entry and not ctx.soldOut(entry) and not ctx.owned(entry) then table.insert(list, entry) end
	end
	-- the gold place is for the first pack you can still get; a second one waits under the bundles
	local first = list[1] and (list[1].item.key == "StarterPack" or list[1].item.key == "PremiumPack") and table.remove(list, 1) or nil
	if list[1] and list[1].item.key == "PremiumPack" then table.insert(list, table.remove(list, 1)) end
	return first, list
end
local function packs(body: Instance, api)
	local first, list = packList(api.ctx)
	if first then
		slab(body, api, first, if #list > 0 then 378 else 802)
		api.shown(first)
	end
	if #list == 0 then return nil end
	local left = if first then 390 else 0
	local cols = if first then 1 else 2
	local w = if first then 412 elseif #list == 1 then 802 else 397
	local h = if #list <= cols then 308 else 151
	local grid = scroller(body, left, 802 - left, math.ceil(#list / cols) * (if h > 200 then 2 else 1), 157)
	for i, entry in ipairs(list) do wide(grid, api, entry, 12 + (i - 1) % cols * (w + 8), 12 + (i - 1) // cols * 157, w, h) api.shown(entry) end
	return grid
end

------------------------------------------------------------------ the chances of one DNA roll, before you buy
local function chance(x: number): string
	local text = string.format(if x >= 1 then "%.1f" elseif x >= 0.01 then "%.2f" else "%.3f", x)
	return (string.gsub(string.gsub(text, "0+$", ""), "%.$", "")) .. "%"
end
function Pages.Chances(body: Instance, api, entry)
	local Genetics = require(Config.Genetics)
	local Rarity = api.ctx.rarity
	local face = M.Card(body, "ChancesCard", 0, 0, 802, 308, M.Of("Row"), false, nil, { calm = true, at = false })
	M.Icon(face, "dna", 8, -10, 60)
	M.Text(face, "What can I get?", 27, 74, 14, 400, nil, LEFT, { Name = "Name" })
	M.Text(face, "1 DNA = 1 roll. You pick which:", 16, 330, 21, 330, LINE, nil, { Name = "Line" })
	api.press(face, "Back", "Back", false, "glass", 696, 8, 92, 42, 19, function() api.back() end)
	local genes = table.clone(Genetics.Genes)
	table.sort(genes, function(a, b) return if a.chance ~= b.chance then a.chance > b.chance else a.name < b.name end)
	local function column(title: string, list, x: number, w: number, scroll: boolean)
		M.Text(face, title, 21, x, 62, w, nil, LEFT)
		local row, room = 26, 158
		local well = Glow.New(if scroll then "ScrollingFrame" else "Frame", { Name = title, Position = UDim2.fromOffset(x, 88), Size = UDim2.fromOffset(w, room), ClipsDescendants = true }, face)
		if scroll then well.CanvasSize, well.ScrollBarThickness, well.ScrollBarImageColor3 = UDim2.fromOffset(0, #list * row), 6, C.Quiet end
		for i, one in ipairs(list) do
			M.Text(well, one.name, 17, 2, 4 + (i - 1) * row, w - 92, Rarity(one.rarity), LEFT, { Name = "Row" .. i })
			M.Text(well, chance(one.chance), 17, w - 90, 4 + (i - 1) * row, 74, nil, Enum.TextXAlignment.Right, { Name = "Chance" .. i })
		end
	end
	column("Trait", genes, 20, 318, true)
	column("Height", Genetics.Heights, 368, 194, false)
	column("Body", Genetics.Bodies, 592, 200, false)
	M.Text(face, "Trait: Epic or better by roll " .. Genetics.Pity.Epic, 15.3, 20, 266, 330, nil, LEFT, { Name = "Sub" })
	local text, robux, kind = api.button(entry)
	if text then api.press(face, "Buy", text, robux, kind, 368, 254, 420, 44, 25, function() api.buy(entry) end) end
end

------------------------------------------------------------------ the pages
-- does this page have anything of its own to say about `tab`? (Auras keeps the grid of cards)
function Pages.Has(tab: string): boolean return tab == "Passes" or tab == "Boosts" or tab == "Bundles" end
-- draws the page; gives back its list (it keeps its place when the page is drawn again) and where it should start
function Pages.Draw(body: Instance, tab: string, api): (ScrollingFrame?, Vector2?)
	if tab == "Passes" then best(body, api) return nil, nil end
	if tab == "Boosts" then return boosts(body, api) end
	return packs(body, api), nil
end
-- everything a page shows, in one text: the page is drawn again only when this changes
function Pages.Signature(tab: string, ctx): string
	local out = { tostring(ctx.focus()), tostring(ctx.spurts()), tostring(ctx.slots()) }
	for _, entry in ipairs(ctx.items) do
		if entry.tab == tab then table.insert(out, entry.item.key .. tostring(ctx.soldOut(entry)) .. tostring(ctx.owned(entry)) .. tostring(ctx.live(entry)) .. tostring(ctx.full(entry)) .. (if entry.item.coins then tostring(ctx.coinsOf(entry.item)) else "")) end
	end
	if tab == "Bundles" then for _, key in ipairs(BEST) do local e = ctx.entry(key) table.insert(out, tostring(e and ctx.live(e)) .. tostring(e and ctx.soldOut(e))) end end
	return table.concat(out, "~")
end
return Pages
]=] },
	{ function() return S.UI.IconMenus end, "Tilt", [=[
-- Tilt idea from UI PACK (SLICE), free kit. The code is our own.
-- IconMenus.Tilt: the real 3D tilt from the owner's recording. The open window hangs on an unseen plate in front of the camera and turns in true perspective.
-- Mouse: the side you point at stays where it is, the far side sinks back. Finger: the same round the last tap, then flat again, never while scrolling. It pops open in 0.6 s.
-- Own switch: Config/GlowUI Tilt3D. Off, Reduced Motion or a controller = the flat window, same layout. One loop, only for the open window.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Layout = require(script.Parent.Parent.Layout)
local Motion = require(script.Parent.Motion)

local Tilt = {}
Tilt.Max = { Mouse = Vector2.new(10, 7), Finger = Vector2.new(4, 3) } -- degrees: sideways, up and down
Tilt.Away = 2 -- studs in front of the camera (near, so no wall stands between). It looks the same at any distance: the plate grows with it
Tilt.Open, Tilt.Close, Tilt.From, Tilt.Lean = 0.6, 0.24, 0.3, 0.45 -- seconds, seconds, first size, seconds a finger's lean stays
function Tilt.Wanted(): boolean return GlowUI.On("Tilt3D") and not Glow.Still() and not Kit.UsingGamepad() end
-- Coach Dex's tours and the tutorial darken the flat screen round one button: a window they still have to show opens flat, the next time it tilts
function Tilt.Pointing(gui: string, tab: string?): boolean
	local UIBus = require(script.Parent.Parent.UIBus)
	if UIBus.InTutorial() or UIBus.TourRunning then return true end
	local data = require(Shared.ClientData).Get()
	if not data or (type(data.settings) == "table" and data.settings.hints == "Off") then return false end
	local seen = type(data.guides) == "table" and type(data.guides.seen) == "table" and data.guides.seen or {}
	for _, tour in ipairs(require(Shared.Config.Guides).Tours) do
		if tour.gui == gui and (not tour.tab or tour.tab == tab) and not seen["Tour:" .. tour.id] then return true end
	end
	return false
end

-- the size while it opens: a little past full, then back (Back easing)
function Tilt.Pop(t: number): number
	local u = math.clamp(t, 0, 1) - 1
	return Tilt.From + (1 - Tilt.From) * (1 + 2.70158 * u ^ 3 + 1.70158 * u ^ 2)
end
local count = 0
local open = 0 -- tilted windows open now (one can open while another closes)
-- name labels, your own white outline and the phone's joystick + jump button are drawn over a tilted window: gone while one is open
-- (JoystickClient keeps GuiService.TouchControlsEnabled on, so only the joystick's own screen is hidden here)
local seen: number? = nil
local pad: ScreenGui? = nil
local askers = {}
-- the names over people's heads are gone while a window (tilted or flat) asks for it
function Tilt.Names(who: string, away: boolean)
	askers[who] = if away then true else nil
	local body = Players.LocalPlayer.Character
	local human = body and body:FindFirstChildOfClass("Humanoid")
	local rim = body and body:FindFirstChild("PlayerOutline")
	if rim then rim.Enabled = next(askers) == nil end -- (it is drawn through a window)
	if not human then return end
	if next(askers) then
		if human.NameDisplayDistance > 0 then seen, human.NameDisplayDistance = human.NameDisplayDistance, 0 end
	elseif seen then
		human.NameDisplayDistance = seen
		seen = nil
	end
end
local function calm(on: boolean)
	Tilt.Names("tilted", on)
	local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if on and not pad then
		local touch = gui and gui:FindFirstChild("TouchGui")
		if touch and touch.Enabled then pad, touch.Enabled = touch, false end
	elseif not on and pad then
		pad.Enabled = true
		pad = nil
	end
end
local function plate(size: Vector2, away: () -> ())
	count += 1
	local bind = "MenuPlate" .. count
	local p = { size = size }
	local function part(name: string, seen: number): Part
		local item = Instance.new("Part")
		item.Name, item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow, item.Transparency = name, true, false, false, false, false, seen
		item.Color, item.Material = Color3.new(0, 0, 0), Enum.Material.SmoothPlastic
		item.Parent = workspace.CurrentCamera
		return item
	end
	local face, dim = part("MenuPlate", 1), part("MenuDim", 1) -- (the dim: a dark sheet behind the window, it works at graphics 1 too)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face, gui.AlwaysOnTop, gui.LightInfluence = "MenuPlate", face, Enum.NormalId.Front, true, 0
	gui.ResetOnSpawn, gui.ZIndexBehavior, gui.SizingMode, gui.CanvasSize = false, Enum.ZIndexBehavior.Sibling, Enum.SurfaceGuiSizingMode.FixedSize, size
	-- (a tap beside the window closes it and never reaches the world)
	Glow.New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, gui).Activated:Connect(away)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	p.gui = gui

	-- the finger: where it was let go, and when; a finger that moves is scrolling. While it is down the window stands still:
	-- a window that leans under the finger turns the tap into a drag, and the button never hears it
	local finger = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local touch, touched, moved, down = nil, 0, false, false
	local links = {}
	if finger then
		table.insert(links, UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			-- (Roblox counts a tap from under its top bar and past the notch; the screen itself starts earlier)
			touch, touched, moved, down = Vector2.new(input.Position.X, input.Position.Y) - game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min, os.clock(), false, true
		end))
		table.insert(links, UserInputService.InputChanged:Connect(function(input)
			if touch and input.UserInputType == Enum.UserInputType.Touch and (Vector2.new(input.Position.X, input.Position.Y) - game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min - touch).Magnitude > 10 then moved = true end
		end))
		table.insert(links, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then touched, down = os.clock(), false end
		end))
	end
	local now, began, ended, icon = Vector2.zero, os.clock(), nil, nil
	-- the place under the mouse (or the last tap), -1 to 1 of the screen
	local function place(at: Vector2): Vector2 return Vector2.new(math.clamp(at.X / p.size.X * 2 - 1, -1, 1), math.clamp(at.Y / p.size.Y * 2 - 1, -1, 1)) end
	local function step(dt: number)
		local camera = workspace.CurrentCamera
		if not camera then return end
		local t = (os.clock() - began) / Tilt.Open
		local out = if ended then (os.clock() - ended) / Tilt.Close else 0
		if out >= 1 then p.destroy() return end
		local view = camera.ViewportSize
		local want, most = Vector2.zero, if finger then Tilt.Max.Finger else Tilt.Max.Mouse
		if t >= 1 and not ended and not UserInputService:GetFocusedTextBox() and not Kit.UsingGamepad() then
			local at = if not finger then UserInputService:GetMouseLocation() elseif touch and not moved and not down and os.clock() - touched < Tilt.Lean then touch else nil
			if at then want = place(at) end
		end
		local held = if finger then down else UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		if not held then now = now:Lerp(want, 1 - math.exp(-dt * 7)) end
		-- (a finger has no mouse to follow, so there the window also swings in from the side)
		local swing = if finger then 4 * (1 - math.clamp(t, 0, 1)) ^ 2 else 0
		local yaw, pitch = math.rad(swing - now.X * most.X), math.rad(-now.Y * most.Y)
		local size1 = Tilt.Pop(t) * (1 - out * out * 0.7)
		local ay = math.tan(math.rad(camera.FieldOfView / 2))
		local ax = ay * view.X / view.Y
		if face.Parent ~= camera then face.Parent, dim.Parent = camera, camera end
		face.Size = Vector3.new(2 * Tilt.Away * ax * p.size.X / view.X * size1, 2 * Tilt.Away * ay * p.size.Y / view.Y * size1, 0.05)
		-- (its front looks at the camera; 0.025 = half its thickness)
		-- the window turns round the place under the mouse: that button stays where it is and as big as it is, the far side sinks. So nothing slides away from the mouse and nothing leaves the screen
		local turned = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
		local spot = Vector3.new(now.X * ax * p.size.X / view.X, -now.Y * ay * p.size.Y / view.Y, 0) * Tilt.Away * size1
		face.CFrame = camera.CFrame * CFrame.new(0, 0, -Tilt.Away) * CFrame.new(spot - turned * spot) * turned * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, 0.025)
		dim.Size = Vector3.new(8 * ax * Tilt.Away, 8 * ay * Tilt.Away, 0.05)
		dim.CFrame = camera.CFrame * CFrame.new(0, 0, -Tilt.Away * 1.8)
		dim.Transparency = 1 - 0.5 * math.clamp(t * 3, 0, 1) * (1 - out)
		-- the pictures stand in front of their cards: they move against the turn (a finger has no mouse: a small slow sway)
		if t > 1 and not ended and not held and Motion.Rich() then
			if finger then Motion.Drift(gui, 0.5 * math.sin(t * 0.9), 0.4 * math.sin(t * 0.7 + 1)) else Motion.Drift(gui, now.X, now.Y) end
		end
		-- the title's picture floats a little
		if not (icon and icon.Parent) then icon = gui:FindFirstChild("TitleIcon", true) end
		if icon and t > 1 then icon.Rotation = (icon:GetAttribute("Lean") or 0) + math.sin((t - 1) * 1.1) * 5 end
	end
	function p.destroy()
		RunService:UnbindFromRenderStep(bind)
		for _, link in ipairs(links) do link:Disconnect() end
		gui:Destroy()
		face:Destroy()
		dim:Destroy()
	end
	function p.close() ended = os.clock() end
	step(0)
	-- (after the camera has moved, or the window would shake behind it)
	RunService:BindToRenderStep(bind, Enum.RenderPriority.Last.Value, step)
	return p
end

local function backdropOf(modal, on: boolean)
	local back = modal.gui:FindFirstChild("Backdrop")
	if back then back.Visible = on end
	-- (flat screens always draw over a tilted window: UI/TopBar takes its row away while this is set)
	open += if on then -1 else 1
	Players.LocalPlayer:SetAttribute("MenuTilted", if open > 0 then true else nil)
	calm(open > 0)
end
-- an older window hangs on the same plate: its whole root moves over when it opens and back when it is closed
-- FLAT: your live body stands beside these two (the plate's dark sheet would lie over it); the admin's panel stays plain
local FLAT = { MusclesScreen = true, GeneticsScreen = true, AdminPanel = true }
function Tilt.Old(modal)
	local gui, root = modal.gui, modal.root
	if FLAT[gui.Name] then return end
	local p = nil
	local function back()
		local was = p
		if not was then return end
		p = nil
		root.Parent = gui
		backdropOf(modal, true)
		was.destroy()
	end
	local function look()
		if not gui.Enabled then return back() end
		if p or not modal.isOpen() or not root.Visible or not Tilt.Wanted() or Tilt.Pointing(gui.Name) then return end
		for _, item in ipairs(gui:GetChildren()) do if item:IsA("Frame") and string.sub(item.Name, 1, 4) == "Icon" then return end end -- (a new window has its own plate)
		local size = Layout.Screen()
		p = plate(size, function() modal.close() end)
		root.ZIndex, root.Parent = 5, p.gui
		backdropOf(modal, false)
	end
	gui:GetPropertyChangedSignal("Enabled"):Connect(look)
	Layout.OnViewport(function()
		if not p then return end
		p.size = Layout.Screen()
		p.gui.CanvasSize = p.size
	end)
end

function Tilt.Attach(modal, holder: Frame, shut: () -> ())
	local api, p, flat = {}, nil, false
	local function backdrop(on: boolean) backdropOf(modal, on) end
	function api.active(): boolean return p ~= nil end
	-- fresh = the window opens now (else it is drawn again: a flat one stays flat until it closes)
	function api.start(fresh: boolean, tab: string?)
		if fresh then flat = false end
		if flat or Tilt.Pointing(modal.gui.Name, tab) then
			flat = true
			api.stop()
			return
		end
		local size = Layout.Screen()
		if not p then
			if not Tilt.Wanted() then return end
			local mine
			mine = plate(size, function() if p == mine then shut() end end)
			p = mine
			holder.Parent = p.gui
			backdrop(false)
		end
		p.size, p.gui.CanvasSize, holder.Size = size, size, UDim2.fromOffset(size.X, size.Y)
	end
	-- shrink = the window closes: its picture gets small and goes; else it is gone at once (an old window takes over)
	function api.stop(shrink: boolean?)
		local was = p
		if not was then return end
		p = nil
		if shrink then
			local ghost = Glow.New("Frame", { Name = "Closing", Size = holder.Size, ZIndex = 5 }, was.gui)
			ghost.Interactable = false
			for _, child in ipairs(holder:GetChildren()) do child.Parent = ghost end
		end
		holder.Size, holder.Parent = UDim2.fromScale(1, 1), modal.gui
		backdrop(true)
		if shrink then was.close() else was.destroy() end
	end
	return api
end
return Tilt
]=] },
	{ function() return S.UI.IconMenus end, "Walk", [=[
-- IconMenus.Walk: the walking screen's tiles in the bought icons' look. The old scripts keep every rule (locks, dots, places); this paints.
local Players = game:GetService("Players")
local Shared = script.Parent.Parent.Parent
local M = require(script.Parent)
local IconArt = require(Shared.Config.IconArt)
local Glow = require(script.Parent.Parent.Glow)
local Calm = require(script.Parent.Calm) -- (25 Dec) the calm walking screen, its own switch: IconCalm
local C = M.Color
local Walk = {}
Walk.Gap = 16 -- (SideMenu units, under a tile of 60)
function Walk.Share(onScreen: number): number -- a tile is 68 px of the 844 px drawing on a phone, 92 of 1220 on a PC
	local s = Glow.Screen()
	return (if s.phone then 68 else 92) * s.unit / math.max(onScreen, 1)
end
local B = IconArt.Button
local LOOK = { Store = { B.Shop, "Shop", M.Of("Store") }, Muscles = { B.Body, "Body", M.Of("Muscles") }, Inventory = { B.Items, "Items", M.Of("Inventory") }, Menu = { B.More, "More", M.Of("Menu") },
	TopAdvent = { "calendar", "Xmas", M.Of("TopAdvent") }, TopDaily = { "gifts", "Daily", M.Of("TopDaily") } }
function Walk.Has(id: string): boolean return LOOK[id] ~= nil end

-- the same table SideMenu's own makeTile gives back
function Walk.Tile(id: string, cfg, parent: Instance, size: number)
	local Theme = require(script.Parent.Parent.Theme)
	local UIBus = require(script.Parent.Parent.UIBus)
	local look = LOOK[id]
	local s = size
	local button = Glow.New("TextButton", { Name = id, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(s, s), ZIndex = 2 }, parent)
	local face = Glow.New("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, button)
	local ring = M.Tint(face, look[3], s / 92, s, s)
	local art = M.Icon(face, look[1], s * 0.04, -s * 0.24, s * 0.92) -- (it ends above the word)
	local label = M.Text(face, look[2], s * (if M.Skin() then 0.27 else 0.25), -10, s * (if M.Skin() then 0.68 else 0.71), s + 20, nil, nil, { Name = "Label" })
	label:SetAttribute("AllowSmall", true)
	-- (an old script writes some words in capitals: XMAS)
	label:GetPropertyChangedSignal("Text"):Connect(function() if label.Text ~= look[2] and string.upper(look[2]) == label.Text then label.Text = look[2] end end)
	local dot = M.Dot(face, s - 14, -8, "!", s * 0.33)
	dot.Name, dot.Visible = "Badge", false
	Glow.Press(button)
	local entry = { id = id, order = if id == "Muscles" then 2.5 else (cfg.order or 50), button = button, label = label, count = 0, dot = false, active = false, hover = false,
		face = face, border = ring, isNew = false, locked = false, inDrawer = false }
	local skin = M.Skin()
	function entry.paint()
		if skin then return Theme.Tween(ring, { ImageTransparency = if (entry.active or entry.hover) and not entry.locked then 0 else 1 }, 0.15) end
		Theme.Tween(ring, { ImageColor3 = if entry.active and not entry.locked then C.White else look[3], ImageTransparency = if entry.hover or entry.active then 0 else 0.15 }, 0.15)
	end
	-- (calm screen, phone) smaller and in one column: the picture stays inside its tile, so the next word is never covered
	function entry.small(tiny: boolean)
		art.Position, art.Size = UDim2.fromOffset(s * (if tiny then 0.13 else 0.04), s * (if tiny then -0.06 else -0.24)), UDim2.fromOffset(s * (if tiny then 0.74 else 0.92), s * (if tiny then 0.74 else 0.92))
	end
	function entry.paintLock()
		art.ImageTransparency = if entry.locked then 0.6 else 0
		label.TextTransparency = if entry.locked then 0.5 else 0
		entry.paint()
	end
	function entry.paintBadge()
		dot.Visible = not entry.locked and (entry.isNew or entry.count > 0 or entry.dot) and not UIBus.InQuietStart()
		dot:FindFirstChild("Text").Text = if entry.count > 0 then tostring(math.min(entry.count, 99)) else "!"
	end
	button.MouseEnter:Connect(function() entry.hover = true entry.paint() end)
	button.MouseLeave:Connect(function() entry.hover = false entry.paint() end)
	button.Activated:Connect(function() entry.hover = false entry.paint() end) -- (the tiles hide under the mouse: MouseLeave never comes, the ring stayed on)
	entry.paint()
	return entry
end
-- the row at the top right: only Christmas (after Christmas: Daily) and the show's clock stay, the rest is in More
function Walk.Row(row: Instance, entries)
	if not M.On("More") then return end
	local away = row:FindFirstChild("IconAway") or Glow.New("Frame", { Name = "IconAway", Visible = false, Size = UDim2.fromOffset(0, 0) }, row) -- (not a Folder: tiles inside one are still drawn)
	local xmas = entries.Advent and (entries.Advent.button.Visible or entries.Advent.button:GetAttribute("SteppedAside"))
	for id, entry in pairs(entries) do
		local keep = id == "Show" or id == "Advent" or (id == "Daily" and not xmas)
		if Calm.Walking() and keep and id ~= "Show" then keep = (entry.dot or (entry.count or 0) > 0) and entry.button:GetAttribute("Present") ~= false end -- (only while a present is ready; else it waits in More)
		local want = if keep then row else away
		if entry.button.Parent ~= want then entry.button.Parent = want end
	end
end
-- the growth card: your own face, Grow!, the number and the bar (it reads the words the old card writes)
function Walk.Strip(strip: GuiObject, title: TextLabel, pct: TextLabel, needs: TextLabel)
	local away = Glow.New("Frame", { Name = "Away", Visible = false }, strip)
	for _, child in ipairs(strip:GetChildren()) do
		if child ~= away and child:IsA("GuiObject") then child.Parent = away elseif child:IsA("UIStroke") then child.Enabled = false end
	end
	strip:SetAttribute("GlowStrip", true)
	strip:SetAttribute("IconStrip", true) -- (ProgressClient then stops painting the old card under this one)
	local face = Glow.New("Frame", { Name = "IconCard", Size = UDim2.fromScale(1, 1), ZIndex = 2 }, strip)
	local card = M.Grow(face, "rbxthumb://type=AvatarHeadShot&id=" .. Players.LocalPlayer.UserId .. "&w=150&h=150")
	local word, big, todo, set = card.word, card.big, card.todo, card.set
	local function words()
		local text = string.upper(title.Text) -- (the kit writes TAP TO GROW as Tap To Grow: "Grow now!" never came)
		local ready = text == "TAP TO GROW" or text == "ALTER NOW"
		word.Text = if text == "TAP TO GROW" then "Grow now!" elseif text == "ALTER NOW" then "Change now!" elseif text == "HALL OF FAME" then "Hall of Fame"
			elseif string.sub(text, 1, 6) == "NEXT: " then string.sub(text, 7, 7) .. string.lower(string.sub(text, 8)) else "Grow!"
		big.Text = pct.Text
		-- ("SHOULDERS FULL · TRAIN CHEST": only what to do now fits)
		local say = string.match(needs.Text, "· (.+)$") or needs.Text
		todo.Text = string.upper(string.sub(say, 1, 1)) .. (if string.upper(say) == say then string.lower(string.sub(say, 2)) else string.sub(say, 2))
		set((tonumber((string.gsub(pct.Text, "%D", ""))) or 0) / 100)
		word.TextColor3 = if ready then Color3.fromHex("#7DFFB0") else C.White
	end
	title:GetPropertyChangedSignal("Text"):Connect(words)
	pct:GetPropertyChangedSignal("Text"):Connect(words)
	needs:GetPropertyChangedSignal("Text"):Connect(words)
	words()
	if Calm.On() then Calm.Strip(strip, face, title, pct, needs) end
end
-- a slot of the item bar: its picture and a big xN
function Walk.Slot(face: GuiObject, boostId: string?, count: TextLabel)
	local art = IconArt.Item[boostId or ""]
	local old = face:FindFirstChild("Icon")
	if art and old then
		old.Visible = false
		M.Icon(face, art, 0, 0, 10, { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.86, 0.86) })
	end
	if M.Skin() then
		M.Slot(face, M.Of("Slot"))
		count.TextStrokeTransparency = 1
		count.ZIndex = 30001 -- (over the picture)
		if not count:FindFirstChildWhichIsA("UIStroke") then M.Edge(count, 13) end
	end
	count.TextSize, count.Size, count.Position = 16, UDim2.fromOffset(36, 18), UDim2.new(1, -2, 1, -1)
	count.FontFace = if M.Skin() then require(script.Parent.Paint).Font else Glow.Black
	if M.Skin() then count.TextSize, count.Position = 15, UDim2.new(1, -2, 1, 2) end
	count:SetAttribute("KeepFont", true)
end
return Walk
]=] },
	{ function() return S.UI.IconMenus end, "Xmas", [=[
-- IconMenus.Xmas: the whole Christmas window: Days, Prizes, Climb, Present. Prices, chances and what a tap does come from AdventClient (ctx).
-- The Saturday drop has no tab of its own any more: there is only one, and it is open, so it stands in Prizes (24 Dec; "SAT 12 DEC" was the day it opened).
local M = require(script.Parent)
local Paint = require(script.Parent.Paint)
local Pieces = require(script.Parent.Parent.Pieces)
local C = M.Color
local LEFT = Enum.TextXAlignment.Left
local Xmas = {}
Xmas.Tabs = { { id = "Calendar", text = "Days", art = "calendar" }, { id = "Rewards", text = "Prizes", art = "gifts" }, { id = "Climb", text = "Climb", art = "trophy" }, { id = "Present", text = "Present", art = "gift_red" } }

-- a green button with the Robux sign and a price
local function robux(parent: Instance, name: string, price: number, size: number, x: number, y: number, w: number, h: number, fn: () -> ())
	local b, word = M.Button(parent, name, "green", tostring(price), size, x, y, w, h, fn)
	local s = math.floor(size * 0.95)
	word.Position += UDim2.fromOffset(s / 2 + 1, 0)
	Pieces.Icon("robux", Color3.new(1, 1, 1), { Name = "Robux", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -size * 0.29 * #tostring(price) - 2, 0.5, -2), Size = UDim2.fromOffset(s, s), ZIndex = word.ZIndex, Parent = word.Parent })
	return b
end
local asked = {} -- (you tapped Get: the big band comes when it is yours)
-- one prize you get for candy canes. it: id, name, image, perk, price, color, state = "soon" | "save" | "ready" | "mine" | "worn", left (soon), step (Climb)
local function prize(stage: Instance, api, ctx, it, x: number, w: number, have: number)
	local face = M.Card(stage, "Prize" .. it.id, x, 66, w, 308, M.Of("Prize"), true, nil, { calm = it.state == "soon", ready = it.state == "ready", at = { w / 2, 78 } })
	local pic = M.Icon(face, it.image, (w - 146) / 2, 8, 146)
	if it.step then M.Text(face, tostring(it.step), 42, 12, 10, 44, nil, LEFT) end
	M.Text(face, it.name, 26, 8, 158, w - 16)
	M.Text(face, it.perk, 18, 8, 192, w - 16)
	if it.state == "save" or it.state == "ready" then
		local _, set = M.Bar(face, it.state == "ready", 18, 220, w - 36, 16)
		set(have / it.price)
		M.Text(face, if it.state == "ready" then "Ready!" else ctx.format(math.min(have, it.price)) .. " / " .. ctx.format(it.price), 16, 18, 220, w - 36)
	end
	if asked[it.id] and (it.state == "mine" or it.state == "worn") then
		asked[it.id] = nil
		if M.Skin() then require(script.Parent.Motion).Band(it.name .. "!", M.Of("best")) end
	end
	local function go()
		api.once("prize" .. it.id, function()
			if it.state == "ready" then asked[it.id] = true end
			ctx.use(it.id)
		end)
	end
	local by, bh = 246, 50
	if it.state == "soon" then M.Button(face, "Soon", "off", "In " .. it.left, 22, 16, by, w - 32, bh)
	elseif it.state == "worn" then
		local _, word = M.Button(face, "TakeOff" .. it.id, "glass", "Wearing", 24, 16, by, w - 32, bh, go)
		M.Icon(word.Parent, "check", w - 78, 8, 32)
	elseif it.state == "mine" then M.Button(face, "Wear" .. it.id, "green", "Wear", 28, 16, by, w - 32, bh, go)
	else
		local text = (if it.state == "ready" then "Get  " else "") .. ctx.format(it.price)
		local _, word = M.Button(face, "Get" .. it.id, if it.state == "ready" then "green" else "glass", text, 26, 16, by, w - 32, bh, go)
		word.Position -= UDim2.fromOffset(17, 0)
		M.Icon(word.Parent, "cane", (w - 32) / 2 + #text * 7 - 10, 6, 36)
	end
	ctx.seen(it.id, face, pic)
end
local function prizes(stage: Instance, api, ctx, list, width: number)
	local w = (width - 8 * (#list - 1)) / math.max(#list, 1)
	for i, it in ipairs(list) do prize(stage, api, ctx, it, 24 + (i - 1) * (w + 8), w, ctx.canes()) end
end
local function rewards(stage: Instance, api, ctx)
	-- (what is for sale: canes, the pass, a present for a friend; nothing for sale = the prizes take the whole page)
	local x, w, packs, pass = 556, 272, ctx.packs(), ctx.pass()
	local none = #packs == 0 and not pass and not ctx.gift
	prizes(stage, api, ctx, ctx.prizes(), if none then 804 else 524)
	for i, p in ipairs(packs) do
		local face = M.Card(stage, "Pack" .. p.key, x, 66 + (i - 1) * 62, w, 56, M.Of("CanePack"), false, nil, { at = false })
		M.Icon(face, "cane", 8, 5, 46)
		M.Text(face, "+" .. ctx.format(p.canes), 24, 58, if p.more then 8 else 18, 100, nil, LEFT)
		if p.more then M.Text(face, p.more .. "% more", 16, 58, 34, 100, C.Coin, LEFT) end
		robux(face, "Buy" .. p.key, p.price, 20, 164, 8, 98, 40, function()
			api.click()
			p.buy()
		end)
	end
	if pass then
		local face = M.Card(stage, "PackPass", x, 252, w, 62, M.Of("BigPass"), true, nil, { at = false })
		M.Icon(face, "starwings", 4, 8, 46)
		M.Text(face, "Holiday Pass", 16, 52, 10, 118, nil, LEFT)
		M.Text(face, "2x canes", 16, 52, 34, 100, nil, LEFT)
		if pass.mine then M.Icon(face, "check", 214, 10, 42) else robux(face, "BuyPass", pass.price, 19, 176, 11, 88, 40, function()
			api.click()
			pass.buy()
		end) end
	end
	if ctx.gift then
		local _, word = M.Button(stage, "Gift", "glass", "Gift a friend", 20, x, 322, w, 50, function()
			api.click()
			ctx.gift()
		end)
		M.Icon(word.Parent, "gift_red", 10, 5, 38)
	end
end
local function present(stage: Instance, api, ctx)
	local P, have = ctx.present, ctx.canes()
	local got = P.got() -- (what came out of the last one)
	local w = 296
	local face = M.Card(stage, "Star", 24, 66, w, 308, if got then M.Rare(got.rarity) else M.Of("StarPresent"), true, nil, { at = { w / 2, 100 } })
	local pic = M.Icon(face, if got then got.art else "gift_red", (w - 158) / 2, 14, 158)
	M.Text(face, if got then got.text else "Star Present", if got then 22 else 28, 10, 184, w - 20, nil, nil, { TextWrapped = true, Size = UDim2.fromOffset(w - 20, 56) })
	local enough = have >= P.price
	local text = (if got then "Again  " else "Open  ") .. P.price
	local _, word = M.Button(face, "Main", if enough then "green" else "glass", text, 26, 16, 246, w - 32, 50, function() api.once("present", P.open) end)
	word.Position -= UDim2.fromOffset(17, 0)
	M.Icon(word.Parent, "cane", (w - 32) / 2 + #text * 7 - 10, 6, 36)
	P.seen(pic)
	for i, r in ipairs(P.list) do
		local x, y = 328 + (i - 1) % 2 * 252, 66 + (i - 1) // 2 * 95
		local f = M.Card(stage, "In" .. i, x, y, 248, 89, M.Rare(r.rarity), false, nil, { at = { 44, 44 } })
		M.Icon(f, r.art, 8, 11, 66)
		M.Text(f, r.text, 16, 77, 9, 108, nil, LEFT, { TextWrapped = true, Size = UDim2.fromOffset(108, 64), TextYAlignment = Enum.TextYAlignment.Center })
		M.Text(f, r.chance, 23, 184, 32, 58, M.Rare(r.rarity))
	end
	M.Text(stage, "Same chances for everyone", 16, 328, 355, 500, C.Quiet)
end
-- ctx: canes(), format(n), prizes(), climb() (lists for `prize`), use(id), seen(id, face, picture), packs(), pass(), gift(), present; and: modal, tab(), openTab(id), days, state(day), canes(), prize (day 24's name), open(day), openAll(), how(), invite(), inviteCanes
function Xmas.Start(ctx)
	-- (25 Dec) card and present in turn: a present never has the colour of its card, and every row starts with the next pair
	local PAIR = { "gift_green", "gift_red", "gift_purple" }
	local api
	local function ready(): number
		local n = 0
		for day = 1, ctx.days do if ctx.state(day) == "ready" then n += 1 end end
		return n
	end
	api = M.Window(ctx.modal, { name = "Xmas", title = "Xmas", art = "calendar", color = "xmas", small = true, tabs = Xmas.Tabs, tab = ctx.tab,
		pick = function(id)
			ctx.openTab(id)
			api.refresh()
		end,
		key = function()
			local out = { tostring(ctx.canes()), if ctx.tab() == "Calendar" then ctx.left() else ctx.now() }
			for day = 1, ctx.days do table.insert(out, string.sub(ctx.state(day), 1, 1)) end
			return table.concat(out)
		end,
		draw = function(stage)
			M.Icon(stage, "cane", 684, 10, 38)
			M.Text(stage, tostring(ctx.canes()), 22, 722, 19, 54, nil, LEFT)
			local tab = ctx.tab()
			if tab == "Rewards" then return rewards(stage, api, ctx) elseif tab == "Climb" then return prizes(stage, api, ctx, ctx.climb(), 804) elseif tab == "Present" then return present(stage, api, ctx) end
			local n, newest = ready(), 0
			for day = 1, ctx.days - 1 do if ctx.state(day) == "ready" then newest = day end end
			for day = 1, ctx.days - 1 do
				local state = ctx.state(day)
				local hot = state == "ready"
				local x, y = 24 + (day - 1) % 6 * 88, 66 + (day - 1) // 6 * 78
				local present, done = PAIR[((day - 1) % 6 + (day - 1) // 6) % 3 + 1], state == "claimed"
				local face = M.Card(stage, "Day" .. day, x, y, 82, 72, M.Of("Calendar"), hot, if state == "claimed" then nil else function()
					if hot then api.once("day" .. day, function() ctx.open(day) end) else ctx.open(day) end
				end, { calm = not hot, ready = hot, at = false, picked = day == newest })
				M.Icon(face, present, if hot then 15 else 11, if hot then -6 else 2, if hot then 54 else 62, { ImageTransparency = if done then 0.55 elseif hot then 0 else 0.25 })
				M.Text(face, tostring(day), 17, if M.Skin() then 9 else 7, 6, 40, nil, LEFT)
				if hot and M.Skin() then M.Go(face, "Open!", 17, 6, 44, 70, 23) elseif hot then M.Text(face, "Open!", 18, 2, 49, 78)
				elseif state == "claimed" then M.Icon(face, "check", 17, 12, 48) else M.Lock(face, 56, 44, 21) end
			end
			if n >= 2 then
				local b = M.Button(stage, "OpenAll", "green", "Open\nall " .. n, 19, 464, 304, 82, 62, function() api.once("all", ctx.openAll) end)
				local word = b:FindFirstChild("Word", true)
				word.Size = UDim2.new(1, -8, 0, 50)
			end
			local state = ctx.state(ctx.days)
			local last = M.Card(stage, "Day" .. ctx.days, 562, 66, 266, 308, M.Of("BigDay"), true, nil, { at = { 133, 88 } })
			M.Text(last, tostring(ctx.days), 46, 14, 10, 90, nil, LEFT)
			M.Icon(last, "gifts", 58, 14, 150)
			M.Text(last, ctx.prize, 29, 8, 166, 250, C.Sky)
			M.Button(last, "How", "glass", "?", 20, 220, 10, 36, 34, function()
				api.click()
				ctx.how()
			end)
			if state == "ready" then M.Button(last, "Main", "green", "Open!", 30, 16, 202, 234, 50, function() api.once("last", function() ctx.open(ctx.days) end) end)
			else M.Button(last, "Wait", "off", if state == "claimed" then "Opened!" else ctx.left(), 25, 16, 202, 234, 50) end
			local _, word = M.Button(last, "Invite", "glass", "Invite  +" .. ctx.inviteCanes, 18, 16, 260, 234, 40, function()
				api.click()
				ctx.invite()
			end)
			M.Icon(word.Parent, "cane", 186, 4, 32)
		end })
	return api
end
return Xmas
]=] },
}
local SWITCH = "GlowUI.Switch = {\n"
local NEW = [[GlowUI.Switch = {
	-- (after Christmas) the menus with the owner's bought icons: Shared/UI/IconMenus. One switch a screen, each works alone. Studio: workspace attribute TestIconMore = true ...
	IconMore = false,
	IconDaily = false,
	IconItems = false,
	IconShop = false,
	IconXmas = false,
	IconWalk = false, -- not together with Hud
	Tilt3D = false, -- the windows above hang in 3D and turn towards the mouse
]]
local ON = "function GlowUI.On(screen: string): boolean\n	if GlowUI.Switch[screen] == true then return true end\n"
local ON_NEW = ON .. "	if string.sub(screen, 1, 4) == \"Icon\" or screen == \"Tilt3D\" then return game:GetService(\"RunService\"):IsStudio() and workspace:GetAttribute(\"Test\" .. screen) == true end\n"
local config = S.Config.GlowUI
local src = config.Source
if not string.find(src, "IconMore", 1, true) then
	for _, p in ipairs({ { SWITCH, NEW }, { ON, ON_NEW } }) do
		local a, b = string.find(src, p[1], 1, true)
		if not a or string.find(src, p[1], b + 1, true) then return "NOTHING WRITTEN: GlowUI is not the one of v4828" end
		src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1)
	end
end
for _, m in ipairs(MODULES) do
	local ok, err = loadstring(m[3])
	if not ok then return "NOTHING WRITTEN: " .. m[2] .. ": " .. tostring(err) end
end
for _, m in ipairs(MODULES) do
	local parent = m[1]()
	local item = parent:FindFirstChild(m[2]) or Instance.new("ModuleScript")
	item.Name, item.Source, item.Parent = m[2], m[3], parent
end
config.Source = src
return "wrote " .. #MODULES .. " modules, switches in, all off"
