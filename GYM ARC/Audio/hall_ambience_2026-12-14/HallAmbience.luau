-- Config.HallAmbience (14 Dec 2026, owner: Silver's Gym "sounds making the gym feel alive", "not the screaming sounds")
-- (14 Dec v2, owner: the clanks, dumbbells, barbell drops, cable stacks and treadmill "are from npcs and players that are
-- lifting and exercising") every gym sound comes from someone actually training: when a lifter's set ends (an NPC
-- regular or another player), their weight goes back down with the sound of that kind of machine; the spotter chatter
-- comes from NPC regulars standing by someone lifting or chatting together; the murmur bed swells with how many people
-- are in the hall. Nothing plays from an empty machine. Sounds: Config.Sounds Amb* (our own, vault
-- GYM ARC/Audio/hall_ambience_2026-12-14), all in the Ambience SoundGroup. Played by HallAmbienceClient.
local HallAmbience = {}

-- The hall (Starter + Pro = one room). Ambience runs while the camera is inside Area and stops outside.
HallAmbience.Area = { min = Vector3.new(-45, -10, -95), max = Vector3.new(160, 45, 2) }
HallAmbience.Folders = { "Gym.Machines", "ProGym.ProMachines", "ProGym.Machines" } -- under workspace

-- Murmur bed: two loops cover the room; volume = def volume x (Base + PerPerson x people in the hall), at most 1
HallAmbience.Beds = { Vector3.new(8, 9, -55), Vector3.new(112, 9, -50) }
HallAmbience.Crowd = { Base = 0.3, PerPerson = 0.07 }

-- Set end: a lifter with at least MinReps reps and no new rep for SetGap seconds (or who steps off) puts the weight down.
HallAmbience.SetGap = 2.6
HallAmbience.MinReps = 3
-- machine pose -> the sound of its weight going back (poses not listed make none: pull-up, dip, leg raise, crunch, run)
HallAmbience.SetEnd = {
	Deadlift = "AmbBarbellDrop", BarbellRow = "AmbBarbellDrop", -- bar set down on the rubber platform
	Squat = "AmbPlateClank", BenchPress = "AmbPlateClank", InclinePress = "AmbPlateClank", OverheadPress = "AmbPlateClank",
	HipThrust = "AmbPlateClank", Shrug = "AmbPlateClank", HackSquat = "AmbPlateClank", LegPress = "AmbPlateClank", -- racked, plates knock
	DB_Curl = "AmbDumbbellRack", -- dumbbells back in the rack
	TricepPushdown = "AmbCableStack", BicepCurl = "AmbCableStack", ReverseFly = "AmbCableStack", LateralRaise = "AmbCableStack",
	LegCurl = "AmbCableStack", CalfRaise = "AmbCableStack", Woodchop = "AmbCableStack", -- the pin stack settles
}

-- Spotter / floor chatter from an NPC regular who stands near someone lifting (Near studs) or near another regular
-- (Pair studs); calm, never shouted. Gap = seconds between lines (random).
HallAmbience.Chatter = { Gap = { 9, 20 }, Near = 14, Pair = 6 }

return HallAmbience
