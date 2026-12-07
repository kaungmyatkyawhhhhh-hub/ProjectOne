-- WINTER LEGEND track + CANES LIFTED board (8 Dec 2026, founder-approved Grinder plan v2).
-- Run in the GYM ARC Studio (Edit) with execute_luau, in one short lock hold, AFTER the founder's publish is out.
-- Every edit asserts its anchor is found exactly once, so a changed script stops the patch instead of breaking it.
local SES = game:GetService("ScriptEditorService")
local RS = game.ReplicatedStorage
local cfg = RS.Shared.Config
local S = game.ServerScriptService.Server
local SP = game.StarterPlayer.StarterPlayerScripts
local out = {}
local function patch(m, list)
	local src = m.Source
	for _, p in ipairs(list) do
		local a, b = p[1], p[2]
		local s, e = string.find(src, a, 1, true)
		assert(s, m.Name .. ": not found: " .. a:sub(1, 90))
		assert(not string.find(src, a, e + 1, true), m.Name .. ": twice: " .. a:sub(1, 90))
		src = string.sub(src, 1, s - 1) .. b .. string.sub(src, e + 1)
	end
	SES:UpdateSourceAsync(m, function() return src end)
	table.insert(out, m.Name .. " ok")
end

-- 1. Config.Advent: the Legend track numbers
patch(cfg.Advent, {
	{ "Advent.ShopById = {}\n",
	  "-- (8 Dec, WINTER LEGEND track, founder OK: Research/2026-12-07 Grinder top-end cane goals) every Candy Cane EARNED while the\n"
	  .. "-- event is on is saved as data.xmas.lifted (spending never lowers it; Robux packs and refunds never count). At each step\n"
	  .. "-- the WINTER LEGEND aura (Config/Auras) is earned / grows a stage, and +Exp EXP is added FOREVER (BoostService\n"
	  .. "-- \"WinterLegend\", worn or not). Stage 3 = the badge BadgeId. The CANES LIFTED board (Config/Leaderboards) ranks it; its\n"
	  .. "-- top TopN when the event ends get TopBadgeId. Badge ids: 0 = not made yet (the owner makes both in Creator Hub).\n"
	  .. "Advent.Legend = { Steps = { 5000, 10000, 20000 }, Exp = 0.01, Aura = \"WinterLegend\", BadgeId = 0, TopBadgeId = 0, TopN = 100 }\n"
	  .. "Advent.ShopById = {}\n" },
})

-- 2. Config.Auras: the Winter Legend aura (earned, never bought), its tier and its grown looks
patch(cfg.Auras, {
	{ "	-- (7 Dec, payer-conversion) a LIMITED aura",
	  "	-- (8 Dec, WINTER LEGEND track) earned by LIFTING Candy Canes (data.xmas.lifted 5k / 10k / 20k, Config/Advent.Legend), never\n"
	  .. "	-- bought. It GROWS: AuraService wears \"winter_legend_<stage>\" (player attribute WinterLegend; Shared/VFX/AuraVFX). Its +1%\n"
	  .. "	-- EXP a stage is AdventService's permanent boost, not a worn perk. Kept forever.\n"
	  .. "	{ id = \"WinterLegend\", vfx = \"winter_legend_1\", name = \"Winter Legend\", rarity = \"Legendary\", style = \"frost\", colors = { c(\"#BFEFFF\"), c(\"#FFD36B\") },\n"
	  .. "		unlock = { type = \"xmas\" }, how = \"WINTER LIFTS: lift 5,000 Candy Canes\", short = \"Christmas\", Icon = \"rbxassetid://74261206142711\" },\n"
	  .. "	-- (7 Dec, payer-conversion) a LIMITED aura" },
	{ "NorthStar = 4, CandyCaneAura = 3,", "NorthStar = 4, CandyCaneAura = 3, WinterLegend = 4," },
	{ "-- the effect name an aura wears (its own look, else its vfx preset)\n",
	  "-- (8 Dec) the Winter Legend's grown stages are the same aura (its tier, its name)\n"
	  .. "Auras.ByLook.winter_legend_2 = Auras.ById.WinterLegend\n"
	  .. "Auras.ByLook.winter_legend_3 = Auras.ById.WinterLegend\n"
	  .. "-- the effect name an aura wears (its own look, else its vfx preset)\n" },
})

-- 3. AuraVFX: three stages, each its own preset; a preset may set its own richness level
patch(RS.Shared.VFX.AuraVFX, {
	{ "	north_star = { set = \"frost\",     main = C(124,203,255), hot = C(255,233,153), noFlare = true, noRibbons = true },\n",
	  "	north_star = { set = \"frost\",     main = C(124,203,255), hot = C(255,233,153), noFlare = true, noRibbons = true },\n"
	  .. "	-- (8 Dec) WINTER LEGEND: one aura that GROWS with the canes lifted (AuraService wears winter_legend_<1-3>). 1 = a soft\n"
	  .. "	-- frost ring; 2 = a snow swirl + ice sparks; 3 = a gold-ice storm (gold ribbons through the ice, ice crystals orbit)\n"
	  .. "	winter_legend_1 = { set = \"frost\", main = C(170,225,255), hot = C(240,250,255), level = 1, noRibbons = true },\n"
	  .. "	winter_legend_2 = { set = \"frost\", main = C(130,205,255), hot = C(255,255,255), level = 2,\n"
	  .. "		ribbons = { C(200,240,255), C(255,255,255), C(140,210,255) }, sparks = { C(255,255,255), C(170,230,255) } },\n"
	  .. "	winter_legend_3 = { set = \"frost\", main = C(150,215,255), hot = C(255,215,110), level = 3,\n"
	  .. "		ribbons = { C(255,205,90), C(190,235,255), C(255,240,190) }, sparks = { C(255,220,120), C(220,245,255) },\n"
	  .. "		charms = { \"IceCrystal\", \"IceCrystal\", \"IceCrystal\" }, charmSize = { 0.7, 0.55, 0.62 } },\n" },
	{ "local level = (opts and opts.level) or levelOf(aura)",
	  "local level = (opts and opts.level) or P.level or levelOf(aura) -- (8 Dec: a preset's own level, the Winter Legend stages)" },
})

-- 4. AuraService: the Legend aura wears its stage's look
patch(S.AuraService, {
	{ "	local preset = worn and Auras.LookOf(Auras.ById[worn]) or nil -- (4 Nov: a hard aura's own look, Config/Auras `look`)\n",
	  "	local preset = worn and Auras.LookOf(Auras.ById[worn]) or nil -- (4 Nov: a hard aura's own look, Config/Auras `look`)\n"
	  .. "	-- (8 Dec, WINTER LEGEND) it grows with the canes lifted: stage 1-3 (player attribute WinterLegend, AdventService)\n"
	  .. "	if worn == \"WinterLegend\" then preset = \"winter_legend_\" .. math.clamp(tonumber(player:GetAttribute(\"WinterLegend\")) or 1, 1, 3) end\n" },
})

-- 5. AdventService: count lifted canes, backfill old saves, apply the stage (aura, boost, badge, popup)
patch(S.AdventService, {
	{ "	x.repsToCane = tonumber(x.repsToCane) or 0\n	return x\nend\n",
	  "	x.repsToCane = tonumber(x.repsToCane) or 0\n"
	  .. "	-- (8 Dec, WINTER LEGEND) a save from before the canes-lifted count: the canes it has + the shop items it paid for (the\n"
	  .. "	-- Frost Presents opened before 9 Dec aren't known, so it can only be a little low, never high)\n"
	  .. "	if x.lifted == nil then\n"
	  .. "		local n = x.canes\n"
	  .. "		local migrated = type(x.migr) == \"table\" and x.migr.bossScarf\n"
	  .. "		for id, on in pairs(x.unlocks) do\n"
	  .. "			local item = on == true and Advent.ShopById[id]\n"
	  .. "			if item and not (id == \"FrostScarf\" and migrated) then n += item.price end\n"
	  .. "		end\n"
	  .. "		if x.unlocks.BlizzardBoss == true and not Advent.ShopById.BlizzardBoss then n += 400 end -- (the old step 1 title)\n"
	  .. "		x.lifted = math.floor(n)\n"
	  .. "	end\n"
	  .. "	return x\nend\n" },
	{ "-- Candy Canes in (any source); returns the new total\n",
	  "-- (8 Dec, WINTER LEGEND track) the stage from the canes lifted: the aura (earned / grows), +Exp EXP forever, the badge at\n"
	  .. "-- stage 3, and the client's popup when a stage is reached in play. Cheap when nothing changed (once per cane).\n"
	  .. "local legendAt = {} -- [player] = the stage applied this session\n"
	  .. "local function legend(player: Player, x, quiet: boolean?)\n"
	  .. "	local L = Advent.Legend\n"
	  .. "	if not L then return end\n"
	  .. "	local lifted = tonumber(x.lifted) or 0\n"
	  .. "	if player:GetAttribute(\"CanesLifted\") ~= lifted then player:SetAttribute(\"CanesLifted\", lifted) end\n"
	  .. "	local stage = 0\n"
	  .. "	for i, need in ipairs(L.Steps) do if lifted >= need then stage = i end end\n"
	  .. "	if legendAt[player] == stage then return end\n"
	  .. "	local first = legendAt[player] == nil\n"
	  .. "	legendAt[player] = stage\n"
	  .. "	player:SetAttribute(\"WinterLegend\", stage)\n"
	  .. "	pcall(function()\n"
	  .. "		require(script.Parent.BoostService).SetPlayer(player, \"WinterLegend\", if stage > 0 then { gains = 1 + L.Exp * stage } else nil)\n"
	  .. "	end)\n"
	  .. "	if stage == 0 then return end\n"
	  .. "	local new = x.unlocks[L.Aura] ~= true\n"
	  .. "	if new then\n"
	  .. "		x.unlocks[L.Aura] = true\n"
	  .. "		save(player, x)\n"
	  .. "	end\n"
	  .. "	pcall(function()\n"
	  .. "		local AuraService = require(script.Parent.AuraService)\n"
	  .. "		AuraService.CheckEarned(player) -- (also re-sends the worn look: the aura grows on the spot)\n"
	  .. "		local d = PlayerData.Get(player)\n"
	  .. "		-- earned, not bought: put on only when no aura is worn (never swaps out an aura someone chose)\n"
	  .. "		if new and d and not (type(d.auras) == \"table\" and d.auras.equipped) then AuraService.Equip(player, L.Aura) end\n"
	  .. "	end)\n"
	  .. "	if stage >= #L.Steps and (L.BadgeId or 0) ~= 0 then\n"
	  .. "		task.spawn(pcall, function() game:GetService(\"BadgeService\"):AwardBadge(player.UserId, L.BadgeId) end)\n"
	  .. "	end\n"
	  .. "	if not first and not quiet then\n"
	  .. "		if remote then remote:FireClient(player, \"Legend\", { stage = stage, lifted = lifted }) end\n"
	  .. "		analytics(player, \"Xmas_Legend_\" .. stage)\n"
	  .. "	end\n"
	  .. "end\n\n"
	  .. "-- Candy Canes in (any source); returns the new total\n" },
	{ "	x.canes = math.floor(x.canes + amount + 0.5)\n	save(player, x)\n",
	  "	x.canes = math.floor(x.canes + amount + 0.5)\n"
	  .. "	-- (8 Dec, WINTER LEGEND) every cane EARNED while the event is on counts (packs, refunds, calendar refunds never)\n"
	  .. "	local liftedNow = not CANE_MULT_SKIP[source or \"\"] and Advent.Active(player)\n"
	  .. "	if liftedNow then x.lifted = math.floor(x.lifted + amount + 0.5) end\n"
	  .. "	save(player, x)\n" },
	{ "	if remote then remote:FireClient(player, \"Canes\", { amount = math.floor(amount + 0.5), total = x.canes, source = source }) end\n	return x.canes\n",
	  "	if remote then remote:FireClient(player, \"Canes\", { amount = math.floor(amount + 0.5), total = x.canes, source = source }) end\n"
	  .. "	if liftedNow then legend(player, x) end\n"
	  .. "	return x.canes\n" },
	{ "	Players.PlayerAdded:Connect(function(p) task.spawn(bossScarf, p) end)\n",
	  "	Players.PlayerAdded:Connect(function(p) task.spawn(bossScarf, p) end)\n"
	  .. "	-- (8 Dec, WINTER LEGEND) on join: the stage from the save (its boost is forever, event on or not), quietly.\n"
	  .. "	-- Studio only, temporary FreshPlayer data only: Workspace TestLifted = n sets the canes lifted (also live).\n"
	  .. "	local function legendJoin(player: Player)\n"
	  .. "		if not PlayerData.WaitFor(player) then return end\n"
	  .. "		local data = PlayerData.Get(player)\n"
	  .. "		if not data then return end\n"
	  .. "		local x = xmasOf(data)\n"
	  .. "		local test = tonumber(workspace:GetAttribute(\"TestLifted\"))\n"
	  .. "		if test and game:GetService(\"RunService\"):IsStudio() and not PlayerData.IsPersistent(player) then x.lifted = math.floor(test) end\n"
	  .. "		save(player, x)\n"
	  .. "		legend(player, x, true)\n"
	  .. "	end\n"
	  .. "	Players.PlayerAdded:Connect(function(p) task.spawn(legendJoin, p) end)\n"
	  .. "	for _, p in ipairs(Players:GetPlayers()) do task.spawn(legendJoin, p) end\n"
	  .. "	Players.PlayerRemoving:Connect(function(p) legendAt[p] = nil end)\n"
	  .. "	if game:GetService(\"RunService\"):IsStudio() then\n"
	  .. "		workspace:GetAttributeChangedSignal(\"TestLifted\"):Connect(function()\n"
	  .. "			local n = tonumber(workspace:GetAttribute(\"TestLifted\"))\n"
	  .. "			for _, p in ipairs(Players:GetPlayers()) do\n"
	  .. "				local data = PlayerData.Get(p)\n"
	  .. "				if n and data and not PlayerData.IsPersistent(p) then\n"
	  .. "					local x = xmasOf(data)\n"
	  .. "					x.lifted = math.floor(n)\n"
	  .. "					save(p, x)\n"
	  .. "					legend(p, x)\n"
	  .. "				end\n"
	  .. "			end\n"
	  .. "		end)\n"
	  .. "	end\n" },
})

-- 6. Leaderboards: the CANES LIFTED board (top 100 read = the badge cut) and the end-of-event badge
patch(cfg.Leaderboards, {
	{ "	{ id = \"FastestRun\", title = \"Fastest run\", sub = \"This week\", weekly = true },\n",
	  "	{ id = \"FastestRun\", title = \"Fastest run\", sub = \"This week\", weekly = true },\n"
	  .. "	-- (8 Dec, WINTER LEGEND track) CANES LIFTED this Christmas (data.xmas.lifted: earned, never lowered by spending). Its\n"
	  .. "	-- panel stands in the Winter Yard (Gym.StarterGym.Xmas: only there while the event is on). The top FetchCount (100) when\n"
	  .. "	-- the event ends get the badge Config/Advent.Legend.TopBadgeId (LeaderboardService).\n"
	  .. "	{ id = \"CanesLifted\", title = \"Canes lifted\", sub = \"Winter 2026\" },\n" },
	{ "	elseif boardId == \"FastestRun\" then\n		local HallOfFame = require(script.Parent.HallOfFame)\n",
	  "	elseif boardId == \"CanesLifted\" then\n"
	  .. "		return commas(value) .. \" canes\"\n"
	  .. "	elseif boardId == \"FastestRun\" then\n		local HallOfFame = require(script.Parent.HallOfFame)\n" },
})
patch(S.LeaderboardService, {
	{ "	elseif boardId == \"FastestRun\" then\n		-- (3 Nov, prompt 101)",
	  "	elseif boardId == \"CanesLifted\" then\n"
	  .. "		-- (8 Dec, WINTER LEGEND) the Candy Canes earned this Christmas (AdventService: data.xmas.lifted)\n"
	  .. "		local x = type(data.xmas) == \"table\" and data.xmas\n"
	  .. "		return x and math.floor(tonumber(x.lifted) or 0) or 0\n"
	  .. "	elseif boardId == \"FastestRun\" then\n		-- (3 Nov, prompt 101)" },
	{ "ArmWins = 112, Alters = 5, Level = 305, FastestRun = 9996000 }",
	  "ArmWins = 112, Alters = 5, Level = 305, FastestRun = 9996000, CanesLifted = 21400 }" },
	{ "	last = boards\n	publish(day, boards)\n",
	  "	last = boards\n	publish(day, boards)\n"
	  .. "	if not testing then pcall(topBadge, boards) end\n" },
	{ "local last = nil -- the last published boards (kept when a read fails)\n",
	  "-- (8 Dec, WINTER LEGEND) when the event is over (Advent.EndsAt, the end of 6 Jan UTC): everyone in the CANES LIFTED top\n"
	  .. "-- TopN who is in a server gets the badge \"Top 100 · Winter 2026\" (a player who joins later gets it on the next refresh)\n"
	  .. "local badged = {} -- [userId] = true (asked this server)\n"
	  .. "local function topBadge(boards)\n"
	  .. "	local Advent = require(Config.Advent)\n"
	  .. "	local L = Advent.Legend\n"
	  .. "	if not L or (L.TopBadgeId or 0) == 0 or Advent.Now() < Advent.EndsAt then return end\n"
	  .. "	local list = boards.CanesLifted\n"
	  .. "	if type(list) ~= \"table\" then return end\n"
	  .. "	for rank, entry in ipairs(list) do\n"
	  .. "		if rank > (L.TopN or 100) then break end\n"
	  .. "		local p = Players:GetPlayerByUserId(entry.u)\n"
	  .. "		if p and not badged[entry.u] then\n"
	  .. "			badged[entry.u] = true\n"
	  .. "			task.spawn(pcall, function() game:GetService(\"BadgeService\"):AwardBadge(entry.u, L.TopBadgeId) end)\n"
	  .. "		end\n"
	  .. "	end\n"
	  .. "end\n"
	  .. "local last = nil -- the last published boards (kept when a read fails)\n" },
})

return table.concat(out, "\n")
