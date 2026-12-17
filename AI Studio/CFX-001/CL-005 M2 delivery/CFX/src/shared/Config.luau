--!nonstrict
-- Config: every tunable number of the crane-feel experiment (assignment §5).
-- Plain table: no Instances, loads in Lune. Units: studs and seconds.
-- Axes (v1.1 P1): +X = screen right, +Y = up, camera at +Z looking toward -Z.
-- Code never hard-codes a tunable value; tests may override fields (for
-- example the phase fields) on a copy made with Config.copy().

local Config = {
	-- Fixed simulation step (assignment §5 Trolley).
	Step = 1 / 60,
	MaxBacklog = 0.25, -- accumulator cap, used by the M3 wiring loop

	Container = { X = 6, Y = 4, Z = 5, Color = "#2E86DE" },

	Grid = {
		Columns = 5,
		Tiers = 4,
		ColumnSpacing = 6.5, -- ship-local column x = 0, 6.5, 13, 19.5, 26
		TierBaseY = 8, -- ship-local container-centre y of tier 1
		TierStep = 4, -- tier y = 8 + 4 (k - 1)
		ColumnWeights = { -2, -1, 0, 1, 2 },
		TargetingOffset = 3.25, -- col = floor((gx + 3.25) / 6.5) + 1
	},

	Hull = { X = 37, Y = 9, Z = 7, MinX = -5.5, MaxX = 31.5, MinY = -3, MaxY = 6 },
	Quay = { X = 16, Y = 9, Z = 12, MinX = -24, MaxX = -8, MinY = -3, MaxY = 6, PickupX = -14, PickupY = 8 },

	Gantry = { RailY = 41, RailMinX = -22, RailMaxX = 38, TrolleyPivotY = 40, TravelMinX = -14, TravelMaxX = 28 },
	Trolley = {
		StartX = -14,
		MaxSpeed = 12,
		Accel = 20,
		DecelMargin = 0.01, -- decelerate when remaining <= v^2/(2a) + 0.01
		SnapDistance = 0.05,
		SnapSpeed = 0.5,
	},

	Rope = { LLoaded = 11, LEmpty = 8.7 },

	Pendulum = { Gravity = 50, Damping = 1.4, MaxTheta = 0.6 },

	-- Hoist (used by the M2/M3 state machine, defined here so every number has one home).
	Hoist = { EaseSeconds = 0.2, DownSeconds = 0.6, UpSeconds = 0.4, UpCentreY = 29, DownCentreY = 8 },

	-- Ship tilt (assignment §5 Tilt / Balance / Ship pose).
	Ship = {
		Origin = { X = 0, Y = 0, Z = 0 },
		TiltPivot = { X = 13, Y = 3, Z = 0 },
		TiltDegPerM = 2.5,
		SpringPeriod = 0.5, -- natural period of the roll spring
		DampingRatio = 0.4,
		BobAmplitude = 0.15,
		BobHz = 0.25,
		BobPhase = 0, -- radians; tests may set
		WobbleDeg = 0.5,
		WobbleHz = 1,
		WobblePhase = 0, -- radians; tests may set
		WobbleMinM = 3, -- wobble while |M| is 3..4
		WobbleMaxM = 4,
		UnsafeM = 3,
		ToppleM = 5,
		ToppleDeg = 18, -- topple(): roll goes to -sign(M) * 18 deg ...
		ToppleSeconds = 0.6, -- ... linearly over 0.6 s, then holds
		RockDeg = 4, -- rockUnsafe(): 4 deg * sin(2 pi t / RockPeriod) ...
		RockPeriod = 0.75,
		RockSeconds = 1.5, -- ... for 1.5 s (two rocks), then 0
	},

	Drop = {
		Phase1Seconds = 0.15,
		FallAccel = 120, -- T = sqrt(2 * s0 / 120)
	},

	-- Ship-loop timings (assignment §7). Whole steps are used, so no float drift.
	Machine = {
		ShipInSeconds = 2.0, -- NEW_SHIP: the ship slides in (§5 "Sail / new ship")
		SettleSeconds = 0.15, -- SETTLE
		SailSeconds = 2.0, -- SAIL
		ToppleToPanelSeconds = 1.5, -- TOPPLE -> FAIL_PANEL ("Fail panel after 1.5 s")
		UnsafeToPanelSeconds = 1.5, -- UNSAFE: two horns + two rocks, then the panel
		TutorialShips = 1, -- the tutorial segment is one ship
	},

	-- Segments and clocks (assignment §8). Seconds. Free = free-choice segment.
	Session = {
		Segments = {
			[0] = { Name = "tutorial", N = 4, Limit = 120, Grace = 0 },
			[1] = { Name = "condition1", N = 8, Limit = 300, Grace = 60 },
			[2] = { Name = "condition2", N = 8, Limit = 300, Grace = 60 },
			[3] = { Name = "free", N = 8, Limit = 240, Grace = 60, Free = true },
		},
		TransitionSeconds = 20,
		QuestionnaireSeconds = 45,
		FinalSeconds = 30,
		HardMaxSeconds = 1320, -- 22:00 (AT39)
		Questions = 3, -- fun, crane easy, want more
		CodeMin = 1, -- tester code T01..T12
		CodeMax = 12,
	},

	-- Frame statistics (assignment §10, C4). The 8 histogram bins are frame-time
	-- bins in milliseconds: upper edges of bins 1..7; bin 8 is everything above.
	-- ASSUMPTION (CL-005): the P7 bin edges are not in the assignment; confirm with CL-004.
	Frames = {
		WarmupSeconds = 10, -- measured frames start 10 s after load
		LowFraction = 0.01, -- 1%-low
		BinEdgesMs = { 16.7, 25, 33.4, 50, 66.7, 100, 200 },
	},

	-- Owner-approved free Roblox sound IDs go here; empty until the owner fills it in.
	Sounds = {},
}

-- Deep copy, so a test can change a copy without touching the shared table.
function Config.copy(source)
	source = source or Config
	local out = {}
	for k, v in source do
		if type(v) == "table" then
			out[k] = Config.copy(v)
		elseif type(v) ~= "function" then
			out[k] = v
		end
	end
	return out
end

return Config
