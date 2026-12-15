-- Intensity (15 Dec 2026, mechanics review 2 P1 #2): how hard a set is, from the load against your working max (the server
-- decides by the real load: picking a level only loads the plates; manual plates land in a level by their weight).
--   LIGHT    load < LightBelow x working        EXP 65%  stamina 50%   (picker loads LightLoad x working)
--   WORKING  up to the working max              EXP 100% stamina 100%  (picker = the working max weight)
--   HEAVY    over the working max (ORANGE/RED)  EXP 140% stamina 145%  (picker loads HeavyLoad x working, capped by
--                                               what you can lift fresh)
--   PR       the rep that sets a new personal   EXP 160% stamina 200%  (picker loads the working max when it is above your
--            record (PR attempt)                                       best, and the next rep is the PR ATTEMPT moment)
-- EXP and stamina are of the WORKING weight's rep (MachineService pays the working tier x this, so a light set never also
-- loses the lighter tier's pay, and Gains.Zones.Bonus is no longer used: no double count). SetPay (money) reads Coins here.
-- Off (x1) in the tutorial, on cardio and on Strongman stations.
local Intensity = {}

Intensity.Order = { "Light", "Working", "Heavy", "PR" }
Intensity.Levels = {
	Light = { exp = 0.65, stamina = 0.5, coins = 0.5, word = "Light", line = "Easy reps" },
	Working = { exp = 1.0, stamina = 1.0, coins = 1.0, word = "Working", line = "Your best set" },
	Heavy = { exp = 1.4, stamina = 1.45, coins = 1.3, word = "Heavy", line = "Slow, big gains" },
	PR = { exp = 1.6, stamina = 2.0, coins = 1.3, word = "PR attempt", line = "Beat your best" },
}
Intensity.LightBelow = 0.8 -- under this share of the working max = LIGHT
Intensity.LightLoad = 0.65 -- the LIGHT pick loads this share of the working max
Intensity.HeavyLoad = 1.15 -- the HEAVY pick (= Gains.Zones.Orange: the top of the ORANGE zone)

-- (P1 #1) OPTIONAL ACTIVE REPS: a tap near each rep's lockout. The server judges it: the time from the rep's Lift reaching
-- the server to the RepTiming tap reaching it, against the lockout time the client declared with that Lift (both arrive
-- over the same connection, so only jitter is in the gap). GOOD = 115% EXP / 95% stamina, PERFECT = 135% / 90%; a miss or
-- no tap is a normal rep. PERFECT in a row adds StreakStep each, at most StreakCap. Auto Rep players may tap too (same rules).
Intensity.Timing = {
	Perfect = 0.09, Good = 0.2,     -- s either side of the lockout
	Lead = 0.45,                    -- s before the lockout the window starts to show (the client's track)
	Exp = { Good = 0.15, Perfect = 0.35 },
	Stamina = { Good = 0.05, Perfect = 0.10 }, -- share of the rep's cost given back
	StreakStep = 0.03, StreakCap = 0.15,
	MinLock = 0.25, MaxLock = 4,    -- the declared lockout is clamped to this
}

-- the level of a rep: ratio = load / working max weight; pr = this rep sets a new record
function Intensity.Of(ratio: number?, pr: boolean?): string
	if pr then return "PR" end
	local r = tonumber(ratio) or 1
	if r < Intensity.LightBelow - 1e-6 then return "Light" end
	if r > 1 + 1e-6 then return "Heavy" end
	return "Working"
end

function Intensity.Get(key: string?)
	return Intensity.Levels[key or "Working"] or Intensity.Levels.Working
end

-- (for SetPay: the coin factor of a rep at this load ratio)
function Intensity.Coins(ratio: number?, pr: boolean?): number
	return Intensity.Get(Intensity.Of(ratio, pr)).coins
end

return Intensity
