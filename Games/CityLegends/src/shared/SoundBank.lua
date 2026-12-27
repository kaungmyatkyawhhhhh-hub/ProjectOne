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
	GunLight = { on = true, level = "Feedback", max = 6, ear = 260, layers = {
		{ -- snap
			{ id = 9113852799, volume = 1.585, speed = 1.25, from = 0, to = 0.138 }, -- Colt 22 Revolver 6
			{ id = 9113612424, volume = 8.318, speed = 1.1, from = 0.028, to = 0.149 }, -- Buggy Whip Quick Swish Crack 2
			{ id = 9113612888, volume = 9.226, speed = 1.1, from = 0.028, to = 0.149 }, -- Buggy Whip Quick Swish Crack 11
		},
		{ -- body: cloth of a kite
			{ id = 9113818686, volume = 1.259, speed = 1.15, from = 0.052, to = 0.16 }, -- Cloth Flap 8
			{ id = 9113818802, volume = 1.216, speed = 1.15, from = 0.022, to = 0.136 }, -- Cloth Flap 9
		},
		{ -- thump
			{ id = 9120370628, volume = 1, speed = 0.95, from = 0.018, to = 0.193 }, -- Vehicle Door Bump Slamming Metal Door 1
			{ id = 9120370865, volume = 1.059, speed = 0.95, from = 0.122, to = 0.297 }, -- Vehicle Door Bump Slamming Metal Door 3
		},
	} },
	GunHeavy = { on = true, level = "Feedback", max = 4, ear = 320, layers = {
		{ -- snap
			{ id = 9112912106, volume = 2.042, speed = 0.95, from = 0.194, to = 0.369 }, -- 12 Gauge Shotgun 1
			{ id = 9120660402, volume = 2.042, speed = 0.8, from = 0.536, to = 0.683 }, -- Whip Cracks 3
		},
		{ -- body: thunder
			{ id = 9120016021, volume = 1.995, speed = 1.1, from = 0.548, to = 1.307 }, -- Thunder Cracks Big Rumbling Blasts Booming 2
			{ id = 9120016256, volume = 1.622, speed = 1.1, from = 1.034, to = 1.793 }, -- Thunder Cracks Big Rumbling Blasts Booming 3
			{ id = 9120502958, volume = 1.135, speed = 1.1, from = 0.514, to = 1.273 }, -- Water Burst Boom Blast Hissing Spray 1
		},
		{ -- thump
			{ id = 9120017068, volume = 2.723, speed = 0.9, from = 1.132, to = 1.629 }, -- Thunder Distant Boom Thud Rapid Hits 4
			{ id = 9120016738, volume = 5.957, speed = 0.9, from = 0.884, to = 1.381 }, -- Thunder Distant Boom Thud Rapid Hits 2
		},
	} },
	GunHitLight = { on = true, level = "Feedback", max = 6, ear = 260, layers = {
		{ -- impact
			{ id = 9118168962, volume = 1.622, speed = 1.1, from = 0.184, to = 0.468 }, -- Ricochet Metal 5
			{ id = 9118168610, volume = 1.66, speed = 1.1, from = 0.184, to = 0.632 }, -- Ricochet Metal 2
			{ id = 9118168612, volume = 1.841, speed = 1.1, from = 0.184, to = 0.639 }, -- Ricochet Metal 1
		},
		{ -- signature: the string snaps
			{ id = 9126161628, volume = 1.698, speed = 1.2, from = 0.048, to = 0.146 }, -- Violin String Pluck Single Notes Some Muted 
			{ id = 9126162699, volume = 2.138, speed = 1.2, from = 0.042, to = 0.12 }, -- Violin String Pluck Single Notes Some Muted 
			{ id = 9126162411, volume = 1.514, speed = 1.2, from = 0, to = 0.112 }, -- Violin String Pluck Single Notes Some Muted 
		},
		{ -- texture: paper tears
			{ id = 9125724621, volume = 0.617, speed = 1.15, from = 0.07, to = 0.493 }, -- Paper Tear Fast Harsh Rip Rustling Movement 
		},
		{ -- spray
			{ id = 9116557113, volume = 1.641, speed = 1.15, from = 0.186, to = 0.598 }, -- Metal Debris 3
		},
	} },
	GunHitHeavy = { on = true, level = "Feedback", max = 4, ear = 320, layers = {
		{ -- impact
			{ id = 9116673944, volume = 0.653, speed = 0.9, from = 0.014, to = 0.676 }, -- Metal Impact Heavy Clunking Hits Scraping 4
			{ id = 9116673771, volume = 0.596, speed = 0.9, from = 0, to = 0.662 }, -- Metal Impact Heavy Clunking Hits Scraping 2
			{ id = 9116673678, volume = 0.589, speed = 0.9, from = 0.002, to = 0.664 }, -- Metal Impact Heavy Clunking Hits Scraping 1
		},
		{ -- signature: a big splash
			{ id = 9117940443, volume = 4.074, speed = 0.95, from = 0, to = 1.136 }, -- Puddle Impact Big Puddle Splash Footsteps 4
			{ id = 9117823374, volume = 2.57, speed = 0.95, from = 0.098, to = 1.234 }, -- Pool Jumps Splashes Water Impact Swimming 4
		},
		{ -- texture
			{ id = 9125703168, volume = 4.571, speed = 1, from = 0, to = 0.644 }, -- Mud Puddle Splash Shallow Water Impacts Hits
			{ id = 9125702803, volume = 2.786, speed = 1, from = 0, to = 0.644 }, -- Mud Puddle Splash Shallow Water Impacts Hits
			{ id = 9125702687, volume = 3.388, speed = 1, from = 0, to = 0.644 }, -- Mud Puddle Splash Shallow Water Impacts Hits
		},
		{ -- spray
			{ id = 9126201048, volume = 1.841, speed = 1.1, from = 0.062, to = 0.72 }, -- Water Spray Snakes Spluttery Hose Water Dirt
			{ id = 9120591425, volume = 1.479, speed = 1.1, from = 0.272, to = 1.284 }, -- Water Spray 2
		},
	} },
	GunReload = { on = true, level = "Feedback", layers = {
		{ -- click
			{ id = 9117396156, volume = 1.413, speed = 1.05, from = 0.038, to = 0.128 }, -- Pistol Clip 2
			{ id = 9117396530, volume = 4.121, speed = 1.05, from = 0.012, to = 0.688 }, -- Pistol Handling 1
			{ id = 9117396164, volume = 2.541, speed = 1.05, from = 0.864, to = 1.296 }, -- Pistol Clip 1
		},
	} },
	GunReloadHeavy = { on = true, level = "Feedback", layers = {
		{ -- pump
			{ id = 9112913564, volume = 2.213, speed = 0.95, from = 0, to = 0.342 }, -- 12 Gauge Shotgun 9
			{ id = 9112913483, volume = 2.541, speed = 0.95, from = 0, to = 0.342 }, -- 12 Gauge Shotgun 8
		},
	} },
	RobStart = { on = true, level = "Key", layers = {
		{ -- zip
			{ id = 9113260699, volume = 0.582, speed = 1, from = 0.038, to = 0.756 }, -- Bag Zipper From Nylon Bag Backpack Luggage 1
			{ id = 9113260462, volume = 0.708, speed = 1, from = 0.18, to = 1.192 }, -- Bag Zipper From Cloth School Bag 10
		},
	} },
	RobNote = { on = false, level = "Feedback", max = 4, tune = 0.2, layers = {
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
	RobCash = { on = false, level = "Feedback", max = 4, layers = {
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
	RobTruckHit = { on = false, level = "Feedback", layers = {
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
			{ id = 9113019386, volume = 2.163, speed = 1, from = 0.146, to = 0.346 }, -- 2007 Dodge Charger Horn Honking 9
			{ id = 9113019382, volume = 2.138, speed = 1, from = 0.01, to = 0.196 }, -- 2007 Dodge Charger Horn Honking 7
			{ id = 9113465104, volume = 1.698, speed = 1, from = 0.462, to = 0.968 }, -- Bmw M32002 1
		},
	} },
	HornBus = { on = true, level = "Feedback", ear = 200, tune = true, layers = {
		{ -- horn
			{ id = 9114661361, volume = 0.832, speed = 1, from = 0.114, to = 0.95 }, -- Greyhound Bus Horn Honks Short Long 2
			{ id = 9114661388, volume = 0.841, speed = 1, from = 0.034, to = 0.93 }, -- Greyhound Bus Horn Honks Short Long 4
			{ id = 9114661549, volume = 0.684, speed = 1, from = 0.154, to = 0.83 }, -- Greyhound Bus Horn Honks Short Long 5
			{ id = 9114661198, volume = 0.851, speed = 1, from = 0.034, to = 0.73 }, -- Greyhound Bus Horn Honks Short Long 1
		},
	} },
	UICash = { on = false, level = "Feedback", max = 2, layers = {
		{ -- notes
			{ id = 9125722939, volume = 1.413, speed = 1, from = 0.448, to = 0.954 }, -- Paper Movement Cu Handling Grabs Flips Wavin
			{ id = 9125722225, volume = 1.585, speed = 1, from = 0.276, to = 0.782 }, -- Paper Movement Cu Handling Grabs Flips Wavin
		},
		{ -- coin
			{ id = 9117245322, volume = 0.851, speed = 1, from = 1.43, to = 1.89 }, -- Pay Phone Dropping Nickels Into Coin Slot 1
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
	-- bank>>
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
