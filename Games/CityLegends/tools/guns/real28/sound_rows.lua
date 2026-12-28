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
	GunLight = { on = true, level = "Feedback", max = 4, ear = 260, layers = {
		{ -- shot: 9 mm, close
			{ id = 9113028513, volume = 4.344, speed = 1, from = 0, to = 0.276 }, -- 9 Mm Gun Cu 2
			{ id = 9113029017, volume = 4.763, speed = 1, from = 0, to = 0.276 }, -- 9 Mm Gun Cu 8
			{ id = 9113028846, volume = 4.593, speed = 1, from = 0, to = 0.276 }, -- 9 Mm Gun Cu 7
			{ id = 9113028770, volume = 4.267, speed = 1, from = 0, to = 0.276 }, -- 9 Mm Gun Cu 5
			{ id = 9113028436, volume = 4.45, speed = 1, from = 0, to = 0.276 }, -- 9 Mm Gun Cu 1
		},
		{ -- street: 9 mm Beretta heard from far, only its echo
			{ id = 9114692962, volume = 0.443, speed = 1, from = 0.324, to = 0.692 }, -- Gun 9 Mm Beretta 302
			{ id = 9114692719, volume = 0.399, speed = 1, from = 0.084, to = 0.452 }, -- Gun 9 Mm Beretta 102
			{ id = 9114692761, volume = 0.432, speed = 1, from = 0.084, to = 0.452 }, -- Gun 9 Mm Beretta 202
		},
	} },
	-- Monsoon: a 12 gauge
	GunHeavy = { on = true, level = "Feedback", max = 3, ear = 320, layers = {
		{ -- shot: 12 gauge, straight at the microphone
			{ id = 9112912379, volume = 2.459, speed = 1, from = 0, to = 0.46 }, -- 12 Gauge Shotgun 101
			{ id = 9112912936, volume = 2.678, speed = 1, from = 0.004, to = 0.464 }, -- 12 Gauge Shotgun 101
			{ id = 9112912844, volume = 2.436, speed = 1, from = 0, to = 0.46 }, -- 12 Gauge Shotgun 301
		},
		{ -- street: the same gun thrown back by walls, its echo
			{ id = 9112912621, volume = 1.349, speed = 1, from = 0.088, to = 0.778 }, -- 12 Gauge Shotgun 102
			{ id = 9112912848, volume = 1.2, speed = 1, from = 0.098, to = 0.788 }, -- 12 Gauge Shotgun 302
			{ id = 9112912731, volume = 1.185, speed = 1, from = 2.888, to = 3.578 }, -- 12 Gauge Shotgun 202
		},
	} },
	-- Cicada: last rounds of real bursts, so nothing else is in them
	GunFast = { on = true, level = "Feedback", max = 4, ear = 290, layers = {
		{ -- crack: M-11, 9 mm
			{ id = 9116341181, volume = 1.421, speed = 1, from = 0.89, to = 1.01 }, -- Machine Gun 3
			{ id = 9116341076, volume = 1.422, speed = 1, from = 0.68, to = 0.8 }, -- Machine Gun 2
			{ id = 9116341103, volume = 1.427, speed = 1, from = 1.92, to = 2.04 }, -- Machine Gun 1
		},
		{ -- body: Mini Uzi, 9 mm
			{ id = 9114725672, volume = 0.383, speed = 1, from = 0.2, to = 0.31 }, -- Gun Short Automatic Fire Bursts 2
			{ id = 9114725775, volume = 0.419, speed = 1, from = 0.196, to = 0.306 }, -- Gun Short Automatic Fire Bursts 3
			{ id = 9114725780, volume = 0.412, speed = 1, from = 0.2, to = 0.31 }, -- Gun Short Automatic Fire Bursts 4
			{ id = 9114725778, volume = 0.406, speed = 1, from = 0.248, to = 0.358 }, -- Gun Short Automatic Fire Bursts 5
			{ id = 9114725964, volume = 0.37, speed = 1, from = 0.072, to = 0.182 }, -- Gun Short Automatic Fire Bursts 6
		},
	} },
	-- Padauk: an AK-47, single shots, then a long tail
	GunFar = { on = true, level = "Feedback", max = 3, ear = 320, layers = {
		{ -- shot: AK-47, close
			{ id = 9116337462, volume = 0.769, speed = 1, from = 0, to = 0.322 }, -- Machine Gun 6
			{ id = 9116337319, volume = 1.056, speed = 1, from = 0.002, to = 0.324 }, -- Machine Gun 4
			{ id = 9116337104, volume = 1.778, speed = 1, from = 0.002, to = 0.324 }, -- Machine Gun 1
			{ id = 9116337196, volume = 1.783, speed = 1, from = 0.002, to = 0.324 }, -- Machine Gun 2
			{ id = 9116343569, volume = 1.972, speed = 1, from = 0.002, to = 0.324 }, -- Machine Gun 4
		},
		{ -- tail: short-barrel rifle, only its echo
			{ id = 9113177553, volume = 1.575, speed = 1, from = 0.148, to = 0.7 }, -- Assault Rifle 2
			{ id = 9113177537, volume = 1.603, speed = 1, from = 0.148, to = 0.7 }, -- Assault Rifle 1
			{ id = 9113177561, volume = 1.527, speed = 1, from = 0.148, to = 0.7 }, -- Assault Rifle 3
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
	-- Kite: one bullet on metal
	GunHitLight = { on = true, level = "Feedback", max = 4, ear = 200, layers = {
		{ -- impact: bullet on metal
			{ id = 9118168612, volume = 1.529, speed = 1.05, from = 0.184, to = 0.474 }, -- Ricochet Metal 1
			{ id = 9118168610, volume = 1.683, speed = 1.05, from = 0.184, to = 0.474 }, -- Ricochet Metal 2
			{ id = 9118168962, volume = 1.661, speed = 1.05, from = 0.184, to = 0.474 }, -- Ricochet Metal 5
		},
		{ -- bits fall
			{ id = 9116557113, volume = 1.115, speed = 1.1, from = 0.186, to = 0.54 }, -- Metal Debris 3
			{ id = 9116559060, volume = 1.255, speed = 1.1, from = 0.332, to = 0.686 }, -- Metal Debris 29
			{ id = 9116557959, volume = 3.837, speed = 1.1, from = 0.542, to = 0.8 }, -- Metal Debris 15
		},
	} },
	-- Monsoon: a load of shot on metal
	GunHitHeavy = { on = true, level = "Feedback", max = 3, ear = 260, layers = {
		{ -- impact: heavy metal
			{ id = 9116673944, volume = 0.703, speed = 0.95, from = 0.014, to = 0.27 }, -- Metal Impact Heavy Clunking Hits Scraping 4
			{ id = 9116673771, volume = 1.05, speed = 0.95, from = 0, to = 0.27 }, -- Metal Impact Heavy Clunking Hits Scraping 2
			{ id = 9116673678, volume = 0.53, speed = 0.95, from = 0.002, to = 0.352 }, -- Metal Impact Heavy Clunking Hits Scraping 1
		},
		{ -- shot rings
			{ id = 9118168943, volume = 1.188, speed = 0.88, from = 0.184, to = 0.589 }, -- Ricochet Metal 4
			{ id = 9118168949, volume = 1.766, speed = 0.88, from = 0.184, to = 0.589 }, -- Ricochet Metal 3
			{ id = 9118168612, volume = 1.296, speed = 0.88, from = 0.184, to = 0.589 }, -- Ricochet Metal 1
		},
		{ -- bits fall
			{ id = 9116557113, volume = 1.984, speed = 1, from = 0.186, to = 0.6 }, -- Metal Debris 3
			{ id = 9116559060, volume = 2.231, speed = 1, from = 0.332, to = 0.746 }, -- Metal Debris 29
			{ id = 9116557959, volume = 6.823, speed = 1, from = 0.542, to = 0.8 }, -- Metal Debris 15
		},
	} },
	-- Cicada: small, over at once
	GunHitFast = { on = true, level = "Feedback", max = 3, ear = 200, layers = {
		{ -- impact: ricochet, dry
			{ id = 9118169272, volume = 1.252, speed = 1.06, from = 0.094, to = 0.24 }, -- Ricochet Reverberant 3
			{ id = 9118169263, volume = 1.466, speed = 1.06, from = 0.08, to = 0.226 }, -- Ricochet Reverberant 2
			{ id = 9118169504, volume = 0.978, speed = 1.06, from = 0.122, to = 0.268 }, -- Ricochet Reverberant 4
			{ id = 9118169505, volume = 1.145, speed = 1.06, from = 0.16, to = 0.306 }, -- Ricochet Reverberant 5
		},
	} },
	-- Padauk: a hard zing on metal
	GunHitFar = { on = true, level = "Feedback", max = 3, ear = 260, layers = {
		{ -- impact: sharp ricochet on metal
			{ id = 9113633916, volume = 0.935, speed = 1, from = 0.14, to = 0.554 }, -- Bullets Metallic 1
			{ id = 9113633912, volume = 0.974, speed = 1, from = 0.14, to = 0.554 }, -- Bullets Metallic 2
			{ id = 9113634070, volume = 0.764, speed = 1, from = 0.14, to = 0.554 }, -- Bullets Metallic 3
			{ id = 9113634065, volume = 0.726, speed = 1, from = 0.14, to = 0.554 }, -- Bullets Metallic 5
		},
		{ -- bits fall
			{ id = 9116557113, volume = 1.115, speed = 1, from = 0.186, to = 0.508 }, -- Metal Debris 3
			{ id = 9116559060, volume = 1.255, speed = 1, from = 0.332, to = 0.654 }, -- Metal Debris 29
			{ id = 9116557959, volume = 3.837, speed = 1, from = 0.542, to = 0.8 }, -- Metal Debris 15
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
	StunShot = { on = true, level = "Feedback", max = 2, ear = 140, layers = {
		{ -- pop: air stapler
			{ id = 9113075128, volume = 2.02, speed = 1.1, from = 0.062, to = 0.204 }, -- Air Stapler Gun 1
			{ id = 9113075143, volume = 2.671, speed = 1.1, from = 0.078, to = 0.22 }, -- Air Stapler Gun 2
			{ id = 9113075139, volume = 2.839, speed = 1.1, from = 0.076, to = 0.218 }, -- Air Stapler Gun 3
		},
		{ -- current: electric zaps
			{ id = 9114277338, volume = 0.998, speed = 1, from = 0.13, to = 0.452 }, -- Electric Zaps 4
			{ id = 9114277402, volume = 0.904, speed = 1, from = 0.142, to = 0.464 }, -- Electric Zaps 6
			{ id = 9114277623, volume = 1.065, speed = 1, from = 0.116, to = 0.438 }, -- Electric Zaps 8
		},
	} },
	-- the darts hold
	StunHit = { on = true, level = "Feedback", max = 2, ear = 140, layers = {
		{ -- electric zaps
			{ id = 9114277235, volume = 1.581, speed = 1, from = 0.08, to = 0.54 }, -- Electric Zaps 2
			{ id = 9114277239, volume = 1.836, speed = 1, from = 0.084, to = 0.5 }, -- Electric Zaps 3
			{ id = 9114277528, volume = 1.222, speed = 1, from = 0.124, to = 0.584 }, -- Electric Zaps 7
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
