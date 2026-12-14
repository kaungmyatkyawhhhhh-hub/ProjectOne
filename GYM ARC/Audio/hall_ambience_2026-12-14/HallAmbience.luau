-- Config.HallAmbience (14 Dec 2026, owner: Silver's Gym "sounds making the gym feel alive", "not the screaming sounds")
-- The main hall's ambience: a murmur bed + random one-shots placed at real machines (found by name, so it follows any
-- layout change). Sounds are Config.Sounds Amb* (our own: synth foley + Kokoro voices, vault GYM ARC/Audio/hall_ambience_2026-12-14),
-- all in the Ambience SoundGroup (Audio GROUP_VOLUME, follows the effects slider). Played by HallAmbienceClient.
local HallAmbience = {}

-- The hall (Starter + Pro = one room). Ambience runs while the camera is inside Area (padded) and stops outside.
HallAmbience.Area = { min = Vector3.new(-45, -10, -95), max = Vector3.new(160, 45, 2) }
HallAmbience.Folders = { "Gym.Machines", "ProGym.ProMachines", "ProGym.Machines" } -- under workspace

-- Two murmur loops cover the room (each its own random start, so they never phase)
HallAmbience.Beds = { Vector3.new(8, 9, -55), Vector3.new(112, 9, -50) }

-- Cardio: one quiet treadmill belt that someone else is running on (the treadmills' own loop is louder when used)
HallAmbience.Treadmill = Vector3.new(75.5, 2, -13)

-- One-shots. match = machine-name patterns (lowercase) to pick a spot from; gap = seconds between plays (random);
-- the spot is skipped when any player stands within Clear studs (no phantom sounds on your own machine)
HallAmbience.Clear = 9
HallAmbience.Kinds = {
	{ sound = "AmbPlateClank", gap = { 2.5, 6 }, match = { "squatrack", "deadlift", "barbellrow", "overheadpress", "flatbench", "inclinebench", "hipthrust" } },
	{ sound = "AmbDumbbellRack", gap = { 3, 8 }, match = { "dumbbell" } },
	{ sound = "AmbBarbellDrop", gap = { 9, 20 }, match = { "deadlift", "squatrack", "barbellrow" } },
	{ sound = "AmbCableStack", gap = { 4, 9 }, match = { "tricep", "woodchop", "lateralraise", "reversefly", "bicepcurl", "legcurl", "legpress", "hacksquat", "shrugs", "calfraise", "pullup" } },
	-- spotter / floor chatter: calm, never shouted
	{ sound = "AmbChatter", gap = { 9, 20 }, match = { "" } },
}

return HallAmbience
