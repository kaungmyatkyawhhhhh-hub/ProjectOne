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
