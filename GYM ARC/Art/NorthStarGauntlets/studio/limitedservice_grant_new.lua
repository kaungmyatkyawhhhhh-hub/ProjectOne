-- (founder, 7 Dec: "a limited gift must take its unit at the moment of PURCHASE") a gift for someone who left: the unit
-- and serial are theirs at the receipt (their reservation is honoured); their join grant finds it as "again"
-- (8 Dec) a pack claims each of its items with the same purchaseId (the first item's outcome + serial are returned)
function LimitedService.Claim(userId: number, key: string, purchaseId: string): (string?, number?)
	local item = Limiteds.ByKey[key]
	if not item or not store then return nil end
	local outcome, serial
	for _, part in ipairs(Limiteds.PartsOf(item)) do
		local o, s = claim(part, userId, tostring(purchaseId or ""))
		if not o then return nil end
		if not outcome then outcome, serial = o, s end
	end
	return outcome, serial
end

function LimitedService.Grant(player, key: string, purchaseId: string?): boolean
	local item = Limiteds.ByKey[key]
	if not item or not store or not PlayerData.Get(player) then return false end
	purchaseId = tostring(purchaseId or "")
	-- every item's record first (a pack: each item, same purchaseId: a retried receipt finds them as "again")
	local results = {}
	for _, part in ipairs(Limiteds.PartsOf(item)) do
		local outcome, serial, final = claim(part, player.UserId, purchaseId)
		if not outcome then return false end
		table.insert(results, { part = part, outcome = outcome, serial = serial, final = final })
	end
	local missed = false
	for _, r in ipairs(results) do
		if r.outcome == "fallback" then
			missed = true
		else
			if not giveToSave(player, r.part, r.serial, purchaseId) then return false end
			if r.outcome == "sold" then
				event(player, "LimitedBought", { key = r.part.key, serial = r.serial, stock = r.final and r.final.stock or r.part.stock,
					pack = if item.includes then item.key else nil })
				pcall(Analytics.Event, player, "Limited_Sold_" .. r.part.key, r.serial)
			end
		end
	end
	if missed then
		-- nothing left for this player (sold out with no reservation, or a second copy): never more than the stock.
		-- (a pack: once per receipt, however many of its items were missed)
		for id, count in pairs(Limiteds.FallbackItems) do
			if not PlayerData.AddItem(player, id, count, true) then return false end
		end
		event(player, "LimitedFallback", { key = key, items = Limiteds.FallbackItems })
		pcall(Analytics.Event, player, "Limited_Fallback_" .. key)
	end
	if item.includes and not missed then pcall(Analytics.Event, player, "Limited_Sold_" .. item.key) end
	return true
end
