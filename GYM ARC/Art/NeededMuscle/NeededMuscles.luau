-- NeededMuscles (10 Dec 2026, owner-approved core-loop feature NEEDED MUSCLE; worker lift-fx). ReplicatedStorage.Shared.
-- The NEXT card's "NEEDS CORE, SHOULDERS" as a mini-goal: training a machine that works a needed group pays Bonus (x1.25)
-- EXP while it's needed. The groups are the SAME rule as ProgressClient's card (refresh: spurtProgress -> missingGroups ->
-- needsText, with the Hall of Fame goal after the last alter): at most NEEDS_SHOWN groups, each at least BEHIND under the
-- best group. Server: MachineService multiplies the rep's EXP by NeededMuscles.Bonus(data, machine). Client: the card's own
-- player attribute "SpurtNeeds" ("CORE, SHOULDERS") is the same list (NeededMuscles.FromText reads it back) for the gold
-- station outline, the "+25% NEEDED" line and the body glow.
-- Keep in step with ProgressClient's missingGroups / needsText (10 Nov tie order: equal shares keep the groups' order).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Muscles = require(Config.Muscles)
local Machines = require(Config.Machines)
local GrowthSpurts = require(Config.GrowthSpurts)
local Alters = require(Config.Alters)
local HallOfFame = require(Config.HallOfFame)
local Onboarding = require(Config.Onboarding)

local NeededMuscles = {}
NeededMuscles.Bonus = 1.25        -- x EXP on a machine that trains a needed group
NeededMuscles.BonusText = "+25% NEEDED"
local NEEDS_SHOWN = 2             -- = ProgressClient NEEDS_SHOWN
local BEHIND = 0.15               -- = ProgressClient BEHIND

local function spurtProgress(data)
	local trainable = Machines.TrainableMuscles(data.growthSpurts)
	local progress = GrowthSpurts.Progress(data, Muscles.Groups, trainable)
	if progress.maxed then
		progress = Alters.Progress(data, Muscles.Groups, trainable)
		progress.alter = true
		progress.maxed = progress.locked
	end
	return progress
end

local function missingGroups(progress)
	local list = {}
	if progress.maxed or progress.ready then return list end
	for index, group in ipairs(Muscles.Groups) do
		local level = progress.groups[group.id] or 0
		if level < progress.required then table.insert(list, { group = group, share = level / math.max(progress.required, 1), index = index }) end
	end
	table.sort(list, function(a, b)
		if math.abs(a.share - b.share) > 1e-6 then return a.share < b.share end
		return a.index < b.index
	end)
	return list
end

-- (kid sims, 10 Dec: a second pointer next to the tutorial's guide arrow) off until the tutorial is done
function NeededMuscles.TutorialDone(data): boolean
	local step = type(data) == "table" and type(data.onboarding) == "table" and tonumber(data.onboarding.tutorialStep) or Onboarding.Done
	return step >= Onboarding.Done
end

-- the needed group ids, furthest behind first ({} = none named; none in the tutorial)
function NeededMuscles.Groups(data): { string }
	local out = {}
	if type(data) ~= "table" or type(data.muscles) ~= "table" or not NeededMuscles.TutorialDone(data) then return out end
	local ok, progress = pcall(spurtProgress, data)
	if not ok or type(progress) ~= "table" then return out end
	local hallReady = HallOfFame.CanEnter(data) and progress.alter and progress.maxed
	local hof = if progress.alter and progress.maxed and not hallReady and HallOfFame.Training(data) then HallOfFame.GoalProgress(data) else nil
	local goal = hof or progress
	local missing = missingGroups(goal)
	local best = 0
	for _, group in ipairs(Muscles.Groups) do best = math.max(best, math.min((goal.groups[group.id] or 0) / math.max(goal.required, 1), 1)) end
	for _, item in ipairs(missing) do
		if #out < NEEDS_SHOWN and item.share <= best - BEHIND then table.insert(out, item.group.id) end
	end
	return out
end

-- the card's text ("CORE, SHOULDERS") back to group ids
function NeededMuscles.FromText(text: any): { string }
	local out = {}
	if type(text) ~= "string" or text == "" then return out end
	for word in string.gmatch(text, "[^,]+") do
		local name = string.upper((string.gsub(word, "^%s*(.-)%s*$", "%1")))
		for _, group in ipairs(Muscles.Groups) do
			if string.upper(group.name) == name or string.upper(group.id) == name then table.insert(out, group.id) break end
		end
	end
	return out
end

-- does this machine train any of these groups (main or a real secondary muscle: share >= Machines.GoalShare, the Train-next
-- window's rule)?
function NeededMuscles.Helps(machine, groupIds: { string }): boolean
	if type(machine) ~= "table" or type(machine.muscles) ~= "table" or machine.trains == "Stamina" or #groupIds == 0 then return false end
	for _, entry in ipairs(machine.muscles) do
		if (entry.share or 1) >= Machines.GoalShare then
			local muscle = Muscles.ById[entry.id]
			if muscle and table.find(groupIds, muscle.group) then return true end
		end
	end
	return false
end

-- the server's multiplier for a rep on `machine`
function NeededMuscles.BonusFor(data, machine): number
	if type(machine) ~= "table" or machine.trains == "Stamina" then return 1 end
	return if NeededMuscles.Helps(machine, NeededMuscles.Groups(data)) then NeededMuscles.Bonus else 1
end

return NeededMuscles
