-- lune run test_client.luau : runs the real FirstMinuteClient in a fake game. Asks what the CHILD can do: taps alive? a button or the old arrow there?
local fs, luau, task = require("@lune/fs"), require("@lune/luau"), require("@lune/task")
local bad, n = 0, 0
local function eq(name, got, want) n += 1 if got ~= want then bad += 1 print("FAIL", name, "got", got, "want", want) end end
local function signal()
	local s = { list = {} }
	function s:Connect(f) local c = { f = f } s.list[c] = true c.Disconnect = function() s.list[c] = nil end return c end
	function s:Wait() local co = coroutine.running() local c c = s:Connect(function() c.Disconnect() task.spawn(co) end) return coroutine.yield() end
	function s.fire(...) for c in table.clone(s.list) do task.spawn(c.f, ...) end end
	return s
end
local function thing(attrs)
	local t = { a = attrs or {}, sig = {}, Archivable = true }
	function t:GetAttribute(k) return t.a[k] end
	function t:GetAttributeChangedSignal(k) t.sig[k] = t.sig[k] or signal() return t.sig[k] end
	function t:SetAttribute(k, v) if t.a[k] ~= v then t.a[k] = v if t.sig[k] then t.sig[k].fire() end end end
	function t:FindFirstChild(k) return rawget(t, "kids") and t.kids[k] or nil end
	function t:WaitForChild(k) return t[k] end
	return t
end
local function run(opts)
	opts = opts or {}
	local w = { said = {}, lift = false, grow = nil, count = nil, card = nil, shout = nil, ned = nil, raceOn = false }
	local p = thing({ FirstMinute = true, FirstStep = "Bench", FirstReps = 0, OnMachine = true }) p.UserId = 1 w.p = p
	local arm = { FindFirstChild = function(_, n, deep) return if n == "Card" and deep and w.oldCard == "arm" then {} else nil end }
	local pg = { FindFirstChild = function(_, n) return if n == "ArmResult" then arm else nil end }
	function p:WaitForChild(n) return if n == "PlayerGui" then pg else nil end
	local mine = thing({ MachineId = "FlatBench", UserId = 1 }) w.mine = mine
	local landed, met, banner = signal(), signal(), signal()
	w.landed, w.banner = landed, banner
	local function mod(name, t) return { __mod = t, __name = name } end
	local First = { Met = { Event = met }, Lift = function() w.lift = true w.grow = nil end, LiftAway = function() w.lift = false w.grow = nil end,
		Grow = function(f) if opts.growFails and opts.growFails > 0 then opts.growFails -= 1 error("planted") end w.lift = false w.grow = f end,
		Count = function(k) w.count = k end, Fill = function() end, Good = function() end, Hold = function() end, Race = function() end, Purse = function(k) w.purse = k return if k then "purse" else nil end, Shout = function(t) w.shout = t end,
		Card = function(c) w.card = c end, Clear = function() w.lift, w.grow, w.card = false, nil, nil end }
	local Remotes = { PlayerAction = { FireServer = function() end }, BossBanner = { OnClientEvent = banner }, FirstMinute = { FireServer = function(_, e) table.insert(w.said, e) end } }
	function Remotes:WaitForChild(k) return Remotes[k] end
	local Shared = { FirstLift = mod("FirstLift", { Landed = { Event = landed }, Say = function() end }),
		LiftView = mod("LiftView", { On = function() return true end, Enter = function() end, Before = function() end, Beside = function() end }),
		FirstRace = mod("FirstRace", { Watch = function() end, Stop = function() w.raceOn = false end, Bench = function() return nil end, Start = function() w.raceOn = not opts.noBench return w.raceOn end }),
		VFX = { FirstMinuteFX = mod("FX", { Warm = function() end, Clear = function() end, Rep = function() end, NedLoses = function(_, _, o) w.ned = o task.delay(0.1, o.done) return true end }),
			GrowthFX = mod("G", { Play = function(h) h.onGrow() end, WaitDone = function() task.wait(0.1) end }) },
		ClientData = mod("CD", { Get = function() return {} end }), Config = { Bars = mod("B", { List = { { price = 600 } }, Owned = function() return 0 end }), FirstMinute = mod("FM", { Reps = 10 }),
			Machines = mod("M", { ById = { FlatBench = { trains = "Chest" }, SquatRack = { trains = "Legs" }, Treadmill = { trains = "Stamina" } } }) },
		UI = { UIBus = mod("U", { WaitForMenu = function() end, CoinPill = "pill", CoinCount = function() end }), ResultCard = mod("RC", { IsShowing = function() return w.oldCard == "result" end }), IconMenus = { First = mod("First", First) } } }
	local RS = { Shared = Shared, Remotes = Remotes } function RS:WaitForChild(k) return RS[k] end
	local services = { Players = { LocalPlayer = p }, ReplicatedStorage = RS, CollectionService = { GetTagged = function() return { mine } end }, RunService = { Stepped = signal() } }
	w.warned = 0
	local env = { game = { GetService = function(_, k) return services[k] end }, workspace = thing(), task = task, os = os, math = math, table = table, tostring = tostring, tonumber = tonumber,
		pcall = pcall, ipairs = ipairs, pairs = pairs, error = error, warn = function() w.warned += 1 end, require = function(m) return assert(m.__mod, "no module") end }
	local src = fs.readFile("FirstMinuteClient.client.luau")
	if opts.plant then src = opts.plant(src) end
	task.spawn(luau.load(src, { environment = env }))
	task.wait(0.8)
	function w.step(name) p:SetAttribute("FirstStep", name) end
	function w.off() mine.a.UserId = nil p:SetAttribute("OnMachine", nil) end
	function w.on(id) mine.a.MachineId = id or "FlatBench" mine.a.UserId = 1 p:SetAttribute("OnMachine", true) end
	function w.dead() return p.a.FirstMinutePause == true end
	-- the old tutorial's arrow (order_edits): only off a machine and without the pause
	function w.arrow() return p.a.OnMachine ~= true and not w.dead() end
	return w
end
local tests = {}
function tests.start() local w = run() eq("says ready", w.said[1], "ready") eq("LIFT there", w.lift, true) eq("taps alive", w.dead(), false)
	w.on("Treadmill") w.p:SetAttribute("OnMachine", nil) w.p:SetAttribute("OnMachine", true) eq("no LIFT on a treadmill", w.lift, false) end
function tests.rep10() local w = run() w.landed.fire(9) w.step("Ready") task.wait(0.3) eq("GROW waits for the bar", w.grow, nil) w.landed.fire(10) task.wait(0.1) eq("10 is shown", w.count, 10) eq("GROW there", w.grow ~= nil, true) end
function tests.readyBack() local w = run() w.off() w.step("Ready") task.wait(0.1) eq("GROW at once when nothing moves", w.grow ~= nil, true) end
function tests.growError() local w = run({ growFails = 1 }) w.off() w.step("Ready") task.wait(1.4) eq("a broken GROW comes again", w.grow ~= nil, true) end
function tests.nedOff() local w = run() w.off() w.step("Ned") task.wait(0.5) eq("off the bench: taps alive", w.dead(), false) eq("off the bench: the arrow shows", w.arrow(), true)
	w.on("SquatRack") task.wait(0.4) eq("on a squat rack: LIFT works", w.lift and not w.dead(), true)
	w.on("FlatBench") task.wait(0.4) eq("back on the bench: his scene", w.dead(), true) task.wait(0.6) eq("scene over", w.said[#w.said], "shown") end
function tests.race() local w = run() w.step("Race") task.wait(0.1) eq("race on, taps alive", w.raceOn and w.lift and not w.dead(), true) end
function tests.raceNoBench() local w = run({ noBench = true }) w.step("Race") task.wait(0.1) eq("says noBench", w.said[#w.said], "noBench") w.off() w.step("Walk") task.wait(0.1) eq("walk: the arrow shows", w.arrow(), true) w.on("FlatBench") task.wait(0.1) eq("walk, back on a bench: LIFT works", w.lift and not w.dead(), true) end
function tests.coins() local w = run() w.step("Race") task.wait(0.1) w.banner.fire("NedRace", { coins = 1000, total = 1050 }) w.step("Coins") task.wait(0.2) eq("YOU WIN waits for the bar", w.shout, nil)
	w.landed.fire(8) task.wait(1.6) eq("then it comes", w.shout, "YOU WIN!") eq("only coins really paid", w.ned and w.ned.coins, 1000) eq("into the counter", w.ned and w.ned.counter, "purse") eq("counted up to the total", w.purse, 1050) eq("counted", w.said[#w.said], "counted") end
function tests.coinsF() local w = run() w.off() w.step("Coins") task.wait(2.4) eq("beaten with F: no second win", w.shout, nil) eq("and on it goes", w.said[#w.said], "counted") end
for _, kind in { "arm", "result" } do tests["shopF_" .. kind] = function() local w = run() w.oldCard = kind w.step("Shop") task.wait(1) eq("the old win card first (" .. kind .. ")", w.card, nil) w.oldCard = nil task.wait(0.3) eq("then the POWER BAR (" .. kind .. ")", w.card ~= nil, true) end end
function tests.shop() local w = run() w.step("Shop") task.wait(0.2) eq("card", w.card ~= nil, true) task.wait(5) eq("a tap too many is no rep", w.dead(), true) task.wait(1.1) eq("then taps live again", w.dead(), false)
	w.step(nil) w.p:SetAttribute("FirstMinute", nil) task.wait(0.1) eq("over: card gone, taps alive", w.card == nil and not w.dead(), true) end
-- the fault of the first version, planted again: the pause stays on while the child is off the bench
function tests.planted() local w = run({ plant = function(s) local t, c = s:gsub("\t\tpause%(false%) %-%- %(free meanwhile.-\n", "") assert(c == 1) return t end })
	w.off() w.step("Ned") task.wait(0.5) eq("the planted fault is seen", w.arrow(), false) end
local left = 0
for name, f in tests do left += 1 task.spawn(function() local ok, e = pcall(f) if not ok then bad += 1 print("FAIL", name, e) end left -= 1 end) end
while left > 0 do task.wait(0.1) end
print(bad == 0 and ("ALL OK, %d checks"):format(n) or ("%d of %d FAILED"):format(bad, n))
