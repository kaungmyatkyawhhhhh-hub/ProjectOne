-- 1: deliveries (server/Activities.lua jobStart / jobFinish): a car that teleports to the drop
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
loaded.Store = { earnMult = function(p) return p:GetAttribute("Cash2x") and 2 or 1 end }
local AD, Act, A = require("ActivityData"), require("Activities"), C.Activities
Act.init(ctx)
local p = newPlayer(7, "Driver")
local car = newCar("bugotti_chiron_supersport")
cars[p] = car
local function call(what, a) return remotes.ActivityCall.OnServerInvoke(p, what, a) end
local pick = 1
math.random = function(a, b) return math.min(pick, b or a) end
local function start(which, k)
	pick = k
	at(car, AD.dispatch[which].pos)
	local r = call("jobStart", which)
	return r, AD.dropPoints[r.dest], flat(AD.dropPoints[r.dest].pos, AD.dispatch[which].pos)
end

-- cheat: start, be there at once, ask, again
PD.get(p).Cash = 0
local n = 0
local stop = R.now + 60
while R.now < stop do
	local _, drop = start(1, n % 12 + 1)
	at(car, drop.pos)
	R.now = R.now + 0.2
	local r = call("jobFinish")
	if r.ok then n = n + 1 end
	R.now = R.now + 0.2
end
check("cheat", "a teleporting car is not paid", PD.get(p).Cash == 0, n .. " deliveries in a minute, " .. money(PD.get(p).Cash))

-- honest: a dream car, better than any in the game: the quickest 0-60 the game allows (1.6 s) held to the very top plus the
-- nitrous' whole pull, 350 mph (the fastest car, best parts, setup and nitrous), an empty dead straight road, a perfect stop
local pull, brake, top = C.mphToSps(60) / 1.6 + C.DrivingFeel.NitroAccel, 80, C.mphToSps(350)
local function dream(d)
	local v = math.min(top, math.sqrt(2 * d / (1 / pull + 1 / brake)))
	return v / pull + v / brake + math.max(0, d - v * v / 2 * (1 / pull + 1 / brake)) / v
end
local all, tight = true, 9
for which = 1, #AD.dispatch do
	for k = 1, 12 do
		local r, drop, d = start(which, k)
		local t = dream(d - 40 - 24) -- (from the ring's edge to the drop's edge)
		at(car, drop.pos)
		R.now = R.now + t
		PD.get(p).Cash = 0
		local f = call("jobFinish")
		local want = math.floor(d * A.JobPayPerStud + (r.limit - t) * A.JobTimeBonus)
		all = all and f.ok == true and f.cash == want and PD.get(p).Cash == want
		tight = math.min(tight, t / ((d - 80) / 500 + 3))
	end
end
check("honest", "a car faster than any in the game, on an empty straight road: paid in full, every drop", all, string.format("it takes at least %.0f%% more time than the limit", (tight - 1) * 100))

-- honest: a normal run (55 mph, the road 1.3 x the straight line), with 2x Cash and Double Pay
p:SetAttribute("Cash2x", true) p:SetAttribute("DoublePay", true)
all = true
for k = 1, 12 do
	local r, drop, d = start(1, k)
	local t = d * 1.3 / C.mphToSps(55) + 8
	at(car, drop.pos)
	R.now = R.now + t
	local f = call("jobFinish")
	all = all and f.ok and (t > r.limit + 1 and f.late == true or f.cash == math.floor((d * A.JobPayPerStud + math.max(0, r.limit - t) * A.JobTimeBonus) * 4))
end
check("honest", "a normal run with 2x Cash and Double Pay: the same pay", all)
p:SetAttribute("Cash2x", nil) p:SetAttribute("DoublePay", nil)

-- what is left: a cheater who waits out the limit at the drop, then jumps back
for which = 1, #AD.dispatch do
	PD.get(p).Cash = 0
	local from = R.now
	for k = 1, 48 do
		local r, drop, d = start(which, k % 12 + 1)
		at(car, drop.pos)
		R.now = R.now + (d - 80) / 500 + 3.05
		call("jobFinish")
	end
	info("left: teleporting and waiting out the limit, dispatch " .. which .. ": " .. money(PD.get(p).Cash / (R.now - from) * 3600) .. " an hour (no passes)")
end
finish()
