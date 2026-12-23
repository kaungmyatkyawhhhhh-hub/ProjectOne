-- Kappa check: the rules of the third legend. Run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local Sim = require(game.ServerScriptService:FindFirstChild("LTDServer", true).Sim:Clone())
local out = {}
local function check(name, f)
	local ran, ok, why = pcall(f)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else tostring(ok):match("[^:]*$")})`)
end
C.use("Kappa", false, "Plains")
-- a match in its last wave with only him on the road
local function fight()
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1 })
	s.phase, s.wave, s.queue, s.at = "Wave", 1, {}, 1
	s:_spawn("Boss", 20)
	s:step(0.05)
	return s, s.boss
end
local function run(s, time)
	local said = {}
	for _ = 1, math.ceil(time / 0.05) do
		s:step(0.05)
		for _, e in s.events do
			said[e.t] = (said[e.t] or 0) + 1
		end
		table.clear(s.events)
	end
	return said
end
check("he asks for a bow when he is hurt, and only for a while", function()
	local s, b = fight()
	b.hp = b.max * (C.Bow.At[1] - 0.01)
	local said = run(s, 0.2)
	local open = s.bowTill > s.clock
	run(s, C.Bow.Open + 0.2)
	return said.bow == 1 and open and s.bowTill <= s.clock, `open for {C.Bow.Open} s`
end)
check("you bow: he spills his water, stands still and takes more", function()
	local s, b = fight()
	b.hp = b.max * (C.Bow.At[1] - 0.01)
	run(s, 0.2)
	local ok = s:act(1, "Bow")
	local from, hp = b.dist, b.hp
	run(s, 1)
	s:_hit(b, 100)
	local took = hp - b.hp
	return ok and b.dist == from and took == 100 * C.Bow.Harm, `stands, 100 becomes {took}`
end)
check("a bow that nobody asked for does nothing, and never twice", function()
	local s, b = fight()
	local early = s:act(1, "Bow")
	b.hp = b.max * (C.Bow.At[1] - 0.01)
	run(s, 0.2)
	local once, twice = s:act(1, "Bow"), s:act(1, "Bow")
	return not early and once and not twice, "false, true, false"
end)
check("the button knows how long you have, and the picture knows he bows", function()
	local s, b = fight()
	local before = s:bowLeft()
	b.hp = b.max * (C.Bow.At[1] - 0.01)
	run(s, 0.1)
	local full = s:bowLeft()
	run(s, C.Bow.Open / 2)
	local half = s:bowLeft()
	s:act(1, "Bow")
	return before == 0 and full > 0.95 and math.abs(half - 0.5) < 0.05 and s:bowLeft() == 0 and buffer.readu8(s:snapshot(), 11) == 4, `0, {full}, {half}, 0`
end)
check("he walks on after the bow", function()
	local s, b = fight()
	b.hp = b.max * (C.Bow.At[1] - 0.01)
	run(s, 0.2)
	s:act(1, "Bow")
	run(s, C.Bow.Time + 0.1)
	local from = b.dist
	run(s, 0.5)
	return b.dist > from, `after {C.Bow.Time} s`
end)
check("under water nobody can hit him", function()
	local s, b = fight()
	local p = C.pointAt(b.dist)
	s.units[1] = { id = 1, kind = "Llanero", level = 1, star = 1, owner = 1, spent = 50, pos = p, cool = 0, stun = 0 }
	b.hop = s.clock - C.Hop.Crouch - 0.05
	local hp = b.hp
	s:step(0.05)
	local safe = b.hp == hp
	b.hop, b.dist = nil, 20
	run(s, 1)
	return safe and b.hp < hp, "safe below, hit above"
end)
check("a daruma falls once and gets up again, then it stays down", function()
	local s = fight()
	s:_spawn("Daruma", 30)
	local d = s.enemies[#s.enemies]
	d.hp = 0
	local said = run(s, 0.05)
	local up = d.hp
	run(s, 2)
	d.hp = 0
	run(s, 0.05)
	return said.rise == 1 and up == d.max * C.Enemies.Daruma.Rise and not table.find(s.enemies, d), `up with {C.Enemies.Daruma.Rise * 100}%`
end)
check("the screen shows a dive as a dive, and a daruma that fell lies down", function()
	local w = game.ReplicatedStorage.LTD.World.Source
	return C.Hop.Say ~= nil and w:find("Cfg.Hop.Under", 1, true) ~= nil and w:find("e.lay", 1, true) ~= nil and not game:GetService("StarterPlayer"):FindFirstChild("LTDClient", true).Source:find("The hut can jump", 1, true), "it was drawn as the jump of the hut"
end)
check("every wave can be played: all its enemies exist, he comes last", function()
	for i, w in C.Waves do
		for _, g in w do
			assert(C.Enemies[g[1]], `wave {i}: {g[1]}`)
			assert(table.find(C.KindOrder, g[1]), g[1])
		end
	end
	return C.Waves[#C.Waves][1][1] == "Boss" and C.Legends.Kappa.Need == "Yaga", `{#C.Waves} waves, opens after Baba Yaga`
end)
L:Destroy()
return table.concat(out, "\n")
