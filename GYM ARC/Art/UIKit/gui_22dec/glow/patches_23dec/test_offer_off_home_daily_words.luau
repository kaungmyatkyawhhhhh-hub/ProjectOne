-- Offline: lune run test_offer_off_home_daily_words.luau <place folder> <this folder>. Real scripts, before (v4754 = with patch 6) and after patch 9; pretend clock and screen.
-- The offer tests of patch 6 run again on the new version.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local D, HERE = process.args[1] .. "/", process.args[2] .. "/"
local function script(n, name) return { Source = fs.readFile(D .. "src/" .. n .. ".luau"), GetFullName = function() return name end } end
local friend, back, join, mini, goal = script(75, "FriendClient"), script(126, "ComeBackClient"), script(125, "JoinFriendClient"), script(373, "MiniOffer"), script(123, "NextGoalClient")
local before = { mini = mini.Source, goal = goal.Source }
local env = { game = { ReplicatedStorage = { Shared = { UI = { MiniOffer = mini } } }, StarterPlayer = { StarterPlayerScripts = { FriendClient = friend, ComeBackClient = back, JoinFriendClient = join, NextGoalClient = goal } } },
	loadstring = function(s) local ok, f = pcall(luau.compile, s, { optimizationLevel = 0, debugLevel = 0 }) return if ok then f else nil, f end }
local patch = fs.readFile(HERE .. "6_offer_and_workout_card.luau")
print(luau.load(patch, { environment = env })())
local fixed = mini.Source
local column, glow = script(339, "RightColumn"), script(340, "Round2")
column.Name, glow.Name, mini.Name, column.Round2 = "RightColumn", "Round2", "MiniOffer", glow
local columnBefore = column.Source
env.game.ReplicatedStorage.Shared.UI.RightColumn = column
local advent, adventGlow = script(97, "AdventClient"), script(215, "Round2")
advent.Name, adventGlow.Name, advent.Round2 = "AdventClient", "Round2", adventGlow
env.game.StarterPlayer.StarterPlayerScripts.AdventClient = advent
local nine = fs.readFile(HERE .. "9_offer_off_home_daily_words.luau")
print(luau.load(nine, { environment = env })())
assert(not pcall(function() luau.load(nine, { environment = env })() end), "a second run must stop")
local bad = 0
local function ok(what, pass) print((if pass then "PASS " else "FAIL ") .. what) if not pass then bad += 1 end end

-- the offer card, on a pretend clock. The script's own lines from "local api" to "return api"
local function world(src, waits, other)
	local now, threads, attrs, listeners, moment = 0, {}, {}, {}, false
	local function resume(co, ...) local good, wait = coroutine.resume(co, ...) assert(good, wait) if coroutine.status(co) ~= "dead" then table.insert(threads, { at = now + (wait or 0), co = co }) end end
	local obj obj = setmetatable({}, { __index = function(_, k) if k == "Connect" then return function() end end return obj end, __call = function() return obj end, __newindex = function() end })
	local gui, homeGui, cover = { Enabled = false }, { Enabled = false }, false
	local screens = { FindFirstChild = function(_, n) return if n == "HomeMenu" then homeGui else nil end }
	local player = { FindFirstChild = function() return screens end, GetAttribute = function(_, n) return attrs[n] end, GetAttributeChangedSignal = function(_, n) return { Connect = function(_, f) table.insert(listeners, { n, f }) end } end }
	local a = assert(src:find("\tlocal api = { gui = gui, buttons = {} }", 1, true))
	local _, b = src:find("\treturn api\n", a, true)
	local from = src:sub(a, b):gsub("\tfor i, b in ipairs%(spec.buttons%) do.-\n\tend\n", "", 1)
	local e = setmetatable({ gui = gui, player = player, spec = { name = "GymBuddyOffer", seconds = 14, buttons = {}, waits = waits or nil }, live = {}, MiniOffer = { AnyShowing = function() return other and other() end }, close = { Activated = { Connect = function() end } }, card = {}, barTop = function() return 96 end,
		slot = { GetDescendants = function() return {} end }, UDim2 = { new = function() end, fromOffset = function() end }, Theme = { Fade = function() return nil end }, sub = {}, title = {}, art = obj, row = {}, single = true,
		os = { clock = function() return now end }, script = { Parent = { UIBus = "bus" } }, require = function() return { MomentOn = function() return moment end, CoverOpen = function() return cover end } end,
		task = { wait = function(t) return coroutine.yield(t) end, spawn = function(f) resume(coroutine.create(f)) end, defer = function() end,
			delay = function(t, f) table.insert(threads, { at = now + t, co = coroutine.create(f) }) end } }, { __index = getfenv and getfenv() or _G })
	-- fit() measures real labels: not part of this test
	from = from:gsub("\tlocal function fit%(%)\n.-\n\tend\n\tfunction api.SetTitle", "\tlocal function fit() end\n\tfunction api.SetTitle", 1)
	local api = luau.load(from, { environment = e })()
	return { api = api, home = function(v) homeGui.Enabled = v end, cover = function(v) cover = v end, on = function() return gui.Enabled end, set = function(n, v) attrs[n] = v for _, l in listeners do if l[1] == n then l[2]() end end end, moment = function(v) moment = v end,
		go = function(sec) local stop = now + sec while true do
			table.sort(threads, function(x, y) return x.at < y.at end)
			if not threads[1] or threads[1].at > stop then break end
			local t = table.remove(threads, 1) now = math.max(now, t.at) resume(t.co) end now = stop end }
end
for _, v in { { "before", fixed }, { "after", mini.Source } } do
	for _, how in { "home", "cover" } do
		local w = world(v[2], true) w.api.Show() w.go(3) w[how](true) w.go(1)
		if v[1] == "before" then ok("before: the offer stays on " .. how, w.on()) continue end
		ok("the offer leaves for " .. how, not w.on())
		w.go(20) ok("and stays away", not w.on()) w[how](false) w.go(3) ok("then comes back", w.on())
		w[how](true) w.go(1) w[how](false) w.go(20) ok("only once", not w.on())
	end
end
for _, v in { { "after", mini.Source } } do
	local w = world(v[2], v[1] == "after")
	w.api.Show() w.go(3) w.set("WindowOpen", true) w.go(1)
	print(v[1] .. ": 1 s after the dumbbell window opens the card is " .. (if w.on() then "ON TOP OF IT" else "away"))
	if v[1] == "before" then ok("the fault shows before the patch", w.on()) continue end
	ok("the card is away while the window is open", not w.on())
	w.go(30) ok("still away 30 s later", not w.on())
	w.set("WindowOpen", false) w.set("OnMachine", true) w.go(10) ok("not on a machine either", not w.on())
	w.set("OnMachine", nil) w.go(3) ok("it comes back after", w.on() and w.api.IsShowing())
	w.go(15) ok("and goes by itself", not w.on())
	w = world(v[2], true) w.set("WindowOpen", true) w.api.Show() w.go(2) ok("asked for while a window is open: waits", not w.on())
	w.set("WindowOpen", false) w.go(3) ok("then shows", w.on())
	w.set("WindowOpen", true) w.api.Hide() w.set("WindowOpen", false) w.go(10) ok("hidden by its script: does not come back", not w.on())
	w = world(v[2], true) w.set("WindowOpen", true) w.api.Show() w.go(310) w.set("WindowOpen", false) w.go(10) ok("dropped after 5 minutes", not w.on())
	w = world(v[2], true) w.api.Show() w.go(3)
	local times = 0
	for _ = 1, 6 do w.set("WindowOpen", true) w.go(2) w.set("WindowOpen", false) w.go(3) if w.on() then times += 1 end end
	ok("six windows in a row: it comes back once", times == 1)
	local up = true
	w = world(v[2], true, function() return up end) w.set("WindowOpen", true) w.api.Show() w.set("WindowOpen", false) w.go(10) ok("waits for another card to go", not w.on())
	up = false w.go(3) ok("then shows alone", w.on())
	w = world(v[2], false) w.api.Show() w.go(3) w.set("WindowOpen", true) w.go(1) ok("cards without waits (coins offer in the shop) are unchanged", w.on())
end
ok("the three uninvited cards wait", friend.Source:find("waits = true", 1, true) and back.Source:find("waits = true", 1, true) and join.Source:find("waits = true", 1, true) and true)
ok("the coins offer does not", not fs.readFile(D .. "src/372.luau"):find("waits = true", 1, true))

-- the small cards: 164 wide; the buttons' faces start at 134
for name, src in { before = columnBefore, now = column.Source, newlook = glow.Source } do
	local a = src:match('"calm_hud".-PaddingRight = UDim%.new%(0, ([%d %+]+)%)')
	local right = 164 - luau.load("return " .. a)()
	print(name .. ": words end at x " .. right .. ", buttons start at 134")
	if name == "before" then ok("words ran under the buttons before", right > 134) else ok("words stop before the buttons (" .. name .. ")", right <= 134) end
end
-- the titles: room against the width measured at the smallest size, 11 (Montserrat Black, a little wider than the game's ExtraBold)
for name, pair in { old = { column.Source, advent.Source }, new = { glow.Source, adventGlow.Source } } do
	local count = tonumber(pair[1]:match("Size = UDim2.new%(1, %-titleX %- (%d+), 1, 0%)"))
	local gift = tonumber(pair[2]:match("%-17 %- (%d+)"))
	print(name .. " look: room for DAILY WORKOUT " .. 122 - count .. " (needs 85), WINTER GOAL " .. 122 - 17 - gift .. " (needs 70)")
	ok("DAILY WORKOUT is not cut", 122 - count >= 85) ok("its count still has room", count >= 21) ok("WINTER GOAL is not cut", 122 - 17 - gift >= 70)
end
print(if bad == 0 then "TEST PASS" else "TEST FAIL " .. bad)
