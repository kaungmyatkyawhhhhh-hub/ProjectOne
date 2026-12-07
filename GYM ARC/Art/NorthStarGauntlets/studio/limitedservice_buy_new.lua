-- a cancelled prompt frees the unit at once (a pack: one of each of its items)
local function release(item, userId: number)
	if item.includes then
		for _, part in ipairs(Limiteds.PartsOf(item)) do release(part, userId) end
		return
	end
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

-- one unit of `item` held for uid in the record: "ok" | "owned" | "soldout" | "busy"
local function reserveOne(item, uid: string): string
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
	if not ok then warn("[LimitedService] reserve failed: " .. tostring(err)) result = "busy" end
	if final then publish(item, final) end
	return result
end

-- (owner, 7 Dec: GIFT ANYTHING) `forPlayer` = a gift's recipient (PassSocialService): the unit is reserved for THEM and the
-- receipt makes them the owner; the buyer sees the prompt and any "sold out" note
-- (8 Dec) a PACK (`includes`): only for someone who owns none of its items; one unit of EACH is reserved, all or nothing
local giftFor = {} -- [buyer userId] = the recipient's userId while a gift reservation's prompt is open
local function buy(player, key, forPlayer)
	local item = type(key) == "string" and Limiteds.ByKey[key]
	if not item or not store then return end
	local who = if typeof(forPlayer) == "Instance" and forPlayer:IsA("Player") then forPlayer else player
	local uid = tostring(who.UserId)
	if busy[uid] or busy[tostring(player.UserId)] then return end
	local parts = Limiteds.PartsOf(item)
	for _, part in ipairs({ item, table.unpack(parts) }) do
		if not onSale(part) then
			event(player, "LimitedBuyFailed", { key = key, reason = if now() >= (part.endsAt or math.huge) then "ended" else "off" })
			return
		end
	end
	for _, part in ipairs(parts) do
		if who:GetAttribute("Limited_" .. part.key) then event(player, "LimitedBuyFailed", { key = key, reason = "owned" }) return end
	end
	busy[uid] = true
	local result, held = "ok", {}
	for _, part in ipairs(parts) do
		result = reserveOne(part, uid)
		if result ~= "ok" then break end
		table.insert(held, part)
	end
	if result ~= "ok" then
		for _, part in ipairs(held) do release(part, who.UserId) end -- (a pack: all or nothing)
	end
	busy[uid] = nil
	pcall(Analytics.Event, player, "Limited_Reserve_" .. result)
	if result ~= "ok" then event(player, "LimitedBuyFailed", { key = key, reason = result }) return end
	giftFor[player.UserId] = if who ~= player then who.UserId else nil
	if item.id and item.id ~= 0 then
		MarketplaceService:PromptProductPurchase(player, item.id)
	else
		print("[LimitedService] (Studio test) reserved " .. item.key .. " for " .. player.Name .. "; no prompt (id 0)")
	end
end

LimitedService.Release = release
LimitedService.Buy = buy -- (7 Dec: a gift, PassSocialService)
