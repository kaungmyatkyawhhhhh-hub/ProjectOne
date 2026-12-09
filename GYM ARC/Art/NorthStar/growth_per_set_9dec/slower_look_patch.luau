-- Slower muscle look (10 Dec 2026, founder OK v3). Insert into Config.Muscles after LookG.
-- Visual only: BodyService MuscleG publish (line ~120), BodyService.WidthFactors (line ~275), MuscleClient myTargets (line 79)
-- call DrawLooksFromLevels instead of LooksFromLevels(..., LookFloor(data)). Stats/posing/arm wrestling/boards untouched.

-- (owner, 10 Dec: "muscles look very jacked quickly") the DRAWN size follows the whole journey, not only the current
-- goal: x = stages done (Growth Spurts 1..6, then 6 + alters done) + this stage's share of its goal; F(x) through these
-- points (founder: GS1 10% head start ... Alter 25 = today's full look). Past a goal the mass monster part shows as before,
-- scaled by F. From Alter 25 done on: exactly today's look.
Muscles.LookCurve = { { 0, 0 }, { 1, 0.10 }, { 5, 0.20 }, { 6, 0.25 }, { 11, 0.40 }, { 16, 0.60 }, { 21, 0.80 }, { 26, 0.90 }, { 31, 1.0 } }
function Muscles.CurveShare(x: number): number
	local pts = Muscles.LookCurve
	if x <= pts[1][1] then return pts[1][2] end
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		if x <= b[1] then return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1]) end
	end
	return pts[#pts][2]
end
-- stages done: Growth Spurts, then the alters on top (the alter ladder starts at the last spurt)
function Muscles.StagesDone(data): number
	local GrowthSpurts = require(script.Parent.GrowthSpurts)
	local spurts = type(data) == "table" and tonumber(data.growthSpurts) or 0
	if not GrowthSpurts.IsMaxed(spurts) then return spurts end
	local alter = type(data) == "table" and data.alter
	local highest = type(alter) == "table" and tonumber(alter.highest) or 0
	return GrowthSpurts.MaxSpurts() + highest
end
function Muscles.DrawLooksFromLevels(levels: { [string]: number }, goalLevel: number, alter: any, data): { [string]: number }
	local today = Muscles.LooksFromLevels(levels, goalLevel, alter, Muscles.LookFloor(data))
	-- made-up NPC data (lookGoal) and maxed players (Alter 25+ done): today's look exactly
	if type(data) ~= "table" or type(data.lookGoal) == "number" then return today end
	local done = Muscles.StagesDone(data)
	local last = Muscles.LookCurve[#Muscles.LookCurve][1]
	if done >= last then return today end
	local looks = {}
	for _, muscle in ipairs(Muscles.List) do
		local g = Muscles.LookG(muscle.id, levels[muscle.id] or 0, goalLevel, alter)
		local share = Muscles.CurveShare(done + math.clamp(g, 0, 1))
		looks[muscle.id] = if g <= 1 then share else share * g
	end
	return looks
end
