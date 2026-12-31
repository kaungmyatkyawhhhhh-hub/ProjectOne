-- 7: races (server/Activities.lua raceFinish): the checkpoints between the start and the finish
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
loaded.Store = { earnMult = function() return 1 end }
local AD, Act, A = require("ActivityData"), require("Activities"), C.Activities
Act.init(ctx)
local p = newPlayer(7, "Racer")
local car = newCar("kio_ev6")
cars[p] = car
local function call(what, a) return remotes.ActivityCall.OnServerInvoke(p, what, a) end
local why
warn = function(...) why = table.concat({ ... }, " ") end

-- the road: start -> every checkpoint; where a car is after `d` studs of it
local function road(race)
	local pts, len = { race.start }, 0
	for _, c in ipairs(race.checkpoints) do len = len + flat(pts[#pts], c) pts[#pts + 1] = c end
	return function(d)
		for i = 2, #pts do
			local l = flat(pts[i - 1], pts[i])
			if d <= l then return pts[i - 1] + (pts[i] - pts[i - 1]) * (d / l) end
			d = d - l
		end
		return pts[#pts]
	end, len
end
-- one honest run. speed(t) = studs/s; the server sees the car as it was `lag` s ago, and between the times in `gone`
-- ({ from, to, split }) not at all: then it catches up in `split` jumps
local function drive(race, lobby, speed, lag, gone)
	local place, len = road(race)
	local GO = 0
	if lobby then
		at(car, race.ring)
		local r = call("raceJoin", race.id)
		assert(r.ok, r.message)
		R.run(A.LobbySeconds + 0.3)
		GO = A.Hub.GridSeconds
	else
		at(car, race.start)
		assert(call("raceStart", race.id).ok)
	end
	local d, t, seenD = 0, -GO, nil
	local hist = {}
	while true do
		R.run(0.1)
		t = t + 0.1
		if t > 0 then d = d + speed(t) * 0.1 end
		hist[#hist + 1] = { t = t, d = d }
		local shown = t - lag
		local blind = false
		for _, g in ipairs(gone or {}) do
			if shown >= g[1] and shown < g[2] then blind = true end
			for k = 1, (g[3] or 1) - 1 do -- (it catches up bit by bit)
				if shown >= g[2] and shown < g[2] + k * 0.3 then shown = math.min(shown, g[1] + (g[2] - g[1]) * k / g[3]) break end
			end
		end
		if not blind then
			for i = #hist, 1, -1 do if hist[i].t <= shown + 1e-6 then seenD = hist[i] break end end
			if seenD then
				if lobby and seenD.t < -3 then at(car, race.ring, 0) else at(car, place(seenD.d), speed(math.max(seenD.t, 0.1))) end
			end
		end
		if d >= len - 20 then
			-- (the client asks when it is there; the call takes the same way as the positions, so it isn't ahead of them)
			if seenD and seenD.d >= len - 45 then break end
		end
		assert(t < 400)
	end
	local cash = PD.get(p).Cash
	why = nil
	local r = call("raceFinish", t - lag)
	return r, PD.get(p).Cash - cash, t
end
local function fail(r, race) return (r.message or "not counted") .. " " .. race.id .. " " .. tostring(why) end

-- honest: every race, alone and from the ring, slow and fast
local bad, n, pay = nil, 0, true
for _, race in ipairs(AD.races) do
	for _, lobby in ipairs({ false, true }) do
		for _, sps in ipairs({ 60, 110, 200, 320 }) do
			local r, cash, t = drive(race, lobby, function() return sps end, 0.15)
			n = n + 1
			if not r.ok then bad = bad or fail(r, race) end
			local medal = r.time and (r.time <= race.gold and "Gold" or r.time <= race.silver and "Silver" or r.time <= race.bronze and "Bronze" or "Finish")
			pay = pay and r.ok and r.medal == medal and cash == A.RaceRewards[medal]
		end
	end
end
check("honest", n .. " clean runs, 47 to 250 mph, alone and from the ring: all counted, the same pay", bad == nil and pay, bad)

-- honest: a bad connection. 1 to 9 s with no sign of the car, in one place or several, also at the start, then it jumps
-- there at once or bit by bit
local seed = 24
local function rnd(a, b) seed = (seed * 48271) % 2147483647 return a + (b - a) * seed / 2147483647 end
bad, n = nil, 0
for i = 1, 300 do
	local race = AD.races[i % #AD.races + 1]
	local v, w, f = rnd(70, 300), rnd(0, 0.5), rnd(0.1, 1)
	local gone = {}
	local at0 = i % 4 == 0 and -4 or rnd(0, 6)
	for _ = 1, math.floor(rnd(1, 4)) do
		local long = rnd(1, 9)
		gone[#gone + 1] = { at0, at0 + long, math.floor(rnd(1, 4)) }
		at0 = at0 + long + rnd(1.5, 8)
	end
	local r = drive(race, i % 2 == 0, function(t) return v * (1 + w * math.sin(t * f)) * 0.8 end, rnd(0.05, 0.6), gone)
	n = n + 1
	if not r.ok and r.message ~= "Too fast" then bad = bad or (fail(r, race) .. " run " .. i) end
end
check("honest", n .. " runs on a bad connection (gaps of 1 to 9 s): all counted", bad == nil, bad)
bad = nil
for _, race in ipairs(AD.races) do
	local r = drive(race, true, function() return 250 end, 0.2, { { 3, 14 } })
	if not r.ok then bad = bad or fail(r, race) end
end
check("honest", "196 mph with 11 s of nothing in the middle (2,750 studs): counted", bad == nil, bad)

-- cheats: not one checkpoint driven
local function cheat(words, wait1, wait2)
	local paid, cash = 0, PD.get(p).Cash
	for _, race in ipairs(AD.races) do
		at(car, race.start)
		assert(call("raceStart", race.id).ok)
		R.run(wait1)
		at(car, race.checkpoints[#race.checkpoints])
		R.run(wait2)
		if call("raceFinish", wait1 + wait2).ok then paid = paid + 1 end
	end
	check("cheat", words, paid == 0, paid .. " of 5 races paid, " .. money(PD.get(p).Cash - cash))
end
cheat("to the finish at once, then wait there", 0.5, 16)
cheat("wait at the start, then to the finish", 16, 0.5)
cheat("no wait between (the server never looked)", 16, 0)
-- what is left: in hops along the route
local paid, cash, from = 0, PD.get(p).Cash, R.now
for _, race in ipairs(AD.races) do
	at(car, race.start)
	call("raceStart", race.id)
	for _, k in ipairs({ 7, 14, #race.checkpoints }) do R.run(5.3) at(car, race.checkpoints[k]) end
	R.run(0.3)
	if call("raceFinish", 16.2).ok then paid = paid + 1 end
end
info("left: three hops along the route in 16 s: " .. paid .. " of 5 paid, " .. money((PD.get(p).Cash - cash) / (R.now - from) * 3600) .. " an hour through raceStart (no lobby)")
-- (31 Dec) a race is no way out for a robber: the ring sends him away, and who gets stars or a bag while he waits stays here
do
	local race = AD.races[1]
	local fx, go = {}, {}
	remotes.HouseFx = { FireClient = function(_, q, m) fx[q] = m.text end }
	remotes.RacePush.FireClient = function(_, q, m) if m.kind == "go" then go[q] = true end end
	local clean = newPlayer(801, "Clean")
	cars[clean] = newCar("kio_ev6")
	local function join(q) at(cars[q], race.ring) return remotes.ActivityCall.OnServerInvoke(q, "raceJoin", race.id) end
	p:SetAttribute("Loot", 5000)
	local r = join(p)
	check("cheat", "with the loot into a race: refused", not r.ok and r.message == "Not while you carry the loot", r.message)
	p:SetAttribute("Loot", nil) p:SetAttribute("Wanted", 2)
	r = join(p)
	check("cheat", "with stars into a race: refused", not r.ok and r.message == "Lose the police first", r.message)
	p:SetAttribute("Wanted", nil)
	assert(join(p).ok and join(clean).ok)
	p:SetAttribute("Loot", 5000)
	R.run(A.LobbySeconds + 0.5)
	check("cheat", "the bag comes while he waits in the ring: he stays, and is told", not go[p] and fx[p] == "Not while you carry the loot", fx[p])
	check("honest", "the other one races, and nobody tells him anything", go[clean] and fx[clean] == nil)
	p:SetAttribute("Loot", nil)
	remotes.ActivityCall.OnServerInvoke(clean, "raceFinish", 1)
	go = {}
	check("honest", "the police lost, the bag delivered: he may race again", join(p).ok)
	R.run(A.LobbySeconds + 0.5)
	check("honest", "and is taken to the start", go[p] == true)
	remotes.ActivityCall.OnServerInvoke(p, "raceFinish", 1)
	remotes.RacePush.FireClient = function() end
end
-- the pot (24 Dec): shared inside each car class
local function against(ids)
	local race = AD.races[1]
	local all = {}
	for i, id in ipairs(ids) do
		local q = i == 1 and p or newPlayer(900 + #players, "R" .. i)
		cars[q] = newCar(id)
		at(cars[q], race.ring)
		all[i] = q
		assert(remotes.ActivityCall.OnServerInvoke(q, "raceJoin", race.id).ok)
	end
	R.run(A.LobbySeconds + 0.3)
	R.run(A.Hub.GridSeconds)
	local place = road(race)
	local _, len = road(race)
	for d = 0, len, 60 do for _, q in ipairs(all) do at(cars[q], place(d), 200) end R.run(0.3) end
	local pots = {}
	for i, q in ipairs(all) do at(cars[q], race.checkpoints[#race.checkpoints], 50) R.run(0.3) local r = remotes.ActivityCall.OnServerInvoke(q, "raceFinish", 60) pots[i] = r.ok and r.pot or -1 end
	return pots
end
local per = A.PotPerRacer
local pots = against({ "toyoka_ae86", "toyoka_ae86" })
check("honest", "two of one class: the whole pot and half of it", pots[1] == 2 * per and pots[2] == per, pots[1] .. " " .. pots[2])
pots = against({ "nisun_gtr_nismo", "toyoka_ae86", "toyoka_ae86" })
check("cheat", "a faster class takes nothing from the slower ones", pots[1] == per and pots[2] == 2 * per and pots[3] == per, table.concat(pots, " "))
finish()
