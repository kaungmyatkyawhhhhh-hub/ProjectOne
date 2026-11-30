-- LiftRanks (30 Nov 2026, late game + competition; owner after playing Silver's Gym: "they always have a rank and its on
-- leaderstats", "it feels boring during the end game ... no competition"). ONE number every player owns and everyone
-- sees: the TOTAL = best squat + best bench + best deadlift, in lb. It never drops (a Growth Spurt, an alter and the Hall
-- of Fame reset muscles, never a lift record). The TOTAL puts you on a ladder of ten ranks; each rank has a drawn logo
-- (over your head, beside your name in the player list) and a buff that stays on for good.
--   * a lift's best = the heaviest weight ever lifted on the lift's own machines (Family: the machine's id or its `base`),
--     read from the save's data.machines[id].best, so players from before this update get their rank on their next join;
--   * Server/LiftRankService works it out and sets the player attributes LiftTotal, LiftRank, LiftSquat, LiftBench,
--     LiftDeadlift (only the server sets them); Client/LiftRankClient draws the tag, the RANKS window and the rank-up moment.
-- Thresholds sit just under what each gym's top weights add up to, so every gym hands out a rank:
--   Growth Spurt 2 = 505, Growth Spurt 6 = 755, Starter top 1,225, Pro top 1,785, Powerlifting top 2,345, Gem Mine top
--   2,905, then the Plate Forge's tiers (Silver plates about 3,490, Platinum about 4,370, Diamond 4,659 = the most today).
local LiftRanks = {}

LiftRanks.Lifts = { "Squat", "Bench", "Deadlift" }
LiftRanks.LiftNames = { Squat = "SQUAT", Bench = "BENCH", Deadlift = "DEADLIFT" }
-- the machines of each lift: a machine counts when its id or its `base` is one of these (Pro / Comp / Gem copies, monolifts)
LiftRanks.Family = { SquatRack = "Squat", FlatBench = "Bench", Deadlift = "Deadlift" }
-- where to send a player whose lift is still 0 (Shared/GoTo machine ids, the starter gym's own)
LiftRanks.StarterMachine = { Squat = "SquatRack", Bench = "FlatBench", Deadlift = "Deadlift" }

-- total = lb needed; gains / coins = the buff (added with the other boosts in BoostService, under its caps);
-- color = the rank's word in lists; image = the drawn logo (vault GYM ARC/Art/RankLogos); shout = everyone in the
-- server gets a toast when a player reaches it
LiftRanks.Ranks = {
	{ id = "Tiny", name = "TINY", total = 0, gains = 0, coins = 0, color = "#AEB6C4", image = "" },
	{ id = "Rookie", name = "ROOKIE", total = 250, gains = 0.03, coins = 0, color = "#7FD36B", image = "" },
	{ id = "GymRat", name = "GYM RAT", total = 500, gains = 0.05, coins = 0.03, color = "#4FC3F7", image = "" },
	{ id = "HeavyHitter", name = "HEAVY HITTER", total = 750, gains = 0.08, coins = 0.05, color = "#FF9A3D", image = "", shout = true },
	{ id = "Powerhouse", name = "POWERHOUSE", total = 1200, gains = 0.10, coins = 0.08, color = "#FFD23F", image = "", shout = true },
	{ id = "Juggernaut", name = "JUGGERNAUT", total = 1750, gains = 0.15, coins = 0.10, color = "#FF5A4F", image = "", shout = true },
	{ id = "BarBender", name = "BAR BENDER", total = 2300, gains = 0.20, coins = 0.15, color = "#C77DFF", image = "", shout = true },
	{ id = "Goliath", name = "GOLIATH", total = 2900, gains = 0.25, coins = 0.20, color = "#FF4FA3", image = "", shout = true },
	{ id = "WorldBreaker", name = "WORLD BREAKER", total = 3450, gains = 0.35, coins = 0.25, color = "#5CF2E0", image = "", shout = true },
	{ id = "GymGod", name = "GYM GOD", total = 4300, gains = 0.50, coins = 0.40, color = "#FFF1A8", image = "", shout = true },
}
for index, rank in ipairs(LiftRanks.Ranks) do rank.index = index end

-- the lift a machine counts for ("Squat" / "Bench" / "Deadlift"), or nil
function LiftRanks.LiftOf(machine): string?
	if type(machine) ~= "table" then return nil end
	return LiftRanks.Family[machine.base or machine.id] or LiftRanks.Family[machine.id]
end

-- { Squat = lb, Bench = lb, Deadlift = lb }, total: the heaviest weight ever lifted on each lift's machines.
-- machinesList = Config/Machines.List. A machine counts once the player did a rep on it (machinesUsed) or has a record.
function LiftRanks.Bests(data, machinesList): ({ [string]: number }, number)
	local bests = { Squat = 0, Bench = 0, Deadlift = 0 }
	local machines = type(data) == "table" and type(data.machines) == "table" and data.machines or {}
	local used = type(data) == "table" and type(data.machinesUsed) == "table" and data.machinesUsed or {}
	for _, machine in ipairs(machinesList) do
		local lift = LiftRanks.LiftOf(machine)
		local progress = lift and machines[machine.id]
		local index = type(progress) == "table" and tonumber(progress.best) or nil
		if lift and not index and (used[machine.id] or used[machine.base or ""]) then index = 1 end -- (a first rep sets no `best`)
		local tier = index and machine.tiers[index]
		local weight = tier and not tier.unit and not tier.label and tonumber(tier.weight) or 0
		if lift and weight > bests[lift] then bests[lift] = weight end
	end
	return bests, bests.Squat + bests.Bench + bests.Deadlift
end

-- the rank a TOTAL earns: index, rank
function LiftRanks.RankFor(total: number): (number, any)
	local index = 1
	for i, rank in ipairs(LiftRanks.Ranks) do
		if (tonumber(total) or 0) >= rank.total then index = i end
	end
	return index, LiftRanks.Ranks[index]
end

function LiftRanks.Get(index: any)
	return LiftRanks.Ranks[math.clamp(math.floor(tonumber(index) or 1), 1, #LiftRanks.Ranks)]
end

function LiftRanks.Color(index: any): Color3
	return Color3.fromHex(LiftRanks.Get(index).color)
end

-- "+15% GAINS  +10% COINS" ("NO BUFF YET" for the first rank)
function LiftRanks.BuffText(rank): string
	local parts = {}
	if rank.gains > 0 then table.insert(parts, "+" .. math.floor(rank.gains * 100 + 0.5) .. "% GAINS") end
	if rank.coins > 0 then table.insert(parts, "+" .. math.floor(rank.coins * 100 + 0.5) .. "% COINS") end
	return if #parts > 0 then table.concat(parts, "   ") else "NO BUFF YET"
end

-- "2,345"
function LiftRanks.Commas(n: number): string
	local text = tostring(math.floor(tonumber(n) or 0))
	local out = text:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- self-check: the ladder only goes up, and so do its buffs
for i = 2, #LiftRanks.Ranks do
	local a, b = LiftRanks.Ranks[i - 1], LiftRanks.Ranks[i]
	assert(b.total > a.total and b.gains >= a.gains and b.coins >= a.coins, "[LiftRanks] rank " .. i .. " is out of order")
end

return LiftRanks
