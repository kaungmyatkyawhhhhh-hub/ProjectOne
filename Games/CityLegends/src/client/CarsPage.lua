--[[
	CarsPage (client): MY CARS, the HUD's CARS button and the menu's CARS (24 Dec 2026, in the look the owner approved for
	the shop: PackKit's window, cards and buttons). Your cars on the left, strongest first; the picked one big on the right
	with its numbers, UPGRADE (the parts screen) and DRIVE. Buying is not here: BUY CARS leads to the dealer.
	Opened and closed through UI.openGarage / UI.closeGarage (they also keep the driving keys off).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local Config = require(Shared:WaitForChild("Config"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))

local CarsPage = {}
local new, text = Pack.new, Pack.text
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- a line of outlined words from the top left of its parent
local function line(parent: any, words: string, size: number, x: number, y: number, props: { [string]: any }?): any
	local t = text(words, size, size * (if size < 15 then 0.27 else 0.22), {
		TextXAlignment = LEFT,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.new(1, -2 * x, 0, math.floor(size * 1.35)),
		ZIndex = 4,
		Parent = parent,
	})
	for k, v in props or {} do
		t[k] = v
	end
	return t
end

local function shrink(t: any)
	Pack.fit(t, t.TextSize)
end

type Info = { level: number, cp: number, parts: { [string]: string } }
local function infoOf(id: string): Info?
	return if UI.carInfo then UI.carInfo(id) :: any else nil
end

export type Callbacks = { drive: (string) -> (), close: (() -> ())?, buyCars: (() -> ())? }

-- data = { Cash, Owned, Selected }. Returns the page; destroying it is closing it
function CarsPage.open(data: any, callbacks: Callbacks, screen: Instance): any
	local page = new("Frame", { Name = "MyCars", BackgroundColor3 = Pack.INK, BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = true, Size = UDim2.fromScale(1, 1), ZIndex = 60, Parent = screen })
	local function leave(after: (() -> ())?)
		UI.closeGarage()
		if after then
			after()
		end
	end
	local win = Pack.window({ ZIndex = 61, Parent = page }, "MY CARS", function()
		Audio.click()
		leave(callbacks.close)
	end)
	local keys = UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.ButtonB then
			leave(callbacks.close)
		end
	end)
	page.Destroying:Connect(function()
		keys:Disconnect()
	end)

	text(UI.formatCash(data.Cash), q(42, 21), q(9, 5), { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(112, 60), 0, q(26, 10)), Size = UDim2.fromOffset(q(400, 180), q(54, 27)), ZIndex = 3, Parent = win.frame })
	if callbacks.buyCars then
		local buy = Pack.button("dark", "BUY CARS", q(26, 14), { Name = "BuyCars", Position = UDim2.fromOffset(win.free, q(16, 1)), Size = UDim2.fromOffset(q(250, 124), q(70, 42)), ZIndex = 4, Parent = win.frame })
		buy.Activated:Connect(function()
			leave(callbacks.buyCars)
		end)
	end

	-- the cars, strongest first
	local list: { any } = {}
	for _, id in data.Owned do
		local spec = Cars.ById[id]
		if spec then
			local info = infoOf(id)
			local letter, _, pi = CarStats.classOf(id, info and info.parts)
			table.insert(list, { id = id, spec = spec, info = info, letter = letter, pi = pi })
		end
	end
	table.sort(list, function(a, b)
		return if a.pi ~= b.pi then a.pi > b.pi else a.id < b.id
	end)

	local gap = q(16, 8)
	local listW = math.floor(win.w * 0.38)
	local rowH, rowGap = q(92, 50), q(12, 6)
	local edge = math.ceil(Pack.K) -- (room for the outlines, which a scrolling frame cuts off)
	local scroll = new("ScrollingFrame", {
		Name = "Cars",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, listW, 1, 0),
		CanvasSize = UDim2.fromOffset(0, #list * (rowH + rowGap) - rowGap + 2 * edge),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = q(8, 4),
		ScrollBarImageColor3 = Pack.SCROLL,
		ZIndex = 2,
		Parent = win.page,
	})
	local holder = new("Frame", { Name = "Car", BackgroundTransparency = 1, Position = UDim2.fromOffset(listW + gap, 0), Size = UDim2.new(1, -listW - gap, 1, 0), ZIndex = 2, Parent = win.page })
	local bigW, bigH = win.w - listW - gap, win.h

	if #list == 0 then
		line(holder, "No cars yet", q(40, 20), q(20, 10), q(20, 10))
		return page
	end

	local lit: { [string]: any } = {} -- [car id] = the gold line round its row
	local shown = false
	local function show(car: any)
		for id, l in lit do
			l.Visible = id == car.id
		end
		holder:ClearAllChildren()
		local spec, info = car.spec, car.info
		local rare = MarketKit.RARITY[spec.Rarity or "Common"] or MarketKit.RARITY.Common
		local big = Pack.card(MarketKit.look(rare[1]), { Name = "Big", Size = UDim2.fromScale(1, 1), Parent = holder })
		local pad = q(24, 12)
		local btnH = q(88, 46)
		local statY = bigH - pad - btnH - q(74, 42)

		-- the car, behind the words
		local top = q(70, 30)
		local vp = MarketKit.car(big, car.id, pad, top, bigW - 2 * pad, statY - top)
		vp.ZIndex = 3
		if shown then
			Pack.hop(vp)
		end
		shown = true

		shrink(line(big, Cars.upper(spec.Name), q(46, 25), pad, q(14, 7), { Name = "Name" }))
		local by = q(76, 41)
		local badge, setBadge = Pack.classBadge(q(38, 20), { Position = UDim2.fromOffset(pad, by), ZIndex = 4, Parent = big })
		setBadge(car.letter, car.pi, Config.CarClasses.Colors[car.letter])
		local x = pad + badge.Size.X.Offset + q(16, 8)
		line(big, if info then "CAR LV " .. info.level else (spec.Rarity or ""), q(24, 13), x, by + q(3, 1), { TextColor3 = rare[2] })

		-- three numbers over the buttons (with the car's parts on)
		local tuned = CarStats.tunedSpec(car.id, info and info.parts)
		local col = (bigW - 2 * pad - 2 * gap) / 3
		for i, s in
			{
				{ "TOP SPEED", math.floor(tuned.TopSpeed + 0.5) .. " MPH", tuned.TopSpeed / 290 },
				{ "0-60 MPH", string.format("%.1f s", tuned.ZeroToSixty), (9 - tuned.ZeroToSixty) / 7 },
				{ "HANDLING", tostring(math.floor(tuned.Handling * 100 + 0.5)), tuned.Handling },
			} :: { { any } }
		do
			local cell = new("Frame", { Name = "Stat", BackgroundTransparency = 1, Position = UDim2.fromOffset(pad + (i - 1) * (col + gap), statY), Size = UDim2.fromOffset(col, q(60, 34)), ZIndex = 4, Parent = big })
			line(cell, s[2], q(24, 13), 0, 0, { Name = "Value", TextXAlignment = RIGHT })
			shrink(line(cell, s[1], q(20, 11.5), 0, q(3, 1), { Name = "Label", TextColor3 = Color3.fromRGB(200, 205, 218), Size = UDim2.new(0.46, 0, 0, q(28, 16)) }))
			local _, fill = Pack.bar({ Position = UDim2.fromOffset(0, q(40, 22)), Size = UDim2.new(1, 0, 0, q(14, 7)), ZIndex = 4, Parent = cell })
			fill.Size = UDim2.fromScale(math.clamp(s[3], 0.05, 1), 1)
			fill.ZIndex = 4
		end

		local driveW = bigW - 2 * pad
		if UI.onUpgrade then
			local upW = math.floor(driveW * 0.38)
			driveW -= upW + gap
			local up = Pack.button("dark", "UPGRADE", q(32, 17), { Name = "Upgrade", Position = UDim2.fromOffset(pad, bigH - pad - btnH), Size = UDim2.fromOffset(upW, btnH), ZIndex = 4, Parent = big })
			up.Activated:Connect(function()
				Audio.click();
				(UI.onUpgrade :: any)(car.id)
			end)
			if info and info.cp > 0 then
				local _, setN = Pack.badge(up, q(24, 12), { Position = UDim2.new(1, -q(10, 5), 0, q(4, 2)), ZIndex = 6 })
				setN(info.cp)
			end
		end
		local drive = Pack.button("gold", "DRIVE", q(42, 23), { Name = "Drive", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -pad, 0, bigH - pad - btnH), Size = UDim2.fromOffset(driveW, btnH), ZIndex = 4, Parent = big })
		drive.Activated:Connect(function()
			Audio.click()
			leave(function()
				callbacks.drive(car.id)
			end)
		end)
	end

	local rowLook = { Pack.LOOK.grey[1], Pack.LOOK.grey[2], Pack.WHITE, 1 } -- (no rays: a row is too flat for them)
	local first = list[1]
	for i, car in list do
		local y = edge + (i - 1) * (rowH + rowGap)
		local row = Pack.card(rowLook, { Name = car.id, Position = UDim2.fromOffset(edge, y), Size = UDim2.new(1, -2 * edge - q(16, 9), 0, rowH), ZIndex = 2, Parent = scroll }, "TextButton")
		local inset = math.ceil(Pack.K * 1.6)
		local mark = new("Frame", { Name = "Picked", BackgroundColor3 = Pack.PICKED, BackgroundTransparency = 0.72, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset), Visible = false, ZIndex = 5, Parent = row })
		new("UIStroke", { Color = Pack.PICKED, Thickness = Pack.K * 0.9, LineJoinMode = Enum.LineJoinMode.Miter, Parent = mark })
		lit[car.id] = mark
		local bh = q(32, 18)
		local badge, setBadge = Pack.classBadge(bh, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(20, 11), 0.5, 0), ZIndex = 4, Parent = row })
		setBadge(car.letter, car.pi, Config.CarClasses.Colors[car.letter])
		local px = q(20, 11)
		local room = UDim2.new(1, -px * 2 - badge.Size.X.Offset - q(12, 6), 0, q(38, 20))
		shrink(line(row, car.spec.Name, q(27, 14.5), px, if car.info then q(12, 6) else q(27, 15), { Size = room }))
		if car.info then
			line(row, "LV " .. car.info.level, q(20, 11.5), px, q(50, 27), { TextColor3 = Color3.fromRGB(200, 205, 218), Size = room })
		end
		row.Activated:Connect(function()
			Audio.click()
			show(car)
		end)
		if car.id == data.Selected then
			first = car
			scroll.CanvasPosition = Vector2.new(0, math.max(0, (y + rowH / 2) * win.scale.Scale - win.h * win.scale.Scale / 2))
		end
	end
	show(first)
	return page
end

return CarsPage
