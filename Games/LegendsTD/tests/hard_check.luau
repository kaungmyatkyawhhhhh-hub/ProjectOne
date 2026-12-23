-- Hard check: run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C, Rig = require(L.Config), require(L.Rig)
local Sim, Save = require(game.ServerScriptService.LTDServer.Sim:Clone()), require(game.ServerScriptService.LTDServer.Save:Clone())
local out = {}
local function check(name, test)
	local ran, ok, why = pcall(test)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else ok})`)
end
local function spots(n)
	local list = {}
	for x = -20, 20, 2.5 do
		for z = -14, 14, 2.5 do
			local p = Vector3.new(x, 0, z)
			if #list < n and C.canPlace(p, list) then
				table.insert(list, p)
			end
		end
	end
	return list
end
-- a boss fight with three units: a cheap one, the dearest one, a middle one
local function fight(hard)
	C.use("Silbon", hard)
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1, Silbon = 1, Gallo = 1 })
	s:join(2, { Llanero = 1 })
	s.players[1].coins = 5000
	local at = spots(3)
	for i, k in { "Llanero", "Silbon", "Gallo" } do
		assert(s:act(1, "Place", at[i], k), "could not place " .. k)
	end
	s.wave, s.phase = 8, "Wave"
	s.queue, s.at = { { at = 1e9, kind = "Sack" } }, 1
	s:_spawn("Boss", 1)
	s.boss.hp, s.boss.max = 1e9, 1e9
	return s
end
local function run(s, t)
	for _ = 1, t / 0.05 do
		s:step(0.05)
	end
end
local function hats(s)
	local list = {}
	for id, u in s.units do
		if (u.hat or 0) > s.clock then
			table.insert(list, id)
		end
	end
	return list
end
local function untilHat(s)
	for _ = 1, 60 / 0.05 do
		s:step(0.05)
		if #hats(s) > 0 then
			return true
		end
	end
	error("no hat in 60 s")
end
local function toughness(hard)
	C.use("Silbon", hard)
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1 })
	s.wave = 8
	s:_spawn("Boss", 1)
	s:_spawn("Sack", 1)
	return s.enemies[1].hp, s.enemies[2].hp
end
check("hard enemies are stronger", function()
	local b, a = toughness(false)
	local hb, ha = toughness(true)
	return hb > b * 1.2 and ha > a * 1.2, `boss {b} to {hb}, small {math.floor(a)} to {math.floor(ha)}`
end)
check("normal stays as it was", function()
	C.use("Silbon", true)
	local s = fight(false)
	run(s, 40)
	local b = toughness(false)
	return b == 2800 and C.WinGold == 60 and #hats(s) == 0 and not C.Hard, `boss {b}, win gold {C.WinGold}, hats {#hats(s)}`
end)
check("only a legend with a hard side turns hard", function()
	C.use("Yaga", true)
	return C.Hard == false, tostring(C.Hard)
end)
check("his hat lands on the unit you paid most for", function()
	local s = fight(true)
	untilHat(s)
	local h = hats(s)
	local seen = false
	for _, e in s.events do
		seen = seen or e.t == "hat" and e.id == h[1]
	end
	return #h == 1 and s.units[h[1]].kind == "Silbon" and seen, `{#h} hat, on {s.units[h[1]].kind}, told {seen}`
end)
check("a unit under the hat does not shoot, the others do", function()
	local s = fight(true)
	untilHat(s)
	local h, n = hats(s)[1], {}
	for _, u in s.units do
		u.pos = C.pointAt(s.boss.dist + 2) + Vector3.new(0, 0, 3)
		u.cool = 0
	end
	s.shots, s.powerAt = {}, 1e9 -- no whistle now
	for _, u in s.units do
		u.stun = 0
	end
	run(s, 2)
	for _, q in s.shots do
		n[q[1]] = (n[q[1]] or 0) + 1
	end
	return not n[h] and next(n) ~= nil, `hatted {n[h] or 0} shots, all {#s.shots}`
end)
check("a friend can tap it off", function()
	local s = fight(true)
	untilHat(s)
	local v = s.version
	local ok = s:act(2, "Unhat", hats(s)[1])
	return ok and #hats(s) == 0 and s.version > v, `{#hats(s)} hats left`
end)
check("tapping a unit without a hat does nothing", function()
	local s = fight(true)
	untilHat(s)
	local h, other = hats(s)[1], nil
	for id in s.units do
		other = if id ~= h then id else other
	end
	return not s:act(2, "Unhat", other) and not s:act(2, "Unhat", 999) and not s:act(2, "Unhat", "x") and #hats(s) == 1, "still one hat"
end)
check("it flies off by itself", function()
	local s = fight(true)
	untilHat(s)
	local v, t = s.version, 0
	while #hats(s) > 0 and t < 30 do
		s:step(0.05)
		t += 0.05
	end
	s:step(0.05)
	return t >= 5 and t <= 10 and s.version > v, `after {math.floor(t * 10) / 10} s`
end)
check("beaten: his hat is off everybody", function()
	local s = fight(true)
	untilHat(s)
	s.boss.hp = 0
	run(s, 0.1)
	return #hats(s) == 0, `{#hats(s)} hats left`
end)
check("no units, no hat, no error", function()
	local s = fight(true)
	s.units = {}
	run(s, 40)
	return true, "40 s"
end)
check("hard pays more and fills the star bar faster", function()
	C.use("Silbon", false)
	local g, m, d = C.WinGold, C.MissStep, C.DropChance
	C.use("Silbon", true)
	return C.WinGold >= g * 2 and C.MissStep == 2 and m == 1 and C.DropChance > d, `gold {g} to {C.WinGold}, bar {m} to {C.MissStep}, star {d} to {C.DropChance}`
end)
local function load(d)
	local p = Instance.new("Configuration")
	Save.apply(p, d, C)
	return p
end
check("hard wins are saved", function()
	local p = load({ gold = 5, units = {}, team = {}, legends = { Silbon = { wins = 3, miss = 1 } } })
	local before = p:GetAttribute("H_Silbon")
	p:SetAttribute("H_Silbon", 2)
	local q = load(Save.pack(p, C))
	return before == 0 and q:GetAttribute("H_Silbon") == 2 and q:GetAttribute("W_Silbon") == 3, `old save {before}, then {q:GetAttribute("H_Silbon")}`
end)
check("hard opens after the first win", function()
	local function open(w)
		return C.hardOpen("Silbon", function(k)
			return if k == "W_Silbon" then w else nil
		end)
	end
	return open(0) == false and open(1) == true and C.hardOpen("Yaga", function() return 9 end) == false, `0 wins {open(0)}, 1 win {open(1)}`
end)
check("he wears his feast clothes", function()
	local a, b = Rig.make(1), Rig.make(1, true)
	local n, other = 0, 0
	for k, p in b.parts do
		n += 1
		other += if a.parts[k] and p.MeshId ~= a.parts[k].MeshId and (p.Size - a.parts[k].Size).Magnitude < 0.05 then 1 else 0
	end
	return n == 9 and other >= 8, `{n} parts, {other} with new colours at the same size`
end)
check("the red gamemode opens after his first win", function()
	local function list(w)
		local t = {}
		for _, m in C.ModeOrder do
			if C.modeOpen(m, function(k) return if k == "W_Silbon" then w else nil end) then
				table.insert(t, m)
			end
		end
		return table.concat(t, " ")
	end
	local n, h = C.mode("Silbon!")
	return list(0) == "Silbon" and list(1) == "Silbon Yaga Silbon! Endless" and n == "Silbon" and h and not select(2, C.mode("Silbon")), `0 wins: {list(0)}, 1 win: {list(1)}`
end)
check("a hard win counts double and has its own card", function()
	local src, Art = game.ServerScriptService.LTDServer.Source, require(L.Art)
	return src:find("Cfg.MissStep", 1, true) ~= nil and src:find('"H_" .. ', 1, true) ~= nil and Art.Cards["Silbon!"] ~= nil, `card {Art.Cards["Silbon!"]}`
end)
L:Destroy()
return table.concat(out, "\n")
