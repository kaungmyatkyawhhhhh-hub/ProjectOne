--[[
	ShopItems (client): everything sold for Robux in one list, for the shop page (MenuShop), the "to go" card (ShortCash),
	the Starter Pack card (OffersClient) and the gift window (GiftUI). Ids: Config.Menu.Store and shared/Shop.lua.

	  * A price is never typed in: ShopItems.price asks Roblox once a visit. An item without an id is not on sale: of() = nil.
	  * ShopItems.state(item): "OWNED", "PICK YOUR CAR", "NEED A HOUSE" or nil (can be bought). The server's player
	    attributes decide (server/Store.lua, server/Houses.lua).
	  * ShopItems.buy(item, where): opens Roblox's buy window and tells server/Offers.lua where it was pressed.
	  * server/Store.lua is the only ProcessReceipt.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Shop = require(Shared:WaitForChild("Shop"))

local ShopItems = {}
local player = Players.LocalPlayer

export type Item = { key: string, id: number, kind: string, name: string, cash: number?, pass: string? }

ShopItems.ROBUX = utf8.char(0xE002) -- Roblox's own coin, a letter in every font
ShopItems.PASS = { cash2x = "Cash2x", doublepay = "DoublePay", vip = "Vip" } :: { [string]: string } -- [key] = attribute

-- studio photos of our own cars and made-up notes, no background (tools/ui_pack/shop_photos.py, studio_car.py). "" = none yet
ShopItems.ART = {
	starter = "rbxassetid://97879083865362",
	cash2x = "rbxassetid://119333285043160",
	doublepay = "rbxassetid://133849557216418",
	garage = "rbxassetid://88925830430970",
	vip = "rbxassetid://92286692199570",
	passes3 = "rbxassetid://125136035158512",
	launch = "rbxassetid://108732740922449",
	boost = "rbxassetid://82167642787350",
	cash1 = "rbxassetid://131236569252263",
	cash2 = "rbxassetid://82775838752335",
	cash3 = "rbxassetid://94204191472669",
	cash4 = "rbxassetid://104580980287920",
	cash5 = "rbxassetid://95165009369861",
	-- (tools/ui_pack/job_photos.py: the JOBS cards, the main menu's bars, HOUSES)
	job_delivery = "rbxassetid://79701405610353",
	job_taxi = "rbxassetid://77769673624323",
	job_police = "rbxassetid://98011042938036",
	job_tea = "rbxassetid://76624245243600",
	jobshot_cafe = "rbxassetid://93006337420530",
	jobshot_valet = "rbxassetid://117070156159795",
	jobshot_janitor = "rbxassetid://84714185085792",
	jobshot_dealer = "rbxassetid://84655268699083",
	jobshot_fire = "rbxassetid://103845236522301",
	jobshot_epc = "rbxassetid://135447178537762",
	jobshot_taxi = "rbxassetid://135027499614459",
	jobshot_delivery = "rbxassetid://135859971038485",
	jobshot_police = "rbxassetid://84546365857354",
	menu_garage = "rbxassetid://94568067290806",
	menu_house = "rbxassetid://97732416986202",
	-- (tools/ui_pack/menu_photos.py: HOUSES and the daily tasks)
	blueprints = "rbxassetid://97754465230314",
	house_keys = "rbxassetid://74259404787330",
	for_sale = "rbxassetid://90097097907845",
	trophy = "rbxassetid://103749734182915",
	speed_camera = "rbxassetid://100776956676474",
	odometer = "rbxassetid://99059862989931",
} :: { [string]: string }

local items: { [string]: Item } = {}
local function add(key: string, id: number?, kind: string, name: string, cash: number?, pass: string?)
	if id and id ~= 0 then
		items[key] = { key = key, id = id, kind = kind, name = name, cash = cash, pass = pass }
	end
end
for _, it in Config.Menu.Store do
	add(it.key, it.id, it.kind, it.name)
end
for _, p in Shop.Cash do
	add(p.key, p.id, "Product", "", p.cash)
end
add("boost", Shop.Boost.id, "Product", "2x Cash, 1 hour")
add("passes3", Shop.Bundle.id, "Product", "ALL 3 PASSES")
add("launch", Shop.Launch.id, "Product", "LAUNCH EDITION")
for _, p in require(Shared:WaitForChild("SkyfreightRules")).Packs do
	add(p.key, p.id, "Product", "Skyfreight Crate " .. p.count .. "x") -- (sold on the crates' screen)
end
for _, r in Shop.Robber do
	add(r.key, r.id, "Pass", r.name, nil, r.pass)
end
add(Shop.Truck.key, Shop.Truck.id, "Product", Shop.Truck.name)
for key, pass in ShopItems.PASS do
	add("gift_" .. key, Shop.Gifts[pass], "Product", if items[key] then items[key].name else pass, nil, pass)
end

function ShopItems.of(key: string): Item?
	return items[key]
end

local prices: { [number]: number } = {}
local asking: { [number]: { (number?) -> () } } = {}
function ShopItems.known(item: Item?): number?
	return if item then prices[item.id] else nil
end
-- fn(price) at once when it is known, else as soon as Roblox says it (nil: it is not for sale, or Roblox didn't answer)
function ShopItems.price(item: Item, fn: (number?) -> ())
	if prices[item.id] then
		fn(prices[item.id])
		return
	end
	if asking[item.id] then
		table.insert(asking[item.id], fn)
		return
	end
	asking[item.id] = { fn }
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(item.id, if item.kind == "Pass" then Enum.InfoType.GamePass else Enum.InfoType.Product)
		end)
		if ok and info and info.IsForSale ~= false and type(info.PriceInRobux) == "number" then
			prices[item.id] = info.PriceInRobux
		end
		local list = asking[item.id]
		asking[item.id] = nil
		for _, f in list do
			task.spawn(f, prices[item.id])
		end
	end)
end

-- (1 Jan 2027) every price is asked for quietly a while after the start: the shop opens with them on it, not with "..."
task.delay(25, function()
	for _, item in items do
		ShopItems.price(item, function() end)
		task.wait(0.4)
	end
end)

function ShopItems.owns(key: string): boolean
	return player:GetAttribute(ShopItems.PASS[key]) == true
end
function ShopItems.ownsAnyPass(): boolean
	return ShopItems.owns("cash2x") or ShopItems.owns("doublepay") or ShopItems.owns("vip")
end

function ShopItems.state(item: Item): string?
	local key = item.key
	if ShopItems.PASS[key] then
		return if ShopItems.owns(key) then "OWNED" else nil
	elseif item.kind == "Pass" and item.pass then -- (the robbers' passes)
		return if player:GetAttribute(item.pass) == true then "OWNED" else nil
	elseif key == "starter" then
		return if player:GetAttribute("StarterPick") == true then "PICK YOUR CAR" elseif player:GetAttribute("StarterPack") == true then "OWNED" else nil
	elseif key == "garage" then
		return if player:GetAttribute("BayRoom") ~= true then "NEED A HOUSE" else nil
	elseif key == "launch" then
		return if player:GetAttribute("Launch") == true then "OWNED" else nil
	elseif key == "passes3" then
		return if ShopItems.ownsAnyPass() then "OWNED" else nil
	end
	return nil
end
-- the attributes that change what an item says
ShopItems.WATCH = { "Cash2x", "DoublePay", "Vip", "StarterPick", "StarterPack", "StarterNoCar", "BayRoom", "Launch", "BoostLeft", "GiftCreditCash2x", "GiftCreditDoublePay", "GiftCreditVip", "BigBag", "MostWanted" }

-- on sale for this player right now
function ShopItems.offered(key: string): Item?
	local item = items[key]
	if not item then
		return nil
	elseif key == "launch" then
		return if Shop.launchOpen(Workspace:GetServerTimeNow()) or player:GetAttribute("Launch") == true then item else nil
	elseif key == Shop.Truck.key then
		return if Workspace:GetAttribute("TruckNext") and not Workspace:GetAttribute("TruckStart") then item else nil -- (only where it drives, and not while it does)
	elseif key == "passes3" then
		return if ShopItems.ownsAnyPass() then nil else item
	elseif key == "boost" then
		-- (one more hour has to fit: the server stops at Shop.Boost.max)
		local left = (player:GetAttribute("BoostLeft") :: number?) or 0
		return if ShopItems.owns("cash2x") or left + Shop.Boost.seconds > Shop.Boost.max then nil else item
	elseif key == "starter" then
		-- (it says "a car": not for who has all three, unless he has the pack)
		return if player:GetAttribute("StarterNoCar") and player:GetAttribute("StarterPack") ~= true then nil else item
	end
	return item
end

-- what `item` gives more of for each Robux than the smallest pack, in % (nil: not known yet)
function ShopItems.more(item: Item): number?
	local first = items[Shop.Cash[1].key]
	local a, b = ShopItems.known(first), ShopItems.known(item)
	if not (first and a and b and first.cash and item.cash) or item == first then
		return nil
	end
	return math.floor(((item.cash / b) / (first.cash / a) - 1) * 100 + 1e-6)
end

-- where: "store", "card", "gift", "short" ... ; slot: "short" only, the wish it was shown for ("Car:toyoka_ae86")
function ShopItems.report(what: string, key: string?, where: string?, slot: string?)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local call = remotes and remotes:FindFirstChild("OfferCall")
	if call then
		task.spawn(pcall, (call :: any).InvokeServer, call, what, key, where, slot)
	end
end

function ShopItems.buy(item: Item, where: string, slot: string?)
	ShopItems.report("prompted", item.key, where, slot)
	if item.kind == "Pass" then
		MarketplaceService:PromptGamePassPurchase(player, item.id)
	else
		MarketplaceService:PromptProductPurchase(player, item.id)
	end
end

return ShopItems
