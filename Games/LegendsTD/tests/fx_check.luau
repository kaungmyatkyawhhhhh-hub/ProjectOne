-- Effects check: run in Edit with execute_luau. Reads only, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD
local out = {}
local function check(name, ok, why)
	table.insert(out, `{if ok then "PASS" else "FAIL"}  {name}  ({why})`)
end
local FX = L:FindFirstChild("FX")
local fx, world = FX and FX.Source or "", L.World.Source
check("there is an effects kit", FX ~= nil, "LTD.FX")
-- 1: every unit has its own colour and its own attack
local copy = L:Clone()
local Art = require(copy.Art)
local C = require(copy.Config)
local tones, same, none = {}, {}, {}
for kind in C.Units do
	local t = Art.Units[kind] and Art.Units[kind].Tone
	if not t then
		table.insert(none, kind)
	else
		for other, o in tones do
			if math.abs(o.R - t.R) + math.abs(o.G - t.G) + math.abs(o.B - t.B) < 0.06 then
				table.insert(same, kind .. "=" .. other)
			end
		end
		tones[kind] = t
	end
end
check("every unit has its own effect colour", #none == 0 and #same == 0, `without: {table.concat(none, " ")}; same: {table.concat(same, " ")}`)
copy:Destroy()
-- 2: no light may flood the screen (the last hit on the boss did, 23 Dec)
local worst, n = "", 0
for args in world:gmatch("FX%.light(%b())") do
	n += 1
	local reach, power = args:match(",%s*([%d%.]+),%s*([%d%.]+),%s*[%d%.]+%)$")
	if not reach or tonumber(reach) > 26 or tonumber(power) > 3 then
		worst ..= args .. " "
	end
end
check("no light floods the screen", n > 0 and worst == "", if worst == "" then `{n} lights, all within reach 26 and power 3` else worst)
-- 3: every picture is there (an upload can fail or be held back)
local ids = {}
for name, id in fx:gmatch('(%w+) = "(%d%d%d%d%d%d%d%d%d%d+)"') do
	ids[name] = id
end
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("CoreGui")
local labels, count = {}, 0
for name, id in ids do
	local l = Instance.new("ImageLabel")
	l.Size, l.Image, l.BackgroundTransparency, l.ImageTransparency, l.Parent = UDim2.fromOffset(4, 4), "rbxassetid://" .. id, 1, 0.9, gui
	labels[name] = l
	count += 1
end
local t, missing = os.clock(), {}
repeat
	task.wait(0.2)
	missing = {}
	for name, l in labels do
		if not l.IsLoaded then
			table.insert(missing, name)
		end
	end
until #missing == 0 or os.clock() - t > 15
gui:Destroy()
check("every effect picture loads", count >= 13 and #missing == 0, `{count} pictures, missing: {table.concat(missing, " ")}`)
-- 4: calm for players who asked for less motion, and nothing is made new for every hit
check("reduced motion is respected", fx:find("ReducedMotionEnabled", 1, true) ~= nil, "no shake")
local a = fx:find("function FX.emit", 1, true)
local body = a and fx:sub(a, (fx:find("\nend", a, true) or a)) or ""
check("hits reuse parts", a ~= nil and not body:find("Instance.new", 1, true), "FX.emit makes nothing new")
do
	local C = require(game.ReplicatedStorage.LTD.Config:Clone())
	local good, longest = true, 0
	for _, o in C.CrateOdds do
		local s, r = C.jolts(o[1]), C.Rarity[C.Units[o[1]].Rarity]
		good = good and #s == r.Order and s[#s] == r.Color -- the last light is the true one, and never one above it
		longest = math.max(longest, 0.45 + #s * C.Jolt + 0.12)
	end
	table.insert(out, `{if good and longest < 2.6 then "PASS" else "FAIL"}  the chest shows the true colour last and never promises more  (longest wait {longest} s)`)
end
-- 5: a hit is felt (23 Dec: white flashes, the enemy only swayed)
do
	local ok, a, b, c = pcall(function()
		local Art = require(game.ReplicatedStorage.LTD.Art:Clone())
		local p, t, top, at04, late = 0, 0, 0, 0, 0
		while t < 0.4 do
			p = Art.punch(p, t, 1 / 60)
			t += 1 / 60
			top = math.max(top, p)
			at04 = if t <= 0.051 then p else at04
			late = p
		end
		return top, at04, late
	end)
	table.insert(out, `{if ok and b > 0.75 and c < 0.05 then "PASS" else "FAIL"}  an enemy is thrown back at once and is back in its line soon  ({if ok then `{b} after 0.05 s, {c} after 0.4 s` else "no Art.punch"})`)
	table.insert(out, `{if fx:find("way: Vector3?", 1, true) and world:find("FX.emit(\"spark\", g, tone, if light then 3 else 6, size, away)", 1, true) then "PASS" else "FAIL"}  sparks fly away from the one who hit  (FX.emit has a way)`)
	table.insert(out, `{if fx:find("c:Lerp(WHITE, 0.75)", 1, true) then "FAIL" else "PASS"}  a hit has the colour of the unit, not white  (start colour)`)
end
do
	local C = require(game.ReplicatedStorage.LTD.Config:Clone())
	local good, longest = true, 0
	for _, o in C.CrateOdds do
		local s, r = C.jolts(o[1]), C.Rarity[C.Units[o[1]].Rarity]
		good = good and #s == r.Order and s[#s] == r.Color -- the last light is the true one, and never one above it
		longest = math.max(longest, 0.45 + #s * C.Jolt + 0.12)
	end
	table.insert(out, `{if good and longest < 2.6 then "PASS" else "FAIL"}  the chest shows the true colour last and never promises more  (longest wait {longest} s)`)
end
-- 5: a hit is felt (23 Dec: white flashes, the enemy only swayed)
do
	local ok, a, b, c = pcall(function()
		local Art = require(game.ReplicatedStorage.LTD.Art:Clone())
		local p, t, top, at04, late = 0, 0, 0, 0, 0
		while t < 0.4 do
			p = Art.punch(p, t, 1 / 60)
			t += 1 / 60
			top = math.max(top, p)
			at04 = if t <= 0.051 then p else at04
			late = p
		end
		return top, at04, late
	end)
	table.insert(out, `{if ok and b > 0.75 and c < 0.05 then "PASS" else "FAIL"}  an enemy is thrown back at once and is back in its line soon  ({if ok then `{b} after 0.05 s, {c} after 0.4 s` else "no Art.punch"})`)
	table.insert(out, `{if fx:find("way: Vector3?", 1, true) and world:find("FX.emit(\"spark\", g, tone, if light then 3 else 6, size, away)", 1, true) then "PASS" else "FAIL"}  sparks fly away from the one who hit  (FX.emit has a way)`)
	table.insert(out, `{if fx:find("c:Lerp(WHITE, 0.75)", 1, true) then "FAIL" else "PASS"}  a hit has the colour of the unit, not white  (start colour)`)
end
do
	local C = require(game.ReplicatedStorage.LTD.Config:Clone())
	local good, longest = true, 0
	for _, o in C.CrateOdds do
		local s, r = C.jolts(o[1]), C.Rarity[C.Units[o[1]].Rarity]
		good = good and #s == r.Order and s[#s] == r.Color -- the last light is the true one, and never one above it
		longest = math.max(longest, 0.45 + #s * C.Jolt + 0.12)
	end
	table.insert(out, `{if good and longest < 2.6 then "PASS" else "FAIL"}  the chest shows the true colour last and never promises more  (longest wait {longest} s)`)
end
-- 5: a hit is felt (23 Dec: white flashes, the enemy only swayed)
do
	local ok, a, b, c = pcall(function()
		local Art = require(game.ReplicatedStorage.LTD.Art:Clone())
		local p, t, top, at04, late = 0, 0, 0, 0, 0
		while t < 0.4 do
			p = Art.punch(p, t, 1 / 60)
			t += 1 / 60
			top = math.max(top, p)
			at04 = if t <= 0.051 then p else at04
			late = p
		end
		return top, at04, late
	end)
	table.insert(out, `{if ok and b > 0.75 and c < 0.05 then "PASS" else "FAIL"}  an enemy is thrown back at once and is back in its line soon  ({if ok then `{b} after 0.05 s, {c} after 0.4 s` else "no Art.punch"})`)
	table.insert(out, `{if fx:find("way: Vector3?", 1, true) and world:find("FX.emit(\"spark\", g, tone, if light then 3 else 6, size, away)", 1, true) then "PASS" else "FAIL"}  sparks fly away from the one who hit  (FX.emit has a way)`)
	table.insert(out, `{if fx:find("c:Lerp(WHITE, 0.75)", 1, true) then "FAIL" else "PASS"}  a hit has the colour of the unit, not white  (start colour)`)
end
return table.concat(out, "\n")
