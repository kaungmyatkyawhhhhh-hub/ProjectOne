-- sound_rows.lua (28 Dec 2026): the gun, stun gun and handcuff sounds, in the format of src/shared/SoundBank.lua. Proposal: src/ is untouched.
-- All real recordings from Pro Sound Effects on Roblox, by id. NOBODY HAS LISTENED YET: chosen by the library's own words and by measuring.
-- To put in: 1. take GunLight, GunHeavy, GunHitLight, GunHitHeavy, GunReload and GunReloadHeavy out of tools/sound/bank_events.json and run
--    python tools/sound/make_bank.py write   2. copy the rows below to just after "-- bank>>" in SoundBank.lua   3. the texts at the end
--    of this file (GunData and the few lines of code). Rows marked (new) stay silent until those lines are in.
-- volume: the layer's middle by the old rule (loudest 2 ms), then every take equally loud over 250 Hz (what a phone plays).
-- from / to: the bang itself, measured. Pitch 0.92 to 1.08: SoundPlay does it.
-- The table and the ids to listen to: vault "City Legends/Guns against the real ones/sounds.md"
return {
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
}

--[[
===== GunData.lua, as text (add to each gun's line; nothing is taken away) =====
kite     away = "GunLightAway", shell = "GunShell",      steps = { { 0.55, "GunMagIn" }, { 0.95, "GunSlide" } }
monsoon  away = "GunHeavyAway", shell = "GunShellHeavy", drawn = "GunDrawLong",
         steps = { { 0.45, "GunReloadHeavy" }, { 0.9, "GunReloadHeavy" }, { 1.35, "GunReloadHeavy" }, { 1.8, "GunPump" } }
cicada   away = "GunFastAway",  shell = "GunShell",      drawn = "GunDrawLong", tail = "GunFastTail",
         steps = { { 0.8, "GunMagInFast" }, { 1.4, "GunBoltFast" } }
padauk   away = "GunFarAway",   shell = "GunShell",      drawn = "GunDrawLong",
         steps = { { 1.0, "GunMagInFar" }, { 1.75, "GunBoltFar" } }
shot, hit and load keep their names. load is the first step (the magazine out, the first shell), steps are seconds after it.

===== GunsClient.lua, the lines that make the new rows heard (not run in a Play) =====
1. looks(): the shot from far away. Instead of `local shot = gun.shot`:
	local cam = workspace.CurrentCamera.CFrame.Position
	local shot = if who ~= player and gun.away and (cam - from).Magnitude > 110 and SoundPlay.has(gun.away) then gun.away else gun.shot
2. looks(), after the shot: the shell, and the street after a burst of the Cicada
	if gun.shell and who == player then
		task.delay(0.5, SoundPlay.play, gun.shell, 1)
	end
	if gun.tail then
		local mine = os.clock()
		lastShot[who] = mine -- (local lastShot: { [Player]: number } = {} above looks)
		task.delay(gun.gap * 1.5, function()
			if lastShot[who] == mine then
				lastShot[who] = nil
				SoundPlay.play(gun.tail, gun.volume, 1, at)
			end
		end)
	end
3. The two places that play gun.load (fire at 0 bullets, and reload()), after it:
	for _, step in gun.steps or {} do -- (in reload(): G.Guns[id].steps)
		task.delay(step[1], function()
			if gunOut() == id then
				SoundPlay.play(step[2], 0.4)
			end
		end)
	end
4. The empty click, where fire stops because it is loading (once a press, not while the finger stays down):
	if t < (readyAt[id] or 0) then SoundPlay.play("GunEmpty", 0.4) end
5. cycle(), out: `"GunDraw"` becomes `G.Guns[id].drawn or "GunDraw"`
6. What a shot that hits no target hits (own shots only; `hit` is the raycast fire already makes):
	local GLASS = { [Enum.Material.Glass] = true }
	local METAL = { [Enum.Material.Metal] = true, [Enum.Material.DiamondPlate] = true, [Enum.Material.CorrodedMetal] = true }
	if hit and not gun.stun then
		SoundPlay.play(if GLASS[hit.Material] then "GunOnGlass" elseif METAL[hit.Material] then "GunOnMetal" else "GunOnWall", 0.5, 1, hit.Position)
	end
]]
