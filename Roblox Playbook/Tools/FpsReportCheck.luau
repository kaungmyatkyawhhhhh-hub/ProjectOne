--[[ FpsReportCheck (GYM ARC, 28 Dec 2026, gym-arc-speed): the players' fps report. Studio can't send anything to Roblox: this proves what WOULD go out.
  FPSREPORT  right values arrive, bad ones are dropped, the limit holds, no name or id in any field, under 0.05 ms a frame
  In the game (Edit or Play):  local C = require(game.ReplicatedStorage.Tools.FpsReportCheck)  return C.Rules(require(game.ReplicatedStorage.Shared.FpsReport))
  Live, in Play past the title: a Script on the server (it must share the game's modules) that calls C.Live(FpsReport, player, 75) and keeps the text.
  Outside: lune run a file with  print(require("./FpsReportCheck").Rules(require("./FpsReport")))
  The real proof: Creator Hub > Analytics > Explore, about 24 hours after a publish. ]]
local C = {}
function C.Rules(M: any): string
local bad, lines = 0, {}
local function out(ok, text) if not ok then bad += 1 end table.insert(lines, (if ok then "PASS" else "FAIL") .. "  FPSREPORT  " .. text) end
local function count(spot, list) local c = M.Counter() c:At(spot) for _, dt in list do c:Add(dt) end return c end
local function play(fps, secs) local l = {} for _ = 1, fps * secs do table.insert(l, 1 / fps) end return l end
local function world()
	local w = { t = 0, sent = {} }
	w.left = {}
	w.k = M.Keeper(function(p, name, value, fields) table.insert(if name == "Left" then w.left else w.sent, { p, name, value, fields }) end, function() return w.t end)
	w.k:Join("anna")
	return w
end
local function value(w, name, spot) for _, e in w.sent do if e[2] == name and e[4][1] == spot then return e[3] end end return nil end
local function take(c) return c:Take("Phone", "Light", "Auto") end
-- 1. right values: a phone that holds 30, one hitch of 200 ms a second
local w = world() w.t = 60
local l = play(30, 50) for i = 1, 30 do table.insert(l, 0.2) end
out(w.k:Take("anna", take(count("Gym", l))), "a real report is taken")
w.k:Leave("anna")
out(#w.sent == 4, "4 events for one spot, got " .. #w.sent)
local fps = 1530 / 56
out(math.abs(value(w, "Fps", "Gym") - fps) < 0.1, string.format("Fps %.1f, want %.1f", value(w, "Fps", "Gym"), fps))
out(math.abs(value(w, "Fps_Slowest1", "Gym") - 5) <= 0.1, "slowest 1% " .. value(w, "Fps_Slowest1", "Gym") .. ", want 5")
out(math.abs(value(w, "Fps_Under30", "Gym") - 100 * 6 / 56) < 0.1, "under 30: " .. value(w, "Fps_Under30", "Gym") .. "%, want 10.7% (a steady 30 is not under 30)")
out(value(w, "Fps_Under55", "Gym") == 100, "under 55: " .. value(w, "Fps_Under55", "Gym") .. "%")
-- a steady 60 and 240
for _, f in { 60, 240, 500 } do
	w = world() w.t = 60 w.k:Take("anna", take(count("Street", play(f, 30)))) w.k:Leave("anna")
	out(math.abs(value(w, "Fps", "Street") - math.min(f, 240)) < 0.1 and value(w, "Fps_Under55", "Street") == 0 and math.abs(value(w, "Fps_Slowest1", "Street") - math.min(f, 240)) < 0.1, "steady " .. f .. ": Fps " .. value(w, "Fps", "Street") .. ", under 55: " .. value(w, "Fps_Under55", "Street") .. "%, slowest 1% " .. value(w, "Fps_Slowest1", "Street"))
end
-- 2. adding up, the limit, the flush, short spots, at most 6 spots
w = world()
for i = 1, 9 do w.t = i * 60 w.k:Take("anna", take(count("Gym", play(60, 50)))) end
out(#w.sent == 0, "nothing goes out before 10 minutes")
w.t = 600 w.k:Take("anna", take(count("Gym", play(60, 50)))) out(#w.sent == 4, "after 10 minutes one row: " .. #w.sent .. " events")
w.t = 605 out(not w.k:Take("anna", take(count("Gym", play(60, 5)))), "5 s later: dropped, too soon")
w.t = 660 w.k:Take("anna", take(count("Menu", play(60, 6)))) w.k:Leave("anna") out(#w.sent == 4, "6 seconds at a spot are not sent")
out(not w.k:Take("anna", take(count("Gym", play(60, 5)))), "after leaving: dropped")
w = world() w.t = 900 local c = M.Counter() for s in M.Spots do c:At(s) for _ = 1, 60 * 20 do c:Add(1 / 60) end end
w.k:Take("anna", take(c)) w.k:Leave("anna") out(#w.sent == 24, "9 spots at once: only 6 go out, " .. #w.sent .. " events")
-- 3. bad data
local function good() return take(count("Gym", play(60, 20))) end
local function try(text, change, passed)
	local w2 = world() w2.t = passed or 60 local p = good() local r = change(p) if r ~= nil then p = r end
	local ok, taken = pcall(function() return w2.k:Take("anna", p) end)
	w2.k:Leave("anna") out(ok and taken == false and #w2.sent == 0, "dropped: " .. text .. (if ok then "" else " (ERROR " .. tostring(taken) .. ")"))
end
try("text instead of a table", function() return "hi" end)
try("an unknown spot (a name)", function(p) p.s = { ["Kevin123"] = p.s.Gym } end)
try("an unknown device", function(p) p.d = "Kevin123" end)
try("a look that is a table", function(p) p.l = {} end)
try("graphics missing", function(p) p.q = nil end)
try("not a number", function(p) p.s.Gym.t = 0 / 0 end)
try("endless", function(p) p.s.Gym.n = math.huge end)
try("less than zero", function(p) p.s.Gym.g[5] = -3 end)
try("half a frame", function(p) p.s.Gym.n = 1200.5 end)
try("groups don't add up", function(p) p.s.Gym.n += 5 end)
try("too fast for the time (faked 60)", function(p) p.s.Gym.t = 2 end)
try("more time than has passed", function() return take(count("Gym", play(60, 100))) end)
try("too much time spread over two spots", function(p) local q = take(count("Menu", play(60, 30))) p.s.Menu = q.s.Menu p.s.Gym = take(count("Gym", play(60, 40))).s.Gym end)
try("a list instead of spots", function(p) p.s = { 1, 2, 3 } end)
try("no spots", function(p) p.s = {} end)
try("time of the groups changed", function(p) p.s.Gym.gt[12] = 5 end)
try("time of the groups missing", function(p) p.s.Gym.gt = nil end)
try("20 frames a second that say they were never slow", function(p) p.s = take(count("Gym", play(20, 3))).s p.s.Gym.s30 = 0 p.s.Gym.s55 = 0 end)
try("groups missing", function(p) p.s.Gym.g = {} end)
try("spot data is a function", function(p) p.s.Gym = print end)
-- 4. nothing else goes along
w = world() w.t = 60 local p = good() p.name = "Kevin123" p.UserId = 77 p.s.Gym.chat = "hello" p.s.Gym.fields = { "Kevin123" }
w.k:Take("anna", p) w.k:Leave("anna")
local clean = true
for _, e in w.sent do
	if not table.find(M.Names, e[2]) or type(e[3]) ~= "number" or #e[4] ~= 3 or not M.Spots[e[4][1]] or not M.Devices[e[4][2]] or not (e[4][3] == "Light Auto") then clean = false end
end
out(clean and #w.sent == 4, "a name, id and chat put in by hand: only our own words go out")
-- Roblox takes no comma or quote mark in a field (28 Dec: every third field was thrown away, only the console said so)
do
	local wrong, seen = {}, 0
	for s in M.Spots do for d in M.Devices do for l in M.Looks do for q in M.Graphics do
		local x = world() x.t = 60
		local c2 = count(s, play(60, 20)) x.k:Take("anna", c2:Take(d, l, q)) x.k:Where("anna", { s, d }) x.k:Leave("anna")
		for _, list in { x.sent, x.left } do for _, e in list do for _, field in e[4] do seen += 1 if string.find(field, "[,\"']") then wrong[field] = true end end end end
	end end end end
	local names = {} for f in wrong do table.insert(names, f) end
	out(#names == 0 and seen > 100, #names .. " of " .. seen .. " fields have a comma or quote mark " .. table.concat(names, " | "))
end
-- where he was last
local function gone(text, want, value, run)
	local w3 = world() local closing = run(w3) w3.k:Leave("anna", closing)
	local e = w3.left[1]
	local got = if e then table.concat(e[4], " / ") .. " = " .. e[3] else "nothing"
	out(got == (if want then want .. " = " .. value else "nothing") and #w3.left <= 1, "Left, " .. text .. ": " .. got)
end
gone("a normal goodbye in the gym", "Gym / Phone / normal 1-3 min", 2, function(x) for t = 10, 110, 10 do x.t = t x.k:Where("anna", { "Gym", "Phone" }) end x.t = 118 end)
gone("no sign for 40 s", "Lifting / Tablet / silent 3-10 min", 4, function(x) x.t = 200 x.k:Where("anna", { "Lifting", "Tablet" }) x.t = 240 end)
gone("gone before our scripts ran", "NoSign / Unknown / silent 0-1 min", 0.5, function(x) x.t = 30 end)
gone("a made-up spot with a name is not believed", "Gym / PC / normal 0-1 min", 0.3, function(x) x.t = 10 x.k:Where("anna", { "Gym", "PC" }) x.t = 15 x.k:Where("anna", { "Kevin123", "PC" }) x.k:Where("anna", { "Gym", "Kevin123" }) x.k:Where("anna", "Kevin123") x.t = 20 end)
local share = M.Share M.Share = 0.5
gone("only half the devices report, this one never did", nil, nil, function(x) x.t = 100 end)
M.Share = share
w = world() w.t = 60 w.k:Take("anna", take(count("Gym", play(60, 30)))) M.On = false w.k:Leave("anna") M.On = true
out(#w.sent == 0, "switched off: what was already collected doesn't go out either, " .. #w.sent .. " events")
M.On = false gone("switched off while he plays", nil, nil, function(x) x.t = 100 end) M.On = true
gone("the server shuts down", nil, nil, function(x) x.t = 100 return true end)
-- 5. cost
local c5 = M.Counter() c5:At("Gym") local t0 = os.clock() for i = 1, 200000 do c5:Add(0.016 + (i % 7) * 0.004) end
local ms = (os.clock() - t0) * 1000 / 200000
out(ms < 0.05, string.format("counting one frame costs %.5f ms | want under 0.05", ms))
table.insert(lines, string.format("FPSREPORT: %d PASS, %d FAIL", #lines - bad, bad))
return table.concat(lines, "\n")
end
-- a real player's count, all the way to the point where it would go to Roblox (nothing is sent while this runs)
function C.Live(M: any, player: any, seconds: number): string
	local keeper = M.Live
	if not keeper then return "FAIL  FPSREPORT  the server's side isn't running" end
	local real, sent, me = keeper.send, {}, keeper.of[player]
	if not me then return "FAIL  FPSREPORT  the player was never let in" end
	keeper.send = function(_, name, value, fields) table.insert(sent, name .. " = " .. value .. "  (" .. table.concat(fields, " / ") .. ")") end
	local ok, err = pcall(function() task.wait(seconds) keeper:Flush(player) end)
	keeper.send = real
	local drops = {}
	for why, n in keeper.dropped do table.insert(drops, why .. " x" .. n) end
	local good = ok and me.got > 0 and me.signAt ~= nil and #sent >= 4 and #drops == 0
	return (if good then "PASS" else "FAIL") .. string.format("  FPSREPORT  live: %d messages taken, dropped: %s%s\n", me.got, if #drops > 0 then table.concat(drops, ", ") else "none", if ok then "" else ", " .. tostring(err)) .. table.concat(sent, "\n")
end
return C
