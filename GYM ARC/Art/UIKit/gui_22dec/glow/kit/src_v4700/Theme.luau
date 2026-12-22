-- GYM ARC design system: the FINAL UI kit "BLACK + GOLD" (owner, 14 Oct: Downloads/GYM_ARC_UI_final.md + the mockups in
-- gym_arc_ui_final; replaces every earlier look: grit, Gym League, premium). Layouts stay; only the materials changed.
--   * Panels: dark graphite, a vertical gradient #252226 -> #18161A -> #0D0C0E, a 1px light hairline along the top edge,
--     14px corners and a soft dark edge. Cards inside: #232023 -> #141215, a top highlight, a darker bottom lip, 11px.
--   * Text: one heavy italic athletic font (Montserrat Black Italic) for titles, names, buttons and numbers; small body
--     text Montserrat Medium in gray.
--   * Gold (a gradient with a glint) for the active tab, hero names, rewards, big numbers and rank plates. Red only for
--     the one hype / CTA button on a screen; teal only for progress and stamina.
--   * CTA buttons (Red, Gold): a bevelled gradient with a glossy top lip, a darker bottom lip, a soft colored glow and a
--     diagonal shine streak (it sweeps across once when a window opens; featured CTAs pulse every 1.6 s).
--     Everything else is quiet: dark buttons with a top highlight; inactive tabs are FLAT (no bevel, gray text).
--   * Hover 1.04, press 0.96. Reduced motion (Roblox's setting or the game's Settings toggle) stops the loops.
-- Color still means something: plates, grades and rarity keep the bumper plate colors. Every UI reads its look from here
-- and from Shared.UI.Kit (the components).
local TweenService = game:GetService("TweenService")

local Theme = {}

-- (14 Dec, whole-game GUI pass after the calm HUD of v3767) every neutral is the HUD's charcoal: #1C1F22 surfaces, #24282B
-- cards, #292D30 header plates, a warm #D5CCC0 hairline edge. Old copy: ServerStorage.Backup_GUICalm14Dec.Theme
Theme.Calm = {
	Surface = Color3.fromHex("#1C1F22"), Card = Color3.fromHex("#24282B"), Header = Color3.fromHex("#292D30"), Hover = Color3.fromHex("#353A3E"),
	Well = Color3.fromHex("#141618"), Edge = Color3.fromHex("#D5CCC0"), Text = Color3.fromHex("#F4EFE5"), Sub = Color3.fromHex("#D8D1C6"), Label = Color3.fromHex("#C2B8A9"),
}
Theme.Colors = {
	Background = Color3.fromHex("#0C0D0E"), -- modal backdrops, deep wells
	Panel = Color3.fromHex("#1C1F22"),      -- panels (14 Dec: the HUD charcoal)
	Card = Color3.fromHex("#24282B"),       -- cards / rows inside panels
	Well = Color3.fromHex("#141618"),       -- bar tracks, price pills
	Pill = Color3.fromHex("#1C1F22"),       -- top bar pills, HUD cards over the world
	Secondary = Color3.fromHex("#353A3E"),  -- quiet buttons
	Disabled = Color3.fromHex("#26292C"),
	TabActive = Color3.fromHex("#FFCA42"),
	HeaderTop = Color3.fromHex("#292D30"),
	HeaderBottom = Color3.fromHex("#1C1F22"),
	Outline = Color3.fromHex("#020304"),    -- the dark edge around panels, buttons and cards
	Border = Color3.fromHex("#020304"),     -- (old name for the outline)
	Text = Color3.fromHex("#FFFFFF"),       -- main text
	Muted = Color3.fromHex("#D0D0D0"),      -- secondary text (owner, 5 Nov: >= #D0D0D0, no dim grey; was #A39A9D)
	Faint = Color3.fromHex("#6F6669"),      -- locked items
	Chalk = Color3.fromHex("#FFFFFF"),
	Ink = Color3.fromHex("#2A1C05"),        -- dark text on gold
	Shadow = Color3.fromHex("#000000"),
	Red = Color3.fromHex("#F04444"),        -- the CTA
	RedTint = Color3.fromHex("#3A1013"),
	Gold = Color3.fromHex("#FFCA42"),       -- coins, prices, tiers, big moments
	GoldDeep = Color3.fromHex("#C98A12"),
	Green = Color3.fromHex("#36C875"),      -- claim, done, auto on, following
	Blue = Color3.fromHex("#3885F6"),       -- rare
	Purple = Color3.fromHex("#9A5CFF"),     -- epic
	Orange = Color3.fromHex("#FF9A2E"),
	Teal = Color3.fromHex("#3CC8B4"),       -- progress and stamina only
	Robux = Color3.fromHex("#FFFFFF"),      -- "R$ 249" prices (white in a dark pill)
	NeedsWork = Color3.fromHex("#FF8A8A"),  -- soft light red: "needs work", very low stamina
	StatNumber = Color3.fromHex("#DCEEFF"), -- light blue-white: the numbers on the world stats labels
}

-- Transparency levels (0 = solid, 1 = invisible)
Theme.Alpha = {
	Panel = 0.8,          -- (30 Nov, TDS: no slab) a window is a faint pane; the blurred world shows through
	Pill = 0.42,          -- top bar pills (30 Nov: liquid glass)
	HudCard = 0.42,       -- HUD cards over the world (30 Nov: liquid glass)
	LabelBacking = 0.6,   -- the faint box behind world labels
	Border = 0,
	BorderSoft = 0.4,
	ButtonBorder = 0,
	Primary = 0,
	TextShadow = 0.05,    -- the soft dark outline on text (strong enough over the world, quiet on panels)
	Backdrop = 0.5,      -- black behind a modal: light, the gym stays visible (the vignette darkens near the panel)
	Hairline = 0.78,      -- the light line along a panel's top edge
}

-- The gold gradient (with a glint) and the red CTA, top -> bottom.
Theme.GoldSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#FFF3C4")),
	ColorSequenceKeypoint.new(0.3, Color3.fromHex("#FFCA42")),
	ColorSequenceKeypoint.new(0.72, Color3.fromHex("#C98A12")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#F2C45A")),
})
-- Button gradients (top, bottom); the bottom lip is the bottom made darker. Gold / Red are the CTAs.
Theme.Gradients = {
	Gold = { Color3.fromHex("#FFE9A6"), Color3.fromHex("#D69B22") },
	Red = { Color3.fromHex("#FF5A61"), Color3.fromHex("#C41E27") },
	Quiet = { Color3.fromHex("#4C5257"), Color3.fromHex("#2E3236") }, -- (14 Dec, calm pass: a warm slate plate; was a bright cyan-blue that shouted next to the CTA) -- (the mockup's cyan secondary button) -- (30 Nov: a clear blue button, not a dark plate)
	Flat = { Color3.fromHex("#24282B"), Color3.fromHex("#24282B") }, -- (14 Dec: the charcoal card) -- (30 Nov, store r3: an inactive tab is a clear slate chip on the navy panel)
	Disabled = { Color3.fromHex("#3A3E42"), Color3.fromHex("#3A3E42") }, -- (14 Dec, owner: "coach dex shop looks really bad": #26292C vanished on a #24282B card) -- (30 Nov: graphite; it was the old navy)
	-- (prompt 37 / 40: the ChunkyButton's green: EQUIP, CLAIM, WEAR, USE, KEEP, OWNED)
	-- (owner, 26 Oct: "change all green buttons into yellow like the old yellow one") the gold CTA's colours
	Green = { Color3.fromHex("#FFE9A6"), Color3.fromHex("#D69B22") },
	-- (older names some screens still pass; they all draw as a quiet or CTA button)
	Blue = { Color3.fromHex("#2A4369"), Color3.fromHex("#162744") },
	Gray = { Color3.fromHex("#2A4369"), Color3.fromHex("#162744") },
	Purple = { Color3.fromHex("#2A4369"), Color3.fromHex("#162744") },
	Orange = { Color3.fromHex("#2A4369"), Color3.fromHex("#162744") },
	Teal = { Color3.fromHex("#2A4369"), Color3.fromHex("#162744") },
	Dark = { Color3.fromHex("#2A4369"), Color3.fromHex("#162744") },
	-- (owner, 4 Nov: "PURPLE button GO TO GEM MINE (not yellow)") the gem purple CTA (the Gem Mine / KEEP GOING)
	Gem = { Color3.fromHex("#C9A2FF"), Color3.fromHex("#7B3FE4") },
	-- (30 Nov, overhaul bible: green = go / done / owned) a real green for the ONE go-there button of a card (GO TO BENNY,
	-- I'M IN). "Green" above still draws gold (owner, 26 Oct) on the older screens.
	Go = { Color3.fromHex("#8CFF3A"), Color3.fromHex("#3FCF1A") }, -- (v11 lime, 7 Dec owner: "more bright lime green"; was #6CF04A -> #0C8E28)
}
-- button style names -> look. Red / Primary / Main = the red CTA; Gold = the gold CTA; Green = the same gold without the
-- glow ring (buttons that come in rows: EQUIP, buy tiles, choices); Tab = the active tab; Flat = an inactive tab;
-- Disabled; everything else (Gray, Secondary, Dark, Blue, Purple, Orange, Teal, White) = a quiet dark button.
Theme.ButtonGradients = {
	Primary = "Red", Main = "Red", Red = "Red", Gold = "Gold", Green = "Green", Flat = "Flat", Disabled = "Disabled",
	Tab = "Gold", -- the active tab: the gold fill only (no glow ring, no gloss / shine; owner, 14 Oct)
	Secondary = "Quiet", Gray = "Quiet", Dark = "Quiet", Blue = "Quiet", Purple = "Quiet", Orange = "Quiet", Teal = "Quiet",
	White = "Quiet", Quiet = "Quiet",
	Gem = "Gem", -- (4 Nov) the gem purple CTA
	Go = "Go", -- (30 Nov, TDS: the bright green go / buy button)
}
Theme.CTA = { Red = Color3.fromHex("#FF4A52"), Gold = Color3.fromHex("#FFD36B"), Green = Color3.fromHex("#FFD36B"), Gem = Color3.fromHex("#B37BFF") } -- each CTA's glow color (26 Oct: Green = gold)

-- (prompt 37 / 40, 22 Oct) the ONE rarity colour table: text, outlines and tile tints everywhere (Theme.Rarity below is
-- the older bumper-plate table some screens still use for plates)
Theme.RarityColor = {
	Common = Color3.fromHex("#AAAAB2"), Uncommon = Color3.fromHex("#50D264"), Rare = Color3.fromHex("#468CFF"),
	Epic = Color3.fromHex("#AA50FF"), Legendary = Color3.fromHex("#F5BE28"), Mythic = Color3.fromHex("#FF5AC8"),
	Eternal = Color3.fromHex("#F0F0FF"), Secret = Color3.fromHex("#8E8E9A"),
	-- (owner, 8 Dec: "make NORTH STAR aura EXCLUSIVE") the limited-only rarity, ranked above Mythic: peppermint red
	Exclusive = Color3.fromHex("#FF4A5C"),
}
-- (8 Dec) rarity rank, low to high, for anything that sorts by rarity
Theme.RarityRank = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6, Eternal = 7, Secret = 7, Exclusive = 8 }
-- (prompt 44, owner: the old mesh was too fine to see) Downloads\gym_arc_textures\hex_tile.png (seamless, white lines on
-- transparent, 156x90), always ScaleType Tile at a fixed size (never scaled with the tile), tinted, ~0.8 transparent
Theme.HexImage = "rbxassetid://117814833566275"
-- (owner, 22 Oct, final) one cell size everywhere, and the mesh only on: window panels 5%, collectible tiles (trainers,
-- alters, auras, titles, store tiles) ~18%. Nothing else (cards, quest rows, HUD boxes, nav tiles, buttons, bars, toasts):
-- solid graphite. Never on a child of something that already has it (detail / hero panels, streak days).
-- (owner, 23 Oct, chrome reset: ~18 px cells, was ~25)
Theme.HexTile = UDim2.fromOffset(18, 10)
Theme.HexTileBig = Theme.HexTile
Theme.HexPanel = 0.95
Theme.HexStreak = 0.9
Theme.HexAlpha = 0.95 -- collectible tiles (14 Dec, calm pass: the mesh is a faint texture now, was 0.82)

-- Real bumper plate colors (plate fill + darker rim). Used for grades, rarity and plates.
local function plate(hex, textOnPlate)
	local fill = Color3.fromHex(hex)
	return { Fill = fill, Rim = fill:Lerp(Color3.new(0, 0, 0), 0.35), Text = textOnPlate }
end
Theme.Bumper = {
	White = plate("#F4F1EA", Theme.Colors.Ink),
	Green = plate("#2E9E4F", Theme.Colors.Text),
	Yellow = plate("#E8C21C", Theme.Colors.Ink),
	Blue = plate("#1F5FBF", Theme.Colors.Text),
	Red = plate("#D7262E", Theme.Colors.Text),
	Black = plate("#101C2F", Theme.Colors.Text),
	Steel = plate("#A9ADB3", Theme.Colors.Ink), -- small metal change plate (5 lb)
}
-- (owner, 5 Nov: "one grade colour ladder used everywhere") THE GRADE LADDER: D grey, C green, B blue, A purple, S gold (S
-- also shines). Badges, bars, the body map and the Genetics screen all read it from here (Theme.RankColors, Kit.GradeColors
-- and the badge metals follow it).
Theme.GradeColors = {
	D = Color3.fromHex("#9AA0A8"), C = Color3.fromHex("#3FCB6A"), B = Color3.fromHex("#3885F6"), A = Color3.fromHex("#A45BFF"), S = Color3.fromHex("#FFCA42"),
}
function Theme.GradeColor(grade: string?): Color3
	return Theme.GradeColors[string.sub(tostring(grade or "D"), 1, 1)] or Theme.GradeColors.D
end
Theme.Grades = {
	D = plate("#9AA0A8", Theme.Colors.Ink), C = plate("#3FCB6A", Theme.Colors.Ink), B = plate("#3F8CFF", Theme.Colors.Text),
	A = plate("#A45BFF", Theme.Colors.Text), S = plate("#F6C75A", Theme.Colors.Ink),
}
Theme.Rarity = {
	Common = Theme.Bumper.White,
	Uncommon = Theme.Bumper.Green,
	Rare = Theme.Bumper.Yellow,
	Epic = Theme.Bumper.Blue,
	Legendary = Theme.Bumper.Red,
	Secret = Theme.Bumper.Black,
}

-- Fonts (UIFonts): Display = Montserrat Black Italic (titles, names, buttons, numbers), Body = Montserrat Medium,
-- BodyBold = Montserrat Bold. The weight names stay so every screen keeps working: Regular / Small / Label = body text,
-- Strong = bold body text, everything else = the display font.
local UIFonts = require(script.Parent:WaitForChild("UIFonts"))
Theme.UIFonts = UIFonts
-- (owner, 5 Nov: FONTS THROUGH THE UI KIT) THE THREE ROLES. Everything reads them from here.
--   Theme.Font.Display  Montserrat Black Italic, all caps: titles, tabs, names, labels
--   Theme.Font.Text     Builder Sans Bold: descriptions
--   Theme.Font.Number   Builder Sans Bold: values, %, multipliers, prices, timers (right-aligned in fixed-width labels:
--                       Roblox has no tabular-digit setting)
Theme.Font = { Display = UIFonts.Display, Text = UIFonts.Text, Number = UIFonts.Number }
-- sizes in mockup px = phone px (Kit.Root scales them up on bigger screens)
Theme.FontSize = { Title = 34, Tab = 15, Label = 14, Body = 14, Small = 13, BigNumber = 36, Value = 26 } -- (30 Nov: the big roles up; the small ones stay: +1 px overflowed tight pills, so small text grows where it is used, not here) -- (Value: a card's number, "x1.32")
-- text colours (Secondary is never dimmer than #D0D0D0); grades = the grade ladder (Theme.GradeColors, below)
Theme.TextColor = {
	Primary = Color3.fromHex("#FFFFFF"),
	Secondary = Color3.fromHex("#D0D0D0"),
	Positive = Color3.fromHex("#4BDB7A"),
	Negative = Color3.fromHex("#FF5A5F"),
	Grade = Theme.GradeColors, -- D grey, C green, B blue, A purple, S gold
}
-- the old weight names, mapped onto the roles
Theme.Fonts = {
	Light = UIFonts.Display,
	Regular = UIFonts.Text,
	SemiBold = UIFonts.Display,
	Bold = UIFonts.Display,
	Strong = UIFonts.Text,
	Number = UIFonts.Number,
	Text = UIFonts.Text,
}
Theme.Fonts.Medium = UIFonts.Display
Theme.Fonts.Heading = UIFonts.Display
Theme.Fonts.Display = UIFonts.Display
Theme.Fonts.Label = Theme.Fonts.Regular
Theme.Fonts.Chunky = UIFonts.Chunky -- (5 Nov: the cartoon LuckiestGuy is gone; the old "Chunky" key = Display with a dark outline)
Theme.Fonts.Small = Theme.Fonts.Regular

Theme.TileFont = UIFonts.Display
Theme.TileStroke = Theme.Colors.Outline
Theme.PillHeight = 32 -- the top-bar pills (mockup px; their tap area is padded to 44)
Theme.Tile = {
	ShadeBottom = Color3.fromRGB(140, 140, 150),
	ActiveBorder = Color3.new(1, 1, 1),
	LabelSmall = 14,
	LabelBig = 17,
	BigFrom = 80,
	LipDarken = 0.66,
	FaceDarken = 0.5,
}

-- Named sizes, or a plain number (mockup px inside a Kit.Root).
Theme.TextSize = {
	Slam = 72,
	Hero = 56,
	HeroCompact = 38,
	Huge = 40,
	Display = 42,
	Big = 34,
	Title = 34,
	Large = 22,
	Medium = 18,
	Popup = 26,
	Body = 16,
	Small = 14,
	Label = 13, -- (5 Nov: was 11)
}
-- (owner, 5 Nov) nothing under 13 px on a phone (was 10); Kit.Fit may still shrink a long name in a fixed box to 11
Theme.MinTextSize = 13
Theme.FitMinTextSize = 11

Theme.Spacing = { XS = 4, S = 8, M = 12, L = 16, XL = 24 }

Theme.Corner = {
	Panel = UDim.new(0, 14),
	Card = UDim.new(0, 10),
	Button = UDim.new(0, 8), -- (30 Nov: a solid plate with 8 px corners, as TDS; the full pill read as a bubble)
	Tag = UDim.new(0, 6),
	Segment = UDim.new(0, 3),
	Round = UDim.new(1, 0),
}

Theme.Border = { Color = Theme.Colors.Outline, Thickness = 2, Transparency = 0 }
Theme.Outline = { Panel = 2, Button = 2, Card = 1.5 }
Theme.Colors.Edge = Color3.fromHex("#2A4369")      -- a soft lighter edge (rows, inputs)
Theme.IconStroke = 2
Theme.MinTouch = 44 -- px, smallest tappable button on mobile

-- Short screens (phones in landscape) get compact layouts. In Studio a "TestPhoneLayout" attribute on Workspace forces it.
Theme.CompactHeight = 520
function Theme.IsCompact()
	local view = require(script.Parent:WaitForChild("Layout")).Screen() -- (7 Dec: the real screen, not the camera)
	if view.Y > 1 and view.Y < Theme.CompactHeight then return true end
	return game:GetService("RunService"):IsStudio() and workspace:GetAttribute("TestPhoneLayout") == true
end

function Theme.OnCompactChanged(callback)
	local last = Theme.IsCompact()
	task.spawn(callback, last)
	local function watch(camera)
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			local now = Theme.IsCompact()
			if now ~= last then
				last = now
				callback(now)
			end
		end)
	end
	if workspace.CurrentCamera then watch(workspace.CurrentCamera) end
	require(script.Parent:WaitForChild("Layout")).OnViewport(function()
		local now = Theme.IsCompact()
		if now ~= last then
			last = now
			callback(now)
		end
	end)
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if workspace.CurrentCamera then watch(workspace.CurrentCamera) end
	end)
end

Theme.Motion = {
	Time = 0.25,
	Style = Enum.EasingStyle.Quad,
	Direction = Enum.EasingDirection.Out,
	PressScale = 0.96,
	HoverScale = 1.04,
	PressTime = 0.07,
	Bounce = Enum.EasingStyle.Back, -- pops, rep counter, button release
}

------------------------------------------------------------------------
-- Builders
------------------------------------------------------------------------
function Theme.Tween(instance, props, time, style)
	local info = TweenInfo.new(time or Theme.Motion.Time, style or Theme.Motion.Style, Theme.Motion.Direction)
	local tween = TweenService:Create(instance, info, props)
	tween:Play()
	return tween
end

-- Instance.new with properties and children. GuiObjects never get default borders.
function Theme.New(class, props, children)
	local instance = Instance.new(class)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end
	for key, value in pairs(props or {}) do
		instance[key] = value
	end
	for _, child in ipairs(children or {}) do
		child.Parent = instance
	end
	return instance
end

function Theme.ScreenGui(props)
	props.ResetOnSpawn = false
	props.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	props.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	return Theme.New("ScreenGui", props)
end

-- The part of a full-screen gui (ScreenInsets.None) below the Roblox top bar.
function Theme.SafeArea(parent)
	local GuiService = game:GetService("GuiService")
	local frame = Theme.New("Frame", { Name = "Safe", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = parent })
	local function fit()
		local inset = GuiService.TopbarInset.Height
		frame.Position = UDim2.fromOffset(0, inset)
		frame.Size = UDim2.new(1, 0, 1, -inset)
	end
	fit()
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	return frame
end

function Theme.Round(kind)
	return Theme.New("UICorner", { CornerRadius = Theme.Corner[kind] })
end

-- An outline (the dark one by default).
function Theme.Stroke(color, thickness, transparency)
	return Theme.New("UIStroke", {
		Color = color or Theme.Border.Color,
		Thickness = thickness or Theme.Border.Thickness,
		Transparency = transparency or Theme.Border.Transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

-- The soft dark outline on text (every display-font label gets one; this adds or returns it).
function Theme.TextShadow(label, transparency)
	local existing = label:FindFirstChild("TextStroke")
	if existing then
		if transparency then existing.Transparency = transparency end
		return existing
	end
	return Theme.New("UIStroke", { Name = "TextStroke", Color = Theme.Colors.Shadow, Thickness = 1,
		Transparency = transparency or Theme.Alpha.TextShadow, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label })
end

function Theme.Pad(space)
	local px = UDim.new(0, Theme.Spacing[space])
	return Theme.New("UIPadding", { PaddingTop = px, PaddingBottom = px, PaddingLeft = px, PaddingRight = px })
end

function Theme.List(direction, space, horizontal, vertical)
	return Theme.New("UIListLayout", {
		FillDirection = direction,
		Padding = UDim.new(0, type(space) == "number" and space or Theme.Spacing[space] or 0),
		HorizontalAlignment = horizontal or Enum.HorizontalAlignment.Center,
		VerticalAlignment = vertical or Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

function Theme.Aspect(ratio, dominantAxis)
	return Theme.New("UIAspectRatioConstraint", {
		AspectRatio = ratio,
		DominantAxis = dominantAxis or Enum.DominantAxis.Width,
	})
end

function Theme.Limit(minSize, maxSize)
	return Theme.New("UISizeConstraint", { MinSize = minSize, MaxSize = maxSize })
end

-- Button labels are UPPERCASE (titles keep their case in this style: "Gym Store", "Bench Press").
-- props.Upper = false keeps a label's own case even inside a button.
-- (prompt 48) a RichText label keeps its tags as they are (<font color="#FF8A2A">IRON-BORN</font>): only the words change
local function upperOutsideTags(text: string): string
	if not string.find(text, "<", 1, true) then return string.upper(text) end
	return (string.gsub(text, "([^<]*)(<?[^>]*>?)", function(plain, tag) return string.upper(plain) .. tag end))
end
function Theme.Uppercase(label)
	if label:GetAttribute("Upper") then return end
	label:SetAttribute("Upper", true)
	local function apply()
		local upper = if label.RichText then upperOutsideTags(label.Text) else string.upper(label.Text)
		if upper ~= label.Text then label.Text = upper end
	end
	apply()
	label:GetPropertyChangedSignal("Text"):Connect(apply)
end

-- Text: whole-number sizes (named or mockup px), no TextScaled. Display-font text (every weight but Regular / Small /
-- Label / Strong) gets a soft dark outline; props.Stroke = false leaves it off.
local BODY_FONTS = { Regular = true, Small = true, Label = true, Strong = true, Text = true }
-- (owner, 5 Nov) the thin dark stroke for display text over images (~1.5 px)
function Theme.TextStroke(label: TextLabel, thickness: number?)
	local stroke = label:FindFirstChild("TextStroke") or Theme.New("UIStroke", { Name = "TextStroke", ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label })
	stroke.Color = Theme.Colors.Outline
	stroke.Transparency = 0
	stroke.Thickness = thickness or 1.5
	return stroke
end
function Theme.StrokeFor(size)
	-- (30 Nov, text look: 7% of the text height, like the big games; was 1 / 1.5 px, then 5.5% which Gemini still
	-- called thin at a distance)
	return math.clamp(size * 0.07, 1.2, 4)
end
-- (30 Nov, text look review: "words have a thin outline and no depth") a darker copy of the words just under them (6% of
-- the text height). It is a SIBLING drawn under the label (a child would draw on top), so a label in a list or grid
-- layout gets none unless its maker wraps it (Kit.Modal does for window titles). The copy follows the label's words,
-- place, size, visibility and fade, and goes when the label goes.
local DEPTH_GOLD, DEPTH_WHITE = Color3.fromHex("#82500D"), Color3.fromHex("#39475B")
function Theme.TextDepth(label: TextLabel)
	local function make()
		local parent = label.Parent
		if not parent or label:GetAttribute("Depth") then return end
		if parent:FindFirstChildWhichIsA("UIListLayout") or parent:FindFirstChildWhichIsA("UIGridLayout") then return end
		label:SetAttribute("Depth", true)
		local copy = Instance.new("TextLabel")
		copy.Name = label.Name .. "Depth"
		copy.BackgroundTransparency = 1
		copy:SetAttribute("KeepFont", true)
		local stroke = Instance.new("UIStroke")
		stroke.LineJoinMode = Enum.LineJoinMode.Round
		stroke.Color = Theme.Colors.Outline
		stroke.Parent = copy
		local function sync()
			if not label.Parent then return end
			copy.Text = if label.RichText then (label.Text:gsub("<[^>]->", "")) else label.Text
			copy.FontFace, copy.TextSize, copy.TextScaled, copy.TextWrapped = label.FontFace, label.TextSize, label.TextScaled, label.TextWrapped
			copy.TextXAlignment, copy.TextYAlignment = label.TextXAlignment, label.TextYAlignment
			copy.AnchorPoint, copy.Size, copy.AutomaticSize, copy.Rotation = label.AnchorPoint, label.Size, label.AutomaticSize, label.Rotation
			copy.Position = label.Position + UDim2.fromOffset(0, math.max(2, math.floor(label.TextSize * 0.08 + 0.5)))
			copy.ZIndex, copy.LayoutOrder, copy.Visible = label.ZIndex - 1, label.LayoutOrder, label.Visible
			copy.TextTransparency = label.TextTransparency
			-- (5 Dec playtest: the intro subtitle's copy had no size limit, so with TextScaled it grew to fill its box and
			-- drew as a second, bigger line) the copy gets the label's UITextSizeConstraint too
			local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
			local copyLimit = copy:FindFirstChildOfClass("UITextSizeConstraint")
			if limit then
				copyLimit = copyLimit or Instance.new("UITextSizeConstraint")
				copyLimit.MinTextSize, copyLimit.MaxTextSize = limit.MinTextSize, limit.MaxTextSize
				copyLimit.Parent = copy
			elseif copyLimit then copyLimit:Destroy() end
			local h, sat = label.TextColor3:ToHSV()
			local gold = label:FindFirstChild("Gold") ~= nil or (sat > 0.25 and h > 0.07 and h < 0.17)
			copy.TextColor3 = if gold then DEPTH_GOLD else DEPTH_WHITE
			local own = label:FindFirstChild("TextStroke")
			stroke.Thickness = if own then own.Thickness else 1.5
			stroke.Transparency = math.max(label.TextTransparency, if own then own.Transparency else 0)
		end
		sync()
		copy.Parent = parent
		-- (5 Dec: the intro subtitle drew twice: its film font / TextScaled were set after this copy was made and the copy kept
		-- the old font; it follows font, scaling, wrapping and alignment now too)
		for _, prop in ipairs({ "Text", "TextSize", "Position", "Size", "Visible", "TextTransparency", "TextColor3", "ZIndex", "AnchorPoint",
			"FontFace", "TextScaled", "TextWrapped", "TextXAlignment", "TextYAlignment", "RichText", "Rotation", "AutomaticSize" }) do
			label:GetPropertyChangedSignal(prop):Connect(sync)
		end
		label.ChildAdded:Connect(function(child) if child:IsA("UITextSizeConstraint") then sync() end end)
		label.ChildRemoved:Connect(function(child) if child:IsA("UITextSizeConstraint") then sync() end end)
		label.AncestryChanged:Connect(function()
			if label.Parent == nil then copy:Destroy() elseif label.Parent ~= copy.Parent then copy.Parent = label.Parent end
		end)
	end
	if label.Parent then task.defer(make) else
		local conn
		conn = label.AncestryChanged:Connect(function()
			if label.Parent then conn:Disconnect() task.defer(make) end
		end)
	end
end
function Theme.Text(props)
	local sizeKey = props.TextSize or "Body"
	local fontKey = props.Font or "Regular"
	local upper = props.Upper
	local stroke = props.Stroke
	props.Font = nil
	props.Upper = nil
	props.Stroke = nil
	props.BackgroundTransparency = 1
	props.TextScaled = false
	local size = type(sizeKey) == "number" and sizeKey or Theme.TextSize[sizeKey] or Theme.TextSize.Body
	props.TextSize = math.max(Theme.MinTextSize, math.floor(size))
	-- (owner, 5 Nov) a label that asked for less than the 13 px minimum gets 13; in a fixed box it may shrink to fit
	-- (TextScaled as the fallback, max 13, never under 11)
	local raised = size < Theme.MinTextSize and not props.AutomaticSize and not props.TextWrapped
	props.FontFace = Theme.Fonts[fontKey] or Theme.Fonts.Regular
	props.TextColor3 = props.TextColor3 or Theme.Colors.Text
	local label = Theme.New("TextLabel", props)
	if raised then
		label.TextScaled = true
		Theme.New("UITextSizeConstraint", { MaxTextSize = Theme.MinTextSize, MinTextSize = Theme.FitMinTextSize, Parent = label })
	end
	if stroke ~= false and not BODY_FONTS[fontKey] then
		local outline = Theme.TextShadow(label)
		outline.Thickness = Theme.StrokeFor(props.TextSize)
		-- (prompt 40) the old chunky words (now Display) keep a solid dark stroke, thin (5 Nov: ~1.5 px)
		if fontKey == "Chunky" then
			Theme.TextStroke(label, math.clamp(props.TextSize * 0.1, 1.3, 2.5))
		end
	end
	if upper == true then Theme.Uppercase(label) end
	if upper == false then label:SetAttribute("Upper", true) end -- (so a button can't make it upper either)
	-- (30 Nov, text look) display words 20 px and up (window titles, hero names, big numbers, toast lines) get a depth copy
	if stroke ~= false and not BODY_FONTS[fontKey] and fontKey ~= "Chunky" and props.TextSize >= 20 then Theme.TextDepth(label) end
	return label
end

-- Fade a whole UI tree by tweening each element's own transparency (no CanvasGroup, which
-- rasterizes text and makes it blurry). Fading out remembers each value; fading in restores it.
-- The remembered values and the fade state live in attributes on the instances themselves: a weak table keyed
-- by instances loses entries when Luau collects the wrapper of an unreferenced label, and that label then
-- fades back in to "invisible".
local FADE_RECORD = "FadeShown_" -- + property name: the value to restore when fading in
local FADE_STATE = "FadeState"   -- on the root: "shown" | "hidden" | "in" | "out"

local function fadeProps(instance)
	if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
		return { "BackgroundTransparency", "TextTransparency" }
	elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
		return { "BackgroundTransparency", "ImageTransparency" }
	elseif instance:IsA("ScrollingFrame") then
		return { "BackgroundTransparency", "ScrollBarImageTransparency" }
	elseif instance:IsA("GuiObject") then
		return { "BackgroundTransparency" }
	elseif instance:IsA("UIStroke") then
		return { "Transparency" }
	end
	return nil
end

-- (27 Oct, short freezes) what's on screen under a root: Visible GuiObjects (not under a hidden one) and their strokes
local function visibleWalk(parent: Instance, out: { Instance })
	for _, child in ipairs(parent:GetChildren()) do
		if child:IsA("GuiObject") then
			if child.Visible then
				table.insert(out, child)
				visibleWalk(child, out)
			end
		elseif child:IsA("UIStroke") then
			table.insert(out, child)
		elseif child:IsA("Folder") then
			visibleWalk(child, out)
		end
	end
	return out
end

-- (owner, 27 Oct: optimization 4) Theme.Fade only touches what's on screen (it walked every descendant and tweened each
-- one: a toast, the HUD at PLAY, Coach Dex's dialog...), and only values that aren't already invisible. The remembered
-- values still live in attributes (see above); `tracked` (strong, per root, cleared when the root is destroyed) lists
-- what the last fade out recorded, so a fade in also restores those that are hidden right now, without a full walk.
local fadeTracked = {} -- [root] = { [instance] = true }
function Theme.Fade(root, visible, time)
	time = time or Theme.Motion.Time
	local state = root:GetAttribute(FADE_STATE) or "shown"
	local tracked = fadeTracked[root]
	if not tracked then
		tracked = {}
		fadeTracked[root] = tracked
		root.Destroying:Once(function() fadeTracked[root] = nil end)
	end
	local lastTween
	local seen = {}
	for _, instance in ipairs(visibleWalk(root, { root })) do
		seen[instance] = true
		local props = fadeProps(instance)
		if props then
			local goal, any = {}, false
			for _, prop in ipairs(props) do
				local key = FADE_RECORD .. prop
				local recorded = instance:GetAttribute(key)
				if visible then
					if recorded ~= nil then
						goal[prop] = recorded
						any = true
					else
						-- never faded before: its current look is the target; start from invisible
						local value = instance[prop]
						if value < 1 then
							instance:SetAttribute(key, value)
							instance[prop] = 1
							goal[prop] = value
							any = true
						end
					end
				else
					if recorded == nil or state == "shown" then
						local value = instance[prop]
						if value < 1 then
							instance:SetAttribute(key, value)
							goal[prop] = 1
							any = true
						end
					else
						goal[prop] = 1
						any = true
					end
				end
			end
			if any then
				tracked[instance] = true
				lastTween = Theme.Tween(instance, goal, time)
			end
		end
	end
	if visible then
		-- recorded by the last fade out but hidden right now: straight back to its real look
		for instance in pairs(tracked) do
			if not seen[instance] and instance.Parent then
				for _, prop in ipairs(fadeProps(instance) or {}) do
					local value = instance:GetAttribute(FADE_RECORD .. prop)
					if value ~= nil then (instance :: any)[prop] = value end
				end
			end
		end
	end
	local phase = visible and "in" or "out"
	root:SetAttribute(FADE_STATE, phase)
	local function finished()
		if root:GetAttribute(FADE_STATE) ~= phase then return end
		root:SetAttribute(FADE_STATE, visible and "shown" or "hidden")
		if visible then
			for instance in pairs(tracked) do
				for _, prop in ipairs(fadeProps(instance) or {}) do instance:SetAttribute(FADE_RECORD .. prop, nil) end
			end
			table.clear(tracked)
		end
	end
	if lastTween then
		lastTween.Completed:Connect(function(playback)
			if playback == Enum.PlaybackState.Completed then finished() end
		end)
	else
		finished()
	end
	return lastTween
end

-- (owner, 27 Oct: "make the inventory update only what changed") A window's open / close fade (Kit.Modal). Theme.Fade walks
-- EVERY descendant and starts a tween on each (the Inventory: ~4,800, every open and close: most of its freeze). This one
-- only touches what's on screen (Visible, not under a hidden frame) and not already see-through, keeps the real values in
-- a table (not attributes), and Theme.FadeRestore puts them all back once the window is hidden: while closed a window is
-- always its real self, so the next open fades whatever its tabs show then (no stale looks).
function Theme.VisibleDescendants(root: Instance): { Instance }
	return visibleWalk(root, {})
end
local windowFades = setmetatable({}, { __mode = "k" })
function Theme.FadeRestore(root: Instance)
	local fade = windowFades[root]
	if not fade then return end
	windowFades[root] = nil
	for _, tween in ipairs(fade.tweens) do tween:Cancel() end
	for instance, values in pairs(fade.values) do
		for prop, value in pairs(values) do (instance :: any)[prop] = value end
	end
end
-- (owner, 26 Nov: the modern lobby look, TDS study) `cascade`: the window's cards (the cells of a grid, or the rows of a
-- scrolling list) come in one after another, top-left to bottom-right, 30 ms apart (at most 0.42 s), each fading in and
-- growing from 0.92 (a "CascadePop" UIScale, only on cards that have no UIScale of their own).
local CASCADE_STEP, CASCADE_MAX = 0.03, 0.42
local function cascadeDelays(root: Instance): { [Instance]: number }
	local cells = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiObject") and d.Visible and d.Parent and (d.Parent:FindFirstChildOfClass("UIGridLayout")
			or (d.Parent:IsA("ScrollingFrame") and d.Parent:FindFirstChildOfClass("UIListLayout"))) then
			table.insert(cells, d)
		end
	end
	table.sort(cells, function(a, b)
		local ay, by = math.floor(a.AbsolutePosition.Y / 8), math.floor(b.AbsolutePosition.Y / 8)
		if ay ~= by then return ay < by end
		return a.AbsolutePosition.X < b.AbsolutePosition.X
	end)
	local delays = {}
	for i, cell in ipairs(cells) do
		if delays[cell] == nil then delays[cell] = math.min((i - 1) * CASCADE_STEP, CASCADE_MAX) end
	end
	return delays
end
local function delayOf(instance: Instance, root: Instance, delays): number
	local node = instance
	while node and node ~= root do
		local d = delays[node]
		if d then return d end
		node = node.Parent
	end
	return 0
end

-- (owner, 26 Nov, the TDS skill-tree reveal) a map of tiles (YOUR ROAD, STAR TRACK) opens out from `center`: every tile
-- pops from 0.35 as a white shape (nearest first, 35 ms a step), then the white drains away ring by ring (60 ms a step)
-- so the colours fill in from the middle out. `corner`: the tiles' corner radius (the white shape matches it).
function Theme.BurstReveal(items: { GuiObject }, center: number, corner: number?)
	for i, item in ipairs(items) do
		local ring = math.min(math.abs(i - center), 10)
		local scale = item:FindFirstChild("PickScale") or item:FindFirstChildOfClass("UIScale")
		local made = scale == nil
		if made then
			scale = Instance.new("UIScale")
			scale.Name = "BurstScale"
			scale.Parent = item
		end
		local flash = Instance.new("Frame")
		flash.Name = "BurstFlash"
		flash.BackgroundColor3 = Color3.new(1, 1, 1)
		flash.BorderSizePixel = 0
		flash.Size = UDim2.fromScale(1, 1)
		flash.ZIndex = 50
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, corner or 12)
		round.Parent = flash
		flash.Parent = item
		scale.Scale = 0.35
		TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, ring * 0.035), { Scale = 1 }):Play()
		local fill = TweenService:Create(flash, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.2 + ring * 0.06), { BackgroundTransparency = 1 })
		fill.Completed:Connect(function()
			flash:Destroy()
			if made then scale:Destroy() end
		end)
		fill:Play()
	end
end

function Theme.FadeWindow(root: Instance, visible: boolean, time: number?, cascade: boolean?)
	Theme.FadeRestore(root)
	local fade = { values = {}, tweens = {} }
	local lastTween, lastDelay = nil, -1
	local delays = if cascade and visible then cascadeDelays(root) else nil
	if delays then
		for cell, d in pairs(delays) do
			if cell:IsA("GuiObject") and not cell:FindFirstChildOfClass("UIScale") then
				local pop = Instance.new("UIScale")
				pop.Name = "CascadePop"
				pop.Scale = 0.92
				pop.Parent = cell
				local tw = TweenService:Create(pop, TweenInfo.new(time or Theme.Motion.Time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, d), { Scale = 1 })
				tw.Completed:Connect(function() pop:Destroy() end)
				tw:Play()
			end
		end
	end
	for _, instance in ipairs(visibleWalk(root, { root })) do
		local props = fadeProps(instance)
		if props then
			local values, goal = nil, {}
			for _, prop in ipairs(props) do
				local value = (instance :: any)[prop]
				if value < 1 then
					values = values or {}
					values[prop] = value
					goal[prop] = if visible then value else 1
					if visible then (instance :: any)[prop] = 1 end
				end
			end
			if values then
				fade.values[instance] = values
				local d = if delays then delayOf(instance, root, delays) else 0
				local tween
				if d > 0 then
					tween = TweenService:Create(instance, TweenInfo.new(time or Theme.Motion.Time, Theme.Motion.Style, Theme.Motion.Direction, 0, false, d), goal)
					tween:Play()
				else
					tween = Theme.Tween(instance, goal, time)
				end
				if d >= lastDelay then lastTween, lastDelay = tween, d end
				table.insert(fade.tweens, tween)
			end
		end
	end
	windowFades[root] = fade
	if visible and lastTween then
		-- (faded in: the values are reached, nothing to put back)
		lastTween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed and windowFades[root] == fade then windowFades[root] = nil end
		end)
	end
	return lastTween
end

-- A button's ONE UIScale ("Scale", from its centre): press x pulse, two NumberValues tweened separately (owner, 14 Oct:
-- press and pulse never tween Size or Position, and a gui uses only one UIScale).
function Theme.ButtonScale(button)
	local scale = button:FindFirstChild("Scale")
	local press = scale and scale:FindFirstChild("Press")
	local pulse = scale and scale:FindFirstChild("Pulse")
	if not (scale and press and pulse) then
		scale = Theme.New("UIScale", { Name = "Scale", Parent = button })
		press = Theme.New("NumberValue", { Name = "Press", Value = 1, Parent = scale })
		pulse = Theme.New("NumberValue", { Name = "Pulse", Value = 1, Parent = scale })
		local function update() scale.Scale = press.Value * pulse.Value end
		press.Changed:Connect(update)
		pulse.Changed:Connect(update)
	end
	return { scale = scale, press = press, pulse = pulse }
end

-- Hover grows a button to 1.04, pressing shrinks it to 0.96 and it bounces back on release. A very soft click.
local audio -- Shared.Audio, loaded on first press (client only)
function Theme.BindPress(button)
	button:SetAttribute("Press", true) -- (prompt 72: ButtonFeedbackClient binds every button that isn't marked)
	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end
	local down, hover = false, false
	local function apply()
		local press = Theme.ButtonScale(button).press
		if down then
			Theme.Tween(press, { Value = Theme.Motion.PressScale }, Theme.Motion.PressTime)
		else
			Theme.Tween(press, { Value = hover and Theme.Motion.HoverScale or 1 }, 0.2, Theme.Motion.Bounce)
		end
	end
	button.InputBegan:Connect(function(input)
		if isPress(input) then
			down = true
			apply()
		end
	end)
	button.InputEnded:Connect(function(input)
		if isPress(input) then
			down = false
			apply()
		end
	end)
	button.MouseEnter:Connect(function()
		hover = true
		apply()
	end)
	button.MouseLeave:Connect(function()
		hover, down = false, false
		apply()
	end)
	button.Activated:Connect(function()
		audio = audio or require(script.Parent.Parent:WaitForChild("Audio"))
		audio.PlayUI("Click")
	end)
end

-- Reduced motion: Roblox's own setting or the game's Settings toggle (settings.reduceMotion = "On") stops the loops
-- (pulses); one-off moves (a window opening) still play.
-- (owner, 27 Oct: optimization) the effects ask every frame: the answer is kept for half a second (it used to pcall +
-- WaitForChild + require + read the save on every call)
local reducedAt, reducedValue = -math.huge, false
function Theme.ReducedMotion(): boolean
	local now = os.clock()
	if now - reducedAt < 0.5 then return reducedValue end
	reducedAt = now
	if game:GetService("GuiService").ReducedMotionEnabled then
		reducedValue = true
		return true
	end
	local ok, data = pcall(function()
		local clientData = require(script.Parent.Parent:WaitForChild("ClientData"))
		return clientData.IsLoaded() and clientData.Get() or nil
	end)
	reducedValue = ok and type(data) == "table" and data.settings and data.settings.reduceMotion == "On" or false
	return reducedValue
end

-- (the soft drop shadows of the old styles: this style has none; kept so older screens still work)
Theme.Depth = { Shadow = { Offset = 0, Rings = {} } }
function Theme.AddDepth(gui)
	return gui
end
Theme.PanelShadowGrow = 0

------------------------------------------------------------------------
-- Surfaces: panels, cards, wells, pills. Theme.SetPiece(gui, name) gives a gui one of these looks (the names are the
-- old image piece names, so every screen keeps working):
--   panel       graphite gradient, 14px, top hairline, soft dark edge   hud_box  the same over the world
--   card        #232023 -> #141215, 11px, top highlight, darker lip     well     near-black inset (bar tracks, prices)
--   card_selected / card_gold  a card with a 2.5px gold border + a soft gold glow outside it
--   chip / pill    dark round pill (top bar)                           banner_gold  dark gold banner
-- The hairline and the glow live in a "Depth" Folder inside the gui (list / grid layouts ignore a Folder's children).
------------------------------------------------------------------------
local function sequence(points)
	local keys = {}
	for _, p in ipairs(points) do table.insert(keys, ColorSequenceKeypoint.new(p[1], Color3.fromHex(p[2]))) end
	return ColorSequence.new(keys)
end
local PANEL_SHEEN = sequence({ { 0, "#3B3E48" }, { 0.16, "#1A1B21" }, { 0.85, "#0B0C0F" }, { 1, "#15161B" } }) -- (30 Nov: a brighter lit top)
local CARD_SHEEN = sequence({ { 0, "#2C2F38" }, { 0.9, "#17191E" }, { 0.905, "#050608" }, { 1, "#050608" } }) -- (30 Nov: a brighter face over its dark lip)
-- (30 Nov, plate look: a lit top band, the body, then a dark bottom lip; was a plain 2-stop fade)
local PILL_SHEEN = sequence({ { 0, "#3A3D47" }, { 0.16, "#2A2C34" }, { 0.165, "#1A1B20" }, { 0.86, "#0C0D10" }, { 0.865, "#020304" }, { 1, "#020304" } })
-- (14 Dec, whole-game calm pass) the HUD's calm charcoal now drives every surface: one solid charcoal face, one warm
-- hairline edge, a faint lit top line; no glass rim art, no gold inner line, no mesh. The old recipes stay as *_old.
local CALM_EDGE = Color3.fromHex("#D5CCC0")
local CALM_SURFACES = {
	panel = { color = Color3.fromHex("#1C1F22"), alpha = 0.04, corner = 14, outline = 1, outlineColor = CALM_EDGE, outlineAlpha = 0.72, hairline = 0.9 },
	hud_box = { color = Color3.fromHex("#1C1F22"), alpha = 0.10, corner = 9, outline = 1, outlineColor = CALM_EDGE, outlineAlpha = 0.77 },
	hud_box_gold = { color = Color3.fromHex("#1C1F22"), alpha = 0.10, corner = 9, outline = 1.5, outlineColor = Theme.Colors.Gold, outlineAlpha = 0.35 },
	card = { color = Color3.fromHex("#24282B"), alpha = 0.06, corner = 10, outline = 1, outlineColor = CALM_EDGE, outlineAlpha = 0.84, hairline = 0.9 },
	card_selected = { color = Color3.fromHex("#2B2F33"), alpha = 0, corner = 10, outline = 2, outlineColor = Theme.Colors.Gold, outlineAlpha = 0.05, hairline = 0.88, glow = 0.8 },
	card_gold = { color = Color3.fromHex("#2B2F33"), alpha = 0, corner = 10, outline = 2, outlineColor = Theme.Colors.Gold, outlineAlpha = 0.1, hairline = 0.88, glow = 0.82 },
	well = { color = Color3.fromHex("#141618"), alpha = 0.1, corner = 8, outline = 1, outlineColor = Color3.new(0, 0, 0), outlineAlpha = 0.5 },
	chip = { color = Color3.fromHex("#1C1F22"), alpha = 0.10, corner = 9, outline = 1, outlineColor = CALM_EDGE, outlineAlpha = 0.77 },
	pill = { color = Color3.fromHex("#1C1F22"), alpha = 0.10, corner = 9, outline = 1, outlineColor = CALM_EDGE, outlineAlpha = 0.77 },
	banner_gold = { color = Color3.fromHex("#2A2518"), alpha = 0.05, corner = 10, outline = 1.5, outlineColor = Theme.Colors.Gold, outlineAlpha = 0.3, hairline = 0.88 },
}
Theme.Surfaces = {
	panel = { sheen = PANEL_SHEEN, alpha = Theme.Alpha.Panel, corner = 14, outline = 1.5, outlineColor = Theme.Colors.Outline, outlineAlpha = 0.4, hairline = Theme.Alpha.Hairline,
		goldLine = 0.2, rimColor = Color3.new(1, 1, 1), -- (30 Nov, designers' frame recipe: a thick dark outline and a lighter inner rim)
		hex = Theme.HexPanel }, -- (owner, 22 Oct: window panels 5%)
	-- (owner, 23 Oct, chrome reset) the HUD cards: dark graphite, a thin dark outline, a 1 px top highlight, 10 px corners;
	-- no gold line (gold is for numbers, progress and one highlighted element), no mesh
	-- (owner, 4 Dec: "the glass looking effect makes it look ai generated ... ask gemini"; Gemini's recipe, vault
	-- GYM ARC/Art/UIKit/glass_review_4dec) the HUD card is a near-solid dark plate: no white rim, no shine, no see-through
	-- fill, a crisp 2.5 px near-black outline, firm 10 px corners. Used by the NEXT GOAL card, the right column, the item bar
	-- and the boost row, so they all change together.
	-- (owner, later the same night, after seeing it: "i like the old one more, the glass effects corners & edges just look ai")
	-- back to the old see-through glass card, but WITHOUT the painted rim overlay (corner glints, shine wedge) and the inner
	-- light rim: a plain faint light outline instead. (The solid Gemini plate above was tried for one round and dropped.)
	-- (owner, 4 Dec, last: "isnt white better for glass" -> "yes like the old one, the one that wasnt black") WHITE glass: white
	-- fading to a pastel blue, half see-through, a white edge (the look the item bar had for one round), on every HUD card
	-- (owner: "its not the same like the one before") the exact recipe of the white item bar he liked: a near-solid plate whose
	-- gradient fades 40% -> 60% see-through, white -> pastel blue, a bright white edge lit on top, a faint white glass sheen
	-- (owner, 4 Dec, after white + solid tries: "i meant this one" = the ORIGINAL glass card, with its glass rim) the 30 Nov
	-- recipe, exactly as it was
	hud_box = { sheen = PANEL_SHEEN, alpha = Theme.Alpha.HudCard, corner = 12, outline = 1.5, outlineColor = Theme.Colors.Outline, outlineAlpha = 0.4, hairline = Theme.Alpha.Hairline,
		goldLine = 0.2, rimColor = Color3.new(1, 1, 1) },
	-- (the hotbar slots keep the earlier look: owner, "hotbar items unchanged")
	calm_window = { color = Color3.fromHex("#1C1F22"), alpha = 0.025, corner = 14, outline = 1, outlineColor = Color3.fromHex("#D5CCC0"), outlineAlpha = 0.72 },
	calm_hud = { color = Color3.fromHex("#1C1F22"), alpha = 0.10, corner = 9, outline = 1, outlineColor = Color3.fromHex("#D5CCC0"), outlineAlpha = 0.77 },
	hud_box_gold = { sheen = PANEL_SHEEN, alpha = Theme.Alpha.HudCard, corner = 12, outline = 2, outlineColor = Theme.Colors.Outline, outlineAlpha = 0.35, hairline = Theme.Alpha.Hairline,
		goldLine = 0.3 },
	card = { sheen = CARD_SHEEN, alpha = 0.3, corner = 11, outline = 1.5, outlineColor = Theme.Colors.Outline, outlineAlpha = 0.4, hairline = 0.7, goldLine = 0.3, rimColor = Color3.new(1, 1, 1) },
	card_selected = { sheen = CARD_SHEEN, alpha = 0, corner = 11, outline = 2.5, outlineColor = Theme.Colors.Gold, outlineAlpha = 0, hairline = 0.88, glow = 0.72 },
	card_gold = { sheen = CARD_SHEEN, alpha = 0, corner = 11, outline = 2.5, outlineColor = Theme.Colors.Gold, outlineAlpha = 0, hairline = 0.88, glow = 0.6 },
	well = { color = Theme.Colors.Well, alpha = 0.35, corner = 8, outline = 2, outlineColor = Theme.Colors.Outline, outlineAlpha = 0 },
	-- (owner, 4 Dec: the round "bubbly" top-bar pills look AI-made; the weight panel's squarer glass card doesn't) chips and
	-- pills are small hud_box plates now: the panel's sheen, 10 px corners (were full pills: corner 999, PILL_SHEEN)
	chip = { sheen = PANEL_SHEEN, alpha = Theme.Alpha.HudCard, corner = 10, outline = 1.2, outlineColor = Theme.Colors.Outline, outlineAlpha = 0.45, hairline = 0.6, goldLine = 0.15, rimColor = Color3.new(1, 1, 1) },
	pill = { sheen = PANEL_SHEEN, alpha = Theme.Alpha.HudCard, corner = 10, outline = 1.2, outlineColor = Theme.Colors.Outline, outlineAlpha = 0.45, hairline = 0.6, goldLine = 0.15, rimColor = Color3.new(1, 1, 1) },
	panel_header = { color = Theme.Colors.Panel, alpha = 1, corner = 14, outline = 0 },
	banner_gold = { color = Color3.fromHex("#2A1F0A"), alpha = 0.05, corner = 12, outline = 2.5, outlineColor = Theme.Colors.Gold, outlineAlpha = 0, hairline = 0.85, glow = 0.7 },
}
for name, calm in pairs(CALM_SURFACES) do
	Theme.Surfaces[name .. "_old"] = Theme.Surfaces[name]
	Theme.Surfaces[name] = calm
end

local function outlineOf(gui)
	local stroke = gui:FindFirstChild("Border")
	if not stroke then
		stroke = Theme.New("UIStroke", { Name = "Border", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = gui })
	end
	return stroke
end

-- The Depth folder's layers (hairline, glow ring, top gloss, shine) are laid out by the gui's UIPadding like any child (a
-- Folder doesn't stop padding), which pushed them off-centre on padded buttons (owner's bug, 14 Oct: a ghost ring above
-- the button). fitLayer undoes the padding: every layer is placed on the gui itself (centred, AnchorPoint 0.5), sized
-- from the gui's full size. Layer attributes: FitExtra = px added to both sizes (ring +6, inner -4), FitTop = share of
-- the height from the top (gloss, shine), FitInset = the hairline's side inset.
local function padOf(gui)
	local pad = gui:FindFirstChildOfClass("UIPadding")
	if not pad then return 0, 0, 0, 0 end
	return pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
end
local function fitLayer(gui, layer)
	local l, r, t, b = padOf(gui)
	local cx, cy = (r - l) / 2, (b - t) / 2 -- the gui's own centre, from the padded box's centre
	local inset = layer:GetAttribute("FitInset")
	if inset then -- the 1px top line
		layer.AnchorPoint = Vector2.new(0.5, 0)
		layer.Position = UDim2.new(0.5, cx, 0, 1 - t)
		layer.Size = UDim2.new(1, l + r - inset * 2, 0, layer:GetAttribute("FitHeight") or 1)
		return
	end
	local extra = layer:GetAttribute("FitExtra") or 0
	local top = layer:GetAttribute("FitTop")
	if top then -- a band from the top edge (a share of the gui's height), `extra` / 2 in from the edges
		layer.AnchorPoint = Vector2.new(0.5, 0)
		layer.Position = UDim2.new(0.5, cx, 0, -t - extra / 2)
		layer.Size = UDim2.new(1, l + r + extra, top, (t + b) * top)
		return
	end
	layer.AnchorPoint = Vector2.new(0.5, 0.5)
	layer.Position = UDim2.new(0.5, cx, 0.5, cy)
	layer.Size = UDim2.new(1, l + r + extra, 1, t + b + extra)
end
local function fitLayers(gui)
	local depth = gui:FindFirstChild("Depth")
	if not depth then return end
	for _, layer in ipairs(depth:GetChildren()) do
		if layer:IsA("GuiObject") and (layer:GetAttribute("FitExtra") or layer:GetAttribute("FitTop") or layer:GetAttribute("FitInset")) then
			fitLayer(gui, layer)
		end
	end
end
Theme.FitLayers = fitLayers

local function depthOf(gui)
	local depth = gui:FindFirstChild("Depth")
	if depth then return depth end
	depth = Theme.New("Folder", { Name = "Depth", Parent = gui })
	-- (padding added or changed later moves the layers back onto the gui)
	local function watch(pad)
		if pad:IsA("UIPadding") then
			task.defer(fitLayers, gui)
			pad.Changed:Connect(function() fitLayers(gui) end)
		end
	end
	for _, child in ipairs(gui:GetChildren()) do watch(child) end
	gui.ChildAdded:Connect(watch)
	return depth
end

-- (owner, 30 Nov: "dont just let chatgpt rate it, let it make the work better") ChatGPT drew the target (vault GYM ARC/Art/
-- UIKit/chatgpt_mock_hud_1.png): jelly buttons with a real gloss, black glass with light caught on its rim and a shine in
-- its corner. Gradients and strokes cannot draw that, so it is painted art: 9-slice OVERLAYS (white / black with alpha,
-- make_kit.py) laid over a frame that keeps its own colour. One image fits every size and corner: SliceScale follows
-- the frame's corner radius.
-- (gloss = the solid plate since 30 Nov; jelly = the rejected bubbly one, kept as a record)
Theme.Overlays = { gloss = "rbxassetid://93601710095862", jelly = "rbxassetid://113931377743124", glass = "rbxassetid://130715012877925", glassWhite = "rbxassetid://108106125048354" }
local OVERLAY_SLICE = Rect.new(48, 32, 112, 96)
local function ownScale(gui) -- every UIScale above (and on) the gui: AbsoluteSize is in screen px, corners are not
	local k, at = 1, gui
	while at and at:IsA("GuiObject") do
		local s = at:FindFirstChildOfClass("UIScale")
		if s then k *= s.Scale end
		at = at.Parent
		while at and at:IsA("Folder") do at = at.Parent end
	end
	return math.max(k, 0.01)
end
-- (5 Dec, founder: live Error report "Image is not a valid member of Frame ...AlterReady...Panel.Overlay", 33 a day) a
-- screen's own FRAME named "Overlay" is not the painted layer: only an ImageLabel counts
local function paintLayer(parent)
	local layer = parent:FindFirstChild("Overlay")
	if layer and not layer:IsA("ImageLabel") then
		for _, child in ipairs(parent:GetChildren()) do
			if child.Name == "Overlay" and child:IsA("ImageLabel") then return child end
		end
		return nil
	end
	return layer
end
Theme.PaintLayer = paintLayer
function Theme.Overlay(gui, kind, parent, z)
	parent = parent or gui
	local layer = paintLayer(parent)
	if not layer then
		layer = Theme.New("ImageLabel", { Name = "Overlay", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Slice, SliceCenter = OVERLAY_SLICE,
			Size = UDim2.fromScale(1, 1), ZIndex = z or 0, Parent = parent })
		layer:SetAttribute("Glass", false)
		local function fit()
			local k = ownScale(gui)
			local w, h = gui.AbsoluteSize.X / k, gui.AbsoluteSize.Y / k
			if w < 1 or h < 1 then return end
			local corner = gui:FindFirstChildOfClass("UICorner")
			local r = if corner then corner.CornerRadius.Scale * math.min(w, h) + corner.CornerRadius.Offset else 8
			r = math.min(r, w / 2, h / 2)
			layer.SliceScale = math.max(0.04, math.min(r / 32, w / 80, h / 64))
			if not z then
				local screen = gui:FindFirstAncestorWhichIsA("LayerCollector")
				layer.ZIndex = if screen and screen.ZIndexBehavior == Enum.ZIndexBehavior.Global then gui.ZIndex else 0
			end
		end
		-- (10 Dec, live errors ~539/day "AbsoluteSizeChanged re-entrancy" at this fit) measure in the event, write in the
		-- layout step (Shared/UI/Layout: once per frame, depth 0)
		local LayoutStep = require(script.Parent.Layout)
		local function later() LayoutStep.Dirty(fit, layer) end
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(later)
		gui.ChildAdded:Connect(function(child) if child:IsA("UICorner") then later() end end)
		later()
		task.delay(0.5, fit)
	end
	layer.Image = Theme.Overlays[kind] or kind
	return layer
end

-- the 1px light line along the top edge (inset past the corners)
local function setHairline(gui, alpha: number?, corner: number)
	local depth = depthOf(gui)
	local line = depth:FindFirstChild("Hairline")
	if not alpha then
		if line then line.Visible = false end
		return
	end
	if not line then
		line = Theme.New("Frame", { Name = "Hairline", BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = gui.ZIndex, Parent = depth })
	end
	line:SetAttribute("FitInset", math.max(4, math.floor(corner * 0.8)))
	fitLayer(gui, line)
	line.BackgroundTransparency = alpha
	line.Visible = true
end

-- a soft colored glow just outside the border (a see-through frame with its own stroke, so it never covers the content)
local function setGlow(gui, color: Color3?, alpha: number?, corner: number)
	local depth = depthOf(gui)
	local glow = depth:FindFirstChild("Glow")
	if not color then
		if glow then glow.Visible = false end
		return
	end
	if not glow then
		glow = Theme.New("Frame", { Name = "Glow", BackgroundTransparency = 1, ZIndex = gui.ZIndex, Parent = depth }, {
			Theme.New("UICorner", { Name = "Corner" }),
			Theme.New("UIStroke", { Name = "Stroke", Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
	end
	-- (5 Dec) a "Glow" frame made elsewhere without its ring parts gets them
	if not glow:FindFirstChild("Stroke") then Theme.New("UIStroke", { Name = "Stroke", Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = glow }) end
	if not glow:FindFirstChild("Corner") then Theme.New("UICorner", { Name = "Corner", Parent = glow }) end
	-- the ring just outside the border: 3 px each side, the corner 3 px rounder so the curves stay parallel
	glow:SetAttribute("FitExtra", 6)
	fitLayer(gui, glow)
	local own = gui:FindFirstChildOfClass("UICorner")
	glow.Corner.CornerRadius = if own and own.CornerRadius.Scale >= 0.4 then UDim.new(1, 0) else UDim.new(0, corner + 3) -- (a pill's ring is a pill)
	glow.Stroke.Color = color
	glow.Stroke.Transparency = alpha or 0.7
	glow.Visible = true
end
Theme.SetGlow = setGlow

-- (prompt 40 / 44) the hex mesh inside a gui: nil alpha = none, else shown at Theme.HexAlpha (a number above 0.9 = a
-- quieter one); color tints it (white by default); big = the panel size
function Theme.SetHex(gui, alpha: number?, radius: number, color: Color3?, big: boolean?)
	local depth = depthOf(gui)
	local hex = depth:FindFirstChild("Hex")
	if alpha and not hex then
		hex = Theme.New("ImageLabel", { Name = "Hex", BackgroundTransparency = 1, Image = Theme.HexImage, ScaleType = Enum.ScaleType.Tile,
			TileSize = Theme.HexTile, ZIndex = gui.ZIndex, Parent = depth }, { Theme.New("UICorner", { Name = "Corner" }) })
		hex:SetAttribute("FitExtra", -2)
		fitLayer(gui, hex)
	end
	if hex then
		hex.Visible = alpha ~= nil
		hex.ImageTransparency = alpha or 1 -- (owner, 22 Oct: the caller says how strong)
		hex.ImageColor3 = color or Color3.new(1, 1, 1)
		hex.TileSize = Theme.HexTile
		hex.Corner.CornerRadius = UDim.new(0, math.max(radius - 1, 0))
	end
end

function Theme.SetPiece(gui, name)
	local surface = Theme.Surfaces[name] or Theme.Surfaces.card
	-- (14 Dec, owner playtest: "StatsClient:123 attempt to index nil with 'Color'" and "Enabled is not a valid member of Frame
	-- ...Day7.Sheen") only a UIGradient named Sheen is the sheen (a screen may own a FRAME called Sheen), and every surface
	-- keeps one, since screens tint it (Physique body card, calendar days); on a calm surface it is plain white over the face
	local sheen = nil
	for _, child in ipairs(gui:GetChildren()) do
		if child.Name == "Sheen" and child:IsA("UIGradient") then sheen = child break end
	end
	sheen = sheen or Theme.New("UIGradient", { Name = "Sheen", Rotation = 90, Parent = gui })
	if surface.sheen then
		gui.BackgroundColor3 = Color3.new(1, 1, 1)
		sheen.Color = surface.sheen
		sheen.Transparency = surface.sheenAlpha or NumberSequence.new(0)
	else
		gui.BackgroundColor3 = surface.color
		sheen.Color = ColorSequence.new(Color3.new(1, 1, 1))
		sheen.Transparency = NumberSequence.new(0)
	end
	sheen.Enabled = true
	gui.BackgroundTransparency = surface.alpha
	if gui:IsA("ImageLabel") or gui:IsA("ImageButton") then gui.Image = "" end
	local corner = gui:FindFirstChildOfClass("UICorner") or Theme.New("UICorner", { Parent = gui })
	corner.CornerRadius = surface.corner >= 999 and UDim.new(1, 0) or UDim.new(0, surface.corner)
	local stroke = outlineOf(gui)
	stroke.Color = surface.outlineColor or Theme.Colors.Outline
	stroke.Thickness = surface.outline
	stroke.Transparency = surface.outlineAlpha or 0
	stroke.Enabled = surface.outline > 0
	local radius = surface.corner >= 999 and 12 or surface.corner
	setHairline(gui, surface.hairline, radius)
	setGlow(gui, surface.glow and Theme.Colors.Gold or nil, surface.glow, radius)
	-- (prompt 40) the hex mesh and the gold inner line (mockups 05 / 06)
	local depth = depthOf(gui)
	Theme.SetHex(gui, surface.hex, radius, nil, name == "panel")
	local inner = depth:FindFirstChild("GoldLine")
	if surface.goldLine and not inner then
		inner = Theme.New("Frame", { Name = "GoldLine", BackgroundTransparency = 1, ZIndex = gui.ZIndex, Parent = depth }, {
			Theme.New("UICorner", { Name = "Corner" }),
			Theme.New("UIStroke", { Name = "Stroke", Color = Theme.Colors.Gold, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		inner:SetAttribute("FitExtra", if surface.rimColor then -2 else -6) -- (the glass rim sits right at the edge)
		fitLayer(gui, inner)
	end
	-- (30 Nov, the mockup) glass surfaces carry the painted rim: light on the top edge, a warm and a cool corner, a shine
	local glassArt = paintLayer(depth)
	if surface.rimColor and not glassArt then
		local big = name == "panel" or name == "hud_box" or name == "pill"
		glassArt = Theme.Overlay(gui, if big then "glass" else "glassWhite", depth)
		glassArt.ImageTransparency = if big then 0 else 0.3
		glassArt:SetAttribute("FitExtra", 0)
		fitLayer(gui, glassArt)
	end
	if glassArt then glassArt.Visible = surface.rimColor ~= nil end
	if inner then
		inner.Visible = surface.goldLine ~= nil and not surface.rimColor
		inner.Stroke.Transparency = surface.goldLine or 1
		inner.Stroke.Color = surface.rimColor or Theme.Colors.Gold -- (30 Nov: the inner rim; gold only where a surface asks for it)
		-- (liquid glass) the rim is light caught on the top edge: bright on top, gone by the bottom
		local light = inner.Stroke:FindFirstChild("Light")
		if surface.rimColor and not light then
			light = Theme.New("UIGradient", { Name = "Light", Rotation = 90, Parent = inner.Stroke, Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.35, 0.55), NumberSequenceKeypoint.new(0.75, 0.95), NumberSequenceKeypoint.new(1, 0.7) }) })
		end
		if light then light.Enabled = surface.rimColor ~= nil end
		inner.Corner.CornerRadius = if surface.corner >= 999 then UDim.new(1, 0) else UDim.new(0, math.max(radius - 3, 0))
	end
	-- (4 Dec, white glass) the edge's light (bright on top) and the faint white glass sheen
	local edgeLight = stroke:FindFirstChild("Light")
	if surface.edgeLight and not edgeLight then
		edgeLight = Theme.New("UIGradient", { Name = "Light", Rotation = 90, Parent = stroke,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.2) }) })
	end
	if edgeLight then edgeLight.Enabled = surface.edgeLight == true end
	-- (behind the card's own content, in the Depth folder like the other layers; hidden on a card that is itself invisible,
	-- e.g. a hud_box container whose script sets BackgroundTransparency = 1)
	local sheenArt = depth:FindFirstChild("WhiteGlass")
	if surface.whiteGlass and not sheenArt then
		sheenArt = Theme.Overlay(gui, "glassWhite", depth)
		sheenArt.Name = "WhiteGlass"
		sheenArt:SetAttribute("FitExtra", 0)
		fitLayer(gui, sheenArt)
		local art = sheenArt
		gui:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			art.Visible = gui:GetAttribute("Piece") == "hud_box" and gui.BackgroundTransparency < 0.9
		end)
	end
	if sheenArt then
		sheenArt.Visible = surface.whiteGlass ~= nil and gui.BackgroundTransparency < 0.9
		sheenArt.ImageTransparency = surface.whiteGlass or 1
	end
	gui:SetAttribute("Piece", name)
	-- (4 Dec, white glass) words on a light card need a dark outline: every TextLabel / TextButton inside a hud_box card
	-- (now and added later) without its own UIStroke gets a thin ink one
	if false and name == "hud_box" and not gui:GetAttribute("InkText") then -- (off: the owner's chosen look has no extra ink)
		gui:SetAttribute("InkText", true)
		local function ink(d)
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and not d:FindFirstChildOfClass("UIStroke") then
				local stroke = Instance.new("UIStroke")
				stroke.Name, stroke.Color, stroke.Thickness, stroke.ApplyStrokeMode = "Ink", Color3.fromHex("#0A0C10"), 1.6, Enum.ApplyStrokeMode.Contextual
				stroke.LineJoinMode = Enum.LineJoinMode.Round
				stroke.Parent = d
			end
		end
		for _, d in ipairs(gui:GetDescendants()) do ink(d) end
		gui.DescendantAdded:Connect(function(d) task.defer(ink, d) end)
	end
	return gui
end

-- Panel: a surface (props.Piece: "panel" by default, or any Theme.Surfaces name). props.Clickable = true makes it a button
-- (an ImageButton without an image: use its Activated).
function Theme.Panel(props, children)
	local piece = props.Piece or "panel"
	local clickable = props.Clickable
	props.Piece, props.Shadow, props.Clickable = nil, nil, nil
	if clickable then props.AutoButtonColor = false end
	local panel = Theme.New(clickable and "ImageButton" or "ImageLabel", props, children)
	Theme.SetPiece(panel, piece)
	return panel
end

------------------------------------------------------------------------
-- Buttons. CTA ("Red" / "Primary" / "Main", "Gold" / "Green"): a bevelled gradient, a glossy top lip (white on the top
-- 44%), a darker bottom lip, a soft colored glow and a diagonal shine streak. Quiet (every other style): dark with a
-- top highlight. "Flat": an inactive tab (no bevel, no glow, gray text). "Disabled": flat with faint text.
-- Labels: the display font, UPPERCASE; dark ink on gold, white on red / quiet. Theme.SetButtonStyle switches it.
------------------------------------------------------------------------
Theme.ButtonText = { Gold = Theme.Colors.Ink, Green = Theme.Colors.Ink, Flat = Color3.fromHex("#CFC7BA"), Disabled = Color3.fromHex("#B4AC9F") } -- (14 Dec: warm grey inactive tabs, was a blue-grey)
Theme.LipHeight = 0.18 -- share of the button's height that is the darker bottom lip (prompt 40: the ChunkyButton's thick edge)

local function lookOf(style)
	return Theme.ButtonGradients[style] or "Quiet"
end

local function gradientFor(style)
	local look = lookOf(style)
	if look == "Gold" then
		local edge = 1 - Theme.LipHeight
		return ColorSequence.new({ -- (30 Nov, the mockup: one smooth jelly body; the gloss and shade are the overlay art)
			ColorSequenceKeypoint.new(0, Color3.fromHex("#FFE98C")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#FFC629")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#D08A0C")),
		})
	end
	local g = Theme.Gradients[look]
	local top, bottom = g[1], g[2]
	if look == "Flat" or look == "Disabled" then return ColorSequence.new(top) end
	local lip = bottom:Lerp(Color3.new(0, 0, 0), 0.5)
	local edge = 1 - Theme.LipHeight
	return ColorSequence.new({ -- (30 Nov, the mockup: one smooth jelly body; the gloss and shade are the overlay art)
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(0.5, top:Lerp(bottom, 0.5)),
		ColorSequenceKeypoint.new(1, bottom),
	})
end

-- the glossy top lip and the shine streak (CTAs only), in the button's Depth folder
local function ctaLayers(button, on: boolean)
	local depth = depthOf(button)
	local gloss = depth:FindFirstChild("TopGloss")
	local streak = depth:FindFirstChild("Streak")
	if on and not streak then
		streak = Theme.New("Frame", { Name = "Streak", BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = button.ZIndex, Parent = depth }, {
			Theme.New("UICorner", { CornerRadius = Theme.Corner.Button }),
			Theme.New("UIGradient", { Name = "Band", Rotation = 25, Offset = Vector2.new(-0.28, 0), Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.45, 0.78),
				NumberSequenceKeypoint.new(0.52, 0.78), NumberSequenceKeypoint.new(0.57, 1), NumberSequenceKeypoint.new(1, 1) }) }),
		})
		streak:SetAttribute("FitTop", 1)
		streak:SetAttribute("FitExtra", -4)
		fitLayer(button, streak)
	end
	if gloss then gloss.Visible = false end -- (the old flat band)
	if streak then streak.Visible = on end
end

-- (owner, 23 Oct, chrome reset) a button with the attribute "Chrome" = true is quiet chrome: no diagonal shine, no gloss,
-- a 1 px top highlight, a thin dark outline, 10 px corners, no gold line, no glow. Its words: the clean heavy italic font
-- (dark on gold, white on dark), except a red one (PLAY), which keeps the chunky stroked font on a deep red with a 5 px
-- darker bottom edge. Gold and dark ones have no bottom edge.
Theme.ChromeLip = 5
local CHROME_RED = { Color3.fromHex("#E8323C"), Color3.fromHex("#8E1219") }
local CHROME_GOLD = { Color3.fromHex("#FFE7A0"), Color3.fromHex("#F2C14E"), Color3.fromHex("#C98A12") }
-- (owner, 23 Oct) "Hero" = true (the title menu's PLAY and SHOP): 18 px corners, a 4 px dark outline (#1A0A0A), a 6 px
-- darker bottom edge, a soft white band over the top third (25%), the heavy italic words (white with a 2 px dark stroke on
-- red, dark on gold) at the attribute "HeroText" size. PLAY: #FF4A4A -> #D9262B, edge #8E1A1F, an outer 2 px ring
-- (#3A0F12) and a soft red glow outside it. SHOP: #FFD75A -> #E0A825, edge #9A6A0E, no ring or glow.
Theme.HeroLip = 6
Theme.HeroCorner = 8 -- (30 Nov, owner on the menu's PLAY: "this play button too": a solid plate, not a rounded bubble; it was 18)
local HERO = {
	Red = { top = Color3.fromHex("#FF4A4A"), bottom = Color3.fromHex("#D9262B"), lip = Color3.fromHex("#8E1A1F"), ring = Color3.fromHex("#3A0F12"),
		glow = Color3.fromHex("#FF4A4A") },
	Gold = { top = Color3.fromHex("#FFD75A"), bottom = Color3.fromHex("#E0A825"), lip = Color3.fromHex("#9A6A0E") },
}
HERO.Green = HERO.Gold
local HERO_OUTLINE = Color3.fromHex("#1A0A0A")
local function heroGradient(look, height: number)
	local c = HERO[look] or HERO.Red
	local edge = math.clamp(1 - Theme.HeroLip / math.max(height, 1), 0.5, 0.98)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c.top), ColorSequenceKeypoint.new(edge - 0.001, c.bottom),
		ColorSequenceKeypoint.new(edge, c.lip), ColorSequenceKeypoint.new(1, c.lip),
	})
end
local function chromeGradient(look, height: number, lipPx: number?)
	if look == "Red" then
		local edge = math.clamp(1 - (lipPx or Theme.ChromeLip) / math.max(height, 1), 0.5, 0.98)
		local lip = CHROME_RED[2]:Lerp(Color3.new(0, 0, 0), 0.45)
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, CHROME_RED[1]), ColorSequenceKeypoint.new(edge - 0.001, CHROME_RED[2]),
			ColorSequenceKeypoint.new(edge, lip), ColorSequenceKeypoint.new(1, lip),
		})
	elseif look == "Gold" or look == "Green" then
		if lipPx then
			local edge = math.clamp(1 - lipPx / math.max(height, 1), 0.5, 0.98)
			local lip = Color3.fromHex("#8A5A08")
			return ColorSequence.new({ ColorSequenceKeypoint.new(0, CHROME_GOLD[1]), ColorSequenceKeypoint.new(0.45 * edge, CHROME_GOLD[2]),
				ColorSequenceKeypoint.new(edge - 0.001, CHROME_GOLD[3]), ColorSequenceKeypoint.new(edge, lip), ColorSequenceKeypoint.new(1, lip) })
		end
		return ColorSequence.new({ ColorSequenceKeypoint.new(0, CHROME_GOLD[1]), ColorSequenceKeypoint.new(0.45, CHROME_GOLD[2]), ColorSequenceKeypoint.new(1, CHROME_GOLD[3]) })
	elseif look == "Gem" then
		return ColorSequence.new(Theme.Gradients.Gem[1], Theme.Gradients.Gem[2])
	end
	return ColorSequence.new(Theme.Gradients.Quiet[1], Theme.Gradients.Quiet[2])
end
local function setChromeStyle(button, style)
	local look = lookOf(style)
	local hero = button:GetAttribute("Hero") == true and look ~= "Quiet"
	local lipPx = if hero then Theme.HeroLip elseif look == "Red" then Theme.ChromeLip else 0
	local radius = if hero then Theme.HeroCorner else 10
	local gradient = button:FindFirstChild("Gloss") or Theme.New("UIGradient", { Name = "Gloss", Rotation = 90, Parent = button })
	gradient.Color = if hero then heroGradient(look, button.Size.Y.Offset) else gradientFor(style) -- (30 Nov, designers' recipe: one button look everywhere; was chromeGradient)
	local corner = button:FindFirstChildOfClass("UICorner") or Theme.New("UICorner", { Parent = button })
	corner.CornerRadius = UDim.new(0, radius)
	local stroke = outlineOf(button)
	stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Enabled = if hero then HERO_OUTLINE else Theme.Colors.Outline,
		if hero then 4 elseif look == "Flat" or look == "Disabled" then 2 else 3, 0, true
	setGlow(button, nil, nil, radius)
	setHairline(button, if hero then nil elseif look == "Quiet" or look == "Flat" then 0.86 else 0.55, radius)
	-- the hero layers: the soft top-third band, and on red the outer ring + soft glow (outside the 4 px outline)
	local depth = depthOf(button)
	local band, ring, halo = depth:FindFirstChild("HeroBand"), depth:FindFirstChild("HeroRing"), depth:FindFirstChild("HeroGlow")
	if hero and not band then
		band = Theme.New("Frame", { Name = "HeroBand", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = button.ZIndex, Parent = depth }, {
			Theme.New("UICorner", { Name = "Corner" }),
			Theme.New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(0.6, 0.82),
				NumberSequenceKeypoint.new(1, 1) }) }),
		})
		band:SetAttribute("FitTop", 1 / 3)
		band:SetAttribute("FitExtra", -6)
		ring = Theme.New("Frame", { Name = "HeroRing", BackgroundTransparency = 1, ZIndex = button.ZIndex, Parent = depth }, {
			Theme.New("UICorner", { Name = "Corner" }),
			Theme.New("UIStroke", { Name = "Stroke", Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		ring:SetAttribute("FitExtra", 8) -- (just outside the 4 px outline)
		halo = Theme.New("Frame", { Name = "HeroGlow", BackgroundTransparency = 1, ZIndex = button.ZIndex, Parent = depth }, {
			Theme.New("UICorner", { Name = "Corner" }),
			Theme.New("UIStroke", { Name = "Stroke", Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		halo:SetAttribute("FitExtra", 12)
		-- (the button's own content goes back on top of the new layers, like Theme.Button does)
		for _, child in ipairs(button:GetChildren()) do
			if child:IsA("GuiObject") then
				child.Parent = nil
				child.Parent = button
			end
		end
	end
	if band then
		band.Visible = hero
		fitLayer(button, band)
		band.Corner.CornerRadius = UDim.new(0, radius - 3)
	end
	local c = HERO[look]
	local red = hero and c ~= nil and c.ring ~= nil
	if ring then
		ring.Visible = red
		fitLayer(button, ring)
		ring.Corner.CornerRadius = UDim.new(0, radius + 4)
		if c and c.ring then ring.Stroke.Color = c.ring end
	end
	if halo then
		halo.Visible = red
		fitLayer(button, halo)
		halo.Corner.CornerRadius = UDim.new(0, radius + 6)
		if c and c.glow then halo.Stroke.Color, halo.Stroke.Transparency = c.glow, 0.86 end
	end
	-- (owner, 4 Dec, on PLAY: "glow is better than just a transparent outline", then "what i meant is the glow in roblox
	-- ui's") one soft blurred glow image around the button (a 9-slice with a hole where the button is: vault
	-- GYM ARC/Art/UIKit/glow_4dec/make_glow.py), in the button's glow colour, breathing slowly; the thin ring + halo
	-- strokes are off
	if ring then ring.Visible = false end
	if halo then halo.Visible = false end
	local glow = depth:FindFirstChild("HeroSoftGlow")
	if glow and not glow:IsA("ImageLabel") then glow:Destroy() glow = nil end
	if red and not glow then
		glow = Theme.New("ImageLabel", { Name = "HeroSoftGlow", BackgroundTransparency = 1, Image = "rbxassetid://81131895241307",
			ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(72, 72, 184, 184), SliceScale = 0.5, ImageTransparency = 0.6,
			ZIndex = button.ZIndex, Parent = depth })
		glow:SetAttribute("FitExtra", 56) -- (56 px of glow in the art x 0.5 = 28 px each side; owner 4 Dec: "glows too much", was 0.7 / 78)
		task.spawn(function()
			while glow.Parent do
				local breathe = if Theme.ReducedMotion() then 0.5 else (math.sin(os.clock() * 2.2) + 1) / 2
				glow.ImageTransparency = 0.72 - 0.14 * breathe -- (owner 4 Dec: "glows too much": 0.58-0.72, was 0.1-0.35)
				task.wait(1 / 20)
			end
		end)
	end
	if glow then
		glow.Visible = red
		fitLayer(button, glow)
		if c and c.glow then glow.ImageColor3 = c.bottom or c.glow end -- (the deeper body red, not the bright top red)
	end
	Theme.SetHex(button, nil, 10)
	local gold = depthOf(button):FindFirstChild("GoldLine")
	if gold then gold.Visible = false end
	ctaLayers(button, false)
	-- the words sit centred above the bottom edge (only red has one)
	local pad = button:FindFirstChildOfClass("UIPadding")
	if pad then pad.PaddingBottom = UDim.new(0, lipPx) end
	local color = if look == "Gold" or look == "Green" then Theme.Colors.Ink else Theme.Colors.Text
	for _, item in ipairs(button:GetDescendants()) do
		if item:IsA("TextLabel") and not item:GetAttribute("KeepColor") then
			item.TextColor3 = color
			item.TextYAlignment = Enum.TextYAlignment.Center
			local outline = Theme.TextShadow(item)
			if hero then
				item.FontFace = Theme.Fonts.Display
				local size = button:GetAttribute("HeroText")
				if type(size) == "number" then item.TextSize = size end
				outline.Color, outline.Thickness = Theme.Colors.Outline, 2
				outline.Transparency = if look == "Red" then 0 else 1
			elseif look == "Red" then
				item.FontFace = UIFonts.Chunky
				outline.Color, outline.Transparency, outline.Thickness = Theme.Colors.Outline, 0, math.max(1.5, item.TextSize / 11)
			else
				item.FontFace = Theme.Fonts.Display
				outline.Transparency = 1
			end
		end
		if item:IsA("ImageLabel") and item.Name == "Icon" and not item:GetAttribute("KeepColor") then item.ImageColor3 = color end
	end
	-- (the bottom edge keeps its px height when the button is resized)
	if lipPx > 0 and not button:GetAttribute("ChromeWatch") then
		button:SetAttribute("ChromeWatch", true)
		button:GetPropertyChangedSignal("Size"):Connect(function()
			if not button:GetAttribute("Chrome") then return end
			local nowLook = lookOf(button:GetAttribute("Style"))
			local nowHero = button:GetAttribute("Hero") == true and nowLook ~= "Quiet"
			gradient.Color = if nowHero then heroGradient(nowLook, button.Size.Y.Offset) else chromeGradient(nowLook, button.Size.Y.Offset)
		end)
	end
end

function Theme.SetButtonStyle(button, style)
	button:SetAttribute("Style", style)
	if button:GetAttribute("Chrome") then
		button.BackgroundColor3 = Color3.new(1, 1, 1)
		button.BackgroundTransparency = 0
		if button:IsA("ImageButton") or button:IsA("ImageLabel") then button.Image = "" end
		setChromeStyle(button, style)
		return
	end
	local look = lookOf(style)
	local cta = (look == "Red" or look == "Gold" or look == "Green" or look == "Gem" or look == "Go") and style ~= "Tab"
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BackgroundTransparency = 0
	if button:IsA("ImageButton") or button:IsA("ImageLabel") then button.Image = "" end
	local gradient = button:FindFirstChild("Gloss") or Theme.New("UIGradient", { Name = "Gloss", Rotation = 90, Parent = button })
	gradient.Color = gradientFor(style)
	local corner = button:FindFirstChildOfClass("UICorner") or Theme.New("UICorner", { Parent = button })
	corner.CornerRadius = Theme.Corner.Button
	local stroke = outlineOf(button)
	if cta then
		-- (prompt 40, the ChunkyButton) a 3 px near-black outline; the soft glow in its colour only on a screen's main
		-- button (attribute "Glow" = true; the pulsing CTAs set it)
		stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Enabled = (Theme.Gradients[look] or Theme.Gradients.Gold)[2]:Lerp(Color3.new(0, 0, 0), 0.62), 2, 0, true -- (the mockup: a dark edge in the button's own colour; the light rim is in the overlay)
		setGlow(button, if button:GetAttribute("Glow") == true then Theme.CTA[look] else nil, 0.55, 10)
	elseif look == "Flat" or look == "Disabled" then
		stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Enabled = Theme.Colors.Outline, 2, 0.3, look == "Flat" -- (30 Nov: an inactive tab has an edge too)
		setGlow(button, nil, nil, 10)
	elseif style == "Tab" then
		stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Enabled = Theme.Colors.Outline, 1.5, 0.2, true
		setGlow(button, nil, nil, 10)
	else
		-- (prompt 40) Dark: graphite with a grey outline
		stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Enabled = Theme.Gradients.Quiet[2]:Lerp(Color3.new(0, 0, 0), 0.62), 2, 0, true
		setGlow(button, nil, nil, 10)
	end
	setHairline(button, nil, 10) -- (30 Nov: no hairline frames inside buttons)
	-- (owner, 22 Oct) no mesh on any button; a dark button is solid graphite with its outline, bottom edge and a thin gold inner line
	Theme.SetHex(button, nil, 10)
	local gold = depthOf(button):FindFirstChild("GoldLine")
	local wantGold = false -- (30 Nov: the thin gold inner line read as a wireframe)
	if wantGold and not gold then
		gold = Theme.New("Frame", { Name = "GoldLine", BackgroundTransparency = 1, ZIndex = button.ZIndex, Parent = depthOf(button) }, {
			Theme.New("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 8) }),
			Theme.New("UIStroke", { Name = "Stroke", Color = Theme.Colors.Gold, Thickness = 1, Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		gold:SetAttribute("FitExtra", -5)
		fitLayer(button, gold)
	end
	if gold then gold.Visible = wantGold end
	ctaLayers(button, false) -- (14 Dec, calm pass: no diagonal shine streak on CTAs; colour alone marks the main action)
	-- the painted gloss on every live button (an inactive tab and a disabled button stay matte)
	local glossy = look ~= "Flat" and look ~= "Disabled"
	local depth = depthOf(button)
	local overlay = paintLayer(depth)
	if glossy and not overlay then
		overlay = Theme.Overlay(button, "gloss", depth)
		overlay:SetAttribute("FitExtra", 0)
		fitLayer(button, overlay)
	end
	if overlay then overlay.Visible = glossy end
	local color = Theme.ButtonText[style] or Theme.ButtonText[look] or Theme.Colors.Text
	if style == "Tab" then color = Theme.Colors.Ink end
	-- (prompt 40) a ChunkyButton's words: LuckiestGuy, white, a dark stroke (tabs keep the italic font: TabButton)
	local chunky = not button:GetAttribute("TabButton") and look ~= "Flat"
	if chunky then color = if look == "Disabled" then Theme.ButtonText.Disabled else Theme.Colors.Text end
	for _, item in ipairs(button:GetDescendants()) do
		if item:IsA("TextLabel") and not item:GetAttribute("KeepColor") then
			item.TextColor3 = color
			item.TextYAlignment = Enum.TextYAlignment.Center -- (centred in the button's padded box, above the lip)
			local display = item.FontFace.Family == Theme.Fonts.Display.Family and item.FontFace.Weight == Theme.Fonts.Display.Weight
			if chunky and (display or item.FontFace.Family == UIFonts.Chunky.Family) and not item:GetAttribute("KeepFont") then
				item.FontFace = UIFonts.Chunky
				local outline = Theme.TextShadow(item)
				outline.Color = Theme.Colors.Outline
				outline.Transparency = 0
				outline.Thickness = math.max(1, item.TextSize / 16) -- (14 Dec, calm pass: a thin edge like the HUD's GO; was size / 11)
			else
				local outline = item:FindFirstChild("TextStroke")
				if outline then outline.Transparency = (look == "Gold") and 1 or Theme.Alpha.TextShadow end
			end
		end
		if item:IsA("ImageLabel") and item.Name == "Icon" and not item:GetAttribute("KeepColor") then item.ImageColor3 = color end
	end
end

-- (owner, 23 Oct, chrome reset) makes a button quiet chrome (see setChromeStyle) and restyles it now
function Theme.SetChrome(button)
	button:SetAttribute("Chrome", true)
	Theme.SetButtonStyle(button, button:GetAttribute("Style") or "Quiet")
	return button
end

function Theme.Button(style, props, children)
	props.Text = nil
	props.AutoButtonColor = false
	local button = Theme.New("ImageButton", props, children)
	-- button labels are UPPERCASE (labels passed in as children, or added later)
	local function upperLabel(item)
		if item:IsA("TextLabel") and item.FontFace == Theme.Fonts.Display then Theme.Uppercase(item) end
	end
	for _, item in ipairs(button:GetDescendants()) do upperLabel(item) end
	button.DescendantAdded:Connect(function(item) task.defer(upperLabel, item) end)
	Theme.SetButtonStyle(button, style)
	-- content passed in as children goes back on top of the gloss / shine layers
	for _, child in ipairs(children or {}) do
		if child:IsA("GuiObject") then
			child.Parent = nil
			child.Parent = button
		end
	end
	Theme.BindPress(button)
	return button
end

-- The shine streak sweeps across a CTA once (windows call it for their CTAs on open).
function Theme.Shine(button, delay: number?)
	local depth = button:FindFirstChild("Depth")
	local streak = depth and depth:FindFirstChild("Streak")
	local band = streak and streak:FindFirstChild("Band")
	if not band or not streak.Visible then return end
	task.delay(delay or 0, function()
		band.Offset = Vector2.new(-1, 0)
		local tween = TweenService:Create(band, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Offset = Vector2.new(1, 0) })
		tween:Play()
		tween.Completed:Connect(function()
			band.Offset = Vector2.new(-1, 0)
			TweenService:Create(band, TweenInfo.new(0.4), { Offset = Vector2.new(-0.28, 0) }):Play()
		end)
	end)
end

-- Every CTA inside `root` shines once, one after another.
function Theme.ShineAll(root)
	local n = 0
	for _, item in ipairs(Theme.VisibleDescendants(root)) do -- (27 Oct: only what's on screen, not every descendant)
		if item.Name == "Streak" and item:IsA("Frame") and item.Parent and item.Parent.Name == "Depth" then
			Theme.Shine(item.Parent.Parent, 0.12 + n * 0.08)
			n += 1
		end
	end
end

-- A featured CTA pulses: scale 1 -> 1.03 and its glow a little brighter, every 1.6 s, while `alive()` says so (default:
-- while it's in the game). Reduced motion stops it. Only the ONE main CTA of a screen pulses (KEEP, BUY, PLAY, a bonus
-- CLAIM), never tabs, EQUIP buttons, opponent cards or anything with many copies (owner, 14 Oct).
-- (8 Dec, fps pass 4) a pulse only tweens while its screen really shows (every parent Visible, the ScreenGui Enabled):
-- the closed Christmas calendar's ready tiles tweened every frame behind a disabled gui
local function pulseShown(g: Instance): boolean
	local p = g.Parent
	while p and p:IsA("GuiObject") do
		if not p.Visible then return false end
		p = p.Parent
	end
	if p and p:IsA("LayerCollector") then return p.Enabled end
	return true
end
function Theme.Pulse(button, alive: (() -> boolean)?)
	if button:GetAttribute("Pulsing") then return end
	button:SetAttribute("Pulsing", true)
	-- (prompt 40) the pulsing button is the screen's main one: it gets the soft glow in its colour
	if button:GetAttribute("Glow") ~= true and button:GetAttribute("Style") then
		button:SetAttribute("Glow", true)
		Theme.SetButtonStyle(button, button:GetAttribute("Style"))
	end
	local pulse = Theme.ButtonScale(button).pulse
	task.spawn(function()
		while button.Parent and (not alive or alive()) do
			if not Theme.ReducedMotion() and button.Visible and pulseShown(button) then
				-- (the ring is centred on the button, so it grows from the centre with the button's one UIScale)
				local glow = button:FindFirstChild("Depth") and button.Depth:FindFirstChild("Glow")
				Theme.Tween(pulse, { Value = 1.015 }, 0.7, Enum.EasingStyle.Sine) -- (14 Dec, calm pass: a slow breath, was 1.03 in 0.5 s)
				-- (5 Dec, founder: live Error report "Stroke is not a valid member of Frame Glow", 38 a day) only a ring that has its stroke
				local ring = glow and glow.Visible and glow:FindFirstChild("Stroke")
				if ring then Theme.Tween(ring, { Transparency = 0.5 }, 0.7, Enum.EasingStyle.Sine) end
				task.wait(0.7)
				Theme.Tween(pulse, { Value = 1 }, 0.9, Enum.EasingStyle.Sine)
				if ring and ring.Parent then Theme.Tween(ring, { Transparency = 0.7 }, 0.9, Enum.EasingStyle.Sine) end
				task.wait(1.8)
			else
				pulse.Value = 1
				task.wait(1)
			end
		end
		pulse.Value = 1
		button:SetAttribute("Pulsing", nil)
	end)
end

function Theme.PlateDisc(bumper, props)
	props.BackgroundColor3 = bumper.Fill
	return Theme.New("Frame", props, { Theme.Round("Round"), Theme.Stroke(bumper.Rim, 2, 0) })
end

-- RankTag: the one reusable rank badge (genetics grades S/A/B/C/D): a small fully-rounded pill (20x18), thin border and the
-- letter in the rank color, dark see-through fill, Oswald Bold. S gets a very faint glow. Use it everywhere a grade shows.
-- (owner, 5 Nov) the grade ladder (Theme.GradeColors): was S coral / A blue / B gold / C green / D grey
Theme.RankColors = Theme.GradeColors
-- The genetics plates (owner's genetics redesign): the rank colors, deeper and less saturated, with a slight metallic
-- sheen (Reflectance). Fill = plate body, Rim = raised rim / inset ring, Glow = light and particles (the bright rank
-- color), Text = the grade letter on the plate face.
local function gradePlate(grade, deepen)
	local glow = Theme.RankColors[grade]
	local fill = glow:Lerp(Color3.fromHex("#13213A"), deepen)
	return { Fill = fill, Rim = fill:Lerp(Color3.new(0, 0, 0), 0.35), Glow = glow, Text = Theme.Colors.Text }
end
Theme.GradePlates = {
	S = gradePlate("S", 0.3),
	A = gradePlate("A", 0.32),
	B = gradePlate("B", 0.3),
	C = gradePlate("C", 0.34),
	D = gradePlate("D", 0.4),
}
Theme.Colors.Upgrade = Theme.RankColors.C -- the green "upgrade" arrow after a reroll
function Theme.SetRankTag(tag, grade)
	local color = Theme.RankColors[grade] or Theme.RankColors.D
	local stroke = tag:FindFirstChild("Border")
	if stroke then stroke.Color = color end
	local glow = tag:FindFirstChild("Glow")
	if glow then
		glow.Color = color
		glow.Enabled = grade == "S"
	end
	local label = tag:FindFirstChild("Letter")
	if label then
		label.Text = grade
		label.TextColor3 = color
	end
end
function Theme.RankTag(grade, props)
	props = props or {}
	props.Name = props.Name or "RankTag"
	props.Size = props.Size or UDim2.fromOffset(20, 18)
	props.BackgroundColor3 = Theme.Colors.Panel
	props.BackgroundTransparency = Theme.Alpha.Panel
	local tag = Theme.New("Frame", props, {
		Theme.New("UICorner", { CornerRadius = UDim.new(0, 9) }), -- (fully rounded pill)
		Theme.New("UIStroke", { Name = "Glow", Thickness = 4, Transparency = 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false }),
		Theme.New("UIStroke", { Name = "Border", Thickness = 1.2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	Theme.Text({ Name = "Letter", Font = "Bold", TextSize = "Small", Size = UDim2.fromScale(1, 1), Parent = tag })
	Theme.SetRankTag(tag, grade)
	return tag
end

-- Panels slide up and fade in / slide down and fade out. `frame` fills its layout slot.
function Theme.Show(frame)
	frame.Visible = true
	frame.Position = UDim2.fromOffset(0, Theme.Spacing.XL)
	Theme.Tween(frame, { Position = UDim2.fromOffset(0, 0) })
	return Theme.Fade(frame, true)
end

function Theme.Hide(frame)
	Theme.Tween(frame, { Position = UDim2.fromOffset(0, Theme.Spacing.XL) })
	local tween = Theme.Fade(frame, false)
	if tween then
		tween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed then frame.Visible = false end
		end)
	end
	return tween
end

-- (15 Dec) THE LOADLINE LEVER. Owner: "remove the old styles because sometimes it just uses the old one", then on the
-- Silver's look: "too close to silver's gym one, it will look like we are copycat". Every screen that still builds with
-- Theme.Panel / SetPiece / Button / SetButtonStyle / Overlay draws GYM ARC's own LOADLINE look (Shared/UI/Loadline):
-- matte graphite with dark 1 px seams, ONE clipped bottom-right corner on major windows and primary buttons, ember slab
-- = the action, raised charcoal = secondary, a chalk slab = the selected tab. No painted gloss / glass art, no brackets.
do -- LOADLINE_LEVER
	local ok, Loadline = pcall(require, script.Parent:WaitForChild("Loadline", 10))
	if not ok or type(Loadline) ~= "table" then
		warn("[Theme] LOADLINE LEVER: Shared.UI.Loadline failed to load, screens will show the OLD style: " .. tostring(Loadline))
	else
		local L = Loadline.Colors
		local palette = {
			Background = L.Carbon, Panel = L.Graphite, Card = L.Raised, Pill = L.Raised, HeaderTop = L.Raised, HeaderBottom = L.Graphite,
			Well = L.Carbon, Secondary = L.Raised, Disabled = L.Graphite, Edge = L.Seam, Outline = L.Carbon, Border = L.Carbon,
			Muted = L.Ash, Faint = L.Dim, StatNumber = L.Chalk, Text = L.Chalk, Gold = L.Brass, GoldDeep = Color3.fromHex("#9A7633"),
			TabActive = L.Chalk, Green = L.Green, Upgrade = L.Green, Red = Color3.fromHex("#D9574A"),
		}
		for key, color in pairs(palette) do Theme.Colors[key] = color end
		local function flat(color: Color3): ColorSequence
			return ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.045), color:Lerp(Color3.new(0, 0, 0), 0.08))
		end
		local function hideOldLayers(gui)
			for _, child in ipairs(gui:GetChildren()) do
				if child.Name == "SilverBrackets" or child.Name == "SilverBits" then
					child:Destroy()
				elseif child:IsA("Folder") and child.Name ~= "LoadlineLayers" then -- (16 Dec: v4168 hid the orange fill here)
					for _, d in ipairs(child:GetDescendants()) do
						if d:IsA("ImageLabel") then d.ImageTransparency = 1 end
						if d:IsA("UIStroke") then d.Enabled = false end
						if d:IsA("Frame") and d.BackgroundTransparency < 1 and d.Name ~= "Fill" then d.BackgroundTransparency = 1 end
					end
				end
			end
		end
		local function dress(gui, color: Color3, seam: boolean)
			gui.BackgroundColor3 = Color3.new(1, 1, 1)
			local corner = gui:FindFirstChildOfClass("UICorner")
			if corner and corner.CornerRadius ~= UDim.new(1, 0) then corner.CornerRadius = UDim.new(0, 3) end
			for _, child in ipairs(gui:GetChildren()) do
				if child:IsA("UIGradient") and (child.Name == "Sheen" or child.Name == "Gloss") then
					child.Color = flat(color)
					child.Rotation = 110
					child.Transparency = NumberSequence.new(0)
				elseif child:IsA("UIStroke") then
					child.Color = Loadline.Colors.Seam
					child.Thickness = 1
					child.Transparency = 0
					child.Enabled = seam
				end
			end
		end
		-- (16 Dec, owner: "the text is bugged": GO TO FLAT BENCH sat outside an empty orange bar) a Kit.Button lays its words out
		-- with a UIListLayout, and the fill was a sibling in that row, so it took the first slot and pushed the words out. In a
		-- frame with a list / grid layout the fill lives in a Folder (still drawn, never laid out).
		local function layersHome(gui)
			if gui:FindFirstChildWhichIsA("UIListLayout") or gui:FindFirstChildWhichIsA("UIGridLayout") then
				return gui:FindFirstChild("LoadlineLayers") or Theme.New("Folder", { Name = "LoadlineLayers", Parent = gui })
			end
			return gui
		end
		local function findFill(gui)
			local home = gui:FindFirstChild("LoadlineLayers")
			return (home and home:FindFirstChild("LoadlineFill")) or gui:FindFirstChild("LoadlineFill")
		end
		local function clipOn(gui, color: Color3)
			local fill = findFill(gui)
			if fill and fill.Parent == gui and layersHome(gui) ~= gui then fill.Parent = layersHome(gui) end
			if not fill then
				local C = Loadline.ClipImage
				fill = Theme.New("ImageLabel", { Name = "LoadlineFill", BackgroundTransparency = 1, Image = C.Fill, ScaleType = Enum.ScaleType.Slice,
					SliceCenter = C.Slice, SliceScale = C.Scale, Size = UDim2.fromScale(1, 1), ZIndex = gui.ZIndex, Parent = layersHome(gui) })
				if Loadline.UnderContent then Loadline.UnderContent(fill, gui) end
				gui:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
					if gui:GetAttribute("LoadlineClip") and gui.BackgroundTransparency < 1 then gui.BackgroundTransparency = 1 end
				end)
			end
			fill.ImageColor3 = color
			fill.ImageTransparency = 0 -- (16 Dec) never left hidden by an old-layer pass
			fill.Visible = true
			gui:SetAttribute("LoadlineClip", true)
			gui.BackgroundTransparency = 1
		end
		local function clipOff(gui)
			gui:SetAttribute("LoadlineClip", nil)
			local fill = findFill(gui)
			if fill then fill.Visible = false end
		end

		local MAJOR = { panel = true, calm_window = true }
		local oldSetPiece = Theme.SetPiece
		function Theme.SetPiece(gui, name)
			local result = oldSetPiece(gui, name)
			hideOldLayers(gui)
			local color = if MAJOR[name] then L.Graphite elseif name == "well" then L.Carbon else L.Raised
			dress(gui, color, true)
			if MAJOR[name] then
				clipOn(gui, L.Graphite)
				for _, child in ipairs(gui:GetChildren()) do
					if child:IsA("UIStroke") then child.Enabled = false end
				end
			elseif gui.BackgroundTransparency < 1 then
				gui.BackgroundTransparency = 0
			end
			gui:SetAttribute("Loadline", name)
			if name == "calm_hud" or name == "hud_box" then Loadline.HudPlate(gui) end -- (16 Dec GUI pass) the HUD plate
			return result
		end

		local function kindOf(button, style: string?): string
			if button:GetAttribute("TabButton") then return if style == "Flat" then "tab" else "tabOn" end
			if style == "Disabled" or style == "Flat" then return "disabled" end
			if style == "Go" or style == "Green" or style == "Gold" or style == "Gem" or style == "Buy" then return "primary" end
			return "secondary"
		end
		local oldSetButton = Theme.SetButtonStyle
		function Theme.SetButtonStyle(button, style)
			oldSetButton(button, style)
			hideOldLayers(button)
			local kind = kindOf(button, style)
			local words
			local finish = nil
			if kind == "primary" or kind == "secondary" or kind == "disabled" then
				-- (16 Dec, owner on TRAIN: "This looks so low effort and low quality") the finished slab (Loadline.Finish):
				-- lip, lit ember face, sheen, rim light, dark outline, white words with a dark stroke, press sink, hover rim
				clipOff(button)
				for _, child in ipairs(button:GetChildren()) do
					if child:IsA("UIStroke") or child:IsA("UIGradient") then child.Enabled = false end
				end
				finish = Loadline.Finish(button, kind, layersHome(button))
				words = finish.text
			else
				clipOff(button)
				button.BackgroundTransparency = if kind == "tab" then 1 else 0
				local face = if kind == "tabOn" then L.Chalk elseif kind == "disabled" then L.Graphite else L.Raised
				dress(button, face, kind == "secondary" or kind == "disabled")
				words = if kind == "tabOn" then L.Carbon elseif kind == "tab" then L.Ash elseif kind == "disabled" then L.Dim else L.Chalk
			end
			for _, item in ipairs(button:GetDescendants()) do
				if item:IsA("TextLabel") and not item:GetAttribute("KeepColor") then
					item.TextColor3 = words
					local shadow = item:FindFirstChildOfClass("UIStroke")
					if finish then
						Loadline.FinishWords(item, finish)
					elseif shadow then shadow.Enabled = false end
				end
				if item:IsA("ImageLabel") and item.Name == "Icon" and not item:GetAttribute("KeepColor") then item.ImageColor3 = words end
			end
			button:SetAttribute("LoadlineKind", kind)
		end

		local oldOverlay = Theme.Overlay
		function Theme.Overlay(gui, kind, parent, z)
			local layer = oldOverlay(gui, kind, parent, z)
			if layer and layer:IsA("ImageLabel") then
				layer.Image = ""
				if not layer:GetAttribute("LoadlineEmpty") then
					layer:SetAttribute("LoadlineEmpty", true)
					layer:GetPropertyChangedSignal("Image"):Connect(function()
						if layer.Image ~= "" then layer.Image = "" end
					end)
				end
			end
			return layer
		end
	end
end

return Theme
