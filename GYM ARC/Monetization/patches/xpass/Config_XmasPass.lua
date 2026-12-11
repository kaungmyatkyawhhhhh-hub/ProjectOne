-- XmasPass (9 Dec 2026, payer-conversion; owner said "Yes, build it" to the CHRISTMAS PASS, vault proposal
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
