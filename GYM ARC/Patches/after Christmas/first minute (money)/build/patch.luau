local EDITS = (function()
-- { script, { { find (exactly once), replace }, ... } }
return {
{ "Shared.Config.GrowthSpurts", {
	{ [[function GrowthSpurts.Progress(data, groups, trainable)
]], [[function GrowthSpurts.Progress(data, groups, trainable)
	local FirstMinute = require(script.Parent.FirstMinute) -- (new first minute) Growth Spurt 1 = 10 reps on any machine
	if FirstMinute.Is(data) then return FirstMinute.Progress(data, groups) end
]] },
	{ [[function GrowthSpurts.Amounts(progress, groups): (number, number)
]], [[function GrowthSpurts.Amounts(progress, groups): (number, number)
	if progress.reps then return progress.reps, progress.needReps end -- (new first minute)
]] },
} },
{ "Server.LiveConfig", {
	{ [[	Xmas_CaneMult = 1,]], [[	FirstMinute_Share = 0, -- share of new players with the new first minute: 0, 50 or 100 (Config/FirstMinute). Read when a player joins
	Xmas_CaneMult = 1,]] },
	{ [[				snapshot = result
				apply()
]], [[				snapshot = result
				apply()
				ReplicatedStorage:SetAttribute("LiveConfigReady", true) -- (PlayerData: the share is the real one now)
]] },
	{ [[			task.wait(5 * attempt)]], [[			task.wait(if attempt == 1 then 1 else 5 * attempt) -- (the first players wait up to 5 s for it)]] },
} },
{ "Server.PlayerData", {
	{ [[local function onPlayerAdded(player)
]], [[-- (new first minute) the live share. A server's first players can be here before Configs are: wait for it, only in the
-- server's first seconds. nil = not known (nothing is decided this visit). Studio: Workspace attribute TestStart = "new" / "old"
local serverStart = os.clock()
local function startShare(): number?
	local test = IS_STUDIO and workspace:GetAttribute("TestStart")
	if IS_STUDIO then return if test == "new" then 100 else 0 end
	if not Onboarding.NedFirst then return 0 end -- (safety: no new start before the tutorial goes to Ned first; at the shop the child couldn't pay yet)
	while not ReplicatedStorage:GetAttribute("LiveConfigReady") and os.clock() - serverStart < 5 do task.wait(0.1) end
	if not ReplicatedStorage:GetAttribute("LiveConfigReady") then return nil end
	return require(ReplicatedStorage.Shared.LiveSwitches).Get(require(Config.FirstMinute).ShareKey, 0)
end
local function onPlayerAdded(player)
]] },
	{ [[	local ownsLock = data ~= nil

	if not player.Parent then
]], [[	local ownsLock = data ~= nil
	local share = if not data or (data.growthSpurts or 0) == 0 then startShare() else nil -- (before the "left" check: it can wait)

	if not player.Parent then
]] },
	{ [[		-- (28 Oct) "TestHallOfFame" (true): the end of Tier 3,]], [[		-- (26 Dec, first minute) optional "TestFirst" (text "reps,growths,ned,bar", e.g. "10,1,0,0"; with TestStart = "new"): comes back in the
		-- middle of the first minute. A fifth word "old" = a save from before this update that has these reps
		local testFirst = workspace:GetAttribute("TestFirst")
		if type(testFirst) == "string" then
			local v = string.split(testFirst, ",")
			local spurts, ned, bar = tonumber(v[2]) or 0, tonumber(v[3]) or 0, tonumber(v[4]) or 0
			data.stats.totalReps, data.stats.beatNed, data.growthSpurts, data.bar = tonumber(v[1]) or 0, ned, spurts, bar
			local o = data.onboarding
			o.geneticsRevealed, o.tutorialVersion = true, Onboarding.Version
			o.tutorialStep = if spurts == 0 then 2 elseif ned == 0 then Onboarding.NedStep else #Onboarding.Steps
			if v[5] ~= "old" then o.start, o.startKept, o.startFresh, o.size0, o.grown = "new", true, true, true, if spurts > 0 then true else nil end
			if ned > 0 then data.coins += 1000 end
		end
		-- (28 Oct) "TestHallOfFame" (true): the end of Tier 3,]] },
	{ [[	local granted = 0
	pcall(function()
		local Machines = require(Config.Machines)
		for _ = 1, 10 do
			if GrowthSpurts.IsMaxed(data.growthSpurts or 0) then break end
]], [[	local FirstMinute = require(Config.FirstMinute)
	FirstMinute.MarkBody(data)
	player:SetAttribute("StartGroup", FirstMinute.Assign(data, player.UserId, share))
	FirstMinute.ShowReps(player, data)
	local granted = 0
	pcall(function()
		local Machines = require(Config.Machines)
		for _ = 1, 10 do
			if FirstMinute.Is(data) then break end -- (10 reps done: the player taps GROW, it isn't given quietly)
			if GrowthSpurts.IsMaxed(data.growthSpurts or 0) then break end
]] },
	{ [[	data.growthSpurts += 1
	data.dnaTokens = math.max(0, data.dnaTokens or 0) + require(Config.DNA).PerGrowthSpurt -- (the free token, once per spurt)
]], [[	data.growthSpurts += 1
	PlayerData.SetFlag(player, "grown", true) -- (new first minute: never again, also after a reset to spurt 0)
	data.dnaTokens = math.max(0, data.dnaTokens or 0) + require(Config.DNA).PerGrowthSpurt -- (the free token, once per spurt)
]] },
	{ [[	pcall(Analytics.EventFields, player, "BarBought",]], [[	task.defer(pcall, Analytics.StartCheck, player)
	pcall(Analytics.EventFields, player, "BarBought",]] },
} },
{ "Server.TitleService", {
	{ [[	PlayerData.SetStat(player, "totalReps", data.stats.totalReps + 1)
]], [[	PlayerData.SetStat(player, "totalReps", data.stats.totalReps + 1)
	require(ReplicatedStorage.Shared.Config.FirstMinute).ShowReps(player, data)
	pcall(require(script.Parent.Analytics).Rep, player) -- (the first rep counts at once, not at the next 5 s look)
]] },
} },
{ "Server.SpurtMilestoneService", {
	{ [[	if GrowthSpurts.IsMaxed(spurts) then return end
]], [[	if GrowthSpurts.IsMaxed(spurts) then return end
	local FirstMinute = require(Config.FirstMinute)
	if spurts == 0 and (FirstMinute.Fresh(data) or data.onboarding.nedPaid) then return end -- (10 reps: its coins come at Ned's win, its rolls at the end of the tutorial)
]] },
} },
{ "ServerScriptService.BossGateServer", {
	{ [[local function liftOff(player: Player)
	local data = PlayerData.Get(player)
	if not data then return end
	if lastTry[player] and os.clock() - lastTry[player] < 3 then return end
	lastTry[player] = os.clock()
]], [[-- race: he was beaten in the first minute's race (Server/FirstNed), not with F. 
local function beat(player: Player, race: boolean?)
	local data = PlayerData.Get(player)
	if not data then return end
]] },
	{ [[
task.spawn(function()
	local npcs = Workspace:WaitForChild("NPCs", 20)]], [[local function liftOff(player: Player)
	if lastTry[player] and os.clock() - lastTry[player] < 3 then return end
	lastTry[player] = os.clock()
	beat(player)
end
require(Server.FirstNed).Beat = function(player) beat(player, true) end

task.spawn(function()
	local npcs = Workspace:WaitForChild("NPCs", 20)]] },
	{ [[	PlayerData.SetStat(player, stat, before + 1)
	if before == 0 then
		PlayerData.AddCoins(player, RIVAL_COINS, "Rival")
		remote:FireClient(player, "Say", { line = RIVAL_LINES.first, won = true, coins = RIVAL_COINS })
]], [[	-- (new first minute) the coins first, then the win: the counter appears with the win and counts up to the real number
	local FirstMinute = require(Config.FirstMinute)
	local coins = if FirstMinute.Fresh(data) then FirstMinute.NedCoins else RIVAL_COINS
	local had = data.coins
	if before == 0 then
		PlayerData.AddCoins(player, coins, "Rival")
		if FirstMinute.Fresh(data) then PlayerData.SetFlag(player, "nedPaid", true) end
	end
	local paid = data.coins - had
	PlayerData.SetStat(player, stat, before + 1)
	if before == 0 then require(Server.FirstNed).Beaten(player, paid) end
	if race then -- (the race has its own scene: no line, no card)
		pcall(require(Server.Analytics).StartCheck, player)
		remote:FireClient(player, "NedRace", { coins = paid, total = data.coins })
		if before == 0 then banner(player, RIVAL_NAME) end
		return
	end
	if before == 0 then
		pcall(require(Server.Analytics).StartCheck, player)
		remote:FireClient(player, "Say", { line = RIVAL_LINES.first, won = true, coins = coins })
]] },
} },
{ "Server.ActionService", {
	{ [[		if def and def.gift and def.gift.coins and step == before + 1 then]], [[		local FirstMinute = require(Config.FirstMinute)
		if def and def.gift and def.gift.coins and step == before + 1 and FirstMinute.FinishBonus(PlayerData.Get(player)) == nil then]] },
	{ [[			PlayerData.AddCoins(player, Onboarding.FinishCoins, "Onboarding:TutorialDone")
]], [[			local save = PlayerData.Get(player)
			PlayerData.AddCoins(player, if save.onboarding.nedPaid then FirstMinute.FinishCoins else Onboarding.FinishCoins, "Onboarding:TutorialDone")
			if FirstMinute.Fresh(save) or save.onboarding.nedPaid then -- (the first bar's free trainer rolls)
				pcall(function()
					local TrainerService = require(script.Parent.TrainerService)
					TrainerService.AddFreeRolls(player, FirstMinute.Rolls)
					if TrainerService.AddSpotRolls then TrainerService.AddSpotRolls(player, FirstMinute.Rolls) end
				end)
			end
]] },
} },
{ "Server.Analytics", {
	-- the old 29-step funnel stops (steps 07-11 don't exist, 12 counted them as done; "bar full" came only with the growth)
	{ [[local function log(player, number: number)
]], [[local function log(player, number: number)
	do return end -- (new first minute: replaced by Analytics.StartCheck below)
]] },
	{ [[-- Called when a player's data has loaded.
function Analytics.Joined(player, data)
]], [[-- (new first minute) the ONBOARDING funnel, for both starts: every step is a fact in the save, looked at when it can change
-- (rep, growth, Ned, bar, every 5 s, leaving), in this order, and a step is sent only when all before it are true. The two
-- starts do Ned and the shop in a different order, so 06 = one of them, 07 = both. Field 1 = the group ("new" / "old" /
-- "mixed" / "unknown"). New saves only. "Still here after 5 minutes" is NOT a step: Roblox marks every earlier step as done
-- when a later one arrives, so a child who stands around for 5 minutes would count as grown. It is a "FirstSession" event.
local START_STEPS = { "01. Joined", "02. First rep", "03. 10 reps", "04. Growth bar full", "05. Growth Spurt 1",
	"06. Ned or the POWER BAR", "07. Ned and the POWER BAR" }
local function startFact(data, step: number): boolean
	local stats = type(data.stats) == "table" and data.stats or {}
	local spurts = tonumber(data.growthSpurts) or 0
	if step == 1 then return true end
	if step == 2 then return (tonumber(stats.totalReps) or 0) >= 1 end
	if step == 3 then return (tonumber(stats.totalReps) or 0) >= 10 end
	if step == 4 then return spurts >= 1 or GrowthSpurts.Progress(data, Muscles.Groups, Machines.TrainableMuscles(0)).ready == true end
	if step == 5 then return spurts >= 1 end
	local done = (if (tonumber(stats.beatNed) or 0) >= 1 then 1 else 0) + (if (tonumber(data.bar) or 0) >= 1 then 1 else 0)
	return done >= step - 5
end
function Analytics.StartCheck(player)
	local data = everyone[player]
	local a = type(data) == "table" and data.analytics
	if type(a) ~= "table" then return end
	while type(a.start) == "number" and a.start < #START_STEPS and startFact(data, a.start + 1) do
		a.start += 1
		pcall(AnalyticsService.LogOnboardingFunnelStepEvent, AnalyticsService, player, a.start, START_STEPS[a.start],
			{ [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = tostring(player:GetAttribute("StartGroup") or "none") })
		if IS_STUDIO then print("[Analytics] funnel step " .. START_STEPS[a.start] .. " | " .. tostring(player:GetAttribute("StartGroup"))) end
	end
end
-- (onboarding's server script) a step of the new start begins: event "FirstMinute", value = seconds since joining, fields = the
-- step, the group. Once per save and step. Not a funnel: the old start doesn't have these steps
function Analytics.FirstStep(player, step: string)
	local data = everyone[player]
	local a = type(data) == "table" and data.analytics
	if type(a) ~= "table" or type(a.start) ~= "number" then return end
	a.steps = a.steps or {}
	if a.steps[step] then return end
	a.steps[step] = true
	Analytics.EventFields(player, "FirstMinute", if fsJoined[player] then math.floor(os.clock() - fsJoined[player]) else 0,
		{ step, player:GetAttribute("StartGroup") or "none" })
end
-- a rep was counted (TitleService)
function Analytics.Rep(player)
	local data = everyone[player]
	local a = type(data) == "table" and data.analytics
	if type(a) ~= "table" then return end
	if type(a.fs) == "table" and not a.fs["5"] then fsCheck(player, data) end
	if type(a.start) == "number" then Analytics.StartCheck(player) end
end

-- Called when a player's data has loaded.
function Analytics.Joined(player, data)
]] },
	{ [[	-- (15 Dec) the FirstSession funnel: only a brand-new save (no spurt, no rep yet)
	if analytics.fs == nil then
]], [[	-- (15 Dec) the FirstSession funnel: only a brand-new save (no spurt, no rep yet)
	fsFirst[player] = analytics.fs == nil or nil
	if analytics.fs == nil then
]] },
	{ [[		analytics.fs = if (data.growthSpurts or 0) == 0 and reps == 0 then {} else false
]], [[		analytics.fs = if (data.growthSpurts or 0) == 0 and reps == 0 then {} else false
		if analytics.fs then analytics.start = 0 end
	end
	if require(script.Parent.PlayerData).Get(player) ~= data then analytics.start, analytics.fs = nil, false -- (Offers_Off "Analytics": a frozen copy, no funnel)
]] },
	{ [[		fsJoined[player] = os.clock()
		fsStep(player, 1)
]], [[		fsJoined[player] = os.clock()
		Analytics.StartCheck(player)
		fsStep(player, 1)
]] },
	-- FirstSession: its steps come in any order, so as a funnel "1 min played" counted the first rep as done. One event now
	{ [["14. First Christmas reward", "15. 15 min played" }]], [["14. First Christmas reward", "15. 15 min played", "16. 5 min played", "17. Beat Ned" }
local fsFirst = {} -- [player] = true: this is the first visit ever (the "min played" steps)]] },
	{ [[	pcall(AnalyticsService.LogFunnelStepEvent, AnalyticsService, player, FS_FUNNEL, tostring(player.UserId), step, FS_STEPS[step])
]], [[	-- (new first minute) event "FirstSession": value = seconds since joining, fields = the moment, the group
	Analytics.EventFields(player, FS_FUNNEL, if fsJoined[player] then math.floor(os.clock() - fsJoined[player]) else 0,
		{ string.sub(FS_STEPS[step], 5), player:GetAttribute("StartGroup") or "none" })
]] },
	{ [[	local visit = fsJoined[player] and os.clock() - fsJoined[player] or 0
	if visit >= 60 then fsStep(player, 6) end
]], [[	local visit = fsFirst[player] and fsJoined[player] and os.clock() - fsJoined[player] or 0
	if visit >= 60 then fsStep(player, 6) end
	if visit >= 300 then fsStep(player, 16) end
	if (tonumber(type(data.stats) == "table" and data.stats.beatNed) or 0) >= 1 then fsStep(player, 17) end
]] },
	{ [[			if player.Parent then pcall(fsCheck, player, data) end -- (15 Dec: FirstSession funnel)
]], [[			if player.Parent then pcall(fsCheck, player, data) pcall(Analytics.StartCheck, player) end -- (15 Dec: FirstSession funnel)
]] },
	{ [[	if data.growthSpurts ~= 1 then return end
	log(player, GOAL_REACHED)]], [[	Analytics.StartCheck(player)
	if data.growthSpurts ~= 1 then return end
	log(player, GOAL_REACHED)]] },
	{ [[	local d = everyone[player]
	local a = type(d) == "table" and type(d.analytics) == "table" and d.analytics or nil
]], [[	local d = everyone[player]
	local a = type(d) == "table" and type(d.analytics) == "table" and d.analytics or nil
	if d then pcall(fsCheck, player, d) pcall(Analytics.StartCheck, player) end -- (what happened in the last 5 s)
]] },
	{ [[	fsJoined[player] = nil
]], [[	fsJoined[player] = nil
	fsFirst[player] = nil
]] },
} },
{ "Server.Milestones", {
	{ [[	pcall(function()
		Remotes.PlayerEvent:FireClient(player, "Notify", { text = (Config.Text]], [[	if require(ReplicatedStorage.Shared.Config.FirstMinute).HideCoins(data) then return end -- (paid; no coin words while the counter is away)
	pcall(function()
		Remotes.PlayerEvent:FireClient(player, "Notify", { text = (Config.Text]] },
} },
{ "Client.TutorialClient", {
	{ [[coachDialog.SetReward(Onboarding.FinishCoins or 0, "at the end")]], [[local FirstMinute = require(Shared.Config.FirstMinute) -- (the new start: the finish pays 500, Ned paid the rest)
task.spawn(function() coachDialog.SetReward(FirstMinute.FinishBonus(ClientData.Get(), Onboarding.FinishCoins) or 0, "at the end") end)]] },
	{ [[Notify.Toast(leaveWords(Onboarding.FinishedText), Onboarding.FinishCoins and ("+" .. Onboarding.FinishCoins .. " coins") or nil,]], [[Notify.Toast(leaveWords(Onboarding.FinishedText), Onboarding.FinishCoins and ("+" .. FirstMinute.FinishBonus(ClientData.Get(), Onboarding.FinishCoins) .. " coins"
			.. (if FirstMinute.Fresh(ClientData.Get()) then ", +" .. FirstMinute.Rolls .. " free trainer rolls" else "")) or nil,]] },
	{ [[	if reached and reached.gift and reached.gift.coins then
		Audio.PlayUI]], [[	if reached and reached.gift and reached.gift.coins and FirstMinute.FinishBonus(ClientData.Get()) == nil then -- (the new start has no +100 here)
		Audio.PlayUI]] },
	{ [[			local share = if okP and group then]], [[			local share = if okP and p.reps then p.reps / p.needReps elseif okP and group then]] },
} },
{ "Client.StatsClient", {
	{ [[				share = math.clamp(Muscles.Shown(math.min(math.max(spurtGoal.groups[group.id] or 0, 0), spurtGoal.required)) / spurtNeed, 0, 1)
]], [[				share = if spurtGoal.reps then spurtGoal.reps / spurtGoal.needReps -- (new first minute)
					else math.clamp(Muscles.Shown(math.min(math.max(spurtGoal.groups[group.id] or 0, 0), spurtGoal.required)) / spurtNeed, 0, 1)
]] },
	{ [[				if level < goal.required then table.insert(missing,]], [[				if level < goal.required and not goal.reps then table.insert(missing,]] },
	{ [[	if key == "growthSpurts" or key == "muscles" or key == "genetics" or key == "machines" then
]], [[	if key == "growthSpurts" or key == "muscles" or key == "genetics" or key == "machines" or (key == "stats" and path[2] == "totalReps") then
]] },
} },
{ "Client.MachineClient", {
	{ [[			hud.setAuto(if forSale then "off" else "hidden")
]], [[			-- (new first minute) no Robux button while offers wait (UIBus.CalmOffers: the first visit, the first 10 minutes)
			hud.setAuto(if forSale and not (ClientData.IsLoaded() and require(Shared.Config.FirstMinute).Fresh(ClientData.Get()) and UIBus.CalmOffers()) then "off" else "hidden")
]] },
	{ [[			local now = UIBus.InTutorial() or (UIBus.InTutorialChapter and UIBus.InTutorialChapter()) or false
			if now ~= was then]], [[			local now = tostring(UIBus.InTutorial() or (UIBus.InTutorialChapter and UIBus.InTutorialChapter()) or false) .. tostring(UIBus.CalmOffers()) .. tostring(ClientData.IsLoaded())
			if now ~= was then]] },
} },
{ "Client.ProgressClient", {
	{ [[	if key == "muscles" or key == "growthSpurts" or key == "machines" or key == "coins" or key == "alter" then refresh() end
]], [[	if key == "muscles" or key == "growthSpurts" or key == "machines" or key == "coins" or key == "alter"
		or (key == "stats" and path[2] == "totalReps") then refresh() end -- (new first minute: the first bar counts reps)
]] },
} },
{ "Client.TopBarClient", {
	{ [[local function setCoins(amount: number)
	if firstCoins then
]], [[-- (new first minute) no counter until Ned is beaten; then it appears at 0, the coins fly in and it counts up to the real number
local coinsHidden = false
local revealing = nil -- the amount the counter counts up to once the coins have landed
UIBus.CoinPill = coins.widget -- (auras: the `counter` of FX.NedLoses)
-- (while the first minute runs its own coins fly: FX.NedLoses) onCoin = UIBus.CoinCount: coin i of n landed
function UIBus.CoinCount(i: number, of: number)
	if not revealing then return end
	local share = math.clamp(i / math.max(of, 1), 0, 1)
	TweenService:Create(shownCoins, TweenInfo.new(0.15), { Value = revealing * share }):Play()
	if share >= 1 then revealing = nil end
end
local function setCoins(amount: number)
	local data = ClientData.Get()
	if data and require(Shared.Config.FirstMinute).HideCoins(data) then
		if not coinsHidden then coinsHidden = true coins:setEnabled(false) end
		return
	elseif coinsHidden then
		coinsHidden = false
		firstCoins = false
		coinTarget, revealing = amount, amount
		shownCoins.Value = 0
		coins:setLabel("0")
		coins:setEnabled(player:GetAttribute("WindowOpen") ~= true)
		if player:GetAttribute("FirstMinute") == true then
			task.delay(4, function() if revealing then UIBus.CoinCount(1, 1) end end) -- (no coins came: the number does)
			return
		end
		task.delay(0.15, function() -- (the pill has its place now)
			local camera = workspace.CurrentCamera
			local okFly, wait = pcall(Kit.CoinFly, (if camera then camera.ViewportSize else Vector2.new(800, 600)) / 2, 10)
			task.wait(if okFly then wait else 0)
			TweenService:Create(shownCoins, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Value = revealing }):Play()
			revealing = nil
		end)
		return
	elseif revealing then -- (more coins, or the same number again, while they fly)
		coinTarget, revealing = amount, amount
		return
	end
	if firstCoins then
]] },
	{ [[	coins:setEnabled(player:GetAttribute("WindowOpen") ~= true)
end
player:GetAttributeChangedSignal("WindowOpen")]], [[	coins:setEnabled(player:GetAttribute("WindowOpen") ~= true and not coinsHidden)
end
player:GetAttributeChangedSignal("WindowOpen")]] },
	{ [[		if key == "coins" or key == "muscles" or key == "growthSpurts" or key == "alter" then refresh() end
]], [[		if key == "coins" or key == "muscles" or key == "growthSpurts" or key == "alter"
			or (coinsHidden and (key == "onboarding" or (key == "stats" and path[2] == "beatNed"))) then refresh() end
]] },
} },
}

end)()
local NEW = {
{ "Shared.Config.FirstMinute", "ModuleScript", [====[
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
]====] },
{ "Server.FirstNed", "ModuleScript", [====[
-- FirstNed (ServerScriptService.Server.FirstNed): the race against Noodle Ned in the new first minute, counted on the server.
--   FirstNed.Start(player) -> true: from now on Goal accepted reps on the machine the player is on win. Call it right BEFORE the
--      client's FirstRace.Start. false: not on a machine, not grown yet, not in the new start, or Ned is beaten already.
--      Calling it again starts at 0.
--   FirstNed.Stop(player): away without a winner. Getting off ends it too: the next rep (same machine or another) stops it.
--   FirstNed.Won:Connect(function(player, coins) end): Ned is beaten for the first time, in the race or with F. The coins are in
--      the save already.
--   Player attribute NedReps: the server's count, 0 to 7; nil = no race.
--   The client hears Remotes.BossBanner "NedRace", { coins = what was really paid, total = all coins now }.
-- The client never says that it won: it can only lift, and MachineService decides what a rep is.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local FirstMinute = require(ReplicatedStorage.Shared.Config.FirstMinute)

local FirstNed = { Goal = FirstMinute.NedReps }
local won = Instance.new("BindableEvent")
FirstNed.Won = won.Event
FirstNed.Beat = nil :: ((any) -> ())? -- (BossGateServer sets it: pays, marks the win, then calls Beaten)
local races = {} -- [player] = { session, reps }

local function sessionOf(player) return require(script.Parent.MachineService).SessionOf(player) end -- (a new one every time they get on)

function FirstNed.Stop(player)
	races[player] = nil
	player:SetAttribute("NedReps", nil)
end

function FirstNed.Start(player): boolean
	FirstNed.Stop(player)
	local data = PlayerData.Get(player)
	local session = sessionOf(player)
	if not session or not FirstNed.Beat or not FirstMinute.NedNext(data) then return false end
	races[player] = { session = session, reps = 0 }
	player:SetAttribute("NedReps", 0)
	return true
end

GameEvents.On("Rep", function(player)
	local race = races[player]
	if not race then return end
	if sessionOf(player) ~= race.session or not FirstMinute.NedNext(PlayerData.Get(player)) then FirstNed.Stop(player) return end
	race.reps += 1
	if race.reps < FirstNed.Goal then player:SetAttribute("NedReps", race.reps) else FirstNed.Beat(player) end
end)
-- (BossGateServer) the first win, race or F
function FirstNed.Beaten(player, coins: number)
	FirstNed.Stop(player)
	won:Fire(player, coins)
end
Players.PlayerRemoving:Connect(function(player) races[player] = nil end)

return FirstNed
]====] }
}
return (function(...)
-- Puts the money part of the new first minute into Studio (Edit). test/build.py joins src/ into build/patch.luau.
-- shared.First("dry")   finds every place, compiles every result, writes nothing
-- shared.First("apply") writes nothing if one place is not found exactly once
-- shared.First("undo")  every script back as it was, the new one gone (only while Studio stays open)
local EDITS, NEW = ...
local SES = game:GetService("ScriptEditorService")
local ROOT = { Shared = game.ReplicatedStorage.Shared, Server = game.ServerScriptService.Server, ServerScriptService = game.ServerScriptService, Client = game.StarterPlayer.StarterPlayerScripts }
local function at(path, make)
	local parts = string.split(path, ".")
	local node = ROOT[parts[1]]
	for i = 2, #parts - (if make then 1 else 0) do node = node and node:FindFirstChild(parts[i]) end
	return node, parts[#parts]
end
local function count(s, f) local n, i = 0, 1 while true do local a, b = s:find(f, i, true) if not a then return n end n += 1 i = b + 1 end end
local function write(s, src) SES:UpdateSourceAsync(s, function() return src end) end

shared.First = function(mode)
	if mode == "undo" then
		for _, b in shared.FirstBefore or {} do write(b[1], b[2]) end
		for _, s in shared.FirstNew or {} do s:Destroy() end
		local n = #(shared.FirstBefore or {})
		shared.FirstBefore, shared.FirstNew = nil, nil
		return "undone " .. n
	end
	local out, todo, bad, places = {}, {}, 0, 0
	for _, e in EDITS do
		local s = at(e[1])
		if not s then bad += 1 table.insert(out, "MISSING " .. e[1]) continue end
		local src = s.Source
		local crlf = src:find("\r\n", 1, true) ~= nil
		for i, c in e[2] do
			local f, t = c[1], c[2]
			if crlf then f, t = f:gsub("\n", "\r\n"), t:gsub("\n", "\r\n") end
			places += 1
			local n = count(src, f)
			if n ~= 1 then bad += 1 table.insert(out, "BAD " .. e[1] .. " #" .. i .. " found " .. n .. ": " .. c[1]:sub(1, 70)) continue end
			local a, b = src:find(f, 1, true)
			src = src:sub(1, a - 1) .. t .. src:sub(b + 1)
		end
		local fn, err = loadstring(src)
		if not fn then bad += 1 table.insert(out, "SYNTAX " .. e[1] .. " " .. tostring(err)) end
		table.insert(todo, { s, src })
	end
	for _, n in NEW do
		local parent, name = at(n[1], true)
		if not parent then bad += 1 table.insert(out, "NO PLACE for " .. n[1]) elseif parent:FindFirstChild(name) then bad += 1 table.insert(out, "ALREADY THERE " .. n[1]) end
		local fn, err = loadstring(n[3])
		if not fn then bad += 1 table.insert(out, "SYNTAX " .. n[1] .. " " .. tostring(err)) end
	end
	if mode == "apply" then
		if bad > 0 then return "NOT applied, nothing written:\n" .. table.concat(out, "\n") end
		shared.FirstBefore, shared.FirstNew = {}, {}
		for _, n in NEW do -- the new modules first: the edited scripts need them
			local parent, name = at(n[1], true)
			local s = Instance.new(n[2])
			s.Name, s.Source = name, n[3]
			s.Parent = parent
			table.insert(shared.FirstNew, s)
		end
		for _, t in todo do table.insert(shared.FirstBefore, { t[1], t[1].Source }) write(t[1], t[2]) end
		for _, t in todo do if t[1].Source ~= t[2] then bad += 1 table.insert(out, "NOT WRITTEN " .. t[1].Name) end end
	end
	return ("%s bad=%d scripts=%d places=%d new=%d\n%s"):format(mode, bad, #todo, places, #NEW, table.concat(out, "\n"))
end
return shared.First("dry")

end)(EDITS, NEW)
