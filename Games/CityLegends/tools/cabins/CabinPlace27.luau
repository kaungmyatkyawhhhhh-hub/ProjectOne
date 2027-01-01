--!nocheck
--[[ CabinPlace27 (27 Dec 2026): puts a new inside made with tools/cabins into a car (Edit, in your Studio turn). One script for every car.
	1. set CAR, 2. upload imports/sync/cabins27/<id>_cabin.glb and its three pictures, write the ids into tools/cabins/ids.json, run
	python tools/cabins/place.py (it fills the table CARS below), 3. run this. (No model id yet: put the imported model in ServerStorage as CabinHold.)
	It works on CarModels.<id> and CarModels.<id>@doors. The old parts go to ServerStorage.OldCabin27.<id>; MODE = "undo" brings them back.
	Running it again replaces the new parts, the old ones stay safe. Before a publish: look, then delete OldCabin27. ]]
local wantCar, wantMode = ... -- _G.run("CabinPlace27", "toyoka_chaser", "place")
local MODE = wantMode or "place" -- "place", "undo", or "check" (changes nothing, only says what it would do)
local CAR = wantCar or "toyoka_chaser"
local v = Vector3.new
-- CARS (written by tools/cabins/place.py, do not type here)
local CARS = {
	bentz_gls = {
		model = 119471721465281,
		pic = { c = 120643588129989, r = 129131432382767, m = 89478582155220, n = 114148719922890 }, seat = { c = 92887786740985, r = 105670444126702, m = 108642454146509, n = 101027606170612 },
		two = true,
		old = { "Body_Belt", "Body_Belt2", "Body_Cabin10", "Body_Cabin11", "Body_Cabin12", "Body_Cabin2", "Body_Cabin3", "Body_Cabin4", "Body_Cabin5", "Body_Cabin6", "Body_Cabin7", "Body_Cabin8", "Body_Cabin_p1", "Body_Cabin_p2", "Body_Chrome4", "Body_Chrome5", "Body_Chrome6", "Body_Chrome7", "Body_Leather", "Body_Leather2", "Body_Leather3", "Body_Leather4", "Body_Trim3", "Body_Trim4", "SteeringWheel_t24" },
		cover = {  },
		mirror = v(0.00000, 99.00000, 0.00000),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(-0.00333, -0.20667, 0.08000), v(1.99667, 0.88000, 4.88000) },
			{ "Body_Chrome2_p1", v(0.00000, 0.07667, 0.59000), v(1.94333, 1.43000, 3.04000) },
			{ "Body_Chrome3", v(-0.00000, -0.14000, 0.83000), v(2.01000, 1.08000, 3.41000) },
			{ "Body_Chrome_p3", v(0.00000, 0.15000, -1.10667), v(1.88667, 1.50333, 2.55000) },
			{ "Body_Chrome_p4", v(0.00000, 0.16667, 1.32000), v(1.88667, 1.52667, 2.50333) },
			{ "Body_Paint_p1", v(0.00000, 0.09000, -0.61333), v(2.11667, 1.55000, 3.93333) },
			{ "Body_Trim2_p2", v(0.00000, 0.23000, 0.09000), v(2.12000, 1.35333, 4.84667) },
			{ "Body_Trim9", v(-0.22000, 0.14000, -0.56333), v(0.70000, 0.27667, 0.30000) },
			{ "Body_Trim_p2", v(-0.00000, -0.00333, 1.16000), v(2.06000, 1.55000, 2.26333) },
			{ "SeeThrough_Window", v(-0.00000, 0.34000, 0.00667), v(1.78667, 0.83333, 4.91000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Lining", "Body_Cabin_Lining", "", v(-0.00001, 0.19015, 0.69003), v(1.58465, 1.37350, 3.61226), { 224, 216, 202 }, "CL_LuxLining", "Lining" },
			{ "Wheel_Satin", "SteeringWheel_t24_Satin", "", v(-0.39333, 0.16162, -0.64976), v(0.38000, 0.18767, 0.24166), { 205, 205, 207 }, "CL_LuxSatin", "Satin" },
			{ "Wheel_Piano", "SteeringWheel_t24_Piano", "", v(-0.40408, 0.22333, -0.65000), v(0.35851, 0.36000, 0.24667), { 9, 9, 10 }, "CL_CabinPiano", "Piano" },
			{ "Wheel_Nappa", "SteeringWheel_t24_Leather", "", v(-0.39025, 0.20835, -0.66341), v(0.37135, 0.24582, 0.21984), { 222, 213, 198 }, "CL_LuxNappa", "Nappa" },
			{ "Wheel_Detail", "SteeringWheel_t24_Keys", "", v(-0.39025, 0.21774, -0.60765), v(0.30709, 0.03873, 0.05705), { 255, 255, 255 }, "", "Detail" },
			{ "Hard", "Body_Cabin_Hard", "", v(-0.00001, 0.21576, 0.31347), v(1.57498, 1.15082, 2.37519), { 30, 30, 32 }, "CL_CabinHard", "Hard" },
			{ "Detail", "Body_Cabin_Detail", "", v(-0.00001, 0.07504, 0.12366), v(1.57405, 0.64606, 1.96691), { 255, 255, 255 }, "", "Detail" },
			{ "Red_Front", "Body_Cabin_Red_Front", "", v(0.01142, 0.09272, -0.15810), v(1.47347, 0.60945, 0.90927), { 80, 43, 36 }, "CL_LuxNappa", "Nappa" },
			{ "Red_Rear", "Body_Cabin_Red_Rear", "", v(-0.00005, 0.05965, 0.97993), v(1.27339, 0.78174, 0.87647), { 80, 43, 36 }, "CL_LuxNappa", "Nappa" },
			{ "Cream", "Body_Cabin_Cream", "", v(-0.00001, 0.02656, 0.52300), v(1.65075, 0.84650, 3.60214), { 226, 218, 204 }, "CL_LuxNappa", "Nappa" },
			{ "Pile", "Body_Cabin_Pile", "", v(0.00359, -0.06468, 0.63598), v(1.48525, 0.89370, 3.76280), { 186, 176, 160 }, "CL_LuxPile", "Pile" },
			{ "Satin", "Body_Cabin_Satin", "", v(-0.00001, 0.06941, 0.28043), v(1.60493, 0.65297, 2.21196), { 186, 186, 189 }, "CL_LuxSatin", "Satin" },
			{ "Red_Dash", "Body_Cabin_Red_Dash", "", v(-0.00006, 0.24552, -0.11606), v(1.62988, 0.25653, 2.40811), { 80, 43, 36 }, "CL_LuxNappa", "Nappa" },
			{ "Oak", "Body_Cabin_Oak", "", v(-0.00001, 0.13537, 0.26022), v(1.50288, 0.56444, 2.26285), { 46, 43, 43 }, "CL_LuxOak", "Oak" },
			{ "Cream_Rear", "Body_Cabin_Cream_Rear", "", v(0.00153, 0.06865, 0.91972), v(0.24032, 0.07267, 0.46455), { 226, 218, 204 }, "CL_LuxNappa", "Nappa" },
			{ "Seats_Rear", "Body_Cabin_Seats_Rear", "", v(0.00000, 0.16859, 1.24094), v(1.24800, 0.83009, 0.31935), { 255, 255, 255 }, "", "Seat" },
			{ "Seats_Front", "Body_Cabin_Seats_Front", "", v(0.00000, 0.49667, 0.15652), v(1.14818, 0.24820, 0.11341), { 255, 255, 255 }, "", "Seat" },
			{ "Panel", "Body_Cabin_Panel", "", v(0.00000, 0.25797, 1.26861), v(0.13867, 0.28260, 0.13310), { 255, 255, 255 }, "", "Seat" },
			{ "Chrome", "Body_Cabin_Chrome", "", v(0.00000, 0.16968, 0.46338), v(0.14000, 0.46776, 1.74816), { 178, 179, 183 }, "CL_LuxSatin", "Satin" },
			{ "PadRear", "Body_Cabin_PadRear", "", v(0.00000, 0.11167, 0.81000), v(0.20000, 0.02599, 0.12227), { 8, 8, 10 }, "CL_CabinPiano", "Piano" },
			{ "PadConsole", "Body_Cabin_PadConsole", "", v(0.00000, -0.04200, 0.14917), v(0.15400, 0.02617, 0.01326), { 8, 8, 10 }, "CL_CabinPiano", "Piano" },
			{ "Ambient", "Body_Cabin_Ambient", "", v(-0.00001, 0.23500, -0.03768), v(1.49646, 0.10404, 1.53318), { 168, 64, 232 }, "", "Ambient" },
		},
	},
	bentz_s680 = {
		model = 98817770055921,
		pic = { c = 76207585245232, r = 93771834007599, m = 121872042603340, n = 94502587182166 }, seat = { c = 78154792134073, r = 129390291740959, m = 108642454146509, n = 81700599226353 },
		two = true,
		old = { "Body_Cabin_p1", "Body_Cabin_p2", "Body_Leather", "SteeringWheel_t22" },
		cover = {  },
		mirror = v(0.00000, 99.00000, 0.00000),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille", v(0.01000, -0.39000, -2.59667), v(1.63667, 0.14667, 0.23333) },
			{ "Body_Paint", v(0.01000, 0.04333, 0.00333), v(1.92667, 1.28000, 5.48000) },
			{ "Body_Trim", v(-0.00000, 0.25000, 0.02667), v(2.11000, 0.75333, 5.25667) },
			{ "Body_Trim2", v(0.00000, 0.09000, -0.00000), v(2.11333, 1.24333, 5.48667) },
			{ "Body_Trim3", v(0.01000, -0.18000, -0.02667), v(1.92000, 0.88667, 5.32333) },
			{ "Body_Trim5", v(0.01000, -0.14333, -0.04333), v(1.93333, 0.90667, 5.38667) },
			{ "Body_Trim7", v(-0.00333, 0.52000, 0.27000), v(2.08333, 0.50667, 2.37667) },
			{ "SeeThrough_Window", v(0.01000, 0.24667, -0.04333), v(1.83667, 0.80667, 5.38000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Lining", "Body_Cabin_Lining", "", v(0.01019, 0.11989, 0.43718), v(1.59447, 1.20955, 3.11724), { 231, 223, 208 }, "CL_LuxLining", "Lining" },
			{ "Nappa", "Body_Cabin_Nappa", "", v(0.01019, 0.04343, 0.26741), v(1.67461, 1.11659, 2.76500), { 210, 200, 186 }, "CL_LuxNappa", "Nappa" },
			{ "Pile", "Body_Cabin_Pile", "", v(0.01019, -0.17362, -0.07581), v(1.61234, 0.68249, 2.49308), { 206, 194, 173 }, "CL_LuxPile", "Pile" },
			{ "DarkNappa", "Body_Cabin_DarkNappa", "", v(0.01019, 0.25190, 0.44850), v(1.64655, 0.75468, 3.33930), { 38, 37, 38 }, "CL_LuxNappa", "DarkNappa" },
			{ "Hard", "Body_Cabin_Hard", "", v(0.01019, 0.14321, 0.16210), v(1.91859, 1.25355, 2.64130), { 28, 28, 29 }, "CL_CabinHard", "Hard" },
			{ "Detail", "Body_Cabin_Detail", "", v(0.01020, 0.14984, 0.40439), v(1.69790, 1.15569, 3.04363), { 255, 255, 255 }, "", "Detail" },
			{ "Satin", "Body_Cabin_Satin", "", v(0.01019, 0.18085, 0.38511), v(1.62726, 0.78820, 2.42723), { 205, 205, 207 }, "CL_LuxSatin", "Satin" },
			{ "Piano", "Body_Cabin_Piano", "", v(0.01012, 0.27098, -0.13118), v(1.40533, 0.93397, 2.08330), { 9, 9, 10 }, "CL_CabinPiano", "Piano" },
			{ "PadLeft", "Body_Cabin_PadLeft", "", v(-0.39098, 0.29956, 0.27810), v(0.28806, 0.18414, 0.00140), { 9, 9, 10 }, "CL_CabinPiano", "Piano" },
			{ "PadRight", "Body_Cabin_PadRight", "", v(0.41135, 0.29956, 0.27810), v(0.28806, 0.18414, 0.00140), { 9, 9, 10 }, "CL_CabinPiano", "Piano" },
			{ "Wheel_Satin", "SteeringWheel_t22_Satin", "", v(-0.39102, 0.12094, -0.64245), v(0.38098, 0.19104, 0.24131), { 205, 205, 207 }, "CL_LuxSatin", "Satin" },
			{ "Wheel_Detail", "SteeringWheel_t22_Keys", "", v(-0.40732, 0.18620, -0.65719), v(0.34838, 0.29703, 0.21728), { 255, 255, 255 }, "", "Detail" },
			{ "Wheel_Nappa", "SteeringWheel_t22_Leather", "", v(-0.38793, 0.18444, -0.64186), v(0.37231, 0.35924, 0.24249), { 210, 200, 186 }, "CL_LuxNappa", "Nappa" },
			{ "Wheel_Piano", "SteeringWheel_t22_Piano", "", v(-0.38793, 0.11822, -0.63413), v(0.32503, 0.17828, 0.22366), { 9, 9, 10 }, "CL_CabinPiano", "Piano" },
			{ "Seats", "Body_Cabin_Seats", "", v(0.01019, 0.01269, 0.39701), v(1.59949, 0.99922, 2.14069), { 255, 255, 255 }, "", "Seat" },
			{ "Chrome", "Body_Cabin_Chrome", "", v(0.01000, 0.10440, 0.80747), v(1.22597, 0.52633, 1.50557), { 205, 205, 207 }, "CL_LuxSatin", "Satin" },
			{ "PadRear", "Body_Cabin_PadRear", "", v(0.01000, -0.00700, 0.80167), v(0.15333, 0.00000, 0.12000), { 9, 9, 10 }, "CL_CabinPiano", "Piano" },
			{ "Ambient", "Body_Cabin_Ambient", "", v(0.01115, 0.22216, 0.04018), v(1.53231, 0.05903, 1.89511), { 168, 64, 232 }, "", "Ambient" },
		},
	},
	bentz_cla45 = {
		model = 85411069785814,
		pic = { c = 93645445122231, r = 107446221920898, m = 91294271750183 },
		old = {  },
		cover = {  },
		mirror = v(0.00000, 0.51500, -0.41500),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille_p1", v(0.00000, -0.24093, -2.23763), v(0.85497, 0.51183, 0.08723) },
			{ "Body_Grille_p2", v(0.00000, -0.24347, 0.04913), v(1.59330, 0.50680, 4.51290) },
			{ "Body_Paint_p1", v(-0.00013, -0.18150, -2.08660), v(1.67550, 0.70663, 0.47233) },
			{ "Body_Paint_p2", v(-0.00013, 0.04023, -0.94220), v(1.77157, 1.22790, 1.95187) },
			{ "Body_Paint_p4", v(-0.00013, -0.07757, 1.95323), v(1.76330, 0.86860, 0.73903) },
			{ "Body_Trim", v(-0.00013, 0.19003, 0.09007), v(1.70523, 0.84147, 4.42167) },
			{ "Body_Trim_Gloss", v(0.00000, 0.07290, -0.55223), v(1.75713, 1.23093, 3.52730) },
			{ "Body_Paint_p2", v(-0.83077, -0.10223, -0.45710), v(0.09323, 0.73263, 0.99317) },
			{ "Body_Trim", v(-0.86247, 0.30453, -0.70793), v(0.30427, 0.18530, 0.32037) },
			{ "Body_Trim_Gloss", v(-0.91657, 0.32503, -0.64380), v(0.19327, 0.10943, 0.16330) },
			{ "Body_Paint_p2", v(0.83047, -0.10223, -0.45710), v(0.09323, 0.73263, 0.99317) },
			{ "Body_Trim", v(0.86217, 0.30453, -0.70793), v(0.30427, 0.18530, 0.32037) },
			{ "Body_Trim_Gloss", v(0.91643, 0.32503, -0.64380), v(0.19357, 0.10943, 0.16330) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00115, 0.08402, 0.39256), v(1.69231, 1.18037, 2.82238), { 142, 52, 55 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.10238, 0.45199), v(1.55800, 1.11677, 2.16029), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.36500, 0.16964, -0.61346), v(0.30000, 0.11910, 0.03243), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(-0.45500, 0.15501, -0.59899), v(0.00480, 0.05032, 0.01338), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.27500, 0.15501, -0.59899), v(0.00480, 0.05032, 0.01338), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(-0.43150, 0.14454, -0.60069), v(0.00300, 0.01444, 0.00412), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.46485, 0.12544, -0.44208), v(0.10287, 0.03887, 0.02688), { 170, 171, 174 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.41500, 0.11395, -0.44755) },
			{ "GearLever", "GearLever", "", v(0.00650, -0.12526, -0.25520), v(0.04600, 0.09212, 0.07642), { 178, 179, 182 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00650, -0.20132, -0.25429) },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.05234, 0.47330), v(1.24740, 0.85124, 1.64277), { 37, 38, 41 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.37471, -0.24716, -0.78922), v(0.11194, 0.25924, 0.13817), { 170, 172, 176 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.37500, -0.12000, -0.85000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.22471, -0.28607, -0.80669), v(0.04694, 0.27666, 0.14333), { 170, 172, 176 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.22500, -0.15000, -0.87000) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.09450, 0.31766), v(1.55216, 1.18900, 2.80869), { 36, 36, 38 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Wheel", "SteeringWheel_t23_Leather", "", v(-0.36500, 0.14321, -0.37720), v(0.29702, 0.32286, 0.16461), { 42, 42, 44 }, "CL_CabinLeatherSoft", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t23_Rim", "", v(-0.36477, 0.13669, -0.35965), v(0.36604, 0.29483, 0.14044), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_PaddleL", "Body_Cabin_PaddleL", "", v(-0.49197, 0.15278, -0.41881), v(0.04570, 0.04720, 0.02529), { 196, 197, 200 }, "CL_CabinMetal", "PaddleL", "PaddleL", v(-0.47157, 0.14798, -0.41756) },
			{ "Cabin_PaddleR", "Body_Cabin_PaddleR", "", v(-0.23816, 0.15278, -0.41875), v(0.04544, 0.04720, 0.02542), { 196, 197, 200 }, "CL_CabinMetal", "PaddleR", "PaddleR", v(-0.25843, 0.14727, -0.41756) },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.70191, 0.06456, -0.28692), v(0.21103, 1.06113, 1.16216), { 46, 45, 45 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.72051, -0.02754, -0.24592), v(0.13513, 0.74492, 0.96197), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.70499, 0.06430, 0.70016), v(0.22108, 1.06060, 1.02831), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.70177, 0.06456, -0.28692), v(0.21075, 1.06113, 1.16216), { 46, 45, 45 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.72200, -0.02754, -0.24604), v(0.13269, 0.74492, 0.96173), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.70484, 0.06430, 0.70015), v(0.22080, 1.06060, 1.02830), { 255, 255, 255 }, "", "Detail" },
		},
	},
	bentz_cls63s = {
		model = 114038577138059,
		pic = { c = 107858295326024, r = 126899673480685, m = 125534434486010 },
		old = {  },
		cover = {  },
		mirror = v(0.00000, 0.48800, -0.39500),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Chrome", v(0.00113, 0.10993, -0.01857), v(1.67153, 1.02770, 4.90047) },
			{ "Body_Dark", v(0.00000, -0.22967, -0.03160), v(1.72993, 0.54847, 4.86537) },
			{ "Body_Trim", v(0.00177, 0.01473, -0.00007), v(1.86650, 1.18503, 4.93467) },
			{ "Body_Trim2", v(0.00000, 0.05370, -0.28433), v(1.72907, 1.11827, 4.40110) },
			{ "Body_Chrome", v(-0.83423, 0.24190, 0.75250), v(0.09837, 0.12380, 1.07147) },
			{ "Body_Trim2", v(-0.75307, 0.39060, 0.95477), v(0.09133, 0.17533, 0.04753) },
			{ "SeeThrough_Window", v(-0.72680, 0.45190, 0.76203), v(0.16297, 0.30447, 0.94230) },
			{ "Body_Chrome", v(-0.88950, 0.27063, -0.34373), v(0.27827, 0.24280, 1.12220) },
			{ "Body_Trim", v(-0.88497, 0.00010, -0.35477), v(0.29337, 0.78793, 1.14010) },
			{ "Body_Trim2", v(-0.78990, 0.30733, -0.72340), v(0.05907, 0.12003, 0.20380) },
			{ "SeeThrough_Window", v(-0.72947, 0.43323, -0.20167), v(0.16913, 0.34260, 0.90610) },
			{ "Body_Chrome", v(0.84080, 0.24190, 0.75250), v(0.09837, 0.12380, 1.07147) },
			{ "Body_Trim2", v(0.75963, 0.39060, 0.95477), v(0.09133, 0.17533, 0.04753) },
			{ "SeeThrough_Window", v(0.73340, 0.45190, 0.76203), v(0.16297, 0.30447, 0.94230) },
			{ "Body_Chrome", v(0.89610, 0.27063, -0.34373), v(0.27827, 0.24280, 1.12220) },
			{ "Body_Trim", v(0.89153, 0.00010, -0.35477), v(0.29340, 0.78793, 1.14010) },
			{ "Body_Trim2", v(0.79647, 0.30733, -0.72340), v(0.05907, 0.12003, 0.20380) },
			{ "SeeThrough_Window", v(0.73603, 0.43323, -0.20167), v(0.16913, 0.34260, 0.90610) },
			{ "SeeThrough_Window", v(0.00447, 0.41383, 0.40780), v(1.46620, 0.40960, 3.02110) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00017, 0.07618, 0.18173), v(1.77609, 1.21237, 2.43346), { 200, 122, 132 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00016, 0.15730, 0.46651), v(1.58768, 1.02752, 2.24687), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.38000, 0.16452, -0.66194), v(0.33600, 0.13293, 0.03678), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(-0.41512, 0.14581, -0.64924), v(0.01485, 0.01068, 0.00419), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.28807, 0.14937, -0.64603), v(0.03035, 0.02787, 0.00843), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(-0.49618, 0.14929, -0.64599), v(0.02505, 0.01972, 0.00643), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.49028, 0.12961, -0.50619), v(0.11943, 0.04113, 0.02834), { 27, 27, 29 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.43200, 0.11689, -0.51276) },
			{ "Cabin_Wheel", "SteeringWheel_t24_Leather", "", v(-0.38000, 0.14156, -0.43389), v(0.31051, 0.32993, 0.17550), { 51, 51, 55 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t24_Pad", "", v(-0.38000, 0.13192, -0.42015), v(0.37657, 0.30714, 0.15202), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_PaddleL", "Body_Cabin_PaddleL", "", v(-0.50046, 0.14965, -0.48081), v(0.03873, 0.04914, 0.02826), { 160, 161, 164 }, "CL_CabinMetal", "PaddleL", "PaddleL", v(-0.48498, 0.14692, -0.48262) },
			{ "Cabin_PaddleR", "Body_Cabin_PaddleR", "", v(-0.25954, 0.14965, -0.48081), v(0.03873, 0.04914, 0.02826), { 160, 161, 164 }, "CL_CabinMetal", "PaddleR", "PaddleR", v(-0.27502, 0.14692, -0.48262) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.37000, -0.23289, -0.83680), v(0.11275, 0.23275, 0.14597), { 186, 187, 190 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.37000, -0.12000, -0.90000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.23000, -0.28309, -0.84031), v(0.04755, 0.25288, 0.15905), { 186, 187, 190 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.23000, -0.16000, -0.91000) },
			{ "GearLever", "GearLever", "", v(0.00800, -0.09780, -0.29113), v(0.05350, 0.09634, 0.08016), { 196, 197, 200 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00800, -0.17597, -0.28359) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.08569, 0.34950), v(1.61200, 1.21638, 2.86900), { 40, 40, 43 }, "CL_CabinSuede", "Suede" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.76900, 0.00730, -0.40450), v(0.07000, 0.69460, 1.00100), { 43, 44, 47 }, "CL_CabinLeather", "Leather" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.73476, -0.01350, -0.36444), v(0.09153, 0.73061, 1.02976), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.74450, -0.02254, 0.61500), v(0.11100, 0.67308, 0.85000), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.76900, 0.00773, -0.40450), v(0.07000, 0.69547, 1.00100), { 43, 44, 47 }, "CL_CabinLeather", "Leather" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.73805, -0.01350, -0.36444), v(0.09811, 0.73061, 1.02976), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.74450, -0.02254, 0.61500), v(0.11100, 0.67308, 0.85000), { 255, 255, 255 }, "", "Detail" },
		},
	},
	bentz_g63 = {
		model = 85997216326570,
		pic = { c = 129675898678959, r = 133595234743374, m = 121682115502123 },
		old = {  },
		cover = {  },
		mirror = v(0.00000, 0.74800, -0.48000),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille", v(0.00000, -0.15550, -1.64737), v(1.53017, 0.78190, 1.28993) },
			{ "Body_LampDark", v(0.00000, -0.25230, -0.03460), v(1.62800, 0.50700, 4.20530) },
			{ "Body_Paint_p1", v(0.00000, -0.18667, -1.61870), v(1.74657, 0.87203, 1.39130) },
			{ "Body_Paint_p2", v(0.00000, -0.14653, -0.03283), v(1.84500, 0.82430, 4.18663) },
			{ "Body_Paint_p4", v(0.00000, 0.19017, 0.89393), v(1.74557, 1.55117, 2.86383) },
			{ "Body_Rubber", v(0.00000, 0.06907, 0.06440), v(1.81000, 1.64577, 4.44693) },
			{ "Body_Steel", v(0.00000, -0.14167, 0.31787), v(1.90543, 1.18473, 3.95000) },
			{ "Body_Trim", v(0.00000, 0.15027, -0.10583), v(1.86000, 1.67710, 4.35143) },
			{ "Body_TrimGloss", v(0.00000, -0.26160, 0.00000), v(1.91333, 0.78817, 4.65867) },
			{ "Body_Rubber", v(-0.78083, 0.51420, 0.57050), v(0.07353, 0.52177, 0.70427) },
			{ "Body_Trim", v(-0.83703, -0.01430, 0.57187), v(0.02600, 0.04400, 0.76800) },
			{ "Body_TrimGloss", v(-0.85947, -0.01430, 0.83327), v(0.03820, 0.03303, 0.22167) },
			{ "Body_Rubber", v(-0.78083, 0.51420, -0.34310), v(0.07353, 0.52177, 0.78693) },
			{ "Body_Trim", v(-0.92403, 0.19280, -0.38213), v(0.21590, 0.45820, 0.94800) },
			{ "Body_TrimGloss", v(-0.85947, -0.01430, -0.03573), v(0.03820, 0.03303, 0.23167) },
			{ "Body_Rubber", v(0.78083, 0.51420, 0.57050), v(0.07353, 0.52177, 0.70427) },
			{ "Body_Trim", v(0.83703, -0.01430, 0.57187), v(0.02600, 0.04400, 0.76800) },
			{ "Body_TrimGloss", v(0.85947, -0.01430, 0.83327), v(0.03820, 0.03303, 0.22167) },
			{ "Body_Rubber", v(0.78083, 0.51420, -0.34310), v(0.07353, 0.52177, 0.78693) },
			{ "Body_Trim", v(0.92403, 0.19280, -0.38213), v(0.21590, 0.45820, 0.94800) },
			{ "Body_TrimGloss", v(0.85947, -0.01430, -0.03573), v(0.03820, 0.03303, 0.23167) },
			{ "SeeThrough_Lens", v(0.00000, -0.25140, -0.04533), v(1.62160, 0.50240, 4.26860) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.19615, 0.49973), v(1.81140, 1.42270, 3.07953), { 159, 89, 52 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(-0.00200, 0.23975, 0.57689), v(1.34600, 1.32950, 2.75622), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Gloss", "Body_Cabin_Gloss", "", v(0.18363, 0.01021, -0.32353), v(0.67875, 0.41041, 0.40706), { 46, 47, 50 }, "CL_CabinCarbon", "Gloss" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.37000, 0.21000, -0.60500), v(0.31300, 0.12277, 0.02834), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(-0.44650, 0.19263, -0.59038), v(0.00330, 0.04260, 0.01042), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.29350, 0.19263, -0.59038), v(0.00330, 0.04260, 0.01042), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(-0.42690, 0.18175, -0.59207), v(0.00240, 0.01467, 0.00381), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.46904, 0.09343, -0.44366), v(0.10112, 0.02689, 0.03423), { 24, 24, 26 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.42000, 0.09957, -0.45344) },
			{ "GearLever", "GearLever", "", v(0.01000, -0.13844, -0.27611), v(0.06018, 0.08412, 0.08740), { 176, 177, 180 }, "CL_CabinLeather", "GearLever", "Lever", v(0.01000, -0.21050, -0.27600) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(-0.11140, -0.15565, -0.17342), v(0.02220, 0.07242, 0.19175), { 150, 151, 154 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(-0.11150, -0.18190, -0.08040) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.40471, -0.24684, -0.78048), v(0.10644, 0.25988, 0.15521), { 176, 178, 182 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.40500, -0.12000, -0.85000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.25471, -0.28466, -0.78738), v(0.04531, 0.27396, 0.14193), { 176, 178, 182 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.25500, -0.15000, -0.85000) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.21650, 0.52250), v(1.62000, 1.38300, 2.85500), { 46, 47, 49 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Wheel", "SteeringWheel_t24_Leather", "", v(-0.37000, 0.16133, -0.39701), v(0.29634, 0.33441, 0.17534), { 46, 46, 49 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t24_Pad", "", v(-0.37000, 0.16582, -0.38825), v(0.38351, 0.28471, 0.13674), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_PaddleL", "Body_Cabin_PaddleL", "", v(-0.49351, 0.17974, -0.44282), v(0.04257, 0.04026, 0.02292), { 206, 207, 210 }, "CL_CabinMetal", "PaddleL", "PaddleL", v(-0.47427, 0.17519, -0.44163) },
			{ "Cabin_PaddleR", "Body_Cabin_PaddleR", "", v(-0.24661, 0.17974, -0.44282), v(0.04233, 0.04026, 0.02292), { 206, 207, 210 }, "CL_CabinMetal", "PaddleR", "PaddleR", v(-0.26573, 0.17519, -0.44154) },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.68438, -0.10650, -0.38500), v(0.13525, 0.74700, 0.94600), { 47, 47, 49 }, "CL_CabinLeather", "Leather" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.73395, -0.00788, -0.35204), v(0.16391, 0.82559, 0.77208), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.70572, 0.15952, 0.58222), v(0.15012, 1.27904, 0.78445), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.68438, -0.10650, -0.38500), v(0.13525, 0.74700, 0.94600), { 47, 47, 49 }, "CL_CabinLeather", "Leather" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.73466, -0.00788, -0.35204), v(0.16250, 0.82559, 0.77208), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.69963, 0.15952, 0.58222), v(0.13793, 1.27904, 0.78445), { 255, 255, 255 }, "", "Detail" },
		},
	},
	bnw_m3_f80 = {
		model = 119153578016671,
		pic = { c = 105053431142418, r = 115112064302619, m = 116969617111966 },
		old = {  },
		cover = {  },
		mirror = v(0.00000, 0.49800, -0.39000),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Carbon", v(0.00000, 0.63197, 0.40390), v(1.13983, 0.13323, 1.42020) },
			{ "Body_Chrome", v(0.00007, -0.15660, -1.63417), v(1.79637, 0.17783, 1.36807) },
			{ "Body_Exhaust", v(0.00000, -0.39340, 2.19640), v(0.81580, 0.09180, 0.20120) },
			{ "Body_Grille", v(-0.00067, -0.43677, -2.14457), v(1.48973, 0.19383, 0.23860) },
			{ "Body_Trim", v(0.00007, -0.18477, -0.00543), v(1.81740, 0.85557, 4.61137) },
			{ "SeeThrough_Window", v(-0.70960, 0.41510, 0.77733), v(0.17290, 0.35947, 0.89000) },
			{ "Body_Chrome", v(-0.89307, 0.09640, 0.13190), v(0.00450, 0.01447, 0.01457) },
			{ "Body_Trim", v(-0.88147, 0.26507, -0.55543), v(0.22700, 0.13407, 0.17260) },
			{ "SeeThrough_Window", v(-0.71030, 0.39230, -0.12760), v(0.17500, 0.38953, 0.74943) },
			{ "SeeThrough_Window", v(0.70960, 0.41510, 0.77733), v(0.17290, 0.35947, 0.89000) },
			{ "Body_Chrome", v(0.89307, 0.09640, 0.13190), v(0.00450, 0.01447, 0.01457) },
			{ "Body_Trim", v(0.88157, 0.26487, -0.55543), v(0.22703, 0.13443, 0.17263) },
			{ "SeeThrough_Window", v(0.71030, 0.39230, -0.12760), v(0.17500, 0.38953, 0.74943) },
			{ "SeeThrough_Window", v(-0.00000, 0.39260, 0.41237), v(1.44610, 0.46070, 2.88603) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00081, 0.06530, 0.28276), v(1.71682, 1.15286, 3.15933), { 52, 52, 56 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.03838, 0.24934), v(1.65600, 1.00685, 2.20122), { 128, 128, 131 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.07336, 0.06228), v(1.54200, 1.07521, 1.91216), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.36550, 0.17499, -0.66611), v(0.35200, 0.11985, 0.02767), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(-0.44031, 0.17245, -0.66070), v(0.04424, 0.02626, 0.00736), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.31631, 0.17245, -0.66070), v(0.04424, 0.02626, 0.00736), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(-0.50925, 0.15412, -0.65647), v(0.02150, 0.00207, 0.00177), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_oil", "Needle_oil", "", v(-0.23525, 0.15412, -0.65647), v(0.02150, 0.00207, 0.00177), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t21_Leather", "", v(-0.36600, 0.14500, -0.40500), v(0.37209, 0.35037, 0.15715), { 150, 150, 156 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_WheelPic", "SteeringWheel_t21_Pic", "", v(-0.36598, 0.07103, -0.37434), v(0.29247, 0.16942, 0.10246), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.47700, 0.14507, -0.48816), v(0.12200, 0.04526, 0.02977), { 196, 197, 194 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.41600, 0.13285, -0.49246) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(-0.25500, 0.14507, -0.48708), v(0.12200, 0.04526, 0.03192), { 196, 197, 194 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(-0.31600, 0.13285, -0.49246) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.21602, -0.27231, -0.78312), v(0.05594, 0.27695, 0.20321), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.22200, -0.13600, -0.88000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.35200, -0.20003, -0.79406), v(0.06619, 0.17389, 0.14074), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.34200, -0.11600, -0.86000) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(-0.47000, -0.20003, -0.79406), v(0.06619, 0.17389, 0.14074), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalClutch", v(-0.46000, -0.11600, -0.86000) },
			{ "GearLever", "GearLever", "", v(-0.00760, -0.01526, -0.30936), v(0.04640, 0.11643, 0.04689), { 226, 228, 226 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00800, -0.10347, -0.31580) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(-0.08849, -0.05476, -0.07733), v(0.02743, 0.09731, 0.12495), { 128, 128, 131 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(-0.08744, -0.08937, -0.02037) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.09519, 0.40500), v(1.53800, 1.14250, 2.86600), { 54, 54, 57 }, "CL_CabinSuede", "Suede" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.76935, -0.00779, -0.31046), v(0.17987, 0.66043, 1.08308), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.75965, -0.03625, 0.79252), v(0.14871, 0.60350, 0.88604), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.76935, -0.00779, -0.31046), v(0.17987, 0.66043, 1.08308), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.75969, -0.03625, 0.79252), v(0.14861, 0.60350, 0.88604), { 255, 255, 255 }, "", "Detail" },
		},
	},
	bnw_m4_f82 = {
		model = 88008361015309,
		pic = { c = 103034178756162, r = 101896289673716, m = 136561133384026 },
		old = { "Body_Cabin", "Body_CabinCarbon", "Body_CabinTile", "Body_ScreenLit", "SteeringWheel_t21" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.46800, -0.43000),
		ref = { -- parts that stay: name, middle from the root, size
			{ "SeeThrough_Window", v(0.80000, 0.40333, -0.01667), v(0.42000, 0.38667, 1.07000) },
			{ "SeeThrough_Window", v(-0.78333, 0.40333, -0.19667), v(0.45667, 0.38667, 1.43000) },
			{ "Body_Chrome", v(-0.00000, -0.24000, -0.00667), v(1.79667, 0.37667, 4.62333) },
			{ "Body_Exhaust", v(0.00000, -0.37667, 2.19000), v(0.79333, 0.09000, 0.21000) },
			{ "Body_Grille", v(0.00000, -0.42000, -2.14000), v(1.48667, 0.19000, 0.23000) },
			{ "SeeThrough_Lens_Clear", v(-0.00000, 0.02333, 0.01000), v(1.67000, 0.41000, 4.40667) },
			{ "SeeThrough_Lens_Red", v(0.00000, 0.15667, 2.03667), v(1.58333, 0.17667, 0.36333) },
			{ "SeeThrough_Window", v(0.00000, 0.38000, 0.64000), v(1.49000, 0.41000, 3.13667) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.05469, 0.53906), v(1.60000, 1.11165, 3.16022), { 196, 84, 74 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Gloss", "Body_Cabin_Gloss", "", v(-0.05150, 0.05189, -0.38724), v(1.07299, 0.34862, 0.54613), { 74, 76, 82 }, "CL_CabinCarbon", "Gloss" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00051, 0.06659, 0.14155), v(1.49337, 1.02967, 2.07070), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.36550, 0.19099, -0.66611), v(0.35200, 0.11985, 0.02767), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(-0.44031, 0.18845, -0.66070), v(0.04424, 0.02626, 0.00736), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.31631, 0.18845, -0.66070), v(0.04424, 0.02626, 0.00736), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(-0.50925, 0.17012, -0.65647), v(0.02150, 0.00207, 0.00177), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_oil", "Needle_oil", "", v(-0.23525, 0.17012, -0.65647), v(0.02150, 0.00207, 0.00177), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t21_Leather", "", v(-0.36600, 0.16100, -0.40500), v(0.37339, 0.35037, 0.15715), { 150, 150, 156 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_WheelPic", "SteeringWheel_t21_Pic", "", v(-0.36600, 0.08703, -0.37409), v(0.29243, 0.16942, 0.10196), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.47700, 0.16107, -0.48816), v(0.12200, 0.04526, 0.02977), { 196, 197, 194 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.41600, 0.14885, -0.49245) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(-0.25500, 0.16107, -0.48708), v(0.12200, 0.04526, 0.03192), { 196, 197, 194 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(-0.31600, 0.14885, -0.49245) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.21602, -0.25631, -0.78312), v(0.05594, 0.27695, 0.20321), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.22200, -0.12000, -0.88000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.35200, -0.18403, -0.79406), v(0.06619, 0.17389, 0.14074), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.34200, -0.10000, -0.86000) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(-0.47000, -0.18403, -0.79406), v(0.06619, 0.17389, 0.14074), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalClutch", v(-0.46000, -0.10000, -0.86000) },
			{ "GearLever", "GearLever", "", v(-0.00800, 0.00074, -0.30912), v(0.04800, 0.11643, 0.04833), { 226, 228, 226 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00800, -0.08747, -0.31614) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(-0.08913, -0.03876, -0.07669), v(0.02871, 0.09731, 0.12622), { 150, 66, 56 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(-0.08752, -0.07167, -0.01900) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.07554, 0.35900), v(1.51516, 1.08489, 2.77800), { 64, 64, 68 }, "CL_CabinSuede", "Suede" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.71413, 0.03125, -0.20623), v(0.14700, 0.67451, 1.40046), { 212, 128, 108 }, "CL_CabinLeather", "Leather" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68718, 0.13401, -0.20574), v(0.10766, 0.43815, 1.14099), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.71413, 0.03125, -0.20550), v(0.14700, 0.67451, 1.39900), { 212, 128, 108 }, "CL_CabinLeather", "Leather" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.68718, 0.13402, -0.20597), v(0.10768, 0.43814, 1.14108), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.04500, -0.25352), v(1.85132, 1.29394, 3.31271), { 5, 5, 5 }, "", "Cover" },
		},
	},
	lexis_lfa = {
		model = 133259820565902,
		pic = { c = 105050589195043, r = 100264738936965, m = 72178467856028 },
		old = { "Body_Belt", "Body_Cabin_p1", "Body_Cabin_p2", "Body_Cabin_p3", "Body_Cabin_p4", "SteeringWheel_t20", "SteeringWheel_t20.001", "SteeringWheel_t20.002", "SteeringWheel_t20.003", "Body_CabinStalk", "Body_CabinStalk.001", "Body_CabinStalk.002", "Body_Cabin_p1_Fix6" },
		cover = {  },
		mirror = v(-0.00400, 0.43100, -0.10800),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille", v(-0.00000, -0.14333, 1.96667), v(1.58333, 0.55000, 0.15667) },
			{ "Body_Lamp", v(-0.00000, -0.02667, 0.04333), v(1.81667, 0.57333, 4.25333) },
			{ "Body_Trim_p1", v(0.00000, -0.12000, -1.37333), v(1.83333, 0.86333, 1.76667) },
			{ "Body_Trim_p2", v(0.00000, 0.05000, 0.75000), v(1.83000, 0.96000, 2.67667) },
			{ "Body_Trim_p3", v(0.39333, -0.08667, 2.04333), v(0.90000, 0.73000, 0.43000) },
			{ "Body_Trim_p4", v(-0.39667, -0.08667, 2.04333), v(0.89000, 0.73000, 0.43000) },
			{ "SeeThrough_Window", v(-0.00000, 0.10333, 0.04333), v(1.69333, 0.83000, 4.25333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "DialRing", "Body_Cabin_DialRing", "", v(-0.39078, 0.14272, -0.29728), v(0.13013, 0.12900, 0.02493), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_DialFace", "Body_Cabin_DialFace", "", v(-0.39100, 0.14346, -0.29480), v(0.10660, 0.10554, 0.01502), { 255, 255, 255 }, "", "Dials" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.38753, 0.14243, -0.30211), v(0.18847, 0.13914, 0.01978), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.39100, 0.11782, -0.28686), v(0.00200, 0.03478, 0.00582), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.53886, 0.08093, -0.17332), v(0.07531, 0.09115, 0.05573), { 22, 22, 24 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.50520, 0.08093, -0.17780) },
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00465, 0.05037, 0.44844), v(1.55857, 0.94125, 2.76558), { 24, 24, 26 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00429, 0.04660, 0.55314), v(1.54067, 0.92893, 2.50442), { 255, 255, 255 }, "", "Detail" },
			{ "WheelMetal", "SteeringWheel_t20_Metal", "", v(-0.38735, 0.05103, -0.05026), v(0.25136, 0.19596, 0.08983), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Wheel", "SteeringWheel_t20_Leather", "", v(-0.38735, 0.08574, -0.08101), v(0.39580, 0.26537, 0.13820), { 212, 214, 218 }, "CL_CabinLeather", "Wheel" },
			{ "PaddleL", "Body_Cabin_PaddleL", "", v(-0.49509, 0.12746, -0.12222), v(0.09503, 0.17336, 0.06907), { 255, 255, 255 }, "", "Detail", "PaddleL", v(-0.44854, 0.09499, -0.15212) },
			{ "PaddleR", "Body_Cabin_PaddleR", "", v(-0.27961, 0.12746, -0.12222), v(0.09503, 0.17336, 0.06906), { 255, 255, 255 }, "", "Detail", "PaddleR", v(-0.32616, 0.09499, -0.15211) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(-0.23294, 0.06887, -0.17670), v(0.07556, 0.08076, 0.04572), { 22, 22, 24 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(-0.26678, 0.06887, -0.18099) },
			{ "Cabin_Pad", "SteeringWheel_t20_Rim", "", v(-0.38735, 0.11178, -0.07908), v(0.36735, 0.35242, 0.15034), { 255, 255, 255 }, "", "Detail" },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.27712, -0.26276, -0.66631), v(0.07307, 0.24249, 0.26401), { 150, 151, 154 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.30236, -0.14537, -0.74367) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.33983, -0.28892, -0.68255), v(0.06373, 0.25595, 0.01469), { 150, 151, 154 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.32544, -0.16458, -0.68346) },
			{ "Mirror_In", "Body_Mirror", "", v(-0.00400, 0.43100, -0.10800), v(0.20600, 0.04678, 0.04950), { 255, 255, 255 }, "", "Mirror_In" },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.01576, -0.02447), v(1.63073, 0.86984, 1.60078), { 198, 30, 34 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(-0.00003, -0.28060, -0.22869), v(1.44469, 0.29152, 1.41095), { 129, 17, 19 }, "CL_CabinCarpet", "Carpet" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(-0.00008, 0.06826, 0.51238), v(1.48214, 0.97684, 2.58974), { 42, 42, 45 }, "CL_CabinSuede", "Suede" },
		},
	},
	lexis_lfa_circuit = {
		model = 109671688252920,
		pic = { c = 105050589195043, r = 100264738936965, m = 72178467856028 },
		old = { "Body_Belt", "Body_Cabin_p1", "Body_Cabin_p2", "Body_Cabin_p3", "Body_Cabin_p4", "SteeringWheel_t20", "SteeringWheel_t20.001", "SteeringWheel_t20.002", "SteeringWheel_t20.003", "Body_Cabin_p1_Fix5", "Body_CabinStalk", "SteeringWheel_t20_Fix15", "SteeringWheel_t20_Fix16", "SteeringWheel_t20_Fix17", "SteeringWheel_t20_Fix18" },
		cover = {  },
		mirror = v(-0.00400, 0.43360, -0.10160),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille", v(-0.00000, -0.14333, 1.97333), v(1.58333, 0.55000, 0.15667) },
			{ "Body_Lamp", v(-0.00000, -0.02333, 0.05000), v(1.81667, 0.57333, 4.25333) },
			{ "Body_Trim_p1", v(0.00000, -0.14333, -1.41333), v(1.81333, 0.82667, 1.67667) },
			{ "Body_Trim_p2", v(-0.00000, -0.03000, 0.74667), v(2.04000, 1.12667, 2.69333) },
			{ "Body_Trim_p3", v(0.40000, -0.08333, 2.05000), v(0.89000, 0.73000, 0.43000) },
			{ "Body_Trim_p4", v(-0.40000, -0.08333, 2.05000), v(0.89000, 0.73000, 0.43000) },
			{ "SeeThrough_Window", v(-0.00000, 0.10333, 0.05000), v(1.69333, 0.83000, 4.25333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "DialRing", "Body_Cabin_DialRing", "", v(-0.39078, 0.14532, -0.29088), v(0.13013, 0.12900, 0.02493), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_DialFace", "Body_Cabin_DialFace", "", v(-0.39100, 0.14606, -0.28840), v(0.10660, 0.10554, 0.01502), { 255, 255, 255 }, "", "Dials" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.38753, 0.14503, -0.29571), v(0.18847, 0.13914, 0.01978), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.39100, 0.12042, -0.28046), v(0.00200, 0.03478, 0.00582), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.53886, 0.08353, -0.16692), v(0.07531, 0.09115, 0.05573), { 22, 22, 24 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.50520, 0.08353, -0.17140) },
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00470, 0.05297, 0.45484), v(1.54589, 0.94125, 2.76558), { 24, 24, 26 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00276, 0.04920, 0.55900), v(1.54373, 0.92893, 2.50550), { 255, 255, 255 }, "", "Detail" },
			{ "WheelMetal", "SteeringWheel_t20_Metal", "", v(-0.38735, 0.05363, -0.04386), v(0.25136, 0.19596, 0.08983), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Wheel", "SteeringWheel_t20_Leather", "", v(-0.38735, 0.08834, -0.07461), v(0.39580, 0.26537, 0.13820), { 212, 214, 218 }, "CL_CabinLeather", "Wheel" },
			{ "PaddleL", "Body_Cabin_PaddleL", "", v(-0.49509, 0.13006, -0.11582), v(0.09503, 0.17336, 0.06907), { 255, 255, 255 }, "", "Detail", "PaddleL", v(-0.44854, 0.09759, -0.14572) },
			{ "PaddleR", "Body_Cabin_PaddleR", "", v(-0.27961, 0.13006, -0.11582), v(0.09503, 0.17336, 0.06906), { 255, 255, 255 }, "", "Detail", "PaddleR", v(-0.32616, 0.09759, -0.14571) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(-0.23294, 0.07147, -0.17030), v(0.07556, 0.08076, 0.04572), { 22, 22, 24 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(-0.26678, 0.07147, -0.17459) },
			{ "Cabin_Pad", "SteeringWheel_t20_Rim", "", v(-0.38735, 0.11438, -0.07268), v(0.36735, 0.35242, 0.15034), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00345, 0.07086, 0.49760), v(1.61219, 0.97684, 2.63211), { 49, 49, 53 }, "CL_CabinSuede", "Suede" },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.27712, -0.25616, -0.64991), v(0.07307, 0.24249, 0.26401), { 150, 151, 154 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.30236, -0.13877, -0.72727) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.33983, -0.28632, -0.67615), v(0.06373, 0.25595, 0.01469), { 150, 151, 154 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.32544, -0.16198, -0.67706) },
			{ "Mirror_In", "Body_Mirror", "", v(-0.00400, 0.43360, -0.10160), v(0.20600, 0.04678, 0.04950), { 255, 255, 255 }, "", "Mirror_In" },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, -0.12130, 0.12315), v(1.36458, 0.59051, 0.75860), { 188, 50, 26 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(-0.00008, -0.27800, -0.22229), v(1.44459, 0.29152, 1.41095), { 24, 24, 26 }, "CL_CabinCarpet", "Carpet" },
		},
	},
	lexis_lx570 = {
		model = 92228721894624,
		pic = { c = 108185139691393, r = 94821141259697, m = 107037529502800 },
		old = {  },
		cover = {  },
		mirror = v(0.00000, 0.66000, -0.45500),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille", v(0.00380, -0.18540, -2.39037), v(1.20920, 0.51277, 0.31333) },
			{ "Body_Paint_p1", v(0.00380, 0.04830, -0.68527), v(2.00333, 1.50443, 3.53510) },
			{ "Body_Paint_p2", v(0.00380, 0.12090, 0.66537), v(1.99313, 1.63543, 3.28950) },
			{ "Body_Paint_p3", v(0.00380, 0.10480, 2.10193), v(1.98620, 1.49340, 0.91453) },
			{ "Body_Trim_p1", v(0.00380, 0.08250, -1.14933), v(1.99390, 1.57130, 2.80067) },
			{ "Body_Trim_p2", v(0.00380, 0.09623, 0.45933), v(1.98490, 1.54877, 3.11927) },
			{ "Body_Trim_p3", v(0.00380, 0.03530, 1.81440), v(1.97940, 1.57213, 1.46173) },
			{ "SeeThrough_Lens_Clear", v(0.00380, -0.08087, 0.01410), v(1.85967, 0.85143, 4.93463) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00351, 0.19350, 0.65168), v(1.70718, 1.34700, 3.72483), { 208, 201, 191 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.19700, 0.79753), v(1.38000, 1.33400, 3.05494), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(-0.38500, 0.20900, -0.61646), v(0.36000, 0.12058, 0.03076), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(-0.32391, 0.19835, -0.60286), v(0.03160, 0.02891, 0.00716), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(-0.47332, 0.20059, -0.60337), v(0.02557, 0.02343, 0.00589), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(-0.24055, 0.18299, -0.60369), v(0.00996, 0.01186, 0.00309), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(-0.49009, 0.13269, -0.46519), v(0.10916, 0.03756, 0.02471), { 26, 25, 24 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(-0.43700, 0.12111, -0.46971) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(-0.27991, 0.13269, -0.46519), v(0.10916, 0.03756, 0.02471), { 26, 25, 24 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(-0.33300, 0.12111, -0.46971) },
			{ "GearLever", "GearLever", "", v(-0.05200, 0.00016, -0.24925), v(0.04550, 0.09026, 0.07059), { 138, 136, 132 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.05200, -0.07497, -0.23769) },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(0.00000, 0.19550, 0.71200), v(1.61200, 1.34100, 3.27400), { 208, 201, 191 }, "CL_CabinCarpet", "Carpet" },
			{ "Pedal_Brake", "Pedal_Brake", "", v(-0.40500, -0.24810, -0.79849), v(0.11000, 0.24264, 0.15910), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalBrake", v(-0.40500, -0.13000, -0.87000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(-0.26000, -0.28588, -0.80610), v(0.05200, 0.27618, 0.14455), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalGas", v(-0.26000, -0.15000, -0.87000) },
			{ "Cabin_Wheel", "SteeringWheel_t24_Leather", "", v(-0.38500, 0.11168, -0.39596), v(0.38560, 0.27519, 0.17744), { 214, 215, 214 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t24_Rim", "", v(-0.38500, 0.15526, -0.39727), v(0.33392, 0.34131, 0.17096), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_PaddleL", "Body_Cabin_PaddleL", "", v(-0.50871, 0.17981, -0.44827), v(0.04999, 0.03629, 0.02001), { 132, 131, 128 }, "CL_CabinMetal", "PaddleL", "PaddleL", v(-0.48743, 0.17765, -0.44905) },
			{ "Cabin_PaddleR", "Body_Cabin_PaddleR", "", v(-0.26129, 0.17981, -0.44827), v(0.04999, 0.03629, 0.02001), { 132, 131, 128 }, "CL_CabinMetal", "PaddleR", "PaddleR", v(-0.28256, 0.17765, -0.44905) },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.78092, 0.03025, -0.37730), v(0.24076, 1.01383, 1.09650), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.77941, -0.05876, 0.65724), v(0.25081, 0.83848, 1.02387), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.78515, -0.09267, -0.38518), v(0.24845, 0.76688, 1.08039), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.78314, -0.07829, 0.65209), v(0.25828, 0.79941, 1.01324), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.70442, -0.09369, -0.42250), v(0.07916, 0.76861, 0.96500), { 157, 53, 41 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.70442, -0.09369, -0.42250), v(0.07916, 0.76861, 0.96500), { 157, 53, 41 }, "CL_CabinLeatherSoft", "Leather" },
		},
	},
	nisun_350z = {
		model = 115672499192315,
		pic = { c = 124235577480118, r = 86958250289355, m = 76844386879154 },
		old = { "Body_Cabin", "Body_Cabin2", "Body_Leather", "Body_Leather2", "Body_Grille", "SteeringWheel_t11", "SteeringWheel_t11.001" },
		cover = { Body_JambCover = true, Body_JambCover2 = true },
		mirror = v(0.01300, 0.50100, -0.20500),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.81000, -0.08333, -0.09333), v(0.13000, 0.64667, 1.17000) },
			{ "Body_Paint", v(0.80333, 0.00000, 0.00333), v(0.31667, 0.81667, 1.36333) },
			{ "SeeThrough_Window", v(0.69333, 0.42333, 0.16667), v(0.14000, 0.30667, 0.92333) },
			{ "Body_Trim", v(0.80000, 0.37667, 0.05000), v(0.31000, 0.28000, 1.33667) },
			{ "SeeThrough_Window", v(-0.67667, 0.42333, 0.16667), v(0.17333, 0.30667, 0.92333) },
			{ "Body_Trim", v(-0.76000, 0.37667, 0.03333), v(0.23000, 0.28000, 1.30333) },
			{ "Body_Base", v(-0.81333, -0.08333, -0.09333), v(0.12333, 0.64333, 1.17000) },
			{ "Body_Paint", v(-0.80333, 0.00000, 0.00333), v(0.31667, 0.81667, 1.36333) },
			{ "Body_Base", v(-0.00000, -0.12333, -0.01667), v(1.76667, 0.75667, 4.13333) },
			{ "Body_Base2", v(-0.00000, -0.00667, -1.35667), v(1.33667, 0.02000, 0.09000) },
			{ "Body_Lamp", v(-0.00000, 0.21000, 0.05667), v(1.52667, 0.67333, 4.11000) },
			{ "Body_Paint", v(-0.00000, 0.07333, 0.00000), v(1.80000, 1.18333, 4.29667) },
			{ "Body_Paint_Cover", v(-0.00000, -0.04000, -2.08333), v(0.13667, 0.09667, 0.09333) },
			{ "Body_Trim", v(-0.00000, 0.03667, -0.00667), v(1.78000, 1.11000, 4.22000) },
			{ "SeeThrough_Lens_Red", v(-0.00000, 0.17667, 1.73667), v(1.41333, 0.19333, 0.63667) },
			{ "SeeThrough_Window", v(-0.00000, 0.26000, -0.23333), v(1.52667, 0.66000, 3.53000) },
			{ "SeeThrough_Window2", v(-0.00000, 0.42000, 0.36667), v(1.48667, 0.38667, 2.39000) },
			{ "SeeThrough_Window3", v(-0.00000, 0.41333, -0.45667), v(1.48667, 0.38333, 0.74333) },
			{ "SeeThrough_Window4", v(-0.00000, 0.58333, 0.80667), v(0.03667, 0.02667, 0.04000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00000, 0.09027, 0.02064), v(1.62000, 0.99454, 3.30225), { 176, 178, 181 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.04927, 0.11913, 0.42844), v(1.19455, 0.87214, 1.94311), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.22082, 0.24127, -0.45718), v(0.66616, 0.12929, 0.13487), { 255, 255, 255 }, "", "Dials" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(-0.00000, 0.08298, 0.60648), v(1.52098, 1.03857, 2.79539), { 112, 109, 106 }, "CL_CabinSuede", "Suede" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.38232, 0.22887, -0.39684), v(0.04450, 0.03171, 0.00730), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_speed", "Needle_speed", "", v(0.49827, 0.21208, -0.39358), v(0.03720, 0.02757, 0.00649), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.26676, 0.21523, -0.39419), v(0.01881, 0.01705, 0.00445), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.30075, 0.21473, -0.39410), v(0.01743, 0.01843, 0.00472), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_volt", "Needle_volt", "", v(-0.09188, 0.27229, -0.49190), v(0.02389, 0.01486, 0.00663), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_oilBar", "Needle_oilBar", "", v(-0.01438, 0.27229, -0.51240), v(0.02389, 0.01486, 0.00663), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.28478, 0.18320, -0.28942), v(0.13211, 0.03200, 0.02714), { 186, 188, 190 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.35000, 0.17204, -0.29733) },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.51522, 0.18320, -0.28942), v(0.13211, 0.03200, 0.02714), { 186, 188, 190 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.45000, 0.17204, -0.29733) },
			{ "Cabin_Wheel", "SteeringWheel_t11_Leather", "", v(0.40000, 0.18300, -0.24121), v(0.36110, 0.35447, 0.13902), { 186, 188, 190 }, "CL_CabinLeather", "Wheel" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.05658, -0.13593), v(0.05040, 0.09667, 0.05442), { 186, 188, 190 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00000, -0.13492, -0.13721) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(-0.09000, -0.12239, 0.08802), v(0.02650, 0.08608, 0.21201), { 186, 188, 190 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(-0.08246, -0.15800, 0.19150) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.31800, -0.18682, -0.65994), v(0.06190, 0.16628, 0.09723), { 176, 178, 181 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.31800, -0.10500, -0.70000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.40800, -0.18462, -0.65691), v(0.06784, 0.16268, 0.10316), { 176, 178, 181 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.40800, -0.10500, -0.70000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.50482, -0.21546, -0.65596), v(0.05404, 0.22195, 0.10536), { 176, 178, 181 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.50500, -0.10500, -0.70000) },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.72745, 0.02366, 0.05113), v(0.29637, 0.76784, 1.27625), { 186, 188, 190 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Handle", "Body_Cabin_Handle", "Door_R", v(0.62896, 0.14654, -0.13691), v(0.01805, 0.06487, 0.06717), { 186, 188, 190 }, "CL_CabinHard", "Handle" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.73137, 0.00476, 0.02682), v(0.30420, 0.80562, 1.32486), { 186, 188, 190 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Handle", "Body_Cabin_Handle", "Door_L", v(-0.62896, 0.14654, -0.13691), v(0.01804, 0.06487, 0.06717), { 186, 188, 190 }, "CL_CabinHard", "Handle" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.07218, -0.39842), v(1.79568, 1.18123, 3.38864), { 5, 5, 5 }, "", "Cover" },
		},
	},
	nisun_gtr = {
		model = 139530473264141,
		pic = { c = 96936906896598, r = 85262753795608, m = 123705084001442 },
		old = { "Body_Cabin", "Body_ScreenLit", "SteeringWheel_t18", "SteeringWheel_t18.001" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.54000, -0.28400),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.83000, -0.08000, -0.14667), v(0.11333, 0.69333, 1.04333) },
			{ "Body_Base", v(-0.83000, -0.08000, -0.14667), v(0.11333, 0.69333, 1.04333) },
			{ "Body_Base", v(0.00000, -0.12667, -0.04000), v(1.87667, 0.89667, 4.49667) },
			{ "Body_Carbon", v(0.00000, 0.00000, 2.04000), v(1.41667, 0.91000, 0.51000) },
			{ "Body_Grille", v(0.04000, -0.08000, 0.01333), v(0.93000, 0.67333, 4.49333) },
			{ "Body_Lamp", v(0.00000, 0.06000, 0.06000), v(1.83000, 0.75333, 4.47333) },
			{ "Body_Plate", v(0.00000, -0.16000, -0.00333), v(0.30333, 0.34333, 4.62000) },
			{ "SeeThrough_Lens_Clear", v(0.00000, -0.04333, 0.06000), v(1.85000, 0.54667, 4.47333) },
			{ "SeeThrough_Lens_Red", v(0.00000, 0.26333, 2.12667), v(1.56000, 0.34667, 0.18667) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.09412, 0.26431), v(1.48705, 0.89534, 2.31138), { 138, 58, 62 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.13897, 0.22928), v(1.31906, 0.90505, 1.78500), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.02830, 0.14018, -0.25126), v(1.62268, 0.98746, 3.79288), { 70, 66, 62 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.37200, 0.22877, -0.46203), v(0.26642, 0.10957, 0.03773), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.29846, 0.21983, -0.45620), v(0.03454, 0.02603, 0.00996), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.35969, 0.22531, -0.45555), v(0.04054, 0.03631, 0.01350), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.44311, 0.21438, -0.45432), v(0.02539, 0.00936, 0.00422), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.47852, 0.23298, -0.46073), v(0.02505, 0.00259, 0.00189), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t18_Leather", "", v(0.37000, 0.20300, -0.22884), v(0.36998, 0.35261, 0.15747), { 150, 152, 154 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.49085, 0.21473, -0.31222), v(0.15688, 0.05493, 0.02611), { 196, 198, 198 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.41400, 0.19297, -0.31558) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.24915, 0.21473, -0.31222), v(0.15688, 0.05493, 0.02611), { 196, 198, 198 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.32600, 0.19297, -0.31558) },
			{ "Cabin_PaddleR", "Body_Cabin_PaddleR", "", v(0.46591, 0.21517, -0.27829), v(0.09582, 0.15864, 0.04622), { 176, 178, 184 }, "CL_CabinMetal", "PaddleR", "PaddleR", v(0.41950, 0.19603, -0.27933) },
			{ "Cabin_PaddleL", "Body_Cabin_PaddleL", "", v(0.27409, 0.21517, -0.27829), v(0.09582, 0.15864, 0.04622), { 176, 178, 184 }, "CL_CabinMetal", "PaddleL", "PaddleL", v(0.32050, 0.19603, -0.27933) },
			{ "GearLever", "GearLever", "", v(-0.00600, -0.02482, -0.13831), v(0.05400, 0.13056, 0.06794), { 138, 122, 126 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00600, -0.12010, -0.13503) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.07226, -0.03834, 0.05579), v(0.06435, 0.11030, 0.27415), { 150, 152, 156 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.07250, -0.04939, 0.18740) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.47800, -0.19015, -0.59267), v(0.05600, 0.20154, 0.15368), { 172, 174, 178 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.47800, -0.09000, -0.66000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.36200, -0.13039, -0.60004), v(0.09200, 0.18403, 0.13869), { 172, 174, 178 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.36200, -0.04000, -0.66000) },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(0.00000, 0.15050, 0.46536), v(1.45000, 1.00000, 2.38672), { 36, 36, 39 }, "CL_CabinCarpet", "Carpet" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.76418, -0.01173, -0.00762), v(0.30802, 0.87659, 1.34410), { 138, 43, 46 }, "CL_CabinLeather", "Leather" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.66060, 0.01222, -0.02346), v(0.10939, 0.54040, 0.95708), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.76418, -0.02442, -0.01787), v(0.30802, 0.85122, 1.32361), { 138, 43, 46 }, "CL_CabinLeather", "Leather" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.66060, 0.01207, -0.02346), v(0.10939, 0.54010, 0.95707), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.05583, 0.11801), v(1.88805, 1.26541, 3.33708), { 5, 5, 5 }, "", "Cover" },
		},
	},
	nisun_gtr_nismo = {
		model = 116881406544435,
		pic = { c = 103529321503497, r = 107974843514696, m = 85328202104582 },
		old = { "Body_Cabin", "Body_ScreenLit", "SteeringWheel_t18", "SteeringWheel_t18.001" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.54000, -0.28400),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.83000, -0.08000, -0.14667), v(0.11333, 0.69333, 1.04333) },
			{ "Body_Base", v(-0.83000, -0.08000, -0.14667), v(0.11333, 0.69333, 1.04333) },
			{ "Body_Base", v(0.00000, -0.12667, -0.04000), v(1.87667, 0.89667, 4.49667) },
			{ "Body_Carbon", v(0.00000, 0.00000, 2.04000), v(1.41667, 0.91000, 0.51000) },
			{ "Body_Grille", v(0.04000, -0.08000, 0.01333), v(0.93000, 0.67333, 4.49333) },
			{ "Body_Lamp", v(0.00000, 0.06000, 0.06000), v(1.83000, 0.75333, 4.47333) },
			{ "Body_Plate", v(0.00000, -0.16000, -0.00333), v(0.30333, 0.34333, 4.62000) },
			{ "SeeThrough_Lens_Clear", v(0.00000, -0.04333, 0.06000), v(1.85000, 0.54667, 4.47333) },
			{ "SeeThrough_Lens_Red", v(0.00000, 0.26333, 2.12667), v(1.56000, 0.34667, 0.18667) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.09473, 0.26431), v(1.48705, 0.89655, 2.31138), { 44, 44, 47 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.13897, 0.22640), v(1.31906, 0.90505, 1.79077), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.02830, 0.14018, -0.25126), v(1.62268, 0.98746, 3.79288), { 96, 66, 62 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.37200, 0.22877, -0.46203), v(0.26642, 0.10957, 0.03773), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.29846, 0.21983, -0.45620), v(0.03454, 0.02603, 0.00996), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.35969, 0.22531, -0.45555), v(0.04054, 0.03631, 0.01350), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.44311, 0.21438, -0.45432), v(0.02539, 0.00936, 0.00422), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.47852, 0.23298, -0.46073), v(0.02505, 0.00259, 0.00189), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.15050, 0.46536), v(1.45000, 1.00000, 2.38672), { 179, 67, 68 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Wheel", "SteeringWheel_t18_Leather", "", v(0.37000, 0.20300, -0.22889), v(0.36998, 0.35193, 0.15737), { 193, 152, 154 }, "CL_CabinSuede", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.49085, 0.21473, -0.31222), v(0.15688, 0.05493, 0.02611), { 196, 198, 198 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.41400, 0.19297, -0.31558) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.24915, 0.21473, -0.31222), v(0.15688, 0.05493, 0.02611), { 196, 198, 198 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.32600, 0.19297, -0.31558) },
			{ "Cabin_PaddleR", "Body_Cabin_PaddleR", "", v(0.46591, 0.21517, -0.27829), v(0.09582, 0.15864, 0.04622), { 98, 98, 102 }, "CL_CabinMetal", "PaddleR", "PaddleR", v(0.41950, 0.19603, -0.27933) },
			{ "Cabin_PaddleL", "Body_Cabin_PaddleL", "", v(0.27409, 0.21517, -0.27829), v(0.09582, 0.15864, 0.04622), { 98, 98, 102 }, "CL_CabinMetal", "PaddleL", "PaddleL", v(0.32050, 0.19603, -0.27933) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.07226, -0.03834, 0.05579), v(0.06435, 0.11030, 0.27415), { 150, 152, 156 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.07250, -0.04939, 0.18741) },
			{ "GearLever", "GearLever", "", v(-0.00600, -0.02666, -0.13740), v(0.05540, 0.12688, 0.05154), { 164, 93, 97 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00600, -0.12010, -0.13507) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.47800, -0.19015, -0.59267), v(0.05600, 0.20154, 0.15368), { 172, 174, 178 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.47800, -0.09000, -0.66000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.36200, -0.13039, -0.60004), v(0.09200, 0.18403, 0.13869), { 172, 174, 178 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.36200, -0.04000, -0.66000) },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.76418, -0.01173, -0.00762), v(0.30802, 0.87659, 1.34410), { 164, 43, 46 }, "CL_CabinLeather", "Leather" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.66060, 0.01222, -0.02346), v(0.10939, 0.54040, 0.95708), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.76418, -0.02442, -0.01787), v(0.30802, 0.85122, 1.32361), { 164, 43, 46 }, "CL_CabinLeather", "Leather" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.66060, 0.01207, -0.02346), v(0.10939, 0.54010, 0.95707), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.05583, 0.11801), v(1.88805, 1.26541, 3.33708), { 5, 5, 5 }, "", "Cover" },
		},
	},
	nisun_r34 = {
		model = 139316606826406,
		pic = { c = 115925120403374, r = 137409289524823, m = 134452546114325 },
		old = { "Body_CabinCloth", "Body_CabinDoor_p1", "Body_CabinDoor_p2", "Body_CabinMetal", "Body_CabinTrim", "Body_Cabin_p1", "Body_Cabin_p2", "Body_Carpet", "Body_Headliner", "Body_Leather", "SteeringWheel_t10", "SteeringWheel_t10.001" },
		cover = { Body_JambCover = true, Body_JambCover2 = true, Body_JambCover3 = true, Body_JambCover4 = true, Body_JambCover5 = true },
		mirror = v(0.00000, 0.49800, -0.34800),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.82333, 0.14667, 0.43333), v(0.00667, 0.02000, 0.02000) },
			{ "Body_Carbon_p1", v(0.82333, 0.29333, -0.54000), v(0.28667, 0.16667, 0.27000) },
			{ "SeeThrough_Window", v(0.66000, 0.39000, -0.11333), v(0.21667, 0.35333, 1.15667) },
			{ "Body_Carbon_p2", v(0.85667, 0.24000, 0.06667), v(0.23000, 0.22667, 0.98667) },
			{ "Body_Rubber", v(0.76333, 0.22667, -0.08667), v(0.04000, 0.04333, 1.23667) },
			{ "SeeThrough_Window", v(-0.66000, 0.39000, -0.07000), v(0.21667, 0.35333, 1.24333) },
			{ "Body_Rubber", v(-0.76333, 0.22667, -0.08667), v(0.04000, 0.04333, 1.23667) },
			{ "Body_Base", v(-0.82333, 0.14667, 0.43333), v(0.00667, 0.02000, 0.02000) },
			{ "Body_Carbon_p1", v(-0.82333, 0.29333, -0.54000), v(0.28667, 0.16667, 0.27000) },
			{ "Body_Carbon_p2", v(-0.85667, 0.24000, 0.06667), v(0.23000, 0.22667, 0.98667) },
			{ "Body_Base", v(-0.04333, -0.00667, -0.30000), v(1.26000, 0.82000, 3.81667) },
			{ "Body_Carbon_p1", v(-0.00000, -0.14667, -1.55000), v(1.83667, 0.81333, 1.44333) },
			{ "Body_Carbon_p2", v(-0.00000, 0.13000, 1.31667), v(1.51333, 0.96667, 1.91667) },
			{ "Body_Grille_p2", v(0.00000, 0.02667, -0.01667), v(1.51000, 1.11667, 4.25000) },
			{ "Body_Rubber", v(-0.00000, 0.41333, 0.33333), v(1.54333, 0.41000, 2.60667) },
			{ "Body_Trim", v(-0.04333, -0.12333, -0.01000), v(1.65667, 0.61667, 4.39000) },
			{ "SeeThrough_Window", v(0.00000, 0.41000, 0.33333), v(1.53667, 0.39667, 2.59000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00017, 0.08552, 0.30374), v(1.77355, 1.08578, 2.67888), { 112, 112, 111 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(-0.00000, 0.12386, 0.21705), v(1.39694, 0.92628, 1.63932), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.10809, 0.18000), v(1.57400, 1.05618, 1.96000), { 142, 142, 141 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.32670, 0.18430, -0.54443), v(0.29898, 0.09507, 0.03323), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.26243, 0.18333, -0.53975), v(0.03971, 0.02752, 0.01045), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_speed", "Needle_speed", "", v(0.36863, 0.18333, -0.53975), v(0.03971, 0.02752, 0.01045), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.20274, 0.15957, -0.53144), v(0.02776, 0.02203, 0.00853), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.45071, 0.15950, -0.53142), v(0.02705, 0.02285, 0.00882), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t17_Leather", "", v(0.32670, 0.12330, -0.38452), v(0.37506, 0.35919, 0.15591), { 188, 190, 194 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t17_Pad", "", v(0.32670, 0.09801, -0.38186), v(0.20310, 0.17782, 0.07100), { 92, 93, 96 }, "CL_CabinHard", "Pad" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.44057, 0.13116, -0.46387), v(0.13879, 0.05061, 0.02537), { 188, 190, 190 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.37270, 0.11112, -0.46787) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.21283, 0.13116, -0.46387), v(0.13879, 0.05061, 0.02537), { 188, 190, 190 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.28070, 0.11112, -0.46787) },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(-0.00087, -0.11413, 0.01754), v(0.21818, 0.09268, 0.63384), { 38, 38, 42 }, "CL_CabinLeather", "Leather" },
			{ "GearLever", "GearLever", "", v(-0.00326, -0.06760, -0.22508), v(0.04520, 0.11025, 0.05244), { 166, 167, 170 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00438, -0.15273, -0.23430) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.05962, -0.10571, -0.03547), v(0.06161, 0.12008, 0.23308), { 150, 40, 44 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.05940, -0.12849, 0.07570) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.55500, -0.22454, -0.70351), v(0.05600, 0.25003, 0.09026), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.55500, -0.10000, -0.73500) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.42500, -0.18456, -0.69685), v(0.07600, 0.20994, 0.07196), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.42500, -0.08000, -0.72000) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.31800, -0.18456, -0.69685), v(0.06600, 0.20994, 0.07196), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.31800, -0.08000, -0.72000) },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.71372, 0.00488, -0.13026), v(0.14543, 0.76976, 1.28349), { 55, 56, 60 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.68350, -0.10575, -0.14279), v(0.05946, 0.43750, 1.15842), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.71792, 0.00488, -0.13022), v(0.13771, 0.76976, 1.28356), { 55, 56, 60 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68623, -0.10575, -0.14279), v(0.05400, 0.43750, 1.15842), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(-0.00017, 0.06818, -0.03587), v(1.81697, 1.18906, 3.52719), { 5, 5, 5 }, "", "Cover" },
		},
	},
	pleiad_gc8 = {
		model = 126281166986528,
		pic = { c = 136069956022054, r = 87101812557099, m = 105218760881365 },
		old = { "Body_Cabin", "Body_CabinCloth", "Body_CabinRear", "Body_CabinStitch", "Body_CabinTrim", "Body_CabinGrille", "Body_Carpet", "Body_Leather", "SteeringWheel_t24", "SteeringWheel_t24.001", "SteeringWheel_t24.002", "SteeringWheel_t24.003", "SteeringWheel_t24.004" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.50100, -0.29000),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.00000, -0.19000, -0.01000), v(1.76333, 0.75000, 4.28667) },
			{ "Body_Grille", v(0.00000, -0.24667, -2.01000), v(0.82000, 0.35333, 0.05667) },
			{ "Body_Lamp", v(0.00000, -0.01000, 0.00333), v(1.73333, 0.59667, 4.18000) },
			{ "Body_Lamp2", v(0.00000, 0.11333, 1.94667), v(1.56000, 0.35000, 0.30000) },
			{ "SeeThrough_Lens_Clear", v(0.00000, -0.03333, 0.01333), v(1.56000, 0.26000, 4.16000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00000, 0.07033, 0.29341), v(1.54000, 1.14065, 2.65964), { 74, 74, 77 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00931, 0.10111, 0.30914), v(1.47764, 1.15147, 2.61282), { 168, 47, 50 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00063, 0.09114, 0.16769), v(1.38058, 1.03666, 1.75938), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.35660, 0.13844, -0.68478), v(0.29760, 0.09435, 0.03033), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.35051, 0.12944, -0.67527), v(0.02934, 0.03008, 0.01052), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_speed", "Needle_speed", "", v(0.45268, 0.12502, -0.67385), v(0.02721, 0.02540, 0.00902), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.22851, 0.13439, -0.67749), v(0.02102, 0.00202, 0.00150), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.27151, 0.13439, -0.67749), v(0.02102, 0.00202, 0.00150), { 255, 255, 255 }, "", "Needle" },
			{ "GearLever", "GearLever", "", v(0.00400, -0.10941, -0.33965), v(0.04560, 0.10611, 0.04622), { 188, 150, 152 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00400, -0.19247, -0.33635) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.04311, -0.17240, -0.16223), v(0.03212, 0.10830, 0.22348), { 126, 126, 124 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.04667, -0.21324, -0.05573) },
			{ "Cabin_Wheel", "SteeringWheel_t22_Leather", "", v(0.35330, 0.11400, -0.39789), v(0.37802, 0.35270, 0.16520), { 190, 110, 104 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.20071, 0.09532, -0.49161), v(0.14045, 0.04226, 0.06781), { 196, 197, 198 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.27069, 0.08018, -0.51923) },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.50838, 0.09532, -0.49131), v(0.13944, 0.04286, 0.06761), { 196, 197, 198 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.43866, 0.08008, -0.51903) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.33956, -0.21525, -0.84923), v(0.06200, 0.23072, 0.07887), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.33500, -0.10000, -0.88000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.47206, -0.21527, -0.84923), v(0.06200, 0.23067, 0.07887), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.47000, -0.10000, -0.88000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.58861, -0.25016, -0.83075), v(0.04600, 0.26212, 0.11572), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.58800, -0.12000, -0.88000) },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.73184, -0.07267, -0.17450), v(0.21493, 0.73501, 1.34541), { 44, 44, 47 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.72441, -0.06057, -0.19658), v(0.20007, 0.71080, 1.29072), { 45, 45, 49 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.68239, -0.13524, -0.22018), v(0.05399, 0.53167, 1.03703), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68241, -0.13519, -0.22018), v(0.05405, 0.53157, 1.03703), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.04990, -0.02727), v(1.75715, 1.22493, 3.24931), { 5, 5, 5 }, "", "Cover" },
		},
	},
	pleiad_gdb = {
		model = 130549326484247,
		pic = { c = 138810931504210, r = 118620658946736, m = 128749450635577 },
		old = { "Body_CabinCloth", "Body_CabinDash", "Body_CabinDetail", "Body_CabinLeather", "Body_CabinMetal", "Body_CabinPillar", "Body_CabinRoof", "Body_CabinSuede", "Body_CabinTrim", "Body_Carpet", "SteeringWheel_t22", "SteeringWheel_t22.001" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.52500, -0.31800),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(-0.79667, -0.08000, 0.61333), v(0.10000, 0.67667, 0.74667) },
			{ "Body_Base", v(-0.78000, -0.09333, -0.25333), v(0.13667, 0.65333, 1.07000) },
			{ "Body_Base", v(0.79667, -0.08000, 0.61333), v(0.10000, 0.67667, 0.74667) },
			{ "Body_Base", v(0.78000, -0.09333, -0.25333), v(0.13667, 0.65333, 1.07000) },
			{ "Body_Base", v(0.00000, -0.09667, 0.03000), v(1.72667, 0.91333, 4.31667) },
			{ "Body_Chrome", v(-0.35667, -0.42000, 1.69333), v(0.25333, 0.18667, 1.01000) },
			{ "Body_Engine", v(-0.00000, 0.00667, -0.00333), v(1.51000, 0.57000, 4.19333) },
			{ "Body_Exhaust", v(-0.36000, -0.41333, 2.03333), v(0.08667, 0.08667, 0.32000) },
			{ "Body_Grille", v(-0.00000, -0.12667, -2.10000), v(0.81000, 0.14000, 0.15667) },
			{ "Body_Lamp", v(-0.00000, 0.09000, 0.05667), v(1.56333, 0.49667, 4.28333) },
			{ "SeeThrough_Lens_Clear", v(-0.00000, 0.09333, 0.05333), v(1.57667, 0.49333, 4.28667) },
			{ "SeeThrough_Lens_Orange", v(-0.00000, -0.01333, -1.80000), v(1.50667, 0.08000, 0.11333) },
			{ "SeeThrough_Lens_Red", v(-0.00000, 0.16333, 1.98667), v(1.55000, 0.11333, 0.22333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.01754, 0.08783, 0.31830), v(1.47508, 1.20511, 2.73970), { 178, 176, 175 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.13545, 0.20197), v(1.30666, 1.10705, 1.89995), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.34800, 0.14333, -0.58231), v(0.27860, 0.10001, 0.05121), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.33547, 0.14505, -0.57647), v(0.03618, 0.02406, 0.01389), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_speed", "Needle_speed", "", v(0.43606, 0.12480, -0.56929), v(0.03209, 0.02077, 0.01207), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.23036, 0.13176, -0.57313), v(0.01863, 0.00977, 0.00600), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.26825, 0.12813, -0.57113), v(0.01705, 0.01207, 0.00727), { 255, 255, 255 }, "", "Needle" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.12572, -0.26324), v(0.04720, 0.09882, 0.04690), { 158, 160, 164 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00000, -0.20513, -0.26758) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.05191, -0.20549, -0.06640), v(0.03286, 0.07219, 0.15494), { 176, 152, 156 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.05128, -0.22811, 0.00663) },
			{ "Cabin_Wheel", "SteeringWheel_t22_Leather", "", v(0.35000, 0.14900, -0.30686), v(0.37310, 0.34748, 0.17110), { 176, 52, 55 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.47545, 0.14790, -0.38747), v(0.14158, 0.04039, 0.02235), { 120, 121, 124 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.40600, 0.13533, -0.38923) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.22455, 0.14790, -0.38747), v(0.14158, 0.04039, 0.02235), { 120, 121, 124 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.29400, 0.13533, -0.38923) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.23800, -0.21324, -0.69154), v(0.06377, 0.21722, 0.10422), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.23800, -0.10500, -0.73500) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.33500, -0.21063, -0.68904), v(0.06575, 0.21245, 0.10920), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.33500, -0.10500, -0.73500) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.43200, -0.25487, -0.70536), v(0.04597, 0.25073, 0.10793), { 168, 170, 174 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.43200, -0.13000, -0.74500) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.12964, 0.40657), v(1.44400, 1.14928, 2.51314), { 182, 180, 179 }, "CL_CabinSuede", "Suede" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.68409, 0.12265, -0.20466), v(0.24108, 1.04692, 1.10131), { 49, 49, 53 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.63682, -0.05075, -0.22695), v(0.09564, 0.47750, 0.86491), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.68391, 0.12254, -0.20466), v(0.24145, 1.04671, 1.10130), { 49, 49, 53 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.63682, -0.05075, -0.22695), v(0.09564, 0.47750, 0.86491), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.70720, 0.12163, 0.77197), v(0.29175, 1.05326, 0.99994), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.70903, 0.11782, 0.77197), v(0.28809, 1.04564, 0.99994), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(-0.00000, 0.06320, 0.06047), v(1.73762, 1.22173, 3.33791), { 5, 5, 5 }, "", "Cover" },
		},
	},
	pleiad_zc6 = {
		model = 78113990118224,
		pic = { c = 107039531245064, r = 77947073052947, m = 132196599396346 },
		old = { "Body_Cabin", "SteeringWheel_t17", "SteeringWheel_t17.001" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.41350, -0.14400),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Chrome", v(-0.88000, 0.01667, 0.55667), v(0.00333, 0.01667, 0.01667) },
			{ "Body_Base", v(0.00000, -0.21000, 0.00000), v(1.77333, 0.76000, 4.14000) },
			{ "Body_Chrome", v(0.05333, 0.28333, 0.93333), v(0.34667, 0.32333, 2.19000) },
			{ "Body_Exhaust", v(0.00000, -0.42333, 1.94667), v(1.00000, 0.09667, 0.18000) },
			{ "SeeThrough_Lens_Clear", v(0.00000, -0.14667, 0.06000), v(1.56333, 0.58667, 4.09667) },
			{ "SeeThrough_Lens_Orange", v(-0.00000, -0.03667, 0.03000), v(1.77000, 0.25333, 3.76667) },
			{ "SeeThrough_Lens_Red", v(-0.00000, -0.14667, 1.92000), v(1.53667, 0.56000, 0.37000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00000, 0.00439, 0.27926), v(1.65200, 0.99515, 2.39266), { 200, 117, 113 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.02285, 0.02316), v(1.48700, 0.89117, 1.61532), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.34300, 0.09887, -0.47597), v(0.28240, 0.12322, 0.03302), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.26977, 0.07091, -0.46537), v(0.02034, 0.02187, 0.00694), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.32680, 0.08267, -0.46852), v(0.02592, 0.02742, 0.00842), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.45490, 0.09611, -0.47212), v(0.01300, 0.00205, 0.00162), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.44160, 0.05810, -0.46193), v(0.00180, 0.01142, 0.00414), { 255, 255, 255 }, "", "Needle" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.09826, -0.19366), v(0.04800, 0.10414, 0.04767), { 182, 185, 189 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00000, -0.18033, -0.19602) },
			{ "Pedal_Handbrake", "Pedal_Handbrake", "", v(0.10870, -0.12205, -0.09832), v(0.04063, 0.08768, 0.15320), { 200, 198, 202 }, "CL_CabinHard", "Pedal", "Handbrake", v(0.10100, -0.15231, -0.02737) },
			{ "Cabin_Wheel", "SteeringWheel_t17_Leather", "", v(0.34300, 0.07900, -0.21602), v(0.36310, 0.34757, 0.15066), { 203, 206, 210 }, "CL_CabinLeather", "Wheel" },
			{ "Pedal_StalkTurn", "Pedal_StalkTurn", "", v(0.45608, 0.07055, -0.28060), v(0.12832, 0.03349, 0.02733), { 170, 171, 174 }, "CL_CabinHard", "Pedal", "StalkTurn", v(0.39300, 0.06076, -0.28617) },
			{ "Pedal_StalkWipe", "Pedal_StalkWipe", "", v(0.22992, 0.07055, -0.28060), v(0.12832, 0.03349, 0.02733), { 170, 171, 174 }, "CL_CabinHard", "Pedal", "StalkWipe", v(0.29300, 0.06076, -0.28617) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.29200, -0.22149, -0.66875), v(0.07400, 0.11327, 0.07895), { 150, 152, 155 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.29200, -0.16500, -0.70000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.38300, -0.21999, -0.66875), v(0.08000, 0.11028, 0.07895), { 150, 152, 155 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.38300, -0.16500, -0.70000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.47095, -0.26298, -0.68847), v(0.04969, 0.18755, 0.09682), { 150, 152, 155 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.47800, -0.17000, -0.72500) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00001, -0.00550, 0.30801), v(1.44065, 1.04882, 2.46976), { 34, 34, 37 }, "CL_CabinSuede", "Suede" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.74095, -0.00009, -0.00429), v(0.27970, 0.94502, 1.36192), { 200, 62, 66 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.66889, -0.11638, -0.02112), v(0.05404, 0.40884, 0.91937), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Pedal_Handle", "Pedal_Handle", "Door_R", v(0.67628, 0.07723, -0.17897), v(0.00839, 0.02008, 0.08735), { 206, 209, 213 }, "CL_CabinHard", "Pedal" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.74095, -0.00009, -0.00429), v(0.27970, 0.94502, 1.36192), { 200, 62, 66 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.66889, -0.11638, -0.02112), v(0.05404, 0.40884, 0.91937), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Pedal_Handle", "Pedal_Handle", "Door_L", v(-0.67628, 0.07723, -0.17897), v(0.00839, 0.02008, 0.08735), { 206, 209, 213 }, "CL_CabinHard", "Pedal" },
			{ "Cover", "Body_JambCover", "", v(0.00000, -0.01154, -0.21554), v(1.78305, 1.15395, 3.70643), { 5, 5, 5 }, "", "Cover" },
		},
	},
	ronin_cp9a = {
		model = 108471910948599,
		pic = { c = 129197138587262, r = 77441894191822, m = 84214550243097 },
		old = { "Body_CabinCloth", "Body_CabinDecal", "Body_CabinMetal", "Body_CabinRubber", "Body_Cabin_p1", "Body_Cabin_p2", "Body_Leather", "SteeringWheel_t26", "SteeringWheel_t26.001", "SteeringWheel_t26.002", "SteeringWheel_t26.003", "SteeringWheel_t26_Fix1", "SteeringWheel_t26.001_Fix1", "Body_CabinCloth_Fix2" },
		cover = { Body_JambCover = true, Body_JambCover2 = true },
		mirror = v(-0.02450, 0.50542, -0.31353),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Trim_p2", v(-0.69000, 0.12000, 0.72000), v(0.37333, 1.03667, 0.97000) },
			{ "SeeThrough_Window", v(-0.63000, 0.43000, 0.74000), v(0.19333, 0.37333, 0.84667) },
			{ "Body_Rubber", v(-0.80333, 0.16333, 1.00000), v(0.03000, 0.06333, 0.19333) },
			{ "SeeThrough_Window", v(-0.63333, 0.39667, -0.24333), v(0.19333, 0.43333, 1.01000) },
			{ "Body_Chrome", v(-0.82000, 0.11667, 0.14000), v(0.01000, 0.02333, 0.02333) },
			{ "Body_Trim_p2", v(-0.66667, 0.10333, -0.27333), v(0.32667, 1.06333, 1.16333) },
			{ "Body_Base", v(-0.75333, 0.24333, -0.63000), v(0.13667, 0.12000, 0.07333) },
			{ "Body_Rubber", v(-0.83333, 0.20000, -0.21333), v(0.16667, 0.23333, 0.75667) },
			{ "Body_Trim_p2", v(0.69333, 0.12000, 0.72000), v(0.37333, 1.03667, 0.97000) },
			{ "Body_Rubber", v(0.80333, 0.16333, 1.00000), v(0.03000, 0.06333, 0.19333) },
			{ "SeeThrough_Window", v(0.63000, 0.43000, 0.74000), v(0.19333, 0.37333, 0.84667) },
			{ "Body_Base", v(0.75333, 0.24333, -0.63000), v(0.13667, 0.12000, 0.07333) },
			{ "Body_Trim_p2", v(0.66667, 0.10333, -0.27333), v(0.32667, 1.06333, 1.16333) },
			{ "SeeThrough_Window", v(0.63333, 0.39667, -0.24333), v(0.19333, 0.43333, 1.01000) },
			{ "Body_Chrome", v(0.82333, 0.11667, 0.14000), v(0.01000, 0.02333, 0.02333) },
			{ "Body_Rubber", v(0.83333, 0.20000, -0.21333), v(0.16667, 0.23333, 0.75667) },
			{ "Body_Base", v(0.00000, -0.09000, -0.01333), v(1.76000, 0.92000, 4.32000) },
			{ "Body_Chrome", v(-0.15000, -0.14667, 1.82000), v(0.85333, 0.56667, 0.58000) },
			{ "Body_Rubber", v(0.00000, 0.12333, -0.14667), v(1.54667, 0.56667, 3.51000) },
			{ "Body_Trim_p2", v(0.00000, 0.07000, 0.23000), v(1.76000, 1.21333, 3.78333) },
			{ "SeeThrough_Window", v(0.00000, 0.42667, 0.30667), v(1.29000, 0.44667, 2.60333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00027, 0.09927, 0.30656), v(1.68812, 1.12463, 2.65255), { 165, 163, 160 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(-0.00000, 0.02222, 0.17854), v(1.22091, 1.01733, 1.85573), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.33750, 0.11632, -0.68107), v(0.28000, 0.09928, 0.05098), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.32450, 0.11538, -0.67322), v(0.03629, 0.02319, 0.01240), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.23011, 0.11071, -0.67088), v(0.02727, 0.02274, 0.01217), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.45386, 0.09519, -0.66313), v(0.02126, 0.01186, 0.00674), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.45536, 0.12739, -0.67923), v(0.02126, 0.01186, 0.00674), { 255, 255, 255 }, "", "Needle" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.11496, -0.28488), v(0.04960, 0.11320, 0.05064), { 104, 108, 160 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00000, -0.20156, -0.28849) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.06600, -0.18568, -0.05940), v(0.03080, 0.14801, 0.19023), { 138, 140, 145 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.06600, -0.24684, 0.03070) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.26064, -0.30153, -0.75527), v(0.06925, 0.18294, 0.17368), { 166, 168, 172 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.26064, -0.21500, -0.83500) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.45686, -0.30115, -0.75569), v(0.07318, 0.18215, 0.17287), { 166, 168, 172 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.45686, -0.21500, -0.83500) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.57347, -0.31706, -0.75490), v(0.04972, 0.21207, 0.17560), { 166, 168, 172 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.57347, -0.21500, -0.83500) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(-0.00239, 0.01186, 0.38057), v(1.37684, 0.97790, 2.45366), { 104, 108, 164 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Wheel", "SteeringWheel_t26_Leather", "", v(0.33970, 0.12700, -0.35950), v(0.37242, 0.33855, 0.19128), { 176, 178, 198 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.46705, 0.09581, -0.45712), v(0.16026, 0.03707, 0.02954), { 25, 25, 28 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.38800, 0.08680, -0.45110) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.21395, 0.09581, -0.45711), v(0.15829, 0.03706, 0.02953), { 25, 25, 28 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.29200, 0.08680, -0.45110) },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.63575, 0.10452, -0.23969), v(0.24253, 1.01845, 1.01687), { 46, 47, 52 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.66647, -0.08328, -0.26273), v(0.09434, 0.53266, 0.79596), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.63573, 0.10452, -0.23969), v(0.24258, 1.01845, 1.01687), { 45, 46, 52 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.66594, -0.08328, -0.26273), v(0.09339, 0.53266, 0.79596), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Hard", "Body_Cabin_Hard", "Door_R2", v(0.61967, 0.12290, 0.67415), v(0.21330, 0.99386, 0.97588), { 60, 61, 64 }, "CL_CabinHard", "Hard" },
			{ "Door_L2_Hard", "Body_Cabin_Hard", "Door_L2", v(-0.61962, 0.12290, 0.67415), v(0.21330, 0.99386, 0.97588), { 63, 64, 68 }, "CL_CabinHard", "Hard" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.07020, -0.03921), v(1.76260, 1.23815, 3.24729), { 5, 5, 5 }, "", "Cover" },
		},
	},
	ronin_cp9a_champ = {
		model = 93602449135890,
		pic = { c = 115105896858256, r = 90703994774892, m = 75269625068911 },
		old = { "Body_Cabin", "Body_CabinFabric", "Body_CabinGrille", "Body_CabinRear", "Body_CabinTrim", "SteeringWheel_t29", "SteeringWheel_t29.001", "SteeringWheel_t29.002", "Body_CabinCloth", "Body_CabinDetail" },
		cover = { Body_JambCover = true, Body_JambCover2 = true },
		mirror = v(-0.02494, 0.51142, -0.30153),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Paint_p1", v(-0.78333, -0.05333, 0.74333), v(0.12667, 0.67667, 0.96000) },
			{ "Body_TrimMisc", v(-0.69667, 0.39000, 0.74000), v(0.30000, 0.51667, 0.93667) },
			{ "SeeThrough_Window", v(-0.65333, 0.43333, 0.75333), v(0.17667, 0.37333, 0.82333) },
			{ "Body_Paint_p2", v(-0.64667, 0.44000, 0.74000), v(0.20667, 0.42667, 0.92667) },
			{ "SeeThrough_Window", v(-0.65667, 0.40000, -0.14000), v(0.17667, 0.42333, 0.86000) },
			{ "Body_Trim", v(-0.68333, 0.11667, -0.25000), v(0.30667, 1.06000, 1.18000) },
			{ "Body_Paint_p1", v(-0.75333, 0.11667, -0.25000), v(0.41333, 1.06000, 1.17667) },
			{ "Body_TrimMisc", v(-0.75000, 0.36667, -0.14333), v(0.40333, 0.55667, 0.97000) },
			{ "Body_Trim", v(0.84333, 0.11667, 0.63667), v(0.00333, 0.01333, 0.23333) },
			{ "SeeThrough_Window", v(0.65333, 0.43333, 0.75333), v(0.17667, 0.37333, 0.82333) },
			{ "Body_TrimMisc", v(0.69667, 0.39000, 0.74000), v(0.30000, 0.51667, 0.93667) },
			{ "Body_Paint_p2", v(0.64667, 0.44000, 0.74000), v(0.20667, 0.42667, 0.92667) },
			{ "Body_Paint_p1", v(0.78333, -0.05333, 0.74333), v(0.12667, 0.67667, 0.96000) },
			{ "Body_Trim", v(0.68333, 0.11667, -0.25000), v(0.30667, 1.06000, 1.18000) },
			{ "Body_TrimMisc", v(0.75000, 0.36667, -0.14333), v(0.40333, 0.55667, 0.97000) },
			{ "SeeThrough_Window", v(0.65667, 0.40000, -0.14000), v(0.17667, 0.42333, 0.86000) },
			{ "Body_Paint_p1", v(0.75333, 0.11667, -0.25000), v(0.41333, 1.06000, 1.17667) },
			{ "Body_Paint_p1", v(0.00000, 0.07000, 0.00000), v(1.77333, 1.24667, 4.35000) },
			{ "Body_Paint_p2", v(-0.00000, 0.12667, 0.63333), v(1.70667, 1.19333, 3.05000) },
			{ "Body_Trim", v(0.01000, 0.09000, -0.00000), v(1.67667, 1.11333, 4.26000) },
			{ "Body_TrimMisc", v(0.00000, 0.08000, 0.02667), v(1.58667, 1.23333, 4.19000) },
			{ "SeeThrough_Window", v(0.00000, 0.43667, 0.33000), v(1.32333, 0.43333, 2.59000) },
			{ "SeeThrough_Lens_Clear", v(0.00000, 0.07415, 0.09787), v(1.58580, 0.47816, 4.05422) },
			{ "Body_Lamp", v(0.00000, 0.12449, 0.05493), v(1.70481, 0.60804, 4.18098) },
			{ "Body_Grille", v(0.24471, -0.17973, -1.86510), v(1.20712, 0.57774, 0.53162) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00008, 0.09993, 0.33069), v(1.70729, 1.13300, 2.63547), { 176, 163, 159 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(-0.00000, 0.02822, 0.19054), v(1.23608, 1.01733, 1.85573), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.34358, 0.12232, -0.66907), v(0.28504, 0.09928, 0.05098), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.33034, 0.12138, -0.66122), v(0.03694, 0.02319, 0.01240), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.23425, 0.11671, -0.65888), v(0.02776, 0.02274, 0.01217), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.46202, 0.10119, -0.65113), v(0.02164, 0.01186, 0.00674), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.46355, 0.13339, -0.66723), v(0.02164, 0.01186, 0.00674), { 255, 255, 255 }, "", "Needle" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.10896, -0.27288), v(0.05049, 0.11320, 0.05064), { 176, 32, 34 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00000, -0.19556, -0.27649) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.06698, -0.17968, -0.04740), v(0.03095, 0.14801, 0.19023), { 138, 140, 145 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.06719, -0.24084, 0.04270) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.26533, -0.29553, -0.74327), v(0.07050, 0.18294, 0.17368), { 166, 168, 172 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.26533, -0.20900, -0.82300) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.46508, -0.29515, -0.74369), v(0.07450, 0.18215, 0.17287), { 166, 168, 172 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.46508, -0.20900, -0.82300) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.58379, -0.31106, -0.74290), v(0.05061, 0.21207, 0.17560), { 166, 168, 172 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.58379, -0.20900, -0.82300) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(-0.00222, 0.01786, 0.39257), v(1.40205, 0.97790, 2.45366), { 176, 64, 69 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Wheel", "SteeringWheel_t26_Leather", "", v(0.34581, 0.13300, -0.34750), v(0.37912, 0.33855, 0.19128), { 214, 178, 182 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.47545, 0.10181, -0.44512), v(0.16315, 0.03707, 0.02954), { 25, 25, 28 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.39498, 0.09280, -0.43910) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.21780, 0.10181, -0.44511), v(0.16114, 0.03706, 0.02953), { 25, 25, 28 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.29726, 0.09280, -0.43910) },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.64316, 0.11052, -0.22769), v(0.23881, 1.01845, 1.01687), { 46, 47, 52 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.66421, -0.07728, -0.25073), v(0.10038, 0.53266, 0.79596), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.64323, 0.11052, -0.22769), v(0.23906, 1.01845, 1.01687), { 45, 46, 52 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.66416, -0.07728, -0.25073), v(0.10038, 0.53266, 0.79596), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Hard", "Body_Cabin_Hard", "Door_R2", v(0.62438, 0.12890, 0.68615), v(0.21602, 0.99386, 0.97588), { 60, 61, 64 }, "CL_CabinHard", "Hard" },
			{ "Door_L2_Hard", "Body_Cabin_Hard", "Door_L2", v(-0.62433, 0.12890, 0.68615), v(0.21602, 0.99386, 0.97588), { 63, 64, 68 }, "CL_CabinHard", "Hard" },
			{ "Cover", "Body_JambCover", "", v(0.00000, 0.08607, -0.04255), v(1.77234, 1.24520, 3.26338), { 5, 5, 5 }, "", "Cover" },
		},
	},
	ronin_ct9a = {
		model = 140545661456345,
		pic = { c = 115033566142789, r = 86868255597500, m = 96405748810034 },
		old = { "Body_Cabin", "Body_CabinCarbon", "Body_CabinMetal", "Body_CabinTile", "SteeringWheel_t24", "SteeringWheel_t24.001" },
		cover = { Body_JambCover = true },
		mirror = v(0.00000, 0.39300, -0.37200),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Alu", v(-0.85333, -0.01667, 0.14000), v(0.00667, 0.01667, 0.01667) },
			{ "Body_Alu", v(0.85333, -0.01667, 0.14000), v(0.00667, 0.01667, 0.01667) },
			{ "Body_Alu", v(-0.00000, -0.13667, 0.58333), v(1.74000, 0.15333, 3.16000) },
			{ "Body_Base", v(0.00000, -0.32667, 0.02333), v(1.78667, 0.82000, 4.42667) },
			{ "Body_Engine", v(0.00000, -0.14667, 0.06667), v(1.52667, 0.66333, 4.18333) },
			{ "Body_Exhaust", v(0.50000, -0.57667, 2.11667), v(0.10333, 0.10000, 0.21667) },
			{ "Body_Exhaust2", v(0.50000, -0.57667, 2.11667), v(0.09333, 0.09000, 0.21000) },
			{ "SeeThrough_Lens_Clear", v(0.00000, -0.16000, 0.06667), v(1.75333, 0.36000, 4.39667) },
			{ "SeeThrough_Lens_Red", v(0.00000, -0.04667, 1.81667), v(1.72000, 0.60000, 0.49667) },
			{ "SeeThrough_Lens_Red2", v(0.00000, -0.05333, 2.06000), v(1.26000, 0.05667, 0.00333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00000, -0.03129, 0.20768), v(1.69972, 1.16530, 2.92061), { 156, 150, 145 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.01894, -0.04964, 0.03044), v(1.34308, 1.01646, 1.90109), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.38591, 0.01563, -0.72114), v(0.30023, 0.09668, 0.03519), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.26908, 0.00857, -0.71389), v(0.04301, 0.01834, 0.00765), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.37220, 0.01260, -0.71535), v(0.04586, 0.01778, 0.00745), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.47162, -0.01211, -0.70636), v(0.01999, 0.01976, 0.00817), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.48029, 0.03434, -0.72327), v(0.02117, 0.01861, 0.00775), { 255, 255, 255 }, "", "Needle" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.19918, -0.36738), v(0.05100, 0.10457, 0.05349), { 128, 130, 135 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00010, -0.28146, -0.37397) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, -0.17387, 0.33284), v(1.77537, 0.88515, 2.62303), { 40, 40, 43 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.05576, -0.33101, -0.21239), v(0.03288, 0.09831, 0.16641), { 156, 158, 162 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.05681, -0.36545, -0.13453) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.25000, -0.32792, -0.89701), v(0.05940, 0.26043, 0.13267), { 150, 152, 156 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.25000, -0.20000, -0.95500) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.37200, -0.32442, -0.89476), v(0.06727, 0.25388, 0.13705), { 150, 152, 156 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.37200, -0.20000, -0.95500) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.49200, -0.36089, -0.89739), v(0.04779, 0.32444, 0.13233), { 150, 152, 156 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.49200, -0.20000, -0.95500) },
			{ "Cabin_Wheel", "SteeringWheel_t24_Leather", "", v(0.38500, 0.01253, -0.45693), v(0.36417, 0.33697, 0.17886), { 66, 66, 71 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.51797, 0.00194, -0.53970), v(0.16801, 0.03914, 0.01986), { 24, 24, 27 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.43500, -0.00908, -0.54113) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.27606, 0.00183, -0.53971), v(0.12079, 0.03882, 0.01985), { 24, 24, 27 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.33500, -0.00908, -0.54113) },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.72294, -0.02390, -0.28963), v(0.27421, 1.06510, 1.16058), { 64, 65, 70 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.67352, -0.24280, -0.35877), v(0.08309, 0.47555, 0.88876), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.71737, -0.01909, 0.69112), v(0.28477, 1.06332, 0.99336), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.72294, -0.02390, -0.28963), v(0.27421, 1.06510, 1.16058), { 64, 65, 70 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.67352, -0.24280, -0.35877), v(0.08309, 0.47555, 0.88876), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.71737, -0.01909, 0.69112), v(0.28477, 1.06332, 0.99336), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(-0.00011, -0.05915, -0.03140), v(1.78754, 1.27174, 3.35183), { 5, 5, 5 }, "", "Cover" },
		},
	},
	ronin_cz4a = {
		model = 102376978592812,
		pic = { c = 76508309919420, r = 109078219131242, m = 75309308493218 },
		old = { "Body_Cabin_p1", "Body_Cabin_p2", "Body_Cabin_p3", "Body_Cabin_p4", "Body_CabinTile", "Body_CabinCarbonTrim", "Body_Screen", "SteeringWheel_t20" },
		cover = { Body_JambCover = true, Body_JambCover2 = true },
		mirror = v(0.00400, 0.48180, -0.35420),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille", v(-0.68667, -0.26000, 0.45000), v(0.01667, 0.20667, 0.17000) },
			{ "Body_Base", v(-0.69000, 0.41333, 0.82000), v(0.16667, 0.36667, 0.87667) },
			{ "Body_Engine_p1", v(-0.78667, 0.05667, 1.10333), v(0.01333, 0.01000, 0.00667) },
			{ "Body_Lamp", v(-0.99667, 0.24333, -0.64333), v(0.06000, 0.03000, 0.09667) },
			{ "Body_Base", v(-0.69667, 0.37333, -0.18333), v(0.16333, 0.43000, 0.93333) },
			{ "Body_Grille", v(-0.68667, -0.08000, -0.61667), v(0.05333, 0.61333, 0.19333) },
			{ "Body_Chrome", v(-0.87000, 0.07667, 0.20667), v(0.00667, 0.02000, 0.02000) },
			{ "SeeThrough_Lens_Clear", v(-1.00000, 0.24333, -0.64333), v(0.06333, 0.02667, 0.09667) },
			{ "Body_Engine_p1", v(-0.79667, -0.06667, 0.21667), v(0.06667, 0.08000, 0.01000) },
			{ "Body_Base", v(0.69000, 0.41333, 0.82000), v(0.16667, 0.36667, 0.87667) },
			{ "Body_Grille", v(0.68667, -0.26000, 0.45000), v(0.01667, 0.20667, 0.17000) },
			{ "Body_Engine_p1", v(0.78667, 0.05667, 1.10333), v(0.01333, 0.01000, 0.00667) },
			{ "Body_Base", v(0.69667, 0.37333, -0.18333), v(0.16333, 0.43000, 0.93333) },
			{ "Body_Engine_p1", v(0.77333, -0.07333, 0.21667), v(0.02000, 0.04333, 0.00667) },
			{ "Body_Chrome", v(0.87000, 0.07667, 0.20667), v(0.00667, 0.02000, 0.02000) },
			{ "Body_Grille", v(0.68667, -0.08000, -0.61667), v(0.05333, 0.61333, 0.19333) },
			{ "Body_Lamp", v(0.99667, 0.24333, -0.64333), v(0.06000, 0.03000, 0.09667) },
			{ "SeeThrough_Lens_Clear", v(1.00000, 0.24333, -0.64333), v(0.06333, 0.02667, 0.09667) },
			{ "Body_Base", v(0.00000, -0.05000, -0.00000), v(1.82000, 1.29667, 4.31333) },
			{ "Body_Chrome", v(0.00000, -0.46667, -2.00333), v(1.56333, 0.08000, 0.05000) },
			{ "Body_Engine_p1", v(0.00000, -0.10667, -0.01667), v(1.56000, 0.56000, 4.30667) },
			{ "Body_Grille", v(0.00000, 0.52333, -0.23333), v(0.07000, 0.00333, 0.02000) },
			{ "Body_Lamp", v(0.00000, -0.10333, 0.04333), v(1.63667, 0.78667, 4.38333) },
			{ "Body_Plate", v(0.00000, -0.37333, 2.19667), v(0.30667, 0.15333, 0.00667) },
			{ "SeeThrough_Lens_Clear", v(0.00000, -0.12000, 0.04000), v(1.65333, 0.75333, 4.39000) },
			{ "SeeThrough_Lens_Red", v(0.00000, 0.01000, 2.04000), v(1.55333, 0.45667, 0.29333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00005, 0.04486, 0.36961), v(1.82012, 1.17187, 3.25475), { 150, 95, 99 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00000, 0.06884, 0.47700), v(1.38300, 0.89715, 2.35406), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.35150, 0.10850, -0.69180), v(0.28540, 0.10386, 0.02874), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.44050, 0.08333, -0.68009), v(0.00320, 0.03415, 0.01007), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.26250, 0.08333, -0.68009), v(0.00320, 0.03415, 0.01007), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.37388, 0.08484, -0.68048), v(0.00559, 0.00365, 0.00204), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t20_Leather", "", v(0.35000, 0.10250, -0.36750), v(0.36137, 0.33971, 0.14659), { 212, 214, 216 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.46894, 0.09360, -0.45134), v(0.13937, 0.02893, 0.02079), { 196, 198, 200 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.40002, 0.08618, -0.45329) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.23109, 0.09374, -0.44990), v(0.13938, 0.02894, 0.02270), { 196, 198, 200 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.30002, 0.08631, -0.45292) },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(-0.00005, 0.00097, 0.51115), v(1.43927, 0.87806, 1.82030), { 32, 32, 35 }, "CL_CabinLeather", "Leather" },
			{ "GearLever", "GearLever", "", v(-0.00300, -0.12067, -0.33245), v(0.04480, 0.09716, 0.04477), { 205, 206, 208 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.00300, -0.19925, -0.33469) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(-0.04990, -0.18967, -0.12477), v(0.03220, 0.08074, 0.17928), { 172, 174, 179 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(-0.04800, -0.21850, -0.03910) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.28300, -0.27482, -0.84595), v(0.06586, 0.21795, 0.19230), { 160, 162, 166 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.28300, -0.17000, -0.93500) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.38500, -0.27285, -0.84610), v(0.07380, 0.21411, 0.19195), { 160, 162, 166 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.38500, -0.17000, -0.93500) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.49000, -0.31075, -0.86016), v(0.05397, 0.24841, 0.18462), { 160, 162, 166 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.49000, -0.19000, -0.94500) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(-0.00005, 0.05086, 0.39005), v(1.49831, 1.18856, 2.78990), { 56, 57, 62 }, "CL_CabinSuede", "Suede" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.67592, 0.07310, -0.24957), v(0.19239, 1.02621, 1.10325), { 71, 72, 75 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.68121, -0.09168, -0.27100), v(0.05329, 0.46737, 0.83800), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.67600, 0.07310, -0.24957), v(0.19244, 1.02621, 1.10325), { 71, 72, 75 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68126, -0.09168, -0.27100), v(0.05337, 0.46737, 0.83800), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.67352, 0.07833, 0.79283), v(0.18579, 1.03952, 0.96565), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.67361, 0.07833, 0.79283), v(0.18579, 1.03952, 0.96565), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(-0.00056, 0.02263, 0.34964), v(1.80222, 1.29429, 2.70699), { 5, 5, 5 }, "", "Cover" },
		},
	},
	toyoka_ae86 = {
		model = 111392591530051,
		pic = { c = 102649791318488, r = 86672457560249, m = 136802984434151 },
		old = { "Body_Cabin_p1", "Body_Cabin_p2", "Body_Cabin_p3", "Body_Cabin_p4", "Body_CabinCloth", "Body_CabinLabel", "Body_Leather2", "Body_Leather3", "Body_Leather4", "Body_Leather_p1", "Body_Leather_p2", "Body_Leather_p3", "Body_Leather_p4", "Body_Screen", "Body_Suede", "SteeringWheel_t22", "SteeringWheel_t22.001", "SteeringWheel_t22.002" },
		cover = { Body_JambCover = true },
		mirror = v(0.00315, 0.50864, -0.22986),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Paint_p1", v(0.74333, -0.00667, 0.53000), v(0.01667, 0.01667, 0.00000) },
			{ "Body_Paint_p1", v(-0.71333, 0.00667, 0.53000), v(0.01667, 0.01667, 0.00000) },
			{ "Body_Grille", v(0.00000, 0.20333, -0.85667), v(1.40667, 0.07333, 0.27000) },
			{ "Body_Lamp", v(0.00000, -0.00333, -0.01667), v(1.43667, 0.32667, 4.10333) },
			{ "Body_Paint_p1", v(-0.00000, 0.11000, -0.06000), v(1.61667, 0.99667, 3.93333) },
			{ "SeeThrough_Lens_Clear", v(0.00000, 0.03667, -0.03000), v(1.44667, 0.41000, 4.09667) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00115, 0.09187, 0.48480), v(1.58870, 1.06545, 2.91424), { 79, 78, 84 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.16804, 0.53428), v(1.43409, 0.92805, 2.79784), { 184, 135, 127 }, "CL_CabinSuede", "Suede" },
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00000, 0.09864, 0.60026), v(1.38927, 1.02204, 2.62605), { 164, 29, 29 }, "CL_CabinLeather", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.23350, 0.22819, -0.29833), v(0.70166, 0.76169, 0.74234), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.32750, 0.18750, -0.62250), v(0.33100, 0.08326, 0.06721), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.24602, 0.17587, -0.59987), v(0.05118, 0.02035, 0.01669), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.36452, 0.17587, -0.59987), v(0.05118, 0.02035, 0.01669), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.17814, 0.16438, -0.59291), v(0.01179, 0.01132, 0.00941), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_oilBar", "Needle_oilBar", "", v(0.42314, 0.16438, -0.59291), v(0.01179, 0.01132, 0.00941), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.46314, 0.16438, -0.59291), v(0.01179, 0.01132, 0.00941), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t22_Leather", "", v(0.32834, 0.15747, -0.36644), v(0.35202, 0.32982, 0.19048), { 150, 151, 155 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.44629, 0.13443, -0.42878), v(0.14254, 0.05291, 0.09554), { 26, 26, 28 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.37564, 0.11389, -0.47017) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.34156, -0.14738, -0.84005), v(0.13165, 0.21692, 0.10768), { 33, 33, 35 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.40349, -0.04359, -0.88300) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.41843, -0.15080, -0.84285), v(0.05633, 0.21630, 0.09959), { 33, 33, 35 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.42901, -0.04748, -0.88145) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.52300, -0.18214, -0.84426), v(0.04575, 0.24573, 0.10240), { 33, 33, 35 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.51500, -0.06000, -0.88000) },
			{ "GearLever", "GearLever", "", v(0.00628, 0.00481, -0.32592), v(0.04524, 0.08248, 0.04855), { 216, 216, 212 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00628, -0.06643, -0.33199) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(-0.00917, -0.14987, -0.10395), v(0.02158, 0.04264, 0.26220), { 150, 151, 154 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(-0.00917, -0.16325, 0.02638) },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.65650, -0.04993, -0.08912), v(0.10683, 0.53151, 1.13195), { 167, 33, 34 }, "CL_CabinLeather", "Leather" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.61995, 0.13390, -0.06760), v(0.21574, 0.92855, 1.19360), { 34, 34, 36 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.65640, -0.05008, -0.08919), v(0.10704, 0.53182, 1.13128), { 166, 34, 35 }, "CL_CabinLeather", "Leather" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.61958, 0.13858, -0.07795), v(0.21499, 0.91919, 1.21428), { 34, 34, 36 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(0.00187, -0.08926, -0.24361), v(1.29591, 0.65465, 1.54706), { 52, 27, 28 }, "CL_CabinCarpet", "Carpet" },
			{ "Cover", "Body_JambCover", "", v(0.00000, -0.32043, -0.09344), v(1.57980, 0.25070, 1.68429), { 5, 5, 5 }, "", "Cover" },
		},
	},
	toyoka_chaser = {
		model = 113338311200494,
		pic = { c = 122064779053003, r = 77692486133053, m = 75309308493218 },
		old = { "Body_Cabin_p1", "Body_Cabin_p2", "Body_CabinTile", "Body_CabinTrim", "Body_CabinLamp", "SteeringWheel_t18" },
		cover = { Body_JambCover = true, Body_JambCover2 = true },
		mirror = v(0.00000, 0.52300, -0.37200),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.00000, -0.03000, 0.13000), v(1.46333, 0.57000, 4.07000) },
			{ "Body_Chrome", v(0.00000, 0.23333, -0.24333), v(1.33333, 0.74333, 3.99000) },
			{ "Body_Exhaust", v(-0.31000, -0.48000, 1.79333), v(0.31000, 0.18667, 1.12333) },
			{ "Body_ExhaustHole", v(-0.41333, -0.46000, 2.29667), v(0.09333, 0.09667, 0.12000) },
			{ "Body_LampTail", v(-0.00333, 0.05333, 2.16333), v(1.50000, 0.11667, 0.08333) },
			{ "SeeThrough_Lens_Clear", v(0.00333, -0.05333, -2.16000), v(1.39000, 0.13667, 0.13333) },
			{ "SeeThrough_Lens_Orange", v(0.00000, -0.05000, -2.05667), v(1.55000, 0.13000, 0.14333) },
			{ "SeeThrough_Lens_Red", v(0.00000, 0.09000, 2.19667), v(1.54000, 0.17333, 0.16000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(-0.00366, 0.10391, 0.16581), v(1.70758, 1.06751, 3.13076), { 134, 132, 128 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(-0.00205, 0.17755, 0.10621), v(1.34810, 0.89026, 1.80684), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.39000, 0.18297, -0.85027), v(0.39486, 0.09871, 0.03399), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.31035, 0.17930, -0.84456), v(0.03246, 0.03108, 0.01170), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.44635, 0.17930, -0.84456), v(0.03246, 0.03108, 0.01170), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.25188, 0.18947, -0.84806), v(0.02245, 0.01752, 0.00703), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.53513, 0.18246, -0.84565), v(0.01704, 0.02233, 0.00869), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Gloss", "Body_Cabin_Gloss", "", v(0.30182, -0.05447, -0.61370), v(0.83936, 0.38232, 0.37305), { 62, 61, 43 }, "CL_CabinCarbon", "Gloss" },
			{ "Cabin_Wheel", "SteeringWheel_t18_Leather", "", v(0.37900, 0.13300, -0.59621), v(0.37214, 0.35401, 0.15673), { 92, 93, 97 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t18_Pad", "", v(0.37900, 0.10344, -0.59242), v(0.23276, 0.17759, 0.07266), { 78, 78, 84 }, "CL_CabinHard", "Pad" },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.26439, 0.13070, -0.66591), v(0.13657, 0.03075, 0.02258), { 226, 228, 226 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.33196, 0.12036, -0.67121) },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.49361, 0.13070, -0.66591), v(0.13657, 0.03075, 0.02258), { 226, 229, 226 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.42604, 0.12036, -0.67121) },
			{ "GearLever", "GearLever", "", v(0.00000, -0.07590, -0.51327), v(0.04300, 0.10739, 0.04327), { 226, 228, 226 }, "CL_CabinLeather", "GearLever", "Lever", v(0.00000, -0.15959, -0.52378) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.05758, -0.13939, -0.43615), v(0.03096, 0.08838, 0.17161), { 27, 27, 30 }, "CL_CabinHard", "Handbrake", "Handbrake", v(0.06168, -0.17036, -0.35583) },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00195, 0.11193, 0.36659), v(1.55122, 1.08387, 2.71317), { 160, 156, 150 }, "CL_CabinSuede", "Suede" },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.24500, -0.21278, -0.97476), v(0.06200, 0.24969, 0.12729), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.24500, -0.09000, -1.03000) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.36500, -0.21016, -0.97223), v(0.07000, 0.24492, 0.13223), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.36500, -0.09000, -1.03000) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.48700, -0.24807, -0.97488), v(0.05200, 0.31696, 0.10755), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.48700, -0.09000, -1.02000) },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(0.00511, -0.07807, 0.05675), v(1.47801, 0.70962, 2.25423), { 44, 45, 50 }, "CL_CabinCarpet", "Carpet" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.74471, 0.03025, -0.37792), v(0.21172, 0.65850, 1.05219), { 50, 51, 55 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.69661, -0.01596, -0.35547), v(0.11478, 0.47309, 0.79578), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.73319, 0.03241, -0.38186), v(0.20867, 0.66373, 1.06712), { 50, 51, 55 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68661, -0.01633, -0.35547), v(0.11478, 0.47235, 0.79578), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.73522, 0.06593, 0.62012), v(0.23946, 0.88649, 1.01318), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.73027, 0.07515, 0.62797), v(0.23601, 0.86806, 0.99476), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(-0.00042, 0.05235, 0.08080), v(1.74185, 1.18889, 3.84566), { 5, 5, 5 }, "", "Cover" },
		},
	},
	toyoka_supra_mk4 = {
		model = 124834324792682,
		pic = { c = 80882716511723, r = 93460090112709, m = 74218919731437 },
		old = { "Body_Cabin_p1", "Body_Cabin_p2", "Body_Cabin_p3", "Body_Cabin_p4", "Body_CabinCarbon", "Body_Grille", "SteeringWheel_t17" },
		cover = { Body_JambCover = true, Body_JambCover2 = true, Body_JambCover3 = true, Body_JambCover4 = true, Body_JambCover5 = true, Body_JambCover6 = true },
		mirror = v(-0.00627, 0.44693, -0.10089),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Grille2", v(0.77667, -0.30000, -0.04000), v(0.10333, 0.06000, 0.79333) },
			{ "Body_Trim_p1", v(0.74333, -0.03333, -0.01000), v(0.26667, 0.64000, 1.29333) },
			{ "Body_Base", v(0.73000, 0.27333, 0.11000), v(0.02667, 0.02333, 1.03667) },
			{ "Body_Trim_p2", v(0.79000, 0.22000, 0.00667), v(0.30000, 0.23667, 1.26333) },
			{ "SeeThrough_Window", v(0.64333, 0.41000, 0.11000), v(0.20000, 0.29667, 1.03667) },
			{ "SeeThrough_Window", v(-0.64333, 0.41000, 0.11000), v(0.20000, 0.29667, 1.03667) },
			{ "Body_Grille2", v(-0.77667, -0.30000, -0.04000), v(0.10333, 0.06000, 0.79333) },
			{ "Body_Trim_p2", v(-0.79000, 0.22000, 0.00667), v(0.30000, 0.23667, 1.26333) },
			{ "Body_Base", v(-0.73000, 0.27333, 0.11000), v(0.02667, 0.02333, 1.03667) },
			{ "Body_Trim_p1", v(-0.75333, 0.21333, -0.01000), v(0.24333, 0.14667, 1.29333) },
			{ "Body_Base", v(0.00000, 0.04667, 0.01333), v(1.80333, 1.05667, 4.34333) },
			{ "Body_Trim_p1", v(-0.00000, 0.03000, -0.00333), v(1.81000, 1.11333, 4.34333) },
			{ "Body_Trim_p2", v(0.00000, 0.04000, -0.00333), v(1.81000, 1.12000, 4.45333) },
			{ "SeeThrough_Window", v(0.00000, 0.24667, 0.03667), v(1.43000, 0.65667, 4.42333) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind, what it is when it moves, its hinge
			{ "Cabin_Leather", "Body_Cabin_Leather", "", v(0.00014, -0.06518, 0.22245), v(1.57821, 0.70859, 2.12689), { 38, 39, 42 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00001, 0.09907, 0.03081), v(1.50879, 0.98677, 4.38510), { 70, 71, 75 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00000, 0.09715, 0.61633), v(1.47000, 1.03325, 2.93057), { 62, 67, 76 }, "CL_CabinSuede", "Suede" },
			{ "Door_R_Leather", "Body_Cabin_Leather", "Door_R", v(0.73444, -0.01265, 0.06324), v(0.28367, 0.65362, 1.22762), { 44, 45, 48 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Door_L_Leather", "Body_Cabin_Leather", "Door_L", v(-0.75003, -0.01265, 0.06324), v(0.25077, 0.65362, 1.22762), { 44, 45, 48 }, "CL_CabinLeatherSoft", "Leather" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(0.00095, 0.11053, 0.19965), v(1.64190, 0.85103, 1.18524), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.34116, 0.16819, -0.39226), v(0.34376, 0.12702, 0.02475), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.20762, 0.15333, -0.38495), v(0.05155, 0.01767, 0.00377), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.32969, 0.17840, -0.39317), v(0.04678, 0.02330, 0.00466), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.44164, 0.16223, -0.39038), v(0.04115, 0.00213, 0.00130), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.46329, 0.12330, -0.38097), v(0.04021, 0.00654, 0.00200), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Wheel", "SteeringWheel_t17_Leather", "", v(0.34300, 0.15000, -0.15144), v(0.37308, 0.35729, 0.15547), { 74, 75, 80 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t17_Pad", "", v(0.34300, 0.11426, -0.14579), v(0.24562, 0.19272, 0.07259), { 39, 39, 42 }, "CL_CabinHard", "Pad" },
			{ "Cabin_StalkTurn", "Body_Cabin_StalkTurn", "", v(0.44901, 0.15175, -0.22802), v(0.13073, 0.04616, 0.02964), { 190, 192, 192 }, "CL_CabinHard", "StalkTurn", "StalkTurn", v(0.38500, 0.13399, -0.23340) },
			{ "Cabin_StalkWipe", "Body_Cabin_StalkWipe", "", v(0.23699, 0.15175, -0.22802), v(0.13073, 0.04616, 0.02964), { 190, 192, 192 }, "CL_CabinHard", "StalkWipe", "StalkWipe", v(0.30100, 0.13399, -0.23340) },
			{ "GearLever", "GearLever", "", v(-0.02907, -0.08960, -0.12202), v(0.05109, 0.12971, 0.05071), { 118, 119, 122 }, "CL_CabinLeather", "GearLever", "Lever", v(-0.03032, -0.18446, -0.12944) },
			{ "Cabin_Handbrake", "Body_Cabin_Handbrake", "", v(0.06615, -0.15038, -0.02023), v(0.03661, 0.13148, 0.35259), { 36, 36, 39 }, "CL_CabinLeather", "Handbrake", "Handbrake", v(0.06620, -0.19802, 0.15035) },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.56500, -0.24327, -0.69602), v(0.05200, 0.24656, 0.09528), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalGas", v(0.56499, -0.12000, -0.73499) },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.43800, -0.23153, -0.68043), v(0.07200, 0.22390, 0.08645), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalBrake", v(0.43800, -0.12000, -0.71499) },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.32200, -0.23153, -0.68043), v(0.06600, 0.22390, 0.08645), { 34, 34, 36 }, "CL_CabinHard", "Pedal", "PedalClutch", v(0.32200, -0.12000, -0.71499) },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.69284, -0.06547, -0.18800), v(0.05477, 0.08606, 0.17601), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68599, -0.07113, -0.18317), v(0.04083, 0.07474, 0.16634), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(0.00006, 0.05979, 0.02803), v(1.81457, 1.14811, 4.47429), { 5, 5, 5 }, "", "Cover" },
		},
	},
}
-- END CARS
local WHITE = "rbxassetid://84668478346960" -- an all-white picture: what is bright in the dials' own picture glows (place.py fills it from ids.json "white")

local SS, RS, MS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("MaterialService")
local car = CARS[CAR]
assert(car, "no numbers for " .. CAR .. ": run tools/cabins/place.py")
local cars = RS:FindFirstChild("CarModels", true) or SS:FindFirstChild("CarModels", true)
assert(cars, "no CarModels")
-- a trim on another car's body (28 Dec, the R35 Zenith): it gets its own copy of that body, CarModels.<trim>@doors (client/CarSkin insideOf)
local BODY = { nisun_gtr_nismo = "nisun_gtr" }
if BODY[CAR] and not cars:FindFirstChild(CAR .. "@doors") and MODE ~= "undo" then
	local copy = cars[BODY[CAR] .. "@doors"]:Clone()
	copy.Name = CAR .. "@doors"
	copy.Parent = cars
end
local IDS = {}
for _, id in { CAR, CAR .. "@doors" } do
	if cars:FindFirstChild(id) then
		table.insert(IDS, id)
	end
end
assert(#IDS > 0, "no CarModels." .. CAR)
local vault = SS:FindFirstChild("OldCabin27")
local function home(model, where)
	if where == "" then
		return model
	end
	local doors = model:FindFirstChild("Doors")
	return if doors then doors:FindFirstChild(where) else nil
end
local function clearNew(model)
	for _, d in model:GetDescendants() do
		if d:GetAttribute("Cabin27") then
			d:Destroy()
		end
	end
end
if MODE == "undo" then
	assert(vault, "no OldCabin27")
	local n = 0
	for _, id in IDS do
		local kept = vault:FindFirstChild(id)
		if kept then
			clearNew(cars[id])
			for _, p in kept:GetChildren() do
				local to = home(cars[id], p:GetAttribute("From") or "") or cars[id]
				p:SetAttribute("From", nil)
				p.Parent = to
				n += 1
			end
			kept:Destroy()
		end
	end
	if #vault:GetChildren() == 0 then
		vault:Destroy()
	end
	return n .. " old parts of " .. CAR .. " are back"
end

-- 1. the new pieces and how the import turned them (two marker cubes 100 units apart; the file is ten times the game's size)
local hold = if car.model ~= 0 then game:GetService("InsertService"):LoadAsset(car.model) else SS:FindFirstChild("CabinHold")
assert(hold, "give the model id in ids.json or put the imported model in ServerStorage.CabinHold")
local all = {}
for _, d in hold:GetDescendants() do
	if d:IsA("MeshPart") then
		all[d.Name:match("^(.-)_Node") or d.Name:match("([^%.]+)$") or d.Name] = d
	end
end
local a, b = all.KitRef, all.KitRefX
assert(a and b, "no KitRef / KitRefX in the import")
local d = b.Position - a.Position
local unit = d.Magnitude / 100
local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30 * unit, 0)
local k = unit * 30 -- import studs for a metre of the car (CarModels: 1 stud = 1 metre)
local got, worst, bad = {}, 0, {}
for _, r in car.parts do
	local p = all[r[1]]
	assert(p, "missing in the import: " .. r[1])
	local at = origin:ToObjectSpace(p.CFrame)
	local s = at.Rotation:VectorToWorldSpace(p.Size / k)
	local off = math.max((at.Position / k - r[4]).Magnitude, (v(math.abs(s.X), math.abs(s.Y), math.abs(s.Z)) - r[5]).Magnitude)
	got[r[1]] = { part = p, at = at }
	worst = math.max(worst, off)
	if off > 0.002 then
		table.insert(bad, r[1] .. " " .. string.format("%.4f", off))
	end
end
assert(#bad == 0, "the import does not sit where it should: " .. table.concat(bad, ", "))
local noVariant = {}
for _, r in car.parts do
	if r[7] ~= "" and not MS:FindFirstChild(r[7], true) and not table.find(noVariant, r[7]) then
		table.insert(noVariant, r[7])
	end
end

-- 2. where the car's root is in a model: parts that stay, against their known places (they vote; the middle one of the votes wins)
local function rootOf(model)
	local votes = {}
	for _, r in car.ref do
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Name == r[1] and (p.Size - r[3]).Magnitude < 0.006 then
				table.insert(votes, p.Position - r[2])
			end
		end
	end
	assert(#votes >= 2, model.Name .. ": too few of the known parts found, can't tell where its root is")
	local mid = {}
	for _, ax in { "X", "Y", "Z" } do
		local t = {}
		for _, q in votes do
			table.insert(t, q[ax])
		end
		table.sort(t)
		table.insert(mid, t[math.ceil(#t / 2)])
	end
	local root, agree = v(mid[1], mid[2], mid[3]), 0
	for _, q in votes do
		if (q - root).Magnitude < 0.004 then
			agree += 1
		end
	end
	assert(agree >= 2 and agree * 2 > #votes, model.Name .. ": the known parts do not agree on the root (" .. agree .. " of " .. #votes .. ")")
	return root
end
local OLD = {}
for _, n in car.old do
	OLD[n] = true
end
local function picture(p, withMetal, glow, seat)
	local pic = if seat then car.seat else car.pic -- (1 Jan 2027: kind "Seat" has its own four pictures)
	if pic.c == 0 then
		return
	end
	local s = Instance.new("SurfaceAppearance")
	s.Name = "Cabin27"
	s.ColorMap = "rbxassetid://" .. pic.c
	if pic.r ~= 0 then
		s.RoughnessMap = "rbxassetid://" .. pic.r
	end
	if withMetal and pic.m ~= 0 then
		s.MetalnessMap = "rbxassetid://" .. pic.m
	end
	if pic.n then
		s.NormalMap = "rbxassetid://" .. pic.n
	end
	if glow and WHITE ~= "rbxassetid://0" then
		s.EmissiveMaskContent = Content.fromUri(WHITE)
		s.EmissiveStrength = glow
	end
	s.Parent = p
end

-- everything is checked first, for both models, so that a stop never leaves a car half done
local ROOTS = {}
for _, id in IDS do
	ROOTS[id] = rootOf(cars[id])
	for _, r in car.parts do
		assert(r[3] == "" or not cars[id]:FindFirstChild("Doors") or home(cars[id], r[3]), id .. ": no " .. r[3])
	end
end

-- 3. the old ones out, the new ones in
local report, later = {}, {}
for _, id in IDS do
	local model = cars[id]
	local root = ROOTS[id]
	local hasDoors = model:FindFirstChild("Doors") ~= nil
	local places = if hasDoors then { "", "Door_L", "Door_R", "Door_L2", "Door_R2" } else { "" }
	local out, mirrorLook, coverLook = {}, nil, nil
	for _, where in places do
		local h = home(model, where)
		for _, p in if h then h:GetChildren() else {} do
			if p:IsA("BasePart") and not p:GetAttribute("Cabin27") then
				local inCar = where == "" and hasDoors
				-- in a door the mirror glass outside and the black backs stay; without doors nothing of the backs is touched (they are one piece with the doors')
				if OLD[p.Name] or (inCar and car.cover[p.Name]) or (where == "" and p.Name == "Body_Mirror" and (p.Position - root - car.mirror).Magnitude < 0.12) then
					table.insert(out, { p, where })
				end
			end
		end
	end
	if MODE == "check" then
		table.insert(report, id .. ": " .. #out .. " old parts would go, root at " .. tostring(root))
		continue
	end
	for _, p in model:GetDescendants() do -- a second time, with OldCabin27 already deleted: keep the looks the last new parts had
		if p:GetAttribute("Cabin27") and p:IsA("BasePart") then
			local s = p:FindFirstChildOfClass("SurfaceAppearance")
			mirrorLook = if p.Name == "Body_Mirror" and s then s:Clone() else mirrorLook
			coverLook = if car.cover[p.Name] then { Color = p.Color } else coverLook
		end
	end
	clearNew(model)
	if not vault then
		vault = Instance.new("Folder")
		vault.Name = "OldCabin27"
		vault.Parent = SS
	end
	local keep = vault:FindFirstChild(id) or Instance.new("Folder")
	keep.Name, keep.Parent = id, vault
	for _, o in out do
		o[1]:SetAttribute("From", o[2])
		o[1].Parent = keep
	end
	for _, p in keep:GetChildren() do
		mirrorLook = if p.Name == "Body_Mirror" then p:FindFirstChildOfClass("SurfaceAppearance") else mirrorLook
		coverLook = if car.cover[p.Name] then p else coverLook
	end
	local n = 0
	for _, r in car.parts do
		local g, kind = got[r[1]], r[8]
		if kind == "Cover" and not hasDoors then
			continue
		end
		local where = if hasDoors then r[3] else ""
		local h = home(model, where)
		assert(h, id .. ": no " .. where)
		local p = g.part:Clone()
		p:ClearAllChildren()
		p.Name, p.TextureID = r[2], ""
		p.Size = g.part.Size / k
		p.CFrame = CFrame.new(root + r[4]) * g.at.Rotation
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, true, true
		if car.two then
			p.DoubleSided = true -- (1 Jan: an old inside with new surfaces; its thin pieces are seen from both sides)
		end
		p.Color, p.Material, p.MaterialVariant, p.Reflectance, p.Transparency = Color3.fromRGB(r[6][1], r[6][2], r[6][3]), Enum.Material.SmoothPlastic, r[7], 0, 0
		if kind == "Detail" then
			picture(p, true)
		elseif kind == "Seat" then
			picture(p, true, nil, true)
		elseif kind == "Dials" or kind == "Needle" then
			p.CastShadow = false
			picture(p, false, if kind == "Dials" then 0.8 else 1.1)
		elseif kind == "Mirror_In" then
			p.CastShadow = false
			if mirrorLook then
				mirrorLook:Clone().Parent = p
			else
				p.Color, p.Reflectance = Color3.fromRGB(120, 132, 142), 0.4
			end
		elseif kind == "Cover" then
			p.CastShadow = false
			if coverLook then
				p.Color = coverLook.Color
			end
		end
		if where ~= "" then
			p:SetAttribute("Door", where:sub(6))
		end
		if r[9] then -- a stalk, pedal, lever...: CarMoves turns it about this hinge (tools/cabins/moves.py measured it)
			local rel = p.CFrame:Inverse() * CFrame.new(root + r[10])
			p:SetAttribute("Move", r[9])
			p:SetAttribute("MovePivot", rel.Position / p.Size)
			p:SetAttribute("MoveAxes", rel.Rotation)
		end
		p:SetAttribute("Cabin27", true)
		p.Parent = h
		table.insert(later, p)
		n += 1
	end
	local left = {} -- (28 Dec: an Evo wore its old steering wheel over the new one: names the design's old list forgot)
	for _, p in model:GetChildren() do
		if p:IsA("MeshPart") and not p:GetAttribute("Cabin27") and (p.Name:find("Cabin") or p.Name:find("SteeringWheel")) then
			table.insert(left, p.Name)
		end
	end
	table.insert(report, id .. ": " .. n .. " new, " .. #keep:GetChildren() .. " old kept" .. (if #left > 0 then ", OLD INSIDE STILL THERE: " .. table.concat(left, ", ") else ""))
end
for _, p in later do -- (these two stick only once the part is in the place)
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
end
if car.model ~= 0 then
	hold:Destroy()
end
return table.concat(report, " | ") .. " | biggest gap to the plan " .. string.format("%.5f", worst) .. " | variants missing: " .. (if #noVariant > 0 then table.concat(noVariant, ", ") else "none")
