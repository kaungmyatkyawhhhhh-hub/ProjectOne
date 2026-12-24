--!strict
-- Studs: the look of every button, card, window and word, after the owner's picture of 24 Dec 2026.
-- Skin: pictures and lettering of the studs pack the owner bought (ZED, "Studspack"). Only pictures, no scripts.
-- Depth: windows stand on a real plane in front of the camera and turn to the cursor, like in "3D Ui Pack" (made by SLICE, shared by CYBER). The idea is theirs, the code is ours.
local Studs = {}
local Lighting, UIS, Gui, Tween, Run = game:GetService("Lighting"), game:GetService("UserInputService"), game:GetService("GuiService"), game:GetService("TweenService"), game:GetService("RunService")
local rgb, V2, U2 = Color3.fromRGB, Vector2.new, UDim2.fromOffset
local INK, WHITE = rgb(8, 8, 14), Color3.new(1, 1, 1)
Studs.Font = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
-- the colour under the picture (it may come late), the picture for squares, the picture for long buttons
Studs.Skins = {
	red = { rgb(206, 20, 22), "103636065559879", "81830109060357" },
	orange = { rgb(244, 150, 16), "86858601572392", "86858601572392" },
	yellow = { rgb(214, 172, 24), "137707277473864", "137707277473864" },
	lime = { rgb(96, 192, 16), "108905013997821", "119799434717551" },
	green = { rgb(20, 190, 56), "87140139650976", "87140139650976" },
	cyan = { rgb(12, 160, 208), "139803040080540", "107302177992670" },
	blue = { rgb(14, 112, 240), "109674139313437", "116953938622323" },
	purple = { rgb(190, 14, 190), "137341489257396", "111650198313825" },
	grey = { rgb(134, 136, 142), "91670010831646", "91670010831646" },
	brown = { rgb(140, 66, 34), "72330459516867", "72330459516867" },
	rainbow = { rgb(60, 200, 120), "117710172196738", "117710172196738" },
	price = { rgb(120, 200, 16), "140658645628528", "140658645628528" },
} :: any
-- the bar of each window: picture, colour under it, icon
Studs.Heads = {
	["SHOP"] = { "95474780313706", rgb(236, 112, 16), "103927983498625" },
	["YOUR UNITS"] = { "129915135659995", rgb(20, 120, 220), "139996625500384" },
	["TODAY'S GIFT"] = { "85785850714842", rgb(30, 120, 250), "126914693072245" },
	["TODAY'S GOALS"] = { "88145608168060", rgb(30, 180, 200), "104702321176923" },
	["PICK A MAP"] = { "129915135659995", rgb(20, 120, 220) },
	["CHOOSE A GAMEMODE"] = { "120055017579593", rgb(190, 20, 190) },
	["LEAVE THE MATCH?"] = { "83638484113102", rgb(130, 130, 136) },
	["CHEST"] = { "95474780313706", rgb(236, 112, 16) },
} :: any
Studs.Shop = { Pack = "rainbow", Life = "brown", Slot = "yellow", Fast = "yellow" } :: any
Studs.ShopW, Studs.ShopH = 604, 300
local function new(class: string, parent: Instance?, props: any): any
	local o = Instance.new(class) :: any
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
-- which picture for a colour, and is it a dark one (locked, not now)?
function Studs.pick(c: Color3): (string, boolean)
	local h, s, v = c:ToHSV()
	h *= 360
	local name = if s < 0.27 then "grey" elseif h < 16 or h > 338 then "red" elseif h < 43 then "orange" elseif h < 70 then "yellow" elseif h < 118 then "lime" elseif h < 165 then "green" elseif h < 203 then "cyan" elseif h < 238 then "blue" else "purple"
	return name, v < 0.52
end
-- a plate wears its picture. The plate stays the holder: its rim, its outline and its colour underneath are its own
function Studs.wear(o: any, name: string, dim: boolean?)
	local t = Studs.Skins[name]
	local skin = o:FindFirstChild("Skin")
	if not skin then
		skin = new("Frame", nil, { Name = "Skin", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 0 })
		new("ImageLabel", skin, { Name = "Tile", BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1.08, 4, 1.08, 4), ScaleType = Enum.ScaleType.Crop, ZIndex = 1 })
		new("Frame", skin, { Name = "Dim", BackgroundColor3 = INK, BackgroundTransparency = 0.42, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 })
		local hi = new("Frame", skin, { Name = "Gloss", BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 0.46), ZIndex = 3 })
		new("UIGradient", hi, { Rotation = 90, Transparency = NumberSequence.new(0.72, 1) })
		new("Frame", skin, { Name = "Foot", BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.66, BorderSizePixel = 0, AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.05, 3), ZIndex = 3 })
		-- the black block under it: it looks thick
		new("Frame", o, { Name = "Lip", BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Position = U2(-2, 2), Size = UDim2.new(1, 4, 1, 4), ZIndex = -1 })
		skin.Parent = o
	end
	local size = o.Size
	local long = size.X.Scale > 0 and size.Y.Scale == 0 or size.X.Offset > 1.7 * math.max(1, size.Y.Offset)
	local id = "rbxassetid://" .. t[if long then 3 else 2]
	if skin.Tile.Image ~= id then
		skin.Tile.Image = id
	end
	skin.Dim.Visible, skin.Gloss.Visible = dim == true, dim ~= true
	o.BackgroundColor3 = if dim then t[1]:Lerp(INK, 0.55) else t[1]
	skin.BackgroundColor3 = t[1] -- its own colour under the picture: the black block lies over the plate's
	return t[1]
end
function Studs.skin(o: any, color: Color3, look: string?): Color3
	local name, dim = Studs.pick(color)
	return Studs.wear(o, name, dim and look ~= "go")
end
-- a word: thick black outline, a black copy a little lower, the letters fall from white to a shade.
-- The label itself is the black copy, "Face" lies on it and always says the same
local SAME = { "Text", "TextColor3", "TextSize", "TextTransparency", "TextXAlignment", "TextYAlignment", "FontFace", "TextWrapped" }
function Studs.word(l: any)
	local face = new("TextLabel", nil, { Name = "Face", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = l.ZIndex })
	new("UIGradient", face, { Name = "Shade", Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.4, WHITE), ColorSequenceKeypoint.new(1, rgb(150, 150, 158)) }) })
	local a = l:FindFirstChildOfClass("UIStroke")
	local b = new("UIStroke", face, { Color = Color3.new(), LineJoinMode = Enum.LineJoinMode.Round })
	local function drop()
		local by = math.max(1.4, l.TextSize * 0.085)
		face.Position = UDim2.new(0, 0, 0, -by)
		a.Thickness = math.max(1.4, l.TextSize * 0.08)
		b.Thickness = a.Thickness
	end
	for _, p in SAME do
		face[p] = l[p]
		l:GetPropertyChangedSignal(p):Connect(function()
			face[p] = l[p]
			if p == "TextSize" then
				drop()
			end
		end)
	end
	b.Transparency = a.Transparency
	a:GetPropertyChangedSignal("Transparency"):Connect(function()
		b.Transparency = a.Transparency
	end)
	drop()
	new("UIGradient", l, { Name = "Black", Color = ColorSequence.new(Color3.new()) })
	face.Parent = l
end
function Studs.tint(l: any, c: Color3) -- the letters run from white into a colour, like the pack's prices and titles
	local face = l:FindFirstChild("Face")
	if face then
		face.Shade.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(0.28, WHITE), ColorSequenceKeypoint.new(0.62, c), ColorSequenceKeypoint.new(1, c) })
	end
end
-- a window: a dark body you can see through, a textured bar over its whole width, the red X right in the corner
Studs.Pad, Studs.Bar, Studs.Up = 12, 50, 18
function Studs.window(f: any, title: string)
	local w, h, pad, bar, up = f.Size.X.Offset, f.Size.Y.Offset, Studs.Pad, Studs.Bar, Studs.Up
	local t = Studs.Heads[title] or Studs.Heads["PICK A MAP"]
	local full = w + 2 * pad
	new("Frame", f, { Name = "Lip", BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Position = U2(-pad - 3, h + pad), Size = U2(full + 6, 8), ZIndex = -2 })
	local body = new("Frame", f, { Name = "Body", BackgroundColor3 = WHITE, BackgroundTransparency = 0.14, BorderSizePixel = 0, Position = U2(-pad, -up), Size = U2(full, h + up + pad), ZIndex = -1 })
	new("UIGradient", body, { Rotation = 90, Color = ColorSequence.new(rgb(74, 84, 122), rgb(44, 48, 78)) })
	new("UIStroke", body, { Color = Color3.new(), Thickness = 3, LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	new("UIStroke", body, { Name = "Rim", Color = rgb(150, 164, 206), Transparency = 0.45, Thickness = 1.6, LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderStrokePosition = Enum.BorderStrokePosition.Inner, ZIndex = 2 })
	local head = new("Frame", f, { Name = "Head", BackgroundColor3 = t[2], BorderSizePixel = 0, ClipsDescendants = true, Position = U2(-pad, -up), Size = U2(full, bar), ZIndex = 0 })
	new("ImageLabel", head, { Name = "Tile", BackgroundTransparency = 1, Image = "rbxassetid://" .. t[1], Size = UDim2.new(1, 0, 1, 3), ZIndex = 1 })
	local hi = new("Frame", head, { Name = "Gloss", BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 0.46), ZIndex = 2 })
	new("UIGradient", hi, { Rotation = 90, Transparency = NumberSequence.new(0.78, 1) })
	new("Frame", f, { Name = "HeadFoot", BackgroundColor3 = Color3.new(), BorderSizePixel = 0, Position = U2(-pad, bar - up), Size = U2(full, 4), ZIndex = 0 })
	local l = f:FindFirstChild("Title")
	if l then
		l.Position, l.TextSize, l.Size = U2(if t[3] then 44 else 4, bar / 2 - up - 18), 33, U2(0, 38)
	end
	if t[3] then
		local pic = new("ImageLabel", f, { Name = "Badge", BackgroundTransparency = 1, Image = "rbxassetid://" .. t[3], ScaleType = Enum.ScaleType.Fit, AnchorPoint = V2(0.5, 0.5), Position = U2(16, bar / 2 - up), Size = U2(48, 48), Rotation = -6, ZIndex = 3 })
		if not Gui.ReducedMotionEnabled and Run:IsRunning() then
			pic.Rotation = -100
			Tween:Create(pic, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.08), { Rotation = -6 }):Play()
		end
	end
	local x = f:FindFirstChild("X")
	if x then
		x.AnchorPoint, x.Position, x.Size = V2(1, 0), UDim2.new(1, pad, 0, -up), U2(56, bar + 2)
	end
end
-- Roblox's own row of buttons lies over the top left corner. How far a title moves aside, and how far the lobby buttons move down
function Studs.clear(top: number, left: number, row: number, k: number): number
	return if top < 52 then math.max(0, math.ceil((row + 6 - left) / k)) else 0
end
function Studs.under(k: number): number
	return math.max(0, math.ceil(62 / k) - 52)
end
-- the lobby's own buttons: in the middle of the left edge, on a phone just above the stick. k = scale, high = the screen in pixels, tall = the block in points
function Studs.side(k: number, high: number, tall: number, stick: boolean): number
	local top = (high / k - tall) / 2
	if stick then
		top = math.min(top, (high - (if high > 500 then 200 else 100)) / k - tall)
	end
	return math.floor(math.max(52 + Studs.under(k), top))
end
function Studs.lift(w: number): number -- how much a button grows under the cursor: never into its neighbour
	return 1 + math.min(0.05, 6 / w)
end
-- where the cards of the shop stand: the first is the big one
function Studs.grid(n: number): { any }
	local W, y, gap, top = Studs.ShopW, 46, 10, 126
	local low = Studs.ShopH - y - top - gap
	local r = {}
	if n == 1 then
		return { { x = 0, y = y, w = W, h = top } }
	end
	local big = math.floor(W * 0.67)
	r[1], r[2] = { x = 0, y = y, w = big, h = top }, { x = big + gap, y = y, w = W - big - gap, h = top }
	for i = 3, n do
		local w = (W - gap * (n - 3)) / (n - 2)
		r[i] = { x = (i - 3) * (w + gap), y = y + top + gap, w = w, h = low }
	end
	return r
end
-- how a window stands: rx, ry = the cursor from -1 to 1, t = seconds since it opened. Degrees up/down, degrees left/right, how much further away
function Studs.turn(rx: number, ry: number, t: number, calm: boolean): (number, number, number)
	if calm then
		return 0, 0, 0
	end
	local a = math.clamp(1 - t / 0.42, 0, 1)
	local e = a * a * a
	return ry * 3 - 24 * e, rx * 5, 0.4 * e -- more, and the X runs away from the cursor
end
-- q = the window's share of the screen, tan = half the screen seen from the eye, a = its turn. How far it steps back so that the near edge stays inside
-- (tall, up, b: the same for its height)
function Studs.back(q: number, tan: number, a: number, tall: number?, up: number?, b: number?): number
	local t, n = tall or 0, b or 0
	local near = q * tan * math.abs(math.sin(a)) + t * (up or 0) * math.abs(math.sin(n))
	return math.max(0, q * math.cos(a) / 0.95 - 1 + near, t * math.cos(n) / 0.97 - 1 + near)
end
-- the plane. It fills the screen exactly, so a window on it is as big as it was flat
function Studs.plane(flat: any, pop: any, dim: any): any
	local P = { On = false, Wide = 0.7, Tall = 0.7 } :: any
	local D = 6
	local part = new("Part", nil, { Name = "HudPlane", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1, Size = Vector3.new(1, 1, 0.05) })
	local sg = new("SurfaceGui", flat.Parent, { Name = "HudPlane", Face = Enum.NormalId.Back, AlwaysOnTop = true, LightInfluence = 0, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, ResetOnSpawn = false, ClipsDescendants = false, Enabled = false, Adornee = part, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local far = new("DepthOfFieldEffect", Lighting, { Name = "LTD_Blur", FarIntensity = 0, NearIntensity = 0, FocusDistance = D, InFocusRadius = 4, Enabled = false })
	local since, rx, ry, floats = 0, 0, 0, {} :: { any }
	task.spawn(function() -- ask for all pictures now, not when a window opens
		local list, seen = {}, {}
		local function ask(id: string?)
			if id and not seen[id] then
				seen[id] = true
				local i = Instance.new("ImageLabel")
				i.Image = "rbxassetid://" .. id
				table.insert(list, i)
			end
		end
		for _, t in Studs.Heads do
			ask(t[1])
			ask(t[3])
		end
		for _, t in Studs.Skins do
			ask(t[2])
			ask(t[3])
		end
		game:GetService("ContentProvider"):PreloadAsync(list)
	end)
	function P.float(o: any, by: number) -- stands a little in front of its card: moves against the turn
		table.insert(floats, { o = o, at = o.Position, by = by })
	end
	local function step(dt: number)
		local cam = workspace.CurrentCamera
		local v = cam.ViewportSize
		if v.X < 2 then
			return
		end
		since += dt
		local calm = Gui.ReducedMotionEnabled
		local tx, ty
		if UIS.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			local m = UIS:GetMouseLocation()
			tx, ty = math.clamp((m.X / v.X - 0.5) * 2.4, -1, 1), math.clamp((m.Y / v.Y - 0.5) * 2.4, -1, 1)
		else -- a finger is only there while it taps: a slow small sway shows that it is a real thing
			tx, ty = 0.42 * math.sin(since * 0.9), 0.3 * math.sin(since * 0.7 + 1)
		end
		local k = 1 - math.exp(-dt * 8)
		rx, ry = rx + (tx - rx) * k, ry + (ty - ry) * k
		local pitch, yaw, push = Studs.turn(rx, ry, since, calm)
		local h = 2 * D * math.tan(math.rad(cam.FieldOfView) / 2)
		push += Studs.back(P.Wide, h * v.X / v.Y / 2 / D, math.rad(yaw), P.Tall, h / 2 / D, math.rad(pitch))
		if part.Parent ~= cam then
			part.Parent = cam
		end
		part.Size = Vector3.new(h * v.X / v.Y, h, 0.05)
		part.CFrame = cam.CFrame * CFrame.new(0, 0, -D * (1 + push)) * CFrame.Angles(math.rad(pitch), math.rad(yaw), 0)
		if sg.CanvasSize ~= v then
			sg.CanvasSize = v
		end
		sg.Brightness = 2 ^ -Lighting.ExposureCompensation -- the eye of the map must not make windows darker or brighter
		for i = #floats, 1, -1 do
			local q = floats[i]
			if q.o.Parent == nil then
				table.remove(floats, i)
			elseif not calm then
				q.o.Position = q.at + U2(-rx * q.by, -ry * q.by * 0.7)
			end
		end
	end
	function P.open()
		since, rx, ry, floats = 0, 0, 0, {}
		local p = flat.AbsolutePosition + Gui:GetGuiInset()
		pop.Position, pop.Parent = U2(p.X, p.Y), sg
		dim.AnchorPoint, dim.Position, dim.Size, dim.Parent = V2(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1.8, 1.8), sg
		if not P.On then
			P.On, sg.Enabled, far.Enabled = true, true, true
			workspace:SetAttribute("LTD_Window", true)
			Run:BindToRenderStep("HudPlane", Enum.RenderPriority.Last.Value, step)
		end
		step(0)
		Tween:Create(far, TweenInfo.new(0.2), { FarIntensity = 0.85 }):Play()
	end
	function P.close()
		if P.On then
			P.On, sg.Enabled, far.Enabled, far.FarIntensity = false, false, false, 0
			workspace:SetAttribute("LTD_Window", nil)
			Run:UnbindFromRenderStep("HudPlane")
			part.Parent = nil
		end
		pop.Position, pop.Parent = U2(0, 0), flat
		dim.AnchorPoint, dim.Position, dim.Size, dim.Parent = V2(0, 0), U2(0, 0), UDim2.fromScale(1, 1), flat
	end
	return P
end
return Studs
