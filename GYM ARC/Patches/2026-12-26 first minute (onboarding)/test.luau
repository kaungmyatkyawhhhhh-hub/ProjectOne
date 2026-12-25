-- lune run test.luau
local Flow = require("./FirstMinuteFlow")
local bad, n = 0, 0
local function eq(name, got, want) n += 1 if got ~= want then bad += 1 print("FAIL", name, "got", got, "want", want) end end
local S = function(t) t.group = t.group or "new" t.spurts = t.spurts or 0 return t end
-- who gets it
eq("new player", Flow.Start(S({})), "Bench")
eq("comes back at rep 6", Flow.Start(S({ reps = 6 })), "Bench")
eq("old save, never grew, 10 reps", Flow.Start(S({ reps = 40 })), "Ready")
eq("grown, left before Ned", Flow.Start(S({ spurts = 1, reps = 10 })), "Ned")
eq("beat Ned, left before the shop", Flow.Start(S({ spurts = 1, ned = true })), "Shop")
eq("bought", Flow.Start(S({ spurts = 1, ned = true, bought = true })), "Done")
eq("grown twice", Flow.Start(S({ spurts = 2 })), "Done")
eq("over", Flow.Start(S({ over = true })), "Done")
eq("old start", Flow.Start(S({ group = "old" })), "Done")
eq("no group (old save, not rolled)", Flow.Start({ spurts = 1 } :: any), "Done")
-- share
for _, share in { 0, 50, 100 } do
	local c = 0
	for id = 5000000001, 5000010000 do if Flow.Group(id, share) == "new" then c += 1 end end
	eq("share " .. share, math.abs(c / 100 - share) <= 1, true)
end
-- the straight way
local save, step = S({}), "Bench"
for _, e in { { "full", "Ready" }, { "grow", "Grow" }, { "grown", "Ned" }, { "shown", "Race" }, { "won", "Coins" }, { "counted", "Shop" }, { "bought", "Done" } } do
	step = Flow.Next(step, e[1], save) eq("way " .. e[1], step, e[2])
end
-- trouble
eq("growth never came", Flow.Next("Grow", "timeout", S({})), "Ready")
eq("growth came, message lost", Flow.Next("Grow", "timeout", S({ spurts = 1 })), "Ned")
eq("no bench beside", Flow.Next("Race", "noBench", save), "Shop")
eq("got off in the race", Flow.Next("Race", "left", save), "Ned")
eq("double tap on GROW", Flow.Next("Grow", "grow", save), "Grow")
eq("late win", Flow.Next("Shop", "won", save), "Shop")
-- every step can reach Done with any mix of events, and every scene step has a way out by itself
local events = { "full", "grow", "grown", "shown", "won", "counted", "bought", "closed", "timeout", "noBench", "left" }
for _, s in Flow.Steps do
	eq("buttons " .. s, type(Flow.Buttons[s]), "string")
	if Flow.Limit[s] then eq("limit leaves " .. s, Flow.Next(s, "timeout", S({ spurts = 1 })) ~= s, true) end
	local seen, todo = { [s] = true }, { s }
	while #todo > 0 do local at = table.remove(todo) for _, e in events do local to = Flow.Next(at, e, S({ spurts = 1 })) if not seen[to] then seen[to] = true table.insert(todo, to) end end end
	eq("reaches Done from " .. s, seen.Done, true)
end
-- a button once met never goes away again
local last = 0
for _, s in Flow.Steps do eq("buttons only grow " .. s, #Flow.Buttons[s] >= last, true) last = #Flow.Buttons[s] end
print(bad == 0 and ("ALL OK, %d checks"):format(n) or ("%d of %d FAILED"):format(bad, n))
