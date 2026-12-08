-- One-off (owner approved 8 Dec 2026, "Yes, undo it"): take back EXACTLY what the 8 Dec Studio TEST purchase of the
-- Starter Pack gave rongstrix (userId 1834504124) in the live save GymArcDataStoreV1 / Player_1834504124.
-- The grant (MonetizationService.grantStarterPack): coins +161000 (139637 -> 300637), Shake +3, DnaTokens +1 (4 -> 5),
-- StarterBoost item +1, trainers.freeRolls +2, starterPack = { bought = true, at, playAt }. The STARTER title has no
-- badge (titles were removed 7 Dec), so nothing was recorded for it. receipts / firstBuy are left as they are.
-- Run in EDIT (no Play), one UpdateAsync: reads, checks, subtracts only these, writes; prints before / after.
-- Stops without writing if: a live server holds the save, coins would end below 139637, or any count would go below 0.
local DSS = game:GetService("DataStoreService")
local HS = game:GetService("HttpService")
local store = DSS:GetDataStore("GymArcDataStoreV1")
local KEY = "Player_1834504124"
local GRANT = { coins = 161000, shake = 3, dna = 1, boost = 1, rolls = 2 }
local BEFORE_COINS = 139637
local log, stop = {}, nil
local function snap(d)
	local t = type(d.trainers) == "table" and d.trainers or {}
	local items = type(d.items) == "table" and d.items or {}
	return string.format("coins=%s Shake=%s StarterBoost=%s dna=%s freeRolls=%s starterPack=%s",
		tostring(d.coins), tostring(items.Shake), tostring(items.StarterBoost), tostring(d.dnaTokens), tostring(t.freeRolls),
		HS:JSONEncode(d.starterPack or {}))
end
local ok, err = pcall(function()
	store:UpdateAsync(KEY, function(d)
		stop = nil
		if type(d) ~= "table" then stop = "no save" return nil end
		local lock = d.sessionLock
		if type(lock) == "table" and lock.studio ~= true and os.time() - (tonumber(lock.time) or 0) < 900 then
			stop = "a live server holds the save (rongstrix online?)" return nil
		end
		table.insert(log, "BEFORE " .. snap(d))
		local items = d.items or {}
		local tr = d.trainers or {}
		if type(d.starterPack) ~= "table" or d.starterPack.bought ~= true then stop = "starterPack.bought is not true: already undone?" return nil end
		if (tonumber(d.coins) or 0) - GRANT.coins < BEFORE_COINS then stop = "coins would end below " .. BEFORE_COINS .. " (spent some)" return nil end
		if (tonumber(items.Shake) or 0) < GRANT.shake then stop = "Shake < 3" return nil end
		if (tonumber(d.dnaTokens) or 0) < GRANT.dna then stop = "dna < 1" return nil end
		if (tonumber(items.StarterBoost) or 0) < GRANT.boost then stop = "StarterBoost < 1 (used?)" return nil end
		if (tonumber(tr.freeRolls) or 0) < GRANT.rolls then stop = "freeRolls < 2 (used?)" return nil end
		d.coins -= GRANT.coins
		items.Shake -= GRANT.shake
		d.dnaTokens -= GRANT.dna
		items.StarterBoost -= GRANT.boost
		if items.StarterBoost == 0 then items.StarterBoost = nil end
		tr.freeRolls -= GRANT.rolls
		-- not bought again; the comeback window from the test time (the old secondAt was overwritten by the grant)
		d.starterPack = { bought = false, secondAt = tonumber(d.starterPack.at) or os.time() }
		table.insert(log, "AFTER  " .. snap(d))
		return d
	end)
end)
if not ok then return "ERROR " .. tostring(err) end
if stop then return "STOPPED, nothing written: " .. stop .. "\n" .. table.concat(log, "\n") end
local d2 = store:GetAsync(KEY)
return table.concat(log, "\n") .. "\nREAD BACK " .. snap(d2)
