-- 4: drift (server/Challenges.lua onDrift): the score comes from the client
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
local K = C.Challenges
R.services.DataStoreService = { GetOrderedDataStore = function() return { SetAsync = function() end } end }
local Ch = require("Challenges")
pcall(Ch.init, ctx) -- (the board's loop at the end isn't needed)
local id = 0
local function driver() id = id + 1 local p = newPlayer(id, "P" .. id) cars[p] = newCar("kio_ev6") at(cars[p], Vector3.new(0, 0, 0), 70) R.now = R.now + 200 return p end
local function bank(p, score, seconds) remotes.ChallengeReport.OnServerEvent:Fire(p, "drift", score, seconds) end

local function cheat(p, seconds)
	local stop = R.now + seconds
	while R.now < stop do
		R.now = R.now + 5
		bank(p, 1e9, 1e9)
	end
	return PD.get(p).Cash
end
local p = driver()
local got = cheat(p, 3600)
check("cheat", "the highest score the server takes, all hour: under $70,000", got < 70000, money(got))
p = driver()
cheat(p, 1800)
local car = cars[p]
p = rejoin(p)
cars[p] = car
got = cheat(p, 1795)
check("cheat", "leaving and coming back doesn't start the hour again", got < 70000, money(got))

-- honest: the client's own scoring (client/ChallengesClient.lua): a run of `seconds` at this speed and angle
local function run(mph, angle, seconds)
	local points, mult, t = 0, 1, 0
	for _ = 1, seconds * 10 do
		t = t + 0.1
		if t >= K.DriftMultEvery then t = 0 mult = math.min(mult + K.DriftMultStep, K.DriftMultMax) end
		points = points + 0.1 * mph * (math.min(angle, 60) / 30) * mult
	end
	return math.floor(points)
end
local function hour(mph, angle, seconds, pause)
	local d = driver()
	local score, want, stop = run(mph, angle, seconds), 0, R.now + 3600
	while R.now + seconds + pause < stop do
		R.now = R.now + seconds + pause
		bank(d, score, seconds)
		want = want + math.min(math.floor(math.min(score, 120 * K.DriftMaxPerSecond) * K.DriftCashPerPoint), K.DriftCashMax)
	end
	return PD.get(d).Cash, want
end
local cash, want = hour(50, 35, 12, 10)
check("honest", "a good drifter, 12 s drifts with 10 s between: every dollar", cash == want, money(cash) .. " an hour")
cash, want = hour(60, 45, 240, 1.4)
check("honest", "perfect circles at 60 mph, x5, a whole hour without one mistake: every dollar", cash == want, money(cash) .. " an hour")
finish()
