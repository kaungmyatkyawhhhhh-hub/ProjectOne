local SES = game:GetService("ScriptEditorService")
local script_ = game.ReplicatedStorage.Shared.Config.Monetization
local s = script_.Source
local function rep(find, new)
	local a, b = string.find(s, find, 1, true)
	assert(a, "not found: " .. find:sub(1, 60))
	assert(not string.find(s, find, b + 1, true), "not unique: " .. find:sub(1, 60))
	s = s:sub(1, a - 1) .. new .. s:sub(b + 1)
end

-- 1. the second bundle VIP + 2X COINS, after the first bundle
rep([[price = 349, grants = { "AutoLift", "DoubleGains" }, bundle = true, art = "pass_bundle_auto_2x" },]],
[[price = 349, grants = { "AutoLift", "DoubleGains" }, bundle = true, art = "pass_bundle_auto_2x" },
	-- (7 Dec, honest tricks) the second "A + B" bundle: VIP + 2X COINS, the REAL sum 299 + 149 = 448 -> 329. Same rules as
	-- the first (BundleOpen: only for a player who owns neither part). Id from the Creator Hub (nil = hidden).
	{ key = "VipCoinsPack", id = nil, name = "VIP + 2X Coins", text = "VIP and 2X COINS together: every VIP perk and double coins, forever.",
		price = 329, grants = { "VIP", "DoubleCoins" }, bundle = true, art = "pass_vip" },]])

-- 2. the HUGE coin pack (the anchor) and honest BEST VALUE
rep([[coins = 25000, price = 249, art = "product_coins_large", best = true },]],
[[coins = 25000, price = 249, art = "product_coins_large", best = true },
	-- (7 Dec, honest tricks: decoy / anchor) HUGE: the most coins per Robux (80,000 / 699 = 114 a Robux vs Large 100). Its
	-- size makes Medium and Large look sensible next to it. `best` (BEST VALUE) is set below by the real coins per Robux of
	-- the packs on sale, never by hand. Id from the Creator Hub (nil = hidden).
	{ key = "CoinsHuge", id = nil, tab = "Coins", name = "Huge Coins", text = "The most coins per Robux.",
		coins = 80000, price = 699, art = "product_coins_large" },]])
rep([[name = "Large Coins", text = "BEST VALUE: the most coins per Robux.",]], [[name = "Large Coins", text = "Lots of coins per Robux.",]])

-- 3. daily deals + gift products, after the bundles in Products (before its closing brace)
rep([[text = "3 TITAN SERUM + 5 GAINS + 5 STAMINA into ITEMS. Use them whenever you want." },
}]], [[text = "3 TITAN SERUM + 5 GAINS + 5 STAMINA into ITEMS. Use them whenever you want." },
	-- (7 Dec, honest tricks) the DAILY DEAL: one of these a UTC day (Monetization.DailyDeal), a new one at 00:00 UTC (a real
	-- countdown). Each is its own product (store = false: the deal card sells it). `parts` = the products it replaces, so
	-- "Separately" is a real price you can pay today; a deal is only shown when every part is on sale. Not random.
	{ key = "Deal_GymRatDay", id = nil, store = false, deal = true, name = "Gym Rat Day", items = { GainsSupp = 5, StaminaSupp = 5, TitanSerum = 1 },
		parts = { "Supp_GainsSupp_5", "Supp_StaminaSupp_5", "Supp_TitanSerum_1" }, price = 229, text = "5 GAINS + 5 STAMINA + 1 TITAN SERUM into ITEMS." },
	{ key = "Deal_TitanDay", id = nil, store = false, deal = true, name = "Titan Day", items = { TitanSerum = 3, GainsSupp = 5 },
		parts = { "Supp_TitanSerum_3", "Supp_GainsSupp_5" }, price = 349, text = "3 TITAN SERUM + 5 GAINS into ITEMS." },
	{ key = "Deal_PowerDay", id = nil, store = false, deal = true, name = "Power Day", items = { GainsSupp = 5, Shake = 3 },
		parts = { "Supp_GainsSupp_5", "ShakePack" }, price = 99, text = "5 GAINS + 3 Energy Shakes into ITEMS." },
	{ key = "Deal_StaminaDay", id = nil, store = false, deal = true, name = "Stamina Day", items = { StaminaSupp = 5, Shake = 3 },
		parts = { "Supp_StaminaSupp_5", "ShakePack" }, price = 99, text = "5 STAMINA + 3 Energy Shakes into ITEMS." },
	-- (7 Dec, honest tricks) GIFT a pass to a player in your server (GiftService: you pick them first; they get the pass for
	-- good, saved like the owner's gifts). Same price as the pass. Ids from the Creator Hub (nil = hidden).
	{ key = "Gift_Pumped", id = nil, store = false, gift = "Pumped", name = "Gift: Pumped", price = 39 },
	{ key = "Gift_DoubleCoins", id = nil, store = false, gift = "DoubleCoins", name = "Gift: 2x Coins", price = 149 },
	{ key = "Gift_DoubleGains", id = nil, store = false, gift = "DoubleGains", name = "Gift: 2x EXP", price = 249 },
	{ key = "Gift_AutoLift", id = nil, store = false, gift = "AutoLift", name = "Gift: Auto Rep", price = 249 },
	{ key = "Gift_VIP", id = nil, store = false, gift = "VIP", name = "Gift: VIP", price = 299 },
}]])

-- 4. the functions, before PopularPasses
rep([[-- (prompt 61) the Store's hero card on PASSES features the first of these you don't own yet]],
[[-- (7 Dec, honest tricks; Gym League study) THE PASS LADDER, cheapest to biggest. Every owned pass shows the NEXT STEP
-- (NextStep), and the collection shelf shows all of them, owned lit and missing dark (Collection). Real data only.
Monetization.Ladder = { "Pumped", "DoubleCoins", "DoubleGains", "AutoLift", "VIP", "AuraPack" }
local function ownsPass(player: Player?, key: string): boolean
	if not player and game:GetService("RunService"):IsClient() then player = game:GetService("Players").LocalPlayer end
	return player ~= nil and player:GetAttribute("Pass_" .. key) == true
end
-- the first ladder pass on sale that `player` (client: you) doesn't own yet; nil when they own them all
function Monetization.NextStep(player: Player?)
	for _, key in ipairs(Monetization.Ladder) do
		local pass = Monetization.PassByKey[key]
		if pass and pass.id and not pass.hidden and not ownsPass(player, key) then return pass end
	end
	return nil
end
-- the shelf: { { pass, owned } } for each ladder pass on sale, and how many are owned
function Monetization.Collection(player: Player?)
	local list, owned = {}, 0
	for _, key in ipairs(Monetization.Ladder) do
		local pass = Monetization.PassByKey[key]
		if pass and pass.id and not pass.hidden then
			local has = ownsPass(player, key)
			if has then owned += 1 end
			table.insert(list, { pass = pass, owned = has })
		end
	end
	return list, owned
end
-- (7 Dec, honest tricks) SOCIAL PROOF from real counts: how many players own a pass (OwnerCountService counts each user
-- once, from the day it went live, so it can only be lower than the truth). nil under OwnersShowAt (no small numbers).
Monetization.OwnersShowAt = 100
function Monetization.Owners(key: string): number?
	local n = game:GetService("ReplicatedStorage"):GetAttribute("Owners_" .. key)
	return if type(n) == "number" and n >= Monetization.OwnersShowAt then n else nil
end
-- (7 Dec, honest tricks) the DAILY DEAL of a UTC day: the deal and the seconds until the next one (00:00 UTC). Only deals
-- whose own product and every part are on sale; nil when none is.
function Monetization.DailyDeal(now: number?)
	now = now or os.time()
	local open = {}
	for _, product in ipairs(Monetization.Products) do
		if product.deal and product.id then
			local ok = true
			for _, part in ipairs(product.parts or {}) do
				local p = Monetization.ProductByKey[part]
				if not (p and p.id) then ok = false end
			end
			if ok then table.insert(open, product) end
		end
	end
	if #open == 0 then return nil, 0 end
	local day = math.floor(now / 86400)
	return open[day % #open + 1], (day + 1) * 86400 - now
end
-- the real price of a deal's parts bought one by one ("Separately 347"); `prices` = live Roblox prices by key
function Monetization.DealSeparately(deal, prices: { [string]: number }?): number
	local sum = 0
	for _, key in ipairs(deal.parts or {}) do
		local p = Monetization.ProductByKey[key]
		sum += (prices and tonumber(prices[key])) or (p and p.price) or 0
	end
	return sum
end
-- the gift product of a pass (nil when it has no id)
function Monetization.GiftProduct(passKey: string)
	local p = Monetization.ProductByKey["Gift_" .. passKey]
	return if p and p.id then p else nil
end
-- (prompt 61) the Store's hero card on PASSES features the first of these you don't own yet]])

-- 5. honest BEST VALUE: after the ByKey tables are built
rep([[for _, product in ipairs(Monetization.Products) do Monetization.ProductByKey[product.key] = product end]],
[[for _, product in ipairs(Monetization.Products) do Monetization.ProductByKey[product.key] = product end
-- (7 Dec) BEST VALUE goes on the coin pack on sale with the most coins per Robux (the real numbers), never by hand
do
	local best, bestRate = nil, -1
	for _, product in ipairs(Monetization.Products) do
		if product.tab == "Coins" and product.coins and product.id then
			product.best = nil
			local rate = product.coins / product.price
			if rate > bestRate then best, bestRate = product, rate end
		end
	end
	if best then best.best = true end
end]])

local f, err = loadstring(s)
assert(f, err)
SES:UpdateSourceAsync(script_, function() return s end)
return "ok " .. #s
