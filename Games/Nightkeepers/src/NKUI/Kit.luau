--!nonstrict
-- NKUI.Kit: the ONE plate, button, panel, text and icon drawer for all NIGHTKEEPERS screens.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Bus = game:GetService("ReplicatedStorage"):WaitForChild("NK"):WaitForChild("Bus") :: BindableEvent

local Kit = {}
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
Kit.Ink = Color3.fromRGB(18, 15, 38)
Kit.C = {
	Navy = Color3.fromRGB(58, 62, 118), Green = Color3.fromRGB(66, 190, 82), Red = Color3.fromRGB(232, 70, 84),
	Yellow = Color3.fromRGB(255, 190, 40), Blue = Color3.fromRGB(58, 146, 250), Purple = Color3.fromRGB(146, 88, 240),
	Grey = Color3.fromRGB(98, 101, 128), Orange = Color3.fromRGB(255, 128, 48),
}

function Kit.make(class: string, parent: Instance?, props: any): any
	local o = Instance.new(class)
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
	end
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local make = Kit.make

function Kit.frame(parent: Instance, props: any): any
	local f = make("Frame", nil, { BackgroundTransparency = 1 })
	for k, v in props do
		f[k] = v
	end
	f.Parent = parent
	return f
end

function Kit.still(): boolean
	return GuiService.ReducedMotionEnabled
end

-- white Fredoka with an ink edge; shrinks to fit its box, never clips
function Kit.text(parent: Instance, text: string, size: number, props: any?): any
	local l = make("TextLabel", nil, {
		BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, Text = text, TextColor3 = WHITE, TextScaled = true,
		Size = UDim2.fromScale(1, 1),
	})
	make("UITextSizeConstraint", l, { MaxTextSize = size, MinTextSize = 8 })
	make("UIStroke", l, { Color = Kit.Ink, Thickness = math.max(1.5, size / 10), LineJoinMode = Enum.LineJoinMode.Round })
	for k, v in props or {} do
		l[k] = v
	end
	l.Parent = parent
	return l
end

-- a solid finished plate: thick ink outline, dark lip, lit gradient face, light rim
local function plate(root: Instance, color: Color3, corner: number, lip: number)
	local base = make("Frame", root, { Name = "Base", Size = UDim2.fromScale(1, 1) })
	make("UICorner", base, { CornerRadius = UDim.new(0, corner) })
	make("UIStroke", base, { Color = Kit.Ink, Thickness = 3 })
	local face = make("Frame", root, { Name = "Face", Size = UDim2.new(1, 0, 1, -lip), BackgroundColor3 = WHITE })
	make("UICorner", face, { CornerRadius = UDim.new(0, corner) })
	local grad = make("UIGradient", face, { Rotation = 90 })
	local rim = make("Frame", face, { Name = "Rim", Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundTransparency = 1 })
	make("UICorner", rim, { CornerRadius = UDim.new(0, math.max(corner - 2, 0)) })
	local edge = make("UIStroke", rim, { Color = WHITE, Thickness = 1.5 })
	make("UIGradient", edge, { Rotation = 90, Transparency = NumberSequence.new(0.3, 0.9) })
	local last: Color3? = nil
	local function paint(c: Color3)
		if c == last then
			return
		end
		last = c
		base.BackgroundColor3 = c:Lerp(BLACK, 0.5)
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c:Lerp(WHITE, 0.3)), ColorSequenceKeypoint.new(0.46, c:Lerp(WHITE, 0.1)),
			ColorSequenceKeypoint.new(0.5, c), ColorSequenceKeypoint.new(1, c:Lerp(BLACK, 0.16)),
		})
		edge.Color = c:Lerp(WHITE, 0.6)
	end
	paint(color)
	return face, paint
end

export type Panel = { root: any, face: any, paint: (Color3) -> (), scale: any }
function Kit.panel(parent: Instance, props: any, color: Color3?, corner: number?, lip: number?): Panel
	local root = Kit.frame(parent, props)
	local scale = make("UIScale", root, {})
	local face, paint = plate(root, color or Kit.C.Navy, corner or 10, lip or 4)
	return { root = root, face = face, paint = paint, scale = scale }
end

-- every tappable thing in the game. opts: Color, Text, TextSize, Corner, Lip
function Kit.button(parent: Instance, props: any, opts: any, onTap: () -> ()): any
	local root = make("TextButton", nil, { Text = "", BackgroundTransparency = 1, AutoButtonColor = false })
	for k, v in props do
		root[k] = v
	end
	local scale = make("UIScale", root, {})
	local body = Kit.frame(root, { Name = "Body", Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5) })
	local press = make("UIScale", body, {})
	local face, paint = plate(body, opts.Color or Kit.C.Green, opts.Corner or 10, opts.Lip or 5)
	local label = nil
	if opts.Text then
		label = Kit.text(face, opts.Text, opts.TextSize or 20, { Name = "Label", Size = UDim2.new(1, -14, 1, -8), Position = UDim2.fromOffset(7, 4), ZIndex = 3 })
	end
	local function squash(to: number)
		TweenService:Create(press, TweenInfo.new(0.07), { Scale = to }):Play()
	end
	root.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			squash(0.93)
		end
	end)
	root.InputEnded:Connect(function()
		squash(1)
	end)
	root.Activated:Connect(function()
		onTap()
		Bus:Fire("Tap") -- NKWorld plays the tick; last, so switching the sound on is heard
	end)
	root.Parent = parent
	return { root = root, body = body, face = face, paint = paint, label = label, scale = scale }
end

local pulsing: { [any]: Tween } = {}
function Kit.pulse(w: any, on: boolean)
	on = on and not Kit.still()
	if on == (pulsing[w] ~= nil) then
		return
	end
	if on then
		w.scale.Scale = 1
		local t = TweenService:Create(w.scale, TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.09 })
		pulsing[w] = t
		t:Play()
	else
		pulsing[w]:Cancel()
		pulsing[w] = nil
		w.scale.Scale = 1
	end
end

function Kit.pop(w: any, from: number?)
	if Kit.still() or pulsing[w] then
		return
	end
	w.scale.Scale = from or 0.86
	TweenService:Create(w.scale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- a short "no" shake (rotation, so it never fights a layout)
function Kit.wobble(o: any)
	if not o or Kit.still() then
		return
	end
	o.Rotation = 0
	local t = TweenService:Create(o, TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true), { Rotation = 4 })
	t.Completed:Connect(function()
		o.Rotation = 0
	end)
	t:Play()
end

-- ICONS: groups of { color, outline?, parts }, part = { cx, cy, w, h, rotation, roundness 0..1 }
local rgb = Color3.fromRGB
local ICONS = {
	heart = { { rgb(255, 72, 92), true, { { 0.5, 0.54, 0.46, 0.46, 45, 0.15 }, { 0.337, 0.377, 0.46, 0.46, 0, 1 }, { 0.663, 0.377, 0.46, 0.46, 0, 1 } } },
		{ rgb(255, 190, 200), false, { { 0.3, 0.32, 0.14, 0.14, 0, 1 } } } },
	coin = { { rgb(255, 196, 40), true, { { 0.5, 0.5, 0.86, 0.86, 0, 1 } } }, { rgb(214, 138, 16), false, { { 0.5, 0.5, 0.6, 0.6, 0, 1 } } },
		{ rgb(255, 222, 96), false, { { 0.5, 0.5, 0.16, 0.38, 0, 0.4 } } } },
	clock = { { rgb(240, 244, 255), true, { { 0.5, 0.5, 0.86, 0.86, 0, 1 } } },
		{ rgb(40, 38, 84), false, { { 0.5, 0.36, 0.11, 0.34, 0, 1 }, { 0.6, 0.55, 0.11, 0.3, 120, 1 } } } },
	Scout = { { rgb(255, 255, 255), true, { { 0.5, 0.5, 0.9, 0.9, 0, 1 } } }, { rgb(240, 74, 84), false, { { 0.5, 0.5, 0.68, 0.68, 0, 1 } } },
		{ rgb(255, 255, 255), false, { { 0.5, 0.5, 0.44, 0.44, 0, 1 } } }, { rgb(240, 74, 84), false, { { 0.5, 0.5, 0.2, 0.2, 0, 1 } } } },
	Lantern = { { rgb(150, 158, 190), true, { { 0.5, 0.17, 0.36, 0.26, 0, 1 } } }, { rgb(255, 214, 72), true, { { 0.5, 0.57, 0.52, 0.5, 0, 0.3 } } },
		{ rgb(255, 250, 214), false, { { 0.5, 0.58, 0.2, 0.32, 0, 1 } } },
		{ rgb(64, 84, 150), true, { { 0.5, 0.31, 0.62, 0.13, 0, 0.5 }, { 0.5, 0.86, 0.66, 0.15, 0, 0.5 } } } },
	Boomer = { { rgb(224, 190, 140), true, { { 0.7, 0.24, 0.11, 0.3, 35, 0.5 } } }, { rgb(255, 214, 60), true, { { 0.81, 0.12, 0.2, 0.2, 0, 1 } } },
		{ rgb(70, 74, 104), true, { { 0.45, 0.58, 0.72, 0.72, 0, 1 } } }, { rgb(214, 220, 244), false, { { 0.31, 0.44, 0.12, 0.22, 35, 1 } } } },
	Archer = { { rgb(255, 255, 255), false, { { 0.4, 0.5, 0.06, 0.86, 0, 1 } } },
		{ rgb(255, 196, 72), true, { { 0.67, 0.5, 0.15, 0.4, 0, 0.6 }, { 0.56, 0.2, 0.15, 0.42, -32, 0.6 }, { 0.56, 0.8, 0.15, 0.42, 32, 0.6 } } },
		{ rgb(255, 250, 230), true, { { 0.48, 0.5, 0.84, 0.1, 0, 0.3 }, { 0.88, 0.5, 0.22, 0.22, 45, 0.15 } } } },
	flare = { { rgb(255, 240, 150), true, { { 0.5, 0.5, 0.98, 0.15, 0, 1 }, { 0.5, 0.5, 0.98, 0.15, 45, 1 }, { 0.5, 0.5, 0.98, 0.15, 90, 1 }, { 0.5, 0.5, 0.98, 0.15, 135, 1 } } },
		{ rgb(255, 252, 226), true, { { 0.5, 0.5, 0.52, 0.52, 0, 1 } } } },
	-- the boss: mint fur, lampshade hat, sleepy eyes, two big teeth (the same looks as his model)
	boss = { { rgb(78, 214, 170), true, { { 0.5, 0.6, 0.9, 0.76, 0, 1 } } }, { rgb(255, 214, 122), true, { { 0.5, 0.16, 0.64, 0.28, -7, 0.3 } } },
		{ rgb(255, 240, 214), false, { { 0.5, 0.77, 0.58, 0.34, 0, 1 } } }, { rgb(255, 255, 255), false, { { 0.32, 0.52, 0.28, 0.26, 0, 1 }, { 0.68, 0.52, 0.24, 0.22, 0, 1 } } },
		{ rgb(24, 20, 44), false, { { 0.37, 0.54, 0.11, 0.13, 0, 1 }, { 0.63, 0.54, 0.11, 0.13, 0, 1 }, { 0.5, 0.82, 0.3, 0.13, 0, 1 } } },
		{ rgb(30, 140, 118), false, { { 0.3, 0.41, 0.34, 0.11, 14, 0.5 }, { 0.7, 0.42, 0.32, 0.11, -14, 0.5 } } },
		{ rgb(255, 92, 78), false, { { 0.5, 0.66, 0.18, 0.12, 0, 1 } } }, { rgb(255, 255, 255), false, { { 0.445, 0.83, 0.1, 0.14, 0, 0.2 }, { 0.555, 0.82, 0.1, 0.12, 0, 0.2 } } } },
	-- a bush with eyes
	bush = { { rgb(62, 160, 74), true, { { 0.5, 0.66, 0.96, 0.52, 0, 0.9 }, { 0.3, 0.44, 0.5, 0.5, 0, 1 }, { 0.68, 0.42, 0.54, 0.54, 0, 1 } } },
		{ rgb(255, 244, 120), false, { { 0.34, 0.58, 0.24, 0.28, 0, 1 }, { 0.66, 0.58, 0.24, 0.28, 0, 1 } } },
		{ rgb(24, 20, 44), false, { { 0.37, 0.6, 0.1, 0.15, 0, 1 }, { 0.63, 0.6, 0.1, 0.15, 0, 1 } } } },
	cross = { { rgb(255, 255, 255), true, { { 0.5, 0.5, 1, 0.24, 45, 0.3 }, { 0.5, 0.5, 1, 0.24, -45, 0.3 } } } },
	music = { { rgb(255, 255, 255), true, { { 0.36, 0.42, 0.12, 0.6, 0, 0.3 }, { 0.78, 0.36, 0.12, 0.6, 0, 0.3 }, { 0.57, 0.14, 0.54, 0.2, -8, 0.3 }, { 0.26, 0.74, 0.32, 0.26, -15, 1 }, { 0.68, 0.68, 0.32, 0.26, -15, 1 } } } },
	sound = { { rgb(255, 255, 255), true, { { 0.22, 0.5, 0.28, 0.34, 0, 0.2 }, { 0.42, 0.5, 0.4, 0.4, 45, 0.15 }, { 0.72, 0.5, 0.1, 0.34, 0, 1 }, { 0.92, 0.5, 0.1, 0.62, 0, 1 } } } },
	arrow = { { rgb(255, 214, 40), true, { { 0.5, 0.36, 0.24, 0.62, 0, 0.3 }, { 0.34, 0.68, 0.54, 0.24, 45, 0.3 }, { 0.66, 0.68, 0.54, 0.24, -45, 0.3 } } } },
}
function Kit.icon(parent: Instance, name: string, px: number, props: any?): any
	local holder = Kit.frame(parent, { Name = "Icon", Size = UDim2.fromOffset(px, px), ZIndex = 2 })
	for k, v in props or {} do
		holder[k] = v
	end
	local z = 1
	for _, g in ICONS[name] do
		for pass = g[2] and 1 or 2, 2 do
			local grow = pass == 1 and math.max(3, px * 0.1) or 0
			for _, p in g[3] do
				local f = make("Frame", holder, {
					AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.new(p[3], grow, p[4], grow),
					Rotation = p[5], BackgroundColor3 = pass == 1 and Kit.Ink or g[1], ZIndex = z,
				})
				make("UICorner", f, { CornerRadius = UDim.new(p[6] / 2, 0) })
			end
			z += 1
		end
	end
	return holder
end

-- 720x360 design points, scaled to the safe area; returns a resize function
function Kit.stage(parent: Instance): (any, (Vector2) -> ())
	local root = Kit.frame(parent, { Name = "Root" })
	local scale = make("UIScale", root, {})
	return root, function(size: Vector2)
		local k = math.clamp(math.min(size.X / 720, size.Y / 360), 0.7, 1.2)
		scale.Scale = k
		root.Size = UDim2.fromOffset(size.X / k, size.Y / k)
	end
end

return Kit
