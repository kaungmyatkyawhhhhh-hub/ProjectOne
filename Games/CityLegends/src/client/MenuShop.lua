--[[
	MenuShop (client): the shop page of the main menu (owner, 24 Dec 2026: "the best visuals in the shop for the player to
	buy too"; the study, the drawing and why each thing stands where it does: vault "City Legends/2026-12-24 Money plan -
	passes, products, prices.md"). One page that slides sideways: TOP, CARS, CASH, EXTRAS; a tab jumps to its place.
	Built when it is opened, gone when it is closed.

	  * The biggest card is the one gold card and shows the best thing this player can still buy: all 3 passes, else the
	    Launch Edition, else the dearest pass he doesn't own, else the Starter Pack. What he owns goes to the end.
	  * What is for sale, prices, owned or not: ShopItems. A thing without an id has no card, a part without cards no tab.
	  * Every "% less", "% more" and BEST VALUE is worked out from the prices Roblox gives this player. No clocks, no "was".
	  * One green price (26 Dec, vault "Colour that guides the eye"): the gold card's, then the card pressed last; the others are
	    dark with a green number. A bought Starter Pack whose car isn't picked yet goes first.
	  * The whole card is the button. The small gift button buys the pass for somebody else (GiftUI).
	  * The import crates (cash) keep their own screen, CrateShopUI: the last tab.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Shop = require(Shared:WaitForChild("Shop"))
local Cars = require(Shared:WaitForChild("Cars"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local UI = require(script.Parent:WaitForChild("UI"))
local Items = require(script.Parent:WaitForChild("ShopItems"))
local GiftUI = require(script.Parent:WaitForChild("GiftUI"))
local CrateShopUI = require(script.Parent:WaitForChild("CrateShopUI"))
local CrateOpening = require(script.Parent:WaitForChild("CrateOpening"))

local MenuShop = {}
local ONE_GREEN = true -- false = every price is green
local player = Players.LocalPlayer
local PHONE = Pack.phone

MenuShop.ART = Items.ART

local function q(pc: number, ph: number): number
	return if PHONE then ph else pc
end
local GREY = Color3.fromRGB(176, 184, 198)
local DIM = Color3.fromRGB(112, 112, 112) -- (an owned thing's photo)

-- what each thing says. line: under its name; big: over its name in gold; sub: on the big card, under the title
local SAYS: { [string]: { line: string, big: string?, sub: string? } } = {
	cash2x = { line = "Driving, cut-ups, driving jobs", big = "2X", sub = "Yours for good" },
	doublepay = { line = "Jobs only. Adds to 2x Cash", big = "2X", sub = "Yours for good" },
	vip = { line = "+20% cash, VIP parking, name tag", sub = "Yours for good" },
	starter = { line = UI.formatCash(Config.StarterPackCash) .. " + 1 of 3 cars", sub = "Only once" },
	garage = { line = "One more car at your house", big = "+1" },
	boost = { line = "Runs only while you play" },
	bigbag = { line = "+20% room in every robbery", big = "+20%" },
	mostwanted = { line = "Your price in gold. Looks only" },
	calltruck = { line = "Now, for everybody on this server" },
}

local function badge(parent: any, words: string, props: { [string]: any }): any
	local b = Pack.piece("badge", q(3.4, 1.8), { Name = "Tag", Rotation = -5, AnchorPoint = Vector2.new(1, 0), ZIndex = 6 })
	for k, v in props do
		b[k] = v
	end
	b.Parent = parent
	local t = Pack.text(words, q(20, 10.5), 0, { Name = "Word", Position = UDim2.fromScale(0.05, 0), Size = UDim2.fromScale(0.9, 1), ZIndex = 7, Parent = b })
	Pack.fitLine(t, function()
		return Pack.textSize(q(20, 10.5))
	end, 7)
	return b
end

-- M = the menu (MainMenu): window, focus, openClaim, onStore ... ; tab = "CASH": open there
function MenuShop.open(M: any, tab: string?)
	local win = M.window("SHOP")
	local page, frame = win.page, win.frame
	local new = Pack.new
	local green: any = nil -- the item with the green price
	local greenOf: { [string]: any } = {} -- tab -> the one it starts with
	local conns: { RBXScriptConnection } = {}
	local paints: { () -> () } = {} -- (run again when a price comes in or something is bought)
	local function repaint()
		if green and Items.state(green) == "OWNED" then -- (bought: the next one a player can buy)
			green = greenOf.TOP
			for _, item in { greenOf.TOP, greenOf.CASH } do
				if Items.state(item) ~= "OWNED" then
					green = item
					break
				end
			end
		end
		if frame.Parent then
			for _, f in paints do
				f()
			end
		end
	end
	-- (1 Jan 2027) twenty prices known at once drew the whole page twenty times: once is enough
	local due = false
	local function repaintSoon()
		if not due then
			due = true
			task.defer(function()
				due = false
				repaint()
			end)
		end
	end
	frame.Destroying:Connect(function()
		for _, c in conns do
			c:Disconnect()
		end
	end)
	for _, attr in Items.WATCH do
		table.insert(conns, player:GetAttributeChangedSignal(attr):Connect(repaint))
	end

	local function buy(item: any)
		local st = Items.state(item)
		if st ~= "OWNED" then
			green = item
			repaint()
		end
		if st == "PICK YOUR CAR" then
			M.openClaim()
		elseif st == "OWNED" then
			UI.toast(item.name .. ": you own it", Pack.MONEY)
		elseif st == "NEED A HOUSE" then
			UI.toast("Garage Space: place a house with room for one more space first (Menu > Houses)")
		else
			Items.buy(item, "store")
		end
	end

	-- the slider
	local edge = q(6, 3) -- (room for the outlines, which a scrolling frame cuts off)
	local W, H = win.w, win.h
	local gap, part = q(16, 8), q(20, 12)
	local scroll = new("ScrollingFrame", {
		Name = "Slide",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(-edge, -edge),
		Size = UDim2.fromOffset(W + 2 * edge, H + 2 * edge),
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1, -- (at 0 thickness a turned window still draws it, as a broken white line)
		ZIndex = 2,
		Parent = page,
	})

	-- (a sale tag has nothing to say on a thing you own)
	local function once(item: any, tag: any)
		table.insert(paints, function()
			tag.Visible = Items.state(item) ~= "OWNED"
		end)
	end

	-- the price at a card's foot (a picture: the whole card is what you press)
	local function priceTag(item: any, parent: any, size: number, x: number, y: number, w: number, h: number): any
		local gift = if Items.PASS[item.key] then Items.of("gift_" .. item.key) else nil
		local giftW = if gift then q(76, 46) else 0
		local tag = Pack.piece("go", nil, { Name = "Price", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w - (if gift then giftW + q(10, 7) else 0), h), ZIndex = 4, Parent = parent })
		local word = Pack.text("...", size, 0, { Name = "Word", ZIndex = 5, Parent = tag })
		local shown, look, failed = "", "go", false
		local function paint()
			local st = Items.state(item)
			local price = Items.known(item)
			local words = st or (if price then Items.ROBUX .. " " .. M.comma(price) elseif failed then "UNAVAILABLE" else "...")
			local now = if (st and st ~= "PICK YOUR CAR") or words == "UNAVAILABLE" then "off" elseif ONE_GREEN and item ~= green then "dark" else "go"
			if now ~= look then
				look = now
				Pack.paint(tag, now)
				word.TextColor3 = if now == "dark" then Pack.MONEY else Pack.WHITE
			end
			if words ~= shown then
				shown = words
				word.Text = words
				word.TextSize = Pack.textSize(if #words > 9 then size * 0.66 else size)
			end
			local photo = parent:FindFirstChild("Photo")
			if photo and photo:IsA("ImageLabel") then
				photo.ImageColor3 = if st == "OWNED" then DIM else Pack.WHITE
			end
		end
		table.insert(paints, paint)
		paint()
		Items.price(item, function(price)
			failed = price == nil
			repaintSoon()
		end)
		if gift then
			local g = new("ImageButton", { Name = "Gift_" .. item.key, BackgroundTransparency = 1, AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w - giftW / 2, y + h / 2), Size = UDim2.fromOffset(math.max(giftW, 50), math.max(h, 50)), ZIndex = 6, Parent = parent })
			local face = Pack.piece("dark", nil, { Name = "Face", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(giftW, h), ZIndex = 6, Parent = g })
			Pack.icon("gift", h * 0.56, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), ZIndex = 7, Parent = face })
			M.focus(g, function()
				GiftUI.open(M, item.key)
			end)
		end
		return tag
	end

	-- a photo that stands in x, y, w, h of a card
	local function photo(parent: any, key: string, x: number, y: number, w: number, h: number)
		local id = MenuShop.ART[key] or ""
		if id ~= "" then
			local img = new("ImageLabel", { Name = "Photo", BackgroundTransparency = 1, Image = id, ScaleType = Enum.ScaleType.Fit, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), ZIndex = 3, Parent = parent })
			Pack.float(img, q(6, 3))
		elseif key == "vip" then
			local pw = math.min(w * 0.76, h * 2.3)
			local plate = Pack.piece("vip", nil, { Name = "Photo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w / 2, y + h * 0.54), Size = UDim2.fromOffset(pw, pw * 0.42), ZIndex = 3, Parent = parent })
			Pack.text("YGN-6", pw * 0.08, 0, { Position = UDim2.fromScale(0, 0.08), Size = UDim2.fromScale(1, 0.22), ZIndex = 4, Parent = plate })
			Pack.text("VIP", pw * 0.22, 0, { FontFace = Pack.FONT_WIDE, Position = UDim2.fromScale(0, 0.3), Size = UDim2.fromScale(1, 0.56), ZIndex = 4, Parent = plate })
		else
			local icon = Pack.icon(if key == "boost" then "clock" elseif key == "calltruck" then "cars" elseif key == "launch" then "cars" else "coin", math.min(w, h) * 0.6, { Name = "Photo", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 })
			icon.Position = UDim2.fromOffset(x + w / 2, y + h / 2)
			icon.Parent = parent
		end
	end

	-- one line of words in the middle of a card, smaller instead of cut
	local function line(parent: any, name: string, words: string, size: number, y: number, w: number, color: Color3, outline: number?, left: number?): any
		local t = Pack.text(words, size, outline or 0, { Name = name, TextColor3 = color, TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(left or q(10, 5), y), Size = UDim2.fromOffset(if left then w - left else w - q(20, 10), math.floor(size * 1.35)), ZIndex = 5, Parent = parent })
		Pack.fitLine(t, function()
			return Pack.textSize(size)
		end, q(12, 8))
		return t
	end

	local function card(item: any, x: number, y: number, w: number, h: number, look: any): any
		local b = Pack.card(look, { Name = item.key, Position = UDim2.fromOffset(edge + x, edge + y), Size = UDim2.fromOffset(w, h), ZIndex = 2, Parent = scroll }, "TextButton")
		M.focus(b, function()
			buy(item)
		end)
		return b
	end

	-- a small card: photo, name, one line, price
	local sh = (H - gap) / 2
	local function small(item: any, x: number, y: number, w: number)
		local b = card(item, x, y, w, sh, Pack.LOOK.grey)
		local pad, ph = q(12, 6), q(62, 40)
		local py = sh - ph - q(12, 5)
		-- (clear of the "2X" in the corner)
		local big = SAYS[item.key] and SAYS[item.key].big
		photo(b, item.key, w * (if big then 0.18 else 0.05), q(8, 3), w * (if big then 0.8 else 0.9), py - q(62, 33))
		if item.cash then
			line(b, "Title", UI.formatCash(item.cash), q(30, 17), py - q(44, 22), w, Pack.MONEY, q(7, 4))
			local more = line(b, "Line", "", q(20, 11), py - q(16, 7), w, Pack.GOLD)
			table.insert(paints, function()
				local n = Items.more(item)
				more.Text = if n and n > 0 then n .. "% more" else ""
			end)
		else
			local says = SAYS[item.key]
			line(b, "Title", item.name, q(28, 15), py - q(44, 22), w, Pack.WHITE, q(7, 4))
			local l = line(b, "Line", says.line, q(20, 11), py - q(16, 7), w, Pack.WHITE)
			if says.big then
				Pack.text(says.big, q(48, 24), q(10, 5.5), { Name = "Big", TextColor3 = Pack.GOLD, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(q(16, 8), q(8, 3)), Size = UDim2.fromOffset(w * 0.5, q(54, 27)), ZIndex = 5, Parent = b })
			end
			if item.key == "starter" then
				once(item, badge(b, "ONLY ONCE", { Position = UDim2.new(1, -q(12, 5), 0, q(12, 6)), Size = UDim2.fromOffset(q(130, 68), q(32, 17)) }))
			elseif item.key == "boost" then
				table.insert(paints, function()
					local left = (player:GetAttribute("BoostLeft") :: number?) or 0
					l.Text = if left > 0 then math.ceil(left / 60) .. " min left" else says.line
				end)
			end
		end
		priceTag(item, b, q(32, 17), pad, py, w - 2 * pad, ph)
	end

	-- a big card, the page's whole height. gold: the one at the front
	local BW = q(500, 284)
	local function big(item: any, x: number, gold: boolean)
		local b = card(item, x, 0, BW, H, if gold then Pack.LOOK.gold else Pack.LOOK.grey)
		local left = q(24, 13)
		local key = item.key
		local sub, l1, l2, tag = "", "", "", false
		if key == "launch" then
			local spec = Cars.get(Shop.Launch.car)
			sub = "Ends " .. tostring(os.date("!%A %d %B", Shop.Launch.ends - 1))
			l1 = if spec then spec.Name else ""
			l2 = "Its own paint and a numbered plate"
			if M.data().Owned and M.data().Owned[Shop.Launch.car] then
				l2 = "You own this car: +" .. UI.formatCash(Shop.Launch.cash) .. ", the paint and the plate"
			end
			tag = true
		elseif key == "passes3" then
			sub, l1, tag = "Yours for good", "2x Cash + Double Pay + VIP", true
		else
			sub, l1, tag = SAYS[key].sub or "", SAYS[key].line, key == "starter"
		end
		line(b, "Title", string.upper(item.name), q(40, 23), q(44, 24), BW - (if tag then q(160, 88) else q(16, 8)), Pack.WHITE, q(10, 5.5), left)
		line(b, "Sub", sub, q(22, 12.5), q(86, 45), BW - q(16, 8), if key == "launch" then Pack.GOLD else Pack.MONEY, nil, left)
		photo(b, key, BW * 0.03, q(110, 58), BW * 0.94, q(330, 138))
		line(b, "Line", l1, q(24, 13), q(462, 208), BW, Pack.WHITE)
		local foot = line(b, "Foot", l2, q(19, 11), q(496, 224), BW, GREY)
		local at = { Position = UDim2.new(1, -q(14, 7), 0, q(20, 11)), Size = UDim2.fromOffset(q(148, 82), q(38, 21)) }
		if key == "starter" or key == "launch" then
			once(item, badge(b, "ONLY ONCE", at))
		elseif key == "passes3" then
			local less = badge(b, "", at)
			table.insert(paints, function()
				-- (one by one: what the three cost this player, and how much less the bundle is)
				local sum, all = 0, Items.known(item)
				for k in Items.PASS do
					local p = Items.known(Items.of(k))
					sum = if p and sum then sum + p else nil :: any
					if not sum then
						break
					end
				end
				local off = if sum and all then math.floor((1 - all / sum) * 100) else 0
				less.Visible = off >= 10 and Items.state(item) ~= "OWNED"
				less.Word.Text = "SAVE " .. off .. "%"
				foot.Text = if sum and all and sum > all then "Separately: " .. M.comma(sum) else ""
			end)
			for k in Items.PASS do
				local p = Items.of(k)
				if p then
					Items.price(p, repaintSoon)
				end
			end
		end
		local tagH = q(83, 47)
		local price = priceTag(item, b, q(44, 25), q(16, 9), H - tagH - q(16, 9), BW - q(32, 18), tagH)
		if gold then
			Pack.shine(price)
		end
	end

	-- what stands where
	local tops: { any } = {}
	local hero: any = Items.offered("passes3")
	local launch: any = Items.offered("launch")
	if not hero and launch and not Items.state(launch) then
		hero, launch = launch, nil
	end
	for _, key in { "cash2x", "vip", "doublepay", "starter" } do -- (dearest first)
		local item = Items.offered(key)
		if item and not hero and Items.state(item) ~= "OWNED" then
			hero = item
		end
	end
	local starter: any, boost: any = Items.offered("starter"), Items.offered("boost")
	green = if starter and Items.state(starter) == "PICK YOUR CAR" then starter else hero
	greenOf.TOP = green
	-- (a Starter Pack he has leaves its place to the 2x hour: every card on the first page can be bought)
	local swap = starter and boost and Items.state(starter) == "OWNED"
	for _, key in { "cash2x", "doublepay", "vip", if swap then "boost" else "starter" } do
		local item = Items.offered(key)
		if item and item ~= hero then
			table.insert(tops, item)
		end
	end
	local extras: { any } = {}
	for _, key in { "garage", if swap then "starter" else "boost", "bigbag", "mostwanted", "calltruck" } do
		local item = Items.offered(key)
		if item then
			table.insert(if #tops < 4 then tops else extras, item)
		end
	end
	-- (what is owned goes last, the rest keeps its order)
	local ordered: { any } = {}
	local yours = 0
	for _, owned in { false, true } do
		for _, item in tops do
			if (Items.state(item) == "OWNED") == owned then
				table.insert(ordered, item)
				yours += if owned then 1 else 0
			end
		end
	end

	local x = 0
	-- (everything here is owned already: what can still be bought comes first, these stand at the end under OWNED)
	local spent = hero == nil and #ordered > 0 and yours == #ordered
	local starts: { { name: string, x: number, same: boolean? } } = if spent then {} else { { name = "TOP", x = 0 } }
	-- (1 Jan 2027) the places are known at once, the cards come over the next frames
	local later = Pack.later(scroll)
	local function make(one: () -> ())
		later(function()
			local n = #paints
			one()
			for i = n + 1, #paints do
				paints[i]()
			end
		end)
	end
	-- two rows of small cards from here on
	local function rows(list: { any }, w: number)
		for i, item in list do
			local at = x + math.floor((i - 1) / 2) * (w + gap)
			make(function()
				small(item, at, ((i - 1) % 2) * (sh + gap), w)
			end)
		end
		x += math.ceil(#list / 2) * (w + gap) - gap + part
	end
	if hero then
		big(hero, 0, true)
		x = BW + gap
	end
	local packs: { any } = {}
	for i = #Shop.Cash, 1, -1 do
		local item = Items.offered(Shop.Cash[i].key)
		if item then
			table.insert(packs, item)
		end
	end
	local cols, sw = math.ceil(#ordered / 2), q(378, 200)
	if cols > 0 and not launch and #packs + #extras == 0 then
		sw = math.max(sw, math.floor((W - x + gap) / cols) - gap) -- (nothing after them: they fill the page)
	end
	if not spent then
		rows(ordered, sw)
	end
	local function cars()
		if launch then
			table.insert(starts, { name = "CARS", x = x })
			greenOf.CARS = launch
			local car, at = launch, x
			make(function()
				big(car, at, false)
			end)
			x += BW + part
			launch = nil
		end
	end
	if not (spent and launch and Items.state(launch) == "OWNED") then
		cars()
	end
	if #packs > 0 then
		table.insert(starts, { name = "CASH", x = x })
		greenOf.CASH = packs[1]
		-- the biggest pack stands alone, as high as the page
		local item, w, at = table.remove(packs, 1) :: any, q(378, 200), x
		make(function()
		local b = card(item, at, 0, w, H, Pack.LOOK.grey)
		photo(b, item.key, w * 0.03, q(80, 34), w * 0.94, q(330, 138))
		line(b, "Title", UI.formatCash(item.cash), q(42, 24), q(440, 190), w, Pack.MONEY, q(10, 5.5))
		local more = line(b, "Line", "", q(22, 12), q(480, 210), w, Pack.GOLD)
		line(b, "Foot", "for each Robux", q(19, 11), q(508, 224), w, GREY)
		local best = badge(b, "BEST VALUE", { Position = UDim2.new(1, -q(14, 7), 0, q(20, 11)), Size = UDim2.fromOffset(q(148, 82), q(38, 21)) })
		table.insert(paints, function()
			local mine = Items.more(item)
			local top = mine ~= nil
			for _, p in Shop.Cash do
				local other = Items.of(p.key)
				local n = if other and other ~= item then Items.more(other) else nil
				top = top and (n == nil or n < mine :: number)
			end
			best.Visible = top and (mine :: number) >= 10
			more.Text = if mine and mine > 0 then mine .. "% more cash" else ""
			b.Foot.Visible = more.Text ~= ""
		end)
		priceTag(item, b, q(40, 23), q(14, 7), H - q(83, 47) - q(16, 9), w - q(28, 14), q(83, 47))
		end)
		x += w + gap
		rows(packs, q(316, 168))
	end
	if #extras > 0 then
		table.insert(starts, { name = "EXTRAS", x = x })
		rows(extras, q(316, 168))
	end
	cars()
	if spent then
		table.insert(starts, { name = "OWNED", x = x })
		rows(ordered, q(378, 200))
	end
	local wide = x - part + 2 * edge
	scroll.CanvasSize = UDim2.fromOffset(wide, 0)
	-- (a tab whose page already stands in the last view of the tab before it: no button of its own, it did nothing)
	local last = math.max(0, wide - W - 2 * edge)
	for i = #starts, 2, -1 do
		starts[i].same = starts[i - 1].x >= last
	end
	repaint()

	-- the tabs, in the title bar
	local tabs: { [string]: any } = {}
	local pinned: string? = nil -- (the tab that was pressed, until the page is moved by hand)
	local moving: Tween? = nil
	local put: Vector2? = nil -- (where a tab put the page)
	local function k(): number -- (CanvasPosition counts drawn px)
		return scroll.AbsoluteSize.X / (W + 2 * edge)
	end
	local function light()
		local now = pinned
		if not now then
			for _, s in starts do
				if s.x <= scroll.CanvasPosition.X / math.max(k(), 0.01) + W * 0.45 then
					now = if s.same then now else s.name
				end
			end
		end
		for name, b in tabs do
			local style = if name == now then "pick" else "dark"
			if b:GetAttribute("Look") ~= style then
				b:SetAttribute("Look", style)
				Pack.paint(b, style)
			end
		end
	end
	local function to(name: string, quick: boolean?)
		for _, s in starts do
			if s.name == name then
				pinned = name
				if greenOf[name] and greenOf[name] ~= green then -- (the page you asked for has the one green price)
					green = greenOf[name]
					repaint()
				end
				local goal = Vector2.new(math.clamp(s.x, 0, math.max(0, wide - W - 2 * edge)) * k(), 0)
				put = goal
				if quick then
					scroll.CanvasPosition = goal
				else
					local t = TweenService:Create(scroll, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CanvasPosition = goal })
					moving = t
					t.Completed:Connect(function()
						if moving == t then
							moving = nil
						end
					end)
					t:Play()
				end
				light()
			end
		end
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if not moving and not (put and (scroll.CanvasPosition - put).Magnitude < 2) then
			pinned, put = nil, nil
		end
		light()
	end)
	-- (opened on a tab, the window is still growing: its place again at every size, or the last packs stay cut off)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		if pinned and put and not moving then
			to(pinned, true)
		end
	end)
	local WIDTH = { TOP = q(104, 56), CARS = q(116, 62), CASH = q(116, 62), EXTRAS = q(146, 74), OWNED = q(146, 74), CRATES = q(152, 78) }
	local names: { string } = {}
	if #starts > 1 then
		for _, s in starts do
			if not s.same then
				table.insert(names, s.name)
			end
		end
	end
	table.insert(names, "CRATES")
	local tg = q(8, 4)
	local need = -tg
	for _, n in names do
		need += WIDTH[n] + tg
	end
	local cashW = q(250, 122)
	local xEnd = win.w + 2 * q(32, 14) - q(112, 60) -- (the X begins here)
	local fit = math.min(1, (xEnd - cashW - win.free) / need)
	local tx = win.free
	for _, n in names do
		local w = math.floor(WIDTH[n] * fit)
		local b, word = Pack.button("dark", n, q(24, 12.5), { Name = if n == "CRATES" then "Crates" else "Tab_" .. n, Position = UDim2.fromOffset(tx, q(16, 1)), Size = UDim2.fromOffset(w, q(70, 42)), ZIndex = 4, Parent = frame })
		word.Position, word.Size = UDim2.fromScale(0.06, 0), UDim2.fromScale(0.88, 1)
		Pack.fitLine(word, function()
			return Pack.textSize(q(24, 12.5))
		end, 8)
		if n ~= "CRATES" then
			tabs[n] = b
			M.focus(b, function()
				to(n)
			end)
		else
			-- (not for a player where paid random items are not allowed: server/Crates)
			M.focus(b, function()
				CrateShopUI.open(M.gui(), M.isOpen)
			end)
			b.Visible = CrateShopUI.allowed()
			if b.Visible then
				task.delay(1, CrateOpening.preload) -- (its pictures are there by the time a crate is opened; not in the press's own frame)
			end
			table.insert(conns, player:GetAttributeChangedSignal("CratesOff"):Connect(function()
				b.Visible = CrateShopUI.allowed()
			end))
		end
		tx += w + math.floor(tg * fit)
	end
	light()

	-- your cash, beside the X
	local cash = Pack.text("", q(42, 21), q(9, 5), { Name = "Cash", TextColor3 = Pack.MONEY, TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(xEnd, q(26, 10)), Size = UDim2.fromOffset(math.max(cashW, xEnd - tx - q(16, 8)), q(54, 27)), ZIndex = 3, Parent = frame })
	Pack.fitLine(cash, function()
		return Pack.textSize(q(42, 21))
	end, 9)
	M.onRefresh(function()
		cash.Text = M.cashText()
	end)

	if tab then
		task.defer(function()
			if frame.Parent then
				to(tab, true)
			end
		end)
	end
	M.stored("tab")
	-- (the Shop funnel's second step: the page still open after 3 s, with a price on it)
	task.delay(3, function()
		if frame.Parent and #ordered > 0 and Items.known(hero or ordered[1]) then
			ReplicatedStorage.Remotes.TrackPush:FireServer("prices")
		end
	end)
end

GiftUI.back = function(M: any)
	MenuShop.open(M)
end

return MenuShop
