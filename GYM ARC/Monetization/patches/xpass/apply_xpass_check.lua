local Cfg = [==[-- XmasPass (9 Dec 2026, payer-conversion; owner said "Yes, build it" to the CHRISTMAS PASS, vault proposal
-- "2026-12-09 Proposal - Store patterns + Christmas Pass"). A season pass for the Christmas event, our own version:
--   * 40 levels. POINTS ONLY FROM PLAYING: 4 rolling quests from our own systems (reps, muscle groups, LIFT-OFF, arm
--     wrestling, posing, candy canes), one free SWAP every 10 min, a DAILY CHALLENGE worth double, and candy canes you
--     earn (1 point per 10 canes). Robux only skips levels (+1 for 49, +5 for 199) or opens the PREMIUM row (399).
--   * FREE row worth having on its own: coins, Gains / Stamina supplements, candy canes, DNA tokens, Shakes, the
--     Gingerbread skin (lvl 20) and FROST GRIP (+10% EXP forever) at lvl 40. A daily ~20 min player finishes it free.
--   * PREMIUM row: more of everything, Titan Serum / Monster Mix / Beast Formula, the Frost Scarf, the Candy Cane aura and
--     the CHRISTMAS CROWN (+20% EXP forever) at lvl 40. HOLIDAY PASS owners have PREMIUM (the Holiday Pass is folded in).
--   * No titles, no crates, no random rewards: every reward is shown. No "restart season". No paid swaps.
--   * Ends with the event (Config/Advent.EndsAt). After that, points stop; levels you reached stay claimable.
-- Server: XmasPassService. Client: XmasPassClient. Products: Config/Monetization keys XPass_Premium / XPass_Skip1 /
-- XPass_Skip5 (ids from the Creator Hub; nil = that button stays hidden).
local Advent = require(script.Parent.Advent)

local XmasPass = {}

XmasPass.Season = "Xmas26"
XmasPass.Name = "Christmas Pass"
XmasPass.EndsAt = Advent.EndsAt
XmasPass.MaxLevel = 40
XmasPass.Slots = 4
XmasPass.SwapSeconds = 600
XmasPass.CanePoints = 0.1 -- points per candy cane earned (not canes from the pass itself, a purchase or a refund)
XmasPass.CapFree = 0.10   -- FROST GRIP: +10% EXP forever (free row, lvl 40)
XmasPass.CapPremium = 0.20 -- CHRISTMAS CROWN: +20% EXP forever (premium row, lvl 40)
XmasPass.Products = { premium = "XPass_Premium", skip1 = "XPass_Skip1", skip5 = "XPass_Skip5" }
XmasPass.HolidayPass = "HolidayPass" -- owners of this game pass have PREMIUM

-- Points to go from `level` to `level + 1`: 33 at level 1, +3.3 a level (159 at level 39), 3,750 in all. From
-- Calc/revenue/xpass_pace_sim.py: a daily ~20 min player (~170 points a day) finishes on about day 22 of 28, a regular
-- (15 min every other day) reaches ~27, a casual (3 short visits) ~7-8. If live data says daily players can't finish,
-- LOWER these; never sell the fix.
function XmasPass.Cost(level: number): number
	if level >= XmasPass.MaxLevel then return math.huge end
	return math.floor(33 + 3.3 * (level - 1) + 0.5)
end
-- Total points needed to reach `level` (level 1 = 0).
local totals = { [1] = 0 }
for l = 2, XmasPass.MaxLevel do totals[l] = totals[l - 1] + XmasPass.Cost(l - 1) end
XmasPass.Totals = totals
function XmasPass.LevelOf(points: number): number
	local level = 1
	while level < XmasPass.MaxLevel and points >= totals[level + 1] do level += 1 end
	return level
end
XmasPass.MaxPoints = totals[XmasPass.MaxLevel]

-- QUESTS. kind = the GameEvents count ("reps", "groupReps" with a muscle group, "groups" = different groups today,
-- "canes", "liftOff" = finish a LIFT-OFF, "liftOffTop3", "armWins", "posing"). tier: Easy 5 / Medium 12 / Hard 25 / Extreme 50.
XmasPass.Tiers = {
	Easy = { points = 5, color = "#3FCF1A", weight = 40 },
	Medium = { points = 12, color = "#3FA2FF", weight = 34 },
	Hard = { points = 25, color = "#C46BFF", weight = 20 },
	Extreme = { points = 50, color = "#FFC000", weight = 6 },
}
XmasPass.Groups = { "Chest", "Back", "Arms", "Legs", "Shoulders", "Core" }
XmasPass.Quests = {
	{ id = "Reps40", tier = "Easy", kind = "reps", n = 40, text = "Do 40 reps" },
	{ id = "Canes15", tier = "Easy", kind = "canes", n = 15, text = "Earn 15 candy canes" },
	{ id = "Group30", tier = "Easy", kind = "groupReps", n = 30, text = "30 reps on %s" },
	{ id = "Groups2", tier = "Easy", kind = "groups", n = 2, text = "Train 2 muscle groups" },
	{ id = "Reps150", tier = "Medium", kind = "reps", n = 150, text = "Do 150 reps" },
	{ id = "Group90", tier = "Medium", kind = "groupReps", n = 90, text = "90 reps on %s" },
	{ id = "Canes50", tier = "Medium", kind = "canes", n = 50, text = "Earn 50 candy canes" },
	{ id = "ArmWin1", tier = "Medium", kind = "armWins", n = 1, text = "Win an arm wrestle" },
	{ id = "Reps350", tier = "Hard", kind = "reps", n = 350, text = "Do 350 reps" },
	{ id = "Groups4", tier = "Hard", kind = "groups", n = 4, text = "Train 4 muscle groups" },
	{ id = "LiftOff1", tier = "Hard", kind = "liftOff", n = 1, text = "Lift in a LIFT-OFF" },
	{ id = "Canes120", tier = "Hard", kind = "canes", n = 120, text = "Earn 120 candy canes" },
	{ id = "Posing1", tier = "Hard", kind = "posing", n = 1, text = "Enter a posing show", minSpurts = 1 },
	{ id = "Reps700", tier = "Extreme", kind = "reps", n = 700, text = "Do 700 reps" },
	{ id = "LiftOffTop3", tier = "Extreme", kind = "liftOffTop3", n = 1, text = "Top 3 in a LIFT-OFF" },
	{ id = "ArmWin3", tier = "Extreme", kind = "armWins", n = 3, text = "Win 3 arm wrestles" },
}
XmasPass.QuestById = {}
for _, q in ipairs(XmasPass.Quests) do XmasPass.QuestById[q.id] = q end
-- the DAILY CHALLENGE (x2): open today's Advent present AND do 150 reps -> 50 points, once a UTC day
XmasPass.Daily = { reps = 150, points = 50, text = "Open today's present + 150 reps" }

-- REWARDS (the Advent reward format: coins / item + n / canes / dna / unlock = a Christmas shop item; cap = a capstone).
-- An unlock you already own pays its cane price instead (AdventService.PayReward).
local F, P = {}, {}
local function both(level, free, prem) F[level], P[level] = free, prem end
both(1, { coins = 500 }, { canes = 40 })
both(2, { item = "GainsSupp", n = 1 }, { item = "GainsSupp", n = 2 })
both(3, { canes = 15 }, { coins = 1500 })
both(4, { item = "Shake", n = 2 }, { item = "StaminaSupp", n = 2 })
both(5, { coins = 1000 }, { item = "TitanSerum", n = 1 })
both(6, { item = "StaminaSupp", n = 1 }, { canes = 60 })
both(7, { canes = 20 }, { dna = 1 })
both(8, { item = "GainsSupp", n = 1 }, { coins = 2500 })
both(9, { coins = 1500 }, { item = "MonsterMix", n = 1 })
both(10, { dna = 1 }, { unlock = "SantaHat" })
both(11, { canes = 25 }, { item = "GainsSupp", n = 3 })
both(12, { item = "Shake", n = 3 }, { canes = 80 })
both(13, { coins = 2000 }, { item = "BeastFormula", n = 1 })
both(14, { item = "StaminaSupp", n = 1 }, { coins = 4000 })
both(15, { item = "GainsSupp", n = 2 }, { unlock = "FrostScarf" })
both(16, { canes = 30 }, { item = "TitanSerum", n = 1 })
both(17, { coins = 2500 }, { dna = 2 })
both(18, { item = "Shake", n = 3 }, { canes = 100 })
both(19, { dna = 1 }, { item = "StaminaSupp", n = 3 })
both(20, { unlock = "Gingerbread" }, { item = "MonsterMix", n = 2 })
both(21, { canes = 35 }, { coins = 5000 })
both(22, { item = "GainsSupp", n = 2 }, { item = "TitanSerum", n = 1 })
both(23, { coins = 3000 }, { canes = 120 })
both(24, { item = "StaminaSupp", n = 2 }, { item = "BeastFormula", n = 2 })
both(25, { dna = 1 }, { unlock = "CandyCaneAura" })
both(26, { canes = 40 }, { item = "GainsSupp", n = 4 })
both(27, { item = "Shake", n = 4 }, { coins = 6000 })
both(28, { coins = 3500 }, { dna = 2 })
both(29, { item = "GainsSupp", n = 2 }, { canes = 150 })
both(30, { canes = 50 }, { item = "TitanSerum", n = 2 })
both(31, { item = "StaminaSupp", n = 2 }, { item = "MonsterMix", n = 2 })
both(32, { coins = 4000 }, { coins = 8000 })
both(33, { dna = 1 }, { canes = 180 })
both(34, { item = "GainsSupp", n = 3 }, { item = "BeastFormula", n = 2 })
both(35, { canes = 60 }, { dna = 3 })
both(36, { item = "Shake", n = 5 }, { item = "GainsSupp", n = 5 })
both(37, { coins = 5000 }, { coins = 10000 })
both(38, { item = "StaminaSupp", n = 3 }, { item = "TitanSerum", n = 3 })
both(39, { dna = 2 }, { canes = 250 })
both(40, { cap = "free", name = "FROST GRIP" }, { cap = "premium", name = "CHRISTMAS CROWN" })
XmasPass.Free, XmasPass.Premium = F, P

-- "+10% EXP forever" etc.: the capstone lines
XmasPass.CapText = { free = "+10% EXP forever", premium = "+20% EXP forever" }

-- Studio: Workspace attribute TestXPassPoints = n sets your points; TestXPassEnd = true plays as after the season.
local RunService = game:GetService("RunService")
function XmasPass.Now(): number
	return os.time()
end
function XmasPass.Live(): boolean
	if RunService:IsStudio() and workspace:GetAttribute("TestXPassEnd") == true then return false end
	if RunService:IsStudio() and workspace:GetAttribute("TestChristmas") == true then return true end
	local now = XmasPass.Now()
	return now >= Advent.DayOne and now < XmasPass.EndsAt -- (the Christmas event's own dates)
end

return XmasPass
]==]
local Svc = [==[-- XmasPassService (9 Dec 2026, payer-conversion; owner: "Yes, build it"): the CHRISTMAS PASS (rules in Config/XmasPass).
-- Everything is decided and paid here; the client only asks.
--   * data.xpass = { s = season, pts, premium, free = { [lvl] = true }, prem = { [lvl] = true }, q = { slot quests },
--     swapAt, day, dReps, dPresent, dDone, caneFrac }. Points come ONLY from play: quests (GameEvents), canes earned
--     (1 / 10), the daily challenge. Robux: PREMIUM (XPass_Premium) and level skips (XPass_Skip1 / 5), via
--     MonetizationService.grantProduct -> XmasPassService.Grant. Holiday Pass owners have PREMIUM.
--   * A finished quest pays its points at once and a new one takes its slot. SWAP: one free every 10 min (never paid).
--   * Claim: any level you reached, free row always, premium row with premium. Rewards are the Advent format
--     (AdventService.PayReward). Level 40: the capstones, +10% / +20% EXP forever (BoostService "XPassCap", on join too).
-- Remote "XPass": client -> server "Claim", row, level | "ClaimAll" | "Swap", slot.
--                 server -> client "Quest" (done), "Points", "Claimed", "Swapped", "Premium".
-- Studio: Workspace TestXPassPoints = n (your points), TestChristmas = true (event on), TestXPassEnd = true (after it).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage.Shared.Config
local XmasPass = require(Config.XmasPass)
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local BoostService = require(script.Parent.BoostService)
local Guard = require(script.Parent.Guard)

local XmasPassService = {}
local remote: RemoteEvent
local rng = Random.new()

local function today(): string
	return os.date("!%Y-%m-%d")
end

local function hasHoliday(player: Player): boolean
	return player:GetAttribute("Pass_" .. XmasPass.HolidayPass) == true
end

local function newQuest(x, data)
	local spurts = data and tonumber(data.growthSpurts) or 0
	local taken = {}
	for _, q in ipairs(x.q or {}) do taken[q.id] = true end
	local pool, total = {}, 0
	for _, q in ipairs(XmasPass.Quests) do
		if not taken[q.id] and spurts >= (q.minSpurts or 0) then
			local w = XmasPass.Tiers[q.tier].weight
			local same = 0
			for _, o in ipairs(XmasPass.Quests) do if o.tier == q.tier then same += 1 end end
			w /= same
			table.insert(pool, { q = q, w = w })
			total += w
		end
	end
	local r = rng:NextNumber() * total
	local pick = pool[#pool].q
	for _, e in ipairs(pool) do
		r -= e.w
		if r <= 0 then pick = e.q break end
	end
	local entry = { id = pick.id, have = 0 }
	if pick.kind == "groupReps" then entry.group = XmasPass.Groups[rng:NextInteger(1, #XmasPass.Groups)] end
	if pick.kind == "groups" then entry.seen = {} end
	return entry
end

local function get(player: Player)
	local data = PlayerData.Get(player)
	if not data then return nil, nil end
	local x = data.xpass
	if type(x) ~= "table" or x.s ~= XmasPass.Season then
		x = { s = XmasPass.Season, pts = 0, premium = false, free = {}, prem = {}, q = {}, swapAt = 0, caneFrac = 0 }
	end
	x.free, x.prem, x.q = x.free or {}, x.prem or {}, x.q or {}
	while #x.q < XmasPass.Slots do table.insert(x.q, newQuest(x, data)) end
	if x.day ~= today() then x.day, x.dReps, x.dPresent, x.dDone = today(), 0, false, false end
	return x, data
end

local function save(player: Player, x)
	PlayerData.SetTable(player, "xpass", x)
end

local function premium(player: Player, x): boolean
	return x.premium == true or hasHoliday(player)
end

local function applyCap(player: Player)
	local data = PlayerData.Get(player)
	local x = data and data.xpass
	local gains = 1
	if type(x) == "table" then
		if x.free and x.free["40"] then gains += XmasPass.CapFree end
		if x.prem and x.prem["40"] then gains += XmasPass.CapPremium end
	end
	BoostService.SetPlayer(player, "XPassCap", if gains > 1 then { gains = gains } else nil)
	player:SetAttribute("XPassCap", if gains > 1 then gains - 1 else nil)
end

local function addPoints(player: Player, x, n: number, why: string)
	if n <= 0 then return end
	local before = XmasPass.LevelOf(x.pts)
	x.pts = math.min(XmasPass.MaxPoints, x.pts + n)
	local after = XmasPass.LevelOf(x.pts)
	if remote then remote:FireClient(player, "Points", { add = n, why = why, level = after, up = after > before }) end
end

-- one kind of progress for every slot (and the daily challenge's reps)
local function advance(player: Player, kind: string, amount: number, info)
	if not XmasPass.Live() then return end
	local x, data = get(player)
	if not x then return end
	local changed = false
	for i, entry in ipairs(x.q) do
		local q = XmasPass.QuestById[entry.id]
		if q and q.kind == kind then
			if kind == "groupReps" then
				if info and info.group == entry.group then entry.have += amount changed = true end
			elseif kind == "groups" then
				if info and info.group then
					entry.seen = entry.seen or {}
					if not entry.seen[info.group] then
						entry.seen[info.group] = true
						local n = 0
						for _ in pairs(entry.seen) do n += 1 end
						entry.have = n
						changed = true
					end
				end
			else
				entry.have += amount
				changed = true
			end
			if entry.have >= q.n then
				local points = XmasPass.Tiers[q.tier].points
				x.q[i] = newQuest(x, data)
				addPoints(player, x, points, q.id)
				if remote then remote:FireClient(player, "Quest", { id = q.id, points = points, slot = i }) end
			end
		end
	end
	if kind == "reps" and not x.dDone then
		x.dReps = (x.dReps or 0) + amount
		changed = true
	end
	if not x.dDone and x.dPresent and (x.dReps or 0) >= XmasPass.Daily.reps then
		x.dDone = true
		addPoints(player, x, XmasPass.Daily.points, "Daily")
		changed = true
	end
	if changed then save(player, x) end
end

local function canes(player: Player, amount: number, source: string?)
	-- canes from the pass itself, a purchase, a refund or an admin never give points
	if source == "XPass" or source == "Purchase" or source == "AdventOwned" or source == "Admin" or source == "Refund" then return end
	advance(player, "canes", amount)
	if not XmasPass.Live() then return end
	local x = get(player)
	if not x then return end
	x.caneFrac = (x.caneFrac or 0) + amount * XmasPass.CanePoints
	local whole = math.floor(x.caneFrac)
	if whole >= 1 then
		x.caneFrac -= whole
		addPoints(player, x, whole, "Canes")
	end
	save(player, x)
end

local function pay(player: Player, reward)
	if not reward then return false end
	if reward.cap then return true end -- (the capstone: applyCap)
	local okA, AdventService = pcall(require, script.Parent.AdventService)
	if okA and AdventService.PayReward then
		local copy = table.clone(reward)
		if copy.canes then
			AdventService.AddCanes(player, copy.canes, "XPass")
			copy.canes = nil
		end
		AdventService.PayReward(player, copy)
		return true
	end
	return false
end

local function claim(player: Player, row: string, level: number): boolean
	local x = get(player)
	if not x or (row ~= "free" and row ~= "prem") or type(level) ~= "number" or level % 1 ~= 0 then return false end
	if level < 1 or level > XmasPass.MaxLevel or level > XmasPass.LevelOf(x.pts) then return false end
	if row == "prem" and not premium(player, x) then return false end
	local set = if row == "free" then x.free else x.prem
	local key = tostring(level)
	if set[key] then return false end
	set[key] = true
	save(player, x)
	if not PlayerData.SaveNow(player) and PlayerData.IsPersistent(player) then
		set[key] = nil
		save(player, x)
		return false
	end
	pay(player, (if row == "free" then XmasPass.Free else XmasPass.Premium)[level])
	if level == XmasPass.MaxLevel then applyCap(player) end
	if remote then remote:FireClient(player, "Claimed", { row = row, level = level }) end
	return true
end

local function claimAll(player: Player)
	local x = get(player)
	if not x then return end
	local top = XmasPass.LevelOf(x.pts)
	for level = 1, top do
		if not x.free[tostring(level)] then claim(player, "free", level) end
		if premium(player, x) and not x.prem[tostring(level)] then claim(player, "prem", level) end
	end
end

local function swap(player: Player, slot: number)
	local x, data = get(player)
	if not x or type(slot) ~= "number" or not x.q[slot] or not XmasPass.Live() then return end
	if os.time() < (x.swapAt or 0) then return end
	x.q[slot] = newQuest(x, data)
	x.swapAt = os.time() + XmasPass.SwapSeconds
	save(player, x)
	if remote then remote:FireClient(player, "Swapped", { slot = slot }) end
end

-- ProcessReceipt (MonetizationService.grantProduct): product.xpass = "premium" | "skip" (levels = n). Saved first; a
-- failure returns false and Roblox retries (the receipt id stops a double grant).
function XmasPassService.Grant(player: Player, product): boolean
	local x = get(player)
	if not x then return false end
	if product.xpass == "premium" then
		x.premium = true
	elseif product.xpass == "skip" then
		local level = XmasPass.LevelOf(x.pts)
		local target = math.min(XmasPass.MaxLevel, level + (product.levels or 1))
		x.pts = math.max(x.pts, XmasPass.Totals[target])
	else
		return false
	end
	save(player, x)
	if not PlayerData.SaveNow(player) and PlayerData.IsPersistent(player) then return false end
	if remote then
		if product.xpass == "premium" then remote:FireClient(player, "Premium", {}) end
		remote:FireClient(player, "Points", { add = 0, why = "Skip", level = XmasPass.LevelOf(x.pts), up = product.xpass == "skip" })
	end
	return true
end

-- the advent present: GameEvents "AdventOpened" (AdventService.claimDay) counts for the daily challenge
local function present(player: Player)
	if not XmasPass.Live() then return end
	local x = get(player)
	if not x or x.dPresent then return end
	x.dPresent = true
	save(player, x)
	advance(player, "reps", 0)
end

function XmasPassService.Start()
	local existing = ReplicatedStorage.Remotes:FindFirstChild("XPass")
	remote = if existing and existing:IsA("RemoteEvent") then existing else Instance.new("RemoteEvent")
	remote.Name = "XPass"
	remote.Parent = ReplicatedStorage.Remotes
	Guard.Remote(remote, "XPass", 6, 10, function(player, action, a, b)
		if action == "Claim" then
			claim(player, a, b)
		elseif action == "ClaimAll" then
			claimAll(player)
		elseif action == "Swap" then
			swap(player, a)
		end
	end)

	GameEvents.On("Rep", function(player, amount, info)
		advance(player, "reps", amount)
		if info and info.group then
			advance(player, "groupReps", amount, info)
			advance(player, "groups", 1, info)
		end
	end)
	GameEvents.On("ArmWrestleWon", function(player, amount) advance(player, "armWins", amount) end)
	GameEvents.On("PosingEntered", function(player, amount) advance(player, "posing", amount) end)
	GameEvents.On("LiftOffPlaced", function(player, _, info)
		advance(player, "liftOff", 1)
		if info and type(info.place) == "number" and info.place <= 3 then advance(player, "liftOffTop3", 1) end
	end)
	GameEvents.On("Canes", function(player, amount, info) canes(player, amount, info and info.source) end)
	GameEvents.On("AdventOpened", function(player) present(player) end)

	local function join(player: Player)
		local x = get(player)
		if not x then return end
		save(player, x)
		applyCap(player)
	end
	PlayerData.Loaded:Connect(join)
	for _, player in ipairs(Players:GetPlayers()) do
		if PlayerData.Get(player) then join(player) end
	end
	-- a Holiday Pass bought while playing: the premium row opens (the client reads the attribute too)
	Players.PlayerAdded:Connect(function(player)
		player:GetAttributeChangedSignal("Pass_" .. XmasPass.HolidayPass):Connect(function()
			if remote then remote:FireClient(player, "Premium", {}) end
		end)
	end)
	-- a new UTC day while playing: the daily challenge resets (get() does it; saved here so the client sees it)
	task.spawn(function()
		while true do
			task.wait(30)
			for _, player in ipairs(Players:GetPlayers()) do
				local data = PlayerData.Get(player)
				if data and type(data.xpass) == "table" and data.xpass.day ~= today() then
					local x = get(player)
					if x then save(player, x) end
				end
			end
		end
	end)

	if game:GetService("RunService"):IsStudio() then
		-- (9 Dec) Studio test hooks that go through the SAME path as real play (the game's own GameEvents bus, in the game's
		-- server VM; an MCP "Server" execute_luau runs its own module copies, so firing from there never reaches this):
		--   TestXPassQuest = "Reps40" (or "Reps40:2")  puts that quest in slot 1 (or slot n), progress 0
		--   TestXPassEvent = "Rep:40:Chest" | "Canes:15:MegaLift" | "ArmWrestleWon:1" | "PosingEntered:1" |
		--                    "LiftOffPlaced:1:2" (place 2) | "AdventOpened:1"   fires GameEvents like the real service
		Workspace:GetAttributeChangedSignal("TestXPassQuest"):Connect(function()
			local v = Workspace:GetAttribute("TestXPassQuest")
			if type(v) ~= "string" then return end
			local id, slot = string.match(v, "^(%w+):?(%d*)$")
			local q = id and XmasPass.QuestById[id]
			if not q then return end
			slot = tonumber(slot) or 1
			for _, player in ipairs(Players:GetPlayers()) do
				local x = get(player)
				if x and x.q[slot] then
					local entry = { id = id, have = 0 }
					if q.kind == "groupReps" then entry.group = "Chest" end
					if q.kind == "groups" then entry.seen = {} end
					x.q[slot] = entry
					save(player, x)
				end
			end
		end)
		Workspace:GetAttributeChangedSignal("TestXPassEvent"):Connect(function()
			local v = Workspace:GetAttribute("TestXPassEvent")
			if type(v) ~= "string" then return end
			local name, n, extra = string.match(v, "^(%w+):(%d+):?(.*)$")
			n = tonumber(n)
			if not (name and n) then return end
			for _, player in ipairs(Players:GetPlayers()) do
				if name == "Rep" then
					for _ = 1, n do GameEvents.Fire("Rep", player, 1, { machineId = "Test", group = if extra ~= "" then extra else "Chest" }) end
				elseif name == "Canes" then
					local ok, AdventService = pcall(require, script.Parent.AdventService)
					if ok then AdventService.AddCanes(player, n, if extra ~= "" then extra else "MegaLift") end -- (the real cane path)
				elseif name == "LiftOffPlaced" then
					GameEvents.Fire(name, player, 1, { place = tonumber(extra) or 1 })
				else
					GameEvents.Fire(name, player, n, {})
				end
			end
		end)
		Workspace:GetAttributeChangedSignal("TestXPassPoints"):Connect(function()
			local n = tonumber(Workspace:GetAttribute("TestXPassPoints"))
			if not n then return end
			for _, player in ipairs(Players:GetPlayers()) do
				local x = get(player)
				if x then
					x.pts = math.clamp(n, 0, XmasPass.MaxPoints)
					save(player, x)
					if remote then remote:FireClient(player, "Points", { add = 0, why = "Test", level = XmasPass.LevelOf(x.pts) }) end
				end
			end
		end)
	end
end

return XmasPassService
]==]
local Cli = [==[-- XmasPassClient (9 Dec 2026, payer-conversion; owner: "Yes, build it"): the CHRISTMAS PASS window (rules in
-- Config/XmasPass, server XmasPassService). Kit only (Kit.Modal, Kit.Card, Kit.Bar, Kit.RewardTile, Kit.Slab, Kit.Button,
-- the drawn glyphs and our real item pictures); its own layout, not a copy of any other screen:
--   * left column: the 4 rolling QUESTS (tier colour bar, what to do, progress, points) + SWAP, and the DAILY CHALLENGE;
--   * right: the LEVEL strip (level, points bar, ends-in) and a sideways TRACK of 40 levels, FREE tiles on top, PREMIUM
--     tiles below; a tile you can claim glows and claims on tap; CLAIM ALL; PREMIUM 399 and the +1 / +5 level skips.
-- Entry: the PASS tile on the top bar (TopBar.AddPill "XPass", a dot when something is ready). Never opens by itself.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local XmasPass = require(Shared.Config.XmasPass)
local Advent = require(Shared.Config.Advent)
local Boosts = require(Shared.Config.Boosts)
local Monetization = require(Shared.Config.Monetization)
local UIConfig = require(Shared.Config.UI)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Pieces = require(Shared.UI.Pieces)
local TopBar = require(Shared.UI.TopBar)
local Notify = require(Shared.UI.Notify)
local Audio = require(Shared.Audio)
local New, Colors = Theme.New, Theme.Colors
local okP, ShopPrices = pcall(require, Shared.ShopPrices)
local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("XPass", 60)

local W, H = 780, 420
local BODY_H = H - 60 -- (the modal's height includes its header: the body is 60 less)
local LEFT_W = 250
local COL_W, TILE = 92, 84 -- (9 Dec, slot 14, Owner eye: bigger tiles, the two rows sit tight around the level spine)
local GOLD = Color3.fromHex("#F2B51F")
local XMAS_RED, XMAS_GREEN = Color3.fromHex("#D7263A"), Color3.fromHex("#1E9E4C")
local CANE_IMAGE = "rbxassetid://106741575929115"
local ICON3D = UIConfig.Icon3D or {}

local function xp()
	local data = ClientData.Get()
	local x = data and data.xpass
	if type(x) ~= "table" or x.s ~= XmasPass.Season then return nil end
	return x
end
local function isPremium(x): boolean
	return (x and x.premium == true) or player:GetAttribute("Pass_" .. XmasPass.HolidayPass) == true
end
local function product(key)
	local p = Monetization.ProductByKey[XmasPass.Products[key]]
	if not (p and p.id) then return nil, nil end
	return p, (okP and ShopPrices.Get(p)) or p.price
end

-- a reward's picture (our real items) and its short words
local function rewardArt(r): (string, string)
	if not r then return "", "" end
	if r.cap then return (if r.cap == "premium" then ICON3D.trophy else ICON3D["biceps-flexed"]) or "", (if r.cap == "premium" then "+20%" else "+10%") end -- (the tile is small: the full line is in the tip)
	if r.unlock then
		local item = Advent.ShopById[r.unlock]
		return item and item.image or "", item and item.name or r.unlock
	end
	if r.item then
		local item = Boosts.ById[r.item]
		return item and item.icon or "", "x" .. (r.n or 1)
	end
	if r.coins then
		local art = if r.coins >= 5000 then UIConfig.ShopIcons.product_coins_large elseif r.coins >= 2000 then UIConfig.ShopIcons.product_coins_medium
			else UIConfig.ShopIcons.product_coins_small
		return art or ICON3D.coin or "", Kit.Format(r.coins)
	end
	if r.canes then return UIConfig.ShopIcons.product_canes_150 or CANE_IMAGE, tostring(r.canes) end
	if r.dna then return UIConfig.ShopIcons.product_dna_token or "", "x" .. r.dna end
	return "", ""
end
local function rewardName(r): string
	if not r then return "" end
	if r.cap then return r.name .. ": " .. XmasPass.CapText[r.cap] end
	if r.unlock then local item = Advent.ShopById[r.unlock] return item and item.name or r.unlock end
	if r.item then local item = Boosts.ById[r.item] return (item and item.name or r.item) .. " x" .. (r.n or 1) end
	if r.coins then return Kit.Format(r.coins) .. " coins" end
	if r.canes then return r.canes .. " candy canes" end
	if r.dna then return r.dna .. " DNA Token" .. (if r.dna > 1 then "s" else "") end
	return ""
end

------------------------------------------------------------------------
-- The window
------------------------------------------------------------------------
local refresh
local modal = Kit.Modal({ name = "XmasPass", title = XmasPass.Name, icon = "star", width = W, height = H, displayOrder = 27,
	onOpen = function() if refresh then refresh() end end })
local body = modal.body
-- (phones: the window shrinks to the room under the top bar, like the Christmas window)
do
	local panel = modal.panel
	local fitScale = New("UIScale", { Name = "PhoneFit", Parent = panel })
	local root = panel.Parent and panel.Parent.Parent
	local function fit()
		if not root then return end
		local s = Kit.Scale()
		local screenH = if root.AbsoluteSize.Y > 0 then root.AbsoluteSize.Y / s else Kit.Base.Y
		local screenW = if root.AbsoluteSize.X > 0 then root.AbsoluteSize.X / s else Kit.Base.X
		local room = screenH - Kit.UnderTopbar(root) - 16
		local needH = (H + Kit.HeaderExtra) * Kit.PanelScale
		local needW = (W + 24) * Kit.PanelScale
		fitScale.Scale = math.clamp(math.min(room / needH, screenW / needW), 0.55, 1)
	end
	Kit.OnTopbar(fit)
	if root then root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) end
	task.defer(fit)
end

-- LEFT: quests
local questCol = New("Frame", { Name = "Quests", BackgroundTransparency = 1, Size = UDim2.new(0, LEFT_W, 1, 0), Parent = body })
Kit.Text({ Name = "Head", Text = "QUESTS", Font = "Title", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
	Size = UDim2.new(1, -110, 0, 24), Parent = questCol })
local swapLine = Kit.Text({ Name = "SwapLine", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Colors.Muted,
	TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.fromOffset(120, 18), Parent = questCol })
swapLine:SetAttribute("AllowSmall", true)
local questCards = {}
local QH, QGAP = 56, 6
for i = 1, XmasPass.Slots do
	local card = Kit.Card({ Name = "Quest" .. i, Position = UDim2.fromOffset(0, 30 + (i - 1) * (QH + QGAP)), Size = UDim2.new(1, 0, 0, QH), Parent = questCol })
	local tier = Kit.Text({ Name = "Tier", Text = "", Font = "Chunky", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 5), Size = UDim2.fromOffset(80, 14), Parent = card })
	tier:SetAttribute("KeepColor", true)
	tier:SetAttribute("AllowSmall", true)
	local what = Kit.Text({ Name = "What", Text = "", Font = "Strong", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 19), Size = UDim2.new(1, -86, 0, 18), Parent = card })
	Kit.Fit(what, 14, 10)
	local _, setBar = Kit.Bar(Colors.Gold, { Name = "Bar", Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -86, 0, 9), Parent = card }, { outline = 1.5 })
	local pts = Kit.Text({ Name = "Points", Text = "", Font = "Number", TextSize = 16, TextColor3 = GOLD, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(60, 20), TextXAlignment = Enum.TextXAlignment.Right, Parent = card })
	pts:SetAttribute("KeepColor", true)
	local swapBtn = Kit.Button("Quiet", "Swap", { Name = "Swap", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -6), Parent = card },
		{ width = 62, height = 24, textSize = 11 })
	swapBtn.Activated:Connect(function()
		if remote then Audio.PlayUI("Click") remote:FireServer("Swap", i) end
	end)
	questCards[i] = { card = card, tier = tier, what = what, setBar = setBar, pts = pts, swap = swapBtn }
end
-- the daily challenge: a gold card under the quests
local daily = Kit.Card({ Name = "Daily", Position = UDim2.fromOffset(0, 30 + XmasPass.Slots * (QH + QGAP)), Size = UDim2.new(1, 0, 0, 52), Parent = questCol })
Theme.SetGlow(daily, GOLD, 0.6, 8)
Pieces.Icon("gift", nil, { Name = "Gift", Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(36, 36), Parent = daily })
local dailyHead = Kit.Text({ Name = "Head", Text = "DAILY CHALLENGE x2", Font = "Chunky", TextSize = 12, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(52, 5), Size = UDim2.new(1, -112, 0, 15), Parent = daily })
dailyHead:SetAttribute("KeepColor", true)
local dailyText = Kit.Text({ Name = "What", Text = XmasPass.Daily.text, Font = "Strong", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(52, 20), Size = UDim2.new(1, -112, 0, 15), Parent = daily })
Kit.Fit(dailyText, 12, 9)
local _, setDailyBar = Kit.Bar(GOLD, { Name = "Bar", Position = UDim2.fromOffset(52, 38), Size = UDim2.new(1, -112, 0, 8), Parent = daily }, { outline = 1.5 })
local dailyPts = Kit.Text({ Name = "Points", Text = "+" .. XmasPass.Daily.points, Font = "Number", TextSize = 18, TextColor3 = GOLD, AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(52, 24), TextXAlignment = Enum.TextXAlignment.Right, Parent = daily })
dailyPts:SetAttribute("KeepColor", true)

-- RIGHT: level strip + track
local right = New("Frame", { Name = "Right", BackgroundTransparency = 1, Position = UDim2.fromOffset(LEFT_W + 14, 0), Size = UDim2.new(1, -(LEFT_W + 14), 1, 0), Parent = body })
local levelBadge = Kit.IconTile("star", GOLD, 46, { Name = "LevelBadge", Parent = right })
local levelNum = Kit.Text({ Name = "Level", Text = "1", Font = "Number", TextSize = 20, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.fromScale(1, 0.6), ZIndex = levelBadge.ZIndex + 3, Parent = levelBadge })
local levelWord = Kit.Text({ Name = "LevelWord", Text = "LEVEL 1", Font = "Title", TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(56, 0), Size = UDim2.fromOffset(150, 22), Parent = right })
local _, setLevelBar = Kit.Bar(XMAS_GREEN, { Name = "LevelBar", Position = UDim2.fromOffset(56, 26), Size = UDim2.new(1, -260, 0, 16), Parent = right }, { text = true })
local pointsText = Kit.Text({ Name = "PointsText", Text = "", Font = "Number", TextSize = 12, TextColor3 = Colors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(212, 2), Size = UDim2.fromOffset(120, 18), Parent = right })
pointsText:SetAttribute("AllowSmall", true)
local endsText = Kit.Text({ Name = "Ends", Text = "", Font = "Strong", TextSize = 12, TextColor3 = Colors.Muted, AnchorPoint = Vector2.new(1, 0),
	TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(190, 16), Parent = right })
endsText:SetAttribute("AllowSmall", true)
-- buy row: PREMIUM (gold slab) and the skips (green slabs); hidden while a product has no id
local premiumSlab, setPremium = Kit.Slab("Gold", { Name = "Premium", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 18), Size = UDim2.fromOffset(190, 30), Parent = right },
	{ text = "PREMIUM", robux = 399 })
local skipRow = New("Frame", { Name = "Skips", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(250, 30), Parent = right })
local skip1, setSkip1 = Kit.Slab("Green", { Name = "Skip1", Size = UDim2.fromOffset(120, 30), Parent = skipRow }, { text = "+1 LVL", robux = 49 })
local skip5, setSkip5 = Kit.Slab("Green", { Name = "Skip5", Position = UDim2.fromOffset(130, 0), Size = UDim2.fromOffset(120, 30), Parent = skipRow }, { text = "+5 LVL", robux = 199 })
local claimAll = Kit.Button("Green", "Claim all", { Name = "ClaimAll", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Parent = right },
	{ width = 130, height = 30, textSize = 14, icon = "check" })
claimAll.Activated:Connect(function() if remote then Audio.PlayUI("Click") remote:FireServer("ClaimAll") end end)

-- the track: row words on the left, 40 columns in a sideways scroll
local TRACK_TOP, TRACK_H = 58, BODY_H - 58 - 40
-- (9 Dec, slot 14: a big empty band sat between the FREE row and the spine) the rows fill the track's height: FREE at the
-- top, PREMIUM just above the scroll bar, the spine centred between them
local FREE_Y, PREM_Y = 8, TRACK_H - 14 - TILE
local rowWords = New("Frame", { Name = "RowWords", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TRACK_TOP), Size = UDim2.fromOffset(64, TRACK_H), Parent = right })
local freeWord = Kit.Text({ Name = "Free", Text = "FREE", Font = "Chunky", TextSize = 13, TextColor3 = XMAS_GREEN, Position = UDim2.fromOffset(0, FREE_Y), Size = UDim2.fromOffset(60, TILE), Parent = rowWords })
freeWord:SetAttribute("KeepColor", true)
local premWord = Kit.Text({ Name = "Premium", Text = "PREMIUM", Font = "Chunky", TextSize = 13, TextColor3 = GOLD, Position = UDim2.fromOffset(0, PREM_Y), Size = UDim2.fromOffset(60, TILE), Parent = rowWords })
premWord:SetAttribute("KeepColor", true)
local track = New("ScrollingFrame", { Name = "Track", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(64, TRACK_TOP),
	Size = UDim2.new(1, -64, 0, TRACK_H), CanvasSize = UDim2.fromOffset(COL_W * XmasPass.MaxLevel + 8, 0), ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 6, ScrollBarImageColor3 = GOLD, ElasticBehavior = Enum.ElasticBehavior.Never, Parent = right })
-- the spine: a level bar through the middle of the track
local spineY = math.floor((FREE_Y + TILE + PREM_Y) / 2)
local _, setSpine = Kit.Bar(XMAS_GREEN, { Name = "Spine", Position = UDim2.fromOffset(COL_W / 2, spineY - 6), Size = UDim2.fromOffset(COL_W * (XmasPass.MaxLevel - 1), 12), Parent = track }, { outline = 1.5 })

local columns = {}
local nameTip = Kit.Text({ Name = "Tip", Text = "", Font = "Strong", TextSize = 13, TextColor3 = GOLD, AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -34), Size = UDim2.fromOffset(300, 18), Parent = right })
nameTip:SetAttribute("KeepColor", true)
local function tile(level: number, row: string, reward)
	local y = if row == "free" then FREE_Y else PREM_Y
	local color = if row == "free" then XMAS_GREEN else GOLD
	local t = Kit.RewardTile(color, { Name = row .. level, Position = UDim2.fromOffset((level - 1) * COL_W + (COL_W - TILE) / 2, y), Size = UDim2.fromOffset(TILE, TILE), Parent = track })
	-- (9 Dec, slot 14, owner rule: no code-drawn label plates) the tile's own white price plate is never used here
	local plate = t:FindFirstChild("Pill")
	if plate then plate:Destroy() end
	local art, words = rewardArt(reward)
	New("ImageLabel", { Name = "Art", BackgroundTransparency = 1, Image = art, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.new(1, -12, 1, -16), ZIndex = t.ZIndex + 3, Parent = t })
	-- plain outlined words over the bottom of the tile (like the kit's item counts); a name may take two lines
	local twoLines = reward ~= nil and reward.unlock ~= nil
	local label = Kit.Text({ Name = "Words", Text = words, Font = "Number", TextSize = 15, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
		Size = UDim2.new(1, -6, 0, if twoLines then 30 else 23), ZIndex = t.ZIndex + 4, Parent = t })
	label.TextColor3 = Color3.new(1, 1, 1)
	label:SetAttribute("KeepColor", true)
	label.TextWrapped = twoLines
	label.TextScaled = true
	New("UITextSizeConstraint", { MaxTextSize = if twoLines then 14 else 20, MinTextSize = 8, Parent = label })
	if not label:FindFirstChildOfClass("UIStroke") then
		New("UIStroke", { Color = Color3.fromHex("#080C14"), Thickness = 1.8, LineJoinMode = Enum.LineJoinMode.Round, Parent = label })
	end
	local check = Pieces.Icon("check", XMAS_GREEN, { Name = "Check", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 2, 0, -4), Size = UDim2.fromOffset(22, 22), ZIndex = t.ZIndex + 6, Visible = false, Parent = t })
	check:SetAttribute("KeepColor", true)
	local lock = Pieces.Icon("lock", Color3.new(1, 1, 1), { Name = "Lock", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 2, 0, -4), Size = UDim2.fromOffset(20, 20), ZIndex = t.ZIndex + 6, Visible = false, Parent = t })
	lock:SetAttribute("KeepColor", true)
	t.Activated:Connect(function()
		nameTip.Text = "LVL " .. level .. " " .. (if row == "free" then "FREE" else "PREMIUM") .. ": " .. rewardName(reward)
		if t:GetAttribute("Ready") and remote then
			Audio.PlayUI("Click")
			remote:FireServer("Claim", row, level)
		end
	end)
	return { tile = t, check = check, lock = lock }
end
for level = 1, XmasPass.MaxLevel do
	local num = Kit.Text({ Name = "Num" .. level, Text = tostring(level), Font = "Number", TextSize = 14, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((level - 1) * COL_W + COL_W / 2, spineY), Size = UDim2.fromOffset(30, 18), ZIndex = 6, Parent = track })
	columns[level] = { num = num, free = tile(level, "free", XmasPass.Free[level]), prem = tile(level, "prem", XmasPass.Premium[level]) }
end

------------------------------------------------------------------------
-- Painting
------------------------------------------------------------------------
local pill = TopBar.AddPill("XPass", "Pass")
pill.Activated:Connect(function()
	Audio.PlayUI("Click")
	modal.toggle()
end)

local function hm(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local d = seconds // 86400
	if d > 0 then return string.format("%dd %dh", d, (seconds % 86400) // 3600) end
	return string.format("%dh %02dm", seconds // 3600, (seconds % 3600) // 60)
end

local scrolledOnce = false
function refresh()
	local x = xp()
	local live = XmasPass.Live()
	local pts = x and x.pts or 0
	local level = XmasPass.LevelOf(pts)
	local prem = isPremium(x)
	levelNum.Text = tostring(level)
	levelWord.Text = "LEVEL " .. level
	if level >= XmasPass.MaxLevel then
		setLevelBar(1, "MAX")
		pointsText.Text = ""
	else
		local from, to = XmasPass.Totals[level], XmasPass.Totals[level + 1]
		setLevelBar((pts - from) / math.max(to - from, 1), string.format("%d / %d", pts - from, to - from))
		pointsText.Text = ""
	end
	setSpine((level - 1) / (XmasPass.MaxLevel - 1))
	endsText.Text = if live then "ENDS IN " .. hm(XmasPass.EndsAt - os.time()) else "SEASON OVER: CLAIM YOUR LEVELS"
	-- buy row
	local pP, pPrice = product("premium")
	premiumSlab.Visible = (pP ~= nil and not prem and live) or prem
	if prem then setPremium("PREMIUM ON", nil) Kit.SetSlabStyle(premiumSlab, "Green") else setPremium("PREMIUM", pPrice) end
	local s1, s1Price = product("skip1")
	local s5, s5Price = product("skip5")
	skip1.Visible = s1 ~= nil and live and level < XmasPass.MaxLevel
	skip5.Visible = s5 ~= nil and live and level < XmasPass.MaxLevel
	if s1Price then setSkip1("+1 LVL", s1Price) end
	if s5Price then setSkip5("+5 LVL", s5Price) end
	-- quests
	for i, card in ipairs(questCards) do
		local entry = x and x.q and x.q[i]
		local q = entry and XmasPass.QuestById[entry.id]
		card.card.Visible = q ~= nil and live
		if q then
			local tier = XmasPass.Tiers[q.tier]
			card.tier.Text = string.upper(q.tier)
			card.tier.TextColor3 = Color3.fromHex(tier.color)
			card.what.Text = if q.kind == "groupReps" then string.format(q.text, string.upper(entry.group or "")) else q.text
			card.setBar(math.clamp((entry.have or 0) / q.n, 0, 1))
			card.pts.Text = "+" .. tier.points
		end
	end
	local swapLeft = (x and x.swapAt or 0) - os.time()
	for _, card in ipairs(questCards) do card.swap.Visible = live and swapLeft <= 0 end
	swapLine.Text = if not live then "" elseif swapLeft > 0 then "SWAP IN " .. string.format("%d:%02d", swapLeft // 60, swapLeft % 60) else "1 FREE SWAP"
	-- daily
	daily.Visible = live
	local dReps = x and x.dReps or 0
	if x and x.dDone then
		dailyText.Text = "Done for today: back tomorrow"
		setDailyBar(1)
	else
		local present = x and x.dPresent
		dailyText.Text = (if present then "Present done + " else "Present + ") .. math.min(dReps, XmasPass.Daily.reps) .. "/" .. XmasPass.Daily.reps .. " reps"
		setDailyBar((math.min(dReps, XmasPass.Daily.reps) / XmasPass.Daily.reps) * 0.8 + (if present then 0.2 else 0))
	end
	-- tiles
	local ready = 0
	for lvl, col in ipairs(columns) do
		local reached = lvl <= level
		col.num.TextColor3 = if reached then Colors.Text else Colors.Muted
		for _, row in ipairs({ "free", "prem" }) do
			local t = col[row]
			local claimed = x and (if row == "free" then x.free else x.prem)[tostring(lvl)] == true
			local canClaim = reached and not claimed and (row == "free" or prem)
			if canClaim then ready += 1 end
			t.tile:SetAttribute("Ready", canClaim)
			t.check.Visible = claimed == true
			t.lock.Visible = row == "prem" and not prem
			Theme.SetGlow(t.tile, if canClaim then (if row == "free" then XMAS_GREEN else GOLD) else nil, if canClaim then 0.35 else nil, 10)
			local art = t.tile:FindFirstChild("Art")
			if art then art.ImageTransparency = if claimed then 0.55 elseif reached or row == "prem" then 0 else 0.25 end
		end
	end
	claimAll.Visible = ready > 0
	pill:SetDot(ready > 0)
	if not scrolledOnce and modal.gui.Enabled then
		scrolledOnce = true
		task.delay((Kit.OpenTime or 0.25) + 0.1, function() -- (after the open tween: CanvasPosition is in screen pixels and the window is scaled)
			local colPx = track.AbsoluteCanvasSize.X / (COL_W * XmasPass.MaxLevel + 8) * COL_W
			track.CanvasPosition = Vector2.new(math.max(0, (level - 3) * colPx), 0)
		end)
	end
end

premiumSlab.Activated:Connect(function()
	local p = product("premium")
	if p and not isPremium(xp()) and XmasPass.Live() then Audio.PlayUI("Click") MarketplaceService:PromptProductPurchase(player, p.id) end
end)
skip1.Activated:Connect(function()
	local p = product("skip1")
	if p and XmasPass.Live() then Audio.PlayUI("Click") MarketplaceService:PromptProductPurchase(player, p.id) end
end)
skip5.Activated:Connect(function()
	local p = product("skip5")
	if p and XmasPass.Live() then Audio.PlayUI("Click") MarketplaceService:PromptProductPurchase(player, p.id) end
end)

if remote then
	remote.OnClientEvent:Connect(function(kind, info)
		if kind == "Quest" and info then
			local q = XmasPass.QuestById[info.id]
			pcall(Notify.Toast, "PASS +" .. tostring(info.points) .. ": " .. (q and q.text:gsub("%%s", "") or "quest done"))
		elseif kind == "Points" and info and info.up then
			pcall(Notify.Reward, "PASS LEVEL " .. tostring(info.level))
		elseif kind == "Premium" then
			pcall(Notify.Reward, "PREMIUM ON")
		end
		task.defer(refresh)
	end)
end
-- the event's own window: the tile shows only while the event runs or there are levels left to claim
task.spawn(function()
	while true do
		local x = xp()
		local live = XmasPass.Live()
		local show = live
		if not live and x then
			for l = 1, XmasPass.LevelOf(x.pts) do
				if not x.free[tostring(l)] or (isPremium(x) and not x.prem[tostring(l)]) then show = true break end
			end
		end
		-- (9 Dec, slot 14) a tile that stepped aside for the left pills (TopBar makeRoom; it is in MENU then) stays aside
		pill.button.Visible = show and pill.button:GetAttribute("SteppedAside") ~= true
		if modal.gui.Enabled or show then refresh() end
		task.wait(1)
	end
end)
ClientData.Changed:Connect(function(path) if type(path) == "table" and path[1] == "xpass" then task.defer(refresh) end end)
modal.prewarm = refresh
]==]

local DRY = true
local log = {}
local function run()
local RS, SSS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Shared, Server = RS.Shared, SSS.Server
-- (log is outside run)
local function patch(inst, marker, anchor, text, where)
	local src = inst.Source
	if src:find(marker, 1, true) then table.insert(log, "skip (done) " .. inst.Name .. ": " .. marker) return end
	local a, b = src:find(anchor, 1, true)
	assert(a, inst.Name .. ": anchor missing: " .. anchor)
	assert(not src:find(anchor, b + 1, true), inst.Name .. ": anchor twice: " .. anchor)
	local new = if where == "before" then src:sub(1, a - 1) .. text .. src:sub(a) else src:sub(1, b) .. text .. src:sub(b + 1)
	if not DRY then inst.Source = new end
	table.insert(log, (DRY and "ok (dry) " or "patched ") .. inst.Name .. ": " .. marker)
end
local function module(parent, name, class, src)
	local m = parent:FindFirstChild(name)
	if not m then m = Instance.new(class) m.Name = name if not DRY then m.Parent = parent end end
	if not DRY then m.Source = src end
	table.insert(log, (DRY and "ok (dry) " or "wrote ") .. parent.Name .. "." .. name)
end
-- 1-2, 9: the three new scripts
module(Shared.Config, "XmasPass", "ModuleScript", Cfg)
module(Server, "XmasPassService", "ModuleScript", Svc)
module(game.StarterPlayer.StarterPlayerScripts, "XmasPassClient", "LocalScript", Cli)
-- 3: Main starts it
patch(SSS.Main, '"XmasPassService"', 'table.insert(OPTIONAL_SERVICES, "PassSocialService")',
	'\ntable.insert(OPTIONAL_SERVICES, "XmasPassService") -- (9 Dec, payer-conversion: CHRISTMAS PASS, Config/XmasPass)', "after")
-- 4: the products (ids drop in later; nil = hidden)
patch(Shared.Config.Monetization, 'key = "XPass_Premium"', '{ key = "Gift_Pumped",',
	'-- (9 Dec, owner "Yes, build it") CHRISTMAS PASS: premium row (Holiday Pass owners have it free) and level skips\n'
	.. '\t{ key = "XPass_Premium", id = nil, store = false, xpass = "premium", name = "Christmas Pass Premium", price = 399 },\n'
	.. '\t{ key = "XPass_Skip1", id = nil, store = false, xpass = "skip", levels = 1, name = "Christmas Pass +1 Level", price = 49 },\n'
	.. '\t{ key = "XPass_Skip5", id = nil, store = false, xpass = "skip", levels = 5, name = "Christmas Pass +5 Levels", price = 199 },\n\t', "before")
-- 5: receipts
patch(Server.MonetizationService, "XmasPassService", "\tif product.gift then return require(script.Parent.PassSocialService)",
	"\tif product.xpass then return require(script.Parent.XmasPassService).Grant(player, product) end -- (9 Dec, CHRISTMAS PASS)\n", "before")
-- 6: Advent hooks: canes earned -> pass points, a present opened -> the daily challenge, pay() shared for pass rewards
patch(Server.AdventService, 'Fire("Canes"', "\tx.canes = math.floor(x.canes + amount + 0.5)\n\tsave(player, x)",
	'\tpcall(function() require(script.Parent.GameEvents).Fire("Canes", player, amount, { source = source }) end) -- (9 Dec, CHRISTMAS PASS points)\n', "before")
patch(Server.AdventService, "AdventService.PayReward", "local function claimDay(player: Player, day: number, restored: boolean): boolean",
	"AdventService.PayReward = pay -- (9 Dec) the Christmas Pass pays its levels the same way\n\n", "before")
-- 6b: an opened present counts for the daily challenge (added during the 9 Dec apply)
patch(Server.AdventService, 'Fire("AdventOpened"', 'pcall(function() require(script.Parent.Analytics).SessionStep(player, "Advent", 2) end) -- (6 Dec: Advent funnel)
',
	'	if not restored then pcall(function() require(script.Parent.GameEvents).Fire("AdventOpened", player, 1, { day = day }) end) end -- (9 Dec, CHRISTMAS PASS daily challenge)
', "after")
-- 7: LIFT-OFF places
patch(Server.MaxOutService, '"LiftOffPlaced"', "for place, entry in ipairs(podium) do -- (4 Dec) analytics: who lifted in each LIFT-OFF and where they placed",
	'\n\t\t\t\tpcall(function() require(script.Parent.GameEvents).Fire("LiftOffPlaced", entry.player, 1, { place = place }) end) -- (9 Dec, CHRISTMAS PASS quests)', "after")
-- 8: the top tile
patch(Shared.UI.TopBar, "XPass =", 'Advent = { order = 1, text = "XMAS", icon = "gift", face = "#A32633", edge = "#FF6F7D" },',
	'\n\tXPass = { order = 1.5, text = "PASS", icon = "star", face = "#1E7A3C", edge = "#5BE38A" }, -- (9 Dec, CHRISTMAS PASS)', "after")
end
for _, src in ipairs({ Cfg, Svc, Cli }) do local f, err = loadstring(src) assert(f, err) end
run() -- every anchor checked, nothing written yet
if not false then return "CHECK ONLY:\n" .. table.concat(log, "\n") end
DRY, log = false, {}
run()
return table.concat(log, "\n")
