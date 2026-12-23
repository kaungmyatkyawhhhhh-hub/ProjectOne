-- Offline: lune run test_grow_pill_sam_prompt_buddy_hint.luau <place folder> <this folder>. Patches 4, 6 to 11 first (as in the place), then 12.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local D, HERE = process.args[1] .. "/", process.args[2] .. "/"
local bad = 0
local function ok(what, pass) print((if pass then "PASS " else "FAIL ") .. what) if not pass then bad += 1 end end
local byPath, before = {}, {}
for line in fs.readFile(D .. "index.txt"):gmatch("[^\r\n]+") do
	local n, path = line:match("^(%d+)\t%S+\t(.+)$")
	if path and (path:find("^StarterPlayer") or path:find("^ReplicatedStorage")) then
		local at, file = byPath, D .. "src/" .. n .. ".luau"
		for part in path:gmatch("[^%.]+") do at[part] = at[part] or { GetFullName = function() return path end } at = at[part] end
		if fs.isFile(file) then at.Source = fs.readFile(file) at.Name = path:match("[^%.]+$") end
	end
end
-- (the offline compiler has the 200-locals limit too: a script it refuses untouched cannot be judged here)
local env = { game = byPath, loadstring = function(s)
	local good, f = pcall(luau.compile, s, { optimizationLevel = 0, debugLevel = 0 })
	if good then return f end
	f = tostring(f):match("[^\n]+")
	if f:find("exceeded limit") or f:find("Out of") then print("NOT COMPILED HERE (limit, Studio must): " .. f) return true end
	return nil, f end }
local C, UI = byPath.StarterPlayer.StarterPlayerScripts, byPath.ReplicatedStorage.Shared.UI
for _, s in { C.StoryClient, UI.GlowBody, UI.GlowStore, UI.Kit } do before[s] = s.Source assert(env.loadstring(s.Source)) end -- (untouched: which ones hit the limit)
UI.FindFirstChild = function(t, n) return rawget(t, n) end
env.Instance = { new = function() return setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, v) if k == "Parent" then v[t.Name] = t end end }) end }
UI.FindFirstChild = function(t, n) return rawget(t, n) end
byPath.PlaceId = 80031260599632
env.Instance = { new = function() return setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, v) if k == "Parent" then v[t.Name] = t end end }) end }
local function run(name) luau.load(fs.readFile(HERE .. name .. ".luau"), { environment = env })() print("applied " .. name) end
for _, name in { "4_prompts_phone_home", "7_christmas_tile_goal_phone", "8_first_trainer_card_items_tour", "6_offer_and_workout_card", "9_offer_off_home_daily_words", "10_boss_prompt_and_new_look_faults", "11_afford_note_stays" } do run(name) end
local P = C.ProgressClient.Round2
local all = { P, UI.GlowWalk, C.StoryClient, UI.MiniOffer, UI.RightColumn, UI.Notify }
for _, s in all do before[s] = s.Source end
run("12_grow_pill_sam_prompt_buddy_hint")
assert(not pcall(run, "12_grow_pill_sam_prompt_buddy_hint"), "a second run must stop")
local function cut(src, from, to) local a = assert(src:find(from, 1, true), from) local _, b = src:find(to, a, true) return src:sub(a, assert(b, to)) end
local function world(t) return setmetatable(t, { __index = getfenv and getfenv() or _G }) end

-- a) the pill when you are ready, on a machine and off it: its words, and what a tap does
for _, when in { "before", "after" } do for _, lifting in { true, false } do
	local walk = if when == "before" then before[UI.GlowWalk] else UI.GlowWalk.Source
	local did = "nothing"
	local bus = { GrowPlace = function() return { ready = true } end, GrowNow = if when == "after" then function() did = "grow" end else nil }
	local e = world({ UIBus = bus, setReps = 3, setMachine = "SquatRack", JOKE = {}, SET = 10, player = { GetAttribute = function() return lifting end } })
	local o = luau.load(cut(walk, "local function growOrder(", "\nend\n") .. "return growOrder()", { environment = e })()
	local e2 = world({ o = o, target = o.target, inTutorial = true, action = function() did = "teleport to the bench" end, UIBus = bus, GuidePath = {} })
	luau.load(cut(walk, "\tgo = if", "else action\n") .. "go()", { environment = e2 })()
	local good = did == "grow" and o.say == (if lifting then "Tap to GROW" else "Tap GROW")
	ok(when .. (if lifting then ", on a machine" else ", off it") .. ': "' .. o.say .. '", a tap does: ' .. did, good == (when == "after"))
end end
do -- the tap itself: once for two quick taps, the hall first, nothing when not ready
	local now, grew, hall = 10, 0, 0
	local e = world({ os = { clock = function() return now end }, UIBus = { OpenHallChoice = { Fire = function() hall += 1 end } }, Audio = { PlayUI = function() end }, S = { ready = true, hallReady = false }, growNow = function() grew += 1 end })
	-- (the loader copies its globals: what changes during the test sits in a table)
	luau.load((cut(P.Source, "do -- (23 Dec) the goal pill's tap", "\n\tend\nend\n"):gsub("if hallReady then", "if S.hallReady then"):gsub("elseif ready then", "elseif S.ready then")), { environment = e })()
	e.UIBus.GrowNow() now += 0.3 e.UIBus.GrowNow() ok("two quick taps grow once", grew == 1)
	now += 5 e.S.ready = false e.UIBus.GrowNow() ok("not ready: nothing", grew == 1)
	now += 5 e.S.hallReady = true e.UIBus.GrowNow() ok("the hall choice comes first", grew == 1 and hall == 1)
	local a, b = P.Source:find("local hallReady", 1, true), P.Source:find("UIBus.GrowNow", 1, true)
	ok("hallReady, ready and growNow are declared above it", a and a < b and P.Source:find("\nlocal ready", 1, true) < b and P.Source:find("local function growNow()", 1, true) < b)
end

-- b) Sam's prompt: both writers, twice a second, for 20 s. How often does it switch?
for _, who in { "Benny", "Coral" } do for _, when in { "before", "after" } do for _, story in { false, true } do
	local src = if when == "before" then before[C.StoryClient] else C.StoryClient.Source
	local entry = { prompt = { Enabled = false } }
	local e = world({ entry = entry, want = true, inMatch = nil, inShot = false, dying = {}, id = who, storyReady = story, UIBus = { MomentOn = function() return false end, InTutorialChapter = function() return false end, InTutorial = function() return false end } })
	local stage = luau.load((if when == "after" then "entry.onStage = want " else "") .. cut(src, "\t\tentry.prompt.Enabled = want and", "\n"), { environment = e })
	local tick = luau.load(cut(src, "\t\tif entry.prompt then entry.prompt", "UIBus.InTutorialChapter()) ") .. (if when == "before" then "end" else "entry.prompt.Enabled = entry.promptOk end"), { environment = e })
	stage() tick()
	local flips, was = 0, entry.prompt.Enabled
	for _ = 1, 40 do for _, f in { stage, tick } do f() if entry.prompt.Enabled ~= was then flips += 1 was = entry.prompt.Enabled end end end
	local should = story or who == "Benny"
	ok(("%s, %s, %s: %d switches in 20 s, ends %s"):format(when, who, if story then "story on" else "the tutorial leads", flips, if was then "on" else "off"), (flips <= (if when == "after" then 1 else 0) and was == should) == (when == "after" or story))
end end end

-- c) and d) on 844x390 (1 px = 1 unit): the offer card and the hint against the growth card and the head
local function udim(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } } end
local U = { new = udim, fromOffset = function(x, y) return udim(0, x, 0, y) end }
local eq = { __eq = function(a, b) return false end }
for _, screen in { { "new look phone", 547, true }, { "old look phone", 523, true }, { "phone, card folded", 800, true }, { "phone, no card", nil, true }, { "PC", 1000, false } } do
	local name, edge, phone = screen[1], screen[2], screen[3]
	local wide = if phone then 844 else 1220
	local root = { AbsoluteSize = { X = wide }, AbsolutePosition = { X = 0 } }
	local kit = { Scale = function() return 1 end, UnderTopbar = function() return 58 end, TopLaneGuis = {} }
	local req = function(what) return if what == "glow" then { Screen = function() return { phone = phone } end } else { CardLeft = function() return edge end } end
	local e = world({ card = { AnchorPoint = nil }, root = root, spec = { waits = true, name = "GymBuddyOffer" }, api = {}, CARD_W = 400, cardW = 400, Kit = kit, UDim2 = U, Vector2 = { new = function(x, y) return { X = x, Y = y } end }, barTop = function() return 96 end, script = { Parent = { Glow = "glow", RightColumn = "column" } }, require = req })
	local cardW = luau.load(cut(UI.MiniOffer.Source, "\tlocal function place()", "\n\tend\n") .. "place() return cardW", { environment = e })()
	local p = e.card.Position
	if phone then
		local left, right = p.X.Offset - cardW / 2, p.X.Offset + cardW / 2
		ok(("%s: the offer is x %d to %d, y %d to %d"):format(name, left, right, p.Y.Offset, p.Y.Offset + 72), left >= 0 and right <= (edge or wide) and p.Y.Offset + 72 <= 145 and e.api.onTop)
	else ok("PC: the offer stays at the bottom", p.Y.Scale == 1 and p.Y.Offset == -102 and not e.api.onTop) end
	for _, when in { "before", "after" } do
		local band = { Parent = root, Size = U.fromOffset(290, 46) }
		local ne = world({ band = band, Kit = kit, UDim2 = U, Notify = { Top = 62 }, script = e.script, require = req })
		luau.load(cut(if when == "before" then before[UI.Notify] else UI.Notify.Source, "local function placeLane()", "\nend\n") .. "placeLane()", { environment = ne })()
		local r = wide / 2 + band.Position.X.Offset + 145
		local clear = not edge or r <= edge - 8
		ok(("%s, %s: the hint ends at x %d, the card starts at %s"):format(when, name, r, tostring(edge)), if when == "after" then clear and (name ~= "PC" or band.Position.X.Offset == 0) else clear == (edge ~= 547 and edge ~= 523))
	end
end
-- 13) the small words: goes in after 12, and only once
run("13_small_words")
assert(not pcall(run, "13_small_words"), "a second run must stop")
do
	local inv = C.InventoryClient.Source
	local count = cut(inv, "\tlocal owned = 0\n", "\tif owned == 1 then word = string.sub(word, 1, -2) end\n") .. "return owned .. ' ' .. word"
	local say = function(list) return luau.load(count, { environment = world({ entries = list, page = "Auras" }) })() end
	ok("only the roll card: " .. say({ { key = "roll" } }), say({ { key = "roll" } }) == "0 auras")
	ok("one aura: " .. say({ { key = "aura:a" }, { key = "roll" } }), say({ { key = "aura:a" }, { key = "roll" } }) == "1 aura")
	local line = cut(UI.TrainersPanel.Source, 'totalMain.Text = string.format("%s +%d%%', "[3])")
	for _, t in { { 12, nil, "TOTAL +12%\nSTAMINA REGEN" }, { 400, nil, "MAX +400%\nSTAMINA REGEN" }, { 400, "LEG EXP", "TOTAL +400%\nLEG EXP" } } do
		local label = {}
		luau.load(line, { environment = world({ totalMain = label, totals = { { pct = t[1], label = t[2], kind = "s" } }, STAT = { s = { 1, 2, "STAMINA REGEN" } }, cap = 400, Trainers = { FocusMult = 2 } }) })()
		ok(label.Text:gsub("\n", " / "), label.Text == t[3])
	end
end
print(if bad == 0 then "TEST PASS" else bad .. " FAILED") process.exit(if bad == 0 then 0 else 1)
