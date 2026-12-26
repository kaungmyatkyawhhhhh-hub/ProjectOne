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
		tune = true: keeps the pitch the game asks for (a horn, a melody, RobTick: the vault wheel tells by its pitch),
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
	GunLight = { -- Kite, three shots a second: every layer ends within 0.25 s
		on = false, level = "Feedback", gain = 2, ear = 300,
		layers = {
			{ -- snap
				{ id = 9113612424, volume = 0.4, speed = 1.1, to = 0.12 }, -- Buggy Whip Quick Swish Crack 2
				{ id = 9113612888, volume = 0.4, speed = 1.1, to = 0.12 }, -- Buggy Whip Quick Swish Crack 11
				{ id = 9113852799, volume = 0.3, speed = 1.25, to = 0.1 }, -- Colt 22 Revolver 6
			},
			{ -- body
				{ id = 9113818686, volume = 0.55, speed = 1.15, to = 0.22 }, -- Cloth Flap 8
				{ id = 9113818802, volume = 0.55, speed = 1.15, to = 0.22 }, -- Cloth Flap 9
				{ id = 9114387844, volume = 0.45, speed = 1.2, to = 0.22 }, -- Fax Paper Flutter 45
			},
			{ -- sub
				{ id = 9113819607, volume = 0.45, speed = 0.8, to = 0.18 }, -- Cloth Flap 9
				{ id = 9113819490, volume = 0.45, speed = 0.8, to = 0.18 }, -- Cloth Flap 6
				{ id = 9113343286, volume = 0.35, to = 0.2 }, -- Bass Drum Various Hits 3
			},
		},
	},
	GunHeavy = { -- Monsoon
		on = false, level = "Feedback", gain = 1.33, ear = 400,
		layers = {
			{ -- snap
				{ id = 9112912106, volume = 0.5, speed = 0.95, to = 0.18 }, -- 12 Gauge Shotgun 1
				{ id = 9112912191, volume = 0.5, speed = 0.95, to = 0.18 }, -- 12 Gauge Shotgun 2
				{ id = 9120660402, volume = 0.4, speed = 0.8, to = 0.18 }, -- Whip Cracks 3
			},
			{ -- body
				{ id = 9120016021, volume = 0.6, speed = 1.1, to = 0.9 }, -- Thunder Cracks Big Rumbling Blasts Booming 2
				{ id = 9120016256, volume = 0.6, speed = 1.1, to = 0.9 }, -- Thunder Cracks Big Rumbling Blasts Booming 3
				{ id = 9120502958, volume = 0.5, speed = 0.95, to = 0.8 }, -- Water Burst Boom Blast Hissing Spray 1
			},
			{ -- sub
				{ id = 9120017068, volume = 0.5, speed = 0.9, to = 0.8 }, -- Thunder Distant Boom Thud Rapid Hits 4
				{ id = 9120016738, volume = 0.5, speed = 0.9, to = 0.8 }, -- Thunder Distant Boom Thud Rapid Hits 2
				{ id = 9113343286, volume = 0.45, speed = 0.8, to = 0.7 }, -- Bass Drum Various Hits 3
			},
		},
	},
	GunHitLight = {
		on = false, level = "Feedback", gain = 1, ear = 200,
		layers = {
			{ -- impact
				{ id = 9118168962, volume = 0.5, speed = 1.1, to = 0.5 }, -- Ricochet Metal 5
				{ id = 9118168610, volume = 0.5, speed = 1.1, to = 0.5 }, -- Ricochet Metal 2
				{ id = 9118168612, volume = 0.5, speed = 1.1, to = 0.5 }, -- Ricochet Metal 1
			},
			{ -- signature
				{ id = 9126161628, volume = 0.35, speed = 1.2, to = 0.5 }, -- Violin String Pluck Single Notes Some Muted
				{ id = 9126162699, volume = 0.35, speed = 1.2, to = 0.5 }, -- Violin String Pluck Single Notes Some Muted
				{ id = 9126162411, volume = 0.35, speed = 1.2, to = 0.5 }, -- Violin String Pluck Single Notes Some Muted
			},
			{ -- texture
				{ id = 9114389045, volume = 0.3, speed = 1.1, to = 0.45 }, -- Fax Paper Flutter Single Sheet Passing By 19
				{ id = 9114388645, volume = 0.3, speed = 1.1, to = 0.45 }, -- Fax Paper Flutter Single Sheet Passing By 14
				{ id = 9125724621, volume = 0.22, speed = 1.15, to = 0.4 }, -- Paper Tear Fast Harsh Rip Rustling Movement
			},
			{ -- spray
				{ id = 9116557113, volume = 0.22, speed = 1.15, from = 0.05, to = 0.55 }, -- Metal Debris 3
				{ id = 9116558356, volume = 0.22, speed = 1.15, from = 0.05, to = 0.55 }, -- Metal Debris 21
				{ id = 9125691302, volume = 0.2, speed = 1.2, to = 0.5 }, -- Metal Taps Very Light Clinking Hits On Sheet
			},
		},
	},
	GunHitHeavy = {
		on = false, level = "Feedback", gain = 1, ear = 250,
		layers = {
			{ -- impact
				{ id = 9116673944, volume = 0.6, speed = 0.9, to = 0.9 }, -- Metal Impact Heavy Clunking Hits Scraping 4
				{ id = 9116673771, volume = 0.6, speed = 0.9, to = 0.9 }, -- Metal Impact Heavy Clunking Hits Scraping 2
				{ id = 9116673678, volume = 0.6, speed = 0.9, to = 1 }, -- Metal Impact Heavy Clunking Hits Scraping 1
			},
			{ -- signature
				{ id = 9117942473, volume = 0.45, speed = 0.95, to = 1.3 }, -- Puddle Impact Big Puddle Splash Footsteps 20
				{ id = 9117940443, volume = 0.45, speed = 0.95, to = 1.3 }, -- Puddle Impact Big Puddle Splash Footsteps 4
				{ id = 9117823374, volume = 0.4, speed = 0.9, to = 1.3 }, -- Pool Jumps Splashes Water Impact Swimming 4
				{ id = 9120016037, volume = 0.35, speed = 1.15, to = 1.3 }, -- Thunder Cracks Big Rumbling Blasts Booming 1
			},
			{ -- texture
				{ id = 9125703168, volume = 0.4, to = 0.7 }, -- Mud Puddle Splash Shallow Water Impacts Hits
				{ id = 9125702803, volume = 0.4, to = 0.8 }, -- Mud Puddle Splash Shallow Water Impacts Hits
				{ id = 9125702687, volume = 0.4, to = 0.8 }, -- Mud Puddle Splash Shallow Water Impacts Hits
			},
			{ -- spray
				{ id = 9126201048, volume = 0.28, speed = 1.1, to = 0.8 }, -- Water Spray Snakes Spluttery Hose Water Dirt
				{ id = 9119678270, volume = 0.25, speed = 1.1, to = 1.1 }, -- Surf Sweeteners High Pitch Water Sprays 9
				{ id = 9120591425, volume = 0.25, speed = 1.1, to = 1.1 }, -- Water Spray 2
			},
		},
	},
	GunReload = {
		on = false, level = "Feedback", gain = 2.5, max = 1,
		layers = {
			{ -- click
				{ id = 9117396156, volume = 0.4, speed = 1.05 }, -- Pistol Clip 2
				{ id = 9117396530, volume = 0.35 }, -- Pistol Handling 1
				{ id = 9117396164, volume = 0.35, speed = 1.1, to = 1.5 }, -- Pistol Clip 1
			},
		},
	},
	CrashLight = {
		on = false, level = "Feedback", gain = 2,
		layers = {
			{ -- main
				{ id = 9120370628, volume = 0.35, speed = 1.05, to = 0.9 }, -- Vehicle Door Bump Slamming Metal Door 1
				{ id = 9120370865, volume = 0.35, speed = 1.05, to = 0.9 }, -- Vehicle Door Bump Slamming Metal Door 3
				{ id = 9120888261, volume = 0.3, to = 1 }, -- Wood Hit Metal Board Impacts On Vehicle 5
			},
		},
	},
	CrashMedium = {
		on = false, level = "Feedback", gain = 1.5,
		layers = {
			{ -- main
				{ id = 9126268060, volume = 0.5, to = 1.2 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
				{ id = 9126268045, volume = 0.5, to = 1.2 }, -- Wood Hit Metal Board Impacts On Vehicle Fend
				{ id = 9114063800, volume = 0.5, to = 1.4 }, -- Destroying A Car Metal Dinging Hits 4
			},
		},
	},
	CrashHeavy = {
		on = false, level = "Feedback", gain = 1.1,
		layers = {
			{ -- main
				{ id = 9120368953, volume = 0.7 }, -- Vehicle Crash 1
				{ id = 9120369181, volume = 0.7 }, -- Vehicle Crash 2
				{ id = 9116546594, volume = 0.6, to = 2.6 }, -- Metal Crash 5
			},
		},
	},
	Scrape = { -- every half second while the car rubs a wall
		on = false, level = "Feedback", max = 2, gain = 1.5,
		layers = {
			{ -- main
				{ id = 9116893799, volume = 0.35, speed = 1.1, from = 0.4, to = 1.3 }, -- Metal Tank Scrape 3
				{ id = 9116814072, volume = 0.35, from = 0.2, to = 1.1 }, -- Metal Scrape 4
				{ id = 9116709512, volume = 0.35, to = 0.9 }, -- Metal Impacts And Scrapes 8
			},
		},
	},
	KnockPole = { -- a lamp or signal pole goes down (silent today)
		on = false, level = "Feedback", gain = 1.2,
		layers = {
			{ -- main
				{ id = 9116766399, volume = 0.5, speed = 0.85, to = 1.7 }, -- Metal Pole Impact With Wrench 7
				{ id = 9125681841, volume = 0.45, speed = 0.85, to = 1.6 }, -- Metal Pole Grabs Big Single Smacking Thunks
				{ id = 9125681862, volume = 0.45, speed = 0.85, to = 1.5 }, -- Metal Pole Grabs Big Single Smacking Thunks
			},
		},
	},
	Bump = { -- a car bumps a person
		on = false, level = "Feedback", gain = 1.5, ear = 90,
		layers = {
			{ -- main
				{ id = 9113819357, volume = 0.45, speed = 0.9, to = 0.6 }, -- Cloth Flap 5
				{ id = 9113819689, volume = 0.45, speed = 0.9, to = 0.7 }, -- Cloth Flap 12
				{ id = 9113821560, volume = 0.35, to = 0.7 }, -- Cloth Impact 2
			},
		},
	},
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
