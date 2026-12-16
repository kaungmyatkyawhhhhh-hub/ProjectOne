-- TitleFly (16 Dec, owner: "for loading screen, we should do like silvers gym"; then, same day: "in silvers gym ... it is
-- in first person view and he walks in the gym ... the camera shakes like real life person view when it takes a step and
-- the head looks around too, it have good realism") the returning player's join sequence after loading: a FIRST-PERSON
-- WALK from the street, through the gym's front doors and down the GYM ARC runway (eye height, a dip on every step, a
-- little sway and roll, the head glancing at the free weights and the machines), then standing still in the hall (Hold)
-- while the chrome logo and "Play" show (LoadingScreen). Brand-new players skip all of it (their own intro plays).
-- Positions: { eye position, point looked at }, studs; the StarterGym's entrance is at x = 0, the hall runs to -Z.
local TitleFly = {}
TitleFly.Enabled = true
TitleFly.Seconds = 11
TitleFly.Keys = {
	{ Vector3.new(-1.5, 5.4, 56), Vector3.new(0, 5.0, 20) },  -- on the crosswalk outside
	{ Vector3.new(0, 5.4, 36), Vector3.new(0, 5.2, 0) },      -- the front doors ahead
	{ Vector3.new(0, 5.4, 18), Vector3.new(0, 5.4, -40) },    -- through the doors, onto the runway mat
	{ Vector3.new(0, 5.4, 0), Vector3.new(0, 5.0, -70) },     -- in the hall: where you stop (the hold; a touch down so the logo sits over the dark back wall, not the ceiling lights: blind review r3)
}
-- the head looking around: { time 0..1, yaw degrees (+ = left), pitch degrees (+ = up) }, smoothed between
TitleFly.Glances = {
	{ 0.00, 0, -7 }, { 0.22, 2, -5 }, { 0.44, 0, 0 }, { 0.64, 22, 1 }, { 0.75, 19, 0 }, { 0.87, -18, 1 }, { 0.96, -4, 0 }, { 1.00, 0, -2 }, -- (inside the doors: left at the free weights, right at the machines)
}
TitleFly.Step = { Stride = 2.7, Dip = 0.13, Sway = 0.07, Roll = 0.7, Pitch = 0.5 } -- studs per step, bob studs, roll / pitch degrees
TitleFly.Hold = { Breathe = 0.035, Drift = 1.6, Seconds = 30 } -- standing still: a slow breath (studs) and a little look drift (degrees)
TitleFly.StreamAt = { Vector3.new(0, 0, 50), Vector3.new(0, 0, 10), Vector3.new(0, 0, -40) } -- (asked for while loading)
TitleFly.HideNear = 75 -- other characters this near the runway are hidden on this screen while it plays
-- world pieces hidden on this screen while it plays (Workspace paths): the hanging GYM ARC halo sat right behind the chrome
-- logo in the hold and read "GYM ARC" twice (Edit check, 16 Dec)
TitleFly.HidePaths = { "Gym.ArcHalo", "Gym.StarterGym.Feature_Leaderboards" } -- (17 Dec: the leaderboard wall's top edge drew a stray grey line off "ARC" in the hold; two blind reviews flagged it)
return TitleFly
