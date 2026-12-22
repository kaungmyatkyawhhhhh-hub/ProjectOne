-- Home check: run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C, Art, Rig, Hut = require(L.Config), require(L.Art), require(L.Rig), require(L.Hut)
local Save = require(game.ServerScriptService.LTDServer.Save:Clone())
local out = {}
local function check(name, ok, why)
	table.insert(out, `{if ok then "PASS" else "FAIL"}  {name}  ({why})`)
end
-- 1: every legend has a place at home, on free ground, on every map
local spots = C.HomeSpots or {}
for _, map in C.LegendOrder do
	C.use(map)
	local bad = {}
	for i, name in C.LegendOrder do
		local s = spots[i]
		local ok, why = false, "no spot"
		if s then
			ok, why = C.canPlace(C.Spawn * Vector3.new(1, 0, 1) + s, { C.Spawn })
		end
		if not ok then
			table.insert(bad, `{name}: {why}`)
		end
	end
	check(`{map}'s map has room for all legends`, #bad == 0, if #bad == 0 then "free ground" else table.concat(bad, ", "))
end
-- 2: they are as tall as you or taller, but not giants
for name, m in { Silbon = Rig, Yaga = Hut } do
	local h = Art.Home and Art.Home[name] and Art.Home[name].Size * m.High or 0
	check(`{name} stands taller than you`, h > 7 and h < 13, `{math.round(h * 10) / 10} studs, you are 5 to 6.5`)
end
-- 3: they do something: idle moves smoothly, the greeting ends where it began
for name, m in { Silbon = Rig, Yaga = Hut } do
	local worst, back, way = 99, 99, 0
	if m.home then
		local r = m.make(1)
		local function at(clock, act)
			m.home(r, CFrame.new(), clock, 0, act)
			local p = {}
			for n, q in r.parts do
				p[n] = q.CFrame
			end
			return p
		end
		local still, was = at(3, nil), nil
		worst = 0
		for i = 0, m.Greet * 60 do
			local now = at(3, i / 60)
			for n, c in now do
				way = math.max(way, (c.Position - still[n].Position).Magnitude)
				if was then
					worst = math.max(worst, (c.Position - was[n].Position).Magnitude)
				end
			end
			was = now
		end
		back = 0
		for n, c in was do
			back = math.max(back, (c.Position - still[n].Position).Magnitude)
		end
	end
	check(`{name} greets you`, way > 2 and worst < 1.6 and back < 0.35, `goes {math.round(way * 10) / 10} studs, biggest jump {math.round(worst * 100) / 100}, ends {math.round(back * 100) / 100} off`)
end
-- 4: first visit, remembered
local function load(d)
	local p = Instance.new("Configuration")
	Save.apply(p, d, C)
	return p
end
check("a new player is on the first visit", load({}):GetAttribute("Played") == false, tostring(load({}):GetAttribute("Played")))
check("an old save is not", load({ gold = 40, units = {}, team = {} }):GetAttribute("Played") == true, tostring(load({ gold = 40 }):GetAttribute("Played")))
local left = load({})
check("left without playing: still the first visit", load(Save.pack(left, C)):GetAttribute("Played") == false, "saved and loaded again")
left:SetAttribute("Played", true)
check("played once: remembered", load(Save.pack(left, C)):GetAttribute("Played") == true, "saved and loaded again")
-- 5: the star bar tells the truth
local cases = { { 0, 0, "3 wins" }, { 0, 2, "next win" }, { 2, 1, "2 wins" }, { 5, 1, "All 5 stars" } }
for _, q in cases do
	local says = C.nextStar and C.nextStar(q[1], q[2]) or "nothing"
	check(`{q[1]} stars, {q[2]} wins without a star`, says:find(q[3], 1, true) ~= nil, says)
end
-- 6: a statue says what is true for you
for _, q in {
	{ "never beaten", "Silbon", {}, "Beat him first" }, { "beaten once, no copy", "Silbon", { W_Silbon = 1, M_Silbon = 1 }, "in 2 wins" },
	{ "locked", "Yaga", {}, "Beat El Silbón first" }, { "open, not beaten", "Yaga", { W_Silbon = 1 }, "Beat her first" }, { "beaten twice, no copy", "Yaga", { W_Silbon = 1, W_Yaga = 2, M_Yaga = 2 }, "next win" },
} do
	local says = C.statueLine and C.statueLine(q[2], function(k)
		return q[3][k]
	end) or "nothing"
	check(`statue, {q[1]}`, says:find(q[4], 1, true) ~= nil, says)
end
-- 7: an older server in between does not bring the first visit back
check("played on an old server in between", load({ gold = 900, played = false }):GetAttribute("Played") == true, "gold tells it")
L:Destroy()
return table.concat(out, "\n")
