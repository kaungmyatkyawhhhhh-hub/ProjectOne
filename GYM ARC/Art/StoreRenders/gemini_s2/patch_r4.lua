-- Store art round 4 (9 Dec): swap ids + let the 6 render passes fill their card + left panel big.
-- IDS = { shop = { key = id }, swap = { oldId = newId } } is filled in before running. Run in Edit.
local SES = game:GetService("ScriptEditorService")
local IDS = __IDS__
local out = {}
local function edit(scr, fn)
	local src = scr.Source
	local new = fn(src)
	if new ~= src then SES:UpdateSourceAsync(scr, function() return new end) end
end
local function sub1(src, a, b, tag)
	local i, j = string.find(src, a, 1, true)
	if not i then table.insert(out, "MISSING " .. tag) return src end
	table.insert(out, "ok " .. tag)
	return string.sub(src, 1, i - 1) .. b .. string.sub(src, j + 1)
end

-- 1) Config.UI ShopIcons
local ui = game.ReplicatedStorage.Shared.Config.UI
edit(ui, function(src)
	for key, id in pairs(IDS.shop) do
		local n
		src, n = string.gsub(src, "(" .. key .. ' = "rbxassetid://)%d+', "%1" .. id)
		table.insert(out, key .. " x" .. n)
	end
	return src
end)

-- 2) StoreClient: aura / skin ids (old id -> new id everywhere), pass fill, hero bleed
local FILL = [[
		-- (9 Dec, store art r4, owner: "the character must FILL the card like 2X EXP"; top games: never words over the art,
		-- the body ~60-70% of the card) the picture fills the card's width from the top edge down to the name rows
		local fill4 = RENDER12[item.key] == true
		clip.Glow.Visible = not fill4
		if fill4 then
			local ah = math.max(H - y - 2, 40)
			local a = math.max(W, 1) / ah
			clip.Art.ScaleType = Enum.ScaleType.Stretch
			clip.Art.AnchorPoint, clip.Art.Size, clip.Art.Position = Vector2.new(0.5, 0), UDim2.new(1, 0, 0, ah), UDim2.fromScale(0.5, 0)
			if a >= 1 then
				local rh = 1024 / a
				clip.Art.ImageRectSize, clip.Art.ImageRectOffset = Vector2.new(1024, rh), Vector2.new(0, math.clamp(24, 0, 1024 - rh))
			else
				local rw = 1024 * a
				clip.Art.ImageRectSize, clip.Art.ImageRectOffset = Vector2.new(rw, 1024), Vector2.new((1024 - rw) / 2, 0)
			end
		else
			clip.Art.ScaleType = Enum.ScaleType.Fit
			clip.Art.ImageRectSize, clip.Art.ImageRectOffset = Vector2.zero, Vector2.zero
		end
		if not feature and not fill4 then
			local room = H - y - 10
]]
local BLEED = [[
for _, product in ipairs(Monetization.Products) do consider(product, false) end
-- (9 Dec, store art r4: the set on the 2X EXP look) these show their picture big in the left panel; Starter / Premium fill their Boosts card
do
	local BLEED4 = { AutoGainsPack = true, AutoLift = true, Pumped = true, DoubleGains = true, DoubleCoins = true, AuraPack = true }
	for _, e in ipairs(items) do
		if BLEED4[e.item.key] then e.item.heroBleed = true end
		if e.item.art == "product_starter_pack" or e.item.art == "product_premium_pack" then e.item.fullBleed = true end
	end
end
]]
local sc = game.StarterPlayer.StarterPlayerScripts.StoreClient
edit(sc, function(src)
	for old, new in pairs(IDS.swap) do
		local n
		src, n = string.gsub(src, old, new)
		table.insert(out, old .. "->" .. new .. " x" .. n)
	end
	src = sub1(src, "for _, product in ipairs(Monetization.Products) do consider(product, false) end\n", BLEED, "bleed")
	src = sub1(src, "\t\tif not feature then\n\t\t\tlocal room = H - y - 10\n", FILL, "fill")
	return src
end)
return table.concat(out, "\n")
