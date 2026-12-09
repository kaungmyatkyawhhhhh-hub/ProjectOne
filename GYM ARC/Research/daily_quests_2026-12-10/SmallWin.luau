-- SmallWin (10 Dec 2026, batch 3: NEXT SMALL WIN; Batch 3 small win). The NEXT card's second line (ProgressClient
-- stripNeeds) sometimes names the nearest reward instead of nothing: "12 REPS: FREE ROLL", "30 REPS: NEW PLATE",
-- "8 REPS: QUEST DONE", "BLIZZARD IN 2:10". Text in the existing card only: no new card, no popup, no sound.
-- Rules (owner: "new features = not always good ... overstimulate"; kid sims Calc/2026-12-10 Batch 3 kid sims.md):
--   * only the soonest reward, and only when it is <= Within s away at the player's OWN pace (reps measured here)
--   * a pick holds >= Hold s (no flicker between candidates); its number counts down live
--   * never in the tutorial or the first QuietStart s of a session; hidden while a moment / top card / popup is up
--   * ProgressClient decides when the line is free: walking, the needs text wins (where to go); on a machine that trains
--     what is needed (or with nothing needed) the small win may show. "LEGS FULL · TRAIN CHEST" always wins.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local ClientData = require(Shared.ClientData)
local UIBus = require(Shared.UI.UIBus)

local SmallWin = {}
SmallWin.Within = 180
SmallWin.Hold = 20
SmallWin.QuietStart = 180
local bootAt = os.clock()

local PlateTiers, DailyQuests, GrowthSpurts, Advent = nil, nil, nil, nil
local function lazy()
	if PlateTiers then return end
	PlateTiers = require(Config.PlateTiers)
	DailyQuests = require(Config.DailyQuests)
	GrowthSpurts = require(Config.GrowthSpurts)
	local ok, a = pcall(require, Config.Advent)
	Advent = if ok and type(a) == "table" then a else false
end

-- the spurt bar as the card shows it (ProgressClient refresh)
local spurt = { have = 0, need = 0, on = false }
function SmallWin.SetSpurt(have: number, need: number, on: boolean)
	spurt.have, spurt.need, spurt.on = tonumber(have) or 0, tonumber(need) or 0, on == true
end

-- the player's own pace: what one rep adds, smoothed over the last reps (the server's data lands a moment after the rep,
-- so single samples jump; the average evens it out)
local per = { total = nil, have = nil, quests = {} }
local repSec = nil
local last = nil
local function ema(old: number?, x: number): number
	if old == nil then return x end
	return old * 0.75 + x * 0.25
end
local function openQuests(data)
	local out = {}
	local dq = type(data) == "table" and data.dailyQuests
	if type(dq) == "table" and type(dq.list) == "table" then
		for _, e in ipairs(dq.list) do
			if type(e) == "table" and e.id and not e.done and not e.claimed then out[e.id] = tonumber(e.progress) or 0 end
		end
	end
	return out
end
local function sample()
	lazy()
	local data = ClientData.Get()
	if type(data) ~= "table" then return end
	local now = os.clock()
	local total = PlateTiers.TotalOf(data)
	local quests = openQuests(data)
	if last then
		local dt = now - last.t
		if dt > 0.3 and dt < 8 then repSec = math.clamp(ema(repSec, dt), 0.8, 5) end
		local dTotal = total - last.total
		if dTotal >= 0 then per.total = ema(per.total, dTotal) end
		local dHave = spurt.have - last.have
		if dHave >= 0 then per.have = ema(per.have, dHave) else per.have = nil end -- (a new spurt starts the bar over)
		for id, p in pairs(quests) do
			local before = last.quests[id]
			if before and p >= before then per.quests[id] = ema(per.quests[id], p - before) end
		end
	end
	last = { t = now, total = total, have = spurt.have, quests = quests }
end
UIBus.TutorialRep.Event:Connect(sample) -- (MachineClient fires it on every local rep, not only in the tutorial)

local function repsTo(remaining: number, rate: number?): number?
	if not rate or rate <= 1e-6 or remaining <= 0 then return nil end
	return math.max(1, math.ceil(remaining / rate))
end
local function repsWord(n: number): string
	return n .. (if n == 1 then " REP" else " REPS")
end

local function candidates(data)
	lazy()
	local list = {}
	local pace = (repSec or 1.7) * 1.3 -- (a set's rest counted in)
	-- the next free trainer roll: the next quarter of the Growth Spurt bar that pays one (GrowthSpurts.MilestoneRolls)
	if spurt.on and spurt.need > 0 then
		local share = spurt.have / spurt.need
		for _, pct in ipairs(GrowthSpurts.Milestones or {}) do
			if share < pct / 100 then
				if (GrowthSpurts.MilestoneRolls or {})[pct] then
					local reps = repsTo(pct / 100 * spurt.need - spurt.have, per.have)
					if reps then table.insert(list, { kind = "roll", secs = reps * pace, text = repsWord(reps) .. ": FREE ROLL" }) end
				end
				break
			end
		end
	end
	-- the next plate tier (its EXP gate; the Plate Shop sells it then)
	local owned = PlateTiers.Owned(data)
	if owned < (PlateTiers.Count or 0) then
		local reps = repsTo(PlateTiers.BuyNeedExp(owned + 1) - PlateTiers.TotalOf(data), per.total)
		if reps then table.insert(list, { kind = "plate", secs = reps * pace, text = repsWord(reps) .. ": NEW PLATE" }) end
	end
	-- a daily quest the reps are filling right now
	local dq = data.dailyQuests
	if type(dq) == "table" and type(dq.list) == "table" then
		for _, e in ipairs(dq.list) do
			local quest = type(e) == "table" and DailyQuests.ById[e.id]
			if quest and not e.done and not e.claimed then
				local count = if DailyQuests.CountOf then DailyQuests.CountOf(quest, e) else quest.count
				local reps = repsTo(count - (tonumber(e.progress) or 0), per.quests[e.id])
				if reps then table.insert(list, { kind = "quest:" .. tostring(e.id), secs = reps * pace, text = repsWord(reps) .. ": QUEST DONE" }) end
			end
		end
	end
	-- the next Blizzard (Christmas only; BlizzardClient's own chip takes over at 15 s)
	if Advent and Advent.Active and Advent.Active(Players.LocalPlayer) then
		local ends, nextAt = ReplicatedStorage:GetAttribute("BlizzardEnds"), ReplicatedStorage:GetAttribute("BlizzardNext")
		local now = Workspace:GetServerTimeNow()
		local storming = type(ends) == "number" and now < ends
		if not storming and type(nextAt) == "number" then
			local secs = nextAt - now
			if secs > 15 then
				local s = math.floor(secs)
				table.insert(list, { kind = "blizzard", secs = secs, text = string.format("BLIZZARD IN %d:%02d", s // 60, s % 60) })
			end
		end
	end
	return list
end

local pick = nil -- { kind, since }
local function choose(list)
	local best = nil
	for _, c in ipairs(list) do
		if c.secs <= SmallWin.Within and (not best or c.secs < best.secs) then best = c end
	end
	if not best then pick = nil return nil end
	if pick then
		for _, c in ipairs(list) do
			if c.kind == pick.kind and c.secs <= SmallWin.Within then
				if os.clock() - pick.since < SmallWin.Hold then return c end
				break
			end
		end
	end
	if not pick or pick.kind ~= best.kind then pick = { kind = best.kind, since = os.clock() } end
	return best
end

function SmallWin.Text(data, useful: boolean): string?
	if not useful or type(data) ~= "table" then return nil end
	if os.clock() - bootAt < SmallWin.QuietStart or UIBus.InTutorial() or UIBus.MomentBusy() then return nil end
	local c = choose(candidates(data))
	return c and c.text or nil
end

-- the line: ProgressClient sets its own text first, then Apply may put the small win over it (and remembers what to put
-- back). A 1 s tick keeps the number live between refreshes and gives the line back when the win is gone.
local label: TextLabel? = nil
local shown = nil -- { text, default, defaultColor, color, useful }
function SmallWin.Attach(line: TextLabel)
	label = line
end
function SmallWin.Apply(data, useful: boolean, color: Color3)
	if not label then return end
	local text = SmallWin.Text(data, useful)
	if text then
		shown = { text = text, default = label.Text, defaultColor = label.TextColor3, color = color, useful = useful }
		label.Text, label.TextColor3 = text, color
	else
		shown = nil
	end
end
task.spawn(function()
	while true do
		task.wait(1)
		if label and shown and label.Text == shown.text then
			local text = SmallWin.Text(ClientData.Get(), shown.useful)
			if text then
				if text ~= shown.text then label.Text, shown.text = text, text end
			else
				label.Text, label.TextColor3 = shown.default, shown.defaultColor
				shown = nil
			end
		end
	end
end)

return SmallWin
