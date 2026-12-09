-- Slower muscle look v4 (10 Dec 2026, founder OK). Apply when the lock comes (after post-hof's EXP bank).
-- Visual only. Stats / posing / arm wrestling / boards keep LooksFromLevels + LookG.
-- Re-read post-hof's EXP change first: if EXP no longer resets at a spurt / alter, set Muscles.LookCurveCumulative = true
-- (the stage share then counts from the previous goal's EXP).

---------------------------------------------------------------- Config.Muscles (after LookG)
-- (owner, 10 Dec: "muscles look very jacked quickly") the DRAWN size follows the whole journey: x = stages done (Growth
-- Spurts 1..6, then 6 + alters done) + this stage's share of its goal; F(x) through the founder's points; GS1 10% head start
-- ... Alter 25 = today's full look. Past a goal the mass monster part shows as before, scaled by F. From Alter 25 done on:
-- today's look exactly.
Muscles.LookCurve = { { 0, 0 }, { 1, 0.10 }, { 5, 0.20 }, { 6, 0.25 }, { 11, 0.40 }, { 16, 0.60 }, { 21, 0.80 }, { 26, 0.90 }, { 31, 1.0 } }
Muscles.LookCurveCumulative = false -- true once EXP never resets at a spurt / alter (post-hof EXP bank)
function Muscles.CurveShare(x: number): number
	local pts = Muscles.LookCurve
	if x <= pts[1][1] then return pts[1][2] end
	for i = 2, #pts do
		local a, b = pts[i - 1], pts[i]
		if x <= b[1] then return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1]) end
	end
	return pts[#pts][2]
end
function Muscles.StagesDone(data): number
	local GrowthSpurts = require(script.Parent.GrowthSpurts)
	local spurts = type(data) == "table" and tonumber(data.growthSpurts) or 0
	if not GrowthSpurts.IsMaxed(spurts) then return spurts end
	local alter = type(data) == "table" and data.alter
	local highest = type(alter) == "table" and tonumber(alter.highest) or 0
	return GrowthSpurts.MaxSpurts() + highest
end
-- the goal level of the stage just finished (0 at the start), for the cumulative EXP model
local function previousGoal(data): number
	local GrowthSpurts = require(script.Parent.GrowthSpurts)
	local spurts = tonumber(data.growthSpurts) or 0
	if not GrowthSpurts.IsMaxed(spurts) then return if spurts > 0 then GrowthSpurts.GetGoal(spurts - 1) else 0 end
	local highest = type(data.alter) == "table" and tonumber(data.alter.highest) or 0
	if highest <= 0 then return GrowthSpurts.GetGoal(GrowthSpurts.MaxSpurts() - 1) end
	return require(script.Parent.Alters).Goal(highest)
end
-- x on the curve (nil = today's look: made-up NPC data or Alter 25+ done), and each muscle's LookG
function Muscles.CurveX(levels, goalLevel: number, alter: any, data): (number?, { [string]: number }?)
	if type(data) ~= "table" or type(data.lookGoal) == "number" then return nil, nil end
	local done = Muscles.StagesDone(data)
	if done >= Muscles.LookCurve[#Muscles.LookCurve][1] then return nil, nil end
	local prev = if Muscles.LookCurveCumulative then Muscles.CumXp(previousGoal(data)) else 0
	local goalXp = math.max(Muscles.CumXp(math.max(goalLevel, 1)) - prev, 1)
	local gs, shares, sum = {}, {}, 0
	for _, muscle in ipairs(Muscles.List) do
		local level = levels[muscle.id] or 0
		gs[muscle.id] = Muscles.LookG(muscle.id, level, goalLevel, alter)
		local share = math.clamp((Muscles.CumXp(math.max(level, 0)) - prev) / goalXp, 0, 1)
		shares[muscle.id] = share
		sum += share
	end
	return done + sum / #Muscles.List, gs, shares, done
end
function Muscles.DrawLooksFromLevels(levels, goalLevel: number, alter: any, data): { [string]: number }
	local x, gs, shares, done = Muscles.CurveX(levels, goalLevel, alter, data)
	if not x then return Muscles.LooksFromLevels(levels, goalLevel, alter, Muscles.LookFloor(data)) end
	local looks = {}
	for _, muscle in ipairs(Muscles.List) do
		local g = gs[muscle.id]
		local f = Muscles.CurveShare(done + shares[muscle.id])
		looks[muscle.id] = if g <= 1 then f else f * g -- past the goal: the mass monster part as before, scaled
	end
	return looks
end

---------------------------------------------------------------- BodyService
-- (a) MuscleG publish (line ~120): BodyService.EncodeLevels(levelsOf(data), goal, alter, Muscles.LookFloor(data))
--     -> encode Muscles.DrawLooksFromLevels(levelsOf(data), goal, alter, data)
function BodyService.EncodeDrawn(data)
	local goal, alter = goalOf(data)
	local shown = Muscles.DrawLooksFromLevels(levelsOf(data), goal, alter, data)
	local parts = {}
	for index, muscle in ipairs(Muscles.List) do parts[index] = string.format("%.3f", shown[muscle.id]) end
	return table.concat(parts, ",")
end
-- (b) WidthFactors: proportions, not widths (owner, 10 Dec: "height can make ur muscles look longer = look smaller").
-- girth/height R(x) = 1 + (R_top - 1) F(x), monotonic; width = s R / M(g) (+ today's monster widening, which grows with s).
-- At a spurt x stays, so the ratio stays and the width rises with the height. Alter 25+: today's formula.
local StagesConfig = require(Shared.Config.BodyStages)
local GIRTH = { shoulders = { "UpperTorso", "X" }, depth = { "UpperTorso", "Z" }, hips = { "LowerTorso", "X" }, arms = { "RightUpperArm", "X" }, legs = { "RightUpperLeg", "X" } }
local girthTable = {}
local function girthAt(region: string, g: number): number
	local list = girthTable[region]
	if not list then
		list = {}
		local spec = GIRTH[region]
		for _, r in ipairs(StagesConfig.Regions) do
			if r.part == spec[1] then
				for _, st in ipairs(r.stages) do
					if type(st.g) == "number" and st.g <= 1 then
						local w = 0
						for _, ob in pairs(st.objects) do if ob.size then w = math.max(w, ob.size[spec[2]]) end end
						if w > 0 then table.insert(list, { st.g, w }) end
					end
				end
			end
		end
		table.sort(list, function(a, b) return a[1] < b[1] end)
		girthTable[region] = list
	end
	if #list < 2 then return 1 end
	g = math.clamp(g, list[1][1], list[#list][1])
	for i = 2, #list do
		local a, b = list[i - 1], list[i]
		if g <= b[1] then return (a[2] + (b[2] - a[2]) * (g - a[1]) / math.max(b[1] - a[1], 1e-6)) / list[1][2] end
	end
	return list[#list][2] / list[1][2]
end
-- inside WidthFactors, after p, m:
--   local x = Muscles.CurveX(levels, goal, alter, data)   -- nil = today's formula
--   local sTop = (GrowthSpurts.MaxHeightInches + GrowthSpurts.AlterInches * (Muscles.LookCurve[#Muscles.LookCurve][1] - GrowthSpurts.MaxSpurts())) / GrowthSpurts.GetHeight(0)
--   for each region:
--     local k = W.Skinny[region] + (W.Maxed[region] - W.Skinny[region]) * p
--     local kMon = k + (W.MassMonster[region] - k) * m * (legs share as now)
--     local f
--     if x then
--       local F = Muscles.CurveShare(x)
--       local rTop = (1 + W.Maxed[region] * (sTop - 1)) / sTop * girthAt(region, 1)
--       f = s * (1 + (rTop - 1) * F) / girthAt(region, F) + (kMon - k) * (s - 1)
--     else
--       f = 1 + kMon * (s - 1)
--     end
--     factors[region] = math.floor(f / W.Step + 0.5) * W.Step

---------------------------------------------------------------- MuscleClient myTargets (line 79)
--   return Muscles.DrawLooksFromLevels(levels, goal, alter, data), data
