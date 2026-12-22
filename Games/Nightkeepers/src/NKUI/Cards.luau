--!nonstrict
-- NKUI.Cards: the Hunter cards (only the ones open on this night), PLACE and X while placing, and the card of a placed Hunter.
local Kit = require(script.Parent.Kit)
local C = Kit.C
local Cards = {}
local W, H, GAP, FOOT = 84, 92, 8, 10

function Cards.new(root: any, Config: any, cb: { pick: (string) -> (), place: () -> (), cancel: () -> (), upgrade: () -> (), sell: () -> () })
	local self: any = { buttons = {} }
	local row = Kit.frame(root, { Name = "Buy", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -FOOT), Visible = false })
	local parts = {}
	for _, kind in Config.HunterOrder do
		local h = Config.Hunters[kind]
		local b = Kit.button(row, { Name = kind, AnchorPoint = Vector2.new(0, 1) }, { Color = h.Color, Corner = 12, Lip = 5 }, function()
			cb.pick(kind)
		end)
		Kit.icon(b.face, kind, 38, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5) })
		Kit.text(b.face, h.Name, 16, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 43), ZIndex = 3 })
		local pill = Kit.panel(b.face, { Size = UDim2.new(1, -12, 0, 23), Position = UDim2.new(0, 6, 1, -27), ZIndex = 3 }, C.Navy, 7, 2)
		local coin = Kit.icon(pill.face, "coin", 16, { Position = UDim2.fromOffset(7, 3) })
		local price = Kit.text(pill.face, "", 17, { ZIndex = 3 })
		local ring = Kit.make("UIStroke", b.face, { Color = Color3.new(1, 1, 1), Thickness = 4, Enabled = false })
		local key = Kit.panel(b.body, { Name = "Key", Position = UDim2.fromOffset(-5, -7), Size = UDim2.fromOffset(22, 22), ZIndex = 6, Visible = false }, nil, 6, 2)
		parts[kind] = { pill = pill, coin = coin, price = price, ring = ring, key = key.root, keyText = Kit.text(key.face, "", 14, { ZIndex = 3 }) }
		self.buttons[kind] = b
	end
	local shown = 0
	local size = Kit.make("UIScale", row, {})
	-- picked = the kind being placed, keys = show 1-4
	function self.setBuy(coins: number, freeScout: boolean, night: number, picked: string?, keys: boolean)
		size.Scale = if keys then 1 else 0.86 -- smaller on phones, where they cover more
		local n = 0
		for _, kind in Config.HunterOrder do
			local b, p = self.buttons[kind], parts[kind]
			local open = Config.unlocked(kind, night)
			b.root.Visible = open
			if open then
				b.root.Position = UDim2.new(0, n * (W + GAP), 1, picked == kind and -8 or 0)
				b.root.Size = UDim2.fromOffset(W, H)
				n += 1
				p.keyText.Text = tostring(n)
			end
			local cost = Config.Hunters[kind].Cost
			local free = kind == "Scout" and freeScout
			b.short = free and 0 or math.max(0, cost - coins)
			b.paint(b.short > 0 and C.Grey or Config.Hunters[kind].Color)
			p.pill.paint(free and C.Yellow or b.short > 0 and Color3.fromRGB(66, 62, 84) or C.Navy)
			p.price.TextTransparency = b.short > 0 and 0.35 or 0
			p.coin.Visible = not free
			p.price.Text = free and "FREE" or tostring(cost)
			p.price.Size = UDim2.new(1, free and -8 or -30, 1, -2)
			p.price.Position = UDim2.fromOffset(free and 4 or 26, 1)
			p.ring.Enabled = picked == kind
			p.key.Visible = keys
		end
		if n ~= shown then
			shown = n
			row.Size = UDim2.fromOffset(n * W + (n - 1) * GAP, H)
		end
	end

	-- PLACING: over the cards, under the thumb; the same place every time
	local bar = Kit.frame(root, { Name = "Placing", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -FOOT - H - 18), Size = UDim2.fromOffset(222, 54), Visible = false })
	self.placeButton = Kit.button(bar, { Name = "Place", Size = UDim2.fromOffset(150, 54) }, { Color = C.Green, Text = "PLACE", TextSize = 28, Corner = 13, Lip = 6 }, cb.place)
	local no = Kit.button(bar, { Name = "Cancel", Position = UDim2.fromOffset(168, 0), Size = UDim2.fromOffset(54, 54) }, { Color = C.Red, Corner = 13, Lip = 6 }, cb.cancel)
	Kit.icon(no.face, "cross", 30, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	function self.low(on: boolean)
		bar.Position = UDim2.new(0.5, 0, 1, if on then -FOOT - 14 else -FOOT - H - 18)
	end
	function self.placing(on: boolean, ok: boolean)
		bar.Visible = on
		self.placeButton.paint(ok and C.Green or C.Grey)
		Kit.pulse(self.placeButton, on and ok)
	end

	-- placed Hunter
	local up = Kit.panel(root, { Name = "Hunter", Active = true, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -FOOT), Size = UDim2.fromOffset(400, 92), Visible = false }, nil, 12, 6)
	local icons = {}
	for _, kind in Config.HunterOrder do
		local tile = Kit.panel(up.face, { Size = UDim2.fromOffset(52, 58), Position = UDim2.fromOffset(9, 13), ZIndex = 2, Visible = false }, Config.Hunters[kind].Color, 10, 4)
		Kit.icon(tile.face, kind, 38, { Position = UDim2.fromOffset(7, 8) })
		icons[kind] = tile.root
	end
	local name = Kit.text(up.face, "", 20, { Size = UDim2.fromOffset(130, 24), Position = UDim2.fromOffset(70, 6), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })
	local pips = {}
	for i = 1, 3 do
		pips[i] = Kit.panel(up.face, { Size = UDim2.fromOffset(28, 13), Position = UDim2.fromOffset(71 + (i - 1) * 34, 35), ZIndex = 3 }, C.Yellow, 5, 2)
	end
	local line = Kit.text(up.face, "", 17, { Size = UDim2.fromOffset(130, 22), Position = UDim2.fromOffset(70, 55), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })
	local upB = Kit.button(up.face, { Name = "Upgrade", Size = UDim2.fromOffset(116, 66), Position = UDim2.fromOffset(208, 10), ZIndex = 3 }, { Color = C.Green }, cb.upgrade)
	local upName = Kit.text(upB.face, "UPGRADE", 20, { Size = UDim2.new(1, -12, 0, 24), Position = UDim2.fromOffset(6, 5), ZIndex = 3 })
	local upCoin = Kit.icon(upB.face, "coin", 22, { Position = UDim2.fromOffset(22, 32) })
	local upT = Kit.text(upB.face, "", 20, { Size = UDim2.new(1, -54, 0, 24), Position = UDim2.fromOffset(50, 31), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 })
	local sellB = Kit.button(up.face, { Name = "Sell", Size = UDim2.fromOffset(56, 54), Position = UDim2.fromOffset(334, 16), ZIndex = 3 }, { Color = C.Red }, cb.sell)
	Kit.text(sellB.face, "SELL", 16, { Size = UDim2.new(1, -8, 0, 20), Position = UDim2.fromOffset(4, 4), ZIndex = 3 })
	local sellT = Kit.text(sellB.face, "", 15, { Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 25), ZIndex = 3 })
	self.upgradeButton, self.sellButton = upB, sellB
	upB.short = 0

	-- h = { Kind, Level, Spent, Mine, Owner }
	function self.setHunter(h: any, coins: number)
		local def = Config.Hunters[h.Kind]
		if not def then
			return
		end
		for kind, tile in icons do
			tile.Visible = kind == h.Kind
		end
		for i, p in pips do
			p.paint(i <= h.Level and C.Yellow or Color3.fromRGB(38, 38, 70))
		end
		local cost = def.Up[h.Level]
		name.Text = if h.Mine then def.Name else `{h.Owner}'s {def.Name}`
		if not cost then
			line.Text = "MAX LEVEL!"
		elseif def.Slow then
			line.Text = `Slows {math.round(def.Slow[h.Level] * 100)}% > {math.round(def.Slow[h.Level + 1] * 100)}%`
		else
			line.Text = `Damage {def.Damage[h.Level]} > {def.Damage[h.Level + 1]}`
		end
		-- nothing moves at max level: a kid mashing UPGRADE must never land on SELL
		sellB.root.Visible = h.Mine
		upCoin.Visible, upT.Visible = cost ~= nil, cost ~= nil
		upName.Text = cost and "UPGRADE" or "MAX"
		upB.short = math.max(0, (cost or 0) - coins)
		upB.paint((not cost or upB.short > 0) and C.Grey or C.Green)
		upT.Text = tostring(cost or "")
		upT.TextTransparency = upB.short > 0 and 0.35 or 0
		sellT.Text = `+{math.floor((h.Spent or 0) * Config.SellBack)}`
	end
	-- "buy" = the cards, "hunter" = the placed Hunter in their place, nil = nothing
	function self.show(which: string?)
		if which == "hunter" and not up.root.Visible then
			Kit.pop(up)
		end
		row.Visible = which == "buy"
		up.root.Visible = which == "hunter"
	end
	return self
end

return Cards
