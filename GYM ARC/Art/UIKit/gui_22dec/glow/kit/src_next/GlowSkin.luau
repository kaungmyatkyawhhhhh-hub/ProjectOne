-- GlowSkin: look E on EVERY window at once (owner approved look E 23 Dec 2026). Loadline, Theme and Kit each call it once at
-- their very end, only when Config/GlowUI.On("Windows"); with the switch off nothing here runs and the old GUI is untouched.
-- It wraps the shared look functions, so a window script changes nothing: same names, same returns, same clicks, same prices.
--   GlowSkin.Loadline(Loadline)  colours, surfaces, buttons, tabs, bars, close, plates
--   GlowSkin.Theme(Theme)        corners, pills without a pill, tabs, no depth copies, no forced capitals
--   GlowSkin.Kit(Kit)            window frame, close button, buy slabs, tags, bars, one tidy pass over each window
-- A window that breaks: add its ScreenGui name to GlowUI.OldFrame and it keeps its old frame.
-- It may require only Config/GlowUI (Glow -> Theme -> Loadline would be a circle).
local GlowUI = require(script.Parent.Parent:WaitForChild("Config"):WaitForChild("GlowUI"))
local Art = GlowUI.Art
local GlowSkin = {}

local function hex(h: string): Color3 return Color3.fromHex(h) end
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local EMBER, GREEN, RED, GOLD = hex("#FF8A3A"), hex("#3DDC97"), hex("#FF5A4A"), hex("#FFC23D")
local FONT = "rbxasset://fonts/families/Montserrat.json"
local BLACKFONT, BOLDFONT = Font.new(FONT, Enum.FontWeight.Heavy), Font.new(FONT, Enum.FontWeight.Bold)
local PIECE, SOLID, PILL = Rect.new(96, 96, 304, 224), Rect.new(36, 36, 124, 124), Rect.new(63, 63, 65, 65)
local GLASS = ColorSequence.new(hex("#23262E"), hex("#101216"))
local CARD = ColorSequence.new(hex("#2B2F39"), hex("#181B21"))

local function New(class: string, props, parent: Instance?): any
	local item = Instance.new(class)
	for key, value in pairs(props) do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
local function oldFrame(gui: Instance): boolean
	local layer = gui:FindFirstAncestorWhichIsA("LayerCollector")
	return layer ~= nil and GlowUI.OldFrame ~= nil and GlowUI.OldFrame[layer.Name] == true
end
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
-- the layers live in a Folder when the frame lays out its children
local function homeOf(frame: GuiObject): Instance
	if frame:FindFirstChildWhichIsA("UIListLayout") or frame:FindFirstChildWhichIsA("UIGridLayout") then
		return frame:FindFirstChild("LoadlineLayers") or New("Folder", { Name = "LoadlineLayers" }, frame)
	end
	return frame
end
local function under(layer: GuiObject, frame: GuiObject, step: number)
	local function place()
		local sg = frame:FindFirstAncestorWhichIsA("LayerCollector")
		layer.ZIndex = if sg and (sg :: any).ZIndexBehavior == Enum.ZIndexBehavior.Global then frame.ZIndex - step + 1 else -step
	end
	place()
	frame.AncestryChanged:Connect(place)
	frame:GetPropertyChangedSignal("ZIndex"):Connect(place)
end
-- a stretchy piece (16 px corner, 30 px of room for its shadow, x k); `box` = the layer's own padding { left, right, top, bottom }
local function piece(parent: Instance, name: string, art: string): ImageLabel
	return New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = Art[art], ScaleType = Enum.ScaleType.Slice, SliceCenter = PIECE }, parent)
end
local function fitPiece(item: ImageLabel, height: number, l: number, r: number, t: number, b: number, big: boolean?)
	local k = math.clamp(height / 46, 0.3, if big then 1 else 0.7)
	item.SliceScale = 0.5 * k
	item.Position = UDim2.fromOffset(-30 * k - l, -30 * k - t)
	item.Size = UDim2.new(1, 60 * k + l + r, 1, 60 * k + t + b)
end

------------------------------------------------------------------------
-- LOADLINE
------------------------------------------------------------------------
local KIND = {
	primary = { art = "green", text = WHITE, stroke = hex("#0C3B27") },
	danger = { art = "red", text = WHITE, stroke = hex("#4A0F0A") },
	close = { art = "red", text = WHITE, stroke = hex("#4A0F0A") },
	ember = { art = "ember", text = WHITE, stroke = hex("#54250A") },
	tabOn = { art = "ember", text = WHITE, stroke = hex("#54250A") },
	secondary = { art = "panel", ring = 0.72, text = WHITE, stroke = hex("#101216") },
	tab = { art = "panel", ring = 0.88, text = hex("#C3C8D2"), stroke = hex("#101216") },
	disabled = { art = "panel", ring = 0.92, clear = 0.45, text = hex("#8A919D"), stroke = nil },
}
GlowSkin.Kinds = KIND
local state = setmetatable({}, { __mode = "k" })

function GlowSkin.Loadline(L)
	L.Glow = true
	local C = L.Colors
	for key, h in pairs({ Carbon = "#101216", Graphite = "#1C1F26", Raised = "#262A33", Seam = "#3A3F4A", Chalk = "#FFFFFF", Ash = "#C3C8D2",
		Ember = "#FF8A3A", Brass = "#FFC23D", Green = "#3DDC97", Hover = "#323743", Selected = "#343946", Deep = "#0B0D10", Steel = "#343946",
		Steel2 = "#8A919D", Blue = "#4AA3FF", Violet = "#A878FF", Boss = "#FF5A4A", EmberLight = "#FFA868", EmberDeep = "#B4551A", EmberText = "#14161A" }) do
		C[key] = hex(h)
	end
	C.Text, C.Muted, C.Dim, C.Gold, C.Red, C.Track, C.Edge = C.Chalk, C.Ash, hex("#7D8490"), C.Brass, RED, C.Carbon, C.Seam
	L.Fonts.Title, L.Fonts.Heading, L.Fonts.Value = BLACKFONT, BLACKFONT, BLACKFONT
	-- Theme's major surfaces (its clipOn) read this table: a plain rounded face, no cut corner
	L.ClipImage.Fill, L.ClipImage.Edge, L.ClipImage.Slice, L.ClipImage.Scale = Art.solid, "", SOLID, 14 / 32

	local oldText = L.Text
	function L.Text(props, kind)
		local label = oldText(props, kind)
		if (kind == "title" or kind == "heading" or kind == "value") and not (props and props.FontFace) then label.FontFace = BLACKFONT end
		return label
	end

	-- a calm glass surface: top-lit face, a thin light edge that fades down. Names stay (Select and Well look them up).
	function L.Skin(frame, tone, _clipped)
		tone = tone or "panel"
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("UIGradient") or child:IsA("UIStroke") or child:IsA("UICorner") or string.find(child.Name, "^Loadline") and child.Name ~= "LoadlineLayers" then child:Destroy() end
		end
		if frame:IsA("ImageLabel") or frame:IsA("ImageButton") then frame.Image = "" end
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = WHITE
		local well, major = tone == "well", tone == "window" or tone == "panel"
		frame.BackgroundTransparency = if well then 0.25 elseif major then 0.06 else 0.04
		New("UIGradient", { Name = "LoadlineFace", Rotation = 90, Color = if well then ColorSequence.new(hex("#0B0D10"), hex("#14171D")) elseif major then GLASS else CARD }, frame)
		New("UIStroke", { Name = "LoadlineSeam", Color = WHITE, Transparency = if well then 0.94 else 0.86, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
		New("UICorner", { Name = "LoadlineCorner", CornerRadius = UDim.new(0, if major then 14 elseif well then 9 else 11) }, frame)
		frame:SetAttribute("Loadline", tone)
		return frame
	end

	-- the glass panel art under a frame (a frame that clips gets the plain surface: the art's shadow would be cut)
	local oldPlate = L.HudPlate
	function L.HudPlate(frame, plain)
		if frame:GetAttribute("GlowPlate") then return end
		if oldFrame(frame) then return oldPlate(frame, plain) end
		if frame.ClipsDescendants then
			if not frame:GetAttribute("HudPlate") then frame:SetAttribute("HudPlate", true) L.Skin(frame, "panel") end
			return
		end
		local home = homeOf(frame)
		frame.BackgroundTransparency = 1
		for _, child in ipairs(frame:GetChildren()) do
			if child:IsA("UIStroke") then child.Enabled = false end
		end
		for _, name in ipairs({ "LoadlineFill", "LoadlineEdge", "LoadlineLit" }) do
			local old = home:FindFirstChild(name) or frame:FindFirstChild(name)
			if old and old:IsA("GuiObject") then old.Visible = false end
		end
		if frame:GetAttribute("HudPlate") then return end
		frame:SetAttribute("HudPlate", true)
		local face, ring = piece(home, "HudPlateFace", "panel"), piece(home, "HudPlateTrim", "ring")
		ring.ImageTransparency = 0.86
		under(face, frame, 6)
		under(ring, frame, 5)
		local function fit()
			local size = ownSize(frame)
			local h = math.min(size.X, size.Y)
			if h <= 0 then return end
			for _, item in ipairs({ face, ring }) do fitPiece(item, h, 0, 0, 0, 0, h > 150) end
		end
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
	end

	-- one button for the whole game: green = do this now, glass = the rest, red = close / stop, ember = the picked tab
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
		local face = piece(home, "BtnFace", spec.art)
		face.ImageTransparency = spec.clear or 0
		under(face, button, 6)
		local ring = nil
		if spec.ring then
			ring = piece(home, "BtnRim", "ring")
			ring.ImageTransparency = spec.ring
			under(ring, button, 5)
		end
		local pad = button:FindFirstChildOfClass("UIPadding")
		if pad and button:GetAttribute("FinishPadT") == nil then
			button:SetAttribute("FinishPadT", pad.PaddingTop.Offset)
			button:SetAttribute("FinishPadB", pad.PaddingBottom.Offset)
		end
		local function refit(dy: number)
			local l, r, t, b = 0, 0, 0, 0
			if pad then
				-- (no lip any more: the words sit in the middle of the face)
				local spare = (button:GetAttribute("FinishPadT") or 0) + (button:GetAttribute("FinishPadB") or 0)
				l, r, t = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, math.floor(spare / 2)
				b = spare - t
				pad.PaddingTop, pad.PaddingBottom = UDim.new(0, t + dy), UDim.new(0, b - dy)
			end
			local size = ownSize(button)
			-- (a slider's knob is narrower than its own padding: the face would grow past the button)
			if size.X > 0 and l + r > size.X then l, r = size.X / 2, size.X / 2 end
			local h = math.min(size.X, size.Y)
			if h <= 0 then h = 36 end
			fitPiece(face, h, l, r, t, b)
			if ring then fitPiece(ring, h, l, r, t, b) end
		end
		refit(0)
		state[button] = { refit = refit, face = face, kind = kind, clear = spec.clear or 0 }
		button:SetAttribute("FinishKind", kind)
		if not button:GetAttribute("FinishWired") then
			button:SetAttribute("FinishWired", true)
			local function press(on: boolean)
				local st = state[button]
				if not st or st.kind == "disabled" then return end
				st.refit(if on then 1 else 0)
				st.face.ImageColor3 = if on then hex("#C9CCD2") else WHITE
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
		label.FontFace = BLACKFONT
		local stroke = label:FindFirstChild("TextStroke")
		if stroke and stroke:IsA("UIStroke") then stroke.Thickness, stroke.Transparency = 1, 0.55 end
	end

	-- the red X
	function L.Close(props)
		props = props or {}
		props.Size = props.Size or UDim2.fromOffset(34, 34)
		props.Text, props.BackgroundTransparency, props.AutoButtonColor = "", 1, false
		props.FontFace, props.TextSize, props.TextColor3 = nil, nil, nil
		local parent = props.Parent
		props.Parent = nil
		local button = New("TextButton", props, parent)
		button:SetAttribute("GlowKind", "close")
		L.Finish(button, "close")
		New("ImageLabel", { Name = "GlowX", BackgroundTransparency = 1, Image = Art.x, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.42, 0.42), ZIndex = button.ZIndex + 1 }, button)
		return button
	end

	-- tabs: glass, the picked one ember with white words (the old paint tells us which one it is)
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
					local on = button.BackgroundColor3 == C.Chalk
					if on ~= was then was = on L.Finish(button, if on then "tabOn" else "tab") end
					if on and label.TextColor3 ~= WHITE then label.TextColor3 = WHITE end
				end
				label.FontFace = BOLDFONT
				label.TextSize = 14
				button:GetPropertyChangedSignal("BackgroundColor3"):Connect(paint)
				label:GetPropertyChangedSignal("TextColor3"):Connect(paint)
				paint()
			end
		end
		return row, setActive
	end

	-- one smooth round bar
	local oldBar = L.Bar
	function L.Bar(props, color, _segments)
		local track, set = oldBar(props, color or EMBER, 0)
		track.BackgroundColor3, track.BackgroundTransparency = BLACK, 0.45
		for _, item in ipairs({ track, track:FindFirstChild("Fill") }) do New("UICorner", { CornerRadius = UDim.new(1, 0) }, item) end
		local stroke = track:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Color, stroke.Transparency = WHITE, 0.92 end
		return track, set
	end

	-- picked: an ember edge and a soft ember light, not a strip
	function L.Select(frame, on: boolean)
		local seam, halo = frame:FindFirstChild("LoadlineSeam"), frame:FindFirstChild("SelectStrip")
		if on then
			if seam then seam.Color, seam.Transparency, seam.Thickness = EMBER, 0, 2 end
			if not halo then
				halo = New("ImageLabel", { Name = "SelectStrip", BackgroundTransparency = 1, Image = Art.soft, ImageColor3 = EMBER, ImageTransparency = 0.72,
					Size = UDim2.fromScale(1, 1), ZIndex = 0 }, frame)
			end
		else
			if seam then seam.Color, seam.Transparency, seam.Thickness = WHITE, 0.86, 1 end
			if halo then halo:Destroy() end
		end
	end

	-- an item's place: a dark dip with one soft light in its colour (the light is the old "PlateRing": scripts breathe it)
	function L.Well(props, color)
		props = props or {}
		props.ClipsDescendants = true
		local well = L.Panel(props, "well")
		New("ImageLabel", { Name = "PlateRing", BackgroundTransparency = 1, Image = Art.soft, ImageColor3 = color or C.Ash, ImageTransparency = if color then 0.45 else 0.85,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.25, 1.25), ZIndex = well.ZIndex }, well)
		return well
	end
	-- "worn": straight, green, no tape
	function L.Tape(parent, text: string, z)
		local tape = New("ImageLabel", { Name = "Tape", BackgroundTransparency = 1, Image = Art.solid, ImageColor3 = GREEN, ScaleType = Enum.ScaleType.Slice, SliceCenter = SOLID,
			SliceScale = 7 / 32, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 5), Size = UDim2.fromOffset(math.max(48, 14 + 8 * #text), 18),
			ZIndex = z or parent.ZIndex + 4 }, parent)
		oldText({ Name = "Word", Text = text, FontFace = BLACKFONT, TextSize = 12, TextColor3 = hex("#0B2A1C"), TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1), ZIndex = tape.ZIndex + 1, Parent = tape }, "label")
		return tape
	end
	function L.TapeSlap(tape, onContact)
		tape.ImageTransparency = 1
		L.Tween(tape, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { ImageTransparency = 0 })
		if onContact then onContact() end
	end
	function L.ChalkPuff() end
	L.Knurl = nil
	local oldStrip = L.Strip
	function L.Strip(parent, props)
		local strip = oldStrip(parent, props)
		strip.BackgroundColor3 = EMBER
		strip.Size = UDim2.new(0, 4, strip.Size.Y.Scale, strip.Size.Y.Offset)
		New("UICorner", { CornerRadius = UDim.new(1, 0) }, strip)
		return strip
	end
	local oldModal = L.SkinModal
	function L.SkinModal(modal, tabs, onTab)
		local setActive = oldModal(modal, tabs, onTab)
		if modal.panel and not oldFrame(modal.panel) then GlowSkin.Window(modal) end
		return setActive
	end
end

-- a window's header: no plate, no clay icon, straight white title
function GlowSkin.Window(modal)
	local panel, title = modal.panel, modal.title
	local plate = panel:FindFirstChild("HeaderPlate")
	if plate then plate.Visible = false end
	local row = title and title:FindFirstAncestor("TitleRow")
	local art = row and row:FindFirstChild("TitleArt")
	if art then art.Visible = false end
	if title then
		title.FontFace = BLACKFONT
		title.TextColor3 = WHITE
	end
end

------------------------------------------------------------------------
-- THEME
------------------------------------------------------------------------
local BARE = { pill = true, chip = true }
function GlowSkin.Theme(Theme)
	function Theme.TextDepth() end
	function Theme.Uppercase(label) label:SetAttribute("Upper", true) end
	local setPiece = Theme.SetPiece
	function Theme.SetPiece(gui, name)
		local result = setPiece(gui, name)
		for _, child in ipairs(gui:GetChildren()) do
			if child:IsA("UICorner") and child.CornerRadius == UDim.new(0, 3) then child.CornerRadius = UDim.new(0, 11)
			elseif child:IsA("UIStroke") then
				child.Color, child.Transparency = WHITE, 0.86
				if BARE[name] then child.Enabled = false end
			end
		end
		if BARE[name] then gui.BackgroundTransparency = 1 end -- (a count or a coin number stands on the glass by itself)
		return result
	end
	local setStyle = Theme.SetButtonStyle
	function Theme.SetButtonStyle(button, style)
		setStyle(button, style)
		if button:GetAttribute("TabButton") then
			for _, child in ipairs(button:GetChildren()) do
				if child:IsA("UIStroke") or child:IsA("UIGradient") then child.Enabled = false end
			end
			local spec = KIND[if style == "Flat" then "tab" else "tabOn"]
			local Loadline = require(script.Parent.Loadline)
			Loadline.Finish(button, if style == "Flat" then "tab" else "tabOn", homeOf(button))
			for _, item in ipairs(button:GetDescendants()) do
				if item:IsA("TextLabel") and not item:GetAttribute("KeepColor") then item.TextColor3 = spec.text end
				if item:IsA("ImageLabel") and item.Name == "Icon" and not item:GetAttribute("KeepColor") then item.ImageColor3 = spec.text end
			end
		end
	end
end

------------------------------------------------------------------------
-- KIT
------------------------------------------------------------------------
-- buy slabs: the price button is green, a sold-out or waiting one is glass
local SLAB = { Gold = "primary", Green = "primary", Grey = "secondary", Navy = "tab", Red = "ember" }
local TAG = { Red = "ember", Gold = "ember", Green = "primary" }
local function slabFace(slab: GuiObject, kind: string)
	local spec = KIND[kind]
	local face, ring = slab:FindFirstChild("GlowFace"), slab:FindFirstChild("GlowRing")
	if not face then
		for _, name in ipairs({ "Lip", "Body", "Stripes12", "Stripes" }) do
			local old = slab:FindFirstChild(name)
			if old then
				old.Visible = false
				old:SetAttribute("FlatBar", true) -- (the words' box: no room kept for a slant)
			end
		end
		face, ring = piece(slab, "GlowFace", spec.art), piece(slab, "GlowRing", "ring")
		face.ZIndex, ring.ZIndex = slab.ZIndex, slab.ZIndex + 1
		local function fit()
			local size = ownSize(slab)
			local h = math.min(size.X, size.Y)
			if h <= 0 then h = 32 end
			fitPiece(face, h, 0, 0, 0, 0)
			fitPiece(ring, h, 0, 0, 0, 0)
		end
		slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
		for _, item in ipairs(slab:GetDescendants()) do
			if item:IsA("TextLabel") then item.FontFace = BLACKFONT end
		end
	end
	face.Image = Art[spec.art]
	ring.ImageTransparency = spec.ring or 1
	local ink = spec.stroke or hex("#101216")
	for _, item in ipairs(slab:GetDescendants()) do
		if item:IsA("UIStroke") and item.Name == "TextStroke" then item.Color = ink end
		if item:IsA("ImageLabel") and item:GetAttribute("InkOf") then item.ImageColor3 = ink end
	end
end

-- one tidy pass over a window's own hand-made parts (and whatever is added later)
local OLD_PARTS = { Rays = true, Gloss = true, InnerRing = true, Lip = true, TopLight = true, ShineClip = true, Hex = true, Stripes = true, BadgeShade = true, Underline = true }
local function tidy(item: Instance)
	if OLD_PARTS[item.Name] and item:IsA("GuiObject") then
		item.Visible = false
	elseif item:IsA("UIGradient") and item.Name == "Face" and item.Parent and item.Parent.Name == "Tile" then
		item.Rotation, item.Color = 90, CARD
	elseif item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
		local face = item.FontFace
		if face.Style == Enum.FontStyle.Italic then item.FontFace = Font.new(face.Family, face.Weight) end
	elseif item:IsA("UICorner") then
		local r = item.CornerRadius
		if r.Scale == 0 and r.Offset > 0 and r.Offset <= 8 then
			local p = item.Parent
			if p and p:IsA("GuiObject") and p.AbsoluteSize.Y > 44 then item.CornerRadius = UDim.new(0, 11) end
		end
	end
end

function GlowSkin.Kit(Kit, Theme)
	local Loadline = require(script.Parent.Loadline)
	local closeButton = Kit.CloseButton
	function Kit.CloseButton(props)
		local button = closeButton(props)
		button:SetAttribute("GlowKind", "close")
		Theme.SetButtonStyle(button, "Red")
		for _, item in ipairs(button:GetDescendants()) do
			if item:IsA("ImageLabel") and item.Name ~= "BtnFace" and item.Name ~= "BtnRim" then item.Visible = false end
		end
		New("ImageLabel", { Name = "GlowX", BackgroundTransparency = 1, Image = Art.x, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.42, 0.42), ZIndex = button.ZIndex + 1 }, button):SetAttribute("KeepColor", true)
		return button
	end
	local modalOf = Kit.Modal
	function Kit.Modal(spec)
		local modal = modalOf(spec)
		if not oldFrame(modal.panel) then GlowSkin.Window(modal) end
		return modal
	end
	local calm = Kit.Calm
	function Kit.Calm(root)
		calm(root)
		if oldFrame(root) then return end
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
	local tagOf = Kit.SlantTag
	function Kit.SlantTag(text, style, props)
		local tag, setText = tagOf(text, style, props)
		for _, item in ipairs(tag:GetDescendants()) do
			if item:IsA("TextLabel") then item.FontFace = BLACKFONT end
		end
		return tag, setText
	end
	local giftOf = Kit.GiftTile
	function Kit.GiftTile(props, opts)
		local tile = giftOf(props, opts)
		local size = tile.Size
		tile.Image = ""
		slabFace(tile, "secondary")
		tile.Size = size
		for _, name in ipairs({ "Icon", "Text" }) do
			local item = tile:FindFirstChild(name)
			if item then item.ZIndex = tile.ZIndex + 2 end
		end
		return tile
	end
	-- candy stripes and rainbow rings are the old look: the title stays white
	function Kit.FancyTitle(label)
		label.FontFace = BLACKFONT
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
		for _, item in ipairs(tag:GetChildren()) do
			if item:IsA("UIStroke") or item:IsA("UIGradient") then item.Enabled = false end
		end
		word.TextColor3 = color:Lerp(WHITE, 0.15)
		word.FontFace = BLACKFONT
		return tag, word
	end
	local barOf = Kit.Bar
	function Kit.Bar(color, props, opts)
		local track, set, fill0 = barOf(color, props, opts)
		for _, item in ipairs({ track, track:FindFirstChild("Fill") }) do
			local corner = item:FindFirstChildOfClass("UICorner")
			if corner then corner.CornerRadius = UDim.new(1, 0) end
		end
		local stroke = track:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Color, stroke.Transparency = WHITE, 0.92 end
		return track, set, fill0
	end
	local tileOf = Kit.IconTile
	function Kit.IconTile(icon, color, size, props)
		local tile = tileOf(icon, color, size, props)
		local corner = tile and tile:FindFirstChildOfClass("UICorner")
		if corner and corner.CornerRadius.Scale == 0 then corner.CornerRadius = UDim.new(0, 9) end
		return tile
	end
	-- (Studio only) Workspace attribute TestOpenWindow = a window's ScreenGui name opens it for a screenshot; "" closes the open one.
	-- (a window that must be filled: UIBus' own TestUIBus = "OpenRoad" / "OpenShop:Boosts")
	if game:GetService("RunService"):IsStudio() then
		workspace:GetAttributeChangedSignal("TestOpenWindow"):Connect(function()
			local want = workspace:GetAttribute("TestOpenWindow")
			for _, modal in ipairs(Kit.Modals) do
				if want == "" and modal.isOpen() then modal.close() elseif modal.gui.Name == want then modal.open() end
			end
		end)
	end
end

return GlowSkin
