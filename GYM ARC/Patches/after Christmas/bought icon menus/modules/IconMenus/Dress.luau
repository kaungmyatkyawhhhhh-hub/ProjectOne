-- IconMenus.Dress (24 Dec): the bright look on EVERY older window at once: dark window, coloured title band, white / slate tabs, red X, green
-- buttons, slate cards, straight white words in normal writing. Loadline, Theme and Kit call it at their very end, only with the switch IconRest.
-- It wraps the shared look functions (like GlowSkin did for look E): a window script changes nothing: same names, same clicks, same prices.
-- It may require only Paint (Kit -> Theme -> Loadline would be a circle). Paint holds the look: colours and plates are changed there.
local Paint = require(script.Parent:WaitForChild("Paint"))
local Shared = script.Parent.Parent.Parent
local IconArt = require(Shared:WaitForChild("Config"):WaitForChild("IconArt"))
local New, box, hex = Paint.New, Paint.Box, Paint.Hex
local WHITE, INK, C = Color3.new(1, 1, 1), Paint.Ink, Paint.Color
local FAMILY = "rbxasset://fonts/families/Montserrat.json"
local HEAVY, BOLD = Font.new(FAMILY, Enum.FontWeight.Heavy), Font.new(FAMILY, Enum.FontWeight.Bold)
local Dress = {}

-- a window's band colour and picture: the same as its card in More (Config/IconArt names)
Dress.Look = {
	Christmas = { "Red", "calendar" }, XmasPass = { "Gold", "starwings" }, Ranks = { "Orange", "trophy" }, Trainers = { "Red", "whistle" }, Crew = { "Blue", "flag" },
	Emotes = { "Blue", "screen" }, Codes = { "Gold", "scroll" }, Settings = { "Blue", "gear" }, LikeReward = { "Green", "coins" }, MusclesScreen = { "Purple", "dumbbell" },
	ArmLadder = { "Orange", "trophy" }, AuraRoll = { "Purple", "star_fire" }, PumpShop = { "Orange", "barbell" }, MealShop = { "Green", "shaker" }, SpurtNeeds = { "Orange", "dumbbell" },
	Road = { "Gold", "star_blue" }, StarTrack = { "Gold", "star_blue" }, StarterPack = { "Purple", "chest_open" }, Profile = { "Blue", "book" }, Updates = { "Blue", "scroll" },
	WinterLifts = { "Red", "cane" }, GiftPicker = { "Red", "gifts" }, DumbbellPicker = { "Orange", "dumbbell" }, LaunchInfo = { "Gold", "crown" }, DailyQuests = { "Red", "gifts" },
	Inventory = { "Blue", "gymbag" }, Store = { "Orange", "bag" }, AdminPanel = { "Red", "gear" },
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
		local nice = Dress.Write(label.Text)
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
	stroke.Enabled, stroke.Color, stroke.Thickness, stroke.Transparency, stroke.LineJoinMode = true, INK, math.clamp(size * 0.08, 1, 2.6), clear or 0, Enum.LineJoinMode.Round
end

------------------------------------------------------------------ buttons
-- plates of one button kind on `face`, h = its height
local FACE = {
	green = { "#6BFAA9", "#17B45C", "#0A6E35", 0.56 }, red = { "#FF8A7E", "#E0303F", "#8C1322", 0.56 }, slate = { "#66738F", "#3D475C", "#232A38", 0.35 },
	off = { "#4A5163", "#333949", "#232836", 0.14 }, white = { "#FFFFFF", "#E3E8F2", "#B9C2D3", nil }, gold = { "#FFE27A", "#F5A81C", "#8A5200", 0.6 },
}
local KIND = {
	primary = { art = "green", text = WHITE, stroke = INK }, danger = { art = "red", text = WHITE, stroke = INK }, close = { art = "red", text = WHITE, stroke = INK },
	ember = { art = "gold", text = WHITE, stroke = INK }, tabOn = { art = "white", text = Paint.TabWord }, tab = { art = "slate", text = WHITE, stroke = INK },
	secondary = { art = "slate", text = WHITE, stroke = INK }, disabled = { art = "off", text = Color3.fromHex("#C3CAD8"), stroke = INK },
}
Dress.Kinds = KIND
local function paintButton(face: Instance, art: string, h: number)
	face:ClearAllChildren()
	local f = FACE[art]
	local k = math.clamp(h / 44, 0.5, 1)
	box(face, { r = math.min(h * 0.3, 12.4), line = 3.5 * k, fill = hex(f[1], f[2]), light = f[4], lip = if h >= 20 then { math.min(5, h * 0.12), Color3.fromHex(f[3]) } else nil, down = 3 * k, dim = 0.5 })
end

function Dress.Loadline(L)
	local LC = L.Colors
	for key, h in pairs({ Carbon = "#12151D", Graphite = "#262C39", Raised = "#343C4D", Seam = "#0B0D12", Chalk = "#FFFFFF", Ash = "#DFE4EE", Ember = "#FF8A3A", Brass = "#FFE14F",
		Green = "#3DDC97", Hover = "#465067", Selected = "#465067", Deep = "#0B0D12", Steel = "#465067", Steel2 = "#A9B3C6", Blue = "#4AA3FF", Violet = "#A878FF", Boss = "#FF5A4A",
		EmberLight = "#FFB35C", EmberDeep = "#B4551A", EmberText = "#14161A" }) do LC[key] = Color3.fromHex(h) end
	LC.Text, LC.Muted, LC.Dim, LC.Gold, LC.Red, LC.Track, LC.Edge = LC.Chalk, LC.Ash, Color3.fromHex("#A9B3C6"), LC.Brass, C.Red, LC.Carbon, LC.Seam
	L.Fonts.Title, L.Fonts.Heading, L.Fonts.Value, L.Fonts.Label, L.Fonts.Body = HEAVY, HEAVY, HEAVY, BOLD, BOLD

	local oldText = L.Text
	function L.Text(props, kind)
		local label = oldText(props, kind)
		if not (props and props.FontFace) then label.FontFace = if kind == "title" or kind == "heading" or kind == "value" then HEAVY else BOLD end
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
		New("UIGradient", { Name = "LoadlineFace", Rotation = 90, Color = if well then hex("#10131B", "#181C26") elseif major then hex("#333A49", "#1D212B") else hex("#4A556B", "#2E3647") }, frame)
		New("UIStroke", { Name = "LoadlineSeam", Color = INK, Thickness = if well then 2 else 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
		New("UICorner", { Name = "LoadlineCorner", CornerRadius = UDim.new(0, if major then 15 elseif well then 9 else 12) }, frame)
		frame:SetAttribute("Loadline", tone)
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
			if big then Paint.Window(face) else
				local k = math.clamp(h / 60, 0.5, 1)
				box(face, { r = 12 * k, line = 3.5 * k, fill = hex("#465067", "#282F3D"), light = 0.25, down = 4 * k })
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
				if on and not dark then dark = Paint.Plate1(st.face, "Down", 11, 0, 0, 0, 0, INK, 0.86) end
				if dark then dark.Visible = on end
			end
			if button:IsA("GuiButton") then
				button.InputBegan:Connect(function(input)
					local t = input.UserInputType
					if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then press(true) end
				end)
				button.InputEnded:Connect(function() press(false) end)
			end
			button.MouseLeave:Connect(function() press(false) end)
			button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() local st = state[button] if st then st.refit(0) end end)
			button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
				if button.BackgroundTransparency < 1 then button.BackgroundTransparency = 1 end
			end)
		end
		button.BackgroundTransparency = 1
		return spec
	end
	local oldWords = L.FinishWords
	function L.FinishWords(label, spec)
		oldWords(label, spec)
		label.FontFace = HEAVY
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
				label.TextSize = math.max(label.TextSize, 14)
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
-- a bar: a dark track with a dark edge, round ends
function Dress.Track(track: GuiObject)
	track.BackgroundColor3, track.BackgroundTransparency = Color3.fromHex("#10131B"), 0
	for _, item in ipairs({ track, track:FindFirstChild("Fill") }) do
		local corner = item:FindFirstChildOfClass("UICorner") or New("UICorner", {}, item)
		corner.CornerRadius = UDim.new(1, 0)
	end
	local stroke = track:FindFirstChildOfClass("UIStroke") or New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
	stroke.Color, stroke.Transparency, stroke.Thickness = INK, 0, 2
end
function Dress.Cross(button: GuiObject)
	local old = button:FindFirstChild("GlowX")
	if old then old:Destroy() end
	local s = New("Frame", { Name = "GlowX", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 40), ZIndex = button.ZIndex + 1 }, button)
	s:SetAttribute("KeepLook", true)
	New("UIScale", { Scale = 0.8 }, s)
	Paint.Cross(s)
end

------------------------------------------------------------------ a window: the dark window starts under the title, the title sits on its coloured band
local TOP = 24 -- (px of the header above the window's upper edge)
function Dress.Window(modal)
	local panel, title = modal.panel, modal.title
	hush(panel, { "HeaderPlate" })
	local row = title and title:FindFirstAncestor("TitleRow")
	if not (row and row.Visible) or panel:GetAttribute("BandTop") then return end
	panel:SetAttribute("BandTop", TOP)
	local look = Dress.Look[modal.gui.Name] or { "Blue", nil }
	local holder = title.Parent
	local list = row:FindFirstChildOfClass("UIListLayout")
	if list then list.Padding = UDim.new(0, 8) end
	-- the picture: ours, bigger than the band
	local art = row:FindFirstChild("TitleArt")
	if look[2] then
		art = art or New("ImageLabel", { Name = "TitleArt", LayoutOrder = 1, ScaleType = Enum.ScaleType.Fit }, row)
		art.Image, art.Size = IconArt.Get(look[2]) or "", UDim2.fromOffset(46, 46)
	end
	-- (room behind the band, before the first tab)
	local gap = row:FindFirstChild("BandGap") or New("Frame", { Name = "BandGap", LayoutOrder = 2, Size = UDim2.fromOffset(6, 1) }, row)
	title.FontFace, title.TextColor3 = HEAVY, WHITE
	title:SetAttribute("KeepFont", true)
	edge(title, 26)
	local band = New("Frame", { Name = "Band", Position = UDim2.fromOffset(12, 2), Size = UDim2.fromOffset(120, 52), ZIndex = 0 }, panel)
	band:SetAttribute("KeepLook", true)
	Paint.Band(band, C[look[1]], true)
	local function fit()
		local k = ownSize(panel).X / math.max(panel.AbsoluteSize.X, 1)
		if holder.AbsoluteSize.X <= 0 and holder.Visible then return end
		local right = if holder.Visible then holder.AbsolutePosition.X + holder.AbsoluteSize.X elseif art then art.AbsolutePosition.X + art.AbsoluteSize.X else 0
		band.Size = UDim2.fromOffset(math.max(56, (right - panel.AbsolutePosition.X) * k - 12 + (if holder.Visible then 12 else 4)), 52)
	end
	for _, item in ipairs({ holder, panel }) do
		item:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		item:GetPropertyChangedSignal("AbsolutePosition"):Connect(fit)
	end
	holder:GetPropertyChangedSignal("Visible"):Connect(fit)
	fit()
	local _ = gap
	-- (the dots of the new windows)
	if Paint.Dots and IconArt.Shape.dots ~= "" then
		local dots = New("ImageLabel", { Name = "Dots", Image = IconArt.Shape.dots, ImageTransparency = 0.92, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(15, 15), Position = UDim2.fromOffset(8, TOP + 10), Size = UDim2.new(1, -16, 1, -TOP - 20), ZIndex = 0 }, panel)
		dots:SetAttribute("KeepLook", true)
	end
	if modal.closeButton then modal.closeButton.Position = UDim2.new(1, -10, 0, 6) end
end

------------------------------------------------------------------ THEME
local BARE = { pill = true, chip = true }
local SURFACE = { card = true, card_selected = true, card_gold = true, banner_gold = true, well = true }
function Dress.Theme(Theme)
	function Theme.TextDepth() end
	function Theme.Uppercase(label) label:SetAttribute("Upper", true) end
	local setPiece = Theme.SetPiece
	function Theme.SetPiece(gui, name)
		local result = setPiece(gui, name)
		local picked = name == "card_selected" or name == "card_gold"
		for _, child in ipairs(gui:GetChildren()) do
			if child:IsA("UICorner") and child.CornerRadius.Scale == 0 then child.CornerRadius = UDim.new(0, if name == "well" then 9 else 12)
			elseif child:IsA("UIStroke") and child.Name == "Border" then
				child.Color, child.Transparency, child.Thickness = if picked then WHITE else INK, 0, if picked then 3.5 elseif name == "well" then 2 else 3
				if BARE[name] then child.Enabled = false end
			elseif child:IsA("UIGradient") and child.Name == "Sheen" and SURFACE[name] then
				gui.BackgroundColor3 = WHITE
				child.Enabled, child.Color = true, if name == "well" then hex("#10131B", "#181C26") else hex("#4A556B", "#2E3647")
			end
		end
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
			item.FontFace, item.TextColor3 = HEAVY, WHITE
			edge(item, item.TextSize)
		elseif item:IsA("ImageLabel") and item:GetAttribute("InkOf") then item.ImageColor3 = WHITE end
	end
end

-- one tidy pass over a window's own hand-made parts (and whatever is added later)
local OLD_PARTS = { Rays = true, Gloss = true, InnerRing = true, Lip = true, TopLight = true, ShineClip = true, Hex = true, Stripes = true, BadgeShade = true, Underline = true, Seam = true, Lit = true }
local function mine(item: Instance): boolean -- (our own plates and anything marked KeepLook)
	local at: Instance? = item
	while at and not at:IsA("LayerCollector") do
		if at:GetAttribute("KeepLook") == true then return true end
		at = at.Parent
	end
	return false
end
local function tidy(item: Instance)
	if mine(item) then return end
	if OLD_PARTS[item.Name] and item:IsA("GuiObject") then
		item.Visible = false
	elseif item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
		local face = item.FontFace
		local strong = face.Weight.Value >= Enum.FontWeight.Bold.Value or item.TextSize >= 17
		item.FontFace = if strong then HEAVY else BOLD
		if item.TextTransparency > 0 and item.TextTransparency < 0.5 then item.TextTransparency = 0 end
		if item:IsA("TextLabel") and item.TextSize >= 17 and item.TextColor3 ~= Paint.TabWord then edge(item, item.TextSize) end
		write(item)
	elseif item:IsA("UICorner") then
		local r = item.CornerRadius
		if r.Scale == 0 and r.Offset > 0 and r.Offset <= 8 then
			local p = item.Parent
			if p and p:IsA("GuiObject") and p.AbsoluteSize.Y > 34 then item.CornerRadius = UDim.new(0, 11) end
		end
	end
end

function Dress.Kit(Kit, Theme)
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
		label.FontFace, label.TextColor3 = HEAVY, WHITE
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
		word.TextColor3, word.FontFace = color:Lerp(WHITE, 0.25), HEAVY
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
		if corner and corner.CornerRadius.Scale == 0 then corner.CornerRadius = UDim.new(0, 9) end
		return tile
	end
	-- (Studio only) Workspace attribute TestOpenWindow = a window's ScreenGui name opens it for a screenshot; "" closes the open one
	if game:GetService("RunService"):IsStudio() then
		workspace:GetAttributeChangedSignal("TestOpenWindow"):Connect(function()
			local want = workspace:GetAttribute("TestOpenWindow")
			for _, modal in ipairs(Kit.Modals) do
				if want == "" and modal.isOpen() then modal.close() elseif modal.gui.Name == want then modal.open() end
			end
		end)
	end
end
return Dress
