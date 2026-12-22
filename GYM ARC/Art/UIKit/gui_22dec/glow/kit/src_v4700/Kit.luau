-- Kit: the UI components (owner's final kit "BLACK + GOLD", 14 Oct: GYM_ARC_UI_final.md + gym_arc_ui_final; the looks
-- come from Theme), built once and reused by every screen. They are drawn in the mockups' pixels (844x390 landscape phone); Kit.Root
-- scales a whole gui with the screen (UIScale from the shorter side, base 390, never wider than the 844px layout), so
-- the same numbers fit a phone, a tablet and a PC. Looks come from Theme (colors, gradients, fonts, surfaces).
--   Kit.Root(screenGui)                       -> Frame that fills the screen in mockup px (its UIScale follows the screen)
--   Kit.Text(props)                           Theme.Text with Font = "Title" | "Number" | "Label" | "Body" | "Strong"
--   Kit.Button(style, text, props?, opts?)    a button with a label (CTA "Red" / "Gold", quiet, "Flat"; opts.icon, textSize, height, width)
--   Kit.CloseButton(props?)                   the quiet dark X
--   Kit.Chip(icon, text, props?)              dark round pill with an icon and a value (top bar)
--   Kit.Bar(color, props?, opts?)             -> track, set(f, text?), fill (the progress bar: inset track, two-tone fill, opts.text)
--   Kit.PaintFill(fill, color) / Kit.PaintTrack(track)  the same bar look on a hand-built bar
--   Kit.PricePill(text, props?)               -> pill, label: a small dark price pill ("R$ 249", coins)
--   Kit.GoldText(label)                       paints a label with the gold gradient
--   Kit.Tag(text, color, props?, opts?)       colour plate, stat icon, big number (Kit.SetTagColor to recolour)
--   Kit.Badge(frame, color?, opts?)          finishes a small rounded frame: lit top, lip, dark edge, painted gloss
--   Kit.Card(props?, children?)               #28282F card (props.Piece = "card_selected" (green) / "card_gold")
--   Kit.IconTile(icon, color, size, props?)   glossy colored rounded square with a white icon
--   Kit.GradeBadge(grade, size, props?)       S / A / B / C / D badge
--   Kit.Toggle(on, onChanged, props?)         ON (gold) / OFF (dark) button -> button, set(on)
--   Kit.Slider(value, onChanged, props?)      -> frame, set(value) (0..100)
--   Kit.Tabs(tabs, onSelect, props?)          tab buttons in a row (active gold, the rest flat) -> row, select(id)
--   Kit.Modal(spec)                           a window: TITLE + tabs in its header, coins + X on the right, a vignette behind
--   Kit.Coin(size, props?), Kit.Format(n) "1,500", Kit.Short(n) "1.5K"
--   Kit.Headshot(userId, name, size, props?) the player's real avatar headshot in a plain dark circle (owner, 14 Oct)
--   Kit.CoinBurst(fromGui)                   claim feedback: coins fly to the coin counter + a small gold sparkle burst
--   Kit.ApplyHeadshot(image, userId, name)   the same look on an existing ImageLabel (e.g. a leaderboard row)
--   Kit.UnderTopbar(guiObject, gap?)          mockup px from the top of guiObject (inside a Kit.Root) to just under Roblox's top
--                                             bar (GuiService.TopbarInset.Max.Y + 8): where anything under the top bar starts
--   Kit.OnTopbar(fn)                          calls fn now and whenever the top bar's size or the screen's scale changes
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(script.Parent:WaitForChild("Theme"))
local Pieces = require(script.Parent:WaitForChild("Pieces"))
-- (12 Nov) every size / text-bounds reaction writes in the one per-frame layout step (Layout.lua), never inside the event
local Layout = require(script.Parent:WaitForChild("Layout"))
local IconArt = require(script.Parent.Parent:WaitForChild("Config"):WaitForChild("UI")).IconArt

local New, Colors = Theme.New, Theme.Colors
local Horizontal = Enum.FillDirection.Horizontal

local Kit = {}

Kit.Base = Vector2.new(844, 390) -- the mockups' screen
Kit.MinScale, Kit.MaxScale = 0.8, 8 -- (10 Dec: no 2.4 cap any more: it made big screens' HUD smaller than a laptop's)
-- (10 Dec, owner on a laptop: "i told u to make every GUI look same even on different resolutions") ONE rule: the owner's
-- PC look is the reference. His PC (2560x1440, screenshots ~2000+ px wide) drew at 2.4 = 600 kit units on the short side,
-- 1067 across. Every PC-size screen now gets that same share: 1080p 1.8, 1440p 2.4, 4K 3.6. Phones (short side < 500,
-- the phone layout) keep the phone pass (short side = 390 units, 844 across); 500..700 blends the two.
Kit.PcShort, Kit.PcWide = 1440 / 2.4, 2560 / 2.4
Kit.PhoneShort, Kit.BlendTo = 500, 700
Kit.OldPc1080 = 1920 / 844 -- (the 1920x1080 scale before 10 Dec: the px look of older raw-px popups)
Kit.HeaderHeight = 46
Kit.OpenTime = 0.18
Kit.OpenScale = 0.96
Kit.WindowMinText = 15
Kit.PanelScale = 0.9 -- (owner's final kit: panels ~10% smaller than before, so the gym shows around them)
Kit.BlurSize = 28    -- (owner, 26 Nov, the modern lobby look: the world goes soft behind every window; 4 before)
Kit.CloseTime = 0.1  -- (closing is quicker than opening)

-- The scale for a viewport: the shorter side against 390, but never so big that 844 mockup px don't fit across.
function Kit.ScaleFor(viewport: Vector2): number
	if viewport.X < 2 or viewport.Y < 2 then return 1 end
	local short = math.min(viewport.X, viewport.Y)
	local phone = math.min(short / Kit.Base.Y, viewport.X / Kit.Base.X)
	local pc = math.min(short / Kit.PcShort, viewport.X / Kit.PcWide)
	local t = math.clamp((short - Kit.PhoneShort) / (Kit.BlendTo - Kit.PhoneShort), 0, 1)
	return math.clamp(phone + (pc - phone) * t, Kit.MinScale, Kit.MaxScale)
end

-- Studio: the Workspace attribute TestPhoneSize (a Vector2, e.g. 844, 390) lays every redesigned screen out in a phone
-- of that size in the top left of the window (scaled to fit), to check the phone layout on a PC.
local function testPhone(): Vector2?
	if not game:GetService("RunService"):IsStudio() then return nil end
	local v = Workspace:GetAttribute("TestPhoneSize")
	return typeof(v) == "Vector2" and v.X > 100 and v.Y > 100 and v or nil
end

local scaleListeners = {}
local currentScale = 1
local currentPhone = nil
local function refreshScale()
	local camera = Workspace.CurrentCamera
	local viewport = if camera then Layout.Screen() else Kit.Base -- (7 Dec: the real screen, not the camera: Layout.Screen)
	local phone = testPhone()
	local s
	if phone then
		-- (the phone's own scale, then blown up to fill the window)
		s = Kit.ScaleFor(phone) * math.min(viewport.X / phone.X, viewport.Y / phone.Y)
	else
		s = Kit.ScaleFor(viewport)
	end
	if math.abs(s - currentScale) < 0.001 and phone == currentPhone then return end
	currentScale, currentPhone = s, phone
	for _, fn in ipairs(scaleListeners) do task.spawn(fn, s) end
end
local function watchCamera(camera)
	if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale) end
end
watchCamera(Workspace.CurrentCamera)
Workspace:GetAttributeChangedSignal("TestPhoneSize"):Connect(refreshScale)
Layout.OnViewport(refreshScale) -- (the screen probe's size too)
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	watchCamera(Workspace.CurrentCamera)
	refreshScale()
end)
refreshScale()

function Kit.Scale(): number return currentScale end
function Kit.OnScale(fn) table.insert(scaleListeners, fn); task.spawn(fn, currentScale) end

-- (9 Dec, owner: "we should scale ui's depending on the resolution" + "dont make the mistake of a square button becoming
-- rectangle ...") Kit.FitPopup: an older popup built in raw screen px (the same 380 px card on a phone and on a PC) gets ONE
-- uniform UIScale: the HUD's screen scale with PC 1920x1080 = its current size, never under minScale (readable on a phone),
-- and never bigger than fits the screen (92% of its width / height). Uniform, so nothing in it changes shape.
Kit.PopupRef = 1 / Kit.OldPc1080 -- (10 Dec: a fixed number, so the popups keep their size on the owner's PC and scale with the rest everywhere)
function Kit.FitPopup(frame: GuiObject, minScale: number?): UIScale
	local fit = Instance.new("UIScale")
	fit.Name = "ScreenFit"
	fit.Parent = frame
	local floor = minScale or 0.75
	local function update()
		local screen = Layout.Screen()
		local blow = 1
		local phone = testPhone()
		if phone then
			blow = math.min(screen.X / phone.X, screen.Y / phone.Y)
			screen = phone * blow
		end
		local s = math.max(currentScale * Kit.PopupRef, floor * blow)
		local own = frame.AbsoluteSize / math.max(fit.Scale, 0.01) -- (its size before this scale)
		if own.X > 1 and own.Y > 1 then
			s = math.min(s, screen.X * 0.92 / own.X, screen.Y * 0.92 / own.Y)
		end
		if math.abs(s - fit.Scale) > 0.002 then fit.Scale = s end
	end
	table.insert(scaleListeners, function() Layout.Dirty(update) end)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(update) end)
	Layout.Dirty(update)
	return fit
end

-- Under Roblox's top bar (owner, 14 Oct: TopbarPlus icons sit on it; everything under it starts at TopbarInset.Max.Y + 8).
-- AbsolutePosition is measured from under the GUI inset, so the object's screen y is AbsolutePosition.Y + the inset.
-- A frame placed straight in its ScreenGui (every Kit.Root) is NOT measured: its screen y comes from the gui's insets
-- (owner, 15 Oct: right after a gui is made its AbsolutePosition still reads 0, so on phones the right cards were placed
-- at 8 px and sat over the top bar until something else re-measured them).
Kit.TopbarGap = 8
-- (10 Dec, owner: Winter Arc's JOIN GROUP "the entire time ... at the middle top under topbar") while the JOIN GROUP button
-- shows (JoinGroupClient, non-members), it owns a strip right under Roblox's top bar at the top centre: every gui of
-- the top-centre lane starts TopReserve mockup px lower (UnderTopbar adds it for these guis; Blizzard / MegaLift add
-- Kit.TopReservePx() to their own y). Side columns (SideMenu, RightColumn ...) don't move.
Kit.TopReserve = 0
Kit.TopLaneGuis = { Notifications = true, MachineHud = true, PumpShopAfford = true, CourtHud = true, CourtQueue = true,
	ProfileChallenge = true, PosingRound = true, PosingJudges = true, ArmWrestle = true }
function Kit.TopReservePx(): number return Kit.TopReserve * currentScale end
function Kit.SetTopReserve(px: number)
	if px == Kit.TopReserve then return end
	Kit.TopReserve = px
	for _, fn in ipairs(scaleListeners) do task.spawn(fn, currentScale) end -- re-runs every Kit.OnTopbar layout
end
function Kit.UnderTopbar(guiObject: GuiObject, gap: number?): number
	local inset = GuiService:GetGuiInset()
	local screenGui = guiObject:FindFirstAncestorOfClass("ScreenGui")
	local screenY
	if screenGui and guiObject.Parent == screenGui then
		-- (only CoreUISafeInsets starts under the top bar; DeviceSafeInsets / None start at the top of the screen)
		screenY = (if screenGui.ScreenInsets == Enum.ScreenInsets.CoreUISafeInsets then inset.Y else 0) + guiObject.Position.Y.Offset
	else
		screenY = guiObject.AbsolutePosition.Y + inset.Y
	end
	local reserve = if screenGui and Kit.TopLaneGuis[screenGui.Name] then Kit.TopReserve else 0
	return math.max(0, (GuiService.TopbarInset.Max.Y + (gap or Kit.TopbarGap) - screenY) / currentScale) + reserve
end
function Kit.OnTopbar(fn)
	-- (12 Nov) the layout step, not chained task.defers (they hit "Maximum re-entrancy depth (80) exceeded calling task.defer")
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function() Layout.Dirty(fn) end)
	table.insert(scaleListeners, function() Layout.Dirty(fn) end)
	Layout.Dirty(fn)
end
Kit.Layout = Layout

-- A frame that fills the screen gui, measured in mockup px (so 844 wide on the mockup phone).
function Kit.Root(screenGui: Instance, name: string?): Frame
	local root = New("Frame", { Name = name or "Root", BackgroundTransparency = 1, Parent = screenGui })
	local scale = New("UIScale", { Parent = root })
	Kit.OnScale(function(s)
		scale.Scale = s
		if currentPhone then
			local units = Kit.ScaleFor(currentPhone)
			root.Size = UDim2.fromOffset(currentPhone.X / units, currentPhone.Y / units)
		else
			root.Size = UDim2.fromScale(1 / s, 1 / s)
		end
	end)
	return root
end

------------------------------------------------------------------------
-- Text
------------------------------------------------------------------------
local FONTS = {
	-- (owner, 5 Nov: FONTS THROUGH THE UI KIT) Title / Label / Chunky = Display, Body / Strong = Text, Number = Number
	-- (the cartoon LuckiestGuy is gone; "Chunky" stays a key: Display with a thin dark outline)
	Title = "SemiBold", Number = "Number", Body = "Regular", Strong = "Strong", Label = "Chunky", Chunky = "Chunky", Text = "Text",
	Display = "SemiBold",
}
-- (owner, 5 Nov) no dim grey text: a grey darker than Theme.TextColor.Secondary becomes Secondary (dark ink on gold and
-- coloured text are left alone)
local function readable(color: Color3?): Color3?
	if typeof(color) ~= "Color3" then return color end
	local hi, lo = math.max(color.R, color.G, color.B), math.min(color.R, color.G, color.B)
	local grey = hi - lo < 0.09
	if grey and hi > 0.3 and hi < 0.8 then return Theme.TextColor.Secondary end
	return color
end
Kit.Readable = readable
-- props.Font: Title / Number / Label (the heavy italic display font with a soft dark outline; Label is small and gray),
-- Body (Montserrat Medium), Strong (Montserrat Bold). props.TextSize: mockup px. props.Upper = true makes it UPPERCASE.
function Kit.Text(props)
	local kind = props.Font or "Body"
	-- (prompt 40, the 2-font rule) small "Title" text (tile names, labels, DAY 1, card titles: 16 px and under) is chunky;
	-- the big screen titles and headers stay the italic font
	if kind == "Title" and type(props.TextSize) == "number" and props.TextSize <= 16 and not props.KeepItalic then kind = "Chunky" end
	props.KeepItalic = nil
	props.Font = FONTS[kind] or kind
	if kind == "Label" then
		props.TextColor3 = props.TextColor3 or Colors.Muted
		props.TextSize = props.TextSize or Theme.TextSize.Label
	end
	-- (5 Nov) a role size by name (Theme.FontSize: Title / Tab / Label / Body / Small / BigNumber)
	if type(props.TextSize) == "string" and Theme.FontSize[props.TextSize] then props.TextSize = Theme.FontSize[props.TextSize] end
	props.TextSize = props.TextSize or Theme.FontSize.Small
	props.TextColor3 = readable(props.TextColor3)
	return Theme.Text(props)
end
-- (owner, 5 Nov) THE KIT TEXT HELPERS: a window passes the words, its box and (if it must) a role size / Theme colour;
-- font, size and colour come from Theme.
--   Kit.Title  Display, all caps (titles, tabs, names, labels)    default size Theme.FontSize.Label
--   Kit.Label  Display, all caps, Secondary colour (small labels) default Theme.FontSize.Small
--   Kit.Body   Text (descriptions), Secondary colour             default Theme.FontSize.Body
--   Kit.Number Number, right-aligned (values, %, x1.32, prices, timers) default Theme.FontSize.Body
function Kit.Title(props)
	props.Font = "Title"
	props.KeepItalic = true
	if props.Upper == nil then props.Upper = true end
	props.TextSize = props.TextSize or "Label"
	return Kit.Text(props)
end
function Kit.Label(props)
	props.Font = "Title"
	props.KeepItalic = true
	if props.Upper == nil then props.Upper = true end
	props.TextSize = props.TextSize or "Small"
	props.TextColor3 = props.TextColor3 or Theme.TextColor.Secondary
	return Kit.Text(props)
end
function Kit.Body(props)
	props.Font = "Body"
	props.TextSize = props.TextSize or "Body"
	props.TextColor3 = props.TextColor3 or Theme.TextColor.Secondary
	return Kit.Text(props)
end
function Kit.Number(props)
	props.Font = "Number"
	props.TextSize = props.TextSize or "Body"
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Right
	return Kit.Text(props)
end

-- Fits a label in its box (owner, 14 Oct: no text runs out of its card). Sizes are mockup px (phone scale), so the fit is
-- the same on every screen (the window's UIScale scales it all together). The text gets the largest size from maxSize
-- down to minSize (default 10) that fits: lines = 2+ wraps from the start (how-to-unlock text); lines = 1 (names) stays
-- on one line, and only a name that doesn't fit at minSize wraps onto two lines (when the box is tall enough); "..." only
-- as a last resort. Measured with TextService (TextScaled is not used: it ignored the room and fell to the minimum).
-- The box sets the room: the card's width minus 8 px each side.
local TextService = game:GetService("TextService")
local measured = {} -- [text|font|size|width] = Vector2
-- (owner, 4 Nov, phone screenshot) Roblox's Text Size setting (GuiService.PreferredTextSize) makes TextService measure text
-- bigger too. TextSizeGuard holds every label at its own TextSize on such phones, so Fit measures at the real (designed)
-- size: the measured bounds are divided by that factor (1 at the default Medium).
local textFactor, factorFor = 1, nil
local function preferredFactor(font: Font): number
	local ok, pref = pcall(function() return GuiService.PreferredTextSize end)
	if not ok or pref == Enum.PreferredTextSize.Medium then return 1 end
	if factorFor == pref then return textFactor end
	local params = Instance.new("GetTextBoundsParams")
	params.Text, params.Font, params.Size, params.Width = "M", font, 20, 1e5
	local okB, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
	if not okB then return 1 end
	textFactor, factorFor = math.max(1, bounds.Y / 20), pref
	table.clear(measured)
	return textFactor
end
function Kit.TextFactor(): number return textFactor end
local function measure(text: string, font: Font, size: number, width: number): Vector2
	local factor = preferredFactor(font)
	local key = text .. "|" .. font.Family .. font.Weight.Name .. font.Style.Name .. "|" .. size .. "|" .. math.floor(width)
	local hit = measured[key]
	if hit then return hit end
	local params = Instance.new("GetTextBoundsParams")
	-- (the box width is in real px; scaled text wraps at width x factor)
	params.Text, params.Font, params.Size, params.Width = text, font, size, math.min(width * factor, 1e5)
	local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
	local result = if ok then bounds / factor else Vector2.new(math.huge, math.huge)
	measured[key] = result
	return result
end
-- the box in mockup px: its absolute size divided by every UIScale above it
local function mockupBox(label: GuiObject): Vector2
	local scale = 1
	local node = label.Parent
	while node and node ~= game do
		local s = node:FindFirstChildOfClass("UIScale")
		if s then scale *= s.Scale end
		node = node.Parent
	end
	return label.AbsoluteSize / math.max(scale, 0.01)
end
-- (12 Nov) the labels Kit.Fit / the fit fallback look after, refit together when the screen size changes (debounced)
local fitLabels = setmetatable({}, { __mode = "k" }) -- [label] = its latest fit
local fallbackLabels = setmetatable({}, { __mode = "k" }) -- [label] = its fallback check
local function refitAll()
	for label, fn in pairs(fitLabels) do if label.Parent then fn() end end
	for label, fn in pairs(fallbackLabels) do if label.Parent then fn() end end
end
Layout.OnViewport(function()
	-- (v12t: at once, then again a beat later when the windows' own viewport re-layout has written their boxes)
	refitAll()
	task.delay(0.1, refitAll)
end)
-- (v12t, owner 8 Dec: "if the text dont fit rn, it goes to the unfitted text for like 300 millisecond") a label is never
-- seen unfitted: until its first fit its words (and their outline) are hidden; shown again only if nothing else changed them
local function fitHide(label: TextLabel)
	if label:GetAttribute("FitHid") then return end
	label:SetAttribute("FitHid", true)
	label:SetAttribute("FitT", label.TextTransparency)
	label.TextTransparency = 1
	for _, s in ipairs(label:GetChildren()) do
		if s:IsA("UIStroke") then s:SetAttribute("FitT", s.Transparency) s.Transparency = 1 end
	end
end
local function fitShow(label: TextLabel)
	if not label:GetAttribute("FitHid") then return end
	label:SetAttribute("FitHid", nil)
	if label.TextTransparency == 1 then label.TextTransparency = label:GetAttribute("FitT") or 0 end
	label:SetAttribute("FitT", nil)
	for _, s in ipairs(label:GetChildren()) do
		if s:IsA("UIStroke") and s:GetAttribute("FitT") ~= nil then
			if s.Transparency == 1 then s.Transparency = s:GetAttribute("FitT") end
			s:SetAttribute("FitT", nil)
		end
	end
end
function Kit.Fit(label: TextLabel, maxSize: number, minSize: number?, lines: number?): TextLabel
	-- (owner, 5 Nov) try at least the 13 px minimum; shrink (the fallback) never below Theme.FitMinTextSize (11)
	-- (label attribute AllowSmall: the listed exceptions, e.g. the side menu's tile words under their icons)
	local small = label:GetAttribute("AllowSmall") == true
	if not small then maxSize = math.max(maxSize, Theme.MinTextSize) end
	-- (18 Dec, gui-modern group 3 r3) inside a Kit.Modal window: start at Kit.WindowMinText at least (it still shrinks to fit)
	local holder = label:FindFirstAncestorWhichIsA("ScreenGui")
	if not small and holder and holder:GetAttribute("KitWindow") == true then maxSize = math.max(maxSize, Kit.WindowMinText) end
	local low = math.min(if small then (minSize or 10) else math.max(minSize or 10, Theme.FitMinTextSize), maxSize)
	local sizeLimit = label:FindFirstChildOfClass("UITextSizeConstraint")
	if sizeLimit then sizeLimit:Destroy() end -- (Kit.Fit does the fitting itself)
	local multi = (lines or 1) > 1
	label.TextScaled = false
	label.TextWrapped = multi
	label.TextTruncate = Enum.TextTruncate.AtEnd
	-- (v12t) a refit (Store refresh on every coin tick, a tab switch, a resize) keeps the fitted size (it only ever shrinks at
	-- once) instead of jumping back to full size for a frame: that was the flicker on "2X EXP". Only the first fit starts big,
	-- hidden.
	if label:GetAttribute("FitDone") then
		if label.TextSize > maxSize then label.TextSize = maxSize end
	else
		label.TextSize = maxSize
		if label.Text ~= "" then fitHide(label) end
	end
	local token = 0
	local tries = 0
	local fit
	-- (12 Nov) runs in the layout step: measured there, written there, once per frame at most
	local function step()
		token += 1
		local mine = token
		do
			if not label.Parent then
				tries += 1
				if tries <= 20 then task.delay(0.25, fit) else fitShow(label) end
				return
			end
			local box = mockupBox(label) - Vector2.new(2, 0) -- (2 px for the italic overhang and the outline)
			if label.Text == "" then return end
			if box.X < 1 then
				-- (not laid out yet: look again a little later, a few times; no size listener; hidden meanwhile)
				tries += 1
				if tries <= 20 then task.delay(0.25, fit) else fitShow(label) end
				return
			end
			tries = 0
			local text = label.ContentText
			local font = label.FontFace
			local pick, wrap = low, multi
			local found = false
			if not multi then
				for size = maxSize, low, -1 do
					if measure(text, font, size, 1e5).X <= box.X then pick, wrap, found = size, false, true break end
				end
			end
			if not found then
				for size = maxSize, low, -1 do
					local b = measure(text, font, size, box.X)
					if b.Y <= box.Y + 0.5 and b.X <= box.X + 0.5 then pick, wrap, found = size, true, true break end
				end
			end
			if mine ~= token then return end -- (a newer fit is on its way)
			if label.TextWrapped ~= wrap then label.TextWrapped = wrap end
			Layout.Set(label, "TextSize", pick)
			local outline = label:FindFirstChild("TextStroke")
			if outline and Theme.StrokeFor then Layout.Set(outline, "Thickness", Theme.StrokeFor(pick)) end
			label:SetAttribute("FitDone", true)
			fitShow(label)
		end
	end
	fit = function() Layout.Dirty(step) end
	fitLabels[label] = fit
	if not label:GetAttribute("FitWatch") then
		label:SetAttribute("FitWatch", true)
		-- (12 Nov: NO AbsoluteSize listener any more: it re-entered with every layout change. Refit when the words change
		-- and when the screen size changes: Kit's one viewport listener below.)
		label:GetPropertyChangedSignal("Text"):Connect(function()
			local latest = fitLabels[label]
			-- (v12t: words that arrive before the first fit stay hidden until it lands)
			if latest and not label:GetAttribute("FitDone") and label.Text ~= "" then fitHide(label) end
			if latest then latest() end
		end)
	end
	fit()
	return label
end

function Kit.Coin(size: number, props: { [string]: any }?)
	local icon = Pieces.Icon(IconArt.coin, nil, { Size = UDim2.fromOffset(size, size) })
	icon:SetAttribute("KeepColor", true)
	for k, v in pairs(props or {}) do (icon :: any)[k] = v end
	return icon
end

------------------------------------------------------------------------
-- Buttons
------------------------------------------------------------------------
-- opts: icon = icon name (or "coin"), textSize, iconColor, height (default 36), width (default auto), upper (default true)
function Kit.Button(style: string, text: string, props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	local height = opts.height or 36
	props.Size = props.Size or UDim2.fromOffset(opts.width or 0, height)
	if not opts.width and not (props :: any).AutomaticSize then (props :: any).AutomaticSize = Enum.AutomaticSize.X end
	local lip = math.floor(height * Theme.LipHeight)
	local button = Theme.Button(style, props, {
		New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, lip) }),
		Theme.List(Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
	})
	-- (16 Dec, owner: "the text is bugged") opts.minWidth: at least that wide, wider when the words need it
	-- ("GO TO OVERHEAD TRICEP EXTENSION" is 253 px of words), so long words never run past the slab
	local textSize = opts.textSize or math.floor(height * 0.46)
	if opts.icon then
		local iconSize = math.floor(textSize * 1.05)
		local icon
		if opts.icon == "coin" then
			icon = Kit.Coin(iconSize)
		else
			icon = Pieces.Icon(opts.icon, opts.iconColor or Colors.Text, { Size = UDim2.fromOffset(iconSize, iconSize) })
			if opts.iconColor then icon:SetAttribute("KeepColor", true) end
		end
		icon.LayoutOrder = 1
		icon.Parent = button
	end
	local label = Kit.Text({ Name = "Label", LayoutOrder = 2, Text = text, Font = "Title", TextSize = textSize, KeepItalic = opts.tab, -- (tabs stay italic)
		Upper = opts.upper ~= false and true or false,
		Size = UDim2.fromOffset(0, height - lip), AutomaticSize = Enum.AutomaticSize.X, Parent = button })
	-- (prompt 40) tabs keep the italic font; every other button gets the chunky one (Theme.SetButtonStyle)
	if opts.tab then button:SetAttribute("TabButton", true) end
	if opts.minWidth then
		-- (the button's own 12 + 12 side padding comes on top of the min; the words keep 12 px of the slab each side)
		New("UISizeConstraint", { Name = "MinWidth", MinSize = Vector2.new(opts.minWidth - 24, 0), Parent = button })
		New("UIPadding", { Name = "Breath", PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = label })
	end
	Theme.SetButtonStyle(button, style)
	-- (30 Nov, UI designers' recipe) white button words carry a thick dark stroke
	if not opts.tab and not button:GetAttribute("FinishKind") and (style == "Red" or style == "Go" or style == "Quiet" or style == "Primary" or style == "Main") then
		local outline = label:FindFirstChild("TextStroke")
		if outline and outline:IsA("UIStroke") then
			-- (14 Dec, calm pass after the v3767 HUD: a thin dark edge like the HUD's GO button; was textSize * 0.13 at full ink)
			outline.Thickness = math.max(1, textSize * 0.07)
			outline.Color = Color3.fromHex("#0F0F11")
			outline.Transparency = 0.15
		end
	end
	return button, label
end

-- (owner, 4 Nov: "HOLD TO CONFIRM (~1 s, a fill ring), never a single tap") makes a Kit.Button hold-to-confirm: press and
-- hold for `seconds`: a light fill sweeps across the button and a ring just outside it draws round; letting go early
-- empties both; a full hold calls onDone once (Reset() to arm it again). A tap does nothing. Mouse, touch, gamepad A.
-- The layers sit in the button's Depth folder (Theme.FitLayers fits them to its real edges, under its words).
-- Returns api { SetEnabled(on), Reset() }.
function Kit.HoldButton(button: GuiButton, seconds: number, onDone: () -> (), opts: { [string]: any }?)
	opts = opts or {}
	local color = opts.color or Color3.new(1, 1, 1)
	local depth = button:FindFirstChild("Depth") or New("Folder", { Name = "Depth", Parent = button })
	local corner = opts.corner or 10
	local clip = New("CanvasGroup", { Name = "HoldFill", BackgroundTransparency = 1, GroupTransparency = 0.5, ZIndex = button.ZIndex, Parent = depth },
		{ New("UICorner", { CornerRadius = UDim.new(0, corner) }) })
	local fill = New("Frame", { Name = "Fill", BackgroundColor3 = color, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = clip })
	local ring = New("Frame", { Name = "HoldRing", BackgroundTransparency = 1, ZIndex = button.ZIndex, Parent = depth },
		{ New("UICorner", { CornerRadius = UDim.new(0, corner + 4) }) })
	local ringStroke = New("UIStroke", { Color = color, Thickness = 3, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
	local sweep = New("UIGradient", { Parent = ringStroke })
	ring:SetAttribute("FitExtra", 8)
	clip:SetAttribute("FitExtra", 0)
	Theme.FitLayers(button)
	local function refitLayers() Theme.FitLayers(button) end
	button:GetPropertyChangedSignal("Size"):Connect(function() Layout.Dirty(refitLayers) end)
	-- (the button's own content back on top of the new layers)
	for _, child in ipairs(button:GetChildren()) do
		if child:IsA("GuiObject") then
			child.Parent = nil
			child.Parent = button
		end
	end
	local function show(p: number)
		fill.Size = UDim2.fromScale(p, 1)
		ringStroke.Transparency = if p > 0 then 0 else 1
		local a = math.clamp(p, 0.002, 0.997)
		sweep.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(a, 0),
			NumberSequenceKeypoint.new(a + 0.002, 1), NumberSequenceKeypoint.new(1, 1) })
	end
	show(0)
	local RunService = game:GetService("RunService")
	local enabled, fired, progress, conn = true, false, 0, nil
	local function stop()
		if conn then conn:Disconnect() conn = nil end
		if not fired then
			progress = 0
			show(0)
		end
	end
	local function start()
		if not enabled or fired or conn then return end
		progress = 0
		conn = RunService.RenderStepped:Connect(function(dt)
			progress = math.min(progress + dt / math.max(seconds, 0.1), 1)
			show(progress)
			if progress >= 1 then
				fired = true
				stop()
				task.spawn(onDone)
			end
		end)
	end
	local function isPress(input: InputObject): boolean
		local t = input.UserInputType
		return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA
	end
	button.InputBegan:Connect(function(input) if isPress(input) then start() end end)
	button.InputEnded:Connect(function(input) if isPress(input) then stop() end end)
	button.MouseLeave:Connect(stop)
	local api = {}
	function api.SetEnabled(on: boolean)
		enabled = on
		if not on then stop() end
	end
	function api.Reset()
		fired = false
		stop()
	end
	return api
end

-- Sets a Kit.Button's text and style together (e.g. BUY -> OWNED).
local slabSet12 = setmetatable({}, { __mode = "k" }) -- (v12u) Kit.Slab -> its setText
local SLAB12_OF = { Go = "Green", Gold = "Gold", Disabled = "Grey", Quiet = "Grey", Red = "Red", Blue = "Blue", Green = "Green", Grey = "Grey" }
function Kit.SetButton(button, style: string?, text: string?)
	-- (v12u, founder: one Buy per window, in the v3 look) a flat slab / gift tile in a kit button's place: the same call
	local set12 = slabSet12[button]
	if set12 then
		if style then Kit.SetSlabStyle(button, SLAB12_OF[style] or "Green") end
		if text then
			local n = tonumber((string.gsub(text, ",", "")))
			if n then set12("Buy", n) else set12(text, nil) end
		end
		return
	end
	if button:GetAttribute("Gift12") then
		local w = button:FindFirstChild("Text")
		if text and w then w.Text = text end
		return
	end
	if style then Theme.SetButtonStyle(button, style) end
	local label = button:FindFirstChild("Label")
	if text and label then label.Text = text end
end

-- The X (top-right of a panel): a quiet dark square with a white X.
function Kit.CloseButton(props: { [string]: any }?)
	props = props or {}
	props.Name = props.Name or "Close"
	-- (30 Nov, store r4: "the close button still has excessive chrome") one navy face, one border, a white X; 42 units so
	-- it is a 44 px target on a phone
	props.Size = props.Size or UDim2.fromOffset(42, 42)
	-- (owner, 30 Nov: the flat one looked like a placeholder) the kit's chunky red button with a white X
	local button = Theme.Button("Red", props, {})
	local x = Pieces.Icon("x", Colors.Text, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.66, 0.66), Parent = button }) -- (3 Dec, owner: "x ... almost invisible": 0.48 -> 0.66)
	x:SetAttribute("KeepColor", true)
	return button
end

------------------------------------------------------------------------
-- Small pieces
------------------------------------------------------------------------
-- A dark round pill with an icon and a value (top bar: coins, height, level). icon: an icon name, "coin", or nil.
function Kit.Chip(icon: string?, text: string, props: { [string]: any }?)
	props = props or {}
	props.Size = props.Size or UDim2.fromOffset(0, Theme.PillHeight)
	if not props.AutomaticSize then props.AutomaticSize = Enum.AutomaticSize.X end
	props.Piece = "pill"
	local chip = Theme.Panel(props, {
		New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }),
		Theme.List(Horizontal, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
	})
	local h = props.Size.Y.Offset
	if icon == "coin" then
		Kit.Coin(math.floor(h * 0.6), { LayoutOrder = 1, Parent = chip })
	elseif icon and IconArt[icon] then
		Pieces.Icon(IconArt[icon], nil, { LayoutOrder = 1, Size = UDim2.fromOffset(math.floor(h * 0.72), math.floor(h * 0.72)), Parent = chip })
	elseif icon then
		Pieces.Icon(icon, Colors.Text, { LayoutOrder = 1, Size = UDim2.fromOffset(math.floor(h * 0.52), math.floor(h * 0.52)), Parent = chip })
	end
	Kit.Text({ Name = "Value", LayoutOrder = 2, Text = text, Font = "Number", TextSize = math.floor(h * 0.46),
		Size = UDim2.fromOffset(0, h), AutomaticSize = Enum.AutomaticSize.X, Parent = chip })
	return chip
end

-- (7 Dec, owner: "this type of look isnt good, the progress bar have like an another bar that is transparent white on top.
-- study how to make good progress bars" -> GYM ARC/2026-12-07 GYM ARC - Progress bar study.md) THE progress bar, every bar in
-- the game. Looks (Brawl Stars / Clash / PS99 / TDS): a dark INSET track (shadow at its top, a faint lit lip at its bottom),
-- a two-tone fill in its OWN colour (a lighter band on the top ~40% with a crisp edge, the body, a darker lip on the bottom
-- ~14%), fully round ends that stay a pill even near 0%, near-black outline, numbers white with a thick dark stroke.
-- NEVER a see-through white slab over the fill. Motion: the fill eases to a new value (0.3 s Quad Out), a narrow shine
-- sweeps the fill once when it gains, and once more when it fills up. Reduced motion: no tween, no sweep.
-- Kit.Metal(color) is the fill's gradient (kept for callers that recolour a fill's "Gloss"); Kit.PaintFill / PaintTrack
-- put the same look on a hand-built bar.
local BarTweenService = game:GetService("TweenService")
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
function Kit.Metal(color: Color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(WHITE, 0.3)),
		ColorSequenceKeypoint.new(0.4, color:Lerp(WHITE, 0.2)),
		ColorSequenceKeypoint.new(0.43, color),
		ColorSequenceKeypoint.new(0.83, color:Lerp(BLACK, 0.06)),
		ColorSequenceKeypoint.new(0.86, color:Lerp(BLACK, 0.3)),
		ColorSequenceKeypoint.new(1, color:Lerp(BLACK, 0.34)),
	})
end
Kit.TrackSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#040405")),
	ColorSequenceKeypoint.new(0.4, Color3.fromHex("#0E0E11")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#22222A")),
})
-- a bar track: near-black, an inner shadow at its top and a faint lit bottom lip (UIGradient over a white background)
function Kit.PaintTrack(track: GuiObject)
	track.BackgroundColor3 = WHITE
	track.BackgroundTransparency = 0
	local g = track:FindFirstChild("Shade")
	if not (g and g:IsA("UIGradient")) then g = New("UIGradient", { Name = "Shade", Rotation = 90, Parent = track }) end
	g.Color = Kit.TrackSequence
	return track
end
-- a bar fill in `color`: the two-tone in-hue gradient ("Gloss"), round ends, no white overlay
function Kit.PaintFill(fill: GuiObject, color: Color3)
	fill.BackgroundColor3 = WHITE
	fill.BorderSizePixel = 0
	for _, child in ipairs(fill:GetChildren()) do
		if child:IsA("UIGradient") and child.Name ~= "Gloss" and child.Name ~= "Sweep" then child:Destroy() end
		if child.Name == "Highlight" then child:Destroy() end
	end
	local g = fill:FindFirstChild("Gloss")
	if not (g and g:IsA("UIGradient")) then g = New("UIGradient", { Name = "Gloss", Rotation = 90, Parent = fill }) end
	g.Color = Kit.Metal(color)
	if not fill:FindFirstChildOfClass("UICorner") then New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill }) end
	return fill
end
local SWEEP = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.45),
	NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) })
function Kit.Bar(color: Color3, props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	props.Size = props.Size or UDim2.new(1, 0, 0, 14)
	local track = New("Frame", props, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Name = "Border", Color = Colors.Outline, Thickness = opts.outline or 2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIPadding", { Name = "Inset", PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }),
	})
	track.BackgroundColor3 = WHITE
	New("UIGradient", { Name = "Shade", Rotation = 90, Color = Kit.TrackSequence, Parent = track })
	local fill = New("Frame", { Name = "Fill", BackgroundColor3 = WHITE, Size = UDim2.fromScale(0, 1), Parent = track }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIGradient", { Name = "Gloss", Rotation = 90, Color = Kit.Metal(color) }),
	})
	-- the shine that sweeps the fill on a gain (hidden otherwise)
	local shine = New("Frame", { Name = "GainShine", BackgroundColor3 = WHITE, Size = UDim2.fromScale(1, 1), Visible = false,
		ZIndex = fill.ZIndex, Parent = fill }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIGradient", { Name = "Sweep", Rotation = 20, Offset = Vector2.new(-1, 0), Transparency = SWEEP }),
	})
	local label
	if opts.text then
		local textSize = opts.textSize or math.max(10, math.floor(props.Size.Y.Offset * 0.72))
		label = Kit.Text({ Name = "Text", Text = "", Font = "Number", TextSize = textSize, TextColor3 = WHITE,
			Size = UDim2.fromScale(1, 1), ZIndex = (track.ZIndex or 1) + 2, Parent = track })
		local stroke = label:FindFirstChild("TextStroke")
		if stroke and stroke:IsA("UIStroke") then
			stroke.Color = Color3.fromHex("#0F0F11")
			stroke.Thickness = math.max(stroke.Thickness, 1.5, textSize * 0.14)
			stroke.Transparency = 0
		end
	end
	-- the fill never gets thinner than it is tall, so its round ends stay a pill near 0%
	local inner = math.max(0, (props.Size.Y.Offset or 0) - 4)
	local function sizeFor(f: number): UDim2
		return UDim2.new(f, if f < 1 then math.floor(inner * (1 - f) + 0.5) else 0, 1, 0)
	end
	local current, sizeTween, sweepTween, lastSweep = -1, nil, nil, 0
	local function sweep()
		if os.clock() - lastSweep < 0.5 then return end
		lastSweep = os.clock()
		if sweepTween then sweepTween:Cancel() end
		local g = shine.Sweep
		g.Offset = Vector2.new(-1, 0)
		shine.Visible = true
		sweepTween = BarTweenService:Create(g, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Offset = Vector2.new(1, 0) })
		sweepTween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed then shine.Visible = false end
		end)
		sweepTween:Play()
	end
	local function set(f: number, text: string?)
		f = math.clamp(f, 0, 1)
		if label and text then label.Text = text end
		if f == current then return end
		local before = current
		current = f
		fill.Visible = f > 0
		if sizeTween then sizeTween:Cancel() sizeTween = nil end
		local moving = before >= 0 and math.abs(f - before) >= 0.02 and track.AbsoluteSize.X > 0 and not Theme.ReducedMotion()
		if moving then
			sizeTween = BarTweenService:Create(fill, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = sizeFor(f) })
			sizeTween:Play()
			if f > before then sweep() end
		else
			fill.Size = sizeFor(f)
		end
		track:SetAttribute("Full", f >= 1)
	end
	set(0)
	return track, set, fill
end

-- Paints a label with the gold gradient (hero names, rewards, big numbers). Its outline goes so the gold stays clean.
function Kit.GoldText(label: TextLabel)
	local fill = label:FindFirstChild("TitleFill")
	if fill then fill:Destroy() end
	local gradient = label:FindFirstChild("Gold") or New("UIGradient", { Name = "Gold", Rotation = 90, Parent = label })
	gradient.Color = Theme.GoldSequence
	label.TextColor3 = Color3.new(1, 1, 1)
	local outline = label:FindFirstChild("TextStroke")
	if outline then outline.Transparency = 0.7 end
	return label
end

-- A small dark price pill (near black, a thin inner highlight): "R$ 249" or a coin + "600". icon: "coin" or nil.
function Kit.PricePill(text: string, props: { [string]: any }?, icon: string?)
	props = props or {}
	local h = props.Size and props.Size.Y.Offset or 26
	props.Size = props.Size or UDim2.fromOffset(0, h)
	if not props.AutomaticSize then props.AutomaticSize = Enum.AutomaticSize.X end
	props.Piece = "well"
	local pill = Theme.Panel(props, {
		New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
		Theme.List(Horizontal, 5, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
	})
	local corner = pill:FindFirstChildOfClass("UICorner")
	if corner then corner.CornerRadius = UDim.new(0, 8) end
	local line = New("Frame", { Name = "Highlight", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88,
		Position = UDim2.fromOffset(6, 1), Size = UDim2.new(1, -12, 0, 1), Parent = New("Folder", { Name = "Depth", Parent = pill }) })
	line.ZIndex = pill.ZIndex
	if icon == "coin" then Kit.Coin(math.floor(h * 0.7), { LayoutOrder = 1, Parent = pill }) end
	local label = Kit.Text({ Name = "Price", LayoutOrder = 2, Text = text, Font = "Number", TextSize = math.floor(h * 0.76), -- (30 Nov: prices bigger in their pill, was 0.66)
		Size = UDim2.fromOffset(0, h), AutomaticSize = Enum.AutomaticSize.X, Parent = pill })
	return pill, label
end

local function tint(color: Color3, amount: number?)
	return color:Lerp(Colors.Panel, amount or 0.75)
end
Kit.Tint = tint

-- (7 Dec, owner on the "5 LB" plate pill: "the text and font is good but the frame isnt", and on the "x7" count: "this type
-- of look is a placeholder look too") Kit.Badge finishes a small rounded frame (tag, count, weight pill, chip) the way the
-- approved Coach Dex rarity tag is made: its colour lit at the top and falling to a darker bottom lip (a grey multiply
-- gradient, so a caller can still recolour BackgroundColor3), a thick dark kit edge, and the painted gloss rim
-- (Theme.Overlay "gloss"). Call it BEFORE adding the frame's words so they stay on top. Returns the frame.
local BADGE_SHADE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.45, Color3.fromRGB(246, 246, 246)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(232, 232, 232)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(226, 226, 226)),
	ColorSequenceKeypoint.new(0.86, Color3.fromRGB(178, 178, 178)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 165, 165)),
})
-- (v11 lime) (7 Dec, owner on the "1 READY!" pill: "should be more bright lime green and less rounded corners") every GREEN
-- badge / pill / rarity tag is bright lime (#8CFF3A top -> #3FCF1A, a short darker lip), a dark green edge and small 6 px
-- corners (a full pill becomes a plate). White stroked words stay.
local LIME_SHADE = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#8CFF3A")), ColorSequenceKeypoint.new(0.5, Color3.fromHex("#6FEA2C")),
	ColorSequenceKeypoint.new(0.8, Color3.fromHex("#3FCF1A")), ColorSequenceKeypoint.new(0.84, Color3.fromHex("#2C9E10")), ColorSequenceKeypoint.new(1, Color3.fromHex("#278C0E")) })
local LIME_EDGE = Color3.fromHex("#0E3A07")
function Kit.IsLime(color: Color3?): boolean
	if not color then return false end
	local h, s, v = color:ToHSV()
	return h >= 0.2 and h <= 0.47 and s > 0.35 and v > 0.35
end
function Kit.Lime(frame: GuiObject)
	local corner = frame:FindFirstChildOfClass("UICorner")
	if corner and corner.CornerRadius.Scale >= 0.5 then corner.CornerRadius = UDim.new(0, 6) end
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	local shade = frame:FindFirstChild("BadgeShade")
	if shade and shade:IsA("UIGradient") then shade.Color = LIME_SHADE end
	local edge = frame:FindFirstChild("Edge")
	if edge and edge:IsA("UIStroke") then edge.Color = LIME_EDGE end
	frame:SetAttribute("Lime", true)
	return frame
end
function Kit.Badge(frame: GuiObject, color: Color3?, opts: { [string]: any }?)
	opts = opts or {}
	if Kit.IsLime(color) then
		local corner = frame:FindFirstChildOfClass("UICorner")
		if corner and corner.CornerRadius.Scale >= 0.5 then corner.CornerRadius = UDim.new(0, 6) end
	end
	if color then frame.BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.14) end
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0
	frame:SetAttribute("Glass", false)
	local shade = frame:FindFirstChild("BadgeShade")
	if not (shade and shade:IsA("UIGradient")) then
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("UIGradient") then child:Destroy() end
		end
		shade = New("UIGradient", { Name = "BadgeShade", Rotation = 90, Parent = frame })
	end
	shade.Color = BADGE_SHADE
	local h = frame.Size.Y.Offset
	local thick = opts.edge or (if h > 0 then math.clamp(h * 0.1, 1.5, 2.5) else 2)
	local edge
	for _, child in ipairs(frame:GetChildren()) do
		if child:IsA("UIStroke") and child.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then
			if edge then child:Destroy() else edge = child end
		end
	end
	edge = edge or New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = frame })
	edge.Name = "Edge"
	edge.Color = Colors.Outline
	edge.Thickness = thick
	edge.Transparency = 0
	if not opts.noGloss then Theme.Overlay(frame, "gloss", nil, opts.z) end
	if Kit.IsLime(color) then Kit.Lime(frame) end
	return frame
end

-- (7 Dec, owner on the "SATURDAY DROP · SAT 12 DEC" tag: "these look very bad", "same with the other ones that look like
-- that", and on the Store perk chips: "there so many things like these and they look placeholder") a tag is a finished
-- COLOUR PLATE now, made like the approved Kit.RarityTag: the colour itself (lit top 55%, a short darker lip, near-black
-- edge, gloss rim). Colour by job: a light plate (the yellow reward chips) has dark words, the rest bold white words in a
-- dark stroke. A stat ("+10% EXP") has its number big (never under 14 px) and its word smaller, and a small 3D icon for
-- its stat (EXP, coins, spurt, prizes, everything, star; opts.icon = a name, or false for none). It was a dark tint of the
-- colour with the word in the colour (flat brown + thin gold). Grey/white colours (Colors.Text) get a steel plate. To
-- recolour, set the word's TextColor3 (the "Text" child, as callers always did) or call Kit.SetTagColor(tag, color).
local TAG_SHADE = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.55, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.8, Color3.fromRGB(236, 236, 236)), ColorSequenceKeypoint.new(0.84, Color3.fromRGB(192, 192, 192)), ColorSequenceKeypoint.new(1, Color3.fromRGB(182, 182, 182)) })
local TAG_STEEL = Color3.fromHex("#4B5466")
local TAG_ICON3D = require(script.Parent.Parent:WaitForChild("Config"):WaitForChild("UI")).Icon3D
local WHITE = Color3.new(1, 1, 1)
local TAG_ICONS = { { "EXP", "biceps-flexed" }, { "COIN", "coin" }, { "SPURT", "arrow-big-up" }, { "PRIZE", "trophy" }, { "TROPH", "trophy" },
	{ "EVERYTHING", "sparkles" }, { "ALL STATS", "sparkles" }, { "STAR", "star" }, { "LIFT FX", "dumbbell" } } -- (7 Dec, north-star: the limited aura's lift kit chip)
local function tagIcon(raw: string): string?
	local upper = string.upper(raw)
	for _, pair in ipairs(TAG_ICONS) do
		if string.find(upper, pair[1], 1, true) then return pair[2] end
	end
	return nil
end
local function esc(s: string): string
	return (string.gsub(string.gsub(string.gsub(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
end
local function paintTag(tag: GuiObject, word: Instance?, color: Color3)
	local _, sat, val = color:ToHSV()
	local plate = if sat < 0.18 or val < 0.2 then TAG_STEEL else color
	tag.BackgroundColor3 = plate
	tag:SetAttribute("TagColor", color)
	local light = plate.R * 0.299 + plate.G * 0.587 + plate.B * 0.114 > 0.62
	local ink = if light then plate:Lerp(Color3.new(0, 0, 0), 0.84) else WHITE
	tag:SetAttribute("TagInk", ink)
	if word and word:IsA("TextLabel") then
		word.TextColor3 = ink
		local stroke = word:FindFirstChild("TextStroke")
		if stroke and stroke:IsA("UIStroke") then
			stroke.Color = plate:Lerp(Color3.new(0, 0, 0), 0.72)
			stroke.Thickness = math.max(stroke.Thickness, 1.5)
			stroke.Transparency = if light then 1 else 0
		end
	end
	local icon = tag:FindFirstChild("Icon")
	if icon and icon:IsA("ImageLabel") and icon:GetAttribute("Flat") then icon.ImageColor3 = ink end
	-- (v10 label) (7 Dec, owner: "u see in blade ball, there is none of that": no chip plates) a tag is an OUTLINED LABEL:
	-- the word in its colour (grey/white = white, gold = #FFD43B) with a thick near-black stroke, its icon in front; no plate,
	-- edge or gloss. A caller that really wants the old plate sets tag:SetAttribute("Plate", true) before painting.
	if tag:GetAttribute("Plate") ~= true then
		local _, s2, v2 = color:ToHSV()
		local lab = if s2 < 0.18 or v2 < 0.2 then WHITE else color:Lerp(WHITE, 0.08)
		if math.abs(color.R - 1) < 0.08 and color.G > 0.7 and color.B < 0.45 then lab = Color3.fromHex("#FFD43B") end
		tag.BackgroundTransparency = 1
		tag:SetAttribute("TagInk", lab)
		for _, ch in ipairs(tag:GetChildren()) do
			if ch:IsA("UIStroke") then ch.Enabled = false
			elseif ch:IsA("UIGradient") then ch.Enabled = false
			elseif ch:IsA("GuiObject") and ch.Name ~= "Text" and ch.Name ~= "Icon" then ch.Visible = false
			elseif ch:IsA("Folder") then for _, f in ipairs(ch:GetDescendants()) do if f:IsA("GuiObject") then f.Visible = false end end end
		end
		if word and word:IsA("TextLabel") then
			word.TextColor3 = lab
			local stroke = word:FindFirstChild("TextStroke")
			if stroke and stroke:IsA("UIStroke") then
				stroke.Color, stroke.Transparency = Color3.fromHex("#101019"), 0
				stroke.Thickness = math.max(1.6, word.TextSize * 0.11)
				stroke.LineJoinMode = Enum.LineJoinMode.Round
			end
		end
		if icon and icon:IsA("ImageLabel") and icon:GetAttribute("Flat") then icon.ImageColor3 = lab end
	end
	-- (v10 label end)
end
-- (v10 slab) (7 Dec, the Blade Ball buttons study: vault Research/2026-12-07 Blade Ball shop buttons and labels study)
-- Kit.Slab(style, props, opts): a slanted (15 deg) striped buy slab, an ImageButton. styles: Gold (Buy), Green (TRY / go),
-- Red (LIMITED), Navy (timer), Grey (sold out). Painted art (Art/UIKit/slab_7dec): a parallelogram mask tinted by a gradient,
-- a dark copy under it as the lip, 3 faint 35 deg stripes. Words: white heavy, stroked in the colour's own dark ink.
-- opts: text, robux (number: "Buy [R$] 799"), icon (a Pieces icon before the text), textScale (0-1 of the height), slant
-- (false = a straight bar with rounded corners), label (a Frame, not a button). Returns slab, setText(text, robux?).
local SLAB_ART = { mask = "rbxassetid://83300872304243", stripes = "rbxassetid://134348801524423", tag = "rbxassetid://119437392727504",
	bar = "rbxassetid://82796150368591" }
Kit.SlabArt = SLAB_ART
-- (v12 art) the ChatGPT pieces (owner: "the buy has some sort of gradient so i think we need to get the button from
-- chatgpt"): rect = SliceCenter in the stored image, h = its height. Slants only widen (SliceScale = height / h).
local SLAB_ART12 = {
	Gold = { id = "rbxassetid://124080787163124", rect = Rect.new(110, 140, 890, 150), h = 293 },
	Green = { id = "rbxassetid://81810380973843", rect = Rect.new(110, 140, 890, 150), h = 293 },
	Grey = { id = "rbxassetid://130655415693716", rect = Rect.new(110, 140, 890, 150), h = 293 },
	Red = { id = "rbxassetid://99187856891855", rect = Rect.new(70, 85, 467, 95), h = 182 },
	Navy = { id = "rbxassetid://117860845653276", rect = Rect.new(70, 85, 450, 95), h = 182 },
	-- (owner, cane packs: "blade ball style buttons but less slanted") half the slant, blue + yellow
	BlueHalf = { id = "rbxassetid://88787690136424", rect = Rect.new(95, 140, 905, 150), h = 293 },
	PurpleHalf = { id = "rbxassetid://92287095867559", rect = Rect.new(95, 140, 905, 150), h = 293 }, -- (v12c cane tiers)
	PinkHalf = { id = "rbxassetid://124496836344443", rect = Rect.new(95, 140, 905, 150), h = 293 },
	GoldHalf = { id = "rbxassetid://88004561154309", rect = Rect.new(95, 140, 905, 150), h = 293 },
	-- (v12h, owner's ChatGPT cane-row mock 8 Dec: "chatgpt said this look better") taller glossy slabs, light top edge, dark lip
	BlueCane = { id = "rbxassetid://74339273088042", rect = Rect.new(76, 72, 318, 76), h = 148 },
	PurpleCane = { id = "rbxassetid://74859149306788", rect = Rect.new(76, 72, 318, 76), h = 147 },
	PinkCane = { id = "rbxassetid://109559279338926", rect = Rect.new(76, 72, 318, 76), h = 147 },
	GoldCane = { id = "rbxassetid://78906466700981", rect = Rect.new(84, 80, 300, 84), h = 164 },
	BlueSquare = { id = "rbxassetid://95564322197294", rect = Rect.new(84, 88, 190, 92), h = 182 },
}
Kit.CaneArt12 = { snowL = "rbxassetid://123244635177626", snowR = "rbxassetid://121488784888175", snowM = "rbxassetid://139321867294233",
	plate = "rbxassetid://95766442197354", plateRect = Rect.new(86, 75, 414, 79), plateH = 155, gift = "rbxassetid://137201280687163",
	-- (v12i, owner's v2 target) coloured label plates, the neon line under a button (white, tinted), the navy row panel
	plateGreen = "rbxassetid://108638840518730", platePurple = "rbxassetid://122600196960797", plateRect2 = Rect.new(90, 88, 934, 92), plateH2 = 181,
	glowLine = "rbxassetid://111528915090123", panel = "rbxassetid://116983247375888", panelRect = Rect.new(40, 40, 216, 216) }
Kit.SlabArt12 = SLAB_ART12
Kit.GiftArt12 = { tile = "rbxassetid://110341662259556", icon = "rbxassetid://109046595084063" }
-- (v12t flat kit v3, owner 8 Dec: "this dont look like blade ball's style" + his sketch = the SHAPE only + "these gradients
-- are good and the fonts too. but it almost doesnt fit the frame") Art/UIKit/flat_8dec (make_flat.py, ids.md): a slab with a
-- slanted left edge and a straight right edge (or a straight bar), no ring, no lip, no gloss, faint stripes; the current rich
-- top-to-bottom gradient; heavy italic white-to-grey words outlined in the colour's own ink; the hollow hex-ring Robux mark.
local FLAT12 = { body = "rbxassetid://88147648514907", bar = "rbxassetid://77405234312948", stripes = "rbxassetid://114100938404458",
	barStripes = "rbxassetid://102024295051164", rect = Rect.new(300, 127, 724, 129), h = 256,
	tile = "rbxassetid://130962253255554", tileRect = Rect.new(100, 100, 156, 156),
	robux = "rbxassetid://74313186641555", robuxInk = "rbxassetid://111422411342319",
	gift = "rbxassetid://134116382379274", giftInk = "rbxassetid://89665451072138" }
local FLAT12_STYLE = {
	Gold = { { 0, "#FFF45A" }, { 0.45, "#FFE11C" }, { 1, "#C88A00" }, ink = "#2A1400" },
	Green = { { 0, "#8CFF4A" }, { 0.45, "#4FDB22" }, { 1, "#1F9A12" }, ink = "#10270B" },
	Grey = { { 0, "#AEB6C4" }, { 0.45, "#8A93A3" }, { 1, "#5A6272" }, ink = "#1A1E26" },
	Blue = { { 0, "#62B8FF" }, { 0.45, "#2C8BF5" }, { 1, "#0E55C8" }, ink = "#06204A" },
	Red = { { 0, "#FF5862" }, { 0.45, "#FF1828" }, { 1, "#B80A16" }, ink = "#3A0308" },
	Navy = { { 0, "#25487F" }, { 0.45, "#142F5C" }, { 1, "#0B1C3A" }, ink = "#070F1F" },
}
Kit.Flat12 = FLAT12
Kit.Flat12Style = FLAT12_STYLE
local function flatSeq(f)
	return ColorSequence.new({ ColorSequenceKeypoint.new(f[1][1], Color3.fromHex(f[1][2])), ColorSequenceKeypoint.new(f[2][1], Color3.fromHex(f[2][2])),
		ColorSequenceKeypoint.new(f[3][1], Color3.fromHex(f[3][2])) })
end
Kit.FlatSeq12 = flatSeq
-- the hollow hex-ring Robux mark: the ImageLabel itself is the ink outline (tinted ink), its child "Fill" the white ring
-- (a child always draws over its parent, so the outline must be the parent)
function Kit.RobuxMark(ink: Color3?, props: { [string]: any }?)
	props = props or {}
	props.BackgroundTransparency, props.Image, props.ScaleType = 1, FLAT12.robuxInk, Enum.ScaleType.Fit
	props.ImageColor3 = ink or Color3.fromHex("#101019")
	local mark = New("ImageLabel", props)
	New("ImageLabel", { Name = "Fill", BackgroundTransparency = 1, Image = FLAT12.robux, ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(1, 1), ZIndex = mark.ZIndex, Parent = mark })
	mark:SetAttribute("KeepColor", true)
	mark:SetAttribute("InkOf", true)
	return mark
end
local function flatWords(t: TextLabel)
	local f = t.FontFace
	t.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	if not t:FindFirstChild("Shade12") then
		New("UIGradient", { Name = "Shade12", Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.55, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(1, Color3.fromHex("#C9CBD2")) }), Parent = t })
	end
end
-- Kit.SetSlabStyle(slab, style): repaint a Kit.Slab (Gold buy -> Green owned -> Grey sold out)
function Kit.SetSlabStyle(slab: GuiObject, style: string)
	local body = slab:FindFirstChild("Body")
	local a = SLAB_ART12[style]
	if body and body:GetAttribute("Art12") and a then
		body.Image, body.SliceCenter = a.id, a.rect
		body:SetAttribute("ArtH", a.h)
	end
	local f = FLAT12_STYLE[style]
	if body and body:GetAttribute("Flat12") and f then -- (v12t) the same shape, the new colour and ink
		local g = body:FindFirstChildOfClass("UIGradient")
		if g then g.Color = flatSeq(f) end
		local ink = Color3.fromHex(f.ink)
		for _, d in ipairs(slab:GetDescendants()) do
			if d:IsA("UIStroke") and d.Name == "TextStroke" then d.Color = ink end
			if d:IsA("ImageLabel") and d:GetAttribute("InkOf") then d.ImageColor3 = ink end
		end
	end
	slab:SetAttribute("Style12", style)
end
local SLAB_STYLE = {
	Gold = { "#FFE654", "#FFC000", "#452300", "#B07A00" },
	Green = { "#8CFF3A", "#3FCF1A", "#0E3A07", "#1F7A12" }, -- (v11 lime)
	Red = { "#FF4552", "#E0101E", "#3A0308", "#8A0A12" },
	Navy = { "#1E3E74", "#142F5C", "#070F1F", "#0A1830" },
	Grey = { "#8A93A3", "#5F6878", "#1A1E26", "#3A404C" },
	BlueHalf = { "#3FA2FF", "#1C6FE0", "#06204A", "#0E3F8A" }, -- (v12)
	PurpleHalf = { "#C46BFF", "#8A1FE0", "#2A0748", "#5A12A0" },
	PinkHalf = { "#FF5FB0", "#E0107A", "#4A0626", "#A00C58" },
	GoldHalf = { "#FFE654", "#FFC000", "#452300", "#B07A00" },
	BlueCane = { "#3FA2FF", "#1C6FE0", "#062A5C", "#0E3F8A" }, -- (v12h)
	PurpleCane = { "#C46BFF", "#8A1FE0", "#2E0A55", "#5A12A0" },
	PinkCane = { "#FF5FB0", "#E0107A", "#5A0630", "#A00C58" },
	GoldCane = { "#FFE654", "#FFC000", "#5A3000", "#B07A00" },
	BlueSquare = { "#3FA2FF", "#1C6FE0", "#062A5C", "#0E3F8A" },
}
function Kit.Slab(style: string, props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	local st = SLAB_STYLE[style] or SLAB_STYLE.Gold
	local z = props.ZIndex or 1
	local slant = opts.slant ~= false
	props.BackgroundTransparency = 1
	if not opts.label then
		props.AutoButtonColor = false
		props.Image = ""
	end
	local slab = New(if opts.label then "Frame" else "ImageButton", props)
	local function piece(name, image, zi, color, extra)
		local p = New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ImageColor3 = color, ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1), ZIndex = zi, Parent = slab })
		if not slant then
			p.Image = ""
			p.BackgroundTransparency = 0
			p.BackgroundColor3 = color
			New("UICorner", { CornerRadius = UDim.new(0.18, 0), Parent = p })
		end
		for k, v in pairs(extra or {}) do p[k] = v end
		return p
	end
	local art12 = if slant then SLAB_ART12[if opts.tag12 then (style .. "Tag") else style] or SLAB_ART12[style] else nil
	local flat = FLAT12_STYLE[style]
	local flatBar = flat ~= nil and (opts.slant == false or style == "Green" or style == "Navy")
	if flat then art12 = nil end
	piece("Lip", SLAB_ART.mask, z, Color3.fromHex(st[4]), { Position = UDim2.new(0, 0, 0, 3), Visible = art12 == nil })
	local body = piece("Body", SLAB_ART.mask, z + 1, Color3.new(1, 1, 1))
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex(st[1]), Color3.fromHex(st[2])), Parent = body })
	if flat then -- (v12t) the flat kit v3: one white piece tinted by the gradient, faint stripes on top
		local lip = slab:FindFirstChild("Lip")
		if lip then lip.Visible = false end
		local corner = body:FindFirstChildOfClass("UICorner")
		if corner then corner:Destroy() end
		body.Image, body.BackgroundTransparency = if flatBar then FLAT12.bar else FLAT12.body, 1
		body.ScaleType, body.SliceCenter = Enum.ScaleType.Slice, FLAT12.rect
		body:SetAttribute("Flat12", true)
		body:SetAttribute("FlatBar", flatBar)
		local g = body:FindFirstChildOfClass("UIGradient")
		g.Enabled, g.Color = true, flatSeq(flat)
		if not opts.tag12 then
			New("ImageLabel", { Name = "Stripes12", BackgroundTransparency = 1, Image = if flatBar then FLAT12.barStripes else FLAT12.stripes,
				ScaleType = Enum.ScaleType.Slice, SliceCenter = FLAT12.rect, Size = UDim2.fromScale(1, 1), ZIndex = z + 2, Parent = slab })
		end
	elseif art12 then -- (v12) one painted piece: its own outline, lip and gloss; widens, never stretches up
		body.Image, body.ScaleType, body.SliceCenter = art12.id, Enum.ScaleType.Slice, art12.rect
		body:SetAttribute("Art12", true)
		body:FindFirstChildOfClass("UIGradient").Enabled = false
	elseif slant then
		New("ImageLabel", { Name = "Stripes", BackgroundTransparency = 1, Image = SLAB_ART.stripes, ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1), ZIndex = z + 2, Parent = slab })
	end
	local row = New("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z + 3, Parent = slab }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local ink = Color3.fromHex(if flat then flat.ink else st[3])
	local function word(name, order)
		local t = New("TextLabel", { Name = name, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1),
			FontFace = Font.fromEnum(Enum.Font.FredokaOne), TextColor3 = Color3.new(1, 1, 1), TextScaled = false, TextWrapped = false,
			LayoutOrder = order, ZIndex = z + 4, Parent = row })
		local ok, UIFonts = pcall(require, script.Parent:WaitForChild("UIFonts"))
		if ok and UIFonts.Display then t.FontFace = UIFonts.Display end
		New("UIStroke", { Name = "TextStroke", Color = ink, LineJoinMode = Enum.LineJoinMode.Round, Parent = t })
		return t
	end
	local icon = if opts.icon then Pieces.Icon(opts.icon, Color3.new(1, 1, 1), { Name = "Icon", LayoutOrder = 1, ZIndex = z + 4, Parent = row }) else nil
	local main = word("Text", 2)
	local rbx = if flat then Kit.RobuxMark(ink, { Name = "Robux", LayoutOrder = 3, ZIndex = z + 4, Visible = false, Parent = row })
		else Pieces.Icon("robux", Color3.new(1, 1, 1), { Name = "Robux", LayoutOrder = 3, ZIndex = z + 4, Visible = false, Parent = row })
	local price = word("Price", 4)
	local fitScale = nil
	if flat then
		flatWords(main)
		flatWords(price)
		fitScale = New("UIScale", { Name = "Fit12", Parent = row })
	end
	local function size()
		local h = slab.AbsoluteSize.Y
		local sc = 1
		local g = slab.Parent
		while g and g:IsA("GuiBase2d") do
			local u = g:FindFirstChildOfClass("UIScale")
			if u then sc *= u.Scale end
			g = g.Parent
		end
		h = if sc > 0 then h / sc else h
		if h <= 0 then h = props.Size and props.Size.Y.Offset or 30 end
		local ts = math.max(14, math.floor(h * (opts.textScale or 0.58)))
		for _, t in ipairs({ main, price }) do
			t.TextSize = ts
			local stroke = t:FindFirstChild("TextStroke") -- (9 Dec: flat slabs drop it in flatWords; size() used to stop here)
			if stroke then stroke.Thickness = math.max(1.6, ts * 0.09) end
		end
		local isz = math.floor(ts * 0.9)
		rbx.Size = UDim2.fromOffset(isz, isz)
		if icon then local s = math.floor(ts * (opts.iconScale or 0.9)) icon.Size = UDim2.fromOffset(s, s) end -- (v12d: opts.iconScale, a picture icon can be bigger than the text)
		row.AnchorPoint = Vector2.new(0.5, 0.5) row.Position = UDim2.new(0.5, if slant then math.floor(h * 0.06) else 0, 0.5, -1) -- (v12n: centred, so a UIScale on Content shrinks about the middle)
		if body:GetAttribute("Art12") then
			local ah = body:GetAttribute("ArtH") or 293
			body.SliceScale = math.max(0.01, h / ah)
			row.Position = UDim2.new(0.5, if slant then math.floor(h * 0.04) else 0, 0.5, -math.floor(h * 0.04))
		end
		if body:GetAttribute("Flat12") then
			body.SliceScale = math.max(0.01, h / FLAT12.h)
			local s12 = slab:FindFirstChild("Stripes12")
			if s12 then s12.SliceScale = body.SliceScale end
			-- (v12t, owner: "it almost doesnt fit the frame") the words keep 10% of the width clear on each side (plus the slant at
			-- mid-height on the slanted end) and 15% top and bottom; at most 62% of the height, shrunk to fit the longest price
			local w = slab.AbsoluteSize.X / (if sc > 0 then sc else 1)
			if w <= 0 then w = props.Size and props.Size.X.Offset or h * 4 end
			local dx = if body:GetAttribute("FlatBar") then 0 else h * 0.268
			local padL, padR = w * 0.1 + dx * 0.6, w * 0.1
			local fts = math.max(10, math.floor(h * math.min(opts.textScale or 0.62, 0.62)))
			for _, t in ipairs({ main, price }) do
				t.TextSize = fts
				local stroke = t:FindFirstChild("TextStroke") -- (9 Dec: flatWords drops it on flat slabs)
				if stroke then stroke.Thickness = math.max(1.4, fts * 0.11) end
			end
			local isz = math.floor(fts * 0.92)
			rbx.Size = UDim2.fromOffset(isz, isz)
			row.AnchorPoint = Vector2.new(0.5, 0.5)
			row.Position = UDim2.new(0, padL + (w - padL - padR) / 2, 0.5, 0)
			row.Size = UDim2.fromOffset(math.max(1, w - padL - padR), math.max(1, h * 0.7))
			row:SetAttribute("BoxW", w - padL - padR)
			row:SetAttribute("BoxH", h * 0.7)
		end
	end
	local list12 = row:FindFirstChildOfClass("UIListLayout")
	-- (10 Dec, owner: "this most bought text size keep changing very fast", also 1ST BUY / EXCLUSIVE) the fit re-ran on
	-- every content-size change, and its own new scale changed the content size; read a frame late (the layout updates
	-- after), the measure was stale, so an overflowing tag saw-toothed between ~0.92 and 0.96 several times a second.
	-- Now: the words are measured ONCE at scale 1, a frame after the box, the words or their size change, and the scale is
	-- then held. Our own scale change never triggers another fit.
	local fitKey, fitBusy = nil, false
	local function shrink()
		if not (fitScale and fitScale.Parent and list12) then return end
		local bw, bh = row:GetAttribute("BoxW"), row:GetAttribute("BoxH")
		if not (bw and bh) then return end
		local key = math.floor(bw + 0.5) .. "|" .. math.floor(bh + 0.5) .. "|" .. main.Text .. "|" .. price.Text .. "|" .. main.TextSize .. "|" .. tostring(price.Visible)
		if key == fitKey or fitBusy then return end
		fitBusy = true
		fitScale.Scale = 1
		task.spawn(function()
			game:GetService("RunService").Heartbeat:Wait()
			fitBusy = false
			if not fitScale.Parent then return end
			local sc = 1
			local g = row.Parent
			while g and g:IsA("GuiBase2d") do
				local u = g:FindFirstChildOfClass("UIScale")
				if u then sc *= u.Scale end
				g = g.Parent
			end
			local size = list12.AbsoluteContentSize
			if size.X <= 0 or sc <= 0 then return end -- (not on screen yet: measured when it shows)
			local cw, ch = size.X / sc, size.Y / sc
			fitScale.Scale = math.min(1, bw / math.max(cw, 1), bh / math.max(ch, 1))
			fitKey = key
			local again = math.floor((row:GetAttribute("BoxW") or 0) + 0.5) .. "|" .. math.floor((row:GetAttribute("BoxH") or 0) + 0.5) .. "|" .. main.Text .. "|" .. price.Text .. "|" .. main.TextSize .. "|" .. tostring(price.Visible)
			if again ~= key then shrink() end -- (something changed while it measured)
		end)
	end
	if fitScale and list12 then
		list12:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() Layout.Dirty(shrink, fitScale) end)
		slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(shrink, fitScale) end)
		task.defer(function() Layout.Dirty(shrink, fitScale) end)
	end
	if art12 then body:SetAttribute("ArtH", art12.h) end
	slab:SetAttribute("Style12", style)
	local function setText(text: string, robux: number?)
		main.Text = text or ""
		main.Visible = main.Text ~= ""
		rbx.Visible = robux ~= nil
		price.Visible = robux ~= nil
		price.Text = if robux then tostring(robux) else ""
	end
	setText(opts.text or "", opts.robux)
	slabSet12[slab] = setText
	slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	task.defer(size)
	if not opts.label then
		local scale = New("UIScale", { Name = "PressScale", Parent = slab })
		local TS = game:GetService("TweenService")
		slab.MouseButton1Down:Connect(function() TS:Create(scale, TweenInfo.new(0.06), { Scale = 0.95 }):Play() end)
		slab.MouseButton1Up:Connect(function() TS:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Back), { Scale = 1 }):Play() end)
		slab.MouseLeave:Connect(function() scale.Scale = 1 end)
	end
	return slab, setText
end
-- Kit.SlantTag(text, style, props): a LIMITED / NEW! tag: the slanted plate (no stripes), white heavy italic word.
function Kit.SlantTag(text: string, style: string, props: { [string]: any }?)
	local tag, setText = Kit.Slab(style, props, { text = text, label = true, textScale = 0.6, tag12 = true })
	for _, n in ipairs({ "Lip", "Body" }) do
		local p = tag:FindFirstChild(n)
		if p and p.Image ~= "" and not p:GetAttribute("Art12") and not p:GetAttribute("Flat12") then p.Image = SLAB_ART.tag end
	end
	local st = tag:FindFirstChild("Stripes")
	if st then st:Destroy() end
	local w = tag.Content:FindFirstChild("Text")
	if w then
		local f = w.FontFace
		w.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	end
	return tag, setText
end
-- Kit.GiftTile(props, opts): the square yellow Gift tile (ChatGPT art): a gift box icon, "Gift" under it. An ImageButton.
function Kit.GiftTile(props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	local z = props.ZIndex or 1
	props.BackgroundTransparency, props.AutoButtonColor = 1, false
	-- (v12t flat kit v3) a square tile in the slab's own gradient (opts.style, Gold by default), a solid white gift with an ink
	-- outline, the heavy italic word; no ring, no gloss
	local f = FLAT12_STYLE[opts.style or "Gold"] or FLAT12_STYLE.Gold
	local ink = Color3.fromHex(f.ink)
	props.Image, props.ScaleType, props.SliceCenter = FLAT12.tile, Enum.ScaleType.Slice, FLAT12.tileRect
	local tile = New("ImageButton", props)
	tile:SetAttribute("Gift12", true)
	New("UIGradient", { Name = "Face12", Rotation = 90, Color = flatSeq(f), Parent = tile })
	local gicon = New("ImageLabel", { Name = "Icon", BackgroundTransparency = 1, Image = FLAT12.giftInk, ImageColor3 = ink, ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.13), Size = UDim2.fromScale(0.44, 0.44), ZIndex = z + 1, Parent = tile })
	gicon:SetAttribute("InkOf", true)
	New("ImageLabel", { Name = "Fill", BackgroundTransparency = 1, Image = FLAT12.gift, ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(1, 1), ZIndex = z + 1, Parent = gicon })
	local word = New("TextLabel", { Name = "Text", BackgroundTransparency = 1, Text = opts.text or "Gift", TextColor3 = Color3.new(1, 1, 1),
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.9), Size = UDim2.fromScale(0.9, 0.3), ZIndex = z + 1, Parent = tile })
	local ok, UIFonts = pcall(require, script.Parent:WaitForChild("UIFonts"))
	local f = if ok and UIFonts.Display then UIFonts.Display else Font.fromEnum(Enum.Font.FredokaOne)
	word.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	word:SetAttribute("KeepColor", true)
	word:SetAttribute("AllowSmall", true)
	local ws = New("UIStroke", { Name = "TextStroke", Color = ink, LineJoinMode = Enum.LineJoinMode.Round, Parent = word })
	flatWords(word)
	word.Size = UDim2.fromScale(0.8, 0.26)
	word.Position = UDim2.fromScale(0.5, 0.88)
	local function size()
		local h = tile.AbsoluteSize.Y
		local sc, g = 1, tile.Parent
		while g and g:IsA("GuiBase2d") do
			local u = g:FindFirstChildOfClass("UIScale")
			if u then sc *= u.Scale end
			g = g.Parent
		end
		local w = if sc > 0 then tile.AbsoluteSize.X / sc else tile.AbsoluteSize.X
		h = if sc > 0 then h / sc else h
		if h <= 0 then return end
		tile.SliceScale = math.max(0.01, h / 256)
		if w > h * 1.6 and opts.text ~= "" then
			-- (v12u) wide: the gift and the word side by side, centred as one group
			word.Visible = true
			word.TextSize = math.max(11, math.floor(h * 0.42))
			ws.Thickness = math.max(1.2, word.TextSize * 0.11)
			local tsc = if h > 0 and tile.AbsoluteSize.Y > 0 then tile.AbsoluteSize.Y / h else 1
			local tw = word.TextBounds.X / math.max(tsc, 0.01)
			local is = math.floor(h * 0.62)
			local x0 = math.max(4, (w - (is + 6 + tw)) / 2)
			gicon.AnchorPoint, gicon.Position, gicon.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x0 + is / 2, h / 2), UDim2.fromOffset(is, is)
			word.AnchorPoint, word.Position, word.Size = Vector2.new(0, 0.5), UDim2.fromOffset(x0 + is + 6, h / 2), UDim2.fromOffset(tw + 6, h * 0.7)
			word.TextXAlignment = Enum.TextXAlignment.Left
			return
		end
		word.AnchorPoint, word.Position, word.Size = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.88), UDim2.fromScale(0.8, 0.26)
		word.TextXAlignment = Enum.TextXAlignment.Center
		local wsz = math.floor(h * 0.22)
		-- (founder: a word under ~9 px on a phone can't be read: then the gift alone, bigger and centred)
		local showWord = wsz >= 9 and opts.text ~= ""
		word.Visible = showWord
		word.TextSize = math.max(9, wsz)
		ws.Thickness = math.max(1.2, word.TextSize * 0.11)
		if showWord then
			gicon.AnchorPoint, gicon.Position, gicon.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.13), UDim2.fromScale(0.44, 0.44)
		else
			gicon.AnchorPoint, gicon.Position, gicon.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.62, 0.62)
		end
	end
	-- (10 Dec, live "re-entrancy ... task.defer" ~600/day) the layout step, not size events / chained defers
	tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(size) end)
	word:GetPropertyChangedSignal("TextBounds"):Connect(function() Layout.Dirty(size) end)
	Layout.Dirty(size)
	local scale = New("UIScale", { Name = "PressScale", Parent = tile })
	local TS = game:GetService("TweenService")
	tile.MouseButton1Down:Connect(function() TS:Create(scale, TweenInfo.new(0.06), { Scale = 0.93 }):Play() end)
	tile.MouseButton1Up:Connect(function() TS:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Back), { Scale = 1 }):Play() end)
	tile.MouseLeave:Connect(function() scale.Scale = 1 end)
	return tile
end
-- (v10 slab end)
-- (v12 fancy) (7 Dec, owner: "for the NORTH STAR title we should make it have a color like white then red then white ...
-- like a peppermint color so that it looks more special and also it should glow rainbow that rotates around outside the
-- outline of the text ... and also CUSTOM LIFT VFX should be rainbow gradient color that moves like a conveyor animation")
-- Kit.FancyTitle(label, opts): stripes on the words (opts.style peppermint / ice / gold, opts.bands 7, opts.rotation -25)
-- and, unless opts.glow == false, a rainbow ring: a copy of the words behind them (in a Folder beside the label, so a list
-- layout never sees it) with a thick stroke in a rotating rainbow. Kit.FancyOff(label) puts the label back.
-- Kit.ConveyorText(label): a rainbow that slides along the words. One RenderStepped drives them all, only on screen;
-- Reduced Motion = a still rainbow.
local fancy12 = {}
local function shown12(gui: GuiObject): boolean
	if not gui.Parent or not gui.Visible or gui.AbsoluteSize.X <= 0 then return false end
	local lc = gui:FindFirstAncestorWhichIsA("LayerCollector")
	if not lc or not lc.Enabled then return false end
	local at = gui.Parent
	while at and not at:IsA("LayerCollector") do
		if at:IsA("GuiObject") and not at.Visible then return false end
		at = at.Parent
	end
	return true
end
local function rainbow12(phase: number, n: number)
	local kp = {}
	for i = 0, n do
		local t = i / n
		table.insert(kp, ColorSequenceKeypoint.new(t, Color3.fromHSV((t + phase) % 1, 0.7, 1)))
	end
	return ColorSequence.new(kp)
end
local function stripes12(a: Color3, b: Color3, n: number)
	local kp, eps = {}, 0.002
	for i = 0, n - 1 do
		local c = if i % 2 == 0 then a else b
		table.insert(kp, ColorSequenceKeypoint.new(if i == 0 then 0 else i / n + eps, c))
		table.insert(kp, ColorSequenceKeypoint.new(if i == n - 1 then 1 else (i + 1) / n, c))
	end
	return ColorSequence.new(kp)
end
-- (the label is often wider than its words: squeeze a gradient into the words' own width, m = the empty margin each side)
-- (8 Dec: lo..hi = where the words are; a left-aligned title has them at 0..tb/w, not centred)
local function squeeze12(seq: ColorSequence, m: number, hi: number?): ColorSequence
	local lo = m
	local top = hi or (1 - m)
	if lo < 0.002 and top > 0.998 then return seq end
	local kp = {}
	if lo >= 0.002 then table.insert(kp, ColorSequenceKeypoint.new(0, seq.Keypoints[1].Value)) end
	for _, k in ipairs(seq.Keypoints) do
		table.insert(kp, ColorSequenceKeypoint.new(if #kp == 0 then 0 else lo + k.Time * (top - lo), k.Value))
	end
	if top <= 0.998 then
		table.insert(kp, ColorSequenceKeypoint.new(1, seq.Keypoints[#seq.Keypoints].Value))
	else
		kp[#kp] = ColorSequenceKeypoint.new(1, kp[#kp].Value)
	end
	return ColorSequence.new(kp)
end
-- (v12c) the stripes at a phase: a pair of bands slides by one pair as ph goes 0 -> 1, so the loop has no jump
local function stripesAt12(a: Color3, b: Color3, n: number, ph: number)
	local kp, eps, w = {}, 0.002, 1 / n
	local shift = 2 * ph * w
	local k = -2
	while k * w + shift < 1 do
		local lo, hi = k * w + shift, (k + 1) * w + shift
		if hi > 0 then
			local c = if k % 2 == 0 then a else b
			local l2 = if #kp == 0 then 0 else math.max(lo, 0) + eps
			local h2 = math.min(hi, 1)
			if h2 > l2 then
				table.insert(kp, ColorSequenceKeypoint.new(l2, c))
				table.insert(kp, ColorSequenceKeypoint.new(h2, c))
			end
		end
		k += 1
	end
	kp[#kp] = ColorSequenceKeypoint.new(1, kp[#kp].Value)
	return ColorSequence.new(kp)
end
local STYLE12 = {
	peppermint = { Color3.fromHex("#FFFFFF"), Color3.fromHex("#E8202A") },
	ice = { Color3.fromHex("#FFFFFF"), Color3.fromHex("#4FC3FF") },
	gold = { Color3.fromHex("#FFF6C2"), Color3.fromHex("#E9A90E") },
}
local loop12 = nil
local function start12()
	if loop12 then return end
	loop12 = game:GetService("RunService").RenderStepped:Connect(function(dt)
		local still = Theme.ReducedMotion()
		-- (v12s, owner 8 Dec: "smooth for 2 seconds and then it jerks") ONE clock for every title: the Store rebuilds its
		-- AURA BOOSTS rows on each refresh (coins ticking), and a new label used to start its own clock at 0 = a jump back.
		-- Now a rebuilt label carries on in the same phase and every title on screen moves in step
		local now = os.clock()
		for label, st in pairs(fancy12) do
			if not label.Parent then
				fancy12[label] = nil
			elseif st.on and not still and shown12(label) then
				st.t += dt
				if st.ring then st.ring.Rotation = (now * 120) % 360 end -- (a turn every 3 s)
				if st.conveyor then st.conveyor.Color = rainbow12((-now / 2) % 1, 8) end -- (a full rainbow every 2 s)
				if st.slide and st.fill and st.pair then -- (v12c: the peppermint slides the same way, a stripe pair every 3.5 s)
					st.fill.Color = squeeze12(stripesAt12(st.pair[1], st.pair[2], st.bands, (now / 3.5) % 1), st.m or 0, st.hi)
				end
			end
		end
	end)
end
local function scaleOf12(gui: Instance): number
	local k, at = 1, gui
	while at and at:IsA("GuiBase2d") do
		local s = at:FindFirstChildOfClass("UIScale")
		if s then k *= s.Scale end
		at = at.Parent
	end
	return math.max(k, 0.01)
end
local COPY12 = { "Text", "FontFace", "TextSize", "TextScaled", "TextWrapped", "RichText", "Size", "Position", "AnchorPoint",
	"TextXAlignment", "TextYAlignment", "AutomaticSize", "Visible", "Rotation", "LayoutOrder" }
function Kit.FancyTitle(label: TextLabel, opts: { [string]: any }?)
	opts = opts or {}
	local st = fancy12[label]
	if not st then
		st = { t = 0, off = {} }
		fancy12[label] = st
		local pair = STYLE12[opts.style or "peppermint"] or STYLE12.peppermint
		-- (8 Dec, owner: the stripes ~30 deg) Roblox fits a turned UIGradient to the box's own 0-1 square, so on a wide label
		-- a 30 deg turn covers only a narrow middle strip (that is why the old code flattened it to ~10 deg). The stripes sit
		-- on a copy of the words (Stripes12, inside the label, no outline) whose box is just the words' width and tall enough
		-- for the turn; the label underneath keeps its outline
		local ov = New("TextLabel", { Name = "Stripes12", BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
			TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = label.ZIndex, Parent = label })
		ov:SetAttribute("KeepColor", true)
		ov:SetAttribute("AllowSmall", true)
		ov:SetAttribute("NoFancy", true)
		ov.Archivable = false -- (a "depth" copy made by :Clone() must not carry a frozen stripes copy)
		st.ov = ov
		st.fill = New("UIGradient", { Name = "Fancy12", Rotation = opts.rotation or 30, Color = stripes12(pair[1], pair[2], opts.bands or 7), Parent = ov })
		for _, s2 in ipairs(label:GetChildren()) do
			if s2:IsA("UIStroke") and not s2:FindFirstChild("Ink12") then New("UIGradient", { Name = "Ink12", Color = ColorSequence.new(Color3.new(1, 1, 1)), Parent = s2 }) end -- (stripes on the letters, not the outline)
		end
		if opts.glow ~= false then
			local stroke = label:FindFirstChild("TextStroke") or label:FindFirstChildOfClass("UIStroke")
			local holder = New("Folder", { Name = "Glow12_" .. label.Name, Parent = label.Parent })
			local ring = New("TextLabel", { Name = "Ring12", BackgroundTransparency = 1, TextColor3 = Color3.fromHex("#101019"), Parent = holder })
			ring:SetAttribute("KeepColor", true)
			ring:SetAttribute("AllowSmall", true)
			local rs = New("UIStroke", { Name = "RingStroke", LineJoinMode = Enum.LineJoinMode.Round, Color = Color3.new(1, 1, 1), Transparency = 0.15, Parent = ring })
			st.ring = New("UIGradient", { Name = "Rainbow", Color = rainbow12(0, 8), Parent = rs })
			st.holder = holder
			local busy = false
			local function sync()
				if busy then return end
				busy = true
				for _, p in ipairs(COPY12) do
					if ring[p] ~= label[p] then ring[p] = label[p] end
				end
				ring.Visible = label.Visible and st.on
				ring.ZIndex = math.max(1, label.ZIndex - 1)
				local h = if label.TextScaled then label.AbsoluteSize.Y / scaleOf12(label) * 0.8 else label.TextSize
				rs.Thickness = (if stroke and stroke:IsA("UIStroke") then stroke.Thickness else 2) + math.max(3, h * 0.12)
				busy = false
			end
			st.sync = sync
			label.Changed:Connect(function(p) if p ~= "AbsolutePosition" then sync() end end)
			ring.Changed:Connect(function(p) if p == "FontFace" or p == "TextSize" then task.defer(sync) end end) -- (the game's text pass must not re-font the ring)
			if stroke and stroke:IsA("UIStroke") then stroke.Changed:Connect(sync) end
		end
		-- (the stripes and the ring's rainbow span the words, not the whole label)
		st.pair, st.bands, st.slide = pair, opts.bands or 7, opts.slide ~= false
		local function fit()
			local w, tb = label.AbsoluteSize.X, label.TextBounds.X
			local m, hi = 0, 1
			if w > 0 and tb > 0 and tb < w then
				local xa = label.TextXAlignment
				if xa == Enum.TextXAlignment.Center then m = (1 - tb / w) / 2 hi = 1 - m
				elseif xa == Enum.TextXAlignment.Right then m = 1 - tb / w
				else hi = tb / w end
			end
			-- (the stripes copy: the words' own width, centred where the words are, tall enough that the turned stripes reach
			-- both ends of the words)
			local ov = st.ov
			local sc = scaleOf12(label)
			local lw, lh = label.AbsoluteSize.X / sc, label.AbsoluteSize.Y / sc
			local tw, th = label.TextBounds.X / sc, label.TextBounds.Y / sc
			for _, p in ipairs({ "Text", "FontFace", "TextSize", "RichText", "TextTransparency", "LineHeight" }) do
				if ov[p] ~= label[p] then ov[p] = label[p] end
			end
			-- (v12o) a TextScaled label (a tile name that shrinks to fit): the copy takes the size the words really have
			if label.TextScaled and th > 0 then
				local want = math.max(1, math.floor(th + 0.5))
				if ov.TextSize ~= want then ov.TextSize = want end
			end
			ov.Visible = st.on == true
			local rot = opts.rotation or 30
			local ang = math.rad(math.abs(rot))
			local W = tw + 6
			-- (v12r, owner 8 Dec: "the north star peppermint animation needs 30 degrees tilt to the right side") a SQUARE stripes box:
			-- Studio test (8 Dec) showed a turned UIGradient keeps its true angle only on a square (a wide box gave ~23 deg and
			-- flat ends); on a W x W box the stripes lean exactly `rot` deg to the right (top further right) and still reach both
			-- ends of the words, which sit across its middle
			local _ = ang
			ov.Size = UDim2.fromOffset(W, math.max(lh, W))
			local xa, ya = label.TextXAlignment, label.TextYAlignment
			local cx = if xa == Enum.TextXAlignment.Left then tw / 2 elseif xa == Enum.TextXAlignment.Right then lw - tw / 2 else lw / 2
			local cy = if ya == Enum.TextYAlignment.Top then th / 2 elseif ya == Enum.TextYAlignment.Bottom then lh - th / 2 else lh / 2
			ov.Position = UDim2.fromOffset(cx, cy)
			st.fill.Rotation = rot
			-- (v12n, owner: every letter striped in every frame) more bands on longer words; at most 9: a ColorSequence takes
			-- 20 keypoints and the sliding stripes need 2 per band for n + 1 bands (15 threw every frame and froze the slide)
			local nb = opts.bands or math.clamp(math.floor((utf8.len(label.Text) or #label.Text) * 0.9 + 0.5), 7, 9)
			if st.m ~= 0 or st.hi ~= 1 or st.bands ~= nb then
				st.m, st.hi, st.bands = 0, 1, nb
				st.fill.Color = stripes12(pair[1], pair[2], nb)
			end
			if st.ring and (math.abs((st.rm or -1) - m) > 0.004 or math.abs((st.rhi or -1) - hi) > 0.004) then
				st.rm, st.rhi = m, hi
				st.ring.Color = squeeze12(rainbow12(0, 8), m, hi)
			end
		end
		st.fit = fit
		label.Changed:Connect(function(p)
			if p == "Text" or p == "FontFace" or p == "TextSize" or p == "TextTransparency" or p == "TextXAlignment" or p == "TextYAlignment" then fit() end
		end)
		label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
		label:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		task.defer(fit)
	end
	if not st.on then
		st.on = true
		for _, ch in ipairs(label:GetChildren()) do
			if ch:IsA("UIGradient") and ch ~= st.fill and ch.Enabled then ch.Enabled = false table.insert(st.off, ch) end
		end
		st.fill.Enabled = true
		if st.fit then st.fit() end
		st.oldColor = label.TextColor3
		label.TextColor3 = Color3.new(1, 1, 1)
		label:SetAttribute("KeepColor", true)
		if st.sync then st.sync() end
	end
	start12()
	return label
end
function Kit.FancyOff(label: TextLabel)
	local st = fancy12[label]
	if not st or not st.on then return end
	st.on = false
	if st.fill then st.fill.Enabled = false end
	if st.ov then st.ov.Visible = false end
	for _, g in ipairs(st.off) do if g.Parent then g.Enabled = true end end
	st.off = {}
	if st.oldColor then label.TextColor3 = st.oldColor end
	if st.sync then st.sync() end
end
function Kit.ConveyorText(label: TextLabel)
	local st = fancy12[label]
	if st then return label end
	st = { t = 0, on = true, off = {} }
	for _, ch in ipairs(label:GetChildren()) do
		if ch:IsA("UIGradient") then ch.Enabled = false end
	end
	label.TextColor3 = Color3.new(1, 1, 1)
	label:SetAttribute("KeepColor", true)
	local s = label:FindFirstChild("TextStroke") or label:FindFirstChildOfClass("UIStroke")
	for _, s2 in ipairs(label:GetChildren()) do
		if s2:IsA("UIStroke") then
			s2.Color, s2.Transparency = Color3.fromHex("#101019"), 0
			if not s2:FindFirstChild("Ink12") then New("UIGradient", { Name = "Ink12", Color = ColorSequence.new(Color3.new(1, 1, 1)), Parent = s2 }) end -- (the rainbow must not tint the outline)
		end
	end
	st.conveyor = New("UIGradient", { Name = "Conveyor12", Color = rainbow12(0, 8), Parent = label })
	fancy12[label] = st
	start12()
	return label
end
-- (v12c) Kit.RainbowEdge(slab): a thin rainbow outline on a Kit.Slab (the art's own outline, buy_edge mask, same
-- 9-slice), running like a conveyor; Kit.RainbowEdgeOff(slab) hides it.
function Kit.RainbowEdge(gui: GuiObject)
	local e = gui:FindFirstChild("Rainbow12")
	if e then
		e.Visible = true
		return e
	end
	local body = gui:FindFirstChild("Body")
	-- (9 Dec, owner: "the rainbow effect is on the old style with 2 slanted and not the 1 slanted version") the edge follows
	-- the slab under it: the flat kit (slanted left, straight right) or its straight bar get their own outline masks
	-- (Art/UIKit/flat_8dec/*_rainbow_edge.png, same SliceCenter as FLAT12.rect); the v12 painted art keeps the old one
	local flat = body and body:GetAttribute("Flat12")
	local edgeImg = if flat and body:GetAttribute("FlatBar") then "rbxassetid://89212954896526"
		elseif flat then "rbxassetid://135683637703429" else "rbxassetid://115966604512097"
	e = New("ImageLabel", { Name = "Rainbow12", BackgroundTransparency = 1, Image = edgeImg,
		ScaleType = Enum.ScaleType.Slice, SliceCenter = if flat then FLAT12.rect else Rect.new(110, 140, 890, 150), Size = UDim2.fromScale(1, 1),
		ZIndex = (if body then body.ZIndex else gui.ZIndex) + 1, Parent = gui })
	local g = New("UIGradient", { Name = "Rainbow", Color = rainbow12(0, 8), Parent = e })
	local function sc()
		if body and body:IsA("ImageLabel") then e.SliceScale = body.SliceScale end
	end
	if body and body:IsA("ImageLabel") then body:GetPropertyChangedSignal("SliceScale"):Connect(sc) end
	sc()
	fancy12[e] = { t = 0, on = true, off = {}, conveyor = g }
	start12()
	return e
end
function Kit.RainbowEdgeOff(gui: GuiObject)
	local e = gui:FindFirstChild("Rainbow12")
	if e then e.Visible = false end
end
-- (v12 fancy end)
function Kit.SetTagColor(tag: GuiObject, color: Color3)
	paintTag(tag, tag:FindFirstChild("Text"), color)
end
function Kit.Tag(text: string, color: Color3, props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	props.Size = props.Size or UDim2.fromOffset(0, 18)
	if not props.AutomaticSize then props.AutomaticSize = Enum.AutomaticSize.X end
	props.BackgroundColor3 = nil
	props.ImageColor3 = nil
	local h = props.Size.Y.Offset
	local z = props.ZIndex
	local tag = New("Frame", props, {
		New("UICorner", { CornerRadius = Theme.Corner.Tag }),
	})
	Kit.Badge(tag, nil, { z = z, edge = math.clamp(h * 0.1, 1.5, 2.5) })
	tag.BadgeShade.Color = TAG_SHADE
	local pad = opts.pad or math.max(5, math.floor(h * 0.34))
	local iconSize = math.floor(h * 0.8)
	local bigSize = opts.textSize or math.max(14, math.floor(h * 0.78))
	local smallSize = math.max(10, opts.minWord or 0, math.floor(bigSize * 0.72)) -- (opts.minWord: the word's floor, e.g. aura perk chips stay 14+ px on a phone)
	local plainSize = opts.textSize or math.max(11, math.floor(h * 0.66))
	local word = Kit.Text({ Name = "Text", Text = "", Font = "Title", TextSize = plainSize, TextColor3 = WHITE,
		Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = z, Parent = tag })
	word:SetAttribute("KeepColor", true)
	word:SetAttribute("AllowSmall", true)
	word.RichText = true
	local padding = New("UIPadding", { PaddingLeft = UDim.new(0, pad), PaddingRight = UDim.new(0, pad), Parent = word })
	local iconLabel = nil
	local function setIcon(name: string?)
		if iconLabel then iconLabel:Destroy() iconLabel = nil end
		if name then
			local art = TAG_ICON3D and TAG_ICON3D[name]
			iconLabel = Pieces.Icon(name, WHITE, { Name = "Icon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, pad - 2, 0.5, 0),
				Size = UDim2.fromOffset(iconSize, iconSize), ZIndex = (z or 1) + 1, Parent = tag })
			iconLabel:SetAttribute("KeepColor", true)
			if art then iconLabel.Image = art iconLabel.ImageColor3 = WHITE else iconLabel:SetAttribute("Flat", true) iconLabel.ImageColor3 = tag:GetAttribute("TagInk") or WHITE end
		end
		padding.PaddingLeft = UDim.new(0, if name then pad + iconSize - 1 else pad)
	end
	local raw = ""
	local shrink = 0 -- (MaxWidth: the sizes step down until the tag fits)
	local wordDropped = false -- (opts.dropWord: last step on a narrow card = stat icon + big number, the word goes)
	local function render()
		local big, small, plain = math.max(opts.minNumber or 9, bigSize - shrink), math.max(opts.minWord or 8, smallSize - shrink), math.max(opts.minWord or 8, plainSize - shrink)
		local number, rest = string.match(raw, "^([%+%-]?[%d%.,]+[%%xXKMBT]*)%s+(.+)$")
		if number and wordDropped then
			word.TextSize = big
			word.Text = string.format('<font size="%d">%s</font>', big, esc(number)) -- (a font tag, so format() keeps raw and the icon)
		elseif number then
			word.TextSize = big
			word.Text = string.format('%s <font size="%d">%s</font>', esc(number), small, esc(rest))
		else
			word.TextSize = if string.match(raw, "^[%+%-x#]?[%d%.,]+[%%xXKMBT]*$") then big else plain
		end
	end
	local function format()
		local now = word.Text
		if string.find(now, "<font", 1, true) then return end
		raw = now
		if opts.icon ~= false then setIcon(opts.icon or (opts.icons and opts.icons[string.match(string.upper(raw), "(%u+)$") or ""]) or tagIcon(raw)) end -- (opts.icons: the caller's own last-word -> icon map)
		render()
	end
	word:GetPropertyChangedSignal("Text"):Connect(format)
	word.Text = text
	format()
	-- (a caller that has only so much room sets tag:SetAttribute("MaxWidth", px): the number and word step down to fit,
	-- whole words on one line, never wrapped or cut)
	local fitting = false
	local function fit()
		local maxW = tag:GetAttribute("MaxWidth")
		if fitting or type(maxW) ~= "number" then return end
		fitting = true
		task.defer(function()
			shrink = 0
			wordDropped = false
			if iconLabel then iconLabel.Visible = true padding.PaddingLeft = UDim.new(0, pad + iconSize - 1) end
			render()
			-- (order: the words step down a little, then the icon goes (the words stay readable), then smaller still)
			for _ = 1, 12 do
				task.wait()
				if not tag.Parent then break end
				local scale = if h > 0 and tag.AbsoluteSize.Y > 0 then tag.AbsoluteSize.Y / h else 1
				if tag.AbsoluteSize.X / scale <= maxW then break end
				if wordDropped then break end
				if opts.dropWord and opts.iconFirst and iconLabel and not iconLabel.Visible and string.match(raw, "^[%+%-]?[%d%.,]+[%%xXKMBT]*%s+.+$") then
					wordDropped = true
					iconLabel.Visible = true
					padding.PaddingLeft = UDim.new(0, pad + iconSize - 1)
					render()
					continue
				end
				if (shrink < 2 and not opts.iconFirst) or not (iconLabel and iconLabel.Visible) then
					shrink += 1
					render()
				else
					iconLabel.Visible = false
					padding.PaddingLeft = UDim.new(0, pad)
				end
			end
			fitting = false
		end)
	end
	tag:GetAttributeChangedSignal("MaxWidth"):Connect(fit)
	word:GetPropertyChangedSignal("Text"):Connect(function() if tag:GetAttribute("MaxWidth") and not fitting then fit() end end)
	paintTag(tag, word, color)
	word:GetPropertyChangedSignal("TextColor3"):Connect(function()
		local c = word.TextColor3
		local ink = tag:GetAttribute("TagInk")
		if c ~= ink then paintTag(tag, word, c) end
	end)
	return tag
end

-- (7 Dec, owner: "RARE EPIC LEGENDARY frames look placeholder too") a rarity tag: a Kit.Badge in the rarity's colour with its
-- edge in that colour's dark shade, white stroked word (optional star in front); top rarities (opts.top) get a slow shine
-- sweep (every ~3 s, off under reduced motion). props go on the tag (Position, AnchorPoint, Size = (0, h), ZIndex, Parent).
-- opts: top, star, textSize, textColor, noStroke, pad. Returns tag, word.
function Kit.RarityTag(text: string, color: Color3, props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	props.Size = props.Size or UDim2.fromOffset(0, 18)
	props.AutomaticSize = Enum.AutomaticSize.X
	props.Name = props.Name or "Rarity"
	local h = props.Size.Y.Offset
	local z = props.ZIndex or 1
	local tag = New("Frame", props, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	Kit.Badge(tag, color, { z = z, edge = math.clamp(h * 0.11, 2, 3) })
	-- (bright: the colour stays full on the top 55%, only a short lip darkens; edge = the kit's near-black, like Coach Dex)
	tag.BadgeShade.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.55, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.8, Color3.fromRGB(238, 238, 238)), ColorSequenceKeypoint.new(0.84, Color3.fromRGB(196, 196, 196)), ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 186, 186)) })
	tag.BackgroundColor3 = color
	if Kit.IsLime(color) then Kit.Lime(tag) end -- (v11 lime)
	-- (the words in their own row, so the painted rim covers the whole tag)
	local row = New("Frame", { Name = "Content", BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, h),
		ZIndex = z + 1, Parent = tag }, {
		New("UIPadding", { PaddingLeft = UDim.new(0, opts.pad or math.floor(h * 0.42)), PaddingRight = UDim.new(0, opts.pad or math.floor(h * 0.42)) }),
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	if opts.star then
		Pieces.Icon("star", Color3.new(1, 1, 1), { Size = UDim2.fromOffset(math.floor(h * 0.66), math.floor(h * 0.66)), LayoutOrder = 1, ZIndex = z + 1, Parent = row })
	end
	local word = Kit.Text({ Name = "Text", Text = text, Font = "Title", TextSize = opts.textSize or math.floor(h * 0.62), TextColor3 = opts.textColor or Color3.new(1, 1, 1),
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, h), ZIndex = z + 2, LayoutOrder = 2, Parent = row })
	local stroke = word:FindFirstChild("TextStroke")
	if stroke and stroke:IsA("UIStroke") then
		if opts.noStroke then stroke:Destroy() else
			stroke.Color = color:Lerp(Color3.new(0, 0, 0), 0.75)
			stroke.Thickness = math.max(stroke.Thickness, 1.5)
			stroke.Transparency = 0
		end
	end
	if opts.top and not Theme.ReducedMotion() then
		local shine = New("Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = z, Parent = tag }, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local sweep = New("UIGradient", { Name = "Sweep", Rotation = 20, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.5),
			NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = shine })
		game:GetService("TweenService"):Create(sweep, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 2.4),
			{ Offset = Vector2.new(1, 0) }):Play()
	end
	return tag, word
end

-- (prompt 37 / 40) RewardTile: the trainer tile formula. A tile tinted in the item's colour with the hex mesh, a 4 px
-- outline in that colour + a 2 px dark inner ring + a soft outer glow, the art BIG, the name in white stroked chunky
-- text, an optional small line (rarity / requirement) in the colour, and a chunky pill at the bottom (price / state).
-- Returns tile (a button), api: { art, name, sub, pill, pillText, check, SetColor(c), SetState(state, text?), SetPill(text, color?) }
-- States: "normal", "equipped" (gold glow + gold check), "owned" (dimmed ~50%, a small green OWNED pill + check),
-- "locked" (dark, the art a black silhouette with a rim in the colour, the requirement as a dark pill).
-- (prompt 54, 23 Oct) Picking an item tile: a quick bounce (1 -> 0.92 -> 1.06 -> 1, ~0.25 s, back-out) and a soft "select"
-- click (Config.Sounds Select: low, ±5% pitch); detail (optional) slides and fades in (0.15 s). The bounce rides on the
-- tile's own UIScale if it has one (a gui uses one UIScale), else its own "SelectScale".
local selectRuns = setmetatable({}, { __mode = "k" })
function Kit.SelectFeedback(gui: GuiObject, detail: GuiObject?, quiet: boolean?)
	if not quiet then require(script.Parent.Parent.Audio).PlayUI("Select") end
	local scale = gui:FindFirstChildOfClass("UIScale") or New("UIScale", { Name = "SelectScale", Parent = gui })
	local token = (selectRuns[gui] or 0) + 1
	selectRuns[gui] = token
	local base = scale:GetAttribute("SelectBase") or scale.Scale
	scale:SetAttribute("SelectBase", base)
	task.spawn(function()
		local steps = { { 0.92, 0.06, Enum.EasingStyle.Quad }, { 1.06, 0.09, Enum.EasingStyle.Quad }, { 1, 0.1, Enum.EasingStyle.Back } }
		for _, step in ipairs(steps) do
			if selectRuns[gui] ~= token then return end
			Theme.Tween(scale, { Scale = base * step[1] }, step[2], step[3])
			task.wait(step[2])
		end
		if selectRuns[gui] == token then scale:SetAttribute("SelectBase", nil) end
	end)
	if detail then Kit.DetailIn(detail) end
end
-- a detail panel's new content: a short slide (8 px from the right) and fade in, 0.15 s
function Kit.DetailIn(detail: GuiObject)
	local home = detail:GetAttribute("HomePosition")
	if typeof(home) ~= "UDim2" then
		home = detail.Position
		detail:SetAttribute("HomePosition", home)
	end
	detail.Position = home + UDim2.fromOffset(8, 0)
	Theme.Tween(detail, { Position = home }, 0.15, Enum.EasingStyle.Quad)
	-- (23 Oct) the fade is a cover in the panel's own color that clears. Theme.Fade kept the transparencies it recorded the
	-- first time, so a later pick got the first pick's look back (a dim mini tile on MY TRAINERS). A see-through detail
	-- only slides.
	if detail.BackgroundTransparency >= 1 then return end
	local cover = detail:FindFirstChild("DetailCover")
	if not cover then
		cover = New("Frame", { Name = "DetailCover", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 60, Parent = detail })
		local corner = detail:FindFirstChildOfClass("UICorner")
		if corner then corner:Clone().Parent = cover end
	end
	cover.BackgroundColor3 = detail.BackgroundColor3
	cover.BackgroundTransparency = 0
	Theme.Tween(cover, { BackgroundTransparency = 1 }, 0.15, Enum.EasingStyle.Quad)
end

function Kit.RewardTile(color: Color3, props: { [string]: any }?)
	props = props or {}
	props.BackgroundColor3 = Color3.new(1, 1, 1)
	props.BackgroundTransparency = 0
	props.AutoButtonColor = false
	props.Text = ""
	local tile = New("TextButton", props, {
		New("UICorner", { CornerRadius = UDim.new(0, 12) }),
		New("UIStroke", { Name = "Border", Thickness = 3.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Name = "Tint", Rotation = 90 }),
	})
	local ring = New("Frame", { Name = "Ring", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4), Parent = tile }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIStroke", { Color = Colors.Outline, Thickness = 2, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local _ = ring
	local hex = New("ImageLabel", { Name = "Hex", BackgroundTransparency = 1, Image = Theme.HexImage, ScaleType = Enum.ScaleType.Tile, TileSize = Theme.HexTile,
		ImageTransparency = Theme.HexAlpha, Size = UDim2.fromScale(1, 1), Parent = tile }, { New("UICorner", { CornerRadius = UDim.new(0, 12) }) })
	local glow = New("Frame", { Name = "Glow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 8, 1, 8), Parent = tile }, {
		New("UICorner", { CornerRadius = UDim.new(0, 15) }),
		New("UIStroke", { Name = "Stroke", Thickness = 4, Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local art = New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.new(0.82, 0, 0.6, 0), ScaleType = Enum.ScaleType.Fit, ZIndex = 2, Parent = tile })
	local name = Kit.Text({ Name = "Name", Text = "", Font = "Chunky", TextSize = 15, Upper = true, AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -30), Size = UDim2.new(1, -10, 0, 17), ZIndex = 3, Parent = tile })
	Kit.Fit(name, 15, 11)
	local sub = Kit.Text({ Name = "Sub", Text = "", Font = "Chunky", TextSize = 11, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -46),
		Size = UDim2.new(1, -10, 0, 12), Visible = false, ZIndex = 3, Parent = tile })
	local pill = New("Frame", { Name = "Pill", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(0.8, 0, 0, 22),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = tile }, {
		New("UICorner", { CornerRadius = UDim.new(0, 7) }),
		New("UIStroke", { Name = "Edge", Color = Colors.Outline, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Name = "Gloss", Rotation = 90 }),
	})
	local pillText = Kit.Text({ Name = "Text", Text = "", Font = "Chunky", TextSize = 14, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = pill })
	Kit.Fit(pillText, 14, 10)
	tile.Activated:Connect(function() Kit.SelectFeedback(tile) end) -- (prompt 54)
	local check = New("Frame", { Name = "Check", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 5), Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = Colors.Green, Visible = false, ZIndex = 5, Parent = tile }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UIStroke", { Color = Colors.Outline, Thickness = 1.5 }),
	})
	Pieces.Icon("check", Colors.Text, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 12), ZIndex = 6, Parent = check })
		:SetAttribute("KeepColor", true)
	local api = { art = art, name = name, sub = sub, pill = pill, pillText = pillText, check = check, color = color, state = "normal" }
	local function paintPill(c: Color3)
		pill.Gloss.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c:Lerp(Color3.new(1, 1, 1), 0.35)),
			ColorSequenceKeypoint.new(0.75, c),
			ColorSequenceKeypoint.new(0.76, c:Lerp(Color3.new(0, 0, 0), 0.4)),
			ColorSequenceKeypoint.new(1, c:Lerp(Color3.new(0, 0, 0), 0.4)),
		})
	end
	local function paint()
		local c, state = api.color, api.state
		local dark = state == "locked"
		local base = if dark then Color3.fromHex("#151518") else c:Lerp(Color3.fromHex("#141417"), 0.72)
		tile.Tint.Color = ColorSequence.new(base:Lerp(Color3.new(1, 1, 1), 0.06), base:Lerp(Color3.new(0, 0, 0), 0.35))
		hex.ImageColor3 = if dark then Color3.fromHex("#8A868F") else c -- (prompt 44: the mesh in the tile's colour)
		local edge = if state == "equipped" then Colors.Gold elseif dark then c:Lerp(Color3.fromHex("#2C2C31"), 0.6) else c
		tile.Border.Color = edge
		glow.Stroke.Color = edge
		glow.Visible = not dark and state ~= "owned"
		glow.Stroke.Transparency = if state == "equipped" then 0.45 else 0.72
		-- (locked: the art dimmed dark; the shop / aura art has its own square backdrop, so a pure black silhouette would be a box)
		art.ImageColor3 = if dark then Color3.fromRGB(80, 78, 86) else Color3.new(1, 1, 1)
		art.ImageTransparency = if state == "owned" then 0.5 else 0
		name.TextTransparency = if state == "owned" then 0.4 else 0
		sub.TextColor3 = c
		check.Visible = state == "owned" or state == "equipped"
		check.BackgroundColor3 = if state == "equipped" then Colors.Gold else Colors.Green
	end
	function api.SetColor(_, c: Color3)
		api.color = c
		paint()
	end
	-- the pill: text on a colour (a price in the tile's colour, OWNED green, EQUIPPED grey, a requirement dark)
	function api.SetPill(_, text: string, c: Color3?)
		pillText.Text = string.upper(text)
		paintPill(c or api.color)
		pill.Edge.Color = Colors.Outline
		pill.Visible = text ~= ""
	end
	-- a requirement ("ALTER 5", "LVL 25"): a dark pill with an outline in the tile's colour
	function api.SetRequirement(_, text: string)
		api:SetPill(text, Color3.fromHex("#1E1E21"))
		pill.Edge.Color = api.color
	end
	function api.SetState(_, state: string, text: string?)
		api.state = state
		paint()
		if state == "owned" then
			api:SetPill(text or "Owned", Colors.Green)
			pill.Size = UDim2.new(0.6, 0, 0, 20)
		elseif state == "equipped" then
			api:SetPill(text or "Equipped", Color3.fromHex("#55525A"))
			pill.Size = UDim2.new(0.8, 0, 0, 22)
		elseif state == "locked" then
			api:SetPill(text or "Locked", Color3.fromHex("#2C2C31"))
			pill.Size = UDim2.new(0.86, 0, 0, 22)
		else
			pill.Size = UDim2.new(0.8, 0, 0, 22)
			if text then api:SetPill(text) end
		end
	end
	Theme.BindPress(tile)
	paint()
	return tile, api
end

function Kit.Card(props: { [string]: any }?, children: { Instance }?)
	props = props or {}
	props.Piece = props.Piece or "card"
	return Theme.Panel(props, children)
end

-- A rounded square in a glossy color with a white icon (quest rows, smoothie items, toasts).
function Kit.IconTile(icon: string, color: Color3, size: number, props: { [string]: any }?)
	props = props or {}
	icon = IconArt[icon] or icon
	props.Size = UDim2.fromOffset(size, size)
	-- (owner, 22 Oct) an item picture: just the picture, as big as the tile (no coloured tile behind it)
	if type(icon) == "string" and string.sub(icon, 1, 13) == "rbxassetid://" then
		props.BackgroundTransparency = 1
		props.ImageColor3 = nil
		local holder = New("Frame", props)
		Pieces.Icon(icon, nil, { Size = UDim2.fromScale(1, 1), Parent = holder })
		return holder
	end
	props.BackgroundColor3 = Color3.new(1, 1, 1)
	props.ImageColor3 = nil
	local tile = New("Frame", props, {
		New("UICorner", { CornerRadius = UDim.new(0, math.max(6, math.floor(size * 0.22))) }),
		New("UIStroke", { Name = "Border", Color = Colors.Outline, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Name = "Gloss", Rotation = 90, Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.15), color:Lerp(Color3.new(0, 0, 0), 0.25)) }),
	})
	Pieces.Icon(icon, Colors.Text, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.58, 0.58), Parent = tile }):SetAttribute("KeepColor", true)
	return tile
end
function Kit.SetTileColor(tile, color: Color3)
	local gloss = tile:FindFirstChild("Gloss")
	if gloss then gloss.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.15), color:Lerp(Color3.new(0, 0, 0), 0.25)) end
end

-- Player pictures (owner, 14 Oct): the player's real Roblox avatar headshot (Players:GetUserThumbnailAsync, HeadShot
-- 150x150) as a simple circle: plain dark #1D191B behind it, a thin 1px white border at 88% transparency. No ring, no
-- gradient, no glow, no generic person icon. While it loads only the dark circle shows; if it fails, the first letter of
-- the player's name in light gray. Used everywhere a player picture appears (menu card, leaderboards, posing vote,
-- spot requests, crew).
Kit.HeadshotLook = { Back = Color3.fromHex("#1C1C1F"), Border = Color3.new(1, 1, 1), BorderTransparency = 0.88, Letter = Color3.fromHex("#C9C2C4") }
local headshotCache: { [number]: string } = {}
function Kit.ApplyHeadshot(image: ImageLabel, userId: number?, name: string?)
	local look = Kit.HeadshotLook
	image.BackgroundColor3 = look.Back
	image.BackgroundTransparency = 0
	image.BorderSizePixel = 0
	image.ScaleType = Enum.ScaleType.Crop
	image.Image = ""
	-- (owner, 27 Oct: optimization) a picture's own UICorner is used (the leaderboard heads have one: a second one was added
	-- to each), and the letter (a TextScaled label: costly) is only made when it has to show
	local corner = image:FindFirstChild("HeadshotCorner") or image:FindFirstChildOfClass("UICorner")
		or New("UICorner", { Name = "HeadshotCorner", CornerRadius = UDim.new(1, 0), Parent = image })
	corner.CornerRadius = UDim.new(1, 0)
	if not image:FindFirstChild("HeadshotBorder") then
		New("UIStroke", { Name = "HeadshotBorder", Color = look.Border, Transparency = look.BorderTransparency, Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = image })
	end
	local initial = string.upper(string.sub(tostring(name or ""), 1, 1))
	local function showLetter()
		local letter = image:FindFirstChild("Letter") :: TextLabel?
		if not letter then
			letter = New("TextLabel", { Name = "Letter", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", TextScaled = true,
				FontFace = Theme.UIFonts.BodyBold, TextColor3 = look.Letter, Parent = image }, {
				New("UIPadding", { PaddingTop = UDim.new(0.24, 0), PaddingBottom = UDim.new(0.24, 0) }),
			}) :: TextLabel
		end
		(letter :: TextLabel).Text = initial;
		(letter :: TextLabel).Visible = true
	end
	local oldLetter = image:FindFirstChild("Letter")
	if oldLetter then (oldLetter :: TextLabel).Visible = false end
	image:SetAttribute("HeadshotUser", userId or 0)
	if type(userId) ~= "number" or userId <= 0 then
		showLetter() -- (an NPC or unknown player: the letter)
		return
	end
	if headshotCache[userId] then
		image.Image = headshotCache[userId]
		return
	end
	task.spawn(function()
		local ok, content, ready = pcall(Players.GetUserThumbnailAsync, Players, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if image:GetAttribute("HeadshotUser") ~= userId then return end -- (reused for someone else meanwhile)
		if ok and ready ~= false and type(content) == "string" and content ~= "" then
			headshotCache[userId] = content
			image.Image = content
		else
			showLetter()
		end
	end)
end

function Kit.Headshot(userId: number?, name: string?, size: number, props: { [string]: any }?)
	props = props or {}
	props.Name = props.Name or "Headshot"
	props.Size = props.Size or UDim2.fromOffset(size, size)
	local image = New("ImageLabel", props) :: ImageLabel
	Kit.ApplyHeadshot(image, userId, name)
	return image
end

-- Grade badges (owner's final kit: the rank letter on a small gold plate, mockup 07_physique). Kit.GradeColors stays for
-- screens that tint other things by grade.
-- (owner, 5 Nov) the one grade ladder (Theme.GradeColors: D grey, C green, B blue, A purple, S gold)
Kit.GradeColors = Theme.GradeColors
-- (prompt 37 / 40) RankBadge: a small chunky square with the rank letter: a metal face (S gold, A silver, B bronze,
-- C grey, D dark iron), a dark outline, a thicker darker bottom edge, the letter white chunky with a dark stroke, a soft
-- glow in its colour on S and A.
-- (owner, 5 Nov: "replace the current bronze/grey badges") the badge faces follow the grade ladder: the ladder colour lit
-- at the top, deeper at the bottom (S gold also glows and shines)
local RANK_METAL = {}
for grade, color in pairs(Theme.GradeColors) do
	RANK_METAL[grade] = { color:Lerp(Color3.new(1, 1, 1), 0.35), color:Lerp(Color3.new(0, 0, 0), 0.25) }
end
local function paintRank(badge, grade: string)
	local metal = RANK_METAL[string.sub(grade, 1, 1)] or RANK_METAL.C
	local top, bottom = metal[1], metal[2]
	local lip = bottom:Lerp(Color3.new(0, 0, 0), 0.45)
	badge.Gloss.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(0.799, bottom),
		ColorSequenceKeypoint.new(0.8, lip),
		ColorSequenceKeypoint.new(1, lip),
	})
	local glow = badge:FindFirstChild("RankGlow")
	if glow then
		local first = string.sub(grade, 1, 1)
		glow.Visible = first == "S" -- (5 Nov: only S glows / shines now)
		glow.Stroke.Color = top
	end
end
function Kit.GradeBadge(grade: string, size: number, props: { [string]: any }?)
	props = props or {}
	props.Size = UDim2.fromOffset(size, size)
	props.BackgroundColor3 = Color3.new(1, 1, 1)
	local radius = math.max(5, math.floor(size * 0.22))
	local badge = New("Frame", props, {
		New("UICorner", { CornerRadius = UDim.new(0, radius) }),
		New("UIStroke", { Name = "Border", Color = Colors.Outline, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("UIGradient", { Name = "Gloss", Rotation = 90 }),
	})
	New("Frame", { Name = "RankGlow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 6, 1, 6), Visible = false, Parent = badge }, {
		New("UICorner", { CornerRadius = UDim.new(0, radius + 3) }),
		New("UIStroke", { Name = "Stroke", Thickness = 3, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	Kit.Text({ Name = "Letter", Text = grade, Font = "Chunky", TextSize = math.floor(size * 0.62), Position = UDim2.fromOffset(0, -math.floor(size * 0.06)),
		Size = UDim2.fromScale(1, 1), Parent = badge })
	paintRank(badge, grade)
	return badge
end
function Kit.SetGrade(badge, grade: string)
	local letter = badge:FindFirstChild("Letter")
	if letter then letter.Text = grade end
	if badge:FindFirstChild("Gloss") then paintRank(badge, grade) end
end

-- ON / OFF button (mockup 10): green ON, gray OFF. Returns button, set(on).
function Kit.Toggle(on: boolean, onChanged: (boolean) -> (), props: { [string]: any }?)
	props = props or {}
	-- (prompt 40, mockup settings: ON is gold, OFF dark)
	local button = Kit.Button(on and "Gold" or "Quiet", on and "On" or "Off", props, { width = props.Size and props.Size.X.Offset or 60, height = props.Size and props.Size.Y.Offset or 30 })
	local state = on
	local function set(value: boolean)
		state = value
		Kit.SetButton(button, value and "Gold" or "Quiet", value and "On" or "Off")
	end
	button.Activated:Connect(function()
		set(not state)
		onChanged(state)
	end)
	return button, set
end

-- value 0..100; onChanged(value) while dragging
function Kit.Slider(value: number, onChanged: (number) -> (), props: { [string]: any }?)
	props = props or {}
	local kitKnob = props.KitKnob -- (9 Dec) a small gold kit button as the handle (the round knob reads as a placeholder)
	props.KitKnob = nil
	props.Size = props.Size or UDim2.fromOffset(120, 22)
	props.BackgroundTransparency = 1
	local frame = New("Frame", props)
	local track, setFill = Kit.Bar(Colors.Teal, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 10), Parent = frame })
	local knob
	if kitKnob then
		knob = Kit.Button("Gold", "", { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = frame }, { width = 14, height = 24 })
		knob.Active = false
		knob.Interactable = false -- (a press on the handle reaches the slider: dragging starts on it)
		if knob:IsA("GuiButton") then knob.AutoButtonColor = false end
		for _, d in knob:GetDescendants() do
			if d:IsA("GuiButton") then d.Interactable = false end
		end
	else
		knob = New("Frame", { Name = "Knob", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Colors.Text, ZIndex = 3, Parent = frame }, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", { Color = Colors.Outline, Thickness = 2 }),
		})
	end
	local current = value
	local function set(v: number)
		current = math.clamp(math.floor(v + 0.5), 0, 100)
		setFill(current / 100)
		knob.Position = UDim2.new(current / 100, 0, 0.5, 0)
	end
	set(value)
	local dragging = false
	local function fromInput(input)
		local x = (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		set(x * 100)
		onChanged(current)
	end
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			fromInput(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then fromInput(input) end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
	frame.Active = true
	return frame, set
end

-- Tabs (owner's final kit): the active tab is a gold CTA, the others FLAT (no bevel, darker, gray text) so the gold pops.
-- tabs = { { id = "Passes", text = "Passes" }, ... }; onSelect(id). Returns row, select(id).
function Kit.Tabs(tabs, onSelect: (string) -> (), props: { [string]: any }?)
	props = props or {}
	local h = props.Size and props.Size.Y.Offset or 30
	props.Size = UDim2.fromOffset(0, h)
	props.AutomaticSize = Enum.AutomaticSize.X
	props.BackgroundTransparency = 1
	local row = New("Frame", props, { Theme.List(Horizontal, 6, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
	local items = {}
	-- (prompt 39b) a tab with `lock` ("<menu>/<tab>", Config/Guides.TabLocks) stays visible; while it's locked (UIBus.IsLocked,
	-- GuideClient) it's dimmed with a grey padlock and a tap shakes it and shows the teaser instead of opening it
	local UIBus = require(script.Parent:WaitForChild("UIBus"))
	local function isLocked(item): boolean
		return item.lock ~= nil and UIBus.IsLocked ~= nil and UIBus.IsLocked(item.lock) == true
	end
	local selected = nil
	local function paintLocks()
		for _, item in ipairs(items) do
			local locked = isLocked(item)
			item.padlock.Visible = locked
			if item.label then item.label.TextTransparency = if locked then 0.45 else 0 end
			item.button.BackgroundTransparency = if locked then 0.35 else 0
		end
	end
	-- (18 Dec, owner on Coach Dex: "cant see all tabs"; the picked PLATES read as the dimmest tab) the "Tab" style turned
	-- the words near-black but left the face dark grey: dark on dark. The picked tab is now an ember face with white
	-- words; the others keep the dark face with light-grey words (calmer, never dimmer than the picked one)
	local EMBER = ColorSequence.new(Color3.fromHex("#F58A55"), Color3.fromHex("#D4552C"))
	local function select(id: string)
		selected = id
		for _, item in ipairs(items) do
			local on = item.id == id
			Theme.SetButtonStyle(item.button, on and "Tab" or "Flat") -- (active = gold fill only, no ring)
			if item.light then item.light.Color = if on then EMBER else item.flatLight end
			if item.label then
				item.label.TextColor3 = if on then Color3.fromHex("#FFFFFF") else Color3.fromHex("#D3D8DE")
				item.label:SetAttribute("KeepColor", true)
			end
		end
		paintLocks()
	end
	for order, tab in ipairs(tabs) do
		local button, label = Kit.Button("Flat", tab.text, { Name = tab.id, LayoutOrder = order, Parent = row },
			{ height = h, textSize = math.floor(h * 0.5), tab = true })
		-- (30 Nov, text look: a tab is a label, so upright; italic is for titles, buttons and hype words)
		if label then label.FontFace = Theme.Fonts.Chunky; label:SetAttribute("KeepFont", true) end
		-- (30 Nov, store r3: the other tabs read as small links beside the active one) every tab is at least this wide
		New("UISizeConstraint", { Name = "TabMin", MinSize = Vector2.new(66, 0), Parent = button })
		local padlock = Pieces.Icon("lock", Color3.fromHex("#8A878F"), { Name = "Padlock", LayoutOrder = 0, Size = UDim2.fromOffset(math.floor(h * 0.45), math.floor(h * 0.45)),
			Visible = false, Parent = button })
		padlock:SetAttribute("KeepColor", true)
		local item = { id = tab.id, button = button, label = label, padlock = padlock, lock = tab.lock }
		for _, d in ipairs(button:GetDescendants()) do
			if d:IsA("UIGradient") and d.Name == "Light" then item.light, item.flatLight = d, d.Color break end
		end
		table.insert(items, item)
		button.Activated:Connect(function()
			if isLocked(item) then
				local base = button.Position
				task.spawn(function()
					for _, dx in ipairs({ -4, 4, -3, 3, -1, 1, 0 }) do
						button.Position = base + UDim2.fromOffset(dx, 0)
						task.wait(0.035)
					end
					button.Position = base
				end)
				if UIBus.ShowLocked then UIBus.ShowLocked(item.lock) end
				return
			end
			-- (prompt 54) a lighter tick for a tab
			if selected ~= tab.id then require(script.Parent.Parent.Audio).PlayUI("TabTick") end
			select(tab.id)
			onSelect(tab.id)
		end)
	end
	if UIBus.LocksChanged then UIBus.LocksChanged.Event:Connect(paintLocks) end
	if tabs[1] then select(tabs[1].id) end
	return row, select
end

-- (prompt 39b) the first of `ids` that isn't locked ("<menu>/" .. id), or `wanted` when it's open: a menu opens there
function Kit.OpenTab(menu: string, ids: { string }, wanted: string?): string
	local UIBus = require(script.Parent:WaitForChild("UIBus"))
	local function open(id: string): boolean
		return not (UIBus.IsLocked and UIBus.IsLocked(menu .. "/" .. id))
	end
	if wanted and open(wanted) then return wanted end
	for _, id in ipairs(ids) do
		if open(id) then return id end
	end
	return wanted or ids[1]
end

------------------------------------------------------------------------
-- Modal window (owner's final kit, mockups 04-07): the header inside the panel: the TITLE (big heavy italic, uppercase),
-- the tabs right after it, then on the right the coins pill (spec.coins = true; the HUD's own coin counter hides while
-- a window is open) and the quiet X. Behind it a soft dark vignette around the panel and a light blur, so the gym stays
-- visible at the edges. The whole window is Kit.PanelScale of its mockup size and pops 0.96 -> 1 with a fade (0.18 s);
-- its CTAs shine once as it opens.
------------------------------------------------------------------------
-- spec: { name, title, icon? (unused in this kit), width, height (mockup px), tabs?, onTab?, onClose?, onOpen?,
--         displayOrder?, noTitle?, coins? }
-- Returns modal = { gui, root, group, panel, body, title, closeButton, coins?, open(), close(), isOpen(), selectTab(id),
-- setTitle(text) }.
-- (12 Nov, SHORTER CHAPTER 1: "no window opens by itself while the player is training") a window asked to open while the
-- player is on a machine and hasn't just tapped something (REP / PUMP taps don't count) waits until they get off.
local lastAskAt = 0
if game:GetService("RunService"):IsClient() and Players.LocalPlayer then
	local REP_KEYS = { [Enum.KeyCode.Space] = true, [Enum.KeyCode.ButtonA] = true }
	UserInputService.InputBegan:Connect(function(input, processed)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Keyboard or kind == Enum.UserInputType.Gamepad1 then
			if not REP_KEYS[input.KeyCode] then lastAskAt = os.clock() end
			return
		end
		if not processed or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
		-- a tap on the UI: not the REP / PUMP buttons (tapped many times a second while lifting)
		local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
		local ok, hits = pcall(function() return playerGui:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y) end)
		local top = ok and hits and hits[1]
		local hud = top and top:FindFirstAncestor("MachineHud")
		local rep = hud and (top.Name == "Rep" or top.Name == "Pump" or top:FindFirstAncestor("Rep") or top:FindFirstAncestor("Pump"))
		if not rep then lastAskAt = os.clock() end
	end)
end
local function training(): boolean
	local ok, UIBus = pcall(require, script.Parent:WaitForChild("UIBus"))
	return ok and UIBus.Training == true
end

local openModals = 0
local blur = nil
local screenHolds = 0 -- (v12g) full-screen screens (LimitedShop) hold the HUD aside like a window, without the blur
local function setBlur(on: boolean)
	openModals = math.max(0, openModals + (on and 1 or -1))
	if not blur or not blur.Parent then
		blur = Lighting:FindFirstChild("ModalBlur") or New("BlurEffect", { Name = "ModalBlur", Size = 0, Parent = Lighting })
	end
	Theme.Tween(blur, { Size = (openModals - screenHolds) > 0 and Kit.BlurSize or 0 }, if openModals > 0 then 0.12 else Kit.CloseTime)
	local was = Players.LocalPlayer and Players.LocalPlayer:GetAttribute("WindowOpen") == true
	if Players.LocalPlayer then Players.LocalPlayer:SetAttribute("WindowOpen", openModals > 0) end -- (Notify hides the band, TopBar the coins)
	if was ~= (openModals > 0) then
		Kit.HudAside(openModals > 0)
		-- (7 Dec, owner's phone test: the mirror's "Look" prompt showed over its window) world prompts (default style too)
		-- hide while any kit window is open; the old setting comes back when the last one closes
		-- (15 Dec: one shared switch, PromptGate; the saved/restored value here left prompts OFF for good when a
		-- window overlapped the menu or the growth FX)
		require(script.Parent:WaitForChild("PromptGate")).Set("Window", openModals > 0)
	end
end

-- (owner, 26 Nov, the modern lobby look) while a window is open the HUD steps aside: each part fades and slides a little
-- toward its own edge (the left menu already folds by itself, SideMenu), and comes back when the last window closes.
Kit.HudAsideParts = { HudBottom = Vector2.new(0, 24), Hotbar = Vector2.new(0, 24), RightColumn = Vector2.new(24, 0),
	ActiveBoosts = Vector2.new(0, -16), TalentBar = Vector2.new(0, 24) }
function Kit.HudAside(aside: boolean)
	Kit.HudIsAside = aside
	local playerGui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then return end
	local time = if aside then 0.1 else 0.14
	for name, shift in pairs(Kit.HudAsideParts) do
		local gui = playerGui:FindFirstChild(name)
		local root = gui and gui:FindFirstChild("Root")
		if root and root:IsA("GuiObject") then
			-- (8 Dec, owner's Climb shot) the fade leaves strokes and cooldown discs (Hotbar slots) showing under a window:
			-- once faded the part hides outright, and shows again before it fades back in
			if not aside then root.Visible = true end
			Theme.Tween(root, { Position = if aside then UDim2.fromOffset(shift.X, shift.Y) else UDim2.new() }, time)
			Theme.FadeWindow(root, not aside, time)
			if aside then
				task.delay(time + 0.02, function() if Kit.HudIsAside then root.Visible = false end end)
			end
		end
	end
end
Kit.SetBlur = setBlur

local function formatInt(n: number): string
	if (tonumber(n) or 0) >= 1e6 then return require(game:GetService("ReplicatedStorage").Shared.Config.Muscles).FormatExpShort(n, 3) end -- (10 Dec, owner: "1T, not 1,000,000,000,000": 1M+ is always short)
	local s = tostring(math.floor(n))
	local sign = ""
	if string.sub(s, 1, 1) == "-" then sign, s = "-", string.sub(s, 2) end
	return sign .. string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,"))):gsub("^,", "")
end
Kit.Format = formatInt

-- 1500 -> "1.5K", 2000 -> "2K", 1200000 -> "1.2M"
function Kit.Short(n: number): string
	local function trim(x) return (string.format("%.1f", x):gsub("%.0$", "")) end
	if n >= 1e15 then return trim(n / 1e15) .. "Qa" end -- (1 Nov: trillions read 2.3T, never 2,333B)
	if n >= 1e12 then return trim(n / 1e12) .. "T" end
	if n >= 1e9 then return trim(n / 1e9) .. "B" end -- (26 Oct: the alter skins' prices)
	if n >= 1e6 then return trim(n / 1e6) .. "M" end
	if n >= 1e3 then return trim(n / 1e3) .. "K" end
	return tostring(math.floor(n))
end

Kit.TabHeight = 30
Kit.TitleHeight = 56 -- the header inside the panel (title, tabs, coins, X)
Kit.HeaderExtra = 10 -- the panel grows by this much: its header is taller than the old title row

-- the soft dark vignette behind a window: darkest at the panel, clear toward the screen edges
-- (5 Dec playtest: it faded only left-right, so its top and bottom edges showed as a big dark rounded box) now a
-- CanvasGroup fades it left-right and the shade inside fades it top-bottom: soft on all four sides
local function vignette(parent, width: number, height: number)
	local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.35),
		NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(0.75, 0.35), NumberSequenceKeypoint.new(1, 1) })
	local frame = New("CanvasGroup", { Name = "Vignette", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 8),
		Size = UDim2.fromOffset(width + 360, height + 280), BackgroundTransparency = 1, GroupTransparency = 0.3, Parent = parent }, {
		New("UIGradient", { Transparency = fade }),
		New("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Colors.Shadow, BorderSizePixel = 0 }, {
			New("UIGradient", { Rotation = 90, Transparency = fade }),
		}),
	})
	return frame
end

local activeModal = nil -- one menu at a time: opening one closes the other
-- (4 Nov) is any Kit.Modal open now? (popups that open by themselves wait for this)
-- (4 Dec) the player is on a controller right now (the last input was a gamepad)
function Kit.UsingGamepad(): boolean
	local last = UserInputService:GetLastInputType()
	return last.Name:find("^Gamepad") ~= nil
end
function Kit.ModalOpen(): boolean
	return activeModal ~= nil and activeModal.isOpen()
end
-- (v12g) a full-screen screen that is not a Kit.Modal (LimitedShop: the live 3D preview must stay sharp) takes the "one
-- menu at a time" slot: the open window closes, the HUD steps aside, world prompts hide; no blur. m = { close, isOpen }
function Kit.TakeScreen(m)
	-- (v12n) count this screen BEFORE closing the old window: otherwise the count touched 0 for a moment, the HUD's
	-- fade-back-in won over its fade-out and the right column stayed on top of LimitedShop
	screenHolds += 1
	setBlur(true)
	if activeModal and activeModal ~= m then activeModal.close() end
	activeModal = m
end
function Kit.FreeScreen(m)
	if activeModal == m then activeModal = nil end
	screenHolds = math.max(0, screenHolds - 1)
	setBlur(false)
end
-- (9 Dec, rework-the-old-a on v3401: after the trainer roll / FREE ROLL card WindowOpen stayed true, the blur stayed at 28
-- and ProximityPromptService stayed off with no window on screen: no machine prompt worked) a self-heal, checked every
-- 0.5 s outside cutscenes:
--   * a window that counts as open but whose screen has been off for 2 s closes properly (its count goes back);
--   * the open count above the windows really open (+ full-screen holds) for 2 s is set back.
-- Each heal warns with the window's name, so the cause can be found from the log.
if game:GetService("RunService"):IsClient() then
	task.spawn(function()
		local SCENES = { "RollCinematic", "TrainerStory", "IntroCutscene", "GrowthTransform", "GymReveal", "AlterTransform",
			"LaunchCinematic", "LaunchCoverReplay", "Potential", "LoadingScreen", "MenuScreen" }
		local offFor, drift = {}, 0
		while true do
			task.wait(0.5)
			local player = Players.LocalPlayer
			local pg = player and player:FindFirstChild("PlayerGui")
			local cam = workspace.CurrentCamera
			local scene = cam ~= nil and cam.CameraType == Enum.CameraType.Scriptable
			if pg and not scene then
				for _, name in ipairs(SCENES) do
					local g = pg:FindFirstChild(name)
					if g and g:IsA("LayerCollector") and g.Enabled then scene = true break end
				end
			end
			if not scene then
				local actual = screenHolds
				for _, m in ipairs(Kit.Modals) do
					if m.isOpen and m.isOpen() then
						actual += 1
						if m.gui and not m.gui.Enabled then
							offFor[m] = (offFor[m] or 0) + 0.5
							if offFor[m] >= 2 then
								offFor[m] = nil
								warn("[Kit] heal: window " .. m.gui.Name .. " was open with its screen off; closed it")
								pcall(m.close)
							end
						else
							offFor[m] = nil
						end
					else
						offFor[m] = nil
					end
				end
				if openModals > actual then drift += 0.5 else drift = 0 end
				if drift >= 2 then
					drift = 0
					warn(string.format("[Kit] heal: open count %d but %d window(s) open; set back", openModals, actual))
					openModals = actual + 1
					setBlur(false)
				end
			else
				drift = 0
			end
		end
	end)
end
-- (owner, 27 Oct: "load while its in loading screen ... inventory, coach dex, store and others") every window, so the
-- loading screen can build and draw each one once behind itself (Kit.PrewarmAll): the first real open is then instant.
-- A window's script sets modal.prewarm = function() <build its content> end (its refresh); without one it's only drawn.
-- buildOnly (the player skipped the loading screen): each window is only built, one a frame, never drawn.
Kit.Modals = {}
-- (10 Dec) after the loading screen has faded: each window's pictures download quietly, one window at a time, never
-- drawn or built (Shared/Preload.Windows), so a first open isn't blank
function Kit.PreloadWindowArt()
	local ContentProvider = game:GetService("ContentProvider")
	local i = 1
	while i <= #Kit.Modals do
		local modal = Kit.Modals[i]
		if modal.gui and modal.gui.Parent then pcall(function() ContentProvider:PreloadAsync({ modal.gui }) end) end
		i += 1
		task.wait(0.25)
	end
end
local prewarmBusy = false -- (5 Dec playtest: two passes at once left a window shrunk; one pass at a time)
function Kit.PrewarmAll(deadline: number?, buildOnly: boolean?)
	if prewarmBusy then return end
	prewarmBusy = true
	local ok, err = pcall(Kit.PrewarmPass, deadline, buildOnly)
	prewarmBusy = false
	if not ok then warn("[Kit] prewarm:", err) end
end
function Kit.PrewarmPass(deadline: number?, buildOnly: boolean?)
	for _, modal in ipairs(Kit.Modals) do
		if deadline and os.clock() > deadline then break end
		if buildOnly then
			if modal.prewarm and not modal.isOpen() then pcall(modal.prewarm) end
			task.wait()
		elseif not modal.isOpen() and modal.gui.Parent then
			if modal.prewarm then pcall(modal.prewarm) end
			-- (Prewarming: MenuClient's "hide every screen while the menu is up, bring it back at PLAY" leaves it alone, or
			-- every window popped open at PLAY)
			modal.gui:SetAttribute("Prewarming", true)
			-- (5 Dec playtest: the loading screen is see-through, so each window flashed under the logo while drawn here)
			-- drawn shrunk to a dot with no dim: its pictures still load, nobody sees it
			local root = modal.gui:FindFirstChild("Root")
			local backdrop = modal.gui:FindFirstChild("Backdrop")
			-- (a frame takes only one UIScale: use the root's own if it has one)
			local ownScale = root and root:FindFirstChildOfClass("UIScale")
			local shrink = if ownScale then nil elseif root then Instance.new("UIScale") else nil
			local scaleWas = ownScale and ownScale.Scale
			if ownScale then ownScale.Scale = 0.01 end
			if shrink then shrink.Name = "PrewarmShrink" shrink.Scale = 0.01 shrink.Parent = root end
			local dimWas = backdrop and backdrop:IsA("GuiObject") and backdrop.Visible
			if dimWas then backdrop.Visible = false end
			modal.gui.Enabled = true
			game:GetService("RunService").RenderStepped:Wait()
			game:GetService("RunService").RenderStepped:Wait()
			if shrink then shrink:Destroy() end
			-- (5 Dec playtest: a window opened as an invisible dot under the blur: two prewarm passes overlapped and the second
			-- "restored" the first one's 0.01) a shrunk root goes back to the screen scale, never to 0.01
			if ownScale and ownScale.Scale < 0.05 then ownScale.Scale = if (scaleWas or 0) > 0.05 then scaleWas else Kit.Scale() end -- (UIScale is a float: == 0.01 never matched)
			if dimWas then backdrop.Visible = true end
			if not modal.isOpen() then modal.gui.Enabled = false end
			modal.gui:SetAttribute("Prewarming", nil)
		end
	end
end
-- (14 Dec, whole-game calm pass after the v3767 HUD) Kit.Calm(root): one quiet look inside every window, whatever its
-- script drew. Kit buttons (attribute Style), product art and anything under an attribute KeepLook = true are left alone.
--   * frame outlines thicker than 2 px -> 1.5 px (thick dark rims read as loud chrome next to the calm HUD)
--   * the painted glass rim art on cards is hidden (the calm surfaces have none); the hex mesh fades to a faint texture
--   * a leftover navy / blue-black face becomes the HUD charcoal at the same brightness
local CALM_GLASS = { [Theme.Overlays.glass] = true, [Theme.Overlays.glassWhite] = true }
local function calmSkip(d: Instance, root: Instance): boolean
	local at = d.Parent
	while at and at ~= root do
		if at:GetAttribute("Style") ~= nil or at:GetAttribute("KeepLook") == true then return true end
		at = at.Parent
	end
	return d:GetAttribute("KeepLook") == true
end
local function calmNavy(c: Color3): Color3?
	local r, g, b = c.R * 255, c.G * 255, c.B * 255
	if math.max(r, g, b) > 120 or b - r < 14 or b < g then return nil end
	local v = (r + g + b) / 3 / 255
	return Color3.new(v * 0.92, v * 1.0, v * 1.08)
end
local function calmOne(d: Instance, root: Instance)
	if calmSkip(d, root) then return end
	if d:IsA("UIStroke") then
		local p = d.Parent
		local edge = p and p:IsA("GuiObject") and (d.ApplyStrokeMode == Enum.ApplyStrokeMode.Border
			or not (p:IsA("TextLabel") or p:IsA("TextButton") or p:IsA("TextBox")))
		if d.Name ~= "TextStroke" and edge and not p:IsA("GuiButton") and d.Thickness > 2 then
			d.Thickness = 1.5
		end
	elseif d:IsA("ImageLabel") then
		if d.Name == "Overlay" and CALM_GLASS[d.Image] and d.Parent and d.Parent.Name == "Depth" then
			d.Visible = false
		elseif d.Name == "Hex" and d.Parent and d.Parent.Name == "Depth" then
			d.ImageTransparency = math.max(d.ImageTransparency, 0.95)
		end
		if d.Image == "" and d.BackgroundTransparency < 1 then
			local calm = calmNavy(d.BackgroundColor3)
			if calm then d.BackgroundColor3 = calm end
		end
	elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
		local calm = calmNavy(d.BackgroundColor3)
		if calm then d.BackgroundColor3 = calm end
	end
end
function Kit.Calm(root: Instance)
	if root:GetAttribute("KeepLook") == true then return end
	for _, d in ipairs(root:GetDescendants()) do calmOne(d, root) end
	if not root:GetAttribute("CalmWatch") then
		root:SetAttribute("CalmWatch", true)
		root.DescendantAdded:Connect(function(d) task.defer(function() if d.Parent then calmOne(d, root) end end) end)
	end
end

function Kit.Modal(spec)
	local player = Players.LocalPlayer
	local gui = Theme.ScreenGui({ Name = spec.name, Enabled = false, DisplayOrder = spec.displayOrder or 30,
		Parent = player:WaitForChild("PlayerGui") })
	gui.ScreenInsets = Enum.ScreenInsets.None
	-- (18 Dec, gui-modern group 3 r3) a window's own text floor is Kit.WindowMinText (enforce, below)
	gui:SetAttribute("KitWindow", true)
	local backdrop = New("TextButton", { Name = "Backdrop", Text = "", AutoButtonColor = false, BackgroundColor3 = Colors.Shadow,
		BackgroundTransparency = Theme.Alpha.Backdrop, Size = UDim2.fromScale(1, 1), Parent = gui })
	local root = Kit.Root(gui)
	local width = spec.width or 600
	local height = (spec.height or 290) + (spec.noTitle and 0 or Kit.HeaderExtra)
	local shade = vignette(root, width * Kit.PanelScale, height * Kit.PanelScale)
	-- the group: the panel, centred a little below the middle (under the top bar)
	local group = New("Frame", { Name = "Group", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 8), Size = UDim2.fromOffset(width, height), Parent = root })
	-- (prompt 20, 21 Oct) centred in the room UNDER Roblox's top bar: on a phone the header (tabs, X) sat under the top bar's
	-- icons (coins, LVL, Daily), which took the taps
	-- (owner, 27 Oct: "the entire inventory screen looks squashed") spec.maxHeight: the panel grows taller (up to it) when the
	-- screen has the room under the top bar; the base height stays the smallest
	local function fitHeight()
		if not spec.maxHeight then return end
		local s = Kit.Scale()
		local screenH = if root.AbsoluteSize.Y > 0 then root.AbsoluteSize.Y / s else Kit.Base.Y
		local room = (screenH - Kit.UnderTopbar(root) - 24) / Kit.PanelScale
		local h = math.clamp(math.floor(room), height, spec.maxHeight + (spec.noTitle and 0 or Kit.HeaderExtra))
		Layout.Set(group, "Size", UDim2.fromOffset(width, h))
		Layout.Set(shade, "Size", UDim2.fromOffset(width * Kit.PanelScale + 360, h * Kit.PanelScale + 280))
	end
	Kit.OnTopbar(function()
		local offset = math.max(8, Kit.UnderTopbar(root) / 2)
		Layout.Set(group, "Position", UDim2.new(0.5, 0, 0.5, offset))
		Layout.Set(shade, "Position", UDim2.new(0.5, 0, 0.5, offset))
		fitHeight()
	end)
	-- (12 Nov) the screen size, not the root's own AbsoluteSize (the layout step; OnTopbar covers the scale)
	Layout.OnViewport(fitHeight)
	local pop = New("UIScale", { Parent = group })
	-- (5 Nov, MY BUILD tooltips) the panel is a (silent) button: a tap on any blank spot / text inside the window used to fall
	-- through to the backdrop and CLOSE the window (Active alone doesn't stop it). Only the X and taps outside close it now.
	local panel = Theme.Panel({ Name = "Panel", Piece = "calm_window", Size = UDim2.fromScale(1, 1), Active = true, Clickable = true, Selectable = false, Parent = group })
	-- (owner, 30 Nov: "theres still placeholder looking buttons & frames"; designers' frame recipe: the title sits on its own
	-- plate) a lit band across the top of the window with a dark edge
	if not spec.noTitle then
		New("Frame", { Name = "HeaderPlate", BackgroundColor3 = Color3.fromHex("#292D30"), BorderSizePixel = 0, Position = UDim2.fromOffset(6, 6),
			Size = UDim2.new(1, -12, 0, Kit.TitleHeight - 8), Parent = panel }, {
			New("UICorner", { CornerRadius = UDim.new(0, 9) }),
		})
	end
	-- header: TITLE, then the tabs
	local titleRow = New("Frame", { Name = "TitleRow", BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 8),
		Size = UDim2.new(1, -36, 0, Kit.TitleHeight - 14), Visible = not spec.noTitle, Parent = panel }, {
		Theme.List(Horizontal, 14, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center),
	})
	local titleIcon = Pieces.Icon(spec.icon or "star", Colors.Gold, { Name = "TitleIcon", LayoutOrder = 1, Size = UDim2.fromOffset(22, 22),
		Visible = false, Parent = titleRow })
	titleIcon:SetAttribute("KeepColor", true)
	-- (18 Dec, GUI pass group 3, ChatGPT concept g3_concept_chatgpt_1.png) every window's title has its soft 3D clay icon in
	-- front of it, the same art as the HUD tiles (Config.UI.Icon3D). The Store keeps its own STORE logo instead.
	local TITLE_ART = { Inventory = "backpack", MusclesScreen = "biceps-flexed", PumpShop = "dumbbell", DailyQuests = "calendar-days",
		Settings = "settings", Crew = "users", Trainers = "clipboard-list", ArmLadder = "trophy", Ranks = "medal", Codes = "gift" }
	do
		local icon3D = require(script.Parent.Parent:WaitForChild("Config"):WaitForChild("UI")).Icon3D or {}
		local art = icon3D[TITLE_ART[spec.name or ""] or spec.icon or ""]
		if art and spec.name ~= "Store" and not spec.noTitleArt then
			New("ImageLabel", { Name = "TitleArt", LayoutOrder = 1, BackgroundTransparency = 1, Image = art, ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(34, 34), Parent = titleRow })
		end
	end
	-- (30 Nov, text look) the title sits in its own holder so its depth copy can sit under it (a list layout can't hold one)
	local titleHolder = New("Frame", { Name = "TitleHolder", LayoutOrder = 2, BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, Kit.TitleHeight - 14), AutomaticSize = Enum.AutomaticSize.X, Parent = titleRow })
	local title = Kit.Text({ Name = "Title", Text = spec.title or "", Font = "Title", TextSize = 26, TextColor3 = Color3.fromHex("#F4EFE5"), Upper = true,
		Size = UDim2.fromOffset(0, Kit.TitleHeight - 14), AutomaticSize = Enum.AutomaticSize.X, Parent = titleHolder })
	title:SetAttribute("KeepColor", true)
	-- (30 Nov, overhaul bible, store r2) a window's title is upright Montserrat ExtraBold with no outline: heavy italic is
	-- for the logo, the main action, boss intros and achievement titles only
	title.FontFace = require(script.Parent.UIFonts).Section
	title:SetAttribute("KeepFont", true)
	for _, child in ipairs(title:GetChildren()) do
		if child:IsA("UIStroke") then child:Destroy() end
	end
	local selectTab = nil
	local tabRow = nil
	if spec.tabs then
		local _row
		_row, selectTab = Kit.Tabs(spec.tabs, spec.onTab or function() end, { Name = "Tabs", LayoutOrder = 3, Size = UDim2.fromOffset(0, Kit.TabHeight), Parent = titleRow })
		-- (14 Dec, calm pass) a lone tab only repeated the title (CODES [Codes], EMOTES [Poses]): built, never shown
		if #spec.tabs == 1 then _row.Visible = false end
		tabRow = _row
	end
	local top = spec.noTitle and 12 or Kit.TitleHeight
	local body = New("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, top),
		Size = UDim2.new(1, -28, 1, -top - 14), Parent = panel })
	-- right: the coins pill and the X
	local close = Kit.CloseButton({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), ZIndex = 5, Parent = panel })
	-- (18 Dec, group 3 concept) the window's X is the ember slab (the "Red" style draws LOADLINE's grey secondary slab)
	Theme.SetButtonStyle(close, "Go")
	-- (18 Dec, group 3 concept) the window frame is the HUD plate: graphite face, one clipped corner, the ember edge
	-- fading along the bottom and right, so windows and HUD read as one game
	do
		local ok, Loadline = pcall(require, script.Parent:WaitForChild("Loadline"))
		if ok and Loadline.HudPlate then Loadline.HudPlate(panel) end
	end
	local coins = nil
	if spec.coins then
		coins = Kit.Chip("coin", "0", { Name = "Coins", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 12),
			Size = UDim2.fromOffset(0, 34), Parent = panel })
		task.spawn(function()
			local clientData = require(Shared:WaitForChild("ClientData"))
			-- (prompt 47) a change counts up / down to the new number (~0.4 s) instead of jumping
			local shown, token = nil, 0
			local function refresh()
				local value = coins:FindFirstChild("Value")
				if not value then return end
				local target = clientData.Get().coins or 0
				if shown == nil or not gui.Enabled then
					shown = target
					value.Text = formatInt(target)
					return
				end
				token += 1
				local mine, from, started = token, shown, os.clock()
				task.spawn(function()
					while token == mine do
						local k = math.min((os.clock() - started) / 0.4, 1)
						shown = math.floor(from + (target - from) * (1 - (1 - k) ^ 2) + 0.5)
						value.Text = formatInt(shown)
						if k >= 1 then break end
						task.wait()
					end
				end)
			end
			refresh()
			clientData.Changed:Connect(function(path)
				if path[1] == "coins" then refresh() end
			end)
		end)
	end

	-- (v12q, founder: the gift picker's "GIFT NORTH STAR (LIMITED" ran under the X) a title too wide for its header
	-- shrinks to fit left of the coins pill / X (never under 16), and grows back to 30 when there is room
	local function fitTitle()
		if spec.tabs or spec.noTitle then return end
		local limit = (if coins then coins.AbsolutePosition.X else close.AbsolutePosition.X) - 10
		local room = limit - titleHolder.AbsolutePosition.X
		local w = title.AbsoluteSize.X
		if room <= 0 or w <= 0 then return end
		local want = if title.TextSize < 26 and w * 26 / title.TextSize <= room then 26 else title.TextSize
		if w > room then want = math.max(16, math.floor(title.TextSize * room / w)) end
		if want ~= title.TextSize then title.TextSize = want end
	end
	title:GetPropertyChangedSignal("Text"):Connect(function() title.TextSize = 26 Layout.Dirty(fitTitle) end)
	title:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(fitTitle) end)
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(fitTitle) end)
	Layout.Dirty(fitTitle)

	-- (18 Dec, owner on Coach Dex: "cant see all tabs": its 5th tab ran under the coins pill and the X) the tab row always
	-- fits left of the coins pill / X: step by step until it does (each tab's 66 pt minimum off, tighter padding, smaller
	-- tab words, a smaller title, and last the title's words off: the tabs and the window's icon say where you are).
	-- Never clipped, at any screen size (all in points, so a fit on one size fits on all; re-checked on every resize).
	local function fitTabs()
		if not (tabRow and tabRow.Visible) then return end
		local limit = (if coins and coins.Visible then coins.AbsolutePosition.X else close.AbsolutePosition.X) - 8
		local room = limit - tabRow.AbsolutePosition.X
		local w = tabRow.AbsoluteSize.X
		if room <= 0 or w <= 0 or w <= room then return end
		local level = (tabRow:GetAttribute("FitLevel") or 0) + 1
		if level > 5 then return end
		tabRow:SetAttribute("FitLevel", level)
		for _, b in ipairs(tabRow:GetChildren()) do
			if b:IsA("GuiObject") then
				local minSize = b:FindFirstChild("TabMin")
				if minSize and level >= 1 then minSize.MinSize = Vector2.new(0, 0) end
				local pad = b:FindFirstChildOfClass("UIPadding")
				if pad and level >= 2 then pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8) end
				if level >= 3 then
					for _, d in ipairs(b:GetDescendants()) do
						if d:IsA("TextLabel") and d.TextSize > 13 then d.TextSize = 13 end
					end
				end
			end
		end
		local list = tabRow:FindFirstChildOfClass("UIListLayout")
		if list and level >= 2 then list.Padding = UDim.new(0, 4) end
		if level >= 4 then title.TextSize = 20 end
		if level >= 5 then titleHolder.Visible = false end
		-- (no re-check here: the row's new size / place fires the signals below, one step per real layout change)
	end
	if tabRow then
		tabRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(fitTabs) end)
		tabRow:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() Layout.Dirty(fitTabs) end)
		panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(fitTabs) end)
		if coins then coins:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Layout.Dirty(fitTabs) end) end
		Layout.Dirty(fitTabs)
	end

	local modal = { gui = gui, root = root, group = group, panel = panel, body = body, title = title, closeButton = close, coins = coins }
	table.insert(Kit.Modals, modal)
	local open = false
	function modal.isOpen() return open end
	-- (10 Dec, owner: "instead of loading the GUIs when joining, how bout we load them when they first open the GUI")
	-- nothing of a window is drawn or filled at join: its content (modal.prewarm) is built on its first open, then kept
	local built = false
	function modal.isBuilt() return built end
	local waiting = false
	function modal.open()
		if open then return end
		-- (30 Nov, store r5: a window with maxHeight sometimes stayed at its smallest height: it had only measured the screen
		-- at startup, before the layout was ready) it measures again each time it opens
		fitHeight()
		-- (12 Nov) not by itself while training: it opens once the player is off the machine (still wanted then)
		if not spec.allowWhileTraining and training() and os.clock() - lastAskAt > 0.75 then
			if not waiting then
				waiting = true
				task.spawn(function()
					while waiting and training() do task.wait(0.25) end
					task.wait(0.6)
					if waiting then
						waiting = false
						lastAskAt = os.clock() -- (the deferred open goes through now)
						modal.open()
					end
				end)
			end
			return
		end
		waiting = false
		if not built then
			built = true
			if modal.prewarm then pcall(modal.prewarm) end
		end
		if not spec.keepLook then pcall(Kit.Calm, panel) end -- (14 Dec, calm pass: one quiet look in every window)
		if activeModal and activeModal ~= modal then activeModal.close() end
		activeModal = modal
		open = true
		gui.Enabled = true
		-- (5 Dec playtest) safety net: a root left shrunk by a prewarm opens at the screen scale
		local rootScale = root:FindFirstChildOfClass("UIScale")
		if rootScale and rootScale.Scale < 0.05 then rootScale.Scale = Kit.Scale() end
		local leftover = root:FindFirstChild("PrewarmShrink")
		if leftover then leftover:Destroy() end
		pop.Scale = Kit.OpenScale * Kit.PanelScale
		Theme.Tween(pop, { Scale = Kit.PanelScale }, Kit.OpenTime)
		Theme.FadeWindow(group, true, Kit.OpenTime, false) -- (27 Oct: only what's on screen; 26 Nov: the cards cascade in)
		backdrop.BackgroundTransparency = 1
		Theme.Tween(backdrop, { BackgroundTransparency = Theme.Alpha.Backdrop }, Kit.OpenTime)
		shade.GroupTransparency = 1
		Theme.Tween(shade, { GroupTransparency = 0.3 }, Kit.OpenTime)
		setBlur(true)
		if spec.onOpen then task.spawn(spec.onOpen) end
		-- (4 Dec, "play your game on console", from the 3 YouTube studies) with a controller the cursor lands on the window's
		-- first button, so a console player can use it without hunting for the selection mode
		task.delay(Kit.OpenTime + 0.05, function()
			if not open or not Kit.UsingGamepad() then return end
			local GuiService = game:GetService("GuiService")
			local current = GuiService.SelectedObject
			if current and current:IsDescendantOf(gui) then return end
			local best, bestY = nil, math.huge
			for _, d in ipairs(panel:GetDescendants()) do
				if d:IsA("GuiButton") and d.Visible and d.Selectable and d.AbsoluteSize.X > 20 and d ~= close then
					local visible = true
					local node = d.Parent
					while node and node ~= gui do
						if node:IsA("GuiObject") and not node.Visible then visible = false break end
						node = node.Parent
					end
					if visible and d.AbsolutePosition.Y < bestY then best, bestY = d, d.AbsolutePosition.Y end
				end
			end
			pcall(function() GuiService.SelectedObject = best or close end)
		end)
	end
	function modal.close()
		waiting = false -- (a deferred open is cancelled too)
		if not open then return end
		open = false
		if activeModal == modal then activeModal = nil end
		Theme.Tween(pop, { Scale = Kit.OpenScale * Kit.PanelScale }, Kit.CloseTime)
		Theme.Tween(backdrop, { BackgroundTransparency = 1 }, Kit.CloseTime)
		Theme.Tween(shade, { GroupTransparency = 1 }, Kit.CloseTime)
		setBlur(false)
		local tween = Theme.FadeWindow(group, false, Kit.CloseTime)
		local function hide()
			if not open then
				gui.Enabled = false
				Theme.FadeRestore(group) -- (hidden: back to its real look for the next open)
			end
		end
		if tween then tween.Completed:Connect(hide) else hide() end
		if spec.onClose then task.spawn(spec.onClose) end
		local GuiService = game:GetService("GuiService")
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then GuiService.SelectedObject = nil end
	end
	function modal.toggle()
		if open then modal.close() else modal.open() end
	end
	function modal.selectTab(id: string)
		if selectTab then selectTab(id) end
	end
	function modal.setTitle(text: string, _icon: string?)
		title.Text = text
	end
	close.Activated:Connect(modal.close)
	backdrop.Activated:Connect(modal.close)
	UserInputService.InputBegan:Connect(function(input, processed)
		if open and not processed and input.KeyCode == Enum.KeyCode.Escape then modal.close() end
		if open and input.KeyCode == Enum.KeyCode.ButtonB and activeModal == modal then modal.close() end -- (4 Dec: B closes on a controller)
	end)
	return modal
end

-- (prompt 72, owner: "coins fly to the counter and count up, never just a number change") `count` coins from a screen
-- point (full-screen pixels) to the coin counter; returns the seconds until the first one lands. Kit.LastCoinFly says
-- when coins last flew (the top bar's counter waits for them before counting up).
Kit.LastCoinFly = -math.huge
local function coinTarget(playerGui, inset)
	for _, gui in ipairs(playerGui:GetChildren()) do
		local pill = gui:IsA("ScreenGui") and gui.Enabled and gui:FindFirstChild("Coins", true)
		if pill and pill:IsA("GuiObject") and pill.Visible and pill.AbsoluteSize.X > 0 then
			return pill.AbsolutePosition + Vector2.new(18, pill.AbsoluteSize.Y / 2) + inset
		end
	end
	return Vector2.new(180, 30)
end
function Kit.CoinFly(from: Vector2, count: number): number
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChild("PlayerGui")
	if not playerGui or Theme.ReducedMotion() then return 0 end
	local layer = playerGui:FindFirstChild("CoinBurst")
	if not layer then
		layer = Theme.ScreenGui({ Name = "CoinBurst", DisplayOrder = 80, IgnoreGuiInset = true, Parent = playerGui })
		layer.ScreenInsets = Enum.ScreenInsets.None
	end
	local target = coinTarget(playerGui, game:GetService("GuiService"):GetGuiInset())
	local s = currentScale
	Kit.LastCoinFly = os.clock()
	local spreadTime = if count > 1 then 0.16 else 0.05
	for i = 1, count do
		local coin = Kit.Coin(math.floor((if count > 1 then 20 else 16) * s), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(from.X, from.Y), Parent = layer })
		local spread = if count > 1 then from + Vector2.new(math.random(-36, 36), math.random(-30, 8)) * s else from + Vector2.new(0, -14 * s)
		Theme.Tween(coin, { Position = UDim2.fromOffset(spread.X, spread.Y) }, spreadTime)
		task.delay(spreadTime + (i - 1) * 0.04, function()
			local fly = game:GetService("TweenService"):Create(coin, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromOffset(target.X, target.Y), Size = UDim2.fromOffset(11 * s, 11 * s) })
			fly:Play()
			fly.Completed:Connect(function() coin:Destroy() end)
		end)
	end
	return spreadTime + 0.45
end

-- Claim feedback (owner's final kit): a small gold sparkle burst at `fromGui` and a few coins flying to the coin counter
-- (the top bar's, or the open window's own pill). Reduced motion: only the sparkle.
function Kit.CoinBurst(fromGui: GuiObject)
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChild("PlayerGui")
	if not playerGui or not fromGui.Parent then return end
	local layer = playerGui:FindFirstChild("CoinBurst")
	if not layer then
		layer = Theme.ScreenGui({ Name = "CoinBurst", DisplayOrder = 80, IgnoreGuiInset = true, Parent = playerGui })
		layer.ScreenInsets = Enum.ScreenInsets.None
	end
	local inset = game:GetService("GuiService"):GetGuiInset()
	local from = fromGui.AbsolutePosition + fromGui.AbsoluteSize / 2 + inset
	-- where the coins go: a coins pill that is showing (a window's own), else the top bar's
	local target = nil
	for _, gui in ipairs(playerGui:GetChildren()) do
		local pill = gui:IsA("ScreenGui") and gui.Enabled and gui:FindFirstChild("Coins", true)
		if pill and pill:IsA("GuiObject") and pill.Visible and pill.AbsoluteSize.X > 0 then
			target = pill.AbsolutePosition + Vector2.new(18, pill.AbsoluteSize.Y / 2) + inset
			break
		end
	end
	target = target or Vector2.new(180, 30)
	local s = currentScale
	-- sparkle: little gold stars popping out and fading
	for i = 1, 7 do
		local angle = (i / 7) * math.pi * 2 + math.random() * 0.4
		local star = Pieces.Icon("sparkles", Colors.Gold, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(from.X, from.Y),
			Size = UDim2.fromOffset(4, 4), Parent = layer })
		star:SetAttribute("KeepColor", true)
		local reach = (26 + math.random() * 18) * s
		local goal = from + Vector2.new(math.cos(angle), math.sin(angle)) * reach
		Theme.Tween(star, { Position = UDim2.fromOffset(goal.X, goal.Y), Size = UDim2.fromOffset(16 * s, 16 * s) }, 0.28)
		task.delay(0.22, function()
			Theme.Tween(star, { ImageTransparency = 1, Size = UDim2.fromOffset(6 * s, 6 * s) }, 0.3)
			task.delay(0.32, function() star:Destroy() end)
		end)
	end
	if Theme.ReducedMotion() then return end
	Kit.LastCoinFly = os.clock()
	for i = 1, 8 do
		local coin = Kit.Coin(math.floor(20 * s), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(from.X, from.Y), Parent = layer })
		local spread = from + Vector2.new(math.random(-40, 40), math.random(-34, 10)) * s
		Theme.Tween(coin, { Position = UDim2.fromOffset(spread.X, spread.Y) }, 0.18)
		task.delay(0.18 + i * 0.04, function()
			local fly = game:GetService("TweenService"):Create(coin, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Position = UDim2.fromOffset(target.X, target.Y), Size = UDim2.fromOffset(12 * s, 12 * s) })
			fly:Play()
			fly.Completed:Connect(function() coin:Destroy() end)
		end)
	end
end

------------------------------------------------------------------------
-- (owner, 5 Nov: FONTS THROUGH THE UI KIT) the text rules for EVERY label on screen, also the ones a window still builds
-- itself (the safety net while windows move to Kit.Title / Label / Body / Number):
--   * font: the three roles only (Display / Text / Number, Theme.Font). Montserrat heavy / italic and any other heavy or
--     italic font -> Display; every other font -> Text. Kept: Builder Sans, Montserrat Black Italic, the Run Card faces'
--     Merriweather, the plate prints ("Number" SurfaceGuis), the GYM ARC logo (an image), TopbarPlus.
--   * size: nothing under 13 px (Theme.MinTextSize) in screen guis; when 13 doesn't fit the box, TextScaled with max 13,
--     never under 11 (Theme.FitMinTextSize). Not: billboards / surface guis (world scale), boxes under 13 px tall (the
--     NEW / ! badges), labels marked AllowSmall (the side menu's tile words, the BOOST word under a HUD tile).
--   * colour: no dim grey (Kit.Readable; Colors.Faint stays for locked items).
------------------------------------------------------------------------
local KEEP_FAMILY = { Merriweather = true, BuilderSans = true }
local function familyOf(face: Font): string
	return string.match(face.Family, "families/(.-)%.json") or face.Family
end
local HEAVY = { [Enum.FontWeight.Heavy] = true, [Enum.FontWeight.ExtraBold] = true }
local function roleFont(face: Font): Font?
	local family = familyOf(face)
	if KEEP_FAMILY[family] then return nil end
	if family == "Montserrat" and face.Weight == Enum.FontWeight.Heavy and face.Style == Enum.FontStyle.Italic then return nil end
	-- (30 Nov) the upright number face (UIFonts.Number) is a role font too
	if family == "Montserrat" and face.Weight == Enum.FontWeight.ExtraBold and face.Style == Enum.FontStyle.Normal then return nil end
	if HEAVY[face.Weight] or face.Style == Enum.FontStyle.Italic or family == "LuckiestGuy" or family == "FredokaOne" then return Theme.Font.Display end
	return Theme.Font.Text
end
local function marked(label: Instance, attribute: string): boolean
	local node = label
	while node and not node:IsA("LayerCollector") do
		if node:GetAttribute(attribute) == true then return true end
		node = node.Parent
	end
	return false
end
-- (10 Nov fix: every label re-ran enforce/fit through chains of task.defer on each AbsoluteSize change; with tweens and
-- autosizing that hit "Maximum re-entrancy depth (80) exceeded calling task.defer" ~100k times a day. Now each label is
-- enforced once, its fit is coalesced (one pending check at a time) and the size listener is dropped once it's scaled.)
local enforced = setmetatable({}, { __mode = "k" })
local function enforce(label)
	if enforced[label] then return end
	if not (label:IsA("TextLabel") or label:IsA("TextButton") or label:IsA("TextBox")) then return end
	enforced[label] = true
	local holder = label:FindFirstAncestorWhichIsA("LayerCollector")
	if not holder or holder.Name == "Number" or string.sub(holder.Name, 1, 6) == "Topbar" then return end
	if not marked(label, "KeepFont") then
		local font = roleFont(label.FontFace)
		if font then label.FontFace = font end
	end
	if label.TextColor3 ~= Colors.Faint then label.TextColor3 = readable(label.TextColor3) end
	if not holder:IsA("ScreenGui") or label.TextScaled or marked(label, "AllowSmall") then return end
	local box = label.AbsoluteSize
	-- (18 Dec, gui-modern group 3 r3: both blind reviewers' first complaint was window micro-text) inside a Kit.Modal
	-- window the floor is Kit.WindowMinText; the fit fallback below still shrinks a label that doesn't fit its box
	local floor = if holder:GetAttribute("KitWindow") == true then Kit.WindowMinText else Theme.MinTextSize
	if label.TextSize < floor and not (box.Y > 0 and box.Y < Theme.MinTextSize) then -- (not badges / tags)
		label.TextSize = floor
	end
	-- the fit fallback: text that doesn't fit its box scales down (max = its own size, never under 11); checked again when
	-- the words or the box change
	-- (12 Nov: the AbsoluteSize listener is GONE: it re-entered ~6k times a day. The check runs in the layout step, when
	-- the words change and when the screen size changes (Kit's one viewport listener); a label not laid out yet is looked
	-- at again a few times.)
	local textConn, fitsConn
	local tries = 0
	local queue
	local function fit()
		if not label.Parent then return end
		if label.TextScaled or label.AutomaticSize ~= Enum.AutomaticSize.None then
			if textConn then textConn:Disconnect() textConn = nil end
			if fitsConn then fitsConn:Disconnect() fitsConn = nil end
			fallbackLabels[label] = nil
			return
		end
		if label.Text == "" then return end
		if label.AbsoluteSize.X < 1 then
			tries += 1
			if tries <= 12 then task.delay(0.5, queue) end
			return
		end
		tries = 0
		if label.TextFits then return end
		-- (5 Dec, top-player playtest: STAR TRACK's tile names came out 1.6x too small on a phone) a UITextSizeConstraint
		-- counts SCREEN pixels, the label's TextSize counts mockup px (before the window's UIScales): the cap is scaled by
		-- them. A window still shrunk (its open tween, the loading-screen prewarm) is measured again later, not now.
		local k = 1
		local node = label.Parent
		while node and not node:IsA("LayerCollector") do
			local s = node:FindFirstChildOfClass("UIScale")
			if s then k *= s.Scale end
			node = node.Parent
		end
		if k < 0.6 then
			tries += 1
			if tries <= 12 then task.delay(0.5, queue) end
			return
		end
		label.TextScaled = true
		local limit = label:FindFirstChildOfClass("UITextSizeConstraint") or New("UITextSizeConstraint", { Parent = label })
		limit.MaxTextSize = math.max(math.floor(math.max(label.TextSize, Theme.MinTextSize) * k), 1)
		limit.MinTextSize = math.max(math.floor(Theme.FitMinTextSize * k), 1)
	end
	queue = function() Layout.Dirty(fit) end
	fallbackLabels[label] = queue
	queue()
	textConn = label:GetPropertyChangedSignal("Text"):Connect(queue)
	-- (the words stopped fitting after the window settled: only marks it; the write is in the layout step, and the
	-- listener is dropped once the label is scaled, so it can't fire itself again)
	fitsConn = label:GetPropertyChangedSignal("TextFits"):Connect(function() if not label.TextFits then queue() end end)
end
if game:GetService("RunService"):IsClient() and game:GetService("Players").LocalPlayer then
	task.defer(function()
		local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local function check(d)
			if enforced[d] or not d:IsA("GuiObject") then return end
			task.delay(0, function() if d.Parent then enforce(d) end end)
		end
		for _, d in ipairs(playerGui:GetDescendants()) do check(d) end
		playerGui.DescendantAdded:Connect(check)
	end)
end

-- (15 Dec, owner: "on different resolutions its good and bad. in my laptop resolution, my leaderstats are so small and on my
-- phone, the leaderstats are okay sized") THE HUD SIZE RULE for every HUD piece and window:
--   1. build in mockup px (the 844x390 phone frame) with Offset sizes, anchored to a screen edge, inside Kit.Root (safe area);
--   2. ONE UIScale on the piece = Kit.HudScale(ref, smallestTextSize): the HUD's screen scale (Kit.Scale: short side / 390 on
--      phones, / 600 on PCs, clamped) times the piece's own ref, but never so small that its smallest word is under
--      Kit.MinWordPx on screen (13 px on a PC / tablet, 10 px on a phone). So nothing shrinks to unreadable on a laptop and
--      nothing blows up on a big monitor (it grows only with the screen there).
Kit.MinWordPx = { Phone = 10, Pc = 13 }
function Kit.HudScale(ref: number, smallestWord: number): number
	local screen = Layout.Screen()
	local blow = 1
	local phone = testPhone()
	if phone then
		blow = math.min(screen.X / phone.X, screen.Y / phone.Y)
		screen = phone
	end
	local short = math.min(screen.X, screen.Y)
	local floorPx = if short < Kit.BlendTo then Kit.MinWordPx.Phone else Kit.MinWordPx.Pc
	return math.max(currentScale * ref, floorPx / math.max(smallestWord, 1) * blow)
end

-- (15 Dec, the LOADLINE lever, see Theme) Kit.Bar and Kit.IconTile drawn matte and square like LOADLINE's bars and cards
do -- LOADLINE_KIT
	local okL, Loadline = pcall(require, script.Parent:WaitForChild("Loadline", 10))
	if not okL or type(Loadline) ~= "table" then
		warn("[Kit] LOADLINE: Shared.UI.Loadline failed to load, bars and tiles keep the OLD style: " .. tostring(Loadline))
	else
		local L = Loadline.Colors
		local function square(gui)
			local corner = gui:FindFirstChildOfClass("UICorner")
			if corner then corner.CornerRadius = UDim.new(0, 2) end
		end
		local oldBar = Kit.Bar
		function Kit.Bar(color, props, opts)
			local track, set, fill0 = oldBar(color, props, opts) -- (Kit.Bar returns 3 values; HudBottom uses the fill)
			square(track)
			track.BackgroundColor3 = L.Carbon
			for _, child in ipairs(track:GetChildren()) do
				if child:IsA("UIStroke") then child.Color = L.Seam; child.Thickness = 1; child.Transparency = 0 end
				if child:IsA("UIGradient") then child.Enabled = false end
			end
			local fill = track:FindFirstChild("Fill")
			if fill then
				square(fill)
				local gloss = fill:FindFirstChildOfClass("UIGradient")
				if gloss then gloss.Color = ColorSequence.new(color) end
			end
			return track, set, fill0
		end
		local oldTile = Kit.IconTile
		function Kit.IconTile(icon, color, size, props)
			local tile = oldTile(icon, color, size, props)
			if tile and tile:IsA("Frame") and tile:FindFirstChildOfClass("UICorner") then
				local corner = tile:FindFirstChildOfClass("UICorner")
				if corner then corner.CornerRadius = UDim.new(0, 3) end
				for _, child in ipairs(tile:GetChildren()) do
					if child:IsA("UIStroke") then child.Color = L.Seam; child.Thickness = 1; child.Transparency = 0 end
					if child:IsA("UIGradient") then child.Color = ColorSequence.new(L.Raised) end
				end
			end
			return tile
		end
	end
end

return Kit
