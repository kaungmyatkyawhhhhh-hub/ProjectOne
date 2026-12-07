-- North Star v6b patch (8 Dec 2026, worker north-star). Founder + owner:
--   "our stats rn is just 3 and people wont buy it" -> the aura half of the North Star pack perk set (Config/Auras.Perks.NorthStar, every key enforced
--   on the server by the existing aura perk code) + a GL-style STATS board, one line per perk, value on the right;
--   the white "court" lines on the deck (DeckNeon) become a subtle dark rim. Sim: Calc/revenue/northstar_boost_sim.py (section 3).
local RS = game:GetService("ReplicatedStorage")

-- A. perks (string patch on Config/Auras; the old line is replaced whole)
local cfg = RS.Shared.Config.Auras
local src = cfg.Source
local a = src:find("\tNorthStar = { exp = 1.0,", 1, true)
local b = a and src:find("\n", a, true)
assert(a and b, "NorthStar perk line not found")
local NEW = [[	-- (8 Dec, founder + owner: "those stats actually look impressive but our stats rn is just 3") every key real (server:
	-- BoostService exp/coins, RetentionService offline, PosingCompService showPrize, GrowthSpurts.ProgressBoost). EXP ADDS (shown
	-- "+100%", not x2); coins MULTIPLY (Auras.NorthStar.coins). Sim: Calc/revenue/northstar_boost_sim.py section 3.
	-- (8 Dec, owner: a Gym League-style NORTH STAR PACK = this aura 799 + NORTH STAR GAUNTLETS 799 + pack 1,299) the aura's
	-- half of the split; Max Stamina / Auto Rep / Boost Duration belong to the gauntlets.
	NorthStar = { exp = 1.0, offline = 1.0, showPrize = 0.50, progress = 0.15,
		text = "+100% EXP, x2 Coins + 5 perks",
		lines = { { "Muscle EXP", "+100%" }, { "Coins", "x2.00" }, { "Offline Coins", "+100%" }, { "Show Prizes", "+50%" },
			{ "Spurt Progress", "+15%" }, { "Starlight (30 studs)", "+10% EXP" }, { "Lift VFX", "Custom" } } },]]
cfg.Source = src:sub(1, a - 1) .. NEW .. src:sub(b)

-- C. the STATS board: bigger, every line
local V6 = workspace.Gym.NorthStarStandV6
local stats = V6.Stats
local C = Vector3.new(10.9, 0.15, -8.9)
stats:ScaleTo(stats:GetScale() * 1.11 / 0.72) -- bezel 3.0 x 4.33
stats:PivotTo(CFrame.new(C.X - 3.7, 2.8, C.Z - 3.5)) -- 8 Dec: moved out of the 3/4 sight line to the avatar
local gui = stats:FindFirstChild("StatsGui", true)
gui:ClearAllChildren()
gui.CanvasSize = Vector2.new(360, 524)
local Theme = require(RS.Shared.UI.Theme)
local RED, GOLD, WHITE = Color3.fromHex("#FF1F35"), Color3.fromHex("#FFD36A"), Color3.fromHex("#FFF1F1")
local function new(cls, props, parent) local i = Instance.new(cls) for k, v in pairs(props) do i[k] = v end i.Parent = parent return i end
local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#0B0F18") }, gui)
new("UICorner", { CornerRadius = UDim.new(0.03, 0) }, bg)
new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#1B2440"), Color3.fromHex("#0A0D15")) }, bg)
new("TextLabel", { Name = "Title", Position = UDim2.new(0, 0, 0, 14), Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Text = "STATS",
	FontFace = Theme.Fonts.Heading, TextSize = 44, TextColor3 = WHITE }, bg)
new("Frame", { Name = "Rule", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.new(0.82, 0, 0, 3), BackgroundColor3 = RED, BorderSizePixel = 0 }, bg)
local lines = { { "Muscle EXP", "+100%" }, { "Coins", "x2.00" }, { "Offline Coins", "+100%" }, { "Show Prizes", "+50%" }, -- = Perks.NorthStar.lines
	{ "Spurt Progress", "+15%" }, { "Starlight", "+10% EXP" }, { "Lift VFX", "Custom" } } -- board: short labels
for i, l in ipairs(lines) do
	local y = 84 + (i - 1) * 60
	local head = i <= 2
	local row = new("Frame", { Name = "Row" .. i, Position = UDim2.new(0, 18, 0, y), Size = UDim2.new(1, -36, 0, 52), BackgroundTransparency = if head then 0.55 else 1,
		BackgroundColor3 = Color3.fromHex("#2A1018") }, bg)
	new("UICorner", { CornerRadius = UDim.new(0.3, 0) }, row)
	new("TextLabel", { Name = "Label", Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0.62, 0, 1, 0), BackgroundTransparency = 1, Text = l[1],
		TextXAlignment = Enum.TextXAlignment.Left, FontFace = Theme.Fonts.Chunky, TextSize = 30, TextColor3 = WHITE, TextTruncate = Enum.TextTruncate.AtEnd }, row)
	new("TextLabel", { Name = "Value", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), BackgroundTransparency = 1,
		Text = l[2], TextXAlignment = Enum.TextXAlignment.Right, FontFace = Theme.Fonts.Number, TextSize = if head then 36 else 31,
		TextColor3 = if head then GOLD elseif i >= 6 then Color3.fromHex("#FF6A78") else WHITE }, row) -- no green on the stand (founder: only the aura's)
end
-- the screen part: keep its aspect to the new canvas (bezel 2.7 x 3.9 => screen ~ 0.69 : 1)
local scr = gui.Parent
scr.Size = Vector3.new(scr.Size.Y * 360 / 524, scr.Size.Y, scr.Size.Z)

-- D. deck "court" lines -> a subtle dark rim
local dn = V6.Platform:FindFirstChild("DeckNeon")
if dn then dn.Material, dn.Color, dn.Transparency = Enum.Material.SmoothPlastic, Color3.fromHex("#1C2540"), 0 end
return "ok " .. #lines .. " lines; stats scale " .. stats:GetScale()
