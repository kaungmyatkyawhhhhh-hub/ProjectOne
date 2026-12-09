-- patch_daily_quests_v1 (10 Dec, Boredom + 1k CCU study fix #5): extend the EXISTING daily systems, no second system.
--   * Config.DailyQuests: a new kid quest "Lift N LB total" (type liftLb: the weight of every rep added up). Its target
--     follows the player's lift TOTAL (Ranks), x13, 2 significant digits, at least 500 LB (entry.target, set when picked).
--     Helpers CountOf / TextOf / TargetFor (server + client share them).
--   * Config.Economy: Economy.WeekTrainers + Economy.WeekTrainer(data): day 7 of the login streak = an EPIC trainer, a new
--     one each week (by stats.loginWeeks).
--   * DailyService: liftLb counting, entry.target on pick/reroll, day 7 gives the trainer (TrainerService.Gift).
--   * DailyClient: target-aware rows/tracker, the day 7 tile shows the week's trainer, rules line; and (owner rule, no
--     code-drawn pills/badges) the DNA "+1" pill -> outlined gold text, the TODAY plate -> outlined text, the claimed
--     check circle -> the check icon alone.
-- Run in Edit (lock held). Backups go to ServerStorage.Backup_Daily10Dec. Every replace must match exactly once.
local DRY = DRY == nil and false or DRY -- set true for an anchors + compile check that writes nothing
local SES = game:GetService("ScriptEditorService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local function R(s) return (s:gsub("¦", "\t")) end
local log = {}

local function patch(script, edits)
	local src = SES:GetEditorSource(script)
	if src:find("Boredom study fix #5", 1, true) then table.insert(log, script.Name .. ": already patched") return true end
	for i, e in ipairs(edits) do
		local old, new = R(e[1]), R(e[2])
		local a, b = src:find(old, 1, true)
		if not a then error(script.Name .. " edit " .. i .. ": anchor missing") end
		if src:find(old, b + 1, true) then error(script.Name .. " edit " .. i .. ": anchor not unique") end
		src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
	end
	local f, err = loadstring(src)
	if not f then error(script.Name .. " compile: " .. tostring(err)) end
	return src
end

------------------------------------------------------------------------
local cfg = RS.Shared.Config
local srcQ = patch(cfg.DailyQuests, {
	{ [==[¦{ id = "ArmWin", text = "Win an arm wrestle", type = "armWins", count = 1, coins = 70 },
}]==], [==[¦{ id = "ArmWin", text = "Win an arm wrestle", type = "armWins", count = 1, coins = 70 },
¦-- (10 Dec, Boredom study fix #5) the weight of every rep added up; the target follows your lift TOTAL (TargetFor)
¦{ id = "LiftTotal", text = "Lift %s LB total", type = "liftLb", count = 500, coins = 70 },
}]==] },
	{ [==[DailyQuests.ById = {}]==], [==[-- (10 Dec, Boredom study fix #5) a quest's own target: liftLb quests save theirs in the day's entry (entry.target)
-- so the goal fits the player: ~13x the lift TOTAL (Ranks: best squat + bench + deadlift), 2 significant digits, at least
-- the pool's count (500 LB). About 40-80 reps at any stage.
function DailyQuests.TargetFor(quest, data): number?
¦if not quest or quest.type ~= "liftLb" then return nil end
¦local ok, total = pcall(function()
¦¦local _, t = require(script.Parent.LiftRanks).Bests(data, require(script.Parent.Machines).List)
¦¦return t
¦end)
¦local raw = math.max(quest.count, (ok and tonumber(total) or 0) * 13)
¦local step = 10 ^ math.max(2, math.floor(math.log10(raw)) - 1)
¦return math.max(quest.count, math.floor(raw / step + 0.5) * step)
end
function DailyQuests.CountOf(quest, entry): number
¦return type(entry) == "table" and tonumber(entry.target) or quest.count
end
function DailyQuests.TextOf(quest, entry): string
¦if string.find(quest.text, "%s", 1, true) then
¦¦return string.format(quest.text, require(script.Parent.LiftRanks).Commas(DailyQuests.CountOf(quest, entry)))
¦end
¦return quest.text
end

DailyQuests.ById = {}]==] },
	{ [==[--   armWins    arm wrestling wins (against a player or a practice opponent)]==], [==[--   armWins    arm wrestling wins (against a player or a practice opponent)
--   liftLb     the weight of every rep added up (Rep info.weight); target per player (TargetFor, entry.target)]==] },
})

local srcE = patch(cfg.Economy, {
	{ [==[function Economy.LoginDay(lastDay, calendarDay, today)]==], [==[-- (10 Dec, Boredom study fix #5) day 7 of the login streak also gives an EPIC trainer, a new one each week (in turn
-- by stats.loginWeeks, the weeks already finished), through TrainerService.Gift (DailyService). The day 7 tile shows it.
Economy.WeekTrainers = { "PumpCoach", "PLCarla", "GESunny", "HFMarcus" }
function Economy.WeekTrainer(data): string
¦local weeks = type(data) == "table" and type(data.stats) == "table" and tonumber(data.stats.loginWeeks) or 0
¦return Economy.WeekTrainers[(math.floor(weeks) % #Economy.WeekTrainers) + 1]
end

function Economy.LoginDay(lastDay, calendarDay, today)]==] },
})

------------------------------------------------------------------------
local svc = game:GetService("ServerScriptService").Server.DailyService
local srcS = patch(svc, {
	{ [==[local function freshList(ids: { string })
¦local list = {}
¦for i, id in ipairs(ids) do list[i] = { id = id, progress = 0, done = false, claimed = false } end
¦return list
end]==], [==[-- (10 Dec, Boredom study fix #5) a liftLb quest saves its own target (DailyQuests.TargetFor: it follows the lift TOTAL)
local function newEntry(id: string, data)
¦return { id = id, progress = 0, done = false, claimed = false, target = DailyQuests.TargetFor(DailyQuests.ById[id], data) }
end
local function freshList(ids: { string }, data)
¦local list = {}
¦for i, id in ipairs(ids) do list[i] = newEntry(id, data) end
¦return list
end]==] },
	{ [==[list = freshList(DailyQuests.Pick(day, player.UserId, nil, data.growthSpurts or 0)), bonus]==],
	  [==[list = freshList(DailyQuests.Pick(day, player.UserId, nil, data.growthSpurts or 0), data), bonus]==] },
	{ [==[¦¦¦if value then
¦¦¦¦entry.progress = math.min(math.floor(value), quest.count)
¦¦¦¦changed = true
¦¦¦¦if entry.progress >= quest.count then
¦¦¦¦¦entry.done = true
¦¦¦¦¦send(player, "QuestDone", { text = quest.text })]==], [==[¦¦¦if value then
¦¦¦¦local count = DailyQuests.CountOf(quest, entry)
¦¦¦¦entry.progress = math.min(math.floor(value), count)
¦¦¦¦changed = true
¦¦¦¦if entry.progress >= count then
¦¦¦¦¦entry.done = true
¦¦¦¦¦send(player, "QuestDone", { text = DailyQuests.TextOf(quest, entry) })]==] },
	{ [==[¦dq.list[index] = { id = id, progress = 0, done = false, claimed = false }]==],
	  [==[¦dq.list[index] = newEntry(id, data)]==] },
	{ [==[¦send(player, "Swapped", { text = quest and quest.text or "" })]==],
	  [==[¦send(player, "Swapped", { text = quest and DailyQuests.TextOf(quest, dq.list[index]) or "" })]==] },
	{ [==[¦if calendarDay == #Economy.Login.Coins then
¦¦PlayerData.SetStat(player, "loginWeeks", (data.stats.loginWeeks or 0) + 1)]==], [==[¦local trainerId = nil
¦if calendarDay == #Economy.Login.Coins then
¦¦-- (10 Dec, Boredom study fix #5) this week's EPIC trainer (read before loginWeeks goes up), with the normal reveal
¦¦trainerId = Economy.WeekTrainer(data)
¦¦local okT, errT = pcall(function() require(script.Parent.TrainerService).Gift(player, trainerId, 0, "Streak") end)
¦¦if not okT then warn("[DailyService] day 7 trainer:", errT) trainerId = nil end
¦¦PlayerData.SetStat(player, "loginWeeks", (data.stats.loginWeeks or 0) + 1)]==] },
	{ [==[send(player, "LoginClaimed", { day = calendarDay, coins = coins, tokens = tokens, items = items })]==],
	  [==[send(player, "LoginClaimed", { day = calendarDay, coins = coins, tokens = tokens, items = items, trainer = trainerId })]==] },
	{ [==[¦GameEvents.On("Rep", function(player, amount, info)
¦¦local events = { { "reps", amount } }]==], [==[¦GameEvents.On("Rep", function(player, amount, info)
¦¦local events = { { "reps", amount } }
¦¦if info and tonumber(info.weight) then table.insert(events, { "liftLb", amount * tonumber(info.weight) }) end -- (Boredom study fix #5)]==] },
})

------------------------------------------------------------------------
local cli = game:GetService("StarterPlayer").StarterPlayerScripts.DailyClient
local srcC = patch(cli, {
	{ [==[local Boosts = require(Shared.Config.Boosts)
local ClientData]==], [==[local Boosts = require(Shared.Config.Boosts)
local Trainers = require(Shared.Config.Trainers) -- (10 Dec, Boredom study fix #5: the day 7 trainer)
local ClientData]==] },
	{ [==[¦if quest.type == "armWins" then return "Find the arm wrestling table" end]==],
	  [==[¦if quest.type == "armWins" then return "Find the arm wrestling table" end
¦if quest.type == "liftLb" then return "Lift on any machine: heavier plates count more" end]==] },
	{ [==[armWins = BOOST_ART.arm_wrestle, spots]==], [==[liftLb = ICON_ART["arrow-big-up"], armWins = BOOST_ART.arm_wrestle, spots]==] },
	-- TODAY plate -> outlined text
	{ [==[¦local tag = New("Frame", { Name = "TodayTag", BackgroundColor3 = Colors.Text, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -6),
¦¦Size = UDim2.fromOffset(46, 15), Visible = false, ZIndex = 3, Parent = card }, {
¦¦New("UICorner", { CornerRadius = UDim.new(1, 0) }),
¦¦New("UIStroke", { Color = Colors.Outline, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
¦})
¦Kit.Text({ Name = "Text", Text = "TODAY", Font = "Chunky", TextSize = 10, TextColor3 = Colors.Ink, Stroke = false, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = tag })]==],
	  [==[¦-- (10 Dec, owner rule: no code-drawn label plates) TODAY is plain outlined text above the tile
¦local tag = Kit.Text({ Name = "TodayTag", Text = "TODAY", Font = "Chunky", TextSize = 11, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -3),
¦¦Size = UDim2.fromOffset(60, 14), ZIndex = 3, Parent = card })
¦tag.Visible = false]==] },
	-- day 7 = the week's trainer
	{ [==[¦if dnaDay then
¦¦-- (owner, 7 Nov) days 4 and 7 also give a serum]==], [==[¦if big then
¦¦-- (10 Dec, Boredom study fix #5) day 7 = this week's EPIC trainer (Economy.WeekTrainer, a new one each week): the
¦¦-- portrait big in the middle (set in refreshCalendars); the DNA token and the serum still come with it (rules line)
¦¦local portrait = New("ImageLabel", { Name = "Trainer", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -3),
¦¦¦Size = UDim2.fromOffset(54, 54), ScaleType = Enum.ScaleType.Fit, Parent = card })
¦¦table.insert(icons, portrait)
¦¦streak.weekPortrait = portrait
¦elseif dnaDay then
¦¦-- (owner, 7 Nov) days 4 and 7 also give a serum]==] },
	-- DNA "+1" pill -> outlined gold text
	{ [==[¦¦bonusTag = New("Frame", { Name = "PlusPill", BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(1, 1),
¦¦¦Position = if serum then UDim2.new(1, 4, 1, 2) else UDim2.new(1, -4, 1, -20),
¦¦¦Size = UDim2.fromOffset(24, 15), ZIndex = 3, Parent = if serum then dna else card }, {
¦¦¦New("UICorner", { CornerRadius = UDim.new(1, 0) }),
¦¦¦New("UIStroke", { Color = Colors.Outline, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
¦¦¦New("UIGradient", { Rotation = 90, Color = Theme.GoldSequence }),
¦¦})
¦¦Kit.Text({ Name = "Plus", Text = "+" .. tokens, Font = "Chunky", TextSize = 11, TextColor3 = Colors.Ink, Stroke = false, Size = UDim2.fromScale(1, 1), ZIndex = 4,
¦¦¦Parent = bonusTag })]==], [==[¦¦-- (10 Dec, owner rule: no code-drawn pills) the DNA "+1" is outlined gold text, like the serum's
¦¦bonusTag = Kit.GoldText(Kit.Text({ Name = "Plus", Text = "+" .. tokens, Font = "Chunky", TextSize = 12, AnchorPoint = Vector2.new(1, 1),
¦¦¦Position = if serum then UDim2.new(1, 4, 1, 2) else UDim2.new(1, -4, 1, -20), Size = UDim2.fromOffset(20, 13),
¦¦¦TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4, Parent = if serum then dna else card }))]==] },
	-- claimed check circle -> the check icon alone
	{ [==[¦local check = New("Frame", { Name = "Check", BackgroundColor3 = Colors.Green, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3),
¦¦Size = UDim2.fromOffset(15, 15), Visible = false, ZIndex = 5, Parent = card }, {
¦¦New("UICorner", { CornerRadius = UDim.new(1, 0) }),
¦¦New("UIStroke", { Color = Colors.Outline, Thickness = 1.5 }),
¦})
¦Pieces.Icon("check", Colors.Text, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), ZIndex = 6, Parent = check })
¦¦:SetAttribute("KeepColor", true)]==], [==[¦-- (10 Dec, owner rule: no code-drawn badges / ring circles) a claimed day: the green check alone
¦local check = Pieces.Icon("check", Colors.Green, { Name = "Check", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(17, 17),
¦¦ZIndex = 5, Parent = card })
¦check:SetAttribute("KeepColor", true)
¦check.Visible = false]==] },
	{ [==[Text = "Serums on days 2, 4 and " .. DAYS .. ", DNA tokens on 4 and " .. DAYS .. ". Coins grow with your EXP. Miss two days and it starts over."]==],
	  [==[Text = "DAY " .. DAYS .. ": A NEW EPIC TRAINER EVERY WEEK! Serums and DNA on the way. Miss two days and it starts over."]==] },
	{ [==[¦local current, claimed = calendarState()
¦streak.title.Text]==], [==[¦if streak.weekPortrait then -- (Boredom study fix #5) this week's day 7 trainer
¦¦local trainer = Trainers.ById[Economy.WeekTrainer(dataNow())]
¦¦streak.weekPortrait.Image = trainer and trainer.icon or ""
¦end
¦local current, claimed = calendarState()
¦streak.title.Text]==] },
	{ [==[¦¦¦.. (if serum then " + " .. string.upper(serum.name) else "")]==],
	  [==[¦¦¦.. (if tomorrow == DAYS then " + " .. string.upper((Trainers.ById[Economy.WeekTrainer(dataNow())] or { name = "A TRAINER" }).name) elseif serum then " + " .. string.upper(serum.name) else "")]==] },
	-- target-aware quest rows + tracker
	{ [==[¦¦tracker:SetText(currentQuest.text)
¦¦tracker:SetProgress(math.clamp((current.progress or 0) / currentQuest.count, 0, 1), (current.progress or 0) .. "/" .. currentQuest.count)]==],
	  [==[¦¦local count = DailyQuests.CountOf(currentQuest, current) -- (Boredom study fix #5: liftLb targets)
¦¦tracker:SetText(DailyQuests.TextOf(currentQuest, current))
¦¦tracker:SetProgress(math.clamp((current.progress or 0) / count, 0, 1), progressText(currentQuest, current.progress or 0, false, count))]==] },
	{ [==[local function progressText(quest, value: number, spaced: boolean?): string
¦local gap = spaced and " / " or "/"]==], [==[function progressText(quest, value: number, spaced: boolean?, count: number?): string
¦local gap = spaced and " / " or "/"
¦count = count or quest.count
¦if quest.type == "liftLb" then
¦¦return Kit.Short(value) .. gap .. Kit.Short(count) .. " LB"
¦end]==] },
	{ [==[¦¦return string.format("%s%s%s m", Kit.Format(value), gap, Kit.Format(quest.count))
¦end
¦return value .. gap .. quest.count]==], [==[¦¦return string.format("%s%s%s m", Kit.Format(value), gap, Kit.Format(count))
¦end
¦return value .. gap .. count]==] },
	{ [==[¦¦¦local progress = math.min(entry.progress or 0, quest.count)
¦¦¦row.text.Text = quest.text
¦¦¦row.setBar(progress / quest.count)]==], [==[¦¦¦local count = DailyQuests.CountOf(quest, entry) -- (Boredom study fix #5: liftLb targets)
¦¦¦local progress = math.min(entry.progress or 0, count)
¦¦¦row.text.Text = DailyQuests.TextOf(quest, entry)
¦¦¦row.setBar(progress / count)]==] },
	{ [==[¦¦¦row.progress = progressText(quest, progress, true)]==], [==[¦¦¦row.progress = progressText(quest, progress, true, count)]==] },
})

-- refreshTracker (line ~641) is above progressText (line ~661): forward-declare it so the tracker can use it
do
	local a = srcC:find("local function refreshTracker(dq, valid)", 1, true)
	assert(a, "refreshTracker anchor")
	assert(not srcC:find("local progressText\n", 1, true))
	srcC = srcC:sub(1, a - 1) .. "local progressText -- (Boredom study fix #5: defined below, used by the tracker)\n" .. srcC:sub(a)
	srcC = srcC:gsub("\nfunction progressText%(", "\nprogressText = function(", 1)
	local f, err = loadstring(srcC)
	assert(f, "DailyClient compile after forward decl: " .. tostring(err))
end

------------------------------------------------------------------------
-- TrainerService.Gift gets an optional `source` ("Streak"), so the client's toast fits (it said WELCOME, CREW MEMBER!)
local tsvc = game:GetService("ServerScriptService").Server.TrainerService
local srcT = patch(tsvc, {
	{ [==[function TrainerService.Gift(player, id: string, freeRolls: number?)]==],
	  [==[-- (10 Dec, Boredom study fix #5) `source` = "Streak" for the login streak's day 7 trainer (the client's toast)
function TrainerService.Gift(player, id: string, freeRolls: number?, source: string?)]==] },
	{ [==[new = any == 1 } }, rolls = freeRolls or 0 })]==], [==[new = any == 1 } }, rolls = freeRolls or 0, source = source })]==] },
})
local tcli = game:GetService("StarterPlayer").StarterPlayerScripts.TrainerClient
local srcTC = patch(tcli, {
	{ [==[¦¦¦local gift = Trainers.GroupGift
¦¦¦local Economy = require(Shared.Config.Economy) -- (prompt 61: at your stage, as the server paid it)
¦¦¦local giftCoins = Economy.Reward(ClientData.Get().growthSpurts, Economy.Rewards.GroupGift, gift.coins)
¦¦¦Notify.Reward("WELCOME, CREW MEMBER!", "+" .. Kit.Format(giftCoins) .. " coins, " .. gift.rolls .. " free roll, the CREW MEMBER title and Coach Lou",
¦¦¦¦"gift", Colors.Gold, "TitleUnlocked", "groupgift")]==], [==[¦¦¦if info.source == "Streak" then -- (10 Dec, Boredom study fix #5) the login streak's day 7 trainer
¦¦¦¦Notify.Reward("DAY 7 TRAINER!", "A new EPIC trainer joins your team. Keep your streak: next week brings another!", "gift", Colors.Gold, "TitleUnlocked", "streaktrainer")
¦¦¦else
¦¦¦local gift = Trainers.GroupGift
¦¦¦local Economy = require(Shared.Config.Economy) -- (prompt 61: at your stage, as the server paid it)
¦¦¦local giftCoins = Economy.Reward(ClientData.Get().growthSpurts, Economy.Rewards.GroupGift, gift.coins)
¦¦¦Notify.Reward("WELCOME, CREW MEMBER!", "+" .. Kit.Format(giftCoins) .. " coins, " .. gift.rolls .. " free roll, the CREW MEMBER title and Coach Lou",
¦¦¦¦"gift", Colors.Gold, "TitleUnlocked", "groupgift")
¦¦¦end]==] },
})

------------------------------------------------------------------------
-- backups, then write all six
if DRY then table.insert(log, "DRY RUN: all anchors matched once, all six compile; nothing written") return table.concat(log, " | ") end
local backup = SS:FindFirstChild("Backup_Daily10Dec") or Instance.new("Folder")
backup.Name = "Backup_Daily10Dec"
backup.Parent = SS
for _, s in ipairs({ cfg.DailyQuests, cfg.Economy, svc, cli, tsvc, tcli }) do
	if not backup:FindFirstChild(s.Name) then s:Clone().Parent = backup end
end
for s, src in pairs({ [cfg.DailyQuests] = srcQ, [cfg.Economy] = srcE, [svc] = srcS, [cli] = srcC, [tsvc] = srcT, [tcli] = srcTC }) do
	if type(src) == "string" then
		SES:UpdateSourceAsync(s, function() return src end)
		table.insert(log, s.Name .. ": patched")
	end
end
-- quick config self-check (fresh module copies)
local probe = cfg.DailyQuests:Clone()
probe.Name = "DailyQuests_Probe"
probe.Parent = cfg -- (script.Parent = Config, so its lazy requires resolve)
local okP, res = pcall(function()
	local DQ = require(probe)
	local q = DQ.ById.LiftTotal
	local t0 = DQ.TargetFor(q, { machines = {}, machinesUsed = {} })
	return "LiftTotal new player target = " .. tostring(t0) .. ", text = " .. DQ.TextOf(q, { target = t0 })
		.. ", 45,000 case = " .. DQ.TextOf(q, { target = 45000 })
end)
probe:Destroy()
table.insert(log, if okP then res else "self-check failed: " .. tostring(res))
return table.concat(log, "\n")
