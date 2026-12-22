-- Loadline (15 Dec 2026): GYM ARC's OWN UI identity, "LOADLINE" (industrial gym equipment + premium sportswear). Owner, on
-- the Silver's-style inventory: "this is too close to silver's gym one, it will look like we are copycat". Spec: vault
-- GYM ARC/Progress/2026-12-15 Original UI identity - LOADLINE (ChatGPT).md. Every GYM ARC screen uses it (Theme/Kit's look
-- functions draw it too: the LOADLINE_LEVER blocks), so there is ONE look and no fallback to an old one.
--   matte carbon / graphite panels, dark 1 px seams, ONE clipped bottom-right corner on major windows and primary buttons
--   only, a thick vertical ID strip beside major headings; Montserrat ExtraBold headings, Montserrat Bold numbers,
--   Builder Sans body; sentence case (UPPERCASE only for ranks and titles); ember = the ONE action per panel, brass = cash
--   only, green = success; selected = a fully tinted surface (never an underline); weighted, segmented motion.
-- API (sizes in Kit mockup px):
--   Loadline.Skin(frame, tone?, clipped?)    "window" | "panel" | "card" | "raised" | "well"; clipped = the cut corner
--   Loadline.Panel(props, tone?, clipped?)   a new skinned Frame
--   Loadline.Text(props, kind?)              "title" | "heading" | "label" | "value" | "body"
--   Loadline.Strip(parent, props?)           the vertical ID strip (beside a heading)
--   Loadline.Button(text, props, opts?)      -> button, label; opts { kind = "primary"|"secondary"|"quiet"|"disabled"|"danger", width, height, textSize }
--   Loadline.SetButton(button, kind, text?)
--   Loadline.Tabs(list, onSelect, props?)    -> row, setActive(id); the selected tab is a fully tinted chalk slab
--   Loadline.Bar(props, color?, segments?)   -> track, set(f); a segmented fill (default 10 segments; 0 = smooth)
--   Loadline.Tile(label, value, props, color?) -> tile, valueLabel
--   Loadline.Section(text, props)            a small ash label
--   Loadline.Close(props)                    the X
--   Loadline.Select(frame, on)               marks a card as selected / worn (tinted surface + chalk ID strip)
--   Loadline.Gauge(props, segments?)         -> frame, set(f, complete?)  the ARC Gauge: 9 plates on a semicircle
--   Loadline.SkinModal(modal, tabs?, onTab?) a Kit.Modal in LOADLINE dress; returns setActive(id)
--   Loadline.Colors, Loadline.Fonts, Loadline.New, Loadline.ClipImage
local UI = script.Parent

local Loadline = {}

local function hex(h: string): Color3 return Color3.fromHex(h) end
Loadline.Colors = {
	Carbon = hex("#101214"), Graphite = hex("#1C2024"), Raised = hex("#272D33"), Seam = hex("#363B42"),
	Chalk = hex("#F4F5F1"), Ash = hex("#BCC3CA"), Ember = hex("#F17852"), Brass = hex("#C49A48"), Green = hex("#65C69B"),
	Hover = hex("#323840"), Selected = hex("#333A42"),
	-- (15 Dec, LOADLINE 2.0, ChatGPT's creative guide: "the structure is neutral, the content is colourful") the surfaces
	-- above and below graphite, and one colour per system: blue = EXP / training, violet = genes, red = bosses
	Deep = hex("#0B0D0F"), Steel = hex("#353D45"), Edge = hex("#49525B"), Steel2 = hex("#89929C"),
	Blue = hex("#65A9EB"), Violet = hex("#A48AE8"), Boss = hex("#E65B59"),
	EmberLight = hex("#FF9C7B"), EmberDeep = hex("#B94E32"), EmberText = hex("#211610"),
}
-- rarity = the competition plate's colour (legendary = pale competition yellow, never the brass of cash)
Loadline.Rarity = {
	Common = hex("#BEC5CB"), Uncommon = hex("#54B985"), Rare = hex("#529FE8"), Epic = hex("#A181E7"),
	Legendary = hex("#F0DF83"), Mythic = hex("#E65B59"), Limited = hex("#9DE7ED"),
}
local C = Loadline.Colors
-- (old key names some screens still read)
C.Text, C.Muted, C.Dim, C.Gold, C.Red, C.Track, C.Edge = C.Chalk, C.Ash, hex("#62676E"), C.Brass, C.Ember, C.Carbon, C.Seam

local MONT = "rbxasset://fonts/families/Montserrat.json"
local BUILDER = "rbxasset://fonts/families/BuilderSans.json"
Loadline.Fonts = {
	Title = Font.new(MONT, Enum.FontWeight.ExtraBold),
	Heading = Font.new(MONT, Enum.FontWeight.ExtraBold),
	Value = Font.new(MONT, Enum.FontWeight.Bold),
	Label = Font.new(BUILDER, Enum.FontWeight.Bold),
	Body = Font.new(BUILDER, Enum.FontWeight.Medium),
}

Loadline.ClipImage = { Fill = "rbxassetid://86279265755081", Edge = "rbxassetid://96629117477231", Slice = Rect.new(32, 32, 96, 96), Scale = 0.43 }
local CLIP = Loadline.ClipImage

local New
local function drawX(parent: GuiObject, color: Color3)
	local folder = parent:FindFirstChild("LoadlineX") or Instance.new("Folder")
	folder.Name = "LoadlineX"
	folder:ClearAllChildren()
	for _, r in ipairs({ 45, -45 }) do
		local bar = Instance.new("Frame")
		bar.Name = "Bar"; bar.AnchorPoint = Vector2.new(0.5, 0.5); bar.Position = UDim2.fromScale(0.5, 0.5); bar.Size = UDim2.new(0.62, 0, 0, 3)
		bar.Rotation = r; bar.BorderSizePixel = 0; bar.BackgroundColor3 = color; bar.ZIndex = parent.ZIndex + 2; bar.Parent = folder
	end
	folder.Parent = parent
	return function(c: Color3) for _, b in ipairs(folder:GetChildren()) do b.BackgroundColor3 = c end end
end
function New(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then inst[k] = v end
	end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	if props and props.Parent then inst.Parent = props.Parent end
	return inst
end
Loadline.New = New

-- (LOADLINE 2.0) every surface is lit from above: a 3-stop vertical face, a lit top edge, a darker floor
local FACES = {
	window = { hex("#242A30"), hex("#1C2024"), hex("#16191D") },
	panel = { hex("#22282E"), hex("#1C2024"), hex("#171A1E") },
	card = { hex("#31373F"), hex("#272D33"), hex("#202428") },
	raised = { hex("#31373F"), hex("#272D33"), hex("#202428") },
	well = { hex("#060708"), hex("#0B0D0F"), hex("#111417") },
}
local EMBER_FACE = { hex("#FA8D6B"), hex("#F17852"), hex("#E66742") }
local SECOND_FACE = { hex("#3B434C"), hex("#343C44"), hex("#272D33") }
local OFF_FACE = { hex("#22272C"), hex("#1E2226"), hex("#1A1D21") }
local function faceSeq(t): ColorSequence
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, t[1]), ColorSequenceKeypoint.new(0.45, t[2]), ColorSequenceKeypoint.new(1, t[3]) })
end
Loadline.FaceSeq = faceSeq
local TONES = {
	window = { C.Graphite, 0 }, panel = { C.Graphite, 0.02 }, card = { C.Raised, 0 }, raised = { C.Raised, 0 }, well = { C.Carbon, 0 },
}
local LIGHT = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) })
-- subtle directional light: a touch lighter at the top-left, never metal
local function lightFor(color: Color3): ColorSequence
	return ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.045), color:Lerp(Color3.new(0, 0, 0), 0.08))
end

local function clear(frame: Instance)
	for _, child in ipairs(frame:GetChildren()) do
		if child:IsA("UIGradient") or child:IsA("UIStroke") or child:IsA("UICorner") then child:Destroy() end
		if child.Name == "LoadlineFill" or child.Name == "LoadlineLayers" or child.Name == "LoadlineEdge" or child.Name == "SilverBrackets" or child.Name == "LoadlineLip"
			or child.Name == "LoadlineLit" or child.Name == "LoadlineDepth" then child:Destroy() end
	end
end

-- a layer that must sit UNDER its frame's content: ZIndex 0 in a Sibling ScreenGui, the frame's own ZIndex in a Global one
local function underContent(layer: GuiObject, frame: GuiObject)
	local function place()
		local sg = frame:FindFirstAncestorWhichIsA("LayerCollector")
		layer.ZIndex = if sg and (sg :: any).ZIndexBehavior == Enum.ZIndexBehavior.Global then frame.ZIndex else 0
	end
	place()
	frame.AncestryChanged:Connect(place)
	frame:GetPropertyChangedSignal("ZIndex"):Connect(place)
end
Loadline.UnderContent = underContent

-- the cut corner: two sliced images under the frame's content (the frame's own background goes clear)
local function clipLayers(frame: GuiObject, color: Color3, alpha: number, faces)
	frame.BackgroundTransparency = 1
	local fill = New("ImageLabel", { Name = "LoadlineFill", BackgroundTransparency = 1, Image = CLIP.Fill, ImageColor3 = if faces then Color3.new(1, 1, 1) else color, ImageTransparency = alpha,
		ScaleType = Enum.ScaleType.Slice, SliceCenter = CLIP.Slice, SliceScale = CLIP.Scale, Size = UDim2.fromScale(1, 1), ZIndex = frame.ZIndex, Parent = frame })
	if faces then
		New("UIGradient", { Name = "Light", Rotation = 90, Color = faceSeq(faces), Parent = fill })
	else
		New("UIGradient", { Name = "Light", Rotation = 110, Color = lightFor(Color3.new(1, 1, 1)), Parent = fill })
	end
	local edge = New("ImageLabel", { Name = "LoadlineEdge", BackgroundTransparency = 1, Image = CLIP.Edge, ImageColor3 = if faces then C.Edge else C.Seam, ImageTransparency = if faces then 0.35 else 0,
		ScaleType = Enum.ScaleType.Slice, SliceCenter = CLIP.Slice, SliceScale = CLIP.Scale, Size = UDim2.fromScale(1, 1), ZIndex = frame.ZIndex, Parent = frame })
	underContent(fill, frame)
	underContent(edge, frame)
	return fill
end

-- (LOADLINE 2.0) the lit top edge: a 1 px line of light just inside the top (under the content)
local function litLine(frame: GuiObject, color: Color3, alpha: number, inset: number?)
	local line = New("Frame", { Name = "LoadlineLit", BackgroundColor3 = color, BackgroundTransparency = alpha, BorderSizePixel = 0,
		Position = UDim2.fromOffset(inset or 4, 1), Size = UDim2.new(1, -2 * (inset or 4), 0, 1), ZIndex = frame.ZIndex, Parent = frame })
	underContent(line, frame)
	return line
end
-- depth under a surface (Roblox UIShadow: no blur = a solid lip, blur = a soft drop shadow); silently none where missing
local function depth(frame: GuiObject, color: Color3, alpha: number, offsetY: number, blur: number, spread: number?)
	local ok, sh = pcall(Instance.new, "UIShadow")
	if not ok or not sh then return nil end
	sh.Name = "LoadlineDepth"
	pcall(function()
		(sh :: any).Color = color;
		(sh :: any).Transparency = alpha;
		(sh :: any).BlurRadius = UDim.new(0, blur);
		(sh :: any).Offset = UDim2.fromOffset(0, offsetY);
		(sh :: any).Spread = UDim2.fromOffset(spread or 0, spread or 0)
	end)
	sh.Parent = frame
	return sh
end
Loadline.Depth = depth
Loadline.LitLine = litLine

function Loadline.Skin(frame: GuiObject, tone: string?, clipped: boolean?)
	if tone and not TONES[tone] then warn("[Loadline] unknown tone '" .. tostring(tone) .. "' on " .. frame:GetFullName()) end
	local t = TONES[tone or "panel"] or TONES.panel
	frame.BorderSizePixel = 0
	if frame:IsA("ImageLabel") or frame:IsA("ImageButton") then (frame :: any).Image = "" end
	clear(frame)
	local key = if TONES[tone or "panel"] then (tone or "panel") else "panel"
	local faces = FACES[key]
	if clipped then
		clipLayers(frame, t[1], t[2], faces)
	else
		frame.BackgroundColor3 = Color3.new(1, 1, 1)
		frame.BackgroundTransparency = t[2]
		New("UIGradient", { Name = "LoadlineFace", Rotation = 90, Color = faceSeq(faces), Transparency = LIGHT, Parent = frame })
		New("UIStroke", { Name = "LoadlineSeam", Color = if key == "well" then C.Deep else C.Edge, Transparency = if key == "well" then 0 else 0.4, Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = frame })
		New("UICorner", { Name = "LoadlineCorner", CornerRadius = UDim.new(0, 3), Parent = frame })
	end
	if key == "well" then
		-- a recessed well: the light catches its BOTTOM edge, not its top
		local lit = litLine(frame, C.Chalk, 0.9, 3)
		lit.Position = UDim2.new(0, 3, 1, -2)
	elseif key == "window" then
		litLine(frame, hex("#929BA3"), 0.62, 6)
		depth(frame, Color3.new(0, 0, 0), 0.5, 8, 18, 2)
	else
		litLine(frame, C.Chalk, if key == "panel" then 0.86 else 0.8, 3)
	end
	frame:SetAttribute("Loadline", tone or "panel")
	return frame
end

function Loadline.Panel(props, tone: string?, clipped: boolean?)
	return Loadline.Skin(New("Frame", props), tone, clipped)
end

local KINDS = {
	-- (LOADLINE 2.0: "the text is too small and too uniform"; phone scale title 26, section 19, body 14-15)
	title = { Loadline.Fonts.Title, 27, C.Chalk },
	heading = { Loadline.Fonts.Heading, 19, C.Chalk },
	label = { Loadline.Fonts.Label, 13, C.Ash },
	value = { Loadline.Fonts.Value, 22, C.Chalk },
	body = { Loadline.Fonts.Body, 15, C.Ash },
}
function Loadline.Text(props, kind: string?)
	if kind and not KINDS[kind] then warn("[Loadline] unknown text kind '" .. tostring(kind) .. "'") end
	local k = KINDS[kind or "body"] or KINDS.body
	local label = New("TextLabel", { BackgroundTransparency = 1, FontFace = k[1], TextSize = k[2], TextColor3 = k[3],
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd })
	for key, v in pairs(props or {}) do
		if key ~= "Parent" then label[key] = v end
	end
	label.Parent = props and props.Parent
	return label
end

function Loadline.Section(text: string, props)
	props = props or {}
	props.Text = text
	return Loadline.Text(props, "label")
end

-- the thick vertical identification strip beside a major heading
function Loadline.Strip(parent: Instance, props)
	props = props or {}
	props.Name = props.Name or "IdStrip"
	props.BackgroundColor3 = props.BackgroundColor3 or C.Chalk
	props.BorderSizePixel = 0
	props.Size = props.Size or UDim2.fromOffset(12, 26)
	props.Parent = parent
	local strip = New("Frame", props)
	if Loadline.Knurl then Loadline.Knurl(strip) end
	return strip
end

-- buttons: primary = the ember slab with a cut corner and dark words (one per panel); secondary = a raised charcoal slab
-- (16 Dec, owner on the TRAIN button: "This looks so low effort and low quality") a FINISHED slab, the same for every
-- button kind, in LOADLINE's own shape (one clipped bottom-right corner): a darker lip under the face, a 3-stop face lit
-- from above (rich ember, deeper at the bottom), a soft painted sheen in the top band, a painted inner rim light (bright
-- along the top, faint down the sides), one ~2.5 px dark outline round face and lip together; bold white words with a
-- dark stroke. Pressing sinks the face (and the words) into the lip, hover lights the rim, and the one main call to
-- action (attribute MainCTA, or the tutorial's GoTo) gets a slow idle shine. Art: vault GYM ARC/Art/UIKit/button_16dec.
-- The layers are sized to the button's REAL edges: Kit.Button pads its content (12 px sides, the lip at the bottom) and a
-- full-size layer inside that padding came out inset (the v4217 TRAIN slab was 50x33 inside a 74x40 button).
local FINISH_ART = { Outline = "rbxassetid://140521866876023", Rim = "rbxassetid://134564293617836", Sheen = "rbxassetid://136523223708895" }
Loadline.FinishArt = FINISH_ART
-- 0.3 = a ~8 px corner cut and a ~1.8 px outline (CLIP.Scale 0.43 gave 12 px / 2.6 px: "oversized clip, heavy outline")
local FINISH_SCALE = 0.3
local FINISH_KINDS = {
	-- (review 1, 6.8/10: "muddy gradients, heavy outlines, weak top highlight, oversized corner cut, heavy type")
	-- (review 2, 7.9/10: lighter text outline, crisper top highlight, solid lip, livelier secondary)
	primary = { face = { hex("#FFA078"), hex("#F17852"), hex("#DC5030") }, lip = hex("#A63B23"), outline = hex("#3A160B"),
		rim = hex("#FFD2AF"), rimA = 0, sheenA = 0.1, text = hex("#FFF9F2"), stroke = hex("#783823") },
	secondary = { face = { hex("#56616D"), hex("#3B444E"), hex("#292F36") }, lip = hex("#171C21"), outline = hex("#0E1114"),
		rim = hex("#AEB8C1"), rimA = 0, sheenA = 0.4, text = hex("#FFF9F2"), stroke = hex("#171C22") },
	disabled = { face = { hex("#2A2F35"), hex("#23272C"), hex("#1D2024") }, lip = hex("#0E1012"), outline = hex("#07080A"),
		rim = hex("#8A9199"), rimA = 0.8, sheenA = 0.85, text = hex("#7A8088"), stroke = nil },
}
Loadline.FinishKinds = FINISH_KINDS
local FINISH_NAMES = { "BtnLip", "BtnFace", "BtnSheen", "BtnRim", "BtnOutline", "BtnShine" }
local finishState = setmetatable({}, { __mode = "k" })
local function finishIsPress(input: InputObject): boolean
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA
end
-- kind = "primary" | "secondary" | "disabled"; home = where the layers live (a Folder when the button has a list layout)
function Loadline.Finish(button: GuiObject, kind: string, home: Instance?)
	local spec = FINISH_KINDS[kind] or FINISH_KINDS.secondary
	home = home or button
	for _, name in ipairs(FINISH_NAMES) do
		for _, parent in ipairs({ home, button }) do
			local old = parent:FindFirstChild(name)
			if old then old:Destroy() end
		end
	end
	-- (equal ZIndex siblings draw in no fixed order: the face covered the outline) each layer gets its own step under the
	-- content: lip -5, face -4, sheen / shine -3, rim -2, outline -1 (a Global gui: the button's own ZIndex minus the step)
	local function layer(name: string, image: string, color: Color3, alpha: number?, step: number)
		local l = New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ImageColor3 = color, ImageTransparency = alpha or 0,
			ScaleType = Enum.ScaleType.Slice, SliceCenter = CLIP.Slice, SliceScale = FINISH_SCALE, ZIndex = button.ZIndex, Parent = home })
		local function place()
			local sg = button:FindFirstAncestorWhichIsA("LayerCollector")
			l.ZIndex = if sg and (sg :: any).ZIndexBehavior == Enum.ZIndexBehavior.Global then button.ZIndex - step else -step
		end
		place()
		button.AncestryChanged:Connect(place)
		button:GetPropertyChangedSignal("ZIndex"):Connect(place)
		return l
	end
	local lip = layer("BtnLip", CLIP.Fill, spec.lip, 0, 5)
	local face = layer("BtnFace", CLIP.Fill, Color3.new(1, 1, 1), 0, 4)
	New("UIGradient", { Name = "Light", Rotation = 90, Color = faceSeq(spec.face), Parent = face })
	local sheen = layer("BtnSheen", FINISH_ART.Sheen, Color3.new(1, 1, 1), spec.sheenA, 3)
	local rim = layer("BtnRim", FINISH_ART.Rim, spec.rim, spec.rimA, 2)
	local outline = layer("BtnOutline", FINISH_ART.Outline, spec.outline, 0, 1)
	local shine = nil
	if kind == "primary" and (button:GetAttribute("MainCTA") or button.Name == "GoTo") then
		shine = layer("BtnShine", CLIP.Fill, Color3.new(1, 1, 1), 0, 3)
		local band = New("UIGradient", { Rotation = 18, Offset = Vector2.new(-1.2, 0), Parent = shine, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.74),
			NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) })
		local myShine = shine
		task.spawn(function()
			while myShine.Parent do
				task.wait(3.4)
				if not myShine.Parent then break end
				if button.Visible and not Loadline.Reduced() then
					band.Offset = Vector2.new(-1.2, 0)
					Loadline.Tween(band, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, { Offset = Vector2.new(1.2, 0) })
				end
			end
		end)
	end
	local pad = button:FindFirstChildOfClass("UIPadding")
	if pad and button:GetAttribute("FinishPadT") == nil then
		button:SetAttribute("FinishPadT", pad.PaddingTop.Offset)
		button:SetAttribute("FinishPadB", pad.PaddingBottom.Offset)
	end
	local function refit(dy: number)
		local pl, pr, pt, pb = 0, 0, 0, 0
		if pad then
			pl, pr = pad.PaddingLeft.Offset, pad.PaddingRight.Offset
			pt, pb = button:GetAttribute("FinishPadT") or 0, button:GetAttribute("FinishPadB") or 0
		end
		local lipPx = math.clamp(math.floor(button.AbsoluteSize.Y * 0.1 + 0.5), 3, math.max(3, pb))
		if button.AbsoluteSize.Y < 1 then lipPx = math.max(3, math.min(pb, 4)) end
		lipPx = math.max(lipPx, math.min(pb, 4))
		-- the words centre on the FACE: Kit.Button reserves a full lip (18% of the height) at the bottom, the visible lip is
		-- thinner now, so the spare goes on top (review 3: "labels sit ~4 px too high")
		local spare = math.max(0, pb - lipPx)
		local curT, curB = pt + math.floor(spare / 2) + dy, pb - math.ceil(spare / 2) - dy
		if pad then
			pad.PaddingTop = UDim.new(0, curT)
			pad.PaddingBottom = UDim.new(0, curB)
		end
		local fullPos, fullSize = UDim2.fromOffset(-pl, -curT), UDim2.new(1, pl + pr, 1, curT + curB)
		lip.Position, lip.Size = fullPos, fullSize
		outline.Position, outline.Size = fullPos, fullSize
		local facePos, faceSize = UDim2.fromOffset(-pl, -curT + dy), UDim2.new(1, pl + pr, 1, curT + curB - lipPx)
		for _, l in ipairs({ face, sheen, rim, shine }) do
			if l then l.Position, l.Size = facePos, faceSize end
		end
		return lipPx
	end
	local lipPx = refit(0)
	finishState[button] = { refit = refit, rim = rim, spec = spec, kind = kind, sink = math.max(2, math.floor(lipPx * 0.6)) }
	button:SetAttribute("FinishKind", kind)
	if not button:GetAttribute("FinishWired") then
		button:SetAttribute("FinishWired", true)
		local down = false
		local function press(on: boolean)
			local st = finishState[button]
			if not st or (on and st.kind == "disabled") or down == on then return end
			down = on
			st.refit(if on then st.sink else 0)
		end
		local function hover(on: boolean)
			local st = finishState[button]
			if not st or st.kind == "disabled" then return end
			st.rim.ImageTransparency = if on then 0 else st.spec.rimA
		end
		if button:IsA("GuiButton") then
			button.InputBegan:Connect(function(input) if finishIsPress(input) then press(true) end end)
			button.InputEnded:Connect(function(input) if finishIsPress(input) then press(false) end end)
		end
		button.MouseEnter:Connect(function() hover(true) end)
		button.MouseLeave:Connect(function() hover(false) press(false) end)
		button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			if button:GetAttribute("FinishKind") and button.BackgroundTransparency < 1 then button.BackgroundTransparency = 1 end
		end)
	end
	button.BackgroundTransparency = 1
	return spec
end
-- the words on a finished button: bold white Montserrat with a dark stroke (sized from the text)
function Loadline.FinishWords(label: TextLabel, spec)
	label.TextColor3 = spec.text
	label.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
	local stroke = label:FindFirstChild("TextStroke") or label:FindFirstChildOfClass("UIStroke")
	if spec.stroke then
		if not stroke then stroke = New("UIStroke", { Name = "TextStroke", ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label }) end
		stroke.Enabled = true
		stroke.Color = spec.stroke
		stroke.Thickness = math.clamp(label.TextSize * 0.06, 1, 2)
		stroke.Transparency = 0
		stroke.LineJoinMode = Enum.LineJoinMode.Round
	elseif stroke then
		stroke.Enabled = false
	end
end

function Loadline.SetButton(button: GuiButton, kind: string, text: string?)
	if kind == "quiet" or kind == "danger" then kind = "secondary" end
	button:SetAttribute("LoadlineKind", kind)
	local label = button:FindFirstChild("Label") :: TextLabel?
	if text and label then label.Text = text end
	clear(button)
	-- (16 Dec) every kind is the finished slab now (Loadline.Finish); the old branches below are kept for reference only
	if kind == "primary" or kind == "secondary" or kind == "disabled" then
		local spec = Loadline.Finish(button, kind, button)
		if label then
			Loadline.FinishWords(label, spec)
			label.Size = UDim2.new(1, -12, 1, -4)
		end
	elseif kind == "primary" then
		local lip = New("ImageLabel", { Name = "LoadlineLip", BackgroundTransparency = 1, Image = CLIP.Fill, ImageColor3 = C.EmberDeep,
			ScaleType = Enum.ScaleType.Slice, SliceCenter = CLIP.Slice, SliceScale = CLIP.Scale, Position = UDim2.fromOffset(0, 3), Size = UDim2.fromScale(1, 1),
			ZIndex = button.ZIndex, Parent = button })
		underContent(lip, button)
		clipLayers(button, C.Ember, 0, EMBER_FACE)
		local edge = button:FindFirstChild("LoadlineEdge")
		if edge then edge:Destroy() end
		litLine(button, hex("#FFC4AE"), 0.35, 3)
		if label then label.TextColor3 = C.EmberText end
	else
		local off = kind == "disabled"
		button.BackgroundColor3 = Color3.new(1, 1, 1)
		button.BackgroundTransparency = 0
		New("UIGradient", { Name = "LoadlineFace", Rotation = 90, Color = faceSeq(if off then OFF_FACE else SECOND_FACE), Parent = button })
		New("UIStroke", { Name = "LoadlineSeam", Color = if off then C.Seam else hex("#535D66"), Transparency = if off then 0 else 0.35, Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
		New("UICorner", { Name = "LoadlineCorner", CornerRadius = UDim.new(0, 3), Parent = button })
		if not off then
			litLine(button, C.Chalk, 0.82, 3)
			depth(button, hex("#0E1012"), 0, 2, 0)
		end
		if label then label.TextColor3 = if off then C.Dim else C.Chalk end
	end
	button.Active = kind ~= "disabled"
	button.AutoButtonColor = false
end

function Loadline.Button(text: string, props, opts)
	opts = opts or {}
	props = props or {}
	local w, h = opts.width or 140, opts.height or 34
	props.Size = props.Size or UDim2.fromOffset(w, h)
	props.Text = ""
	props.AutoButtonColor = false
	local button = New("TextButton", props)
	local label = New("TextLabel", { Name = "Label", BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0),
		FontFace = Loadline.Fonts.Heading, TextSize = opts.textSize or 15, TextColor3 = C.Chalk, Text = text,
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = button.ZIndex + 1, Parent = button })
	Loadline.SetButton(button, opts.kind or "secondary")
	-- weighted press: a short compression, no bounce
	local scale = New("UIScale", { Name = "Press", Parent = button })
	local hovered = false
	local function to(v: number, t: number, style)
		if Loadline.Reduced() then scale.Scale = 1 return end
		Loadline.Tween(scale, t, style, Enum.EasingDirection.Out, { Scale = v })
	end
	button.MouseEnter:Connect(function() hovered = true if button.Active then to(1.015, 0.1, Enum.EasingStyle.Quad) end end)
	button.MouseLeave:Connect(function() hovered = false to(1, 0.12, Enum.EasingStyle.Quad) end)
	-- (LOADLINE 2.0) the face travels down onto its depth while pressed
	local function travel(down: boolean)
		local dy = if down then 2 else 0
		local fill, lit = button:FindFirstChild("LoadlineFill"), button:FindFirstChild("LoadlineLit")
		if fill then (fill :: GuiObject).Position = UDim2.fromOffset(0, dy) end
		if lit then (lit :: GuiObject).Position = UDim2.fromOffset(3, 1 + dy) end
		label.Position = UDim2.fromOffset(6, dy)
		local sh = button:FindFirstChild("LoadlineDepth")
		if sh then pcall(function() (sh :: any).Offset = UDim2.fromOffset(0, if down then 0 else 2) end) end
	end
	button.MouseButton1Down:Connect(function() if button.Active then travel(true) to(0.975, 0.06, Enum.EasingStyle.Quad) end end)
	button.MouseLeave:Connect(function() travel(false) end)
	button.MouseButton1Up:Connect(function()
		travel(false)
		if Loadline.Reduced() then return end
		Loadline.Tween(scale, 0.08, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { Scale = 1.012 }).Completed:Once(function()
			to(if hovered then 1.015 else 1, 0.05, Enum.EasingStyle.Quad)
		end)
	end)
	return button, label
end

function Loadline.Close(props)
	props = props or {}
	props.Size = props.Size or UDim2.fromOffset(34, 34)
	props.Text = ""
	props.BackgroundTransparency = 1
	props.AutoButtonColor = false
	props.FontFace = Loadline.Fonts.Label
	props.TextSize = props.TextSize or 22
	props.TextColor3 = C.Ash
	local button = New("TextButton", props)
	local paintX = drawX(button, C.Ash)
	button.MouseEnter:Connect(function() paintX(C.Chalk) end)
	button.MouseLeave:Connect(function() paintX(C.Ash) end)
	return button
end

-- tabs: the selected one is a fully tinted chalk slab with carbon words; the rest are ash words on nothing
function Loadline.Tabs(list, onSelect: (string) -> (), props)
	props = props or {}
	props.BackgroundTransparency = 1
	local row = New("Frame", props, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local UIBus = require(UI:WaitForChild("UIBus"))
	local items = {}
	local active = nil
	local function locked(item): boolean
		return item.lock ~= nil and UIBus.IsLocked ~= nil and UIBus.IsLocked(item.lock) == true
	end
	local function paint()
		for _, it in ipairs(items) do
			local on = it.id == active
			it.button.BackgroundTransparency = 0
			it.button.BackgroundColor3 = if on then C.Chalk else C.Raised
			it.label.TextColor3 = if on then C.Carbon elseif locked(it.item) then C.Dim else C.Ash
		end
	end
	for i, item in ipairs(list) do
		local button = New("TextButton", { Name = item.id, Text = "", BackgroundColor3 = C.Chalk, BackgroundTransparency = 1, AutoButtonColor = false, LayoutOrder = i,
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 32), Parent = row }, {
			New("UICorner", { CornerRadius = UDim.new(0, 3) }),
			New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
		})
		local label = New("TextLabel", { Name = "Label", BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
			FontFace = Loadline.Fonts.Label, TextSize = 16, Text = item.text or item.id, TextColor3 = C.Ash, Parent = button })
		table.insert(items, { id = item.id, item = item, button = button, label = label })
		New("UIStroke", { Color = C.Seam, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
		button.MouseEnter:Connect(function() if active ~= item.id and not locked(item) then label.TextColor3 = C.Chalk end end)
		button.MouseLeave:Connect(paint)
		button.Activated:Connect(function()
			if locked(item) then
				if UIBus.ShowLocked then UIBus.ShowLocked(item.lock) end
				if Loadline.Deny then Loadline.Deny(label, button) end
				return
			end
			if active ~= item.id then pcall(function() require(UI.Parent.Audio).PlayUI("TabTick") end) end
			active = item.id
			paint()
			if row:GetAttribute("PinReady") and Loadline._pins and Loadline._pins[row] then Loadline._pins[row](item.id, true) end
			onSelect(item.id)
		end)
	end
	if UIBus.LocksChanged then UIBus.LocksChanged.Event:Connect(paint) end
	Loadline._pins = Loadline._pins or setmetatable({}, { __mode = "k" })
	if Loadline.TabPin then
		Loadline._pins[row] = Loadline.TabPin(row)
		row:SetAttribute("PinReady", true)
	end
	local function setActive(id: string)
		active = id
		paint()
		if Loadline._pins[row] then Loadline._pins[row](id, false) end
	end
	if list[1] then setActive(list[1].id) end
	return row, setActive
end

-- a segmented bar (like a pin-selector stack): a carbon track, filled segments, 2 px seams between them
function Loadline.Bar(props, color: Color3?, segments: number?)
	props = props or {}
	props.BackgroundColor3 = C.Carbon
	props.BorderSizePixel = 0
	local track = New("Frame", props, {
		New("UIStroke", { Color = C.Seam, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local fill = New("Frame", { Name = "Fill", BackgroundColor3 = color or C.Chalk, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), ZIndex = track.ZIndex, Parent = track })
	local n = segments or 10
	if n > 1 then
		local seams = New("Folder", { Name = "Seams", Parent = track })
		for i = 1, n - 1 do
			New("Frame", { Name = "Seam", BackgroundColor3 = C.Carbon, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(i / n, 0),
				Size = UDim2.new(0, 2, 1, 0), ZIndex = track.ZIndex + 1, Parent = seams })
		end
	end
	local function set(f: number, newColor: Color3?)
		f = math.clamp(f, 0, 1)
		if n > 1 and f > 0 and f < 1 then f = math.max(math.floor(f * n + 0.5), 1) / n end -- (fills by whole segments)
		fill.Size = UDim2.fromScale(f, 1)
		if newColor then fill.BackgroundColor3 = newColor end
	end
	return track, set
end

function Loadline.Tile(label: string, value: string, props, color: Color3?)
	local tile = Loadline.Panel(props, "card")
	Loadline.Text({ Name = "Label", Text = label, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 16), ZIndex = tile.ZIndex + 1, Parent = tile }, "label")
	local v = Loadline.Text({ Name = "Value", Text = value, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 26), TextColor3 = color or C.Chalk,
		ZIndex = tile.ZIndex + 1, Parent = tile }, "value")
	return tile, v
end

-- selected / worn: a fully tinted (lighter) surface and the chalk ID strip down its left edge
function Loadline.Select(frame: GuiObject, on: boolean)
	local strip = frame:FindFirstChild("SelectStrip")
	if on then
		frame.BackgroundColor3 = Color3.new(1, 1, 1)
		local face = frame:FindFirstChild("LoadlineFace")
		if face and face:IsA("UIGradient") then face.Color = lightFor(C.Selected) end
		local seam = frame:FindFirstChild("LoadlineSeam")
		if seam and seam:IsA("UIStroke") then seam.Color = C.Ash end
		if not strip then
			New("Frame", { Name = "SelectStrip", BackgroundColor3 = C.Chalk, BorderSizePixel = 0, Size = UDim2.new(0, 4, 1, 0), ZIndex = frame.ZIndex + 1, Parent = frame })
		end
	elseif strip then
		strip:Destroy()
	end
end

-- the ARC Gauge: 9 plate segments on a semicircle (left to right); lit plates chalk, a full gauge flashes ember
function Loadline.Gauge(props, segments: number?)
	local n = segments or 9
	props = props or {}
	props.BackgroundTransparency = 1
	props.Size = props.Size or UDim2.fromOffset(120, 66)
	local frame = New("Frame", props)
	local plates = {}
	for i = 1, n do
		local a = math.rad(180 - (i - 0.5) * 180 / n)
		local plate = New("Frame", { Name = "Plate" .. i, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Raised, BorderSizePixel = 0,
			Position = UDim2.new(0.5 + 0.42 * math.cos(a), 0, 0.92 - 0.8 * math.sin(a), 0), Size = UDim2.new(0.07, 0, 0.3, 0), Rotation = 90 - math.deg(a),
			ZIndex = frame.ZIndex, Parent = frame }, {
			New("UICorner", { CornerRadius = UDim.new(0, 2) }),
			New("UIStroke", { Color = C.Seam, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		plates[i] = plate
	end
	local function set(f: number, complete: boolean?)
		local lit = math.floor(math.clamp(f, 0, 1) * n + 0.0001)
		for i, plate in ipairs(plates) do
			plate.BackgroundColor3 = if complete then C.Ember elseif i <= lit then C.Chalk else C.Raised
		end
	end
	set(0)
	return frame, set
end

-- ===== IRON CULTURE (15 Dec, owner: "looks good but it has no creativity in it"; ChatGPT paintover: vault
-- GYM ARC/Art/UIKit/loadline_15dec/chatgpt_paintover_iron.jpg). Details borrowed from real lifting gear, not other games:
-- competition-plate colours for tiers, a plate ring behind item art, athletic tape for "worn", a knurled grip strip,
-- a weight-stack pin on the tabs, a big cropped ARC watermark in the window header.
Loadline.Iron = { Ring = "rbxassetid://70908692998930", Marker = "rbxassetid://72245187774869", Knurl = "rbxassetid://99042741486151",
	Tape = "rbxassetid://118849042178224", Chalk = "rbxassetid://101754638594552" }
-- IPF plate colours, light to heavy: 5 white, 10 green, 15 yellow, 20 blue, 25 red (tier 1..5; above 5 stays red)
Loadline.PlateColors = { hex("#E8E6E0"), hex("#3FA36B"), hex("#E2C044"), hex("#3F78C8"), hex("#D9473E") }
function Loadline.PlateColor(tier: number): Color3
	return Loadline.PlateColors[math.clamp(math.floor(tier), 1, #Loadline.PlateColors)]
end
local IRON = Loadline.Iron

-- ===== MOTION (15 Dec, owner: "make sure theres motion effects too"; ChatGPT's spec, vault GYM ARC/Art/UIKit/loadline_15dec/
-- motion_spec_chatgpt.md). Heavy iron, not candy: input answers in 50-80 ms, moves take 120-220 ms, overshoot 1-2 %, no Elastic /
-- Bounce, nothing floats. Every move is skipped (or becomes a plain swap) when the player turns on reduced motion.
local TweenService = game:GetService("TweenService")
local QUART, QUAD, SINE = Enum.EasingStyle.Quart, Enum.EasingStyle.Quad, Enum.EasingStyle.Sine
local OUT, IN, INOUT = Enum.EasingDirection.Out, Enum.EasingDirection.In, Enum.EasingDirection.InOut
function Loadline.Reduced(): boolean
	local ok, r = pcall(function() return game:GetService("GuiService").ReducedMotionEnabled end)
	return ok and r == true
end
local function tw(obj: Instance, t: number, style, dir, goal)
	local tween = TweenService:Create(obj, TweenInfo.new(t, style, dir), goal)
	tween:Play()
	return tween
end
Loadline.Tween = tw
-- the one UIScale a motion frame may carry
local function motionScale(gui: GuiObject): UIScale
	local s = gui:FindFirstChild("Motion")
	if not s then s = New("UIScale", { Name = "Motion", Parent = gui }) end
	return s :: UIScale
end
Loadline.MotionScale = motionScale

-- a card's lift frame (an inner frame, never the grid cell): hover lifts it 3 px and 1.8 %, a press sinks it 2 px to 98 %
function Loadline.CardMotion(cell: GuiButton, lift: GuiObject, ring: ImageLabel?)
	local scale = motionScale(lift)
	local hovered, pressed = false, false
	local ringBase = ring and ring.ImageTransparency
	local function go(t: number, style)
		if Loadline.Reduced() then return end
		tw(scale, t, style, OUT, { Scale = if pressed then 0.98 elseif hovered then 1.018 else 1 })
		tw(lift, t, style, OUT, { Position = UDim2.fromOffset(0, if pressed then 2 elseif hovered then -3 else 0) })
		if ring and ringBase and not ring:GetAttribute("Breathing") then
			tw(ring, t, style, OUT, { ImageTransparency = if hovered or pressed then math.max(ringBase - 0.3, 0.15) else ringBase })
		end
	end
	cell.MouseEnter:Connect(function() hovered = true go(0.12, QUART) end)
	cell.MouseLeave:Connect(function() hovered = false pressed = false go(0.14, QUAD) end)
	cell.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then pressed = true go(0.065, QUAD) end
	end)
	cell.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then hovered = false end
		if pressed then pressed = false go(0.11, QUART) end
	end)
end

-- plates loaded in sequence: a card rises 12 px from 96 % into place (call with a stagger)
function Loadline.Enter(lift: GuiObject, delay: number?, dy: number?)
	if Loadline.Reduced() then return end
	local scale = motionScale(lift)
	lift.Position = UDim2.fromOffset(0, dy or 12)
	scale.Scale = 0.96
	task.delay(delay or 0, function()
		if not lift.Parent then return end
		tw(lift, 0.18, QUART, OUT, { Position = UDim2.fromOffset(0, 0) })
		tw(scale, 0.18, QUART, OUT, { Scale = 1 })
	end)
end

-- a weight plate seating: 98.5 % and 2 px down in 50 ms, then back in 130 ms
function Loadline.Seat(lift: GuiObject)
	if Loadline.Reduced() then return end
	local scale = motionScale(lift)
	tw(scale, 0.05, QUAD, OUT, { Scale = 0.985 })
	tw(lift, 0.05, QUAD, OUT, { Position = UDim2.fromOffset(0, 2) }).Completed:Once(function()
		tw(scale, 0.13, QUART, OUT, { Scale = 1 })
		tw(lift, 0.13, QUART, OUT, { Position = UDim2.fromOffset(0, 0) })
	end)
end

-- the plate ring flashes and turns 8 degrees as the item seats
function Loadline.RingFlash(ring: ImageLabel?)
	if not ring or Loadline.Reduced() then return end
	local base = ring.ImageTransparency
	tw(ring, 0.12, QUART, OUT, { ImageTransparency = 0.08, Rotation = 8 }).Completed:Once(function()
		tw(ring, 0.2, QUAD, OUT, { ImageTransparency = base, Rotation = 0 })
	end)
end

-- idle life: the worn item's ring breathes very slowly (the only thing that moves when nothing happens, with the knurl glint)
function Loadline.Breathe(ring: ImageLabel?)
	if not ring or Loadline.Reduced() then return end
	ring:SetAttribute("Breathing", true)
	ring.ImageTransparency = 0.25
	TweenService:Create(ring, TweenInfo.new(2.4, SINE, INOUT, -1, true), { ImageTransparency = 0.32 }):Play()
end

-- a number rolling over like a mechanical counter (x3 -> x2 rolls up, x2 -> x3 rolls down)
function Loadline.Roll(label: TextLabel, oldText: string, up: boolean)
	if Loadline.Reduced() or oldText == label.Text then return end
	local base = label.Position
	local d = if up then -9 else 9
	local ghost = label:Clone()
	ghost.Text = oldText
	ghost.Name = "RollOut"
	ghost.Parent = label.Parent
	tw(ghost, 0.07, QUAD, IN, { Position = base + UDim2.fromOffset(0, d), TextTransparency = 1 }).Completed:Once(function() ghost:Destroy() end)
	label.Position = base - UDim2.fromOffset(0, d)
	label.TextTransparency = 1
	tw(label, 0.1, QUART, OUT, { Position = base, TextTransparency = 0 })
end

-- denied: a blocked mechanism. Three small knocks sideways and a faint red flash (reduced motion: the flash only)
function Loadline.Deny(target: GuiObject, flash: GuiObject?)
	if flash and flash:IsA("GuiObject") then
		local was = flash.BackgroundColor3
		tw(flash, 0.05, QUAD, OUT, { BackgroundColor3 = was:Lerp(C.Red, 0.35) }).Completed:Once(function()
			tw(flash, 0.16, QUAD, OUT, { BackgroundColor3 = was })
		end)
	end
	if Loadline.Reduced() then return end
	local base = target.Position
	task.spawn(function()
		for _, step in ipairs({ { -3, 0.035 }, { 3, 0.045 }, { -1, 0.04 }, { 0, 0.045 } }) do
			tw(target, step[2], QUAD, OUT, { Position = base + UDim2.fromOffset(step[1], 0) }).Completed:Wait()
		end
		target.Position = base
	end)
end

-- the tape slapped on: in from above-right, tilted and big, lands 2 degrees past, settles. onContact fires on the hit (the
-- clink, the chalk) so it all lands on one beat
function Loadline.TapeSlap(tape: ImageLabel, onContact: (() -> ())?)
	local pos, rot = tape.Position, tape.Rotation
	if Loadline.Reduced() then
		tape.ImageTransparency = 1
		tw(tape, 0.1, QUAD, OUT, { ImageTransparency = 0 })
		if onContact then onContact() end
		return
	end
	local scale = motionScale(tape)
	tape.Position = pos + UDim2.fromOffset(18, -12)
	tape.Rotation = rot - 10
	tape.ImageTransparency = 0.25
	scale.Scale = 1.14
	tw(scale, 0.1, QUART, IN, { Scale = 0.98 })
	tw(tape, 0.1, QUART, IN, { Position = pos, Rotation = rot + 2, ImageTransparency = 0 }).Completed:Once(function()
		if onContact then onContact() end
		tw(tape, 0.08, QUAD, OUT, { Rotation = rot })
		tw(scale, 0.08, QUAD, OUT, { Scale = 1 })
	end)
end

-- the tape peeled off: a copy on the ScreenGui tilts up, shrinks and flies off (the card under it may be rebuilt meanwhile)
function Loadline.TapePeel(tape: ImageLabel)
	local gui = tape:FindFirstAncestorWhichIsA("ScreenGui")
	if not gui then return end
	tape.Visible = false
	task.delay(1.5, function() if tape.Parent then tape.Visible = true end end) -- (the server said no: put it back)
	if Loadline.Reduced() then return end
	local inset = if gui.IgnoreGuiInset then game:GetService("GuiService"):GetGuiInset() else Vector2.zero
	local ghost = tape:Clone()
	ghost.Visible = true
	ghost.Name = "TapePeel"
	ghost.AnchorPoint = Vector2.new(0, 0)
	local p, s = tape.AbsolutePosition + inset, tape.AbsoluteSize
	ghost.Position = UDim2.fromOffset(p.X, p.Y)
	ghost.Size = UDim2.fromOffset(s.X, s.Y)
	ghost.ZIndex = 60
	local word = ghost:FindFirstChild("Word")
	if word then word.ZIndex = 61 word.TextScaled = true end
	ghost.Parent = gui
	local rot = tape.Rotation
	tw(ghost, 0.1, QUAD, IN, { Rotation = rot + 18, Position = UDim2.fromOffset(p.X + 8, p.Y - 5), Size = UDim2.fromOffset(s.X * 0.75, s.Y) }).Completed:Once(function()
		tw(ghost, 0.09, QUAD, IN, { Rotation = rot + 28, Position = UDim2.fromOffset(p.X + 24, p.Y - 12), Size = UDim2.fromOffset(s.X * 0.55, s.Y), ImageTransparency = 1 })
		if word then tw(word, 0.09, QUAD, IN, { TextTransparency = 1 }) end
		task.delay(0.1, function() ghost:Destroy() end)
	end)
end

-- light catching the knurl's ridges: one narrow band sweeps across (on open, then every 12 s while the window is open)
function Loadline.Glint(strip: GuiObject?)
	local glint = strip and strip:FindFirstChild("Glint")
	local grad = glint and glint:FindFirstChildOfClass("UIGradient")
	if not grad or Loadline.Reduced() then return end
	grad.Offset = Vector2.new(-1, 0)
	tw(grad, 0.42, QUAD, INOUT, { Offset = Vector2.new(1, 0) })
end

-- an art well: a carbon recess with a competition-plate ring behind the item, tinted (rarity / tier / item colour)
function Loadline.Well(props, color: Color3?)
	props = props or {}
	props.ClipsDescendants = true
	local well = Loadline.Panel(props, "well")
	if color then
		-- (LOADLINE 2.0, rarity lighting) a soft light in the plate's colour behind the item: the colour lives in the light
		local glow = New("Frame", { Name = "RarityGlow", BackgroundColor3 = color, BackgroundTransparency = 0.84, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromScale(0.42, 0.42), ZIndex = well.ZIndex, Parent = well }, {
			New("UIAspectRatioConstraint", { AspectRatio = 1 }),
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		depth(glow, color, 0.5, 0, 40, 18)
		-- the rarity edge: the well's rim in the plate's colour
		local seam = well:FindFirstChild("LoadlineSeam")
		if seam and seam:IsA("UIStroke") then seam.Color = color seam.Transparency = 0.45 end
	end
	New("ImageLabel", { Name = "PlateRing", BackgroundTransparency = 1, Image = IRON.Ring, ImageColor3 = color or C.Ash, ImageTransparency = if color then 0.38 else 0.8,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.1, 1.1), ZIndex = well.ZIndex, Parent = well }, {
		New("UIAspectRatioConstraint", { AspectRatio = 1 }),
	})
	return well
end

-- a tier tag: a mini competition plate + its word ("Legendary", "Lvl III"), top-left of a well
function Loadline.PlateTag(parent: GuiObject, color: Color3, word: string?, z: number?)
	local tag = New("Frame", { Name = "PlateTag", BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 5), Size = UDim2.new(1, -12, 0, 16),
		ZIndex = z or parent.ZIndex + 2, Parent = parent })
	New("ImageLabel", { Name = "Plate", BackgroundTransparency = 1, Image = IRON.Marker, ImageColor3 = color, Size = UDim2.fromOffset(15, 15),
		ZIndex = tag.ZIndex, Parent = tag })
	if word and word ~= "" then
		Loadline.Text({ Name = "Word", Text = string.upper(word), TextSize = 11, TextColor3 = C.Chalk, Position = UDim2.fromOffset(19, 0),
			Size = UDim2.new(1, -19, 1, 0), ZIndex = tag.ZIndex, Parent = tag }, "label")
	end
	return tag
end

-- athletic tape across a card's top-right corner (WORN / IN USE): one per screen at most is the rule
function Loadline.Tape(parent: GuiObject, text: string, z: number?)
	local tape = New("ImageLabel", { Name = "Tape", BackgroundTransparency = 1, Image = IRON.Tape, ImageColor3 = C.Chalk, Rotation = -5,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -4), Size = UDim2.fromOffset(math.max(60, 12 + 8 * #text), 21), ZIndex = z or parent.ZIndex + 4,
		Parent = parent })
	Loadline.Text({ Name = "Word", Text = string.upper(text), FontFace = Loadline.Fonts.Heading, TextSize = 12, TextColor3 = C.Carbon,
		TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = tape.ZIndex + 1, Parent = tape })
	return tape
end

-- the knurled grip: a chalk slab with the barbell's diamond pattern pressed in (the ID strip beside a heading)
local function knurl(strip: GuiObject)
	New("ImageLabel", { Name = "Knurl", BackgroundTransparency = 1, Image = IRON.Knurl, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(6, 6),
		ImageColor3 = C.Carbon, ImageTransparency = 0.45, Size = UDim2.fromScale(1, 1), ZIndex = strip.ZIndex + 1, Parent = strip })
	New("Frame", { Name = "Glint", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.18, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		ZIndex = strip.ZIndex + 2, Parent = strip }, {
		New("UIGradient", { Rotation = -25, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) }) }),
	})
end
Loadline.Knurl = knurl

-- the weight-stack pin under a tab row: a rail, a socket under each tab, a chalk pin in the open one (slides, clicks in)
function Loadline.TabPin(row: GuiObject)
	local bits = New("Folder", { Name = "PinRail", Parent = row })
	local rail = New("Frame", { Name = "Rail", BackgroundColor3 = C.Seam, BorderSizePixel = 0, ZIndex = row.ZIndex, Parent = bits })
	local pin = New("Frame", { Name = "Pin", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Chalk, BorderSizePixel = 0, Size = UDim2.fromOffset(11, 11),
		ZIndex = row.ZIndex + 2, Parent = bits }, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("Frame", { Name = "Core", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4),
			BackgroundColor3 = C.Carbon, BorderSizePixel = 0, ZIndex = row.ZIndex + 3 }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
	})
	local sockets = {}
	local activeId = nil
	local TweenService = game:GetService("TweenService")
	local function xOf(button: GuiObject): number
		return button.AbsolutePosition.X - row.AbsolutePosition.X + button.AbsoluteSize.X / 2
	end
	local function layoutPin(animate: boolean)
		local h = row.AbsoluteSize.Y
		local buttons = {}
		for _, b in ipairs(row:GetChildren()) do
			if b:IsA("GuiButton") and b.Visible then table.insert(buttons, b) end
		end
		if #buttons == 0 or row.AbsoluteSize.X <= 0 then return end
		table.sort(buttons, function(a, b) return a.AbsolutePosition.X < b.AbsolutePosition.X end)
		local x0, x1 = xOf(buttons[1]), xOf(buttons[#buttons])
		rail.Position = UDim2.fromOffset(x0, h + 6)
		rail.Size = UDim2.fromOffset(math.max(x1 - x0, 1), 2)
		for _, s in pairs(sockets) do s.Visible = false end
		for _, b in ipairs(buttons) do
			local s = sockets[b] or New("Frame", { Name = "Socket", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Carbon, BorderSizePixel = 0,
				Size = UDim2.fromOffset(8, 8), ZIndex = row.ZIndex + 1, Parent = bits }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIStroke", { Color = C.Seam, Thickness = 1 }),
			})
			sockets[b] = s
			s.Visible = true
			s.Position = UDim2.fromOffset(xOf(b), h + 7)
			if b.Name == activeId then
				local goal = UDim2.fromOffset(xOf(b), h + 7)
				if animate then
					-- pull out, slide, push in (weighted, ~160 ms)
					if Loadline.Reduced() then pin.Position = goal return end
					local t = TweenService:Create(pin, TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = goal, Size = UDim2.fromOffset(10, 10) })
					t:Play()
					t.Completed:Once(function()
						local seat = TweenService:Create(pin, TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(12, 12) })
						seat:Play()
						seat.Completed:Once(function()
							TweenService:Create(pin, TweenInfo.new(0.055, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(11, 11) }):Play()
						end)
					end)
				else
					pin.Position = goal
				end
			end
		end
	end
	row:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() layoutPin(false) end)
	row:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() layoutPin(false) end)
	return function(id: string, animate: boolean?)
		activeId = id
		task.defer(layoutPin, animate == true)
	end
end

-- a chalk puff where something was just put on (lifters chalk up before a set): soft powder bursts out and fades, ~0.6 s.
-- Drawn on the ScreenGui itself, so it outlives the card being rebuilt. Skipped when the player asks for reduced motion.
function Loadline.ChalkPuff(at: GuiObject)
	local gui = at:FindFirstAncestorWhichIsA("ScreenGui")
	if not gui then return end
	local okRM, reduced = pcall(function() return game:GetService("GuiService").ReducedMotionEnabled end)
	if okRM and reduced then return end
	local TweenService = game:GetService("TweenService")
	local centre = at.AbsolutePosition + at.AbsoluteSize / 2 + (if gui.IgnoreGuiInset then game:GetService("GuiService"):GetGuiInset() else Vector2.zero)
	local z = 50
	local rng = Random.new()
	for i = 1, 4 do
		local dir = Vector2.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 0.2))
		local start = rng:NextNumber(28, 40) * 0.6
		local puff = New("ImageLabel", { Name = "ChalkPuff", BackgroundTransparency = 1, Image = IRON.Chalk, ImageColor3 = C.Chalk,
			ImageTransparency = rng:NextNumber(0.1, 0.3), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = rng:NextNumber(0, 360),
			Position = UDim2.fromOffset(centre.X + dir.X * 10, centre.Y + dir.Y * 10), Size = UDim2.fromOffset(start, start), ZIndex = z, Parent = gui })
		local t = rng:NextNumber(0.3, 0.42)
		local reach = rng:NextNumber(18, 30)
		local grow = start * rng:NextNumber(2.2, 2.6)
		TweenService:Create(puff, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(centre.X + dir.X * reach, centre.Y + dir.Y * reach - 14), Size = UDim2.fromOffset(grow, grow),
			ImageTransparency = 1, Rotation = puff.Rotation + rng:NextNumber(-40, 40) }):Play()
		task.delay(t + 0.05, function() puff:Destroy() end)
	end
end

-- the small line under a window's title ("Locker 07 · 12 items"): Loadline.Subtitle(modal, text)
function Loadline.Subtitle(modal, text: string)
	local title = modal.title
	if not title then return end
	local label = title:FindFirstChild("LockerLine")
	if not label then
		label = Loadline.Text({ Name = "LockerLine", Text = "", FontFace = Loadline.Fonts.Label, TextSize = 13, TextColor3 = C.Ash,
			Position = UDim2.new(0, 2, 1, -6), Size = UDim2.fromOffset(0, 16), TextTruncate = Enum.TextTruncate.None, ZIndex = title.ZIndex, Parent = title }, "label")
	end
	label.Text = text
	return label
end

-- call when a Loadline window opens (after modal.open()): the ARC mark slides 18 px into place, the knurl catches light
function Loadline.OnOpen(modal)
	local panel = modal.panel
	local word = panel and panel:FindFirstChild("ArcMark") and panel.ArcMark:FindFirstChild("Word")
	local row = modal.title and modal.title:FindFirstAncestor("TitleRow")
	local strip = row and row:FindFirstChild("IdStrip")
	if word and not Loadline.Reduced() then
		local base = word:GetAttribute("BasePos") or word.Position
		word:SetAttribute("BasePos", base)
		word.Position = base + UDim2.fromOffset(18, 0)
		task.delay(0.05, function() tw(word, 0.3, QUART, OUT, { Position = base }) end)
	end
	task.delay(0.12, Loadline.Glint, strip)
	modal._glintRun = (modal._glintRun or 0) + 1
	local run = modal._glintRun
	task.spawn(function()
		while true do
			task.wait(12)
			if modal._glintRun ~= run or not (modal.isOpen and modal.isOpen()) then return end
			Loadline.Glint(strip)
		end
	end)
end
-- a tab switch: the ARC mark nudges 4 px the way the content moved
function Loadline.Nudge(modal, dir: number)
	local panel = modal.panel
	local word = panel and panel:FindFirstChild("ArcMark") and panel.ArcMark:FindFirstChild("Word")
	if not word or Loadline.Reduced() then return end
	local base = word:GetAttribute("BasePos") or word.Position
	word:SetAttribute("BasePos", base)
	tw(word, 0.08, QUAD, OUT, { Position = base + UDim2.fromOffset(-4 * dir, 0) }).Completed:Once(function()
		tw(word, 0.18, QUAD, OUT, { Position = base })
	end)
end

-- a Kit.Modal in LOADLINE dress: same window logic (scale, blur, open / close, HUD hiding), new look
function Loadline.SkinModal(modal, tabs, onTab)
	local panel = modal.panel
	for _, child in ipairs(panel:GetChildren()) do
		if child:IsA("Folder") and child.Name ~= "SilverBrackets" then
			for _, d in ipairs(child:GetDescendants()) do
				if d:IsA("GuiObject") then d.Visible = false end
			end
		elseif child:IsA("ImageLabel") and child.Name ~= "LoadlineFill" and child.Name ~= "LoadlineEdge" and child.Name ~= "HudPlateFace" and child.Name ~= "HudPlateTrim" then
			child.Visible = false
		elseif child.Name == "HeaderPlate" and child:IsA("Frame") then
			-- (LOADLINE 2.0) the title sits on a raised header plate mounted on the shell, with a dark seam under it
			child.Visible = true
			child.Position = UDim2.fromOffset(2, 2)
			child.Size = UDim2.new(1, -4, 0, child.Size.Y.Offset + 4)
			child.BackgroundColor3 = Color3.new(1, 1, 1)
			child.BackgroundTransparency = 0
			for _, d in ipairs(child:GetChildren()) do d:Destroy() end
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex("#343C44"), hex("#22272C")), Parent = child })
			New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = child })
			New("Frame", { Name = "Seam", BackgroundColor3 = C.Deep, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 2), ZIndex = child.ZIndex, Parent = child })
			New("Frame", { Name = "Lit", BackgroundColor3 = hex("#929BA3"), BackgroundTransparency = 0.6, BorderSizePixel = 0, Position = UDim2.fromOffset(4, 0),
				Size = UDim2.new(1, -8, 0, 1), ZIndex = child.ZIndex, Parent = child })
		end
	end
	-- (18 Dec, group 3) a window already dressed as the HUD plate (Kit.Modal) keeps it: one frame for every window
	if not panel:GetAttribute("HudPlate") then Loadline.Skin(panel, "window", true) end
	local root = modal.root
	local shade = root and root:FindFirstChild("Vignette")
	if shade then shade.Visible = false end
	local title = modal.title
	local titleRow = title and title:FindFirstAncestor("TitleRow")
	if title then
		title.FontFace = Loadline.Fonts.Title
		title.TextColor3 = C.Chalk
		for _, d in ipairs(title:GetChildren()) do
			if d:IsA("UIStroke") or d:IsA("UIGradient") then d:Destroy() end
		end
	end
	if titleRow then
		local icon = titleRow:FindFirstChild("TitleIcon")
		if icon then icon.Visible = false end
		-- (18 Dec, group 3 concept: one header for every window) no ID strip, ARC watermark, grey X or white-pill tab row any
		-- more: the window keeps Kit.Modal's 3D title icon, ember X and ember tabs, like the Store, Coach Dex and Physique
		if false and not titleRow:FindFirstChild("IdStrip") then
			Loadline.Strip(titleRow, { LayoutOrder = 0, Size = UDim2.fromOffset(12, 26) })
		end
		-- the big cropped ARC watermark behind the header (GYM ARC's mark, faint, cut by the window edge)
		if false and not panel:FindFirstChild("ArcMark") then
			local clip = New("Frame", { Name = "ArcMark", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(2, 2),
				Size = UDim2.new(1, -4, 0, 78), ZIndex = panel.ZIndex, Parent = panel })
			Loadline.Text({ Name = "Word", Text = "ARC", FontFace = Font.new(MONT, Enum.FontWeight.Heavy, Enum.FontStyle.Italic), TextSize = 128,
				TextColor3 = C.Chalk, TextTransparency = 0.955, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.None,
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -70, 0, -30), Size = UDim2.fromOffset(330, 140), ZIndex = panel.ZIndex, Parent = clip })
		end
	end
	local close = modal.closeButton
	if false and close then
		for _, d in ipairs(close:GetDescendants()) do
			if d:IsA("GuiObject") and d.Parent.Name ~= "LoadlineX" then d.Visible = false
			elseif d:IsA("UIStroke") or d:IsA("UIGradient") then d.Enabled = false end
		end
		close.BackgroundTransparency = 1
		if close:IsA("ImageButton") then close.Image = ""; close.ImageTransparency = 1 end
		local paintX = drawX(close, C.Ash)
		close.MouseEnter:Connect(function() paintX(C.Chalk) end)
		close.MouseLeave:Connect(function() paintX(C.Ash) end)
	end
	local setActive = nil
	if tabs and titleRow then
		local kitSelect = modal.selectTab
		setActive = function(id) if kitSelect then kitSelect(id) end end
	end
	if false and tabs and titleRow then
		local kitTabs = titleRow:FindFirstChild("Tabs")
		if kitTabs then kitTabs.Visible = false end
		local row
		row, setActive = Loadline.Tabs(tabs, onTab or function() end, { Name = "LoadlineTabs", LayoutOrder = 3, Size = UDim2.fromOffset(380, 34), Parent = titleRow })
		local _ = row
		local kitSelect = modal.selectTab
		modal.selectTab = function(id)
			if kitSelect then kitSelect(id) end
			setActive(id)
		end
	end
	return setActive
end

-- (16 Dec, GUI pass, ChatGPT HUD concept: concepts/hud_chatgpt_1.png) the HUD plate: a graphite face (top-lit gradient) with
-- ONE clipped bottom-right corner, a dark outline, a light inner rim, a lit top bevel, a dark bottom lip, a drop shadow and an
-- ember edge on the clipped corner that fades out along the bottom and right edges. Two 9-slice images (face + trim) under the
-- frame's content; the corner scales with the frame's height (~15%). Art: Art/UIKit/gui_16dec/hud_plate/make_hud_plate.py
Loadline.HudPlateArt = { Face = "rbxassetid://106439945321811", Trim = "rbxassetid://76967501397938", TrimPlain = "rbxassetid://120218946588630" --[[r6 v2 (grey outline, crisp ember); r5: 114452555381522 / 74059090621411]], Slice = Rect.new(64, 64, 128, 128), Margin = 28 }
local HUD_FACE = ColorSequence.new({ -- (r6, 16 Dec: ChatGPT "muddy": a lighter, flatter powder-coat face)
	ColorSequenceKeypoint.new(0, Color3.fromHex("#353A40")), ColorSequenceKeypoint.new(0.45, Color3.fromHex("#262A2F")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#1A1D21")),
})
function Loadline.HudPlate(frame: GuiObject, plain: boolean?) -- plain = no ember glint (passive cards; round 2 review)
	local art = Loadline.HudPlateArt
	local home: Instance = frame
	if frame:FindFirstChildWhichIsA("UIListLayout") or frame:FindFirstChildWhichIsA("UIGridLayout") then
		home = frame:FindFirstChild("LoadlineLayers") or New("Folder", { Name = "LoadlineLayers", Parent = frame })
	end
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
	local face = New("ImageLabel", { Name = "HudPlateFace", BackgroundTransparency = 1, Image = art.Face, ScaleType = Enum.ScaleType.Slice,
		SliceCenter = art.Slice, Parent = home }, { New("UIGradient", { Name = "Light", Rotation = 90, Color = HUD_FACE }) })
	local trim = New("ImageLabel", { Name = "HudPlateTrim", BackgroundTransparency = 1, Image = if plain then art.TrimPlain else art.Trim, ScaleType = Enum.ScaleType.Slice,
		SliceCenter = art.Slice, Parent = home })
	underContent(face, frame)
	underContent(trim, frame)
	local function fit()
		-- the frame's own units (AbsoluteSize divided by every UIScale above it)
		local k = 1
		local p: Instance? = frame
		while p and not p:IsA("LayerCollector") do
			local s = p:FindFirstChildOfClass("UIScale")
			if s then k *= s.Scale end
			p = p.Parent
		end
		local size = frame.AbsoluteSize / math.max(k, 0.01)
		local h = math.min(size.X, size.Y)
		if h <= 0 then return end
		local scale = math.clamp(h * 0.0036, 0.08, 0.24)
		local m = art.Margin * scale
		for _, img in ipairs({ face, trim }) do
			img.SliceScale = scale
			img.Position = UDim2.fromOffset(-m, -m)
			img.Size = UDim2.new(1, 2 * m, 1, 2 * m)
		end
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
end

return Loadline
