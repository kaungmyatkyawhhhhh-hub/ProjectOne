-- Pieces of the tower defense game's Hud.luau, copied on 24 Dec 2026 to read from. NOT a module that runs by itself.
-- Names that belong to that game (Art, Cfg, me, root, pop, purse ...) must become Myanmar City's own.

-- == Plate: outline, light rim, picture. "go" = the one button to press, "glass" = dark see-through
local function paint(o: any, color: Color3, look: string?)
	look = look or o:GetAttribute("Look") or ""
	o:SetAttribute("Look", look)
	local go, glass = look == "go", look == "glass"
	if glass then
		o.BackgroundColor3 = DEEP:Lerp(color, 0.12)
		o.Rim.Color = color:Lerp(WHITE, 0.42)
	else
		local under = Hud.Studs.skin(o, color, look)
		o.Rim.Color = if go then WHITE else under:Lerp(WHITE, 0.62)
	end
end

local function plate(o: any, color: Color3, look: string?)
	o.BorderSizePixel, o.BackgroundTransparency = 0, if look == "glass" then 0.22 else 0
	new("UIStroke", o, { Name = "Edge", Color = Color3.new(), Thickness = 2.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter, ZIndex = 1 })
	new("UIStroke", o, { Name = "Rim", Thickness = if look == "go" then 2.2 else 1.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter, BorderStrokePosition = Enum.BorderStrokePosition.Inner, ZIndex = 2 })
	paint(o, color, look or "")
end

-- == Button: grows under the cursor, sinks to 92 % when pressed, springs back, clicks
local function button(parent: Instance, color: Color3, size: UDim2, props: any, press: () -> (), look: string?): any
	local b = new("TextButton", parent, { AutoButtonColor = false, Text = "", Size = size, ZIndex = 3 })
	plate(b, color, look)
	for k, v in props do
		b[k] = v
	end
	local s = new("UIScale", b, { Name = "Squish" })
	b.MouseButton1Down:Connect(function()
		s.Scale = 0.92
	end)
	b.MouseEnter:Connect(function()
		Tween:Create(s, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = Hud.Studs.lift(b.Size.X.Offset) }):Play()
	end)
	b.MouseLeave:Connect(function()
		Tween:Create(s, TweenInfo.new(0.08), { Scale = 1 }):Play()
	end)
	b.Activated:Connect(function()
		Tween:Create(s, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		Art.sound("click", 0.35)
		press()
	end)
	return b
end

-- == A light runs over the main button every 3 seconds
local function shine(o: any) -- a light runs over it now and then: only for the thing to press
	if Gui.ReducedMotionEnabled then
		return
	end
	local f = new("Frame", o, { Name = "Shine", BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = U2(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 3 })
	new("UICorner", f, { CornerRadius = UDim.new(0, 2) })
	local g = new("UIGradient", f, { Rotation = 18, Offset = V2(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) })
	Tween:Create(g, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 3), { Offset = V2(1, 0) }):Play()
end

-- == Short message: springs in, fades
function Hud.toast(s: string, color: Color3?, stay: number?)
	toastId += 1
	local id = toastId
	toastText.Text, toastText.TextColor3 = s, color or WHITE
	toastText.TextTransparency, toastStroke.Transparency, toastStrip.BackgroundTransparency = 0, 0, 0
	toastStrip.Size = UDim2.new(0, toastText.TextBounds.X / root.UIScale.Scale + 170, 1, 0)
	toastScale.Scale = 0.9
	Tween:Create(toastScale, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(stay or 1.6, function()
		if id == toastId then
			Tween:Create(toastText, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			Tween:Create(toastStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
			Tween:Create(toastStrip, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		end
	end)
end

-- == Big band across the middle: opens from the centre, the words land on it
function Hud.banner(s: string, color: Color3)
	bannerId += 1
	local id = bannerId
	bannerText.Text, bannerText.TextColor3, banner.Visible, bannerScale.Scale = s, color, true, 1.5
	edges[0].BackgroundColor3, edges[1].BackgroundColor3 = color, color
	band.Size = UDim2.fromScale(0.2, 1)
	Tween:Create(band, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1, 1) }):Play()
	Tween:Create(bannerScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
	task.delay(1.4, function()
		if id == bannerId then
			Tween:Create(band, TweenInfo.new(0.12), { Size = UDim2.fromScale(0, 1) }):Play()
			task.wait(0.12)
			banner.Visible = banner.Visible and id ~= bannerId
		end
	end)
end

-- == Opening a window: springs from 88 %
local function window(w: number, h: number, title: string?, stay: boolean?): any -- stay = no X, you have to choose
	closeWindow()
	windowOpen, dim.Visible, dim.BackgroundTransparency = true, true, 0.5
	Hud.Plane.open()
	root.Visible = false -- the screen's own buttons lie in front of the plane: they step aside
	local f = new("Frame", pop, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = U2(w, h), BackgroundTransparency = 1 })
	Hud.Plane.Wide = math.min(1, (w + 32) / math.max(1, pop.Size.X.Offset))
	Hud.Plane.Tall = math.min(1.05, 0.04 + (h + 46) / math.max(1, pop.Size.Y.Offset))
	local s = new("UIScale", f, { Scale = 0.88 })
	Tween:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	if title then
		local rich = not stay and phase() == "Ready" and me:GetAttribute("Gold") ~= nil
		if rich then
			local l, row = price(f, "Gold", 22, { Position = UDim2.new(1, -204, 0, -7), Size = U2(150, 28) })
			row:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Right
			l.TextColor3 = rgb(255, 206, 70)
			purse = { label = l, shown = me:GetAttribute("Gold") }
			l.Text = comma(purse.shown)
		end
		text(f, title, 33, { Name = "Title", AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Left })
		if not stay then
			local c = button(f, RED, U2(56, 52), { Name = "X" }, closeWindow)
			text(c, "X", 32, { Size = UDim2.fromScale(1, 1) })
		end
		Hud.Studs.window(f, title)
		local k = pop.UIScale.Scale
		local aside = Hud.Studs.clear((pop.Size.Y.Offset * 0.52 - h / 2 - Hud.Studs.Up) * k, (pop.Size.X.Offset - w) / 2 * k, Gui.TopbarInset.Min.X, k)
		for _, name in if aside > 0 then { "Title", "Badge" } else {} do
			local o = f:FindFirstChild(name)
			if o then
				o.Position += U2(aside, 0)
			end
		end
		if aside > 60 then
			f.Title.TextSize = 26 -- the gold stands in the same bar
		end
	end
	current = f
	return f
end

-- == Coins jump from the button to the money, each with its own tick
local function fly(f: any, from: Vector2, to: Vector2) -- the gold jumps from the button to your gold
	for i = 1, if Gui.ReducedMotionEnabled then 0 else 7 do
		local c = icon(f, "Gold", 26, { AnchorPoint = V2(0.5, 0.5), Position = U2(from.X, from.Y), ZIndex = 9 })
		local out = from + V2(math.random(-46, 46), math.random(-40, 18))
		Tween:Create(c, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Position = U2(out.X, out.Y) }):Play()
		task.delay(0.16 + i * 0.03, function()
			Tween:Create(c, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = U2(to.X, to.Y), Size = U2(18, 18) }):Play()
			task.wait(0.28)
			c:Destroy()
			Art.sound("tick", 0.25, 1 + i * 0.06)
		end)
	end
end

-- == Money counts up (each frame)
		purse.shown = if math.abs(gold - purse.shown) < 4 then gold else purse.shown + (gold - purse.shown) * 0.25
		purse.label.Text = comma(math.floor(purse.shown + 0.5))

-- == Cards of a window come one after the other: card i waits 0.05 + 0.05 * i s, then 80 % to 100 % in 0.24 s (Back)
