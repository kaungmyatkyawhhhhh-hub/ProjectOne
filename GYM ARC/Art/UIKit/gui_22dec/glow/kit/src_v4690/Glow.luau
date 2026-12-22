-- Glow: the look E kit (owner approved 23 Dec 2026: calm dark glass, one soft glow colour per card, straight Montserrat Black).
-- Build sheet: GYM ARC/Progress/2026-12-23 GUI look E - build sheet.md. Art: GYM ARC/Art/UIKit/gui_22dec/glow/kit.
-- The on/off switches and EVERY image id are in Config/GlowUI. Sizes are the pictures' own px (PC 1220x745, phone 844x390).
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Shared = script.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local Layout = require(script.Parent.Layout)
local Theme = require(script.Parent.Theme)

local Glow = { Art = GlowUI.Art, Colors = GlowUI.Colors, On = GlowUI.On, Aspect = GlowUI.Aspect }
Glow.PC, Glow.Phone = Vector2.new(1220, 745), Vector2.new(844, 390)
Glow.Ink = Color3.fromHex("#14161A")
Glow.Quiet = Color3.fromHex("#C3C8D2")
Glow.Ember = Color3.fromHex("#FF8A3A")
local FONT = "rbxasset://fonts/families/Montserrat.json"
Glow.Black = Font.new(FONT, Enum.FontWeight.Heavy)
Glow.Bold = Font.new(FONT, Enum.FontWeight.Bold)
local LINE = 1.219 -- (Roblox's TextSize is the whole line, the pictures' font-size is the letter box)

local order = 0
function Glow.New(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class)
	if item:IsA("GuiObject") then
		order += 1
		item.ZIndex = order % 30000 + 1
		item.BackgroundTransparency = 1
		item.BorderSizePixel = 0
	end
	for key, value in pairs(props) do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
local New = Glow.New

-- the screen in the pictures' px: { phone, scale, size, left, right (safe sides), top (Roblox's own buttons end at x = top) }
function Glow.Screen()
	local size = Layout.Screen()
	local test = RunService:IsStudio() and workspace:GetAttribute("TestPhoneSize") or nil
	local blow = 1
	if typeof(test) == "Vector2" and test.X > 100 and test.Y > 100 then
		blow = math.min(size.X / test.X, size.Y / test.Y)
		size = test
	end
	local phone = math.min(size.X, size.Y) < 500
	local base = if phone then Glow.Phone else Glow.PC
	local scale = math.min(size.X / base.X, size.Y / base.Y)
	local left, right = 0, 0
	pcall(function()
		local safe = (GuiService :: any):GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets)
		local full = Layout.Screen()
		left, right = math.max(safe.Min.X, 0), math.max(full.X - safe.Max.X, 0)
	end)
	local bar = GuiService.TopbarInset
	return { phone = phone, scale = scale * blow, unit = scale, size = size / scale, left = left / scale / blow, right = right / scale / blow,
		barLeft = bar.Min.X / scale / blow, barBottom = bar.Max.Y / scale / blow }
end

-- a full-screen frame in the pictures' px
function Glow.Root(parent: Instance, screen, name: string?): Frame
	local root = New("Frame", { Name = name or "GlowRoot", Size = UDim2.fromOffset(screen.size.X, screen.size.Y) }, parent)
	New("UIScale", { Scale = screen.scale }, root)
	return root
end

-- a stretchy piece round its parent: panel, ring, halo, green, red, ember (corner 16 px and 30 px of room for shadow, x k)
function Glow.Piece(parent: Instance, art: string, k: number?, props: { [string]: any }?): ImageLabel
	local s = k or 1
	local item = New("ImageLabel", { Name = art, Image = Glow.Art[art], ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(96, 96, 304, 224), SliceScale = 0.5 * s,
		Position = UDim2.fromOffset(-30 * s, -30 * s), Size = UDim2.new(1, 60 * s, 1, 60 * s) }, parent)
	for key, value in pairs(props or {}) do (item :: any)[key] = value end
	return item
end
function Glow.Solid(parent: Instance, color: Color3, radius: number, props: { [string]: any }?): ImageLabel
	local item = New("ImageLabel", { Name = "Solid", Image = Glow.Art.solid, ImageColor3 = color, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(36, 36, 124, 124),
		SliceScale = radius / 32, Size = UDim2.fromScale(1, 1) }, parent)
	for key, value in pairs(props or {}) do (item :: any)[key] = value end
	return item
end
function Glow.Image(parent: Instance, art: string, props: { [string]: any }): ImageLabel
	props.Image = Glow.Art[art]
	props.Name = props.Name or art
	return New("ImageLabel", props, parent)
end
-- glass panel: { back, ring, halo? }
function Glow.Glass(parent: Instance, k: number?, color: Color3?, hot: boolean?)
	local halo = if color then Glow.Piece(parent, "halo", k, { ImageColor3 = color, ImageTransparency = if hot then 0.1 else 1 }) else nil
	local back = Glow.Piece(parent, "panel", k)
	local ring = Glow.Piece(parent, "ring", k, { ImageColor3 = color or Color3.new(1, 1, 1), ImageTransparency = if hot then 0 elseif color then 0.7 else 0.86 })
	return { back = back, ring = ring, halo = halo }
end

-- words: size = the picture's font size; the box is `width` wide; a longer text shrinks to fit
function Glow.Text(parent: Instance, text: string, size: number, x: number, y: number, width: number, props: { [string]: any }?): TextLabel
	local h = size * LINE
	local label = New("TextLabel", { Name = "Text", Text = text, FontFace = Glow.Black, TextSize = h, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, math.ceil(h) + 1) }, parent)
	for _, mark in ipairs({ "KeepFont", "KeepColor" }) do label:SetAttribute(mark, true) end
	for key, value in pairs(props or {}) do (label :: any)[key] = value end
	New("UITextSizeConstraint", { MaxTextSize = math.floor(h + 0.5), MinTextSize = 6 }, label)
	return label
end

function Glow.Bar(parent: Instance, color: Color3, props: { [string]: any }, height: number)
	local function pill(name, tint, clear)
		return { Name = name, Image = Glow.Art.pill, ImageColor3 = tint, ImageTransparency = clear, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(63, 63, 65, 65), SliceScale = height / 128 }
	end
	local track = New("ImageLabel", pill("Bar", Color3.new(0, 0, 0), 0.34), parent)
	for key, value in pairs(props) do (track :: any)[key] = value end
	local fill = New("ImageLabel", pill("Fill", color, 0), track)
	local function set(share: number)
		share = math.clamp(share, 0, 1)
		fill.Visible = share > 0.004
		fill.Size = UDim2.new(share, math.max(0, height * (1 - share)), 1, 0)
	end
	set(0)
	return track, set, fill
end

-- buttons press in
function Glow.Press(button: GuiButton)
	local scale = New("UIScale", { Name = "Press" }, button)
	local function to(value: number)
		TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = value }):Play()
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then to(0.95) end
	end)
	button.InputEnded:Connect(function() to(1) end)
	button.MouseLeave:Connect(function() to(1) end)
end
-- art: green (do this now), red (close, stop), ember. The button's anchor should be its middle so it presses in evenly.
function Glow.Button(parent: Instance, art: string, text: string?, size: number, k: number, props: { [string]: any }): (TextButton, TextLabel?)
	local button = New("TextButton", { Text = "", AutoButtonColor = false }, parent)
	for key, value in pairs(props) do (button :: any)[key] = value end
	Glow.Piece(button, art, k)
	local label = nil
	if text then
		label = Glow.Text(button, text, size, 0, 0, 10, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.new(1, -28, 0, math.ceil(size * LINE) + 1),
			TextXAlignment = Enum.TextXAlignment.Center, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.75 })
	end
	Glow.Press(button)
	return button, label
end

-- fade a whole screen without a CanvasGroup (a CanvasGroup goes soft on low phones): every image and word keeps its own look
local PROPS = { ImageLabel = { "ImageTransparency" }, ViewportFrame = { "ImageTransparency" }, TextLabel = { "TextTransparency", "TextStrokeTransparency" } }
function Glow.FadeIn(root: Instance, seconds: number)
	local list = {}
	for _, item in ipairs(root:GetDescendants()) do
		for _, prop in ipairs(PROPS[item.ClassName] or {}) do
			local value = (item :: any)[prop]
			if value < 1 then table.insert(list, { item, prop, value }) end
		end
	end
	local started = os.clock()
	while root.Parent do
		local a = math.min((os.clock() - started) / seconds, 1)
		for _, entry in ipairs(list) do entry[1][entry[2]] = 1 - (1 - entry[3]) * a end
		if a >= 1 then break end
		RunService.RenderStepped:Wait()
	end
end
function Glow.Still(): boolean return Theme.ReducedMotion() == true end

-- your own character, live in a ViewportFrame (the build sheet asks for one): body, hair and clothes, standing in your idle pose.
-- Returns stop(). `fill` = how much of the frame's height you take.
-- shot = "bust": head and chest only.
function Glow.Avatar(view: ViewportFrame, character: Model, fill: number, shot: string?)
	view:ClearAllChildren()
	local was = character.Archivable
	character.Archivable = true
	local ok, copy = pcall(function() return character:Clone() end)
	character.Archivable = was
	if not ok or not copy then return function() end end
	local root = copy:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return function() end end
	for _, d in ipairs(copy:GetDescendants()) do
		if d.Parent == nil then continue end
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ProximityPrompt") or d:IsA("LayerCollector") or d:IsA("Tool") or d:IsA("ParticleEmitter")
			or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = d == root
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			d.LocalTransparencyModifier = 0
		end
	end
	copy:PivotTo(CFrame.identity)
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.EvaluateStateMachine = false
	end
	local world = Instance.new("WorldModel")
	world.Parent = view
	copy.Parent = world
	local idle = character:FindFirstChild("Animate")
	idle = idle and idle:FindFirstChild("idle")
	local clip = idle and idle:FindFirstChildOfClass("Animation")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if clip and animator then
		pcall(function()
			local track = animator:LoadAnimation(clip)
			track.Looped = true
			track:Play(0)
		end)
	end
	-- from the hair to the soles; auras and held things don't count
	local low, high = math.huge, -math.huge
	local function grow(part: BasePart)
		local y, half = part.CFrame.Position.Y, part.Size * 0.5
		local r = part.CFrame
		local e = math.abs(r.RightVector.Y) * half.X + math.abs(r.UpVector.Y) * half.Y + math.abs(r.LookVector.Y) * half.Z
		low, high = math.min(low, y - e), math.max(high, y + e)
	end
	for _, part in ipairs(copy:GetChildren()) do
		if part:IsA("BasePart") and part ~= root and part.Transparency < 1 then grow(part) end
	end
	local head = copy:FindFirstChild("Head") :: BasePart?
	for _, item in ipairs(copy:GetChildren()) do
		local handle = item:IsA("Accessory") and item:FindFirstChild("Handle") :: BasePart?
		if handle and head and handle.Position.Y > head.Position.Y - head.Size.Y and handle.Size.Y < head.Size.Y * 2.5 then grow(handle) end
	end
	if low > high then low, high = -3, 2.5 end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 18
	camera.Parent = view
	view.CurrentCamera = camera
	local tall = high - low
	local distance = tall / fill / 2 / math.tan(math.rad(9))
	-- your feet stand on the frame's bottom edge
	local middle = Vector3.new(0, low + tall / fill * 0.5 - tall * 0.012, 0)
	local at = CFrame.Angles(0, math.rad(8), 0) * Vector3.new(0, 0, -distance)
	camera.CFrame = CFrame.lookAt(middle + at, middle)
	if shot == "bust" and head then
		local h = head.Size.Y
		middle = Vector3.new(head.Position.X, head.Position.Y - h * 0.55, head.Position.Z)
		at = CFrame.Angles(0, math.rad(12), 0) * Vector3.new(0, 0, -(h * 3) / 2 / math.tan(math.rad(9)))
		camera.CFrame = CFrame.lookAt(middle + at, middle)
	end
	-- a warm key from the upper left and enough fill that dark clothes still read
	view.Ambient = Color3.fromRGB(150, 150, 164)
	view.LightColor = Color3.fromRGB(255, 240, 222)
	view.LightDirection = (camera.CFrame.RightVector * 0.7 - Vector3.yAxis + camera.CFrame.LookVector * 0.9).Unit
	return function() view:ClearAllChildren() end
end

return Glow
