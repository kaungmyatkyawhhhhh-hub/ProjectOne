--[[
	LivingNight (26 Dec 2026), item "nightsound" of LivingMap: the background sound belongs to the place. It replaces the
	one wind sound that was the same everywhere (Audio.init).
	  * two city loops of different length (46 s and 65.5 s): the pair only repeats after about 100 minutes; louder between
	    houses, soft where there are none
	  * crickets near trees after dark. (28 Dec) They hear you: walk up or make a bang and they stop at once; stand still
	    for some seconds and they begin again
	  * a gust in the nearest tree while the wind blows; now and then one far sound from the side you are not looking at
	Softer late at night, in a fast car, in rain; in a holy circle only the soft loops. Weak phones: one city loop and the
	crickets, no far sounds.
]]

local Night = { id = "nightsound", ready = false }

-- real recordings (Pro Sound Effects), by id
local CITY_A, CRICKETS, CITY_B = 9112757705, 9112762653, 9112757815
-- (from the files' measured loudness: the city about -44 dB downtown, the crickets -50; music is about -27)
local CITY_LOW, CITY_FULL = 0.05, 0.22 -- volume with no houses near, and downtown
local CRICKET = 0.14
local HUSH, HUSH_LEFT, HUSH_DOWN = 5, 0.06, 0.45 -- s of quiet before they begin again; what is left; how fast they stop (volume a second)
local FRONTS, TREES = 40, 8 -- so many house fronts / trees near you = full
local FAST, FAST_K, RAIN_K, LATE_K = 40, 0.4, 0.5, 0.6 -- studs/s; what is left of it
local FAR_MIN, FAR_MAX = 20, 60 -- s between two far sounds
local FROM, TO = 60, 140 -- studs away

local cityA: any, cityB: any, crickets: any
local wind: any -- (Audio's one wind sound: silent while this is on, back when it is off)
local wait, farAt, heardGust = 0, 0, 0
local quietTill, hushes = 0, 0
local rng = Random.new()

function Night.start(L: any): boolean
	wind = game:GetService("SoundService"):FindFirstChild("Ambience")
	cityA = L.loop(CITY_A, "CityHum")
	crickets = L.loop(CRICKETS, "Crickets")
	crickets.down = HUSH_DOWN
	cityB = L.loop(CITY_B, "CityHum2") -- (the last one is the one a weak phone does without)
	farAt = L.now + rng:NextNumber(FAR_MIN, FAR_MAX)
	return true
end

-- 18:30 to 05:30, half an hour in and out
local function dark(hour: number): number
	local h = (hour + 12) % 24 -- (midnight in the middle)
	return math.clamp(math.min(h - 6.25, 17.75 - h) * 2, 0, 1)
end

function Night.step(L: any, dt: number)
	wait -= dt
	if wait > 0 then
		return
	end
	wait = 0.5
	if wind and wind.IsPlaying then
		wind:Pause()
	end
	local fast = L.driving and L.speed > FAST
	local k = (if fast then FAST_K else 1) * (1 - (1 - RAIN_K) * L.rain)
	local late = if L.hour >= 23 or L.hour < 5 then LATE_K else 1
	local city = (CITY_LOW + (CITY_FULL - CITY_LOW) * math.min(L.panels / FRONTS, 1)) * k * late * (if L.holy then 0.5 else 1)
	cityA.goal, cityB.goal = city, city * 0.8
	if L.running or L.now - L.loudAt < 0.6 then
		hushes += if L.now > quietTill and crickets.volume > 0.02 then 1 else 0
		quietTill = L.now + HUSH
	end
	crickets.goal = CRICKET * dark(L.hour) * math.min(#L.trees / TREES, 1) * k * (if L.now < quietTill then HUSH_LEFT else 1)

	if fast or L.low then
		return
	end
	-- (one gust, one tree)
	local tree = L.trees[1]
	if L.gust > 0.35 and heardGust ~= L.gustNo and tree and tree.d < 70 then
		heardGust = L.gustNo
		L.shot("Gust", tree.foot + Vector3.new(0, 14, 0), 0.5 + 0.5 * L.gust)
	end
	if L.now > farAt then
		farAt = L.now + rng:NextNumber(FAR_MIN, FAR_MAX)
		local turn = rng:NextNumber(1.7, 2.6) * (if rng:NextNumber() < 0.5 then 1 else -1) -- (100 to 150 degrees off)
		local way = CFrame.Angles(0, turn, 0) * L.look
		local dusk = L.hour > 16.5 and L.hour < 19
		L.shot(if dusk then "Caw" else "Gust", L.eye + way * rng:NextNumber(FROM, TO) + Vector3.new(0, 12, 0), 0.7)
	end
end

function Night.reset(_L: any)
	cityA.goal, cityB.goal, crickets.goal = 0, 0, 0
	if wind and wind.IsPaused then
		wind:Resume()
	end
	wait = 0
end

function Night.stats(): any
	return { city = string.format("%.3f", cityA.volume), crickets = string.format("%.3f", crickets.volume), hushes = hushes }
end

return Night
