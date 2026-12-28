--!strict
--[[
	CarScreensData: where the screens, dash clocks, small gauges and mirror glasses of the 58 cars are and how they look.
	WRITTEN BY tools/moves/screens_data.py, change it there. Drawn by CarScreens.

	at   metres from the middle of the steering wheel (CFrame SteerMount of the car), x right, y up, z back
	face the way the glass looks, w x h metres, roll degrees, push metres in front of the measured glass
	o    a mirror's outline: 12 strips from top to bottom, left and right edge of each in 00..99 of the width
	has  "screen", "clock", "both", "small" (only little displays or gauges) or "none", with the reason in why
]]

local v, c = Vector3.new, Color3.fromRGB

local Data = {}

Data.LOOKS = {
	sv = { font = "TitilliumWeb", bg = c(15, 16, 18), boot = c(9, 10, 11), fg = c(232, 234, 238), dim = c(150, 160, 172), tab = c(56, 66, 82), tab2 = c(98, 112, 132), sel = c(66, 82, 108), round = 8, selText = c(255, 255, 255), park = "plan", top = "topH", strip = "right", home = "bullList", acc = c(232, 150, 56), item = c(232, 150, 56), gauge = { "oil", "water", "oilp" }, gaugeStyle = "round" },
	lp700 = { font = "TitilliumWeb", bg = c(15, 16, 18), boot = c(9, 10, 11), fg = c(232, 234, 238), dim = c(150, 160, 172), tab = c(60, 62, 66), tab2 = c(108, 110, 114), sel = c(66, 82, 108), round = 8, selText = c(255, 255, 255), park = "plan", top = "topH", strip = "left", home = "bullTuner", acc = c(238, 152, 60), item = c(238, 152, 60) },
	svj = { font = "TitilliumWeb", bg = c(15, 16, 18), boot = c(9, 10, 11), fg = c(232, 234, 238), dim = c(150, 160, 172), tab = c(56, 66, 82), tab2 = c(98, 112, 132), sel = c(92, 86, 34), round = 8, selText = c(255, 255, 255), park = "plan", top = "topH", strip = "right", home = "bullCar", acc = c(226, 206, 60), item = c(214, 218, 224), car = "sideB", carTint = c(190, 206, 66), gauge = { "oil", "water", "power", "volt" }, gaugeStyle = "arc" },
	svj63 = { font = "TitilliumWeb", bg = c(15, 16, 18), boot = c(9, 10, 11), fg = c(232, 234, 238), dim = c(150, 160, 172), tab = c(56, 66, 82), tab2 = c(98, 112, 132), sel = c(112, 44, 38), round = 8, selText = c(255, 255, 255), park = "plan", top = "topH", strip = "bottom", home = "bullClock", acc = c(222, 92, 74), item = c(226, 228, 232), gauge = { "power", "oil", "water", "oilp" }, gaugeStyle = "bars" },
	lp560 = { font = "Arimo", bg = c(16, 15, 28), fg = c(236, 236, 244), dim = c(150, 148, 178), acc = c(150, 130, 236), item = c(214, 212, 232), sel = c(86, 72, 150), home = "violet", hi = c(46, 34, 84), lo = c(12, 12, 26), key = c(70, 60, 116), park = "plan", strip = "top", radio = "RADIO  FM", selText = c(255, 255, 255) },
	lp570 = { font = "Arimo", bg = c(18, 19, 18), fg = c(236, 238, 232), dim = c(150, 158, 146), acc = c(164, 206, 62), item = c(214, 220, 206), sel = c(70, 92, 28), home = "violet", hi = c(46, 52, 42), lo = c(13, 15, 13), key = c(62, 68, 58), park = "plan", strip = "bottom", drive = "map", radio = "RADIO  FM", selText = c(255, 255, 255) },
	deck = { font = "RobotoCondensed", bg = c(18, 21, 25), fg = c(240, 242, 244), dim = c(160, 170, 180), acc = c(80, 190, 236), item = c(200, 226, 240), sel = c(30, 84, 118), home = "deck", park = "plan", strip = "bottom", pick = "line" },
	spectrum = { font = "RobotoCondensed", bg = c(13, 17, 23), fg = c(240, 242, 244), dim = c(150, 160, 172), acc = c(86, 226, 150), item = c(206, 236, 220), sel = c(28, 92, 64), home = "spectrum", park = "plan", strip = "top", selLine = c(86, 226, 150) },
	huracan = { font = "Sarpanch", bg = c(12, 13, 20), boot = c(9, 9, 14), fg = c(232, 234, 238), dim = c(140, 146, 170), park = "cam", top = "topH", round = 3, listAl = "l", home = "hexes", acc = c(112, 100, 248), item = c(222, 222, 240), sel = c(58, 50, 150), car = "hura", guide = c(240, 196, 44) },
	sterrato = { font = "Sarpanch", bg = c(12, 13, 20), boot = c(9, 9, 14), fg = c(232, 234, 238), dim = c(140, 146, 170), park = "cam", top = "topH", round = 3, listAl = "l", home = "hexes", extra = "slope", acc = c(236, 158, 54), item = c(234, 226, 214), sel = c(124, 78, 22), car = "hura", carTint = c(206, 200, 178) },
	sto = { font = "Sarpanch", bg = c(12, 13, 20), boot = c(9, 9, 14), fg = c(232, 234, 238), dim = c(140, 146, 170), park = "cam", top = "topH", round = 3, listAl = "l", home = "hexes", extra = "g", acc = c(70, 162, 246), item = c(216, 226, 238), sel = c(24, 78, 134), car = "hura", carTint = c(170, 200, 230) },
	trio = { font = "Sarpanch", bg = c(11, 11, 13), fg = c(232, 236, 240), dim = c(140, 144, 150), acc = c(236, 172, 60) },
	revuelto = { font = "Sarpanch", bg = c(14, 16, 20), fg = c(232, 234, 238), dim = c(146, 156, 170), acc = c(242, 144, 46), item = c(228, 230, 234), sel = c(116, 66, 20), home = "portraitRev", park = "cam", top = "topH", round = 5, gauge = { "power", "oil", "water", "volt" }, gaugeStyle = "arc" },
	revueltoPass = { font = "Sarpanch", bg = c(12, 13, 16), fg = c(232, 234, 238), dim = c(140, 150, 164), acc = c(242, 144, 46) },
	urus = { font = "Sarpanch", bg = c(13, 14, 18), boot = c(9, 9, 12), fg = c(232, 234, 238), dim = c(134, 140, 154), acc = c(232, 186, 62), item = c(228, 230, 234), sel = c(108, 84, 22), home = "hexWide", park = "cam", top = "topS", strip = "right", carTint = c(228, 206, 120), glow = c(210, 200, 180) },
	urusLow = { font = "Sarpanch", bg = c(13, 14, 18), fg = c(232, 234, 238), dim = c(150, 156, 168), acc = c(232, 186, 62), style = "hexes" },
	rings = { font = "Arimo", bg = c(16, 16, 18), fg = c(238, 238, 240), dim = c(168, 170, 176), acc = c(196, 34, 34), item = c(232, 232, 236), sel = c(172, 30, 30), home = "mmi", park = "plan", strip = "top", radio = "FM", round = 1, planX = 0.3 },
	ringsLw = { font = "Arimo", bg = c(15, 15, 17), fg = c(238, 238, 240), dim = c(168, 170, 176), acc = c(206, 44, 38), item = c(232, 232, 236), sel = c(172, 30, 30), home = "mmiMedia", park = "plan", strip = "left", radio = "FM", round = 1, planX = 0.3 },
	ringsKnob = { font = "Arimo", bg = c(14, 15, 16), fg = c(226, 228, 232), dim = c(160, 164, 170), acc = c(206, 44, 38) },
	bentayga = { font = "Montserrat", bg = c(20, 21, 20), fg = c(238, 234, 224), dim = c(168, 162, 148), acc = c(214, 176, 108), item = c(228, 222, 208), sel = c(92, 72, 40), home = "six", park = "cam", top = "topS", strip = "right", listAl = "l", glow = c(220, 200, 170) },
	bentaygaKnob = { font = "Montserrat", bg = c(16, 16, 16), fg = c(238, 234, 224), dim = c(168, 162, 148), acc = c(214, 176, 108) },
	contgt = { font = "Montserrat", bg = c(26, 23, 20), fg = c(240, 234, 222), dim = c(172, 162, 146), acc = c(222, 192, 140), item = c(230, 222, 206), sel = c(98, 74, 42), home = "cream", park = "cam", top = "topS", strip = "bottom", pick = "line" },
	contgtClock = { dial = "contgt", fg = c(236, 236, 232), cap = c(190, 186, 176), painted = true },
	bentaygaClock = { dial = "bentayga", fg = c(236, 234, 226), cap = c(198, 176, 128), painted = true },
	gls = { font = "SourceSansPro", bg = c(20, 19, 27), fg = c(240, 240, 246), dim = c(164, 164, 184), acc = c(134, 152, 250), item = c(226, 226, 240), sel = c(60, 66, 140), home = "wide", park = "cam", top = "topS", strip = "left", round = 10, car = "sideG", listAl = "l", glow = c(190, 190, 230) },
	s680 = { font = "SourceSansPro", bg = c(20, 18, 21), fg = c(244, 240, 238), dim = c(178, 168, 166), acc = c(226, 164, 132), item = c(238, 228, 222), sel = c(104, 62, 48), home = "lounge", park = "cam", top = "topS", strip = "bottom", round = 12, glow = c(230, 200, 185), px = 340 },
	sl65 = { font = "SourceSansPro", bg = c(24, 28, 38), fg = c(236, 240, 246), dim = c(160, 170, 190), acc = c(236, 166, 70), item = c(222, 228, 238), card = c(58, 68, 90), sel = c(176, 112, 36), home = "command", park = "plan", strip = "bottom", round = 2 },
	sls = { font = "SourceSansPro", bg = c(12, 12, 14), fg = c(242, 242, 244), dim = c(152, 154, 160), acc = c(204, 34, 40), item = c(226, 226, 230), sel = c(120, 20, 24), home = "redLine", park = "cam", top = "topH", strip = "top", gauge = { "water", "oil", "power", "volt" }, gaugeStyle = "arc", hand = c(224, 48, 44) },
	e60 = { font = "Arimo", bg = c(38, 42, 52), fg = c(238, 240, 244), dim = c(170, 178, 190), acc = c(240, 156, 64), item = c(232, 226, 214), card = c(30, 34, 42), sel = c(108, 116, 132), selTo = c(120, 124, 134), home = "cross", park = "plan", top = "topS", strip = "left", round = 2, map = c(214, 222, 232) },
	f82 = { font = "Arimo", bg = c(20, 22, 26), fg = c(240, 240, 242), dim = c(160, 166, 174), acc = c(240, 132, 36), item = c(230, 230, 234), sel = c(82, 88, 98), home = "live", park = "cam", top = "topS", strip = "right", pick = "line", listAl = "l", gauge = { "power", "oil", "boost" }, gaugeStyle = "round", gaugeName = "SPORT DISPLAYS" },
	g20 = { font = "Arimo", bg = c(18, 21, 29), fg = c(240, 242, 246), dim = c(152, 164, 184), acc = c(88, 156, 246), acc2 = c(240, 134, 56), item = c(228, 232, 240), sel = c(36, 76, 134), home = "icons7", park = "cam", top = "topS", strip = "right", mark = c(88, 156, 246), listAl = "l", round = 4 },
	f90 = { font = "Arimo", bg = c(18, 19, 22), fg = c(240, 240, 242), dim = c(158, 162, 170), acc = c(226, 62, 50), item = c(230, 230, 234), sel = c(116, 30, 26), home = "tiles6", park = "cam", top = "topS", strip = "right", mark = c(80, 160, 246), listAl = "l", gauge = { "power", "boost", "oil", "stop" }, gaugeStyle = "bars", round = 3 },
	e92Line = { font = "RobotoMono", bg = c(26, 12, 8), fg = c(255, 98, 40), dim = c(120, 50, 24), acc = c(255, 98, 40), lcd = true },
	dbx = { font = "Montserrat", bg = c(17, 20, 22), fg = c(238, 242, 240), dim = c(158, 172, 170), acc = c(62, 168, 150), item = c(226, 234, 230), sel = c(26, 90, 80), home = "split", park = "cam", top = "topS", strip = "bottom", car = "sideD", listAl = "l", glow = c(180, 210, 205) },
	focus = { font = "Ubuntu", bg = c(15, 17, 22), fg = c(236, 240, 244), dim = c(160, 170, 184), acc = c(84, 148, 234), item = c(228, 232, 240), sel = c(34, 74, 134), home = "quad", park = "cam", top = "topS", strip = "top", round = 4 },
	focusDial = { painted = true, hand = c(222, 44, 40), cap = c(22, 23, 26), cut = 0.64 },
	california = { font = "TitilliumWeb", bg = c(16, 11, 12), fg = c(242, 238, 236), dim = c(176, 164, 162), acc = c(208, 34, 36), item = c(236, 228, 226), sel = c(126, 22, 24), home = "redBlack", park = "cam", top = "topH", strip = "left", round = 3 },
	f599 = { font = "RobotoMono", bg = c(24, 22, 20), fg = c(244, 138, 62), dim = c(120, 76, 40), acc = c(244, 138, 62), lcd = true },
	countach = { bg = c(12, 14, 14), fg = c(120, 232, 170), dim = c(60, 110, 84), acc = c(120, 232, 170), style = "deck", lcd = true },
	lfa = { font = "Jura", bg = c(22, 24, 46), fg = c(236, 238, 250), dim = c(168, 174, 214), acc = c(176, 186, 250), item = c(222, 226, 246), sel = c(92, 100, 168), home = "lilac", park = "cam", top = "topH", strip = "bottom", round = 8, listAl = "l" },
	lfaCircuit = { font = "Jura", bg = c(22, 24, 46), fg = c(236, 238, 250), dim = c(168, 174, 214), acc = c(240, 170, 96), item = c(222, 226, 246), sel = c(150, 96, 44), home = "lilac", park = "cam", top = "topH", strip = "top", round = 8, listAl = "l", gauge = { "power", "oil", "water", "oilp" }, gaugeStyle = "round", gaugeName = "CIRCUIT" },
	m12c = { font = "Montserrat", bg = c(17, 17, 18), fg = c(242, 242, 242), dim = c(158, 158, 162), acc = c(240, 122, 34), item = c(230, 230, 232), sel = c(120, 60, 16), home = "slim", park = "cam", top = "topH", round = 1, listAl = "l", gauge = { "power", "boost", "oil", "water" }, gaugeStyle = "round" },
	gtr = { font = "RobotoCondensed", bg = c(14, 17, 22), fg = c(236, 240, 244), dim = c(152, 164, 180), acc = c(76, 150, 226), item = c(226, 232, 240), sel = c(30, 72, 118), home = "meters", nomap = true, park = "cam", top = "topH", hand = c(236, 60, 48), gauge = { "thr", "stop", "power", "boost" }, gaugeStyle = "bars" },
	zc6 = { font = "Ubuntu", bg = c(12, 17, 28), fg = c(236, 242, 248), dim = c(150, 168, 194), acc = c(92, 190, 250), item = c(222, 234, 246), sel = c(26, 84, 134), home = "stage2din", park = "plan", strip = "right", round = 8, selLine = c(92, 190, 250) },
	gt3 = { font = "Arimo", bg = c(20, 21, 23), fg = c(242, 242, 242), dim = c(164, 168, 174), acc = c(214, 44, 42), item = c(232, 232, 234), sel = c(84, 90, 98), home = "stage", park = "cam", top = "topH", strip = "bottom", mark = c(230, 60, 52), round = 3, gauge = { "power", "oil", "water", "oilp" }, gaugeStyle = "arc" },
	gt3Clock = { dial = "gt3", fg = c(238, 238, 236), painted = true },
	cz4a = { font = "Ubuntu", bg = c(15, 17, 26), fg = c(238, 238, 242), dim = c(156, 162, 184), acc = c(244, 152, 50), item = c(230, 226, 220), sel = c(124, 74, 20), home = "amberTabs", park = "plan", top = "topS", strip = "right", round = 4 },
	chaser = { font = "Arimo", bg = c(26, 30, 34), fg = c(236, 238, 230), dim = c(170, 178, 176), acc = c(236, 176, 60), item = c(224, 228, 220), sel = c(34, 62, 150), home = "tube", park = "plan", top = "topS", round = 0, map = c(206, 226, 216), lcdish = true },
	chaserLcd = { acc = c(44, 27, 22), bg = c(186, 132, 106), dim = c(122, 86, 68), fg = c(44, 27, 22), font = "Arimo", lcd = true },
	veyronClock = { dial = "veyron", fg = c(236, 238, 244), painted = true },
	veyronSClock = { dial = "veyronS", fg = c(28, 29, 32), cap = c(60, 62, 66), painted = true },
	veyronRound = { font = "Arimo", bg = c(14, 14, 16), fg = c(236, 232, 228), dim = c(170, 170, 174), acc = c(238, 64, 46) },
	chironKnob = { font = "Montserrat", bg = c(30, 30, 33), fg = c(246, 246, 250), dim = c(180, 180, 200), acc = c(78, 66, 206) },
	lp560Dial = { painted = true, hand = c(206, 34, 30), cap = c(30, 28, 28) },
	lp570Dial = { painted = true, hand = c(206, 34, 30), cap = c(30, 28, 28) },
	z33Dial = { painted = true, font = "RobotoCondensed", bg = c(26, 16, 10), fg = c(246, 138, 54), dim = c(150, 90, 44), hand = c(244, 122, 44), cap = c(20, 20, 22) },
	z33Line = { font = "RobotoMono", bg = c(28, 24, 14), fg = c(248, 158, 60), dim = c(120, 80, 36), acc = c(248, 158, 60), lcd = true },
	gdbClock = { bg = c(12, 18, 20), fg = c(118, 226, 226), dim = c(54, 104, 104), acc = c(118, 226, 226), lcd = true },
	gdbLine = { font = "RobotoMono", bg = c(12, 17, 20), fg = c(118, 226, 226), dim = c(54, 104, 104), acc = c(118, 226, 226), style = "two", lcd = true },
	ae86Clock = { bg = c(9, 16, 16), fg = c(92, 226, 214), dim = c(44, 96, 92), acc = c(92, 226, 214), lcd = true, tall = 0.68 },
	ct9aClock = { bg = c(20, 14, 10), fg = c(248, 140, 52), dim = c(110, 64, 30), acc = c(248, 140, 52), lcd = true },
	supraLine = { acc = c(96, 214, 170), bg = c(13, 18, 17), dim = c(22, 40, 34), fg = c(96, 214, 170), font = "RobotoMono", lcd = false },
	claClock = { acc = c(232, 234, 238), bg = c(13, 13, 24), dim = c(60, 62, 76), fg = c(232, 234, 238) },
	claNav = { acc = c(214, 60, 48), bg = c(18, 20, 26), dim = c(168, 170, 178), fg = c(238, 238, 240), font = "Arimo", home = "wide", item = c(232, 232, 236), listAl = "l", park = "plan", radio = "FM", sel = c(110, 40, 38), strip = "bottom", top = "topS" },
	cls63Clock = { cap = c(180, 182, 186), fg = c(228, 230, 232), painted = true },
	cls63Dash = { acc = c(236, 236, 230), bg = c(24, 25, 27), dim = c(90, 90, 92), fg = c(236, 236, 230) },
	cls63Nav = { acc = c(204, 34, 40), bg = c(16, 16, 18), card = c(58, 58, 62), dim = c(160, 160, 164), fg = c(240, 240, 242), font = "SourceSansPro", home = "command", item = c(230, 230, 232), park = "plan", radio = "FM", round = 2, sel = c(120, 20, 24), strip = "bottom" },
	g63Clock = { acc = c(232, 234, 238), bg = c(13, 14, 26), dim = c(60, 62, 76), fg = c(232, 234, 238) },
	g63Nav = { acc = c(232, 150, 56), bg = c(18, 20, 26), dim = c(168, 170, 178), fg = c(238, 238, 240), font = "Arimo", home = "wide", item = c(232, 232, 236), listAl = "l", park = "plan", radio = "FM", sel = c(70, 84, 112), strip = "bottom", top = "topS" },
	lx57Nav = { acc = c(96, 150, 214), bg = c(20, 24, 30), dim = c(166, 170, 178), fg = c(238, 238, 240), font = "Arimo", home = "wide", item = c(232, 232, 236), listAl = "l", park = "plan", radio = "FM", sel = c(58, 78, 112), strip = "bottom", top = "topS" },
	r34Lcd = { acc = c(32, 35, 28), bg = c(134, 139, 114), dim = c(104, 108, 88), fg = c(32, 35, 28), font = "Arimo", lcd = true },
	r34Line = { acc = c(30, 34, 28), bg = c(120, 128, 112), dim = c(96, 102, 88), fg = c(30, 34, 28), font = "RobotoMono", lcd = true },
	gc8Clock = { acc = c(92, 220, 120), bg = c(8, 12, 10), dim = c(20, 34, 26), fg = c(92, 220, 120) },
	zc6Red = { acc = c(255, 58, 40), bg = c(12, 5, 5), dim = c(110, 26, 20), fg = c(255, 58, 40), font = "Arimo", lcd = true },
	cp9aClimate = { acc = c(255, 170, 70), bg = c(9, 12, 38), dim = c(52, 46, 54), fg = c(255, 170, 70), font = "RobotoMono", lcd = true },
	cp9aClock = { acc = c(255, 178, 62), bg = c(9, 12, 34), dim = c(38, 36, 48), fg = c(255, 178, 62), font = "RobotoMono", lcd = true },
	cp9aRadio = { acc = c(120, 214, 236), bg = c(7, 8, 12), dim = c(22, 44, 52), fg = c(120, 214, 236), font = "RobotoMono", lcd = true },
	cp9aTClimate = { acc = c(255, 170, 70), bg = c(9, 12, 38), dim = c(52, 46, 54), fg = c(255, 170, 70), font = "RobotoMono", lcd = true },
	cp9aTClock = { acc = c(255, 178, 62), bg = c(9, 12, 34), dim = c(38, 36, 48), fg = c(255, 178, 62), font = "RobotoMono", lcd = true },
	cp9aTRadio = { acc = c(120, 214, 236), bg = c(7, 8, 12), dim = c(22, 44, 52), fg = c(120, 214, 236), font = "RobotoMono", lcd = true },
	ct9aRadio = { acc = c(255, 62, 40), bg = c(14, 8, 8), dim = c(108, 30, 22), fg = c(255, 62, 40), font = "RobotoMono", lcd = true },
	cz4aMid = { acc = c(92, 160, 232), bg = c(5, 6, 9), dim = c(120, 136, 158), fg = c(226, 232, 240), font = "Arimo", lcd = true },
	chaserClock = { acc = c(255, 104, 36), bg = c(9, 8, 8), dim = c(112, 48, 20), fg = c(255, 104, 36), lcd = true },
	supraClock = { acc = c(24, 28, 30), bg = c(96, 102, 104), dim = c(82, 88, 90), fg = c(24, 28, 30), font = "RobotoMono", lcd = true },
} :: { [string]: any }

Data.CARS = {
	astin_dbx = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "dbx", at = v(0.3913, -0.0331, -0.1628), face = v(0, 0.6005, 0.7996), w = 0.2436, h = 0.1133 },
		},
		mirrors = {
			I = { at = v(0.3788, 0.3239, -0.0243), face = v(-0.2356, 0.1248, 0.9638), w = 0.24, h = 0.0615, push = 0, o = "188601990099009900990099019902970495118821783069" },
			L = { at = v(-0.5926, 0.1156, -0.0914), face = v(0.4271, 0.0284, 0.9037), w = 0.1991, h = 0.1403, push = 0.0042, o = "567845832989129500990099009602920688118218742564" },
			R = { at = v(1.375, 0.1153, -0.0911), face = v(-0.4253, 0.0285, 0.9046), w = 0.199, h = 0.14, push = 0.0038, o = "204416541070048800990099029907961192178725803573" },
		},
	},
	audy_r8 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "rings", at = v(0.3609, -0.0666, -0.1855), face = v(-0.0486, 0.6114, 0.7898), w = 0.1387, h = 0.0789 },
		},
		mirrors = {
			I = { at = v(0.3395, 0.3151, -0.0965), face = v(-0.2428, -0.1022, 0.9647), w = 0.2007, h = 0.053, push = 0.0001, o = "178309900595029800990099009901980495099016832376" },
			L = { at = v(-0.5728, 0.1115, -0.1862), face = v(0.3026, 0.0367, 0.9524), w = 0.1811, h = 0.1128, push = 0, o = "548441892692139505970198009900990099089928964592" },
			R = { at = v(1.2543, 0.1132, -0.1781), face = v(-0.4627, 0.0367, 0.8857), w = 0.1818, h = 0.1124, push = 0, o = "144610580672048502940097009900990099009102710754" },
		},
	},
	audy_r8_4s = {
		has = "small",
		why = "no middle screen on the real one: three knobs with little displays",
		panels = {
			{ kind = "knob", look = "ringsKnob", at = v(0.3158, -0.0919, -0.0831), face = v(-0.1246, 0.1786, 0.976), w = 0.0249, h = 0.0249, n = 2 },
			{ kind = "knob", look = "ringsKnob", at = v(0.3807, -0.0915, -0.0763), face = v(-0.1246, 0.1786, 0.976), w = 0.0235, h = 0.0235, n = 1 },
			{ kind = "knob", look = "ringsKnob", at = v(0.4456, -0.0915, -0.0701), face = v(-0.1246, 0.1786, 0.976), w = 0.0223, h = 0.0223, n = 2 },
		},
		mirrors = {
			I = { at = v(0.3596, 0.3243, -0.119), face = v(0, -0.0452, 0.999), w = 0.2063, h = 0.053, push = 0, o = "257507930099009900990099019902980397069416842971" },
			L = { at = v(-0.5641, 0.1371, -0.1223), face = v(0.2712, 0.0507, 0.9612), w = 0.1658, h = 0.1065, push = 0.0009, o = "689357954196269713970398009900990099049910992798" },
			R = { at = v(1.2822, 0.1366, -0.1045), face = v(-0.4837, 0.051, 0.8737), w = 0.1677, h = 0.1059, push = 0.0018, o = "063304440259027301860095009900990099009400890271" },
		},
	},
	audy_r8_lw = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "ringsLw", at = v(0.3693, -0.0608, -0.1694), face = v(-0.0461, 0.6237, 0.7803), w = 0.1391, h = 0.0793 },
		},
		mirrors = {
			I = { at = v(0.3479, 0.3214, -0.0803), face = v(-0.2428, -0.1024, 0.9647), w = 0.2011, h = 0.0531, push = 0.0001, o = "178209900595029800990099009901980495099016832376" },
			L = { at = v(-0.5665, 0.1186, -0.1701), face = v(0.3026, 0.0367, 0.9524), w = 0.1812, h = 0.1128, push = 0.0005, o = "558442892692139505970198009900990099079928964692" },
			R = { at = v(1.2659, 0.1184, -0.1659), face = v(-0.4447, 0.0367, 0.8949), w = 0.1819, h = 0.1124, push = 0.0013, o = "144510580672048502940097009900990099009102710653" },
		},
	},
	bentlee_bentayga = {
		has = "both",
		hide = "ScreenLit",
		panels = {
			{ kind = "screen", look = "bentayga", at = v(0.3865, -0.0629, -0.1532), face = v(0, 0.4549, 0.8905), w = 0.1691, h = 0.1135 },
			{ kind = "needle", look = "bentaygaClock", at = v(0.3867, 0.0726, -0.2683), face = v(0.0018, 0.3769, 0.9262), w = 0.0419, h = 0.042 },
			{ kind = "knob", look = "bentaygaKnob", at = v(0.3394, -0.1622, -0.0944), face = v(0.0012, 0.4086, 0.9127), w = 0.0271, h = 0.0271, n = 1 },
			{ kind = "knob", look = "bentaygaKnob", at = v(0.4348, -0.162, -0.0945), face = v(-0.0001, 0.4083, 0.9128), w = 0.0273, h = 0.0275, n = 2 },
		},
		mirrors = {
			I = { at = v(0.3968, 0.3562, -0.0563), face = v(0, 0, 1), w = 0.2482, h = 0.0609, push = 0, o = "128801990099009900990099019901990397118923773367" },
			L = { at = v(-0.6222, 0.1279, -0.0946), face = v(0.3077, 0.1001, 0.9462), w = 0.1786, h = 0.1353, push = 0.0008, o = "489133951997119906990299009900970093049017874484" },
			R = { at = v(1.3964, 0.1277, -0.0943), face = v(-0.3077, 0.1001, 0.9462), w = 0.1797, h = 0.135, push = 0.0014, o = "085204660280008700920096009902990698099412811555" },
		},
	},
	bentlee_contgt = {
		has = "both",
		panels = {
			{ kind = "screen", look = "contgt", at = v(0.4035, -0.0721, -0.0823), face = v(-0.0186, 0.4535, 0.8911), w = 0.1657, h = 0.1048, roll = 0.62 },
			{ kind = "needle", look = "contgtClock", at = v(0.4068, 0.0569, -0.1819), face = v(0.0032, 0.3651, 0.931), w = 0.0354, h = 0.0354 },
		},
		mirrors = {
			I = { at = v(0.3956, 0.3456, 0.1035), face = v(-0.2829, -0.0389, 0.9584), w = 0.2255, h = 0.0507, push = 0.0024, o = "086805910397039802990199009900990099069924853472" },
			L = { at = v(-0.5816, 0.1094, -0.0054), face = v(0.4614, 0.0003, 0.8872), w = 0.1907, h = 0.127, push = 0.0001, o = "587941813084198708890193009600990399119819922579" },
			R = { at = v(1.3962, 0.1089, -0.0047), face = v(-0.4614, 0.0003, 0.8872), w = 0.1916, h = 0.1263, push = 0.0003, o = "194417601468128009900697029900990095018606792073" },
		},
	},
	bentz_cla45 = {
		has = "both",
		panels = {
			{ kind = "seg", look = "claClock", at = v(0.017, -0.0057, -0.2268), face = v(0, 0.2419, 0.9703), w = 0.018, h = 0.0065, push = 0.0036 },
			{ kind = "screen", look = "claNav", at = v(0.365, 0.1341, -0.1682), face = v(0, 0.0995, 0.995), w = 0.154, h = 0.093, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.365, 0.3716, -0.0378), face = v(-0.3358, -0.1306, 0.9328), w = 0.229, h = 0.053, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-0.5518, 0.1641, -0.2145), face = v(0.3577, 0.0692, 0.9313), w = 0.1839, h = 0.1234, push = 0.0001, o = "509720990999069905990498039702960195009400931390" },
			R = { at = v(1.2818, 0.1641, -0.2145), face = v(-0.3578, 0.0695, 0.9312), w = 0.1838, h = 0.1234, push = 0.0001, o = "035000800091009401950296039704980599069907991086" },
		},
	},
	bentz_cls63s = {
		has = "both",
		panels = {
			{ kind = "needle", look = "cls63Clock", at = v(0.38, -0.0541, -0.0993), face = v(0, 0.1961, 0.9806), w = 0.036, h = 0.036, push = 0.0036 },
			{ kind = "screen", look = "cls63Nav", at = v(0.379, 0.0224, -0.1608), face = v(0, 0.158, 0.9874), w = 0.152, h = 0.069, push = 0.0036 },
			{ kind = "seg", look = "cls63Dash", at = v(0, 0.0351, -0.2299), face = v(0, 0.2419, 0.9703), w = 0.026, h = 0.01, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.38, 0.3464, 0.038), face = v(-0.3205, -0.0943, 0.9426), w = 0.239, h = 0.053, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-0.5655, 0.1854, -0.0478), face = v(0.3804, 0, 0.9248), w = 0.1799, h = 0.13, push = 0, o = "709939991499079904980297019601950094019206904485" },
			R = { at = v(1.3321, 0.1854, -0.0478), face = v(-0.3804, 0, 0.9248), w = 0.1799, h = 0.13, push = 0, o = "013000610086019302960398049905990699089910941556" },
		},
	},
	bentz_g63 = {
		has = "both",
		panels = {
			{ kind = "seg", look = "g63Clock", at = v(0.0155, 0.0155, -0.2002), face = v(0, 0.225, 0.9744), w = 0.016, h = 0.007, push = 0.0036 },
			{ kind = "screen", look = "g63Nav", at = v(0.37, 0.1011, -0.0889), face = v(0, 0.0995, 0.995), w = 0.16, h = 0.096, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.37, 0.5866, -0.0829), face = v(-0.3205, -0.0943, 0.9426), w = 0.239, h = 0.055, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-0.5697, 0.1876, -0.2195), face = v(0.0964, 0, 0.9953), w = 0.1678, h = 0.1272, push = 0, o = "399617991099059902990199009900990399089914995199" },
			R = { at = v(1.3097, 0.1876, -0.2195), face = v(-0.0964, 0, 0.9953), w = 0.1678, h = 0.1272, push = 0, o = "046100830090009500980099009900990097009200860049" },
		},
	},
	bentz_gls = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "gls", at = v(0.3435, 0.0579, -0.1737), face = v(-0.0073, 0.1087, 0.994), w = 0.3573, h = 0.1301 },
		},
		mirrors = {
			I = { at = v(0.3939, 0.3682, -0.0419), face = v(-0.1468, -0.1321, 0.9803), w = 0.2159, h = 0.0544, push = 0.0001, o = "035401960099009900990099009900990099019904983196" },
			L = { at = v(-0.5642, 0.1165, -0.1251), face = v(0.3661, -0.0108, 0.9305), w = 0.1773, h = 0.1334, push = 0.0002, o = "659848992199099903990097009600940091038808852181" },
			R = { at = v(1.3516, 0.1161, -0.1249), face = v(-0.3659, -0.0109, 0.9306), w = 0.1772, h = 0.1331, push = 0.0002, o = "003500530079009000960199039905990898109514901977" },
		},
	},
	bentz_s680 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "s680", at = v(0.4007, -0.0599, -0.0867), face = v(0, 0.6338, 0.7735), w = 0.257, h = 0.2494 },
		},
		mirrors = {
			I = { at = v(0.3991, 0.3511, 0.1235), face = v(0, 0, 1), w = 0.2223, h = 0.0528, push = 0, o = "188103970199009900990099009900990099019902971486" },
			L = { at = v(-0.5621, 0.147, -0.1045), face = v(0.3219, 0.0026, 0.9468), w = 0.1636, h = 0.1176, push = 0.0014, o = "689155933895229710980399009900990096039314883075" },
			R = { at = v(1.3421, 0.1466, -0.0966), face = v(-0.4908, 0.0007, 0.8713), w = 0.1645, h = 0.1171, push = 0.0014, o = "073305450362027700880096009900990299069511842567" },
		},
	},
	bentz_sl65bs = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "sl65", at = v(0.4107, -0.0926, -0.1284), face = v(0, 0.5919, 0.806), w = 0.163, h = 0.0927 },
		},
		mirrors = {
			I = { at = v(0.4101, 0.3357, 0.0672), face = v(0, -0.0801, 0.9968), w = 0.2065, h = 0.0471, push = 0, o = "277211890495029801990199009900990099019911882973" },
			L = { at = v(-0.5536, 0.1232, -0.1128), face = v(0.3239, 0.0183, 0.9459), w = 0.1997, h = 0.1149, push = 0, o = "288617970899029900990099009900970395119338905788" },
			R = { at = v(1.3759, 0.123, -0.1126), face = v(-0.3239, 0.0183, 0.9459), w = 0.2003, h = 0.1147, push = 0, o = "097202820091009600990099009902980496068809611141" },
		},
	},
	bentz_sls = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "sls", at = v(0.4266, -0.0365, -0.1128), face = v(0, 0.3247, 0.9458), w = 0.1484, h = 0.089 },
		},
		mirrors = {
			I = { at = v(0.4209, 0.3067, -0.0214), face = v(-0.226, 0.0098, 0.9741), w = 0.2026, h = 0.0538, push = 0.0001, o = "238006940099009900990199039704960595089211891585" },
			L = { at = v(-0.5087, 0.202, 0.0374), face = v(0.3916, 0.0084, 0.9201), w = 0.1644, h = 0.1101, push = 0.0001, o = "609347973199189909990399009700960094019219904287" },
			R = { at = v(1.3627, 0.202, 0.0377), face = v(-0.3936, 0.0045, 0.9193), w = 0.1648, h = 0.11, push = 0, o = "053902520068008000900096019903990599079809801257" },
		},
	},
	bnw_330i_g20 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "g20", at = v(0.365, 0.0262, -0.165), face = v(-0.1315, 0.3406, 0.931), w = 0.2579, h = 0.1008 },
		},
		mirrors = {
			I = { at = v(0.3719, 0.3202, 0.0025), face = v(0, 0.0054, 1), w = 0.2365, h = 0.06, push = 0, o = "307318830594039702980199009900990099019908942181" },
			L = { at = v(-0.5588, 0.1313, -0.1005), face = v(0.3259, 0.0407, 0.9445), w = 0.1643, h = 0.1119, push = 0.0007, o = "559434980999009900990098029705960994149130874783" },
			R = { at = v(1.2984, 0.1312, -0.0838), face = v(-0.4815, 0.0398, 0.8756), w = 0.1637, h = 0.1112, push = 0.0008, o = "044500650090009900990099029703940491078511701554" },
		},
	},
	bnw_m3_e92 = {
		has = "small",
		panels = {
			{ kind = "line", look = "e92Line", at = v(0.3669, -0.1132, -0.1088), face = v(-0.0728, 0.0333, 0.9968), w = 0.135, h = 0.0206 },
		},
		mirrors = {
			I = { at = v(0.3581, 0.3241, 0.0625), face = v(0.0007, -0.0527, 0.9986), w = 0.2422, h = 0.0588, push = 0.0005, o = "277310900794049603970299019900990099009902980495" },
			L = { at = v(-0.5385, 0.0909, -0.1432), face = v(0.2775, 0.0178, 0.9606), w = 0.1781, h = 0.1168, push = 0.0007, o = "629244982899149904980096009504930992168925833975" },
			R = { at = v(1.2593, 0.0906, -0.1429), face = v(-0.2773, 0.0191, 0.9606), w = 0.1784, h = 0.1168, push = 0.0007, o = "053801560071008401940299049906950789098216732458" },
		},
	},
	bnw_m3_f80 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "f82", at = v(0.37, 0.104, -0.2783), face = v(0, 0.0995, 0.995), w = 0.2276, h = 0.0838, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.366, 0.353, 0.015), face = v(-0.1567, -0.1273, 0.9794), w = 0.251, h = 0.051, push = 0.002, o = "059403960198009900990099009900990099019803960594" },
			L = { at = v(-0.5348, 0.1249, -0.0903), face = v(0.2897, 0.0176, 0.957), w = 0.1965, h = 0.1249, push = 0.0017, o = "579835992099129808980597029501940093029110884082" },
			R = { at = v(1.2699, 0.1249, -0.0896), face = v(-0.292, 0.018, 0.9563), w = 0.1904, h = 0.1249, push = 0.0021, o = "004101640180028803920495059705990599069810901559" },
		},
	},
	bnw_m4_f82 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "f82", at = v(0.37, 0.104, -0.2783), face = v(0, 0.0995, 0.995), w = 0.2276, h = 0.0838, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.366, 0.307, -0.025), face = v(-0.1561, -0.1561, 0.9753), w = 0.251, h = 0.051, push = 0.002, o = "059403960198009900990099009900990099019803960594" },
			L = { at = v(-0.5333, 0.1247, -0.0944), face = v(0.2807, 0.0219, 0.9595), w = 0.1892, h = 0.1216, push = 0.0021, o = "659552983599189908980397009500930091088730834879" },
			R = { at = v(1.2668, 0.1245, -0.094), face = v(-0.281, 0.022, 0.9595), w = 0.1901, h = 0.1212, push = 0.0013, o = "033400480064008000900295049905990899119016682050" },
		},
	},
	bnw_m5_e60 = {
		has = "screen",
		hide = "Screen3",
		panels = {
			{ kind = "screen", look = "e60", at = v(0.3705, 0.0305, -0.2578), face = v(0, -0.222, 0.9751), w = 0.1881, h = 0.0792 },
		},
		mirrors = {
			I = { at = v(0.3664, 0.355, 0.1368), face = v(0, -0.0634, 0.998), w = 0.235, h = 0.0582, push = 0, o = "287313870794059603970299019900990099009901991486" },
			L = { at = v(-0.5475, 0.1171, -0.0735), face = v(0.2508, 0.0346, 0.9674), w = 0.1654, h = 0.1197, push = 0, o = "579445973199179905990099009702951192238940865484" },
			R = { at = v(1.2848, 0.1171, -0.0733), face = v(-0.2508, 0.0345, 0.9674), w = 0.1663, h = 0.1194, push = 0, o = "054201540068008200930099029904960788107613591545" },
		},
	},
	bnw_m5_f90 = {
		has = "screen",
		hide = "ScreenLit",
		panels = {
			{ kind = "screen", look = "f90", at = v(0.3967, 0.0676, -0.1865), face = v(-0.1317, 0.1889, 0.9731), w = 0.2794, h = 0.0984 },
		},
		mirrors = {
			I = { at = v(0.3917, 0.3233, 0.0521), face = v(-0.0375, 0.027, 0.9989), w = 0.2382, h = 0.0585, push = 0, o = "297218830595039702980199009900990099009911892478" },
			L = { at = v(-0.5682, 0.128, -0.0996), face = v(0.3253, 0.0461, 0.9445), w = 0.1745, h = 0.1198, push = 0.0003, o = "519333971199009900990098029705960894159128874583" },
			R = { at = v(1.362, 0.1279, -0.0993), face = v(-0.3251, 0.0462, 0.9445), w = 0.1748, h = 0.1197, push = 0.0003, o = "064902670088009900990099029703940490088412701654" },
		},
	},
	bugotti_chiron = {
		has = "small",
		panels = {
			{ kind = "dome", look = "chironKnob", at = v(0.3939, -0.0204, -0.1694), face = v(0, 0.32, 0.947), w = 0.0262, h = 0.0262, n = 1 },
			{ kind = "dome", look = "chironKnob", at = v(0.3951, -0.0537, -0.1257), face = v(0, 0.32, 0.947), w = 0.0262, h = 0.0262, n = 2 },
			{ kind = "dome", look = "chironKnob", at = v(0.3943, -0.0885, -0.0837), face = v(0, 0.32, 0.947), w = 0.0262, h = 0.0262, n = 3 },
			{ kind = "dome", look = "chironKnob", at = v(0.3934, -0.1217, -0.0436), face = v(0, 0.32, 0.947), w = 0.0262, h = 0.0262, n = 4 },
		},
		mirrors = {
			I = { at = v(0.3813, 0.2614, 0.0954), face = v(-0.342, 0.0006, 0.9397), w = 0.2126, h = 0.0578, push = 0.0001, o = "316923771486069302980099009902980793158523773169" },
			L = { at = v(-0.6037, 0.1207, -0.0238), face = v(0.4911, 0.0161, 0.871), w = 0.1668, h = 0.1155, push = 0.0003, o = "709661994499299914960492008800840079087524703766" },
			R = { at = v(1.3843, 0.1205, -0.0234), face = v(-0.4913, 0.0161, 0.8708), w = 0.167, h = 0.1154, push = 0.0003, o = "032900380055007003850795109915991998249029753361" },
		},
	},
	bugotti_chiron_pursport = {
		has = "small",
		panels = {
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.0248, -0.1524), face = v(0.0026, 0.3198, 0.9475), w = 0.0255, h = 0.0255, n = 1 },
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.0615, -0.1071), face = v(-0.0194, 0.3337, 0.9425), w = 0.0255, h = 0.0255, n = 2 },
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.0978, -0.0642), face = v(-0.0105, 0.3264, 0.9452), w = 0.0255, h = 0.0255, n = 3 },
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.1323, -0.025), face = v(-0.003, 0.3083, 0.9513), w = 0.0255, h = 0.0255, n = 4 },
		},
		mirrors = {
			I = { at = v(0.3813, 0.2614, 0.0954), face = v(-0.342, 0.0006, 0.9397), w = 0.2126, h = 0.0578, push = 0.0001, o = "316923771486069302980099009902980793158523773169" },
			L = { at = v(-0.6037, 0.1207, -0.0238), face = v(0.4911, 0.0161, 0.871), w = 0.1668, h = 0.1155, push = 0.0004, o = "709661994499299914960492008800840079087524703766" },
			R = { at = v(1.3843, 0.1205, -0.0234), face = v(-0.4913, 0.0161, 0.8708), w = 0.167, h = 0.1154, push = 0.0011, o = "032900380055007003850795109915991998249029753361" },
		},
	},
	bugotti_chiron_supersport = {
		has = "small",
		panels = {
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.0216, -0.1585), face = v(0, 0.3061, 0.952), w = 0.0255, h = 0.0255, n = 1 },
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.0575, -0.1132), face = v(0, 0.3065, 0.9519), w = 0.0255, h = 0.0255, n = 2 },
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.0937, -0.0705), face = v(0, 0.3053, 0.9523), w = 0.0255, h = 0.0255, n = 3 },
			{ kind = "dome", look = "chironKnob", at = v(0.39, -0.1309, -0.0289), face = v(0, 0.3053, 0.9523), w = 0.0255, h = 0.0255, n = 4 },
		},
		mirrors = {
			I = { at = v(0.3815, 0.262, 0.0905), face = v(-0.342, 0.0007, 0.9397), w = 0.2131, h = 0.0578, push = 0.0001, o = "306923771486069302980099009902980793148623773168" },
			L = { at = v(-0.6039, 0.1215, -0.0288), face = v(0.4915, 0.016, 0.8707), w = 0.1674, h = 0.1161, push = 0.0002, o = "719560984599299914970493008800840079087523703665" },
			R = { at = v(1.3844, 0.1212, -0.0286), face = v(-0.4915, 0.016, 0.8707), w = 0.1674, h = 0.1158, push = 0.0002, o = "032900400054007002850695109915992099249029753462" },
		},
	},
	bugotti_veyron = {
		has = "clock",
		panels = {
			{ kind = "needle", look = "veyronClock", at = v(0.39, 0.024, -0.1564), face = v(0, 0.705, 0.709), w = 0.0496, h = 0.0496, push = 0.0045 },
			{ kind = "round", look = "veyronRound", at = v(0.39, -0.063, -0.0696), face = v(0, 0.6142, 0.7891), w = 0.0409, h = 0.0406, n = 1 },
			{ kind = "round", look = "veyronRound", at = v(0.39, -0.1411, -0.0045), face = v(0.0006, 0.6843, 0.7292), w = 0.041, h = 0.0407, n = 2 },
		},
		mirrors = {
			I = { at = v(0.3749, 0.3055, 0.084), face = v(-0.3323, -0.0407, 0.9423), w = 0.1901, h = 0.0509, push = 0, o = "256519711081059100970099009904991095198931814072" },
			L = { at = v(-0.4868, 0.1744, 0.0787), face = v(0.4779, 0.0023, 0.8784), w = 0.1688, h = 0.0941, push = 0.0004, o = "558645933398219911990398009600940192089028864283" },
			R = { at = v(1.2674, 0.1742, 0.079), face = v(-0.4781, 0.0028, 0.8783), w = 0.1691, h = 0.0938, push = 0.0018, o = "124406540166007800880196039904990697099012711656" },
		},
	},
	bugotti_veyron_sport = {
		has = "clock",
		panels = {
			{ kind = "needle", look = "veyronSClock", at = v(0.3932, 0.0134, -0.14), face = v(0.0022, 0.6863, 0.7273), w = 0.0519, h = 0.0452 },
			{ kind = "round", look = "veyronRound", at = v(0.3926, -0.0738, -0.0576), face = v(0.0076, 0.5994, 0.8004), w = 0.0488, h = 0.0487, n = 1 },
			{ kind = "round", look = "veyronRound", at = v(0.3934, -0.1521, 0.0044), face = v(0.0017, 0.6576, 0.7533), w = 0.0449, h = 0.0479, n = 2 },
		},
		mirrors = {
			I = { at = v(0.3921, 0.2742, 0.1098), face = v(0, -0.0135, 0.9999), w = 0.1929, h = 0.0528, push = 0, o = "327222781486069402990099009902980893168530733767" },
			L = { at = v(-0.5686, 0.163, 0.0752), face = v(0.496, 0.0137, 0.8682), w = 0.1872, h = 0.1213, push = 0.0009, o = "558743902793139505970199009900990099119834975394" },
			R = { at = v(1.3549, 0.1628, 0.075), face = v(-0.4955, 0.0139, 0.8685), w = 0.1899, h = 0.121, push = 0.0008, o = "124609570672038501940097009900990099018802650646" },
		},
	},
	bugotti_veyron_top = {
		has = "clock",
		panels = {
			{ kind = "needle", look = "veyronSClock", at = v(0.3919, 0.0161, -0.138), face = v(-0.0002, 0.671, 0.7414), w = 0.0488, h = 0.0479 },
			{ kind = "round", look = "veyronRound", at = v(0.3933, -0.0738, -0.0533), face = v(0.0041, 0.602, 0.7985), w = 0.0498, h = 0.0505, n = 1 },
			{ kind = "round", look = "veyronRound", at = v(0.3934, -0.1522, 0.009), face = v(0.0067, 0.6634, 0.7483), w = 0.0492, h = 0.0486, n = 2 },
		},
		mirrors = {
			I = { at = v(0.392, 0.2736, 0.1147), face = v(0, -0.0135, 0.9999), w = 0.1918, h = 0.0528, push = 0, o = "307222781586069402990099009902990991158527763668" },
			L = { at = v(-0.5685, 0.1624, 0.08), face = v(0.496, 0.0136, 0.8682), w = 0.1864, h = 0.1205, push = 0.0013, o = "538743902793139505970198009900990099109832975194" },
			R = { at = v(1.3548, 0.1623, 0.0798), face = v(-0.4955, 0.014, 0.8685), w = 0.1891, h = 0.1202, push = 0.0008, o = "124709570672038602940098009900990099018802670648" },
		},
	},
	dearb_focus_rs = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "focus", at = v(0.3498, 0.034, -0.1309), face = v(-0.0176, 0.5835, 0.812), w = 0.1565, h = 0.0927 },
			{ kind = "dial", look = "focusDial", at = v(0.3013, 0.1118, -0.3092), face = v(-0.3609, 0.2783, 0.8901), w = 0.0384, h = 0.0384, dial = "foOilT", push = 0.007 },
			{ kind = "dial", look = "focusDial", at = v(0.345, 0.1134, -0.2921), face = v(-0.3598, 0.2765, 0.8911), w = 0.0369, h = 0.0369, dial = "foBoost", push = 0.007 },
			{ kind = "dial", look = "focusDial", at = v(0.3868, 0.1139, -0.2753), face = v(-0.3613, 0.2765, 0.8905), w = 0.0354, h = 0.0354, dial = "foOilP", push = 0.007 },
		},
		mirrors = {
			I = { at = v(0.3555, 0.3748, 0.0819), face = v(-0.1035, -0.181, 0.978), w = 0.1752, h = 0.0414, push = 0.0001, o = "177407890496029701980099009900990099019915913173" },
			L = { at = v(-0.5437, 0.1127, -0.1692), face = v(0.3674, 0.0604, 0.9281), w = 0.1869, h = 0.1283, push = 0.0003, o = "529239992299069900990098009602940692119033885287" },
			R = { at = v(1.2775, 0.1127, -0.169), face = v(-0.3675, 0.0608, 0.928), w = 0.1868, h = 0.1281, push = 0.0002, o = "064700600077009300990199039905960793098810661147" },
		},
	},
	ferrara_458speciale = {
		has = "none",
		why = "the real one shows everything beside the rev counter (the clusters' part)",
		mirrors = {
			I = { at = v(0.3346, 0.2952, 0.0973), face = v(-0.3279, -0.1852, 0.9264), w = 0.2343, h = 0.056, push = 0.0008, o = "075203670187009800990099019902990698179531894281" },
			L = { at = v(-0.6896, 0.0581, -0.0011), face = v(0.4419, 0.0062, 0.897), w = 0.1806, h = 0.1149, push = 0.0001, o = "538541892593119501970099009901990599149733924788" },
			R = { at = v(1.3757, 0.0579, -0.0013), face = v(-0.4419, 0.0062, 0.897), w = 0.184, h = 0.1147, push = 0.0004, o = "144710590575038801980099009900970193038408661351" },
		},
	},
	ferrara_458spider = {
		has = "none",
		why = "the real one shows everything beside the rev counter (the clusters' part)",
		mirrors = {
			I = { at = v(0.343, 0.3039, 0.1015), face = v(0, 0, 1), w = 0.237, h = 0.0548, push = 0, o = "267411900298009900990099009901990496099222783268" },
			L = { at = v(-0.6936, 0.0598, -0.0206), face = v(0.4415, 0.0018, 0.8973), w = 0.1818, h = 0.1153, push = 0.0005, o = "528440882592119501970099009901990599149733924787" },
			R = { at = v(1.3797, 0.0597, -0.0209), face = v(-0.4415, 0.0019, 0.8973), w = 0.185, h = 0.1151, push = 0.0011, o = "154810590574038801970099009900970193038508661353" },
		},
	},
	ferrara_599 = {
		has = "small",
		panels = {
			{ kind = "line", look = "f599", at = v(0.3966, -0.1494, -0.1104), face = v(0, 0.6099, 0.7925), w = 0.0985, h = 0.0237 },
		},
		mirrors = {
			I = { at = v(0.3948, 0.3275, 0.1487), face = v(0.0001, 0.0065, 1), w = 0.2299, h = 0.0577, push = 0.0001, o = "267412890596039802990199009900990099039817842774" },
			L = { at = v(-0.5847, 0.1087, -0.106), face = v(0.4928, 0.0119, 0.8701), w = 0.2049, h = 0.1224, push = 0.0015, o = "537745833389209407980099009900971094279143865783" },
			R = { at = v(1.3787, 0.1085, -0.1056), face = v(-0.4927, 0.012, 0.8701), w = 0.2053, h = 0.122, push = 0.0012, o = "214716550967047900910099009901990588087213551642" },
		},
	},
	ferrara_california = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "california", at = v(0.38, -0.0953, -0.0761), face = v(0, 0.459, 0.8884), w = 0.1408, h = 0.0703 },
		},
		mirrors = {
			I = { at = v(0.371, 0.2813, 0.0562), face = v(-0.4347, 0.0155, 0.9004), w = 0.2561, h = 0.0586, push = 0.0005, o = "218108920298009900990099009901980495109022773168" },
			L = { at = v(-0.5694, 0.0805, -0.029), face = v(0.4422, 0.0499, 0.8955), w = 0.1872, h = 0.1189, push = 0.0001, o = "407628841792099703990099009800950390108418752767" },
			R = { at = v(1.3301, 0.0803, -0.0286), face = v(-0.4423, 0.05, 0.8955), w = 0.1873, h = 0.1191, push = 0.0001, o = "225914710782029000960099009904990895158924803270" },
		},
	},
	lambrini_countach = {
		has = "small",
		panels = {
			{ kind = "line", look = "countach", at = v(0.3413, -0.0795, -0.162), face = v(0.0014, 0.086, 0.9963), w = 0.0692, h = 0.013 },
		},
		mirrors = {
			I = { at = v(0.3458, 0.2897, 0.202), face = v(-0.1284, -0.1478, 0.9807), w = 0.1962, h = 0.0431, push = 0.0001, o = "256807840496039702980199019900990099009900992497" },
			L = { at = v(-0.6252, 0.1632, -0.1152), face = v(0.3768, 0.101, 0.9208), w = 0.1317, h = 0.0839, push = 0, o = "144910670588029500980099009900990497119432905386" },
			R = { at = v(1.3186, 0.1635, -0.1152), face = v(-0.3768, 0.1018, 0.9207), w = 0.1325, h = 0.0841, push = 0, o = "518532891194049700990099009900980295058809661346" },
		},
	},
	lambrini_huracan = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "huracan", at = v(0.3613, -0.1859, -0.023), face = v(-0.0027, 0.8271, 0.562), w = 0.1146, h = 0.1759 },
		},
		mirrors = {
			I = { at = v(0.3555, 0.2791, -0.1097), face = v(-0.1279, -0.3293, 0.9355), w = 0.2011, h = 0.0495, push = 0.0001, o = "095702760095009900990099019902980497129526893981" },
			L = { at = v(-0.6528, 0.0919, -0.1541), face = v(0.4563, 0.0357, 0.8891), w = 0.1878, h = 0.1002, push = 0.0005, o = "339012920694029700990099019504900884117916763874" },
			R = { at = v(1.3731, 0.0923, -0.1539), face = v(-0.4563, 0.0357, 0.8891), w = 0.1887, h = 0.0999, push = 0, o = "086607870593029600990099049809941491198822832462" },
		},
	},
	lambrini_lp560 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "lp560", at = v(0.3669, -0.0851, -0.1912), face = v(-0.0031, 0.4119, 0.9112), w = 0.144, h = 0.0893 },
			{ kind = "dial", look = "lp560Dial", at = v(0.288, 0.0534, -0.4551), face = v(-0.0008, 0.3906, 0.9206), w = 0.044, h = 0.0434, dial = "lpVolt", push = 0.0045 },
			{ kind = "dial", look = "lp560Dial", at = v(0.3704, 0.0535, -0.4547), face = v(0.0007, 0.3902, 0.9207), w = 0.0413, h = 0.0434, dial = "lpOilT", push = 0.0045 },
			{ kind = "dial", look = "lp560Dial", at = v(0.4523, 0.0534, -0.4551), face = v(0.0006, 0.3886, 0.9214), w = 0.0391, h = 0.0434, dial = "lpOilP", push = 0.0045 },
		},
		mirrors = {
			I = { at = v(0.3611, 0.3192, -0.0891), face = v(-0.2985, -0.1375, 0.9445), w = 0.2341, h = 0.0514, push = 0, o = "085506710492039602970198009900990099129929984285" },
			L = { at = v(-0.6201, 0.1315, -0.1438), face = v(0.4523, 0.0698, 0.8891), w = 0.1878, h = 0.1118, push = 0.0003, o = "678656883690149306960099009903990897169542946293" },
			R = { at = v(1.3541, 0.1314, -0.1434), face = v(-0.4523, 0.0698, 0.8891), w = 0.1886, h = 0.1111, push = 0.0004, o = "133311440964068503930099009900960190038205570638" },
		},
	},
	lambrini_lp570 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "lp570", at = v(0.3583, -0.0773, -0.1965), face = v(0, 0.4833, 0.8755), w = 0.15, h = 0.0935 },
			{ kind = "dial", look = "lp570Dial", at = v(0.2833, 0.0562, -0.4418), face = v(0, 0.3254, 0.9456), w = 0.0463, h = 0.0463, dial = "lpOilP", push = 0.0045 },
			{ kind = "dial", look = "lp570Dial", at = v(0.3618, 0.0563, -0.4416), face = v(-0.0099, 0.3191, 0.9477), w = 0.0461, h = 0.0461, dial = "lpOilT", push = 0.0045 },
			{ kind = "dial", look = "lp570Dial", at = v(0.4432, 0.0562, -0.4418), face = v(0.0033, 0.3253, 0.9456), w = 0.0464, h = 0.0464, dial = "lpVolt", push = 0.0045 },
		},
		mirrors = {
			I = { at = v(0.3588, 0.2929, -0.0892), face = v(0.0089, 0.019, 0.9998), w = 0.247, h = 0.0621, push = 0.0053, o = "267315850595039701990099009900990099039717833070" },
			L = { at = v(-0.6311, 0.127, -0.1797), face = v(0.3491, 0.0358, 0.9364), w = 0.1661, h = 0.0907, push = 0.0006, o = "478535962199129905990198009700960995359460947493" },
			R = { at = v(1.352, 0.127, -0.1794), face = v(-0.3492, 0.0356, 0.9364), w = 0.1667, h = 0.0905, push = 0.0003, o = "135203640077008600930197029903990489046405390625" },
		},
	},
	lambrini_lp640 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "deck", at = v(0.3181, -0.2829, -0.124), face = v(-0.1774, 0.2887, 0.9408), w = 0.1392, h = 0.082 },
		},
		mirrors = {
			I = { at = v(0.3472, 0.2293, 0.0149), face = v(-0.2236, 0, 0.9747), w = 0.2183, h = 0.0444, push = 0, o = "049603970298029801990099009900990099039710902576" },
			L = { at = v(-0.6361, 0.087, -0.1453), face = v(0.3464, 0.0555, 0.9365), w = 0.2016, h = 0.0922, push = 0.0014, o = "127307960699049902990199009900990099099848976895" },
			R = { at = v(1.3504, 0.0872, -0.1449), face = v(-0.3434, 0.0532, 0.9377), w = 0.2031, h = 0.092, push = 0.0017, o = "268703910093009500960097009900990099009101520332" },
		},
	},
	lambrini_lp670 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "spectrum", at = v(0.318, -0.28, -0.1236), face = v(-0.1774, 0.2887, 0.9408), w = 0.1392, h = 0.082 },
		},
		mirrors = {
			I = { at = v(0.3474, 0.2378, 0.0153), face = v(-0.2236, 0, 0.9747), w = 0.2179, h = 0.0553, push = 0, o = "178308910594039602980199009900990099029807932279" },
			L = { at = v(-0.6282, 0.0358, -0.2252), face = v(0.3436, 0.0631, 0.937), w = 0.2039, h = 0.0951, push = 0, o = "457135801693009900990099019902980497059508933590" },
			R = { at = v(1.3545, 0.0358, -0.225), face = v(-0.3436, 0.0631, 0.937), w = 0.2043, h = 0.0948, push = 0, o = "285418640583009900990099009801970295039406910866" },
		},
	},
	lambrini_lp700 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "lp700", at = v(0.375, -0.1082, -0.1521), face = v(0, 0.6918, 0.7221), w = 0.1483, h = 0.0871 },
		},
		mirrors = {
			I = { at = v(0.3665, 0.2485, -0.1082), face = v(-0.3384, -0.2123, 0.9167), w = 0.2063, h = 0.0562, push = 0, o = "297119810990049600990099009901990495118820792970" },
			L = { at = v(-0.6326, 0.1134, -0.2435), face = v(0.235, -0.0282, 0.9716), w = 0.2137, h = 0.1003, push = 0.0002, o = "357719810785038900940098009904951589328348795776" },
			R = { at = v(1.384, 0.1134, -0.2432), face = v(-0.2349, -0.0282, 0.9716), w = 0.214, h = 0.1, push = 0, o = "216517801391099504990099009803940984156720512242" },
		},
	},
	lambrini_lp750 = {
		has = "screen",
		hide = "Cabin_Screen",
		panels = {
			{ kind = "screen", look = "sv", at = v(0.3765, -0.1033, -0.1574), face = v(0, 0.374, 0.927), w = 0.1453, h = 0.0818 },
		},
		mirrors = {
			I = { at = v(0.3682, 0.2506, -0.1092), face = v(-0.3381, -0.2094, 0.9175), w = 0.2121, h = 0.0579, push = 0.0002, o = "396024751287059402970099009902970693138623763465" },
			L = { at = v(-0.6346, 0.1141, -0.2457), face = v(0.2369, -0.0288, 0.9711), w = 0.2282, h = 0.108, push = 0.0013, o = "436825791084068803920096039907932087388055756772" },
			R = { at = v(1.3875, 0.1141, -0.2457), face = v(-0.2369, -0.0288, 0.9711), w = 0.2282, h = 0.108, push = 0.0013, o = "315620741589119307960399009606921279196124442732" },
		},
	},
	lambrini_performante = {
		has = "small",
		why = "three small gauges in one oval glass, no middle screen in this model",
		panels = {
			{ kind = "trio", look = "trio", at = v(0.36, -0.1, -0.2089), face = v(0, 0.2986, 0.9544), w = 0.1156, h = 0.0278 },
		},
		mirrors = {
			I = { at = v(0.3555, 0.281, -0.1074), face = v(-0.1276, -0.3328, 0.9343), w = 0.2007, h = 0.0492, push = 0.0002, o = "105403760096009900990099019902980497129526914282" },
			L = { at = v(-0.6498, 0.0948, -0.1527), face = v(0.4566, 0.0323, 0.8891), w = 0.1881, h = 0.1007, push = 0.0002, o = "339012910694029700990099019504900884118015763775" },
			R = { at = v(1.3705, 0.0948, -0.1523), face = v(-0.4567, 0.0323, 0.889), w = 0.1881, h = 0.1007, push = 0.0002, o = "096607860593029600990099049809941491198822832462" },
		},
	},
	lambrini_revuelto = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "revuelto", at = v(0.3676, -0.0569, -0.0886), face = v(0, 0.7209, 0.6931), w = 0.1353, h = 0.1721 },
			{ kind = "pass", look = "revueltoPass", at = v(0.735, 0.027, -0.265), face = v(0.06, 0.6, 0.8), w = 0.23, h = 0.032, roll = -2.65 },
		},
		mirrors = {
			I = { at = v(0.3657, 0.2935, -0.0256), face = v(0, -0.1101, 0.9939), w = 0.2072, h = 0.0546, push = 0, o = "227809920199009900990099019902980496079317833169" },
			L = { at = v(-0.6616, 0.1398, -0.2145), face = v(0.3615, 0.01, 0.9323), w = 0.2001, h = 0.1045, push = 0.0012, o = "228717901193049600990099019604930790108733855783" },
			R = { at = v(1.3962, 0.1403, -0.2141), face = v(-0.3607, 0.0078, 0.9327), w = 0.2004, h = 0.105, push = 0.0014, o = "137009790686039400990099029705950892118914671543" },
		},
	},
	lambrini_sterrato = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "sterrato", at = v(0.3607, -0.1905, -0.0286), face = v(0.0075, 0.8406, 0.5416), w = 0.12, h = 0.1806, roll = -0.64 },
		},
		mirrors = {
			I = { at = v(0.3553, 0.2769, -0.1138), face = v(-0.1279, -0.3228, 0.9378), w = 0.2003, h = 0.0491, push = 0.0001, o = "105702760096009900990099019902980497129526893981" },
			L = { at = v(-0.6494, 0.09, -0.1568), face = v(0.4563, 0.0419, 0.8889), w = 0.1872, h = 0.0997, push = 0.0009, o = "319010920694029700990099019504900884117918763974" },
			R = { at = v(1.3691, 0.0904, -0.1567), face = v(-0.4563, 0.0419, 0.8889), w = 0.1881, h = 0.0998, push = 0.0006, o = "096707880593029600990099049709941591198823812460" },
		},
	},
	lambrini_sto = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "sto", at = v(0.3602, -0.1999, -0.0168), face = v(0, 0.834, 0.552), w = 0.111, h = 0.177 },
		},
		mirrors = {
			I = { at = v(0.3559, 0.2782, -0.1103), face = v(-0.1279, -0.3282, 0.9359), w = 0.2003, h = 0.0492, push = 0.0002, o = "105403770096009900990099019902990497129526904181" },
			L = { at = v(-0.6515, 0.0914, -0.0466), face = v(0.456, 0.0391, 0.8891), w = 0.1881, h = 0.1009, push = 0.0001, o = "319011920694029700990099019504900884118017763875" },
			R = { at = v(1.3725, 0.0914, -0.0461), face = v(-0.4558, 0.0391, 0.8892), w = 0.1882, h = 0.1007, push = 0.0001, o = "086807880592029600990099039809941491198722832462" },
		},
	},
	lambrini_svj = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "svj", at = v(0.3744, -0.0867, -0.0979), face = v(0, 0.7811, 0.6244), w = 0.1463, h = 0.0957 },
		},
		mirrors = {
			I = { at = v(0.3652, 0.2696, -0.0631), face = v(-0.3385, -0.2136, 0.9164), w = 0.2102, h = 0.061, push = 0.0001, o = "317020801090049501990099009901980495118920792771" },
			L = { at = v(-0.6417, 0.1322, -0.2005), face = v(0.3431, -0.0306, 0.9388), w = 0.2316, h = 0.1118, push = 0.0016, o = "357915810685039000940098009904951289318348785875" },
			R = { at = v(1.3899, 0.1322, -0.1999), face = v(-0.343, -0.0307, 0.9388), w = 0.2316, h = 0.1115, push = 0.0009, o = "196417841392089604990199009803940986156720512341" },
		},
	},
	lambrini_svj63 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "svj63", at = v(0.3735, -0.1086, -0.1587), face = v(0, 0.4393, 0.8984), w = 0.1453, h = 0.0868 },
		},
		mirrors = {
			I = { at = v(0.365, 0.2502, -0.1114), face = v(-0.3382, -0.2061, 0.9182), w = 0.2062, h = 0.0565, push = 0.0002, o = "307120801090039600990099009900990495118820792871" },
			L = { at = v(-0.6405, 0.1142, -0.2516), face = v(0.3461, -0.0267, 0.9378), w = 0.2267, h = 0.1123, push = 0.0018, o = "367519800785048900940098009903961289288345785575" },
			R = { at = v(1.3885, 0.114, -0.2511), face = v(-0.3462, -0.0267, 0.9378), w = 0.2269, h = 0.1118, push = 0.0009, o = "226518781491099504990099009803950987157020532343" },
		},
	},
	lambrini_urusp = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "urus", at = v(0.3958, -0.0498, -0.1085), face = v(0.0001, 0.412, 0.9112), w = 0.2633, h = 0.1081 },
			{ kind = "climate", look = "urusLow", at = v(0.3928, -0.1746, 0.0147), face = v(0, 0.8194, 0.5732), w = 0.223, h = 0.114 },
		},
		mirrors = {
			I = { at = v(0.3872, 0.3299, -0.0366), face = v(-0.2804, -0.1835, 0.9422), w = 0.2278, h = 0.0506, push = 0, o = "247507910099009900990099009901980397069418832971" },
			L = { at = v(-0.5967, 0.1448, -0.1051), face = v(0.2706, 0.0719, 0.96), w = 0.1816, h = 0.1405, push = 0.0005, o = "639445962797189810990299009900950189058313782974" },
			R = { at = v(1.3843, 0.1444, -0.1049), face = v(-0.2705, 0.0717, 0.96), w = 0.1827, h = 0.1404, push = 0.0003, o = "053803550172008100890096009904991097169321842568" },
		},
	},
	lexis_lfa = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "lfa", at = v(0.3874, -0.0809, -0.3231), face = v(0, 0.2291, 0.9734), w = 0.177, h = 0.0785, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.3834, 0.3192, -0.0289), face = v(-0.2231, -0.097, 0.97), w = 0.211, h = 0.047, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-0.5529, 0.1759, -0.0637), face = v(0.4029, 0.0388, 0.9144), w = 0.1632, h = 0.1188, push = 0.0015, o = "689850993099169906990198009700960195109227894585" },
			R = { at = v(1.3277, 0.1758, -0.0637), face = v(-0.4025, 0.0396, 0.9146), w = 0.1643, h = 0.1184, push = 0.0015, o = "003300500070008300920198029903990497078910721455" },
		},
	},
	lexis_lfa_circuit = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "lfaCircuit", at = v(0.3874, -0.0809, -0.3231), face = v(0, 0.2291, 0.9734), w = 0.177, h = 0.0785, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.3834, 0.3192, -0.0289), face = v(-0.2231, -0.097, 0.97), w = 0.211, h = 0.047, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-0.5528, 0.1755, -0.0645), face = v(0.4029, 0.0389, 0.9144), w = 0.1632, h = 0.1187, push = 0.0015, o = "689850993099169906990198009700960195109227894585" },
			R = { at = v(1.3276, 0.1754, -0.0644), face = v(-0.4024, 0.0396, 0.9146), w = 0.1643, h = 0.1184, push = 0.0015, o = "003300500070008300920198029903990497078911721455" },
		},
	},
	lexis_lx570 = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "lx57Nav", at = v(0.385, 0.1085, -0.1902), face = v(0, 0.1191, 0.9929), w = 0.292, h = 0.1095, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(0.385, 0.51, -0.059), face = v(-0.3214, -0.0567, 0.9452), w = 0.251, h = 0.061, push = 0.002, o = "069303960297009900990099009900990099029703960693" },
			L = { at = v(-0.6328, 0.2281, -0.2958), face = v(0.2905, -0.0923, 0.9524), w = 0.2519, h = 0.1933, push = 0.0007, o = "189108950496029701980098009901990499079914983894" },
			R = { at = v(1.4104, 0.2281, -0.2958), face = v(-0.2905, -0.0923, 0.9524), w = 0.2519, h = 0.1933, push = 0.0007, o = "098205920496039802990299019900990096019302850662" },
		},
	},
	mclaran_12c = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "m12c", at = v(0.3127, -0.059, -0.1043), face = v(0, 0.6902, 0.7237), w = 0.0869, h = 0.146 },
		},
		mirrors = {
			I = { at = v(0.3122, 0.2985, 0.0803), face = v(-0.0002, -0.0758, 0.9971), w = 0.1981, h = 0.0539, push = 0.0002, o = "227812880398009900990099019903970694109017832872" },
			L = { at = v(-0.6363, 0.1529, -0.0772), face = v(0.4697, -0.0018, 0.8828), w = 0.1662, h = 0.1054, push = 0.0008, o = "709754983299199910990599019700950093018904831068" },
			R = { at = v(1.2633, 0.1526, -0.0771), face = v(-0.4677, -0.0027, 0.8839), w = 0.167, h = 0.1051, push = 0.0008, o = "023101460068008000880194029804990799119817943288" },
		},
	},
	nisun_350z = {
		has = "small",
		panels = {
			{ kind = "dial", look = "z33Dial", at = v(-0.3299, 0.0953, -0.2933), face = v(0.2502, 0.05, 0.9669), w = 0.055, h = 0.055, dial = "zTrip", push = 0.0036 },
			{ kind = "line", look = "z33Line", at = v(-0.4, -0.1268, -0.0934), face = v(0, 0.4213, 0.9069), w = 0.078, h = 0.016, push = 0.0016 },
		},
		mirrors = {
			I = { at = v(-0.387, 0.318, 0.0362), face = v(0.2871, -0.0431, 0.9569), w = 0.225, h = 0.053, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2788, 0.1292, 0.0017), face = v(0.3084, 0.0646, 0.949), w = 0.1559, h = 0.0878, push = 0.0012, o = "579645993299199907980097009600950093009002690449" },
			R = { at = v(0.4802, 0.1311, 0.0117), face = v(-0.4126, 0.1051, 0.9048), w = 0.1643, h = 0.0842, push = 0.0014, o = "004000500065007800890198039904990599069910991598" },
		},
	},
	nisun_gtr = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "gtr", at = v(-0.3833, 0.0584, -0.1674), face = v(0.0502, 0.4265, 0.9031), w = 0.1565, h = 0.092, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.37, 0.337, -0.0552), face = v(0.2863, -0.0859, 0.9543), w = 0.227, h = 0.052, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2883, 0.1288, -0.059), face = v(0.4925, 0.0538, 0.8687), w = 0.1542, h = 0.1209, push = 0.0002, o = "518740942497099901990099009901980496109418903485" },
			R = { at = v(0.5486, 0.1286, -0.0588), face = v(-0.4922, 0.0537, 0.8688), w = 0.1547, h = 0.1206, push = 0.0002, o = "114905600275008900980099009901980294058909801465" },
		},
	},
	nisun_r34 = {
		has = "screen",
		why = "its screen is R34Mfd (stays as it is)",
		panels = {
			{ kind = "climate", look = "r34Lcd", at = v(-0.3257, -0.0196, -0.0715), face = v(0, 0.4512, 0.8924), w = 0.114, h = 0.0136, push = 0.0036 },
			{ kind = "line", look = "r34Line", at = v(-0.3919, -0.0813, -0.0437), face = v(0, 0.4512, 0.8924), w = 0.0408, h = 0.0144, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.3267, 0.3747, 0.0365), face = v(0.3386, -0.0282, 0.9405), w = 0.225, h = 0.051, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2127, 0.1656, -0.0336), face = v(0.5126, -0.0016, 0.8586), w = 0.1677, h = 0.1066, push = 0.0011, o = "337123831294059701990099009900980496119122813370" },
			R = { at = v(0.5603, 0.1656, -0.033), face = v(-0.5123, -0.0013, 0.8588), w = 0.165, h = 0.1065, push = 0.0067, o = "316622760687019400980099009901990395068817772866" },
		},
	},
	pleiad_gc8 = {
		has = "clock",
		why = "the real one has no display and no dash clock in this model",
		panels = {
			{ kind = "seg", look = "gc8Clock", at = v(-0.0843, 0.0554, -0.3011), face = v(0, 0.306, 0.952), w = 0.028, h = 0.0086, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.3533, 0.387, 0.1079), face = v(0.287, -0.0478, 0.9567), w = 0.229, h = 0.055, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2276, 0.14, -0.1864), face = v(0.2464, -0.0002, 0.9692), w = 0.1671, h = 0.0931, push = 0.0001, o = "258911950798039901990099009900970096039412903286" },
			R = { at = v(0.5202, 0.1402, -0.1866), face = v(-0.2464, -0.0002, 0.9692), w = 0.1671, h = 0.0933, push = 0.0001, o = "117105870193009600990099019902990499069609881368" },
		},
	},
	pleiad_gdb = {
		has = "clock",
		panels = {
			{ kind = "seg", look = "gdbClock", at = v(-0.35, 0.0464, -0.4366), face = v(0, 0.158, 0.9874), w = 0.08, h = 0.0165, push = 0.0036 },
			{ kind = "line", look = "gdbLine", at = v(-0.35, -0.1356, -0.1721), face = v(0, 0.3182, 0.948), w = 0.089, h = 0.031, push = 0.0016 },
		},
		mirrors = {
			I = { at = v(-0.35, 0.376, -0.0111), face = v(0.287, -0.0478, 0.9567), w = 0.241, h = 0.051, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2384, 0.1244, -0.2053), face = v(0.2934, 0.0642, 0.9538), w = 0.1671, h = 0.0928, push = 0.0003, o = "136808940498029901990099009900980097079525924688" },
			R = { at = v(0.539, 0.1244, -0.2052), face = v(-0.2935, 0.0637, 0.9538), w = 0.1674, h = 0.0927, push = 0.0003, o = "298605910194009600980099009901990299049207741154" },
		},
	},
	pleiad_zc6 = {
		has = "both",
		panels = {
			{ kind = "screen", look = "zc6", at = v(-0.3431, -0.0019, -0.1134), face = v(0, 0.3644, 0.9312), w = 0.1396, h = 0.0716, push = 0.0036 },
			{ kind = "climate", look = "zc6Red", at = v(-0.343, -0.1227, -0.1226), face = v(0, 0.1392, 0.9903), w = 0.032, h = 0.012, push = 0.0036 },
			{ kind = "seg", look = "zc6Red", at = v(-0.39, -0.0834, -0.1165), face = v(0, 0.1392, 0.9903), w = 0.046, h = 0.014, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.343, 0.3315, 0.072), face = v(0.0847, -0.0199, 0.9962), w = 0.2405, h = 0.0568, push = 0.002, o = "029701980099009901980198029703961188217829703366" },
			L = { at = v(-1.2421, 0.1391, -0.0338), face = v(0.4913, 0.0091, 0.8709), w = 0.1575, h = 0.1197, push = 0.0003, o = "558043862591039500980099019903990596129233875083" },
			R = { at = v(0.5565, 0.1387, -0.0336), face = v(-0.4912, 0.0091, 0.871), w = 0.1577, h = 0.1194, push = 0.0001, o = "184512570875039601990099009800960393078712651648" },
		},
	},
	porsha_gt3 = {
		has = "both",
		hide = "ScreenLit",
		panels = {
			{ kind = "screen", look = "gt3", at = v(0.3359, -0.0535, -0.1175), face = v(0.0011, 0.3095, 0.9509), w = 0.1533, h = 0.0925, push = 0.0055 },
			{ kind = "needle", look = "gt3Clock", at = v(0.337, 0.0874, -0.3511), face = v(-0.0007, 0.3926, 0.9197), w = 0.0583, h = 0.0583 },
		},
		mirrors = {
			I = { at = v(0.3301, 0.3456, 0.0514), face = v(-0.2916, -0.1788, 0.9397), w = 0.2057, h = 0.0521, push = 0.0001, o = "277707950099009900990099019902980396069316812969" },
			L = { at = v(-0.5679, 0.1311, 0.0063), face = v(0.3544, 0.0436, 0.9341), w = 0.15, h = 0.1071, push = 0.0003, o = "618751913795239812990499009900980196079320883780" },
			R = { at = v(1.242, 0.1309, 0.0065), face = v(-0.3544, 0.0432, 0.9341), w = 0.1506, h = 0.107, push = 0.0003, o = "113808480462017600860094009901990398059211781861" },
		},
	},
	ronin_cp9a = {
		has = "clock",
		panels = {
			{ kind = "climate", look = "cp9aClimate", at = v(-0.3799, -0.095, -0.158), face = v(0.1086, 0.1539, 0.9821), w = 0.066, h = 0.038, push = 0.0036 },
			{ kind = "seg", look = "cp9aClock", at = v(-0.379, -0.0389, -0.1692), face = v(0.1057, 0.2355, 0.9661), w = 0.039, h = 0.014, push = 0.0036 },
			{ kind = "line", look = "cp9aRadio", at = v(-0.3471, -0.1868, -0.1676), face = v(0.1095, 0.1518, 0.9823), w = 0.0914, h = 0.014, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.3642, 0.3784, 0.046), face = v(0.2869, -0.0574, 0.9562), w = 0.235, h = 0.051, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.1726, 0.1375, -0.2068), face = v(0.2912, 0.0223, 0.9564), w = 0.1696, h = 0.1025, push = 0.01, o = "398724911195069703990199009900990099069832975995" },
			R = { at = v(0.4927, 0.1377, -0.207), face = v(-0.2912, 0.0223, 0.9564), w = 0.1694, h = 0.1028, push = 0.01, o = "125908740588029301960098009900990099019302670440" },
		},
	},
	ronin_cp9a_champ = {
		has = "clock",
		panels = {
			{ kind = "climate", look = "cp9aTClimate", at = v(-0.3867, -0.095, -0.158), face = v(0.1086, 0.1539, 0.9821), w = 0.066, h = 0.038, push = 0.0036 },
			{ kind = "seg", look = "cp9aTClock", at = v(-0.3858, -0.0389, -0.1692), face = v(0.1057, 0.2355, 0.9661), w = 0.039, h = 0.014, push = 0.0036 },
			{ kind = "line", look = "cp9aTRadio", at = v(-0.3534, -0.1869, -0.1682), face = v(0.1095, 0.1518, 0.9823), w = 0.0914, h = 0.014, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.3708, 0.3784, 0.046), face = v(0.2869, -0.0574, 0.9562), w = 0.235, h = 0.051, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.203, 0.1394, -0.1948), face = v(0.3089, 0.2105, 0.9275), w = 0.1835, h = 0.1116, push = 0.01, o = "417927871593089704990199009900990099009802951089" },
			R = { at = v(0.5127, 0.139, -0.1972), face = v(-0.299, 0.1855, 0.936), w = 0.185, h = 0.1113, push = 0.01, o = "195812710683029000940097009900990099019904961189" },
		},
	},
	ronin_ct9a = {
		has = "clock",
		panels = {
			{ kind = "seg", look = "ct9aClock", at = v(-0.385, 0.0012, -0.2239), face = v(0, 0.6428, 0.766), w = 0.046, h = 0.0155, push = 0.0036 },
			{ kind = "line", look = "ct9aRadio", at = v(-0.3876, -0.0876, -0.1603), face = v(0, 0.4384, 0.8988), w = 0.104, h = 0.012, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.385, 0.3805, 0.0849), face = v(0.2693, -0.0481, 0.9618), w = 0.224, h = 0.051, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2888, 0.1043, -0.1986), face = v(0.2621, 0.2243, 0.9386), w = 0.1842, h = 0.1033, push = 0.0022, o = "159110970699039901990098009700960096039516933990" },
			R = { at = v(0.5195, 0.1045, -0.1984), face = v(-0.2622, 0.2232, 0.9388), w = 0.1842, h = 0.1031, push = 0.0022, o = "088402880093009600970099019902990399049605840861" },
		},
	},
	ronin_cz4a = {
		has = "screen",
		panels = {
			{ kind = "screen", look = "cz4a", at = v(-0.3605, 0.0066, -0.1937), face = v(0, 0.5751, 0.8181), w = 0.146, h = 0.084, push = 0.0036 },
			{ kind = "climate", look = "cz4aMid", at = v(0.0015, 0.0323, -0.3274), face = v(0, 0.2545, 0.9671), w = 0.05, h = 0.013, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.346, 0.3793, 0.0133), face = v(0.2087, -0.0774, 0.9749), w = 0.235, h = 0.059, push = 0.002, o = "079204950297009900990099009900990099029704950792" },
			L = { at = v(-1.276, 0.1379, -0.2636), face = v(0.2914, 0.0135, 0.9565), w = 0.1767, h = 0.1309, push = 0.0002, o = "619440981799079903990199009900980096109130875083" },
			R = { at = v(0.5764, 0.1376, -0.2635), face = v(-0.2914, 0.0135, 0.9565), w = 0.1779, h = 0.1303, push = 0.0002, o = "044101610082009200950098009901990398088813681648" },
		},
	},
	toyoka_ae86 = {
		has = "clock",
		panels = {
			{ kind = "seg", look = "ae86Clock", at = v(-0.4026, 0.0708, -0.3002), face = v(0, 0.4299, 0.9029), w = 0.0464, h = 0.0111, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.3249, 0.3514, 0.1365), face = v(0.2651, -0.2047, 0.9422), w = 0.2207, h = 0.0565, push = 0.002, o = "547930910995049602980199009900990098019204691438" },
			L = { at = v(-1.1778, 0.1173, -0.1603), face = v(0.1122, 0.0303, 0.9932), w = 0.1852, h = 0.1054, push = 0.0002, o = "099606980499039901990097009600940192279155906989" },
			R = { at = v(0.5202, 0.1172, -0.1604), face = v(-0.1123, 0.0307, 0.9932), w = 0.1851, h = 0.106, push = 0.0002, o = "049101930096009701980299049906990799087109431029" },
		},
	},
	toyoka_chaser = {
		has = "both",
		panels = {
			{ kind = "screen", look = "chaser", at = v(-0.383, -0.0545, -0.1772), face = v(0, 0.2689, 0.9632), w = 0.126, h = 0.074, push = 0.0036 },
			{ kind = "climate", look = "chaserLcd", at = v(-0.388, -0.1337, -0.1551), face = v(0, 0.2689, 0.9632), w = 0.064, h = 0.016, push = 0.0036 },
			{ kind = "seg", look = "chaserClock", at = v(-0.287, 0.0662, -0.1936), face = v(0, 0.1564, 0.9877), w = 0.04, h = 0.0125, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.379, 0.39, 0.2242), face = v(0.2692, -0.0577, 0.9614), w = 0.224, h = 0.051, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2402, 0.1872, -0.0351), face = v(0.3864, 0, 0.9223), w = 0.1758, h = 0.0991, push = 0.0075, o = "158408890393019600970098009900990096009009854581" },
			R = { at = v(0.4802, 0.1859, -0.0346), face = v(-0.386, -0.0041, 0.9225), w = 0.1717, h = 0.1012, push = 0.0075, o = "138709920595029701980099009900990199079812901653" },
		},
	},
	toyoka_supra_mk4 = {
		has = "clock",
		panels = {
			{ kind = "seg", look = "supraClock", at = v(-0.2575, -0.0112, -0.2157), face = v(0.301, 0.1405, 0.9432), w = 0.0268, h = 0.0076, push = 0.0036 },
			{ kind = "line", look = "supraLine", at = v(-0.3468, -0.1979, -0.151), face = v(0.3654, 0.1652, 0.9161), w = 0.091, h = 0.012, push = 0.0036 },
		},
		mirrors = {
			I = { at = v(-0.3493, 0.2969, 0.0506), face = v(0.0499, -0.0299, 0.9983), w = 0.221, h = 0.0563, push = 0.002, o = "079204950297019800990099009900990198029704950792" },
			L = { at = v(-1.2156, 0.1456, -0.11), face = v(0.5495, -0.0018, 0.8355), w = 0.159, h = 0.0853, push = 0.0002, o = "178204930097009900990099029906991199189828964492" },
			R = { at = v(0.5306, 0.1454, -0.1099), face = v(-0.5495, -0.0018, 0.8355), w = 0.1592, h = 0.0852, push = 0.0002, o = "158506950299009900990099009700930088018103710754" },
		},
	},
} :: { [string]: any }

return Data
