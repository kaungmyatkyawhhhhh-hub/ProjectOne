-- 8 Dec 2026 live bug "he cant buy plates": PumpShopService.buy, every refusal says why; Plates follow the 5 Dec rule
-- (EXP + coins from minute one at Coach Dex's desk: no shop-open gate, no Gem Mine gate, Coach or Forge place).
local SES = game:GetService("ScriptEditorService")
local s = game.ServerScriptService.Server.PumpShopService
local src = SES:GetEditorSource(s)
local a = src:find("local function buy(player, shopId, section, id, quantity)", 1, true)
local b = src:find("\n\n------------------------------------------------------------------------\n-- Teleports", 1, true)
assert(a and b and b > a, "anchors not found")
local NEW = [[
local function fail(player, text: string) send(player, "Failed", { text = text }) end
local function buy(player, shopId, section, id, quantity)
	local data = PlayerData.Get(player)
	local shop = type(shopId) == "string" and PumpShop.Shops[shopId]
	if not shop or type(section) ~= "string" or type(id) ~= "string" then return end -- (a malformed remote call, no real tap sends it)
	-- (8 Dec, live bug "he cant buy plates": these all returned in silence, the BUY tap did nothing) every refusal says why
	if not data then fail(player, "Your save is still loading. Try again in a moment.") return end
	if section == "Plates" then
		-- (5 Dec decision: plates are bought with EXP + coins from minute one at Coach Dex's desk) no shop-open or Gem Mine
		-- gate here any more (the PLATES tab never showed them, so a green BUY did nothing for anyone under Alter 15)
		if shopId ~= "Coach" and shopId ~= "Forge" then return end
		if not (atShop(player, "Coach") or atShop(player, "Forge")) then
			fail(player, "Walk up to Coach Dex's desk to buy plates.")
			return
		end
		local tier = require(game:GetService("ReplicatedStorage").Shared.Config.PlateTiers).ById[id]
		if not tier or not tier.index or tier.index < 1 then fail(player, "That plate isn't in the shop. Close the shop and open it again.") return end
		local ok, failText = PlayerData.BuyPlateTier(player, tier.index)
		if ok then
			send(player, "Bought", { section = "Plates", id = id })
			pcall(function() require(script.Parent.Analytics).SessionStep(player, "PlateShop", 3) end) -- (6 Dec: PlateShop funnel)
		else
			fail(player, failText or "Couldn't buy that plate. Try again in a moment.")
		end
		return
	end
	if not table.find(shop.tabs, section) then return end
	if not PumpShopService.IsOpen(data) then fail(player, "Finish Coach Dex's lesson first, then the shop is open.") return end
	if not sectionOpen(data, section) then
		local info = PumpShop.SectionById[section]
		fail(player, if info and info.atMax then "This opens when your GROWTH SPURTS are maxed." else "This opens after your next GROWTH SPURT. Keep training!")
		return
	end
	if not atShop(player, shopId) then fail(player, "Walk up to the shop counter to buy.") return end
	if section == "Style" then
		-- (prompt 61) a STYLE item (StyleService checks it and the coins)
		local ok, failText = require(script.Parent.StyleService).Buy(player, id)
		if ok then send(player, "Bought", { section = "Style", id = id }) elseif failText then fail(player, failText) end
	elseif section == "Supplements" then
		buySupplement(player, data, shop, id, tonumber(quantity) or 1)
	elseif section == "Gear" then
		buyGear(player, data, shop, id)
	end
end]]
local out = src:sub(1, a - 1) .. NEW .. src:sub(b)
SES:UpdateSourceAsync(s, function() return out end)
return "patched " .. #src .. " -> " .. #out
