-- ReplicatedFirst.LoadingScreen: the regions replaced by the Silver 1:1 redo (17 Dec), verbatim, in file order.
-- ===== region 1: the logo + shine =====
local LOGO = "rbxassetid://85823692034846" -- (17 Dec v2, owner: "we can change our logo style": brushed steel + red, Art/ChromeLogo_16dec/logo_v2.py; was the 80s chrome 98497600412475)
local LOGO_SIZE = Vector2.new(470, 93) -- (the 1024 x 197 art, in layout units on the 844 x 390 phone base)
local logo = new("ImageLabel", { Name = "Logo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.43),
	Size = UDim2.fromOffset(LOGO_SIZE.X, LOGO_SIZE.Y), BackgroundTransparency = 1, Image = LOGO, ImageTransparency = 1,
	ScaleType = Enum.ScaleType.Fit, ZIndex = 5, Parent = center })
-- (shine: Image = "rbxassetid://133936904931895"; the sweep loop runs every 3.4 s)
-- ===== region 2: the status line =====
local status = caption("Status", 0.585, 0)
status.FontFace = Font.new(MONTSERRAT, Enum.FontWeight.Medium) -- (16 Dec v2: small spaced caps under the logo)
status.TextSize = 15 -- (blind review: 12 was unreadable on a phone)
status.TextColor3 = Color3.fromHex("#D9D9DE")
-- ===== region 3: the bar =====
-- Name = "Barbell", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.63, 0),
--  Size = UDim2.new(0.36, 0, 0, 3), BackgroundTransparency = 1, Parent = center, -- (16 Dec v2: a thin white line)
-- }, { new("UISizeConstraint", { MaxSize = Vector2.new(210, 3) }) })
-- ===== region 4: Skip =====
local skip = new("TextButton", { Name = "Skip", Text = "Skip  " .. utf8.char(0x25B8), AutoButtonColor = false,
	FontFace = Font.new(MONTSERRAT, Enum.FontWeight.Medium), TextSize = 15, TextColor3 = Color3.fromHex("#F2F2F4"),
	TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -12),
	Size = UDim2.fromOffset(120, 40), Visible = false, BackgroundTransparency = 1, ZIndex = 11, Parent = root })
-- ===== region 5: Play, halos, pressPlay, showHold, startTitle (from "local PLAY_WHITE" to "function showPlay()") =====
local PLAY_WHITE, PLAY_GOLD = Color3.fromHex("#F2F2F4"), Color3.fromHex("#F6C75A")
-- (blind review r2: "use the same tracked caps as LOADING, bolder, with a subtle shadow") P L A Y in the LOADING type
local playButton = new("TextButton", { Name = "Play", Text = spaced("PLAY"), AutoButtonColor = false, BackgroundTransparency = 1,
	FontFace = Font.new(MONTSERRAT, Enum.FontWeight.SemiBold), TextSize = 36, TextColor3 = PLAY_WHITE, TextTransparency = 1, -- (r3: 28 was small on a phone)
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(260, 70), -- (a wide tap area)
	Visible = false, ZIndex = 8, Parent = center })
new("UIStroke", { Name = "Shadow", Color = Color3.new(0, 0, 0), Transparency = 0.55, Thickness = 1.5, Parent = playButton })
local playLine = new("Frame", { Name = "Underline", BackgroundColor3 = PLAY_WHITE, BackgroundTransparency = 1, BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(92, 1), ZIndex = 8, Parent = playButton })
-- (halos: rbxassetid://108461610476976 tinted black, 760x360 and 608x252 at (0.5, 0.46), faded to 0 in showHold)
-- (playHover: text + underline to gold, underline 92 -> 136 wide)
-- (showHold: a DepthOfFieldEffect "TitleHoldDOF" FarIntensity 0.55; letterbox out; back to transparent; BackdropShade to 0.45;
--  logo to (0.5, 0.35) at 0.86 size, fades in 1 s; halos in; Enter / A bound; Play fades in after 0.7 s; underline breathes)
-- (startTitle: TitleStage fly / skip; back + shade fade 0.9 s after a 0.15 s wait; logo out + letterbox at 1.2 s; Skip at 1.6 s)
-- ===== region 6: finish() =====
--	lineOverride = "READY!" -- (16 Dec v2, Silver's)
--	task.wait(0.8) -- (READY! reads for a moment)
--	showPlay()
