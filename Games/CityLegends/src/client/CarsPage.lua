--[[
	CarsPage (client): MY CARS, the HUD's CARS button and the menu's CARS (24 Dec 2026, in the look the owner approved for
	the shop: PackKit's window, cards and buttons). Your cars on the left, strongest first; the picked one big on the right
	with its numbers, UPGRADE and PAINT (two tabs of the workshop) and DRIVE. Buying is not here: BUY CARS leads to the dealer.
	Opened with CarsPage.show, closed with CarsPage.close. The page stands in UI.garageFrame meanwhile: UI.isGarageOpen reads
	it there, and that keeps the driving keys off.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local TeamCars = require(script.Parent:WaitForChild("TeamCars"))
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

export type Callbacks = { drive: (string) -> (), close: (() -> ())?, jobs: (() -> ())?, buyCars: ((string?) -> ())? }

-- (31 Dec, rival video 2: a number that climbs and one empty case) what all your cars cost together, counted up when it grew
local counted = 0
local tab = "own" -- (the tab he left the page on)
-- the empty place behind your cars: the dearest car at the dealer you can pay for, else the cheapest one you still save for
local function nextCar(data: any): any
	local have: { [string]: boolean } = {}
	for _, id in data.Owned do
		have[id] = true
	end
	local can: any, save: any = nil, nil
	for _, spec in Cars.List do
		local price = spec.Price or 0
		if not have[spec.Id] and spec.Source == "Local" and price > 0 then
			if price <= data.Cash then
				can = if not can or price > can.Price then spec else can
			else
				save = if not save or price < save.Price then spec else save
			end
		end
	end
	return can or save
end

-- it is gone at once. keysAfter: the driving keys come back that much later
function CarsPage.close(keysAfter: number?)
	local page = UI.garageFrame
	if not page then
		return
	end
	page:Destroy()
	if keysAfter then
		task.delay(keysAfter, function()
			if UI.garageFrame == page then
				UI.garageFrame = nil
			end
		end)
	else
		UI.garageFrame = nil
	end
end

-- data = { Cash, Owned, Selected }
-- quiet: the same page again, the server had other cars (Main.client)
function CarsPage.show(data: any, callbacks: Callbacks, quiet: boolean?)
	if not quiet then
		Audio.ui("Open")
	end
	CarsPage.close()
	local screen = UI.screen()
	local page: any = nil
	local function leave(after: (() -> ())?, keysAfter: number?)
		CarsPage.close(keysAfter)
		if after then
			after()
		end
	end
	local win = Pack.open(screen, "MY CARS", function()
		Audio.click()
		leave(callbacks.close)
	end)
	page = win.back
	page.Name = "MyCars"
	UI.garageFrame = page
	local keys = UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.ButtonB then
			leave(callbacks.close, 0.1) -- (31 Dec: the same press went on to put the car back on the road)
		end
	end)
	page.Destroying:Connect(function()
		keys:Disconnect()
	end)

	text(UI.formatCash(data.Cash), q(42, 21), q(9, 5), { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(112, 60), 0, q(26, 10)), Size = UDim2.fromOffset(q(400, 180), q(54, 27)), ZIndex = 3, Parent = win.frame })
	if callbacks.buyCars then
		local buy = Pack.button("dark", "BUY CARS", q(26, 14), { Name = "BuyCars", Position = UDim2.fromOffset(win.free, q(16, 1)), Size = UDim2.fromOffset(q(250, 124), q(70, 42)), ZIndex = 4, Parent = win.frame })
		buy.Activated:Connect(function()
			leave(callbacks.buyCars :: any)
		end)
	end

	-- (2 Jan 2027, owner: "a team cars tab too") the tabs: your own cars, your team's
	local tabH = q(76, 38)
	for i, t in { "own", "team" } do
		local b = Pack.button(if t == tab then "gold" else "dark", Strings.get("team.tab." .. t), q(28, 14), { Name = "Tab_" .. t, Position = UDim2.fromOffset((i - 1) * q(276, 142), 0), Size = UDim2.fromOffset(q(262, 135), tabH - q(14, 7)), ZIndex = 4, Parent = win.page })
		b.Activated:Connect(function()
			if t ~= tab then
				Audio.click()
				tab = t
				CarsPage.show(data, callbacks, true)
			end
		end)
	end
	win.page = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, tabH), Size = UDim2.new(1, 0, 1, -tabH), ZIndex = 2, Parent = win.page })
	win.h -= tabH
	if tab == "team" then
		TeamCars.fill(win, leave, callbacks.jobs)
		return page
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
	-- two photo cards beside each other
	local rowGap = q(14, 7)
	local cardW = math.floor((listW - 2 * math.ceil(Pack.K) - q(16, 9) - rowGap) / 2)
	local rowH = math.floor(cardW * q(0.66, 0.68))
	local free = if callbacks.buyCars then nextCar(data) else nil -- (from the start screen the dealer can't open)
	local rows = math.ceil((#list + (if free then 1 else 0)) / 2)
	local totalH = q(58, 30) -- the line over the cards: what they are worth together
	local edge = math.ceil(Pack.K) -- (room for the outlines, which a scrolling frame cuts off)
	local scroll = new("ScrollingFrame", {
		Name = "Cars",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, totalH),
		Size = UDim2.new(0, listW, 1, -totalH),
		CanvasSize = UDim2.fromOffset(0, rows * (rowH + rowGap) - rowGap + 2 * edge),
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

	local total = 0
	for _, car in list do
		total += car.spec.Price or 0
	end
	local sum = new("Frame", { Name = "Total", BackgroundTransparency = 1, Size = UDim2.fromOffset(listW - q(16, 9), totalH - q(8, 4)), ZIndex = 4, Parent = win.page })
	line(sum, "COLLECTION VALUE", q(20, 11), edge, q(14, 7), { Name = "Label", TextColor3 = Color3.fromRGB(196, 201, 207), Size = UDim2.new(0.6, 0, 0, q(30, 17)) })
	local worth = line(sum, UI.formatCash(total), q(38, 20), edge, q(2, 1), { Name = "Worth", TextXAlignment = RIGHT })
	if total > counted then
		local from, began = counted, os.clock()
		counted = total
		task.spawn(function()
			while worth.Parent do
				local k = math.min(1, (os.clock() - began) / 0.9)
				worth.Text = UI.formatCash(math.floor(from + (total - from) * (1 - (1 - k) ^ 3)))
				if k >= 1 then
					Audio.ui("Cash")
					break
				end
				task.wait()
			end
		end)
	else
		counted = total
	end

	local lit: { [string]: any } = {} -- [car id] = the gold line round its row
	local shown = false
	local picked: string? = nil
	local function show(car: any)
		picked = car.id
		for id, l in lit do
			l.Visible = id == car.id
		end
		holder:ClearAllChildren()
		local spec, info = car.spec, car.info
		local rare = MarketKit.RARITY[spec.Rarity or "Common"] or MarketKit.RARITY.Common
		local big = Pack.card(Pack.LOOK.grey, { Name = "Big", Size = UDim2.fromScale(1, 1), Parent = holder })
		local pad = q(24, 12)
		local btnH = q(88, 46)
		local statY = bigH - pad - btnH - q(74, 42)

		-- the car, behind the words, with a light behind it
		local top = q(98, 22)
		local look = data.Customs and data.Customs[car.id]
		local paint = look and look.paint
		local mid = UDim2.fromOffset(bigW / 2, top + (statY - top) * 0.52)
		new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = rare[1]:Lerp(Pack.WHITE, 0.3), ImageTransparency = 0.1, AnchorPoint = Vector2.new(0.5, 0.5), Position = mid, Size = UDim2.fromOffset(bigW * 1.05, (statY - top) * 1.5), ZIndex = 2, Parent = big })
		local vp = MarketKit.carPicture(big, car.id, pad, top, bigW - 2 * pad, statY - top, paint and Color3.fromRGB(paint[1], paint[2], paint[3]))
		if shown then
			Pack.hop(vp)
		end
		shown = true

		shrink(line(big, Cars.upper(spec.Name), q(46, 25), pad, q(14, 7), { Name = "Name" }))
		local by = q(76, 41)
		local badge, setBadge = Pack.classBadge(q(38, 20), { Position = UDim2.fromOffset(pad, by), ZIndex = 4, Parent = big })
		setBadge(car.letter, car.pi, Config.CarClasses.Colors[car.letter])
		local x = pad + badge.Size.X.Offset + q(16, 8)
		line(big, if info then "CAR LV " .. info.level else (spec.Rarity or ""), q(24, 13), x, by + q(3, 1), { TextColor3 = if info then Pack.WHITE else rare[2] }) -- (26 Dec: purple over the photo could not be read)

		-- three numbers over the buttons (with the car's parts on)
		local tuned = CarStats.tunedSpec(car.id, info and info.parts)
		local col = (bigW - 2 * pad - 2 * gap) / 3
		for i, s in
			{
				{ "TOP SPEED", UI.speedText(tuned.TopSpeed), UI.speedShare(tuned.TopSpeed) },
				{ UI.sprintName(), UI.sprintText(tuned.ZeroToSixty), UI.sprintShare(tuned.ZeroToSixty) },
				{ "HANDLING", tostring(math.floor(tuned.Handling * 100 + 0.5)), tuned.Handling },
			} :: { { any } }
		do
			local cell = new("Frame", { Name = "Stat", BackgroundTransparency = 1, Position = UDim2.fromOffset(pad + (i - 1) * (col + gap), statY), Size = UDim2.fromOffset(col, q(60, 34)), ZIndex = 4, Parent = big })
			line(cell, s[2], q(24, 13), 0, 0, { Name = "Value", TextXAlignment = RIGHT })
			shrink(line(cell, s[1], q(20, 11.5), 0, q(3, 1), { Name = "Label", TextColor3 = Color3.fromRGB(196, 201, 207), Size = UDim2.new(0.46, 0, 0, q(28, 16)) }))
			local _, fill = Pack.bar({ Position = UDim2.fromOffset(0, q(40, 22)), Size = UDim2.new(1, 0, 0, q(14, 7)), ZIndex = 4, Parent = cell })
			fill.Size = UDim2.fromScale(math.clamp(s[3], 0.05, 1), 1)
			fill.ZIndex = 4
		end

		local driveW = bigW - 2 * pad
		if UI.onUpgrade then
			local upW = math.floor(driveW * 0.28)
			driveW -= 2 * (upW + gap)
			local function shop(tab: string)
				Audio.click()
				-- (this page waits behind the workshop; back from there it is drawn again: new paint, class and cash)
				local back: RBXScriptConnection
				back = screen:GetPropertyChangedSignal("Enabled"):Connect(function()
					if screen.Enabled then
						back:Disconnect()
						if UI.garageFrame == page and page.Parent then
							local now = infoOf(car.id) :: any
							data.Customs = data.Customs or {}
							data.Customs[car.id] = if now and type(now.look) == "table" and next(now.look) then now.look else nil
							data.Cash, data.Selected = UI.getCash(), car.id
							CarsPage.show(data, callbacks)
						end
					end
				end)
				page.Destroying:Once(function()
					back:Disconnect()
				end);
				(UI.onUpgrade :: any)(car.id, tab)
			end
			local up = Pack.button("dark", "UPGRADE", q(30, 16), { Name = "Upgrade", Position = UDim2.fromOffset(pad, bigH - pad - btnH), Size = UDim2.fromOffset(upW, btnH), ZIndex = 4, Parent = big })
			up.Activated:Connect(function()
				shop("UPGRADE")
			end)
			local look2 = Pack.button("dark", "PAINT", q(30, 16), { Name = "Paint", Position = UDim2.fromOffset(pad + upW + gap, bigH - pad - btnH), Size = UDim2.fromOffset(upW, btnH), ZIndex = 4, Parent = big })
			look2.Activated:Connect(function()
				shop("PAINT")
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

	-- a card per car: its photo in its paint, class and number, name. A row is built when it comes into view (59 cars at once
	-- are a lot for a weak phone)
	local first = list[1]
	local top = 0
	local function draw(i: number, y: number)
		local car = list[i]
		local rare = MarketKit.RARITY[car.spec.Rarity or "Common"] or MarketKit.RARITY.Common
		local card = Pack.card(MarketKit.look(rare[1]), { Name = car.id, Position = UDim2.fromOffset(edge + (i - 1) % 2 * (cardW + rowGap), y), Size = UDim2.fromOffset(cardW, rowH), ZIndex = 2, Parent = scroll }, "TextButton")
		local mark = new("ImageLabel", { Name = "Picked", Visible = car.id == picked, BackgroundTransparency = 1, Image = Pack.IDS.soft, ImageColor3 = Pack.PICKED, ImageTransparency = 0.35, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.05, 1.2), ZIndex = 2, Parent = card })
		local frame = new("Frame", { Name = "Line", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1 / 1.05, -2 * Pack.K, 1 / 1.2, -2 * Pack.K), ZIndex = 5, Parent = mark })
		new("UIStroke", { Color = Pack.PICKED, Thickness = Pack.K * 1.1, LineJoinMode = Enum.LineJoinMode.Miter, Parent = frame })
		lit[car.id] = mark
		local nameH = q(34, 17)
		local _, setBadge = Pack.classBadge(q(26, 13), { Position = UDim2.fromOffset(q(12, 6), q(12, 6)), ZIndex = 4, Parent = card })
		setBadge(car.letter, car.pi, Config.CarClasses.Colors[car.letter])
		if car.info then
			line(card, "LV " .. car.info.level, q(20, 10.5), q(12, 6), q(10, 4), { TextXAlignment = RIGHT })
		end
		local name = line(card, car.spec.Name, q(23, 11.5), q(10, 5), rowH - nameH - q(8, 4), { TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -q(20, 10), 0, nameH) })
		name.FontFace = Pack.FONT
		shrink(name)
		local look = data.Customs and data.Customs[car.id]
		local paint = look and look.paint
		MarketKit.carPicture(card, car.id, q(8, 4), q(26, 13), cardW - q(16, 8), rowH - nameH - q(28, 14), paint and Color3.fromRGB(paint[1], paint[2], paint[3]))
		card.Activated:Connect(function()
			Audio.click()
			show(car)
		end)
	end
	-- the empty place: the next car as a dark shape, its price, how far your cash gets
	if free then
		local i = #list + 1
		local y = edge + math.floor((i - 1) / 2) * (rowH + rowGap)
		local card = Pack.card(Pack.LOOK.dark, { Name = "NextCar", Position = UDim2.fromOffset(edge + (i - 1) % 2 * (cardW + rowGap), y), Size = UDim2.fromOffset(cardW, rowH), ZIndex = 2, Parent = scroll }, "TextButton")
		line(card, "NEXT CAR", q(20, 10.5), q(12, 6), q(10, 4), { TextColor3 = Pack.MONEY })
		local barH = q(12, 6)
		local priceH = q(34, 17)
		local shape = MarketKit.carPicture(card, free.Id, q(8, 4), q(26, 13), cardW - q(16, 8), rowH - priceH - barH - q(32, 16), Color3.fromRGB(8, 9, 11))
		for _, d in shape:GetDescendants() do
			if d:IsA("ImageLabel") then
				d.ImageColor3 = Color3.fromRGB(20, 22, 26)
			end
		end
		shrink(line(card, UI.formatCash(free.Price), q(20, 10.5), cardW / 2, q(10, 4), { Name = "Price", TextXAlignment = RIGHT, Size = UDim2.fromOffset(cardW / 2 - q(12, 6), q(26, 14)) }))
		shrink(line(card, free.Name, q(21, 11), q(10, 5), rowH - priceH - barH - q(12, 6), { Name = "Name", TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, -q(20, 10), 0, priceH) }))
		local _, fill = Pack.bar({ Position = UDim2.fromOffset(q(12, 6), rowH - barH - q(12, 6)), Size = UDim2.new(1, -q(24, 12), 0, barH), ZIndex = 4, Parent = card })
		fill.Size = UDim2.fromScale(math.clamp(data.Cash / free.Price, 0.04, 1), 1)
		fill.ZIndex = 4
		card.Activated:Connect(function()
			Audio.click()
			leave(function()
				(callbacks.buyCars :: any)(free.Id)
			end)
		end)
	end
	local late: { [number]: number } = {}
	for i, car in list do
		late[i] = edge + math.floor((i - 1) / 2) * (rowH + rowGap)
		if car.id == data.Selected then
			first, top = car, math.max(0, late[i] + rowH / 2 - (win.h - totalH) / 2)
		end
	end
	local function load()
		local k = math.max(0.05, scroll.AbsoluteSize.X / listW) -- (CanvasPosition counts drawn pixels, the cards the drawing's)
		local from = scroll.CanvasPosition.Y / k - rowH * 1.6
		local to = from + win.h + rowH * 3.2
		for i, y in late do
			if y > from and y < to then
				late[i] = nil
				draw(i, y)
			end
		end
	end
	-- your car's card in view. The window still grows while it pops in, and CanvasPosition counts drawn pixels: again at every size
	-- in the first second (25 Dec: the last row's name was cut in half)
	local opened = os.clock()
	local function place()
		if os.clock() - opened < 1 then
			scroll.CanvasPosition = Vector2.new(0, top * math.max(0.05, scroll.AbsoluteSize.X / listW))
		end
		load()
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(load)
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(place)
	place()
	show(first)
	return page
end

return CarsPage
