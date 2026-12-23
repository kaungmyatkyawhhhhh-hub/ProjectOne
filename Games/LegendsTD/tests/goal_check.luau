-- Goal check: run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C = require(L.Config)
local Sim, Save = require(game.ServerScriptService.LTDServer.Sim:Clone()), require(game.ServerScriptService.LTDServer.Save:Clone())
local Goals = L:FindFirstChild("Goals") and require(L.Goals)
local out = {}
local function check(name, test)
	local ran, ok, why = pcall(test)
	table.insert(out, `{if ran and ok then "PASS" else "FAIL"}  {name}  ({if ran then why else ok})`)
end
local function player(gold)
	local p = Instance.new("Configuration")
	p:SetAttribute("Gold", gold or 0)
	Goals.fresh(p, 100)
	return p
end
check("every day has three different goals, the same for everyone", function()
	local seen, kinds = {}, 0
	for day = 1, 60 do
		local a, b = Goals.list(day), Goals.list(day)
		assert(#a == 3, "not three")
		for i = 1, 3 do
			assert(a[i].Id == b[i].Id, "not the same twice")
			if not seen[a[i].Id] then
				seen[a[i].Id] = true
				kinds += 1
			end
		end
		assert(a[1].Id ~= a[2].Id and a[2].Id ~= a[3].Id and a[1].Id ~= a[3].Id, "twice in one day")
	end
	return kinds >= 5, `{kinds} kinds in 60 days`
end)
check("one won match brings each fight goal at least half way", function()
	C.use("Silbon")
	local kills = 0
	for _, w in C.Waves do
		for _, g in w do
			kills += g[2]
		end
	end
	local have, worst, name = { Kill = kills, Wave = #C.Waves, Win = 1, Place = 9, Up = 9, Chest = 1 }, 1, ""
	for day = 1, 60 do
		for _, g in Goals.list(day) do
			local share = have[g.Id] / g.N
			if share < worst then
				worst, name = share, g.Id
			end
		end
	end
	return worst >= 0.5, `slowest: {name} {math.floor(worst * 100)}%, {kills} enemies in a match`
end)
check("progress stops at the goal and says it once", function()
	local p, said = player(), 0
	local g = Goals.list(100)[2]
	for _ = 1, 5 do
		said += #Goals.count(p, g.Id, math.ceil(g.N / 2), 100)
	end
	return p:GetAttribute("G2") == g.N and said == 1, `{p:GetAttribute("G2")} of {g.N}, said {said} times`
end)
check("a goal pays once and only when it is done", function()
	local p = player(10)
	local g = Goals.list(100)[1]
	local early = Goals.claim(p, 1, 100)
	Goals.count(p, g.Id, g.N, 100)
	local paid, twice = Goals.claim(p, 1, 100), Goals.claim(p, 1, 100)
	return early == nil and paid == g.Gold and twice == nil and p:GetAttribute("Gold") == 10 + g.Gold, `early {early}, then {paid}, then {twice}`
end)
check("nonsense from a client gives nothing", function()
	local p = player(0)
	for _, v in { 0, 4, -1, 1.5, 0 / 0, "1", {} } do
		assert(Goals.claim(p, v, 100) == nil, tostring(v))
	end
	return p:GetAttribute("Gold") == 0, "gold stays 0"
end)
check("a new day brings new goals, also for the unclaimed", function()
	local p = player()
	Goals.count(p, Goals.list(100)[1].Id, 99, 100)
	Goals.fresh(p, 101)
	return p:GetAttribute("G1") == 0 and p:GetAttribute("GDay") == 101 and Goals.claim(p, 1, 101) == nil, "back to 0"
end)
check("progress is saved and comes back, old saves still load", function()
	local p, q, old = player(5), Instance.new("Configuration"), Instance.new("Configuration")
	Goals.count(p, Goals.list(100)[1].Id, 3, 100)
	Goals.count(p, Goals.list(100)[2].Id, 999, 100)
	Goals.claim(p, 2, 100)
	Save.apply(q, Save.pack(p, C), C)
	Goals.fresh(q, 100)
	Save.apply(old, { gold = 5 }, C)
	Goals.fresh(old, 100)
	return q:GetAttribute("G1") == 3 and q:GetAttribute("G2") == -1 and old:GetAttribute("G1") == 0, `{q:GetAttribute("G1")} {q:GetAttribute("G2")}, old save {old:GetAttribute("G1")}`
end)
check("a match counts what you did, and placing then selling before wave 1 counts nothing", function()
	C.use("Silbon")
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 5 })
	local spots = {}
	for x = -40, 40, 2 do
		for z = -25, 25, 2 do
			if #spots < 2 and C.canPlace(Vector3.new(x, 0, z), spots) then
				table.insert(spots, Vector3.new(x, 0, z))
			end
		end
	end
	for _ = 1, 6 do
		s:act(1, "Place", spots[1], "Llanero")
		s:act(1, "Sell", s.nextUnit - 1)
	end
	local cheat = s.players[1].did.Place
	s:act(1, "Place", spots[1], "Llanero")
	for _ = 1, 9000 do
		s:step(0.05)
		if s.wave == 3 then
			break
		end
	end
	local d = s.players[1].did
	return cheat == 0 and d.Place == 1 and d.Wave == 2, `after 6 times place and sell {cheat}; then {d.Place} placed, {d.Wave} waves, {d.Kill} enemies`
end)
L:Destroy()
return table.concat(out, "\n")
