-- store-design v9d (7 Dec, founder review of v9):
--  1. every paid aura card shows its boost again: the perk chip sits in the strip between name and price
--     (phone 89x107 cards: art + boost + price; the name shows when tapped);
--  2. OWNED sits inside the frame's top-right corner like the LIMITED badge; one rarity badge only;
--  3/4. AURA INFO (nothing tapped) becomes "AURA BOOSTS": every aura on sale with its boost in 14 px rows; the
--     YOU OWN count counts only the cards on screen; the long text lines and the 11-12 px rarity legend go.
local SSS = game:GetService("ScriptEditorService")
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end
rep([=[		elseif pill and not card.isFeature then
			pill.Visible = false -- (v9b: a grid card is too short for 3 lines under the art; the perk shows on the hero panel when tapped)
		elseif pill and pill.Visible then
			pill.Position = UDim2.new(0.5, 0, 1, -y)
			y += pillH + 3
		end
		if name0 then]=], [=[		elseif pill and not card.isFeature then
			-- (v9d, founder: every paid aura shows its boost, that's what sells) the chip between name and price
			pill.Visible = true
			pill.AnchorPoint, pill.Position, pill.ZIndex = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -y), 7
			y += pillH + 3
		end
		if name0 then
			-- (v9d: a phone card keeps art + boost + price; the name shows when it's tapped)
			name0.Visible = not (short and pill and pill.Visible and not card.isFeature)
		end
		if name0 and name0.Visible then]=])
rep([=[		if card.border then card.border.Enabled = false end
	end
	local ironLayoutOld9 = ironLayout]=], [=[		if card.border then card.border.Enabled = false end
		-- (v9d) OWNED inside the frame's top corner, like the LIMITED badge (top-left when the card is LIMITED)
		local own = card.cell:FindFirstChild("OwnedRibbon")
		if own and own.Visible then
			own.AnchorPoint = if card.limited then Vector2.new(0, 0) else Vector2.new(1, 0)
			own.Position = if card.limited then UDim2.fromOffset(7, 7) else UDim2.new(1, -7, 0, 7)
			own.ZIndex = 9
		end
	end
	local ironLayoutOld9 = ironLayout]=])
rep([=[-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=], [=[do -- (7 Dec v9d, founder: AURA INFO was dead space with 11 px text) nothing tapped = every aura's boost, big
	local GOLD9 = Color3.fromHex("#FFCA42")
	local function shown(g)
		while g and g:IsA("GuiObject") do
			if not g.Visible then return false end
			g = g.Parent
		end
		return true
	end
	local refreshOld9d = refresh
	refresh = function()
		refreshOld9d()
		local info = hero:FindFirstChild("AuraInfo")
		if not info or not info.Visible then return end
		for _, n in ipairs({ "Line3", "Line4", "RarityKey" }) do
			local o = info:FindFirstChild(n)
			if o then o.Visible = false end
		end
		local title = info:FindFirstChild("Title")
		if title then title.Text = "AURA BOOSTS" end
		local hint = info:FindFirstChild("Line7")
		if hint then
			hint.Text, hint.TextSize, hint.Size = "Tap a card to see it.", 14, UDim2.new(1, 0, 0, 18)
		end
		local list = info:FindFirstChild("Boosts")
		if not list then
			list = New("Frame", { Name = "Boosts", BackgroundTransparency = 1, LayoutOrder = 4, AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0), ZIndex = 41, Parent = info }, {
				New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
		end
		for _, ch in ipairs(list:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		local rows = {}
		for _, c in pairs(cards) do
			if c.entry.isAura and shown(c.cell) then
				local a = Auras.ById[c.entry.item.auraId]
				if a then table.insert(rows, { c = c, a = a }) end
			end
		end
		table.sort(rows, function(x, y)
			if (x.c.isFeature == true) ~= (y.c.isFeature == true) then return x.c.isFeature == true end
			return (x.a.order or 0) < (y.a.order or 0)
		end)
		local have = 0
		for i, r in ipairs(rows) do
			local mine = owned(r.c.entry)
			if mine then have += 1 end
			local first = string.split(r.a.bonus or "", ",")[1] or ""
			local perk = string.upper((first:gsub("^%s+", "")))
			local row = New("Frame", { Name = "Row" .. i, BackgroundTransparency = 1, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 18), ZIndex = 41, Parent = list })
			local legend = r.c.limited or r.a.rarity == "Legendary" or r.a.rarity == "Mythic"
			local n = Kit.Text({ Name = "Aura", Text = string.upper(r.a.name or ""), Font = "Strong", TextSize = 14,
				TextColor3 = Color3.fromHex(if legend then "#FFE58A" else "#E9C6FF"), Size = UDim2.new(0.5, 0, 1, 0), ZIndex = 42, Parent = row })
			n.TextXAlignment = Enum.TextXAlignment.Left
			n:SetAttribute("KeepColor", true)
			local p = Kit.Text({ Name = "Perk", Text = perk, Font = "Chunky", TextSize = 14,
				TextColor3 = if mine then Color3.fromHex("#8CF56A") else GOLD9, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0.5, 0, 1, 0), ZIndex = 42, Parent = row })
			p.TextXAlignment = Enum.TextXAlignment.Right
			p:SetAttribute("KeepColor", true)
		end
		local ownedLine = info:FindFirstChild("Line5")
		if ownedLine then ownedLine.Text = string.format("YOU OWN %d / %d", have, #rows) end
	end
end

-- an aura: the Inventory window's Auras tab, on that aura
local function openAura(entry)]=])
assert(loadstring(src))
SSS:UpdateSourceAsync(sc, function() return src end)
return "v9d applied"
