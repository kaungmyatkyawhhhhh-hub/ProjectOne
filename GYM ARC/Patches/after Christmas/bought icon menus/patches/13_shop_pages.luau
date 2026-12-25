-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- SHOP PAGES (switch IconShopPages, needs IconShop + IconSkin): the new BEST, BOOSTS and PACKS (modules/IconMenus/ShopPages). For the FIRST UPDATE AFTER THE PUBLISH, on top of the money session's shop settings (Patches/2026-12-25 shop settings).
local PATCH = {
	{ S.Config.GlowUI, {
		{ "	IconShop = ", "	IconShopPages = false, -- (the Shop's new pages: BEST, BOOSTS, PACKS)\n	IconShop = " },
	} },
	{ C.StoreClient, {
		{ "	-- CHRISTMAS PREMIUM: the Christmas Pass's premium row,", "	-- (new Shop pages) BOOSTS also sells the 15 min 2x EXP and one Pump (their own products), and has the trainer slots\n		if require(Shared.Config.GlowUI).On(\"IconShopPages\") then\n			for _, one in ipairs({ { \"LiftBoost2x\", \"Every rep gives 2x EXP\\nStarts right away, 15 min\\nBuy again to add 15 min, up to 60\" }, { \"Supp_ElitePreWorkout_1\", \"Your reps go 30% faster, Auto Rep too\\n30 min, goes into Items\\nUse it when you want\" } }) do\n				local product = Monetization.ProductByKey[one[1]]\n				if product and product.id and product.id ~= 0 and Monetization.Allowed(product.key) then\n					local item = table.clone(product)\n					item.text = one[2]\n					table.insert(items, { item = item, isPass = false, tab = \"Boosts\" })\n				end\n			end\n			for _, e in ipairs(items) do if table.find(require(Shared.Config.Trainers).SlotPasses, e.item.key) then e.tab = \"Boosts\" end end\n		end\n	-- CHRISTMAS PREMIUM: the Christmas Pass's premium row," },
		{ "	tab = TAB_ALIAS[tab] or tab -- (15 Dec", "	modal.gui:SetAttribute(\"Focus\", tab) -- (new Shop pages: \"Coins\" opens BOOSTS at the coins)\n	tab = TAB_ALIAS[tab] or tab -- (15 Dec" },
		{ "		full = endlessFull,\n", "		full = function(entry): boolean -- (new Shop pages: the 15 min 2x EXP too: with more than 45 min left another one would be paid for nothing)\n			if not entry or entry.item.key ~= \"LiftBoost2x\" then return endlessFull(entry) end\n			local Boosts = require(Shared.Config.Boosts)\n			local boost = Boosts.ById.LiftBoost\n			local untilTime = player:GetAttribute(\"Item_\" .. boost.id)\n			return type(untilTime) == \"number\" and untilTime - workspace:GetServerTimeNow() > Boosts.Max(boost) - boost.seconds\n		end,\n		-- (new Shop pages) an item by its key; Roblox's own price (nil = not known, or not for sale there); one report for every tap\n		entry = function(key: string) for _, e in ipairs(items) do if e.item.key == key then return e end end return nil end,\n		live = function(entry): number?\n			if entry.isAura or limitedOf(entry) then return nil end\n			local data = info[entry.item.key]\n			return if data and data.PriceInRobux and data.IsForSale ~= false then data.PriceInRobux else nil\n		end,\n		focus = function() return modal.gui:GetAttribute(\"Focus\") end,\n		unfocus = function() modal.gui:SetAttribute(\"Focus\", nil) end,\n		spurts = function(): number return tonumber(ClientData.Get().growthSpurts) or 0 end,\n		slots = function(): number return tonumber(player:GetAttribute(\"TrainerSlots\")) or 1 end,\n		rarity = function(id: string): Color3 return Rarity[id] or Color3.new(1, 1, 1) end,\n		offer = function(what: string, key: string, place: string)\n			if what == \"buy\" then modal.gui:SetAttribute(\"OfferPlace\", place) return end\n			local log = STORE_ACT.offers\n			if log then (if what == \"shown\" then log.Shown else log.Tapped)(key, place) end\n		end,\n" },
		{ "		soldOut = function(entry) return soldOut(entry) end,\n", "		soldOut = function(entry) return soldOut(entry) or (STORE_ACT.offers ~= nil and entry.item.id ~= nil and not entry.isAura and not entry.isSkin and not owned(entry) and not STORE_ACT.offers.On(entry.item.key)) end, -- (the money update's off switch)\n" },
		{ "	hero.Visible = false -- (the old first-buy tag", "	-- (the money update: every offer is logged through OfferLog, and the server opens Roblox's window; without that module the Shop opens it itself, as before)\n	STORE_ACT.offers = if Shared.UI:FindFirstChild(\"OfferLog\") then require(Shared.UI:FindFirstChild(\"OfferLog\")) else nil\n	if STORE_ACT.offers then STORE_ACT.offers.Changed:Connect(function() if modal.isOpen() then refresh() end end) end -- (an offer switched off or on while the Shop is open)\n	hero.Visible = false -- (the old first-buy tag" },
		{ "			Remotes.PlayerAction:FireServer(\"ShopEvent\", { event = \"StorePrompt\" })\n			MarketplaceService:PromptGamePassPurchase(player, pass.id)\n", "			Remotes.PlayerAction:FireServer(\"ShopEvent\", { event = \"StorePrompt\" })\n			if STORE_ACT.offers then STORE_ACT.offers.Buy(pass.key, modal.gui:GetAttribute(\"OfferPlace\") or \"ShopAuras\") return end\n			MarketplaceService:PromptGamePassPurchase(player, pass.id)\n" },
		{ "	if picked.isPass then\n		if owned(picked) then return end\n", "	if STORE_ACT.offers and not (picked.isPass and owned(picked)) then STORE_ACT.offers.Buy(picked.item.key, modal.gui:GetAttribute(\"OfferPlace\") or \"ShopPage\") return end\n	if picked.isPass then\n		if owned(picked) then return end\n" },
		{ "			local credit = if kind == \"pass\" then (tonumber(player:GetAttribute(\"GiftCredit_\" .. key)) or 0) else 0\n", "			local credit = tonumber(player:GetAttribute(\"GiftCredit_\" .. (if kind == \"pass\" then key else \"P_\" .. key))) or 0 -- (the money update: a paid coin or pack gift can wait too)\n" },
	} },
	{ S.UI.GlowStore, {
		{ "(if look then pic + (if ph then 8 else 22)", "(if look then pic + (if ph then 12 else 32)" },
		{ "	local tilt = nil -- (switch Tilt3D)\n", "	local tilt = nil -- (switch Tilt3D)\n	local pages = if skin and ctx.entry and M.On(\"ShopPages\") then require(script.Parent.IconMenus.ShopPages) else nil -- (switch IconShopPages: the new BEST, BOOSTS and PACKS)\n	local chances, redraw = nil, nil -- (the DNA item whose chances are open)\n	local function pick(entry)\n		if pages and entry then icons.Tapped(ctx, entry, \"card\") end\n		ctx.pick(entry)\n	end\n	local function shown1(entry) if pages then icons.Tapped(ctx, entry, \"shown\") end end\n" },
		{ "math.min(if ph then 14 else 20, step / 1.3)", "math.min(if pages then 15.3 elseif ph then 14 else 20, step / 1.3)" },
		{ "		local price = ctx.price(entry)\n		return if price then Kit.Format(price)", "		local price = if pages and not entry.isAura and not entry.isSkin then ctx.live(entry) else ctx.price(entry) -- (new pages: Roblox's own price or just \"Buy\", never one we typed)\n		return if price then Kit.Format(price)" },
		{ "			local coins, price = ctx.coinsOf(item), ctx.price(entry)\n", "			local coins, price = ctx.coinsOf(item), if pages then ctx.live(entry) else ctx.price(entry)\n" },
		{ "		ctx.click()\n		ctx.buy(entry)\n", "		ctx.click()\n		if pages then icons.Tapped(ctx, entry, \"buy\") end\n		ctx.buy(entry)\n" },
		{ "		b.Activated:Connect(function() ctx.pick(entry) end)\n", "		b.Activated:Connect(function() pick(entry) end)\n" },
		{ "		local note = ctx.owners(entry)\n", "		if pages and entry.item.key == \"AutoLift\" then table.insert(lines, pages.AutoNote()) end\n		local note = ctx.owners(entry)\n" },
		{ "		local gift = ctx.gift(entry)\n", "		if pages and (entry.item.key == \"DnaToken\" or entry.item.dnaTokens) then table.insert(small, { \"Chances\", function() chances = entry redraw() end }) end\n		local gift = ctx.gift(entry)\n" },
		{ "		local out = { ctx.tab(), tostring(picked and picked.item.key),", "		local out = { if pages and pages.Has(ctx.tab()) then pages.Signature(ctx.tab(), ctx) else \"\", tostring(chances and chances.item.key), ctx.tab(), tostring(picked and picked.item.key)," },
		{ "		local picked = ctx.picked()\n		local sig = ", "		local picked = ctx.picked()\n		if chances and (chances.tab ~= ctx.tab() or ctx.soldOut(chances)) then chances = nil end\n		local sig = " },
		{ "		if picked then\n			page(body,", "		if chances and pages then\n			pages.Chances(body, { ctx = ctx, button = button, press = press, buy = buyNow, shown = shown1, back = function() ctx.click() chances = nil redraw() end }, chances)\n		elseif picked then\n			shown1(picked)\n			page(body," },
		{ "inner, height, ph)\n		else\n			local g = if ph then 12 else 22\n", "inner, height, ph)\n		elseif pages and pages.Has(ctx.tab()) then\n			local grid, from = pages.Draw(body, ctx.tab(), { ctx = ctx, button = button, press = press, picture = picture, buy = buyNow, shown = shown1, pick = pick, chances = function(entry) ctx.click() chances = entry redraw() end })\n			if grid then grid.CanvasPosition = from or keep end\n			new.grid = grid\n			ctx.unfocus()\n		else\n			local g = if ph then 12 else 22\n" },
		{ "	function api.open()\n		if opened then return end\n", "	redraw = api.refresh\n	function api.open()\n		if opened then return end\n		chances = nil\n" },
	} },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
