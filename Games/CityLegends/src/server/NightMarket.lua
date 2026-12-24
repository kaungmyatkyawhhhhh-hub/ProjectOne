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
	Studio hooks: workspace attribute TestNightBlock = n (another stock), player attribute TestNotOwned = true (a car
	you own can be bought again: Studio unlocks every car).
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
			-- (already this player's, who doesn't have it: a claim that was saved while the store said "error")
			if old == nil or old == 0 or old == uid then
				return uid
			end
			return nil
		end)
	end)
	if not ok then
		return "error"
	end
	if result == uid then
		return "ok"
	end
	return "taken"
end

local function releasePlate(plate, uid)
	if claims then
		task.spawn(pcall, function()
			claims:UpdateAsync(plate, function(old)
				if old == uid then
					return 0
				end
				return nil
			end)
		end)
	end
end

-- a plate nobody has, for the new stock. If the store doesn't answer, the buy finds out
local function findPlate()
	local ideas = Plates.ideas(rng, 12)
	local asked = 0
	for _, plate in ipairs(ideas) do
		local price = Plates.price(plate)
		if price and price <= NightRules.PlateMax then
			if not claims then
				return plate
			end
			local ok, holder = pcall(function()
				return claims:GetAsync(plate)
			end)
			asked = asked + 1
			if not ok or holder == nil or holder == 0 or asked >= 5 then
				return plate
			end
		end
	end
	return nil
end

---------------------------------------------------------------------
-- The stock
---------------------------------------------------------------------
local function sendLeft()
	if push then
		push:FireAllClients({ block = stock.key, left = stock.left })
	end
end

local function forced()
	if RunService:IsStudio() then
		local n = workspace:GetAttribute("TestNightBlock")
		if type(n) == "number" then
			return math.floor(n)
		end
	end
	return nil
end

-- makes the stock of now, if it isn't there yet (never pauses: the plate comes a moment later)
local function refresh()
	local block = NightRules.block(os.time())
	local key = forced() or block
	local ends = NightRules.endsAt(block)
	if stock and stock.key == key and stock.ends == ends then
		return
	end
	if not carPool then
		carPool = NightRules.carPool(Cars.List, Cars.StarterId, CarStats.requiredLevel)
		wheelPool, partPool = NightRules.partPools(PartData.Parts)
	end
	local new = { key = key, ends = ends, left = { car = 0, plate = 0, wheels = 0, part = 0 } }
	new.car = NightRules.pick(carPool, key, 1, Random.new)
	new.wheels = NightRules.pick(wheelPool, key, 2, Random.new)
	new.part = NightRules.pick(partPool, key, 3, Random.new)
	for _, slot in ipairs({ "car", "wheels", "part" }) do
		if new[slot] then
			new.left[slot] = NightRules.Left[slot]
		end
	end
	stock = new
	sendLeft()
	task.spawn(function()
		new.plate = findPlate()
		if new.plate then
			new.left.plate = NightRules.Left.plate
		end
		new.plateReady = true
		if stock == new then
			sendLeft()
		end
	end)
end

---------------------------------------------------------------------
-- Prices and what a player sees
---------------------------------------------------------------------
-- -> the market's price, the normal price
local function priceOf(player, slot)
	if slot == "car" then
		-- (the player's own dealer price: a brand discount counts here too, so this is never the worse deal)
		local normal = CarLevels.priceFor(player, stock.car)
		return NightRules.cut(normal, 100), normal
	elseif slot == "plate" then
		local normal = Plates.price(stock.plate)
		return NightRules.cut(normal, 100), normal
	end
	local normal = Config.partCash(PartData.Parts[stock[slot]].list, 1)
	return NightRules.cut(normal, 10), normal
end

local function atAirport(profile, carId)
	local crates = profile.Crates
	local waiting = nil
	if type(crates) == "table" then
		waiting = crates.Pending
	end
	if type(waiting) == "table" then
		for _, id in pairs(waiting) do
			if id == carId then
				return true
			end
		end
	end
	return false
end

local function hasPlate(profile, plate)
	local plates = profile.Plates
	if type(plates) ~= "table" then
		return false
	end
	if type(plates.Bag) == "table" and plates.Bag[plate] then
		return true
	end
	if type(plates.Car) == "table" then
		for _, on in pairs(plates.Car) do
			if on == plate then
				return true
			end
		end
	end
	return false
end

-- why this player can't have the car / plate ("own", "airport", "level", "ownPlate"), or nil
local function blocked(player, profile, slot)
	if slot == "car" then
		if profile.Owned[stock.car] and not (RunService:IsStudio() and player:GetAttribute("TestNotOwned") == true) then
			return "own"
		elseif atAirport(profile, stock.car) then
			return "airport"
		elseif (profile.Level or 1) < CarStats.requiredLevel(stock.car) then
			return "level"
		end
	elseif slot == "plate" and hasPlate(profile, stock.plate) then
		return "ownPlate"
	end
	return nil
end

local function stateOf(player, profile)
	local offers = {}
	for _, slot in ipairs(NightRules.Slots) do
		if stock[slot] then
			local price, normal = priceOf(player, slot)
			offers[slot] = { id = stock[slot], price = price, old = normal, left = stock.left[slot], why = blocked(player, profile, slot) }
		end
	end
	return {
		ok = true,
		block = stock.key,
		ends = stock.ends,
		offers = offers,
		plateReady = stock.plateReady == true,
		cash = profile.Cash,
		n = bought[player] or 0,
	}
end

---------------------------------------------------------------------
-- Remote calls (NightCall)
---------------------------------------------------------------------
local handlers = {}

handlers.state = function(player, profile)
	return stateOf(player, profile)
end

local function refuse(player, profile, key)
	return { ok = false, key = key, state = stateOf(player, profile) }
end

local function done(player, profile, slot, id, price)
	bought[player] = (bought[player] or 0) + 1
	task.spawn(PlayerData.save, player)
	return { ok = true, slot = slot, id = id, price = price, state = stateOf(player, profile), data = PlayerData.snapshot(player) }
end

local grant = {}

grant.car = function(player, profile, price)
	local id = stock.car
	stock.left.car = stock.left.car - 1
	PlayerData.addCash(player, -price)
	if not profile.Owned[id] then
		profile.Owned[id] = true
		ctx.care.onBought(player, id)
	end
	sendLeft()
	return done(player, profile, "car", id, price)
end

local function grantPart(player, profile, slot, price)
	local id = stock[slot]
	if type(profile.PartBag) ~= "table" then
		profile.PartBag = {}
	end
	local spares = profile.PartBag[id] or {}
	if #spares >= NightRules.SpareMax then
		return refuse(player, profile, "nm.bagFull")
	end
	stock.left[slot] = stock.left[slot] - 1
	PlayerData.addCash(player, -price)
	table.insert(spares, 1) -- (its price factor: paid at the lowest one, a dear car pays the usual fitting difference)
	profile.PartBag[id] = spares
	sendLeft()
	return done(player, profile, slot, id, price)
end

grant.wheels = function(player, profile, price)
	return grantPart(player, profile, "wheels", price)
end

grant.part = function(player, profile, price)
	return grantPart(player, profile, "part", price)
end

grant.plate = function(player, profile, price)
	local mine = stock
	local plate = stock.plate
	if type(profile.Plates) ~= "table" then
		profile.Plates = {}
	end
	if type(profile.Plates.Bag) ~= "table" then
		profile.Plates.Bag = {}
	end
	local paid = 0
	for _, cash in pairs(profile.Plates.Bag) do
		if type(cash) == "number" and cash > 0 then
			paid = paid + 1
		end
	end
	if paid >= Plates.BAG_MAX then
		return refuse(player, profile, "nm.platesFull")
	end
	-- held for this player while the store answers; no money has moved yet
	mine.left.plate = mine.left.plate - 1
	busy[player] = true
	local answer = claimPlate(plate, player.UserId)
	busy[player] = nil
	local here = player.Parent ~= nil and PlayerData.get(player) == profile
	if answer == "ok" and here and profile.Cash >= price then
		PlayerData.addCash(player, -price)
		profile.Plates.Bag[plate] = price
		sendLeft()
		return done(player, profile, "plate", plate, price)
	end
	if answer == "ok" then
		releasePlate(plate, player.UserId)
	end
	if answer ~= "taken" then
		mine.left.plate = mine.left.plate + 1
	end
	sendLeft()
	if not here then
		return { ok = false }
	end
	if answer == "ok" then
		return refuse(player, profile, "nm.noCash")
	elseif answer == "taken" then
		return refuse(player, profile, "nm.soldOut")
	end
	return refuse(player, profile, "nm.tryAgain")
end

handlers.buy = function(player, profile, a)
	if type(a) ~= "table" or type(a.slot) ~= "string" or not NightRules.Left[a.slot] then
		return refuse(player, profile, "nm.tryAgain")
	end
	local slot = a.slot
	if a.block ~= stock.key or not stock[slot] then
		return refuse(player, profile, "nm.newStock")
	end
	if busy[player] or a.n ~= (bought[player] or 0) then
		return refuse(player, profile, "nm.moment") -- (a double tap: the first one is being paid, or just was)
	end
	if stock.left[slot] <= 0 then
		return refuse(player, profile, "nm.soldOut")
	end
	local why = blocked(player, profile, slot)
	if why then
		return refuse(player, profile, "nm.why." .. why)
	end
	local price = priceOf(player, slot)
	if a.price ~= price then
		return refuse(player, profile, "nm.newPrice")
	end
	if profile.Cash < price then
		return refuse(player, profile, "nm.noCash")
	end
	return grant[slot](player, profile, price)
end

function NightMarket.init(c)
	ctx = c
	if not NightRules.Enabled then
		return
	end
	push = ctx.remote("RemoteEvent", "NightPush")
	local call = ctx.remote("RemoteFunction", "NightCall")
	call.OnServerInvoke = function(player, what, a)
		local profile = PlayerData.get(player)
		local run = nil
		if type(what) == "string" then
			run = handlers[what]
		end
		if not (profile and profile.Loaded and run) then
			return { ok = false }
		end
		refresh()
		return run(player, profile, a)
	end
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		busy[player] = nil
		bought[player] = nil
	end)
	if RunService:IsStudio() then
		workspace:GetAttributeChangedSignal("TestNightBlock"):Connect(refresh)
	end
	task.spawn(function()
		while true do
			refresh()
			task.wait(math.max(1, math.min(60, stock.ends - os.time())))
		end
	end)
end

return NightMarket
