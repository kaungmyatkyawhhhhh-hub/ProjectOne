-- store-design v9c (7 Dec): on phone the North Star feature card is 190x225 and its showpiece (stock bar, countdown,
-- 4 perk chips in 2 rows) left the art only ~35% of the card. When the feature card is short (< 260), the perk chips
-- fold away (they show on the hero panel when tapped); the stock bar and countdown stay.
local SSS = game:GetService("ScriptEditorService")
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
local src = sc.Source
local function rep(old, new)
	local a = string.find(src, old, 1, true)
	assert(a, "not found: " .. old:sub(1, 80))
	assert(not string.find(src, old, a + 1, true), "twice: " .. old:sub(1, 80))
	src = src:sub(1, a - 1) .. new .. src:sub(a + #old)
end
rep([=[		if card.isFeature and box and box.Visible then
			box.Position = UDim2.new(0.5, 0, 1, -y)]=], [=[		if card.isFeature and box and box.Visible then
			local perks = box:FindFirstChild("Perks")
			if perks then
				local fold = H < 260 -- (v9c: phone feature card, the chips fold into the tapped panel)
				perks.Visible = not fold
				box.Size = UDim2.new(box.Size.X.Scale, box.Size.X.Offset, 0, if fold then perks.Position.Y.Offset - 2 else perks.Position.Y.Offset + perks.Size.Y.Offset + 2)
			end
			box.Position = UDim2.new(0.5, 0, 1, -y)]=])
assert(loadstring(src))
SSS:UpdateSourceAsync(sc, function() return src end)
return "v9c applied"
