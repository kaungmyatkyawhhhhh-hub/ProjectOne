-- Endless: opens after the first win, never runs out, gets harder, pays for waves beaten, keeps the best wave, and never gives a legend. Runs headless.
local L, out = game.ReplicatedStorage.LTD, {}
local function check(name, f)
	local ok, good, why = pcall(f)
	table.insert(out, `{if ok and good then "PASS" else "FAIL"}  {name}  ({if ok then why else good})`)
end
local C = require(L.Config:Clone())
local Sim = require(game.ServerScriptService.LTDServer.Sim:Clone())
local function has(t) return function(k) return t[k] end end
check("opens with the first win, for the legend of this map", function()
	C.use("Silbon", false, "Plains")
	local a, b = C.modeOpen("Endless", has({})), C.modeOpen("Endless", has({ W_Silbon = 1 }))
	local name = C.mode("Endless", "Plains")
	C.use("Yaga", false, "Forest")
	local c, d = C.modeOpen("Endless", has({ W_Silbon = 1 })), C.modeOpen("Endless", has({ W_Silbon = 1, W_Yaga = 1 }))
	local other = C.mode("Endless", "Forest")
	return not a and b and not c and d and name == "Silbon" and other == "Yaga", `{a} {b} {c} {d} {name} {other}`
end)
for _, l in C.LegendOrder do
	check(l .. ": the first lap is the match you know, then it goes on", function()
		C.use(l, false, C.Legends[l].Map)
		local usual = C.Waves
		C.use(l, false, C.Legends[l].Map, true)
		local same = C.Endless and C.Lap == #usual and #C.Waves >= 100
		for i, w in usual do
			for g, q in w do same = same and C.Waves[i][g][1] == q[1] and C.Waves[i][g][2] == q[2] end
		end
		local most, bosses = 0, 0
		for i = 1, 60 do
			local n = 0
			for _, q in C.Waves[i] do n += q[2] bosses += if q[1] == "Boss" then 1 else 0 end
			most = math.max(most, n)
		end
		return same and most <= 110 and bosses == 60 // C.Lap, `lap {C.Lap}, most in one wave {most}, legends in 60 waves {bosses}`
	end)
end
local function fight(damage) -- strong units on both sides of the road
	C.use("Silbon", false, "Plains", true)
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1 })
	s.units[1] = { id = 1, kind = "Llanero", level = 1, star = 1, owner = 1, spent = 0, pos = C.pointAt(5), cool = 0, stun = 0 }
	local boss, again, hp, t = 0, 0, {}, 0
	while s.result == "" and t < 4000 do
		t += 0.05
		s:step(0.05)
		for _, e in s.enemies do e.hp -= damage end
		for _, e in s.events do
			if e.t == "boss" then boss += 1 again += if e.again then 1 else 0 table.insert(hp, math.floor(s.boss.max)) end
		end
		s.events = {}
	end
	return s, boss, again, hp
end
check("the legend comes back stronger, and only his first entrance is a scene", function()
	local s, boss, again, hp = fight(60)
	return s.result == "Lose" and boss >= 2 and again == boss - 1 and hp[2] > hp[1] * 1.8, `wave {s.wave}, came {boss} times, life {table.concat(hp, " ")}`
end)
check("gold: for waves beaten, more for every lap, about as fast as a normal win", function()
	C.use("Silbon", false, "Plains")
	local win = C.gold(true, 8)
	C.use("Silbon", false, "Plains", true)
	local one, lap, two = C.gold(false, 1), C.gold(false, 9), C.gold(false, 17)
	return one == 0 and lap == win and two > win * 2 and two < win * 3, `wave 1: {one}, one lap {lap} = win {win}, two laps {two}`
end)
check("the best wave is saved and comes back", function()
	local Save = require(game.ServerScriptService.LTDServer.Save:Clone())
	local a, b = Instance.new("Folder"), Instance.new("Folder")
	Save.apply(a, {}, C)
	local none = a:GetAttribute("B_Silbon")
	a:SetAttribute("B_Silbon", 17)
	Save.apply(b, Save.pack(a, C), C)
	return none == 0 and b:GetAttribute("B_Silbon") == 17, `{none} then {b:GetAttribute("B_Silbon")}`
end)
check("leaving keeps the gold, once, and there is never a legend as prize", function()
	local s = game.ServerScriptService.LTDServer.Source
	local cash = s:match("local function cash%(.-\nend") or ""
	local home = s:match('what == "Home" then.-elseif') or ""
	local gone = s:match("PlayerRemoving:Connect%(function%(p%).-\nend%)") or ""
	return cash:find("Paid.rest(s, pay(p, Cfg.gold(false, sim.wave)))", 1, true) and home:find("cash(p)", 1, true) and gone:find("cash(p)", 1, true) and s:find("if win and not Cfg.Endless then", 1, true) and true or false, `{#cash} {#home} {#gone}`
end)
return table.concat(out, "\n")
