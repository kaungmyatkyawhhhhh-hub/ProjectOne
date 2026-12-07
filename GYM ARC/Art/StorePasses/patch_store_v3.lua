-- store-design v3 (7 Dec): owner feedback on the Store. Text patches on StoreClient, each must match exactly once.
-- 1 no pass/product without an id (planned passes), 2 Store = Robux only (auras: Aura Pack / VIP / LIMITED only),
-- 3 hero perks bug (a product showed the last pass's perk rows), 4 finished OWNED state + owned last, 5 full-bleed aura
-- card art, 6 one big FEATURE card per tab (2 x 2), 7 pass auras bought right in the Store.
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local original = src
local function rep(old, new, all)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	if not all then
		assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
		src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
	else
		local out, i = {}, 1
		while true do
			local b = string.find(src, old, i, true)
			if not b then break end
			table.insert(out, src:sub(i, b - 1) .. new)
			i = b + #old
		end
		table.insert(out, src:sub(i))
		src = table.concat(out)
	end
end

-- 1 ---------------------------------------------------------------------------------------------------------------
rep([[	if STORE_CUT[item.key] then return end
	if item.id == 0 then]], [[	if STORE_CUT[item.key] then return end
	-- (7 Dec, owner bug: IRON LUNGS / FAST RECOVERY / SHAKE FRIDGE / GENE LOCK showed as empty "..." cards) a planned
	-- item with no id yet is never shown, not even in a Studio preview
	if item.id == nil then return end
	if item.id == 0 then]])

-- 2 ---------------------------------------------------------------------------------------------------------------
rep([[for _, aura in ipairs(Auras.List) do
	table.insert(items, { item = { key = "Aura_" .. aura.id, name = aura.name, text = aura.how, short = aura.short or aura.how, auraId = aura.id, icon = aura.Icon },
		isAura = true, tab = "Auras" })
end]], [[-- (7 Dec, owner: "in store, put only robux paid ones and coin ones will be just in inventory") the AURAS tab sells only
-- Robux auras: the Aura Pack's five, VIP's Royal and a LIMITED one. Coin and earned auras live in ITEMS > AURAS (bought /
-- equipped there). Each has a full-bleed card picture (Art/AuraPortraits/card.py; owner: the figures were too small).
local AURA_CARD = { Inferno = "rbxassetid://109009977097581", BloodMoon = "rbxassetid://70686337628737", Void = "rbxassetid://128000709763891",
	Neon = "rbxassetid://95478119786378", Galaxy = "rbxassetid://120186416693159", Royal = "rbxassetid://77717226687548", NorthStar = "rbxassetid://102549948884234" }
for _, aura in ipairs(Auras.List) do
	local unlock = aura.unlock or {}
	local pass = unlock.type == "pass" and Monetization.PassByKey[unlock.pass]
	local robux = unlock.type == "limited" or (pass and (Monetization.ForSale(pass) or (preview and pass.id ~= nil)))
	if robux then
		table.insert(items, { item = { key = "Aura_" .. aura.id, name = aura.name, text = aura.how, short = aura.short or aura.how, auraId = aura.id,
			icon = AURA_CARD[aura.id] or aura.Icon, fullBleed = AURA_CARD[aura.id] ~= nil, pass = pass and unlock.pass or nil }, isAura = true, tab = "Auras" })
	end
end]])

-- 3 ---------------------------------------------------------------------------------------------------------------
-- (a product's `sell` was false, and false ~= nil showed the perk rows of the last pass under the STARTER PACK title)
rep([[	local sell = entry.isPass and PASS_SELL[entry.item.key]
	heroPerks.Visible = sell ~= nil and heroName.Visible]], [[	local sell = (entry.isPass and PASS_SELL[entry.item.key]) or nil -- (7 Dec bug: false ~= nil showed another item's perks)
	heroPerks.Visible = sell ~= nil and heroName.Visible]])

-- bob: full-bleed art stays put; the feature card's rays turn
rep([[				if card.cell.Visible then card.art.Position = UDim2.new(0.5, 0, 0, card.artY + 2 * math.sin(t * 2 + card.beat)) end]],
	[[				if card.cell.Visible and not card.noBob then card.art.Position = UDim2.new(0.5, 0, 0, card.artY + 2 * math.sin(t * 2 + card.beat)) end
				if card.cell.Visible and card.isFeature and card.rays then card.rays.Rotation = (t * 8) % 360 end]])

-- 6 the layout: replaced by layoutCards (feature card + owned last), defined in the v3 block before refresh -----------------
local a = string.find(src, "	gridLayoutKept = gridLayoutKept or grid:FindFirstChildOfClass(\"UIGridLayout\")", 1, true)
local b = string.find(src, "	if not picked or (picked.tab ~= currentTab and heroFrom ~= currentTab) or soldOut(picked) then", 1, true)
assert(a and b and b > a, "layout block")
src = src:sub(1, a - 1) .. [[	gridLayoutKept = gridLayoutKept or grid:FindFirstChildOfClass("UIGridLayout")
	if gridLayoutKept then gridLayoutKept.Parent = nil end
	layoutCards() -- (7 Dec, store-design v3: one big FEATURE card, owned cards last)
]] .. src:sub(b)

-- the v3 block: just before `function refresh()` (layoutCards) -------------------------------------------------------
rep([[
function refresh()
	-- (THANK YOU, but a pass isn't owned any more / ownership arrived late: feature one again)]], [[
-- (7 Dec, store-design v3; owner: "in most popular games, the expensive / special one is always the most filled out in the
-- frame like take over the most") each tab has ONE FEATURE card, 2 columns x 2 rows, top-left: the biggest picture
-- breaking the top edge, turning rays, the full rim. Which one (only if you don't own it): PASSES the AUTO + 2X EXP
-- bundle, else VIP; AURAS the LIMITED aura; BOOSTS the Starter / Premium Pack; COINS the biggest pack. The rest are normal
-- cards in 4 columns around and under it; owned cards go last. Study: Research/offer_design_2026-12-07/store_hierarchy.md
local FEATURE = { Passes = { "AutoGainsPack", "VIP" }, Auras = { "Aura_NorthStar" }, Boosts = { "StarterPack", "PremiumPack", "DnaTokenPack" }, Coins = { "CoinsLarge" } }
local function uiScale(gui: Instance): number
	local s = 1
	local node = gui
	while node do
		local u = node:FindFirstChildOfClass("UIScale")
		if u then s *= u.Scale end
		node = node.Parent
	end
	return s
end
function layoutCards()
	local list = {}
	for _, c in pairs(cards) do
		if c.cell.Visible then
			c.ownedNow = owned(c.entry)
			table.insert(list, c)
		end
	end
	local feature = nil
	for _, key in ipairs(FEATURE[currentTab] or {}) do
		local c = cards[key]
		if c and c.cell.Visible and not c.ownedNow then feature = c break end
	end
	table.sort(list, function(x, y)
		if (x == feature) ~= (y == feature) then return x == feature end
		if x.ownedNow ~= y.ownedNow then return not x.ownedNow end
		if x.cell.LayoutOrder ~= y.cell.LayoutOrder then return x.cell.LayoutOrder < y.cell.LayoutOrder end
		return x.entry.item.key < y.entry.item.key
	end)
	local gap = 11
	local scale = uiScale(grid)
	local W = math.max(100, grid.AbsoluteSize.X / scale - 4)
	local H = math.max(100, grid.AbsoluteSize.Y / scale - 4)
	local shown = #list
	local cols = if feature or shown > 6 then 4 else 3
	local slots = 0 -- (cells a 1 x 1 card can take)
	if feature then slots = shown - 1 + 4 else slots = shown end
	local rows = math.ceil(slots / cols)
	local oneRow = not feature and shown <= cols
	-- two rows fill the view; with a third row they are a little shorter so the next row peeks in
	local rowH = if oneRow then H * 0.75 elseif rows > 2 then (H - 9 - 2 * gap) / 2.3 else (H - 9 - gap) / 2
	local colW = (W - gap * (cols - 1)) / cols
	local taken = {}
	local function free(r, c) return not taken[r * 10 + c] end
	if feature then
		taken[0], taken[1], taken[10], taken[11] = true, true, true, true
	end
	local maxBottom = 0
	for i, c in ipairs(list) do
		c.isFeature = c == feature
		local x, y, w, h
		if c.isFeature then
			x, y, w, h = 0, 9, colW * 2 + gap, rowH * 2 + gap
		else
			local r, col = 0, 0
			local n = 0
			while true do
				r, col = n // cols, n % cols
				if free(r, col) then break end
				n += 1
			end
			taken[r * 10 + col] = true
			if oneRow then
				local at = (i - 1) + (cols - shown) / 2
				x, y = at * (colW + gap), H * 0.125
			else
				x, y = col * (colW + gap), 9 + r * (rowH + gap)
			end
			w, h = colW, rowH
		end
		c.cell.Size = UDim2.fromOffset(w, h)
		c.cell.Position = UDim2.fromOffset(x, y)
		maxBottom = math.max(maxBottom, y + h + 6)
		ironLayout(c, oneRow)
	end
	-- the short last row: centred
	if not oneRow and not feature then
		local last = rows - 1
		local inLast = shown - last * cols
		if inLast > 0 and inLast < cols then
			local shiftX = (cols - inLast) * (colW + gap) / 2
			for i = last * cols + 1, shown do
				local c = list[i]
				c.cell.Position = c.cell.Position + UDim2.fromOffset(shiftX, 0)
			end
		end
	end
	local scrolls = maxBottom > H + 6
	grid.AutomaticCanvasSize = Enum.AutomaticSize.None
	grid.CanvasSize = UDim2.fromOffset(0, if scrolls then maxBottom + 4 else 0)
	grid.ScrollingEnabled = scrolls
	grid.ScrollBarThickness = if scrolls then 3 else 0
	if not scrolls then grid.CanvasPosition = Vector2.zero end
end

function refresh()
	-- (THANK YOU, but a pass isn't owned any more / ownership arrived late: feature one again)]])
rep([[local refresh, select, endlessFull, soldOut, itemText -- (below)]], [[local refresh, select, endlessFull, soldOut, itemText, layoutCards -- (below)]])

-- 7 pass auras: the buy button prompts the pass ---------------------------------------------------------------------
rep([[	if picked and picked.isAura then
		openAura(picked)
		return
	end]], [[	if picked and picked.isAura then
		-- (7 Dec, store-design v3: a Robux aura is bought right here: its pass, the Aura Pack or VIP)
		local pass = picked.item.pass and Monetization.PassByKey[picked.item.pass]
		if pass and pass.id and not owned(picked) then
			Remotes.PlayerAction:FireServer("ShopEvent", { event = "StorePrompt" })
			MarketplaceService:PromptGamePassPurchase(player, pass.id)
			return
		end
		openAura(picked)
		return
	end]])

-- 4 / 5 / 6 the card looks: a wrapper block just before openAura ----------------------------------------------------------
rep([[
-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]], [[
do -- (7 Dec, store-design v3) OWNED, full-bleed aura cards, the FEATURE card, Robux auras' price and words
	local GREEN_FACE, GREEN_RIM = Color3.fromHex("#1E8A2C"), Color3.fromHex("#8CF56A")
	-- OWNED (owner: the flat grey "OWNED" bar looked "basic and plain and placeholdery"): no dead button. A green ribbon
	-- with a check on the card's top edge, the card lit in its own colour ("yours"), the name and line drop into the
	-- button's place; owned cards sort last.
	local function ownedRibbon(parent: Instance, text: string, z: number, big: boolean?)
		local r, t = ribbon(parent, text, GREEN_FACE, GREEN_RIM, Color3.new(1, 1, 1), z)
		r.Name = "OwnedRibbon"
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder, Parent = r })
		t.LayoutOrder = 2
		local tick = Pieces.Icon("check", Color3.new(1, 1, 1), { Name = "Check", LayoutOrder = 1, Size = UDim2.fromOffset(if big then 15 else 11, if big then 15 else 11), ZIndex = z + 1, Parent = r })
		tick:SetAttribute("KeepColor", true)
		if big then
			r.Size = UDim2.fromOffset(0, 28)
			t.TextSize = 15
		end
		return r
	end
	local function passPrice(entry): number?
		local key = entry.item.pass
		local c = key and cards[key]
		if c then return priceOf(c.entry) end
		local pass = key and Monetization.PassByKey[key]
		return pass and pass.price
	end
	local AURA_LINE = { AuraPack = "In the Aura Pack", VIP = "Comes with VIP" }

	local setFootOld3 = setFoot
	setFoot = function(card, isOwned: boolean, price: number?, isPicked: boolean?)
		local entry = card.entry
		if not isOwned and entry.isAura and entry.item.pass then
			entry.isAura = false -- (just for the foot: the pass's green price button)
			local ok, err = pcall(setFootOld3, card, false, passPrice(entry), isPicked)
			entry.isAura = true
			if not ok then warn(err) end
		else
			setFootOld3(card, isOwned, price, isPicked)
		end
		local tag = card.cell:FindFirstChild("OwnedRibbon")
		if isOwned then
			card.foot.Visible = false
			if card.priceBtn then card.priceBtn.Visible = false end
			if not tag then tag = ownedRibbon(card.cell, "OWNED", 7) end
			tag.Visible = true
		elseif tag then
			tag.Visible = false
		end
		local other = card.cell:FindFirstChild("Ribbon")
		if other then other.Visible = not isOwned end
		card.ownedNow = isOwned
	end

	local ironLayoutOld = ironLayout
	ironLayout = function(card, oneRow: boolean)
		local entry = card.entry
		local tile = card.tile
		-- a Robux aura's one line: where it comes from (true, short)
		if entry.isAura and entry.item.pass and not tile:FindFirstChild("Benefit") then
			local benefit = Kit.Text({ Name = "Benefit", Text = AURA_LINE[entry.item.pass] or "", Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#E6EEF9"),
				AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -35), Size = UDim2.new(1, -12, 0, 14), ZIndex = 4, Parent = tile })
			benefit:SetAttribute("AllowSmall", true)
			benefit:SetAttribute("KeepColor", true)
			card.benefit = card.benefit or benefit
		end
		ironLayoutOld(card, oneRow)
		local name, benefit = tile:FindFirstChild("Name"), tile:FindFirstChild("Benefit")
		local shift = if card.ownedNow then 26 else 0 -- (owned: no button, the words drop into its place)
		if card.isFeature then
			-- the FEATURE card: a bigger name, the line, a bigger price button; the picture takes the rest and breaks the top
			if name then
				name.Position, name.Size = UDim2.new(0.5, 0, 1, -64), UDim2.new(1, -16, 0, 28)
				Kit.Fit(name, 28, 14)
			end
			if benefit then
				benefit.Position, benefit.Size = UDim2.new(0.5, 0, 1, -48), UDim2.new(1, -16, 0, 17)
				Kit.Fit(benefit, 16, 10)
			end
			if card.priceBtn then
				card.priceBtn.Size = UDim2.new(1, -28, 0, 34)
				card.priceBtn.Position = UDim2.new(0.5, 0, 1, -8)
			end
			card.foot.Size = UDim2.new(1, -28, 0, 30)
			if not entry.item.fullBleed then
				card.artY = -8
				card.art.Position = UDim2.new(0.5, 0, 0, -8)
				card.art.Size = UDim2.new(0.86, 0, 1, -82)
				local mid = UDim2.new(0.5, 0, 0.5, -46)
				card.light.Position, card.rays.Position = mid, mid
				card.light.Size, card.rays.Size = UDim2.fromScale(1.15, 1.15), UDim2.fromScale(1.5, 1.5)
			end
		else
			if card.priceBtn then
				card.priceBtn.Size = UDim2.new(1, -14, 0, 26)
				card.priceBtn.Position = UDim2.new(0.5, 0, 1, -6)
			end
			card.foot.Size = UDim2.new(1, -14, 0, 24)
			card.light.Size, card.rays.Size = UDim2.fromScale(1.05, 1.05), UDim2.fromScale(1.3, 1.3)
			if shift > 0 then
				if name then name.Position = name.Position + UDim2.fromOffset(0, shift) end
				if benefit then benefit.Position = benefit.Position + UDim2.fromOffset(0, shift) end
				if not entry.item.fullBleed then
					card.art.Size = card.art.Size + UDim2.fromOffset(0, shift)
					card.light.Position = card.light.Position + UDim2.fromOffset(0, shift / 2)
					card.rays.Position = card.light.Position
				end
			end
		end
		-- full-bleed aura art (owner: "the icons look pretty small compared to the frame"): the picture IS the card face,
		-- the name sits over its lower part on a dark fade
		if entry.item.fullBleed then
			card.noBob = true
			card.artY = 3
			card.art.AnchorPoint = Vector2.new(0.5, 0)
			card.art.Position = UDim2.new(0.5, 0, 0, 3)
			card.art.Size = UDim2.new(1, -6, 1, -6)
			card.art.ScaleType = Enum.ScaleType.Crop
			card.art.ZIndex = 2
			if not card.art:FindFirstChildOfClass("UICorner") then New("UICorner", { CornerRadius = UDim.new(0, 6), Parent = card.art }) end
			local fade = tile:FindFirstChild("ArtFade")
			if not fade then
				fade = New("Frame", { Name = "ArtFade", BackgroundColor3 = Color3.fromHex("#07080B"), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
					Size = UDim2.new(1, -6, 0.5, 0), ZIndex = 3, Parent = tile }, {
					New("UICorner", { CornerRadius = UDim.new(0, 6) }),
					New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.35), NumberSequenceKeypoint.new(1, 0.05) }) }),
				})
			end
			card.light.Visible = false
			card.rays.Visible = false
		end
	end

	local ironStateOld = ironState
	ironState = function(c, isPicked: boolean)
		ironStateOld(c, isPicked)
		if c.isFeature then
			c.border.Color, c.border.Thickness = c.rim, 3
			c.light.ImageTransparency = 0.05
			c.rays.ImageTransparency = 0.35
		elseif c.ownedNow then
			-- "yours": lit in its own colour, a green edge
			c.border.Color = if isPicked then GREEN_RIM else GREEN_RIM:Lerp(STEEL_BOTTOM, 0.35)
			c.light.ImageTransparency = if isPicked then 0.1 else 0.25
		end
	end

	-- the hero: OWNED is a green ribbon, not a grey dead button; a Robux aura shows its own words, full-bleed picture and price
	local heroOwnedTag = ownedRibbon(hero, "YOURS FOREVER", 6, true)
	heroOwnedTag.AnchorPoint = Vector2.new(0.5, 1)
	heroOwnedTag.Position = UDim2.new(0.5, 0, 1, -16)
	heroOwnedTag.Visible = false
	local itemTextOld3 = itemText
	itemText = function(entry)
		local aura = entry.isAura and Auras.ById[entry.item.auraId]
		if aura and entry.item.pass then
			local bonus = aura.bonus or "Glow while you lift"
			if owned(entry) then
				return string.format('<font color="#FFCA42">YOURS</font>\n%s\nWear it from ITEMS > AURAS', bonus)
			elseif entry.item.pass == "VIP" then
				return string.format('<font color="#FFCA42">COMES WITH VIP</font>\n%s\n+25%% coins, VIP gym, daily roll', bonus)
			end
			return string.format('<font color="#FFCA42">IN THE AURA PACK</font>\n%s\n5 auras: Inferno, Blood Moon,\nVoid, Neon and Galaxy', bonus)
		end
		return itemTextOld3(entry)
	end
	local paintOld3 = paintHeroFor
	paintHeroFor = function(entry)
		paintOld3(entry)
		local corner = heroArt:FindFirstChild("BleedCorner")
		if entry.item.fullBleed then
			-- the picture is the card: as wide as the panel allows, the words under it
			local heroH = modal.group.Size.Y.Offset - Kit.TitleHeight - 14 - (if links.Visible then LINK_H + LINK_GAP else 0)
			local size = math.floor(math.clamp(heroH - 172, 96, HERO_W - 24))
			local top = 10
			heroArt.ScaleType = Enum.ScaleType.Crop
			if not corner then New("UICorner", { Name = "BleedCorner", CornerRadius = UDim.new(0, 8), Parent = heroArt }) end
			heroArt.Size, heroArt.Position = UDim2.fromOffset(size, size), UDim2.new(0.5, 0, 0, top + size / 2)
			heroStage:SetAttribute("ArtTop", nil)
			heroStage.Visible, heroGlowDot.Visible = false, false
			local y = top + size + 4
			heroName.Position = UDim2.new(0.5, 0, 0, y)
			y += 26
			heroText.Position = UDim2.new(0.5, 0, 0, y)
			heroText.Size = UDim2.new(1, -20, 0, math.max(30, heroH - y - 52))
			local words = heroText.Text
			heroText.Text = ""
			heroText.Text = words
		else
			if corner then corner:Destroy() end
			heroArt.ScaleType = Enum.ScaleType.Fit
		end
	end
	local refreshOld3 = refresh
	refresh = function()
		refreshOld3()
		if not picked or showThanks then
			heroOwnedTag.Visible = false
			return
		end
		local isOwned = owned(picked)
		-- an owned pass / product: the ribbon, never a grey button
		heroOwnedTag.Visible = heroOwned.Visible
		heroOwned.Visible = false
		if picked.isAura and picked.item.pass then
			local robux = buy:FindFirstChild("Icon")
			if isOwned then
				Kit.SetButton(buy, "Gold", "Wear it")
				if robux then robux.Visible = false end
			else
				local price = passPrice(picked)
				Kit.SetButton(buy, "Go", if price then Kit.Format(price) else "Buy")
				if robux then robux.Visible = price ~= nil end
			end
		end
	end
	modal.group:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if modal.isOpen() then task.defer(refresh) end
	end)
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]])

-- (the comment that read like a real count)
rep([[count the server puts on ReplicatedStorage ("312 / 500 left")]], [[count the server puts on ReplicatedStorage ("N / 500 left": stock minus real sales, LimitedService)]])

local fn, err = loadstring(src)
assert(fn, err)
_G.StoreV3 = { from = original, to = src } -- (apply: ScriptEditorService:UpdateSourceAsync when sc.Source == from)
return "ok " .. #src
