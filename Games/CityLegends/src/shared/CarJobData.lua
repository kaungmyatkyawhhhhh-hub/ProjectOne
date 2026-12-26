--[[
	CarJobData (26 Dec 2026, owner: "like Jailbreak but more realistic", the game was "kinda boring"): every number and
	place of the car jobs. A message names a car (its picture, its colour, half its plate); find it among the parked ones,
	open it with three taps at the right moment, drive it to the garage without a scratch. Used by server/CarJobs.lua,
	client/CarJobsClient.lua and tools/market/money_holes/t10_carjobs.lua. On / off: Config.CarJobs.On.
	How it plays and why: vault "City Legends/2026-12-26 Car jobs - the test.md".
]]

local v = Vector3.new

local D = {
	-- seconds
	First = 12, -- the first message, this long after you are free to take one
	Offer = 45, -- a message stays this long
	Again = 90, -- the next one when you let it pass...
	NotNow = 240, -- ...when you sent it away...
	Rest = 25, -- ...and after a job, done or not...
	Gap = 75, -- ...but never sooner than this after you took the last one
	Clock = 120, -- the whole job
	Wrong = 10, -- off the clock: tried to open the wrong car (each car once)
	Loud = 20, -- off the clock: the first miss (the alarm)
	Miss = 5, -- off the clock: every miss after it

	Reach = 4200, -- studs from the street: farther away there are no messages
	OpenAt = 13, -- studs from a parked car's middle to open it (on foot)
	Leash = 19, -- farther than this while you open it: you let go

	-- pay
	Quiet = 700, -- no alarm: a quarter of the whole pay, so that quiet or loud matters with no police player there too (owner, 26 Dec)
	Hit = 120, -- off for every hit...
	Floor = 0.4, -- ...down to this share of the pay
	Pass = 40, -- a close pass...
	PassMax = 8, -- ...this many count
	Xp = 80,
	Hour = 125000, -- this much an hour in full (45 good jobs, more than anyone drives), then a tenth
	HitGap = 2, -- s between two hits that count (rubbing along one car is one hit, not one a second)
	HitDrop = 170, -- studs/s lost a second: no brake does that (the server's own look at the car)

	-- (cars that have a studio photo: client/CarPhotos.lua)
	Kinds = {
		-- sweep = s from one end of the bar to the other, half = half the green part (of the bar's length), one per tap
		{ pay = 1900, sweep = { 1.25, 1.15, 1.05 }, half = { 0.13, 0.115, 0.1 }, cars = { "toyoka_ae86", "toyoka_chaser", "bnw_330i_g20", "dearb_focus_rs" } },
		{ pay = 2500, sweep = { 1.1, 1, 0.9 }, half = { 0.11, 0.095, 0.082 }, cars = { "nisun_350z", "toyoka_supra_mk4", "nisun_r34", "bnw_m4_f82" } },
	},
	Slack = 0.015, -- (of the bar's length: a phone's touch comes a little late)
	Paints = { -- (far apart, also at night)
		{ rgb = { 236, 236, 234 } },
		{ rgb = { 18, 18, 21 } },
		{ rgb = { 186, 22, 28 } },
		{ rgb = { 28, 74, 170 } },
		{ rgb = { 236, 178, 22 } },
	},

	Street = {
		name = "Yan Shin Street",
		way = v(35470, 36, 27523), -- where the arrow leads: the street's mouth (after it you look for yourself)
		mid = v(35900, 33, 27200),
		-- the places a job's cars stand (on the verge, nose the way the traffic goes): x, ground, z, heading. Between them
		-- stand plain parked cars: shared/YangonStreetLifeCars.lua
		spots = {
			{ 35479.5, 36.33, 27463.4, 139.4 },
			{ 35566.7, 36.84, 27454.0, -40.6 },
			-- (none at 35542, 27390: the Tea Shop's own E prompt is there)
			{ 35613.6, 36.84, 27399.3, -40.6 },
			{ 35599.3, 36.98, 27323.8, 139.4 },
			{ 35686.5, 37.41, 27314.3, -40.6 },
			{ 35672.3, 37.59, 27238.8, 139.4 },
			{ 35714.0, 37.57, 27190.3, 139.4 },
			{ 35752.4, 37.97, 27146.4, 134.7 },
			{ 36171.5, 37.22, 27079.4, -81.4 },
			{ 36170.4, 37.30, 27018.9, 98.6 },
		},
	},
	Garage = {
		-- the paved yard in front of the long house on Kabar Aye Pagoda Road's east side ("Golden Valley Villa")
		pos = v(34843, 50.2, 26034),
		R = 26, -- stop this close (the road's own lanes are farther: you have to pull in)
		Sps = 14, -- slower than this = stopped
		out = CFrame.new(34842, 50.2, 26034) * CFrame.Angles(0, math.rad(-3), 0), -- your own car waits here, facing the road
	},
}

-- where the marker is on the bar (0..1) at server time t: end to end and back, from the left
function D.mark(t: number, t0: number, sweep: number): number
	local k = math.max(0, t - t0) / sweep % 2
	return if k > 1 then 2 - k else k
end

function D.spot(i: number): CFrame
	local s = D.Street.spots[i]
	return CFrame.new(s[1], s[2], s[3]) * CFrame.Angles(0, math.rad(s[4]), 0)
end

-- a leg can't be driven quicker than this (no car does 500 studs/s; 3 s to get going and to stop)
function D.minLeg(from: Vector3): number
	local d = D.Garage.pos - from
	return (Vector3.new(d.X, 0, d.Z).Magnitude - 80) / 500 + 3
end

function D.pay(kind: number, loud: boolean, hits: number, passes: number): number
	local base = D.Kinds[kind].pay
	local bonus = (if loud then 0 else D.Quiet) + math.min(passes, D.PassMax) * D.Pass
	return math.max(math.floor(base * D.Floor), base + bonus - hits * D.Hit)
end

return D
