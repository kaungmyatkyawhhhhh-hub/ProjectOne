--[[
	MarketUI (client): the car stock market screen (owner, 2026-10-22; 24 Dec 2026: in the kit's look, PackKit).
	  title bar:  CAR MARKET · ? (how it works) · cash · X
	  news line:  LIVE  Lambrini ▲ New hypercar reveal
	  three tiles: Requests (3 a day) · Stalls (sell to the market) · Flip-off (vs Slick Vinny)
	  offer:   an NPC buyer's offer on a car in your stash: PASS / SELL
	  left:    Listings: tap BUY, hold BUY to lowball
	  right:   Stash: what you hold, its value, your profit and a price line; tap a card to sell
	           or take delivery
	The server decides everything (Market.lua); this only asks and shows. Open with K or the
	MARKET button on the HUD.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local UI = require(script.Parent:WaitForChild("UI"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local player = Players.LocalPlayer
local M = Config.Market
local new = Pack.new

local MarketUI = {}
MarketUI.isOpen = false

local GREY = Color3.fromRGB(200, 205, 218)
local UP, DOWN = Pack.MONEY, Color3.fromRGB(255, 112, 112) -- a price that rose / fell
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local HOLD = 0.7 -- seconds to hold BUY for a lowball

local function q(pc: number, ph: number): number
	return if Pack.phone then ph else pc
end

-- one line of words: smaller when it is too long, never cut
local function line(words: string, size: number, props: { [string]: any }, outline: number?): any
	local base: { [string]: any } = { TextXAlignment = LEFT }
	for k, v in props do
		base[k] = v
	end
	local t = Pack.text(words, size, outline or 0, base)
	Pack.fitLine(t, function()
		return Pack.textSize(size)
	end, 9)
	return t
end

local function money(n: number): string
	return UI.formatCash(n)
end
local function pct(x: number): string
	local v = math.floor(x * 100 + (if x >= 0 then 0.5 else -0.5))
	return (if v >= 0 then "+" else "") .. v .. "%"
end

local COND: { [string]: any } = {}
for _, c in M.Conditions do
	COND[c.Id] = c
end
local function condName(id: string): string
	return if COND[id] then COND[id].Name else id
end
local function condColor(id: string): Color3
	return if COND[id] then COND[id].Color:Lerp(Pack.WHITE, 0.35) else GREY
end

local function carName(id: string): string
	local spec = Cars.ById[id]
	return if spec then spec.Name else id
end

---------------------------------------------------------------------
-- State
---------------------------------------------------------------------
local call: RemoteFunction? = nil
local gui: ScreenGui? = nil
local win: any = nil -- the open window (PackKit.open)
local st: { [string]: any }? = nil
local stAt = 0 -- os.clock() when st arrived (for the countdowns)
local holding = false
local dirty = false
local busy = false
local render: () -> ()
local modal: any = nil
local refs: { [string]: any } = {}

local function toast(msg: string, good: boolean?)
	if msg ~= "" then
		UI.toast(msg, if good == false then DOWN elseif good then UP else nil)
	end
end

local function ask(action: string, args: any?): { [string]: any }?
	local r = call
	if not r or busy then
		return nil
	end
	busy = true
	local ok, res = pcall(function()
		return r:InvokeServer(action, args)
	end)
	busy = false
	if not ok or type(res) ~= "table" then
		toast("The market isn't answering, try again", false)
		return nil
	end
	if type(res.state) == "table" then
		st = res.state
		stAt = os.clock()
	end
	if res.msg then
		toast(res.msg, res.ok)
	end
	if res.ok then
		Audio.click()
	end
	render()
	return res
end

---------------------------------------------------------------------
-- Pieces
---------------------------------------------------------------------
-- the price line of the last hours: green when it ends higher than it began
local function spark(parent: Instance, values: { number }, mult: number, x: number, y: number, w: number, h: number)
	local n = #values
	if n < 2 then
		return
	end
	local stepN = math.max(1, math.floor(n / 22))
	local pts = {}
	for i = 1, n, stepN do
		table.insert(pts, values[i] * mult)
	end
	if pts[#pts] ~= values[n] * mult then
		table.insert(pts, values[n] * mult)
	end
	local lo, hi = math.huge, -math.huge
	for _, v in pts do
		lo = math.min(lo, v)
		hi = math.max(hi, v)
	end
	local span = math.max(hi - lo, 1e-6)
	local col = if pts[#pts] >= pts[1] then UP else DOWN
	local thick = q(4, 2)
	local holder = new("Frame", { Name = "Line", BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 2, Parent = parent })
	local function at(i: number): Vector2
		return Vector2.new((i - 1) / (#pts - 1) * w, h - (pts[i] - lo) / span * h)
	end
	for i = 1, #pts - 1 do
		local a, b = at(i), at(i + 1)
		local d = b - a
		local m = (a + b) / 2
		new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(m.X, m.Y),
			Size = UDim2.fromOffset(d.Magnitude + 1, thick),
			Rotation = math.deg(math.atan2(d.Y, d.X)),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = holder,
		})
	end
end

local function closeModal()
	if modal then
		modal.back:Destroy()
		modal = nil
	end
end

-- a smaller window over the market: `body` is the room under its grey line, w x h drawing px
local function openModal(title: string, sub: string, h: number, icon: string): (any, number)
	closeModal()
	local m = Pack.sheet(gui :: any, title, sub, 560, h + 86, 72, closeModal, { Accent = "orange", Icon = icon })
	modal = m
	local body = new("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 72), Size = UDim2.new(1, -40, 0, h), Parent = m.card })
	return body, m.card.Size.X.Offset - 40
end

local function wrapped(words: string, size: number, props: { [string]: any }): any
	local base: { [string]: any } = { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }
	for k, v in props do
		base[k] = v
	end
	return Pack.text(words, size, 0, base)
end

local function itemModal(it: { [string]: any })
	local s = st
	if not s then
		return
	end
	local net = math.floor(it.value * (1 - s.fee))
	local deliver = it.cond == "Showroom" and not it.owned
	local body = openModal(Cars.upper(carName(it.car)), condName(it.cond), 176, "cars")
	UI.classBadgeFor(it.car, nil, { Height = 24, Position = UDim2.fromOffset(2, 8), Parent = body })
	line(money(it.value), 24, { TextColor3 = Pack.MONEY, Position = UDim2.fromOffset(84, 0), Size = UDim2.new(1, -84, 0, 32), Parent = body })
	local profit = it.value - it.paid
	line(("%s · paid %s"):format(if it.paid > 0 then pct(profit / it.paid) else "+0%", money(it.paid)), 14, { TextColor3 = if profit >= 0 then UP else DOWN, Position = UDim2.fromOffset(84, 32), Size = UDim2.new(1, -84, 0, 20), Parent = body })
	line(("Market sale pays %s after the %d%% fee."):format(money(net), math.floor(s.fee * 100 + 0.5)), 12.5, { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Position = UDim2.fromOffset(2, 62), Size = UDim2.new(1, -4, 0, 20), Parent = body })
	if deliver then
		line("Showroom units can be delivered: the car joins your garage.", 12.5, { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Position = UDim2.fromOffset(2, 86), Size = UDim2.new(1, -4, 0, 20), Parent = body })
	end
	local sellB, sellW = Pack.button("go", "SELL " .. money(net), 16, { Name = "Sell", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(if deliver then 0.5 else 1, if deliver then -6 else 0, 0, 46), Parent = body })
	sellW.Size = UDim2.new(1, -16, 1, 0)
	sellW.Position = UDim2.fromOffset(8, 0)
	Pack.fitLine(sellW, function()
		return Pack.textSize(16)
	end, 10)
	sellB.Activated:Connect(function()
		closeModal()
		ask("sell", { u = it.u })
	end)
	if deliver then
		local del = Pack.button("dark", "TAKE DELIVERY", 16, { Name = "Deliver", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0.5, -6, 0, 46), Parent = body })
		del.Activated:Connect(function()
			closeModal()
			ask("redeem", { u = it.u })
		end)
	end
end

local function requestsModal()
	local s = st
	if not s then
		return
	end
	local hours = math.floor((s.resetIn or 0) / 3600)
	local body, w = openModal("REQUESTS", ("Buyers pay a premium for these. New ones in %dh."):format(hours), math.max(#s.requests, 1) * 64, "bag")
	for i, r in s.requests do
		local row = Pack.piece("tile", 2.5, { Name = "Row", Position = UDim2.fromOffset(0, (i - 1) * 64), Size = UDim2.new(1, 0, 0, 58), Parent = body })
		line(carName(r.car), 15, { Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(w - 150, 22), Parent = row })
		line(condName(r.cond), 12, { TextColor3 = condColor(r.cond), Position = UDim2.fromOffset(12, 29), Size = UDim2.fromOffset(74, 18), Parent = row })
		line(("or better · pays %s"):format(money(r.pay)), 12, { TextColor3 = Pack.MONEY, Position = UDim2.fromOffset(90, 29), Size = UDim2.fromOffset(w - 228, 18), Parent = row })
		local have = false
		for _, it in s.stash do
			if it.car == r.car and (COND[it.cond] and COND[r.cond]) then
				local ri, ii = 0, 0
				for k, c in M.Conditions do
					if c.Id == r.cond then
						ri = k
					end
					if c.Id == it.cond then
						ii = k
					end
				end
				if ii >= ri then
					have = true
				end
			end
		end
		if r.done then
			line("DONE", 15, { TextColor3 = UP, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.47, 0), Size = UDim2.fromOffset(110, 24), Parent = row })
		elseif have then
			local b = Pack.button("go", "FILL", 15, { Name = "Fill", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.47, 0), Size = UDim2.fromOffset(116, 40), Parent = row })
			b.Activated:Connect(function()
				closeModal()
				ask("fulfil", { i = r.i })
			end)
		else
			line("NEED IT", 13, { TextColor3 = GREY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.47, 0), Size = UDim2.fromOffset(110, 24), Parent = row })
		end
	end
end

local function scroller(props: { [string]: any }): any
	local base: { [string]: any } = { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = q(10, 5), ScrollBarImageColor3 = Pack.SCROLL, ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new() }
	for k, v in props do
		base[k] = v
	end
	return new("ScrollingFrame", base)
end

local function stallsModal()
	local s = st
	if not s then
		return
	end
	local n = #s.stash
	local body, w = openModal("STALLS", ("Instant sale at the market value, minus the %d%% fee (more hype, lower fee)."):format(math.floor(s.fee * 100 + 0.5)), math.clamp(n, 1, if Pack.phone then 3 else 5) * 62, "shop")
	if n == 0 then
		wrapped("Your stash is empty: buy something in Listings.", 14, { Position = UDim2.fromOffset(2, 8), Size = UDim2.new(1, -4, 0, 44), Parent = body })
		return
	end
	local list = scroller({ Size = UDim2.fromScale(1, 1), ScrollBarThickness = 5, CanvasSize = UDim2.fromOffset(0, n * 62), Parent = body })
	for i, it in s.stash do
		local row = Pack.piece("tile", 2.5, { Name = "Row", Position = UDim2.fromOffset(0, (i - 1) * 62), Size = UDim2.new(1, -12, 0, 56), Parent = list })
		UI.classBadgeFor(it.car, nil, { Height = 18, Position = UDim2.fromOffset(12, 8), Parent = row })
		line(carName(it.car), 14.5, { Position = UDim2.fromOffset(70, 6), Size = UDim2.fromOffset(w - 250, 22), Parent = row })
		local profit = it.value - it.paid
		line(condName(it.cond), 12, { TextColor3 = condColor(it.cond), Position = UDim2.fromOffset(12, 29), Size = UDim2.fromOffset(74, 18), Parent = row })
		line(if it.paid > 0 then pct(profit / it.paid) else "", 12, { TextColor3 = if profit >= 0 then UP else DOWN, Position = UDim2.fromOffset(90, 29), Size = UDim2.fromOffset(80, 18), Parent = row })
		local b, word = Pack.button("go", "SELL " .. money(math.floor(it.value * (1 - s.fee))), 14, { Name = "Sell", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.47, 0), Size = UDim2.fromOffset(152, 40), Parent = row })
		word.Size, word.Position = UDim2.new(1, -14, 1, 0), UDim2.fromOffset(7, 0)
		Pack.fitLine(word, function()
			return Pack.textSize(14)
		end, 10)
		b.Activated:Connect(function()
			ask("sell", { u = it.u })
			task.defer(function()
				if modal then
					stallsModal()
				end
			end)
		end)
	end
end

local function flipModal()
	local s = st
	if not s then
		return
	end
	local body = openModal("FLIP-OFF", "Flip-off vs Slick Vinny", 160, "trophy")
	wrapped("Three minutes. Whoever makes the most profit from flips wins. Vinny is fast, but he gets greedy. Beat him for a cash prize and a hype point.", 13.5, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 0, 68), Parent = body })
	line(("Record: %d wins · lifetime profit %s"):format(s.wins or 0, money(s.profit or 0)), 13.5, { Position = UDim2.fromOffset(2, 76), Size = UDim2.new(1, -4, 0, 20), Parent = body })
	local label = if s.flip then "RUNNING" elseif (s.flipReadyIn or 0) > 0 then ("READY IN %ds"):format(s.flipReadyIn) else "START FLIP-OFF"
	local can = not s.flip and (s.flipReadyIn or 0) <= 0
	local b, word = Pack.button(if can then "go" else "dark", label, 18, { Name = "Start", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 50), Parent = body })
	if can then
		b.Activated:Connect(function()
			closeModal()
			ask("flipoff")
		end)
	else
		word.TextColor3 = GREY
	end
end

local function helpModal()
	local body = openModal("CAR MARKET", "How the market works", 140, "coin")
	wrapped("• Cars trade like stocks. Prices move every " .. M.TickSeconds .. " s and jump on news.\n• Tap BUY for the asking price. Hold BUY to lowball: a cheaper deal, or the seller walks.\n• Sell to the market in Stalls (minus fees), or to a buyer's offer (no fee).\n• Requests pay a premium for a car in a condition or better.\n• Good flips raise your hype: better offers, lower fees.\n• Showroom units can be delivered to your garage.", 12.5, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), TextColor3 = Pack.WHITE, Parent = body })
end

---------------------------------------------------------------------
-- The window
---------------------------------------------------------------------
local function build()
	refs = {}
	win = Pack.open(gui :: any, "CAR MARKET", function()
		MarketUI.close()
	end, nil, { Accent = "orange", Icon = "coin" })
	local frame, page, W = win.frame, win.page, win.w
	-- the title bar: how it works, the money
	local help = Pack.button("dark", "?", q(40, 20), { Name = "Help", Position = UDim2.fromOffset(win.free + q(6, 3), q(14, 4)), Size = UDim2.fromOffset(q(70, 38), q(68, 36)), ZIndex = 3, Parent = frame })
	help.Activated:Connect(function()
		Audio.click()
		helpModal()
	end)
	local room = frame.Size.X.Offset - win.free - q(90, 46) - q(126, 58)
	refs.cash = line("$0", q(34, 17), { Name = "Cash", TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -q(126, 58), 0, q(26, 10)), Size = UDim2.fromOffset(math.min(room, q(420, 200)), q(44, 24)), ZIndex = 3, Parent = frame }, q(6, 3))

	-- the news line
	local y, h = 0, q(38, 19)
	refs.live = line("LIVE", q(22, 12), { TextColor3 = DOWN, Position = UDim2.fromOffset(2, y), Size = UDim2.fromOffset(q(64, 34), h), Parent = page })
	refs.newsTag = Pack.text("", q(22, 12), 0, { TextXAlignment = LEFT, Position = UDim2.fromOffset(q(70, 37), 0), Size = UDim2.fromOffset(q(420, 210), h), Parent = page })
	refs.newsText = line("", q(22, 12), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Size = UDim2.fromOffset(10, h), Parent = page })
	local function news()
		local x = q(70, 37) + refs.newsTag.TextBounds.X / math.max(win.scale.Scale, 0.01) + q(14, 7)
		refs.newsText.Position = UDim2.fromOffset(x, 0)
		refs.newsText.Size = UDim2.fromOffset(math.max(20, W - x), h)
	end
	refs.newsTag:GetPropertyChangedSignal("TextBounds"):Connect(news)
	news()
	y += h + q(8, 3)

	-- the three tiles
	local gap, th = q(16, 8), q(88, 42)
	local each = math.floor((W - 2 * gap) * 0.31)
	local function tab(i: number, title: string, icon: string, open: () -> ()): any
		local tw = if i < 3 then each else W - 2 * (each + gap)
		local b = Pack.piece("tile", nil, { Name = title, Position = UDim2.fromOffset((i - 1) * (each + gap), y), Size = UDim2.fromOffset(tw, th), Parent = page }, "ImageButton")
		Pack.icon(icon, q(48, 24), { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, q(16, 8), 0.47, 0), ZIndex = 2, Parent = b })
		local x = q(80, 39)
		line(title, q(26, 14), { Position = UDim2.fromOffset(x, q(12, 4)), Size = UDim2.fromOffset(tw - x - q(14, 7), q(34, 18)), ZIndex = 2, Parent = b })
		local sub = line("", q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Position = UDim2.fromOffset(x, q(46, 21)), Size = UDim2.fromOffset(tw - x - q(14, 7), q(28, 15)), ZIndex = 2, Parent = b })
		b.Activated:Connect(function()
			Audio.click()
			open()
		end)
		return sub
	end
	refs.reqSub = tab(1, "Requests", "bag", requestsModal)
	refs.stallSub = tab(2, "Stalls", "shop", stallsModal)
	refs.flipSub = tab(3, "Flip-off", "trophy", flipModal)
	y += th + q(12, 5)

	-- the offer
	refs.offer = Pack.piece("tile", nil, { Name = "Offer", Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(W, th), Parent = page })
	y += th + q(12, 4)

	-- the two columns
	local leftW = math.floor((W - gap) * q(0.54, 0.58))
	local rightX, rightW = leftW + gap, W - leftW - gap
	local headH = q(36, 18)
	refs.listHead = line("Listings", q(26, 14), { Position = UDim2.fromOffset(2, y), Size = UDim2.fromOffset(leftW * 0.4, headH), Parent = page })
	line(if UI.isTouch then "Tap to buy · hold to lowball" else "Click to buy · hold to lowball", q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(leftW - q(20, 10), y), Size = UDim2.fromOffset(leftW * 0.56, headH), Parent = page })
	refs.stashHead = line("Stash", q(26, 14), { Position = UDim2.fromOffset(rightX + 2, y), Size = UDim2.fromOffset(rightW * 0.42, headH), Parent = page })
	refs.hype = line("", q(20, 11), { TextColor3 = Pack.ACCENTS.orange, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(W - q(20, 10), y), Size = UDim2.fromOffset(rightW * 0.28, headH), Parent = page })
	refs.fees = line("", q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(W - q(20, 10) - rightW * 0.3, y), Size = UDim2.fromOffset(rightW * 0.24, headH), Parent = page })
	y += headH + q(4, 2)
	refs.list = scroller({ Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(leftW, win.h - y), Parent = page })
	refs.stash = scroller({ Position = UDim2.fromOffset(rightX, y), Size = UDim2.fromOffset(rightW, win.h - y), Parent = page })
	refs.leftW, refs.rightW = leftW, rightW
end

local function clear(f: Instance)
	for _, ch in f:GetChildren() do
		ch:Destroy()
	end
end

local ROW_H = q(104, 54)
local function listingRow(parent: Instance, l: { [string]: any }, y: number, w: number)
	local row = Pack.piece("tile", nil, { Name = "Listing", Position = UDim2.fromOffset(2, y), Size = UDim2.fromOffset(w, ROW_H - q(12, 6)), Parent = parent })
	local pad, buyW, askW = q(18, 9), q(150, 66), q(170, 76)
	local textW = w - buyW - askW - q(50, 25)
	-- (2026-11-03) the car's class badge before its name
	local bh = q(30, 15)
	UI.classBadgeFor(l.car, nil, { Height = bh, Position = UDim2.fromOffset(pad, q(12, 6)), ZIndex = 2, Parent = row })
	local bx = pad + math.floor(bh * 2.75) + q(12, 6)
	line(carName(l.car), q(24, 13), { Position = UDim2.fromOffset(bx, q(10, 5)), Size = UDim2.fromOffset(textW - bx + pad, q(34, 17)), ZIndex = 2, Parent = row })
	local cw = q(104, 54)
	line(condName(l.cond), q(20, 11), { TextColor3 = condColor(l.cond), Position = UDim2.fromOffset(pad, q(48, 26)), Size = UDim2.fromOffset(cw, q(30, 15)), ZIndex = 2, Parent = row })
	line("Mkt " .. money(l.mkt), q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Position = UDim2.fromOffset(pad + cw + q(8, 4), q(48, 26)), Size = UDim2.fromOffset(textW - cw - q(8, 4), q(30, 15)), ZIndex = 2, Parent = row })
	-- the asking price, and how far it is from the market value: red when you'd pay over, green for a deal
	local diff = if l.mkt > 0 then l.ask / l.mkt - 1 else 0
	local ax = w - buyW - q(26, 13)
	line(money(l.ask), q(28, 14.5), { TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(ax, q(8, 4)), Size = UDim2.fromOffset(askW, q(36, 18)), ZIndex = 2, Parent = row })
	line(pct(diff), q(20, 11), { TextColor3 = if diff > 0 then DOWN else UP, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(ax, q(48, 26)), Size = UDim2.fromOffset(askW * 0.5, q(30, 15)), ZIndex = 2, Parent = row })
	line(("★%.1f"):format(l.rating), q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(ax - askW * 0.5, q(48, 26)), Size = UDim2.fromOffset(askW * 0.48, q(30, 15)), ZIndex = 2, Parent = row })
	local buy = Pack.button("go", "BUY", q(28, 15), { Name = "Buy", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(12, 6), 0.47, 0), Size = UDim2.fromOffset(buyW, q(72, 38)), ZIndex = 2, Parent = row })
	-- hold progress (the bar along the row's foot, only while BUY is held)
	local back, bar = Pack.bar({ Name = "Hold", Accent = "orange", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, pad, 1, -q(8, 4)), Size = UDim2.new(1, -buyW - pad - q(26, 13), 0, q(10, 5)), Visible = false, ZIndex = 4, Parent = row }, Pack.K * 0.6)
	bar.ZIndex = 5
	local downAt: number? = nil
	local tw: Tween? = nil
	buy.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			downAt = os.clock()
			holding = true
			back.Visible = true
			bar.Size = UDim2.fromScale(0, 1)
			local t = TweenService:Create(bar, TweenInfo.new(HOLD, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) })
			tw = t
			t:Play()
		end
	end)
	buy.InputEnded:Connect(function(input: InputObject)
		if downAt and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			local held = os.clock() - downAt
			downAt = nil
			holding = false
			if tw then
				tw:Cancel()
			end
			back.Visible = false
			ask("buy", { lid = l.lid, lowball = held >= HOLD })
		end
	end)
end

local CARD_H = q(168, 84)
local function stashCard(parent: Instance, it: { [string]: any }, x: number, y: number, w: number, hist: { number }?)
	local pad, condW = q(16, 8), q(104, 54)
	local card = Pack.piece("tile", nil, { Name = "Stash", Position = UDim2.fromOffset(x + 2, y), Size = UDim2.fromOffset(w, CARD_H - q(12, 6)), Parent = parent }, "ImageButton")
	line(carName(it.car), q(21, 11.5), { Position = UDim2.fromOffset(pad, q(8, 4)), Size = UDim2.fromOffset(w - 2 * pad, q(30, 15)), ZIndex = 2, Parent = card })
	line(money(it.value), q(28, 14.5), { TextColor3 = Pack.MONEY, Position = UDim2.fromOffset(pad, q(38, 19)), Size = UDim2.fromOffset(w - 2 * pad, q(36, 18)), ZIndex = 2, Parent = card })
	line(condName(it.cond), q(20, 11), { TextColor3 = condColor(it.cond), TextXAlignment = RIGHT, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(w - pad, q(111, 56)), Size = UDim2.fromOffset(condW, q(30, 15)), ZIndex = 2, Parent = card })
	local profit = it.value - it.paid
	line(("%s · paid %s"):format(if it.paid > 0 then pct(profit / it.paid) else "+0%", money(it.paid)), q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = if profit >= 0 then UP else DOWN, Position = UDim2.fromOffset(pad, q(76, 38)), Size = UDim2.fromOffset(w - 2 * pad, q(30, 15)), ZIndex = 2, Parent = card })
	if hist then
		spark(card, hist, if COND[it.cond] then COND[it.cond].Mult else 1, pad, q(112, 57), w - 2 * pad - condW - q(8, 4), q(28, 13))
	end
	card.Activated:Connect(function()
		Audio.click()
		itemModal(it)
	end)
end

local function renderOffer(s: { [string]: any })
	local f = refs.offer :: Frame
	clear(f)
	refs.offerSub = nil
	local W = win.w
	local pad = q(20, 10)
	local o = s.offer
	if not o then
		line(if #s.stash > 0 then "No offers right now: buyers drop by every so often." else "Buy a car in Listings: buyers will start making offers on your stash.", q(22, 12), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Position = UDim2.fromOffset(pad, 0), Size = UDim2.new(1, -2 * pad, 0.94, 0), ZIndex = 2, Parent = f })
		return
	end
	local bw, bh = q(170, 88), q(64, 34)
	local room = W - 2 * bw - q(70, 36)
	line(("Offer %s · %s"):format(money(o.amount), carName(o.car)), q(26, 14), { Position = UDim2.fromOffset(pad, q(10, 4)), Size = UDim2.fromOffset(room, q(34, 18)), ZIndex = 2, Parent = f })
	refs.offerSub = line("", q(20, 11), { FontFace = Pack.FONT_BOLD, TextColor3 = GREY, Position = UDim2.fromOffset(pad, q(46, 21)), Size = UDim2.fromOffset(room, q(28, 15)), ZIndex = 2, Parent = f })
	refs.offerInfo = { rating = o.rating, worth = o.worth, left = o.left, amount = o.amount }
	local pass = Pack.button("red", "PASS", q(26, 14), { Name = "Pass", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -bw - q(28, 14), 0.47, 0), Size = UDim2.fromOffset(bw, bh), ZIndex = 2, Parent = f })
	local sell = Pack.button("go", "SELL", q(26, 14), { Name = "Sell", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -q(14, 7), 0.47, 0), Size = UDim2.fromOffset(bw, bh), ZIndex = 2, Parent = f })
	pass.Activated:Connect(function()
		ask("pass")
	end)
	sell.Activated:Connect(function()
		ask("accept")
	end)
end

local tickLabels: () -> ()

render = function()
	local s = st
	if not s or not win then
		return
	end
	if holding then
		dirty = true
		return
	end
	dirty = false
	refs.cash.Text = money(s.cash)
	local n = s.news
	refs.newsTag.Text = (n.tag or "") .. (if n.up then " ▲" else " ▼")
	refs.newsTag.TextColor3 = if n.up then UP else DOWN
	refs.newsText.Text = n.text or ""
	local open = 0
	for _, r in s.requests do
		if not r.done then
			open += 1
		end
	end
	refs.reqSub.Text = if open > 0 then ("%d open · new daily"):format(open) else ("all done · new in %dh"):format(math.floor((s.resetIn or 0) / 3600))
	refs.stallSub.Text = ("Sell to the market · %d%% fee"):format(math.floor(s.fee * 100 + 0.5))
	if not s.flip then
		refs.flipSub.Text = if (s.flipReadyIn or 0) > 0 then ("vs Slick Vinny · ready in %ds"):format(s.flipReadyIn) else "vs Slick Vinny · 3 min"
	end
	renderOffer(s)

	-- listings
	local list = refs.list :: ScrollingFrame
	clear(list)
	for i, l in s.listings do
		listingRow(list, l, (i - 1) * ROW_H + 2, refs.leftW - q(24, 12))
	end
	list.CanvasSize = UDim2.fromOffset(0, #s.listings * ROW_H)

	-- stash
	refs.stashHead.Text = ("Stash  %d/%d"):format(#s.stash, s.slots)
	refs.fees.Text = ("%d%% fees"):format(math.floor(s.fee * 100 + 0.5))
	refs.hype.Text = ("HYPE %d/%d"):format(s.hype, s.hypeMax)
	local grid = refs.stash :: ScrollingFrame
	clear(grid)
	local gap = q(12, 6)
	local cw = math.floor((refs.rightW - q(24, 12) - gap) / 2)
	for i, it in s.stash do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		stashCard(grid, it, col * (cw + gap), row * CARD_H + 2, cw, s.hist[it.car])
	end
	if #s.stash == 0 then
		wrapped("Nothing here yet. Buy low in Listings, sell high.", q(22, 12), { Position = UDim2.fromOffset(4, q(10, 5)), Size = UDim2.fromOffset(refs.rightW - q(30, 15), q(70, 36)), Parent = grid })
	end
	grid.CanvasSize = UDim2.fromOffset(0, math.ceil(#s.stash / 2) * CARD_H)
	tickLabels()
end

-- countdowns between server pushes (offer timer, flip-off clock)
tickLabels = function()
	local s = st
	if not s or not MarketUI.isOpen or not win then
		return
	end
	local gone = os.clock() - stAt
	local info = refs.offerInfo
	if s.offer and info and refs.offerSub and refs.offerSub.Parent then
		local left = math.max(0, math.ceil(info.left - gone))
		refs.offerSub.Text = ("★%.1f buyer · worth %s · %ds"):format(info.rating, money(info.worth), left)
		if left <= 0 then
			s.offer = nil
			render()
		end
	end
	local f = s.flip
	if f then
		local left = math.max(0, math.ceil(f.left - gone))
		refs.flipSub.Text = ("You %s vs Vinny %s · %d:%02d"):format(money(f.mine), money(f.vinny), left // 60, left % 60)
	end
	if dirty and not holding then
		render()
	end
end

---------------------------------------------------------------------
-- Open / close
---------------------------------------------------------------------
function MarketUI.open()
	if MarketUI.isOpen or not gui then
		return
	end
	MarketUI.isOpen = true
	gui.Enabled = true
	build()
	render()
	task.spawn(function()
		local res = ask("open")
		if not res then
			MarketUI.close()
		end
	end)
end

function MarketUI.close()
	if not MarketUI.isOpen then
		return
	end
	MarketUI.isOpen = false
	holding = false -- (closed with BUY held: the next opening must draw)
	closeModal()
	if win then
		win.back:Destroy()
		win = nil
	end
	if gui then
		gui.Enabled = false
	end
	local r = call
	if r then
		task.spawn(function()
			pcall(function()
				r:InvokeServer("close")
			end)
		end)
	end
end

function MarketUI.toggle()
	if MarketUI.isOpen then
		MarketUI.close()
	else
		MarketUI.open()
	end
end

function MarketUI.init()
	gui = new("ScreenGui", { Name = "MarketUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 40, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes")
		call = remotes:WaitForChild("MarketCall") :: RemoteFunction
		local pushEv = remotes:WaitForChild("MarketPush") :: RemoteEvent
		pushEv.OnClientEvent:Connect(function(state: any)
			if type(state) ~= "table" then
				return
			end
			st = state
			stAt = os.clock()
			local fr = state.flipResult
			if type(fr) == "table" then
				if fr.won then
					toast(("You beat Slick Vinny! +%s"):format(money(fr.prize)), true)
				else
					toast(("Vinny wins this one: %s vs your %s"):format(money(fr.vinny), money(fr.mine)), false)
				end
			end
			if state.newOffer then
				Audio.click()
			end
			if MarketUI.isOpen then
				render()
			end
		end)
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.K then
			MarketUI.toggle()
		end
	end)
	-- (a phone's window has another width after a turn of the screen: draw it again)
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if MarketUI.isOpen and win then
				closeModal()
				win.back:Destroy()
				holding = false
				build()
				render()
			end
		end)
	end
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.5 then
			acc = 0
			tickLabels()
		end
	end)
end

return MarketUI
