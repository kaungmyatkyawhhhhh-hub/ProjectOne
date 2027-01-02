--!nocheck
--[[ UvSplit35c (Studio, Edit). NOT RUN IN STUDIO YET. UvSplit35b for the last cars, one thing new: `box`: same check / run / undo, but a car has its own rows and ONE part can be cut into
several pieces (first row that fits a face takes it; what no row wants stays in the part).
	local S = loadstring(source)()
	S.check(model)   counts only: must be near `faces` (offline copy: door R, door L, body, in no fixed order)
	S.run(model)     cuts and uploads; S.run(model, "SteeringWheel_t17") for one part
	S.undo(model)
model = the car's model; do <id>@doors too. CabinMat35: M.split = this.
A row: uv = box in the picture from its upper left corner (0 to 1), box = only faces whose own middle lies in it (studs: low right, up, back, then high right, up, back; 0 = middle of the car), above = only loose pieces whose middle is higher than this (studs, 0 = middle of the car),
pieces = loose pieces by their middle (studs: right, up, back; 0 = middle of the car), pic = only parts wearing this picture (OFFLINE id, can be stale: check it first). ]]
local AS = game:GetService("AssetService")
local GROUP = 33151111
local ROWS = {
	bnw_m5_e60 = {
		Body_Leather2 = {
			{ box = { -2.3, 1.02, -2.2, 2.3, 2.2, 6 }, faces = { 0, 0, 0, 1856 }, variant = "CL_LuxLining", colour = { 50, 50, 53 } }, -- roof lining, upper pillars
		},
		Body_Alu = {
			{ box = { -2.2, -1.35, -2.8, 2.2, 1.75, 3.8 }, faces = { 154, 320, 154, 318, 3577 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- strips on dash, console and doors
			{ box = { -2.35, -1.35, -2.8, 2.35, 0.9, 3.8 }, faces = { 166, 136, 166, 137, 0 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- strips on the doors
		},
	},
	bnw_m3_e92 = {
		Body_Cabin = {
			{ pieces = { { -1.1, 0.1, 0.17 }, { 1.11, 0.09, -0.1 } }, faces = { 0, 0, 424 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
			{ uv = { 0.406, 0.003, 0.464, 0.07 }, box = { -1.95, -1.4, -2.4, 1.95, -0.72, 2 }, faces = { 0, 0, 5 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- floor carpet
			{ uv = { 0.868, -0.001, 0.934, 0.062 }, box = { -1.95, -1.4, -2.4, 1.95, -0.72, 2 }, faces = { 0, 0, 3 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- floor carpet
			{ uv = { 0.406, 0.003, 0.464, 0.07 }, faces = { 13, 13, 29 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- doors, rear seat, arm rest
			{ uv = { 0.868, -0.001, 0.934, 0.062 }, faces = { 209, 209, 1110 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- dash, door tops, pillars
			{ uv = { 0.742, 0.002, 0.794, 0.063 }, faces = { 10, 10, 277 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- console, column
			{ uv = { 0.69, 0.013, 0.719, 0.054 }, faces = { 0, 0, 15 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- column cover
		},
		Body_Cage = {
			{ uv = { 0.868, 0.499, 0.931, 0.525 }, box = { -2, 1.05, -1.2, 2, 2.2, 4 }, faces = { 330 }, variant = "CL_LuxLining", colour = { 50, 50, 53 } }, -- roof lining
			{ pieces = { { -1.07, 0.51, 0.75 }, { 1.07, 0.5, 0.49 } }, faces = { 334 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
		},
		SteeringWheel_t20 = {
			{ uv = { 0.406, 0.5, 0.464, 0.554 }, faces = { 116 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- rim
			{ uv = { 0.868, 0.499, 0.931, 0.525 }, faces = { 98 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- hub
			{ uv = { 0.742, 0.5, 0.794, 0.533 }, faces = { 48 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- spokes
		},
		["SteeringWheel_t20.001"] = {
			{ uv = { 0.406, 0.5, 0.464, 0.554 }, faces = { 286 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- rim
			{ uv = { 0.868, 0.499, 0.931, 0.525 }, faces = { 98 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- hub
			{ uv = { 0.742, 0.5, 0.794, 0.533 }, faces = { 44 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- spokes
		},
		["SteeringWheel_t20.002"] = {
			{ uv = { 0.406, 0.5, 0.464, 0.554 }, faces = { 106 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- rim
			{ uv = { 0.868, 0.499, 0.931, 0.525 }, faces = { 76 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- hub
			{ uv = { 0.742, 0.5, 0.794, 0.533 }, faces = { 44 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- spokes
		},
	},
	lambrini_lp560 = {
		Body_Cabin = {
			{ uv = { 0.251, 0.001, 0.311, 0.028 }, faces = { 2107 }, variant = "CL_CabinHard", colour = { 36, 36, 38 } }, -- dial housing
		},
		Body_Trim_p1 = {
			{ uv = { 0.002, 0.018, 0.111, 0.109 }, box = { -2.1, -1.4, -3.7, 2.1, -0.35, 1.5 }, faces = { 0, 0, 72 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.065, 0.124, 0.113, 0.212 }, box = { -2.2, -1.35, -3.9, 2.2, 1.72, 1.55 }, faces = { 187, 236, 2179 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.027, 0.266, 0.119, 0.461 }, box = { -2.1, -1.3, -3.3, 2.1, 0.75, 1.5 }, faces = { 159, 207, 1866 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, switch blocks, trays
			{ uv = { 0.526, 0.543, 0.597, 0.631 }, box = { -2.3, -1.2, -3.3, 2.3, 1.2, 1.2 }, faces = { 0, 0, 57 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- console plate, door handle plates: aluminium
			{ uv = { 0.639, 0.561, 0.739, 0.598 }, box = { -2.1, -1.2, -3.6, 2.1, 1.2, 1.2 }, faces = { 0, 48, 679 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- vent rings, switch row
		},
		Body_Trim_p2 = {
			{ uv = { 0.002, 0.018, 0.111, 0.109 }, box = { -2.1, -1.4, -3.7, 2.1, -0.35, 1.5 }, faces = { 6, 6, 20 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.065, 0.124, 0.113, 0.212 }, box = { -2.2, -1.35, -3.9, 2.2, 1.72, 1.55 }, faces = { 708, 704, 3531 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.027, 0.266, 0.119, 0.461 }, box = { -2.1, -1.3, -3.3, 2.1, 0.75, 1.5 }, faces = { 31, 25, 538 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, switch blocks, trays
			{ uv = { 0.526, 0.543, 0.597, 0.631 }, box = { -2.3, -1.2, -3.3, 2.3, 1.2, 1.2 }, faces = { 267, 274, 241 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- console plate, door handle plates: aluminium
			{ uv = { 0.639, 0.561, 0.739, 0.598 }, box = { -2.1, -1.2, -3.6, 2.1, 1.2, 1.2 }, faces = { 0, 0, 353 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- vent rings, switch row
		},
		Body_Trim_p3 = {
			{ uv = { 0.065, 0.124, 0.113, 0.212 }, box = { -2.2, -1.35, -3.9, 2.2, 1.72, 1.55 }, faces = { 3, 428 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.027, 0.266, 0.119, 0.461 }, box = { -2.1, -1.3, -3.3, 2.1, 0.75, 1.5 }, faces = { 1, 73 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, switch blocks, trays
		},
		Body_Trim_p4 = {
			{ uv = { 0.065, 0.124, 0.113, 0.212 }, box = { -2.2, -1.35, -3.9, 2.2, 1.72, 1.55 }, faces = { 1, 432 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.027, 0.266, 0.119, 0.461 }, box = { -2.1, -1.3, -3.3, 2.1, 0.75, 1.5 }, faces = { 1, 109 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, switch blocks, trays
		},
		SteeringWheel_t16 = {
			{ uv = { 0.065, 0.124, 0.113, 0.212 }, pic = "138775669099926", faces = { 1020 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- rim
			{ uv = { 0.027, 0.266, 0.119, 0.461 }, pic = "138775669099926", faces = { 1126 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- hub, stalks
			{ uv = { 0.526, 0.543, 0.597, 0.631 }, pic = "138775669099926", faces = { 304 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- lower spoke
		},
	},
	bentz_sls = {
		Body_Cabin = {
			{ uv = { 0.137, 0.057, 0.232, 0.21 }, faces = { 3641 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat middles, lower dash, wheel rim
			{ uv = { 0.032, 0.063, 0.095, 0.176 }, box = { -2.3, -1.4, -1.35, 2.3, 1, 5 }, faces = { 465 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet, also on the wall behind the seats
			{ uv = { 0.155, 0.333, 0.207, 0.421 }, faces = { 1916 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash top, seats, arm rest, door tops
			{ uv = { 0.015, 0.3, 0.111, 0.466 }, box = { -2.5, -0.7, -1.3, -1.95, 0.75, 1.9 }, faces = { 994 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- door cards
			{ uv = { 0.015, 0.3, 0.111, 0.466 }, box = { 1.95, -0.7, -1.3, 2.5, 0.75, 1.9 }, faces = { 738 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- door cards
			{ uv = { 0.015, 0.3, 0.111, 0.466 }, box = { -2.3, -1.3, -1.4, 2.3, 1.9, 3 }, faces = { 5125 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- dial housing, vent blades, switches, hub
		},
		Body_Trim = {
			{ uv = { 0.651, 0.798, 0.734, 0.943 }, box = { -2.3, -1.4, -1.75, 2.3, 1.9, 3.2 }, faces = { 1328 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- knob rings, shift paddles: aluminium
		},
		SteeringWheel_t19 = {
			{ uv = { 0.651, 0.798, 0.734, 0.943 }, pic = "108010521767035", faces = { 0, 147 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- paddles
			{ uv = { 0.566, -0.004, 0.76, 0.186 }, faces = { 20, 20, 0 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- maker's star on the hub: covered
		},
		Body_CabinTrim = {
			{ uv = { 0.566, -0.004, 0.76, 0.186 }, faces = { 20 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- maker's star on the hub: covered
			{ uv = { 0.326, 0.299, 0.549, 0.403 }, faces = { 4 }, variant = "CL_CabinPiano", colour = { 16, 16, 18 } }, -- maker's letters on the screen: screen off
			{ uv = { 0.746, 0.096, 0.871, 0.222 }, faces = { 14 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- maker's letters on a button: covered
		},
	},
	bugotti_chiron_pursport = {
		Body_Bugatti_ChironRMS_2020In = {
			{ uv = { 0.744, 0.698, 0.887, 0.735 }, box = { -2.3, 1.12, -2.6, 2.3, 2, 1.5 }, faces = { 1829 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars
			{ uv = { 0.744, 0.698, 0.887, 0.735 }, box = { -2, -1.45, -3.9, 2, -0.93, -0.6 }, faces = { 606 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.744, 0.698, 0.887, 0.735 }, box = { -2.5, -1.4, -4.2, 2.5, 2, 1.5 }, faces = { 10286 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.282, 0.69, 0.312, 0.717 }, faces = { 521 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- door pulls
		},
		SteeringWheel_t16 = {
			{ uv = { 0.405, 0.002, 0.436, 0.033 }, pic = "116286707797888", faces = { 4079, 873 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- spokes, hub
			{ uv = { 0.974, 0.005, 0.993, 0.024 }, pic = "116286707797888", faces = { 0, 1143 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- grips
		},
	},
	bugotti_chiron_supersport = {
		Body_CUERO = {
			{ box = { -2.5, 1.12, -2.9, 2.5, 2, 1.5 }, faces = { 1985 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars
		},
		Body_csBugatti_ChironSuperSpo = {
			{ uv = { 0.744, 0.698, 0.887, 0.735 }, box = { -2.1, -1.45, -4.1, 2.1, -0.45, -0.4 }, pic = "93651681637861", faces = { 1175 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.744, 0.698, 0.887, 0.735 }, box = { -2.3, -0.45, -4, 2.3, 1.6, 0.9 }, pic = "93651681637861", faces = { 4179 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- dial hood edge, trays, pulls
			{ uv = { 0.003, 0.843, 0.024, 0.863 }, pic = "93651681637861", faces = { 3951 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- door handles, vents, belt openings: aluminium
			{ uv = { 0.033, 0.912, 0.096, 0.956 }, box = { -0.3, -0.7, -3.9, 0.3, 1, -0.6 }, pic = "110343603549172", faces = { 355 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- the spine: aluminium
		},
		SteeringWheel_t16 = {
			{ uv = { 0.405, 0.002, 0.436, 0.033 }, pic = "89994973055215", faces = { 873, 4079 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- spokes, hub
			{ uv = { 0.974, 0.005, 0.993, 0.024 }, pic = "89994973055215", faces = { 1143, 0 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- grips
		},
	},
	bnw_m5_f90 = {
		Body_Cabin_p1 = {
			{ uv = { 0.565, 0.006, 0.597, 0.033 }, faces = { 0, 1725 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
			{ uv = { 0.364, 0.002, 0.396, 0.037 }, faces = { 0, 1107 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat bolsters, wheel rim
			{ uv = { 0.204, 0.007, 0.233, 0.036 }, faces = { 215, 1830 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, door tops, wheel hub
			{ uv = { 0.403, 0.007, 0.435, 0.03 }, faces = { 0, 1270 }, variant = "CL_CabinPiano", colour = { 16, 16, 18 } }, -- black gloss switch panels
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -1.6, -3.4, 2.3, -0.62, 5.8 }, faces = { 0, 230 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -0.62, -3.4, 2.3, 1.5, 3.6 }, faces = { 0, 667 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower dash, console sides
			{ uv = { 0.085, 0.006, 0.117, 0.035 }, box = { -2.3, -1.3, -3, 2.3, 1.5, 3.5 }, faces = { 0, 571 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- sills, small covers
		},
		Body_Cabin_p2 = {
			{ uv = { 0.565, 0.006, 0.597, 0.033 }, faces = { 0, 950 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
			{ uv = { 0.364, 0.002, 0.396, 0.037 }, faces = { 0, 897 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat bolsters, wheel rim
			{ uv = { 0.204, 0.007, 0.233, 0.036 }, faces = { 215, 2268 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, door tops, wheel hub
			{ uv = { 0.403, 0.007, 0.435, 0.03 }, faces = { 0, 1796 }, variant = "CL_CabinPiano", colour = { 16, 16, 18 } }, -- black gloss switch panels
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -1.6, -3.4, 2.3, -0.62, 5.8 }, faces = { 0, 475 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -0.62, -3.4, 2.3, 1.5, 3.6 }, faces = { 0, 979 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower dash, console sides
			{ uv = { 0.085, 0.006, 0.117, 0.035 }, box = { -2.3, -1.3, -3, 2.3, 1.5, 3.5 }, faces = { 0, 103 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- sills, small covers
		},
		Body_Cabin_p3 = {
			{ uv = { 0.565, 0.006, 0.597, 0.033 }, faces = { 0, 0, 3097 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
			{ uv = { 0.364, 0.002, 0.396, 0.037 }, faces = { 0, 0, 2738 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat bolsters, wheel rim
			{ uv = { 0.204, 0.007, 0.233, 0.036 }, faces = { 1, 89, 523 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, door tops, wheel hub
			{ uv = { 0.403, 0.007, 0.435, 0.03 }, faces = { 0, 0, 368 }, variant = "CL_CabinPiano", colour = { 16, 16, 18 } }, -- black gloss switch panels
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -1.6, -3.4, 2.3, -0.62, 5.8 }, faces = { 0, 0, 243 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -0.62, -3.4, 2.3, 1.5, 3.6 }, faces = { 0, 0, 139 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower dash, console sides
			{ uv = { 0.085, 0.006, 0.117, 0.035 }, box = { -2.3, -1.3, -3, 2.3, 1.5, 3.5 }, faces = { 0, 0, 146 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- sills, small covers
		},
		Body_Cabin_p4 = {
			{ uv = { 0.565, 0.006, 0.597, 0.033 }, faces = { 0, 0, 3858 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
			{ uv = { 0.364, 0.002, 0.396, 0.037 }, faces = { 0, 0, 2548 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat bolsters, wheel rim
			{ uv = { 0.204, 0.007, 0.233, 0.036 }, faces = { 1, 89, 522 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, door tops, wheel hub
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -1.6, -3.4, 2.3, -0.62, 5.8 }, faces = { 0, 0, 219 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -0.62, -3.4, 2.3, 1.5, 3.6 }, faces = { 0, 0, 98 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower dash, console sides
			{ uv = { 0.085, 0.006, 0.117, 0.035 }, box = { -2.3, -1.3, -3, 2.3, 1.5, 3.5 }, faces = { 0, 0, 122 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- sills, small covers
		},
		Body_CabinCarbon = {
			{ uv = { 0.565, 0.006, 0.597, 0.033 }, faces = { 8282 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- seats
			{ uv = { 0.364, 0.002, 0.396, 0.037 }, faces = { 6627 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat bolsters, wheel rim
			{ uv = { 0.204, 0.007, 0.233, 0.036 }, faces = { 5018 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, door tops, wheel hub
			{ uv = { 0.403, 0.007, 0.435, 0.03 }, faces = { 3468 }, variant = "CL_CabinPiano", colour = { 16, 16, 18 } }, -- black gloss switch panels
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -1.6, -3.4, 2.3, -0.62, 5.8 }, faces = { 141 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.126, 0.004, 0.157, 0.035 }, box = { -2.3, -0.62, -3.4, 2.3, 1.5, 3.6 }, faces = { 1520 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower dash, console sides
			{ uv = { 0.085, 0.006, 0.117, 0.035 }, box = { -2.3, -1.3, -3, 2.3, 1.5, 3.5 }, faces = { 874 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- sills, small covers
			{ uv = { 0.002, 0.008, 0.036, 0.038 }, box = { 0.6, 0.25, -1.75, 1.15, 0.5, -1.4 }, faces = { 45 }, variant = "CL_LuxTwill", colour = { 58, 58, 61 } }, -- two red letters on the dash: covered
			{ uv = { 0.862, 0.008, 0.937, 0.042 }, box = { -1.36, 0.78, 1, -1.03, 0.88, 1.08 }, faces = { 36 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- letters on that plate: covered
		},
		SteeringWheel_t24 = {
			{ uv = { 0.364, 0.002, 0.396, 0.037 }, pic = "114687044128512", faces = { 2272 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars, seat bolsters, wheel rim
			{ uv = { 0.204, 0.007, 0.233, 0.036 }, pic = "114687044128512", faces = { 691 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, door tops, wheel hub
			{ uv = { 0.403, 0.007, 0.435, 0.03 }, pic = "114687044128512", faces = { 56 }, variant = "CL_CabinPiano", colour = { 16, 16, 18 } }, -- black gloss switch panels
		},
		Body_CabinTrim_p2 = {
			{ uv = { 0.009, 0.005, 0.031, 0.037 }, box = { -2.3, -1.2, -2.6, 2.3, 1.2, 1 }, faces = { 0, 0, 0, 0, 3057 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- column cover, console, vents
		},
		["SteeringWheel_t24.001"] = {
			{ uv = { 0.009, 0.005, 0.031, 0.037 }, pic = "89021201220511", faces = { 3420 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- column cover, spokes
		},
		Body_Trim2_p1 = {
			{ uv = { 0.71, 0.15, 0.837, 0.286 }, box = { -2.32, -1.3, -2.5, 2.32, 0.8, 3.6 }, faces = { 1317, 854, 454 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower door cards
		},
		Body_Trim2_p2 = {
			{ uv = { 0.71, 0.15, 0.837, 0.286 }, box = { -2.32, -1.3, -2.5, 2.32, 0.8, 3.6 }, faces = { 75, 956, 362, 810, 766 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- lower door cards
		},
		Body_Trim_p3 = {
			{ box = { -1.36, 0.78, 1, -1.03, 0.88, 1.08 }, faces = { 0, 0, 272 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- name plate in the seat back: covered
		},
	},
	bugotti_veyron_sport = {
		Body_Bugatti_VeyronSuperSport = {
			{ uv = { 0.24, 0.003, 0.278, 0.041 }, box = { -2.5, 1.15, -2.9, 2.5, 2, 1.7 }, faces = { 0, 0, 0, 0, 8, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 587, 0, 0, 0, 0 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars
			{ uv = { 0.24, 0.003, 0.278, 0.041 }, box = { -2.7, -1.4, -3.9, 2.7, 1.15, 1.7 }, faces = { 0, 0, 0, 297, 1263, 0, 0, 0, 0, 1356, 0, 0, 0, 294, 952, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9273, 0, 0, 887, 0 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.17, 0.005, 0.195, 0.035 }, box = { -2.3, -1.5, -4.2, 2.3, 0.6, 1.1 }, faces = { 0, 0, 0, 0, 21, 0, 0, 0, 0, 14, 0, 0, 0, 0, 5, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 533, 0, 0, 5, 0 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.485, 0.003, 0.519, 0.037 }, box = { -2.7, -1.5, -4.2, 2.7, 2, 1.7 }, faces = { 0, 0, 0, 103, 458, 0, 0, 0, 0, 571, 0, 0, 0, 145, 550, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2492, 0, 0, 4, 0 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- vents, handles, switch plates: dark satin metal
			{ uv = { 0.084, 0.003, 0.117, 0.037 }, box = { -2.3, -1.1, -3.5, 2.3, 1.6, 1.2 }, faces = { 0, 0, 0, 0, 4, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 755, 0, 0, 5, 0 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- console frame: dark satin metal
		},
		SteeringWheel_t15 = {
			{ uv = { 0.932, 0.006, 0.967, 0.025 }, pic = "90147790194404", faces = { 3098 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- spokes, hub
		},
		Body_Binnacle_smooth_metal_cp = {
			{ uv = { 0.932, 0.006, 0.967, 0.025 }, pic = "90147790194404", faces = { 695 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- dial rings
		},
	},
	bugotti_veyron_top = {
		Body_Bugatti_VeyronGrandSport = {
			{ uv = { 0.24, 0.003, 0.278, 0.041 }, box = { -2.5, 1.15, -2.9, 2.5, 2, 1.7 }, faces = { 3, 0, 0, 8, 0, 0, 0, 0, 3, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1482, 0, 0, 0, 0, 0 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof, pillars
			{ uv = { 0.24, 0.003, 0.278, 0.041 }, box = { -2.7, -1.4, -3.9, 2.7, 1.15, 1.7 }, faces = { 939, 0, 0, 877, 485, 184, 239, 0, 1011, 185, 892, 0, 0, 261, 735, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6930, 0, 0, 633, 0, 0 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.17, 0.005, 0.195, 0.035 }, box = { -2.3, -1.5, -4.2, 2.3, 0.6, 1.1 }, faces = { 19, 0, 0, 2, 5, 0, 0, 0, 18, 0, 0, 0, 0, 0, 5, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 509, 0, 0, 5, 0, 0 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.446, 0.012, 0.475, 0.031 }, box = { -2.7, -1.5, -4.2, 2.7, 2, 1.7 }, faces = { 207, 0, 0, 189, 83, 0, 35, 0, 201, 0, 149, 0, 0, 35, 114, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1237, 0, 0, 186, 0, 0 }, variant = "CL_LuxNappa", colour = { 214, 92, 18 } }, -- orange leather
			{ uv = { 0.485, 0.003, 0.519, 0.037 }, box = { -2.7, -1.5, -4.2, 2.7, 2, 1.7 }, faces = { 491, 0, 0, 480, 237, 98, 125, 0, 590, 98, 559, 0, 0, 177, 475, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2694, 0, 0, 2, 0, 0 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- vents, handles, switch plates: dark satin metal
			{ uv = { 0.084, 0.003, 0.117, 0.037 }, box = { -2.3, -1.1, -3.5, 2.3, 1.6, 1.2 }, faces = { 11, 0, 0, 13, 0, 11, 0, 0, 12, 11, 13, 0, 0, 0, 0, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0, 0, 387, 0, 0, 5, 0, 0 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- console frame: dark satin metal
		},
		SteeringWheel_t15 = {
			{ uv = { 0.932, 0.006, 0.967, 0.025 }, pic = "90147790194404", faces = { 3098 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- spokes, hub
		},
		Body_Binnacle_smooth_metal_cp = {
			{ uv = { 0.932, 0.006, 0.967, 0.025 }, pic = "90147790194404", faces = { 695 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- dial rings
		},
	},
	audy_r8_4s = {
		Body_Cabin_p1 = {
			{ uv = { 0.772, 0.002, 0.855, 0.042 }, box = { -2.3, 1.12, -2.6, 2.3, 2, 2.2 }, faces = { 0, 0, 474 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof lining
			{ uv = { 0.961, 0.013, 0.984, 0.035 }, box = { -2.4, 0.3, -3.3, 2.4, 2, 2.2 }, faces = { 0, 0, 324 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- front pillars, dash pads
			{ uv = { 0.961, 0.013, 0.984, 0.035 }, faces = { 12, 12, 212 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.82, 0.004, 0.855, 0.041 }, faces = { 384, 166, 3249 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.772, 0.005, 0.81, 0.042 }, box = { -2.4, -1.3, -3.3, 2.4, 1.12, 2.2 }, faces = { 351, 388, 2010 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, lower dash, sills
			{ uv = { 0.861, 0.002, 0.901, 0.044 }, faces = { 160, 160, 1242 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- bezels, buttons rings, handles: aluminium
		},
		Body_Cabin_p2 = {
			{ uv = { 0.772, 0.002, 0.855, 0.042 }, box = { -2.3, 1.12, -2.6, 2.3, 2, 2.2 }, faces = { 0, 0, 904 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- roof lining
			{ uv = { 0.961, 0.013, 0.984, 0.035 }, box = { -2.4, 0.3, -3.3, 2.4, 2, 2.2 }, faces = { 0, 0, 4 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- front pillars, dash pads
			{ uv = { 0.961, 0.013, 0.984, 0.035 }, faces = { 5, 5, 92 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.82, 0.004, 0.855, 0.041 }, faces = { 602, 638, 2642 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- dash, doors, seats, console
			{ uv = { 0.772, 0.005, 0.81, 0.042 }, box = { -2.4, -1.3, -3.3, 2.4, 1.12, 2.2 }, faces = { 231, 220, 3030 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, lower dash, sills
			{ uv = { 0.861, 0.002, 0.901, 0.044 }, faces = { 35, 35, 162 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- bezels, buttons rings, handles: aluminium
		},
		SteeringWheel_t17 = {
			{ uv = { 0.818, 0.005, 0.855, 0.042 }, pic = "121638552488124", faces = { 864 }, variant = "CL_LuxNappa", colour = { 36, 36, 38 } }, -- hub, rim
			{ uv = { 0.769, 0.006, 0.807, 0.039 }, pic = "121638552488124", faces = { 1440 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- column, stalks
			{ uv = { 0.866, 0.002, 0.901, 0.041 }, pic = "121638552488124", faces = { 1195 }, variant = "CL_LuxSatin", colour = { 112, 113, 117 } }, -- spokes, paddles
		},
	},
	audy_r8_lw = {
		Body_Leather = {
			{ box = { -1.95, -1.5, -3.5, 1.95, -0.83, 1 }, faces = { 0, 0, 302 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
		},
	},
	lambrini_svj63 = {
		Body_InteriorA_Ma = {
			{ uv = { 0.573, 0.542, 0.604, 0.573 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 0, 0, 1037 }, variant = "CL_LuxNappa", colour = { 168, 40, 18 } }, -- orange leather: lower dash, console, seat edges, door pulls
			{ uv = { 0.625, 0.447, 0.65, 0.474 }, box = { -2.6, -0.9, -2.3, 2.6, 1.6, 1.2 }, faces = { 0, 0, 620 }, variant = "CL_LuxNappa", colour = { 168, 40, 18 } }, -- orange leather: door tops, head rest sides
			{ uv = { 0.578, 0.589, 0.605, 0.615 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 50, 46, 134 }, variant = "CL_LuxNappa", colour = { 168, 40, 18 } }, -- orange leather: Y on the seats
			{ uv = { 0.578, 0.492, 0.604, 0.527 }, box = { -1.95, -1.3, -1.4, 1.95, 1.5, 1.5 }, faces = { 0, 0, 134 }, variant = "CL_CabinSuede", colour = { 96, 93, 88 } }, -- grey suede seat middles
			{ uv = { 0.667, 0.548, 0.688, 0.572 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 0, 0, 498 }, variant = "CL_LuxPile", colour = { 74, 72, 69 } }, -- light strips in the mats
			{ uv = { 0.624, 0.494, 0.656, 0.524 }, box = { -1.95, -1.4, -3.6, 1.95, -1.16, 1.2 }, faces = { 0, 0, 208 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.668, 0.59, 0.692, 0.616 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 0, 0, 82 }, variant = "CL_LuxPile", colour = { 38, 38, 40 } }, -- carpet
			{ uv = { 0.624, 0.494, 0.656, 0.524 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 43, 43, 3895 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- dash top, roof, doors, seat bolsters
			{ uv = { 0.962, 0.594, 0.982, 0.614 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 0, 0, 277 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- pedals, column plates
			{ uv = { 0.572, 0.445, 0.609, 0.476 }, box = { -2.6, -1.4, -3.6, 2.6, 1.75, 1.7 }, faces = { 45, 91, 3084 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- vents, column, sills, switch blocks
		},
		Body_Carbon1M_Mat = {
			{ box = { -1.95, -1.33, -3.1, 1.95, 1.25, 1.45 }, faces = { 0, 0, 2153 }, variant = "CL_LuxTwill", colour = { 58, 58, 61 } }, -- carbon: dial hood, console frame, seat frames
		},
		SteeringWheel_t14 = {
			{ uv = { 0.573, 0.542, 0.604, 0.573 }, faces = { 36 }, variant = "CL_LuxNappa", colour = { 168, 40, 18 } }, -- mark at 12 o clock
			{ uv = { 0.624, 0.494, 0.656, 0.524 }, faces = { 1488 }, variant = "CL_CabinSuede", colour = { 44, 44, 47 } }, -- rim
			{ uv = { 0.572, 0.445, 0.609, 0.476 }, faces = { 1809 }, variant = "CL_CabinHard", colour = { 34, 34, 36 } }, -- hub, paddles
			{ uv = { 0.962, 0.594, 0.982, 0.614 }, faces = { 578 }, variant = "CL_LuxSatin", colour = { 74, 75, 79 } }, -- spokes
		},
	},
}
local S = {}

-- every face of the part gets the number of the first row it fits, or 0
local function choose(em, p, rows, model)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local mid, size = (lo + hi) / 2, hi - lo
	local k = Vector3.new(p.Size.X / math.max(size.X, 1e-6), p.Size.Y / math.max(size.Y, 1e-6), p.Size.Z / math.max(size.Z, 1e-6))
	local faces, loose = em:GetFaces(), false
	for _, r in rows do loose = loose or r.above ~= nil or r.pieces ~= nil end
	local middle, own = {}, {}
	local car = CFrame.new(model:GetBoundingBox().Position) * (model:GetPivot() - model:GetPivot().Position)
	for _, r in rows do
		if not r.box then continue end
		for _, f in faces do
			local t = em:GetFaceVertices(f)
			own[f] = car:PointToObjectSpace(p.CFrame * (((em:GetPosition(t[1]) + em:GetPosition(t[2]) + em:GetPosition(t[3])) / 3 - mid) * k)) * 3 -- (metres to studs)
		end
		break
	end
	if loose then -- loose pieces: points at the same place are one point
		local root, at = {}, {}
		local function find(a)
			while root[a] ~= a do
				root[a] = root[root[a]]
				a = root[a]
			end
			return a
		end
		local grid = math.max(size.X, size.Y, size.Z) / 6000
		for _, v in em:GetVertices() do
			local q = em:GetPosition(v)
			local key = string.format("%.0f %.0f %.0f", q.X / grid, q.Y / grid, q.Z / grid)
			at[key] = at[key] or v
			root[v] = at[key]
		end
		for _, f in faces do
			local t = em:GetFaceVertices(f)
			root[find(t[2])] = find(t[1])
			root[find(t[3])] = find(t[1])
		end
		local a, z = {}, {}
		for _, f in faces do
			local t = em:GetFaceVertices(f)
			local r = find(t[1])
			for _, v in t do
				local q = em:GetPosition(v)
				a[r], z[r] = (a[r] or q):Min(q), (z[r] or q):Max(q)
			end
		end
		for _, f in faces do
			local r = find(em:GetFaceVertices(f)[1])
			middle[f] = car:PointToObjectSpace(p.CFrame * (((a[r] + z[r]) / 2 - mid) * k)) * 3 -- (CarModels are in metres, the rows in studs)
		end
	end
	local out = {}
	for _, f in faces do
		out[f] = 0
		local us, mx, my = {}, 0, 0
		for _, id in em:GetFaceUVs(f) do
			local u = em:GetUV(id)
			table.insert(us, u)
			mx += u.X / 3
			my += u.Y / 3
		end
		for i, r in rows do
			local ok = true
			if r.uv then
				ok = #us == 3
				for _, u in us do
					local x, y = u.X - math.floor(mx), u.Y - math.floor(my)
					if x < r.uv[1] or x > r.uv[3] or y < r.uv[2] or y > r.uv[4] then ok = false end
				end
			end
			if ok and r.box then
				local q, b = own[f], r.box
				ok = q.X >= b[1] and q.Y >= b[2] and q.Z >= b[3] and q.X <= b[4] and q.Y <= b[5] and q.Z <= b[6]
			end
			if ok and r.above then ok = middle[f].Y > r.above end
			if ok and r.pieces then
				ok = false
				for _, c in r.pieces do
					local d = middle[f] - Vector3.new(c[1], c[2], c[3])
					if math.max(math.abs(d.X), math.abs(d.Y), math.abs(d.Z)) < 0.06 then ok = true end
				end
			end
			if ok then
				out[f] = i
				break
			end
		end
	end
	local lists = { [0] = {} }
	for i in rows do lists[i] = {} end
	for _, f in faces do table.insert(lists[out[f]], f) end
	return lists
end

-- the faces as a mesh of their own in the part's own size, round its own middle
local function pieceOf(em, p, faces)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local q = em:GetPosition(v)
		lo, hi = lo:Min(q), hi:Max(q)
	end
	local size, mid = hi - lo, (lo + hi) / 2
	local k = Vector3.new(p.Size.X / math.max(size.X, 1e-6), p.Size.Y / math.max(size.Y, 1e-6), p.Size.Z / math.max(size.Z, 1e-6))
	local new, vs, ns, us = AS:CreateEditableMesh(), {}, {}, {}
	local a, z = Vector3.one * math.huge, Vector3.one * -math.huge
	for i, f in faces do
		local t, nn, uu, V, N, U = em:GetFaceVertices(f), em:GetFaceNormals(f), em:GetFaceUVs(f), {}, {}, {}
		for j, v in t do
			if not vs[v] then
				local q = (em:GetPosition(v) - mid) * k
				a, z = a:Min(q), z:Max(q)
				vs[v] = new:AddVertex(q)
			end
			ns[nn[j]] = ns[nn[j]] or new:AddNormal(em:GetNormal(nn[j]))
			us[uu[j]] = us[uu[j]] or new:AddUV(em:GetUV(uu[j]))
			V[j], N[j], U[j] = vs[v], ns[nn[j]], us[uu[j]]
		end
		local made = new:AddTriangle(V[1], V[2], V[3])
		new:SetFaceNormals(made, N)
		new:SetFaceUVs(made, U)
		if i % 3000 == 0 then task.wait() end
	end
	new:RemoveUnused()
	local m = (a + z) / 2
	for _, v in new:GetVertices() do new:SetPosition(v, new:GetPosition(v) - m) end
	return new, m, (z - a):Max(Vector3.one * 0.001)
end

local function upload(em, name, like)
	local res, id = AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = name, Description = "car part", CreatorId = GROUP, CreatorType = Enum.AssetCreatorType.Group })
	assert(res == Enum.CreateAssetResult.Success, tostring(res))
	return AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = like.CollisionFidelity, RenderFidelity = like.RenderFidelity })
end

local function each(model, only, fn)
	local car = ROWS[string.gsub(model.Name, "@doors$", "")]
	if not car then return end -- (this car needs no cut)
	for _, p in model:GetDescendants() do
		local all = car[p.Name]
		if not all or not p:IsA("MeshPart") or only and p.Name ~= only or p:GetAttribute("Piece35") or p:GetAttribute("OldMesh35") then continue end
		local s = p:FindFirstChildOfClass("SurfaceAppearance")
		local wears, rows = p.TextureID .. " " .. (if s then s.ColorMap else ""), {}
		for _, r in all do if not r.pic or string.find(wears, r.pic, 1, true) then table.insert(rows, r) end end
		if #rows > 0 then fn(p, rows) end
	end
end

function S.check(model, only)
	each(model, only, function(p, rows)
		local lists = choose(AS:CreateEditableMeshAsync(p.MeshContent), p, rows, model)
		for i, r in rows do print(p:GetFullName(), r.variant, #lists[i], "| offline copy", table.concat(r.faces, " ")) end
		print(p:GetFullName(), "stay", #lists[0])
	end)
end

function S.run(model, only)
	local list = {}
	each(model, only, function(p, rows) table.insert(list, { p, rows }) end)
	for _, e in list do -- (choose all before the first cut: a cut can move the middle of the car)
		e[3] = AS:CreateEditableMeshAsync(e[1].MeshContent)
		e[4] = choose(e[3], e[1], e[2], model)
	end
	for _, e in list do
		local p, rows, em, lists = e[1], e[2], e[3], e[4]
		local made, most = {}, 1
		for i, r in rows do -- pieces with the same look become one mesh
			for j = 1, i - 1 do
				if #lists[j] > 0 and rows[j].variant == r.variant and table.concat(rows[j].colour, " ") == table.concat(r.colour, " ") then
					table.move(lists[i], 1, #lists[i], #lists[j] + 1, lists[j])
					lists[i] = {}
				end
			end
		end
		for i in rows do if #lists[i] > #lists[most] then most = i end end
		if #lists[most] == 0 then print(p.Name, "left alone") continue end
		if #lists[0] == 0 then lists[0] = { table.remove(lists[most]) } end -- the part must keep one face
		for i in rows do
			if #lists[i] == 0 then continue end
			local m, at, s = pieceOf(em, p, lists[i])
			table.insert(made, { upload(m, p.Name .. "_" .. i, p), at, s, rows[i] })
		end
		local m2, at2, s2 = pieceOf(em, p, lists[0])
		local b = upload(m2, p.Name .. "_rest", p) -- (all uploads first: a failed one leaves the part as it was)
		local cf, size, tex = p.CFrame, p.Size, p.TextureID
		for _, d in made do
			local n, row = p:Clone(), d[4]
			for _, c in n:GetChildren() do if c:IsA("SurfaceAppearance") then c:Destroy() end end
			n:ApplyMesh(d[1])
			n.TextureID, n.Size, n.CFrame = "", d[3], cf * CFrame.new(d[2])
			n.Material, n.MaterialVariant, n.Color = Enum.Material.SmoothPlastic, row.variant, Color3.fromRGB(row.colour[1], row.colour[2], row.colour[3])
			n:SetAttribute("Piece35", true)
			d[5] = n
		end
		p:SetAttribute("OldMesh35", p.MeshId)
		p:SetAttribute("OldSize35", size)
		p:SetAttribute("OldMid35", at2)
		p:ApplyMesh(b)
		p.TextureID, p.Size, p.CFrame = tex, s2, cf * CFrame.new(at2)
		for _, d in made do d[5].Parent = p.Parent end
		print(p.Name, "done", #made, "pieces, stay", #lists[0])
	end
end

function S.undo(model)
	for _, p in model:GetDescendants() do
		if p:GetAttribute("Piece35") then p:Destroy() continue end
		local old = p:GetAttribute("OldMesh35")
		if not old then continue end
		local tex, cf = p.TextureID, p.CFrame * CFrame.new(-p:GetAttribute("OldMid35"))
		p:ApplyMesh(AS:CreateMeshPartAsync(Content.fromUri(old), { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }))
		p.TextureID, p.Size, p.CFrame = tex, p:GetAttribute("OldSize35"), cf
		for _, k in { "OldMesh35", "OldSize35", "OldMid35" } do p:SetAttribute(k, nil) end
	end
end
return S
