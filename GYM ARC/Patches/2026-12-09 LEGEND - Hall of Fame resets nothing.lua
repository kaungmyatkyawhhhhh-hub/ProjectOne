-- GYM ARC patch, 9 Dec 2026: LEGEND (Hall of Fame takes nothing away). Vault: "2026-12-09 After Hall of Fame - why it's
-- tiring and the fix" (Option A, founder approved). Run in execute_luau (Edit) of the GYM ARC place while holding the lock.
-- Every step asserts its old text (found exactly once), so it fails loudly instead of double-patching. The scripts it
-- changes are copied first to ServerStorage.Legend_Before9Dec (revert = copy them back).
local SES = game:GetService("ScriptEditorService")
local SS = game:GetService("ServerStorage")
local C = game.ReplicatedStorage.Shared.Config
local SV = game.ServerScriptService.Server
local SPS = game.StarterPlayer.StarterPlayerScripts

local edits = {} -- [script] = new source (all checked before anything is written)
local function patch(scr, list)
	local src = edits[scr] or scr.Source
	for _, p in ipairs(list) do
		local a, b = src:find(p[1], 1, true)
		assert(a, scr.Name .. " not found: " .. p[1]:sub(1, 80))
		assert(not src:find(p[1], b + 1, true), scr.Name .. " twice: " .. p[1]:sub(1, 80))
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
	end
	edits[scr] = src
end

------------------------------------------------------------------------
-- 1) Config/HallOfFame: LEGEND mode, the new star table, star sources, entry rules
------------------------------------------------------------------------
patch(C.HallOfFame, {
	{ [[HallOfFame.RunSpeedText = "Run 2 is about 2x faster"]], [[HallOfFame.RunSpeedText = "Nothing resets: you keep your body, weights and plates"]] },
	{ [[function HallOfFame.Perks(stars: number)]], [[function HallOfFame.PerksV1(stars: number) -- (the reset-era table: old saves' floor, the cheat check)]] },
	{ [[need += HallOfFame.MinRepsLaterRun * 2 / (1 + HallOfFame.Perks(run - 1).exp)]], [[need += HallOfFame.MinRepsLaterRun * 2 / (1 + HallOfFame.PerksV1(run - 1).exp)]] },
	{ [[-- (prompt 95) the PEAK height of a save that entered the Hall (inches; 0 = never entered): the height at its best run]], [[------------------------------------------------------------------------
-- (9 Dec 2026, owner: "i get tired of training after i hall of fame"; founder approved vault note "2026-12-09 After Hall
-- of Fame - why it's tiring and the fix", Option A) LEGEND: entering the Hall of Fame takes NOTHING away (body, height,
-- muscles, weights, plates, alters, Run Cards stay). Stars come from progress: the entry star, then one per plate tier
-- you LIFT (a plate step lifted on any machine: real strength, coins alone can't buy it) and one at Alter 20 and 25
-- (StarSources). Saves that reset before this keep their stars and their old, bigger EXP / coin bonus as a floor
-- (fame.expFloor / coinsFloor) and get their peak body back once (PlayerData.MakeLegend).
------------------------------------------------------------------------
HallOfFame.Legend = true
HallOfFame.StarExpFirst = 1.0  -- star 1 = x2 EXP
HallOfFame.StarExpPer = 0.10   -- every star after it +10% (star 9 = x2.8)
HallOfFame.StarAlters = { 20, 25 }
function HallOfFame.Perks(stars: number)
	stars = math.max(0, math.floor(stars or 0))
	if not HallOfFame.Legend then return HallOfFame.PerksV1(stars) end
	if stars == 0 then return { exp = 0, coins = 0, startSpurts = 0, text = "" } end
	local scale = math.clamp(tonumber(LiveSwitches.Get("HallOfFame_EXPScale", 1)) or 1, 0.25, 3)
	local exp = (HallOfFame.StarExpFirst + HallOfFame.StarExpPer * (stars - 1)) * scale
	local coins = if stars >= 5 then 0.20 elseif stars >= 3 then 0.10 else 0
	local mult = math.floor((1 + exp) * 100 + 0.5) / 100
	local text = "x" .. tostring(mult) .. " EXP" .. (if coins > 0 then " · +" .. math.floor(coins * 100 + 0.5) .. "% coins" else "")
	return { exp = exp, coins = coins, startSpurts = 0, text = text }
end
-- a save's real star bonus: the new table, never under what an older reset star gave it
function HallOfFame.ExpOf(data): number
	local fame = type(data) == "table" and type(data.fame) == "table" and data.fame or {}
	return math.max(HallOfFame.Perks(HallOfFame.StarsOf(data)).exp, tonumber(fame.expFloor) or 0)
end
function HallOfFame.CoinsOf(data): number
	local fame = type(data) == "table" and type(data.fame) == "table" and data.fame or {}
	return math.max(HallOfFame.Perks(HallOfFame.StarsOf(data)).coins, tonumber(fame.coinsFloor) or 0)
end
-- the heaviest plate tier this save has LIFTED (a plate step as a machine's best), 0 = none
local machineById = nil
function HallOfFame.LiftedPlateTier(data): number
	local Machines = require(script.Parent.Machines)
	if not machineById then
		machineById = {}
		for _, m in ipairs(Machines.List) do machineById[m.id] = m end
	end
	local best = 0
	local machines = type(data) == "table" and type(data.machines) == "table" and data.machines or {}
	for id, p in pairs(machines) do
		local m = machineById[id]
		local tier = m and type(p) == "table" and m.tiers[tonumber(p.best) or 0]
		if tier and tier.plateTier and tier.plateTier > best then best = tier.plateTier end
	end
	return best
end
-- every progress star a legend can earn, in order: { id, kind, n, done, text (what to do), short }
function HallOfFame.StarSources(data)
	local list = {}
	local PlateTiers = require(script.Parent.PlateTiers)
	local lifted = HallOfFame.LiftedPlateTier(data)
	for k, tier in ipairs(PlateTiers.List) do
		table.insert(list, { id = "plate" .. k, kind = "plate", n = k, done = lifted >= k, text = "Lift a " .. tier.name .. " plate", short = tier.name .. " plate" })
	end
	local highest = type(data) == "table" and type(data.alter) == "table" and tonumber(data.alter.highest) or 0
	for _, a in ipairs(HallOfFame.StarAlters) do
		table.insert(list, { id = "alter" .. a, kind = "alter", n = a, done = highest >= a, text = "Reach Alter " .. a, short = "Alter " .. a })
	end
	return list
end
function HallOfFame.ProgressStars(data): number
	local n = 0
	for _, s in ipairs(HallOfFame.StarSources(data)) do if s.done then n += 1 end end
	return n
end
-- the stars a legend's save should hold now (not a legend: its stars as they are)
function HallOfFame.TargetStars(data): number
	local fame = type(data) == "table" and type(data.fame) == "table" and data.fame or nil
	if not fame or not fame.legend then return HallOfFame.StarsOf(data) end
	return math.max(HallOfFame.StarsOf(data), (tonumber(fame.baseStars) or 1) + HallOfFame.ProgressStars(data))
end
-- what gives the next star: the next plate tier and the next star alter (max = how many)
function HallOfFame.NextSources(data, max: number?)
	local out, plate, alter = {}, nil, nil
	for _, s in ipairs(HallOfFame.StarSources(data)) do
		if not s.done then
			if s.kind == "plate" and not plate then plate = s end
			if s.kind == "alter" and not alter then alter = s end
		end
	end
	if plate then table.insert(out, plate) end
	if alter then table.insert(out, alter) end
	while max and #out > max do table.remove(out) end
	return out
end

-- (prompt 95) the PEAK height of a save that entered the Hall (inches; 0 = never entered): the height at its best run]] },
	-- CanEnter: Alter 15, no extra goal, once (a legend doesn't enter again)
	{ [[if alter < HallOfFame.RequiredAlter then return false end]], [[if alter < HallOfFame.RequiredAlter then return false end
	if HallOfFame.Legend then return HallOfFame.StarsOf(data) == 0 end -- (9 Dec, LEGEND: no Hall of Fame goal; you enter once)]] },
	{ [[return HallOfFame.IsOpen() and alter >= HallOfFame.RequiredAlter and not HallOfFame.CanEnter(data)]], [[return not HallOfFame.Legend and HallOfFame.IsOpen() and alter >= HallOfFame.RequiredAlter and not HallOfFame.CanEnter(data)]] },
	{ [[return 1 + (if highestOf(data) >= HallOfFame.BonusAlter then HallOfFame.BonusStars else 0)]], [[if HallOfFame.Legend then return 1 + HallOfFame.ProgressStars(data) end -- (9 Dec: the entry star + what you've already done)
	return 1 + (if highestOf(data) >= HallOfFame.BonusAlter then HallOfFame.BonusStars else 0)]] },
	{ [[return 1 + (if highestOf(data) >= HallOfFame.BonusAlter then HallOfFame.BonusCards else 0)]], [[if HallOfFame.Legend then return 0 end -- (9 Dec: nothing resets, so no Legacy cards to keep)
	return 1 + (if highestOf(data) >= HallOfFame.BonusAlter then HallOfFame.BonusCards else 0)]] },
	{ [[HallOfFame.TrackLength = 15]], [[HallOfFame.TrackLength = 30 -- (9 Dec, LEGEND: old saves keep their stars and add progress stars)]] },
	{ [[table.insert(rewards, HallOfFame.TrackLegacy)]], [[if not HallOfFame.Legend then table.insert(rewards, HallOfFame.TrackLegacy) end]] },
})

------------------------------------------------------------------------
-- 2) Gains: the star EXP never under an old reset star's bonus
------------------------------------------------------------------------
patch(C.Gains, {
	{ [[alterBonus *= 1 + HallOfFame.Perks(HallOfFame.StarsOf(data)).exp]], [[alterBonus *= 1 + HallOfFame.ExpOf(data) -- (9 Dec, LEGEND: never under an old reset star's bonus)]] },
})

------------------------------------------------------------------------
-- 3) Machines: a plate step you lifted on a machine never locks again (an alter's 25% keep took plates away)
------------------------------------------------------------------------
patch(C.Machines, {
	{ [[if mainLevel >= tier.unlockLevel then usable = index end]], [[if mainLevel >= tier.unlockLevel then usable = index
		-- (9 Dec, LEGEND) a plate step lifted on this machine (progress.best) stays usable after an alter
		elseif tier.plateTier and type(progress) == "table" and index <= (tonumber(progress.best) or 0) then usable = index end]] },
})

------------------------------------------------------------------------
-- 4) PlayerData: entering resets nothing; old reset saves become legends (body back once); stars rise with progress
------------------------------------------------------------------------
patch(SV.PlayerData, {
	{ [[function PlayerData.EnterHallOfFame(player): number?]], [[function PlayerData.EnterHallOfFameV1(player): number? -- (the reset version, before 9 Dec)]] },
	{ [[-- (owner's console, 28 Oct) set the Hall of Fame stars (0 = none); nothing else changes]], [[------------------------------------------------------------------------
-- (9 Dec 2026) LEGEND (vault "2026-12-09 After Hall of Fame - why it's tiring and the fix"): the Hall of Fame takes
-- nothing away. Config/HallOfFame.Legend switches it.
------------------------------------------------------------------------
-- the statue's body: the current one, never smaller than the peak kept before (an alter keeps 25% of the muscles)
local function peakOf(data, old)
	local levels = {}
	local oldLevels = type(old) == "table" and type(old.muscles) == "table" and old.muscles or {}
	for id, entry in pairs(data.muscles) do levels[id] = math.max(tonumber(entry.level) or 0, tonumber(oldLevels[id]) or 0) end
	local state = require(Config.Alters).State(data)
	local highest = math.max(tonumber(state.highest) or 0, type(old) == "table" and tonumber(old.alter) or 0)
	return { spurts = math.max(data.growthSpurts or 0, type(old) == "table" and tonumber(old.spurts) or 0), alter = highest,
		equipped = state.equipped or highest, muscles = levels }
end

-- ENTER: the entry star + a star for every progress source already done. Nothing resets. Returns the stars.
function PlayerData.EnterHallOfFame(player): number?
	local data = PlayerData.Get(player)
	if not data then return nil end
	local HallOfFame = require(Config.HallOfFame)
	if not HallOfFame.Legend then return PlayerData.EnterHallOfFameV1(player) end
	if not HallOfFame.CanEnter(data) then return nil end
	updateBest(data)
	PlayerData.NoteBestLevel(data)
	if PlayerData.IsPersistent(player) and not save(player, false) then return nil end
	if not PlayerData.Get(player) then return nil end -- (left while saving)
	local fame = if type(data.fame) == "table" then table.clone(data.fame) else {}
	fame.legend = true
	fame.baseStars = HallOfFame.StarsOf(data) + 1
	fame.peak = peakOf(data, fame.peak)
	fame.peakInches = math.max(tonumber(fame.peakInches) or 0, GrowthSpurts.PlayerHeight(data))
	fame.peakLevel = (tonumber(data.stats.levelBase) or 0) + Muscles.AverageLevel(data.muscles)
	fame.runs = (tonumber(fame.runs) or 0) + 1
	fame.enteredAt = os.time()
	fame.firstAt = fame.firstAt or fame.enteredAt
	fame.starAt = fame.enteredAt
	data.fame = fame
	fame.stars = HallOfFame.TargetStars(data)
	if fame.stars >= 3 and not fame.star3At then fame.star3At = fame.enteredAt end
	replicate(player, { "fame" }, data.fame)
	task.spawn(function()
		if PlayerData.IsPersistent(player) then save(player, false) end
	end)
	return fame.stars
end

-- (founder, 9 Dec: "give them back the higher of now vs peak on load, once ... Never lower anything") a save that entered
-- the Hall before LEGEND: its stars stay (their old EXP / coin bonus is a floor) and its body comes back to the best of now,
-- the last entry's peak (fame.peak) and the best physique ever (alter.best). No peak data at all: Alter 15 + the last
-- Growth Spurt + every muscle at the Alter 15 goal level (the closest fair grant). -> { how, raised, stars, before } or nil
function PlayerData.MakeLegend(player)
	local data = PlayerData.Get(player)
	if not data then return nil end
	local HallOfFame = require(Config.HallOfFame)
	local Alters = require(Config.Alters)
	local stars = HallOfFame.StarsOf(data)
	if not HallOfFame.Legend or stars <= 0 or type(data.fame) ~= "table" or data.fame.legend then return nil end
	local fame = table.clone(data.fame)
	local old = HallOfFame.PerksV1(stars)
	fame.legend = true
	fame.baseStars = stars
	fame.expFloor = old.exp
	fame.coinsFloor = old.coins
	local state = Alters.State(data)
	local sources = {}
	if type(fame.peak) == "table" then table.insert(sources, fame.peak) end
	if type(state.best) == "table" then table.insert(sources, state.best) end
	local how = if #sources > 0 then "peak" else "floor"
	local levels, spurts, alter = {}, data.growthSpurts or 0, tonumber(state.highest) or 0
	for id, entry in pairs(data.muscles) do levels[id] = tonumber(entry.level) or 0 end
	for _, src in ipairs(sources) do
		spurts = math.max(spurts, tonumber(src.spurts) or 0)
		alter = math.max(alter, tonumber(src.alter) or 0)
		if type(src.muscles) == "table" then
			for id, level in pairs(src.muscles) do
				if levels[id] ~= nil then levels[id] = math.max(levels[id], tonumber(level) or 0) end
			end
		end
	end
	if how == "floor" then
		spurts = math.max(spurts, #GrowthSpurts.Stages)
		alter = math.max(alter, HallOfFame.RequiredAlter)
		local floor = Alters.Goals[HallOfFame.RequiredAlter] or 880
		for id in pairs(levels) do levels[id] = math.max(levels[id], floor) end
	end
	-- only ever raise
	local before = { spurts = data.growthSpurts or 0, alter = tonumber(state.highest) or 0, avg = Muscles.AverageLevel(data.muscles) }
	local muscles = {}
	for id, entry in pairs(data.muscles) do
		muscles[id] = if levels[id] > (tonumber(entry.level) or 0) then { level = levels[id], xp = 0 } else entry
	end
	data.muscles = muscles
	-- LVL / lifetime EXP (stats.levelBase + the muscles) stays the same: the reset had banked these muscles into levelBase
	local after = Muscles.AverageLevel(data.muscles)
	data.stats.levelBase = math.max(0, (tonumber(data.stats.levelBase) or 0) - math.max(0, after - before.avg))
	data.growthSpurts = math.max(before.spurts, spurts)
	if alter > before.alter then
		local bought = table.clone(type(state.bought) == "table" and state.bought or {})
		for n = 1, alter do bought[tostring(n)] = true end
		local equipped = if (tonumber(state.equipped) or 0) > 0 then state.equipped else alter -- (a reset save wore nothing: its top alter)
		data.alter = alterWith(data, { highest = alter, equipped = equipped, bought = bought, goalsV = Alters.GoalsVersion })
	end
	fame.peak = peakOf(data, fame.peak)
	fame.restored = { at = os.time(), how = how, spurts = data.growthSpurts, alter = math.max(alter, before.alter), avgBefore = before.avg, avgAfter = after }
	data.fame = fame
	fame.stars = HallOfFame.TargetStars(data)
	if fame.stars > stars then fame.starAt = os.time() end
	replicate(player, { "muscles" }, data.muscles)
	replicate(player, { "stats", "levelBase" }, data.stats.levelBase)
	replicate(player, { "growthSpurts" }, data.growthSpurts)
	replicate(player, { "alter" }, data.alter)
	replicate(player, { "fame" }, data.fame)
	task.spawn(function()
		if PlayerData.IsPersistent(player) then save(player, false) end
	end)
	return { how = how, raised = after > before.avg or data.growthSpurts > before.spurts or alter > before.alter, stars = fame.stars, before = stars }
end

-- a legend's stars up to Config/HallOfFame.TargetStars (a plate tier lifted, Alter 20 / 25). -> new, old (nil = no change)
function PlayerData.RaiseStars(player): (number?, number?)
	local data = PlayerData.Get(player)
	if not data or type(data.fame) ~= "table" or not data.fame.legend then return nil, nil end
	local HallOfFame = require(Config.HallOfFame)
	local old = HallOfFame.StarsOf(data)
	local target = HallOfFame.TargetStars(data)
	if target <= old then return nil, nil end
	local fame = table.clone(data.fame)
	fame.stars = target
	fame.starAt = os.time()
	if target >= 3 and not fame.star3At then fame.star3At = fame.starAt end
	fame.peak = peakOf(data, fame.peak)
	fame.peakInches = math.max(tonumber(fame.peakInches) or 0, GrowthSpurts.PlayerHeight(data))
	data.fame = fame
	replicate(player, { "fame" }, data.fame)
	return target, old
end

-- (owner's console, 28 Oct) set the Hall of Fame stars (0 = none); nothing else changes]] },
})

------------------------------------------------------------------------
-- 5) HallOfFameService: coins floor, board time, no NewLife, the LEGEND check (join + every 5 s)
------------------------------------------------------------------------
patch(SV.HallOfFameService, {
	{ [[BoostService.SetPlayer(player, "HallOfFame", if perks.coins > 0 then { coins = 1 + perks.coins } else nil)]],
	  [[local coins = if HallOfFame.Legend then HallOfFame.CoinsOf(data) else perks.coins -- (9 Dec: never under an old star's coins)
	BoostService.SetPlayer(player, "HallOfFame", if coins > 0 then { coins = 1 + coins } else nil)]] },
	{ [[local at = tonumber(fame.enteredAt) or tonumber(fame.firstAt) or os.time()]], [[local at = tonumber(fame.starAt) or tonumber(fame.enteredAt) or tonumber(fame.firstAt) or os.time() -- (9 Dec: when the stars were reached)]] },
	{ [[pcall(function() require(script.Parent.RunCardService).NewLife(player, legacyCard, keepCount) end)]],
	  [[if not HallOfFame.Legend then pcall(function() require(script.Parent.RunCardService).NewLife(player, legacyCard, keepCount) end) end -- (9 Dec, LEGEND: Run Cards stay)]] },
	{ [[else "Reach Alter " .. HallOfFame.RequiredAlter .. " first." })]],
	  [[elseif data and HallOfFame.StarsOf(data) > 0 then "You're a LEGEND already: your next star is on the Star Track."
			else "Reach Alter " .. HallOfFame.RequiredAlter .. " first." })]] },
	{ [[function HallOfFameService.Start()]], [[-- (9 Dec, LEGEND) once per save: an old reset save becomes a legend (stars + bonus kept, peak body back); then every
-- check: a plate tier lifted / Alter 20 / Alter 25 raises the stars (Config/HallOfFame.StarSources), with a reward card
local function recheck(player)
	if not HallOfFame.Legend or inCeremony[player] or not remote then return end
	if not PlayerData.Get(player) then return end
	local back = PlayerData.MakeLegend(player)
	if back then
		Analytics.Event(player, "Legend_Restored_" .. back.how, back.before)
		remote:FireClient(player, "LegendBack", { how = back.how, raised = back.raised, stars = back.stars })
		pcall(function() require(script.Parent.BodyService).Rebuild(player) end)
	end
	local new, old = PlayerData.RaiseStars(player)
	if not new and not back then return end
	local data = PlayerData.Get(player)
	if not data then return end
	applyStars(player, data)
	if new and old then
		Analytics.Event(player, "StarEarned", new)
		remote:FireClient(player, "Star", { stars = new, from = old, text = HallOfFame.Perks(new).text })
	end
	local stars = HallOfFame.StarsOf(data)
	task.spawn(function()
		local okT, TitleService = pcall(require, script.Parent.TitleService)
		if okT then
			pcall(TitleService.Check, player)
			pcall(TitleService.RefreshTag, player)
		end
		pcall(HallOfFameService.GrantStarGear, player)
		writeStars(player, stars)
	end)
end
HallOfFameService.Recheck = recheck

function HallOfFameService.Start()]] },
	{ [[-- (3 Nov, board bug) every join writes the save's stars]], [[task.delay(1.5, function() if player.Parent then pcall(recheck, player) end end) -- (9 Dec, LEGEND: before the join's board write)
		-- (3 Nov, board bug) every join writes the save's stars]] },
	{ [[PlayerData.Loaded:Connect(ready)]], [[PlayerData.Loaded:Connect(ready)
	-- (9 Dec, LEGEND) stars from progress: every 5 s (a plate lift or an alter shows its star within seconds)
	task.spawn(function()
		while true do
			task.wait(5)
			for _, p in ipairs(Players:GetPlayers()) do
				if PlayerData.Get(p) then pcall(recheck, p) end
			end
		end
	end)]] },
})

------------------------------------------------------------------------
-- 5b) MaxOut: legends gain many more stars now; the star part of MAX OUT power stays the reset era's (max 10 stars)
------------------------------------------------------------------------
patch(C.MaxOut, {
	{ [[return 1 + MaxOut.PowerPerAlter * alter + MaxOut.PowerPerStar * fame]], [[return 1 + MaxOut.PowerPerAlter * alter + MaxOut.PowerPerStar * math.min(fame, 10) -- (9 Dec, LEGEND: progress stars don't inflate MAX OUT)]] },
})

------------------------------------------------------------------------
-- 6) ActionService: no runs to time any more
------------------------------------------------------------------------
patch(SV.ActionService, {
	{ [[if type(fame) ~= "table" or HallOfFame.StarsOf(data) < 1 or n < HallOfFame.RequiredAlter then return end]],
	  [[if HallOfFame.Legend then return end -- (9 Dec, LEGEND: nothing resets, no runs to time)
		if type(fame) ~= "table" or HallOfFame.StarsOf(data) < 1 or n < HallOfFame.RequiredAlter then return end]] },
})

------------------------------------------------------------------------
-- 7) The Hall's FASTEST RUN board shows stars, highest first (same panel, Board = "FastestRun")
------------------------------------------------------------------------
patch(C.Leaderboards, {
	{ [[{ id = "FastestRun", title = "Fastest run", sub = "This week", weekly = true },]],
	  [[{ id = "FastestRun", title = "Most stars", sub = "Hall of Fame" }, -- (9 Dec, LEGEND: no runs; this panel shows stars, highest first)]] },
	{ [[return HallOfFame.RunTimeText(HallOfFame.RunScoreBase - value)]], [[local _ = HallOfFame
		return "★" .. commas(value) -- (9 Dec: stars)]] },
	{ [[if boardId == "Strongest" then return Leaderboards.StorePrefix .. boardId .. "_Exp" end]],
	  [[if boardId == "FastestRun" then return Leaderboards.StorePrefix .. "HofStars" end -- (9 Dec: a fresh store of stars)
	if boardId == "Strongest" then return Leaderboards.StorePrefix .. boardId .. "_Exp" end]] },
})
patch(SV.LeaderboardService, {
	{ [[local wb = type(data.fame) == "table" and data.fame.weekBest]],
	  [[if HallOfFame.Legend then return if HallOfFame.Plausible(data) then HallOfFame.StarsOf(data) else 0 end -- (9 Dec: stars)
		local wb = type(data.fame) == "table" and data.fame.weekBest]] },
	{ [[FastestRun = 9996000]], [[FastestRun = 12]] },
})

------------------------------------------------------------------------
-- 8) HallOfFameClient: no START OVER, no ARE YOU SURE, no Legacy pick; the LEGEND words; the star cards
------------------------------------------------------------------------
patch(SPS.HallOfFameClient, {
	{ [[local overText = line(274, "START OVER", Color3.fromHex("#FF8A7A"))]], [[local overText = line(274, "NEXT STARS", Color3.fromHex("#FFD36B")) -- (9 Dec, LEGEND: was START OVER)]] },
	{ [[Text = "Heavy weights still have to be earned. Weight tiers unlock by muscle level as usual, so you can't lift the heaviest bars on your first day back.",]],
	  [[Text = "Nothing starts over. Keep growing: Alters 16-25 and heavier plates are next.",]] },
	{ [[local nextStar = HallOfFame.StarsOf(d) + gain]], [[local nextStar = if HallOfFame.StarsOf(d) > 0 then HallOfFame.StarsOf(d) else gain -- (9 Dec: a legend sees their stars)]] },
	{ [[intro.Text = if can then "You made it to the top. Become a legend."]], [[intro.Text = if HallOfFame.StarsOf(d) > 0 then "You're a LEGEND. Your next star is on the Star Track."
		elseif can then "You made it to the top. Become a LEGEND. Nothing resets."]] },
	{ [[moreText.Text = (if nextStar == 1 then HallOfFame.RunSpeedText else "Every run is faster than the last")]], [[moreText.Text = "You keep your body, weights and plates"]] },
	{ [[.. (if gain > 1 then " · ALTER 20 BONUS: +1 star, keep " .. HallOfFame.CardsForEntry(d) .. " cards" else "")]], [[.. (if gain > 1 then " · +" .. (gain - 1) .. " stars for what you've done" else "")]] },
	{ [[keepText.Text = "Trainers, coins, skins, passes, all gyms, and your PEAK height on your name and statue."]], [[keepText.Text = "Everything: your body, height, weights, plates, alters, trainers, coins and skins."]] },
	{ [[overText.Text = "Height, Growth Spurts, muscles and alters."]], [[overText.Text = "One for every plate tier you lift, and at Alter 20 and Alter 25."]] },
	{ [[Kit.SetButton(enterButton, if can then "Gold" else "Disabled", "Enter the Hall of Fame")]],
	  [[Kit.SetButton(enterButton, if can then "Gold" else "Disabled", if HallOfFame.StarsOf(d) > 0 then "LEGEND " .. HallOfFame.StarText(HallOfFame.StarsOf(d)) else "Enter the Hall of Fame")]] },
	{ [[confirmLayer.Visible = true]], [[-- (9 Dec, LEGEND: nothing to lose, so no ARE YOU SURE and no Legacy card pick: straight to the ceremony)
	closeWindow()
	remote:FireServer("Enter")
	do return end
	confirmLayer.Visible = true]] },
	{ [[elseif kind == "StarGear" then -- (3 Nov: star 4's looks)]], [[elseif kind == "Star" then -- (9 Dec, LEGEND) a new star from progress
		local d = data()
		local nexts = if d then HallOfFame.NextSources(d, 1) else {}
		local nextLine = if nexts[1] then " · Next: " .. nexts[1].text else ""
		Notify.Reward(HallOfFame.StarText(tonumber(info.stars) or 1) .. " LEGEND STAR", tostring(info.text or "") .. nextLine, "trophy", Colors.Gold, "TitleUnlocked", "legendstar")
	elseif kind == "LegendBack" then -- (9 Dec, LEGEND) a save that reset before gets its body back, once
		Notify.Reward("YOUR LEGEND BODY IS BACK", "The Hall of Fame doesn't reset anything now. Your stars stay; plates and Alters 20 / 25 give more.", "trophy", Colors.Gold, "TitleUnlocked", "legendback")
	elseif kind == "StarGear" then -- (3 Nov: star 4's looks)]] },
})

------------------------------------------------------------------------
-- 9) HallChoiceClient: no "enter now or keep going" choice (nothing resets): the Hall screen, or the Star Track for a legend
------------------------------------------------------------------------
patch(SPS.HallChoiceClient, {
	{ [[if not choiceOn(ClientData.Get()) then]], [[if HallOfFame.Legend then -- (9 Dec, LEGEND: no choice to make)
		if HallOfFame.StarsOf(ClientData.Get()) > 0 then UIBus.OpenStarTrack:Fire() else UIBus.OpenHallOfFame:Fire() end
		return
	end
	if not choiceOn(ClientData.Get()) then]] },
	{ [["Keep going for more stars. Jade, Ruby, Sapphire, Amethyst and Diamond are here. Reach Alter 20 and the Hall of Fame gives 2 stars + 1 extra Legacy card."]],
	  [["Jade, Ruby, Sapphire, Amethyst and Diamond are here. Alter 20 and Alter 25 each give a Hall of Fame star."]] },
})

------------------------------------------------------------------------
-- 10) ProgressClient: the HUD's Hall of Fame card speaks LEGEND; no Hall strip once you're a legend
------------------------------------------------------------------------
patch(SPS.ProgressClient, {
	{ [[return LiveEvents.Unlocked("GemAlters") and HallOfFame.IsOpen() and highest >= HallOfFame.RequiredAlter]],
	  [[return LiveEvents.Unlocked("GemAlters") and HallOfFame.IsOpen() and highest >= HallOfFame.RequiredAlter
		and not (HallOfFame.Legend and HallOfFame.StarsOf(data) > 0) -- (9 Dec, LEGEND: entered once, stars come from progress)]] },
	{ [["Tap to enter: +" .. (1 + HallOfFame.BonusCards) .. " cards"]], [["Tap: become a LEGEND, +" .. gain .. "★"]] },
	{ [[elseif choice then "Tap: enter now or go for more ★"]], [[elseif choice then "Tap: become a LEGEND, nothing resets"]] },
})

------------------------------------------------------------------------
-- 11) StarTrackClient: the strip's right side = what gives the next star (was FASTEST RUN THIS WEEK)
------------------------------------------------------------------------
patch(SPS.StarTrackClient, {
	{ [[local function paintRun(data)]], [[local function paintRunV1(data)]] },
	{ [[local function paintStrip_(n, data, stars)]], [[-- (9 Dec, LEGEND) what gives the next star: the next plate tier to lift, or the next star alter
local function paintRun(data)
	if not HallOfFame.Legend then return paintRunV1(data) end
	local stars = HallOfFame.StarsOf(data)
	local nexts = HallOfFame.NextSources(data, 2)
	runHead.Text = if stars > 0 then "NEXT: " .. HallOfFame.StarText(stars + 1) else "YOUR FIRST STAR"
	if stars <= 0 then
		runText.Text = "Alter " .. HallOfFame.RequiredAlter
		runSub.Text = "Enter the Hall: nothing resets"
	elseif nexts[1] then
		runText.Text = nexts[1].short
		runSub.Text = if nexts[2] then "or " .. nexts[2].text else nexts[1].text
	else
		runText.Text = "ALL DONE"
		runSub.Text = "More plates come in updates"
	end
end

local function paintStrip_(n, data, stars)]] },
	{ [["Next run"]], [["Next"]] },
})

------------------------------------------------------------------------
-- compile everything, back up, then write
------------------------------------------------------------------------
for scr, src in pairs(edits) do
	local fn, err = loadstring(src)
	assert(fn, scr.Name .. " does not compile: " .. tostring(err))
end
local backup = SS:FindFirstChild("Legend_Before9Dec")
assert(not backup, "already patched? ServerStorage.Legend_Before9Dec exists")
backup = Instance.new("Folder")
backup.Name = "Legend_Before9Dec"
for scr in pairs(edits) do
	local copy = scr:Clone()
	if copy:IsA("Script") or copy:IsA("LocalScript") then copy.Disabled = true end
	copy:ClearAllChildren()
	copy.Name = scr:GetFullName():gsub("%.", "_")
	copy.Parent = backup
end
backup.Parent = SS
local done = {}
for scr, src in pairs(edits) do
	SES:UpdateSourceAsync(scr, function() return src end)
	table.insert(done, scr.Name)
end
table.sort(done)
return "LEGEND patched: " .. table.concat(done, ", ")
