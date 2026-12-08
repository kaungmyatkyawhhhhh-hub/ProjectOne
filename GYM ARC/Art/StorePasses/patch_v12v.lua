-- patch v12v (8 Dec, worker store-design). Owner on the NORTH STAR window at 844: "in our one, the preview is so small and
-- the buttons are so big". The body was height-bound: the tile row ran under it. Now:
--  - the left column (~38% of the width) holds the stats, the Buy/Gift row (46 px, the Store panel's size) and the tile row
--    (3 compact tiles); the body gets the whole right side from the header to the bottom (~1.7-1.9x taller);
--  - no picture chip inside the slab (it repeated the card);
--  - compact tiles (< 170 wide): the name is the kind word (AURA / GAUNTLETS / PACK; the header already says NORTH STAR),
--    the per-tile timer hides (the header shows GONE IN), SAVE sits on the name row.
-- Run in Edit (execute_luau). LimitedShop is < 200k chars, so Source assignment works.
local function rep(scr, old, new)
	local s = scr.Source
	local a, b = string.find(s, old, 1, true)
	assert(a, scr.Name .. ": not found: " .. old:sub(1, 80))
	assert(not string.find(s, old, b + 1, true), scr.Name .. ": twice: " .. old:sub(1, 80))
	scr.Source = s:sub(1, a - 1) .. new .. s:sub(b + 1)
end
local LS = game:GetService("ReplicatedStorage").Shared.UI.LimitedShop
local before = LS.Source
local ok, err = pcall(function()
rep(LS, [[local statsRoom, fitStats = 120, nil]], [[local statsRoom, fitStats = 120, nil
local colW, sizeTiles = 340, nil -- (v12v) the left column's width; sizes the tile row (defined after tileFor)]])
rep(LS, [[Position = UDim2.fromOffset(14, 64), Size = UDim2.fromOffset(360, 62), Parent = root })]],
	[[Position = UDim2.fromOffset(14, 64), Size = UDim2.fromOffset(360, 46), Parent = root })]])
rep(LS, [[Kit.Slab("Gold", { Name = "Buy", Size = UDim2.fromOffset(270, 62), ZIndex = 4, Parent = buyRow }, { text = "Buy", robux = 799, textScale = 0.46 })]],
	[[Kit.Slab("Gold", { Name = "Buy", Size = UDim2.fromOffset(270, 46), ZIndex = 4, Parent = buyRow }, { text = "Buy", robux = 799 })]])
rep(LS, [[Position = UDim2.new(0, 280, 0.5, 0), Size = UDim2.fromOffset(62, 62), ZIndex = 4, Parent = buyRow })]],
	[[Position = UDim2.new(0, 280, 0.5, 0), Size = UDim2.fromOffset(46, 46), ZIndex = 4, Parent = buyRow })]])
rep(LS, [[		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder,]],
	[[		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,]])
rep(LS, [[		header.Position = UDim2.fromOffset(12, top)
		buyRow.Position = UDim2.fromOffset(14, top + 56)
		stats.Position = UDim2.fromOffset(14, top + 126)
		local sc = Kit.Scale()
		local h = if root.AbsoluteSize.Y > 0 and sc > 0 then root.AbsoluteSize.Y / sc else 390
		statsRoom = math.max(60, h - (top + 126) - 116 - 22)
		stats.Size = UDim2.fromOffset(338, statsRoom)]], [[		header.Position = UDim2.fromOffset(12, top)
		local sc = Kit.Scale()
		local h = if root.AbsoluteSize.Y > 0 and sc > 0 then root.AbsoluteSize.Y / sc else 390
		local w = if root.AbsoluteSize.X > 0 and sc > 0 then root.AbsoluteSize.X / sc else 844
		-- (v12v, owner: "the preview is so small and the buttons are so big") the left column (~38%) holds the stats, the
		-- Buy/Gift row (the Store panel's 46 px) and the tile row; the body gets the whole right side, header to bottom
		colW = math.clamp(math.floor(w * 0.38), 250, 470)
		local tileH = math.clamp(math.floor(colW * 0.27), 74, 116)
		ui.tiles.Size = UDim2.fromOffset(colW, tileH)
		if sizeTiles then sizeTiles(tileH) end
		local buyY = h - 10 - tileH - 12 - 46
		buyRow.Position, buyRow.Size = UDim2.fromOffset(14, buyY), UDim2.fromOffset(colW - 2, 46)
		slab.Size = UDim2.fromOffset(colW - 2 - 46 - 8, 46)
		ui.gift.Position, ui.gift.Size = UDim2.new(0, colW - 2 - 46, 0.5, 0), UDim2.fromOffset(46, 46)
		stats.Position = UDim2.fromOffset(14, top + 56)
		statsRoom = math.max(60, buyY - 8 - (top + 56))
		stats.Size = UDim2.fromOffset(colW - 2, statsRoom)
		ui.statsFade.Size = UDim2.fromOffset(colW - 2, 22)]])
rep(LS, [[	button.Activated:Connect(function() LimitedShop._pick(it.key) end)
	ui.tileOf[it.key] = t
	return t]], [[	button.Activated:Connect(function() LimitedShop._pick(it.key) end)
	ui.tileOf[it.key] = t
	task.defer(function() if sizeTiles then sizeTiles() end end)
	return t]])
rep(LS, [[-- a stat line: the perk on the left, its value in gold on the right]], [[-- (v12v) the tile row fits the left column; under 170 wide a tile is compact: its name is the kind word (the header
-- already says NORTH STAR), the per-tile timer hides (GONE IN is in the header), SAVE sits on the name row
sizeTiles = function(th)
	th = th or (ui.tiles and ui.tiles.Size.Y.Offset) or 104
	if not ui.tileOf then return end
	local n = 0
	for _, t in pairs(ui.tileOf) do if t.button.Visible then n += 1 end end
	n = math.max(n, 1)
	local tw = math.floor((colW - 8 * (n - 1)) / n)
	local compact = tw < 170
	for _, t in pairs(ui.tileOf) do
		t.button.Size = UDim2.fromOffset(tw, th)
		t.compact = compact
		local kindL = t.button:FindFirstChild("Kind")
		local short = KIND_WORD[t.it.kind or ""] or string.upper(t.it.kind or "")
		t.name.Text = if compact and short ~= "" then short else string.upper(t.it.name or t.it.key)
		if kindL then kindL.Visible = not compact end
		if compact then t.timer.Visible = false end
		if t.save then
			if compact then
				t.save.AnchorPoint, t.save.Position, t.save.Size = Vector2.new(1, 1), UDim2.new(1, -4, 1, -6), UDim2.fromOffset(66, 19)
			else
				t.save.AnchorPoint, t.save.Position, t.save.Size = Vector2.new(1, 1), UDim2.new(1, -6, 1, -31), UDim2.fromOffset(92, 24)
			end
		end
	end
end

-- a stat line: the perk on the left, its value in gold on the right]])
rep(LS, [[	st.Size = UDim2.fromOffset(338, h)]], [[	st.Size = UDim2.fromOffset(colW - 2, h)]])
rep(LS, [[		if tileRight > x0 + (x1 - x0) * 0.2 then y1 = tileTop - 8 end]],
	[[		if tileRight > x0 + (x1 - x0) * 0.2 then y1 = tileTop - 8 else y1 = vp.Y * 0.97 end -- (v12v: room under the pedestal)]])
rep(LS, [[			t.timer.Visible = st == "on" and why ~= "owned"]], [[			t.timer.Visible = st == "on" and why ~= "owned" and not t.compact]])
rep(LS, [[		p.holder.Visible = x ~= nil]], [[		p.holder.Visible = false -- (v12v, owner: the picture in the slab repeated the card)]])
local f, e = loadstring(LS.Source)
assert(f, "compile: " .. tostring(e))
end)
if not ok then LS.Source = before return "ROLLED BACK: " .. tostring(err) end
return "v12v applied"
