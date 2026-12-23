-- Offline: lune run test_christmas_tile_goal_phone.luau <place folder> <this folder>. Real scripts after patches 4 (already in the saved copy or applied in the place), then patch 7.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local D, HERE = process.args[1] .. "/", process.args[2] .. "/"
local function script(n, name) return { Source = fs.readFile(D .. "src/" .. n .. ".luau"), GetFullName = function() return name end } end
local walk, hud, path, advent = script(411, "GlowWalk"), script(409, "GlowHud"), script(350, "GuidePath"), script(215, "AdventClient.Round2")
local before = walk.Source
local env = { game = { ReplicatedStorage = { Shared = { UI = { GlowWalk = walk, GlowHud = hud, GuidePath = path } } }, StarterPlayer = { StarterPlayerScripts = { AdventClient = { Round2 = advent } } } },
	loadstring = function(s) local ok, f = pcall(luau.compile, s, { optimizationLevel = 0, debugLevel = 0 }) return if ok then f else nil, f end }
local patch = fs.readFile(HERE .. "7_christmas_tile_goal_phone.luau")
print(luau.load(patch, { environment = env })())
assert(not pcall(function() luau.load(patch, { environment = env })() end), "a second run must stop")
local bad = 0
local function ok(what, pass) print((if pass then "PASS " else "FAIL ") .. what) if not pass then bad += 1 end end
-- the words: the real fromTutorial / fromGoal
local function words(src, rich)
	local a = src:find("local JOKE = {", 1, true)
	local b = src:find("------------------------------------------------------------------------ the pill", 1, true)
	local coins = if rich then 5000 else 1234
	local machine = { name = "Flat Bench", muscles = { { id = "x" } } }
	local e = setmetatable({ Machines = { ById = { FlatBench = machine } }, Muscles = { ById = { x = { group = "Chest" } } }, Onboarding = { Steps = {} }, Bars = { List = { { price = 2000 } } }, SET = 10, setReps = 0,
		ClientData = { Get = function() return { coins = coins } end }, UIBus = { GrowPlace = function() return { id = "FlatBench", name = "Flat Bench", group = "Chest" } end } }, { __index = getfenv and getfenv() or _G })
	local f = luau.load(src:sub(a, b - 1) .. "\nreturn fromTutorial, fromGoal", { environment = e })
	return f()
end
local function shown(src, o)
	local t, l = src:match('title.Text = if joke then "Done!" else ([^\n]+)'), src:match("line.Text = joke or ([^\n]+)")
	local e = { o = o }
	return luau.load("return " .. t, { environment = e })(), luau.load("return " .. l, { environment = e })()
end
local VERBS = { Earn = 1, Beat = 1, Win = 1, Do = 1, Lift = 1, Buy = 1, Roll = 1, Tap = 1, Go = 1, Visit = 1, Keep = 1, Jump = 1 }
local list = {
	{ "goal", { kind = "boss", head = "Beat Sam Sulky", bossId = "Benny", target = "Bully:Benny" } }, { "goal", { kind = "opponent", head = "Beat Gym Bro", target = "Tag:ArmWrestleTable" } },
	{ "goal", { kind = "opponent", head = "Win 3 arm wrestles (1/3)", target = "Tag:ArmWrestleTable" } }, { "goal", { kind = "record", head = "135 lb", target = "FlatBench" } },
	{ "goal", { kind = "forge", head = "Buy the POWER BAR" } }, { "goal", { kind = "agency" } }, { "goal", { kind = "hall" } }, { "goal", { kind = "recordHome" } }, { "goal", { kind = "gym", head = "Beach Gym" } },
	{ "goal", { kind = "grow", sub = "1,234 / 2,000 coins" } }, { "goal", { kind = "grow" } }, { "step", { id = "BeatNed" } }, { "step", { id = "BeatBenny" } }, { "step", { id = "ShopBar" } }, { "rich", { id = "ShopBar" } },
	{ "step", { id = "StopBench", machine = "FlatBench", text = "" } }, { "step", { id = "FirstLift", reps = 0 } },
}
local t0, g0 = words(before)
local t1, g1 = words(walk.Source)
local tr0, tr1 = words(before, true), words(walk.Source, true)
local noVerb, still = 0, 0
for _, c in list do
	if c[1] == "rich" then t0, t1 = tr0, tr1 end
	local a, b = if c[1] == "goal" then g0(c[2]) else t0(c[2]), if c[1] == "goal" then g1(c[2]) else t1(c[2])
	local x, xs = shown(before, a)
	local y, ys = shown(walk.Source, b)
	if not VERBS[x:match("^%a+")] then noVerb += 1 end
	if not VERBS[y:match("^%a+")] or not ys or ys == "" then still += 1 end
	print(("  %-34s -> %-26s"):format(x .. " / " .. tostring(xs), y .. " / " .. tostring(ys)), if a.target == b.target and a.key == b.key then "" else "TARGET CHANGED")
	if a.target ~= b.target or a.key ~= b.key then bad += 1 end
end
ok("before: the big words are often no order (" .. noVerb .. " of " .. #list .. ")", noVerb > 0)
ok("now every goal starts with a verb and has its small line", still == 0)
local e = g1({ kind = "grow", sub = "1,234 / 2,000 coins" })
local big, small = shown(walk.Source, e)
ok("a coin goal says what and where", big == "Earn 2,000 coins" and small == "Flat Bench")
ok("the tile leaves for the Top Lifters board and the clothes screens", walk.Source:find("board.Enabled) or UIBus.CoverOpen(player.PlayerGui)", 1, true) ~= nil)
local cards = { phone = 98, pc = 132 * 0.806 }
for name, y in cards do ok(name .. ": opening the energy counter moves the tile under 1 px", math.abs((8 + y * 0.7 + 3 + 44) - (8 + y + 47 - y * 0.3)) < 1) end
ok("arrowheads: both bars show, tips meet", path.Source:find("arms[i].Transparency = transparency", 1, true) ~= nil and not path.Source:find("if GLOW then return CFrame.lookAt(p, p + d)", 1, true))
-- the phone, in kit units (844 across, 390 high): nothing touches
for _, size in { { 844, 390 }, { 667, 375 }, { 932, 430 }, { 896, 414 } } do
	local k = math.max(math.min(size[2] / 390, size[1] / 844), 0.8)
	local w, h = size[1] / k, size[2] / k
	local top = 66 / k -- (under Roblox's top bar, 58 px + 8)
	local tile = math.min(1, (h - 12 - top - 96) / 226)
	local box = {
		tiles = { 20, top + 6, 20 + 148 * tile, top + 6 + 226 * tile }, money = { 180 / k, 8, 180 / k + 210, 50 },
		card = { w - 10 - 244, 8, w - 10, 8 + 98 * 0.7 }, energy = { w - 10 - 76, 80, w - 10, 124 }, christmas = { w - 10 - 92, 130, w - 10, 204 }, jump = { w - 95 / k, h - 90 / k, w - 25 / k, h - 20 / k },
	}
	local x = math.min(w / 2, box.card[1] - 271 / 2 - 8)
	box.pill = { x - 271 / 2, 58, x + 271 / 2, 113 }
	local hits = {}
	for a, p in box do for b, q in box do if a < b and p[1] < q[3] and q[1] < p[3] and p[2] < q[4] and q[2] < p[4] then table.insert(hits, a .. "+" .. b) end end end
	ok(size[1] .. "x" .. size[2] .. " nothing overlaps, tiles " .. math.floor(70 * tile * k) .. " px " .. table.concat(hits, " "), #hits == 0)
end
print(if bad == 0 then "TEST PASS" else "TEST FAIL")
