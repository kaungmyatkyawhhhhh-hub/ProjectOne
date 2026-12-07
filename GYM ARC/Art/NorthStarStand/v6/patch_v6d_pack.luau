-- v6d (8 Dec, founder: the Gauntlets + Pack ship in THIS publish; owner: "neon so bright", 30 deg peppermint title).
-- Run in Edit. Builds BOTH looks; StandV6Client shows one by the V6 attribute PackMode (false now; flip after the keys are live).
--   Header  : HeaderGui.Single (1 framed aura tile, NORTH STAR, stock, 799) | HeaderGui.Pack (gauntlets tile + red "+" + aura
--             tile, NORTH STAR PACK, stock, 1,299, "1,598 apart - SAVE 299"). GL style: no plate, names on the tiles.
--   Stats   : StatsGui.Single (7 aura rows, as v6b) | StatsGui.Pack (AURA 7 rows + GAUNTLETS 4 rows, grouped like GL).
--   BoardLift: PackImage/PackTag = gauntlets icon / "GAUNTLETS"; SingleImage/SingleTag = the lift art / "LIFT VFX".
--   BuyPad  : Big.OnTextPack = "BUY\n1,299".
--   Neon    : every Neon part of the stand (not the aura) gets a much darker colour (Neon brightens it; GL's edges are soft
--             and still coloured), lights at a third, the wall edge thinner. Originals kept as attribute NeonOrig.
-- The "NORTH STAR" title gets the shared peppermint effect from NorthStarTitleClient (Shared/UI/NorthStarTitle, store-design);
-- the pack title is applied by StandV6Client (NorthStarTitle.Apply).
local RS = game:GetService("ReplicatedStorage")
local Theme = require(RS.Shared.UI.Theme)
local FH, FN, FT = Theme.Fonts.Heading, Theme.Fonts.Number, Theme.Fonts.Chunky
local RED, WHITE, GOLD = Color3.fromHex("#FF1F35"), Color3.fromHex("#FFFFFF"), Color3.fromHex("#FFD36A")
local DARK = Color3.fromHex("#14060A")
local IMG = { aura = "rbxassetid://137712089409151", gaunt = "rbxassetid://107814008314385", lift = "" } -- lift: the board's current art (read below)
local V6 = workspace.Gym.NorthStarStandV6
local function new(cls, props, parent) local i = Instance.new(cls) for k, v in pairs(props) do i[k] = v end i.Parent = parent return i end

V6:SetAttribute("PackMode", false)
V6:SetAttribute("PackKey", "NorthStarPack")

-- 1. header
local hp = V6.Header.HeaderPanel
local W, H = 900, 600
hp.Size = Vector3.new(W / 100, H / 100, 0.05)
local g = hp.HeaderGui
g.CanvasSize = Vector2.new(W, H)
g:ClearAllChildren()
local TILE, PLUS = 210, 110
local function header(name, tiles, title, titleSize, price, note)
	local f = new("Frame", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = name == "Single" }, g)
	local rowW = #tiles * TILE + (#tiles - 1) * PLUS
	local row = new("Frame", { Name = "Tiles", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0, rowW, 0, TILE),
		BackgroundTransparency = 1 }, f)
	for i, t in ipairs(tiles) do
		local x = (i - 1) * (TILE + PLUS)
		local tile = new("ImageLabel", { Name = "Tile" .. i, Position = UDim2.new(0, x, 0, 0), Size = UDim2.new(0, TILE, 0, TILE), Image = t[1],
			ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = DARK, BorderSizePixel = 0 }, row)
		new("UIStroke", { Thickness = 3, Color = Color3.fromHex("#C8202E"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tile)
		local n = new("TextLabel", { Name = "ItemName", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -12, 0, 56),
			BackgroundTransparency = 1, Text = t[2], FontFace = FT, TextSize = 22, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Bottom, TextColor3 = WHITE }, tile)
		n:SetAttribute("NoFancy", true) -- the tile name stays plain white (the peppermint is the title's)
		new("UIStroke", { Thickness = 3, Color = Color3.new(0, 0, 0) }, n)
		if i < #tiles then
			local p = new("TextLabel", { Name = "Plus", Position = UDim2.new(0, x + TILE, 0, 0), Size = UDim2.new(0, PLUS, 1, 0), BackgroundTransparency = 1,
				Text = "+", FontFace = FH, TextSize = 120, TextColor3 = RED }, row)
			new("UIStroke", { Thickness = 4, Color = DARK }, p)
		end
	end
	local function line(nm, y, h, txt, font, size, col, stroke)
		local l = new("TextLabel", { Name = nm, Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, Text = txt,
			FontFace = font, TextSize = size, TextColor3 = col }, f)
		new("UIStroke", { Thickness = stroke, Color = DARK }, l)
		return l
	end
	local t = line("Title", 224, 112, title, FH, titleSize, WHITE, 6)
	t:FindFirstChildOfClass("UIStroke").Color = RED
	line("Count", 338, 62, "", FN, 52, WHITE, 4) -- live, StandV6Client
	line("Price", 398, 70, price, FN, 62, GOLD, 4)
	if note then line("Save", 466, 44, note, FT, 34, Color3.fromHex("#FF8A96"), 3) end
	line("Ends", if note then 512 else 470, 50, "", FT, 38, Color3.fromHex("#FF8A96"), 3)
	return f
end
header("Single", { { IMG.aura, "North Star" } }, "NORTH STAR", 108, "799 \u{E002}")
header("Pack", { { IMG.gaunt, "North Star Gauntlets" }, { IMG.aura, "North Star" } }, "NORTH STAR PACK", 92, "1,299 \u{E002}",
	"1,598 apart \u{00B7} SAVE 299")
V6.Header:PivotTo(V6.Header:GetPivot() + Vector3.new(0, 0.2, 0)) -- 0.4 taller canvas: keep its bottom clear of the swirls

-- 2. stats
local sg = V6:FindFirstChild("StatsGui", true)
local single = new("Frame", { Name = "Single", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, nil)
for _, c in ipairs(sg:GetChildren()) do c.Parent = single end
single.Parent = sg
local pack = new("Frame", { Name = "Pack", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, sg)
local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#0B0F18") }, pack)
new("UICorner", { CornerRadius = UDim.new(0.03, 0) }, bg)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#1B2440"), Color3.fromHex("#0A0D15")) }, bg)
new("TextLabel", { Name = "Title", Position = UDim2.new(0, 0, 0, 8), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "STATS",
	FontFace = FH, TextSize = 38, TextColor3 = WHITE }, bg)
new("Frame", { Name = "Rule", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 50), Size = UDim2.new(0.82, 0, 0, 3), BackgroundColor3 = RED, BorderSizePixel = 0 }, bg)
local y = 60
local function group(name, lines, headN)
	local gl = new("TextLabel", { Name = "Group" .. name, Position = UDim2.new(0, 18, 0, y), Size = UDim2.new(1, -36, 0, 30), BackgroundTransparency = 1, Text = name,
		TextXAlignment = Enum.TextXAlignment.Left, FontFace = FH, TextSize = 26, TextColor3 = Color3.fromHex("#FF6A78") }, bg)
	gl:SetAttribute("NoFancy", true) -- not the peppermint title
	y += 32
	for i, l in ipairs(lines) do
		local head = i <= headN
		local row = new("Frame", { Name = name .. "Row" .. i, Position = UDim2.new(0, 14, 0, y), Size = UDim2.new(1, -28, 0, 32),
			BackgroundTransparency = if head then 0.55 else 1, BackgroundColor3 = Color3.fromHex("#2A1018") }, bg)
		new("UICorner", { CornerRadius = UDim.new(0.3, 0) }, row)
		new("TextLabel", { Name = "Label", Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(0.62, 0, 1, 0), BackgroundTransparency = 1, Text = l[1],
			TextXAlignment = Enum.TextXAlignment.Left, FontFace = FT, TextSize = 24, TextColor3 = WHITE, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		new("TextLabel", { Name = "Value", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), BackgroundTransparency = 1,
			Text = l[2], TextXAlignment = Enum.TextXAlignment.Right, FontFace = FN, TextSize = if head then 27 else 24, TextColor3 = if head then GOLD else WHITE }, row)
		y += 34
	end
	y += 6
end
group("NORTH STAR", { { "Muscle EXP", "+100%" }, { "Coins", "x2.00" }, { "Offline Coins", "+100%" }, { "Show Prizes", "+50%" },
	{ "Spurt Progress", "+15%" }, { "Starlight", "+10% EXP" }, { "Lift VFX", "Custom" } }, 2)
group("GAUNTLETS", { { "Max Stamina", "+50%" }, { "Auto Rep Speed", "+35%" }, { "Boost Duration", "+50%" }, { "Rep Glow + Lift FX", "Custom" } }, 0)
assert(y <= 524, "pack stats overflow " .. y)

-- 3. right board + buy pad
local lift = V6.BoardLift
local liftArt = lift:FindFirstChild("Art", true)
lift:SetAttribute("SingleImage", liftArt and liftArt.Image or IMG.lift) lift:SetAttribute("SingleTag", "LIFT VFX")
lift:SetAttribute("PackImage", IMG.gaunt) lift:SetAttribute("PackTag", "GAUNTLETS")
local big = V6.BuyPad:FindFirstChild("Big", true)
big:SetAttribute("OnTextPack", "BUY\n1,299 \u{E002}")

-- 4. neon: darker colours (stand only), lights at a third, a thinner wall edge
local n, l = 0, 0
for _, d in ipairs(V6:GetDescendants()) do
	if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
		if not d:GetAttribute("NeonOrig") then d:SetAttribute("NeonOrig", d.Color:ToHex()) end
		local h, s, v = Color3.fromHex(d:GetAttribute("NeonOrig")):ToHSV()
		d.Color = Color3.fromHSV(h, math.min(1, s * 1.05), v * 0.26)
		n += 1
	elseif d:IsA("Light") then
		if not d:GetAttribute("BrightOrig") then d:SetAttribute("BrightOrig", d.Brightness) end
		d.Brightness = d:GetAttribute("BrightOrig") / 3
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then d.Range = math.min(d.Range, 8) end
		l += 1
	end
end
local bp = V6:FindFirstChild("BackPanel")
if bp then
	for _, e in ipairs(bp:GetChildren()) do
		if e.Name:sub(1, 4) == "Edge" then
			if e.Name == "EdgeTop" then e.Size = Vector3.new(e.Size.X, 0.05, e.Size.Z) else e.Size = Vector3.new(0.05, e.Size.Y, e.Size.Z) end
		end
	end
end
return string.format("v6d: pack stats bottom %d/524, %d neon parts darker, %d lights", y, n, l)
