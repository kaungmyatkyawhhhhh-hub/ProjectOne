-- LimitedService (7 Dec 2026, worker payer-conversion): LIMITED items with a REAL global stock (Config/Limiteds has the
-- rules: read them first). The record per item is in the DataStore "Limiteds_v1" (Studio uses "Limiteds_v1_Studio", so a
-- test never touches the real stock):
--   { stock = n, sold = n, owners = { [userId] = serial }, buys = { [userId] = purchaseId }, res = { [userId] = expiresAt }, over = n }
-- Every change goes through UpdateAsync (one writer at a time across all servers). MemoryStore HashMap (same name) holds
-- { sold, stock } so every server can show the live number every few seconds; the DataStore is re-read every minute.
-- PlayerAction "LimitedBuy" (key) -> reserve -> the server opens the purchase prompt. MonetizationService's ProcessReceipt
-- calls LimitedService.Grant (product.limited). Events: "LimitedBought" { key, serial, stock }, "LimitedBuyFailed"
-- { key, reason = "soldout" | "ended" | "owned" | "busy" | "off" }, "LimitedFallback" { key, items }.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Workspace = game:GetService("Workspace")

local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
local PlayerData = require(script.Parent.PlayerData)
local ActionService = require(script.Parent.ActionService)
local Analytics = require(script.Parent.Analytics)

local Remotes = ReplicatedStorage.Remotes
local IS_STUDIO = RunService:IsStudio()
local STORE_NAME = if IS_STUDIO then "Limiteds_v1_Studio" else "Limiteds_v1"

local LimitedService = {}
local store, live
local records = {} -- [key] = the last record read (owners are used to heal a buyer whose save missed the grant)
local busy = {}    -- [userId] = true while a reserve is running (one at a time per player)

local function event(player, kind, info)
	if player.Parent then Remotes.PlayerEvent:FireClient(player, kind, info or {}) end
end

local function now(): number return os.time() end

-- Studio only: Workspace TestLimitedOn = true treats an id-0 item as on sale (the reserve runs, no prompt opens: finish
-- with TestReceipt "key=Limited_<key>:<purchaseId>"); TestLimitedReset = "<key>" deletes the Studio record.
local function testOn(): boolean
	return IS_STUDIO and Workspace:GetAttribute("TestLimitedOn") == true
end
local function onSale(item): boolean
	if testOn() then return now() < (item.endsAt or math.huge) end
	return Limiteds.InWindow(item, now())
end

local function newRecord(item)
	return { stock = item.stock, sold = 0, owners = {}, buys = {}, res = {}, over = 0 }
end
local function fix(rec, item)
	rec = type(rec) == "table" and rec or newRecord(item)
	rec.owners = rec.owners or {}; rec.buys = rec.buys or {}; rec.res = rec.res or {}
	rec.sold = tonumber(rec.sold) or 0; rec.over = tonumber(rec.over) or 0
	rec.stock = tonumber(rec.stock) or item.stock -- (never raised: the record's stock wins over Config)
	-- (7 Dec, owner: 500 -> 100) a LOWER Config stock does apply (scarcer, never more), but never below what is already sold
	if item.stock < rec.stock then rec.stock = math.max(item.stock, rec.sold) end
	return rec
end
local function reservedBy(rec, t: number, except: string?): number
	local n = 0
	for uid, untilT in pairs(rec.res) do
		if uid ~= except and tonumber(untilT) and tonumber(untilT) > t then n += 1 end
	end
	return n
end

-- what every client sees
local function show(item, sold: number, stock: number)
	local left = math.max(0, stock - sold)
	local state = if not onSale(item) then (if now() >= (item.endsAt or math.huge) then "ended" else "off")
		elseif left <= 0 then "soldout" else "on"
	ReplicatedStorage:SetAttribute(Limiteds.Attr(item.key, "Left"), left)
	ReplicatedStorage:SetAttribute(Limiteds.Attr(item.key, "Stock"), stock)
	ReplicatedStorage:SetAttribute(Limiteds.Attr(item.key, "State"), state)
end
local function publish(item, rec)
	records[item.key] = rec
	if item.stock ~= rec.stock and item.stock > rec.stock then
		warn("[LimitedService] " .. item.key .. ": Config stock " .. item.stock .. " is ignored; the stock is " .. rec.stock .. " for good (no restock)")
	end
	show(item, rec.sold, rec.stock)
	if live then pcall(function() live:SetAsync(item.key, { sold = rec.sold, stock = rec.stock }, 3 * 24 * 3600) end) end
end

-- the player's own save: the item, its serial, and (aura) owned + worn
local function giveToSave(player, item, serial: number, purchaseId: string?): boolean
	local data = PlayerData.Get(player)
	if not data then return false end
	local mine = type(data.limiteds) == "table" and data.limiteds or {}
	if not (type(mine[item.key]) == "table" and mine[item.key].serial == serial) then
		mine[item.key] = { serial = serial, at = now(), purchase = purchaseId }
		PlayerData.SetTable(player, "limiteds", mine)
	end
	if item.aura then
		local auras = type(data.auras) == "table" and data.auras or { owned = {} }
		auras.owned = auras.owned or {}
		if not auras.owned[item.aura] then
			auras.owned[item.aura] = now()
			PlayerData.SetTable(player, "auras", auras)
		end
		pcall(function() require(script.Parent.AuraService).Equip(player, item.aura) end)
	end
	player:SetAttribute("Limited_" .. item.key, serial)
	return true
end

------------------------------------------------------------------------
-- BUY: reserve one unit, then open Roblox's prompt
------------------------------------------------------------------------
-- (owner, 7 Dec: GIFT ANYTHING) `forPlayer` = a gift's recipient (PassSocialService): the unit is reserved for THEM and the
-- receipt makes them the owner; the buyer sees the prompt and any "sold out" note
local giftFor = {} -- [buyer userId] = the recipient's userId while a gift reservation's prompt is open
local function buy(player, key, forPlayer)
	local item = type(key) == "string" and Limiteds.ByKey[key]
	if not item or not store then return end
	local who = if typeof(forPlayer) == "Instance" and forPlayer:IsA("Player") then forPlayer else player
	local uid = tostring(who.UserId)
	if busy[uid] or busy[tostring(player.UserId)] then return end
	if not onSale(item) then
		event(player, "LimitedBuyFailed", { key = key, reason = if now() >= (item.endsAt or math.huge) then "ended" else "off" })
		return
	end
	if who:GetAttribute("Limited_" .. item.key) then event(player, "LimitedBuyFailed", { key = key, reason = "owned" }) return end
	busy[uid] = true
	local result, final = "busy", nil
	local ok, err = pcall(function()
		store:UpdateAsync(item.key, function(old)
			local rec = fix(old, item)
			final = rec
			if rec.owners[uid] then result = "owned" return nil end
			local t = now()
			for id, untilT in pairs(rec.res) do -- (expired reservations of others are cleared)
				if id ~= uid and not (tonumber(untilT) and tonumber(untilT) > t) then rec.res[id] = nil end
			end
			if rec.sold + reservedBy(rec, t, uid) >= rec.stock then result = "soldout" return nil end
			rec.res[uid] = t + Limiteds.ReserveSeconds
			result = "ok"
			return rec
		end)
	end)
	busy[uid] = nil
	if not ok then warn("[LimitedService] reserve failed: " .. tostring(err)) result = "busy" end
	if final then publish(item, final) end
	pcall(Analytics.Event, player, "Limited_Reserve_" .. result)
	if result ~= "ok" then event(player, "LimitedBuyFailed", { key = key, reason = result }) return end
	giftFor[player.UserId] = if who ~= player then who.UserId else nil
	if item.id and item.id ~= 0 then
		MarketplaceService:PromptProductPurchase(player, item.id)
	else
		print("[LimitedService] (Studio test) reserved " .. item.key .. " for " .. player.Name .. "; no prompt (id 0)")
	end
end

-- a cancelled prompt frees the unit at once
local function release(item, userId: number)
	local uid = tostring(userId)
	pcall(function()
		store:UpdateAsync(item.key, function(old)
			if type(old) ~= "table" or type(old.res) ~= "table" or old.res[uid] == nil then return nil end
			local rec = fix(old, item)
			rec.res[uid] = nil
			return rec
		end)
	end)
end
LimitedService.Release = release
LimitedService.Buy = buy -- (7 Dec: a gift, PassSocialService)

------------------------------------------------------------------------
-- RECEIPT (MonetizationService.grantProduct, product.limited): true = given (the item, or the fallback)
------------------------------------------------------------------------
-- the record step: one unit (and its serial) to userId for this purchase. outcome "sold" | "again" (this purchase already
-- has it) | "fallback" (nothing left for them) | nil (the DataStore failed: try again later)
local function claim(item, userId, purchaseId: string)
	local uid = tostring(userId)
	local outcome, serial, final = nil, nil, nil
	local ok, err = pcall(function()
		store:UpdateAsync(item.key, function(old)
			local rec = fix(old, item)
			final = rec
			if rec.owners[uid] then
				serial = rec.owners[uid]
				-- the same purchase again (Roblox retried, the save missed it): give it again; another purchase: fallback
				outcome = if rec.buys[uid] == purchaseId then "again" else "fallback"
				return nil
			end
			local t = now()
			local reserved = rec.res[uid] ~= nil -- (even an expired reservation of this player is honoured)
			if reserved or rec.sold + reservedBy(rec, t, uid) < rec.stock then
				rec.sold += 1
				if rec.sold > rec.stock then rec.over += 1 end -- (only a late reserved receipt can do this: logged)
				serial = rec.sold
				rec.owners[uid] = serial
				rec.buys[uid] = purchaseId
				rec.res[uid] = nil
				outcome = "sold"
				return rec
			end
			outcome = "fallback"
			return nil
		end)
	end)
	if not ok or not outcome then warn("[LimitedService] claim failed: " .. tostring(err)) return nil end
	if final then publish(item, final) end
	return outcome, serial, final
end
-- (founder, 7 Dec: "a limited gift must take its unit at the moment of PURCHASE") a gift for someone who left: the unit
-- and serial are theirs at the receipt (their reservation is honoured); their join grant finds it as "again"
function LimitedService.Claim(userId: number, key: string, purchaseId: string): (string?, number?)
	local item = Limiteds.ByKey[key]
	if not item or not store then return nil end
	local outcome, serial = claim(item, userId, tostring(purchaseId or ""))
	return outcome, serial
end

function LimitedService.Grant(player, key: string, purchaseId: string?): boolean
	local item = Limiteds.ByKey[key]
	if not item or not store or not PlayerData.Get(player) then return false end
	purchaseId = tostring(purchaseId or "")
	local outcome, serial, final = claim(item, player.UserId, purchaseId)
	if not outcome then return false end
	if outcome == "fallback" then
		-- nothing left for this player (sold out with no reservation, or a second copy): never more than the stock
		for id, count in pairs(Limiteds.FallbackItems) do
			if not PlayerData.AddItem(player, id, count, true) then return false end
		end
		event(player, "LimitedFallback", { key = key, items = Limiteds.FallbackItems })
		pcall(Analytics.Event, player, "Limited_Fallback_" .. key)
		return true
	end
	if not giveToSave(player, item, serial, purchaseId) then return false end
	if outcome == "sold" then
		event(player, "LimitedBought", { key = key, serial = serial, stock = final and final.stock or item.stock })
		pcall(Analytics.Event, player, "Limited_Sold_" .. key, serial)
	end
	return true
end

------------------------------------------------------------------------
local function heal(player)
	-- a buyer whose save missed the grant (server crash between the record and the save) gets it on join / resync
	local data = PlayerData.Get(player)
	if not data then return end
	for key, rec in pairs(records) do
		local item = Limiteds.ByKey[key]
		local serial = rec.owners and rec.owners[tostring(player.UserId)]
		local mine = type(data.limiteds) == "table" and data.limiteds[key]
		if item and serial and not (type(mine) == "table" and mine.serial == serial) then
			giveToSave(player, item, serial, rec.buys and rec.buys[tostring(player.UserId)])
			pcall(PlayerData.SaveNow, player)
		elseif item and type(mine) == "table" and tonumber(mine.serial) then
			player:SetAttribute("Limited_" .. key, tonumber(mine.serial))
		end
	end
end

local function resync(item)
	local ok, rec = pcall(function() return store:GetAsync(item.key) end)
	if ok then publish(item, fix(rec, item)) end
	for _, player in ipairs(Players:GetPlayers()) do pcall(heal, player) end
end

function LimitedService.Start()
	local okS, s = pcall(function() return DataStoreService:GetDataStore(STORE_NAME) end)
	local okL, l = pcall(function() return MemoryStoreService:GetHashMap(STORE_NAME) end)
	if okS then store = s else warn("[LimitedService] no DataStore: limiteds off. " .. tostring(s)) end
	if okL then live = l end
	for _, item in ipairs(Limiteds.List) do show(item, 0, item.stock) end
	if not store then return end
	ActionService.Register("LimitedBuy", function(player, key) buy(player, key) end) -- (never a client-sent recipient)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, isPurchased)
		if isPurchased then return end
		for _, item in ipairs(Limiteds.List) do
			if item.id == productId and item.id ~= 0 then
				task.spawn(release, item, userId)
				if giftFor[userId] then task.spawn(release, item, giftFor[userId]) end -- (a gift's unit, held for the recipient)
			end
		end
		giftFor[userId] = nil
	end)
	Players.PlayerAdded:Connect(function(player)
		task.spawn(function() PlayerData.WaitFor(player) pcall(heal, player) end)
	end)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal("TestLimitedReset"):Connect(function()
			local key = Workspace:GetAttribute("TestLimitedReset")
			local item = type(key) == "string" and Limiteds.ByKey[key]
			if not item then return end
			pcall(function() store:RemoveAsync(item.key) end) -- (Studio store only: STORE_NAME ends in _Studio)
			if live then pcall(function() live:RemoveAsync(item.key) end) end
			records[item.key] = nil
			show(item, 0, item.stock)
			print("[LimitedService] Studio record reset: " .. item.key)
		end)
	end
	task.spawn(function()
		for _, item in ipairs(Limiteds.List) do resync(item) end
		local last = os.clock()
		while true do
			task.wait(Limiteds.PollSeconds)
			if os.clock() - last >= Limiteds.ResyncSeconds then
				last = os.clock()
				for _, item in ipairs(Limiteds.List) do pcall(resync, item) end
			elseif live then
				for _, item in ipairs(Limiteds.List) do
					local okG, v = pcall(function() return live:GetAsync(item.key) end)
					if okG and type(v) == "table" and tonumber(v.sold) and tonumber(v.stock) then show(item, v.sold, v.stock) end
				end
			end
		end
	end)
end

return LimitedService
