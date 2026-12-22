-- GlowStore: the Store in look E (plan: GYM ARC/Progress/2026-12-23 Store in look E - build plan.md; layout: "Store pictures,
-- now and new.jpg"). It only DRAWS. StoreClient keeps every rule (what is sold, prices, owned, the one buy path) and hands
-- them over in ctx; with Config/GlowUI.On("Windows") off this module is never loaded.
-- One star card with the strong glow, then calm glass cards: one see-through picture on a soft light, a name, one line, the
-- price. Every picture id is in Config/GlowUI.StorePictures; an item without one there shows its old picture in a circle.
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Shared = script.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local Kit = require(script.Parent.Kit)
local Pieces = require(script.Parent.Pieces)
local Layout = require(script.Parent.Layout)
local Glow = require(script.Parent.Glow)
local New = Glow.New
local WHITE = Color3.new(1, 1, 1)
local WARM, GREEN = Color3.fromHex("#FFE3B8"), Color3.fromHex("#3DDC97")
local CENTER, RIGHT = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right

local LIGHT = { DoubleGains = "#4AA3FF", DoubleCoins = "#FFC23D", VIP = "#FFB347", AutoLift = "#FF5A4A", Pumped = "#FF8A3A", Aura_NorthStar = "#7CC4FF",
	Aura_Royal = "#B06BFF", Inferno = "#FF6A2B", Frostbite = "#4CC3FF", BlackMarble = "#FFC766", Patina = "#3DDC97", RoseGold = "#FF7AB8",
	DnaToken = "#A878FF", DnaTokenPack = "#A878FF", DnaTokenPack10 = "#A878FF", ServerBoost = "#3DDC97", AuraRollsLink = "#A878FF", SuppLink = "#3DDC97",
	StarterPack = "#FF8A3A", PremiumPack = "#A878FF", XPass_Premium = "#FF5A4A" }

local GlowStore = {}

local function idOf(entry): string return if entry.isSkin then entry.item.variant.id else entry.item.key end
local function widthOf(text: string, size: number): number
	return TextService:GetTextSize(text, math.floor(size * 1.219 + 0.5), Enum.Font.MontserratBlack, Vector2.new(9999, 9999)).X
end
-- "GROW TWICE AS FAST" -> "Grow twice as fast"
local function calm(text: string): string
	if text ~= string.upper(text) or not string.find(text, "%a%a") then return text end
	local low = string.lower(text)
	low = string.gsub(low, "^%l", string.upper)
	for _, word in ipairs({ "EXP", "VIP", "DNA" }) do low = string.gsub(low, "%f[%a]" .. string.lower(word) .. "%f[%A]", word) end
	low = string.gsub(low, "%f[%a]Vip%f[%A]", "VIP")
	return (string.gsub(low, "(%d) ?coins", "%1 coins"))
end
local function plain(text: string): string return (string.gsub(string.gsub(text, "<.->", ""), "%.$", "")) end
-- the words of an item page, one per line
local function linesOf(text: string): { string }
	local out = {}
	for line in string.gmatch(text, "[^\n]+") do
		line = plain(line)
		if line ~= "" then table.insert(out, calm(line)) end
	end
	return out
end

function GlowStore.Attach(ctx)
	local modal = ctx.modal
	modal.root.Visible = false
	local holder = New("Frame", { Name = "GlowStore", Size = UDim2.fromScale(1, 1), ZIndex = 5 }, modal.gui)
	local ui, opened, drawn, dirty = nil, false, nil, false

	------------------------------------------------------------------ what a card says
	local function lightOf(entry): Color3
		if entry.item.coins then return Color3.fromHex("#FFC23D") end
		local h = LIGHT[idOf(entry)]
		return if h then Color3.fromHex(h) else ctx.color(entry)
	end
	local function words(entry): (string, string)
		local item = entry.item
		local lim = ctx.limited(entry)
		if lim then return item.name, ctx.auraBonus(entry) end
		if item.coins then
			local coins, price = ctx.coinsOf(item), ctx.price(entry)
			return Kit.Format(coins) .. " coins", if price and price > 0 then Kit.Format(math.floor(coins / price)) .. " per Robux" else "Straight into your coins"
		end
		if entry.isSkin then
			local perk = ctx.skinPerk(entry)
			return item.name, if perk then string.gsub(perk, " Coins", " coins") .. " while worn" else "A new look"
		end
		if entry.isAura then return item.name, ctx.auraBonus(entry) .. (if item.pass == "VIP" then ", comes with VIP" else "") end
		if item.key == "ServerBoost" then return item.name, ctx.serverBoost() end
		if item.key == "StarterPack" or item.key == "PremiumPack" then return item.name, Kit.Format(ctx.packCoins(item.key)) .. " coins + more inside" end
		local sell = entry.isPass and ctx.sell[item.key]
		if sell then return item.name, sell.card end
		return item.name, plain(string.match(item.text or "", "^[^\n]+") or "")
	end
	-- the button: words, is it a Robux price, kind ("green" buys, "glass" opens something, "off" does nothing). nil = owned
	local function button(entry): (string?, boolean, string)
		local item = entry.item
		local lim = ctx.limited(entry)
		if lim then
			local state, serial, live = ctx.limitedState(lim)
			if serial then return "View auras", false, "glass" end
			if state == "soldout" then return "Sold out", false, "off" elseif state == "ended" then return "Ended", false, "off" elseif state ~= "on" then return "...", false, "off" end
			return if live then Kit.Format(live) else "Buy", live ~= nil, "green"
		end
		local mine = ctx.owned(entry)
		if entry.isAura and mine then return "View auras", false, "glass" end
		if entry.isSkin and mine then return "Wear it", false, "glass" end
		if entry.isSkin and not item.id then return "Exclusive", false, "off" end
		if ctx.full(entry) then return "Full: 60 min", false, "off" end
		if entry.isPass and not ctx.passesKnown() then return "...", false, "off" end
		if entry.isLink then return if item.key == "AuraRollsLink" then "See odds" else "Open shelf", false, "glass" end
		if mine then return nil, false, "off" end
		local price = ctx.price(entry)
		return if price then Kit.Format(price) else "Buy", price ~= nil, "green"
	end
	local function tagOf(entry): string?
		local lim = ctx.limited(entry)
		if lim then return calm(string.upper(lim.rarity or "Limited")) end
		if entry.item.key == ctx.bestSeller and not ctx.owned(entry) then return "Most bought" end
		if entry == ctx.bestCoins() then return "Best value" end
		return nil
	end

	------------------------------------------------------------------ pieces
	local function robuxRow(parent: Instance, text: string, robux: boolean, size: number, color: Color3?)
		local w = widthOf(text, size) + 4
		local icon = if robux then size * 1.05 else 0
		local gap = if robux then size * 0.35 else 0
		local label = Glow.Text(parent, text, size, 0, 0, 10, { Name = "Words", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (icon + gap) / 2, 0.5, -1),
			Size = UDim2.new(0, w, 0, math.ceil(size * 1.219) + 1), TextXAlignment = CENTER, TextColor3 = color or WHITE, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.75 })
		New("UISizeConstraint", { MaxSize = Vector2.new(math.max(parent.Size.X.Offset - 16, 20), 999) }, label)
		if robux then
			Pieces.Icon("robux", WHITE, { Name = "Robux", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -(w + gap) / 2, 0.5, -1), Size = UDim2.fromOffset(icon, icon),
				ZIndex = label.ZIndex, Parent = parent }):SetAttribute("KeepColor", true)
		end
	end
	local function press(parent: Instance, name: string, text: string, robux: boolean, kind: string, x: number, y: number, w: number, h: number, size: number, fn: () -> ())
		local b = New("TextButton", { Name = name, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w / 2, y + h / 2), Size = UDim2.fromOffset(w, h) }, parent)
		local k = math.clamp(h / 60, 0.5, 1)
		if kind == "green" then Glow.Piece(b, "green", k) else Glow.Glass(b, k) end
		robuxRow(b, text, robux, size, if kind == "off" then Glow.Quiet else WHITE)
		if kind ~= "off" then
			Glow.Press(b)
			b.Activated:Connect(fn)
		end
		return b
	end
	local function picture(parent: Instance, entry, cx: number, cy: number, box: number)
		local id = (GlowUI.StorePictures or {})[idOf(entry)]
		local image = New("ImageLabel", { Name = "Picture", ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(box, box) }, parent)
		if id and id ~= "" then
			image.Image = id
		else
			-- (until the new set: the old picture has a square ground, so it stands in a circle)
			local d = box * 0.92
			image.Size = UDim2.fromOffset(d, d)
			ctx.art(image, entry)
			image.ScaleType = Enum.ScaleType.Crop
			New("UICorner", { CornerRadius = UDim.new(1, 0) }, image)
		end
		return image
	end
	-- a line too long for its card takes two rows, it never shrinks to small print
	local function rowsOf(text: string, size: number, w: number): number return if widthOf(text, size) > w * 1.08 then 2 else 1 end
	local function two(size: number, w: number) return { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(w, size * 2.6) } end
	local function perkLine(parent: Instance, text: string, size: number, x: number, y: number, w: number, rows: number?)
		local low = string.lower(text)
		local art = if string.find(low, "exp", 1, true) then "i_exp" elseif string.find(low, "coin", 1, true) then "i_coin" else nil
		local s = size * 1.25
		if art then Glow.Image(parent, art, { Position = UDim2.fromOffset(x, y - size * 0.02), Size = UDim2.fromOffset(s, s), ScaleType = Enum.ScaleType.Fit }) end
		local dx = if art then s + size * 0.35 else 0
		local props = if rows == 2 then two(size, w - dx) else {}
		props.Name, props.TextColor3 = "Line", WARM
		Glow.Text(parent, text, size, x + dx, y, w - dx, props)
	end
	local function buyNow(entry)
		ctx.click()
		ctx.buy(entry)
	end

	-- one card. star = the one strong glow; tall = the big layout (picture on top, big words)
	local function card(parent: Instance, entry, x: number, y: number, w: number, h: number, star: boolean, tall: boolean, ph: boolean)
		local color = lightOf(entry)
		local mine = ctx.owned(entry)
		local b = New("TextButton", { Name = entry.item.key, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + w / 2, y + h / 2), Size = UDim2.fromOffset(w, h) }, parent)
		Glow.Glass(b, if ph then 0.86 else 1, color, star)
		local inside = New("Frame", { Name = "Inside", ClipsDescendants = true, Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4) }, b)
		local name, line = words(entry)
		local text, robux, kind = button(entry)
		local pad = if ph then 12 elseif tall then 22 else 16
		local tag = tagOf(entry)
		local px, py, box
		if tall then
			local bh = if ph then 48 else 66
			local ns, ls = if ph then 24 else 44, if ph then 14 else 19
			local by = h - (if ph then 10 else 18) - bh
			local extra = if entry.isXPass or entry.item.key == "StarterPack" or entry.item.key == "PremiumPack" then linesOf(ctx.text(entry)) else {}
			local lim = ctx.limited(entry)
			if lim and star then extra = { ctx.limitedLine(lim) } end
			if #extra > 0 and not lim then line = table.remove(extra, 1) :: string end
			while #extra > (if ph then 3 else 6) do table.remove(extra) end
			local es = if ph then 12.5 else 16
			local tw = w - 2 * pad
			local total = 0
			for _, more in ipairs(extra) do total += rowsOf(more, es, tw) end
			local ey = by - (if ph then 8 else 14) - total * es * 1.42
			local lineRows = rowsOf(line, ls, tw)
			local ly = ey - ls * 1.219 * lineRows - (if ph then 3 else 6)
			local ny = ly - ns * 1.219 - (if ph then 0 else 2)
			box = math.min(w * 0.94, ny - (if ph then 4 else 10))
			px, py = w / 2, ny - box / 2 + (if ph then 2 else 4)
			Glow.Image(inside, "soft", { ImageColor3 = color, ImageTransparency = if star then 0.35 else 0.6, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(box * 1.55, box * 1.55) })
			picture(b, entry, px, py, box)
			Glow.Text(b, name, ns, pad, ny, w - 2 * pad, { Name = "Name" })
			perkLine(b, line, ls, pad + 1, ly, tw, lineRows)
			for _, more in ipairs(extra) do
				local n = rowsOf(more, es, tw)
				local props = if n == 2 then two(es, tw) else {}
				props.Name, props.TextColor3 = "More", Glow.Quiet
				Glow.Text(b, more, es, pad + 1, ey, tw, props)
				ey += n * es * 1.42
			end
			if text then press(b, "Buy", text, robux, kind, pad, by, w - 2 * pad, bh, if ph then 21 else 32, function() buyNow(entry) end) end
			if lim then
				local left = ctx.timeLeft(lim)
				if left then Glow.Text(b, left, if ph then 13 else 17, w - pad - 160, if ph then 11 else 20, 160, { Name = "Time", TextXAlignment = RIGHT }) end
			end
		elseif ph then
			box = math.min(92, h - 62)
			px, py = w - 10 - box / 2, 5 + box / 2
			Glow.Image(inside, "soft", { ImageColor3 = color, ImageTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(170, 150) })
			picture(b, entry, px, py, box)
			local top = if tag then 33 else 14
			Glow.Text(b, name, 17, pad, top, w - 116, { Name = "Name" })
			Glow.Text(b, line, 12.5, pad, top + 23, w - 120, { Name = "Line", TextColor3 = WARM, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(w - 120, 34) })
			if text then press(b, "Buy", text, robux, kind, 10, h - 53, w - 20, 44, 17, function() buyNow(entry) end) end
		else
			local by = h - 13 - 44
			local lineRows = rowsOf(line, 15, w - 2 * pad - 24)
			local up = if lineRows == 2 then 17 else 0
			box = by - 66 - up
			px, py = w / 2, 10 + box / 2
			Glow.Image(inside, "soft", { ImageColor3 = color, ImageTransparency = 0.55, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(px, py), Size = UDim2.fromOffset(box * 2, box * 1.7) })
			picture(b, entry, px, py, box)
			Glow.Text(b, name, 23, pad, by - 62 - up, w - 2 * pad, { Name = "Name" })
			perkLine(b, line, 15, pad, by - 31 - up, w - 2 * pad, lineRows)
			if text then press(b, "Buy", text, robux, kind, 14, by, w - 28, 44, 21, function() buyNow(entry) end) end
		end
		if not text then
			-- yours: the word in the button's place, the card a little darker
			Glow.Text(b, "Owned", if ph then 16 else 20, pad, h - (if ph then 40 else 48), w - 2 * pad, { Name = "Owned", TextColor3 = GREEN, TextXAlignment = CENTER })
		end
		if mine then for _, item in ipairs(b:GetChildren()) do if item.Name == "Picture" then item.ImageTransparency = 0.35 end end end
		if tag then
			local s = if ph then 11.5 elseif star then 15 else 13
			local tw = widthOf(tag, s) + s * 1.4
			local t = Glow.Solid(b, color, if ph then 5 else 7, { Name = "Tag", Position = UDim2.fromOffset(if ph then 11 else 16, if ph then 10 else 16), Size = UDim2.fromOffset(tw, s * 1.75) })
			Glow.Text(t, tag, s, 0, 0, tw, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), TextXAlignment = CENTER, TextColor3 = Glow.Ink })
		end
		b.Activated:Connect(function() ctx.pick(entry) end)
		Glow.Press(b)
		return b
	end

	-- an item's own page: the picture, every line, Buy, Try on, Gift, coins
	local function page(parent: Instance, entry, width: number, height: number, ph: boolean)
		local color = lightOf(entry)
		local lw = if ph then 268 else 474
		local gap = if ph then 12 else 22
		local left = New("Frame", { Name = "PictureCard", Size = UDim2.fromOffset(lw, height) }, parent)
		Glow.Glass(left, if ph then 0.86 else 1, color, true)
		local box = math.min(lw * 0.94, height * 0.92)
		Glow.Image(left, "soft", { ImageColor3 = color, ImageTransparency = 0.35, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) })
		picture(left, entry, lw / 2, height / 2, box)
		local rw = width - lw - gap
		local right = New("Frame", { Name = "Words", Position = UDim2.fromOffset(lw + gap, 0), Size = UDim2.fromOffset(rw, height) }, parent)
		Glow.Glass(right, if ph then 0.86 else 1)
		local pad = if ph then 16 else 30
		local bh = if ph then 48 else 64
		local back = if ph then 82 else 116
		press(right, "Back", "Back", false, "glass", rw - pad - back, if ph then 10 else 24, back, if ph then 44 else 50, if ph then 15 else 19, function() ctx.click() ctx.pick(nil) end)
		local name, line = words(entry)
		local y = if ph then 14 else 28
		Glow.Text(right, name, if ph then 25 else 44, pad, y, rw - 2 * pad - back - 12, { Name = "Name" })
		y += if ph then 34 else 62
		perkLine(right, line, if ph then 15 else 21, pad, y, rw - 2 * pad)
		y += if ph then 25 else 42
		local lines = if entry.item.coins then { "Straight into your coins" } else linesOf(ctx.text(entry))
		local note = ctx.owners(entry)
		if note then table.insert(lines, note) end
		local first = ctx.firstBuy(entry)
		local by = height - (if ph then 12 else 26) - bh
		local room = by - y - (if first then (if ph then 32 else 48) else 8)
		local step = math.min(if ph then 21 else 32, room / math.max(#lines, 1))
		for i, text in ipairs(lines) do
			if text ~= line then Glow.Text(right, text, math.min(if ph then 14 else 20, step / 1.3), pad, y + (i - 1) * step, rw - 2 * pad, { Name = "Info", TextColor3 = if i == 1 then WHITE else Glow.Quiet }) end
		end
		if first then
			local fh = if ph then 26 else 36
			local fb = New("TextButton", { Name = "FirstBuy", Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(pad, by - fh - (if ph then 4 else 8)), Size = UDim2.fromOffset(rw - 2 * pad, fh) }, right)
			Glow.Image(fb, "i_gift", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(fh * 0.8, fh * 0.8), ScaleType = Enum.ScaleType.Fit })
			Glow.Text(fb, first, if ph then 14 else 19, fh, 0, rw - 2 * pad - fh, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, fh, 0.5, 0), TextColor3 = Glow.Ember })
			fb.Activated:Connect(ctx.firstBuyTap)
			ctx.firstBuyShown()
		end
		-- the buttons, one row: Buy takes what the small ones leave
		local small = {}
		if entry.isSkin then table.insert(small, { "Try on", ctx.tryOn }) end
		local coins = ctx.coinPrice(entry)
		if coins then table.insert(small, { Kit.Format(coins) .. " coins", ctx.coinBuy }) end
		local gift = ctx.gift(entry)
		if gift then table.insert(small, { gift, function() ctx.giftOpen(entry) end }) end
		local text, robux, kind = button(entry)
		local g = if ph then 8 else 14
		local size = if ph then 15 else 21
		local used = 0
		for _, item in ipairs(small) do
			local w = math.max(if ph then 76 else 110, widthOf(item[1], size) + (if ph then 26 else 40))
			used += w + g
			press(right, item[1], item[1], false, "glass", rw - pad - used + g, by, w, bh, size, function() ctx.click() item[2]() end)
		end
		if text then
			press(right, "Buy", text, robux, kind, pad, by, rw - 2 * pad - used, bh, if ph then 21 else 32, function() buyNow(entry) end)
		else
			Glow.Text(right, "Owned", if ph then 19 else 28, pad, by + bh * 0.22, 200, { Name = "Owned", TextColor3 = GREEN })
		end
	end

	------------------------------------------------------------------ the window
	-- (a tab whose last item is bought or over has nothing to show: no button for it)
	local function filled(tab: string): boolean
		for _, entry in ipairs(ctx.items) do if entry.tab == tab and not ctx.soldOut(entry) then return true end end
		return false
	end
	local function shown()
		local tab = ctx.tab()
		local list = {}
		for _, entry in ipairs(ctx.items) do
			if entry.tab == tab and not ctx.soldOut(entry) then table.insert(list, entry) end
		end
		local function group(entry): number return if tab ~= "Boosts" then 0 elseif entry.item.coins then 0 elseif entry.item.key == "AuraRollsLink" then 2 else 1 end
		table.sort(list, function(a, b)
			local ma, mb = ctx.owned(a) and true or false, ctx.owned(b) and true or false
			if ma ~= mb then return not ma end
			if group(a) ~= group(b) then return group(a) < group(b) end
			local oa, ob = ctx.order(a), ctx.order(b)
			if oa ~= ob then return oa < ob end
			return a.item.key < b.item.key
		end)
		-- the star: this tab's own pick, else its best coins, else the first one you can still get
		local star = nil
		for _, key in ipairs(ctx.feature[tab] or {}) do
			for _, entry in ipairs(list) do if entry.item.key == key and not ctx.owned(entry) then star = star or entry end end
		end
		if tab == "Boosts" then
			-- (founder, 10 Dec: Starter, then Premium come first while you can get them)
			for _, key in ipairs({ "StarterPack", "PremiumPack" }) do
				for _, entry in ipairs(list) do if entry.item.key == key and not ctx.owned(entry) then star = star or entry end end
			end
			star = star or ctx.bestCoins()
		end
		if not star and list[1] and not ctx.owned(list[1]) then star = list[1] end
		if star then
			local at = table.find(list, star)
			if at then table.remove(list, at) table.insert(list, 1, star) else star = nil end
		end
		return list, star
	end

	local function signature(list, picked): string
		local s = Glow.Screen()
		local out = { ctx.tab(), tostring(picked and picked.item.key), s.size.X .. "x" .. s.size.Y, tostring(ctx.firstBuy(picked)) }
		for _, tab in ipairs(ctx.tabs) do table.insert(out, tostring(ctx.hasTab[tab.id] and filled(tab.id))) end
		for _, entry in ipairs(list) do
			local text, _, kind = button(entry)
			local name, line = words(entry)
			local lim = ctx.limited(entry)
			table.insert(out, table.concat({ entry.item.key, tostring(text), kind, name, line, tostring(tagOf(entry)), tostring(ctx.owned(entry)), lim and (ctx.limitedLine(lim) .. tostring(ctx.timeLeft(lim))) or "" }, "~"))
		end
		if picked then table.insert(out, ctx.text(picked) .. tostring(ctx.gift(picked)) .. tostring(ctx.coinPrice(picked)) .. tostring(ctx.owners(picked))) end
		return table.concat(out, "|")
	end

	local function build()
		local list, star = shown()
		local picked = ctx.picked()
		local sig = signature(list, picked)
		if ui and sig == drawn then ui.coins.Text = ctx.coins() return end
		local keep = if ui and ui.grid and ui.tab == ctx.tab() then ui.grid.CanvasPosition else Vector2.zero
		drawn = sig
		holder:ClearAllChildren()
		local s = Glow.Screen()
		local ph = s.phone
		local W, H = s.size.X, s.size.Y
		local root = Glow.Root(holder, s)
		New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = Color3.fromHex("#07080A"), BackgroundTransparency = 0.3, Size = UDim2.fromScale(1, 1) }, root)
		Glow.Image(root, "vignette", { Size = UDim2.fromScale(1, 1) })
		for _ = 1, 2 do
			Glow.Image(root, "soft", { ImageColor3 = Color3.fromHex("#07080A"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -56, 0, 44), Size = UDim2.fromOffset(330, 260) })
		end
		local base = if ph then Glow.Phone else Glow.PC
		local side = if ph then math.max(20, math.max(s.left, s.right) + 6) else 34
		local width = math.min(W, base.X * 1.15)
		local stage = New("Frame", { Name = "Stage", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, base.Y) }, root)
		local new = { root = root, stage = stage, tab = ctx.tab() }
		-- the top row: title, tabs, coins, X
		local offset = (W - width) / 2
		local titleX = if ph then math.max(side + 4, s.barLeft + 14 - offset) else side
		Glow.Text(stage, "Store", if ph then 26 else 40, titleX, if ph then 13 else math.clamp(s.barBottom + 1, 30, 68), if ph then 90 else 150, { Name = "Title" })
		local top, th = if ph then 8 else 32, if ph then 44 else 50
		local close = Glow.Button(stage, "red", nil, 0, 0.8, { Name = "Close", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(width - side - th / 2, top + th / 2), Size = UDim2.fromOffset(th, th) })
		Glow.Image(close, "x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -1), Size = UDim2.fromOffset(if ph then 18 else 20, if ph then 18 else 20) })
		close.Activated:Connect(modal.close)
		local gap = if ph then 10 else 14
		local cw = if ph then 100 else 156
		local x = width - side - th - gap - cw
		local purse = New("Frame", { Name = "Coins", Position = UDim2.fromOffset(x, top), Size = UDim2.fromOffset(cw, th) }, stage)
		Glow.Glass(purse, 0.8)
		local ci = if ph then 20 else 28
		Glow.Image(purse, "i_coin", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, if ph then 9 else 14, 0.5, 0), Size = UDim2.fromOffset(ci, ci), ScaleType = Enum.ScaleType.Fit })
		new.coins = Glow.Text(purse, ctx.coins(), if ph then 14.5 else 20, 0, 0, 10, { Name = "Amount", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, (if ph then 14 else 21) + ci, 0.5, 0),
			Size = UDim2.new(1, -(if ph then 23 else 35) - ci, 0, if ph then 19 else 26) })
		local ts = if ph then 14 else 17
		local tw = 10
		local tabs = {}
		for _, tab in ipairs(ctx.tabs) do
			if (ctx.hasTab[tab.id] and filled(tab.id)) or tab.id == ctx.tab() then
				local w = widthOf(tab.text, ts) + (if ph then 18 else 36)
				table.insert(tabs, { tab, w })
				tw += w
			end
		end
		local row = New("Frame", { Name = "Tabs", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(x - gap, top), Size = UDim2.fromOffset(tw, th) }, stage)
		Glow.Glass(row, 0.8)
		local tx = 5
		for _, pair in ipairs(tabs) do
			local tab, w = pair[1], pair[2]
			local on = tab.id == ctx.tab()
			local b = New("TextButton", { Name = tab.id, Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(tx, 0), Size = UDim2.new(0, w, 1, 0) }, row)
			tx += w
			if on then Glow.Solid(b, WHITE, 9, { Name = "Face", Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 1, -10) }) end
			Glow.Text(b, tab.text, ts, 0, 0, w, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), TextXAlignment = CENTER, TextColor3 = if on then Glow.Ink else Glow.Quiet })
			b.Activated:Connect(function() ctx.pickTab(tab.id) end)
		end
		-- the cards
		local y0 = if ph then 62 else 118
		local height = base.Y - y0 - (if ph then 12 else 33)
		local inner = width - 2 * side
		local body = New("Frame", { Name = "Body", Position = UDim2.fromOffset(side, y0), Size = UDim2.fromOffset(inner, height) }, stage)
		if picked then
			page(body, picked, inner, height, ph)
		else
			local g = if ph then 12 else 22
			local sw = if ph then 268 else 474
			local rest = #list - (if star then 1 else 0)
			if star and rest <= 2 then
				-- a short tab (Bundles): big cards side by side, no hole
				local w = if rest == 0 then sw * 1.25 else (inner - g * rest) / (rest + 1)
				w = math.min(w, if ph then 380 else 560)
				local x0 = (inner - w * (rest + 1) - g * rest) / 2
				for i, entry in ipairs(list) do card(body, entry, x0 + (i - 1) * (w + g), 0, w, height, i == 1, true, ph) end
			else
				local left = 0
				if star then
					card(body, star, 0, 0, sw, height, true, true, ph)
					left = sw + g
				end
				-- (room round the edge for the cards' shadow and press)
				local m = 8
				local grid = New("ScrollingFrame", { Name = "Grid", Position = UDim2.fromOffset(left - m, -m), Size = UDim2.fromOffset(inner - left + 2 * m, height + 2 * m), ScrollBarThickness = 4,
					ScrollBarImageColor3 = Glow.Quiet, ScrollBarImageTransparency = 0.4, ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true, CanvasSize = UDim2.new() }, body)
				local cols = if star then 2 elseif ph then 3 else 3
				local w = (inner - left - g * (cols - 1) - 4) / cols
				local rows = math.ceil(rest / cols)
				local h = if rows <= 2 then (height - g) / 2 elseif ph then 142 else 266
				local n = 0
				for _, entry in ipairs(list) do
					if entry ~= star then
						card(grid, entry, m + n % cols * (w + g), m + n // cols * (h + g), w, h, false, false, ph)
						n += 1
					end
				end
				grid.CanvasSize = UDim2.fromOffset(0, rows * (h + g) - g + 2 * m)
				grid.CanvasPosition = keep
				new.grid = grid
			end
		end
		ui = new
	end

	local api = {}
	function api.refresh()
		if not opened or dirty then return end
		dirty = true
		task.defer(function()
			dirty = false
			if opened then build() end
		end)
	end
	function api.open()
		if opened then return end
		opened = true
		drawn = nil
		build()
		local mine = ui
		task.defer(Glow.FadeIn, mine.root, 0.2)
		if not Glow.Still() then
			mine.stage.Position = UDim2.new(0.5, 0, 0.5, 14)
			TweenService:Create(mine.stage, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
		end
		if Kit.UsingGamepad() then
			task.delay(0.3, function()
				local b = ui and ui.stage:FindFirstChild("Buy", true)
				if b then game:GetService("GuiService").SelectedObject = b end
			end)
		end
		-- coins, prices and the time left move on while it is open (nothing is redrawn when nothing changed)
		task.spawn(function()
			while opened and ui do
				task.wait(1)
				api.refresh()
			end
		end)
	end
	function api.close()
		if not opened then return end
		opened = false
		holder:ClearAllChildren()
		ui, drawn = nil, nil
	end
	Layout.OnViewport(function() if opened then Layout.Dirty(api.refresh) end end)
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function() if modal.isOpen() then api.open() else api.close() end end)
	return api
end

return GlowStore
