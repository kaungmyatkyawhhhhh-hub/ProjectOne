-- LiftSoul: the lifting screen with a face (owner 24 Dec 2026: "Yes, build it"). Drawing: GYM ARC/Art/UIKit/gui_22dec/lift_soul/now_vs_new.jpg.
-- It only DRAWS. MachineHud, PlateRack, IntensityClient and ActiveRep keep running underneath, hidden, and every button here
-- calls their own function. Its switch: Config/GlowUI Switch.Lift (Studio: the Workspace attribute TestLift), apart from the
-- rest of the new look. All sizes are the drawing's px (a phone = 1216 x 562); a PC gets the same pieces in its corners.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = script.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local Glow = require(script.Parent.Glow)
local New = Glow.New
local player = Players.LocalPlayer

local LiftSoul = { Intensity = nil :: any } -- Intensity = { pick = fn(id), level = fn() } (IntensityClient)
function LiftSoul.On(): boolean return GlowUI.On("Lift") end

local function hex(h: string): Color3 return Color3.fromHex(h) end
local WHITE, INK, FACE = Color3.new(1, 1, 1), hex("#0B0D12"), hex("#1B1206")
local GREEN, GOLD, ORANGE, BLUE, RED = hex("#4DF59A"), hex("#FFD05A"), hex("#FF8A3A"), hex("#4AA3FF"), hex("#FF5A4A")
local V, O, C = Vector2.new, UDim2.fromOffset, UDim2.fromScale
local MID = V(0.5, 0.5)

local hud, gui, ui, S, rhythm = nil :: any, nil :: any, nil :: any, nil :: any, nil :: any
local shown, builtFor, pump, pumped, autoMode = false, "", 0, false, "hidden"

---------------------------------------------------------------- small pieces
local function rack() return require(script.Parent.PlateRack) end
local function round(parent, props)
	local f = New("Frame", props, parent)
	f.BackgroundTransparency = props.BackgroundTransparency or 0
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	return f
end
local function shade(parent, a: Color3, b: Color3, turn: number?)
	return New("UIGradient", { Color = ColorSequence.new(a, b), Rotation = turn or 90 }, parent)
end
local function rim(parent, color: Color3, thick: number, words: boolean?)
	return New("UIStroke", { Color = color, Thickness = thick, LineJoinMode = Enum.LineJoinMode.Round,
		ApplyStrokeMode = if words then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border }, parent)
end
-- white words with a thick dark outline; `size` = the drawing's font size; the box is centred on (x, y) unless props say otherwise
local function say(parent, text: string, size: number, x: number, y: number, width: number, props: { [string]: any }?): TextLabel
	local label = Glow.Text(parent, text, math.min(size, 80), 0, 0, width, { AnchorPoint = MID, Position = O(x, y), TextXAlignment = Enum.TextXAlignment.Center, RichText = true })
	for key, value in pairs(props or {}) do (label :: any)[key] = value end
	rim(label, INK, math.clamp(size * 0.09, 2.4, 5), true)
	return label
end
local function pop(item: GuiObject, from: number)
	if Glow.Still() then return end
	local s = item:FindFirstChild("Pop") :: UIScale? or New("UIScale", { Name = "Pop" }, item)
	assert(s).Scale = from
	TweenService:Create(assert(s), TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end
local function tap(button: GuiButton, fn: () -> ())
	button.Activated:Connect(function()
		pop(button, 0.86)
		fn()
	end)
end
-- the kit's round-cornered solid, stacked: dark outline, dark lip, lit face, a light line on top
local BUTTON = { green = { "#5BF09C", "#16A957", "#0A6E35" }, red = { "#FF7A70", "#DC2F40", "#8C1322" }, dark = { "#59617A", "#2B303D", "#0E1016" } }
local function button(parent, name: string, text: string, kind: string, size: number, x: number, y: number, w: number, h: number, props): (TextButton, TextLabel)
	local c = BUTTON[kind]
	local b = New("TextButton", { Name = name, Text = "", AutoButtonColor = false, AnchorPoint = MID, Position = O(x, y), Size = O(w, h) }, parent)
	for key, value in pairs(props or {}) do (b :: any)[key] = value end
	local r = math.min(h / 2, 26)
	if kind == "green" then
		New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = hex("#2FD47A"), ImageTransparency = 0.45, AnchorPoint = MID, Position = C(0.5, 0.5), Size = UDim2.new(1, 90, 1, 90) }, b)
	end
	Glow.Solid(b, INK, r + 3, { Name = "Under", ImageTransparency = 0.5, Position = O(-3, 4), Size = UDim2.new(1, 6, 1, 6) })
	Glow.Solid(b, INK, r + 3, { Name = "Edge", Position = O(-3, -3), Size = UDim2.new(1, 6, 1, 6) })
	Glow.Solid(b, hex(c[3]), r, { Name = "Lip" })
	local face = Glow.Solid(b, WHITE, r, { Name = "Face", Size = UDim2.new(1, 0, 1, -7) })
	shade(face, hex(c[1]), hex(c[2]))
	local top = Glow.Solid(b, WHITE, 2, { Name = "Top", ImageTransparency = 0.45, Position = O(r * 0.8, 3), Size = UDim2.new(1, -r * 1.6, 0, 3) })
	top.ZIndex = face.ZIndex + 1
	local label = say(b, text, size, 0, 0, w - 16, { Name = "Label", Position = UDim2.new(0.5, 0, 0.5, -4) })
	return b, label
end
-- a curve of round-ended bits in a 100 x 100 face
local function line(parent, points: { Vector2 }, thick: number, color: Color3)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local d, m = b - a, (a + b) / 2
		round(parent, { Name = "Line", AnchorPoint = MID, Position = O(m.X, m.Y), Size = O(d.Magnitude + thick, thick), Rotation = math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = color })
	end
end
local function drop(parent, x: number, y: number, size: number)
	local holder = New("Frame", { Name = "Drop", AnchorPoint = MID, Position = O(x, y), Size = O(size, size) }, parent)
	for i, k in ipairs({ 1.22, 1 }) do
		local color = if i == 1 then WHITE else hex("#7FD4FF")
		local tip = New("Frame", { AnchorPoint = MID, Position = C(0.5, 0.5 - 0.3 * k), Size = C(0.62 * k, 0.62 * k), Rotation = 45, BackgroundColor3 = color }, holder)
		tip.BackgroundTransparency = 0
		round(holder, { AnchorPoint = MID, Position = C(0.5, 0.5), Size = C(0.94 * k, 0.94 * k), BackgroundColor3 = color })
	end
	return holder
end
local function padlock(parent, x: number, y: number)
	local holder = New("Frame", { Name = "Lock", Position = O(x, y), Size = O(38, 42) }, parent)
	for i, w in ipairs({ 11, 5 }) do
		local arch = New("Frame", { Name = "Arch", Position = O(10, 4), Size = O(18, 26) }, holder)
		New("UICorner", { CornerRadius = UDim.new(0, 9) }, arch)
		rim(arch, if i == 1 then INK else hex("#E8EAF0"), w / 2)
	end
	local box = New("Frame", { Name = "Box", Position = O(4, 18), Size = O(30, 21), BackgroundColor3 = hex("#FFC23D") }, holder)
	box.BackgroundTransparency = 0
	New("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
	rim(box, INK, 3)
	return holder
end

---------------------------------------------------------------- how hard: four faces
local HARD = {
	{ id = "Light", name = "Light", shout = "LIGHT!", x = 78, up = 408, a = "#8DF0B4", b = "#28B566" },
	{ id = "Working", name = "Normal", shout = "NORMAL!", x = 238, up = 408, a = "#8FD0FF", b = "#2F86EA" },
	{ id = "Heavy", name = "Heavy", shout = "HEAVY!", x = 80, up = 268, a = "#FFD05A", b = "#F58A1C" },
	{ id = "PR", name = "New best", shout = "NEW BEST!", x = 238, up = 270, a = "#FF9A8C", b = "#E0343F" },
}
local function drawFace(parent, id: string)
	for _, x in ipairs({ 36, 64 }) do round(parent, { Name = "Eye", AnchorPoint = MID, Position = O(x, 42), Size = O(12, 18), BackgroundColor3 = FACE }) end
	if id == "Light" then
		local p = {}
		for i = 0, 8 do
			local t = i / 8
			table.insert(p, V(30 + 40 * t, 62 * (1 - t) ^ 2 + 2 * 82 * t * (1 - t) + 62 * t ^ 2))
		end
		line(parent, p, 7, FACE)
		return
	elseif id == "Working" then
		line(parent, { V(34, 68), V(66, 68) }, 7, FACE)
		line(parent, { V(25, 28), V(43, 31) }, 6, FACE)
		line(parent, { V(75, 28), V(57, 31) }, 6, FACE)
		return
	end
	line(parent, { V(22, 24), V(45, 35) }, 7, FACE)
	line(parent, { V(78, 24), V(55, 35) }, 7, FACE)
	if id == "Heavy" then
		local teeth = New("Frame", { Name = "Teeth", Position = O(30, 60), Size = O(40, 19), BackgroundColor3 = WHITE }, parent)
		teeth.BackgroundTransparency = 0
		New("UICorner", { CornerRadius = UDim.new(0, 7) }, teeth)
		rim(teeth, FACE, 4)
		for _, x in ipairs({ 43, 57 }) do line(parent, { V(x, 62), V(x, 77) }, 3, FACE) end
		line(parent, { V(31, 69.5), V(69, 69.5) }, 3, FACE)
		drop(parent, 86, 28, 17)
	else
		local mouth = New("Frame", { Name = "Mouth", Position = O(30, 60), Size = O(40, 25), BackgroundColor3 = FACE }, parent)
		mouth.BackgroundTransparency = 0
		New("UICorner", { CornerRadius = UDim.new(0, 13) }, mouth)
		local lip = New("Frame", { Name = "Lip", Position = O(30, 60), Size = O(40, 12), BackgroundColor3 = FACE }, parent)
		lip.BackgroundTransparency = 0
		New("UICorner", { CornerRadius = UDim.new(0, 3) }, lip)
		round(parent, { Name = "Tongue", AnchorPoint = MID, Position = O(50, 78), Size = O(20, 9), BackgroundColor3 = hex("#FF5A5A") })
	end
end
local function buildFaces(parent, H: number, up: number)
	local list = {}
	for _, def in ipairs(HARD) do
		local b = New("TextButton", { Name = "Hard" .. def.id, Text = "", AutoButtonColor = false, AnchorPoint = MID, Position = O(def.x, H - def.up + (if def.up > 300 then up else 0)), Size = O(120, 116) }, parent)
		local art = New("Frame", { Name = "Art", AnchorPoint = MID, Position = C(0.5, 0.5), Size = O(100, 100) }, b)
		local size = New("UIScale", { Scale = 0.84 }, art)
		local light = New("ImageLabel", { Name = "Light", Image = Glow.Art.soft, ImageColor3 = hex(def.a), ImageTransparency = 0.25, AnchorPoint = MID, Position = C(0.5, 0.5), Size = O(180, 180), Visible = false }, art)
		round(art, { Name = "Under", Position = O(-2, 5), Size = O(104, 104), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.5 })
		local ball = round(art, { Name = "Ball", Size = C(1, 1), BackgroundColor3 = WHITE })
		local paint = shade(ball, hex(def.a), hex(def.b), 65)
		local ring = rim(ball, INK, 3)
		New("ImageLabel", { Name = "Shine", Image = Glow.Art.soft, ImageColor3 = WHITE, ImageTransparency = 0.55, AnchorPoint = MID, Position = O(34, 22), Size = O(62, 40) }, art)
		drawFace(art, def.id)
		local word = say(b, def.name, 21, 60, 0, 170, { Name = "Word" })
		local lock = if def.id == "PR" then padlock(b, 74, 2) else nil
		tap(b, function() if LiftSoul.Intensity then LiftSoul.Intensity.pick(def.id) end end)
		local entry = { button = b, on = nil :: boolean?, locked = nil :: boolean? }
		function entry.set(on: boolean, locked: boolean)
			if entry.on == on and entry.locked == locked then return end
			if on and entry.on == false then pop(b, 0.8) end
			entry.on, entry.locked = on, locked
			size.Scale = if on then 1.12 else 0.84
			light.Visible = on
			ring.Color, ring.Thickness = if on then WHITE else INK, if on then 4 else 3
			word.Position = O(60, if on then 118 else 106)
			word:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = if on then 35 else 26
			word.Size = O(170, if on then 37 else 28)
			word.TextColor3 = if locked then hex("#C9CCD4") else WHITE
			local dim = if locked then 0.62 else 0
			paint.Color = ColorSequence.new(hex(def.a):Lerp(hex("#3A2A2C"), dim), hex(def.b):Lerp(hex("#2A1E20"), dim))
			if lock then lock.Visible = locked end
		end
		entry.set(false, false)
		list[def.id] = entry
	end
	return list
end

---------------------------------------------------------------- stamina: a ring round your own head
local headPicture = nil :: string?
local function loadHead()
	if headPicture or player.UserId <= 0 then return end
	task.spawn(function()
		for _ = 1, 4 do
			local ok, id, ready = pcall(function() return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
			if ok and ready then headPicture = id return end
			task.wait(3)
		end
	end)
end
local function halfRing(parent, right: boolean, thick: number)
	local clip = New("Frame", { Name = if right then "Right" else "Left", ClipsDescendants = true, Position = UDim2.new(if right then 0.5 else 0, if right then 0 else -12, 0, -12), Size = UDim2.new(0.5, 12, 1, 24) }, parent)
	local circle = New("Frame", { Position = O(if right then -63 else 12, 12), Size = O(126, 126) }, clip)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, circle)
	local stroke = rim(circle, BLUE, thick)
	local cut = New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.501, 1), NumberSequenceKeypoint.new(1, 1) }) }, stroke)
	return stroke, cut
end
local function buildMe(parent)
	local b = New("TextButton", { Name = "Me", Text = "", AutoButtonColor = false, Size = O(126, 126) }, parent)
	local size = New("UIScale", { Scale = 1 }, b)
	local flame = Glow.Image(b, "i_flame", { Name = "Fire", AnchorPoint = V(0.5, 1), Position = O(63, 66), Size = O(118, 104), ScaleType = Enum.ScaleType.Fit, Visible = false })
	round(b, { Name = "Back", Size = C(1, 1), BackgroundColor3 = hex("#20242E") })
	local bolt = Glow.Image(b, "i_zap", { AnchorPoint = MID, Position = C(0.5, 0.48), Size = O(74, 74), ScaleType = Enum.ScaleType.Fit })
	local head = New("ImageLabel", { Name = "Head", AnchorPoint = MID, Position = C(0.5, 0.5), Size = O(114, 114), ScaleType = Enum.ScaleType.Crop }, b)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, head)
	local under = New("Frame", { Name = "Track", Size = C(1, 1) }, b)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, under)
	rim(under, INK, 10)
	local rs, rc = halfRing(b, true, 7)
	local ls, lc = halfRing(b, false, 7)
	local sweat = New("Frame", { Name = "Sweat", Size = C(1, 1), Visible = false }, b)
	drop(sweat, 112, 42, 20)
	drop(sweat, 16, 48, 17)
	drop(sweat, 122, 72, 14)
	local plate = New("Frame", { Name = "Number", AnchorPoint = MID, Position = O(63, 125), Size = O(106, 42) }, b)
	local edge = Glow.Solid(plate, BLUE, 21, { Name = "Edge" })
	Glow.Solid(plate, hex("#11141B"), 18, { Name = "Inside", Position = O(3, 3), Size = UDim2.new(1, -6, 1, -6) })
	Glow.Image(plate, "i_zap", { AnchorPoint = V(0, 0.5), Position = UDim2.new(0, 5, 0.5, 0), Size = O(32, 32), ScaleType = Enum.ScaleType.Fit })
	local number = Glow.Text(plate, "", 27, 36, 4, 62, { TextXAlignment = Enum.TextXAlignment.Center })
	local pumpFlame = Glow.Image(parent, "i_flame", { Name = "PumpFlame", Size = O(38, 38), ScaleType = Enum.ScaleType.Fit })
	local pumpWord = say(parent, "", 25, 0, 0, 200, { Name = "Pump", AnchorPoint = V(0, 0.5), TextXAlignment = Enum.TextXAlignment.Left })
	-- (the old card's tap: while you recover it offers the refill)
	b.Activated:Connect(function()
		if player:GetAttribute("StaminaRecovering") == true or player:GetAttribute("StaminaRefilling") == true then require(script.Parent.UIBus).StaminaOptions:Fire() end
	end)
	local me = { button = b }
	local now, wasEmpty = nil :: number?, false
	function me.place(lifting: boolean, H: number)
		size.Scale = if lifting then 1.333 else 1
		b.Position = if lifting then O(34, H - 210) else O(28, H - 164)
		local x = if lifting then 204 else 156
		pumpFlame.Position, pumpWord.Position = O(x, H - (if lifting then 92 else 88)), O(x + 38, H - (if lifting then 72 else 68))
	end
	function me.set(stamina: number, max: number, endless: boolean, fire: number, isPumped: boolean, waiting: boolean)
		if headPicture and head.Image ~= headPicture then head.Image = headPicture end
		bolt.Visible = not (head.Image ~= "" and head.IsLoaded)
		local want = math.clamp(if endless then 1 else stamina / math.max(max, 1), 0, 1)
		now = if now and not Glow.Still() then now + (want - now) * 0.45 else want
		local turn = (now :: number) * 360
		rc.Rotation, lc.Rotation = math.clamp(turn, 0, 180), math.clamp(turn, 180, 360)
		local low = not endless and (want < 0.35 or waiting)
		local hot = low or isPumped or fire >= 0.6
		local color = if endless then GOLD elseif hot then ORANGE else BLUE
		rs.Color, ls.Color, edge.ImageColor3 = color, color, color
		number.Text = if endless then "\u{221E}" else tostring(math.floor(stamina + 0.5))
		sweat.Visible, flame.Visible = hot, hot
		head.ImageColor3 = if hot then hex("#FFD9C2") else WHITE
		if hot and not Glow.Still() then
			local t = os.clock()
			flame.Size = O(118 + 5 * math.sin(t * 9), 104 + 8 * math.sin(t * 7))
			for i, d in ipairs(sweat:GetChildren()) do (d :: Frame).Rotation = 6 * math.sin(t * 5 + i) end
		end
		local empty = waiting and not endless
		if empty and not wasEmpty then pop(plate, 1.35) end
		wasEmpty = empty
		pumpWord.Text = if isPumped then "MAX PUMP!" elseif fire >= 0.999 then LiftSoul.Press() .. " to pump!" else math.floor(fire * 100 + 0.5) .. "%"
		pumpWord.TextColor3 = if isPumped or fire >= 0.999 then GOLD else WHITE
	end
	return me
end

---------------------------------------------------------------- plates on a shelf
local WIDE = { [5] = 88, [10] = 96, [25] = 106, [45] = 122 } -- a plate's real width on screen
local ROOM = { [5] = 0.596, [10] = 0.643, [25] = 0.686, [45] = 0.785 } -- how much of its picture the plate fills
local SIDE = { [5] = hex("#E8EAF0"), [10] = hex("#1F8A45"), [25] = hex("#D8AB14"), [45] = hex("#1C57C9") }
local TALL = { [5] = 0.52, [10] = 0.67, [25] = 0.81, [45] = 1 }
local function buildShelf(parent, x: number, w: number, H: number)
	local shelf = New("Frame", { Name = "Shelf", AnchorPoint = V(0.5, 0), Position = O(x, H - 184), Size = O(w, 184) }, parent)
	local board = New("Frame", { Name = "Board", Position = O(4, 140), Size = O(w - 8, 30) }, shelf)
	Glow.Solid(board, INK, 12, { Position = O(-3, -3), Size = UDim2.new(1, 6, 1, 8) })
	shade(Glow.Solid(board, WHITE, 10), hex("#66708A"), hex("#1C2029"))
	local scroll = New("ScrollingFrame", { Name = "Plates", Position = O(6, 0), Size = O(w - 12, 184), ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, ScrollBarImageTransparency = 1, CanvasSize = O(0, 0),
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Selectable = false }, shelf)
	return { frame = shelf, scroll = scroll, wide = w - 12, key = "", cards = {} :: { [string]: any } }
end
local function fillShelf(s, list)
	local shelf = ui.shelf
	local key = s.machine.id .. "|" .. tostring(s.owned)
	for _, p in ipairs(list) do key ..= "|" .. p.key end
	if key ~= shelf.key then
		shelf.key = key
		shelf.scroll:ClearAllChildren()
		shelf.cards = {}
		local PlateArt = require(script.Parent.PlateArt)
		local x, lastOwned, starts = 8, 0, {}
		local near = if shelf.wide < 598 then -4 else 6 -- (a phone with a notch: closer together, so all of the plates you own fit)
		local need = x -- (and a little smaller when that is not enough: iPhone 16 Pro)
		for _, p in ipairs(list) do
			if p.tier == nil or p.tier <= s.owned then need += math.max((WIDE[p.lb] or 124) + 6, 94) + near end
		end
		local fit = math.clamp(shelf.wide / (need + 124), 0.8, 1)
		for _, p in ipairs(list) do
			local locked = p.tier ~= nil and p.tier > s.owned
			local d = (if locked then 104 else WIDE[p.lb] or 124) * fit
			local w = math.max(d + 6, (if locked then 124 else 94) * fit)
			local b = New("TextButton", { Name = p.key, Text = "", AutoButtonColor = false, Position = O(x, 0), Size = O(w, 184) }, shelf.scroll)
			local look = New("Frame", { Name = "Look", AnchorPoint = V(0.5, 1), Position = O(w / 2, 158), Size = O(d, d) }, b)
			New("ImageLabel", { Name = "Shadow", Image = Glow.Art.soft, ImageColor3 = Color3.new(), ImageTransparency = 0.35, AnchorPoint = MID, Position = UDim2.new(0.5, 0, 0.5, 7), Size = UDim2.new(1, 34, 1, 34) }, look)
			local room = if p.tier then 0.803 + 0.011 * p.tier else ROOM[p.lb] or 0.8
			local art = New("ImageLabel", { Name = "Art", Image = PlateArt.ImageFor(p), AnchorPoint = MID, Position = C(0.5, 0.5), Size = O(d / room, d / room), ScaleType = Enum.ScaleType.Fit }, look)
			art:SetAttribute("KeepColor", true)
			local word = say(b, "", if locked then 20 else 27, w / 2, 164, w + 6, { Name = "Word" })
			local badge = New("Frame", { Name = "Badge", AnchorPoint = MID, Position = O(math.min(w / 2 + d / 2 - 9, w - 18), 158 - d + 13), Size = O(44, 34), Visible = false }, b)
			Glow.Solid(badge, INK, 17, { Position = O(-2, 0), Size = UDim2.new(1, 4, 1, 5), ImageTransparency = 0.35 })
			Glow.Solid(badge, WHITE, 17)
			local count = Glow.Text(badge, "", 20, 2, 4, 40, { TextColor3 = hex("#15171C"), TextXAlignment = Enum.TextXAlignment.Center })
			b.Activated:Connect(function()
				local now = S.state()
				if not now then return end
				if p.tier and p.tier > now.owned then
					S.lockedTap(p)
				else
					pop(look, 0.82)
					S.change(p, 1)
				end
			end)
			shelf.cards[p.key] = { button = b, art = art, word = word, badge = badge, count = count, plate = p, locked = locked, n = nil }
			table.insert(starts, x - 8)
			x += w + (if locked then 6 else near)
			if not locked then lastOwned = x end
		end
		shelf.scroll.CanvasSize = O(x, 0)
		-- the best plates you own stay in view, with the next one peeking in
		local want = lastOwned + 124 * fit - shelf.wide
		if want <= 12 then want = 0 end
		for _, start in ipairs(starts) do -- (never half a plate at the left edge)
			if start >= want then want = start break end
		end
		local px = if shelf.scroll.AbsoluteSize.X > 0 then shelf.scroll.AbsoluteSize.X / shelf.wide else 1 -- (CanvasPosition is in screen pixels)
		shelf.scroll.CanvasPosition = V(math.clamp(want, 0, math.max(0, x - shelf.wide)) * px, 0)
	end
	local counts = S.counts()
	local from = shelf.scroll.AbsolutePosition.X
	local to = from + shelf.scroll.AbsoluteSize.X
	for id, card in pairs(shelf.cards) do
		local n = counts[id] or 0
		-- (a plate half out of the row keeps its picture, not half a word: "140K EXP  25")
		local middle, half = card.button.AbsolutePosition.X + card.button.AbsoluteSize.X / 2, card.word.TextBounds.X / 2
		card.word.Visible = middle - half >= from and middle + half <= to
		if card.locked then
			card.word.Text, card.art.ImageColor3 = (S.need(card.plate)), hex("#5C5650")
		else
			card.word.Text = tostring(card.plate.lb)
			card.art.ImageColor3 = if s.per == 2 and not S.fits(s, list, card.plate) then hex("#8A8F9C") else WHITE
			if card.n ~= n then
				if card.n and n > card.n then pop(card.badge, 0.5) end
				card.n = n
				card.badge.Visible, card.count.Text = n > 0, "x" .. n
			end
		end
	end
end
-- a loaded bar from the side; paint(list) = the plates really on it, inside out
local function bar(parent, name: string, x: number, y: number, w: number, h: number, gap: number)
	local holder = New("Frame", { Name = name, AnchorPoint = MID, Position = O(x, y), Size = O(w, h) }, parent)
	local rod = Glow.Solid(holder, INK, 7, { Name = "Rod", AnchorPoint = V(0, 0.5), Position = C(0, 0.5), Size = UDim2.new(1, 0, 0, 14) })
	shade(Glow.Solid(rod, WHITE, 5, { Position = O(2, 2), Size = UDim2.new(1, -4, 1, -4) }), hex("#FFFFFF"), hex("#5A6070"))
	local sleeve = New("Frame", { Name = "Sleeve", Size = C(1, 1) }, holder)
	local last = nil
	return holder, function(list)
		local key = ""
		for _, p in ipairs(list) do key ..= p.key .. "," end
		if key == last then return end
		last = key
		sleeve:ClearAllChildren()
		local room = (w - gap) / 2 - 14
		local wide = math.min(18, room / math.max(#list, 1))
		for i, p in ipairs(list) do
			local color = if p.tier then require(script.Parent.PlateArt).Color(p) else SIDE[p.lb] or hex("#33363F")
			for side = -1, 1, 2 do
				local item = Glow.Solid(sleeve, INK, 6, { AnchorPoint = MID, Position = UDim2.new(0.5, side * (gap / 2 + wide * (i - 0.5)), 0.5, 0), Size = O(wide + 1, h * (TALL[p.lb] or 1)) })
				shade(Glow.Solid(item, WHITE, 4, { Position = O(2, 2), Size = UDim2.new(1, -4, 1, -4) }), color:Lerp(WHITE, 0.45), color:Lerp(Color3.new(), 0.22))
			end
		end
	end
end

---------------------------------------------------------------- the whole screen
-- how far the notch side(s) and the home bar reach in, in the pictures' px: my layer (the whole display) against MachineHud's (the safe area)
function LiftSoul.SafeSides(all, safe, scale: number): (number, number, number)
	local a, b = all.AbsolutePosition, safe.AbsolutePosition
	local far, near = a + all.AbsoluteSize, b + safe.AbsoluteSize
	return math.max(0, b.X - a.X) / scale, math.max(0, far.X - near.X) / scale, math.max(0, far.Y - near.Y) / scale
end
-- the free room along the bottom, between you (left) and LIFT! (right): the middle and the width of a piece that wants `wide`
function LiftSoul.Room(W: number, L: number, R: number, wide: number): (number, number)
	local from, to = L + 262, W - R - 286
	local w = math.min(wide, to - from)
	return math.max(from + w / 2, math.min(W / 2, to - w / 2)), w
end
-- where the big weight number ends, in screen px (the BLIZZARD chip stays under it)
function LiftSoul.WeightEnd(): number?
	return if LiftSoul.On() and ui and ui.root.Visible then gui.AbsolutePosition.Y + 84 * ui.k else nil
end
local function build(screen)
	if ui then ui.root:Destroy() end
	local k = if screen.phone then 1 / 1.441 else 0.8
	-- (the home bar: the bottom row comes up, all but the last 14 px of its reach)
	local up = math.max(0, screen.bottom / k - 14)
	local W, H = screen.size.X / k, screen.size.Y / k - up
	local root = New("Frame", { Name = "Screen", Size = O(W, H), Visible = false }, gui)
	New("UIScale", { Scale = screen.scale * k }, root)
	-- (the notch: everything on the left / right edge steps in by the safe side)
	local L, R = math.max(0, screen.left / k - 20), math.max(0, screen.right / k - 20)
	local leftSide = New("Frame", { Name = "LeftSide", Position = O(L, 0), Size = O(400, H) }, root)
	ui = { root = root, W = W, H = H, R = R, k = k * screen.scale }
	New("ImageLabel", { Name = "TopShade", Image = Glow.Art.soft, ImageColor3 = INK, ImageTransparency = 0.12, AnchorPoint = MID, Position = O(W / 2, 20), Size = O(760, 300) }, root)
	-- the weight
	ui.top = New("Frame", { Name = "TopNumber", AnchorPoint = V(0.5, 0), Position = O(W / 2, -4), Size = O(0, 100), AutomaticSize = Enum.AutomaticSize.X }, root)
	New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, ui.top)
	local function wide(name, size, order)
		local t = New("TextLabel", { Name = name, LayoutOrder = order, FontFace = Glow.Black, TextSize = size, TextColor3 = WHITE, Text = "", Size = O(0, size), AutomaticSize = Enum.AutomaticSize.X }, ui.top)
		for _, mark in ipairs({ "KeepFont", "KeepColor" }) do t:SetAttribute(mark, true) end
		rim(t, INK, if size > 60 then 5 else 4, true)
		return t
	end
	ui.weight, ui.unit = wide("Weight", 100, 1), wide("Unit", 50, 2)
	-- ("lb" stands on the same line as the number)
	ui.unit.Size = O(0, 61)
	New("UIPadding", { PaddingBottom = UDim.new(0, 11) }, ui.unit)
	ui.shout = say(root, "", 50, 0, 0, 380, { Name = "Shout", Visible = false })
	ui.stop = button(root, "Stop", "Stop", "red", 29, W - 88 - R, 48, 132, 66)
	tap(ui.stop, function() if hud.doStop then hud.doStop() end end)
	ui.me = buildMe(leftSide)
	-- choosing
	ui.pick = New("Frame", { Name = "Pick", Size = C(1, 1) }, root)
	ui.hard = New("Frame", { Name = "Hard", Size = C(1, 1) }, leftSide)
	ui.faces = buildFaces(ui.hard, H, up)
	local shelfX, shelfW = LiftSoul.Room(W, L, R, 640)
	ui.shelf = buildShelf(ui.pick, shelfX, shelfW, H)
	ui.lift, ui.liftWord = button(ui.pick, "Lift", "LIFT!", "green", 58, W - 148 - R, H - 108, 240, 112)
	ui.max = button(ui.pick, "Max", "Max", "dark", 27, W - 211 - R, H - 213, 114, 66)
	ui.undo = button(ui.pick, "Undo", "Undo", "dark", 27, W - 85 - R, H - 213, 114, 66)
	tap(ui.lift, function() rack().Close() end)
	tap(ui.max, function() S.best() end)
	tap(ui.undo, function() S.undo() end)
	-- a machine with a weight stack or a speed: - number +
	ui.steps = New("Frame", { Name = "Steps", AnchorPoint = V(0.5, 1), Position = O((LiftSoul.Room(W, L, R, 560)), H - 14), Size = O(560, 130) }, ui.pick)
	ui.less = button(ui.steps, "Less", "-", "dark", 56, 56, 60, 100, 88)
	ui.more = button(ui.steps, "More", "+", "dark", 56, 504, 60, 100, 88)
	ui.stepWord = say(ui.steps, "", 62, 280, 50, 330, { Name = "Now" })
	ui.stepNeed = say(ui.steps, "", 22, 280, 108, 420, { Name = "Need", TextColor3 = GOLD })
	tap(ui.less, function() S.step(-1) end)
	tap(ui.more, function() S.step(1) end)
	-- lifting
	ui.go = New("Frame", { Name = "Go", Size = C(1, 1) }, root)
	local reps = New("Frame", { Name = "Reps", AnchorPoint = V(1, 1), Position = O(W - 34 - R, H - 148), Size = O(280, 210), Rotation = -4 }, ui.go)
	local big = Glow.Text(reps, "0", 80, 0, 0, 170, { Name = "Number", AnchorPoint = V(1, 0), Position = O(262, -12), TextXAlignment = Enum.TextXAlignment.Right })
	rim(big, INK, 3, true)
	New("UIScale", { Scale = 1.9 }, big)
	ui.reps, ui.repsWord = big, say(reps, "reps", 38, 0, 0, 160, { AnchorPoint = V(1, 1), Position = O(280, 206), TextXAlignment = Enum.TextXAlignment.Right })
	ui.repsBox = reps
	ui.small, ui.paintSmall = bar(ui.go, "OnTheBar", W - 150 - R, H - 107, 244, 58, 96)
	ui.change, ui.changeWord = button(ui.go, "Change", "Change", "dark", 29, W - 150 - R, H - 44, 200, 64)
	tap(ui.change, function()
		if hud.rackOpen.Visible then rack().Open() elseif hud.doExercise then hud.doExercise() end
	end)
	-- Auto: a round stopwatch
	ui.auto = New("TextButton", { Name = "Auto", Text = "", AutoButtonColor = false, AnchorPoint = MID, Position = O(261, H - 175), Size = O(76, 76) }, leftSide)
	round(ui.auto, { Position = O(0, 5), Size = C(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.5 })
	local disc = round(ui.auto, { Name = "Disc", Size = C(1, 1), BackgroundColor3 = WHITE })
	ui.autoPaint, ui.autoRim = shade(disc, hex("#59617A"), hex("#262A35")), rim(disc, INK, 3)
	Glow.Image(ui.auto, "i_timer", { AnchorPoint = MID, Position = C(0.5, 0.5), Size = O(48, 48), ScaleType = Enum.ScaleType.Fit })
	ui.autoLock = padlock(ui.auto, 48, -12)
	ui.autoWord = say(ui.auto, "Auto", 22, 38, 84, 130)
	tap(ui.auto, function() if hud.doAuto then hud.doAuto() end end)
	-- the coins this rep paid
	ui.cash = New("Frame", { Name = "Cash", Position = O(176, H - 415), Size = O(260, 56), Visible = false }, leftSide)
	Glow.Image(ui.cash, "i_coin", { Size = O(46, 46), Position = O(0, 5), ScaleType = Enum.ScaleType.Fit })
	ui.cashWord = say(ui.cash, "", 42, 54, 28, 200, { AnchorPoint = V(0, 0.5), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GOLD })
	-- the timing bar: a loaded barbell
	local beatX, beatW = LiftSoul.Room(W, L + 40, R, 560) -- (you are drawn bigger while you lift)
	local beat = New("Frame", { Name = "Beat", AnchorPoint = V(0.5, 1), Position = O(beatX, H - 8), Size = O(560, 130) }, ui.go)
	New("UIScale", { Scale = beatW / 560 }, beat)
	ui.beat = beat
	ui.beatBar, ui.paintBeat = bar(beat, "Barbell", 280, 86, 560, 84, 232)
	local track = New("Frame", { Name = "Track", AnchorPoint = MID, Position = O(280, 86), Size = O(224, 42) }, beat)
	Glow.Solid(track, INK, 21, { Position = O(-3, -3), Size = UDim2.new(1, 6, 1, 6) })
	Glow.Solid(track, hex("#2B303C"), 19)
	ui.zone, ui.sweet = Glow.Solid(track, hex("#FFC23D"), 3, { Name = "Good", AnchorPoint = MID, Position = C(0.677, 0.5), Size = C(0.586, 1) }), Glow.Solid(track, hex("#3DEA8E"), 3, { Name = "Perfect", AnchorPoint = MID, Position = C(0.692, 0.5), Size = C(0.277, 1) })
	ui.tick = Glow.Solid(track, INK, 7, { Name = "Needle", AnchorPoint = MID, Size = O(16, 68) })
	Glow.Solid(ui.tick, WHITE, 5, { Position = O(3, 3), Size = UDim2.new(1, -6, 1, -6) })
	ui.caption = say(beat, "", 31, 280, 20, 560, { Name = "Caption" })
end

---------------------------------------------------------------- what it shows
function LiftSoul.Press(): string
	if RunService:IsStudio() and workspace:GetAttribute("TestInput") == "Touch" then return "Tap" end
	local input = UserInputService.PreferredInput
	return if input == Enum.PreferredInput.Touch then "Tap" elseif input == Enum.PreferredInput.Gamepad then "R2" else "Click"
end
-- one tilted word at a time, gone within a second
local shoutToken = 0
function LiftSoul.Shout(text: string, color: Color3?)
	if not ui or not ui.root.Visible then return end
	shoutToken += 1
	local token = shoutToken
	local picking = ui.pick.Visible
	local l = ui.shout
	l.Text, l.TextColor3, l.Rotation = text, color or GOLD, if picking then -6 else -8
	-- (under Stop, off the notch: "NEW BEST" ran under Stop)
	l.Position = O(math.min(ui.W / 2 + 390, ui.W - ui.R - 205), if picking then 150 else 142)
	l:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = if picking then 48 else 62
	l.Visible = true
	pop(l, 0.4)
	task.delay(0.9, function() if token == shoutToken then l.Visible = false end end)
end
-- ActiveRep's word under the bar ("Perfect x3", "Good", "Drive 1/3"): true = said here
function LiftSoul.Say(text: string): boolean
	if not (LiftSoul.On() and ui and ui.root.Visible) then return false end
	local low = string.lower(text)
	LiftSoul.Shout(string.upper(text) .. "!", if string.find(low, "perfect") or string.find(low, "drive") then GREEN elseif string.find(low, "good") then GOLD else ORANGE)
	return true
end
-- ActiveRep's timing bar: its own (unseen) pieces say where the needle and the green are
function LiftSoul.Rhythm(parts)
	if not LiftSoul.On() then return end
	rhythm = parts
	parts.gui.Enabled = false
end
-- the tutorial points at these: "PlatesOpen" = Change or LIFT!, "Exit" = Stop, a plate's key = that plate
function LiftSoul.Control(name: string): GuiObject?
	if not (LiftSoul.On() and ui and ui.root.Visible) then return nil end
	if name == "Exit" then return ui.stop end
	if name == "PlatesOpen" then
		local b = if ui.pick.Visible then ui.lift else ui.change
		return if b.Visible then b else nil
	end
	local card = ui.shelf.cards[name]
	return if card and ui.pick.Visible then card.button else nil
end

local function attemptLine(): string?
	local ok, active = pcall(function() return require(script.Parent.PRAttempt).Active() end)
	if not (ok and active) then return nil end
	local reps = hud.readout and hud.readout:FindFirstChild("Reps")
	return if reps then reps.Text else ""
end
local last = { level = nil :: string?, reps = nil :: string?, heavy = false, coins = nil :: number?, cash = 0 }
local hasBeat = false
local function refresh()
	local seated = shown and hud.gui.Enabled
	if ui then ui.root.Visible = seated end
	if not seated then last.level, last.coins, last.reps = nil, nil, nil return end
	local old = player.PlayerGui:FindFirstChild("IntensityPicker") -- (looked for each time: it is made late)
	if old and old.Enabled then old.Enabled = false end
	local screen = Glow.Screen()
	screen.left, screen.right, screen.bottom = LiftSoul.SafeSides(gui, hud.gui, screen.scale)
	local key = table.concat({ math.floor(screen.size.X), math.floor(screen.size.Y), math.floor(screen.scale * 1000), math.floor(screen.left), math.floor(screen.right), math.floor(screen.bottom) }, ",")
	if key ~= builtFor or not ui then
		builtFor = key
		build(screen)
		ui.root.Visible = true
	end
	local data = require(Shared.ClientData).Get()
	if not data then return end
	local s = S and S.state()
	local attempt = attemptLine()
	local picking = s ~= nil and rack().IsOpen()
	local plates = s ~= nil and s.per ~= nil
	ui.pick.Visible, ui.go.Visible = picking, not picking
	ui.me.place(not picking, ui.H)
	-- the weight, top middle (a new-record banner and the - number + take its place)
	local banner = hud.prBanner
	-- (the big lift's own words, PlayerGui.HeavyLift, show the same weight in the same place while they exist)
	local covered = banner and banner.Visible and banner.AbsolutePosition.Y < gui.AbsolutePosition.Y + 104 * ui.k -- (on a phone it hangs lower: both show)
	ui.top.Visible = not covered and not (picking and not plates) and not player.PlayerGui:FindFirstChild("HeavyLift")
	ui.weight.Text, ui.unit.Text = hud.weightNumber.Text, string.lower(hud.weightUnit.Text)
	local heavy = hud.zoneLabel ~= nil and hud.zoneLabel:GetAttribute("TooHeavy") == true
	ui.weight.TextColor3 = if heavy then RED else WHITE
	-- how hard
	local level = nil
	if picking and not attempt and LiftSoul.Intensity and rack().Ratio() ~= nil then level = LiftSoul.Intensity.level() end
	ui.hard.Visible = level ~= nil
	if level then
		local can = rack().CanPR()
		for id, face in pairs(ui.faces) do face.set(id == level, id == "PR" and not can and level ~= "PR") end
	end
	if heavy and not last.heavy then
		LiftSoul.Shout("TOO HEAVY!", RED)
	elseif level and last.level and level ~= last.level and not heavy then
		for _, def in ipairs(HARD) do if def.id == level then LiftSoul.Shout(def.shout, hex(def.a)) end end
	end
	last.heavy, last.level = heavy, level or last.level
	-- plates, or - number +
	ui.shelf.frame.Visible, ui.max.Visible, ui.undo.Visible = plates, plates, plates
	ui.steps.Visible = not plates
	ui.liftWord.Text = if s and s.machine.trains == "Stamina" then "RUN!" else "LIFT!"
	local loaded = {}
	if s and plates then
		local list = S.plates(s)
		if picking then fillShelf(s, list) end
		local by = {}
		for _, p in ipairs(list) do by[p.key] = p end
		for _, id in ipairs(S.order()) do if by[id] then table.insert(loaded, by[id]) end end
		table.sort(loaded, function(a, b) return a.lb > b.lb end)
	elseif s and picking then
		local now, need, atEnd, atStart = S.steps(s)
		ui.stepWord.Text = now
		ui.stepNeed.Text = if atEnd and need then "Next: " .. need else ""
		for b, off in pairs({ [ui.less] = atStart, [ui.more] = atEnd }) do b.Label.TextTransparency = if off then 0.65 else 0 end
	end
	-- you
	local max = player:GetAttribute("MaxStamina")
	if type(max) ~= "number" or max <= 0 then max = 100 end
	local untilT = player:GetAttribute("EndlessStaminaUntil")
	local waiting = player:GetAttribute("StaminaRecovering") == true
	ui.me.set(math.clamp(data.stamina or 0, 0, max), max, type(untilT) == "number" and untilT > workspace:GetServerTimeNow(), pump, pumped, waiting)
	ui.auto.Visible = not picking and autoMode ~= "hidden"
	-- lifting
	if not picking then
		local n = string.gsub(hud.repsLabel.Text, "%D", "")
		if n == "" then n = "0" end
		if n ~= last.reps then
			if last.reps and n ~= "0" then pop(ui.repsBox, 1.18) end
			last.reps = n
			ui.reps.Text, ui.repsWord.Text = n, if n == "1" then "rep" else "reps"
		end
		local rackable = hud.rackOpen.Visible
		ui.change.Visible = rackable or hud.changeButton.Visible
		ui.changeWord.Text = if not rackable then "Exercise" elseif s and s.machine.trains == "Stamina" then "Speed" else "Change"
		ui.small.Visible = plates
		if plates then ui.paintSmall(loaded) end
		ui.autoLock.Visible = autoMode == "off" or autoMode == "locked"
		local on = autoMode == "on"
		ui.autoWord.Text, ui.autoWord.TextColor3 = if on then "Auto on" else "Auto", if on then GREEN else WHITE
		ui.autoRim.Color = if on then GREEN else INK
		ui.paintBeat(loaded)
		ui.hasPlates = #loaded > 0
		hasBeat = s ~= nil and require(script.Parent.ActiveRep).Owns(s.machine)
		-- ("PR attempt: tap on the mark 1/3": the count is all a kid needs)
		local count = attempt and string.match(attempt, "%d+/%d+")
		if attempt then ui.caption.Text = if count then LiftSoul.Press() .. ' on <font color="#4DF59A">green!</font> ' .. count else attempt end
	end
	-- the coins this rep paid
	local coins = math.floor((data.coins or 0) + 0.5)
	if last.coins and coins > last.coins and not picking then
		last.cash = os.clock()
		ui.cashWord.Text = "+" .. require(script.Parent.Kit).Format(coins - last.coins)
		pop(ui.cash, 0.5)
	end
	last.coins = coins
	ui.cash.Visible = not picking and os.clock() - last.cash < 0.9
end
local function beat()
	if not (ui and ui.root.Visible and ui.go.Visible) then return end
	-- (the rep's own window is 0.65 s: the barbell stays up all set, only the needle comes and goes)
	local live = rhythm ~= nil and rhythm.track.Visible
	local bar = live or hasBeat
	local attempt = attemptLine()
	ui.beat.Visible = bar or attempt ~= nil
	ui.beatBar.Visible, ui.zone.Parent.Visible = bar and ui.hasPlates == true, bar -- (no plates, no barbell: a cable machine shows the track alone)
	if not bar then return end
	if not attempt then ui.caption.Text = LiftSoul.Press() .. ' on <font color="#4DF59A">green!</font>' end
	ui.tick.Visible = live
	if not live then return end
	for mine, theirs in pairs({ [ui.zone] = rhythm.zone, [ui.sweet] = rhythm.sweet }) do
		-- (inside the round-ended track)
		local half, x = theirs.Size.X.Scale / 2, theirs.Position.X.Scale
		local a, b = math.clamp(x - half, 0.03, 0.97), math.clamp(x + half, 0.03, 0.97)
		mine.Position, mine.Size = C((a + b) / 2, 0.5), C(b - a, 1)
	end
	ui.tick.Position = C(rhythm.tick.Position.X.Scale, 0.5)
end

---------------------------------------------------------------- on
-- MachineHud.Build calls this last, before anyone keeps one of its functions
-- (24 Dec, coordinator: "the shelf covers the lifter while picking") while the picker is open the view tips down until the head
-- and chest stand above the shelf; LIFT! eases it back. Put on after the camera scripts and taken off before them (as
-- LiftFramingClient does), so Roblox's camera, LiftView and the zoom never see it. The aim is measured, so a clear view stays put.
local AIM_MAX = math.rad(15)
local AIM_WAIT = 1 -- seconds after you get on: LiftView's start view lands first (it waits up to 0.8 s for the body)
local aim, satAt, aimed, plain = 0, 0, nil :: CFrame?, nil :: CFrame?
-- how far to tip down (radians): points = world positions to keep above `limit` (0 = top of the view, 1 = bottom)
function LiftSoul.Tip(cf: CFrame, tanV: number, points: { Vector3 }, limit: number): number
	local want, floor = 0, math.atan((2 * limit - 1) * tanV)
	for _, point in ipairs(points) do
		local p = cf:PointToObjectSpace(point)
		if p.Z < -0.5 then want = math.max(want, math.atan(p.Y / p.Z) - floor) end
	end
	return math.min(want, AIM_MAX)
end
local function aimOff()
	local camera = workspace.CurrentCamera
	if aimed and plain and camera and (camera.CFrame.Position - aimed.Position).Magnitude < 1e-3 and camera.CFrame.LookVector:Dot(aimed.LookVector) > 0.999999 then
		camera.CFrame = plain
	end
	aimed, plain = nil, nil
end
-- LiftView reads and turns the camera as you get on and off, at any moment between two frames: it always gets the real view
local function guardStartView(view)
	for _, name in ipairs({ "Enter", "Leave" }) do
		local real = view[name]
		view[name] = function(...)
			aimOff()
			aim = 0
			return real(...)
		end
	end
end
local function aimOn(dt: number)
	local camera, character = workspace.CurrentCamera, player.Character
	if not camera or camera.CameraType ~= Enum.CameraType.Custom then aim = 0 return end
	local cf, want = camera.CFrame, 0
	if ui and character and os.clock() - satAt > AIM_WAIT and ui.root.Visible and ui.pick.Visible then
		local plates = ui.shelf.frame.Visible
		local item = if plates then ui.shelf.scroll else ui.steps
		local top = item.AbsolutePosition.Y + item.AbsoluteSize.Y * (if plates then 0.2 else 0) + game:GetService("GuiService"):GetGuiInset().Y
		local points = {}
		for _, name in ipairs({ "Head", "UpperTorso" }) do
			local part = character:FindFirstChild(name)
			if part and part:IsA("BasePart") then table.insert(points, part.Position - Vector3.yAxis * part.Size.Y / 2) end -- (its lower edge: all of the chest)
		end
		want = LiftSoul.Tip(cf, math.tan(math.rad(camera.FieldOfView) / 2), points, math.clamp(top / math.max(camera.ViewportSize.Y, 1) - 0.03, 0.3, 1))
	end
	aim += (want - aim) * math.min(1, 7 * dt)
	if aim < 0.002 then if want == 0 then aim = 0 end return end
	local look = cf.LookVector
	local flat = look * Vector3.new(1, 0, 1)
	if flat.Magnitude < 1e-3 then return end -- (straight down: nothing below it to look at)
	local pitch = math.max(math.atan2(look.Y, flat.Magnitude) - aim, -math.rad(86))
	plain = cf
	aimed = CFrame.lookAt(cf.Position, cf.Position + flat.Unit * math.cos(pitch) + Vector3.yAxis * math.sin(pitch))
	camera.CFrame = aimed
end

function LiftSoul.Attach(theHud)
	if hud or not LiftSoul.On() then return end
	hud = theHud
	gui = New("ScreenGui", { Name = "LiftSoul", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 6, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	-- (24 Dec, onboarding: "on a phone with a notch its bottom and right are cut off") IgnoreGuiInset alone means DeviceSafeInsets: a
	-- smaller layer that starts beside the notch and cuts. This one covers the whole display; safeSides() keeps things off the notch
	gui.ScreenInsets, gui.ClipToDeviceSafeArea = Enum.ScreenInsets.None, false
	loadHead()
	for _, part in ipairs({ hud.stack, hud.panelSlot }) do -- the old look runs on, unseen
		part.Visible = false
		part:GetPropertyChangedSignal("Visible"):Connect(function() if part.Visible then part.Visible = false end end)
	end
	local show, setPump, setAuto = hud.show, hud.setPump, hud.setAuto
	function hud.show(on: boolean)
		show(on)
		shown, satAt = on, os.clock()
		player:SetAttribute("LiftHud", if on then true else nil)
	end
	function hud.setPump(fill: number, isPumped: boolean, ...)
		setPump(fill, isPumped, ...)
		pump, pumped = math.clamp(fill, 0, 1), isPumped == true
	end
	function hud.setAuto(mode: string)
		setAuto(mode)
		autoMode = mode
	end
	local line = hud.readout and hud.readout:FindFirstChild("Reps")
	if line then
		line:GetPropertyChangedSignal("Text"):Connect(function()
			if line.Text == "LOCKED OUT!" then LiftSoul.Shout("LOCKED OUT!", GREEN) elseif line.Text == "So close!" then LiftSoul.Shout("SO CLOSE!", ORANGE) end
		end)
	end
	task.spawn(function()
		S = rack().Soul
		while true do
			local ok, err = pcall(refresh)
			if not ok then warn("[LiftSoul]", err) task.wait(2) end
			task.wait(0.08)
		end
	end)
	RunService.RenderStepped:Connect(beat)
	guardStartView(require(Shared.LiftView))
	RunService:BindToRenderStep("LiftSoulAimOff", Enum.RenderPriority.Camera.Value - 3, aimOff)
	RunService:BindToRenderStep("LiftSoulAim", Enum.RenderPriority.Camera.Value + 3, aimOn)
end

return LiftSoul
