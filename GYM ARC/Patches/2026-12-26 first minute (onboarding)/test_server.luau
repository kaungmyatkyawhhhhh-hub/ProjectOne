-- lune run test_server.luau : plays the first minute against a fake game, with the real FirstMinuteCore
local Core = require("./FirstMinuteCore")
local bad, n = 0, 0
local function eq(name, got, want) n += 1 if got ~= want then bad += 1 print("FAIL", name, "got", got, "want", want) end end
local function world(save)
	local w = { now = 0, on = nil, shows = {}, seats = 0, race = nil, wins = 0, coins = 0, over = false, benchFree = true, growWorks = true }
	w.data = { isNew = true, fresh = true, spurts = 0, reps = 0, needReps = 10, ned = false, bar = false }
	for k, v in save or {} do w.data[k] = v end
	w.d = {
		save = function() local c = table.clone(w.data) c.over = w.over or c.over if c.spurts > 0 then c.isNew = false end return c end,
		bench = function() return w.on == "FlatBench" end, machine = function() return w.on ~= nil end,
		seat = function() w.seats += 1 if w.benchFree then w.on = "FlatBench" end return w.benchFree end,
		leave = function() w.on = nil end,
		race = function(_, on) w.race = if on and w.on then 0 else nil end, racing = function() return w.race ~= nil end,
		buy = function() if w.coins >= 600 and not w.data.bar then w.coins -= 600 w.data.bar = true end end,
		show = function(_, step) table.insert(w.shows, step) end, over = function() w.over = true end,
	}
	w.s = Core.Join("p", 0, w.d)
	function w.run(sec) for _ = 1, math.ceil(sec / 0.2) do w.now += 0.2 if w.s then Core.Tick("p", w.s, w.now, w.d) end end end
	function w.say(e) Core.Say("p", w.s, e, w.now, w.d) end
	function w.lift(k) for _ = 1, k do w.data.reps += 1
		if w.race then w.race += 1 if w.race >= 8 then w.race = nil w.wins += 1 w.data.ned = true w.coins += 1000 end end -- (money's FirstNed)
		w.run(0.6) end end
	return w
end
local function toNed(w) w.say("ready") w.run(1) w.lift(10) w.say("grow") w.data.spurts = 1 w.say("grown") w.run(0.4) end

local w = world()
w.run(3) eq("no seat before PLAY", w.seats, 0)
toNed(w) eq("at Ned", w.s.step, "Ned") eq("seated again", w.on, "FlatBench")
w.say("shown") w.lift(8) w.run(0.4) eq("Ned beaten", w.s.step, "Coins") eq("one win", w.wins, 1)
w.say("counted") w.say("buy") w.run(0.4)
eq("whole way", table.concat(w.shows, " "), "Bench Ready Grow Ned Race Coins Shop Done") eq("stands up at the end", w.on, nil) eq("over is saved", w.over, true) eq("400 left", w.coins, 400)

w = world() w.say("ready") w.run(1) for _, e in { "grow", "grown", "shown", "counted", "buy", "won", "bought", "full", 7, {} } do w.say(e) end w.run(1)
eq("a cheater's messages do nothing", w.s.step, "Bench")

w = world() w.say("ready") w.run(1) w.lift(10) w.say("grow") w.say("grown") w.run(3) eq("no growth without the server", w.s.step, "Grow") w.run(21) eq("GROW is back", w.s.step, "Ready")
w = world() w.say("ready") w.run(1) w.lift(10) w.say("grow") w.data.spurts = 1 w.run(23) eq("message lost", w.s.step, "Ned")

w = world() toNed(w) w.say("shown") w.lift(3) w.on = nil w.run(1) local before = #w.shows w.run(20) eq("got off: Ned waits", w.s.step, "Ned") eq("no scene starts while off the bench", #w.shows, before) eq("not dragged back", w.on, nil)
w.on = "FlatBench" w.run(7) eq("lies down again", w.s.step, "Race") w.lift(7) eq("reps start again", w.s.step, "Race") w.lift(1) w.run(0.4) eq("then wins", w.s.step, "Coins")
w = world() toNed(w) w.say("shown") w.lift(3) w.race = nil w.run(0.2) eq("off and on again in a blink: a new race, not a dead one", w.s.step, "Ned")
w = world() toNed(w) w.on = nil w.run(1) w.data.ned = true w.run(0.4) eq("beat the real Ned on foot", w.s.step, "Coins")
w = world() toNed(w) w.say("shown") w.say("noBench") w.run(20) eq("no bench beside: walk", w.s.step, "Walk") eq("and off the bench, so the arrow shows", w.on, nil) w.data.ned = true w.run(0.4) eq("then coins", w.s.step, "Coins")

w = world() w.benchFree = false w.say("ready") w.run(20) eq("no bench: stops trying", w.s.want, false) w.lift(10) eq("any machine counts", w.s.step, "Ready")
w = world() w.say("ready") w.run(1) w.on = nil w.run(5) eq("walks off, stays off", w.on, nil) Core.Respawned(w.s) w.run(0.4) eq("after a respawn on the bench", w.on, "FlatBench")
w = world() w.on = "SquatRack" w.say("ready") w.run(1) eq("not pulled off another machine", w.on, "SquatRack")

w = world({ spurts = 1, ned = true }) eq("back in the shop", w.s.step, "Shop") w.say("ready") w.run(1) eq("no seat in the shop", w.seats, 0) w.say("buy") eq("600 with 0 coins: no bar", w.data.bar, false)
w.run(31) eq("nobody must buy", w.s.step, "Done")
w = world({ spurts = 1, ned = true }) w.say("ready") w.lift(1) eq("one tap too many keeps the card", w.s.step, "Shop") w.lift(1) eq("lifts again", w.s.step, "Done")
w = world({ fresh = false, reps = 40 }) eq("old save: GROW at once", w.s.step, "Ready") w.say("grow") w.data.spurts = 1 w.say("grown") w.run(0.4) eq("old save: then as today", w.s.step, "Done")
eq("old start: nothing", world({ isNew = false, fresh = false }).s, nil)
eq("grown twice: nothing", world({ spurts = 2 }).s, nil)
w = world({ spurts = 1, bar = true }) eq("has the bar, Ned not beaten: saved as over", w.over, true)
w = world() toNed(w) w.on = "SquatRack" w.data.spurts = 2 w.run(0.4) eq("grown twice ends it", w.s.step, "Done")
w = world() toNed(w) w.say("shown") w.say("noBench") w.data.bar = true w.run(0.4) eq("the bar bought elsewhere ends it", w.s.step, "Done")
w = world() toNed(w) w.on = "SquatRack" w.lift(61) eq("no free training for ever", w.s.step, "Done") eq("nobody is thrown off for it", w.on, "SquatRack")
w = world() w.say("ready") w.run(605) eq("nor all day", w.s.step, "Done")
w = world() w.on = "FlatBench" w.lift(5) eq("client script never came", w.s.step, "Done")
w = world() w.say("ready") w.run(1) w.data.spurts = 1 w.on = nil w.run(1.4) eq("grew some other way: seated for Ned", w.on, "FlatBench")
w = world() w.say("ready") w.run(1) w.lift(10) w.benchFree = false w.say("grow") w.data.spurts = 1 w.say("grown") w.seats = 0 w.run(20) eq("no bench after the growth: a few tries", w.seats <= 6 and w.seats >= 4, true)
for _, at in { "Ready", "Ned", "Race", "Walk", "Shop" } do
	w = world() w.s.step = at w.s.ready = true
	for _, e in { "full", "won", "bought", "left", "lifted", "timeout", "Done", 7 } do w.say(e) end
	eq("cheater in " .. at, w.s.step, at)
end
print(bad == 0 and ("ALL OK, %d checks"):format(n) or ("%d of %d FAILED"):format(bad, n))
