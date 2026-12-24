--[[
	PlateClient (19 Nov 2026): the NUMBER PLATES screen (server: PlateShop, shared: Plates).
	Opens from the phone car menu (PLATES), Optima Werkz (NUMBER PLATES button) and the Plate
	Office counter (PlateOpen). A window of PackKit on the right side, so your car stays in view; three tabs:
	  * THIS CAR: its plate drawn big, < > to pick another of your cars, ROLL NEW PLATE
	  * PLATE OFFICE: type a number or tap an idea -> why it costs what it does -> CLAIM (only at the office;
	    elsewhere a waypoint button). It opens on this tab at the office's counter
	  * MY PLATES: every plate you own: PUT ON this car, SELL for half of what you paid
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Plates = require(Shared:WaitForChild("Plates"))
local S = require(Shared:WaitForChild("Strings"))

-- why a plate costs what it does, each reason in the player's language
local function reasons(why: { string }): string
	local out = {}
	for i, w in why do
		out[i] = S.tr(w)
	end
	return table.concat(out, ", ")
end
local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local MarketKit = require(script.Parent:WaitForChild("MarketKit"))
local Audio = require(script.Parent:WaitForChild("Audio"))

local PlateClient = {}

local Theme = Config.Theme
local player = Players.LocalPlayer
local gui: ScreenGui? = nil
local busy = false
local bringBack: (() -> ())? = nil -- the screens that were on before this one

local new = Pack.new
local GREY = Color3.fromRGB(196, 201, 207)
local LEFT = Enum.TextXAlignment.Left

-- the sizes are the phone's px; a PC draws them 1.85 times as big
local function q(n: number): number
	return if Pack.phone then n else math.floor(n * 1.85 + 0.5)
end

local function money(n: number): string
	return UI.formatCash(n)
end

local function remote(): RemoteFunction?
	local f = ReplicatedStorage:FindFirstChild("Remotes")
	return f and f:FindFirstChild("PlateCall") :: RemoteFunction?
end

local function ask(...): any
	local call = remote()
	if not call then
		return nil
	end
	local ok, r = pcall(call.InvokeServer, call, ...)
	return if ok and type(r) == "table" then r else nil
end

function PlateClient.close()
	if gui then
		gui:Destroy()
		gui = nil
		if bringBack then
			bringBack()
			bringBack = nil
		end
	end
end

function PlateClient.open()
	if (gui and gui.Parent) or busy then
		return
	end
	busy = true
	local state = ask("state")
	busy = false
	if not (state and state.ok) or (gui and gui.Parent) then
		UI.toast(S.get("common.noServerShort"), Theme.Warning)
		return
	end
	bringBack = Pack.alone()
	local screen = new("ScreenGui", { Name = "NumberPlates", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 45, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })
	gui = screen
	-- (24 Dec) a window of the kit, on the right: your car stays in view on the left
	local win = Pack.open(screen, S.get("plates.title"), function()
		Audio.click()
		PlateClient.close()
	end, { w = q(440), h = if Pack.phone then 352 else 770 }, { Icon = "plate" })
	Pack.side(win)
	-- one line of the kit's letters in the box x, y, w, h, smaller instead of cut
	local function line(parent: Instance, words: string, size: number, x: number, y: number, w: number, h: number, props: { [string]: any }?): any
		local t = Pack.text(words, size, 0, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
		for k, v in props or {} do
			t[k] = v
		end
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, if Pack.phone then 9.5 else 14)
		return t
	end
	-- a sentence in the box x, y, w, h: it wraps, and gets smaller instead of being cut
	local function para(parent: Instance, words: string, size: number, x: number, y: number, w: number, h: number, color: Color3?): any
		local t = Pack.text(words, size, 0, { TextWrapped = true, TextColor3 = color or GREY, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
		Pack.fit(t, Pack.textSize(size), if Pack.phone then 9 else 13)
		return t
	end
	-- a button; words that end in a price stand in two lines ("SELL $5,000"). kind: "gold" (the green one), "dark", "off"
	local function split(words: string): (string, string)
		local big, small = string.match(words, "^(.-) +(%$[%d,]+)$")
		return big or words, small or ""
	end
	local function button(parent: Instance, kind: string, words: string, size: number, x: number, y: number, w: number, h: number, press: (any) -> ()): any
		local big, small = split(words)
		return MarketKit.button(parent, x, y, w, h, { fb = size }, kind, big, small, press)
	end
	-- a drawn plate in a box of width w (real 2.2 : 1)
	local function plateBox(parent: Instance, text: string, x: number, y: number, w: number): any
		local f = new("Frame", { Name = "PlateBox", BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, math.floor(w / 2.2)), ZIndex = 3, Parent = parent })
		Plates.draw(f, text, "private")
		return f
	end

	local W = win.w
	local gap, tabH = q(8), q(46)
	local barH = win.bar.Size.Y.Offset
	local right = math.floor(barH * 1.24)
	local cash = line(win.frame, "", q(17), 0, 0, math.clamp(win.frame.Size.X.Offset - win.free - right, q(122), q(180)), barH - q(2), { Name = "Cash", FontFace = Pack.FONT, TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -right, 0, 0) })
	local page = new("Frame", { Name = "Tab", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, tabH + gap), Size = UDim2.fromOffset(W, win.h - tabH - gap), ZIndex = 2, Parent = win.page })
	local H = win.h - tabH - gap

	local pick = 1 -- index into state.cars
	for i, c in state.cars do
		if c.id == state.current then
			pick = i
		end
	end
	local tab = if state.office then "office" else "car"
	local rebuild: () -> ()
	local function apply(r: any, okText: string?)
		if r and r.ok then
			if r.state then
				state = r.state
			end
			if okText then
				UI.toast(okText, Theme.Money)
			end
			if r.state and type(r.state.cash) == "number" then
				UI.setCash(r.state.cash)
			end
			rebuild()
		else
			UI.toast(if r and r.message then r.message else S.get("common.cantNow"), Theme.Warning)
		end
	end

	local function nothing()
		local y = math.floor((H - q(44 + 8 + 44)) / 2)
		Pack.icon("plate", q(44), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(W / 2, y), ZIndex = 3, Parent = page })
		para(page, "No plates yet: your car gets one on its first drive", q(14), q(20), y + q(52), W - q(40), q(44), Pack.WHITE)
	end

	-- THIS CAR: its name and its plate between < and >, what the plate is worth, a new one
	local function carTab()
		local car = state.cars[pick]
		if not car then
			nothing()
			return
		end
		local rollH = if player:GetAttribute("CratesOff") ~= true then q(48) else 0 -- (where paid random items aren't allowed: no roll)
		local oddsH = if rollH > 0 then q(18) else 0
		local side = q(52)
		local foot = q(32) + rollH + oddsH
		local plateW = math.floor(math.min(W - 2 * (side + q(10)), (H - q(24) - q(6) - foot) * 2.2, q(222))) -- (wider, and its number stays behind: scaled letters end at 100 px)
		local plateH = math.floor(plateW / 2.2)
		local y0 = math.max(0, math.floor((H - foot - q(24) - plateH) / 2)) -- (a PC has room to spare: in the middle of it)
		line(page, car.name, q(16), 0, y0, W, q(20), { Name = "Car", FontFace = Pack.FONT })
		local big = plateBox(page, car.plate or "- - -", (W - plateW) / 2, y0 + q(24), plateW) -- (no plate yet: it gets one on its first drive)
		Pack.hop(big)
		if #state.cars > 1 then
			for _, way in { -1, 1 } do
				local b = Pack.button("dark", "", q(15), { Name = if way < 0 then "Prev" else "Next", Position = UDim2.fromOffset(if way < 0 then 0 else W - side, y0 + q(24)), Size = UDim2.fromOffset(side, plateH), ZIndex = 3, Parent = page })
				Pack.icon(if way < 0 then "left" else "right", q(28), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 4, Parent = b })
				b.Activated:Connect(function()
					Audio.click()
					pick = (pick - 1 + way) % #state.cars + 1
					rebuild()
				end)
			end
		end
		if car.plate then
			local value, why = Plates.price(car.plate)
			if value and value > Plates.BASE then
				para(page, S.get("plates.worth", money(value), reasons(why)), q(12), 0, H - foot, W, q(30))
			end
		end
		if rollH > 0 then
			local can = (state.cash or 0) >= Plates.ROLL_COST
			local roll = button(page, if can then "gold" else "off", S.get("plates.roll", money(Plates.ROLL_COST)), q(17), 0, H - oddsH - rollH, W, rollH, function()
				local r = ask("roll", car.id)
				apply(r, r and r.ok and (if r.lucky then S.get("plates.lucky", r.plate, r.lucky) else S.get("plates.rolled", r.plate)) or nil)
			end)
			if can then
				Pack.shine(roll.b)
			end
			line(page, S.get("plates.odds"), q(11.5), 0, H - oddsH + q(3), W, oddsH - q(3), { TextColor3 = GREY })
		end
	end

	-- PLATE OFFICE, away from it: where it is
	local function awayTab()
		local y = math.floor((H - q(48 + 6 + 56 + 10 + 50)) / 2)
		Pack.icon("pin", q(44), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(W / 2, y), ZIndex = 3, Parent = page })
		para(page, S.get("plates.officeOnly"), q(13.5), q(24), y + q(54), W - q(48), q(56), Pack.WHITE)
		button(page, "gold", S.get("plates.waypoint"), q(17), q(60), y + q(120), W - q(120), q(50), function()
			local Minimap = require(script.Parent:WaitForChild("Minimap")) :: any
			if typeof(state.officeAt) == "Vector3" then
				Minimap.setWaypoint(state.officeAt)
				UI.toast(S.get("common.waypointSet", S.get("plates.officeName")))
			end
		end)
	end

	-- PLATE OFFICE, at its counter: type a number, or tap a lucky one
	local function officeTab()
		local car = state.cars[pick]
		local rowH = q(48)
		local fieldW = math.floor((W - gap) * 0.47)
		local field = Pack.piece("tile", nil, { Name = "Field", Size = UDim2.fromOffset(fieldW, rowH), ZIndex = 2, Parent = page })
		Pack.icon("plate", q(26), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(9), 0.5, 0), ImageColor3 = GREY, ZIndex = 3, Parent = field })
		local box = new("TextBox", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(q(36), 0),
			Size = UDim2.new(1, -q(42), 1, 0),
			FontFace = Pack.FONT,
			PlaceholderText = "9E-9999",
			PlaceholderColor3 = Theme.SubText,
			Text = "",
			TextSize = Pack.textSize(q(25)),
			TextColor3 = Pack.WHITE,
			ClearTextOnFocus = false,
			ZIndex = 3,
			Parent = field,
		})
		local quote = para(page, S.get("plates.hint"), q(12), 0, rowH + q(3), W, q(30))
		local want: string? = nil
		local marks: { [string]: any } = {} -- [idea] = the line round it
		local claim: any = nil
		-- CLAIM is green, CHECK is dark
		local function claimLook(words: string, kind: string)
			claim.set(kind, split(words))
		end
		local function check(text: string)
			local r = ask("quote", text)
			local ok = r and r.ok
			for t, m in marks do
				m.Visible = ok and t == r.plate
			end
			if not ok then
				want = nil
				quote.Text = if r and r.message then r.message else S.get("plates.hint")
				quote.TextColor3 = Theme.Warning
				claimLook(S.get("plates.check"), "dark")
				return
			end
			box.Text = r.plate
			if r.free then
				want = r.plate
				quote.Text = reasons(r.why) -- (its price stands on the button)
				quote.TextColor3 = Pack.WHITE
				claimLook(S.get("plates.claim", money(r.price)), if (state.cash or 0) >= r.price then "gold" else "off")
			else
				want = nil
				quote.Text = S.get("plates.taken") .. (if #r.why > 0 then "  ·  " .. reasons(r.why) else "")
				quote.TextColor3 = Theme.Danger
				claimLook(S.get("plates.check"), "dark")
			end
		end
		claim = button(page, "dark", S.get("plates.check"), q(16), fieldW + gap, 0, W - fieldW - gap, rowH, function()
			if want and car then
				local r = ask("claim", want, car.id)
				apply(r, r and r.ok and S.get("plates.claimed", r.plate, money(r.cost or 0)) or nil)
			elseif #box.Text > 0 then
				check(box.Text)
			end
		end)
		box.FocusLost:Connect(function()
			if #box.Text > 0 then
				check(box.Text)
			end
		end)
		local top = rowH + q(36)
		line(page, S.get("plates.ideas"), q(13), 0, top, W, q(18), { Name = "Heading", FontFace = Pack.FONT, TextXAlignment = LEFT })
		top += q(20)
		local g = q(6)
		local cw, ch = math.floor((W - 2 * g) / 3), math.floor(math.min(q(84), (H - top - g) / 2))
		local priceH = q(17)
		local pw = math.floor(math.min(cw - q(16), (ch - priceH - q(8)) * 2.2))
		for k, t in Plates.ideas(Random.new(), 6) do
			local cell = Pack.piece("tile", nil, { Name = "Idea", Position = UDim2.fromOffset((k - 1) % 3 * (cw + g), top + (k - 1) // 3 * (ch + g)), Size = UDim2.fromOffset(cw, ch), ZIndex = 2, Parent = page }, "ImageButton")
			plateBox(cell, t, (cw - pw) / 2, q(5), pw)
			line(cell, money(Plates.price(t) :: number), q(12.5), q(4), ch - priceH - q(1), cw - q(8), priceH, { Name = "Price", TextColor3 = Pack.MONEY })
			-- (picked: an outline and a soft glow)
			local inset = math.ceil(Pack.K * 0.6)
			local mark = new("Frame", { Name = "Picked", BackgroundColor3 = Pack.PICKED, BackgroundTransparency = 0.82, BorderSizePixel = 0, Position = UDim2.fromOffset(inset, inset), Size = UDim2.new(1, -2 * inset, 1, -2 * inset), Visible = false, ZIndex = 2, Parent = cell })
			new("UIStroke", { Color = Pack.PICKED, Thickness = Pack.K * 0.9, LineJoinMode = Enum.LineJoinMode.Miter, Parent = mark })
			marks[t] = mark
			cell.Activated:Connect(function()
				Audio.click()
				check(t)
			end)
		end
	end

	-- MY PLATES: bought plates, plus this car's free one (the free plates of your other cars show with < >)
	local function mineTab()
		local car = state.cars[pick]
		local names = {}
		for _, c in state.cars do
			names[c.id] = c.name
		end
		local edge = math.ceil(Pack.K * 0.6)
		local rowH, rowGap = q(60), q(6)
		local list = new("ScrollingFrame", { Name = "Mine", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = q(4), ScrollBarImageColor3 = Pack.SCROLL, ZIndex = 2, Parent = page })
		local rowW = W - q(10) - 2 * edge
		local shown = 0
		for _, b in state.bag do
			if (b.paid or 0) <= 0 and not (car and b.car == car.id) then
				continue
			end
			local row = Pack.piece("tile", nil, { Name = "Plate", Position = UDim2.fromOffset(edge, edge + shown * (rowH + rowGap)), Size = UDim2.fromOffset(rowW, rowH), ZIndex = 2, Parent = list })
			shown += 1
			local pw = q(100)
			plateBox(row, b.plate, q(7), (rowH - math.floor(pw / 2.2)) / 2, pw)
			local x = rowW - q(7)
			local btnH = q(48)
			if (b.paid or 0) > 0 then
				local w = q(98)
				x -= w
				button(row, "dark", S.get("plates.sell", money(math.floor(b.paid * Plates.SELL_SHARE))), q(14), x, (rowH - btnH) / 2, w, btnH, function()
					local r = ask("sell", b.plate)
					apply(r, r and r.ok and S.get("plates.sold", b.plate, money(r.refund or 0)) or nil)
				end)
				x -= q(6)
			end
			if car and b.car ~= car.id then
				local w = q(78)
				x -= w
				button(row, "gold", S.get("plates.putOn"), q(14), x, (rowH - btnH) / 2, w, btnH, function()
					apply(ask("move", b.plate, car.id), S.get("plates.moved", b.plate))
				end)
				x -= q(6)
			end
			local x0 = pw + q(14)
			local on = para(row, if b.car then S.get("plates.on", names[b.car] or b.car) else S.get("plates.spare"), q(12), x0, q(5), x - x0 - q(2), rowH - q(10), Pack.WHITE)
			on.TextXAlignment = LEFT
		end
		list.CanvasSize = UDim2.fromOffset(0, shown * (rowH + rowGap) - rowGap + 2 * edge)
		if shown == 0 then
			nothing()
		end
	end

	local tabs: { [string]: any } = {}
	rebuild = function()
		page:ClearAllChildren()
		cash.Text = money(state.cash or 0)
		for id, t in tabs do
			t.set(if id == tab then "pick" else "dark")
		end
		if tab == "car" then
			carTab()
		elseif tab == "mine" then
			mineTab()
		elseif state.office then
			officeTab()
		else
			awayTab()
		end
	end
	local tabW = math.floor((W - 2 * q(6)) / 3)
	for i, t in { { "car", "plates.thisCar" }, { "office", "plates.office" }, { "mine", "plates.mine" } } do
		tabs[t[1]] = button(win.page, "dark", S.get(t[2]), q(14), (i - 1) * (tabW + q(6)), 0, tabW, tabH, function()
			if tab ~= t[1] then
				tab = t[1]
				rebuild()
			end
		end)
	end
	rebuild()
end

function PlateClient.init()
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 30)
		local ev = remotes and remotes:WaitForChild("PlateOpen", 30) :: RemoteEvent?
		if ev then
			ev.OnClientEvent:Connect(function()
				PlateClient.open()
			end)
		end
	end)
	UI.onPlatesButton = PlateClient.open
end

return PlateClient
