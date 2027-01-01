-- 20: "The hum" in the Gems Museum (server/Hum, shared/HumData): walkers, runners, who follows the machine, how many cases, every cheat
dofile(arg[3] or ((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua"))
plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) o.p._loose = true return o end
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
Random = { new = function(seed)
	local s = (seed or 4711) % 2147483647
	if s == 0 then s = 1 end
	local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end
	nxt() nxt() nxt()
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end }
end }
local got = {}
local function spy(name) remotes[name] = { FireClient = function(_, p, m) got[p] = got[p] or {} got[p][m.kind] = (got[p][m.kind] or 0) + 1 end, FireAllClients = function(_, m) got[m.kind] = (got[m.kind] or 0) + 1 if m.kind == "start" then got.last = m end end } end
spy("HumPush")
local D, H = require("HumData"), require("Hum")
local alarms, by = 0, nil
H.init(ctx, function(p) alarms, by = alarms + 1, p end)
local CASES = {}
for _, z in ipairs({ 4, 20, 36, 52 }) do for _, s in ipairs({ -1, 1 }) do CASES[#CASES + 1] = { s * 37.15, z } end end
for _, z in ipairs({ 7, 31 }) do for _, s in ipairs({ -1, 1 }) do CASES[#CASES + 1] = { s * 4.15, z } end end
local DOME = { 0, 52 }
local function person(id)
	local p = newPlayer(id, "P" .. id)
	local root = make("Part")
	local b = { p = p }
	p.p.Character = { FindFirstChildOfClass = function() return { Health = b.dead and 0 or 100 } end, FindFirstChild = function() return root end }
	function b.put(x, z) b.x, b.z = x, z root.Position = D.world(x, 3, z) end
	b.put(20, -30)
	return b
end
-- the machine
local seen, out = {}, 0
for i = 0, 4000 do local x, z = D.machine(1e6 + i * .25) if math.abs(x) > 29 or z < -7 or z > 43 then out = out + 1 end
	for _, c in ipairs(CASES) do if math.abs(c[1] - x) < 5 and math.abs(c[2] - z) < 4 then out = out + 1 end end
	for _, cx in ipairs({ -21, 21 }) do for cz = 0, 56, 14 do if math.abs(cx - x) < 2.5 and math.abs(cz - z) < 2.5 then seen.column = true end end end
	seen[math.floor((1e6 + i * .25) / D.Lap) % 1000 .. ""] = math.abs(x) > 13 end
local far = 0 for k = 1, 200 do local a, b1 = D.machine(k * .5) local c, d = D.machine(k * .5 + .5) local j = math.sqrt((a - c) ^ 2 + (b1 - d) ^ 2) far = math.max(far, j) end
check("honest", "the machine drives clear of every case and never leaps", out == 0 and far < 12, out .. " " .. far)
local function play(b, o)
	local s = { cases = 0, t0 = R.now, top = 0 } local dt = 1 / 20 local was = alarms got = {}
	local left = {} for i, c in ipairs(CASES) do left[i] = c end
	b.put(20, -20)
	local function level() return (workspace:GetAttribute("HumLevel") or 0) / 40 end
	local function over() return alarms > was or R.now - s.t0 > 150 end
	local function go(x, z, near)
		while not over() do
			local dx, dz = x - b.x, z - b.z local d = math.sqrt(dx * dx + dz * dz)
			if d < near then return end
			local mx, mz = D.machine(workspace:GetServerTimeNow())
			local cover = (mx - b.x) ^ 2 + (mz - b.z) ^ 2 < (D.Cover - 2) ^ 2
			local v = (o.run == "always" or o.run == "smart" and (cover or level() < .35)) and 25.6 or 16
			b.put(b.x + dx / d * math.min(d, v * dt), b.z + dz / d * math.min(d, v * dt)) R.run(dt) s.top = math.max(s.top, level())
		end
	end
	local function cut(c, dome)
		go(c[1] - (c[1] > 0 and 4 or -4), c[2] - (dome and 4 or 0), 2)
		while level() > (dome and .05 or o.wait or 2) and not over() do R.run(dt) end -- (stands still until it is calm)
		local open
		if over() or not H.cut(b.p, D.world(c[1], 3, c[2]), dome or false, function() open = true end, function() open = false end) then return end
		while open == nil and not over() do R.run(dt) s.top = math.max(s.top, level()) end
		if open then s.cases = s.cases + 1 if dome then s.dome = true end end
	end
	while #left > 0 and s.cases < (o.most or 99) and not over() do
		if o.dome and not s.dome and s.cases >= D.DomeAfter + (o.after or 0) then cut(DOME, true) end
		table.sort(left, function(p, q) return (p[1] - b.x) ^ 2 + (p[2] - b.z) ^ 2 < (q[1] - b.x) ^ 2 + (q[2] - b.z) ^ 2 end)
		cut(table.remove(left, 1))
	end
	go(24, -20, 2) go(24, -41, 1)
	s.time, s.loud = R.now - s.t0, alarms > was
	b.put(24, -60) R.run(2)
	return s
end
local b = person(1)
local S = C.Luxe.Showcase
local function many(words, o)
	local r = { cases = 0, time = 0, loud = 0, pay = 0 }
	for i = 1, 25 do R.run(7.3) local s = play(b, o) r.cases, r.time, r.loud = r.cases + s.cases, r.time + s.time, r.loud + (s.loud and 1 or 0)
		r.pay = r.pay + math.min(S.MaxLoot, (s.cases - (s.dome and 1 or 0)) * (S.CaseMin + S.CaseMax) / 2 + (s.dome and S.ShowpieceLoot or 0)) end
	for k in pairs(r) do r[k] = r[k] / 25 end
	info(string.format("%s: %.1f cases, bag about %s, %.0f s, alarm in %d%% of the rounds", words, r.cases, money(r.pay), r.time, r.loud * 100)) return r
end
local walk = many("walks, seven cases", { run = "never", most = 7, wait = .6 })
local smart = many("runs beside the machine, dome and seven", { run = "smart", most = 8, dome = true, wait = .35 })
local greedy = many("...and then everything", { run = "smart", dome = true, wait = .7 })
local mad = many("runs all the time", { run = "always", dome = true })
check("honest", "walking and stopping in time: no alarm", walk.loud < .1 and walk.cases == 7, walk.loud)
check("honest", "who uses the machine: dome and seven cases, rarely heard", smart.loud < .25, smart.loud)
check("honest", "nobody empties the hall quietly", greedy.loud > .7, greedy.loud)
check("honest", "running all the time: heard, with fewer cases", mad.loud > .9 and mad.cases < greedy.cases, string.format("%.1f", mad.cases))
check("honest", "a round: 35 (no dome) to 130 s", walk.time > 34 and smart.time > 55 and greedy.time < 130, string.format("%.0f %.0f", walk.time, smart.time))
-- cheats
b.put(0, 47) got = {} check("honest", "the dome is locked until four cases are open", H.cut(b.p, D.world(0, 3, 52), true, function() end, function() end) == false and got[b.p].locked == 1)
D.DomeAfter = 0
b.put(0, 47) got = {} local opened = 0
H.cut(b.p, D.world(0, 3, 52), true, function() opened = opened + 1 end, function() opened = opened - 100 end) R.run(1) b.put(0, 20) R.run(.4)
check("honest", "walks away from the dome: it shuts again, nothing taken", opened == -100)
opened = 0
for _, c in ipairs(CASES) do b.put(c[1], c[2]) if H.cut(b.p, D.world(c[1], 3, c[2]), false, function() opened = opened + 1 end, function() end) then R.run(.1) end end
R.run(3) check("cheat", "jumps from case to case", opened <= 1, opened)
b.put(24, -60) R.run(1)
check("cheat", "opens a case from the street", H.cut(b.p, D.world(0, 3, 52), true, function() end, function() end) == false)
local w, was = person(2), alarms
for i = 1, 200 do w.put(i % 2 == 0 and 30 or -30, 20) R.run(.15) end
check("cheat", "a passer-by runs up and down: it isn't his hum", alarms == was)
R.run(2) check("honest", "nobody robs it: no hum", workspace:GetAttribute("HumLevel") == nil)
finish()
