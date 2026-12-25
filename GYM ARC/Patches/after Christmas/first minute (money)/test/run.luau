-- lune run test/run <folder of copies>: the REAL scripts, on a fake server. Without the patch most checks must FAIL, with it all PASS.
local process = require("@lune/process")
local World = require("./world")
local folder = process.args[1]
local pass, fail = 0, 0
local function check(name, ok, seen) if ok then pass += 1 else fail += 1 end print((if ok then "PASS " else "FAIL ") .. name .. (if ok or seen == nil then "" else "   (saw " .. tostring(seen) .. ")")) end
local function section(name, f) print("-- " .. name) local ok, err = pcall(f) if not ok then fail += 1 print("FAIL " .. name .. " stopped: " .. tostring(err):sub(1, 300)) end end

local function server(share: number?, ready)
	local W = World(folder)
	W.RS:SetAttribute("Live_FastStart_Enabled", true)
	if ready ~= false then W.RS:SetAttribute("LiveConfigReady", true) end
	if share then W.RS:SetAttribute("Live_FirstMinute_Share", share) end
	W.stub.BodyService = setmetatable({}, { __index = function() return function() end end })
	W.rolls = 0
	W.stub.TrainerService = { AddFreeRolls = function(_, n) W.rolls += n end, AddSpotRolls = function() end, Refresh = function() end }
	W.PD, W.Title, W.Mile, W.An = W.req(W.Server.PlayerData), W.req(W.Server.TitleService), W.req(W.Server.SpurtMilestoneService), W.req(W.Server.Analytics)
	W.GS, W.Mu, W.Ma, W.On = W.req(W.Config.GrowthSpurts), W.req(W.Config.Muscles), W.req(W.Config.Machines), W.req(W.Config.Onboarding)
	W.On.NedFirst = true -- (onboarding's part: Ned before the shop)
	W.Ev, W.Set = W.req(W.Server.GameEvents), W.req(W.Server.SetPay)
	W.PD.Start() W.Mile.Start() W.req(W.Server.Milestones).Start()
	W.PD.Loaded:Connect(function(p) W.An.Joined(p, W.PD.Get(p)) end) -- (= ActionService, the live save)
	local Workspace = W.WS
	local npcs = W.node("NPCs", Workspace) local ned = W.node("NoodleNed", npcs, "Model") local root = W.node("HumanoidRootPart", ned, "Part") local prompt = W.node("LiftOffPrompt", root, "ProximityPrompt")
	W.run(W.SSS.kids.BossGateServer)
	W.An.Workspace = nil
	function W.enter(id) W.kicked = nil local p = W.join(id) W.players.PlayerAdded:Fire(p) return p, W.PD.Get(p) end
	function W.leave(p) for i = #W.players.PlayerRemoving.fns, 1, -1 do W.players.PlayerRemoving.fns[i](p) end table.remove(W.players.list, table.find(W.players.list, p)) end
	function W.progress(d) return W.GS.Progress(d, W.Mu.Groups, W.Ma.TrainableMuscles(d.growthSpurts)) end
	-- one accepted rep, as the end of MachineService.lift does it (EXP on the given muscle, TitleService.OnRep, the "Rep" event)
	function W.rep(p, muscle, xp) W.clock += 1.4 if muscle then W.PD.AddMuscleXp(p, muscle, xp or 5) end W.Title.OnRep(p) W.Ev.Fire("Rep", p, 1, { machineId = "FlatBench" }) W.Set.OnRep(p, "FlatBench", { weight = 45, work = 45, valid = true }) end
	function W.ned(p) W.clock += 5 prompt.Triggered:Fire(p) end
	function W.funnel() local o = {} for _, e in W.log do if e[1] == "LogOnboardingFunnelStepEvent" then table.insert(o, e) end end return o end
	function W.moments() local o = {} for _, e in W.log do if e[1] == "LogCustomEvent" and e[2] == "FirstSession" then o[e[4].f1] = e[4].f2 end end return o end
	return W
end
local function names(list) local o = {} for _, e in list do table.insert(o, e[3]) end return table.concat(o, " > ") end
local function grow(W, p) local ok = W.PD.GrowthSpurt(p) if ok then W.An.GrowthSpurt(p, W.PD.Get(p)) end return ok end

section("1. Growth Spurt 1 = 10 reps", function()
	for _, m in { "Lats", "MidChest", "Abs" } do
		local W = server(100) local p, d = W.enter(11)
		for i = 1, 9 do W.rep(p, m) end
		local a = W.progress(d)
		check(m .. ": 9 reps = 90%, not ready", not a.ready and math.abs(W.GS.Share(a, W.Mu.Groups) - 0.9) < 1e-6, W.GS.Share(a, W.Mu.Groups))
		check(m .. ": the server refuses to grow at 9 reps", W.PD.GrowthSpurt(p) == false)
		W.rep(p, m)
		check(m .. ": 10 reps = full, grows", W.progress(d).ready == true and grow(W, p) == true and d.growthSpurts == 1)
	end
	local W = server(100) local p, d = W.enter(12)
	for i = 1, 3 do W.rep(p, "MidChest", 1e7) W.PD.AddMuscleXp(p, "Quads", 1e7) end
	check("huge EXP (weights, boosts, genes) in 3 reps: still 30%", math.abs(W.GS.Share(W.progress(d), W.Mu.Groups) - 0.3) < 1e-6 and not W.progress(d).ready)
	check("have / need on the bar are 3 / 10", select(1, W.GS.Amounts(W.progress(d), W.Mu.Groups)) == 3 and select(2, W.GS.Amounts(W.progress(d), W.Mu.Groups)) == 10)
	for i = 1, 7 do W.rep(p) end
	check("reps without EXP (treadmill) count too", W.progress(d).ready == true)
	grow(W, p)
	local zero = true for _, m in d.muscles do if m.level ~= 0 or m.xp ~= 0 then zero = false end end
	check("every muscle at 0 after growing", zero)
	local first = W.progress(d)
	check("Growth Spurt 2 asks its normal goal, all groups", first.reps == nil and first.goalGroups == nil and first.total == #W.Mu.Groups and first.ready == false and math.abs(first.required - W.GS.Stages[2].requiredLevel) < 0.01, first.required)
	for i = 1, 30 do W.rep(p) end
	check("30 more reps alone don't fill Growth Spurt 2", W.progress(d).ready == false)
	d.growthSpurts = 0
	check("back at spurt 0 after a reset: the old rule, not 10 reps", W.progress(d).goalGroups ~= nil and W.progress(d).reps == nil and d.onboarding.grown == true)
end)

section("1b. goals 1 (old start) to 25 unchanged", function()
	local W = server(0) local _, d = W.enter(13)
	local seen = {}
	for n = 0, 24 do d.growthSpurts = n local pr = W.progress(d) table.insert(seen, ("%.3f"):format(pr.required)) end
	local want = {} for n = 1, 25 do table.insert(want, ("%.3f"):format(W.GS.Stages[n].requiredLevel)) end
	check("the 25 goals", table.concat(seen, ",") == table.concat(want, ","))
	d.growthSpurts = 0
	check("old start: chest and legs", W.progress(d).goalGroups ~= nil and W.progress(d).goalGroups.Chest == true)
end)

section("1c. speed of a clicker", function()
	local W = server(100)
	local Guard, G = W.req(W.Server.Guard), W.req(W.Config.Gains)
	local p = W.join(99) local t, n, last = W.clock, 0, -math.huge
	while n < 10 do W.clock += 0.01 if W.clock - last >= G.RepCooldown * 0.5 and Guard.Allow(p, "lift", G.MaxRepsPerSecond, G.RepBurst) then n += 1 last = W.clock end end
	print(("     info: spamming every 10 ms, the server takes 10 reps in %.1f s"):format(W.clock - t))
	check("a spammer still needs 10 accepted reps, over 3 s", W.clock - t > 3)
end)

section("1d. leave, return, old saves", function()
	local W = server(100) local p, d = W.enter(21)
	for i = 1, 6 do W.rep(p, "Lats") end
	W.leave(p)
	local p2, d2 = W.enter(21)
	check("comes back at rep 6", W.progress(d2).reps == 6, W.progress(d2).reps)
	for i = 1, 4 do W.rep(p2, "Lats") end W.leave(p2)
	local p3, d3 = W.enter(21)
	check("comes back at a full bar: ready, not grown behind their back", W.progress(d3).ready == true and d3.growthSpurts == 0, d3.growthSpurts)
	check("the tap grows", grow(W, p3) == true and d3.growthSpurts == 1)
	-- an old save: never grew, 25 reps on the bench, no group yet
	local V = server(100)
	local T = V.req(V.Server.DataTemplate).new()
	T.stats.totalReps, T.onboarding.tutorialStep, T.coins, T.meta.sessions = 25, 14, 777, 3
	V.store["31"] = T V.store["Player_31"] = T
	local key for k in V.store do key = k end
	local q, e = V.enter(31)
	if e.stats.totalReps ~= 25 then for _, k in { "31", "Player_31", "P_31", "u31" } do V.store[k] = nil end error("the old save was not read, find the key") end
	check("old save that never grew, 25 reps: old start, even at 100%", e.onboarding.start == "old" and V.progress(e).ready ~= true and V.progress(e).reps == nil, e.onboarding.start)
	-- the rule itself (26 Dec): who lifted before getting the new start never gets it
	local FM = V.req(V.Shared.Config.FirstMinute)
	local function who(o, reps, share) local s = { onboarding = o, stats = { totalReps = reps }, growthSpurts = 0 } FM.Assign(s, 5, share) return s.onboarding.start end
	check("joined at share 0, lifted, share goes to 100: stays old", who({ start = "old", tutorialStep = 3 }, 7, 100) == "old")
	check("joined at share 0, no rep yet, share goes to 100: new", who({ start = "old", tutorialStep = 1 }, 0, 100) == "new")
	check("began new, 6 reps, comes back: still new", who({ start = "new", tutorialStep = 1 }, 6, 100) == "new")
	check("began new, share goes to 0: old", who({ start = "new", tutorialStep = 1 }, 6, 0) == "old")
	local GS = V.req(V.Shared.Config.GrowthSpurts)
	local real = GS.FirstGrowthSince
	local function mark(reps, spurts, on) GS.FirstGrowthSince = function() return on end local s = { onboarding = {}, stats = { totalReps = reps }, growthSpurts = spurts } FM.MarkBody(s) return s.onboarding.size0 == true end
	check("body mark: only a save with no rep and no growth, only while the switch is on", mark(0, 0, 1) and not mark(3, 0, 1) and not mark(0, 2, 1) and not mark(0, 0, nil))
	GS.FirstGrowthSince = real
	check("a save from before this update is not in the comparison", q.attr.StartGroup == "mixed", q.attr.StartGroup)
	check("old save keeps its coins and is not 'fresh'", e.coins == 777 and not e.onboarding.startFresh)
	-- a save that grew before
	local U = server(100) local T2 = U.req(U.Server.DataTemplate).new()
	T2.stats.totalReps, T2.growthSpurts, T2.onboarding.tutorialStep = 300, 3, 100
	U.store["32"] = T2 U.store["Player_32"] = T2
	local r, f = U.enter(32)
	check("a save that grew before: no group, same goal", f.growthSpurts == 3 and f.onboarding.start == nil and r.attr.StartGroup == nil and U.progress(f).reps == nil)
end)

section("2. coins", function()
	local W = server(100) local p, d = W.enter(41)
	local FM = W.req(W.Config.FirstMinute)
	check("0 coins at the start, counter away", d.coins == 0 and FM.HideCoins(d) == true, d.coins)
	for i = 1, 10 do W.rep(p, "MidChest") end
	local M = W.req(W.Config.Milestones).Coins
	local early = d.coins
	check("on the way only the real extras (first 10 reps, a set), no 25/50/75/90% coins or rolls", early == (M.reps10 or 0) + (if W.req(W.Config.Milestones).SetReps <= 10 then M.set else 0) + 60 and W.rolls == 0, early)
	local said = false for _, f in W.fired do if f[1] == "PlayerEvent" and f[2] == "Notify" then said = true end end
	check("no coin words while the counter is away", not said)
	grow(W, p)
	check("still away after growing", FM.HideCoins(d) == true)
	W.ned(p)
	check("Ned's win pays 1,000 on top and shows the counter", d.coins == early + 1000 and FM.HideCoins(d) == false, d.coins)
	W.ned(p)
	check("only once", d.coins == early + 1000, d.coins)
	local coinsAt, winAt = nil, nil
	for i, f in W.fired do local path = f[2] if type(path) == "table" then if path[1] == "coins" and f[3] == early + 1000 and not coinsAt then coinsAt = i end if path[2] == "beatNed" and not winAt then winAt = i end end end
	check("the coins reach the phone before the win does", coinsAt ~= nil and winAt ~= nil and coinsAt < winAt, tostring(coinsAt) .. " / " .. tostring(winAt))
	local ok = W.PD.BuyBar(p, "Iron")
	check("the POWER BAR costs 600 coins", ok == true and d.coins == early + 400, d.coins)
	W.leave(p) local _, d2 = W.enter(41)
	check("back after Ned: counter there", FM.HideCoins(d2) == false)
	local N = server(100) local np, nd = N.enter(43) N.ned(np)
	check("Ned with nothing done before: 1,000, enough for the bar", nd.coins == 1000 and N.PD.BuyBar(np, "Iron") == true, nd.coins)
	N.leave(np) N.RS:SetAttribute("Live_FirstMinute_Share", 0) np, nd = N.enter(43)
	for i = 1, 10 do N.rep(np, "MidChest", 1e7) end
	check("switch to 0 after Ned: the bar rewards aren't paid a second time", N.rolls == 0 and FM.FinishBonus(nd, 750) == 500 and nd.coins == 400 + early, nd.coins)
	-- the same money in both starts, up to the end of the tutorial (Ned + bar rewards + fill gift + finish)
	local G = W.GS local gift = 0 for _, s in W.On.Steps do if s.id == "FillBar" then gift = s.gift.coins end end
	local bar = 0 for i = 1, #G.Milestones do bar += G.MilestoneReward(i, 0) end
	check("same total as the old start", FM.NedCoins + FM.FinishCoins == 250 + bar + gift + W.On.FinishCoins, bar)
	local rolls = 0 for _, n in G.MilestoneRolls do rolls += n end
	check("same free rolls", FM.Rolls == rolls, rolls)
	local O = server(0) local q, e = O.enter(42) O.rep(q, "MidChest", 1)
	O.ned(q)
	check("old start: Ned pays 250 as today", e.coins == 250, e.coins)
end)

section("2b. the real ActionService: step gift and finish bonus", function()
	for _, share in { 100, 0 } do
		local W = server(share)
		W.Loaded = nil
		W.req(W.Server.ActionService).Start()
		local p, d = W.enter(45)
		local act = W.RS.kids.Remotes.PlayerAction
		local function step(n) W.clock += 2 act.OnServerEvent:Fire(p, "TutorialStep", n) end
		for i = 2, 4 do step(i) end
		local bar = d.coins
		check(share .. "%: " .. (if share == 100 then "no 100 on the way" else "the step gift of 100 as today"), d.onboarding.tutorialStep == 4 and bar == (if share == 100 then 0 else 100), bar)
		if share == 100 then W.ned(p) else W.PD.AddCoins(p, 0) end
		d.growthSpurts = 1 d.onboarding.tutorialStep = #W.On.Steps
		local before = d.coins step(W.On.Done)
		check(share .. "%: finish bonus " .. (if share == 100 then "500 and 3 rolls" else "750 as today"), d.coins - before == (if share == 100 then 500 else 750) and W.rolls == (if share == 100 then 3 else 0), tostring(d.coins - before) .. " / " .. W.rolls)
	end
end)

section("3. the funnel", function()
	local W = server(100) local p, d = W.enter(51)
	check("joined", names(W.funnel()) == "01. Joined", names(W.funnel()))
	W.rep(p, "MidChest")
	check("the first rep counts at once", names(W.funnel()) == "01. Joined > 02. First rep", names(W.funnel()))
	for i = 1, 9 do W.rep(p, "MidChest") end
	check("10 reps and bar full, before growing", names(W.funnel()):find("03. 10 reps > 04. Growth bar full", 1, true) ~= nil and not names(W.funnel()):find("05.", 1, true), names(W.funnel()))
	grow(W, p) W.ned(p) W.PD.BuyBar(p, "Iron")
	local f = W.funnel()
	check("all 7 in order, once", names(f) == "01. Joined > 02. First rep > 03. 10 reps > 04. Growth bar full > 05. Growth Spurt 1 > 06. Ned or the POWER BAR > 07. Ned and the POWER BAR", names(f))
	local groups = true for i, e in f do if e[2] ~= i or type(e[4]) ~= "table" or e[4].f1 ~= "new" then groups = false end end
	check("the group is on every step", groups)
	W.leave(p) W.enter(51)
	check("nothing twice after a rejoin", #W.funnel() == 7, #W.funnel())
	-- old start: bar bought before Ned
	local O = server(0) local q, e = O.enter(52)
	for i = 1, 5 do O.rep(q, "MidChest", 1e6) end
	check("old start: 5 reps, half a bar, no 'bar full'", names(O.funnel()) == "01. Joined > 02. First rep", names(O.funnel()))
	for _, m in O.Mu.List do O.PD.AddMuscleXp(q, m.id, 1e7) end
	for i = 1, 5 do O.rep(q) end
	check("old start: bar full is its own step", names(O.funnel()):find("04. Growth bar full", 1, true) ~= nil and not names(O.funnel()):find("05.", 1, true), names(O.funnel()))
	grow(O, q) O.PD.AddCoins(q, 1000, "Test") O.PD.BuyBar(q, "Iron")
	check("shop first: 06, not 07", names(O.funnel()):sub(-28) == "06. Ned or the POWER BAR" or names(O.funnel()):find("06. Ned or the POWER BAR", 1, true) ~= nil and not names(O.funnel()):find("07.", 1, true))
	O.ned(q)
	check("then Ned: 07, group off (share 0)", O.funnel()[7] ~= nil and O.funnel()[7][4].f1 == "off")
end)

section("3b. standing still, leaving fast, 5 minutes", function()
	local W = server(100) local p = W.enter(61)
	for i = 1, 64 do W.tick(5) end
	local m = W.moments()
	check("5 minutes standing still: the event says so ...", m["5 min played"] == "new" and m["1 min played"] == "new")
	check("... and no funnel counts a rep or growth", names(W.funnel()) == "01. Joined", names(W.funnel()))
	local other = 0 for _, e in W.log do if e[1] == "LogFunnelStepEvent" and e[2] == "FirstSession" then other += 1 end end
	check("no FirstSession funnel (its time steps marked the first rep as done)", other == 0, other)
	local V = server(100) local q = V.enter(62)
	V.rep(q, "MidChest") V.leave(q)
	local exit = false for _, e in V.log do if e[2] == "Exit_BeforeFirstRep" then exit = true end end
	check("leaves right after the first rep: counted, no 'left before the first rep'", V.moments()["First rep"] == "new" and not exit)
	local U = server(100) local r = U.enter(63) U.tick(5) U.leave(r)
	exit = false for _, e in U.log do if e[2] == "Exit_BeforeFirstRep" then exit = true end end
	check("leaves without a rep: said", exit)
end)

section("4. the split", function()
	local W = server(100) local FM = W.req(W.Config.FirstMinute)
	local function save() return { onboarding = { tutorialStep = 1 }, stats = { totalReps = 0 }, growthSpurts = 0 } end
	local n, stable, ladder = 0, true, true
	for id = 1e9, 1e9 + 99999 do
		local d = save() local g = FM.Assign(d, id, 50) if g == "new" then n += 1 end
		if FM.Assign(d, id, 50) ~= g then stable = false end
	end
	check("50%: half of 100,000 players", math.abs(n / 1e5 - 0.5) < 0.005, n)
	check("fixed per player", stable)
	check("0% = off (old start), 100% = new", FM.Assign(save(), 7, 0) == "off" and FM.Assign(save(), 7, 100) == "new")
	local idNew, idOld for id = 1, 200 do if FM.Bucket(id) < 50 then idNew = idNew or id else idOld = idOld or id end end
	local d = save() FM.Assign(d, idNew, 50) check("50 -> 0: old at the next join, counted as mixed", FM.Assign(d, idNew, 0) == "mixed" and not FM.Is(d))
	d = save() FM.Assign(d, idOld, 50) check("50 -> 100: new at the next join, counted as mixed", FM.Assign(d, idOld, 100) == "mixed" and FM.Is(d))
	d = save() FM.Assign(d, idOld, 0) check("began before the split: mixed", FM.Assign(d, idOld, 50) == "mixed")
	d = save() check("switch not there yet: nothing decided, not in the comparison", FM.Assign(d, idNew, nil) == "unknown" and d.onboarding.start == nil and FM.Assign(d, idNew, 50) == "mixed")
	local V = server(100, false) V.clock = 1000 local t0 = V.clock
	V.env.workspace = V.WS
	V.onWait = function() if V.clock - t0 > 1 then V.RS:SetAttribute("LiveConfigReady", true) end end
	local p = V.enter(71) check("first player of a fresh server waits for the switch", p.attr.StartGroup == "new" and V.clock - t0 < 3, p.attr.StartGroup)
	local U = server(100, false) U.clock = 1000 t0 = U.clock local q = U.enter(72)
	print("     info: waited " .. (U.clock - t0) .. " s")
	check("Configs never come: 5 s at most, then the old start", U.clock - t0 < 6 and q.attr.StartGroup == "unknown" and U.PD.Get(q) ~= nil and U.progress(U.PD.Get(q)).goalGroups ~= nil, q.attr.StartGroup)
	local off = server(0) local r, e = off.enter(73)
	for i = 1, 9 do off.rep(r, "MidChest") end
	check("0%: the old bar and its rewards", off.progress(e).reps == nil and off.progress(e).goalGroups ~= nil and r.attr.StartGroup == "off")
end)

section("5. found by the separate review", function()
	local W = server(100) W.On.NedFirst = nil
	local p, d = W.enter(81)
	check("share 100 without onboarding's step order: the old start", p.attr.StartGroup == "off" and W.progress(d).reps == nil, p.attr.StartGroup)
	local V = server(100) V.PD.Loaded:Connect(function() end)
	local q = V.join(82) V.An.Joined = V.An.Joined
	V.players.PlayerAdded:Fire(q) table.clear(V.log)
	local copy = V.req(V.Server.DataTemplate).new() V.An.Joined(q, copy) V.rep(q, "MidChest")
	check("Offers_Off = Analytics (a frozen copy): no half funnel", #V.funnel() == 0, names(V.funnel()))
end)

section("6. Ned's race on the server, FirstReps, the counter on the phone (onboarding, lifting, menus)", function()
	local W = server(100)
	local bench = {}
	local on = {}
	W.stub.MachineService = { SessionOf = function(p) return on[p] end }
	local FN = W.req(W.Server.FirstNed)
	local told = {} FN.Won:Connect(function(p, coins) table.insert(told, coins) end)
	local p, d = W.enter(91)
	check("FirstReps is 0 at the join", p.attr.FirstReps == 0, p.attr.FirstReps)
	for i = 1, 6 do W.rep(p, "MidChest") end
	check("FirstReps follows every counted rep", p.attr.FirstReps == 6, p.attr.FirstReps)
	W.leave(p) p, d = W.enter(91)
	check("FirstReps is there after coming back", p.attr.FirstReps == 6, p.attr.FirstReps)
	on[p] = bench
	check("no race before the growth", FN.Start(p) == false)
	for i = 1, 4 do W.rep(p, "MidChest") end grow(W, p)
	on[p] = nil check("no race off the bench", FN.Start(p) == false)
	on[p] = bench
	for i = 1, 9 do W.rep(p, "MidChest") end
	check("reps without a race win nothing", (d.stats.beatNed or 0) == 0)
	check("the race starts", FN.Start(p) == true and p.attr.NedReps == 0)
	local before = d.coins
	for i = 1, 7 do W.rep(p, "MidChest") end
	check("7 reps: not won", (d.stats.beatNed or 0) == 0 and p.attr.NedReps == 7 and #told == 0, p.attr.NedReps)
	table.clear(W.fired)
	W.rep(p, "MidChest")
	check("8 reps: won, 1,000 paid, told once", d.stats.beatNed == 1 and d.coins - before >= 1000 and #told == 1 and told[1] == 1000, told[1])
	local got, say for _, f in W.fired do if f[2] == "NedRace" then got = f[3] end if f[2] == "Say" then say = true end end
	check("the phone hears the real number, no old line or card", got ~= nil and got.coins == 1000 and got.total <= d.coins and got.total >= 1000 and not say)
	for i = 1, 8 do W.rep(p, "MidChest") end
	check("no second race, no second pay", FN.Start(p) == false and d.stats.beatNed == 1 and #told == 1)
	local paidBefore = d.coins W.ned(p) check("F on Ned afterwards pays nothing", d.coins == paidBefore and d.onboarding.nedPaid == true and d.stats.beatNed == 2)
	-- another machine in the middle, F in the middle, the old start
	local q, e = W.enter(92) on[q] = bench for i = 1, 10 do W.rep(q, "MidChest") end grow(W, q)
	FN.Start(q) for i = 1, 5 do W.rep(q, "MidChest") end on[q] = {} for i = 1, 5 do W.rep(q, "MidChest") end
	check("another machine in the middle: the race is over, not won", (e.stats.beatNed or 0) == 0 and q.attr.NedReps == nil, q.attr.NedReps)
	on[q] = {} FN.Start(q) for i = 1, 5 do W.rep(q, "MidChest") end on[q] = {} for i = 1, 3 do W.rep(q, "MidChest") end
	check("off and on again without a new Start: not won", (e.stats.beatNed or 0) == 0 and q.attr.NedReps == nil)
	FN.Start(q) for i = 1, 5 do W.rep(q, "MidChest") end W.ned(q) local c = e.coins for i = 1, 5 do W.rep(q, "MidChest") end
	check("beaten with F in the middle: paid once, Won fires, no race left", e.stats.beatNed == 1 and #told == 2 and told[2] == 1000 and q.attr.NedReps == nil and e.coins - c < 1000, e.coins - c)
	local O = server(0) O.stub.MachineService = { SessionOf = function() return bench end }
	local OF = O.req(O.Server.FirstNed) local r, f = O.enter(93) f.growthSpurts = 1
	check("old start: no race, no FirstReps", OF.Start(r) == false and r.attr.FirstReps == nil)
	-- the steps as events
	W.An.FirstStep(q, "Race") W.An.FirstStep(q, "Race")
	local n = 0 for _, l in W.log do if l[2] == "FirstMinute" and l[4].f1 == "Race" and l[4].f2 == "new" then n += 1 end end
	check("a step is one event with its group", n == 1, n)
end)

section("6b. the counter: the real TopBarClient", function()
	local function client(attrs, data)
		local W = World(folder)
		local me = W.join(7) for k, v in attrs do me.attr[k] = v end
		W.players.LocalPlayer = me
		local pill = { label = "", on = true, widget = W.node("Coins") }
		local function chain() return pill end
		pill.setImage, pill.modifyTheme, pill.unlock, pill.oneClick, pill.bindEvent = chain, chain, chain, chain, chain
		function pill.setLabel(_, t) pill.label = t return pill end
		function pill.setEnabled(_, v) pill.on = v return pill end
		local other = setmetatable({ widget = W.node("Level") }, { __index = function() return function(t) return t end end })
		local changed = W.node("c", nil, "BindableEvent")
		local fly = { n = 0 }
		local empty = setmetatable({}, { __index = function() return function() return {} end end })
		W.stub.TopBar = { NewIcon = function(name) return if name == "Coins" then pill else other end, CoinsPosition = function() end }
		W.stub.Kit = setmetatable({ Format = function(x) return tostring(x) end, LastCoinFly = -1e9, CoinFly = function() fly.n += 1 return 0.5 end }, { __index = function() return function() return {} end end })
		W.stub.UIBus = { OpenShop = {}, OpenStats = {} }
		W.stub.Theme = setmetatable({ Colors = { Gold = { ToHex = function() return "ffffff" end } } }, { __index = empty })
		W.stub.UI = { IconArt = {}, Icon3D = {} }
		W.stub.Notify = empty
		W.stub.ClientData = { Get = function() return data end, Changed = changed.Event }
		W.stub.Layout = { Screen = function() return { X = 800, Y = 600 } end }
		W.run(W.game.kids.StarterPlayer.kids.StarterPlayerScripts.kids.TopBarClient)
		return W, pill, function(path) changed.Event:Fire(path) end, fly
	end
	local function save(t) local W = server(100) local _, d = W.enter(95) for k, v in t do d[k] = v end return d end
	local d = save({ coins = 360, growthSpurts = 1 })
	local W, pill, change, fly = client({ FirstMinute = true }, d)
	check("away in the first minute", pill.on == false)
	d.coins = 1360 change({ "coins" })
	check("the coins alone don't bring it", pill.on == false)
	d.stats.beatNed = 1 change({ "stats", "beatNed" })
	check("Ned beaten: there, at 0, no coins of my own", pill.on == true and pill.label == "0" and fly.n == 0, pill.label)
	W.stub.UIBus.CoinCount(1, 4)
	check("a quarter of the coins landed: 340", pill.label == "340", pill.label)
	change({ "coins" })
	check("the same number again doesn't restart it", pill.label == "340", pill.label)
	W.stub.UIBus.CoinCount(4, 4)
	check("all landed: the real number", pill.label == "1360", pill.label)
	W, pill = client({ FirstMinute = true, FirstButtons = "Store" }, d)
	check("back at the shop step: there at once with the number", pill.on == true and pill.label == "1360", pill.label)
	d.stats.beatNed = 0 W, pill, change = client({ FirstMinute = true }, d) d.stats.beatNed = 1 change({ "stats", "beatNed" })
	for _, x in W.delays do if x[1] == 4 then x[2]() end end
	check("no coins came: the real number after 4 s", pill.label == "1360", pill.label)
	d.stats.beatNed = 0 d.onboarding.firstOver = nil
	W, pill, change = client({ FirstMinute = true }, d) check("Ned not beaten: away", pill.on == false)
	d.onboarding.firstOver = true change({ "onboarding", "firstOver" })
	check("the first minute ended without Ned (firstOver): there", pill.on == true)
	local old = save({ coins = 777 }) old.onboarding.start, old.onboarding.startFresh = "old", nil
	W, pill = client({}, old) check("old start: there at once with the number", pill.on ~= false and pill.label == "777", pill.label)
end)

print(("\n%d PASS, %d FAIL"):format(pass, fail))
if fail > 0 then process.exit(1) end
