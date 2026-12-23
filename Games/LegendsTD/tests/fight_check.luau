-- Fight check: run in Edit with execute_luau. Works on copies, changes nothing. Every line must say PASS.
local L = game.ReplicatedStorage.LTD:Clone()
local C, Rig, Hut = require(L.Config), require(L.Rig), require(L.Hut)
local Sim = require(game.ServerScriptService.LTDServer.Sim:Clone())
local hit = Sim._hit or function(_, e, n)
	e.hp -= n
end
local out = {}
local function check(name, ok, why)
	table.insert(out, `{if ok then "PASS" else "FAIL"}  {name}  ({why})`)
end
-- 1 to 6: both bosses stagger, hold still, drop fast, and lie there
for name, m in { Silbon = Rig, Yaga = Hut } do
	local rig = m.make(1)
	local e = { rig = rig, at = CFrame.new(), phase = 0 }
	local mark = rig.parts.House or rig.parts.Head -- what falls: the hut, not the witch leaning out of it
	local y, spots = {}, {}
	for i = 0, 160 do
		m.fall(e, i * 0.025)
		y[i] = mark.Position.Y
		spots[i] = {}
		for n, p in rig.parts do
			spots[i][n] = p.Position
		end
	end
	local high, low = y[0], y[160]
	local a, b
	for i = 0, 160 do
		if y[i] > high - 0.25 * (high - low) then a = i end
	end
	for i = 160, 0, -1 do
		if y[i] < high - 0.9 * (high - low) then b = i end
	end
	local drop, down = (b - a) * 0.025, b * 0.025
	check(name .. " drops fast", drop <= 0.35, `{drop} s, TDS 0.15 to 0.45`)
	check(name .. " takes his time", down >= 1.7 and down <= 2.6, `down at {down} s`)
	local way = 0
	for i = 1, math.min(a, 48) do
		way += (spots[i].Head - spots[i - 1].Head).Magnitude
	end
	check(name .. " staggers first", way > 4 and a > 40, `head travels {math.floor(way * 10) / 10} studs before the drop`)
	local best = math.huge -- the stillest 0.4 s in the second before the drop
	for i = math.max(0, a - 40), a - 16 do
		local far = 0
		for n in rig.parts do
			for j = i, i + 16 do
				far = math.max(far, (spots[j][n] - spots[i][n]).Magnitude)
			end
		end
		best = math.min(best, far)
	end
	check(name .. " holds still before the drop", best < 0.35, `moves {math.floor(best * 100) / 100} studs at most in 0.4 s`)
	rig.model:Destroy()
end
-- 7 to 9: the goose runs after its first hit, the big sack bursts
local function field(legend, kind, dist)
	C.use(legend)
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1 })
	s.wave, s.phase = 1, "Wave"
	s:_spawn(kind, dist)
	return s, s.enemies[1]
end
local function run(s, t)
	for _ = 1, t / 0.05 do
		s:step(0.05)
	end
end
do
	local s, e = field("Yaga", "Goose", 5)
	run(s, 0.5)
	local d0 = e.dist
	run(s, 0.5)
	local calm = e.dist - d0
	hit(s, e, 1)
	d0 = e.dist
	run(s, 0.5)
	local fast = e.dist - d0
	run(s, 2)
	hit(s, e, 1)
	d0 = e.dist
	run(s, 0.5)
	check("goose runs after its first hit, once", fast > calm * 1.5 and e.dist - d0 < calm * 1.1, `calm {calm}, after the hit {fast}, second hit {e.dist - d0}`)
	local s2, g = field("Yaga", "Goose", 5)
	run(s2, 0.1)
	hit(s2, g, 1, 0.35)
	d0 = g.dist
	run(s2, 0.5)
	check("a slowed goose does not run", g.dist - d0 < calm, `{g.dist - d0}`)
	local s3, b = field("Silbon", "Big", 20)
	run(s3, 0.1)
	b.hp = 0
	run(s3, 0.05)
	local n, near = 0, true
	for _, q in s3.enemies do
		n += if q.kind == "Sack" then 1 else 0
		near = near and math.abs(q.dist - b.dist) < 3
	end
	check("a beaten big sack bursts into two", n == 2 and near and s3.result == "", `{n} small ones, near {near}`)
	local s4 = field("Silbon", "Big", C.PathLength - 0.1)
	run(s4, 0.3)
	check("a big sack that got in does not burst", #s4.enemies == 0, `{#s4.enemies} left`)
end
-- 10: a countdown of three seconds, also for a player who takes long to place the first unit
do
	C.use("Silbon")
	local s = Sim.new(C, 1)
	s:join(1, { Llanero = 1 })
	run(s, 20)
	local ok = false
	for x = -20, 20, 2 do
		ok = ok or s:act(1, "Place", Vector3.new(x, 0, 0), "Llanero")
	end
	local seen, t = {}, 0
	local more = { 1.5, 2.5 } -- two more units during the count must not start it again
	while s.phase == "Count" and t < 10 do
		if more[1] and t >= more[1] then
			table.remove(more, 1)
			for x = -20, 20, 2 do
				if s:act(1, "Place", Vector3.new(x, 0, 0), "Llanero") then
					break
				end
			end
		end
		local n = if s.countdown then s:countdown() else 0
		if n > 0 and seen[#seen] ~= n then
			table.insert(seen, n)
		end
		s:step(0.05)
		t += 0.05
	end
	check("first wave counts 3, 2, 1 once, also with three units", ok and #more == 0 and table.concat(seen, " ") == "3 2 1" and t > 2.8 and t < 3.3, `saw "{table.concat(seen, " ")}", wave after {math.floor(t * 10) / 10} s`)
end
-- 11: the hint about the jumping hut comes back every fight
local src = game:GetService("StarterPlayer"):FindFirstChild("LTDClient", true) or game:FindFirstChild("LTDClient", true)
local text = src and src.Source or ""
check("jump hint is reset for every fight", (text:find("local told", 1, true) or 1e9) < (text:find("function on.boss(e)\n\ttold = false\n", 1, true) or 0), src and src:GetFullName() or "LTDClient not found")
-- 12: wherever he dies, he lands on the road (his body is long, the road bends)
do
	C.use("Silbon")
	local long, bad, n = Rig.High * C.Scale, 0, 0
	for d = 4, C.PathLength - 2, 0.5 do
		local p, dir = C.pointAt(d)
		local at = CFrame.new(p) * CFrame.Angles(0, math.atan2(-dir.X, -dir.Z), 0)
		local yaw = if Rig.aim then Rig.aim(C, at, d, long) else 0
		local back, worst = -(at * CFrame.Angles(0, yaw, 0)).LookVector, 0
		for i = 1, 8 do
			local near = math.huge
			for k = 0, C.PathLength, 0.4 do
				near = math.min(near, (C.pointAt(k) - p - back * long * i / 8).Magnitude)
			end
			worst = math.max(worst, near)
		end
		n += 1
		bad += if worst > 1.6 then 1 else 0
	end
	check("he lands on the road everywhere", bad == 0, `{bad} of {n} spots are off the road`)
end
L:Destroy() -- also keeps the copy alive until here
return table.concat(out, "\n")
