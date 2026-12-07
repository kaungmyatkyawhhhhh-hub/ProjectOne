-- v6c header (8 Dec, founder + owner: "the 2 icons ... looks bad, gym league one is way better"; GL astral_stand_b).
-- No dark plate: tiles, title, stock and price float free. Each tile = full-bleed product art, thin bright neon border,
-- item NAME on its bottom edge (small white, dark stroke). Pack mode: 2 tiles + big theme "+" between them.
-- TILES below = the single item now; after the publish set PACK = true (gauntlets 107814008314385 + aura 137712089409151).
-- Keeps the names the client paints: Count (live stock), Ends (real end time), Price, Title.
local PACK = false
local RED, WHITE, GOLD = Color3.fromHex("#FF1F35"), Color3.fromHex("#FFFFFF"), Color3.fromHex("#FFD36A")
local DARK = Color3.fromHex("#14060A")
local Theme = require(game.ReplicatedStorage.Shared.UI.Theme)
local FH, FN, FT = Theme.Fonts.Heading, Theme.Fonts.Number, Theme.Fonts.Chunky
local V6 = workspace.Gym.NorthStarStandV6
local hp = V6.Header.HeaderPanel
local W, H = 900, 560
hp.Size = Vector3.new(W / 100, H / 100, 0.05) -- 100 px per stud, same text scale as before
local g = hp.HeaderGui
g.CanvasSize = Vector2.new(W, H)
g:ClearAllChildren()
local function new(cls, props, parent) local i = Instance.new(cls) for k, v in pairs(props) do i[k] = v end i.Parent = parent return i end
local TILE = 210 -- about a quarter of the title's width
local tiles = if PACK then {
	{ img = "rbxassetid://107814008314385", name = "North Star Gauntlets" },
	{ img = "rbxassetid://137712089409151", name = "North Star" },
} else { { img = "rbxassetid://137712089409151", name = "North Star" } }
local PLUS = 110
local rowW = #tiles * TILE + (#tiles - 1) * PLUS
local row = new("Frame", { Name = "Tiles", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(0, rowW, 0, TILE),
	BackgroundTransparency = 1 }, g)
for i, t in ipairs(tiles) do
	local x = (i - 1) * (TILE + PLUS)
	local f = new("ImageLabel", { Name = "Tile" .. i, Position = UDim2.new(0, x, 0, 0), Size = UDim2.new(0, TILE, 0, TILE), Image = t.img,
		ScaleType = Enum.ScaleType.Crop, BackgroundColor3 = DARK, BorderSizePixel = 0 }, row)
	new("UIStroke", { Thickness = 4, Color = RED, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
	local n = new("TextLabel", { Name = "ItemName", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -12, 0, 34),
		BackgroundTransparency = 1, Text = t.name, FontFace = FT, TextSize = 28, TextWrapped = true, TextColor3 = WHITE }, f)
	new("UIStroke", { Thickness = 3, Color = Color3.new(0, 0, 0) }, n)
	if i < #tiles then
		local p = new("TextLabel", { Name = "Plus", Position = UDim2.new(0, x + TILE, 0, 0), Size = UDim2.new(0, PLUS, 1, 0), BackgroundTransparency = 1,
			Text = "+", FontFace = FH, TextSize = 120, TextColor3 = RED }, row)
		new("UIStroke", { Thickness = 4, Color = DARK }, p)
	end
end
local function line(name, y, h, txt, font, size, col, stroke)
	local l = new("TextLabel", { Name = name, Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, Text = txt,
		FontFace = font, TextSize = size, TextColor3 = col }, g)
	new("UIStroke", { Thickness = stroke, Color = DARK }, l)
	return l
end
local title = line("Title", 224, 112, if PACK then "NORTH STAR PACK" else "NORTH STAR", FH, if PACK then 92 else 108, WHITE, 6)
title:FindFirstChildOfClass("UIStroke").Color = RED
line("Count", 338, 62, "", FN, 52, WHITE, 4) -- "100/100", painted live by StandV6Client
line("Price", 398, 70, if PACK then "1,299 \u{E002}" else "799 \u{E002}", FN, 62, GOLD, 4)
line("Ends", 470, 50, "", FT, 38, Color3.fromHex("#FF8A96"), 3)
return string.format("header %dx%d, %d tile(s)", W, H, #tiles)
