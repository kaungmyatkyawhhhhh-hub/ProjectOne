--[[
	SoundBank (26 Dec 2026): the recordings behind each event, data only; client/SoundPlay plays them. Real recordings, by id.
	An event that is not here plays exactly as before. Never in here: a car's own sounds (Engine*, Exhaust*, Shared*,
	EngineStart), the owner picked those by hand.

	Events.<name> = {
		level = "Key" (big moment: music and Bed step back) | "Feedback" (presses, hits) | "Bed" (lies under everything),
		layers = { layer, ... }: all at the same moment, the most important first (far away only the first two play);
			a layer = { take, ... }, one of them at random: { id = 123, volume = 1, speed = 1, from = 0, to = 1.5 }
			(from / to in seconds of the recording; only id is needed),
		max = 3 plays of it at once, gap = 0 s between two plays, ear = 200 studs, near = 10 studs (full volume),
		gain = 1: on top of the volume the game asks for (how hard the hit is), to make old and new equally loud,
		roles = what each layer is (a gun, the owner's 7 layers: snap, body, thump for the shot; impact, texture, spray, signature for the hit);
			only tools/sound/test_layers.py reads it,
		roles = what each layer is (a gun, the owner's 7 layers: snap, body, thump for the shot; impact, texture, spray, signature for the hit);
			only tools/sound/test_layers.py reads it,
		tune = true: keeps the pitch the game asks for (a horn, a melody, RobTick: the vault wheel tells by its pitch); a number: only that share of the change (RobNote climbs),
		on = false: today's sound plays,
	}
	Heard volume = the take's x gain x what the game asks for.
	Names the game asks for: every key of Config.Sounds that goes through Audio.play, and CrashLight / CrashMedium /
	CrashHeavy, Scrape, KnockPole, KnockTree, Step, Bump, Tumble, HornCar, HornBus. Loops stay in Config.Sounds.
]]

local SoundBank = {}

SoundBank.On = true -- false: every event as before

-- from build/swarm27/cast_guns.json (Pro Sound Effects). All off until somebody has heard them and they won the blind test
SoundBank.Events = {
	-- <<bank: written by tools/sound/make_bank.py from bank_events.json, change it there
	RobStart = { on = true, level = "Key", layers = {
		{ -- zip
			{ id = 9113260699, volume = 0.582, speed = 1, from = 0.038, to = 0.756 }, -- Bag Zipper From Nylon Bag Backpack Luggage 1
			{ id = 9113260462, volume = 0.708, speed = 1, from = 0.18, to = 1.192 }, -- Bag Zipper From Cloth School Bag 10
		},
	} },
	RobNote = { on = true, level = "Feedback", max = 4, tune = 0.2, layers = {
		{ -- note
			{ id = 9113948676, volume = 1.288, speed = 1.1, from = 0.156, to = 0.484 }, -- Counting Money 2
			{ id = 9126143504, volume = 5.559, speed = 1.15, from = 0.246, to = 0.598 }, -- Typing Paper Flutter Single Sheet Passing By
		},
	} },
	RobNoteOut = { on = true, level = "Feedback", layers = {
		{ -- flutter
			{ id = 9126143504, volume = 2.483, speed = 1.2, from = 0.246, to = 0.598 }, -- Typing Paper Flutter Single Sheet Passing By
		},
	} },
	RobRed = { on = true, level = "Feedback", layers = {
		{ -- splat
			{ id = 9120590829, volume = 6.683, speed = 0.85, from = 0, to = 0.352 }, -- Water Splatter Short Splat On Hard Surface 4
			{ id = 9120590838, volume = 8.222, speed = 0.85, from = 0, to = 0.338 }, -- Water Splatter Short Splat On Hard Surface 2
			{ id = 9120589933, volume = 4.416, speed = 0.85, from = 0.02, to = 0.282 }, -- Water Splash Splashes Splats Light 5
		},
	} },
	RobTick = { on = true, level = "Feedback", max = 4, tune = true, layers = {
		{ -- dial
			{ id = 9114071134, volume = 2.344, speed = 1, from = 0.15, to = 0.233 }, -- Dial Switch Twisting Sharp Ticking 79
			{ id = 9114069409, volume = 1.603, speed = 1, from = 0.144, to = 0.227 }, -- Dial Switch Twisting Sharp Ticking 48
			{ id = 9114064432, volume = 2.884, speed = 1, from = 0.22, to = 0.303 }, -- Dial Switch Twisting Sharp Ticking 3
		},
	} },
	RobSlip = { on = true, level = "Feedback", layers = {
		{ -- ratchet
			{ id = 9118046636, volume = 1.047, speed = 1.1, from = 0.016, to = 0.42 }, -- Ratchet Wrench Gear Winding 5
			{ id = 9116785204, volume = 1.778, speed = 1.1, from = 0.098, to = 0.304 }, -- Metal Ratchet Small Ratchet Clicks 13
			{ id = 9114065602, volume = 2.483, speed = 1.1, from = 0.342, to = 0.676 }, -- Dial Switch Twisting Sharp Ticking 107
		},
	} },
	RobBolt = { on = true, level = "Feedback", layers = {
		{ -- deadbolt
			{ id = 9114144270, volume = 2.163, speed = 0.82, from = 0.718, to = 1.044 }, -- Door Lock Turn Deadbolt 11
			{ id = 9116728376, volume = 2.6, speed = 0.82, from = 0.002, to = 0.538 }, -- Metal Latches 2
			{ id = 9114144264, volume = 3.548, speed = 0.82, from = 0.482, to = 1.056 }, -- Door Lock Turn Deadbolt 10
		},
	} },
	RobCash = { on = true, level = "Feedback", max = 4, layers = {
		{ -- bundle
			{ id = 9113246043, volume = 1.679, speed = 1.05, from = 0, to = 0.458 }, -- Bag Drop Wood Floor 7
			{ id = 9113819490, volume = 1.778, speed = 1.05, from = 0.074, to = 0.176 }, -- Cloth Flap 6
		},
	} },
	RobSeen = { on = true, level = "Key", layers = {
		{ -- breaker
			{ id = 9119717286, volume = 4.365, speed = 1, from = 0.002, to = 0.2 }, -- Switch Circuit Breaker Clicks 9
		},
		{ -- bell
			{ id = 9113085203, volume = 2.63, speed = 1, from = 1.216, to = 1.86 }, -- Alarm Bell On Hard Surface 2
		},
	} },
	RobCrack = { on = true, level = "Feedback", layers = {
		{ -- glass
			{ id = 9114597147, volume = 1, speed = 0.85, from = 0.064, to = 0.226 }, -- Glass Clinks 30
			{ id = 9114592102, volume = 0.531, speed = 1.1, from = 0.728, to = 1.082 }, -- Glass Breaks 11
		},
	} },
	RobGlassOut = { on = true, level = "Feedback", layers = {
		{ -- clink
			{ id = 9114596533, volume = 1.718, speed = 1, from = 0.07, to = 0.898 }, -- Glass Clinks 19
			{ id = 9114596148, volume = 3.055, speed = 1, from = 0.348, to = 1.176 }, -- Glass Clinks 13
			{ id = 9114597147, volume = 2.512, speed = 1, from = 0.064, to = 0.226 }, -- Glass Clinks 30
		},
	} },
	RobStone = { on = true, level = "Feedback", max = 4, layers = {
		{ -- clink
			{ id = 9114596112, volume = 1.189, speed = 1.25, from = 0.15, to = 0.298 }, -- Glass Clinks 11
			{ id = 9114595903, volume = 2.754, speed = 1.25, from = 0.09, to = 0.47 }, -- Glass Clinks 9
		},
	} },
	RobTruckHit = { on = true, level = "Feedback", layers = {
		{ -- door
			{ id = 9120371080, volume = 1.023, speed = 0.85, from = 0.13, to = 0.99 }, -- Vehicle Door Bump Slamming Metal Door 6
			{ id = 9120370893, volume = 1.585, speed = 0.85, from = 0.086, to = 0.49 }, -- Vehicle Door Bump Slamming Metal Door 4
			{ id = 9116673678, volume = 0.661, speed = 0.85, from = 0.002, to = 0.684 }, -- Metal Impact Heavy Clunking Hits Scraping 1
		},
	} },
	RobFull = { on = true, level = "Key", layers = {
		{ -- land
			{ id = 9113244919, volume = 0.861, speed = 0.95, from = 0.122, to = 0.562 }, -- Bag Drop Fling 1
		},
		{ -- zip
			{ id = 9113260462, volume = 1.122, speed = 1.1, from = 0.18, to = 1.286 }, -- Bag Zipper From Cloth School Bag 10
		},
	} },
	RobCaught = { on = true, level = "Key", layers = {
		{ -- cuffs
			{ id = 9114763574, volume = 5.37, speed = 1, from = 0, to = 0.736 }, -- Handcuff Movement 2
			{ id = 9114763832, volume = 3.673, speed = 1, from = 0, to = 0.654 }, -- Handcuff Movement 7
			{ id = 9114764731, volume = 4.842, speed = 1, from = 0, to = 0.736 }, -- Handcuff Movement 25
		},
		{ -- cell door
			{ id = 9114884923, volume = 1.274, speed = 0.95, from = 0.256, to = 1.654 }, -- Jail Cell Door 1
			{ id = 9114885622, volume = 2.692, speed = 0.95, from = 1.542, to = 1.706 }, -- Jail Cell Door 13
			{ id = 9114885296, volume = 2.63, speed = 0.95, from = 1.266, to = 2.326 }, -- Jail Cell Door 7
		},
	} },
	CrashLight = { on = true, level = "Feedback", ear = 260, layers = {
		{ -- door panel
			{ id = 9120370628, volume = 1, speed = 1.05, from = 0.018, to = 0.398 }, -- Vehicle Door Bump Slamming Metal Door 1
			{ id = 9120370865, volume = 1.059, speed = 1.05, from = 0.122, to = 0.48 }, -- Vehicle Door Bump Slamming Metal Door 3
			{ id = 9120888261, volume = 0.871, speed = 1.05, from = 0, to = 0.414 }, -- Wood Hit Metal Board Impacts On Vehicle 5
		},
	} },
	CrashMedium = { on = false, level = "Feedback", ear = 320, layers = {
		{ -- panel
			{ id = 9126268060, volume = 0.716, speed = 1, from = 0, to = 0.466 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126268045, volume = 0.733, speed = 1, from = 0, to = 0.536 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9114063800, volume = 0.543, speed = 1, from = 0.052, to = 1.034 }, -- Destroying A Car Metal Dinging Hits 4
		},
		{ -- thump
			{ id = 9120370628, volume = 0.841, speed = 0.8, from = 0.018, to = 0.312 }, -- Vehicle Door Bump Slamming Metal Door 1
			{ id = 9120370865, volume = 0.891, speed = 0.8, from = 0.122, to = 0.416 }, -- Vehicle Door Bump Slamming Metal Door 3
		},
	} },
	CrashHeavy = { on = true, level = "Feedback", ear = 420, layers = {
		{ -- crash
			{ id = 9120368953, volume = 0.851, speed = 1, from = 0.018, to = 0.99 }, -- Vehicle Crash 1
			{ id = 9120369181, volume = 0.767, speed = 1, from = 0.248, to = 1.788 }, -- Vehicle Crash 2
			{ id = 9116546593, volume = 1.23, speed = 1, from = 0.184, to = 2.208 }, -- Metal Crash 4
		},
		{ -- body
			{ id = 9116673944, volume = 0.462, speed = 0.75, from = 0.014, to = 0.566 }, -- Metal Impact Heavy Clunking Hits Scraping 4
			{ id = 9116673771, volume = 0.422, speed = 0.75, from = 0, to = 0.552 }, -- Metal Impact Heavy Clunking Hits Scraping 2
		},
		{ -- glass
			{ id = 9114592102, volume = 0.596, speed = 1, from = 0.728, to = 1.444 }, -- Glass Breaks 11
			{ id = 9114592509, volume = 0.851, speed = 1, from = 0.642, to = 1.47 }, -- Glass Breaks 5
			{ id = 9114592237, volume = 0.776, speed = 1, from = 0.5, to = 1.328 }, -- Glass Breaks 2
		},
	} },
	Scrape = { on = false, level = "Feedback", max = 2, layers = {
		{ -- metal
			{ id = 9116893799, volume = 0.302, speed = 1.1, from = 0.6, to = 1.41 }, -- Metal Tank Scrape 3
			{ id = 9116814072, volume = 0.724, speed = 1, from = 0.106, to = 0.782 }, -- Metal Scrape 4
			{ id = 9116709512, volume = 0.313, speed = 1, from = 0.016, to = 0.284 }, -- Metal Impacts And Scrapes 8
		},
	} },
	KnockPole = { on = true, level = "Feedback", max = 2, gap = 0.2, ear = 260, layers = {
		{ -- the car hits the shaft
			{ id = 9125681841, volume = 1.641, speed = 0.85, from = 0, to = 0.446 }, -- Metal Pole Grabs Big Single Smacking Thunks 
			{ id = 9125681862, volume = 2.163, speed = 0.85, from = 0, to = 0.324 }, -- Metal Pole Grabs Big Single Smacking Thunks 
			{ id = 9116756301, volume = 0.871, speed = 0.85, from = 1.196, to = 1.704 }, -- Metal Plate Movement 12
		},
		{ -- the steel rings
			{ id = 9116766399, volume = 0.631, speed = 0.8, from = 0.094, to = 0.436 }, -- Metal Pole Impact With Wrench 7
			{ id = 9116767882, volume = 0.363, speed = 0.8, from = 0.094, to = 0.536 }, -- Metal Pole Impact With Wrench 1
			{ id = 9116765275, volume = 0.575, speed = 0.8, from = 0.094, to = 0.532 }, -- Metal Pole Impact With Wrench 7
			{ id = 9116765967, volume = 0.596, speed = 0.8, from = 0.094, to = 0.434 }, -- Metal Pole Impact With Wrench 1
			{ id = 9116766066, volume = 0.741, speed = 0.8, from = 0.094, to = 0.434 }, -- Metal Pole Impact With Wrench 2
		},
	} },
	KnockTree = { on = true, level = "Feedback", max = 2, gap = 0.25, ear = 220, layers = {
		{ -- wood cracks
			{ id = 9120805690, volume = 2.399, speed = 0.9, from = 0.042, to = 1.036 }, -- Wood Break Breaking Open Wood Door Cracks 1
			{ id = 9120805470, volume = 1.259, speed = 0.9, from = 0.182, to = 0.668 }, -- Wood Break Breaking Open Wood Door Cracks 3
			{ id = 9120805478, volume = 1.603, speed = 0.9, from = 0.066, to = 1.06 }, -- Wood Break Breaking Open Wood Door Cracks 2
			{ id = 9120861396, volume = 1.216, speed = 0.9, from = 0.428, to = 1.422 }, -- Wood Drop Cracking Breaking 9
		},
		{ -- leaves
			{ id = 9114518245, volume = 0.624, speed = 0.9, from = 0.136, to = 1.212 }, -- Foliage Movement 3
			{ id = 9114518070, volume = 0.733, speed = 0.9, from = 0.334, to = 1.41 }, -- Foliage Movement 2
			{ id = 9114518077, volume = 3.631, speed = 0.9, from = 0.008, to = 1.084 }, -- Foliage Movement 1
		},
	} },
	Bump = { on = true, level = "Feedback", ear = 90, layers = {
		{ -- cloth
			{ id = 9113819357, volume = 1.718, speed = 0.9, from = 0.064, to = 0.182 }, -- Cloth Flap 5
			{ id = 9113819689, volume = 1.718, speed = 0.9, from = 0.048, to = 0.184 }, -- Cloth Flap 12
			{ id = 9113821560, volume = 1.905, speed = 0.9, from = 1.276, to = 1.428 }, -- Cloth Impact 2
		},
	} },
	Tumble = { on = true, level = "Feedback", ear = 70, layers = {
		{ -- a person lands and slides on concrete
			{ id = 9113476851, volume = 0.794, speed = 1, from = 0, to = 1.08 }, -- Body Fall Master 43
			{ id = 9113469478, volume = 1.479, speed = 1, from = 0.15, to = 1.25 }, -- Body Fall Concrete 1
			{ id = 9113469532, volume = 1.799, speed = 1, from = 0.27, to = 1.4 }, -- Body Fall Concrete 2
			{ id = 9113469405, volume = 0.7, speed = 1, from = 0.96, to = 2 }, -- Body Fall Concrete 2 (softer shoes)
		},
	} },
	HornCar = { on = true, level = "Feedback", ear = 170, tune = true, layers = {
		{ -- horn
			{ id = 9120385573, volume = 1.202, speed = 1, from = 0.22, to = 0.68 }, -- Vehicle Horn Short Long Honks 2
			{ id = 9120454062, volume = 0.49, speed = 1, from = 0.11, to = 0.47 }, -- Volvo 740GLE 2
			{ id = 9120382341, volume = 1.531, speed = 1, from = 0.14, to = 0.82 }, -- Vehicle Horn 1
			{ id = 9114805523, volume = 1.413, speed = 1, from = 0.97, to = 1.52 }, -- Hillman Estate Car 5
		},
	} },
	HornBus = { on = true, level = "Feedback", ear = 200, tune = true, layers = {
		{ -- horn
			{ id = 9114661361, volume = 0.603, speed = 1, from = 0.1, to = 0.93 }, -- Greyhound Bus Horn Honks Short Long 2
			{ id = 9114661388, volume = 0.603, speed = 1, from = 0.04, to = 0.91 }, -- Greyhound Bus Horn Honks Short Long 4
			{ id = 9114661549, volume = 0.49, speed = 1, from = 0.13, to = 0.82 }, -- Greyhound Bus Horn Honks Short Long 5
			{ id = 9114661198, volume = 0.617, speed = 1, from = 0.32, to = 0.67 }, -- Greyhound Bus Horn Honks Short Long 1
		},
	} },
	UICash = { on = true, level = "Feedback", max = 2, layers = {
		{ -- coins
			{ id = 9113849011, volume = 1.23, speed = 1, from = 0, to = 0.36 }, -- Coins Drop Wood Table Hits Brass Gear 6
			{ id = 9113848780, volume = 1.288, speed = 1, from = 0, to = 0.3 }, -- Coins Drop Wood Table Hits Brass Gear 1
			{ id = 9113848943, volume = 1.778, speed = 1, from = 0, to = 0.36 }, -- Coins Drop Wood Table Hits Brass Gear 4
			{ id = 9113848871, volume = 1.641, speed = 1, from = 0, to = 0.46 }, -- Coins Drop Wood Table Hits Brass Gear 3
		},
		{ -- notes
			{ id = 9125722939, volume = 3.589, speed = 1, from = 0.448, to = 0.8 }, -- Paper Movement Cu Handling Grabs Flips Wavin
			{ id = 9125722225, volume = 8.128, speed = 1, from = 0.276, to = 0.62 }, -- Paper Movement Cu Handling Grabs Flips Wavin
		},
	} },
	Wanted = { on = true, level = "Key", layers = {
		{ -- siren blat
			{ id = 9119161937, volume = 2.113, speed = 1, from = 1.174, to = 1.382 }, -- Siren Blat 3
			{ id = 9119161877, volume = 2.213, speed = 1, from = 0.838, to = 1.258 }, -- Siren Blat 4
			{ id = 9119162154, volume = 2.163, speed = 1, from = 0.886, to = 1.284 }, -- Siren Blat 5
			{ id = 9119161874, volume = 2.371, speed = 1, from = 1.18, to = 1.392 }, -- Siren Blat 2
		},
	} },
	Escaped = { on = true, level = "Key", layers = {
		{ -- siren drives off
			{ id = 9117810961, volume = 1.38, speed = 1, from = 2.4, to = 7.4 }, -- Police Siren Slow Vehicle Away 2
		},
	} },
	Delivered = { on = true, level = "Feedback", layers = {
		{ -- box down
			{ id = 9113722165, volume = 0.531, speed = 1, from = 0.98, to = 1.65 }, -- Cardboard Carton 2
		},
		{ -- door bell
			{ id = 9114133893, volume = 1.718, speed = 1, from = 0.426, to = 2.082 }, -- Door Chime Single Dings 3
			{ id = 9114134078, volume = 2.455, speed = 1, from = 0.362, to = 2.018 }, -- Door Chime Single Dings 6
			{ id = 9114133866, volume = 2.065, speed = 1, from = 0.29, to = 1.946 }, -- Door Chime Single Dings 5
		},
	} },
	Lost = { on = true, level = "Feedback", layers = {
		{ -- crowd groans
			{ id = 9114010279, volume = 3.273, speed = 1, from = 0.898, to = 2.554 }, -- Crowd Disappointment 3
			{ id = 9114010229, volume = 3.802, speed = 1, from = 0.522, to = 2.178 }, -- Crowd Disappointment 2
		},
	} },
	Spotted = { on = true, level = "Feedback", layers = {
		{ -- police radio
			{ id = 9118027489, volume = 1.496, speed = 1, from = 0.026, to = 0.378 }, -- Radio Static 11
			{ id = 9118027872, volume = 1.216, speed = 1, from = 0.094, to = 0.38 }, -- Radio Static 12
			{ id = 9118026930, volume = 1.245, speed = 1, from = 0.116, to = 1.036 }, -- Radio Static 5
		},
	} },
	Shutter = { on = true, level = "Feedback", ear = 220, layers = {
		{ -- roller door
			{ id = 9114146822, volume = 0.724, speed = 1, from = 0.994, to = 4.368 }, -- Door Metal Bearings 4
			{ id = 9120273047, volume = 1.429, speed = 1, from = 0.774, to = 5.506 }, -- Truck Trailer Door 3
		},
	} },
	Keys = { on = true, level = "Feedback", layers = {
		{ -- keys
			{ id = 9116178498, volume = 0.582, speed = 1, from = 0.148, to = 0.7 }, -- Keys Movement 9
			{ id = 9116170825, volume = 5.129, speed = 1, from = 0.016, to = 0.824 }, -- Keys Grab Set Down 14
			{ id = 9116172108, volume = 2.541, speed = 1, from = 0.03, to = 0.172 }, -- Keys Grab Set Down 28
		},
	} },
	ParcelUp = { on = true, level = "Feedback", layers = {
		{ -- cardboard
			{ id = 9113578628, volume = 1.148, speed = 1, from = 0, to = 0.268 }, -- Box Slide Cardboard Rub 14
			{ id = 9113579527, volume = 3.673, speed = 1, from = 0, to = 0.314 }, -- Box Slide Cardboard Rub 10
		},
	} },
	PrisonDoor = { on = true, level = "Feedback", ear = 170, layers = {
		{ -- cell door slides and slams
			{ id = 9117908810, volume = 1.496, speed = 1, from = 0.33, to = 2.9 }, -- Prison Door 4 (slide close)
			{ id = 9117915383, volume = 1.413, speed = 1, from = 0.98, to = 3.1 }, -- Prison Door 1 (hard slide close)
			{ id = 9117909316, volume = 1.567, speed = 1, from = 0.9, to = 3.5 }, -- Prison Door 1 (slide close, ratchet)
		},
	} },
	PrisonGate = { on = true, level = "Feedback", ear = 260, near = 15, layers = {
		{ -- steel gate rolls
			{ id = 9113560795, volume = 0.741, speed = 1, from = 0.5, to = 2.5 }, -- Boxcar Door 1 (fast slide)
			{ id = 9113560672, volume = 3.428, speed = 1, from = 0.29, to = 2.4 }, -- Boxcar Door 1 (halfway)
		},
	} },
	PrisonGateEnd = { on = true, level = "Feedback", ear = 260, near = 15, layers = {
		{ -- it hits its stop
			{ id = 9113560502, volume = 1.175, speed = 1, from = 2.98, to = 4.15 }, -- Boxcar Door 1
			{ id = 9113560500, volume = 1.122, speed = 1, from = 4.99, to = 6.2 }, -- Boxcar Door 2
			{ id = 9113560509, volume = 1.109, speed = 1, from = 3.98, to = 4.8 }, -- Boxcar Door 3
		},
	} },
	GratePull = { on = true, level = "Feedback", ear = 70, layers = {
		{ -- steel plate dragged on concrete
			{ id = 9116756938, volume = 0.881, speed = 0.92, from = 0.03, to = 0.62 }, -- Metal Plate Movement 19
			{ id = 9116756664, volume = 0.871, speed = 0.92, from = 0.08, to = 0.72 }, -- Metal Plate Movement 16
			{ id = 9116757560, volume = 0.923, speed = 0.92, from = 0.24, to = 0.6 }, -- Metal Plate Movement 5
			{ id = 9116760774, volume = 0.861, speed = 0.92, from = 0.39, to = 0.98 }, -- Metal Plate Movement 4
		},
	} },
	GrateOpen = { on = true, level = "Feedback", ear = 100, layers = {
		{ -- steel plate falls on concrete
			{ id = 9116756301, volume = 1.096, speed = 0.85, from = 0.72, to = 1.75 }, -- Metal Plate Movement 12
			{ id = 9116756269, volume = 1.072, speed = 0.85, from = 1.12, to = 1.65 }, -- Metal Plate Movement 11
		},
	} },
	DrainDrip = { on = true, level = "Feedback", max = 4, ear = 60, layers = {
		{ -- a drop in a cave
			{ id = 9126190364, volume = 0.207, speed = 1, from = 0.125, to = 0.46 }, -- Water Drips Into Filled Bowl Cave Water Drop
			{ id = 9126190246, volume = 0.457, speed = 1, from = 2.07, to = 2.4 }, -- Water Drips Into Filled Bowl Cave Water Drop
			{ id = 9126190341, volume = 0.394, speed = 1, from = 0.23, to = 0.74 }, -- Water Drips Into Filled Bowl Cave Water Drop
			{ id = 9126190343, volume = 0.299, speed = 1, from = 3.865, to = 4.4 }, -- Water Drips Into Filled Bowl Cave Water Drop
		},
	} },
	DrainWater = { on = true, level = "Bed", ear = 90, tune = true, loop = true, layers = {
		{ -- water in a tunnel
			{ id = 9118187543, volume = 0.313, speed = 1, from = 2.3, to = 22.645 }, -- River Water 1 (inside a tunnel)
		},
	} },
	DrainGate = { on = true, level = "Feedback", ear = 120, layers = {
		{ -- grate and chain
			{ id = 9116635534, volume = 1.135, speed = 1, from = 0.13, to = 2.45 }, -- Metal Grate Movement With Chain Rattling 1
			{ id = 9116635546, volume = 1.084, speed = 1, from = 0.24, to = 2.2 }, -- Metal Grate Movement With Chain Rattling 2
			{ id = 9113662894, volume = 2.113, speed = 1, from = 0, to = 2.45 }, -- Cage Gate Sliding Steel Plate 1
		},
	} },
	CableGrab = { on = true, level = "Feedback", ear = 60, layers = {
		{ -- a steel lock snaps shut
			{ id = 9117185720, volume = 0.398, speed = 1, from = 0.115, to = 0.34 }, -- Padlock Open Lock Pick Up Throw Down 2
			{ id = 9117185722, volume = 0.49, speed = 1, from = 0.65, to = 1.05 }, -- Padlock Open Lock Pick Up Throw Down 1
		},
		{ -- climbing clips
			{ id = 9113814467, volume = 2.917, speed = 1, from = 0.54, to = 0.84 }, -- Climbing Gear 23
			{ id = 9113815718, volume = 2.6, speed = 1, from = 0.51, to = 0.86 }, -- Climbing Gear 45
		},
	} },
	CableZip = { on = true, level = "Feedback", ear = 130, layers = {
		{ -- rope runs through a pulley
			{ id = 9118722583, volume = 5.129, speed = 1, from = 0.14, to = 3.9 }, -- Rope Zuzz Moving Through Pulley System 1
		},
		{ -- a fast wheel lets line out
			{ id = 9114451373, volume = 0.562, speed = 0.7, from = 0, to = 2.66 }, -- Fishing Reel 14
			{ id = 9114452885, volume = 0.562, speed = 0.7, from = 18.5, to = 21.1 }, -- Fishing Reel 3
		},
	} },
	CableLand = { on = true, level = "Feedback", ear = 70, layers = {
		{ -- lands and slides
			{ id = 9113469641, volume = 1.059, speed = 1, from = 0.85, to = 1.75 }, -- Body Fall Concrete 3
			{ id = 9113469779, volume = 1.396, speed = 1, from = 0.85, to = 1.75 }, -- Body Fall Dirt 3
			{ id = 9125380607, volume = 4.732, speed = 1, from = 0.31, to = 1 }, -- Baseball Runner Slide On Dirt Into Home Plat
		},
	} },
	FusePull = { on = true, level = "Feedback", ear = 90, layers = {
		{ -- circuit breaker
			{ id = 9113808115, volume = 0.638, speed = 0.88, from = 0.21, to = 0.48 }, -- Circuit Breaker 1
			{ id = 9113807715, volume = 1.259, speed = 0.88, from = 0.35, to = 0.62 }, -- Circuit Breaker 3
			{ id = 9113807761, volume = 1.334, speed = 0.88, from = 0.16, to = 0.5 }, -- Circuit Breaker 5
			{ id = 9113807885, volume = 1.496, speed = 0.88, from = 0.8, to = 1.04 }, -- Circuit Breaker 8
		},
	} },
	PowerDown = { on = true, level = "Key", ear = 300, layers = {
		{ -- motor hum switched off, runs out
			{ id = 9116978711, volume = 1, speed = 1, from = 13.3, to = 17.5 }, -- Motor On And Off 1
		},
	} },
	PowerUp = { on = true, level = "Key", ear = 300, layers = {
		{ -- motors start
			{ id = 9117882918, volume = 1.084, speed = 1, from = 0.5, to = 3.32 }, -- Power Up Accelerating Motors 2
		},
	} },
	PrisonSiren = { on = true, level = "Key", ear = 600, near = 40, tune = true, loop = true, layers = {
		{ -- old motor siren, one whole wail
			{ id = 9125718896, volume = 0.804, speed = 1, from = 7.39, to = 12.92 }, -- Old Siren Pitch Slowly Ascending Descending
		},
	} },
	PrisonBreakout = { on = true, level = "Key", ear = 400, near = 25, layers = {
		{ -- alarm bell, stops and rings out
			{ id = 9113085114, volume = 3.126, speed = 1, from = 19.2, to = 21.9 }, -- Alarm Bell On Hard Surface 1
		},
	} },
	PrisonHum = { on = true, level = "Bed", ear = 200, tune = true, loop = true, layers = {
		{ -- far voices in a hall
			{ id = 9112833422, volume = 0.617, speed = 1, from = 0.82, to = 29.275 }, -- Museum Walla 1
		},
		{ -- a far steel door
			{ id = 9117916062, volume = 0.376, speed = 1, from = 1.3, to = 4.2 }, -- Prison Door 1 (very distant)
			{ id = 9117907278, volume = 0.575, speed = 1, from = 1.6, to = 4.7 }, -- Prison Door 1 (distant)
		},
	} },
	YardBed = { on = true, level = "Bed", ear = 200, tune = true, loop = true, layers = {
		{ -- open air, birds, far voices
			{ id = 9112841159, volume = 3.162, speed = 1, from = 2.17, to = 33.692 }, -- Parking Lot Ambience 1
		},
	} },
	LaundryBed = { on = true, level = "Bed", ear = 80, tune = true, loop = true, layers = {
		{ -- washing machine turns
			{ id = 9118891774, volume = 2.818, speed = 1, from = 10.19, to = 32.577 }, -- Sears Washing Machine 2
		},
	} },
	KitchenBed = { on = true, level = "Bed", ear = 80, tune = true, loop = true, layers = {
		{ -- pot simmers
			{ id = 9120500963, volume = 1.995, speed = 1, from = 6.88, to = 14.116 }, -- Water Boil 3
		},
		{ -- pots
			{ id = 9125720211, volume = 0.324, speed = 1, from = 0.1, to = 0.66 }, -- Pan Rattle Movement On Stove Placing On Off
			{ id = 9117857650, volume = 0.822, speed = 1, from = 0.18, to = 1.7 }, -- Pots And Pans 4
		},
	} },
	SearchLamp = { on = true, level = "Feedback", ear = 200, layers = {
		{ -- big metal switch
			{ id = 9119727131, volume = 0.955, speed = 1, from = 0, to = 0.24 }, -- Switch Impact On Flip Up Large Metal 1
			{ id = 9119727134, volume = 0.832, speed = 1, from = 0.035, to = 0.28 }, -- Switch Impact On Flip Up Large Metal 2
		},
	} },
	KnockPoleLand = { on = true, level = "Feedback", max = 2, gap = 0.25, ear = 240, layers = {
		{ -- a steel pipe drops on concrete
			{ id = 9116744952, volume = 1.059, speed = 0.75, from = 0.42, to = 1.455 }, -- Metal Pipe Drop 1
			{ id = 9116745844, volume = 1.047, speed = 0.75, from = 0.708, to = 1.743 }, -- Metal Pipe Drop 1
			{ id = 9116746642, volume = 1.479, speed = 0.75, from = 0.088, to = 1.123 }, -- Metal Pipe Drop 1
		},
	} },
	KnockTreeLand = { on = true, level = "Feedback", max = 2, gap = 0.25, ear = 200, layers = {
		{ -- branches
			{ id = 9114518245, volume = 0.785, speed = 0.8, from = 0.136, to = 1.166 }, -- Foliage Movement 3
			{ id = 9114518070, volume = 0.923, speed = 0.85, from = 0.334, to = 1.429 }, -- Foliage Movement 2
			{ id = 9114518077, volume = 4.571, speed = 0.8, from = 0.008, to = 1.038 }, -- Foliage Movement 1
		},
		{ -- thump
			{ id = 9120880067, volume = 2.723, speed = 0.8, from = 0, to = 0.589 }, -- Wood Grab Muted Thuds 15
			{ id = 9120880314, volume = 2.951, speed = 0.8, from = 0, to = 0.589 }, -- Wood Grab Muted Thuds 17
		},
	} },
	KnockSign = { on = true, level = "Feedback", max = 2, gap = 0.2, ear = 140, layers = {
		{ -- a sheet of steel rattles
			{ id = 9116756938, volume = 0.785, speed = 1, from = 0.038, to = 0.572 }, -- Metal Plate Movement 19
			{ id = 9116756664, volume = 0.776, speed = 1, from = 0.078, to = 0.668 }, -- Metal Plate Movement 16
			{ id = 9116757560, volume = 0.822, speed = 1, from = 0.254, to = 0.744 }, -- Metal Plate Movement 5
			{ id = 9116760774, volume = 0.767, speed = 1, from = 0.03, to = 0.95 }, -- Metal Plate Movement 4
		},
	} },
	KnockLeaves = { on = true, level = "Feedback", max = 2, gap = 0.4, ear = 160, layers = {
		{ -- leaves
			{ id = 9114518245, volume = 0.556, speed = 1, from = 0.136, to = 1.24 }, -- Foliage Movement 3
			{ id = 9114518070, volume = 0.653, speed = 1, from = 0.334, to = 1.438 }, -- Foliage Movement 2
			{ id = 9114518077, volume = 3.236, speed = 1, from = 0.008, to = 1.112 }, -- Foliage Movement 1
		},
	} },
	UIClick = { on = true, level = "Feedback", max = 3, layers = {
		{ -- old wall switch
			{ id = 9117982250, volume = 2.512, speed = 1, from = 0.045, to = 0.14 }, -- Push Button Switch Old 5
			{ id = 9117981857, volume = 2.291, speed = 1, from = 0.125, to = 0.22 }, -- Push Button Switch Old 1
			{ id = 9117982418, volume = 1.799, speed = 1, from = 0.045, to = 0.11 }, -- Push Button Switch Old 6
			{ id = 9117981967, volume = 1.82, speed = 1, from = 0.015, to = 0.09 }, -- Push Button Switch Old 2
			{ id = 9117982203, volume = 3.508, speed = 1, from = 0.045, to = 0.14 }, -- Push Button Switch Old 3
		},
	} },
	UITab = { on = true, level = "Feedback", max = 3, tune = 0.2, layers = {
		{ -- hotel light switch
			{ id = 9125609743, volume = 2.786, speed = 1, from = 0.245, to = 0.4 }, -- Hotel Light Switch Turn On Off Sharp Clicks 
			{ id = 9125609612, volume = 2.63, speed = 1, from = 0.275, to = 0.47 }, -- Hotel Light Switch Turn On Off Sharp Clicks 
			{ id = 9125609918, volume = 2.6, speed = 1, from = 0.225, to = 0.38 }, -- Hotel Light Switch Turn On Off Sharp Clicks 
		},
	} },
	UIOpen = { on = true, level = "Feedback", max = 2, layers = {
		{ -- car fuel flap, opens
			{ id = 9112979402, volume = 1.905, speed = 1.1, from = 0.03, to = 0.16 }, -- 1986 Cadillac De Ville Sedan Car 4
			{ id = 9112979138, volume = 1.862, speed = 1.1, from = 0.09, to = 0.22 }, -- 1986 Cadillac De Ville Sedan Car 1
			{ id = 9112979575, volume = 1.841, speed = 1.1, from = 0.05, to = 0.18 }, -- 1986 Cadillac De Ville Sedan Car 7
			{ id = 9112979754, volume = 1.679, speed = 1.1, from = 0.075, to = 0.17 }, -- 1986 Cadillac De Ville Sedan Car 9
		},
	} },
	UIClose = { on = true, level = "Feedback", max = 2, layers = {
		{ -- car fuel flap, shuts
			{ id = 9112979748, volume = 0.871, speed = 0.92, from = 0.02, to = 0.14 }, -- 1986 Cadillac De Ville Sedan Car 8
			{ id = 9112979613, volume = 0.891, speed = 0.92, from = 0.06, to = 0.17 }, -- 1986 Cadillac De Ville Sedan Car 5
			{ id = 9112979389, volume = 1, speed = 0.92, from = 0.04, to = 0.15 }, -- 1986 Cadillac De Ville Sedan Car 2
		},
	} },
	UIConfirm = { on = true, level = "Feedback", max = 2, tune = 0.2, layers = {
		{ -- seat belt clicks in
			{ id = 9125920873, volume = 1.216, speed = 1, from = 2.14, to = 2.27 }, -- Seat Belt Latch Unlatch Metal Clicks Handle 
			{ id = 9125920867, volume = 1.884, speed = 1, from = 1.44, to = 1.55 }, -- Seat Belt Latch Unlatch Metal Clicks Handle 
			{ id = 9125920864, volume = 1.23, speed = 1, from = 1.14, to = 1.31 }, -- Seat Belt Latch Unlatch Metal Clicks Handle 
		},
	} },
	UIError = { on = true, level = "Feedback", max = 1, layers = {
		{ -- a locked door rattles
			{ id = 9114138749, volume = 1.429, speed = 1, from = 0.8, to = 1.1 }, -- Door Knob Panicky Handling 9
			{ id = 9114138931, volume = 4.217, speed = 1, from = 0.05, to = 0.35 }, -- Door Knob Panicky Handling 11
			{ id = 9114138394, volume = 7.244, speed = 1, from = 0.33, to = 0.63 }, -- Door Knob Panicky Handling 2
		},
	} },
	UILevelUp = { on = true, level = "Key", max = 1, tune = true, layers = {
		{ -- desk bell
			{ id = 9114058693, volume = 2.63, speed = 1, from = 0.015, to = 1.05 }, -- Desk Bell Rings 2
			{ id = 9114059123, volume = 3.388, speed = 1, from = 0.025, to = 1.1 }, -- Desk Bell Rings 11
			{ id = 9114058748, volume = 2.818, speed = 1, from = 0.035, to = 0.68 }, -- Desk Bell Rings 3
		},
		{ -- bell tree
			{ id = 9119448154, volume = 3.09, speed = 1, from = 1.8, to = 2.95 }, -- Sparkle Bell Tree Wind Chimes 2
			{ id = 9119447936, volume = 4.624, speed = 1, from = 0.31, to = 2 }, -- Sparkle Bell Tree Wind Chimes 1
		},
	} },
	HornSmall = { on = true, level = "Feedback", ear = 170, tune = true, layers = {
		{ -- horn
			{ id = 9120383818, volume = 1, speed = 1, from = 0.06, to = 0.7 }, -- Vehicle Horn Honk European Buzzing Whine 6
			{ id = 9120447056, volume = 5.129, speed = 1.12, from = 0.81, to = 1.21 }, -- Volkswagen Rabbit 4
			{ id = 9120383455, volume = 1.059, speed = 1, from = 0.11, to = 0.92 }, -- Vehicle Horn Honk European Buzzing Whine 3
		},
	} },
	HornSmallLong = { on = true, level = "Feedback", ear = 170, tune = true, layers = {
		{ -- horn
			{ id = 9120383455, volume = 1.059, speed = 1, from = 0.11, to = 0.92 }, -- Vehicle Horn Honk European Buzzing Whine 3
			{ id = 9120447050, volume = 4.842, speed = 1.12, from = 2.48, to = 3.79 }, -- Volkswagen Rabbit 2
			{ id = 9120383455, volume = 1.059, speed = 1, from = 0.11, to = 0.92 }, -- Vehicle Horn Honk European Buzzing Whine 3
		},
	} },
	HornCarLong = { on = true, level = "Feedback", ear = 170, tune = true, layers = {
		{ -- horn
			{ id = 9120386248, volume = 1.928, speed = 1, from = 0.01, to = 1.02 }, -- Vehicle Horn Short Long Honks 12
			{ id = 9120454062, volume = 0.653, speed = 1, from = 0.47, to = 1.58 }, -- Volvo 740GLE 2
			{ id = 9120382617, volume = 1.175, speed = 1, from = 1.09, to = 2.14 }, -- Vehicle Horn 3
			{ id = 9114805523, volume = 1.679, speed = 1, from = 9.55, to = 10.45 }, -- Hillman Estate Car 5
		},
	} },
	HornVan = { on = true, level = "Feedback", ear = 170, tune = true, layers = {
		{ -- horn
			{ id = 9120382911, volume = 2.317, speed = 1, from = 0.005, to = 0.43 }, -- Vehicle Horn 4
			{ id = 9120452839, volume = 0.646, speed = 1, from = 0.13, to = 0.73 }, -- Volvo 740GLE 2
			{ id = 9120452852, volume = 0.661, speed = 1, from = 0.28, to = 0.77 }, -- Volvo 740GLE 1
		},
	} },
	HornVanLong = { on = true, level = "Feedback", ear = 170, tune = true, layers = {
		{ -- horn
			{ id = 9120382911, volume = 2.317, speed = 1, from = 0.54, to = 1.46 }, -- Vehicle Horn 4
			{ id = 9120452839, volume = 0.617, speed = 1, from = 1.04, to = 2.23 }, -- Volvo 740GLE 2
			{ id = 9120452852, volume = 0.575, speed = 1, from = 1.61, to = 3 }, -- Volvo 740GLE 1
		},
	} },
	HornBusLong = { on = true, level = "Feedback", ear = 200, tune = true, layers = {
		{ -- horn
			{ id = 9114661567, volume = 0.61, speed = 1, from = 0.06, to = 1.35 }, -- Greyhound Bus Horn Honks Short Long 7
		},
	} },
	Step = { on = true, level = "Feedback", max = 3, ear = 60, near = 6, layers = {
		{ -- a shoe on a hard floor
			{ id = 9114523161, volume = 1.396, speed = 1, from = 0, to = 0.09 }, -- Foot Stomp 1
			{ id = 9114523636, volume = 1.496, speed = 1, from = 0, to = 0.09 }, -- Foot Stomp 5
			{ id = 9114523612, volume = 1.496, speed = 1, from = 0, to = 0.09 }, -- Foot Stomp 6
			{ id = 9114523358, volume = 2.163, speed = 1, from = 0, to = 0.09 }, -- Foot Stomp 4
			{ id = 9114523345, volume = 2.917, speed = 1, from = 0, to = 0.1 }, -- Foot Stomp 3
		},
	} },
	ThudSoft = { on = true, level = "Feedback", ear = 90, layers = {
		{ -- suitcase put down
			{ id = 9119671579, volume = 1.175, speed = 1, from = 0, to = 0.2 }, -- Suitcase Movement 16
			{ id = 9119672167, volume = 1.23, speed = 1, from = 0.005, to = 0.19 }, -- Suitcase Movement 20
			{ id = 9114186861, volume = 2.291, speed = 1, from = 0, to = 0.14 }, -- Drop Suitcase 3
		},
	} },
	ThudHeavy = { on = true, level = "Feedback", ear = 130, layers = {
		{ -- suitcase lands
			{ id = 9114186969, volume = 0.923, speed = 1, from = 0.235, to = 0.58 }, -- Drop Suitcase 4
			{ id = 9114186811, volume = 1.148, speed = 1, from = 1.72, to = 2.12 }, -- Drop Suitcase 2
			{ id = 9114186692, volume = 0.575, speed = 1, from = 0.34, to = 0.64 }, -- Drop Suitcase 3
		},
	} },
	ShieldHit = { on = true, level = "Feedback", ear = 120, layers = {
		{ -- hit on a shield
			{ id = 9119075382, volume = 0.7, speed = 1, from = 0.21, to = 0.56 }, -- Shield Impacts 12
			{ id = 9119075967, volume = 0.776, speed = 1, from = 0.25, to = 0.5 }, -- Shield Impacts 19
			{ id = 9119075617, volume = 1.047, speed = 1, from = 0.01, to = 0.33 }, -- Shield Impacts 17
		},
	} },
	ShieldDown = { on = true, level = "Feedback", max = 1, layers = {
		{ -- baton on a police shield
			{ id = 9119072363, volume = 0.923, speed = 1, from = 0.93, to = 1.27 }, -- Shield Baton 2
		},
	} },
	GunLocker = { on = true, level = "Feedback", max = 1, layers = {
		{ -- locker door
			{ id = 9116742347, volume = 1.012, speed = 1, from = 0.03, to = 0.38 }, -- Metal Locker Door 1
			{ id = 9126003616, volume = 0.785, speed = 1, from = 2.01, to = 2.5 }, -- Steel Lockers Light Opens Closes Bigger Slam
		},
	} },
	GunBought = { on = true, level = "Feedback", max = 1, layers = {
		{ -- shop till opens
			{ id = 9113728758, volume = 0.832, speed = 1, from = 0.7, to = 0.84 }, -- Cash Register 4
			{ id = 9113728756, volume = 1.189, speed = 1, from = 0, to = 0.13 }, -- Cash Register 5
			{ id = 9113728639, volume = 0.881, speed = 1, from = 0, to = 0.11 }, -- Cash Register 2
		},
		{ -- coins
			{ id = 9113849011, volume = 0.977, speed = 1, from = 0, to = 0.36 }, -- Coins Drop Wood Table Hits Brass Gear 6
			{ id = 9113848780, volume = 1.023, speed = 1, from = 0, to = 0.3 }, -- Coins Drop Wood Table Hits Brass Gear 1
		},
	} },
	RobMiss = { on = true, level = "Feedback", max = 3, layers = {
		{ -- a note flutters off
			{ id = 9126143504, volume = 2.213, speed = 1, from = 0.246, to = 0.598 }, -- Typing Paper Flutter Single Sheet Passing By
			{ id = 9125722225, volume = 5.754, speed = 1, from = 0.276, to = 0.6 }, -- Paper Movement Cu Handling Grabs Flips Wavin
		},
	} },
	RobRedOut = { on = true, level = "Feedback", max = 3, layers = {
		{ -- a wad of notes
			{ id = 9113948784, volume = 0.519, speed = 1, from = 0.58, to = 0.68 }, -- Counting Money 3
			{ id = 9113948676, volume = 0.724, speed = 1, from = 0.156, to = 0.28 }, -- Counting Money 2
		},
	} },
	RobGreen = { on = true, level = "Feedback", tune = true, layers = {
		{ -- a real device beep
			{ id = 9117060349, volume = 3.199, speed = 0.8, from = 0, to = 0.36 }, -- Nasa Transmission Beep 2
		},
	} },
	RobWatch = { on = true, level = "Feedback", tune = true, layers = {
		{ -- door buzzer
			{ id = 9113085665, volume = 1.396, speed = 0.9, from = 0, to = 0.4 }, -- Alarm Buzzer 3
		},
	} },
	RobStare = { on = true, level = "Feedback", tune = true, layers = {
		{ -- door buzzer
			{ id = 9113085623, volume = 1.698, speed = 1, from = 0, to = 0.6 }, -- Alarm Buzzer 2
		},
	} },
	HandBeep = { on = true, level = "Feedback", tune = true, layers = {
		{ -- a real device beep
			{ id = 9117060347, volume = 3.199, speed = 0.7, from = 0, to = 0.36 }, -- Nasa Transmission Beep 1
		},
	} },
	RobTooFast = { on = true, level = "Feedback", max = 2, layers = {
		{ -- ratchet
			{ id = 9118046636, volume = 2.089, speed = 1, from = 0.016, to = 0.42 }, -- Ratchet Wrench Gear Winding 5
			{ id = 9116785204, volume = 3.548, speed = 1, from = 0.098, to = 0.304 }, -- Metal Ratchet Small Ratchet Clicks 13
		},
	} },
	RobLane = { on = true, level = "Feedback", tune = 0.2, layers = {
		{ -- lorry lamp switch
			{ id = 9116363186, volume = 0.923, speed = 1, from = 0.055, to = 0.13 }, -- Mack Truck 1
			{ id = 9116363184, volume = 0.638, speed = 1, from = 0, to = 0.07 }, -- Mack Truck 2
		},
	} },
	RobLaneIn = { on = true, level = "Feedback", tune = 0.2, layers = {
		{ -- toggle switch
			{ id = 9120089728, volume = 1.718, speed = 0.7, from = 0.005, to = 0.06 }, -- Toggle Switches Moviola Editing Machine 17
			{ id = 9118728158, volume = 1.096, speed = 0.7, from = 1.04, to = 1.1 }, -- Rotary Switch 10
		},
	} },
	RobAway = { on = true, level = "Key", max = 1, layers = {
		{ -- steel door slams behind
			{ id = 9114434686, volume = 1.905, speed = 1, from = 3.65, to = 4.05 }, -- Fire Door Latch Open And Close 4
			{ id = 9116602001, volume = 1.738, speed = 1, from = 0.26, to = 0.6 }, -- Metal Door 2
		},
		{ -- bag
			{ id = 9113244919, volume = 0.432, speed = 1, from = 0.122, to = 0.562 }, -- Bag Drop Fling 1
		},
	} },
	PrisonSpotted = { on = true, level = "Key", max = 1, tune = true, layers = {
		{ -- alarm buzzer
			{ id = 9113086473, volume = 1.698, speed = 1, from = 0.39, to = 1.62 }, -- Alarm Buzzer 3
			{ id = 9113087028, volume = 2.344, speed = 1, from = 0.39, to = 1.88 }, -- Alarm Buzzer 5
		},
	} },
	HandThud = { on = true, level = "Feedback", ear = 170, layers = {
		{ -- lorry door
			{ id = 9120370893, volume = 1.122, speed = 1, from = 0.086, to = 0.49 }, -- Vehicle Door Bump Slamming Metal Door 4
			{ id = 9120371080, volume = 0.724, speed = 1, from = 0.13, to = 0.99 }, -- Vehicle Door Bump Slamming Metal Door 6
		},
	} },
	HandClunk = { on = true, level = "Feedback", ear = 170, layers = {
		{ -- jail door
			{ id = 9114884923, volume = 1.012, speed = 1, from = 0.256, to = 1.2 }, -- Jail Cell Door 1
			{ id = 9114885296, volume = 2.089, speed = 1, from = 1.266, to = 2.2 }, -- Jail Cell Door 7
		},
	} },
	FuelFill = { on = true, level = "Feedback", max = 1, ear = 60, layers = {
		{ -- nozzle in, then the pump hums
			{ id = 9114557355, volume = 1.072, speed = 1, from = 0.124, to = 3.37 }, -- Gas Pump Nozzle Movement On Off 3
		},
	} },
	FuelDone = { on = true, level = "Feedback", max = 1, ear = 60, layers = {
		{ -- nozzle back
			{ id = 9114557376, volume = 1.334, speed = 1, from = 1.394, to = 2.406 }, -- Gas Pump Nozzle Movement On Off 1
			{ id = 9114557357, volume = 1.82, speed = 1, from = 1.304, to = 2.316 }, -- Gas Pump Nozzle Movement On Off 2
		},
	} },
	-- bank>>

	-- (1 Jan 2027) the criminal base (client/BaseClient, shared/BaseData), by hand: nobody has listened to them yet
	BaseDoorUp = { on = true, level = "Feedback", ear = 200, near = 20, layers = {
		{ -- a roller door is thrown up
			{ id = 9120273047, volume = 1.3, speed = 1.3, from = 0.774, to = 2.6 }, -- Truck Trailer Door 3
		},
	} },
	BaseDoorDown = { on = true, level = "Feedback", ear = 200, near = 20, layers = {
		{ -- it comes down and hits the floor
			{ id = 9120273047, volume = 1.3, speed = 1.2, from = 3.8, to = 5.5 }, -- Truck Trailer Door 3
		},
	} },
	BaseSafe = { on = true, level = "Key", max = 1, layers = {
		{ -- a bolt goes home: you are hidden
			{ id = 9116602001, volume = 1.1, speed = 0.95, from = 0.26, to = 0.9 }, -- Metal Door 2
		},
	} },
	BaseWatch = { on = true, level = "Key", max = 1, gap = 3, layers = {
		{ -- a police radio outside the door
			{ id = 9118027489, volume = 1.496, speed = 1, from = 0.026, to = 0.42 }, -- Radio Static 11
		},
	} },
	BaseTrophy = { on = true, level = "Key", max = 1, layers = {
		{ -- hung on the wall, steel on steel
			{ id = 9116765967, volume = 0.7, speed = 0.9, from = 0.09, to = 0.6 }, -- Metal Pole Impact With Wrench 1
		},
		{ -- and it rings
			{ id = 9114058693, volume = 2.4, speed = 0.8, from = 0.015, to = 1.6 }, -- Desk Bell Rings 2
		},
	} },

	-- (1 Jan 2027) "The last shutter" (client/TrolleyClient), by hand from parts measured before: nobody has listened to them yet
	TrolleyFalls = { on = true, level = "Feedback", max = 2, layers = {
		{ -- a roller shutter starts to come down
			{ id = 9120273047, volume = 1.3, speed = 0.7, from = 0.774, to = 2.6 }, -- Truck Trailer Door 3
		},
	} },
	TrolleyShut = { on = true, level = "Key", max = 1, layers = {
		{ -- it hits the floor
			{ id = 9120273047, volume = 1.5, speed = 0.9, from = 3.8, to = 5.5 }, -- Truck Trailer Door 3
		},
	} },
	TrolleySlide = { on = true, level = "Feedback", max = 1, layers = {
		{ -- under it on his back
			{ id = 9125380607, volume = 4.732, speed = 1, from = 0.31, to = 1 }, -- Baseball Runner Slide On Dirt Into Home Plat
		},
	} },

	-- (28 Dec, owner: "if a sound is from real life, then find the real life audio") the guns, stun gun and handcuffs, by hand:
	-- tools/guns/real28/sound_rows.lua, vault "City Legends/Guns against the real ones/sounds.md"
	-- Kite: a 9 mm pistol, close, dry; the street answers a little
	GunLight = { on = true, level = "Feedback", max = 3, ear = 260, roles = { "snap", "body", "thump", "street" }, layers = {
		{ -- snap: 9 mm Beretta, live rounds, outside
			{ id = 9114695742, volume = 0.571, speed = 1, from = 0.002, to = 0.066 }, -- Gun 9 Mm Beretta 1001
			{ id = 9114695711, volume = 0.602, speed = 1, from = 0.002, to = 0.066 }, -- Gun 9 Mm Beretta 501
			{ id = 9114695708, volume = 0.605, speed = 1, from = 0.002, to = 0.066 }, -- Gun 9 Mm Beretta 301
			{ id = 9114695874, volume = 0.581, speed = 1, from = 0.002, to = 0.066 }, -- Gun 9 Mm Beretta 1101
		},
		{ -- body: 9 mm, close
			{ id = 9113028513, volume = 3.655, speed = 1, from = 0.001, to = 0.277 }, -- 9 Mm Gun Cu 2
			{ id = 9113029017, volume = 4.008, speed = 1, from = 0.001, to = 0.277 }, -- 9 Mm Gun Cu 8
			{ id = 9113028846, volume = 3.865, speed = 1, from = 0.001, to = 0.277 }, -- 9 Mm Gun Cu 7
			{ id = 9113028770, volume = 3.59, speed = 1, from = 0.001, to = 0.277 }, -- 9 Mm Gun Cu 5
			{ id = 9113028436, volume = 3.744, speed = 1, from = 0.001, to = 0.277 }, -- 9 Mm Gun Cu 1
		},
		{ -- sub thump: 9 mm Beretta, close, most of it under 250 Hz
			{ id = 9114689054, volume = 0.309, speed = 0.9, from = 0.001, to = 0.133 }, -- Gun 9 Mm 302
			{ id = 9114689605, volume = 0.307, speed = 0.9, from = 0.001, to = 0.133 }, -- Gun 9 Mm 802
			{ id = 9114689310, volume = 0.309, speed = 0.9, from = 0.001, to = 0.133 }, -- Gun 9 Mm 402
		},
		{ -- street: 9 mm Beretta heard from far, only its echo
			{ id = 9114692962, volume = 0.372, speed = 1, from = 0.324, to = 0.692 }, -- Gun 9 Mm Beretta 302
			{ id = 9114692719, volume = 0.336, speed = 1, from = 0.084, to = 0.452 }, -- Gun 9 Mm Beretta 102
			{ id = 9114692761, volume = 0.363, speed = 1, from = 0.084, to = 0.452 }, -- Gun 9 Mm Beretta 202
		},
	} },
	-- Monsoon: a 12 gauge
	GunHeavy = { on = true, level = "Feedback", max = 2, ear = 320, roles = { "snap", "body", "thump", "street" }, layers = {
		{ -- snap: 12 gauge, the first crack
			{ id = 9112912106, volume = 1.861, speed = 1, from = 0.011, to = 0.085 }, -- 12 Gauge Shotgun 1
			{ id = 9112910526, volume = 1.756, speed = 1, from = 0.005, to = 0.079 }, -- 12 Gauge Shotgun 4
			{ id = 9112910429, volume = 1.821, speed = 1, from = 0.012, to = 0.086 }, -- 12 Gauge Shotgun 1
		},
		{ -- body: 12 gauge, straight at the microphone
			{ id = 9112912379, volume = 1.578, speed = 1, from = 0.003, to = 0.463 }, -- 12 Gauge Shotgun 101
			{ id = 9112912936, volume = 1.719, speed = 1, from = 0.011, to = 0.471 }, -- 12 Gauge Shotgun 101
			{ id = 9112912844, volume = 1.564, speed = 1, from = 0.004, to = 0.464 }, -- 12 Gauge Shotgun 301
		},
		{ -- sub thump: a deep boom
			{ id = 9113551983, volume = 0.57, speed = 1, from = 0.004, to = 0.372 }, -- Boom Thump Rattling Impacts Light Crunch 4
			{ id = 9113551773, volume = 0.621, speed = 1, from = 0.011, to = 0.379 }, -- Boom Thump Rattling Impacts Light Crunch 1
			{ id = 9113551901, volume = 0.665, speed = 1, from = 0.012, to = 0.38 }, -- Boom Thump Rattling Impacts Light Crunch 3
		},
		{ -- street: the same gun thrown back by walls, its echo
			{ id = 9112912621, volume = 0.866, speed = 1, from = 0.088, to = 0.778 }, -- 12 Gauge Shotgun 102
			{ id = 9112912848, volume = 0.77, speed = 1, from = 0.098, to = 0.788 }, -- 12 Gauge Shotgun 302
			{ id = 9112912731, volume = 0.761, speed = 1, from = 2.888, to = 3.578 }, -- 12 Gauge Shotgun 202
		},
	} },
	-- Cicada: every layer is over before the next shot (0.1 s)
	GunFast = { on = true, level = "Feedback", max = 3, ear = 290, roles = { "snap", "body", "thump" }, layers = {
		{ -- snap: 9 mm, live round
			{ id = 9113029078, volume = 2.43, speed = 1, from = 0.001, to = 0.047 }, -- 9 Mm Gun Firing 1
			{ id = 9113029162, volume = 2.546, speed = 1, from = 0.001, to = 0.047 }, -- 9 Mm Gun Firing 3
			{ id = 9113029310, volume = 2.506, speed = 1, from = 0.001, to = 0.047 }, -- 9 Mm Gun Firing 6
			{ id = 9113029337, volume = 2.529, speed = 1, from = 0.001, to = 0.047 }, -- 9 Mm Gun Firing 8
		},
		{ -- body: M-11, 9 mm machine pistol, last round of a burst
			{ id = 9116341181, volume = 1.41, speed = 1, from = 0.901, to = 0.993 }, -- Machine Gun 3
			{ id = 9116341076, volume = 1.408, speed = 1, from = 0.688, to = 0.78 }, -- Machine Gun 2
			{ id = 9116341103, volume = 1.411, speed = 1, from = 1.93, to = 2.022 }, -- Machine Gun 1
		},
		{ -- sub thump: Mini Uzi, single shot, nearly all of it under 250 Hz
			{ id = 9114726253, volume = 0.468, speed = 1, from = 0.038, to = 0.107 }, -- Gun Single Shots 3
			{ id = 9114725984, volume = 0.466, speed = 1, from = 0.038, to = 0.107 }, -- Gun Single Shots 1
			{ id = 9114726284, volume = 0.462, speed = 1, from = 0.038, to = 0.107 }, -- Gun Single Shots 4
			{ id = 9114726052, volume = 0.465, speed = 1, from = 0.038, to = 0.107 }, -- Gun Single Shots 2
		},
	} },
	-- Padauk: an AK-47, single shots, then a long tail
	GunFar = { on = true, level = "Feedback", max = 2, ear = 320, roles = { "snap", "body", "thump", "street" }, layers = {
		{ -- snap: short-barrel rifle, the crack
			{ id = 9113177553, volume = 0.921, speed = 1, from = 0.003, to = 0.067 }, -- Assault Rifle 2
			{ id = 9113177537, volume = 0.924, speed = 1, from = 0.003, to = 0.067 }, -- Assault Rifle 1
			{ id = 9113177561, volume = 0.924, speed = 1, from = 0.003, to = 0.067 }, -- Assault Rifle 3
		},
		{ -- body: AK-47, close
			{ id = 9116337462, volume = 0.601, speed = 1, from = 0.008, to = 0.284 }, -- Machine Gun 6
			{ id = 9116337319, volume = 0.825, speed = 1, from = 0.008, to = 0.284 }, -- Machine Gun 4
			{ id = 9116337104, volume = 1.39, speed = 1, from = 0.009, to = 0.285 }, -- Machine Gun 1
			{ id = 9116337196, volume = 1.394, speed = 1, from = 0.008, to = 0.284 }, -- Machine Gun 2
			{ id = 9116343569, volume = 1.541, speed = 1, from = 0.008, to = 0.284 }, -- Machine Gun 4
		},
		{ -- sub thump: another AK-47, nearly all of it under 250 Hz
			{ id = 9114727430, volume = 0.336, speed = 1, from = 0.008, to = 0.164 }, -- Gun Single Shots 16
			{ id = 9114727268, volume = 0.332, speed = 1, from = 0.008, to = 0.164 }, -- Gun Single Shots 14
			{ id = 9114727096, volume = 0.325, speed = 1, from = 0.007, to = 0.163 }, -- Gun Single Shots 10
			{ id = 9114726684, volume = 0.326, speed = 1, from = 0.008, to = 0.164 }, -- Gun Single Shots 4
		},
		{ -- street: short-barrel rifle, only its echo
			{ id = 9113177553, volume = 1.232, speed = 1, from = 0.148, to = 0.562 }, -- Assault Rifle 2
			{ id = 9113177537, volume = 1.253, speed = 1, from = 0.148, to = 0.562 }, -- Assault Rifle 1
			{ id = 9113177561, volume = 1.194, speed = 1, from = 0.148, to = 0.562 }, -- Assault Rifle 3
		},
	} },
	-- (new) Kite from another street
	GunLightAway = { on = true, level = "Feedback", max = 2, ear = 340, near = 70, layers = {
		{ -- shot: 9 mm Beretta, recorded far away
			{ id = 9114692962, volume = 1.564, speed = 1, from = 0.24, to = 0.884 }, -- Gun 9 Mm Beretta 302
			{ id = 9114692719, volume = 1.727, speed = 1, from = 0, to = 0.644 }, -- Gun 9 Mm Beretta 102
			{ id = 9114692761, volume = 1.568, speed = 1, from = 0, to = 0.644 }, -- Gun 9 Mm Beretta 202
		},
	} },
	-- (new) Monsoon from another street
	GunHeavyAway = { on = true, level = "Feedback", max = 2, ear = 340, near = 80, layers = {
		{ -- shot: 12 gauge, reflected
			{ id = 9112912848, volume = 2.547, speed = 1, from = 0, to = 0.828 }, -- 12 Gauge Shotgun 302
			{ id = 9112912621, volume = 2.862, speed = 1, from = 0, to = 0.828 }, -- 12 Gauge Shotgun 102
			{ id = 9112912731, volume = 2.515, speed = 1, from = 2.79, to = 3.618 }, -- 12 Gauge Shotgun 202
		},
	} },
	-- (new) Cicada from another street
	GunFastAway = { on = true, level = "Feedback", max = 3, ear = 340, near = 70, layers = {
		{ -- shot: 9 mm Beretta, recorded far away, low angle
			{ id = 9114690126, volume = 0.637, speed = 1.08, from = 0, to = 0.159 }, -- Gun 9 Mm 502
			{ id = 9114690124, volume = 0.703, speed = 1.08, from = 0, to = 0.159 }, -- Gun 9 Mm 402
			{ id = 9114690482, volume = 0.623, speed = 1.08, from = 0, to = 0.159 }, -- Gun 9 Mm 802
			{ id = 9114689630, volume = 0.676, speed = 1.08, from = 0, to = 0.159 }, -- Gun 9 Mm 102
		},
	} },
	-- (new) Padauk from another street
	GunFarAway = { on = true, level = "Feedback", max = 3, ear = 340, near = 90, layers = {
		{ -- shot: AK-47 and Galil at medium distance
			{ id = 9116343230, volume = 1.609, speed = 1, from = 0, to = 0.736 }, -- Machine Gun 6
			{ id = 9114551929, volume = 1.421, speed = 1, from = 0, to = 0.736 }, -- Galil Assault Rifle 6
			{ id = 9114551786, volume = 1.059, speed = 1, from = 0, to = 0.736 }, -- Galil Assault Rifle 5
			{ id = 9114551713, volume = 0.971, speed = 1, from = 0, to = 0.736 }, -- Galil Assault Rifle 4
		},
	} },
	-- (new) Cicada: the street after the last shot of a burst
	GunFastTail = { on = true, level = "Feedback", max = 1, gap = 0.3, ear = 290, layers = {
		{ -- echo: M-11, after its last round
			{ id = 9116341181, volume = 1.02, speed = 1, from = 0.978, to = 1.484 }, -- Machine Gun 3
			{ id = 9116341076, volume = 1.018, speed = 1, from = 0.768, to = 1.274 }, -- Machine Gun 2
			{ id = 9116341103, volume = 1.222, speed = 1, from = 2.008, to = 2.514 }, -- Machine Gun 1
		},
	} },
	-- Kite: one pistol bullet on metal
	GunHitLight = { on = true, level = "Feedback", max = 2, ear = 200, roles = { "impact", "signature", "texture", "spray" }, layers = {
		{ -- impact: a dull hit on sheet metal
			{ id = 9116649209, volume = 0.447, speed = 1, from = 0.003, to = 0.132 }, -- Metal Hit Metal Sheet Hit Slapped 9
			{ id = 9116649016, volume = 0.697, speed = 1, from = 0.005, to = 0.134 }, -- Metal Hit Metal Sheet Hit Slapped 4
			{ id = 9126268045, volume = 0.463, speed = 1, from = 0.002, to = 0.131 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
		},
		{ -- signature: the ping of a pistol bullet on metal
			{ id = 9118168612, volume = 1.216, speed = 1.05, from = 0.19, to = 0.48 }, -- Ricochet Metal 1
			{ id = 9118168610, volume = 1.339, speed = 1.05, from = 0.19, to = 0.48 }, -- Ricochet Metal 2
			{ id = 9118168962, volume = 1.321, speed = 1.05, from = 0.189, to = 0.479 }, -- Ricochet Metal 5
		},
		{ -- texture: a stone on steel bars, hard and rough
			{ id = 9118602165, volume = 0.672, speed = 1, from = 0.004, to = 0.114 }, -- Rock Hit Metal 3
			{ id = 9118600998, volume = 1.095, speed = 1, from = 0.001, to = 0.111 }, -- Rock Hit Metal 5
			{ id = 9118600420, volume = 1.109, speed = 1, from = 0.002, to = 0.112 }, -- Rock Hit Metal 7
		},
		{ -- spray: bits fall
			{ id = 9116557113, volume = 0.996, speed = 1.1, from = 0.191, to = 0.545 }, -- Metal Debris 3
			{ id = 9116559060, volume = 1.12, speed = 1.1, from = 0.337, to = 0.691 }, -- Metal Debris 29
			{ id = 9116557959, volume = 3.425, speed = 1.1, from = 0.548, to = 0.8 }, -- Metal Debris 15
		},
	} },
	-- Monsoon: a load of shot on metal
	GunHitHeavy = { on = true, level = "Feedback", max = 2, ear = 260, roles = { "impact", "signature", "texture", "spray" }, layers = {
		{ -- impact: heavy metal
			{ id = 9116673944, volume = 0.832, speed = 0.95, from = 0.034, to = 0.27 }, -- Metal Impact Heavy Clunking Hits Scraping 4
			{ id = 9116673771, volume = 1.052, speed = 0.95, from = 0.026, to = 0.27 }, -- Metal Impact Heavy Clunking Hits Scraping 2
			{ id = 9116673678, volume = 0.499, speed = 0.95, from = 0.02, to = 0.37 }, -- Metal Impact Heavy Clunking Hits Scraping 1
		},
		{ -- signature: many small shot at once, steel nails rain on metal
			{ id = 9117055791, volume = 0.432, speed = 1, from = 0.488, to = 0.856 }, -- Nails Drop Metal Fall To Surface 1
			{ id = 9117055998, volume = 0.476, speed = 1, from = 0.566, to = 0.934 }, -- Nails Drop Metal Fall To Surface 2
			{ id = 9117056001, volume = 0.635, speed = 1, from = 1.672, to = 2.04 }, -- Nails Drop Metal Fall To Surface 4
		},
		{ -- texture: it rings, a board on a car fender
			{ id = 9126267953, volume = 0.538, speed = 0.9, from = 0.002, to = 0.292 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126268060, volume = 0.419, speed = 0.9, from = 0.001, to = 0.291 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126267738, volume = 0.456, speed = 0.9, from = 0.001, to = 0.291 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126267730, volume = 0.518, speed = 0.9, from = 0.002, to = 0.292 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
		},
		{ -- spray: bits fall
			{ id = 9116557113, volume = 2.057, speed = 1, from = 0.191, to = 0.6 }, -- Metal Debris 3
			{ id = 9116559060, volume = 2.313, speed = 1, from = 0.337, to = 0.75 }, -- Metal Debris 29
			{ id = 9116557959, volume = 7.075, speed = 1, from = 0.548, to = 0.8 }, -- Metal Debris 15
		},
	} },
	-- Cicada: small, every layer is over before the next one (0.1 s)
	GunHitFast = { on = true, level = "Feedback", max = 2, ear = 200, roles = { "impact", "signature", "texture", "spray" }, layers = {
		{ -- impact: a dull hit on sheet metal
			{ id = 9116649209, volume = 0.291, speed = 1, from = 0.003, to = 0.086 }, -- Metal Hit Metal Sheet Hit Slapped 9
			{ id = 9116649016, volume = 0.453, speed = 1, from = 0.005, to = 0.088 }, -- Metal Hit Metal Sheet Hit Slapped 4
			{ id = 9116751108, volume = 0.375, speed = 1, from = 0.001, to = 0.084 }, -- Metal Plate Impact Manhole Hit 2
		},
		{ -- signature: a small dry ricochet, ten a second
			{ id = 9118169272, volume = 1.05, speed = 1.06, from = 0.099, to = 0.197 }, -- Ricochet Reverberant 3
			{ id = 9118169263, volume = 1.228, speed = 1.06, from = 0.087, to = 0.185 }, -- Ricochet Reverberant 2
			{ id = 9118169504, volume = 0.82, speed = 1.06, from = 0.128, to = 0.226 }, -- Ricochet Reverberant 4
			{ id = 9118169505, volume = 0.959, speed = 1.06, from = 0.165, to = 0.263 }, -- Ricochet Reverberant 5
		},
		{ -- texture: a rattle on a table top
			{ id = 9116787608, volume = 0.177, speed = 1.05, from = 0.003, to = 0.08 }, -- Metal Rattle 2
			{ id = 9116787345, volume = 0.184, speed = 1.05, from = 0.003, to = 0.08 }, -- Metal Rattle 1
			{ id = 9116792540, volume = 0.338, speed = 1.05, from = 0.114, to = 0.191 }, -- Metal Rattle 15
		},
		{ -- spray: bits fall
			{ id = 9116557113, volume = 1.366, speed = 1.1, from = 0.191, to = 0.292 }, -- Metal Debris 3
			{ id = 9116559060, volume = 0.903, speed = 1.1, from = 0.337, to = 0.438 }, -- Metal Debris 29
			{ id = 9116557959, volume = 2.762, speed = 1.1, from = 0.548, to = 0.649 }, -- Metal Debris 15
		},
	} },
	-- Padauk: a hard zing on metal
	GunHitFar = { on = true, level = "Feedback", max = 2, ear = 260, roles = { "impact", "signature", "texture", "spray" }, layers = {
		{ -- impact: an iron plate
			{ id = 9116750726, volume = 0.261, speed = 1, from = 0.001, to = 0.14 }, -- Metal Plate Impact Manhole Hit 1
			{ id = 9116751108, volume = 0.56, speed = 1, from = 0.001, to = 0.185 }, -- Metal Plate Impact Manhole Hit 2
			{ id = 9126267743, volume = 0.383, speed = 1, from = 0.002, to = 0.186 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
		},
		{ -- signature: the zing of a rifle bullet
			{ id = 9113633916, volume = 0.542, speed = 1, from = 0.147, to = 0.515 }, -- Bullets Metallic 1
			{ id = 9113633912, volume = 0.564, speed = 1, from = 0.147, to = 0.515 }, -- Bullets Metallic 2
			{ id = 9113634070, volume = 0.443, speed = 1, from = 0.146, to = 0.514 }, -- Bullets Metallic 3
			{ id = 9113634065, volume = 0.421, speed = 1, from = 0.151, to = 0.519 }, -- Bullets Metallic 5
		},
		{ -- texture: it rings, a board on a car fender
			{ id = 9126267953, volume = 0.213, speed = 1.05, from = 0.002, to = 0.176 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126268060, volume = 0.166, speed = 1.05, from = 0.001, to = 0.175 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126267738, volume = 0.18, speed = 1.05, from = 0.001, to = 0.175 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
			{ id = 9126267730, volume = 0.205, speed = 1.05, from = 0.002, to = 0.176 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
		},
		{ -- spray: bits fall
			{ id = 9116557113, volume = 0.725, speed = 1, from = 0.191, to = 0.467 }, -- Metal Debris 3
			{ id = 9116559060, volume = 0.816, speed = 1, from = 0.337, to = 0.613 }, -- Metal Debris 29
			{ id = 9116557959, volume = 2.495, speed = 1, from = 0.548, to = 0.8 }, -- Metal Debris 15
		},
	} },
	-- (new) a car, a gate, a lamp
	GunOnMetal = { on = true, level = "Feedback", max = 3, gap = 0.06, ear = 170, layers = {
		{ -- bullet on metal
			{ id = 9118168943, volume = 1.113, speed = 0.96, from = 0.184, to = 0.449 }, -- Ricochet Metal 4
			{ id = 9118168949, volume = 1.655, speed = 0.96, from = 0.184, to = 0.449 }, -- Ricochet Metal 3
			{ id = 9118168610, volume = 1.337, speed = 0.96, from = 0.184, to = 0.449 }, -- Ricochet Metal 2
			{ id = 9118168962, volume = 1.32, speed = 0.96, from = 0.184, to = 0.449 }, -- Ricochet Metal 5
		},
	} },
	-- (new) a window
	GunOnGlass = { on = true, level = "Feedback", max = 2, gap = 0.09, ear = 170, layers = {
		{ -- bullet on glass
			{ id = 9113631722, volume = 0.945, speed = 1, from = 0, to = 0.368 }, -- Bullet Glass 1
			{ id = 9113631735, volume = 0.806, speed = 1, from = 0.002, to = 0.37 }, -- Bullet Glass 2
			{ id = 9113631898, volume = 1.729, speed = 1, from = 0.006, to = 0.374 }, -- Bullet Glass 5
			{ id = 9113631900, volume = 1.558, speed = 1, from = 0, to = 0.368 }, -- Bullet Glass 3
		},
		{ -- pieces
			{ id = 9114592102, volume = 1.006, speed = 1, from = 1.106, to = 1.45 }, -- Glass Breaks 11
			{ id = 9114592509, volume = 1.423, speed = 1, from = 1.034, to = 1.402 }, -- Glass Breaks 5
			{ id = 9114592237, volume = 0.383, speed = 1, from = 0.5, to = 0.868 }, -- Glass Breaks 2
		},
	} },
	-- (new) a house, the road
	GunOnWall = { on = true, level = "Feedback", max = 3, gap = 0.06, ear = 170, layers = {
		{ -- bullet in a wall
			{ id = 9113632114, volume = 0.516, speed = 1, from = 0.04, to = 0.27 }, -- Bullet Impact 3
			{ id = 9113632257, volume = 0.626, speed = 1, from = 0.064, to = 0.294 }, -- Bullet Impact 5
			{ id = 9113632278, volume = 0.466, speed = 1, from = 0.166, to = 0.396 }, -- Bullet Impact 6
			{ id = 9113632248, volume = 0.614, speed = 1, from = 0.03, to = 0.26 }, -- Bullet Impact 4
			{ id = 9113632067, volume = 0.648, speed = 1, from = 0.176, to = 0.406 }, -- Bullet Impact 2
		},
		{ -- grit
			{ id = 9113632523, volume = 0.22, speed = 1, from = 0.114, to = 0.39 }, -- Bullet Impact 11
			{ id = 9113632522, volume = 0.212, speed = 1, from = 0.106, to = 0.382 }, -- Bullet Impact 12
			{ id = 9113632506, volume = 0.229, speed = 1, from = 0.2, to = 0.476 }, -- Bullet Impact 10
		},
	} },
	-- Kite: the magazine drops out
	GunReload = { on = true, level = "Feedback", max = 2, layers = {
		{ -- 9 mm pistol, click
			{ id = 9117396574, volume = 2.944, speed = 1, from = 0.002, to = 0.232 }, -- Pistol Handling 2
			{ id = 9117396716, volume = 2.524, speed = 1, from = 0.004, to = 0.234 }, -- Pistol Handling 3
			{ id = 9117396530, volume = 2.928, speed = 1, from = 0.012, to = 0.242 }, -- Pistol Handling 1
		},
	} },
	-- (new) Kite: the magazine goes in
	GunMagIn = { on = true, level = "Feedback", max = 2, layers = {
		{ -- pistol clip, loading
			{ id = 9117396156, volume = 1.473, speed = 1, from = 0.038, to = 0.154 }, -- Pistol Clip 2
			{ id = 9117396164, volume = 1.854, speed = 1, from = 0.864, to = 1.006 }, -- Pistol Clip 1
			{ id = 9117396464, volume = 1.482, speed = 1, from = 0.584, to = 0.69 }, -- Pistol Clip 3
		},
	} },
	-- (new) Kite: the slide
	GunSlide = { on = true, level = "Feedback", max = 2, layers = {
		{ -- pistol put together, metal
			{ id = 9116331540, volume = 4.291, speed = 1, from = 0.704, to = 1.06 }, -- Luger Pistol 6
			{ id = 9116331362, volume = 3.34, speed = 1, from = 0.68, to = 1.04 }, -- Luger Pistol 2
			{ id = 9117396464, volume = 1.444, speed = 1, from = 0.264, to = 0.65 }, -- Pistol Clip 3
		},
	} },
	-- Monsoon: one shell in (4 times)
	GunReloadHeavy = { on = true, level = "Feedback", max = 3, layers = {
		{ -- 12 gauge, small metal clicks
			{ id = 9112912000, volume = 2.736, speed = 1, from = 0, to = 0.17 }, -- 12 Gauge Shotgun 6
			{ id = 9112911339, volume = 1.867, speed = 1, from = 0, to = 0.184 }, -- 12 Gauge Shotgun 11
			{ id = 9112910934, volume = 1.76, speed = 1, from = 0, to = 0.184 }, -- 12 Gauge Shotgun 5
			{ id = 9112911365, volume = 1.831, speed = 1, from = 0.006, to = 0.19 }, -- 12 Gauge Shotgun 10
		},
	} },
	-- Monsoon: back and forward
	GunPump = { on = true, level = "Feedback", max = 2, layers = {
		{ -- 12 gauge, quick pump
			{ id = 9112913564, volume = 2.915, speed = 1, from = 0, to = 0.368 }, -- 12 Gauge Shotgun 9
			{ id = 9112913483, volume = 2.984, speed = 1, from = 0, to = 0.368 }, -- 12 Gauge Shotgun 8
			{ id = 9112913305, volume = 3.143, speed = 1, from = 0.012, to = 0.38 }, -- 12 Gauge Shotgun 5
			{ id = 9112913280, volume = 3.083, speed = 1, from = 0, to = 0.366 }, -- 12 Gauge Shotgun 4
			{ id = 9112913486, volume = 2.938, speed = 1, from = 0, to = 0.346 }, -- 12 Gauge Shotgun 7
		},
	} },
	-- Cicada: the long magazine out
	GunReloadFast = { on = true, level = "Feedback", max = 2, layers = {
		{ -- MP 40, cocking and loading
			{ id = 9116344663, volume = 4.552, speed = 1, from = 0, to = 0.23 }, -- Machine Gun 4
			{ id = 9116344985, volume = 4.49, speed = 1, from = 0, to = 0.132 }, -- Machine Gun 10
			{ id = 9116344869, volume = 6.859, speed = 1, from = 0, to = 0.2 }, -- Machine Gun 7
		},
	} },
	-- (new) Cicada: a new one in
	GunMagInFast = { on = true, level = "Feedback", max = 2, layers = {
		{ -- MP 40, cocking and loading
			{ id = 9116344993, volume = 4.401, speed = 1, from = 0.142, to = 0.24 }, -- Machine Gun 9
			{ id = 9116344869, volume = 4.246, speed = 1, from = 0.418, to = 0.512 }, -- Machine Gun 7
			{ id = 9116345318, volume = 3.933, speed = 1, from = 0.954, to = 1.12 }, -- Machine Gun 16
		},
	} },
	-- (new) Cicada: the bolt
	GunBoltFast = { on = true, level = "Feedback", max = 2, layers = {
		{ -- MP 40, cocking
			{ id = 9116344412, volume = 4.533, speed = 1, from = 0.242, to = 0.45 }, -- Machine Gun 1
			{ id = 9116344648, volume = 4.94, speed = 1, from = 0.278, to = 0.378 }, -- Machine Gun 3
			{ id = 9116345181, volume = 3.907, speed = 1, from = 1.346, to = 1.47 }, -- Machine Gun 14
		},
	} },
	-- Padauk: the curved magazine out
	GunReloadFar = { on = true, level = "Feedback", max = 2, layers = {
		{ -- AK-47, clip handling
			{ id = 9116347612, volume = 0.453, speed = 1, from = 0.202, to = 0.364 }, -- Machine Gun 11
			{ id = 9116347793, volume = 0.668, speed = 1, from = 0.348, to = 0.6 }, -- Machine Gun 16
			{ id = 9116347641, volume = 0.845, speed = 1, from = 1.768, to = 1.9 }, -- Machine Gun 12
		},
	} },
	-- (new) Padauk: a new one in
	GunMagInFar = { on = true, level = "Feedback", max = 2, layers = {
		{ -- AK-47, clip handling
			{ id = 9116348211, volume = 0.433, speed = 1, from = 0.458, to = 0.7 }, -- Machine Gun 22
			{ id = 9116347811, volume = 0.855, speed = 1, from = 0.72, to = 0.9 }, -- Machine Gun 15
			{ id = 9116348209, volume = 0.745, speed = 1, from = 1.078, to = 1.222 }, -- Machine Gun 20
		},
	} },
	-- (new) Padauk: the bolt, back and forward
	GunBoltFar = { on = true, level = "Feedback", max = 2, layers = {
		{ -- AK-47, loading
			{ id = 9116346810, volume = 1.079, speed = 1, from = 0.386, to = 0.8 }, -- Machine Gun 1
			{ id = 9116347218, volume = 1.066, speed = 1, from = 0.224, to = 0.6 }, -- Machine Gun 5
			{ id = 9116348209, volume = 0.383, speed = 1, from = 1.484, to = 1.614 }, -- Machine Gun 20
		},
	} },
	-- (new) the trigger, nothing in it
	GunEmpty = { on = true, level = "Feedback", max = 1, gap = 0.25, layers = {
		{ -- single metal clicks of guns
			{ id = 9117396968, volume = 2.378, speed = 1, from = 0, to = 0.108 }, -- Pistol Handling 7
			{ id = 9117396777, volume = 2.457, speed = 1, from = 0, to = 0.11 }, -- Pistol Handling 4
			{ id = 9116348217, volume = 0.432, speed = 1, from = 1.092, to = 1.182 }, -- Machine Gun 21
		},
	} },
	-- the pistol, the stun gun
	GunDraw = { on = true, level = "Feedback", max = 2, layers = {
		{ -- pistol out of a holster
			{ id = 9114701864, volume = 0.447, speed = 1, from = 0.06, to = 0.474 }, -- Gun From Holster 1
			{ id = 9114701872, volume = 0.76, speed = 1, from = 0.618, to = 1.032 }, -- Gun From Holster 2
			{ id = 9114704545, volume = 1.517, speed = 1, from = 0.796, to = 1.042 }, -- Gun Holster 2
			{ id = 9114704546, volume = 3.115, speed = 1, from = 3.106, to = 3.236 }, -- Gun Holster 1
		},
	} },
	-- (new) the three big ones
	GunDrawLong = { on = true, level = "Feedback", max = 2, layers = {
		{ -- long gun picked up
			{ id = 9116362330, volume = 4.283, speed = 1, from = 0.084, to = 0.636 }, -- Machine Gun Movement 1
			{ id = 9116362481, volume = 0.787, speed = 1, from = 0.426, to = 0.9 }, -- Machine Gun Movement 2
			{ id = 9119115164, volume = 3.754, speed = 1, from = 0, to = 0.454 }, -- Shotgun Handle 2
		},
	} },
	-- (28 Dec) another gun picked from the rack: the same hands
	GunRack = { on = true, level = "Feedback", max = 2, layers = {
		{ -- long gun picked up
			{ id = 9116362330, volume = 4.283, speed = 1, from = 0.084, to = 0.636 }, -- Machine Gun Movement 1
			{ id = 9116362481, volume = 0.787, speed = 1, from = 0.426, to = 0.9 }, -- Machine Gun Movement 2
			{ id = 9119115164, volume = 3.754, speed = 1, from = 0, to = 0.454 }, -- Shotgun Handle 2
		},
	} },
	-- (new) a brass case on concrete
	GunShell = { on = true, level = "Feedback", max = 2, gap = 0.18, ear = 60, near = 6, layers = {
		{ -- .45 cartridge on concrete
			{ id = 9113631437, volume = 1.51, speed = 1, from = 0, to = 0.368 }, -- Bullet Drops 9
			{ id = 9113631069, volume = 1.176, speed = 1, from = 0, to = 0.368 }, -- Bullet Drops 2
			{ id = 9113630936, volume = 0.627, speed = 1, from = 0, to = 0.368 }, -- Bullet Drops 1
			{ id = 9113631587, volume = 2.429, speed = 1, from = 0, to = 0.368 }, -- Bullet Drops 13
			{ id = 9113631209, volume = 0.871, speed = 1, from = 0, to = 0.368 }, -- Bullet Drops 6
		},
	} },
	-- (new) a shotgun shell on the ground
	GunShellHeavy = { on = true, level = "Feedback", max = 2, ear = 60, near = 6, layers = {
		{ -- shotgun shells dropped, on wood
			{ id = 9119117307, volume = 9.454, speed = 1, from = 1.374, to = 1.6 }, -- Shotgun Shells 15
			{ id = 9119117307, volume = 8.648, speed = 1, from = 0.948, to = 1.2 }, -- Shotgun Shells 15
			{ id = 9119116176, volume = 2.774, speed = 1, from = 0.564, to = 0.84 }, -- Shotgun Shells 1
		},
	} },
	-- a pop of gas, then the current
	StunShot = { on = true, level = "Feedback", max = 2, ear = 140, roles = { "snap", "body", "thump" }, layers = {
		{ -- snap: a pop, air stapler
			{ id = 9113075128, volume = 1.999, speed = 1.1, from = 0.079, to = 0.221 }, -- Air Stapler Gun 1
			{ id = 9113075143, volume = 2.665, speed = 1.1, from = 0.095, to = 0.237 }, -- Air Stapler Gun 2
			{ id = 9113075139, volume = 2.882, speed = 1.1, from = 0.093, to = 0.235 }, -- Air Stapler Gun 3
		},
		{ -- body: the current, electric zaps
			{ id = 9114277338, volume = 0.999, speed = 1, from = 0.136, to = 0.458 }, -- Electric Zaps 4
			{ id = 9114277402, volume = 0.905, speed = 1, from = 0.147, to = 0.469 }, -- Electric Zaps 6
			{ id = 9114277623, volume = 1.066, speed = 1, from = 0.14, to = 0.462 }, -- Electric Zaps 8
		},
		{ -- sub thump: the push of the gas, a small deep boom
			{ id = 9113551983, volume = 0.334, speed = 1.2, from = 0.004, to = 0.159 }, -- Boom Thump Rattling Impacts Light Crunch 4
			{ id = 9113551773, volume = 0.364, speed = 1.2, from = 0.011, to = 0.166 }, -- Boom Thump Rattling Impacts Light Crunch 1
			{ id = 9113551901, volume = 0.39, speed = 1.2, from = 0.012, to = 0.167 }, -- Boom Thump Rattling Impacts Light Crunch 3
		},
	} },
	-- the darts hold
	StunHit = { on = true, level = "Feedback", max = 2, ear = 140, roles = { "impact", "signature", "texture", "spray" }, layers = {
		{ -- impact: two darts stick, a staple gun into wood
			{ id = 9119579178, volume = 0.697, speed = 1, from = 0.2, to = 0.329 }, -- Staple Gun 1
			{ id = 9119577909, volume = 1.255, speed = 1, from = 0.054, to = 0.168 }, -- Staple Gun 2
			{ id = 9119578188, volume = 1.189, speed = 1, from = 0.051, to = 0.17 }, -- Staple Gun 3
			{ id = 9119578642, volume = 0.933, speed = 1, from = 0.075, to = 0.2 }, -- Staple Gun 10
		},
		{ -- signature: an arc that ticks 20 times a second
			{ id = 9114237487, volume = 1.812, speed = 1, from = 0.664, to = 1.124 }, -- Electric Arcing 4
			{ id = 9114237705, volume = 2.903, speed = 1, from = 0.827, to = 1.287 }, -- Electric Arcing 6
			{ id = 9114237693, volume = 3.814, speed = 1, from = 0.459, to = 0.919 }, -- Electric Arcing 5
		},
		{ -- texture: electric zaps
			{ id = 9114277235, volume = 0.791, speed = 1, from = 0.085, to = 0.453 }, -- Electric Zaps 2
			{ id = 9114277239, volume = 0.919, speed = 1, from = 0.104, to = 0.472 }, -- Electric Zaps 3
			{ id = 9114277528, volume = 0.611, speed = 1, from = 0.129, to = 0.497 }, -- Electric Zaps 7
		},
		{ -- spray: sparks, static
			{ id = 9114247527, volume = 1.102, speed = 1, from = 0.001, to = 0.259 }, -- Electricity Static 23
			{ id = 9114246999, volume = 1.174, speed = 1, from = 0.003, to = 0.261 }, -- Electricity Static 14
			{ id = 9114246407, volume = 1.121, speed = 1, from = 0.195, to = 0.453 }, -- Electricity Static 3
		},
	} },
	-- the crackle, 2 s, never a loop
	StunSparks = { on = true, level = "Feedback", max = 3, ear = 90, layers = {
		{ -- Tesla coil, stuttering arcs
			{ id = 9119992547, volume = 1.423, speed = 1, from = 0.09, to = 2.16 }, -- Tesla Coil 1
			{ id = 9119992534, volume = 1.311, speed = 1, from = 0.064, to = 2.134 }, -- Tesla Coil 2
			{ id = 9119992841, volume = 1.572, speed = 1, from = 3.194, to = 5.264 }, -- Tesla Coil 5
		},
	} },
	-- a new cartridge goes in
	StunLoad = { on = true, level = "Feedback", max = 1, layers = {
		{ -- nail gun, click and a breath of air
			{ id = 9117048518, volume = 1.467, speed = 1, from = 0.032, to = 0.29 }, -- Nail Gun Clicking 1
			{ id = 9117048600, volume = 0.933, speed = 1, from = 0.046, to = 0.304 }, -- Nail Gun Clicking 2
			{ id = 9117048602, volume = 1.243, speed = 1, from = 0.062, to = 0.32 }, -- Nail Gun Clicking 3
		},
	} },
	-- it sits: ready
	StunReady = { on = true, level = "Feedback", max = 1, layers = {
		{ -- metal slide, dull
			{ id = 9116341721, volume = 3.506, speed = 1, from = 0, to = 0.16 }, -- Machine Gun 7
			{ id = 9116342634, volume = 3.723, speed = 1, from = 0, to = 0.202 }, -- Machine Gun 18
			{ id = 9116341553, volume = 4.357, speed = 1, from = 0, to = 0.188 }, -- Machine Gun 3
		},
	} },
	-- a click, nothing happens
	StunSafe = { on = true, level = "Feedback", max = 1, gap = 0.3, layers = {
		{ -- gun metal, one click
			{ id = 9116342509, volume = 2.599, speed = 1, from = 0, to = 0.092 }, -- Machine Gun 17
			{ id = 9117396777, volume = 2.113, speed = 1, from = 0, to = 0.092 }, -- Pistol Handling 4
			{ id = 9117396968, volume = 2.045, speed = 1, from = 0, to = 0.092 }, -- Pistol Handling 7
		},
	} },
	-- they come out: a light rattle
	CuffsDraw = { on = true, level = "Feedback", max = 2, ear = 60, layers = {
		{ -- handcuffs, rattle
			{ id = 9114764854, volume = 1.119, speed = 1, from = 0, to = 0.19 }, -- Handcuff Movement 28
			{ id = 9114764317, volume = 1.725, speed = 1, from = 0.002, to = 0.244 }, -- Handcuff Movement 17
			{ id = 9114764307, volume = 2.725, speed = 1, from = 0.002, to = 0.222 }, -- Handcuff Movement 16
		},
	} },
	-- round his wrists: the ratchet
	CuffsClick = { on = true, level = "Feedback", max = 2, ear = 110, layers = {
		{ -- handcuffs, ratchet
			{ id = 9114764696, volume = 3.72, speed = 1, from = 0.62, to = 1.05 }, -- Handcuff Movement 26
			{ id = 9114764571, volume = 2.224, speed = 1, from = 0, to = 0.26 }, -- Handcuff Movement 23
			{ id = 9114763707, volume = 6.68, speed = 1, from = 0, to = 0.442 }, -- Handcuff Movement 5
			{ id = 9114763714, volume = 6.258, speed = 1, from = 0.168, to = 0.45 }, -- Handcuff Movement 6
		},
	} },
	-- shut
	CuffsLock = { on = true, level = "Key", max = 1, ear = 110, layers = {
		{ -- handcuffs, closing click
			{ id = 9114764147, volume = 3.934, speed = 1, from = 0, to = 0.23 }, -- Handcuff Movement 15
			{ id = 9114763844, volume = 3.166, speed = 1, from = 0, to = 0.178 }, -- Handcuff Movement 9
			{ id = 9114764573, volume = 4.377, speed = 1, from = 0, to = 0.14 }, -- Handcuff Movement 24
		},
		{ -- ratchet, the last teeth
			{ id = 9114764696, volume = 3.541, speed = 1, from = 0.826, to = 1.05 }, -- Handcuff Movement 26
			{ id = 9114764571, volume = 1.592, speed = 1, from = 0.06, to = 0.26 }, -- Handcuff Movement 23
			{ id = 9114763574, volume = 3.453, speed = 1, from = 0.47, to = 0.72 }, -- Handcuff Movement 2
		},
	} },
	-- nobody there: steel on steel
	CuffsSlip = { on = true, level = "Feedback", max = 2, ear = 60, layers = {
		{ -- handcuffs, short rattle
			{ id = 9114764148, volume = 3.496, speed = 1, from = 0, to = 0.162 }, -- Handcuff Movement 13
			{ id = 9114763994, volume = 3.373, speed = 1, from = 0.042, to = 0.26 }, -- Handcuff Movement 12
			{ id = 9114763696, volume = 2.561, speed = 1, from = 0.08, to = 0.28 }, -- Handcuff Movement 4
		},
	} },
} :: { [string]: any }

-- tests: "old" = everything as before, "new" = the whole bank, also what is switched off; nil = as the switches say
local forced: string? = nil
function SoundBank.force(which: string?)
	forced = which
end

function SoundBank.get(key: string): any
	local e = SoundBank.Events[key]
	return if e and forced ~= "old" and (forced == "new" or (SoundBank.On and e.on ~= false)) then e else nil
end

return SoundBank
