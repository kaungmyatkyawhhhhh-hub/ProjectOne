-- lune run test.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Flow = require("./FirstMinuteFlow")
local bad, n = 0, 0
local function eq(name, got, want) n += 1 if got ~= want then bad += 1 print("FAIL", name, "got", got, "want", want) end end
local function S(t) local s = { isNew = true, fresh = true, spurts = 0, reps = 0, needReps = 10, ned = false, bar = false } for k, v in t do s[k] = v end if s.spurts > 0 then s.isNew = false end return s end
eq("new player", Flow.Start(S({})), "Bench")
eq("back at rep 6", Flow.Start(S({ reps = 6 })), "Bench")
eq("old save, 40 reps, never grew", Flow.Start(S({ reps = 40, fresh = false })), "Ready")
eq("old start", Flow.Start(S({ isNew = false, fresh = false })), "Done")
eq("grown, left before Ned", Flow.Start(S({ spurts = 1 })), "Ned")
eq("beat Ned, left before the shop", Flow.Start(S({ spurts = 1, ned = true })), "Shop")
eq("has the bar", Flow.Start(S({ spurts = 1, ned = true, bar = true })), "Done")
eq("grown twice", Flow.Start(S({ spurts = 2 })), "Done")
eq("old save after growing", Flow.Start(S({ spurts = 1, fresh = false })), "Done")
eq("over", Flow.Start(S({ over = true })), "Done")
local save, step = S({}), "Bench"
for _, e in { { "full", "Ready" }, { "grow", "Grow" }, { "grown", "Ned" }, { "shown", "Race" }, { "won", "Coins" }, { "counted", "Shop" }, { "bought", "Done" } } do
	if e[1] == "grown" then save = S({ spurts = 1 }) end
	step = Flow.Next(step, e[1], save) eq("way " .. e[1], step, e[2])
end
eq("growth never came", Flow.Next("Grow", "timeout", S({})), "Ready")
eq("client says grown, server doesn't", Flow.Next("Grow", "grown", S({})), "Ready")
eq("growth came, message lost", Flow.Next("Grow", "timeout", S({ spurts = 1 })), "Ned")
eq("old save grows: no race", Flow.Next("Grow", "grown", S({ spurts = 1, fresh = false })), "Done")
eq("Ned beaten before growing: no empty win", Flow.Next("Grow", "grown", S({ spurts = 1, ned = true })), "Shop")
eq("60 reps and more: over", Flow.Start(S({ reps = 61 })), "Done")
eq("got off in the race", Flow.Next("Race", "left", save), "Ned")
eq("double tap on GROW", Flow.Next("Grow", "grow", save), "Grow")
eq("late win", Flow.Next("Shop", "won", save), "Shop")
eq("walks off without buying", Flow.Next("Shop", "lifted", save), "Done")
local events = { "full", "grow", "grown", "shown", "won", "counted", "bought", "lifted", "timeout", "noBench", "left" }
local function reach(from, skip) -- every step that can come after `from`; skip = an event that never happens
	local seen, todo = { [from] = true }, { from }
	while #todo > 0 do local at = table.remove(todo) for _, e in events do if e ~= skip then local to = Flow.Next(at, e, S({ spurts = 1 })) if not seen[to] then seen[to] = true table.insert(todo, to) end end end end
	return seen
end
for _, s in Flow.Steps do
	if Flow.Limit[s] then eq("limit leaves " .. s, Flow.Next(s, "timeout", S({ spurts = 1 })) ~= s, true) end
	eq("reaches Done from " .. s, reach(s).Done, true)
end
eq("NO SHOP WITHOUT NED'S COINS", reach("Bench", "won").Shop, nil) -- the 0-coin trap
local race = "../2026-12-26 first minute (lifting)/FirstRace.luau"
if fs.isFile(race) then eq("Ned: as many reps for money as for lifting", tonumber(fs.readFile("../after Christmas/first minute (money)/src/FirstMinute.luau"):match("NedReps%s*=%s*(%d+)")), tonumber(fs.readFile(race):match("FirstRace%.Goal%s*=%s*(%d+)"))) end

-- the saved tutorial steps, with the real NextStep of v5026 before and after order_edits
local OLD = fs.readFile("onboarding_v5026_part.luau")
local new = OLD
for _, e in require("./order_edits") do
	if e[1]:find("Config.Onboarding") then
		local _, c = new:gsub(e[2]:gsub("%p", "%%%0"), "") eq("old text once", c, 1)
		new = new:gsub(e[2]:gsub("%p", "%%%0"), (e[3]:gsub("%%", "%%%%")))
	end
end
local function way(src, fresh)
	local O, at, out = luau.load(src)(), nil, {}
	at = O.FirstGrowthStep
	for _ = 1, 9 do local to = O.NextStep(at, 1, fresh) eq("number goes up", to > at, true) at = to table.insert(out, if to == O.Done then "Done" else O.Steps[to].id) if to == O.Done then break end end
	return table.concat(out, " > ")
end
eq("before", way(OLD, true), "ShopBar > BeatNed > Done")
eq("after, old start the same", way(new, false), "ShopBar > BeatNed > Done")
eq("after, no third argument", way(new, nil), "ShopBar > BeatNed > Done")
eq("after, new start", way(new, true), "BeatNed > ShopBar > Done")
eq("NedFirst set", luau.load(new)().NedFirst, true)
print(bad == 0 and ("ALL OK, %d checks"):format(n) or ("%d of %d FAILED"):format(bad, n))
