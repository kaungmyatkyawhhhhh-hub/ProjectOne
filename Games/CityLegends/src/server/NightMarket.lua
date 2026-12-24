--[[
	NightMarket (server, 24 Dec 2026): the dealer's NIGHT MARKET. Numbers and the stock pick: shared/NightRules.
	Screen: client/NightMarketUI (the button above the car list in the dealer menu).
	  * 4 things every 3 hours (UTC): a Local car, a number plate, wheels, another part, 10% off. No reroll
	  * the stock is picked from the time, so every server has the same one without asking each other. What is LEFT is
	    this server's own count: a buy here takes one off and everybody here sees it at once (a count for the whole
	    game would need a store write per buy, and would sell out in seconds with many servers)
	  * the plate is picked per server and claimed for real (the Plate Office's store: one owner in the whole game)
	  * a buy is checked here (stock, price, owned, level, room, cash) and done in one go without a pause, so two
	    players can't both get the last one. The plate has to ask the store: it is held first, paid when it's theirs
	Remotes: NightCall ("state", "buy" { slot, block, price, n }), NightPush (to every client: { block, left }).
	Studio hooks: workspace attribute TestNightBlock = n (another stock).
	Written without Luau-only grammar, so tools/market/run.py runs this very file.
]]

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Cars = require(Shared:WaitForChild("Cars"))
local CarStats = require(Shared:WaitForChild("CarStats"))
local NightRules = require(Shared:WaitForChild("NightRules"))
local PartData = require(Shared:WaitForChild("PartData"))
local Plates = require(Shared:WaitForChild("Plates"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local CarLevels = require(script.Parent:WaitForChild("CarLevels"))

local NightMarket = {}

local ctx = nil
local push = nil
local rng = Random.new()
local busy = {} -- player -> true while the plate store is asked
local bought = {} -- player -> how many buys here (a second tap carries the old number and is refused)
local carPool, wheelPool, partPool = nil, nil, nil
local stock = nil -- { key, ends, car, wheels, part, plate, left = { slot = n } }

---------------------------------------------------------------------
-- The plate store (PlateShop's: plate -> the owner's UserId, 0 or nothing = free)
---------------------------------------------------------------------
local claims = nil
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(PlayerData.storeName .. "_Plates")
	end)
	if ok then
		claims = result
	end
end

-- "ok", "taken" or "error"
local function claimPlate(plate, uid)
	if not claims then
		return "ok" -- (Studio without the store: plates are per server there)
	end
	local ok, result = pcall(function()
		return claims:UpdateAsync(plate, function(old)
			if old == nil or old == 0 then
				return uid
			end
			return nil
		end)
	end)
	if not ok then
		return "error"
	end
	return if result == uid then "ok" else "taken"
end

local function releasePlate(plate, uid)
	if claims then
		task.spawn(pcall, function()
			claims:UpdateAsync(plate, function(old)
				return if old == uid then 0 else nil
			end)
		end)
	end
end

return NightMarket
