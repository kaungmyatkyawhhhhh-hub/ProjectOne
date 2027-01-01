-- test_layers.lua: see test_layers.py. arg: 1 = folder of converted modules, 2 = roblox.lua, 3 = measured ids (one a line)
local R = dofile(arg[2])
local loaded = { LowEnd = { on = false }, CarRadio = { start = function() end, station = function() return 0 end, choose = function() end, driving = function() end } } -- (the radio plays songs, no layers)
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
	if not ok then bad = bad + 1 print("FAIL  " .. what) end
	return ok
end
local make, fired = Instance.new, {}
Instance.new = function(class, parent)
	local o = make(class, parent)
	if class == "Sound" then
		o.p.IsLoaded, o.p.TimeLength, o.p.Volume, o.p.PlaybackSpeed, o.p.TimePosition = true, 1.5, 0.5, 1, 0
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
function M.Play(o) if o.p.ClassName == "Sound" then fired[#fired + 1] = o end end
function M.Stop() end
R.services.ContentProvider = { PreloadAsync = function(_, list, answer) if answer then for _, s in ipairs(list) do answer(s.p.SoundId, Enum.AssetFetchStatus.Success) end end end }
R.services.TweenService = { Create = function() return { Cancel = function() end, Play = function() end } end }
workspace.p.Terrain = make("Folder")
workspace.p._loose = true
R.cam.p.CFrame = { Position = Vector3.new(0, 0, 0) }

local Bank, SoundPlay, G, Audio = require("SoundBank"), require("SoundPlay"), require("GunData"), require("Audio")
local measured = {}
for id in io.lines(arg[3]) do measured[id:match("%d+")] = true end

---------------------------------------------------------------------
-- 1. the seven layers of every gun
---------------------------------------------------------------------
local SHOT, HIT = { "snap", "body", "thump" }, { "impact", "texture", "spray", "signature" }
local GUNS = { table.unpack(G.Order) }
GUNS[#GUNS + 1] = "stungun"
for _, gun in ipairs(GUNS) do
	local g = G.Guns[gun]
	for _, side in ipairs({ { g.shot, SHOT }, { g.hit, HIT } }) do
		local name, want = side[1], side[2]
		local e = Bank.get(name)
		if check(e, gun .. ": " .. tostring(name) .. " is not in the bank, or off") then
			local roles = e.roles or {}
			check(#roles == #e.layers, name .. ": " .. #roles .. " roles for " .. #e.layers .. " layers")
			for _, role in ipairs(want) do
				local at = table.find(roles, role)
				local layer = at and e.layers[at]
				if check(layer and #layer > 0, gun .. ": " .. name .. " has no " .. role) then
					check(#layer >= 3, name .. " " .. role .. ": fewer than 3 takes")
				end
			end
			check(not e.tune, name .. ": keeps its pitch (tune)")
			local used = {}
			for i, layer in ipairs(e.layers) do
				for _, t in ipairs(layer) do
					check(measured[tostring(t.id)], name .. ": " .. tostring(t.id) .. " was never measured")
					check(not used[t.id] or used[t.id] == i or roles[i] == "street", name .. ": " .. tostring(t.id) .. " stands in two layers")
					used[t.id] = i
					local long = t.to and (t.to - (t.from or 0)) / ((t.speed or 1) * 0.92) or 99
					if g.gap <= 0.12 then
						check(long <= g.gap + 0.003, string.format("%s %s: %.3f s long, the next shot comes after %.2f s", name, tostring(roles[i]), long, g.gap))
					end
				end
			end
		end
	end
end

---------------------------------------------------------------------
-- 2. the pitch of every hit, footstep and pickup: 0.92 to 1.08, never the one before, never the same take twice running
---------------------------------------------------------------------
local function spread(what, play, times)
	local lastP, lastId, low, high, wrong, heard = nil, nil, 9, 0, 0, 0
	for _ = 1, times or 60 do
		R.run(6)
		fired = {}
		local base = play()
		local s = fired[1]
		if s then
			heard = heard + 1
			local id = s.p.SoundId
			local p = s.p.PlaybackSpeed / (type(base) == "function" and base(s) or base or 1)
			low, high = math.min(low, p), math.max(high, p)
			if p < 0.9199 or p > 1.0801 or (lastP and math.abs(p - lastP) < 0.0199) then wrong = wrong + 1 end
			lastP, lastId = p, id
		end
	end
	check(heard > 0, what .. ": nothing was heard")
	check(heard == 0 or (wrong == 0 and high - low > 0.08), string.format("%s: pitch %.3f to %.3f, %d plays wrong", what, low, high, wrong))
end
local EVENTS = { "GunOnMetal", "GunOnGlass", "GunOnWall", "GunShell", "GunShellHeavy", "RobRed", "RobBolt", "RobCrack", "RobGlassOut", "RobStone", "RobFull", "CrashLight", "CrashHeavy", "KnockPole", "KnockTree", "KnockPoleLand", "KnockTreeLand", "KnockSign", "KnockLeaves", "Bump", "Tumble", "Delivered", "ParcelUp", "Keys", "CableGrab", "CableLand" }
for _, gun in ipairs(GUNS) do EVENTS[#EVENTS + 1] = G.Guns[gun].shot EVENTS[#EVENTS + 1] = G.Guns[gun].hit end
for _, name in ipairs(EVENTS) do
	local e = Bank.Events[name]
	if check(e, name .. " is gone from the bank") then
		SoundPlay.load(name)
		local lastTake = {}
		spread("bank " .. name, function()
			SoundPlay.play(name, 1)
			for i, layer in ipairs(e.layers) do
				for _, s in ipairs(fired) do
					for _, t in ipairs(layer) do
						if s.p.SoundId == "rbxassetid://" .. tostring(t.id) and s.p.PlaybackRegion and s.p.PlaybackRegion.Min == (t.from or 0) then
							if #layer > 1 then check(lastTake[i] ~= t, name .. ": the same take twice running") end
							lastTake[i] = t
							if i == 1 then lastTake.speed = t.speed or 1 end
						end
					end
				end
			end
			return lastTake.speed
		end)
	end
end
-- the same with the bank off: what stands in while its files load
task.spawn(Audio.preload)
R.run(30)
Bank.force("old")
for _, key in ipairs({ "Crash", "thud", "ThudSoft", "ThudHeavy", "HandThud", "HandClunk", "UICash", "RobRed", "RobCash", "RobStone", "RobBolt", "RobCrack", "RobGlassOut", "RobTruckHit", "RobFull", "Impact", "ShieldHit", "ShieldDown", "SedonaKick", "SedonaLand", "GunHitFast", "GunHitFar", "StunHit" }) do
	spread("stand-in " .. key, function() Audio.play(key, 0.5, 1.3) return 1.3 end)
end
for _, sev in ipairs({ 10, 60, 110 }) do -- ("CrashMedium" is off in the bank: 60 is its stand-in)
	 spread("crash " .. tostring(sev), function() Audio.crash(sev) end) end
spread("the chime of cash picked up", function()
	Audio.cutUp(2, "CASH")
	for i, s in ipairs(fired) do if s.p.SoundId:find("volume_slider") then fired = { s } return 1.56 end end
end)
for _, key in ipairs({ "Step", "PunchHit" }) do
	local last, again = nil, 0
	for _ = 1, 200 do local id = Audio.pickCustom(key) if id == last then again = again + 1 end last = id end
	check(last and again == 0, key .. ": the same take twice running, " .. tostring(again) .. " times")
end
-- people: their steps' stand-in and their voices
local Ped = require("PedSounds")
local part = make("Part")
part.Parent = workspace
local lastVoice
spread("a person's voice when a car hits him", function()
	Ped.hit({ voicePitch = 1.1 }, part, 40, true)
	for _, s in ipairs(fired) do
		if s.p.SoundId:find("oof") or s.p.SoundId:find("ouch") then
			check(s.p.SoundId ~= lastVoice, "the same voice twice running")
			lastVoice = s.p.SoundId
			fired = { s }
			return 1.1
		end
	end
	fired = {}
end)
spread("a person hit by a car, the thud", function() Ped.hit({ voicePitch = 1 }, part, 40, true) end)
Bank.force(nil)

---------------------------------------------------------------------
-- 3. a weak phone (12 sounds at once): one player empties the magazine and hits every time
---------------------------------------------------------------------
loaded.LowEnd.on = true
local line = {}
for _, gun in ipairs(GUNS) do
	local g = G.Guns[gun]
	R.run(10)
	local most, shots, gone, core = 0, 0, 0, 0
	local function play(key, need, at)
		fired = {}
		SoundPlay.play(key, 1, 1, at)
		most = math.max(most, SoundPlay.voices())
		local n = #Bank.get(key).layers
		gone = gone + n - #fired
		if need and #fired < need then core = core + 1 end
	end
	for i = 1, g.mag do
		task.delay((i - 1) * g.gap, function() shots = shots + 1 play(g.shot, 3) end)
		task.delay((i - 1) * g.gap + 0.08, function() play(g.hit, 2, Vector3.new(30, 0, 0)) end)
		if g.shell then task.delay((i - 1) * g.gap + (g.pump or 0) + 0.5, function() SoundPlay.play(g.shell, 1) end) end
	end
	for _ = 1, math.ceil((g.mag * g.gap + 2) * 60) do R.run(1 / 60) most = math.max(most, SoundPlay.voices()) end
	check(shots == g.mag, gun .. ": the magazine did not run")
	check(most <= 12 and core == 0, string.format("%s on a weak phone: %d sounds at once, %d times a main layer was missing", gun, most, core))
	line[#line + 1] = string.format("%s %d (%d layers left out)", gun, most, gone)
end
print("      sounds at once on a weak phone: " .. table.concat(line, ", "))
print(bad == 0 and "LAYERS PASS" or tostring(bad) .. " FAILED")
os.exit(bad == 0 and 0 or 1)
