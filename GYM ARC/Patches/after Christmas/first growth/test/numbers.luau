--[[ The first growth, checked by numbers. Runs the game's own Muscles, GrowthSpurts, PosingComp, BodyService (live text) and the size rule cut out of StageBodyClient.
In this folder: lune run numbers.luau          the patch (../edits.luau), its switch on and off, next to today's scripts
                lune run numbers.luau today    today's scripts are asked for the new behaviour: must FAIL
                lune run numbers.luau losers   who loses the ranks' old extra on arms, legs, shoulders and back, and how many sizes ]]
local fs, luau, roblox, process = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox"), require("@lune/process")
local W = require("../../../2026-12-23 vanished body/test/world")
W.run = false -- (its clock runs only for the last check, else an error here would never end)
local CONFIG = "../../../2026-12-23 vanished body/test/config/"
local TODAY = process.args[1] == "today"
local read = function(f) return (fs.readFile(f):gsub("\r\n", "\n")) end
local EDITS = if TODAY then {} else require("../edits")
local SINCE = 1766800000 -- (26 Dec: no clock any more; "joined at or after it" = the save carries the mark onboarding.size0)
local fails, passes = 0, 0
local function say(ok, name, text) if ok then passes += 1 else fails += 1 end print((if ok then "PASS  " else "FAIL  ") .. name .. "  " .. (text or "")) end

-- one copy of the game's scripts. patch = with the edits; since = the switch; bare = today's, but without the ranks' extra on arms, legs, shoulders and back
local function game_(patch: boolean, since: number?, bare: boolean?)
	local function text(path, src)
		if patch then for _, e in EDITS do if e[1] == path then for i, p in e[2] do
			local a, b = src:find(p[1], 1, true) assert(a, path .. " edit " .. i .. ": not found") assert(not src:find(p[1], b + 1, true), path .. " edit " .. i .. ": twice")
			src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
		end end end end
		if bare and path:match("BodyService$") then local n src, n = src:gsub("local silhouette = if milestone", "local silhouette = if true then {} elseif milestone") assert(n == 1) end
		return src
	end
	local RS = W.new("Folder", nil, "ReplicatedStorage") local shared = W.new("Folder", RS, "Shared") local config = W.new("Folder", shared, "Config")
	W.new("Folder", RS, "Remotes") local pe = W.new("Folder", RS.Remotes, "PlayerEvent") pe.FireClient = function() end
	local modules = {}
	local Players = W.new("Players", nil, "Players")
	local services = { Players = Players, ReplicatedStorage = RS, Workspace = W.Workspace, RunService = { IsStudio = function() return false end }, AssetService = {} }
	local gameT = setmetatable({ GetService = function(_, n) return services[n] end }, { __index = function(_, k) return services[k] end })
	local function env(node)
		local e; e = setmetatable({ math = math, table = table, string = string, pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, setmetatable = setmetatable, getmetatable = getmetatable, next = next, select = select, unpack = table.unpack,
			pcall = pcall, error = error, assert = assert, print = print, utf8 = utf8, bit32 = bit32, coroutine = coroutine, rawget = rawget, rawset = rawset, os = setmetatable({ clock = W.now }, { __index = os }), typeof = function(v) return if W.is(v) then "Instance" else typeof(v) end, script = node, game = gameT, workspace = W.Workspace, task = W.task, warn = function() end, Instance = { new = function(c, p) return W.new(c, p) end },
			require = function(m) local x = modules[m] assert(x ~= nil, "no module " .. tostring(m)) if type(x) == "function" then x = x() modules[m] = x end return x end }, {})
		for k, v in roblox do e[k] = e[k] or v end
		return e
	end
	local function module(parent, name, src, path)
		local node = W.new("ModuleScript", parent, name)
		modules[node] = if type(src) == "string" then function() return luau.load(text(path, src), { debugName = name, environment = env(node), injectGlobals = false })() end else src
		return node
	end
	for _, file in ipairs(fs.readDir(CONFIG)) do local n = file:match("^([%w_]+)%.luau$") if n then module(config, n, read(CONFIG .. file), "ReplicatedStorage.Shared.Config." .. n) end end
	module(shared, "LiveSwitches", { Get = function(_, default) return default end })
	module(shared, "BodyShape", { BaseHeight = 60, ApplyWidths = function() end, ApplyProportions = function() end })
	module(shared, "DarkOutfit", { Put = function() end })
	local G = { RS = RS, W = W, saves = {} }
	local req = env(nil).require
	config.GrowthSpurts:SetAttribute("FirstGrowth", since)
	G.M, G.GS, G.P, G.A = req(config.Muscles), req(config.GrowthSpurts), req(config.PosingComp), req(config.Alters)
	for _, f in { "CumXp", "DrawShare" } do local real, known = G.M[f], {} G.M[f] = function(x) local v = known[x] if v == nil then v = real(x) known[x] = v end return v end end -- (only to be quick)
	local server = W.new("Folder", nil, "Server") module(server, "PlayerData", { Get = function(p) return G.saves[p] end, WaitFor = function(p) return G.saves[p] end })
	G.B = req(module(server, "BodyService", (read("BodyService_live.luau"):gsub("\nreturn BodyService%s*$", "\nBodyService.states = states\nreturn BodyService\n")), "ServerScriptService.Server.BodyService"))
	-- the size rule of the client: which muscles a part looks at, and the size out of their looks
	local sbc = text("StarterPlayer.StarterPlayerScripts.StageBodyClient", read("StageBodyClient_live.luau"))
	local function cut(from, to) local a = assert(sbc:find(from, 1, true), from) local _, b = sbc:find(to, a, true) return sbc:sub(a, b) end
	local rule = cut("local PART_MUSCLES = {", "local function musclesOf(") .. "partName: string) return PART_MUSCLES[partName] or PART_MUSCLES[(partName:gsub(\"^Left\", \"\"):gsub(\"^Right\", \"\"))] end\n"
		.. "local LOOK_FROM, LOOK_TO, MAX_STAGE = 0.10, 1, 25 local LOOK_CURVE = Muscles.LookCurve\n" .. cut("local function rawStage(", "\n\treturn MAX_STAGE\nend") .. "\nreturn musclesOf, rawStage"
	local decode = function(t) local out, i = {}, 0 for v in string.gmatch(t, "[^,]+") do i += 1 out[G.M.List[i].id] = tonumber(v) end return out end
	local musclesOf, rawStage = luau.load(rule, { environment = { MuscleRig = { Decode = decode }, Muscles = G.M, math = math, pairs = pairs, ipairs = ipairs, string = string, table = table }, injectGlobals = false })()
	local me = W.new("Player", Players, "me")
	function G.looks(data) G.B.PublishData(me, data) return me:GetAttribute("MuscleG") end
	function G.raw(data) G.looks(data) local out = {} for _, p in { "UpperTorso", "UpperArm", "LowerArm", "UpperLeg", "LowerLeg" } do out[p] = rawStage(me, musclesOf(p)) end return out end
	function G.sizes(data, was, r) -- as StageBodyClient's update does it with the new set of bodies
		r = r or G.raw(data) local g = {}
		for p, v in r do g[p] = if was and math.abs(v - was[p]) < 0.6 then was[p] else math.clamp(math.floor(v + 0.5), 0, 25) end
		g.UpperArm, g.LowerArm = math.min(g.UpperArm, g.LowerArm + 5), math.min(g.LowerArm, g.UpperArm + 5)
		g.UpperLeg, g.LowerLeg = math.min(g.UpperLeg, g.LowerLeg + 6), math.min(g.LowerLeg, g.UpperLeg + 6)
		local grown = false for _, v in g do grown = grown or v > 0 end if grown then for p, v in g do g[p] = math.max(v, 1) end end
		return g
	end
	function G.height(data) return G.GS.ShownHeight(data) end
	return G
end
local today, off, bare = game_(false), game_(true), game_(false, nil, true)
local on = if TODAY then today else game_(true, SINCE)
local M = today.M
local PARTS = { "UpperTorso", "UpperArm", "LowerArm", "UpperLeg", "LowerLeg" }
local ROW = { UpperTorso = "trunk", UpperArm = "arms", LowerArm = "arms", UpperLeg = "legs", LowerLeg = "legs" }
-- what the owner was shown (README, table), written here once more on purpose: the patch's own table is not asked
local WANT = { arms = { 6, 7, 8, 9, 9, 10, 11, 11, 12, 13, 14, 14, 15, 16, 17, 17, 18, 19, 20, 20 }, trunk = { 6, 7, 7, 8, 9, 10, 10, 11, 12, 13, 13, 14, 15, 16, 16, 17, 18, 19, 19, 20 },
	legs = { 6, 6, 7, 8, 9, 9, 10, 11, 12, 12, 13, 14, 15, 15, 16, 17, 17, 18, 19, 20 },
	height = { 64.3, 64.9, 65.4, 65.9, 66.4, 67.0, 67.5, 68.0, 68.6, 69.1, 69.6, 70.2, 70.7, 71.2, 71.7, 72.3, 72.8, 73.3, 73.9, 74.4 } }
local function text(g) local t = {} for _, p in PARTS do table.insert(t, tostring(g[p])) end return table.concat(t, "/") end

local function alterOf(n) local best = 0 for a = 1, 25 do if 6 + math.floor(a * 19 / 25 + 0.5) <= n then best = a end end return best end -- (PlayerData.AlterForSpurts)
local cums = {} local function cum(l) local v = cums[l] if not v then v = M.CumXp(l) cums[l] = v end return v end
-- a save at growth n; x(muscle) = how far it is trained, in shares of the goal's EXP
local function save(n: number, x, joined: number?, alter: number?)
	local d = { growthSpurts = n, onboarding = { size0 = if joined and joined >= SINCE then true else nil }, muscles = {}, settings = {}, alter = { highest = alter or 0 } }
	local goal = M.LookGoal(d) local need = cum(math.max(goal, 1))
	for _, m in M.List do local want, level, hi = need * (if type(x) == "function" then x(m) else x), 0, 4096
		while hi - level > 1 do local mid = (level + hi) // 2 if cum(mid) <= want + 1e-6 then level = mid else hi = mid end end
		d.muscles[m.id] = { level = level, xp = 0 } end
	return d
end
if process.args[1] == "losers" then -- who has the ranks' extra today, and what goes with it: trunk/upper arm/forearm/thigh/shin
	local function line(d) local s, t = today.sizes(d), on.sizes(d) local less, most = 0, 0 for _, p in PARTS do if t[p] < s[p] then less += 1 most = math.max(most, s[p] - t[p]) end end return text(s) .. " -> " .. text(t), less, most end
	print("A. a real walk through the growths (counter = the growth's own), right after the growth and with a full bar")
	for n = 14, 24 do local a, _, m = line(save(n, 0, nil, alterOf(n))) local b, _, k = line(save(n, 1, nil, alterOf(n))) print(string.format("growth %d (counter %d):  %s   |   %s   loses up to %d", n, alterOf(n), a, b, math.max(m, k))) end
	print("B. an old save with alters, first visit: muscles between a quarter of its last alter goal's EXP and the next goal")
	for a = 1, 25 do local n = 6 + math.floor(a * 19 / 25 + 0.5) local goal = function(k) return if a < 25 or k < 26 then today.A.Goal(k) else today.A.Goal(25) end
		local out, most = {}, 0
		for _, exp in { cum(goal(a)) / 4, (cum(goal(a)) / 4 + cum(goal(a + 1))) / 2, cum(goal(a + 1)) } do local d = save(n, exp / cum(math.max(M.LookGoal({ growthSpurts = n, alter = { highest = a } }), 1)), nil, a) local l, _, m = line(d) most = math.max(most, m) table.insert(out, l) end
		print(string.format("alter %d -> growth %d:  %s   loses up to %d", a, n, table.concat(out, "   |   "), most)) end
	print("C. an old Hall of Fame save that comes back at growth g with counter 15")
	for n = 6, 13 do local a, _, m = line(save(n, 0, nil, 15)) local b, _, k = line(save(n, 1, nil, 15)) print(string.format("growth %d:  %s   |   %s   loses up to %d", n, a, b, math.max(m, k))) end
	process.exit(0)
end
local groups = {} for _, m in M.List do groups[m.group] = true end
math.randomseed(7)
local function mix() -- a way to train: even, by group, one muscle only, anything
	local kind, a, by = math.random(5), math.random() * 1.2, {}
	for g in groups do by[g] = (if kind == 2 then math.random() ^ 2 * 4 elseif kind == 3 then (if math.random() < 0.3 then math.random() * 4 else 0) else a) end
	local one = M.List[math.random(#M.List)].id
	return function(m) return if kind == 4 then (if m.id == one then math.random() * 4 else a) elseif kind == 5 then math.random() ^ 2 * 4 else by[m.group] end
end

print("== the first growth, " .. (if TODAY then "TODAY'S scripts" else "with the patch"))
-- 1. a new player
do
	local worst, n, tall = "", 0, 0
	for i = 1, 400 do local d = save(0, if i <= 40 then i / 40 else mix(), SINCE + 5) local g = on.sizes(d) if text(g) ~= "0/0/0/0/0" then n += 1 worst = text(g) end if math.abs(on.height(d) - 60) > 0.01 then tall += 1 end end
	say(n == 0, "a new player keeps size 0 through the whole first bar, however they train", n .. " of 400 ways of training show another size" .. (if n > 0 then ", as " .. worst else ""))
	say(tall == 0, "and stays 5'0\" until the growth", tall .. " of 400 taller")
	local bad = 0 for i = 1, 200 do local d = save(0, mix(), SINCE + 5) local a = on.sizes(d) d.growthSpurts = 1 d.lookFloor = { spurt = 1, g = M.FloorBeforeSpurt(d) } for _, m in d.muscles do m.level = 0 end local b = on.sizes(d, a) if text(b) ~= "6/6/6/6/6" then bad += 1 worst = text(b) end end
	say(bad == 0, "Growth Spurt 1 puts size 6 on every part", if bad == 0 then "200 of 200" else bad .. " of 200 don't, as " .. worst)
	say(math.abs(on.height(save(1, 0)) - 64.3) < 0.01, "and 5'4.3\"", string.format("%.1f inches", on.height(save(1, 0))))
end
-- 2. the table, in order and on a fresh join, empty and full bar
do
	local bad, badH, was = {}, {}, nil
	for n = 1, 25 do for _, x in { 0, 0.5, 0.95 } do for _, a in { 0, alterOf(n) } do
		local d = save(n, x, SINCE + 5, a) local fresh = on.sizes(d) local row = on.sizes(d, was) if a == 0 then was = row end
		for _, p in PARTS do
			local want = if n <= 20 then WANT[ROW[p]][n] else n
			local base = bare.sizes(d) -- (today's rule without the ranks' extra may be ahead: past 60 % of the bar from growth 17 on)
			want = math.max(want, base[p]) if fresh[p] ~= want or (a == 0 and x == 0 and row[p] ~= want) then table.insert(bad, string.format("growth %d at %d%% %s: %d and %d, not %d", n, x * 100, p, fresh[p], row[p], want)) end
		end
		local h = on.height(d) if math.abs(h - (WANT.height[n] or today.height(d))) > 0.01 then table.insert(badH, n .. ": " .. h) end
	end end end
	say(#bad == 0, "every growth wears its row of the table (where today's rule is not ahead)", if #bad > 0 then #bad .. " wrong, first: " .. bad[1] else "25 growths, 3 bars, rank counter 0 and as in a real save, on a fresh join and one after the other")
	say(#badH == 0, "every growth has its height, no creeping ahead", if #badH > 0 then #badH .. " wrong, first: growth " .. badH[1] else "")
end
-- 3. every growth changes a part and takes nothing away (bars trained evenly to the goal)
do
	local flat, less = {}, {}
	for n = 1, 24 do local a, b = on.sizes(save(n, 1, nil, alterOf(n))), on.sizes(save(n + 1, 0, nil, alterOf(n + 1))) local more = false
		for _, p in PARTS do if b[p] < a[p] then table.insert(less, n + 1 .. " " .. p) end end
		local c = on.sizes(save(n, 0, nil, alterOf(n))) for _, p in PARTS do more = more or b[p] > c[p] end if not more then table.insert(flat, n + 1) end end
	say(#flat == 0 and #less == 0, "every growth from 2 on brings a bigger part and takes none away (rank counter as in a real save)", "no change at " .. #flat .. ", smaller at " .. #less .. (if #less > 0 then ": " .. less[1] else ""))
	-- the walk of a real player, 0 to 25: muscles even, rank counter as in a real save, looked at ten times in every bar
	local drop, was = {}, nil
	for n = 0, 25 do for i = 0, 10 do local g = on.sizes(save(n, i / 10, SINCE + 5, alterOf(n)), was) if was then for _, p in PARTS do if g[p] < was[p] then table.insert(drop, string.format("growth %d %s %d to %d", n, p, was[p], g[p])) end end end was = g end end
	say(#drop == 0, "0 to 25 as a real player walks it: no part ever gets smaller", if #drop > 0 then #drop .. " times: " .. table.concat(drop, ", ", 1, math.min(#drop, 8)) else "286 looks")
	-- how often does a growth take something away when the muscles were trained past the goal?
	if not TODAY then for _, most in { 1.1, 1.3, 1.6, 2 } do for _, span in { { 1, 6 }, { 7, 18 } } do local count, all = { [today] = 0, [on] = 0 }, 0
		for i = 1, 300 do local n = i % (span[2] - span[1] + 1) + span[1] local d = save(n, function() return 1 + math.random() * (most - 1) end, nil, alterOf(n)) local e = save(n + 1, 0, nil, alterOf(n + 1)) all += 1 for _, G in { today, on } do local a, b = G.sizes(d), G.sizes(e) for _, p in PARTS do if b[p] < a[p] then count[G] += 1 break end end end end
		print(string.format("      for the note: every muscle trained 1 to %.1f times its goal, at growths %d to %d: some part gets smaller at %.0f%% of the growths today, %.0f%% then", most, span[1] + 1, span[2] + 1, count[today] / all * 100, count[on] / all * 100)) end end end
end
if not TODAY then
	-- 4. old saves
	local small, short, n, bigger, most = {}, {}, 0, 0, 0
	for i = 1, 20000 do local g = i % 27 % 26 local d = save(g, mix(), SINCE - math.random(1, 1e6), ({ 0, alterOf(g), math.random(0, 30) })[i % 3 + 1])
		if i % 4 == 0 then d.lookFloor = { spurt = g, g = {} } for _, m in M.List do d.lookFloor.g[m.id] = math.random() * 0.65 end end
		local was = if d.alter.highest >= 10 then bare else today -- (from rank 10 on the ranks' extra goes, nothing else)
		local a, b = was.raw(d), on.raw(d) local s, t = was.sizes(d, nil, a), on.sizes(d, nil, b) n += 1
		for _, p in PARTS do if b[p] < a[p] - 1e-6 or t[p] < s[p] then table.insert(small, "growth " .. g .. " " .. p .. " " .. a[p] .. " to " .. b[p]) end most = math.max(most, t[p] - s[p]) end
		if i % 10 == 0 and on.height(d) < today.height(d) - 1e-6 then table.insert(short, "growth " .. g) end
		if text(s) ~= text(t) then bigger += 1 end end
	say(#small == 0, "nobody who played before gets a smaller part (from rank 10 on: but for the ranks' extra)", n .. " made-up saves, " .. bigger .. " get bigger, by " .. most .. " sizes at most" .. (if #small > 0 then ", SMALLER: " .. #small .. ", first " .. small[1] else ""))
	say(#short == 0, "and nobody gets shorter", #short .. " of " .. n // 10)
	local same, tried = 0, 0 for i = 1, 6000 do local g = 20 + i % 6 local d = save(g, mix(), nil, ({ 0, alterOf(g) })[i % 2 + 1]) tried += 1 if on.looks(d) == bare.looks(d) and (i % 7 > 0 or on.height(d) == bare.height(d)) then same += 1 end end
	say(same == tried, "from growth 20 on nothing changes but the ranks' extra", same .. " of " .. tried .. " the same letter for letter")
	local zero, all = 0, 0 for i = 1, 2000 do local d = save(0, mix(), SINCE - 5) all += 1 if on.looks(d) == today.looks(d) then zero += 1 end end
	say(zero == all, "who began before the update keeps today's rule in the first bar", zero .. " of " .. all)
	-- 5. switch off = today, letter for letter
	same, tried = 0, 0
	for i = 1, 6000 do local g = i % 26 local d = save(g, mix(), SINCE + math.random(-9, 9), alterOf(g)) tried += 1 if off.looks(d) == today.looks(d) and (i % 7 > 0 or off.height(d) == today.height(d)) then same += 1 end end
	local drawn = true for i = 0, 250 do drawn = drawn and off.M.DrawShare(i / 10) == today.M.DrawShare(i / 10) and on.M.DrawShare(i / 10) == today.M.DrawShare(i / 10) end
	say(same == tried and drawn, "switch off: exactly today's bodies and heights", same .. " of " .. tried .. (if drawn then ", and the size curve is the same with the switch on" else ", THE CURVE MOVED"))
	-- 7. one step: size and height
end
-- 6. contests: the same class for the same growth as today
do
	local bad = {} for n = 0, 25 do local a, b = today.P.DivisionFor(today.GS.GetHeight(n), 0).id, on.P.DivisionFor(on.GS.GetHeight(n), 0).id if a ~= b then table.insert(bad, n .. ": " .. a .. " to " .. b) end if not TODAY then assert(off.P.DivisionFor(off.GS.GetHeight(n), 0).id == a) end end
	if not TODAY then say(#bad == 0, "contests: every growth stays in its class", if #bad > 0 then table.concat(bad, ", ") else "26 of 26") end
	if not TODAY then say(on.GS.MaxSpurts() == 25 and on.GS.GetHeight(25) == 78, "25 growths, 6'6\" at the end", "") end
end
-- 7. the server puts size and height on in one step
do
	local G = on local Players = nil
	local me = W.new("Player", nil, "you") local char = W.new("Model", W.Workspace, "you") local hum = W.new("Humanoid", char, "Humanoid", { RigType = roblox.Enum.HumanoidRigType.R15 })
	W.new("MeshPart", char, "UpperTorso", { MeshId = "x" }) local hs = W.new("NumberValue", hum, "BodyHeightScale", { Value = 1 }) W.new("NumberValue", hum, "HeadScale", { Value = 1 })
	me.Character = char
	local d = save(0, 1, SINCE + 5) G.saves[me] = d G.B.states[me] = { character = char, torsoMesh = "x" }
	local size, tall, ver
	W.started, W.run = true, true
	require("@lune/task").spawn(function() while W.run do for _ = 1, 40 do W.step() end require("@lune/task").wait() end end)
	W.task.spawn(function()
		G.B.Rebuild(me) W.task.wait(1) local before, t0 = me:GetAttribute("MuscleG"), W.now()
		me:GetAttributeChangedSignal("MuscleG"):Connect(function() size = size or W.now() - t0 end) hs.Changed:Connect(function() tall = tall or W.now() - t0 end) char:GetAttributeChangedSignal("BodyVersion"):Connect(function() ver = ver or W.now() - t0 end)
		d.growthSpurts = 1 for _, m in d.muscles do m.level = 0 end G.B.Rebuild(me) W.task.wait(2)
		say(size ~= nil and tall ~= nil and ver ~= nil and math.abs(size - tall) < 1e-3 and size < ver, "the server sends size and height in one step, both before BodyVersion (the NOW! moment waits for that)", string.format("height %.2f s, size %.2f s, BodyVersion %.2f s after the growth", tall or -1, size or -1, ver or -1))
		print("== " .. (if fails == 0 then "ALL PASS" else fails .. " FAIL") .. ", " .. passes .. " pass") process.exit(if fails == 0 then 0 else 1)
	end)
end
