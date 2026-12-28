-- 10: car jobs (server/CarJobs.lua): a car that jumps to the garage, taps from another time, two jobs at once, farming it;
-- and the honest ones: a quiet, a loud and a battered job, every way a job can end, and what a good player makes a minute
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
C.CarJobs = { On = true }
loaded.Store = { earnMult = function(p) return p:GetAttribute("Cash2x") and 2 or 1 end }
local busy = {}
loaded.Activities = { isBusy = function(p) return busy[p] == true end }
loaded.Customs = { setOn = function() end }
local D = require("CarJobData")
if #D.Street.spots < 6 then -- (a stand-in street)
	for i = 1, 10 do D.Street.spots[i] = { D.Street.mid.X + i * 40, D.Street.mid.Y, D.Street.mid.Z, 0 } end
end
D.spot = function(i) local x = D.Street.spots[i] return { Position = Vector3.new(x[1], x[2], x[3]) } end -- (the stand-in's CFrame doesn't turn)
D.Garage.out = { Position = D.Garage.pos }
workspace.p.GetServerTimeNow = function() return 1e9 + R.now end
os.clock = function() return R.now end
local wanted, called = {}, 0
local Police = {
	onBusted = {},
	getWanted = function(p) return wanted[p] or 0 end,
	setWanted = function(p, n) wanted[p] = n p:SetAttribute("Wanted", n) end,
	mayRob = function() return true end,
	robbed = function() called = called + 1 end,
}
local got = {}
remotes.CarJobPush = { FireClient = function(_, p, m) got[p] = got[p] or {} got[p][m.kind] = m got[p].last = m end, OnServerEvent = R.signal() }
ctx.spawnCar = function(p, id, o)
	local car = newCar(id)
	car.at.Stolen = o.stolen
	at(car, o.at.Position)
	cars[p] = car
	p.p.Character = false
end
local J = require("CarJobs")
J.init(ctx, Police)
local function call(p, what, a) return remotes.CarJobCall.OnServerInvoke(p, what, a) end

local function person(id)
	local p = newPlayer(id, "P" .. id)
	cars[p] = newCar("kio_ev6")
	at(cars[p], D.Street.mid)
	PD.get(p).Owned.kio_ev6 = true
	return p
end
local function walk(p, pos) -- on foot, here
	local root = { Position = pos }
	p.p.Character = { FindFirstChildOfClass = function() return { Health = 100 } end, FindFirstChild = function() return root end }
end
local function waitOffer(p)
	got[p] = {}
	local stop = R.now + 400
	while not got[p].offer and R.now < stop do R.run(0.5) end
	return got[p].offer
end
-- takes the message's car `i` and finds it: the one with its paint and the first half of its plate
local function toCar(p, i)
	assert(waitOffer(p), "no message")
	assert(call(p, "take", i) == true, "not taken")
	local want = got[p].job.car
	for k, c in ipairs(got[p].cars.cars) do
		if c.id == want.id and c.paint == want.paint and c.plate:sub(1, 5) == want.half then
			walk(p, D.spot(c.spot).Position + Vector3.new(4, 3, 0))
			return k, c
		end
	end
	error("the car of the message is not on the street")
end
-- the moment the marker is on the middle of the green (or far off it)
local function tapAt(p, bad)
	local l = got[p].job.lock
	local t = l.t0 + l.zone * l.sweep
	if bad then t = l.t0 + 0.02 end
	R.run(math.max(0, t - (1e9 + R.now)) + 0.05)
	return call(p, "tap", t)
end
local function open(p, i, misses)
	local k = toCar(p, i)
	assert(call(p, "open", k) == true, "not opened")
	for _ = 1, misses or 0 do assert(tapAt(p, true) == "miss", "should miss") end
	for _ = 1, 3 do assert(tapAt(p) == "good", "should be good") end
	R.run(0.3)
	assert(got[p].job.phase == "drive", "not driving")
end
local function toGarage(p) at(cars[p], D.Garage.pos) R.run(1.2) end

-- honest: quiet, paid in full, the own car comes back
local p = person(1)
open(p, 1)
R.run(40)
toGarage(p)
check("honest", "a quiet job: the full pay", PD.get(p).Cash == D.Kinds[1].pay + D.Quiet, money(PD.get(p).Cash))
check("honest", "the own car is back at the garage", cars[p]:GetAttribute("CarId") == "kio_ev6" and not cars[p]:GetAttribute("Stolen"))
check("honest", "nobody called the police", called == 0 and (wanted[p] or 0) == 0)

-- honest: loud, 3 hits, 4 passes, with 2x Cash
p = person(2)
p:SetAttribute("Cash2x", true)
open(p, 2, 1)
check("honest", "a miss: one star, police players told once", called == 1 and wanted[p] == 1)
for _ = 1, 3 do J.hit(p) J.hit(p) R.run(D.HitGap + 0.2) end
for _ = 1, 4 do J.pass(p) end
R.run(30)
toGarage(p)
check("honest", "loud, 3 hits (they cost nothing: owner, 28 Dec), 4 close passes, 2x Cash", PD.get(p).Cash == 2 * (D.Kinds[2].pay + 4 * D.Pass), money(PD.get(p).Cash))
wanted[p] = 0 p:SetAttribute("Wanted", 0)

-- honest: crashes take nothing off the pay (owner, 28 Dec: "remove losing money when crashing")
p = person(3)
open(p, 1)
for _ = 1, 30 do J.hit(p) R.run(D.HitGap + 0.2) end
toGarage(p)
check("honest", "30 hits: the full pay", PD.get(p).Cash == D.Kinds[1].pay + D.Quiet, money(PD.get(p).Cash))

-- every way it can end: no pay, and the next message comes
local function ends(words, id, fn, why)
	local q = person(id)
	open(q, 1)
	got[q].over = nil
	fn(q)
	R.run(1)
	local over = got[q].over
	check("honest", words, over ~= nil and over.why == why and PD.get(q).Cash == 0 and not J.busy(q), over and over.why)
	q:SetAttribute("Lockup", nil) busy[q] = nil q:SetAttribute("Wanted", 0)
	cars[q] = newCar("kio_ev6") at(cars[q], D.Street.mid)
	return waitOffer(q) ~= nil
end
local again = ends("the clock runs out on the drive", 11, function() R.run(D.Clock + 5) end, "late")
again = ends("another car instead of the job's", 12, function(q) cars[q] = newCar("kio_ev6") end, "lost") and again
again = ends("the car is gone", 13, function(q) cars[q] = nil end, "lost") and again
again = ends("caught by the police", 14, function(q) q:SetAttribute("Lockup", 1) for _, f in ipairs(Police.onBusted) do f(q) end end, "lost") and again
again = ends("a race starts", 15, function(q) busy[q] = true end, "lost") and again
check("honest", "after each of them a new message comes", again)
p = person(16)
local k = toCar(p, 1)
got[p].over = nil
R.run(D.Clock + 2)
check("honest", "the clock runs out while you look for it", got[p].over and got[p].over.why == "late")
p = person(17)
k = toCar(p, 1)
call(p, "open", k)
walk(p, D.Street.mid + Vector3.new(0, 0, 500))
R.run(0.6)
check("honest", "walks away from the lock: still on the job, the lock is closed", got[p].job.phase == "find" and J.busy(p))
p.p.Character = { FindFirstChildOfClass = function() return { Health = 0 } end, FindFirstChild = function() end }
R.run(1)
check("honest", "dies on foot: the job goes on", J.busy(p))

-- the wrong car costs time once, not twice
p = person(18)
k = toCar(p, 1)
local e = got[p].job.ends
local wrong = k % 6 + 1
walk(p, D.spot(got[p].cars.cars[wrong].spot).Position)
call(p, "open", wrong) call(p, "open", wrong)
check("honest", "the wrong car: off the clock once", math.abs(e - got[p].job.ends - D.Wrong) < 0.01)

-- a dealer's test car left on the street isn't yours: the chosen own car comes back
p = person(19)
PD.get(p).Selected = "kio_ev6"
cars[p] = newCar("bugotti_chiron")
at(cars[p], D.Street.mid)
open(p, 1)
R.run(40)
toGarage(p)
check("honest", "came in a test car: the own car is back all the same", cars[p]:GetAttribute("CarId") == "kio_ev6")

-- cheats
p = person(21)
k = toCar(p, 1)
walk(p, D.Street.mid + Vector3.new(900, 0, 0))
check("cheat", "opens it from far away", call(p, "open", k) == false)
walk(p, D.spot(got[p].cars.cars[k].spot).Position)
call(p, "open", k)
local l = got[p].job.lock
local aim = l.t0 + l.zone * l.sweep
check("cheat", "a tap from the future, from before the start, no number", not call(p, "tap", aim + 5) and not call(p, "tap", l.t0 - 1) and not call(p, "tap", 0 / 0) and not call(p, "tap", "x"))
check("cheat", "takes another job while on one", call(p, "take", 2) == false)
for _ = 1, 3 do tapAt(p) end
R.run(0.3)
for _ = 1, 200 do J.pass(p) end
local from = R.now
at(cars[p], D.Garage.pos)
R.run(1)
check("cheat", "jumps to the garage: not paid", PD.get(p).Cash == 0)
R.run(30)
check("cheat", "200 close passes count as " .. D.PassMax, PD.get(p).Cash == D.Kinds[1].pay + D.Quiet + D.PassMax * D.Pass, money(PD.get(p).Cash))

-- farming with a jumping car and perfect taps, two hours
p = person(22)
local t0, n = R.now, 0
while R.now < t0 + 7200 do
	open(p, 2)
	for _ = 1, 8 do J.pass(p) end
	at(cars[p], D.Garage.pos)
	local stop = R.now + 60
	while J.busy(p) and R.now < stop do R.run(0.25) end
	R.run(1)
	at(cars[p], D.Street.mid)
	n = n + 1
end
local hour = PD.get(p).Cash / 2
check("cheat", "a jumping car for two hours: not more than the best honest player makes (about $151,000 an hour, cut-ups too)", hour < 140000, n .. " jobs, " .. money(hour) .. " an hour")

-- a good honest player: 80 mph on average, the garage and back, 8 s to find it, one job in three loud, one hit, three passes
p = person(23)
local v = C.mphToSps(80)
t0, n = R.now, 0
while R.now < t0 + 3600 do
	local kind = n % 2 + 1
	waitOffer(p)
	local loud = n % 3 == 0
	assert(call(p, "take", kind))
	R.run(2300 / v + 8)
	local want = got[p].job.car
	for i, c in ipairs(got[p].cars.cars) do
		if c.id == want.id and c.paint == want.paint and c.plate:sub(1, 5) == want.half then
			walk(p, D.spot(c.spot).Position)
			call(p, "open", i)
		end
	end
	if loud then tapAt(p, true) end
	for _ = 1, 3 do tapAt(p) end
	R.run(0.3)
	J.hit(p) for _ = 1, 3 do J.pass(p) end
	R.run(2300 / v)
	at(cars[p], D.Garage.pos)
	R.run(2)
	wanted[p] = 0 p:SetAttribute("Wanted", 0)
	n = n + 1
end
local minute = PD.get(p).Cash / ((R.now - t0) / 60)
info(string.format("a good player: %d jobs an hour, %s a minute (a delivery makes about $1,370, the bank $1,800 to $2,750)", n, money(minute)))
check("honest", "as much a minute as the other jobs", minute > 1300 and minute < 2750)
finish()
