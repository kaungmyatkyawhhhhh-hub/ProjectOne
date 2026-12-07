-- store-design v7 (7 Dec, payer-conversion: skins give a perk while worn): the Store's SKINS tab (Robux skins:
-- variant.robux + its product shown, an event one only during its event) and the perk on every skin card as a gold pill
-- with a small WHILE WORN note (Store + Inventory > Skins). Reads Alters.SkinPerks[id].text (payer-conversion), else
-- variant.bonus. With no perk data yet the SKINS tab stays off and the Inventory keeps its old line (honest: no perk shown
-- that the game doesn't give). Runs after v6.
local SSS = game:GetService("ScriptEditorService")

------------------------------------------------------------------ StoreClient
do
	local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
	local src = sc.Source
	local function rep(old, new)
		local a = string.find(src, old, 1, true)
		assert(a, "not found: " .. old:sub(1, 80))
		assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
		src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
	end
	rep("local SKINS_TAB = false", [[-- (7 Dec v7, payer-conversion: skins now give a perk while worn: back in the Store, once the perks exist)
local function skinPerk(variant): string?
	local p = Alters.SkinPerks and Alters.SkinPerks[variant.id]
	return (p and p.text) or variant.bonus
end
local SKINS_TAB = Alters.SkinPerks ~= nil]])
	rep([=[	if Alters.VariantOnSale(variant) then
		local product = Monetization.ProductByKey[variant.product]]=], [[	local product = variant.product and Monetization.ProductByKey[variant.product]
	if variant.robux and Monetization.Shown(product) and Alters.VariantOnSale(variant) then]])
	rep([[			text = "A new look for your " .. base.name .. " body. Look only.", variant = variant },]],
		[[			text = (if skinPerk(variant) then ("<font color=\"#FFCA42\">" .. skinPerk(variant) .. "</font> while you wear it.\n") else "") .. "A new look for your " .. base.name .. " body.", variant = variant },]])
	rep([[for _, id in ipairs({ "Passes", "Skins", "Auras", "Boosts", "Coins" }) do]], [[for _, id in ipairs({ "Passes", "Auras", "Skins", "Boosts", "Coins" }) do]])
	-- the skin card: the perk pill + WHILE WORN over the foot of its picture
	rep([=[-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=], [=[do -- (7 Dec v7) skin cards: the perk while worn
	local ironLayoutOld7 = ironLayout
	ironLayout = function(card, oneRow: boolean)
		ironLayoutOld7(card, oneRow)
		local entry = card.entry
		if not entry.isSkin then return end
		local perk = skinPerk(entry.item.variant)
		local tile = card.tile
		local pill = tile:FindFirstChild("PerkPill")
		if perk and not pill then
			pill = Kit.Tag(string.upper(perk), Color3.fromHex("#FFCA42"), { Name = "PerkPill", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(0, 16), ZIndex = 6, Parent = tile })
			pill:SetAttribute("Glass", false)
			local note = Kit.Text({ Name = "WhileWorn", Text = "WHILE WORN", Font = "Strong", TextSize = 10, TextColor3 = Color3.fromHex("#FFE7A0"), AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.new(1, -8, 0, 11), ZIndex = 6, Parent = tile })
			note:SetAttribute("AllowSmall", true)
			note:SetAttribute("KeepColor", true)
		end
		if not pill then return end
		local btnTop = if card.priceBtn and card.priceBtn.Visible then card.priceBtn.Size.Y.Offset - card.priceBtn.Position.Y.Offset else 8
		if card.ownedNow then btnTop = 10 end
		pill.Position = UDim2.new(0.5, 0, 1, -(btnTop + 3))
		local note = tile:FindFirstChild("WhileWorn")
		if note then note.Position = UDim2.new(0.5, 0, 1, -(btnTop + 3 + 16 + 1)) end
		local name = tile:FindFirstChild("Name")
		if name then
			name.AnchorPoint = Vector2.new(0.5, 1)
			name.Position = UDim2.new(0.5, 0, 1, -(btnTop + 3 + 16 + 12 + 1))
		end
		local benefit = tile:FindFirstChild("Benefit")
		if benefit then benefit.Visible = false end
		card.art.Size = UDim2.new(card.art.Size.X.Scale, card.art.Size.X.Offset, 1, -(btnTop + 3 + 16 + 12 + 22 + card.art.Position.Y.Offset))
	end
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=])
	local fn, err = loadstring(src)
	assert(fn, err)
	SSS:UpdateSourceAsync(sc, function() return src end)
end

------------------------------------------------------------------ Inventory > Skins (SkinsPanel)
do
	local m = game.ReplicatedStorage.Shared.UI.SkinsPanel
	local src = m.Source
	local function rep(old, new)
		local a = string.find(src, old, 1, true)
		assert(a, "not found: " .. old:sub(1, 80))
		assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
		src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
	end
	rep([[		local function lookOnly()
			if variant.event then]], [[		-- (7 Dec v7, payer-conversion) a skin with a perk says it in gold: "+10% EXP while worn" (Alters.SkinPerks)
		local perkData = Alters.SkinPerks and Alters.SkinPerks[variant.id]
		local perk = (perkData and perkData.text) or variant.bonus
		local function lookOnly()
			if perk then
				line.Text, line.TextColor3 = perk .. " while worn", Colors.Gold
			elseif variant.event then]])
	-- a skin for sale shows its perk too (not only its rule)
	rep([[				if line.Text == "Look only" then lookOnly() end]], [[				if line.Text == "Look only" or (perk and lockOf(variant, data) == "buy") then lookOnly() end]])
	local fn, err = loadstring(src)
	assert(fn, err)
	SSS:UpdateSourceAsync(m, function() return src end)
end
return "ok v7"
