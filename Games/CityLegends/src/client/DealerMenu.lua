--[[
	DealerMenu (client): the CAR DEALER, where players buy cars (24 Dec 2026: the kit's look, the twin of MY CARS, and much
	less on it; the first one is of 31 Oct). The Rider Auto counter, a display car's stand or the HUD's DEALER opens it:
	  * the camera goes to a dark photo studio built on this screen only, high above the city (client/CarStudio). The picked
	    car stands there, in the free middle of the picture; the camera circles it (drag to turn round it, scroll or pinch
	    to come closer). The dealership building itself isn't touched.
	  * the title bar: the NIGHT MARKET with the time to its next stock, your cash, the X
	  * left, the make's models. A model with several trims opens them (the bar over them goes back); a model with one is
	    picked at once. A card: name, class, price (or OWNED, IMPORT ONLY, LEVEL n)
	  * right, the picked car: name, class, the three numbers of MY CARS, the paint, TEST DRIVE (yours: SELL) and
	    BUY (yours: DRIVE)
	  * bottom: the makes, at the end the TRAILERS
	  * BUY asks first; the server checks money, level and ownership and charges once; then NEW CAR: everything goes away
	    but the car, with confetti and DRIVE IT NOW. TEST DRIVE is there for cars you don't own.
	  * cars cost money only, class X also needs player level 60 (CarStats.requiredLevel). A brand's level-50 cars take 5%
	    each off its prices (max 25%, the "BrandOff" attribute from CarLevels). Import-only cars come from crates.
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local NightRules = require(Shared:WaitForChild("NightRules"))
local S = require(Shared:WaitForChild("Strings"))
local TrailerBuilder = require(Shared:WaitForChild("TrailerBuilder"))
local CarCare = require(Shared:WaitForChild("CarCare"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))

local UI = require(script.Parent:WaitForChild("UI"))
local Windows = require(script.Parent:WaitForChild("Windows"))
local Pack = require(script.Parent:WaitForChild("PackKit")) :: any
local K = require(script.Parent:WaitForChild("MarketKit")) :: any
local CarSkin = require(script.Parent:WaitForChild("CarSkin"))
local CarStudio = require(script.Parent:WaitForChild("CarStudio"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local ShortCash = require(script.Parent:WaitForChild("ShortCash")) :: any
local CustomsClient = require(script.Parent:WaitForChild("CustomsClient"))
local TrailerClient = require(script.Parent:WaitForChild("TrailerClient"))
local CareClient = require(script.Parent:WaitForChild("CareClient"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local NightMarketUI = require(script.Parent:WaitForChild("NightMarketUI"))

local DealerMenu = {}

export type Result = { ok: boolean, message: string?, data: any? }
export type Callbacks = {
	buy: (string, number?) -> Result,
	drive: (string) -> (),
	testDrive: ((string) -> Result)?,
	close: (() -> ())?,
}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local kit = UI.kit
local new = kit.new
local text = Pack.text
local money = UI.formatCash

---------------------------------------------------------------------
-- the look (PackKit's; the sizes are the drawing's px: phones 390 high, PC 900)
---------------------------------------------------------------------
local ACCENT = "grey"
local INK, WHITE, GREEN = Pack.INK, Pack.WHITE, Pack.MONEY
local GREY = Color3.fromRGB(196, 201, 207)
local DIM = Color3.fromRGB(150, 155, 162) -- what can't be had now
local RED = K.RED
local ORANGE = Color3.fromRGB(255, 180, 96) -- (the crates' colour)
local LEFT, RIGHT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center

local STAGE = Vector3.new(0, 3000, 0) -- the showroom stage, high above the city (this screen only)
local PALETTE = Config.Customs.Palette

local open = false
local gui: ScreenGui? = nil
local stage: Folder? = nil
local conns: { RBXScriptConnection } = {}
local hiddenGuis: { [ScreenGui]: boolean } = {}
local savedWalk: { number }? = nil
local letGo: Windows.LetGo? = nil
local savedHold: { boolean }? = nil -- Driving's camera / car holds before the screen opened

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- k = screen px for one of the drawing's; w, h = the room; compact = a small screen (the camera stands a little further off)
type Layout = { compact: boolean, k: number, w: number, h: number }
local L: Layout = { compact = false, k = 1, w = 1600, h = 900 }
local function layoutFor(vp: Vector2): Layout
	local k = math.min(Pack.scaleNow(), vp.X / q(1240, 668))
	return { compact = vp.Y < 520 or vp.X < 1000, k = k, w = vp.X / k, h = vp.Y / k }
end

---------------------------------------------------------------------
-- roster helpers
---------------------------------------------------------------------
local function seriesOf(id: string): Cars.Series?
	local at = Cars.SeriesOf[id]
	return if at then at.series else nil
end

-- a line's cars on sale (2026-11-14: a line can hold a car still waiting for its model, Pending, next to one on
-- sale: the Ronin CP9A Champion is sold before the CP9A; the waiting one is never shown)
local function idsOf(series: Cars.Series): { string }
	local out = {}
	for _, id in series.Ids do
		if Cars.forSale(id) then
			table.insert(out, id)
		end
	end
	return out
end

local function modelName(series: Cars.Series): string
	local name = series.Name
	local brand = series.Brand or ""
	if string.sub(name, 1, #brand + 1) == brand .. " " then
		name = string.sub(name, #brand + 2)
	end
	return name
end

-- brands in roster order
local function brandList(): { string }
	local out, seen = {}, {}
	for _, s in Cars.Series do
		local b = s.Brand or s.Name
		if not seen[b] then
			seen[b] = true
			table.insert(out, b)
		end
	end
	return out
end

---------------------------------------------------------------------
-- state shared by the screen
---------------------------------------------------------------------
type State = {
	data: any,
	callbacks: Callbacks,
	owned: { [string]: boolean },
	brands: { string },
	brand: string,
	series: Cars.Series?, -- the open model (level 2 of the list), nil = the model list
	id: string, -- the selected trim
	colour: number?, -- a Palette index, or nil for the car's own colour
	busy: boolean,
}
local st: State? = nil
local car: Model? = nil
local carLen = 14
local yaw, pitch, dist = 2.5, 0.14, 30 -- (from the front)
local zoomK = 1
local arrivedAt = -9 -- when another car was picked: the camera comes a little closer
local refreshAll: () -> () = function() end

local function levelNow(): number
	local lvl = UI.getProgress()
	return lvl
end

local function needFor(id: string): number
	return CarStats.requiredLevel(id)
end

-- this player's brand discount on a car (CarLevels on the server: the "BrandOff" attribute), and
-- the price after it (the server works out the same)
local function brandOff(id: string): number
	local raw = player:GetAttribute("BrandOff")
	if type(raw) ~= "string" then
		return 0
	end
	local ok, t = pcall(function()
		return game:GetService("HttpService"):JSONDecode(raw)
	end)
	local at = Cars.SeriesOf[id]
	local brand = at and at.series.Brand
	return if ok and type(t) == "table" and brand then tonumber(t[brand]) or 0 else 0
end
local function priceOf(id: string): number
	return math.floor(Cars.get(id).Price * (1 - brandOff(id)) / 100 + 0.5) * 100
end

---------------------------------------------------------------------
-- the car on the stage
---------------------------------------------------------------------
local function lookFor(id: string, colour: number?): { [string]: any }
	local s = PALETTE[colour or 0]
	if s then
		return { paint = { s[2], s[3], s[4] } }
	end
	local spec = Cars.get(id)
	return { paint = { math.floor(spec.Color.R * 255), math.floor(spec.Color.G * 255), math.floor(spec.Color.B * 255) } }
end

local function showCar(id: string, colour: number?)
	if car then
		car:Destroy()
		car = nil
	end
	local spec = Cars.get(id)
	local ok, m = pcall(CarBuilder.build, spec, { anchored = true, interior = false })
	if not ok or not m then
		return
	end
	pcall(CarSkin.apply, m, true)
	local h = (m:GetAttribute("Height") :: number?) or 4
	carLen = (m:GetAttribute("Length") :: number?) or 14
	m:PivotTo(CFrame.new(STAGE + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, math.rad(20), 0))
	m.Parent = stage
	CarStudio.paint(lookFor(id, colour).paint)
	if colour then
		pcall(CustomsClient.paintCar, m, lookFor(id, colour))
	end
	car = m
	-- (31 Dec, owner: "some cars are big but in game, those cars are small": the camera stood further back for a long car, so
	-- all looked alike. One distance for every car now, FOV 40; only the longest saloons push it back a little)
	dist = math.max(31, (carLen * 1.3 + 6) * 1.14)
end

---------------------------------------------------------------------
-- thumbnails: a small 3D shot of a car (light bodies, made a few a frame)
---------------------------------------------------------------------
local thumbQueue: { { vp: ViewportFrame, id: string } } = {}
local thumbRunning = false
local function thumb(parent: Instance, id: string, props: { [string]: any })
	-- (24 Dec 2026) its studio photo: lighter than a 3D model of its own for every row. The 3D shot is for a car without one
	local photo = K.photo(id, nil, props)
	if photo then
		photo.Parent = parent
		return
	end
	local vp: ViewportFrame = new("ViewportFrame", {
		Name = "Thumb",
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 180),
		LightColor = Color3.fromRGB(255, 250, 240),
		LightDirection = Vector3.new(-0.5, -1, 0.4),
	})
	for k, v in props do
		(vp :: any)[k] = v
	end
	vp.Parent = parent
	table.insert(thumbQueue, { vp = vp, id = id })
	if not thumbRunning then
		thumbRunning = true
		task.spawn(function()
			while #thumbQueue > 0 do
				local job = table.remove(thumbQueue, 1) :: { vp: ViewportFrame, id: string }
				if job.vp.Parent then
					local m = K.carModel(job.id)
					if m then
						local h = (m:GetAttribute("Height") :: number?) or 4
						local len = (m:GetAttribute("Length") :: number?) or 14
						m.Parent = job.vp
						-- (the picture is twice as wide as high: the car fills about four fifths of it)
						local cam = Instance.new("Camera")
						cam.FieldOfView = 30
						cam.CFrame = CFrame.lookAt(Vector3.new(len * 0.87, len * 0.38, -len * 0.95), Vector3.new(0, h * 0.4, 0))
						cam.Parent = job.vp
						job.vp.CurrentCamera = cam
					end
				end
				task.wait()
			end
			thumbRunning = false
		end)
	end
end

---------------------------------------------------------------------
-- pieces
---------------------------------------------------------------------
-- outlined words that get smaller instead of being cut
local function words(parent: any, str: string, size: number, x: number, y: number, w: any, h: number, props: { [string]: any }?): any
	local t = text(str, size, size * (if size < 15 then 0.27 else 0.22), {
		TextXAlignment = LEFT,
		Position = UDim2.fromOffset(x, y),
		Size = if type(w) == "number" then UDim2.fromOffset(w, h) else UDim2.new(w.Scale, w.Offset, 0, h),
		ZIndex = 4,
	})
	for k, v in props or {} do
		t[k] = v
	end
	t.Parent = parent
	Pack.fit(t, t.TextSize)
	return t
end

-- a button of the kit: one line, or two (BUY over the price). set(look, words, small): look = "go" (the one to press) |
-- "dark" | "off" (not now)
type Btn = { b: any, set: (string, string, string?) -> () }
local function button(look: string, str: string, size: number, props: { [string]: any }, press: () -> ()): Btn
	local b, big = Pack.button("dark", str, size, props)
	Pack.fit(big, big.TextSize)
	local low = text("", size, size * 0.25, { Name = "Small", ZIndex = big.ZIndex, Parent = b })
	Pack.fit(low, low.TextSize)
	low.Position, low.Size = UDim2.new(0, 4, 0.48, 0), UDim2.new(1, -8, 0.38, 0)
	local function set(as: string, line: string, small: string?)
		Pack.paint(b, as)
		local ink = if as == "off" then Color3.fromRGB(204, 210, 220) else WHITE
		big.TextColor3, low.TextColor3 = ink, ink
		big.Text, low.Text = line, small or ""
		big.Position = UDim2.new(0, 4, if small then 0.1 else 0.07, 0)
		big.Size = UDim2.new(1, -8, if small then 0.38 else 0.8, 0)
	end
	set(look, str, nil)
	b.Activated:Connect(function()
		Audio.click()
		press()
	end)
	return { b = b, set = set }
end

-- a gamepad's selection
local function aim(b: any)
	if string.sub(UserInputService:GetLastInputType().Name, 1, 7) == "Gamepad" then
		GuiService.SelectedObject = b
	end
end
-- (it stays inside a question while one is up)
local function keepIn(over: any)
	over.SelectionGroup = true
	for _, side in { "Up", "Down", "Left", "Right" } do
		over["SelectionBehavior" .. side] = Enum.SelectionBehavior.Stop
	end
end

-- the picked one: filled with the window's colour, a bright line, a soft glow round it
local function pickedMark(parent: any): any
	local inset = math.ceil(Pack.K * 1.6)
	local f = new("Frame", { Name = "Picked", BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset), Visible = false, ZIndex = 2, Parent = parent }, {
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Pack.LOOK.blue[1], Pack.LOOK.blue[1]:Lerp(INK, 0.45)) }),
		new("UIStroke", { Color = Pack.PICKED, Thickness = Pack.K * 0.9, LineJoinMode = Enum.LineJoinMode.Miter }),
	})
	new("Frame", { Name = "Glow", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = f }, {
		new("UIStroke", { Color = Pack.PICKED, Transparency = 0.72, Thickness = Pack.K * 3, LineJoinMode = Enum.LineJoinMode.Round }),
	})
	return f
end

local function confetti(parent: Instance)
	local cols = { Pack.GOLD, WHITE, Pack.PICKED, GREEN, Pack.RED }
	for i = 1, 70 do
		local f = new("Frame", {
			BackgroundColor3 = cols[i % #cols + 1],
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(math.random(6, 11), math.random(10, 16)),
			Position = UDim2.new(math.random(), 0, -0.05, -math.random(0, 200)),
			Rotation = math.random(0, 360),
			ZIndex = 2,
			Parent = parent,
		})
		kit.tween(f, math.random(18, 32) / 10, { Position = UDim2.new(f.Position.X.Scale + (math.random() - 0.5) * 0.2, 0, 1.1, 0), Rotation = f.Rotation + math.random(-400, 400) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(3.4, function()
			f:Destroy()
		end)
	end
end

-- a part of the screen springs in from its side
local function springIn(f: GuiObject, dx: number, dy: number)
	if GuiService.ReducedMotionEnabled then
		return
	end
	local home = f.Position
	f.Position = home + UDim2.fromOffset(dx, dy)
	kit.tween(f, 0.3, { Position = home }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

---------------------------------------------------------------------
-- the screen
---------------------------------------------------------------------
local ROW_LOOK = { Pack.LOOK.grey[1], Pack.LOOK.grey[2], WHITE, 1 } -- (no rays: a row is too flat for them)
local ROW_LOCKED = { Color3.fromRGB(38, 41, 46), Color3.fromRGB(26, 28, 32), WHITE, 1 }

local function build(root: Frame)
	local s = st :: State
	local line = Pack.K -- the outline
	local m, gap = q(20, 8), q(16, 8)
	local barH, tabH = q(88, 53), q(62, 40)
	local top, bottom = barH + q(20, 9), tabH + q(36, 16)
	local sideW = q(400, math.clamp(math.floor(L.w * 0.285), 198, 244))
	local roomH = L.h - top - bottom
	Pack.ACCENT = ACCENT
	Pack.last = root -- (coins fly to the label "Cash" in it)

	-----------------------------------------------------------------
	-- the title bar: car, name, NIGHT MARKET, the cash, the X
	-----------------------------------------------------------------
	local head = new("Frame", { Name = "Head", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, barH), ZIndex = 6, Parent = root })
	Pack.paint(Pack.piece("bar", nil, { Name = "Bar", Position = UDim2.fromOffset(-200, 0), Size = UDim2.new(1, 400, 1, 0), Parent = head }), "bar", nil, ACCENT)
	local xW = barH
	local exitBtn = Pack.piece("x", nil, { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.new(0, xW - 4, 1, -4), ZIndex = 3, Parent = head }, "ImageButton")
	-- (Roblox's own buttons lie over the corner: the title starts to the right of them)
	local notch = if gui then math.max(0, (camera.ViewportSize.X - gui.AbsoluteSize.X) / 2) else 0
	local x = math.max(m, math.floor((Pack.freeLeft() - notch) / L.k + q(14, 5)))
	local ts = q(46, 25)
	Pack.icon("cars", ts * 1.12, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, x, 0.49, 0), ZIndex = 3, Parent = head })
	x += math.floor(ts * 1.42)
	local titleW = math.floor(ts * 6.5)
	local title = text("CAR DEALER", ts, ts * 0.23, { Name = "Title", TextXAlignment = LEFT, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, titleW, 1, -math.floor(line * 0.8)), ZIndex = 3, Parent = head })
	Pack.fitLine(title, function()
		return Pack.textSize(ts)
	end, 12)
	x += titleW + q(10, 2)
	local cashW = q(290, 118)
	local cash = text("", q(42, 21), q(9, 5), { Name = "Cash", TextColor3 = GREEN, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -xW - q(16, 7), 0, 0), Size = UDim2.new(0, cashW, 1, -math.floor(line * 0.8)), ZIndex = 3, Parent = head })
	-- (the money counts to its new number)
	local cashNow: number? = nil
	local cashRun = 0
	local function setCash(n: number)
		cashRun += 1
		local mine, from = cashRun, cashNow
		cashNow = n
		if not from or from == n or GuiService.ReducedMotionEnabled then
			cash.Text = money(n)
			return
		end
		task.spawn(function()
			local t0 = os.clock()
			while mine == cashRun and cash.Parent do
				local t = math.min(1, (os.clock() - t0) / 0.7)
				cash.Text = money(from + (n - from) * (1 - (1 - t) ^ 3))
				if t >= 1 then
					break
				end
				task.wait()
			end
		end)
	end

	local night: any = nil
	if NightRules.Enabled then
		local w = math.min(q(262, 134), math.floor(L.w - xW - q(16, 7) - cashW - q(12, 4) - x))
		local h = q(70, 45)
		night = Pack.button("dark", "", q(24, 13), { Name = "NightMarket", Position = UDim2.fromOffset(x, math.floor((barH - h) / 2) - q(3, 1)), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = head })
		local ix = q(58, 31)
		Pack.icon("bag", q(34, 19), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(15, 8), 0.47, 0), ZIndex = 4, Parent = night })
		words(night, S.get("nm.title"), q(23, 12.5), ix, q(9, 5), w - ix - q(12, 6), q(27, 17), { ZIndex = 5 })
		Pack.icon("clock", q(18, 11), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(ix - 1, q(48, 31)), ImageColor3 = GREY, ZIndex = 5, Parent = night })
		local left = words(night, "", q(21, 12), ix + q(24, 14), q(35, 22.5), w - ix - q(36, 20), q(26, 16), { ZIndex = 5, TextColor3 = GREY })
		task.spawn(function()
			while left.Parent do
				left.Text = NightMarketUI.timeLeft()
				task.wait(20)
			end
		end)
	end

	-----------------------------------------------------------------
	-- left: the make's models, or one model's trims
	-----------------------------------------------------------------
	local edge = math.ceil(line * 1.6) -- (room for the outlines and the glow, which a scrolling frame cuts off)
	local leftBox = new("Frame", { Name = "Left", BackgroundTransparency = 1, Position = UDim2.fromOffset(m - edge, top - edge), Size = UDim2.new(0, sideW + 2 * edge, 1, -top - bottom + 2 * edge), ZIndex = 2, Parent = root })
	local backH = q(64, 38)
	local back = Pack.button("dark", "", q(26, 14), { Name = "Back", Position = UDim2.fromOffset(edge, edge), Size = UDim2.fromOffset(sideW - q(14, 8), backH), Visible = false, ZIndex = 2, Parent = leftBox })
	Pack.icon("left", q(28, 15), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(14, 7), 0.47, 0), ZIndex = 3, Parent = back })
	local backName = words(back, "", q(28, 15.5), q(54, 28), 0, UDim.new(1, -q(170, 92)), math.floor(backH * 0.94))
	local backCount = words(back, "", q(21, 12), 0, 0, q(100, 54), math.floor(backH * 0.94), { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(14, 8), 0, 0), TextXAlignment = RIGHT, TextColor3 = GREY })
	local list = new("ScrollingFrame", {
		Name = "Cars",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = q(8, 4),
		ScrollBarImageColor3 = Pack.SCROLL,
		ZIndex = 2,
		Parent = leftBox,
	})

	-----------------------------------------------------------------
	-- right: the picked car
	-----------------------------------------------------------------
	local rightBox = new("Frame", { Name = "Right", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -m, 0, top), Size = UDim2.new(0, sideW, 1, -top - bottom), ZIndex = 2, Parent = root })
	local card = Pack.card(Pack.LOOK.grey, { Name = "Big", Size = UDim2.fromScale(1, 1), Parent = rightBox })
	local pad = q(22, 10)
	local inner = sideW - 2 * pad
	local btnH = q(88, 48)
	local y = q(16, 7)
	local nameText = words(card, "", q(38, 21), pad, y, inner, q(54, 30), { Name = "Name" })
	y += q(62, 35)
	local badge, setClass = Pack.classBadge(q(36, 19), { Position = UDim2.fromOffset(pad, y), ZIndex = 4, Parent = card })
	local noteX = pad + badge.Size.X.Offset + q(14, 8)
	local note = words(card, "", q(22, 12), noteX, y, sideW - pad - noteX, q(36, 19), { Name = "Note" })
	y += q(54, 27)
	local free = roomH - y - btnH - pad - q(20, 8) -- for the bars and the paint
	local sw, sgap = q(32, 34), 8
	local barStep = math.clamp((free - sw - q(14, 6)) / 3, q(44, 24), q(58, 30))
	local bars: { { value: any, fill: any } } = {}
	for i, name in { "TOP SPEED", UI.sprintName(), "HANDLING" } do
		local cell = new("Frame", { Name = "Stat", BackgroundTransparency = 1, Position = UDim2.fromOffset(pad, y + math.floor((i - 1) * barStep)), Size = UDim2.fromOffset(inner, math.floor(barStep)), ZIndex = 4, Parent = card })
		words(cell, name, q(21, 12), 0, 0, math.floor(inner * 0.56), q(28, 16), { TextColor3 = GREY })
		local value = words(cell, "", q(24, 13), math.floor(inner * 0.56), 0, math.floor(inner * 0.44), q(28, 16), { TextXAlignment = RIGHT })
		local _, fill = Pack.bar({ Accent = ACCENT, Position = UDim2.fromOffset(0, q(31, 16)), Size = UDim2.new(1, 0, 0, q(13, 6)), ZIndex = 4, Parent = cell })
		fill.ZIndex = 4
		bars[i] = { value = value, fill = fill }
	end
	y += math.floor(3 * barStep) + q(14, 6)

	-- the paint: every colour at once where there is room, else in rows that scroll sideways
	local cell = sw + sgap
	local n = #PALETTE + 1
	local cols = math.floor((inner + sgap) / cell)
	local rows = math.max(1, math.floor((roomH - btnH - pad - q(18, 7) - y + sgap) / cell))
	local all = cols * rows >= n
	if all then
		sgap = (inner - cols * sw) / (cols - 1)
	end
	local paint = new("ScrollingFrame", {
		Name = "Paint",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(pad - edge, y - edge),
		Size = UDim2.fromOffset(inner + 2 * edge, rows * cell - (cell - sw) + 2 * edge),
		CanvasSize = UDim2.fromOffset(if all then 0 else math.ceil(n / rows) * cell - sgap + 2 * edge, 0),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollingEnabled = not all,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		ZIndex = 4,
		Parent = card,
	})
	local swatches: { [number]: { b: any, mark: any } } = {}
	local function swatch(i: number, color: Color3, press: () -> ())
		local cx, cy = i % cols, i // cols
		if not all then
			cx, cy = i // rows, i % rows
		end
		local b = new("TextButton", { Name = "Colour" .. i, Text = "", AutoButtonColor = false, BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.fromOffset(edge + math.floor(cx * (sw + sgap)), edge + cy * cell), Size = UDim2.fromOffset(sw, sw), ZIndex = 4, Parent = paint }, {
			new("UIStroke", { Color = INK, Thickness = line * 0.8, LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		-- (the picked one: a bright line, a soft glow, a tick)
		local mark = new("Frame", { Name = "Picked", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 5, Parent = b }, {
			new("UIStroke", { Color = Pack.PICKED, Thickness = line * 0.8, LineJoinMode = Enum.LineJoinMode.Miter }),
		})
		new("Frame", { Name = "Glow", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = mark }, {
			new("UIStroke", { Color = Pack.PICKED, Transparency = 0.6, Thickness = line * 1.6, LineJoinMode = Enum.LineJoinMode.Round }),
		})
		Pack.icon("check", sw * 0.6, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = mark })
		b.Activated:Connect(function()
			Audio.click()
			press()
			-- (half out of sight: it comes in)
			local at, view, now = b.Position.X.Offset * L.k, paint.Size.X.Offset * L.k, paint.CanvasPosition.X
			local to = math.clamp(now, at + (sw + edge) * L.k - view, at - edge * L.k)
			if not all and to ~= now then
				if GuiService.ReducedMotionEnabled then
					paint.CanvasPosition = Vector2.new(to, 0)
				else
					kit.tween(paint, 0.2, { CanvasPosition = Vector2.new(to, 0) })
				end
			end
		end)
		swatches[i] = { b = b, mark = mark }
	end
	swatch(0, WHITE, function()
		-- (the factory look: the car rebuilt as it comes, livery and all)
		s.colour = nil
		showCar(s.id, nil)
		refreshAll()
	end)
	Pack.icon("star", sw * 0.56, { Name = "Factory", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5, Parent = swatches[0].b })
	for i, c in PALETTE do
		swatch(i, Color3.fromRGB(c[2], c[3], c[4]), function()
			s.colour = i
			refreshAll()
			if car then
				pcall(CustomsClient.paintCar, car, lookFor(s.id, i))
				CarStudio.paint(lookFor(s.id, i).paint)
			end
		end)
	end

	-- the foot: TEST DRIVE or SELL, and the one to press
	local smallW = math.floor(inner * 0.4)
	local function foot(name: string, look: string, str: string, size: number, right: boolean, w: number, press: () -> ()): Btn
		return button(look, str, size, { Name = name, AnchorPoint = Vector2.new(if right then 1 else 0, 1), Position = UDim2.new(if right then 1 else 0, if right then -pad else pad, 1, -pad), Size = UDim2.fromOffset(w, btnH), ZIndex = 4, Parent = card }, press)
	end
	local confirmSell: (string) -> ()
	local pressMain: () -> ()
	local pressTest: () -> ()
	local sellBtn = foot("Sell", "dark", "SELL", q(28, 15), false, smallW, function()
		confirmSell(s.id)
	end)
	local testBtn = foot("TestDrive", "dark", "TEST DRIVE", q(28, 15), false, smallW, function()
		pressTest()
	end)
	local mainBtn = foot("Main", "go", "BUY", q(34, 18.5), true, inner - smallW - gap, function()
		pressMain()
	end)
	Pack.shine(mainBtn.b)

	-----------------------------------------------------------------
	-- bottom: the makes, at the end the trailers
	-----------------------------------------------------------------
	local arrow = q(tabH + 12, 0) -- (a mouse has no finger to swipe with)
	local tabsBox = new("Frame", { Name = "Bottom", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -q(18, 7) + edge), Size = UDim2.new(1, 0, 0, tabH + 2 * edge), ZIndex = 3, Parent = root })
	local tabs = new("ScrollingFrame", {
		Name = "Makes",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(if arrow > 0 then m + arrow - edge else 0, 0),
		Size = UDim2.new(1, if arrow > 0 then -2 * (m + arrow - edge) else 0, 1, 0),
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		Parent = tabsBox,
	})
	local tabAt: { [string]: { b: any, x: number, w: number } } = {}
	local tabX = if arrow > 0 then edge else m
	local function tab(name: string, str: string, press: () -> ())
		local w = math.max(q(130, 76), math.floor(utf8.len(str) * q(16.4, 8.8) + q(46, 24)))
		local b, word = Pack.button("dark", str, q(25, 13.5), { Name = name, Position = UDim2.fromOffset(tabX, edge), Size = UDim2.fromOffset(w, tabH), ZIndex = 2, Parent = tabs })
		word.Position, word.Size = UDim2.fromOffset(q(12, 6), 0), UDim2.new(1, -q(24, 12), 0.94, 0)
		Pack.fit(word, word.TextSize)
		b.Activated:Connect(function()
			Audio.click()
			press()
		end)
		tabAt[name] = { b = b, x = tabX, w = w }
		tabX += w + gap
	end
	local function openSeries(ser: Cars.Series?)
		s.series = if ser and #idsOf(ser) > 1 then ser else nil
	end
	local function pickBrand(b: string)
		s.brand = b
		s.series = nil
		for _, ser in Cars.Series do
			if ser.Brand == b then
				s.id = idsOf(ser)[1]
				break
			end
		end
		s.colour = nil
		showCar(s.id, nil)
		arrivedAt = os.clock()
		refreshAll()
	end
	for _, b in s.brands do
		tab(b, Cars.upper(b), function()
			pickBrand(b)
		end)
	end
	-- (2026-11-07) trailers: not a brand, a tab of its own at the end of the row
	local buyTrailer: () -> ()
	tab("TrailersTile", "TRAILERS", function()
		buyTrailer()
	end)
	tabs.CanvasSize = UDim2.fromOffset(tabX - gap + (if arrow > 0 then edge else m), 0)
	local function stepBrand(d: number)
		local idx = table.find(s.brands, s.brand) or 1
		pickBrand(s.brands[(idx - 1 + d) % #s.brands + 1])
	end
	if arrow > 0 then
		for i, kind in { "left", "right" } do
			local b = Pack.button("dark", "", 10, { Name = kind, AnchorPoint = Vector2.new(i - 1, 0), Position = UDim2.new(i - 1, if i == 1 then m else -m, 0, edge), Size = UDim2.fromOffset(tabH, tabH), Parent = tabsBox })
			Pack.icon(kind, tabH * 0.5, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), ZIndex = 2, Parent = b })
			b.Activated:Connect(function()
				Audio.click()
				stepBrand(if i == 1 then -1 else 1)
			end)
		end
	end

	-- messages: over the makes, under the car
	local toast = Pack.piece("tile", nil, { Name = "Message", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -bottom + q(4, 2)), Size = UDim2.fromOffset(q(400, 200), q(60, 34)), Visible = false, ZIndex = 110, Parent = root })
	local toastRoom = q(1100, 560)
	local toastText = text("", q(26, 14), q(6, 3.6), { TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, toastRoom, 0.94, 0), ZIndex = 111, Parent = toast })
	-- (the plate as wide as its words; AutomaticSize under the screen's UIScale came out too wide)
	local function toastWide()
		toast.Size = UDim2.fromOffset(toastText.TextBounds.X / math.max(toastText.AbsoluteSize.X, 1) * toastRoom + q(56, 28), q(60, 34))
	end
	toastText:GetPropertyChangedSignal("TextBounds"):Connect(toastWide) -- (Burmese is set a moment later)
	local toastId = 0
	local function say(str: string, color: Color3?)
		if color == RED then
			Audio.ui("Error")
		end
		toastId += 1
		local mine = toastId
		toastText.Text = str
		toastText.TextColor3 = color or WHITE
		toast.Visible = true
		toastWide()
		Pack.hop(toast)
		task.delay(3, function()
			if toastId == mine then
				toast.Visible = false
			end
		end)
	end

	springIn(head, 0, -barH)
	springIn(leftBox, -sideW, 0)
	springIn(rightBox, sideW, 0)
	springIn(tabsBox, 0, tabH + 20)

	-----------------------------------------------------------------
	-- the cards of the list
	-----------------------------------------------------------------
	local rowH, rowGap = q(112, 62), q(12, 6)
	local rowW = sideW - q(14, 8)
	local rowsNow: { { mark: any, y: number, on: () -> boolean } } = {}
	local function pick(id: string)
		if s.id ~= id then
			s.id = id
			showCar(id, s.colour)
			arrivedAt = os.clock()
			Audio.engineStart()
		end
		refreshAll()
	end
	-- id = the car on it; ser = a model with several trims (it opens them)
	local function row(name: string, id: string, ser: Cars.Series?, press: () -> (), on: () -> boolean)
		local y0 = edge + #rowsNow * (rowH + rowGap)
		local owned = not ser and s.owned[id] == true
		local locked = not ser and not owned and not Cars.isImport(id) and levelNow() < needFor(id)
		local r = Pack.card(if locked then ROW_LOCKED else ROW_LOOK, { Name = id, Position = UDim2.fromOffset(edge, y0), Size = UDim2.fromOffset(rowW, rowH), ZIndex = 2, Parent = list }, "TextButton")
		local mark = pickedMark(r)
		local px = q(20, 11)
		local bh = q(32, 17)
		local _, setBadge = Pack.classBadge(bh, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(14, 7), 0, q(13, 7)), ZIndex = 4, Parent = r })
		local letter, color, pi = CarStats.classOf(id)
		setBadge(letter, pi, color)
		local tw, th = q(140, 76), q(66, 36)
		thumb(r, id, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -q(6, 3), 1, -q(7, 3)), Size = UDim2.fromOffset(tw, th), ZIndex = 3 })
		words(r, name, q(28, 15), px, if ser then q(8, 4) else q(14, 7), rowW - px - math.floor(bh * 2.75) - q(26, 13), q(36, 20), { Name = "Name", TextColor3 = if locked then DIM else WHITE })
		-- the price, or why there is none
		local from: number? = nil
		for _, sid in if ser then idsOf(ser) else { id } do
			if not Cars.isImport(sid) then
				from = math.min(from or math.huge, priceOf(sid))
			end
		end
		local py = if ser then q(42, 24) else q(60, 34)
		local kind: string? = if owned then "check" elseif not from then "crate" elseif locked then "lock" else nil
		local str = if owned then "OWNED" elseif not from then "IMPORT ONLY" elseif locked then "LEVEL " .. needFor(id) elseif ser then "from " .. money(from) else money(from)
		local ink = if owned then WHITE elseif not from then ORANGE elseif locked then DIM else GREEN
		local tx = px
		if kind then
			Pack.icon(kind, q(24, 13), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(px - 1, py + q(16, 9)), ImageColor3 = ink, ZIndex = 4, Parent = r })
			tx += q(32, 17)
		end
		words(r, str, q(24, if kind then 12 else 13.5), tx, py, rowW - tx - tw - q(8, 2), q(32, 18), { Name = "Price", TextColor3 = ink })
		if ser then
			local ty = q(74, 42)
			Pack.icon("right", q(18, 10), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(px - 1, ty + q(13, 7)), ImageColor3 = GREY, ZIndex = 4, Parent = r })
			words(r, #idsOf(ser) .. " TRIMS", q(20, 11.5), px + q(24, 13), ty, rowW - px - q(24, 13) - tw - q(8, 2), q(26, 15), { Name = "Trims", TextColor3 = GREY })
		end
		r.Activated:Connect(function()
			Audio.click()
			press()
		end)
		table.insert(rowsNow, { mark = mark, y = y0, on = on })
	end

	local function fillList()
		list:ClearAllChildren()
		table.clear(rowsNow)
		table.clear(thumbQueue)
		Pack.fresh() -- (the cards come in one after the other)
		local ser = s.series
		if ser then
			backName.Text = modelName(ser)
			backCount.Text = #idsOf(ser) .. " TRIMS"
			for _, id in idsOf(ser) do
				row(Cars.trimLabel(id), id, nil, function()
					pick(id)
				end, function()
					return s.id == id
				end)
			end
		else
			for _, line2 in Cars.Series do
				if line2.Brand ~= s.brand then
					continue
				end
				local ids = idsOf(line2)
				row(modelName(line2), ids[1], if #ids > 1 then line2 else nil, function()
					openSeries(line2)
					if seriesOf(s.id) ~= line2 then
						pick(ids[1])
					else
						refreshAll()
					end
				end, function()
					return seriesOf(s.id) == line2
				end)
			end
		end
		back.Visible = ser ~= nil
		local down = if ser then backH + rowGap else 0
		list.Position = UDim2.fromOffset(0, down)
		list.Size = UDim2.new(1, 0, 1, -down)
		list.CanvasSize = UDim2.fromOffset(0, 2 * edge + #rowsNow * (rowH + rowGap) - rowGap)
		list.CanvasPosition = Vector2.zero
	end
	back.Activated:Connect(function()
		Audio.click()
		s.series = nil
		refreshAll()
	end)

	-----------------------------------------------------------------
	-- everything that follows the selection
	-----------------------------------------------------------------
	local lastList, lastId, lastBrand = "", "", ""
	refreshAll = function()
		local id = s.id
		local spec = Cars.get(id)
		local owned = s.owned[id] == true
		local need = needFor(id)
		local locked = not owned and levelNow() < need
		setCash(s.data.Cash or 0)

		-- the card
		local other = id ~= lastId
		lastId = id
		nameText.Text = Cars.upper(spec.Name)
		local letter, color, pi = CarStats.classOf(id)
		setClass(letter, pi, color)
		local rare = K.RARITY[spec.Rarity or "Common"] or K.RARITY.Common
		local look = K.look(rare[1])
		card.Bg:FindFirstChildOfClass("UIGradient").Color = ColorSequence.new(look[1], look[2])
		card.Bg.Line.BackgroundColor3, card.Bg.Lit.BackgroundColor3 = look[3], look[3]
		if other then
			Pack.hop(nameText, 0.9)
		end
		-- (beside the class: the brand's discount, or what the car can tow)
		local off, tows = brandOff(id), CarStats.towKg(id)
		if off > 0 and not owned and not Cars.isImport(id) then
			note.Text, note.TextColor3 = string.format("-%d%% BRAND BONUS", math.floor(off * 100 + 0.5)), GREEN
		else
			note.Text, note.TextColor3 = if tows > 0 then "TOWS " .. string.format("%d,%03d", tows // 1000, tows % 1000) .. " KG" else "", GREY
		end
		for i, b in
			{
				{ UI.speedText(spec.TopSpeed), UI.speedShare(spec.TopSpeed) },
				{ UI.sprintText(spec.ZeroToSixty), UI.sprintShare(spec.ZeroToSixty) },
				{ tostring(math.floor(spec.Handling * 100 + 0.5)), spec.Handling },
			} :: { { any } }
		do
			bars[i].value.Text = b[1]
			Pack.fill(bars[i].fill, math.clamp(b[2], 0.05, 1))
		end
		for i, w in swatches do
			w.mark.Visible = (s.colour or 0) == i
		end
		swatches[0].b.BackgroundColor3 = spec.Color
		swatches[0].b.Factory.Visible = s.colour ~= nil

		-- the buttons
		sellBtn.b.Visible = owned
		testBtn.b.Visible = s.callbacks.testDrive ~= nil and not owned
		mainBtn.b.Size = UDim2.fromOffset(if owned or testBtn.b.Visible then inner - smallW - gap else inner, btnH)
		local ready = true
		if owned then
			mainBtn.set("go", "DRIVE")
		elseif Cars.isImport(id) then
			-- (owner, 19 Nov 2026) an Import-only car: crates only, never for cash here (BuyCar refuses it too)
			ready = false
			mainBtn.set("off", "FROM CRATES")
		elseif locked then
			ready = false
			mainBtn.set("off", "LEVEL " .. need, money(priceOf(id)))
		else
			ready = (s.data.Cash or 0) >= priceOf(id)
			mainBtn.set(if ready then "go" else "off", "BUY", money(priceOf(id)))
		end
		local light = mainBtn.b:FindFirstChild("Shine")
		if light then
			light.Visible = ready
		end

		-- the makes (the picked one in the middle of the row)
		if s.brand ~= lastBrand then
			for name, t in tabAt do
				if name == s.brand or name == lastBrand then
					Pack.paint(t.b, if name == s.brand then "pick" else "dark", nil, ACCENT)
				end
			end
			local t = tabAt[s.brand]
			if t then
				-- (the canvas counts screen px)
				local view = L.w - (if arrow > 0 then 2 * (m + arrow - edge) else 0)
				local to = Vector2.new(math.clamp(t.x + t.w / 2 - view / 2, 0, math.max(0, tabs.CanvasSize.X.Offset - view)) * L.k, 0)
				if lastBrand == "" or GuiService.ReducedMotionEnabled then
					tabs.CanvasPosition = to
				else
					kit.tween(tabs, 0.35, { CanvasPosition = to }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				end
			end
			lastBrand = s.brand
		end

		-- the list (built again only when what it shows changes)
		local ownedN = 0
		for _ in s.owned do
			ownedN += 1
		end
		local key = s.brand .. "|" .. (if s.series then s.series.Name else "-") .. "|" .. levelNow() .. "|" .. ownedN .. "|" .. tostring(player:GetAttribute("BrandOff"))
		local fresh = key ~= lastList
		if fresh then
			lastList = key
			fillList()
		end
		for _, r in rowsNow do
			r.mark.Visible = r.on()
			if r.mark.Visible and fresh and not GuiService.SelectedObject then
				aim(r.mark.Parent)
			end
			-- (a step with the keys, or a list that has just come: the picked one stays in sight)
			if r.mark.Visible and (fresh or other) then
				local view = roomH + 2 * edge - (if s.series then backH + rowGap else 0)
				local at = list.CanvasPosition.Y / L.k
				local low, high = r.y + rowH + edge - view, r.y - edge
				if at < low or at > high then
					list.CanvasPosition = Vector2.new(0, math.max(0, if at < low then low else high) * L.k)
				end
			end
		end
	end

	local function stepTrim(d: number)
		local ser = seriesOf(s.id)
		if not ser then
			return
		end
		local ids = idsOf(ser)
		local tid = ids[(table.find(ids, s.id) or 1) + d]
		if tid then
			openSeries(ser)
			pick(tid)
		end
	end

	-----------------------------------------------------------------
	-- questions: a card over the dark screen
	-----------------------------------------------------------------
	local asking: (() -> ())? = nil -- what takes the open question (or NEW CAR) away
	local function ask(kicker: string, name: string, h: number): (() -> (), any)
		local over = new("Frame", { Name = "Question", BackgroundColor3 = INK, BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = true, Position = UDim2.fromOffset(-200, 0), Size = UDim2.new(1, 400, 1, 0), ZIndex = 90, Parent = root })
		keepIn(over)
		local function away()
			asking = nil
			over:Destroy()
			aim(mainBtn.b)
		end
		asking = away
		local w = q(720, 380)
		local c = Pack.card(ROW_LOCKED, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(w, h), ZIndex = 2, Parent = over })
		Pack.hop(c, 0.8)
		local p = q(28, 14)
		words(c, kicker, q(24, 13), p, q(18, 9), w - 2 * p, q(32, 18), { TextXAlignment = CENTER, TextColor3 = GREY })
		words(c, name, q(42, 24), p, q(52, 28), w - 2 * p, q(58, 32), { Name = "Name", TextXAlignment = CENTER })
		return away, c
	end
	-- the two buttons at a question's foot
	local function answers(away: () -> (), c: any, no: string, yes: string?, small: string?, press: ((Btn) -> ())?): Btn?
		local p, h = q(28, 14), q(84, 46)
		local w = (c.Size.X.Offset - 2 * p - gap) / 2
		button("dark", no, q(28, 15.5), { Name = "No", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, p, 1, -p), Size = UDim2.fromOffset(if yes then w else c.Size.X.Offset - 2 * p, h), ZIndex = 4, Parent = c }, away)
		if not yes or not press then
			aim(c.No)
			return nil
		end
		local b: Btn
		b = button("go", yes, q(34, 18.5), { Name = "Yes", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -p, 1, -p), Size = UDim2.fromOffset(w, h), ZIndex = 4, Parent = c }, function()
			press(b)
		end)
		b.set("go", yes, small)
		aim(b.b)
		return b
	end

	-- NEW CAR: everything goes away but the car, its name and the two buttons
	local function celebrate(id: string)
		for _, f in { leftBox, rightBox, tabsBox } do
			f.Visible = false
		end
		local over = new("Frame", { Name = "NewCar", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = root })
		keepIn(over)
		local function keep()
			asking = nil
			over:Destroy()
			aim(mainBtn.b)
			for _, f in { leftBox, rightBox, tabsBox } do
				f.Visible = true
			end
		end
		asking = keep
		confetti(over)
		Audio.ui("LevelUp") -- (26 Nov: a new car is a big moment: the level-up stinger, the music steps back)
		local w = math.min(q(1100, 560), L.w - 2 * m)
		local nw = words(over, "NEW CAR", q(38, 20), 0, 0, w, q(50, 26), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, top), TextXAlignment = CENTER, TextColor3 = GREY })
		local name = words(over, Cars.upper(Cars.get(id).Name), q(76, 38), 0, 0, w, q(96, 48), { Name = "Name", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, top + q(48, 24)), TextXAlignment = CENTER })
		Pack.hop(nw, 0.6)
		Pack.hop(name, 0.6, 0.12)
		Pack.fly(cash, name)
		-- (a moment before these work: the clicks that bought the car mustn't close this too)
		local readyAt = os.clock() + 0.8
		local bw, bh = q(340, 190), q(92, 50)
		button("dark", "KEEP LOOKING", q(30, 16), { Name = "Keep", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(0.5, -gap / 2, 1, -q(40, 16)), Size = UDim2.fromOffset(bw, bh), ZIndex = 4, Parent = over }, function()
			if os.clock() >= readyAt then
				keep()
			end
		end)
		local go = button("go", "DRIVE IT NOW", q(34, 18.5), { Name = "DriveNow", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.5, gap / 2, 1, -q(40, 16)), Size = UDim2.fromOffset(bw, bh), ZIndex = 4, Parent = over }, function()
			if os.clock() < readyAt then
				return
			end
			local cb = s.callbacks
			DealerMenu.close()
			cb.drive(id)
		end)
		Pack.shine(go.b)
		aim(go.b)
	end

	-- (2026-11-07) the trailer: a card with a picture of it; it goes in the garage list
	buyTrailer = function()
		local T = Config.Towing.Trailer
		local away, c = ask("TRAILERS", T.Name, q(560, 286))
		local w = c.Size.X.Offset
		local vy, vh = q(112, 60), q(270, 128)
		local vp: ViewportFrame = new("ViewportFrame", { BackgroundTransparency = 1, Ambient = Color3.fromRGB(170, 172, 178), LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -2, -0.6), Position = UDim2.fromOffset(q(30, 16), vy), Size = UDim2.fromOffset(w - q(60, 32), vh), ZIndex = 3, Parent = c })
		local world = Instance.new("WorldModel")
		world.Parent = vp
		local model = TrailerBuilder.build()
		model.Parent = world
		local cam = Instance.new("Camera")
		cam.FieldOfView = 26
		cam.CFrame = CFrame.lookAt(Vector3.new(-32, 16, 34), Vector3.new(0, 1.6, -7))
		cam.Parent = vp
		vp.CurrentCamera = cam
		local have = TrailerClient.owned == true
		words(c, "Weighs " .. T.Kg .. " kg. Only cars tagged TOWS can pull it. Take it out from CARS.", q(21, 12), q(28, 14), vy + vh + q(4, 2), w - q(56, 28), q(54, 30), { TextXAlignment = CENTER, TextColor3 = GREY })
		if have then
			words(c, "IN YOUR GARAGE", q(26, 14), q(28, 14), vy, w - q(56, 28), q(34, 19), { TextXAlignment = CENTER })
		end
		answers(away, c, if have then "CLOSE" else "CANCEL", if have then nil else "BUY", money(T.Price), function(yes: Btn)
			if s.busy then
				return
			end
			if (s.data.Cash or 0) < T.Price then
				say("Not enough cash: " .. money(T.Price - (s.data.Cash or 0)) .. " more", RED)
				ReplicatedStorage.Remotes.TrackPush:FireServer("short", "Trailer", T.Id, T.Price)
				return
			end
			s.busy = true
			yes.set("off", "...")
			TrailerClient.call("buy", nil, function(res: any)
				s.busy = false
				if st ~= s then
					return
				end
				away()
				if res and res.ok then
					s.data.Cash = (s.data.Cash or 0) - T.Price
					refreshAll()
					say(T.Name .. " is yours: CARS > TRAILER", GREEN)
				else
					say((res and res.message) or "Couldn't buy it", RED)
				end
			end)
		end)
	end

	-- (2026-11-07) Price · Mileage · Condition → worth, and what Rider Auto pays
	confirmSell = function(id: string)
		local away, c = ask("SELL THIS CAR", Cars.get(id).Name, q(360, 186))
		local w = c.Size.X.Offset - q(56, 28)
		local sum = words(c, "...", q(22, 12), q(28, 14), q(116, 62), w, q(62, 32), { TextXAlignment = CENTER, TextColor3 = GREY })
		local offer = words(c, "", q(30, 16.5), q(28, 14), q(184, 96), w, q(40, 22), { TextXAlignment = CENTER, TextColor3 = GREEN })
		local pays = 0
		CareClient.info(id, function(r: any)
			if r and r.ok and sum.Parent then
				sum.Text = r.breakdown
				pays = r.sell
				offer.TextColor3 = if r.noSell then RED else GREEN
				offer.Text = if r.noSell then S.get("crate.noSell") elseif r.fromCrate then S.get("crate.sellBack", money(pays)) else "Rider Auto pays " .. money(pays)
			end
		end)
		answers(away, c, "CANCEL", "SELL", nil, function(yes: Btn)
			if s.busy or pays <= 0 then
				return
			end
			s.busy = true
			yes.set("off", "...")
			CareClient.sell(id, function(res: any)
				s.busy = false
				if st ~= s then
					return
				end
				away()
				if res and res.ok then
					if res.data then
						s.data = res.data
					end
					s.owned[id] = nil
					refreshAll()
					say("Sold for " .. money(res.paid), GREEN)
				else
					say((res and res.message) or "Couldn't sell it", RED)
				end
			end)
		end)
	end

	local function confirmBuy(id: string)
		local spec = Cars.get(id)
		local kind = spec.PriceSource
		local used = kind == "used" or kind == "collector"
		local away, c = ask("CONFIRM PURCHASE", spec.Name, if used then q(330, 178) else q(296, 160))
		-- the colour it comes in; a used car: its miles
		local at = PALETTE[s.colour or 0]
		local line2 = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, q(116, 63)), Size = UDim2.new(1, 0, 0, q(34, 20)), ZIndex = 4, Parent = c }, {
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, q(14, 8)), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		new("Frame", { BackgroundColor3 = if at then Color3.fromRGB(at[2], at[3], at[4]) else spec.Color, BorderSizePixel = 0, Size = UDim2.fromOffset(q(28, 16), q(28, 16)), LayoutOrder = 1, Parent = line2 }, {
			new("UIStroke", { Color = INK, Thickness = line * 0.7, LineJoinMode = Enum.LineJoinMode.Miter }),
		})
		text(if at then at[1] else "Factory colour", q(25, 14), q(6, 3.6), { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), LayoutOrder = 2, Parent = line2 })
		if used then
			words(c, (if kind == "used" then "Used car" else "Collector car") .. "  ·  " .. CarCare.milesText(CarCare.dealerMiles(id)), q(22, 12.5), q(28, 14), q(156, 86), c.Size.X.Offset - q(56, 28), q(30, 18), { TextXAlignment = CENTER, TextColor3 = GREY })
		end
		answers(away, c, "CANCEL", "BUY", money(priceOf(id)), function(yes: Btn)
			-- one purchase per click (the server also refuses a second one while it charges)
			if s.busy then
				return
			end
			s.busy = true
			yes.set("off", "...")
			local res = s.callbacks.buy(id, s.colour)
			s.busy = false
			if st ~= s then
				return -- (closed while the server answered: the car is in MY CARS)
			end
			away()
			if res and res.ok then
				if res.data then
					s.data = res.data
					for _, oid in res.data.Owned or {} do
						s.owned[oid] = true
					end
				end
				s.owned[id] = true
				refreshAll()
				celebrate(id)
			else
				say((res and res.message) or "Couldn't buy it", RED)
			end
		end)
	end

	pressMain = function()
		local id = s.id
		if s.owned[id] then
			local cb = s.callbacks
			DealerMenu.close()
			cb.drive(id)
			return
		end
		if Cars.isImport(id) then
			say("Import only: from crates", ORANGE)
			return
		end
		local need = needFor(id)
		if levelNow() < need then
			say("Class X: reach level " .. need .. " to buy this one", WHITE)
			return
		end
		if (s.data.Cash or 0) < priceOf(id) then
			if not ShortCash.ask({ kind = "Car", item = id, name = Cars.get(id).Name, price = priceOf(id), car = id, leave = DealerMenu.close }) then
				say("Not enough cash: " .. money(priceOf(id) - (s.data.Cash or 0)) .. " more", RED)
			end
			return
		end
		confirmBuy(id)
	end
	pressTest = function()
		local fn = s.callbacks.testDrive
		if not fn then
			return
		end
		local res = fn(s.id)
		if res and res.ok then
			DealerMenu.close()
		elseif st == s then
			say((res and res.message) or "No test drive right now", RED)
		end
	end
	exitBtn.Activated:Connect(function()
		Audio.click()
		DealerMenu.close()
	end)
	if night then
		night.Activated:Connect(function()
			if s.busy then
				return
			end
			Audio.click()
			s.busy = true
			local ok = NightMarketUI.open(gui, function(): boolean
				return open and st == s
			end, function(res: any)
				-- (bought there: this screen knows it when it comes back)
				if res.data then
					s.data = res.data
				end
				if res.slot == "car" then
					s.owned[res.id] = true
				end
				if open and st == s then
					refreshAll()
				end
			end, DealerMenu.close)
			s.busy = false
			if not ok then
				say(S.get("common.noServerShort"), RED)
			end
		end)
	end

	-- keyboard: arrows step trims (left / right) and scroll the list (up / down); Q / E step brands;
	-- Esc leaves
	table.insert(conns, UserInputService.InputBegan:Connect(function(input, processed)
		if UI.overlayOpen then
			return -- (the Night Market lies over this)
		end
		local k = input.KeyCode
		-- (Esc reaches us marked as used by Roblox's own menu: leave either way. Not Backspace: the
		-- driving keys would see it too once the screen is shut, and put the car back on the road)
		if k == Enum.KeyCode.Escape then
			DealerMenu.close()
			return
		elseif k == Enum.KeyCode.ButtonB and not s.busy then
			-- (a gamepad's way back: first the question, then the screen)
			if asking then
				asking()
			else
				DealerMenu.close()
			end
			return
		end
		if processed or asking then
			return
		end
		if k == Enum.KeyCode.Left then
			stepTrim(-1)
		elseif k == Enum.KeyCode.Right then
			stepTrim(1)
		elseif k == Enum.KeyCode.Q then
			stepBrand(-1)
		elseif k == Enum.KeyCode.E then
			stepBrand(1)
		elseif k == Enum.KeyCode.Up then
			list.CanvasPosition = Vector2.new(0, math.max(0, list.CanvasPosition.Y - 90))
		elseif k == Enum.KeyCode.Down then
			list.CanvasPosition = Vector2.new(0, list.CanvasPosition.Y + 90)
		end
	end))
end

---------------------------------------------------------------------
-- open / close
---------------------------------------------------------------------
function DealerMenu.isOpen(): boolean
	return open
end

function DealerMenu.close()
	if not open then
		return
	end
	open = false
	if letGo then
		letGo()
		letGo = nil
	end
	pcall(function()
		RunService:UnbindFromRenderStep("DealerCamera")
	end)
	if savedHold then
		Driving.cameraHold = savedHold[1]
		Driving.menuHold = savedHold[2]
		savedHold = nil
	end
	local cb = st and st.callbacks
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	table.clear(thumbQueue)
	if gui then
		gui:Destroy()
		gui = nil
	end
	if car then
		car:Destroy()
		car = nil
	end
	stage = nil
	CarStudio.close()
	for g, was in hiddenGuis do
		if g.Parent then
			g.Enabled = was
		end
	end
	table.clear(hiddenGuis)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
	end)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if hum and savedWalk then
		hum.WalkSpeed = savedWalk[1]
		hum.JumpPower = savedWalk[2]
	end
	savedWalk = nil
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
	st = nil
	if cb and cb.close then
		cb.close()
	end
end

-- (1 Jan 2027) the server's own list, a moment after the screen opened with ours
function DealerMenu.fresh(data: any)
	local s = st
	if not (open and s) or s.busy then
		return
	end
	s.data = data
	table.clear(s.owned)
	for _, id in data.Owned or {} do
		s.owned[id] = true
	end
	refreshAll()
end

function DealerMenu.open(data: any, callbacks: Callbacks, focus: string?)
	if open then
		DealerMenu.close()
	end
	Audio.ui("Open")
	open = true
	letGo = Windows.hold("dealer")
	local owned: { [string]: boolean } = {}
	for _, id in data.Owned or {} do
		owned[id] = true
	end
	local first = if focus and Cars.ById[focus] then focus else (data.Selected or Cars.StarterId)
	if not Cars.forSale(first) then
		first = Cars.StarterId -- (a retired car isn't in the dealer)
	end
	local ser = seriesOf(first)
	st = {
		data = data,
		callbacks = callbacks,
		owned = owned,
		brands = brandList(),
		brand = (ser and ser.Brand) or "",
		series = if ser and #idsOf(ser) > 1 then ser else nil,
		id = first,
		colour = nil,
		busy = false,
	}

	-- other screens away, the player held still
	for _, g in player.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "DealerMenu" then
			hiddenGuis[g] = true
			g.Enabled = false
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if hum then
		savedWalk = { hum.WalkSpeed, hum.JumpPower }
		hum.WalkSpeed = 0
		hum.JumpPower = 0
	end

	-- (the driving camera lets go of the shot, and a car you sit in stays braked)
	savedHold = { Driving.cameraHold, Driving.menuHold }
	Driving.cameraHold = true
	Driving.menuHold = true
	yaw, pitch = 2.5, 0.14
	stage = CarStudio.open(STAGE)
	showCar(first, nil)

	local g = Instance.new("ScreenGui")
	g.Name = "DealerMenu"
	g.ResetOnSpawn = false
	g.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- (never under a notch)
	g.ClipToDeviceSafeArea = false -- (the title bar runs on beside a notch)
	g.DisplayOrder = 40
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = player.PlayerGui
	gui = g
	-- drawn in the kit's px (phones 390 high, PC 900), scaled to the screen
	-- (Studio test hook for Claude's screenshots: workspace attribute PreviewPhone draws the screen
	-- in a 667 x 375 box, the size of a small phone held sideways)
	local function viewport(): Vector2
		if RunService:IsStudio() and workspace:GetAttribute("PreviewPhone") then
			return Vector2.new(667, 375)
		end
		local v = if g.AbsoluteSize.X > 100 then g.AbsoluteSize else camera.ViewportSize
		return Vector2.new(v.X, v.Y)
	end
	L = layoutFor(viewport())
	local root: Frame = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = g })
	local scale = new("UIScale", { Parent = root })
	local function fit()
		local vp = viewport()
		local k = layoutFor(vp).k
		scale.Scale = k
		root.Size = UDim2.fromOffset(vp.X / k, vp.Y / k)
	end
	fit()
	table.insert(conns, g:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	-- a soft dark edge round the screen (the car stays bright in the middle)
	for _, side in { { 0, 0 }, { 0, 1 } } do
		new("Frame", {
			BackgroundColor3 = INK,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, side[2]),
			Position = UDim2.new(0, -200, side[2], 0),
			Size = UDim2.new(1, 400, 0.22, 0),
			Parent = root,
		}, {
			new("UIGradient", { Rotation = if side[2] == 0 then 90 else -90, Transparency = NumberSequence.new(0.35, 1) }),
		})
	end
	build(root)
	refreshAll()
	table.insert(conns, UI.cashChanged.Event:Connect(function()
		if st and refreshAll then
			st.data.Cash = UI.getCash()
			refreshAll()
		end
	end))

	-- the camera circles the car; drag to turn, scroll or pinch to zoom
	local dragging: InputObject? = nil
	local last = Vector2.zero
	local idle = 0
	table.insert(conns, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = input
			last = Vector2.new(input.Position.X, input.Position.Y)
		end
	end))
	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			zoomK = math.clamp(zoomK * (if input.Position.Z > 0 then 0.9 else 1.1), 0.6, 1.6)
		elseif dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragging) then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			local d = p - last
			last = p
			yaw -= d.X * 0.008
			pitch = math.clamp(pitch + d.Y * 0.004, 0.02, 0.7)
			idle = 0
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(input)
		if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2) then
			dragging = nil
		end
	end))
	table.insert(conns, UserInputService.TouchPinch:Connect(function(_, scaleP, _, state)
		if state == Enum.UserInputState.Change then
			zoomK = math.clamp(zoomK / math.max(scaleP, 0.5) ^ 0.05, 0.6, 1.6)
		end
	end))
	-- (bound last in the frame, so a driving or on-foot camera can't take the shot back)
	pcall(function()
		RunService:UnbindFromRenderStep("DealerCamera")
	end)
	RunService:BindToRenderStep("DealerCamera", Enum.RenderPriority.Last.Value, function(dt)
		idle += dt
		if not dragging and idle > 1.5 then
			yaw += dt * 0.1 -- slowly round, like a turntable
		end
		local target = STAGE + Vector3.new(0, 2.6, 0)
		local d = dist * zoomK * (if L.compact then 1.1 else 1)
		-- (another car: from 12% further away, settled in 0.35 s)
		local left = 1 - math.clamp((os.clock() - arrivedAt) / 0.35, 0, 1)
		if left > 0 and not GuiService.ReducedMotionEnabled then
			d *= 1 + 0.12 * left ^ 3
		end
		local offset = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch)) * d
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 40
		camera.CFrame = CFrame.lookAt(target + offset, target)
		camera.Focus = CFrame.new(target)
		CarStudio.step(yaw)
	end)
end

return DealerMenu
