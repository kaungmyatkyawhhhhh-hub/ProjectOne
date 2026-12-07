-- store-design v6 (7 Dec, owner: "our shop look too basic"): build to the ChatGPT paintover
-- (Research/offer_design_2026-12-07/targets/store_auras_target_chatgpt.png + store_auras_recipe_chatgpt.md).
--   * the window: a steel + gold frame (9-slice art, Art/StoreFrame) and a STORE barbell plaque instead of the flat box
--   * tabs: an icon each, a red dot on AURAS while a LIMITED aura is on sale (true: LimitedService state "on", not yours)
--   * AURAS: 5 columns so the 6 cards + the feature fit in two rows (nothing cut off); each card a back in its aura's
--     colours, a rarity tag, the real perk as a gold pill; the rims breathe (each on its own beat)
--   * North Star: the showpiece: a real stock bar (N / 500 LEFT), ON SALE UNTIL <date>, its perks as pills (Config words),
--     the price button pulses, a shine every 5 s
--   * the left panel on AURAS: AURA INFO (what auras do, where to wear them, how many you own, the rarity key) until a
--     card is tapped; then that card's detail + Buy as before
--   * footer links shorter (34 -> 28)
-- Runs after v5. Text patches, each must match exactly once.
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end

rep("local LINK_H = 34", "local LINK_H = 28 -- (7 Dec v6: the footer links slimmer, owner: \"the footer buttons are too big\")")
rep("	local cols = if feature or shown > 6 then 4 else 3",
	"	local cols = if feature and shown == 7 then 5 elseif feature or shown > 6 then 4 else 3 -- (v6: a feature + 6 fills two rows of 5: nothing cut off)")

rep([=[-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=], [=[do -- (7 Dec, store-design v6) the paintover: frame, plaque, tab icons, rarity cards, the North Star showpiece, AURA INFO
	local RunService = game:GetService("RunService")
	local FRAME, PLAQUE = "rbxassetid://131851838875047", "rbxassetid://103844859759451"
	local GOLD = Color3.fromHex("#FFCA42")
	local panel = modal.group:FindFirstChild("Panel")
	local function skin()
		if not panel then return end
		panel.Image, panel.ScaleType = FRAME, Enum.ScaleType.Slice
		panel.SliceCenter, panel.SliceScale = Rect.new(290, 215, 735, 345), 0.42
		panel.ImageTransparency, panel.ImageColor3, panel.BackgroundTransparency = 0, Color3.new(1, 1, 1), 1
		for _, name in ipairs({ "Sheen", "Border" }) do
			local x = panel:FindFirstChild(name)
			if x then x.Enabled = false end
		end
		local plate = panel:FindFirstChild("HeaderPlate")
		if plate then plate.Visible = false end
		local row = panel:FindFirstChild("TitleRow")
		if row then
			for _, name in ipairs({ "TitleIcon", "TitleHolder" }) do
				local x = row:FindFirstChild(name)
				if x then x.Visible = false end
			end
			if not row:FindFirstChild("Plaque") then
				New("ImageLabel", { Name = "Plaque", BackgroundTransparency = 1, Image = PLAQUE, ScaleType = Enum.ScaleType.Fit, LayoutOrder = 1,
					Size = UDim2.fromOffset(150, 34), Parent = row })
			end
		end
	end
	skin()

	-- tab icons (Config/UI.Icons) and the LIMITED dot
	local TAB_ICON = { Passes = "star", Skins = "biceps-flexed", Auras = "flame", Boosts = "zap", Coins = "coin" }
	local tabsRow = panel and panel:FindFirstChild("TitleRow") and panel.TitleRow:FindFirstChild("Tabs")
	local dot = nil
	if tabsRow then
		for id, icon in pairs(TAB_ICON) do
			local tab = tabsRow:FindFirstChild(id)
			if tab and not tab:FindFirstChild("TabIcon") then
				local img = Pieces.Icon(icon, Color3.new(1, 1, 1), { Name = "TabIcon", LayoutOrder = 1, Size = UDim2.fromOffset(16, 16), Parent = tab })
				img:SetAttribute("KeepColor", true)
				if id == "Auras" then
					dot = New("Frame", { Name = "LimitedDot", BackgroundColor3 = Color3.fromHex("#FF5545"), AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(1, 1, 0, 1), Size = UDim2.fromOffset(9, 9), ZIndex = 6, Visible = false, Parent = img }, {
						New("UICorner", { CornerRadius = UDim.new(1, 0) }),
						New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }),
					})
				end
			end
		end
	end
	local function paintTabs()
		if not tabsRow then return end
		for id in pairs(TAB_ICON) do
			local tab = tabsRow:FindFirstChild(id)
			local img, label = tab and tab:FindFirstChild("TabIcon"), tab and tab:FindFirstChild("Label")
			if img and label then img.ImageColor3 = label.TextColor3 end
		end
		if dot then
			local on = false
			for _, item in ipairs(Limiteds.List) do
				local state, _, _, serial = limitedNow(item)
				if item.kind == "Aura" and state == "on" and serial == nil then on = true end
			end
			dot.Visible = on
		end
	end

	-- the North Star showpiece: stock bar, date, perk pills
	local function perkWords(aura): { string }
		local list = {}
		for word in string.gmatch((aura and aura.bonus) or "", "[^,]+") do
			word = string.gsub(word, "^%s+", "")
			word = string.gsub(word, "%s+$", "")
			if word ~= "" then table.insert(list, string.upper(word)) end
		end
		return list
	end
	local function showpiece(card)
		local tile = card.tile
		local box = tile:FindFirstChild("Showpiece")
		local lim = card.limited
		local on = card.isFeature and lim ~= nil
		if box then box.Visible = on end
		local benefit = tile:FindFirstChild("Benefit")
		if not on then return end
		if benefit then benefit.Visible = false end
		if not box then
			box = New("Frame", { Name = "Showpiece", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.new(1, -20, 0, 62), ZIndex = 6, Parent = tile })
			local track = New("Frame", { Name = "Track", BackgroundColor3 = Color3.fromHex("#24190B"), Size = UDim2.new(1, 0, 0, 16), ZIndex = 6, Parent = box }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIStroke", { Color = Color3.fromHex("#B68739"), Thickness = 1.5 }),
			})
			New("Frame", { Name = "Fill", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 7, Parent = track }, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#FFE05C"), Color3.fromHex("#B87509")) }),
				New("Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.6, BorderSizePixel = 0, Position = UDim2.fromOffset(4, 2),
					Size = UDim2.new(1, -8, 0, 3), ZIndex = 8 }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			})
			local count = Kit.Text({ Name = "Count", Text = "", Font = "Chunky", TextSize = 13, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = track })
			count:SetAttribute("AllowSmall", true)
			local date = Kit.Text({ Name = "Date", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Color3.fromHex("#FFE7A0"), Position = UDim2.fromOffset(0, 19),
				Size = UDim2.new(1, 0, 0, 14), ZIndex = 6, Parent = box })
			date:SetAttribute("AllowSmall", true)
			date:SetAttribute("KeepColor", true)
			local perks = New("Frame", { Name = "Perks", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 22), ZIndex = 6, Parent = box }, {
				New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4),
					VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			for i, word in ipairs(perkWords(Auras.ById[card.entry.item.auraId])) do
				local tag = Kit.Tag(word, GOLD, { Name = "Perk" .. i, LayoutOrder = i, Size = UDim2.fromOffset(0, 18), ZIndex = 7, Parent = perks })
				tag:SetAttribute("Glass", false)
			end
			if card.priceBtn then
				Theme.Pulse(card.priceBtn, function() return modal.isOpen() and currentTab == "Auras" end)
			end
		end
		-- placed between the name and the price button
		local btnTop = if card.priceBtn then card.priceBtn.Size.Y.Offset - card.priceBtn.Position.Y.Offset else 42
		box.Position = UDim2.new(0.5, 0, 1, -(btnTop + 4))
		local name = tile:FindFirstChild("Name")
		if name then
			name.AnchorPoint = Vector2.new(0.5, 1)
			name.Position = UDim2.new(0.5, 0, 1, -(btnTop + 4 + 62 + 2))
		end
		local fade = tile:FindFirstChild("ArtFade")
		if fade then fade.Size = UDim2.new(1, -6, 0.62, 0) end
		local state, left, stock, serial = limitedNow(lim)
		local track = box.Track
		local frac = if left and stock and stock > 0 then math.clamp(left / stock, 0, 1) else 0
		track.Fill.Size = UDim2.fromScale(math.max(frac, if frac > 0 then 0.06 else 0), 1)
		track.Fill.Visible = frac > 0
		track.Count.Text = if serial then ("YOURS: #" .. serial .. " OF " .. Kit.Format(stock or lim.stock))
			elseif state == "on" and left and stock then (Kit.Format(left) .. " / " .. Kit.Format(stock) .. " LEFT")
			elseif state == "soldout" then "SOLD OUT" elseif state == "ended" then "ENDED" else ""
		box.Date.Text = if state == "ended" then "NO LONGER FOR SALE" else ("ON SALE UNTIL " .. string.upper(limitedEnds(lim)))
	end

	-- the small aura cards: a back in the aura's own colours, a rarity tag, the perk as a gold pill
	local function auraCard(card)
		local entry = card.entry
		local aura = entry.isAura and Auras.ById[entry.item.auraId]
		if not aura or card.isFeature then
			local pill = card.tile:FindFirstChild("PerkPill")
			if pill then pill.Visible = false end
			local tag = card.tile:FindFirstChild("RarityTag")
			if tag then tag.Visible = card.limited == nil and not card.isFeature end
			return
		end
		local tile = card.tile
		local c1 = aura.colors and aura.colors[1] or card.color
		local c2 = aura.colors and aura.colors[2] or c1
		card.auraRim = c1:Lerp(Color3.new(1, 1, 1), 0.25)
		local face = tile:FindFirstChild("Face")
		if face then
			face.Rotation = 90
			face.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, c1:Lerp(Color3.new(0, 0, 0), 0.45)),
				ColorSequenceKeypoint.new(0.6, c2:Lerp(Color3.new(0, 0, 0), 0.72)),
				ColorSequenceKeypoint.new(1, Color3.fromHex("#0A0C12")),
			})
		end
		if not card.limited and not tile:FindFirstChild("RarityTag") then
			local tag = Kit.Tag(string.upper(aura.rarity or "Epic"), Rarity[aura.rarity] or Rarity.Epic, { Name = "RarityTag", AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(0, 15), ZIndex = 6, Parent = tile })
			tag:SetAttribute("Glass", false)
		end
		local pill = tile:FindFirstChild("PerkPill")
		if not pill and aura.bonus then
			pill = Kit.Tag(string.upper(aura.bonus), GOLD, { Name = "PerkPill", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(0, 16), ZIndex = 6, Parent = tile })
			pill:SetAttribute("Glass", false)
		end
		if pill then
			local benefit = tile:FindFirstChild("Benefit")
			if benefit then benefit.Visible = false end
			local btnTop = if card.priceBtn and card.priceBtn.Visible then card.priceBtn.Size.Y.Offset - card.priceBtn.Position.Y.Offset else 8
			if card.ownedNow then btnTop = 10 end
			pill.Visible = true
			pill.Position = UDim2.new(0.5, 0, 1, -(btnTop + 3))
			local name = tile:FindFirstChild("Name")
			if name then
				name.AnchorPoint = Vector2.new(0.5, 1)
				name.Position = UDim2.new(0.5, 0, 1, -(btnTop + 3 + 16 + 1))
			end
		end
	end

	local ironLayoutOld6 = ironLayout
	ironLayout = function(card, oneRow: boolean)
		ironLayoutOld6(card, oneRow)
		if card.entry.isAura then
			auraCard(card)
			showpiece(card)
		end
	end
	local ironStateOld6 = ironState
	ironState = function(c, isPicked: boolean)
		ironStateOld6(c, isPicked)
		if c.auraRim and not c.isFeature and not c.ownedNow then
			c.border.Color = if isPicked then c.auraRim else c.auraRim:Lerp(Color3.new(0, 0, 0), 0.25)
			c.border.Thickness = if isPicked then 3 else 2
		end
	end

	-- AURA INFO: the left panel on AURAS until a card is tapped (owner: "the left detail panel duplicates the hero")
	local auraInfo = New("Frame", { Name = "AuraInfo", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 40, Active = true, Visible = false, Parent = hero }, {
		New("UICorner", { CornerRadius = UDim.new(0, 12) }),
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex("#1B202C"), Color3.fromHex("#10131D")) }),
		New("UIStroke", { Color = Color3.fromHex("#69758B"), Thickness = 1.5, Transparency = 0.2 }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
		New("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
	})
	local infoTitle = Kit.Text({ Name = "Title", Text = "AURA INFO", Font = "Chunky", TextSize = 22, TextColor3 = GOLD, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 24), ZIndex = 41, Parent = auraInfo })
	infoTitle:SetAttribute("KeepColor", true)
	New("Frame", { Name = "Rule", BackgroundColor3 = Color3.fromHex("#D99A24"), BorderSizePixel = 0, LayoutOrder = 2, Size = UDim2.new(0.7, 0, 0, 2), ZIndex = 41, Parent = auraInfo })
	local function line(order: number, text: string, size: number, color: Color3?)
		local t = Kit.Text({ Name = "Line" .. order, Text = text, Font = "Strong", TextSize = size, TextColor3 = color or Color3.fromHex("#E6EEF9"), LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, size * 2 + 4), ZIndex = 41, Parent = auraInfo })
		t.TextWrapped = true
		t.RichText = true
		t:SetAttribute("AllowSmall", true)
		t:SetAttribute("KeepColor", true)
		return t
	end
	line(3, "An aura glows around you while you lift and gives its boost while you wear it.", 13)
	line(4, 'Wear one from <font color="#FFCA42">ITEMS &gt; AURAS</font>. Earned and coin auras are there too.', 13)
	local ownedLine = line(5, "", 14, Color3.fromHex("#8CF56A"))
	ownedLine.Size = UDim2.new(1, 0, 0, 18)
	local keyBox = New("Frame", { Name = "RarityKey", BackgroundColor3 = Color3.fromHex("#0B0E15"), BackgroundTransparency = 0.2, LayoutOrder = 6, AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0), ZIndex = 41, Parent = auraInfo }, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }),
		New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local keyTitle = Kit.Text({ Name = "KeyTitle", Text = "RARITY", Font = "Chunky", TextSize = 12, TextColor3 = Color3.fromHex("#A7B0C2"), LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 14),
		ZIndex = 42, Parent = keyBox })
	keyTitle.TextXAlignment = Enum.TextXAlignment.Left
	keyTitle:SetAttribute("KeepColor", true)
	local seen, order = {}, 0
	local ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }
	for _, r in ipairs(ORDER) do
		for _, c in pairs(cards) do
			local aura = c.entry.isAura and Auras.ById[c.entry.item.auraId]
			if aura and aura.rarity == r and not seen[r] and not limitedOf(c.entry) then
				seen[r] = true
				order += 1
				local rowF = New("Frame", { Name = r, BackgroundTransparency = 1, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 14), ZIndex = 42, Parent = keyBox })
				New("Frame", { Name = "Swatch", BackgroundColor3 = Rarity[r] or Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromOffset(10, 10), ZIndex = 43, Parent = rowF }, { New("UICorner", { CornerRadius = UDim.new(0, 3) }) })
				local t = Kit.Text({ Name = "Word", Text = string.upper(r), Font = "Strong", TextSize = 12, TextColor3 = Rarity[r] or Color3.new(1, 1, 1), Position = UDim2.fromOffset(16, 0),
					Size = UDim2.new(1, -16, 1, 0), ZIndex = 43, Parent = rowF })
				t.TextXAlignment = Enum.TextXAlignment.Left
				t:SetAttribute("KeepColor", true)
				t:SetAttribute("AllowSmall", true)
			end
		end
	end
	do
		local rowF = New("Frame", { Name = "Limited", BackgroundTransparency = 1, LayoutOrder = 99, Size = UDim2.new(1, 0, 0, 14), ZIndex = 42, Parent = keyBox })
		New("Frame", { Name = "Swatch", BackgroundColor3 = GOLD, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(10, 10), ZIndex = 43, Parent = rowF },
			{ New("UICorner", { CornerRadius = UDim.new(0, 3) }) })
		local t = Kit.Text({ Name = "Word", Text = "LIMITED: only a set number, then never sold again", Font = "Strong", TextSize = 11, TextColor3 = GOLD, Position = UDim2.fromOffset(16, 0),
			Size = UDim2.new(1, -16, 1, 0), ZIndex = 43, Parent = rowF })
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextWrapped = false
		t:SetAttribute("KeepColor", true)
		t:SetAttribute("AllowSmall", true)
		Kit.Fit(t, 11, 7)
	end
	line(7, "Tap a card to see it here.", 12, Color3.fromHex("#A7B0C2"))

	local function paintInfo()
		local on = currentTab == "Auras" and not pickedByTap and not showThanks
		auraInfo.Visible = on
		if not on then return end
		local have, all = 0, 0
		for _, c in pairs(cards) do
			if c.entry.isAura and c.cell.Visible then
				all += 1
				if owned(c.entry) then have += 1 end
			end
		end
		ownedLine.Text = string.format("YOU OWN %d / %d", have, all)
	end

	local refreshOld6 = refresh
	refresh = function()
		refreshOld6()
		skin()
		paintTabs()
		paintInfo()
	end

	-- life: the aura rims breathe (each on its own beat), the North Star card shines every 5 s
	local lastShine = 0
	RunService.Heartbeat:Connect(function()
		if not modal.isOpen() or currentTab ~= "Auras" then return end
		if Theme.ReducedMotion and Theme.ReducedMotion() then return end
		local t = os.clock()
		for _, c in pairs(cards) do
			if c.entry.isAura and c.cell.Visible and c.border then
				local beat = (c.beat or 0) * 1.7
				if c.isFeature then
					c.border.Transparency = 0.1 * (0.5 + 0.5 * math.sin(t * (2 * math.pi / 2.8) + beat))
				elseif c.auraRim then
					c.border.Transparency = 0.16 * (0.5 + 0.5 * math.sin(t * 2.2 + beat))
				end
			end
		end
		if t - lastShine > 5 then
			lastShine = t
			for _, c in pairs(cards) do
				if c.isFeature and c.cell.Visible and c.sweep then c.sweep() end
			end
		end
	end)
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=])

local fn, err = loadstring(src)
assert(fn, err)
game:GetService("ScriptEditorService"):UpdateSourceAsync(sc, function() return src end)
return "ok " .. #src
