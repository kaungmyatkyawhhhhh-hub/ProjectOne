--!strict
-- What makes the dashboards live (27 Dec 2026): the picture ids, where every warning lamp sits, which cars really sweep
-- their needles, how each digital dash wakes up, and whether the dash is switched on. DashGauges/LiveCluster.lua draws it;
-- DashGauges/LiveArt.lua (made by tools/moves/dash_live.py) says what is in each picture.
-- With an id still at 0 that dashboard looks and works as it did before: nothing half-finished shows.

local Lighting = game:GetService("Lighting")

local Live = {}

local NONE = "rbxassetid://0"

-- THE ONE PLACE FOR THE PICTURES: imports/sync/moves/<the name>.png -> its id
Live.IDS = {
	dash_lamps = "rbxassetid://136254531562617", -- every warning lamp, white, 64 x 64 each (tools/moves/dash_lamps.py)
	-- the live needles, bars and patches of each dashboard; _bg_1 / _bg_2 = its two halves, _sheet_1 = its glyphs and needles
	dash_ae86 = "rbxassetid://74236530664007",
	dash_bentayga = "rbxassetid://111542926369909",
	dash_brz_bg_1 = "rbxassetid://115481214175796",
	dash_brz_bg_2 = "rbxassetid://91365821578231",
	dash_brz_sheet_1 = "rbxassetid://100106861192359",
	dash_california = "rbxassetid://71523747688684",
	dash_chaser = "rbxassetid://72991829550365",
	dash_dbx = "rbxassetid://122031773314831",
	dash_e60 = "rbxassetid://119491785212468",
	dash_e92 = "rbxassetid://120308187595516",
	dash_evo6 = "rbxassetid://75885937381932",
	dash_evo6b = "rbxassetid://122381326325282",
	dash_evo6b_bg_1 = "rbxassetid://110361882494740",
	dash_evo6b_bg_2 = "rbxassetid://83126682061919",
	dash_evo6c = "rbxassetid://81048890603109",
	dash_evo6c_bg_1 = "rbxassetid://115061569004815",
	dash_evo6c_bg_2 = "rbxassetid://122618096066341",
	dash_evox = "rbxassetid://101632370692878",
	dash_evox_bg_1 = "rbxassetid://127200498966764",
	dash_evox_bg_2 = "rbxassetid://106339896437346",
	dash_evox_sheet_1 = "rbxassetid://70984169414281",
	dash_f458 = "rbxassetid://92671827058938",
	dash_f599 = "rbxassetid://130180556565405",
	dash_f82 = "rbxassetid://87384658839499",
	dash_g20 = "rbxassetid://121205058169902",
	dash_gc8 = "rbxassetid://124740155149772",
	dash_gc8_bg_1 = "rbxassetid://108915831459412",
	dash_gc8_bg_2 = "rbxassetid://81680050339005",
	dash_gdb = "rbxassetid://129098158644667",
	dash_gt3rs = "rbxassetid://140412333889053",
	dash_gtr = "rbxassetid://124063239394700",
	dash_huracan = "rbxassetid://80511559303576",
	dash_lfa = "rbxassetid://81608243412138",
	dash_lp700 = "rbxassetid://97580479005174",
	dash_maybach = "rbxassetid://122495963913125",
	dash_mc12c = "rbxassetid://102526818448137",
	dash_murcielago = "rbxassetid://76297201813226",
	dash_r8g1 = "rbxassetid://134829509877042",
	dash_r8g2 = "rbxassetid://94612398750510",
	dash_r8gt = "rbxassetid://120800566201961",
	dash_revuelto = "rbxassetid://133106378594605",
	dash_sl65 = "rbxassetid://126136731028969",
	dash_sls = "rbxassetid://139254022079314",
	dash_supra = "rbxassetid://91817021124791",
	dash_sv = "rbxassetid://130765036831713",
	dash_svj = "rbxassetid://87927848990464",
	dash_urus = "rbxassetid://102018968337520",
	dash_z33 = "rbxassetid://71868497639732",
	-- the small instruments of the cars that keep their model's own dials (client/OwnDials.lua, tools/moves/own_dials.py)
	own_chiron = "rbxassetid://111002834990360", -- both side screens
	own_countach = "rbxassetid://88376739498695",
	own_focus = "rbxassetid://102772522228433",
	own_gallardo = "rbxassetid://124209838158837",
	-- the LP560's black dials (28 Dec): add all three lines at once after the upload, until then it wears the light set
	-- own_lp560 = imports/sync/moves/own_lp560.png; lp560_rpm, lp560_kmh = imports/sync/carfix/lambrini_lp560_dial_rpm.png, _kmh.png
} :: { [string]: string }

-- a picture's id, or nil while it isn't uploaded
function Live.id(name: string): string?
	local id = Live.IDS[name]
	return if id and id ~= NONE then id else nil
end

-- a car that borrows another dashboard's drawing, with its own colours
Live.SAME = { evo6b = "evo6" } :: { [string]: string }
-- dashboards with a new whole picture as well (dash_<name>_bg_1 / _bg_2); evox and brz are all new (dash_<name>_sheet_1 too)
Live.WHOLE = { evox = true, brz = true, evo6b = true, evo6c = true, gc8 = true } :: { [string]: boolean }

-- the cars whose needles really run to the end and back when the ignition comes on. Checked on the web, 27 Dec 2026:
-- the GDB STI does (owners describe it as the STI's own), the ZC6's rev counter does (owner's manual: "tachometer needle
-- movement function"), the 458 and the California do (owners: "just for show"). Nothing reliable was found for the others, and
-- the old cars had plain needles: those do NOT sweep. "all" = every needle, "rpm" = only the rev counter.
Live.SWEEP = { gdb = "all", brz = "rpm", f458 = "rpm", california = "rpm" } :: { [string]: string }
-- the same for cars whose own needle parts turn (their new insides, client/DialNeedles), by car id
Live.SWEEP_PARTS = { pleiad_gdb = "all", pleiad_zc6 = "rpm" } :: { [string]: string }
Live.SWEEP_TIME = 1.7

-- the digital dashboards: how the drawing wakes up (our own: its lines draw themselves, then the light comes up) and in
-- which colour. "out" = from the middle to the sides, "in" = from both sides to the middle, "up" = from the bottom
export type Screen = { way: string, color: Color3 }
Live.SCREENS = {
	sv = { way = "out", color = Color3.fromRGB(255, 214, 60) },
	svj = { way = "out", color = Color3.fromRGB(238, 214, 40) },
	lp700 = { way = "out", color = Color3.fromRGB(255, 226, 120) },
	huracan = { way = "in", color = Color3.fromRGB(210, 236, 255) },
	revuelto = { way = "up", color = Color3.fromRGB(255, 170, 70) },
	urus = { way = "in", color = Color3.fromRGB(255, 214, 60) },
	lfa = { way = "out", color = Color3.fromRGB(225, 238, 255) },
	maybach = { way = "up", color = Color3.fromRGB(255, 206, 160) },
	g20 = { way = "in", color = Color3.fromRGB(120, 180, 255) },
	dbx = { way = "up", color = Color3.fromRGB(140, 226, 214) },
	r8g2 = { way = "in", color = Color3.fromRGB(255, 90, 80) },
} :: { [string]: Screen }
Live.WAKE = 1.35 -- seconds until the whole screen is there

-- the dashboards whose rev band flashes at the limiter
Live.FLASH = { sv = true, lp700 = true, huracan = true, urus = true, sls = true } :: { [string]: boolean }

-- ------------------------------------------------------------------ how bright
-- (the numbers are set at the top of DashGauges/init.lua)
Live.BRIGHT = { day = 0.7, night = 0.6, start = 0.85, pale = 0.55 }
-- faces with a white, yellow or pale background: they glare first
Live.PALE = { sv = true, r8gt = true, gdb = true, f458 = true, f599 = true, gallardo = true } :: { [string]: boolean }
-- painted dials with real screens beside them: these keep their own light by day, like the all-digital ones (Live.SCREENS)
Live.MIXED = { f458 = true, f599 = true, california = true, mc12c = true } :: { [string]: boolean }

-- how much of the night it is, 0..1: the same hours as CarLamps.night (that module can't be required from here)
function Live.night(): number
	local h = Lighting.ClockTime
	local function ramp(a: number, b: number): number
		local t = math.clamp((h - a) / (b - a), 0, 1)
		return t * t * (3 - 2 * t)
	end
	return if h < 12 then 1 - ramp(5.6, 7.6) else ramp(17.8, 19.9)
end

-- a lit dash right now -> SurfaceGui.Brightness and LightInfluence. Painted dials have no light of their own by day: they
-- take the cabin's (1), at night their lamps shine (0); a screen always shines
function Live.glow(name: string, starting: boolean?): (number, number)
	local b, night = Live.BRIGHT, Live.night()
	local shine = if Live.PALE[name] then b.pale elseif starting then b.start else b.day + (b.night - b.day) * night
	local screen = name == "" or Live.SCREENS[name] ~= nil or Live.MIXED[name] == true
	return shine, if screen then 0 else 1 - night
end

-- ------------------------------------------------------------------ the warning lamps
local RED, AMBER, GREEN, BLUE = Color3.fromRGB(255, 48, 36), Color3.fromRGB(255, 164, 30), Color3.fromRGB(56, 226, 88), Color3.fromRGB(64, 128, 255)
-- its place in the picture (from 0, eight in a row) and its colour
Live.LAMP = {
	left = { 0, GREEN },
	right = { 1, GREEN },
	high = { 2, BLUE },
	low = { 3, GREEN },
	hand = { 4, RED },
	brake = { 5, RED },
	tc = { 6, AMBER },
	tcoff = { 7, AMBER },
	fuel = { 8, AMBER },
	engine = { 9, AMBER },
	battery = { 10, RED },
	oil = { 11, RED },
	abs = { 12, AMBER },
	airbag = { 13, RED },
	belt = { 14, RED },
	temp = { 15, RED },
	cruise = { 16, GREEN },
	glow = { 17, Color3.new(1, 1, 1) },
	streak = { 18, Color3.new(1, 1, 1) },
	led = { 19, Color3.new(1, 1, 1) },
} :: { [string]: { any } }

-- the bulb check: which lamps come on with the ignition, and the second each goes out again
Live.CHECK = { hand = 2.0, abs = 2.15, tc = 2.35, airbag = 2.6, engine = 2.8, battery = 3.0, oil = 3.15 } :: { [string]: number }

-- where they sit: per dashboard, thousandths of its width and height (the lamp's middle) and its height in thousandths of
-- the dashboard's height. Only lamps the real dash has; where our drawing has the dark symbol already, right over it.
Live.LAMPS = {
	sv = { left = { 275, 840, 70 }, high = { 320, 840, 60 }, hand = { 360, 840, 60 }, abs = { 400, 840, 60 }, engine = { 440, 840, 60 }, oil = { 480, 840, 60 }, battery = { 520, 840, 60 }, airbag = { 560, 840, 60 }, fuel = { 600, 840, 60 }, tc = { 640, 840, 60 }, right = { 690, 840, 70 } },
	svj = { left = { 235, 90, 65 }, high = { 280, 90, 60 }, low = { 325, 80, 55 }, hand = { 235, 180, 60 }, abs = { 280, 170, 60 }, airbag = { 235, 270, 60 }, right = { 812, 90, 65 }, tc = { 767, 90, 60 }, battery = { 722, 80, 55 }, engine = { 812, 180, 60 }, oil = { 767, 170, 60 }, fuel = { 812, 270, 60 } },
	lp700 = { left = { 330, 115, 65 }, right = { 660, 115, 65 }, high = { 905, 490, 60 }, tc = { 840, 700, 60 }, abs = { 880, 700, 60 }, engine = { 920, 700, 60 }, battery = { 960, 700, 60 }, airbag = { 840, 800, 60 }, hand = { 880, 800, 60 }, fuel = { 920, 800, 60 }, tcoff = { 960, 800, 60 } },
	huracan = { left = { 260, 165, 75 }, right = { 760, 165, 75 }, engine = { 200, 82, 65 }, oil = { 240, 82, 65 }, battery = { 280, 82, 65 }, airbag = { 320, 75, 65 }, high = { 780, 86, 65 }, hand = { 830, 86, 65 }, abs = { 880, 86, 65 }, tc = { 930, 86, 65 }, fuel = { 810, 170, 65 }, tcoff = { 860, 170, 65 } },
	revuelto = { left = { 260, 700, 70 }, tcoff = { 305, 700, 60 }, hand = { 350, 700, 60 }, abs = { 395, 700, 60 }, tc = { 440, 700, 60 }, engine = { 485, 700, 60 }, oil = { 530, 700, 60 }, battery = { 575, 700, 60 }, airbag = { 620, 700, 60 }, fuel = { 665, 700, 60 }, right = { 710, 700, 70 }, high = { 205, 918, 55 } },
	urus = { left = { 410, 815, 90 }, hand = { 440, 815, 80 }, abs = { 560, 815, 80 }, right = { 590, 815, 90 }, engine = { 410, 935, 80 }, oil = { 440, 935, 80 }, battery = { 470, 935, 80 }, airbag = { 530, 935, 80 }, tc = { 560, 935, 80 }, fuel = { 590, 935, 80 }, high = { 635, 820, 80 }, low = { 635, 935, 80 } },
	lfa = { left = { 365, 450, 45 }, right = { 635, 450, 45 }, high = { 380, 540, 38 }, low = { 620, 540, 38 }, hand = { 350, 660, 38 }, abs = { 400, 660, 38 }, tc = { 450, 660, 38 }, engine = { 500, 660, 38 }, oil = { 550, 660, 38 }, battery = { 600, 660, 38 }, airbag = { 650, 660, 38 }, fuel = { 145, 820, 38 } },
	maybach = { left = { 380, 70, 65 }, high = { 420, 70, 60 }, low = { 460, 70, 60 }, hand = { 500, 70, 60 }, abs = { 540, 70, 60 }, tc = { 580, 70, 60 }, right = { 620, 70, 65 }, engine = { 400, 920, 60 }, battery = { 440, 920, 60 }, oil = { 480, 920, 60 }, airbag = { 520, 920, 60 }, fuel = { 640, 920, 60 } },
	g20 = { left = { 440, 140, 75 }, right = { 575, 140, 75 }, high = { 485, 145, 60 }, low = { 530, 145, 60 }, fuel = { 470, 690, 60 }, tcoff = { 508, 690, 60 }, airbag = { 546, 690, 60 }, engine = { 470, 780, 60 }, battery = { 508, 780, 60 }, oil = { 546, 780, 60 }, hand = { 470, 870, 60 }, abs = { 508, 870, 60 }, tc = { 546, 870, 60 } },
	dbx = { left = { 385, 200, 65 }, high = { 430, 200, 55 }, low = { 470, 200, 55 }, tc = { 510, 200, 55 }, abs = { 550, 200, 55 }, right = { 600, 200, 65 }, engine = { 415, 705, 55 }, battery = { 455, 705, 55 }, oil = { 495, 705, 55 }, airbag = { 535, 705, 55 }, fuel = { 575, 705, 55 } },
	r8g2 = { left = { 260, 895, 70 }, hand = { 310, 895, 60 }, high = { 355, 895, 60 }, low = { 400, 895, 60 }, abs = { 445, 895, 60 }, tc = { 490, 895, 60 }, engine = { 535, 895, 60 }, oil = { 580, 895, 60 }, battery = { 625, 895, 60 }, airbag = { 670, 895, 60 }, fuel = { 715, 895, 60 }, right = { 765, 895, 70 } },
	sls = { left = { 350, 75, 75 }, right = { 650, 75, 75 }, hand = { 350, 255, 55 }, abs = { 400, 255, 55 }, tc = { 450, 255, 55 }, engine = { 500, 255, 55 }, oil = { 550, 255, 55 }, battery = { 600, 255, 55 }, airbag = { 650, 255, 55 }, high = { 145, 475, 65 }, fuel = { 145, 600, 60 } },
	sl65 = { left = { 190, 360, 65 }, right = { 265, 360, 65 }, high = { 157, 432, 60 }, fuel = { 157, 520, 60 }, hand = { 720, 405, 55 }, abs = { 755, 360, 55 }, tc = { 791, 360, 55 }, engine = { 826, 405, 55 }, oil = { 705, 490, 55 }, battery = { 841, 490, 55 } },
	mc12c = { left = { 310, 440, 75 }, right = { 690, 420, 75 }, high = { 285, 609, 65 }, abs = { 325, 609, 65 }, tc = { 735, 620, 65 }, engine = { 775, 620, 65 }, oil = { 815, 620, 65 }, battery = { 755, 520, 65 }, airbag = { 795, 520, 65 }, fuel = { 835, 520, 65 }, tcoff = { 855, 620, 65 } },
	f599 = { left = { 300, 140, 70 }, high = { 250, 140, 60 }, low = { 205, 140, 60 }, hand = { 130, 235, 60 }, abs = { 170, 235, 60 }, engine = { 210, 235, 60 }, oil = { 250, 235, 60 }, battery = { 290, 235, 60 }, right = { 690, 140, 70 }, tc = { 727, 132, 60 }, tcoff = { 765, 132, 60 }, airbag = { 722, 66, 60 }, fuel = { 760, 66, 60 } },
	f458 = { left = { 320, 200, 70 }, right = { 680, 200, 70 }, engine = { 140, 235, 60 }, oil = { 180, 215, 60 }, battery = { 217, 205, 60 }, abs = { 120, 315, 60 }, tc = { 160, 315, 60 }, tcoff = { 200, 315, 60 }, high = { 760, 220, 60 }, low = { 800, 220, 60 }, airbag = { 840, 230, 60 }, fuel = { 830, 315, 60 } },
	california = { left = { 310, 200, 65 }, right = { 645, 200, 65 }, high = { 285, 270, 55 }, low = { 285, 350, 55 }, tc = { 120, 355, 50 }, engine = { 160, 355, 50 }, fuel = { 200, 355, 50 }, tcoff = { 240, 355, 50 } },
	murcielago = { left = { 435, 280, 65 }, right = { 530, 280, 65 }, high = { 483, 280, 45 }, low = { 483, 345, 45 }, hand = { 463, 720, 55 }, abs = { 503, 720, 55 }, engine = { 420, 800, 55 }, oil = { 462, 800, 55 }, battery = { 504, 800, 55 }, airbag = { 546, 800, 55 }, tc = { 380, 820, 55 }, fuel = { 585, 820, 55 } },
	f82 = { left = { 470, 130, 65 }, high = { 508, 130, 55 }, right = { 545, 130, 65 }, tc = { 310, 750, 60 }, battery = { 350, 750, 60 }, hand = { 240, 835, 60 }, abs = { 280, 835, 60 }, engine = { 320, 835, 60 }, airbag = { 360, 835, 60 }, oil = { 400, 835, 60 }, fuel = { 180, 850, 60 } },
	gt3rs = { left = { 469, 212, 50 }, right = { 530, 212, 50 }, high = { 497, 190, 45 }, hand = { 445, 263, 55 }, abs = { 555, 263, 50 }, airbag = { 456, 383, 50 }, engine = { 428, 423, 50 }, tc = { 538, 305, 45 }, fuel = { 825, 760, 50 } },
	e60 = { left = { 30, 540, 70 }, right = { 970, 540, 70 }, battery = { 500, 337, 50 }, abs = { 482, 412, 50 }, tc = { 518, 412, 50 }, engine = { 500, 495, 50 }, high = { 500, 155, 50 }, airbag = { 462, 337, 45 }, fuel = { 538, 337, 45 }, oil = { 538, 250, 45 } },
	e92 = { left = { 460, 85, 60 }, right = { 545, 85, 60 }, high = { 502, 85, 50 }, abs = { 455, 170, 55 }, low = { 502, 170, 55 }, battery = { 502, 272, 55 }, tc = { 545, 272, 55 }, engine = { 445, 375, 50 }, airbag = { 483, 375, 50 }, oil = { 521, 375, 50 }, hand = { 559, 375, 50 }, fuel = { 305, 610, 50 } },
	bentayga = { left = { 400, 75, 60 }, right = { 610, 75, 60 }, high = { 470, 75, 50 }, fuel = { 505, 75, 50 }, low = { 540, 75, 50 }, hand = { 395, 815, 50 }, abs = { 430, 815, 50 }, tc = { 465, 815, 50 }, engine = { 505, 815, 50 }, oil = { 540, 815, 50 }, battery = { 575, 815, 50 }, airbag = { 610, 815, 50 } },
	r8g1 = { left = { 470, 150, 55 }, right = { 535, 150, 55 }, high = { 503, 150, 50 }, fuel = { 503, 240, 50 }, tc = { 326, 465, 55 }, engine = { 255, 615, 55 }, abs = { 312, 615, 55 }, hand = { 665, 455, 55 }, airbag = { 722, 405, 55 }, battery = { 770, 530, 55 }, oil = { 680, 615, 55 } },
	r8gt = { left = { 470, 150, 55 }, right = { 535, 150, 55 }, high = { 503, 150, 50 }, fuel = { 503, 240, 50 }, tc = { 326, 465, 55 }, engine = { 255, 615, 55 }, abs = { 312, 615, 55 }, hand = { 665, 455, 55 }, airbag = { 722, 405, 55 }, battery = { 770, 530, 55 }, oil = { 680, 615, 55 } },
	chaser = { left = { 262, 120, 90 }, right = { 755, 120, 90 }, high = { 800, 200, 80 }, hand = { 885, 420, 85 }, abs = { 915, 420, 85 }, tc = { 945, 420, 85 }, engine = { 885, 620, 85 }, battery = { 915, 620, 85 }, oil = { 945, 620, 85 }, fuel = { 90, 500, 85 } },
	supra = { left = { 306, 207, 70 }, right = { 677, 185, 70 }, high = { 650, 90, 55 }, hand = { 370, 755, 50 }, abs = { 410, 755, 50 }, tc = { 450, 755, 50 }, engine = { 490, 755, 50 }, oil = { 530, 755, 50 }, battery = { 570, 755, 50 }, airbag = { 610, 755, 50 }, fuel = { 835, 820, 50 } },
	ae86 = { left = { 483, 217, 80 }, right = { 577, 217, 80 }, high = { 655, 910, 65 }, oil = { 825, 915, 65 }, fuel = { 175, 920, 65 }, hand = { 532, 310, 65 }, battery = { 532, 410, 65 }, engine = { 532, 510, 65 } },
	gtr = { left = { 335, 80, 60 }, right = { 655, 80, 60 }, high = { 870, 120, 50 }, low = { 910, 120, 50 }, tcoff = { 950, 120, 50 }, fuel = { 910, 200, 50 }, hand = { 870, 840, 50 }, abs = { 905, 840, 50 }, tc = { 940, 840, 50 }, engine = { 975, 840, 50 }, oil = { 870, 920, 50 }, battery = { 905, 920, 50 }, airbag = { 940, 920, 50 } },
	z33 = { left = { 467, 310, 70 }, right = { 563, 310, 70 }, high = { 515, 200, 55 }, battery = { 173, 200, 55 }, oil = { 212, 200, 55 }, engine = { 192, 320, 55 }, fuel = { 192, 410, 50 }, hand = { 173, 660, 55 }, abs = { 212, 660, 55 }, tc = { 173, 760, 55 }, airbag = { 212, 760, 55 } },
	sovereign = { left = { 425, 400, 60 }, right = { 570, 400, 60 }, hand = { 175, 760, 50 }, abs = { 216, 775, 50 }, tc = { 257, 760, 50 }, engine = { 180, 360, 50 }, oil = { 255, 360, 50 }, battery = { 755, 410, 50 }, airbag = { 825, 410, 50 }, high = { 790, 790, 50 }, fuel = { 420, 815, 40 } },
	r34 = { left = { 340, 100, 65 }, right = { 660, 100, 65 }, high = { 500, 740, 55 }, fuel = { 835, 760, 50 } },
	evo6 = { left = { 344, 92, 94 }, right = { 654, 92, 94 }, high = { 285, 900, 60 }, hand = { 335, 900, 60 }, abs = { 385, 900, 60 }, engine = { 435, 900, 60 }, oil = { 485, 900, 60 }, battery = { 535, 900, 60 }, airbag = { 585, 900, 60 }, fuel = { 700, 900, 60 } },
	evo6b = { left = { 344, 92, 94 }, right = { 654, 92, 94 }, high = { 285, 900, 60 }, hand = { 335, 900, 60 }, abs = { 385, 900, 60 }, engine = { 435, 900, 60 }, oil = { 485, 900, 60 }, battery = { 535, 900, 60 }, airbag = { 585, 900, 60 }, fuel = { 700, 900, 60 } },
	evo6c = { left = { 328, 153, 95 }, right = { 660, 153, 95 }, high = { 300, 960, 50 }, hand = { 350, 960, 50 }, abs = { 400, 960, 50 }, engine = { 450, 960, 50 }, oil = { 500, 960, 50 }, battery = { 550, 960, 50 }, airbag = { 600, 960, 50 }, fuel = { 690, 960, 50 } },
	gc8 = { left = { 380, 100, 75 }, right = { 670, 100, 75 }, high = { 526, 640, 55 }, hand = { 566, 777, 70 }, oil = { 480, 862, 65 }, battery = { 568, 862, 65 }, engine = { 320, 800, 65 }, fuel = { 74, 760, 65 } },
	gdb = { left = { 315, 140, 60 }, right = { 690, 140, 60 }, high = { 500, 620, 45 }, abs = { 415, 818, 50 }, hand = { 456, 818, 50 }, battery = { 492, 818, 45 }, tc = { 532, 818, 50 }, engine = { 618, 818, 50 }, oil = { 373, 818, 45 }, fuel = { 145, 570, 45 } },
	evox = { left = { 435, 130, 60 }, tc = { 473, 130, 50 }, high = { 547, 130, 50 }, right = { 585, 130, 60 }, engine = { 440, 215, 50 }, oil = { 475, 215, 50 }, battery = { 510, 215, 50 }, airbag = { 545, 215, 50 }, abs = { 580, 215, 50 }, fuel = { 547, 45, 50 } },
	brz = { left = { 465, 320, 55 }, right = { 535, 320, 55 }, high = { 500, 320, 45 }, engine = { 270, 470, 50 }, oil = { 270, 570, 50 }, battery = { 270, 670, 50 }, airbag = { 250, 770, 50 }, hand = { 740, 400, 50 }, abs = { 740, 500, 50 }, tc = { 740, 600, 50 }, tcoff = { 740, 700, 50 }, fuel = { 800, 620, 50 } },
} :: { [string]: { [string]: { number } } }

-- lamps that are in the drawing already (Art.shows, by their place in it) and follow a real one too: the brake lamps that
-- burnt at every standstill also burn while the handbrake is pulled, the R34's words go out one after the other
Live.ALSO = {
	dbx = { [1] = "hand" },
	california = { [6] = "hand" },
	f458 = { [5] = "hand" },
	mc12c = { [2] = "hand" },
	evox = { [1] = "hand" },
	e60 = { [1] = "hand" },
	r34 = { [1] = "battery", [2] = "oil", [3] = "engine", [4] = "hand" },
} :: { [string]: { [number]: string } }

-- ------------------------------------------------------------------ on and off
-- the ignition of the car you sit in (DialNeedles.lua sets it): since when, and quiet = no start-up show (the units changed)
Live.power = { on = true, at = -100, quiet = true }

function Live.switch(on: boolean, quiet: boolean?)
	local p = Live.power
	if p.on ~= on or not quiet then
		p.on, p.at, p.quiet = on, os.clock(), quiet == true
	end
end

-- seconds since the ignition came on (large when it has been on for long or the show is skipped)
function Live.since(): number
	local p = Live.power
	return if p.quiet then 100 else os.clock() - p.at
end

-- is this lamp burning because of the bulb check? on = the engine runs (battery and oil wait for it)
function Live.checking(name: string, t: number, running: boolean): boolean
	local out = Live.CHECK[name]
	if not out then
		return false
	end
	return t < out or (not running and (name == "battery" or name == "oil"))
end

-- does this warning lamp burn? now = EngineSim.lamps, t = Live.since()
function Live.burns(name: string, now: any, t: number, running: boolean): boolean
	return now[if name == "engine" then "check" else name] == true or Live.checking(name, t, running)
end

return Live
