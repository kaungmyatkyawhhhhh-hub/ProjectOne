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
local A = Paint.A -- (look A, switch IconLookA: LookA.luau)
local CARD, WELL, WINDOW = ColorSequence.new(PLAIN[2], PLAIN[3]), hex(LOOK.Well[1], LOOK.Well[2]), hex(LOOK.Window[1], LOOK.Window[2])
local RIM = if A then 1 - (LOOK :: any).Calm.rim else 0.35 -- (look A: the gold line of a plain card is dim, as in IconMenus)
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
		if A then nice = Paint.Caps(string.gsub(label.Text, "#8E8B92", "#DFE4EE")) end
		nice = string.gsub(nice, "^N[Oo][Tt] [Ll]ifted [Yy]et$", if A then "NONE YET" else "None yet") -- (Ranks: it ran into the lift's name)
		if label:FindFirstAncestor("MealShop") then nice = string.gsub(nice, "(%d) min", "%1\u{A0}min") end -- ("5 min" stays on one line)
		if nice ~= label.Text then label.Text = nice end
	end
	fix()
	label:GetPropertyChangedSignal("Text"):Connect(fix)
	if A then -- (dark blue and dark purple words are hard to read on dark steel: the same colour, lighter)
		local function light()
			local c = label.TextColor3
			local h, s, v = c:ToHSV()
			local bright = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
			if s > 0.35 and v > 0.45 and bright < 0.5 and h > 0.5 and h < 0.9 then label.TextColor3 = c:Lerp(WHITE, 0.45) end
		end
		light()
		label:GetPropertyChangedSignal("TextColor3"):Connect(light)
	end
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
local function light(label: TextLabel): boolean -- (a dark word gets no dark edge)
	local c = label.TextColor3
	return c ~= Paint.TabWord and not (A and c.R + c.G + c.B < 0.6)
end
local function edge(label: TextLabel, size: number, clear: number?)
	local stroke = label:FindFirstChild("TextStroke")
	if not (stroke and stroke:IsA("UIStroke")) then stroke = New("UIStroke", { Name = "TextStroke" }, label) end
	if A then size *= 0.62 end -- (a thin edge: this font is strong by itself)
	if not label:GetAttribute("EdgeWatch") then
		label:SetAttribute("EdgeWatch", true)
		-- (the word on the picked tab is dark: a dark edge would make it a blob)
		label:GetPropertyChangedSignal("TextColor3"):Connect(function() stroke.Enabled = light(label) end)
	end
	stroke.Enabled, stroke.Color, stroke.Thickness, stroke.Transparency, stroke.LineJoinMode = light(label), INK, math.clamp(size * 0.08, 1, 2.6), clear or 0, Enum.LineJoinMode.Round
end

------------------------------------------------------------------ buttons
-- art = a name in LOOK.Buttons, "tabOn" or "tab"
local KIND = {
	primary = { art = "green", text = WHITE, stroke = INK }, danger = { art = "red", text = WHITE, stroke = INK }, close = { art = "red", text = WHITE, stroke = INK },
	ember = { art = "gold", text = Paint.OnBar, stroke = if A then nil else INK }, tabOn = { art = "tabOn", text = Paint.TabWord }, tab = { art = "tab", text = WHITE, stroke = INK },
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
	if A then for key, h in pairs({ Ember = "#FFD257", EmberLight = "#FFD257", EmberDeep = "#8A6A22", Brass = "#FFD257" }) do LC[key] = Color3.fromHex(h) end end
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
		if seam then seam.Color, seam.Transparency, seam.Thickness = if on then (if A then Color3.fromHex(LOOK.Colors.Gold[1]) else WHITE) else INK, 0, if on then 4 else 3 end
		local strip = frame:FindFirstChild("SelectStrip")
		if strip then strip:Destroy() end
	end
	function L.Well(props, color)
		props = props or {}
		props.ClipsDescendants = true
		local well = L.Panel(props, "well")
		if A then color = nil end -- (look A: a soft white light, so a dark thing stands out on dark steel; never a coloured glow)
		New("ImageLabel", { Name = "PlateRing", Image = require(Shared.Config.GlowUI).Art.soft, ImageColor3 = color or LC.Ash, ImageTransparency = if color then 0.45 elseif A then 1 - (LOOK :: any).Calm.pool else 0.85,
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
	New("ImageLabel", { Name = "Rim", Image = IconArt.Shape.rim, ImageColor3 = PLAIN.rim or PLAIN[1], ImageTransparency = RIM, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(80, 80, 96, 96), SliceScale = 0.18, Position = UDim2.fromOffset(-3, -3), Size = UDim2.new(1, 6, 1, 6) }, face)
end
-- a bar: a black track with a black edge, hard corners
function Dress.Track(track: GuiObject)
	track.BackgroundColor3, track.BackgroundTransparency = Color3.fromHex(LOOK.Well[1]), 0
	for _, item in ipairs({ track, track:FindFirstChild("Fill") }) do
		local corner = item:FindFirstChildOfClass("UICorner") or New("UICorner", {}, item)
		corner.CornerRadius = UDim.new(0, 3)
	end
	local stroke = track:FindFirstChildOfClass("UIStroke") or New("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, track)
	stroke.Color, stroke.Transparency, stroke.Thickness = if A then Color3.fromHex((LOOK :: any).Track) else INK, 0, 2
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
	if rim then rim.ImageTransparency = if locked then 0.8 else RIM end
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
	if A then -- (look A: the bar holds its word alone, big, in every window)
		if art then art.Visible = false end
		if not row:FindFirstChild("BandStart") then New("Frame", { Name = "BandStart", LayoutOrder = -1, Size = UDim2.fromOffset(2, 1), BackgroundTransparency = 1 }, row) end
	elseif look[1] then
		art = art or New("ImageLabel", { Name = "TitleArt", LayoutOrder = 1, ScaleType = Enum.ScaleType.Fit }, row)
		art.Image, art.Size = IconArt.Get(look[1]) or "", UDim2.fromOffset(46, 46)
	end
	if not row:FindFirstChild("BandGap") then New("Frame", { Name = "BandGap", LayoutOrder = 2, Size = UDim2.fromOffset(6, 1) }, row) end -- (a little room before the first tab)
	title.TextColor3 = if A and look[2] == "xmas" then WHITE else Paint.OnBar -- (black on the red bar is hard to read)
	Paint.Write(title)
	title.TextSize = if A then 37 else 33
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
	if A then for _, set in ipairs({ Theme.Fonts, Theme.Font }) do for key in pairs(set) do set[key] = LETTERS end end end -- (look A: prompts, name plates and every older text: the same letters, as high as before)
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
				child.Color, child.Transparency, child.Thickness = if picked then (if A then Color3.fromHex(LOOK.Colors.Gold[1]) else WHITE) else INK, 0, if picked then 3.5 elseif name == "well" then 2 else 3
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
	if item.Name == "Total" and item:IsA("TextLabel") and item.Parent and item.Parent.Name == "Detail" and item:FindFirstAncestor("Trainers") then
		item.Size += UDim2.fromOffset(0, 10)
		if A then item.LineHeight, item.TextYAlignment = 0.8, Enum.TextYAlignment.Top end -- (its second line lay on the edge of the window)
	end -- (Trainers: two lines of 12 px on a phone)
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
	if item:IsA("ImageLabel") and item.Image == "rbxassetid://94964296498308" then item.Image = IconArt.Get(if A then "coin" else "coins") or item.Image end -- (one coin picture in every window)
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
		item.Text, item.TextSize, item.TextColor3, item.TextWrapped = if A then "SQUAT + BENCH + DEADLIFT" else "Squat + Bench + Deadlift", 19, Paint.OnBar, false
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
			if string.lower(item.Text) == "first win bonus" then item.Text = "Bonus" end
			item.TextScaled, item.TextWrapped, item.TextSize = false, false, 14 -- (Arm Wrestling, the prizes: sized by their width, not by the low box)
		elseif item.Parent and item.Parent.Name == "NextGoal" and (item.Name == "Title" or item.Name == "Missing") then
			-- (Physique, the small goal card: fewer words, so they can be big enough to read)
			local limit = item:FindFirstChildOfClass("UITextSizeConstraint")
			if limit then limit.MaxTextSize = 18 end
			local function short()
				local nice = string.gsub(string.gsub(item.Text, "^Next: Growth Spurt", "Next: Spurt"), "^Train next: ([^+]-)%s*%+%d+ more$", "Train: %1")
				if A then nice = string.gsub(string.gsub(string.upper(item.Text), "^NEXT: GROWTH SPURT", "NEXT: SPURT"), "^TRAIN NEXT: ([^+]-)%s*%+%d+ MORE$", "TRAIN: %1") end
				if nice ~= item.Text then item.Text = nice end
			end
			short()
			item:GetPropertyChangedSignal("Text"):Connect(short)
		elseif item:FindFirstAncestor("Pill") and item:FindFirstAncestor("Pill").Parent:FindFirstChild("Theme") then
			-- (Road, Star Track: the card already says which spurt; a stop you have not reached is dimmed, with a lock. No tick on a reached one: owner, 4 Nov)
			local tile = item:FindFirstAncestor("Pill").Parent
			local function short()
				if string.find(string.lower(item.Text), "^reach growth spurt %d+$") then item.Text = "Locked" return end
				Dress.Lock(tile, not (OPEN[item.Text] or OPEN[string.sub(item.Text, 1, 1) .. string.lower(string.sub(item.Text, 2))] or string.find(item.Text, "%%$")))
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
		if A and item:IsA("ImageLabel") and (item.Name == "Light" or item.Name == "Shine") and item:FindFirstAncestor("LiftSoul") then item.ImageTransparency = 1 return end -- (the lifting screen: no glow behind a button or a face)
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
			boxed(item, 38, Paint.Of(if title and string.find(string.lower(title.Text), "lose") then "Lose" elseif title and string.lower(title.Text) == "draw" then "Draw" else "Win"))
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
				title.Position, title.TextColor3 = UDim2.fromOffset(14, 5), Paint.OnBar
				Paint.Write(title)
				title.TextSize = 26
				edge(title, 22)
			end
			local rolls = item:FindFirstChild("Rolls")
			if rolls then
				rolls.Position = UDim2.new(1, -12, 0, 7)
				if A then for _, d in ipairs({ rolls, table.unpack(rolls:GetDescendants()) }) do if d:IsA("TextLabel") then d.TextColor3 = Color3.fromHex("#FFD257") edge(d, d.TextSize) end end end -- (it stands on its own dark box)
			end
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
		if A then -- (27 Dec: no picture of the old look in any window, the kit's own ones and the tilted plate included)
			local known: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
			local function fresh(d: Instance)
				if known[d] or not (d:IsA("ImageLabel") or d:IsA("ImageButton")) then return end
				known[d] = true
				local function look()
					local new = IconArt.Fresh(d.Image, d.AbsoluteSize.X)
					if new and new ~= d.Image then d.Image, d.ImageColor3 = new, Color3.new(1, 1, 1) end
				end
				if d.AbsoluteSize.X > 0 then look() else task.defer(look) end -- (small places have their own pictures: wait for the size)
				d:GetPropertyChangedSignal("Image"):Connect(look)
			end
			local function watch(screen: Instance)
				if not screen:IsA("LayerCollector") or LEAVE[screen.Name] and screen.Name ~= "MenuPlate" then return end
				for _, d in ipairs(screen:GetDescendants()) do fresh(d) end
				screen.DescendantAdded:Connect(fresh)
			end
			for _, screen in ipairs(gui:GetChildren()) do watch(screen) end
			gui.ChildAdded:Connect(watch)
		end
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
