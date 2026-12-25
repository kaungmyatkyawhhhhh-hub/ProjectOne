-- FirstMinute (after Christmas, money-system): the new first minute. Server and client read the same rules here.
--  * WHO: FirstMinute_Share (LiveConfig, Creator Hub > Configs) = 0, 50 or 100: the share of NEW players with the new start.
--    PlayerData calls Assign at join, before anything else sees the save. While it is 50 a player keeps their group for
--    good (saved: onboarding.start = "new" / "old"). 0 = everybody who hasn't grown gets the old start at their next join,
--    100 = the new one. A save that ever grew, or lifted before it got the new start, never changes.
--  * GROWTH SPURT 1 = Reps reps on any machine: stats.totalReps, which only the server raises (one per accepted rep), so
--    the weight, boosts and genes don't matter and nothing can be skipped. Growth Spurts 2 to 25 don't come through here.
--  * COINS: a brand-new player's coins come in one piece at Ned's win (NedCoins). It is the same money as before, moved:
--    Ned 250 + the bar's 25/50/75/90% 400 + the fill-the-bar gift 100 + 250 of the finish bonus (750 -> 500).
--    Real coins earned before that (a set, a milestone) are added at once and seen at Ned's win too, so the counter shows more
--    than 1,000. Until then TopBarClient keeps the coin counter away (HideCoins).
local FirstMinute = {}

FirstMinute.ShareKey = "FirstMinute_Share"
FirstMinute.Reps = 10
FirstMinute.NedReps = 8 -- (= FirstRace.Goal)
FirstMinute.NedCoins = 1000
FirstMinute.FinishCoins = 500
FirstMinute.Rolls = 3 -- (the free trainer rolls of 25 / 50 / 75%, paid at the end of the tutorial instead)

local function reps(data): number
	return type(data.stats) == "table" and tonumber(data.stats.totalReps) or 0
end

-- a save that never grew (no spurt, alter or Hall of Fame star, now or before)
function FirstMinute.NeverGrew(data): boolean
	if type(data) ~= "table" or type(data.onboarding) ~= "table" then return false end
	local fame, alter = data.fame, data.alter
	return (tonumber(data.growthSpurts) or 0) == 0 and not data.onboarding.grown
		and not (type(fame) == "table" and (tonumber(fame.stars) or 0) > 0)
		and not (type(alter) == "table" and (tonumber(alter.highest) or 0) > 0)
end

-- (first growth, 26 Dec) at join: a save without one rep, while the first growth's switch is on, keeps the stock body until Growth Spurt 1
-- (Muscles.GrowthLook). It wears that body already, so the mark never makes anybody smaller, whenever and on whatever server they began.
function FirstMinute.MarkBody(data)
	if require(script.Parent.GrowthSpurts).FirstGrowthSince and require(script.Parent.GrowthSpurts).FirstGrowthSince()
		and FirstMinute.NeverGrew(data) and reps(data) == 0 then data.onboarding.size0 = true end
end

-- 0..99, fixed for a player
function FirstMinute.Bucket(userId: number): number
	return (math.floor(userId) * 7919 + 37) % 100
end

-- the group at join. share = nil: the live number hasn't arrived (nothing is decided or saved). Returns the name for the
-- analytics: "new", "old", "off" (joined while the share was 0), "mixed" (began before or outside the split, or moved by the switch: leave them out of the comparison), "unknown", or nil (grew before)
function FirstMinute.Assign(data, userId: number, share: number?): string?
	if not FirstMinute.NeverGrew(data) then return if type(data) == "table" and type(data.onboarding) == "table" then FirstMinute.Label(data) else nil end
	local o = data.onboarding
	if not share then
		if o.start then return FirstMinute.Label(data) end
		o.startMixed = true -- (began outside the split: a later visit must not count for a group)
		return "unknown"
	end
	local brandNew = reps(data) == 0 and (tonumber(o.tutorialStep) or 100) <= 1
	if not o.start and not brandNew then o.startMixed = true end -- (a save from before this update)
	local want
	if not brandNew and o.start ~= "new" then want = "old" -- (26 Dec: a save that already lifted never gets the new start, whatever the share)
	elseif share <= 0 then want = "old"
	elseif share >= 100 then want = "new"
	elseif o.startKept then want = o.start
	else
		if o.start then o.startMixed = true end -- (began before the split was on)
		want = if FirstMinute.Bucket(userId) < share then "new" else "old"
		o.startKept = true
	end
	if o.start and o.start ~= want then o.startMixed = true end
	if not o.start and want == "new" and brandNew then o.startFresh = true end
	o.start = want
	return FirstMinute.Label(data)
end

function FirstMinute.Label(data): string?
	local o = data.onboarding
	return if o.startMixed then "mixed" elseif o.start == "old" and not o.startKept then "off" else o.start
end

-- in the new start and not grown yet: Growth Spurt 1 counts reps
function FirstMinute.Is(data): boolean
	return type(data) == "table" and type(data.onboarding) == "table" and data.onboarding.start == "new" and FirstMinute.NeverGrew(data)
end

-- a brand-new player of the new start (also after growing): coins at Ned, no 25 / 50 / 75% rewards on the first bar
function FirstMinute.Fresh(data): boolean
	local o = type(data) == "table" and data.onboarding
	return type(o) == "table" and o.start == "new" and o.startFresh == true
end

-- (server) the player attribute FirstReps = the reps that count, set at the join and after every accepted rep. It goes on after 10.
-- Only in the new start and up to Growth Spurt 1
function FirstMinute.ShowReps(player, data)
	local on = type(data) == "table" and type(data.onboarding) == "table" and data.onboarding.start == "new" and (tonumber(data.growthSpurts) or 0) <= 1
	player:SetAttribute("FirstReps", if on then reps(data) else nil)
end

-- (server) grown and Ned not beaten yet, in the new start: his race may begin
function FirstMinute.NedNext(data): boolean
	return type(data) == "table" and type(data.onboarding) == "table" and data.onboarding.start == "new"
		and (tonumber(data.growthSpurts) or 0) >= 1 and (tonumber(data.stats and data.stats.beatNed) or 0) < 1
end

-- the coin counter waits for Ned's win (never longer than Growth Spurt 2, the end of the tutorial, or onboarding's flag
-- firstOver: the first minute ended without him)
function FirstMinute.HideCoins(data): boolean
	return FirstMinute.Fresh(data) and not data.onboarding.firstOver and (tonumber(data.stats and data.stats.beatNed) or 0) < 1
		and (tonumber(data.growthSpurts) or 0) < 2 and (tonumber(data.onboarding.tutorialStep) or 100) < 100
end

function FirstMinute.Count(data): number
	return math.min(FirstMinute.Reps, reps(data))
end

-- the same table GrowthSpurts.Progress gives. `reps` / `needReps`: GrowthSpurts.Amounts reads them, so every bar shows
-- reps / 10. Every group stands at the same number, so nothing is "missing" and no muscle is named.
function FirstMinute.Progress(data, groups)
	local n, need = FirstMinute.Count(data), FirstMinute.Reps
	local out = { required = need, met = if n >= need then #groups else 0, total = #groups, groups = {}, maxed = false,
		overflowLevel = need, ready = n >= need, reps = n, needReps = need }
	for _, group in ipairs(groups) do out.groups[group.id] = n end
	return out
end

-- (client) what the finish bonus really pays, for the words on screen
function FirstMinute.FinishBonus(data, normal: number?): number?
	return if type(data) == "table" and (FirstMinute.Fresh(data) or data.onboarding.nedPaid) then FirstMinute.FinishCoins else normal
end

return FirstMinute
