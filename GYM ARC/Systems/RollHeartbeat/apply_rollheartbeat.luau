-- Roll heartbeat (10 Dec 2026, study "2026-12-10 Boredom + 1k CCU study" fix #2), worker dex-shop.
-- Run in the GYM ARC Studio (Edit) through execute_luau while holding the lock. Idempotent: a patch already applied is skipped.
-- Backups of every touched script: ServerStorage.ScriptBackups.RollHeartbeat_10Dec.
--   1. Config.GrowthSpurts: MilestoneRolls = a free trainer roll at 25 / 50 / 75% of every stage bar (was 50% only).
--   2. Server.SpurtMilestoneService: pays MilestoneRolls instead of the hard-coded 50% roll.
--   3. RollNowClient: a FREE card at every quarter (letting a card go only stops COIN cards; owner 8 Dec complaint was the
--      coin card), naming the pool + "N / 23 collected", and a "+1 Roll 150" button (a spot roll, see 5; founder 10 Dec chose
--      the agency roll's 150 under the owner's fixed-price rule).
--   4. PumpShopClient: Coach Dex's window shows "N / 23 COLLECTED" next to its title (plain kit text, gold, no pill).
--   5. (owner 10 Dec: "trainers roll are useless rn cuz no one is using starter gym trainers as a hall of fame trainer unlocked")
--      HEARTBEAT ROLLS = every free roll (free) + the card's "+1 Roll" spot roll (one per bar quarter, at the fixed DESK price
--      of the player's best pool: 150 / 2,500 / 6,000 / 15,000; founder 10 Dec): drawn from the player's
--      BEST open agency (Starter -> Powerlifting -> GoldenEra -> HallOfFame), 5% one agency above, never below. A duplicate still
--      counts toward evolving him (3 copies = next stage); one that is auto-deleted / quick-sold pays 5 min of the player's coins
--      ("DUPLICATE: +X COINS" on the reveal, real number from the server). Desk rolls keep their own agency.
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts

local function count(s, p)
	local n, i = 0, 1
	while true do
		local a, b = s:find(p, i, true)
		if not a then return n end
		n += 1
		i = b + 1
	end
end
local function replace(s, old, new)
	local a, b = s:find(old, 1, true)
	return s:sub(1, a - 1) .. new .. s:sub(b + 1)
end

local bk
if _G.ROLLHB_DRY ~= true then
	local backups = SS:FindFirstChild("ScriptBackups") or Instance.new("Folder")
	backups.Name = "ScriptBackups"
	backups.Parent = SS
	bk = backups:FindFirstChild("RollHeartbeat_10Dec") or Instance.new("Folder")
	bk.Name = "RollHeartbeat_10Dec"
	bk.Parent = backups
end

local DRY = _G.ROLLHB_DRY == true -- dry run: check anchors + compile, change nothing
local log = {}
-- patch(script, marker, { {old, new}, ... }): skipped when marker is already in the source; every old must occur once
local function patch(scr, marker, edits)
	local src = scr.Source
	if src:find(marker, 1, true) then table.insert(log, scr.Name .. ": already patched") return end
	for _, e in ipairs(edits) do
		local n = count(src, e[1])
		if n ~= 1 then
			if DRY then table.insert(log, scr.Name .. ": ANCHOR " .. n .. "x: " .. e[1]:sub(1, 60)) return end
			error(scr.Name .. ": anchor found " .. n .. "x: " .. e[1]:sub(1, 60))
		end
	end
	if DRY then
		for _, e in ipairs(edits) do src = replace(src, e[1], e[2]) end
		local fn, err = loadstring(src)
		table.insert(log, scr.Name .. ": dry ok, compile " .. (if fn then "OK" else ("FAIL " .. tostring(err))))
		return
	end
	if not bk:FindFirstChild(scr.Name) then
		local copy = scr:Clone()
		pcall(function() copy.Disabled = true end) -- (ModuleScripts have no Disabled)
		copy.Parent = bk
	end
	for _, e in ipairs(edits) do src = replace(src, e[1], e[2]) end
	scr.Source = src
	table.insert(log, scr.Name .. ": patched (" .. #edits .. " edits)")
end

-- 1. Config.GrowthSpurts
patch(RS.Shared.Config.GrowthSpurts, "GrowthSpurts.MilestoneRolls", {
	{ "GrowthSpurts.MilestoneCoins = { 50, 100, 150, 100 }",
	  "GrowthSpurts.MilestoneCoins = { 50, 100, 150, 100 }\n"
	  .. "-- (10 Dec, Boredom study fix #2: the trainer roll is the heartbeat) a free trainer roll at every quarter of the bar\n"
	  .. "-- (was the 50% step only), so each 3-6 min gap ends in a surprise right where you stand (RollNowClient)\n"
	  .. "GrowthSpurts.MilestoneRolls = { [25] = 1, [50] = 1, [75] = 1 }" },
})

-- 2. Server.SpurtMilestoneService
patch(SSS.Server.SpurtMilestoneService, "MilestoneRolls", {
	{ "if GrowthSpurts.Milestones[i] == 50 then",
	  "local give = (GrowthSpurts.MilestoneRolls or { [50] = 1 })[GrowthSpurts.Milestones[i]] or 0 -- (10 Dec: every quarter)\n\t\tif give > 0 then" },
	{ "pcall(TrainerService.AddFreeRolls, player, 1)",
	  "pcall(TrainerService.AddFreeRolls, player, give)\n\t\t\tif okT and TrainerService.AddSpotRolls then pcall(TrainerService.AddSpotRolls, player, give) end" },
	{ "rolls += 1", "rolls += give" },
})

-- 5a. Config.Trainers: heartbeat numbers
patch(RS.Shared.Config.Trainers, "Trainers.HeartbeatUpChance", {
	{ "Trainers.RollCost = 150",
	  "Trainers.HeartbeatUpChance = 0.05 -- (10 Dec) a heartbeat roll (free / +1 spot) is from the agency ABOVE your best one this often\n"
	  .. "Trainers.HeartbeatDupeMinutes = 5 -- (10 Dec) an auto-deleted heartbeat duplicate pays this many minutes of your coins\n"
	  .. "Trainers.SpotRollsMax = 3 -- (10 Dec) +1 spot rolls banked from bar quarters (this session)\n"
	  .. "Trainers.RollCost = 150" },
})

-- 5b. Server.TrainerService: heartbeat pool, spot rolls, duplicate coins
patch(SSS.Server.TrainerService, "local function heartbeatPool(", {
	{ "local function roll(player, count, auto, agencyId)",
	  "-- (10 Dec, owner: \"trainers roll are useless rn cuz no one is using starter gym trainers as a hall of fame trainer unlocked\")\n"
	  .. "-- HEARTBEAT rolls (every free roll + the ROLL NOW card's +1 spot roll) draw from the player's BEST open agency, sometimes\n"
	  .. "-- (HeartbeatUpChance) the one above, never below. Desk rolls keep their own agency.\n"
	  .. "local spotCredit = {} -- [player] = +1 spot rolls offered by the bar quarters (this session)\n"
	  .. "local function bestPool(player): string\n"
	  .. "\tlocal best = \"Starter\"\n"
	  .. "\tfor _, id in ipairs(Trainers.AgencyOrder) do\n"
	  .. "\t\tif id ~= \"Starter\" and agencyOpen(player, id) then best = id end\n"
	  .. "\tend\n"
	  .. "\treturn best\n"
	  .. "end\n"
	  .. "TrainerService.BestPool = bestPool\n"
	  .. "local function heartbeatPool(player): (string, boolean)\n"
	  .. "\tlocal best = bestPool(player)\n"
	  .. "\tlocal up = Trainers.AgencyOrder[(table.find(Trainers.AgencyOrder, best) or 1) + 1]\n"
	  .. "\tif up and Trainers.InAgency[up] and rng:NextNumber() < (Trainers.HeartbeatUpChance or 0.05) then return up, true end\n"
	  .. "\treturn best, false\n"
	  .. "end\n"
	  .. "local function dupeCoins(player): number\n"
	  .. "\tlocal data = PlayerData.Get(player)\n"
	  .. "\tlocal rate = tonumber(player:GetAttribute(\"CoinRate\")) or PumpShop.Rate(data and data.growthSpurts or 0)\n"
	  .. "\treturn math.max(Trainers.RollCost, math.floor(rate * (Trainers.HeartbeatDupeMinutes or 5)))\n"
	  .. "end\n"
	  .. "function TrainerService.AddSpotRolls(player, count: number)\n"
	  .. "\tspotCredit[player] = math.min(Trainers.SpotRollsMax or 3, (spotCredit[player] or 0) + math.max(0, math.floor(tonumber(count) or 0)))\n"
	  .. "\tplayer:SetAttribute(\"SpotRolls\", spotCredit[player])\n"
	  .. "\tpcall(function() player:SetAttribute(\"RollPool\", bestPool(player)) end)\n"
	  .. "end\n"
	  .. "local function roll(player, count, auto, agencyId, mode)" },
	{ "if count == 1 and state.freeRolls > 0 and not gymAgency then",
	  "local spot = mode == \"spot\" and count == 1 and not gymAgency and (spotCredit[player] or 0) > 0\n"
	  .. "\tlocal heartbeat = count == 1 and not gymAgency and (state.freeRolls > 0 or spot)\n"
	  .. "\tlocal pool, poolUp = agencyId, false\n"
	  .. "\tif heartbeat then pool, poolUp = heartbeatPool(player) end\n"
	  .. "\t-- (10 Dec, founder: a 150 Hall of Fame roll would kill the desks) a spot roll costs the fixed desk price of your best pool\n"
	  .. "\tif spot and state.freeRolls <= 0 then each = Trainers.AgencyPrice(bestPool(player)) end\n"
	  .. "\tif count == 1 and state.freeRolls > 0 and not gymAgency then\n"
	  .. "\t\tspot = false -- (a free roll goes first; the spot credit stays)" },
	{ "local slots = slotsOf(player)\n\tlocal results, refund = {}, 0",
	  "if spot then\n"
	  .. "\t\tspotCredit[player] = math.max(0, (spotCredit[player] or 0) - 1)\n"
	  .. "\t\tplayer:SetAttribute(\"SpotRolls\", spotCredit[player])\n"
	  .. "\tend\n"
	  .. "\t-- (10 Dec) a heartbeat roll rolls like a desk of its pool (paid above at the Trainer Agency's price, or free)\n"
	  .. "\tif heartbeat and pool ~= \"Starter\" then agencyId, gymAgency = pool, true end\n"
	  .. "\tlocal slots = slotsOf(player)\n\tlocal results, refund = {}, 0" },
	{ "refund += math.floor(each * Trainers.AutoDeleteRefund)",
	  "refund += if heartbeat then dupeCoins(player) else math.floor(each * Trainers.AutoDeleteRefund) -- (10 Dec: heartbeat dupes pay 5 min)" },
	{ "table.insert(results, { id = trainer.id, rarity = rarityId, deleted = deleted, count = same, new = not deleted and any == 1 })",
	  "table.insert(results, { id = trainer.id, rarity = rarityId, deleted = deleted, count = same, new = not deleted and any == 1,\n"
	  .. "\t\t\tcoins = if deleted then (if heartbeat then dupeCoins(player) else math.floor(each * Trainers.AutoDeleteRefund)) else nil, up = poolUp or nil, pool = if heartbeat then agencyId else nil })" },
	{ "state.freeRolls += math.max(0, math.floor(count))",
	  "state.freeRolls += math.max(0, math.floor(count))\n"
	  .. "\tpcall(function() player:SetAttribute(\"RollPool\", TrainerService.BestPool(player)) end) -- (10 Dec: the ROLL NOW card names the pool)" },
	{ "Guard.Remote(remote, \"Trainers\", 8, 4, function(player, action, a, b, c)",
	  "Guard.Remote(remote, \"Trainers\", 8, 4, function(player, action, a, b, c, d)" },
	{ "roll(player, tonumber(a), b == true, c)", "roll(player, tonumber(a), b == true, c, d)" },
	{ "lastRoll[player], lastEvolve[player], pendingXp[player], lastAgencyTeleport[player] = nil, nil, nil, nil",
	  "lastRoll[player], lastEvolve[player], pendingXp[player], lastAgencyTeleport[player] = nil, nil, nil, nil\n\t\tspotCredit[player] = nil" },
})

-- 5c. TrainerClient: the reveal's duplicate line shows the server's coins
patch(SPS.TrainerClient, "tonumber(result.coins) or math.floor(price()", {
	{ "Kit.Format(math.floor(price() * Trainers.AutoDeleteRefund))",
	  "Kit.Format(tonumber(result.coins) or math.floor(price() * Trainers.AutoDeleteRefund))" },
	{ "setPity(pityNow / stage.rolls)",
	  "setPity(pityNow / stage.rolls)\n"
	  .. "\t-- (10 Dec, founder) a free roll here draws from your best agency (TrainerService heartbeat rolls): say so on the Starter desk\n"
	  .. "\tif not gymAgency() and freeRolls() > 0 then pity.Text = \"FREE ROLLS DRAW FROM YOUR BEST AGENCY\" end" },
})

-- 3. RollNowClient
patch(SPS.RollNowClient, "local function collected(", {
	{ "local function fill(kind: string, data)",
	  "-- (10 Dec, Boredom study fix #2) the collection on the card: different trainers you own / all trainers\n"
	  .. "local function collected(data): (number, number)\n"
	  .. "\tlocal seen, n = {}, 0\n"
	  .. "\tfor _, copy in ipairs(trainersOf(data).copies or {}) do\n"
	  .. "\t\tif type(copy) == \"table\" and copy.id and Trainers.ById[copy.id] and not seen[copy.id] then seen[copy.id] = true n += 1 end\n"
	  .. "\tend\n"
	  .. "\treturn n, #Trainers.List\n"
	  .. "end\n\n"
	  .. "local function fill(kind: string, data)" },
	{ "card.SetText(\"A new trainer could be yours. Roll right here!\")",
	  "local have, all = collected(data)\n"
	  .. "\t\tlocal pool = Trainers.Agencies[tostring(player:GetAttribute(\"RollPool\") or \"Starter\")] or Trainers.Agencies.Starter\n"
	  .. "\t\tcard.SetText(\"From the \" .. pool.title .. \". \" .. have .. \" / \" .. all .. \" collected.\")" },
	-- (10 Dec) +1 ROLL right on the card: a spot roll from your best agency at the agency roll's price, one per bar quarter
	{ "\t\tUIBus.OpenRoll:Fire()\n\tend },\n} })",
	  "\t\tUIBus.OpenRoll:Fire()\n\tend },\n"
	  .. "\t{ text = \"+1 Roll \" .. Kit.Format(Trainers.RollCost), style = \"Quiet\", icon = \"sparkles\", width = 120, fn = function()\n"
	  .. "\t\ttapped = true\n"
	  .. "\t\tpcall(function() Remotes:FindFirstChild(\"PlayerAction\"):FireServer(\"ShopEvent\", { event = \"OfferTapped\", offer = \"SpotRoll\" }) end)\n"
	  .. "\t\tpcall(function() Remotes.Trainers:FireServer(\"Roll\", 1, false, \"Starter\", \"spot\") end)\n"
	  .. "\tend },\n} })" },
	{ "UIBus.TakeMoment(\"RollNow\")",
	  "-- (10 Dec) the +1 button: its price = the fixed desk price of your best pool; only with a spot roll banked (a bar quarter)\n"
	  .. "\t-- and the coins for it\n"
	  .. "\tif card.buttons and card.buttons[2] then\n"
	  .. "\t\tlocal spotPrice = Trainers.AgencyPrice(tostring(player:GetAttribute(\"RollPool\") or \"Starter\"))\n"
	  .. "\t\tcard.SetButton(2, \"+1 Roll \" .. Kit.Format(spotPrice))\n"
	  .. "\t\tcard.buttons[2].Visible = (tonumber(player:GetAttribute(\"SpotRolls\")) or 0) > 0 and (tonumber(data.coins) or 0) >= spotPrice\n"
	  .. "\tend\n"
	  .. "\tUIBus.TakeMoment(\"RollNow\")" },
	{ "card.SetText(\"You have \" .. Kit.Format(tonumber(data and data.coins) or 0) .. \" coins. A roll is \" .. Kit.Format(Trainers.RollCost) .. \".\")",
	  "local have, all = collected(data)\n\t\tcard.SetText(\"A roll is \" .. Kit.Format(Trainers.RollCost) .. \" coins. \" .. have .. \" / \" .. all .. \" trainers collected.\")" },
	-- (10 Dec) letting a card go stops COIN cards for the session; a new FREE roll (every bar quarter now) still shows
	{ "if dismissed or (kind == \"coins\" and coinShown) then return end",
	  "if (dismissed and kind ~= \"free\") or (kind == \"coins\" and coinShown) then return end" },
})

-- 4. PumpShopClient (Coach Dex window)
patch(SPS.PumpShopClient, "local function updateCollected()", {
	{ "local function showShopTabs()",
	  "-- (10 Dec, Boredom study fix #2) Coach Dex shows the trainer collection next to his window title: plain gold kit text\n"
	  .. "-- (no pill), only in his shop\n"
	  .. "local collectedLabel\n"
	  .. "local function updateCollected()\n"
	  .. "\tlocal holder = modal.title and modal.title.Parent\n"
	  .. "\tlocal row = holder and holder.Parent\n"
	  .. "\tif not row then return end\n"
	  .. "\tif not collectedLabel then\n"
	  .. "\t\tcollectedLabel = Kit.Text({ Name = \"Collected\", Text = \"\", Font = \"Chunky\", TextSize = 16, TextColor3 = Colors.Gold, LayoutOrder = 3,\n"
	  .. "\t\t\tSize = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, Parent = row })\n"
	  .. "\tend\n"
	  .. "\tlocal Trainers = require(Shared.Config.Trainers)\n"
	  .. "\tlocal seen, n = {}, 0\n"
	  .. "\tfor _, copy in ipairs(((data().trainers or {}).copies) or {}) do\n"
	  .. "\t\tif type(copy) == \"table\" and copy.id and Trainers.ById[copy.id] and not seen[copy.id] then seen[copy.id] = true n += 1 end\n"
	  .. "\tend\n"
	  .. "\tcollectedLabel.Text = n .. \" / \" .. #Trainers.List .. \" TRAINERS COLLECTED\"\n"
	  .. "\tcollectedLabel.Visible = shopId == \"Coach\"\n"
	  .. "end\n\n"
	  .. "local function showShopTabs()" },
	{ "modal.setTitle(shop().title)", "modal.setTitle(shop().title)\n\tpcall(updateCollected)" },
	{ "or key == \"alter\" or key == \"plateTiers\") then refresh() end",
	  "or key == \"alter\" or key == \"plateTiers\") then refresh() end\n\tif key == \"trainers\" and modal.isOpen() then pcall(updateCollected) end" },
})

return table.concat(log, "\n")
