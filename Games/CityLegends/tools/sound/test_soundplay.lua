-- test_soundplay.lua: see test_soundplay.py. arg: 1 = folder of converted modules, 2 = roblox.lua
local R = dofile(arg[2])
local loaded = { LowEnd = { on = false } }
-- (2 Jan 2027: the radio belongs to the car now, client/CarRadio; this test is about the car sounds)
local radioOn = 1
loaded.CarRadio = { station = function() return radioOn end, choose = function(n) radioOn = n end, sound = function() end, start = function() end }
function require(name)
	if loaded[name] ~= nil then return loaded[name] end
	local f = assert(io.open(arg[1] .. "/" .. name .. ".lua"), "no module " .. tostring(name))
	local text = f:read("a")
	f:close()
	loaded[name] = assert(load(text, "@" .. name))()
	return loaded[name]
end
local bad = 0
local function check(ok, what)
	if not ok then bad = bad + 1 end
	if not ok or what:sub(1, 1) ~= "." then print((ok and "ok    " or "FAIL  ") .. what) end
	return ok
end

-- fake Sounds: they know when they started and how long they are
local make, born, fired = Instance.new, {}, {}
local LENGTH, isLoaded = 1.5, true
Instance.new = function(class, parent)
	local o = make(class, parent)
	if class == "Sound" then
		o.p.IsLoaded, o.p.TimeLength, o.p.Volume, o.p.PlaybackSpeed, o.p.plays = isLoaded, LENGTH, 0.5, 1, 0
		o.p.TimePosition = 0
		born[#born + 1] = o
	elseif class == "Attachment" or class == "SoundGroup" or class:find("SoundEffect$") then
		o.p._loose = true
	end
	return o
end
local M
for i = 1, 9 do
	local name, v = debug.getupvalue(getmetatable(R.gui).__index, i)
	if name == "M" then M = v end
end
function M.Play(o) if o.p.ClassName == "Sound" then o.p.plays, o.p.began = o.p.plays + 1, R.now fired[#fired + 1] = o end end
function M.Stop(o) o.p.began = nil end
local function sounding()
	local n = 0
	for _, s in ipairs(born) do
		local region = s.p.PlaybackRegion
		local long = region and region.Max - region.Min or LENGTH
		if s.p.began and s.p.began + long / s.p.PlaybackSpeed > R.now then n = n + 1 end
	end
	return n
end
local askedFiles, slow = {}, 0
local lost = {} -- id -> so many more times it does not load
R.services.ContentProvider = { PreloadAsync = function(_, list, answer)
	if slow > 0 then task.wait(slow) end
	local seen = {} -- (one answer per file)
	for _, s in ipairs(list) do
		local id = s.p.SoundId
		askedFiles[id] = true
		local fails = (lost[id] or 0) > 0
		if fails and not seen[id] then lost[id] = lost[id] - 1 end
		if answer and not seen[id] then answer(id, fails and Enum.AssetFetchStatus.TimedOut or Enum.AssetFetchStatus.Success) end
		seen[id] = true
	end
end }
R.services.TweenService = { Create = function(_, o, info, props) local off = false return { Cancel = function() off = true end, Play = function() task.delay(info.Time, function() if not off then for k, v in pairs(props) do o[k] = v end end end) end } end }
workspace.p.Terrain = make("Folder")
R.cam.p.CFrame = { Position = Vector3.new(0, 0, 0) }
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

---------------------------------------------------------------------
-- SoundPlay
---------------------------------------------------------------------
local SoundBank, SoundPlay, LowEnd = require("SoundBank"), require("SoundPlay"), loaded.LowEnd
local REAL = SoundBank.Events
local nextId, takeOf = 0, {}
local function layers(n, takes, cut)
	local out = {}
	for i = 1, n do
		out[i] = {}
		for k = 1, takes do
			nextId = nextId + 1
			out[i][k] = { id = nextId, volume = 0.5 + 0.1 * i, speed = 0.8 + 0.1 * i, from = cut and 0.2 or nil, to = cut and 0.6 or nil }
			takeOf["rbxassetid://" .. tostring(nextId)] = { out[i][k], out[i] }
		end
	end
	return out
end
SoundBank.Events = {
	Shot = { level = "Feedback", max = 4, layers = layers(3, 3, true) },
	Hit = { level = "Feedback", max = 3, layers = layers(4, 4) },
	Step = { level = "Feedback", gap = 0.05, layers = layers(1, 4) },
	Win = { level = "Key", max = 1, gap = 1, layers = layers(2, 2) },
	Crash = { level = "Feedback", max = 3, layers = layers(3, 5) },
	Horn = { level = "Feedback", tune = true, layers = layers(1, 2) },
}
local names = { "Shot", "Hit", "Step", "Win", "Crash" }
for name in pairs(SoundBank.Events) do SoundPlay.load(name) end
local made = #born

local function many(limit, total)
	local lastSpeed, lastTake, times = {}, {}, {}
	local got = { plays = 0, sounds = 0, most = 0, low = 9, high = 0, near = 9 }
	local wrong = { speed = 0, same = 0, take = 0, apart = 0, layers = 0, volume = 0, voices = 0, burst = 0 }
	while got.plays < total do
		local name = names[math.random(#names)]
		local event, before = SoundBank.Events[name], sounding()
		fired = {}
		local taken = SoundPlay.play(name, 0.8, 1)
		assert(taken, "the bank did not take " .. name)
		if #fired > 0 then
			got.plays, got.sounds = got.plays + 1, got.sounds + #fired
			if #fired < #event.layers and before + #event.layers <= limit then wrong.layers = wrong.layers + 1 end
			local pitch
			for _, s in ipairs(fired) do
				local take, layer = table.unpack(takeOf[s.p.SoundId])
				local p = s.p.PlaybackSpeed / take.speed
				if pitch and math.abs(p - pitch) > 1e-9 then wrong.apart = wrong.apart + 1 end -- (layers of one play, one pitch)
				pitch = p
				if s.p.began ~= fired[1].p.began then wrong.layers = wrong.layers + 1 end
				if lastTake[layer] == take then wrong.take = wrong.take + 1 end
				lastTake[layer] = take
				local dB = 20 * math.log(s.p.Volume / (take.volume * 0.8), 10)
				if math.abs(dB) > 1.0001 then wrong.volume = wrong.volume + 1 end
			end
			got.low, got.high = math.min(got.low, pitch), math.max(got.high, pitch)
			if pitch < 0.92 or pitch > 1.08 then wrong.speed = wrong.speed + 1 end
			if lastSpeed[name] then
				local d = math.abs(pitch - lastSpeed[name])
				got.near = math.min(got.near, d)
				if d < 0.02 then wrong.same = wrong.same + 1 end
			end
			lastSpeed[name] = pitch
			local t = times[name] or {}
			t[#t + 1] = R.now
			times[name] = t
			if #t > 3 and t[#t] - t[#t - 3] < 0.1 then wrong.burst = wrong.burst + 1 end
			got.most = math.max(got.most, sounding())
		end
		if sounding() > limit then wrong.voices = wrong.voices + 1 end
		if math.random() < 0.8 then R.run(math.random() * 0.06) end
	end
	local sum = 0
	for _, v in pairs(wrong) do sum = sum + v end
	check(sum == 0, string.format("%s plays (%s Sounds): speed %.4f to %.4f, nearest to the one before %.4f, most voices %s of %s", tostring(got.plays), tostring(got.sounds), got.low, got.high, got.near, tostring(got.most), tostring(limit)))
	for k, v in pairs(wrong) do check(v == 0, "." .. k .. " wrong " .. tostring(v) .. " times") end
end
many(24, 10000)
LowEnd.on = true
R.run(3)
many(12, 3000)
LowEnd.on = false
check(#born == made, "no new Sound while playing: " .. tostring(#born) .. " Sounds for " .. tostring(nextId) .. " takes")
R.run(3)

local function plays(name, where) fired = {} R.run(3) return SoundPlay.play(name, 1, 1, where), #fired end
local _, close = plays("Hit", Vector3.new(50, 0, 0))
local _, far = plays("Hit", Vector3.new(120, 0, 0))
local gone, none = plays("Hit", Vector3.new(250, 0, 0))
check(close == 4 and far == 2 and none == 0 and gone, "far away: 4 layers at 50 studs, 2 at 120, none at 250")
for _ = 1, 50 do
	plays("Horn")
	check(fired[1].p.PlaybackSpeed == 0.9, ".a tuned event keeps its pitch")
end
local held = {}
SoundPlay.onKey = function(t) held[#held + 1] = t end
plays("Win")
check(#held == 1 and held[1] > 1, "a Key asks music and Bed to step back once")
isLoaded = false
SoundBank.Events.Late = { level = "Feedback", layers = layers(2, 2) }
local first = SoundPlay.play("Late")
for i = made + 1, #born do born[i].p.IsLoaded = true end
fired = {}
check(first == false and SoundPlay.play("Late") == true and #fired == 2, "not loaded yet: today's sound; the next time the new one")
-- (QA, 26 Dec) half an event is no event: a crash of which only the glass is in
SoundBank.Events.Half = { level = "Feedback", layers = layers(2, 1) }
SoundPlay.load("Half")
born[#born].p.IsLoaded = true
fired = {}
check(SoundPlay.play("Half") == false and #fired == 0, "one layer of two loaded: today's sound, not half a crash")
isLoaded = true
SoundBank.force("old")
local a = plays("Hit")
SoundBank.force("new")
SoundBank.On = false
local b = plays("Hit")
SoundBank.force(nil)
local c = plays("Hit")
SoundBank.On = true
SoundBank.Events.Hit.on = false
local d = plays("Hit")
check(not a and b and not c and not d and not SoundPlay.play("NoSuchEvent"), "switches: force old / new, On, one event off")

-- the real bank
SoundBank.Events = REAL
local Config, Cars = require("Config"), require("Cars")
local carIds = {}
for key, id in pairs(Config.Sounds) do
	if key:find("^Exhaust_") or key:find("^Engine") or key:find("^Shared") then carIds[tostring(id):match("%d+")] = key end
end
for name, e in pairs(REAL) do
	check(({ Key = 1, Feedback = 1, Bed = 1 })[e.level] and #e.layers > 0, "." .. name .. ": level or layers")
	check(not name:find("^Engine") and not name:find("^Exhaust") and not name:find("^Shared"), "." .. name .. " is a car's own sound")
	for _, layer in ipairs(e.layers) do
		check(#layer > 0, "." .. name .. ": an empty layer")
		for _, t in ipairs(layer) do
			check(type(t.id) == "number" and not carIds[tostring(t.id)], "." .. name .. ": id " .. tostring(t.id))
			check(not t.to or t.to > (t.from or 0), "." .. name .. ": from / to of " .. tostring(t.id))
		end
	end
end
print("      the real bank: " .. tostring(count(REAL)) .. " events")

---------------------------------------------------------------------
-- Audio: loading, and the cars' own sounds against the version before
---------------------------------------------------------------------
SoundBank.force("old")
local Old, New = require("AudioOld"), require("Audio")
local folder = make("Folder")
folder.Name = "PlayerCars"
folder.Parent = workspace
R.player.p.Name = "me"
local model = make("Model")
model.Name = "me"
model:SetAttribute("CarId", "nisun_350z")
model.Parent = folder

askedFiles = {}
task.spawn(Old.preload)
local before = count(askedFiles)
askedFiles, slow = {}, 0.5
task.spawn(New.preload)
local waited
task.spawn(function() local t = R.now New.waitReady(5) waited = R.now - t end)
R.run(3)
print(string.format("      files loaded before the first drive: %s, now %s (nisun_350z); waited %.1f s at 0.5 s a request", tostring(before), tostring(count(askedFiles)), waited))
check(count(askedFiles) < 76 and waited < 5, "the start loads the general sounds and the own car only")

local function part() local p = make("Part") p.Parent = workspace return p end
local function ids(from) local t = {} for i = from, #born do if born[i].p.Parent then t[born[i].p.SoundId] = true end end return t end
local at = #born + 1
New.engine("Coupe", nil, "nisun_350z"):destroy()
local after = 0 for i = at, #born do if born[i].p.Name ~= "Tyre" then after = after + 1 if after == 4 then check(born[i].p.Name:find("^Exhaust"), "the own car has its real sound at once") end end end
at = #born + 1
local e = New.engine("Supercar", part(), "lambrini_svj")
e:setRunning(true)
e:setRedline(8500)
e:update(0.5, 1, 0.3, 0)
local early = ids(at)
R.run(2)
e:update(0.5, 1, 0.3, 0)
local late = ids(at)
check(early[Config.Sounds.Engine] and not early[Config.Sounds.Exhaust_lambrini_svj_Mid] and late[Config.Sounds.Exhaust_lambrini_svj_Mid], "a car heard for the first time: the shared engine, then its own")
e:destroy()
check(next(ids(at)) == nil, ".destroy leaves a Sound behind")

-- today's sounds that are not in the bank follow the pitch rule too; a car's own never do
local wrong = 0
for _, key in ipairs({ "Crash", "thud", "ThudSoft", "CutUp", "UICash" }) do
	local last = 0
	for _ = 1, 1000 do
		local p = New.play(key, 0.5, 2).p.PlaybackSpeed / 2
		if p < 0.92 or p > 1.08 or math.abs(p - last) < 0.0199 then wrong = wrong + 1 end
		last = p
	end
end
fired = {}
New.crash(100)
local pair = fired[1].p.PlaybackSpeed / (fired[2].p.PlaybackSpeed / 0.8)
check(wrong == 0 and math.abs(pair - 1) < 1e-9 and New.play("UIOpen", 1).p.PlaybackSpeed == 1, "today's hits, steps and pickups: 5,000 plays inside the pitch rule; a window's sound stays")
SoundBank.Events = { boom = { level = "Key", layers = layers(1, 1) }, EngineStart = { level = "Key", layers = layers(1, 1) }, tick = { level = "Key", layers = layers(1, 1) }, Crash = { level = "Key", layers = layers(1, 1) } }
SoundBank.force("new")
for name in pairs(SoundBank.Events) do SoundPlay.load(name) end
fired = {}
New.backfire() New.engineStart() New.tick(true)
for _, s in ipairs(fired) do check(not takeOf[s.p.SoundId], ".the bank took a car's own sound") end
fired = {}
New.play("Crash", 1)
R.run(0.1)
check(takeOf[fired[1].p.SoundId] and math.abs(New.bed.Volume - 0.5) < 1e-9, "Audio.play asks the bank first; a Key turns the bed down by 6 dB")
R.run(6)
check(New.bed.Volume == 1, "...and it comes back")
SoundBank.Events = REAL
SoundBank.force("old")
-- (QA, 26 Dec) four that were wrong before
local down = 0
for _ = 1, 500 do
	local last = 0
	for c = 1, 12 do
		local p = New.play("RobNote", 0.8, 0.95 + c * 0.05).p.PlaybackSpeed
		if p <= last then down = down + 1 end
		last = p
	end
end
check(down == 0, "notes in a row: every one higher than the one before")
New.startMusic()
local music
for _, s in ipairs(born) do if s.p.Name == "Music" then music = s end end
New.uiNow("LevelUp")
R.run(1.45)
New.toggleMusic()
R.run(2)
check(New.stationName() == "OFF", "music switched off right after a big moment stays off")
New.toggleMusic()
check(music.p.Volume > 0, ".music comes back with M")
local lostId = Config.Sounds.Exhaust_nisun_gtr_Mid or Config.Sounds.Exhaust_gtr_Mid
for key, id in pairs(Config.Sounds) do if not lostId and key:find("^Exhaust_.*_Mid$") and type(id) == "string" and not askedFiles[id] then lostId = id end end
local lostKey for key, id in pairs(Config.Sounds) do if id == lostId then lostKey = key end end
lost[lostId], slow = 1, 0
local lostCar = lostKey:match("^Exhaust_(.*)_Mid$")
New.loadCar(lostCar)
at = #born + 1
New.engine("Coupe", part(), lostCar):destroy()
local function has(from) for i = from, #born do if born[i].p.SoundId == lostId then return true end end return false end
local without = has(at)
R.run(30)
at = #born + 1
New.engine("Coupe", part(), lostCar):destroy()
check(not without and has(at), "a car's file that did not load is asked for again (" .. lostCar .. ")")

-- one drive, every Sound written down at every step
local EFFECT = { "Level", "LowGain", "MidGain", "HighGain", "Depth", "Duty", "Frequency", "Enabled", "RollOffMode", "RollOffMinDistance", "RollOffMaxDistance", "Looped", "SoundId", "Volume", "PlaybackSpeed", "TimePosition", "plays", "_dead" }
local function write(out, o)
	if o.p.Name == "TyreHiss" or o.p.Name == "TurboSpool" then return end -- (28 Dec: the owner's own screech, 31 Dec client/TyreSound; 29 Dec: he had the turbo part made softer)
	out[#out + 1] = o.p.ClassName .. tostring(o.p.Name)
	for _, k in ipairs(EFFECT) do local v = o.p[k] if v ~= nil then out[#out + 1] = k .. (type(v) == "number" and string.format("%.17g", v) or tostring(v)) end end
	for _, child in ipairs(o.p._kids) do write(out, child) end
end
local TUNED = { loud = 2, decat = true, twin = true, downpipe = true, pop = "pop" } -- (29 Dec: he had the turbo parts, spool, bov, boostMod, made softer: not compared; 28 Dec: burble and crackle are new, on the owner's word)
local RENEWED = { nisun_gtr = true, nisun_gtr_nismo = true } -- (28 Dec, his own R35 sounds: checked below)
-- (31 Dec: the tyres throw dice of their own, tested in tyres_test.py; here they take the one throw the old screech took)
local tyreNew = require("TyreSound").new
require("TyreSound").new = function() math.random(1, 1) return { update = function() end, set = function() end, destroy = function() end } end
local function drive(Audio, spec, parent, layout, mods)
	math.randomseed(7)
	R.now = 1000
	born = {}
	local out = {}
	local engine = Audio.engine(spec.Class, parent, spec.Id, layout)
	engine:setRedline(7800)
	engine:setMods(mods)
	engine:setCabin(mods.decat == true)
	engine:crank()
	for i = 1, 60 do
		R.now = R.now + 1 / 20
		local go = i % 30 < 20
		if i == 40 then engine:setTunnel(true) engine:setLaunch(true) end
		if i == 50 then engine:setLaunch(false) engine:setDistance(200) end
		if i % 18 == 0 then engine:shift(true) end
		if i % 25 == 0 then engine:shift(false, 0.6) engine:pop(0.8) end
		engine:update(go and 0.3 + (i % 20) / 28 or 0.6, go and 1 or 0, i / 60, i % 40, 1, 0)
		for _, s in ipairs(born) do write(out, s) end
	end
	local n = #born
	engine:destroy()
	return table.concat(out, "\n"), n
end
local runs, differ, sounds = 0, 0, 0
for _, spec in ipairs(Cars.List) do
	slow = 0
	New.loadCar(spec.Id)
	for _, mods in ipairs(RENEWED[spec.Id] and {} or { {}, TUNED }) do
		for _, where in ipairs({ false, part() }) do
			for _, layout in ipairs(where and { false } or { false, "V10" }) do
				local x = drive(Old, spec, where or nil, layout or nil, mods)
				local y, n = drive(New, spec, where or nil, layout or nil, mods)
				runs, sounds = runs + 1, sounds + n
				-- (owner, 1 Jan 2027: a car pops only with an ECU map) cars that had pops of their own are not compared any more
				local own = function(k) return Config.Sounds["Exhaust_" .. spec.Id .. "_" .. k] end
				if x ~= y and not (own("Crackle") or own("ShiftPop") or own("Pops")) then
					differ = differ + 1
					if differ == 1 then -- (say where)
						local p = 1 while x:sub(p, p) == y:sub(p, p) do p = p + 1 end
						print("      first difference, " .. spec.Id .. ": before " .. x:sub(p - 90, p + 60):gsub("\n", " ") .. "\n      now " .. y:sub(p - 90, p + 60):gsub("\n", " "))
					end
				end
			end
		end
	end
end
check(differ == 0, string.format("cars as before: %s drives with %s cars (%s Sounds), %s differ in an id, volume, speed, effect or start", tostring(runs), tostring(#Cars.List), tostring(sounds), tostring(differ)))
require("TyreSound").new = tyreNew
-- (28 Dec) the R35's own pull, the burble, the crackle, the flame's bang
do
	New.loadCar("nisun_gtr")
	R.now = 5000 born = {} fired = {}
	local en = New.engine("Supercar", nil, "nisun_gtr") en:setRedline(7000) en:crank()
	local function find(name) for _, s in ipairs(born) do if s.p.Name == name then return s end end end
	local ps, off, seeks = find("ExhaustPull"), 0, 0
	local curve = Config.ExhaustBands.nisun_gtr.pull.curve
	local function rpmAt(t) for k = 2, #curve do if t <= curve[k][1] or k == #curve then local a, b = curve[k - 1], curve[k] return a[2] + (b[2] - a[2]) * math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1) end end end
	for _ = 1, 240 do R.now = R.now + 1 / 60 en:update(0.3, 0.2, 0.1, 0) end
	check(ps and ps.p.Volume < 0.001, "R35: cruising plays the steady loops only")
	for _, secs in ipairs({ 1.6, 2.6, 4 }) do -- second, third, fourth gear: 3,000 to 6,900 rpm
		local top, worst, last = 0, 0, ps.p.TimePosition
		for i = 1, math.floor(secs * 60) do
			R.now = R.now + 1 / 60
			ps.p.TimePosition = ps.p.TimePosition + ps.p.PlaybackSpeed / 60
			local r = 3000 / 7000 + (3900 / 7000) * i / (secs * 60)
			en:update(r, 1, 0.3, 0)
			if ps.p.Volume > 0.2 then top = top + 1 end
			if ps.p.Volume > 0.2 and i > 12 then worst = math.max(worst, math.abs(ps.p.PlaybackSpeed * rpmAt(ps.p.TimePosition) / (r * 7000) - 1)) end
		end
		check(top > secs * 60 * 0.5 and worst < 0.06, string.format("R35: a %.1f s pull: the recording heard %.0f%% of it, its note at most %.1f%% off the revs", secs, 100 * top / (secs * 60), 100 * worst))
		en:shift(true) for _ = 1, 6 do R.now = R.now + 1 / 60 en:update(0.55, 1, 0.3, 0) end
	end
	for _ = 1, 40 do R.now = R.now + 1 / 60 en:update(0.6, 0, 0.3, 0) end
	check(ps.p.Volume < 0.001, "R35: off the throttle the pull is silent")
	-- (seen in a Play: the clutch slips at 3,150 for two seconds, then the revs climb: the pull must come back)
	for _ = 1, 120 do R.now = R.now + 1 / 60 ps.p.TimePosition = ps.p.TimePosition + ps.p.PlaybackSpeed / 60 en:update(0.45, 1, 0.1, 0) end
	local held, back = ps.p.Volume, 0
	for i = 1, 24 do R.now = R.now + 1 / 12 ps.p.TimePosition = ps.p.TimePosition + ps.p.PlaybackSpeed / 12 en:update(0.45 + 0.5 * i / 24, 1, 0.2, 0) if ps.p.Volume > 0.2 then back = back + 1 end end
	check(held < 0.01 and back > 12, "R35: revs held = steady loops; when they climb the pull comes back, at 12 fps too (" .. back .. " of 24)")
	local function kinds(pop, n) en:setMods({ pop = pop }) fired = {} for _ = 1, n do R.now = R.now + 0.06 en:pop(0.8) end return #fired, fired[1] and fired[1].p.SoundId end
	R.now = R.now + 5 local n, id = kinds("burble", 5) check(n == 1 and (id == Config.Sounds.SharedBurble[1] or id == Config.Sounds.SharedBurble[2]), "a burble is one whole recording for a lift-off")
	R.now = R.now + 5 n, id = kinds("crackle", 12) check(n == 1 and id == "rbxassetid://1618282056", "a crackle is the owner's recording, once")
	fired = {} en:flame(1.2) check(#fired == 1 and fired[1].p.SoundId == Config.Sounds.FlamePop, "a flame is one bang")
	en:destroy()
	local function same(a, b) for _, k in ipairs({ "Start", "Idle", "Low", "Mid", "High", "Pops" }) do if Config.Sounds["Exhaust_" .. a .. "_" .. k] ~= Config.Sounds["Exhaust_" .. b .. "_" .. k] then return false end end return Config.ExhaustVolume[a] == Config.ExhaustVolume[b] and Config.ExhaustTone[a].high == Config.ExhaustTone[b].high end
	check(same("lambrini_lp560", "audy_r8_lw") and same("lambrini_lp570", "audy_r8_lw"), "both Gallardos sound as the R8 Lightweight")
	check(Config.Sounds.Exhaust_audy_r8_Idle == "rbxassetid://94017560313512" and Config.Sounds.Exhaust_audy_r8_Start == "rbxassetid://103991087226011", "the first R8 has the V8's sounds")
end
print(bad == 0 and "ALL PASS" or tostring(bad) .. " FAILED")
os.exit(bad == 0 and 0 or 1)
