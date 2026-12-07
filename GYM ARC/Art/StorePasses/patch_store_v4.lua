-- store-design v4 (7 Dec): the LOOKS for payer-conversion's honest tricks (v2929 API, shared note
-- payer-conversion-tricks-api-for-offer-design.md): bundle 2 card, daily deal card, real owner counts, ladder "Next" chip,
-- BEST VALUE by the real rate, GIFT button + player picker. Text patches, each must match exactly once.
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end

-- tables used while the tiles are built
rep([[ExtraTrainer = { "#FFB765", "#C97A23" }, ExtraTrainer2 = { "#E6BA60", "#BA801C" },]],
	[[ExtraTrainer = { "#FFB765", "#C97A23" }, ExtraTrainer2 = { "#E6BA60", "#BA801C" },
	VipCoinsPack = { "#FFD66B", "#D99A16" }, -- (7 Dec v4: bundle 2, VIP gold)]])
rep([[	Pumped = Color3.fromHex("#F0462E"), AutoGainsPack = Rarity.Rare, -- (7 Dec, store-design: PUMPED red-gold, the bundle the 2X blue)]],
	[[	Pumped = Color3.fromHex("#F0462E"), AutoGainsPack = Rarity.Rare, -- (7 Dec, store-design: PUMPED red-gold, the bundle the 2X blue)
	VipCoinsPack = Rarity.Legendary, -- (7 Dec v4: bundle 2)]])
rep([[	AutoGainsPack = { card = "Separately 498", hook = "AUTO REP + 2X EXP", "Reps for you, hands-free", "Every rep gives 2x EXP", "Separately 498" },]],
	[[	AutoGainsPack = { card = "Separately 498", hook = "AUTO REP + 2X EXP", "Reps for you, hands-free", "Every rep gives 2x EXP", "Separately 498" },
	-- (7 Dec v4) bundle 2: the 3rd line and the card line are the live "Separately" sum (refresh below), never a struck price
	VipCoinsPack = { card = "Separately 448", hook = "VIP + 2X COINS", "Every VIP perk: +25% coins, VIP gym", "Every coin you earn x2", "Separately 448" },]])
-- BEST VALUE: on the coin pack with the most coins per Robux (Config sets `best` from the real rates, never by hand)
rep([=[	local words = if entry.isPass and entry.item.key == Monetization.BestSeller then "MOST BOUGHT" else ({ ExtraTrainer = "+1 SLOT", ExtraTrainer2 = "4TH SLOT" })[entry.item.key]]=],
	[=[	local words = if entry.isPass and entry.item.key == Monetization.BestSeller then "MOST BOUGHT" else ({ ExtraTrainer = "+1 SLOT", ExtraTrainer2 = "4TH SLOT" })[entry.item.key]
	if not words and entry.item.coins and entry.item.best then words = "BEST VALUE" end -- (7 Dec v4: the real best rate)]=])
-- the daily deal products: cards in BOOSTS (only today's shows; no id = never)
rep([[-- (owner, 27 Oct) SKINS: the alter variants (Config/Alters.Variants) that have their skin and are on sale]],
	[[-- (7 Dec, store-design v4) the DAILY DEAL products (Monetization.DailyDeal, payer-conversion): each is a card in BOOSTS, only
-- today's shows (soldOut below), with a REAL countdown to the next deal (00:00 UTC) and the real "Separately" sum.
for _, product in ipairs(Monetization.Products) do
	if product.deal and product.id and Monetization.Allowed(product.key) then
		table.insert(items, { item = product, isDeal = true, tab = "Boosts" })
	end
end
-- (owner, 27 Oct) SKINS: the alter variants (Config/Alters.Variants) that have their skin and are on sale]])

-- the v4 block: after the v3 block, before openAura
rep([[
-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]], [[
do -- (7 Dec, store-design v4) bundle 2, the daily deal, owner counts, the ladder chip, gifting
	local Boosts = require(Shared.Config.Boosts)
	FEATURE.Passes = { "AutoGainsPack", "VipCoinsPack", "VIP" }
	FEATURE.Boosts = { "StarterPack", "PremiumPack", "Deal_GymRatDay", "Deal_TitanDay", "Deal_PowerDay", "Deal_StaminaDay", "DnaTokenPack" }
	FEATURE.Coins = { "CoinsHuge", "CoinsLarge" }
	local function clock(seconds: number): string
		seconds = math.max(0, math.floor(seconds))
		local h, m = seconds // 3600, (seconds % 3600) // 60
		return if h > 0 then (h .. "h " .. m .. "m") else (m .. "m " .. (seconds % 60) .. "s")
	end
	local function dealSeparately(item): string
		return "Separately " .. Kit.Format(Monetization.DealSeparately(item))
	end

	-- the deal's picture: its real items' icons side by side, each with its count (no new art needed)
	local artForOld = artFor
	artFor = function(image: ImageLabel, entry)
		local holder = image:FindFirstChild("DealArt")
		if not entry.isDeal then
			if holder then holder:Destroy() end
			return artForOld(image, entry)
		end
		image.Image = ""
		if holder then holder:Destroy() end
		holder = New("Frame", { Name = "DealArt", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = image.ZIndex, Parent = image })
		local list = {}
		for key, n in pairs(entry.item.items or {}) do table.insert(list, { key = key, n = n }) end
		table.sort(list, function(a, b) return a.n > b.n or (a.n == b.n and a.key < b.key) end)
		local count = #list
		for i, it in ipairs(list) do
			local x = if count == 1 then 0.5 else 0.22 + 0.56 * (i - 1) / (count - 1)
			local front = (count == 3 and i == 2) or count < 3
			local size = if front then 0.7 else 0.56
			local icon = New("ImageLabel", { Name = it.key, BackgroundTransparency = 1, Image = Boosts.Art[it.key] or "", ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.52), Size = UDim2.fromScale(size, size), SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ZIndex = image.ZIndex + (if front then 1 else 0), Parent = holder })
			local tag = Kit.Text({ Name = "Count", Text = "x" .. it.n, Font = "Chunky", TextSize = 18, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1.02, 1.02),
				Size = UDim2.fromScale(0.6, 0.3), ZIndex = icon.ZIndex + 2, Parent = icon })
			tag.TextXAlignment = Enum.TextXAlignment.Right
			tag.TextScaled = true
		end
	end

	-- only today's deal shows
	local soldOutOld4 = soldOut
	soldOut = function(entry)
		if entry.isDeal then
			local deal = Monetization.DailyDeal()
			return not (deal and deal.key == entry.item.key)
		end
		return soldOutOld4(entry)
	end

	-- the deal's words in the detail panel: what's inside, the real sum, the real time left
	local itemTextOld4 = itemText
	itemText = function(entry)
		if entry.isDeal then
			local _, left = Monetization.DailyDeal()
			return string.format('<font color="#FFCA42">DAILY DEAL · %s LEFT</font>\n%s\n%s\nA new deal every day', clock(left or 0), entry.item.text or "", dealSeparately(entry.item))
		end
		return itemTextOld4(entry)
	end

	-- the ladder's NEXT STEP on an owned pass card (Monetization.NextStep: the first pass on sale you don't own)
	local setFootOld4 = setFoot
	setFoot = function(card, isOwned: boolean, price: number?, isPicked: boolean?)
		setFootOld4(card, isOwned, price, isPicked)
		local nxt = isOwned and card.entry.isPass and Monetization.NextStep() or nil
		local target = nxt and cards[nxt.key]
		local chip = card.tile:FindFirstChild("NextChip")
		if target and target.cell.Visible ~= nil then
			local words = "NEXT: " .. string.upper(nxt.name)
			if not chip then
				chip = Kit.Button("Gold", words, { Name = "NextChip", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -14, 0, 24),
					ZIndex = 5, Parent = card.tile }, { width = 1, height = 24, textSize = 12 })
				chip.Activated:Connect(function()
					local n = Monetization.NextStep()
					local c = n and cards[n.key]
					if c and c.pick then c.pick() end
				end)
			else
				Kit.SetButton(chip, "Gold", words)
			end
			chip.Visible = true
			local label = chip:FindFirstChild("Label")
			if label then Kit.Fit(label, 12, 8) end
		elseif chip then
			chip.Visible = false
		end
		card.nextChip = chip
	end
	local ironLayoutOld4 = ironLayout
	ironLayout = function(card, oneRow: boolean)
		-- (an owned card with the NEXT chip keeps its words where they are: the chip sits in the button's place)
		local keep = card.ownedNow
		if card.nextChip and card.nextChip.Visible then card.ownedNow = false end
		if card.entry.isDeal and not card.dealRibbon then
			local _, words = ribbon(card.cell, "DAILY DEAL", Color3.fromHex("#1F3F8F"), Color3.fromHex("#6FB6FF"), Color3.new(1, 1, 1), 6)
			card.dealRibbon = words
			card.hasRibbon = true
		end
		ironLayoutOld4(card, oneRow)
		card.ownedNow = keep
		if card.entry.isDeal then
			local tile = card.tile
			local benefit = tile:FindFirstChild("Benefit")
			if not benefit then
				benefit = Kit.Text({ Name = "Benefit", Text = dealSeparately(card.entry.item), Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#D2D7E0"),
					AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -34), Size = UDim2.new(1, -8, 0, 13), ZIndex = 4, Parent = tile })
				benefit:SetAttribute("AllowSmall", true)
				benefit:SetAttribute("KeepColor", true)
				Kit.Fit(benefit, 12, 9)
				ironLayoutOld4(card, oneRow) -- (again, now with the line)
			end
		end
	end

	-- the real countdown on the deal's ribbon (and the detail panel), once a second while the Store is open
	task.spawn(function()
		while true do
			task.wait(1)
			if modal.isOpen() then
				local deal, left = Monetization.DailyDeal()
				local c = deal and cards[deal.key]
				if c and c.dealRibbon and c.cell.Visible then c.dealRibbon.Text = "DAILY DEAL · " .. clock(left) end
				if deal and picked and picked.isDeal and picked.item.key == deal.key and not showThanks then
					local words = itemText(picked)
					if heroText.Text ~= words then heroText.Text = words end
				end
				-- (the day turned: another deal is today's)
				if c and not c.cell.Visible then refresh() end
			end
		end
	end)

	-- REAL OWNER COUNTS ("1,204 lifters own this"): a 4th row in the detail panel's list; never under 100 (Monetization.Owners)
	local ownersRow = Kit.Text({ Name = "Owners", LayoutOrder = 4, Text = "", Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#8FD0FF"), TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 16), Visible = false, ZIndex = 5, Parent = heroPerks })
	ownersRow:SetAttribute("KeepColor", true)
	ownersRow:SetAttribute("AllowSmall", true)

	-- GIFT: a gold Gift button beside Buy (or under OWNED) when the pass has a gift product; a player picker over the Store
	local giftBtn = Kit.Button("Gold", "Gift", { Name = "Gift", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -8), Visible = false, ZIndex = 4, Parent = hero },
		{ width = HALF_W, height = 36, textSize = 15, icon = "gift" })
	local layer = New("TextButton", { Name = "GiftLayer", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35,
		Size = UDim2.fromScale(1, 1), ZIndex = 40, Visible = false, Parent = modal.body }, { New("UICorner", { CornerRadius = UDim.new(0, 12) }) })
	local sheet = New("TextButton", { Name = "Sheet", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 400, 1, -16), ZIndex = 41, Parent = layer }, {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(STEEL_TOP, STEEL_BOTTOM) }),
		New("UIStroke", { Color = STAGE_GOLD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local sheetTitle = Kit.Text({ Name = "Title", Text = "GIFT", Font = "Chunky", TextSize = 20, Upper = true, TextColor3 = Color3.fromHex("#FFCA42"), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -70, 0, 24), ZIndex = 42, Parent = sheet })
	sheetTitle:SetAttribute("KeepColor", true)
	Kit.Fit(sheetTitle, 20, 12)
	local sheetSub = Kit.Text({ Name = "Sub", Text = "Pick who gets it. It's theirs forever.", Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#C7D5EA"),
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -70, 0, 15), ZIndex = 42, Parent = sheet })
	sheetSub:SetAttribute("KeepColor", true)
	local closeGift = Kit.CloseButton({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(38, 38), ZIndex = 43, Parent = sheet })
	local listFrame = New("ScrollingFrame", { Name = "List", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 54), Size = UDim2.new(1, -20, 1, -62),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = Colors.Muted, ZIndex = 42, Parent = sheet }, {
		New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local emptyText = Kit.Text({ Name = "Empty", Text = "Nobody else is in this server yet.", Font = "Strong", TextSize = 13, TextColor3 = Color3.fromHex("#C7D5EA"),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 20), Size = UDim2.new(1, -30, 0, 18), ZIndex = 42, Visible = false, Parent = sheet })
	emptyText:SetAttribute("KeepColor", true)
	local giftKey = nil
	local function closePicker() layer.Visible = false giftKey = nil end
	closeGift.Activated:Connect(closePicker)
	layer.Activated:Connect(closePicker)
	local function fillPicker()
		for _, child in ipairs(listFrame:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
		local others = {}
		for _, p in ipairs(Players:GetPlayers()) do if p ~= player then table.insert(others, p) end end
		table.sort(others, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
		emptyText.Visible = #others == 0
		for i, p in ipairs(others) do
			local has = p:GetAttribute("Pass_" .. giftKey) == true
			local row = New("Frame", { Name = p.Name, LayoutOrder = i, BackgroundColor3 = Color3.fromHex("#0C0E12"), BackgroundTransparency = 0.2, Size = UDim2.new(1, -4, 0, 46), ZIndex = 42, Parent = listFrame }, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
				New("UIStroke", { Color = Color3.fromHex("#B8C4D4"), Transparency = 0.85, Thickness = 1 }),
			})
			local face = New("ImageLabel", { Name = "Face", BackgroundColor3 = Color3.fromHex("#2A3140"), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(36, 36),
				ZIndex = 43, Parent = row }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
			task.spawn(function()
				local ok, image = pcall(function() return Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
				if ok then face.Image = image end
			end)
			Kit.Text({ Name = "Name", Text = p.DisplayName, Font = "Chunky", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(50, 5), Size = UDim2.new(1, -150, 0, 18),
				ZIndex = 43, Parent = row })
			Kit.Text({ Name = "User", Text = "@" .. p.Name, Font = "Strong", TextSize = 11, TextColor3 = Color3.fromHex("#9AA7BA"), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(50, 24),
				Size = UDim2.new(1, -150, 0, 14), ZIndex = 43, Parent = row }):SetAttribute("KeepColor", true)
			local send = Kit.Button(if has then "Disabled" else "Go", if has then "Has it" else "Gift", { Name = "Send", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
				ZIndex = 43, Parent = row }, { width = 88, height = 32, textSize = 14 })
			if not has then
				send.Activated:Connect(function()
					if not giftKey then return end
					Audio.PlayUI("Click")
					Remotes.PlayerAction:FireServer("ShopEvent", { event = "StorePrompt" })
					Remotes.PlayerAction:FireServer("GiftPass", { pass = giftKey, to = p.UserId }) -- (the server checks, keeps the pick, opens the prompt)
					closePicker()
				end)
			end
		end
	end
	giftBtn.Activated:Connect(function()
		if not picked or not picked.isPass or not Monetization.GiftProduct(picked.item.key) then return end
		Audio.PlayUI("Click")
		giftKey = picked.item.key
		local credit = tonumber(player:GetAttribute("GiftCredit_" .. giftKey)) or 0
		sheetTitle.Text = "GIFT " .. string.upper(picked.item.name)
		sheetSub.Text = if credit > 0 then (credit .. " gift ready to send: it's already paid") else "Pick who gets it. It's theirs forever."
		fillPicker()
		layer.Visible = true
	end)
	Players.PlayerAdded:Connect(function() if layer.Visible then fillPicker() end end)
	Players.PlayerRemoving:Connect(function() if layer.Visible then task.defer(fillPicker) end end)
	modal.gui:GetPropertyChangedSignal("Enabled"):Connect(function() if not modal.gui.Enabled then closePicker() end end)

	local refreshOld4 = refresh
	refresh = function()
		refreshOld4()
		-- bundle 2's live "Separately" and the deal's line (the refresh above already does the first bundle)
		for _, c in pairs(cards) do
			if c.entry.isDeal then
				local benefit = c.tile:FindFirstChild("Benefit")
				local line = dealSeparately(c.entry.item)
				if benefit and benefit.Text ~= line then benefit.Text = line end
			end
		end
		local heroOwnedTag = hero:FindFirstChild("OwnedRibbon")
		if heroOwnedTag then heroOwnedTag.Position = UDim2.new(0.5, 0, 1, -16) end
		giftBtn.Visible = false
		ownersRow.Visible = false
		if not picked or showThanks then return end
		local key = picked.item.key
		-- owner counts (passes only, real, 100+)
		local n = picked.isPass and Monetization.Owners(key)
		if n and heroPerks.Visible and heroPerks.Size.Y.Offset >= 94 then
			ownersRow.Text = Kit.Format(n) .. " lifters own this"
			ownersRow.Visible = true
		end
		-- gift
		if picked.isPass and Monetization.GiftProduct(key) and player:GetAttribute("PassesChecked") then
			local credit = tonumber(player:GetAttribute("GiftCredit_" .. key)) or 0
			Kit.SetButton(giftBtn, "Gold", if credit > 0 then ("Send gift (" .. credit .. ")") else "Gift")
			giftBtn.Visible = true
			if owned(picked) then
				-- owned: the ribbon goes up, the Gift button takes the whole width
				if heroOwnedTag then heroOwnedTag.Position = UDim2.new(0.5, 0, 1, -52) end
				giftBtn.Size, giftBtn.AnchorPoint, giftBtn.Position = UDim2.fromOffset(HERO_W - 20, 36), Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -8)
			else
				giftBtn.Size, giftBtn.AnchorPoint, giftBtn.Position = UDim2.fromOffset(HALF_W, 36), Vector2.new(1, 1), UDim2.new(1, -10, 1, -8)
				buy.Size, buy.AnchorPoint, buy.Position = UDim2.fromOffset(HALF_W, 36), Vector2.new(0, 1), UDim2.new(0, 10, 1, -8)
				local buyLabel = buy:FindFirstChild("Label")
				if buyLabel then buyLabel.TextSize = 15 end
			end
		end
	end
	for _, pass in ipairs(Monetization.Passes) do
		player:GetAttributeChangedSignal("GiftCredit_" .. pass.key):Connect(function() if modal.isOpen() then refresh() end end)
		ReplicatedStorage:GetAttributeChangedSignal("Owners_" .. pass.key):Connect(function() if modal.isOpen() then refresh() end end)
	end
	Remotes.PlayerEvent.OnClientEvent:Connect(function(kind)
		if (kind == "GiftSent" or kind == "GiftCredit" or kind == "GiftFailed" or kind == "GiftReceived") and modal.isOpen() then refresh() end
	end)
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]])

-- the COLLECTION SHELF (payer-conversion #6): every ladder pass on sale in a row at the top of PASSES, owned lit, missing
-- as dark silhouettes, "2 / 6"; a tap picks that pass. Real ownership only (Monetization.Collection).
rep([[
-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]], [[
do -- (7 Dec, store-design v4) the collection shelf
	local SHELF = 42
	local shelf = New("Frame", { Name = "Shelf", BackgroundColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, -4, 0, SHELF - 8), Visible = false, ZIndex = 2, Parent = grid }, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(STEEL_TOP, STEEL_BOTTOM) }),
		New("UIStroke", { Color = Color3.fromHex("#B8C4D4"), Transparency = 0.82, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	local shelfLabel = Kit.Text({ Name = "Label", Text = "COLLECTION", Font = "Chunky", TextSize = 13, TextColor3 = Color3.fromHex("#FFCA42"), TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0, 92, 1, 0), ZIndex = 3, Parent = shelf })
	shelfLabel:SetAttribute("KeepColor", true)
	local shelfCount = Kit.Text({ Name = "Count", Text = "", Font = "Number", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(102, 0), Size = UDim2.new(0, 50, 1, 0), ZIndex = 3, Parent = shelf })
	local row = New("Frame", { Name = "Row", BackgroundTransparency = 1, Position = UDim2.fromOffset(156, 0), Size = UDim2.new(1, -164, 1, 0), ZIndex = 3, Parent = shelf }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local shelfSig = nil
	local function paintShelf()
		local list, ownedCount = Monetization.Collection()
		shelfCount.Text = ownedCount .. " / " .. #list
		local sig = ""
		for _, it in ipairs(list) do sig ..= it.pass.key .. (if it.owned then "1" else "0") end
		if sig == shelfSig then return end
		shelfSig = sig
		for _, child in ipairs(row:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
		for i, it in ipairs(list) do
			local icon = New("ImageButton", { Name = it.pass.key, LayoutOrder = i, BackgroundTransparency = 1, AutoButtonColor = false, ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(SHELF - 12, SHELF - 12), ZIndex = 4, Parent = row })
			if it.pass.art then Pieces.Apply(icon, it.pass.art) end
			if it.owned then
				local tick = New("Frame", { Name = "Owned", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1.05, 1.05), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.fromHex("#2FA52A"),
					ZIndex = 6, Parent = icon }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Color3.fromHex("#104B18"), Thickness = 1.2 }) })
				Pieces.Icon("check", Color3.new(1, 1, 1), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.8), ZIndex = 7, Parent = tick })
					:SetAttribute("KeepColor", true)
			else
				icon.ImageColor3 = Color3.fromHex("#0A0C10") -- (a dark silhouette: still to collect)
				icon.ImageTransparency = 0.15
			end
			icon.Activated:Connect(function()
				local c = cards[it.pass.key]
				if c and c.pick then c.pick() end
			end)
		end
	end
	local layoutOld = layoutCards
	layoutCards = function()
		layoutOld()
		local on = currentTab == "Passes"
		local list = on and Monetization.Collection() or {}
		shelf.Visible = on and #list > 1
		if not shelf.Visible then return end
		paintShelf()
		local scale = uiScale(grid)
		local H = math.max(100, grid.AbsoluteSize.Y / scale - 4)
		local bottom = 0
		for _, c in pairs(cards) do
			if c.cell.Visible then
				c.cell.Position = c.cell.Position + UDim2.fromOffset(0, SHELF)
				bottom = math.max(bottom, c.cell.Position.Y.Offset + c.cell.Size.Y.Offset + 6)
			end
		end
		local scrolls = bottom > H + 6
		grid.CanvasSize = UDim2.fromOffset(0, if scrolls then bottom + 4 else 0)
		grid.ScrollingEnabled = scrolls
		grid.ScrollBarThickness = if scrolls then 3 else 0
	end
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]])

-- (7 Dec v4) the v2 store art (Gym League style, wordmark baked in, transparent, Fit): no more top-crops
rep([[	product_starter_pack = { Vector2.new(0, 0), Vector2.new(512, 380) }, -- (31 Oct: the STARTER banner)
	product_premium_pack = { Vector2.new(0, 0), Vector2.new(512, 380) }, -- (31 Oct: the PREMIUM banner)
}]], [[	-- (7 Dec v4: the v2 art shows its own wordmark: nothing is cropped now)
}]])

local fn, err = loadstring(src)
assert(fn, err)
game:GetService("ScriptEditorService"):UpdateSourceAsync(sc, function() return src end)

-- Config: bundle 2's own art (VIP + 2X COINS, Art/StorePasses/bundle_art.py)
local mon = game.ReplicatedStorage.Shared.Config.Monetization
local m = mon.Source
local old = [[price = 329, grants = { "VIP", "DoubleCoins" }, bundle = true, art = "pass_vip" },]]
local a = m:find(old, 1, true)
assert(a and not m:find(old, a + 1, true), "VipCoinsPack art")
m = m:sub(1, a - 1) .. [[price = 329, grants = { "VIP", "DoubleCoins" }, bundle = true, art = "pass_bundle_vip_2x_coins" }, -- (store-design v4: its own art)]] .. m:sub(a + #old)
assert(loadstring(m))
game:GetService("ScriptEditorService"):UpdateSourceAsync(mon, function() return m end)
local ui = game.ReplicatedStorage.Shared.Config.UI
local u = ui.Source
local b = u:find('pass_bundle_auto_2x = "rbxassetid://93214825276344"', 1, true)
assert(b, "ui anchor")
local e = u:find("\n", b, true)
u = u:sub(1, e) .. '\tpass_bundle_vip_2x_coins = "rbxassetid://97086429228029", -- (7 Dec, store-design v4: VIP + 2X COINS bundle, Art/StorePasses/out/bundle_vip_2x_coins.png)\n' .. u:sub(e + 1)
assert(loadstring(u))
game:GetService("ScriptEditorService"):UpdateSourceAsync(ui, function() return u end)
-- (7 Dec v4) wire the v2 in-game card art (Art/StorePasses/ids.md "v2 REDO", art column; pass-art worker)
local V2 = {
	pass_auto_rep = 136706206556784, pass_2x_exp = 83274598928869, pass_2x_coins = 126275603398375, pass_vip = 125650057312251,
	pass_aura_pack = 104612747206941, pass_holiday_pass = 85333737813607, pass_extra_trainer = 114513066627714,
	pass_fourth_trainer = 118694443338955, pass_pumped = 102915509520376, pass_bundle_auto_2x = 115559130513358,
	product_starter_pack = 103278970871606, product_premium_pack = 115366932222566, product_coins_small = 71094538550963,
	product_coins_medium = 137338376067702, product_coins_large = 132943222055099, product_shake_bundle = 122289741443761,
	product_dna_token = 129143362434609, product_canes_150 = 111330740382682, product_canes_500 = 96846167757570,
	product_canes_1600 = 139437518046331,
}
u = ui.Source
for k, id in pairs(V2) do
	local n
	u, n = u:gsub("(\n\t" .. k .. ' = "rbxassetid://)%d+(")', "%1" .. id .. "%2")
	assert(n == 1, "v2 key " .. k .. " x" .. n)
end
local d = u:find('\n\tproduct_dna_token = "rbxassetid://129143362434609",', 1, true)
local de = u:find("\n", d + 1, true)
u = u:sub(1, de) .. '\tproduct_dna_token_x3 = "rbxassetid://103881363599623", -- (7 Dec v4: v2 art, DNA Token x3)\n' .. u:sub(de + 1)
assert(loadstring(u))
game:GetService("ScriptEditorService"):UpdateSourceAsync(ui, function() return u end)
m = mon.Source
local oldDna = [[{ key = "DnaTokenPack", id = 3721356358,]]
local pa = m:find(oldDna, 1, true)
local pb = m:find('art = "product_dna_token"', pa, true)
assert(pa and pb and pb - pa < 400, "DnaTokenPack art")
m = m:sub(1, pb - 1) .. 'art = "product_dna_token_x3"' .. m:sub(pb + #'art = "product_dna_token"')
assert(loadstring(m))
game:GetService("ScriptEditorService"):UpdateSourceAsync(mon, function() return m end)
return "ok " .. #src

--[[ (7 Dec, applied v2942) What actually ran: the above in one paste (the v2 Config writes merged into one Monetization +
one UI write; `[=[ ]=]` on the BEST VALUE rep because its text holds "]]"), then these in-place tweaks after the Play test:
- layoutCards: rows > 2 -> (H - 9 - 2 * gap) / 2.1 (was 2.3): taller small cards, bigger art
- ironLayout: a ribboned card's art top 3 (was 9): its art no longer shrinks under OWNED / MOST BOUGHT
- shelf: a missing pass is dimmed #4A5263 at 0.3 (pure black made the v2 art's glow a black square)
- shelf: only when the grid is >= 330 px tall (pre-UIScale): hidden on a phone, the cards keep their room
- deal art: icons sized by the card's WIDTH (RelativeXX; 2 items 0.48 at x 0.27 / 0.74): never past the edge
- gift picker empty state: the gift icon + "Gifts go to players in your server."
]]
