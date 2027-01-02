--[[
	CarSkin (client)
	Replaces the part-built bodywork of a car with its generated meshes
	(CarMesh -> EditableMesh -> MeshPart): one MeshPart per material layer
	(paint, accent, black trim, chrome, glass, LED lamps, tail lamps, plate,
	interior) plus real wheels: tyre + spoked rim spinning on the wheel
	joint, and a brake caliper on a steering knuckle (it steers but does not
	spin).

	Meshes are generated once per car design and cloned, so a city of traffic
	costs one set per design. Traffic uses the lighter "lite" versions.

	Imported models: if ReplicatedStorage has a "CarModels" folder holding a
	model named after a car id (made by tools/make_glb.py and brought in with
	Studio's 3D Importer), that car uses those MeshParts instead of runtime
	meshes. The "Mark_*" parts in it give the car's frame and scale, so it
	doesn't matter where the importer put it. Player cars, the garage and the
	cutscene prefer imported models; traffic keeps the cheap runtime "lite"
	meshes and falls back to the imported ones when runtime meshes are not
	allowed. With neither, apply() returns false and the part bodies stay.
]]

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMesh = require(Shared:WaitForChild("CarMesh"))
local CarBuilder = require(Shared:WaitForChild("CarBuilder"))
local Cars = require(Shared:WaitForChild("Cars"))
local Config = require(Shared:WaitForChild("Config"))
local Plates = require(Shared:WaitForChild("Plates"))
local PlateSpots = require(Shared:WaitForChild("PlateSpots"))
local BadgeSpots = require(Shared:WaitForChild("BadgeSpots"))
local BrandLogos = require(Shared:WaitForChild("BrandLogos"))
local LivePush = require(Shared:WaitForChild("LivePush"))
local DialLooks = require(script.Parent:WaitForChild("DialLooks"))
local DashLive = require(script.Parent:WaitForChild("DashGauges"):WaitForChild("Live")) :: any
local BrandMarks = require(script.Parent:WaitForChild("BrandMarks"))
local TailLights = require(script.Parent:WaitForChild("TailLights"))
local CarFinish = require(script.Parent:WaitForChild("CarFinish"))
local SideDecals = require(script.Parent:WaitForChild("SideDecals"))

local CarSkin = {}

-- cars with their own dashboard design (DashGauges styles), built from the owner's reference photos
CarSkin.CLUSTER_STYLE = {
	-- owner's photos (2026-10-13): BMW Live Cockpit for the G-series BMWs, the F80 M3 cluster for the
	-- M3 / M4 (all three in the M3 E92 cabin), and the LX700h's digital meter
	bnw_330i_g20 = "LiveG20", -- the model's own screen, redrawn sharp and live (2026-11-08)
	bnw_530i = "BMWLiveCockpit",
	bnw_540i = "BMWLiveCockpit",
	bnw_x6 = "BMWLiveCockpit",
	bnw_x7 = "BMWLiveCockpit",
	bnw_m8gc = "BMWLiveCockpit",
	bnw_m3_e92 = "LiveE92", -- the 2011 model (2026-11-13), redrawn from the owner's photo ("BMWF80" puts the old drawn one back; that one was laid out for the old model's hood)
	lexis_lx700 = "LexusLX700",
	-- supercars and hypercars: copied from the real cars (owner, 2026-10-24: "an exact 1 to 1
	-- replica of the real one"; photos and video frames in imports/refs)
	ferrara_458 = "Ferrari458",
	ferrara_f430 = "F430", -- was the 599's (owner); now the F430's own
	audy_r8 = "LiveR8", -- the 2010 model (2026-11-09), from the owner's photo
	audy_r8_lw = "LiveR8GT", -- the owner's photo with the real 2011 GT's white dials (2026-11-09)
	audy_r8_4s = "LiveR8G2", -- the 2016 model (2026-11-09), from the owner's gen-2 photo
	bnw_m5_e60 = "LiveE60", -- the 2009 model's own dials, live (2026-11-10)
	bentlee_bentayga = "LiveBentayga", -- the 2018 V8 model (2026-11-10), from the owner's photo
	nisun_gtr = "LiveGTR", -- the 2013 model's own cluster, live (2026-11-10)
	bnw_m5_f90 = "LiveG20", -- the 2022 model has no cluster picture: the G20 Sport's live cluster (owner, 2026-11-10)
	mclaran_12c = "Live12C", -- from the owner's photo
	bentz_sls = "LiveSLS", -- from the owner's photo
	ferrara_599 = "LiveF141", -- from the owner's photo
	bentz_sl65bs = "LiveSL65", -- the same dials, in the model's two bowls
	porsha_gt3 = "LiveGT3RS", -- the 2019 model (2026-11-13), redrawn from the owner's photo ("Porsche991GT3" puts the old drawn one back; that one was laid out for the 718 cabin's hood)
	toyoka_supra_mk4 = "LiveSupra", -- the 1994 SZ-R model (2026-11-14), redrawn from the owner's photo ("SupraTRD" puts the old drawn one back; that one was laid out for the old model)
	nisun_r34 = "LiveR34", -- the ARjun.JS model (2026-11-21): drawn from the real BNR34 layout (the model's hood has a plain face), with the start-up bulb check and the 7,500 shift lamp
	toyoka_ae86 = "LiveAE86", -- a new car (2026-11-14): the model's own two dials redrawn sharp and live (no owner photo; tools/lambo/window_ae86.png)
	ronin_cp9a_champ = "LiveEvo6c", -- a new car (2026-11-14): the model's own dials redrawn sharp and live (no owner photo; tools/lambo/window_evo6c.png)
	ronin_ct9a = "LiveEvo6", -- (27 Dec 2026) black faces, orange-red numbers: the same drawing the CP9A had
	ronin_cz4a = "LiveEvoX", -- (27 Dec 2026) all new, tools/lambo/pending_clusters
	pleiad_gdb = "LiveGDB", -- (27 Dec 2026) red on black, every needle sweeps at the start
	pleiad_zc6 = "LiveBRZ", -- (27 Dec 2026) all new: the rev counter in the middle
	ronin_cp9a = "LiveEvo6B", -- (blue faces, white numbers since 27 Dec 2026) a new car (2026-11-14): redrawn sharp and live from the owner's photo (tools/lambo/window_evo6.png; the Ronin CT9A will share the drawing)
	pleiad_gc8 = "LiveGC8", -- a new car (2026-11-15): the model's own four dials redrawn sharp and live (no owner photo; no window: the model's front plate with four round holes frames them)
	toyoka_camri = "Toyota",
	toyoka_crown = "Toyota",
	toyoka_lc200 = "Toyota",
	toyoka_alfard = "Toyota", -- owner (2026-10-22): its own dials didn't work; the LC200's cluster
	fire_pumper = "Diesel", -- (2 Jan 2027, job cars: a rev counter, no hybrid meter)
	fire_rescue = "Diesel",
	fire_ladder = "Diesel",
	police_hilux = "Toyota",
	police_mark2 = "Toyota",
	police_crown = "Toyota",
	kio_ev6 = "EV6",
	lambrini_urus = "Urus",
	lambrini_urusp = "LiveUrus", -- the Performante's screen, from the owner's photo
	chevo_c6 = "C6",
	chevo_c7 = "C7",
	-- the Sketchfab cars of 2026-10-12 (the owner's list of looks, from the real cars)
	bentz_s63 = "W213", -- S 65 W222: wide glass screen
	xiaomo_su7 = "SU7",
	byt_u8 = "U8",
	lexis_lfa = "LiveLFA", -- from the owner's photo
	lexis_lfa_circuit = "LiveLFA",
	lambrini_lp700 = "LiveLP700", -- the real screen from the owner's photo
	lambrini_lp750 = "LiveSV", -- the real SV screen, redrawn from the owner's photos (tools/lambo/cluster_live.py)
	-- owner (2026-11-02): the SVJ model's own screen picture made live (DashGauges.aventadorSVJ),
	-- and the same working screen on the SVJ 63, whose model has a blank one
	lambrini_huracan = "LiveHuracan", -- the EVO's screen, shared in the line (owner, 2026-11-04)
	lambrini_performante = "LiveHuracan",
	lambrini_sto = "LiveHuracan",
	lambrini_sterrato = "LiveHuracan",
	lambrini_revuelto = "LiveRevuelto",
	lambrini_svj = "AventadorSVJ",
	lambrini_svj63 = "AventadorSVJ",
	-- the cars of the second Sketchfab batch (looks from the real cars, until the owner sends photos)
	rolls_cullinan = "Maybach57", -- Phantom: chrome-ringed luxury dials
	rolls_wraith = "Maybach57",
	byt_seal = "U8", -- wide electric screen
	bentz_s680 = "LiveMaybach", -- from the owner's photo
	bentz_e400 = "W213", -- the E63 S W213 model: its wide glass screen
	bentz_gls = "LiveMaybach", -- from the owner's photo
	bnw_750li = "BMWLiveCockpit", -- the 750Li G12 (2026-10-18 model)
	bentz_gle53 = "AMG", -- in the C63 coupe's cabin, like the CLA 45
	-- the cars of 2026-10-18 (looks from the real cars)
	ferrara_california = "LiveCalifornia", -- from the owner's photo
	ferrara_458spider = "Live458", -- from the owner's photo, shared in the line
	ferrara_458speciale = "Live458",
	bentz_s65_w221 = "Maybach57", -- W221: round chrome dials
	bentz_190e = "Maybach57",
	toyoka_chaser = "LiveChaser", -- the JZX100 model re-converted (2026-11-14): the model has no cluster, drawn from the owner's photo ("Toyota" puts the old drawn one back)
	lexis_lc500 = "LFA", -- the LC takes the LFA's moving-ring screen
	astin_dbx = "LiveDBX", -- from the owner's photo
	bentlee_contgt = "LiveSovereign", -- the model's own dials, redrawn sharp and live
	nisun_350z = "LiveZ33", -- the model's own three pods, redrawn sharp and live
	lambrini_lp640 = "LiveMurcielago", -- the SV's dials, drawn sharp, without the SV mark (owner, 2026-11-05)
	lambrini_lp670 = "LiveMurcielagoSV",
	maseroti_levante = "Modern",
	-- 2026-10-23: its own, from real photos (imports/refs). The new Veyrun models (2026-11-03) carry
	-- their own needles (OWN_NEEDLES), and then this drawn one stays off
	bugotti_veyron = "Veyron",
} :: { [string]: string }

-- how far (metres) our live picture floats before the model's printed one. (29 Dec, owner: "like 2 speedometers and gauges and it
-- overlaps and flickers") 2 to 4 mm was less than Roblox can tell apart 35,000 studs from the map's middle (0.004 studs a
-- step, for each of the two parts): they swapped places all the time while driving. Never under 1 cm
local FLOAT = 0.011
-- (screens that lie behind the model's own frame, with its printed picture cut away: they stay where they are)
CarSkin.FRAMED = { lambrini_svj = true, lambrini_svj63 = true, lambrini_lp750 = true, lambrini_lp700 = true } :: { [string]: boolean }

-- where a car's own cluster screen is (measured on the model): its middle from the middle of the
-- steering wheel part, in metres along the car's right / up / back, the way it faces (towards the
-- driver) and its width and height in metres. A cluster style is drawn right there, covering it
-- (owner, 2026-10-13: "place them right above the dashboard where it covers the old cluster")
CarSkin.CLUSTER_RECT = {
	bnw_m3_e92 = { at = Vector3.new(0.0055, 0.0324, -0.2623), face = Vector3.new(0, 0.3074, 0.9516), w = 0.274, h = 0.114 }, -- the 2011 model's hood opening (tools/lambo/window_e92.png); measured from the E60 wheel's box it wears (with the model's own wheel back: 0.0056, 0.0310, -0.2649)
	toyoka_chaser = { at = Vector3.new(-0.0082, 0.0490, -0.2638), face = Vector3.new(0.0081, 0.3344, 0.9424), w = 0.386, h = 0.092 }, -- the model's dash hood (tools/lambo/window_chaser.png), 2026-11-14
	toyoka_supra_mk4 = { at = Vector3.new(-0.0002, 0.0143, -0.2554), face = Vector3.new(-0.0019, 0.2049, 0.9788), w = 0.380, h = 0.152 }, -- the model's hood over its three dials (tools/lambo/window_supra.png), 2026-11-14
	nisun_r34 = { at = Vector3.new(-0.001, 0.0613, -0.1736), face = Vector3.new(0, 0.330, 0.944), w = 0.360, h = 0.160 }, -- the model's plain hood face (ray-cast from the driver's eye on build/r34/nisun_r34_lamps.blend), 2026-11-21
	toyoka_ae86 = { at = Vector3.new(-0.0012, 0.0328, -0.2576), face = Vector3.new(0.0066, 0.6233, 0.7819), w = 0.346, h = 0.116 }, -- the model's hood over its two dials (tools/lambo/window_ae86.png), 2026-11-14
	ronin_cp9a_champ = { at = Vector3.new(0.0001, -0.0038, -0.3014), face = Vector3.new(-0.0004, 0.3746, 0.9272), w = 0.312, h = 0.128 }, -- the model's hood over its dials (tools/lambo/window_evo6c.png), 2026-11-14
	ronin_ct9a = { at = Vector3.new(-0.004, 0.017, -0.298), face = Vector3.new(0, 0.364, 0.931), w = 0.315, h = 0.125 }, -- (these four: measured on the models, 27 Dec 2026)
	ronin_cz4a = { at = Vector3.new(0.0005, 0.0106, -0.2965), face = Vector3.new(0, 0.255, 0.967), w = 0.322, h = 0.145 },
	pleiad_gdb = { at = Vector3.new(0.0015, 0.032, -0.265), face = Vector3.new(0, 0.473, 0.881), w = 0.319, h = 0.147 },
	pleiad_zc6 = { at = Vector3.new(-0.0095, 0.034, -0.259), face = Vector3.new(0.008, 0.233, 0.972), w = 0.261, h = 0.115 },
	ronin_cp9a = { at = Vector3.new(-0.0026, -0.0039, -0.3183), face = Vector3.new(-0.0000, 0.4475, 0.8943), w = 0.298, h = 0.118 }, -- the model's hood (tools/lambo/window_evo6.png), 2026-11-14
	pleiad_gc8 = { at = Vector3.new(0.0026, 0.0199, -0.2916), face = Vector3.new(0.0076, 0.2978, 0.9546), w = 0.288, h = 0.102 }, -- the model's four dials behind its front plate's holes (2026-11-15)
	-- the Land Cruzer 200 and the Alfard: over their models' own dial panels (owner, 2026-10-22: the
	-- LC200's sat too high, above the dash; "bring it down and match it exactly")
	toyoka_lc200 = { at = Vector3.new(0, 0.02, -0.247), face = Vector3.new(0, 0.12, 0.993), w = 0.267, h = 0.112 },
	toyoka_alfard = { at = Vector3.new(0.008, 0.053, -0.262), face = Vector3.new(0, 0.18, 0.984), w = 0.3, h = 0.12 },
	fire_pumper = { at = Vector3.new(0, 0.0564, -0.2258), face = Vector3.new(0, 0.469, 0.883), w = 0.38, h = 0.152 },
	fire_rescue = { at = Vector3.new(0, 0.1463, -0.1304), face = Vector3.new(0, 0.309, 0.951), w = 0.345, h = 0.135 },
	fire_ladder = { at = Vector3.new(0, 0.0649, -0.2597), face = Vector3.new(0, 0.469, 0.883), w = 0.437, h = 0.175 },
	police_hilux = { at = Vector3.new(0, 0.0937, -0.1741), face = Vector3.new(0, 0.242, 0.970), w = 0.345, h = 0.125 }, -- (2 Jan 2027, from the model file)
	police_mark2 = { at = Vector3.new(0, -0.0375, -0.178), face = Vector3.new(0, 0, 1), w = 0.29, h = 0.119 },
	police_crown = { at = Vector3.new(0, 0.0925, -0.1718), face = Vector3.new(0, 0.242, 0.970), w = 0.34, h = 0.123 },
	bnw_330i_g20 = { at = Vector3.new(-0.0009, 0.0168, -0.2387), face = Vector3.new(0.005, 0.326, 0.945), w = 0.337, h = 0.125 }, -- on the model's own screen (2026-11-08)
	bnw_530i = { at = Vector3.new(-0.003, 0.0057, -0.2492), face = Vector3.new(-0.007, 0.3171, 0.9484), w = 0.3461, h = 0.1269 },
	bnw_540i = { at = Vector3.new(0.0025, 0.0094, -0.2389), face = Vector3.new(0.006, 0.3482, 0.9374), w = 0.3791, h = 0.136 },
	bnw_m8gc = { at = Vector3.new(0.0106, 0.0113, -0.2609), face = Vector3.new(0, 0.5269, 0.8499), w = 0.3273, h = 0.1128 },
	bnw_x6 = { at = Vector3.new(0.0101, 0.0352, -0.1909), face = Vector3.new(0.034, 0.334, 0.942), w = 0.3494, h = 0.1211 },
	bnw_x7 = { at = Vector3.new(-0.0025, -0.0002, -0.257), face = Vector3.new(0.034, 0.334, 0.942), w = 0.3496, h = 0.1339 },
	lexis_lx700 = { at = Vector3.new(-0.011, 0.0755, -0.114), face = Vector3.new(-0.012, -0.069, 0.9975), w = 0.3288, h = 0.1511 },
	porsha_gt3 = { at = Vector3.new(-0.0019, 0.0302, -0.1999), face = Vector3.new(0, 0.2944, 0.9557), w = 0.4008, h = 0.1506 }, -- the 2019 model's five dial tubes (tools/lambo/window_gt3rs.png)
	-- the LP750 and LP700 on their 2026-11-04 models (owner: "go inside like the SVJ", "numbers blurry"): the whole
	-- screen behind each model's own frame, its ribs lying over it, cut to the openings (tools/lambo/window_*.png)
	lambrini_lp750 = { at = Vector3.new(0.0043, 0.0403, -0.2442), face = Vector3.new(-0.002, 0.107, 0.994), w = 0.37, h = 0.1486 },
	lambrini_lp700 = { at = Vector3.new(0.0027, 0.0379, -0.2421), face = Vector3.new(0, 0.108, 0.9942), w = 0.3328, h = 0.1367 },
	-- the third import job (2026-11-07): the owner's cluster photos, over the model's own ring
	lexis_lfa = { at = Vector3.new(-0.01, 0.0338, -0.1424), face = Vector3.new(0, 0.14, 0.99), w = 0.25, h = 0.1637 }, -- (down in the hood: tools/lambo/frame_probe.py)
	ferrara_599 = { at = Vector3.new(-0.002, 0.042, -0.2676), face = Vector3.new(0, 0.407, 0.913), w = 0.3616, h = 0.1365 }, -- the whole hood, a little bigger than the model's dials
	bentlee_contgt = { at = Vector3.new(0.0257, 0.0392, -0.1906), face = Vector3.new(-0.0362, 0.2718, 0.9617), w = 0.37, h = 0.14 }, -- in the model's bowls
	nisun_350z = { at = Vector3.new(0.0007, 0.0335, -0.1705), face = Vector3.new(0, 0.2843, 0.9587), w = 0.38, h = 0.14 }, -- in the model's pods
	astin_dbx = { at = Vector3.new(-0.0027, 0.0326, -0.2737), face = Vector3.new(0, 0.3076, 0.9515), w = 0.294, h = 0.112 }, -- on the model's screen
	audy_r8 = { at = Vector3.new(-0.012, 0.034, -0.2315), face = Vector3.new(0, 0.32, 0.9474), w = 0.3921, h = 0.1456 }, -- in the model's two pods and hood (tools/lambo/window_r8g1.png)
	audy_r8_4s = { at = Vector3.new(-0.0003, 0.0296, -0.2202), face = Vector3.new(-0.0007, 0.1175, 0.9931), w = 0.29, h = 0.1051 }, -- on the model's own screen (tools/lambo/window_r8g2.png)
	bnw_m5_e60 = { at = Vector3.new(-0.0034, 0.0360, -0.2591), face = Vector3.new(0, 0.1369, 0.9906), w = 0.286, h = 0.122 }, -- the model's hood opening (tools/lambo/window_e60.png)
	bentlee_bentayga = { at = Vector3.new(-0.0001, -0.0091, -0.2632), face = Vector3.new(0, 0.4672, 0.8841), w = 0.3168, h = 0.1327 }, -- in the model's wood hood, over both dials (tools/lambo/window_bentayga.png)
	bnw_m5_f90 = { at = Vector3.new(0.0006, 0.0059, -0.2445), face = Vector3.new(0, 0.349, 0.9371), w = 0.3409, h = 0.1267 }, -- on the 2022 model's own screen (341 x 132 mm, the hood hides the corners; the G20 picture's shape, 4 mm up)
	nisun_gtr = { at = Vector3.new(0.0017, 0.0253, -0.2084), face = Vector3.new(-0.002, 0.2507, 0.9681), w = 0.2597, h = 0.1202 }, -- on the model's own cluster quad (the 2013 model, 2026-11-10)
	audy_r8_lw = { at = Vector3.new(-0.0053, 0.0373, -0.2128), face = Vector3.new(0, 0.32, 0.9474), w = 0.3921, h = 0.1456 }, -- the same pods (its steering pieces' box sits 2 cm deeper: dials found by their picture in both models)
	bentz_sl65bs = { at = Vector3.new(0.022, 0.0715, -0.2433), face = Vector3.new(0, 0.2, 0.98), w = 0.234, h = 0.106 }, -- in the two bowls
	bentz_sls = { at = Vector3.new(0.0021, 0.0377, -0.2165), face = Vector3.new(0, 0.2, 0.98), w = 0.3163, h = 0.1342 }, -- in the model's hood, in front of its dials
	mclaran_12c = { at = Vector3.new(-0.0045, 0.0679, -0.1712), face = Vector3.new(0, 0.2, 0.98), w = 0.34, h = 0.12 }, -- in the model's own hood (tools/lambo/frame_probe.py)
	lexis_lfa_circuit = { at = Vector3.new(-0.01, 0.0338, -0.1424), face = Vector3.new(0, 0.14, 0.99), w = 0.25, h = 0.1637 },
	bentz_gls = { at = Vector3.new(-0.0073, 0.0551, -0.1773), face = Vector3.new(-0.007, 0.109, 0.994), w = 0.335, h = 0.1336 },
	bentz_s680 = { at = Vector3.new(-0.0003, 0.049, -0.1883), face = Vector3.new(0, 0.14, 0.99), w = 0.366, h = 0.146 },
	-- the second import job (2026-11-06): the screens behind each model's frame (tools/lambo/panel_preview.py)
	lambrini_lp640 = { at = Vector3.new(0.0065, -0.0464, -0.3043), face = Vector3.new(0, 0.245, 0.97), w = 0.3578, h = 0.1519 },
	lambrini_lp670 = { at = Vector3.new(0.0065, -0.0464, -0.3041), face = Vector3.new(0, 0.245, 0.97), w = 0.3578, h = 0.1519 },
	lambrini_urusp = { at = Vector3.new(0, 0.0163, -0.2308), face = Vector3.new(0, 0.107, 0.994), w = 0.3472, h = 0.0967 },
	ferrara_california = { at = Vector3.new(0.0163, 0.033, -0.3044), face = Vector3.new(0, 0.145, 0.989), w = 0.4114, h = 0.1627 },
	ferrara_458spider = { at = Vector3.new(0.001, 0.0276, -0.2746), face = Vector3.new(0, 0.16, 0.987), w = 0.3822, h = 0.1449 },
	ferrara_458speciale = { at = Vector3.new(0.0009, 0.0237, -0.2499), face = Vector3.new(0, 0.16, 0.987), w = 0.3822, h = 0.1449 },
	-- the Lamborghini imports: the Revuelto's own screen, the EVO's in all four Huracans
	lambrini_revuelto = { at = Vector3.new(0.0, 0.0597, -0.222), face = Vector3.new(0, 0.081, 0.997), w = 0.2841, h = 0.1045 },
	lambrini_huracan = { at = Vector3.new(0.0006, 0.0254, -0.2572), face = Vector3.new(0, 0.407, 0.914), w = 0.283, h = 0.0977 },
	lambrini_performante = { at = Vector3.new(0.0002, 0.0264, -0.2568), face = Vector3.new(0, 0.407, 0.914), w = 0.283, h = 0.0977 },
	lambrini_sto = { at = Vector3.new(0.0005, 0.0247, -0.2575), face = Vector3.new(0, 0.407, 0.914), w = 0.283, h = 0.0977 },
	lambrini_sterrato = { at = Vector3.new(0.0005, 0.0235, -0.2576), face = Vector3.new(0, 0.407, 0.914), w = 0.283, h = 0.0977 },
	-- the SVJ and SVJ 63 (owner, 2026-11-03: "put the cluster under that outline"): the whole screen
	-- fills their own cluster frame (the centre and both side windows), just behind the frame's
	-- ribs and edges so the frame lies over it like on the real car. Measured on the models
	-- (build/svj_bezel: depth across the frame from the driver's side; the picture's corners past
	-- the frame are cut away, tools/svj_cluster_mask.png). Was: over the screen picture only.
	lambrini_svj = { at = Vector3.new(-0.0016, 0.0524, -0.1748), face = Vector3.new(0.0007, 0.1363, 0.9907), w = 0.336, h = 0.136 },
	lambrini_svj63 = { at = Vector3.new(-0.0005, 0.0411, -0.229), face = Vector3.new(0, 0.11, 0.9939), w = 0.324, h = 0.132 },
} :: { [string]: { at: Vector3, face: Vector3, w: number, h: number } }

-- a second screen on the dash, the same way as CLUSTER_RECT (from the steering wheel's middle, metres right / up /
-- back): the BNR34's multi-function display on top of the dash (client/R34Mfd draws it), 2026-11-21
CarSkin.MFD_RECT = {
	nisun_r34 = { at = Vector3.new(-0.3496, 0.1309, -0.2107), face = Vector3.new(0, 0.087, 0.996), w = 0.128, h = 0.072 },
} :: { [string]: { at: Vector3, face: Vector3, w: number, h: number } }

-- live needles over a car's own dials, for models whose needles are only painted on (the
-- converted model has them painted out of its texture; owner: keep the car's own cluster, no
-- screen over it). Per dial: its middle from the middle of the steering wheel part, in metres
-- along the car's right / up / back, the way the dial face looks (towards the driver), the
-- needle length (m) and its scale: dial reading -> degrees clockwise from 12 o'clock, with more
-- points for an uneven scale (a rev counter squeezed below 3000). Units: kmh, mph or rpm.
-- kind "digits" is a live speed read-out instead (length = its width) where the model's own showed
-- a fixed number. Measured from the converted files (needle ends, labels) by tools in the notes.
-- part-needle cars whose needle came out too long from the model's needle part (owner,
-- 2026-10-22: the M5 E60 and M6 needles reached past the dials): times the measured length
CarSkin.NEEDLE_LENGTH = {
	bnw_m5_e60 = 0.66,
	bnw_m6_v10 = 0.66,
} :: { [string]: number }

-- (optional: bg / fg, a read-out's plate and text colours; kind "gear" is a live gear read-out)
-- (grow: a read-out's plate that much bigger than the printed box; withGear: the gear shown on the
-- read-out's left, owner, 2026-11-03: "I can't see the speed properly, make it visible")
-- (aspect: a read-out's height over its width, default 0.45; clear: no plate, only the text; font: its Enum.Font name)
export type DialSpec = { kind: string, unit: string, at: Vector3, face: Vector3, length: number, scale: string, bg: Color3?, fg: Color3?, grow: number?, withGear: boolean?, aspect: number?, clear: boolean?, font: string? }
CarSkin.DIAL_NEEDLES = {
	pleiad_zc6 = { { kind = "digits", unit = "kmh", at = Vector3.new(0.0300, 0.0137, -0.2552), face = Vector3.new(0, 0.2588, 0.9659), length = 0.0296, scale = "" } }, -- (28 Dec 2026) the speed in its new dials
	-- the Dearborn C346 (2026-11-06): its own dials, painted needles out (tools/logo_paint/dearb_focus_rs*)
	dearb_focus_rs = {
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.1041, 0.0343, -0.2566), face = Vector3.new(0, 0.3149, 0.9491), length = 0.0358, scale = "0:-127.3,1000:-94.9,2000:-62.6,3000:-30.2,4000:2.1,5000:34.5,6000:66.8,7000:99.2,8000:131.5" },
		{ kind = "speed", unit = "mph", at = Vector3.new(0.1028, 0.0349, -0.2568), face = Vector3.new(0, 0.3149, 0.9491), length = 0.0358, scale = "0:-131.0,20:-102.0,40:-73.1,60:-44.1,80:-15.1,100:13.9,120:42.9,140:71.9,160:100.9,180:129.9" },
		{ kind = "digits", unit = "mph", at = Vector3.new(-0.0026, 0.0817, -0.2471), face = Vector3.new(0.0005, 0.3156, 0.9489), length = 0.0255, scale = "", bg = Color3.fromRGB(44, 70, 142), fg = Color3.fromRGB(255, 255, 255) },
	},
	-- the Lamborghini imports (2026-11-04): the needles the models only had painted (their pictures are
	-- clean now, tools/lambo/gallardo_dials.py, cluster_art.py --live), with the speed and the gear live
	lambrini_lp570 = {
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.0828, 0.0354, -0.2191), face = Vector3.new(0.0015, 0.597, 0.8022), length = 0.0425, scale = "0:-129.7,1000:-103.2,2000:-76.6,3000:-52.1,4000:-27.5,5000:-3.6,6000:20.6,7000:46.0,8000:73.2,9000:99.5,10000:125.4" },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.083, 0.0354, -0.2191), face = Vector3.new(-0.0014, 0.597, 0.8022), length = 0.0424, scale = "0:-130.0,40:-99.8,70:-77.1,100:-53.8,130:-30.5,160:-9.0,190:12.5,220:33.5,250:56.3,280:78.9,310:102.3,340:125.2" },
		{ kind = "gear", unit = "", at = Vector3.new(0.0008, 0.0023, -0.1951), face = Vector3.new(0, 0.7421, 0.6703), length = 0.0586, scale = "", bg = Color3.fromRGB(22, 24, 28), fg = Color3.fromRGB(240, 240, 244), aspect = 0.17, font = "Sarpanch" },
	},
	lambrini_lp560 = { -- (the Superleggera's binnacle: tools/lambo/gallardo_dash.py)
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.083, 0.0183, -0.2448), face = Vector3.new(0.0015, 0.597, 0.8022), length = 0.0425, scale = "0:-129.7,1000:-103.2,2000:-76.6,3000:-52.1,4000:-27.5,5000:-3.6,6000:20.6,7000:46.0,8000:73.2,9000:99.5,10000:125.4" },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0828, 0.0183, -0.2448), face = Vector3.new(-0.0014, 0.597, 0.8022), length = 0.0424, scale = "0:-130.0,40:-99.8,70:-77.1,100:-53.8,130:-30.5,160:-9.0,190:12.5,220:33.5,250:56.3,280:78.9,310:102.3,340:125.2" },
		{ kind = "gear", unit = "", at = Vector3.new(0.0007, -0.0148, -0.2208), face = Vector3.new(0, 0.7421, 0.6703), length = 0.0586, scale = "", bg = Color3.fromRGB(22, 24, 28), fg = Color3.fromRGB(240, 240, 244), aspect = 0.17, font = "Sarpanch" },
	},
	-- the Chiron family (owner, 2026-11-03): the 2016 Chiron's own screen (its painted needle taken out)
	-- in all three, with a live needle on the 500 km/h dial, the speed and the gear in its box
	-- (tools/needle_specs.py; the box has the dark slate of the new dial picture, 28 Dec 2026)
	bugotti_chiron = {
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0000, 0.0263, -0.2540), face = Vector3.new(0.0132, 0.2962, 0.9550), length = 0.0300, scale = "0:-135.5,50:-108.4,100:-81.8,150:-55.3,200:-27.6,250:3.4,300:31.8,350:61.3,400:87.8,450:113.2,500:141.5" },
		{ kind = "digits", unit = "kmh", at = Vector3.new(-0.0019, -0.0113, -0.2419), face = Vector3.new(0.0184, 0.3036, 0.9526), length = 0.0177, scale = "", bg = Color3.fromRGB(32, 45, 67), fg = Color3.fromRGB(255, 255, 255), grow = 1.55, withGear = true },
	},
	bugotti_chiron_pursport = {
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0001, 0.0259, -0.2424), face = Vector3.new(0.0233, 0.3082, 0.9510), length = 0.0365, scale = "0:-135.3,50:-108.2,100:-81.6,150:-55.1,200:-27.4,250:3.6,300:32.0,350:61.5,400:88.0,450:113.4,500:141.7" },
		{ kind = "digits", unit = "kmh", at = Vector3.new(-0.0021, -0.0168, -0.2271), face = Vector3.new(0.0285, 0.3156, 0.9485), length = 0.0215, scale = "", bg = Color3.fromRGB(32, 45, 67), fg = Color3.fromRGB(255, 255, 255), grow = 1.55, withGear = true },
	},
	bugotti_chiron_supersport = {
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0001, 0.0257, -0.2500), face = Vector3.new(0.0242, 0.3042, 0.9523), length = 0.0361, scale = "0:-135.3,50:-108.2,100:-81.6,150:-55.1,200:-27.4,250:3.6,300:32.0,350:61.5,400:88.0,450:113.4,500:141.7" },
		{ kind = "digits", unit = "kmh", at = Vector3.new(-0.0021, -0.0166, -0.2351), face = Vector3.new(0.0294, 0.3116, 0.9498), length = 0.0213, scale = "", bg = Color3.fromRGB(32, 45, 67), fg = Color3.fromRGB(255, 255, 255), grow = 1.55, withGear = true },
	},

	lambrini_countach = { -- the 5000's own two big dials, redrawn sharp (tools/lambo/countach_art.py)
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0922, 0.0258, -0.1875), face = Vector3.new(-0.0086, 0.1833, 0.983), length = 0.0356, scale = "0:-135,40:-101.3,80:-67.5,120:-33.8,160:0,200:33.8,240:67.5,280:101.3,320:135" },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0908, 0.0258, -0.1875), face = Vector3.new(-0.0086, 0.1833, 0.983), length = 0.0359, scale = "0:-114.1,1000:-90,2000:-61,3000:-35.4,4000:-14,5000:10.4,6000:34,7000:58,8000:90,9000:118" },
	},
	astin_vantage = { -- V12 Vantage
		{ kind = "speed", unit = "mph", at = Vector3.new(-0.0517, 0.0515, -0.2403), face = Vector3.new(-0.0001, 0.3108, 0.9505), length = 0.0495, scale = "0:162,200:377" },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0591, 0.0515, -0.2403), face = Vector3.new(-0.0001, 0.3108, 0.9505), length = 0.0495, scale = "0:208,1000:181,2000:150,3000:119,4000:89,5000:61,6000:30,7000:-4,8000:-34" },
	},
	astin_db9 = { -- Vanquish
		{ kind = "speed", unit = "mph", at = Vector3.new(-0.0582, 0.0319, -0.2625), face = Vector3.new(-0, 0.3132, 0.9497), length = 0.045, scale = "0:162,206:383.5" },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0492, 0.0319, -0.2625), face = Vector3.new(-0, 0.3132, 0.9497), length = 0.045, scale = "0:208,1000:181,2000:150,3000:119,4000:89,5000:61,6000:30,7000:-4,8000:-34" },
	},
	bentlee_bentayga = { -- Bentayga
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.1002, -0.0152, -0.263), face = Vector3.new(-0.012, 0.4411, 0.8974), length = 0.0394, scale = "0:-123.7,4000:6.8,7000:102.3,8000:133.7" },
		{ kind = "speed", unit = "mph", at = Vector3.new(0.0965, -0.0163, -0.2622), face = Vector3.new(0.0126, 0.4677, 0.8838), length = 0.0474, scale = "0:-136.2,100:5.7,200:134.6" },
	},
	bentz_gle53 = { -- GLE coupe (labels too blurry to read: an even 240 degree sweep)
		{ kind = "speed", unit = "mph", at = Vector3.new(-0.0866, 0.0505, -0.2422), face = Vector3.new(0.0005, 0.1327, 0.9912), length = 0.0466, scale = "0:-120.0,200:120.0" },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0682, 0.0505, -0.2422), face = Vector3.new(0.0002, 0.1326, 0.9912), length = 0.0467, scale = "0:-120.0,8000:120.0" },
	},
	bentz_gt63s = { -- Dodger SRT
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.0959, 0.004, -0.2664), face = Vector3.new(-0.0179, 0.2773, 0.9606), length = 0.0439, scale = "0:-127.1,4000:20.1,7000:125.1" },
		{ kind = "speed", unit = "mph", at = Vector3.new(0.1096, 0.0033, -0.2624), face = Vector3.new(-0.0179, 0.2773, 0.9606), length = 0.0447, scale = "0:-122.2,200:123.0" },
	},
	brabos_g63 = { -- Brabus G63 (screen dials)
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0921, 0.0647, -0.2335), face = Vector3.new(-0.0011, 0.2758, 0.9612), length = 0.0435, scale = "0:-125.2,150:5.8,300:122.8" },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0698, 0.0673, -0.2341), face = Vector3.new(-0.0012, 0.2757, 0.9613), length = 0.0422, scale = "0:-127.7,4000:-0.9,8000:124.6" },
	},
	mazdo_rx8 = { -- RX-8 (rev counter and the speed read-out)
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.0021, 0.0463, -0.2049), face = Vector3.new(0, 0.18, 0.9837), length = 0.043, scale = "0:178.5,1000:201.4,4000:269.9,7000:347.7,10000:424.0" },
		{ kind = "digits", unit = "kmh", at = Vector3.new(0.0286, 0.0321, -0.2023), face = Vector3.new(0, 0.18, 0.9837), length = 0.0242, scale = "" },
	},
	porsha_boxster = { -- Boxster (labels too blurry to read: an even 243 degree sweep)
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.0008, 0.0489, -0.227), face = Vector3.new(0.0031, 0.2556, 0.9668), length = 0.0432, scale = "0:-122.0,8000:121.0" },
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0894, 0.0323, -0.2277), face = Vector3.new(-0.0042, 0.2663, 0.9639), length = 0.0346, scale = "0:-122.0,300:121.0" },
	},
	toyoka_lc300 = { -- Land Cruzer 300
		{ kind = "rpm", unit = "rpm", at = Vector3.new(-0.0853, 0.0288, -0.266), face = Vector3.new(0.0001, 0.1741, 0.9847), length = 0.0394, scale = "0:-110.9,4000:19.8,7000:119.7" },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.091, 0.03, -0.2662), face = Vector3.new(-0.0001, 0.1735, 0.9848), length = 0.0385, scale = "0:-113.0,140:-6.8,260:96.0" },
		{ kind = "digits", unit = "kmh", at = Vector3.new(-0.0041, 0.0646, -0.2678), face = Vector3.new(0.0007, 0.174, 0.9848), length = 0.0131, scale = "" },
	},
} :: { [string]: { DialSpec } }

CarSkin.LOW_ARMS = { audy_r8 = true, audy_r8_lw = true, audy_r8_4s = true, bnw_m5_e60 = true, bnw_m5_f90 = true, bnw_m4_f82 = true, bnw_m3_f80 = true, porsha_gt3 = true, bnw_m3_e92 = true, toyoka_chaser = true, toyoka_supra_mk4 = true, nisun_r34 = true, toyoka_ae86 = true, ronin_cp9a_champ = true, ronin_cp9a = true, pleiad_gc8 = true, bentlee_bentayga = true, nisun_gtr = true, bnw_330i_g20 = true, bentlee_contgt = true, nisun_350z = true, astin_dbx = true, ferrara_599 = true, mclaran_12c = true, bentz_sls = true, bentz_sl65bs = true, lexis_lfa = true, lexis_lfa_circuit = true, bentz_s680 = true, bentz_gls = true, lambrini_countach = true } :: { [string]: boolean }

-- dials drawn with no face of ours: only the needle over the model's own dial (its screen shows
-- through), per car and dial number
local GALLARDO_DIALS = {
	{ faceless = true, image = "rbxassetid://79007040683644", faceR = 120, needle = Color3.fromRGB(232, 56, 24), needleW = 6, hubRing = Color3.fromRGB(46, 48, 54), hubR = 18 },
	{ faceless = true, image = "rbxassetid://108838218351791", faceR = 120, needle = Color3.fromRGB(232, 56, 24), needleW = 6, hubRing = Color3.fromRGB(46, 48, 54), hubR = 18 },
}
-- (28 Dec 2026) the light faces are the Superleggera's (silver grey on the photos); the LP560 has black ones with grey-white
-- print. Its pictures' ids: DashGauges/Live.lua (all three, or it keeps the light set)
local LP560_DIALS = GALLARDO_DIALS
if DashLive.id("own_lp560") and DashLive.id("lp560_rpm") and DashLive.id("lp560_kmh") then
	LP560_DIALS = table.clone(GALLARDO_DIALS)
	for i, name in { "lp560_rpm", "lp560_kmh" } do
		LP560_DIALS[i] = table.clone(GALLARDO_DIALS[i])
		LP560_DIALS[i].image = DashLive.id(name)
	end
end
CarSkin.FACELESS_DIALS = {
	-- (the Gallardos' big dials redrawn sharp: tools/lambo/gallardo_art.py; faceR: the dial's rim, 100 = one needle length)
	lambrini_lp570 = GALLARDO_DIALS,
	lambrini_lp560 = LP560_DIALS,
	lambrini_countach = { -- (28 Dec: the two big needles are orange on the real car, the small ones amber as drawn)
		{ faceless = true, image = "rbxassetid://90634108999362", faceR = 124, needle = Color3.fromRGB(238, 124, 52), needleW = 6, hubRing = Color3.fromRGB(46, 48, 54), hubR = 16 },
		{ faceless = true, image = "rbxassetid://81321173656948", faceR = 124, needle = Color3.fromRGB(238, 124, 52), needleW = 6, hubRing = Color3.fromRGB(46, 48, 54), hubR = 16 },
	},
	bugotti_chiron = { { faceless = true, needle = Color3.fromRGB(225, 240, 255), needleW = 5 } },
	bugotti_chiron_pursport = { { faceless = true, needle = Color3.fromRGB(225, 240, 255), needleW = 5 } },
	bugotti_chiron_supersport = { { faceless = true, needle = Color3.fromRGB(225, 240, 255), needleW = 5 } },
} :: { [string]: { any } }

-- our converted cars' own needle parts ("Needle_<kind>", tools/share_cockpit.py), turned live by
-- Driving: the dial's middle from the middle of the steering wheel (m, right / up / back), the way
-- its face looks, its scale (reading -> degrees clockwise from 12 o'clock as the driver sees it) and
-- where the model's needle points as modelled ("rest", the same way). Kinds: speed (unit mph / kmh),
-- rpm (unit "redline": the car's own redline at our limiter), power (its top at full throttle and
-- revs), fuel (nearly full), oil (warms up after the start). Measured with tools/needle_specs.py.
-- The Veyron family (owner, 2026-11-03): the 16.4's own dials and needles in all three (since the
-- owner's "the cluster doesn't look smooth", the 16.4's whole binnacle in the Super Sport and GS Vitesse).
export type OwnNeedle = { kind: string, unit: string, at: Vector3, face: Vector3, length: number, scale: string, rest: number }
CarSkin.OWN_NEEDLES = {
	bnw_m3_f80 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "mph", at = Vector3.new(-0.0615, 0.0345, -0.2573), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0400, scale = "0:-120,200:120", rest = -120 },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0625, 0.0345, -0.2573), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0400, scale = "0:-120,8000:120", rest = -120 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1365, 0.0091, -0.2515), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0175, scale = "0:-90,1:90", rest = -90 },
		{ kind = "oil", unit = "f", at = Vector3.new(0.1375, 0.0091, -0.2515), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0175, scale = "160:-90,340:90", rest = -90 },
	},
	lexis_lx570 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0731, 0.0594, -0.2092), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0375, scale = "0:-133,260:133", rest = -133 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0787, 0.0594, -0.2092), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0300, scale = "0:-133,7000:133", rest = -133 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.1411, 0.0374, -0.2086), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0130, scale = "0:142,1:38", rest = 142 },
	},
	bentz_g63 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0765, 0.0437, -0.1960), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0345, scale = "0:-180,40:-130,280:90", rest = -180 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0765, 0.0437, -0.1960), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0345, scale = "0:-180,8000:90", rest = -180 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.0569, 0.0247, -0.1959), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0118, scale = "0:-180,1:0", rest = -180 },
	},
	bentz_cls63s = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0000, 0.0268, -0.2208), face = Vector3.new(-0.0000, 0.2419, 0.9703), length = 0.0505, scale = "0:-123.5,200:52.9,320:123.5", rest = -123.5 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.1005, 0.0157, -0.2139), face = Vector3.new(-0.0000, 0.2419, 0.9703), length = 0.0318, scale = "0:-133,8000:134.2", rest = -133 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1090, 0.0132, -0.2133), face = Vector3.new(-0.0000, 0.2419, 0.9703), length = 0.0245, scale = "0:-128,1:-52", rest = -128 },
	},
	bentz_cla45 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0900, 0.0271, -0.2253), face = Vector3.new(-0.0000, 0.2419, 0.9703), length = 0.0415, scale = "0:-180,120:-92,320:88", rest = -180 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0900, 0.0271, -0.2253), face = Vector3.new(-0.0000, 0.2419, 0.9703), length = 0.0415, scale = "0:-180,8000:87", rest = -180 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.0665, 0.0057, -0.2244), face = Vector3.new(-0.0000, 0.2419, 0.9703), length = 0.0118, scale = "0:-180,1:0", rest = -180 },
	},
	lexis_lfa_circuit = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0036, 0.0323, -0.2115), face = Vector3.new(-0.0000, 0.1409, 0.9900), length = 0.0440, scale = "0:-180,9000:90", rest = -180 },
	},
	lexis_lfa = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0036, 0.0323, -0.2115), face = Vector3.new(-0.0000, 0.1409, 0.9900), length = 0.0440, scale = "0:-180,9000:90", rest = -180 },
	},
	ronin_cp9a_champ = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0011, -0.0033, -0.3179), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0385, scale = "0:-124,180:99.2", rest = -124 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0998, -0.0084, -0.3153), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0310, scale = "0:-132,9000:130", rest = -132 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.1208, -0.0287, -0.3052), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0195, scale = "0:-119,1:-60", rest = -119 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.1223, 0.0035, -0.3213), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0195, scale = "0:-119,1:-60", rest = -119 },
	},
	ronin_cp9a = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0011, -0.0033, -0.3179), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0385, scale = "0:-124,180:99.2", rest = -124 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0998, -0.0084, -0.3153), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0310, scale = "0:-132,9000:130", rest = -132 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.1208, -0.0287, -0.3052), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0195, scale = "0:-119,1:-60", rest = -119 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.1223, 0.0035, -0.3213), face = Vector3.new(-0.0000, 0.4472, 0.8944), length = 0.0195, scale = "0:-119,1:-60", rest = -119 },
	},
	bnw_m4_f82 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "mph", at = Vector3.new(-0.0615, 0.0345, -0.2573), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0400, scale = "0:-120,200:120", rest = -120 },
		{ kind = "rpm", unit = "rpm", at = Vector3.new(0.0625, 0.0345, -0.2573), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0400, scale = "0:-120,8000:120", rest = -120 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1365, 0.0091, -0.2515), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0175, scale = "0:-90,1:90", rest = -90 },
		{ kind = "oil", unit = "f", at = Vector3.new(0.1375, 0.0091, -0.2515), face = Vector3.new(-0.0000, 0.2250, 0.9744), length = 0.0175, scale = "160:-90,340:90", rest = -90 },
	},
	toyoka_supra_mk4 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.1215, 0.0074, -0.2342), face = Vector3.new(0.0001, 0.1565, 0.9877), length = 0.0412, scale = "0:-107,20:-88,40:-59,60:-29,80:0,100:30,120:60,140:90,160:121,180:150", rest = -107 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0013, 0.0338, -0.2426), face = Vector3.new(0.0001, 0.1565, 0.9877), length = 0.0386, scale = "0:-115,1000:-90,2000:-60,3000:-30,4000:0,5000:30,6000:60,7000:90,8000:120", rest = -115 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.1072, 0.0122, -0.2389), face = Vector3.new(0.0001, 0.1565, 0.9877), length = 0.0291, scale = "0:-90,1:0", rest = -90 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.1383, -0.0250, -0.2298), face = Vector3.new(0.0001, 0.1565, 0.9877), length = 0.0382, scale = "0:-88,1:-24", rest = -96 },
	},
	toyoka_ae86 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0663, 0.0240, -0.2380), face = Vector3.new(-0.0000, 0.6281, 0.7781), length = 0.0455, scale = "0:-115,180:97", rest = -115 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0522, 0.0240, -0.2380), face = Vector3.new(-0.0000, 0.6281, 0.7781), length = 0.0455, scale = "0:-115,8000:91", rest = -115 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1448, 0.0019, -0.2224), face = Vector3.new(-0.0000, 0.6281, 0.7781), length = 0.0170, scale = "0:-40,1:40", rest = -40 },
		{ kind = "oilBar", unit = "bar", at = Vector3.new(0.1002, 0.0019, -0.2224), face = Vector3.new(-0.0000, 0.6281, 0.7781), length = 0.0170, scale = "0:-40,8:40", rest = -40 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.1402, 0.0019, -0.2224), face = Vector3.new(-0.0000, 0.6281, 0.7781), length = 0.0170, scale = "0:-40,1:40", rest = -40 },
	},
	pleiad_gc8 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0082, 0.0267, -0.2810), face = Vector3.new(-0.0000, 0.3060, 0.9520), length = 0.0370, scale = "0:-137,9000:128", rest = -137 },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.1092, 0.0200, -0.2789), face = Vector3.new(-0.0000, 0.3060, 0.9520), length = 0.0320, scale = "0:-134,180:124", rest = -134 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1183, 0.0203, -0.2796), face = Vector3.new(-0.0000, 0.3060, 0.9520), length = 0.0170, scale = "0:-91,1:4", rest = -91 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(-0.0753, 0.0203, -0.2796), face = Vector3.new(-0.0000, 0.3060, 0.9520), length = 0.0170, scale = "0:-91,1:4", rest = -91 },
	},
	ronin_cz4a = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0905, 0.0074, -0.3196), face = Vector3.new(-0.0000, 0.2545, 0.9671), length = 0.0450, scale = "0:-180,300:90", rest = -180 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0875, 0.0074, -0.3196), face = Vector3.new(-0.0000, 0.2545, 0.9671), length = 0.0450, scale = "0:-180,9000:90", rest = -180 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.0285, -0.0042, -0.3165), face = Vector3.new(-0.0000, 0.2545, 0.9671), length = 0.0568, scale = "0:75.1,1:104.9", rest = 104.9 },
	},
	ronin_ct9a = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.1015, 0.0011, -0.2588), face = Vector3.new(-0.0000, 0.3420, 0.9397), length = 0.0385, scale = "0:-112,260:110", rest = -112 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0030, 0.0051, -0.2603), face = Vector3.new(-0.0000, 0.3420, 0.9397), length = 0.0410, scale = "0:-110,9000:67", rest = -110 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.0906, -0.0207, -0.2508), face = Vector3.new(-0.0000, 0.3420, 0.9397), length = 0.0195, scale = "0:-136,1:-44", rest = -136 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.0996, 0.0254, -0.2676), face = Vector3.new(-0.0000, 0.3420, 0.9397), length = 0.0195, scale = "0:-132,1:-45", rest = -132 },
	},
	pleiad_zc6 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0866, 0.0063, -0.2532), face = Vector3.new(-0.0000, 0.2588, 0.9659), length = 0.0345, scale = "0:138,260:383.2", rest = 138 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0000, 0.0208, -0.2571), face = Vector3.new(-0.0000, 0.2588, 0.9659), length = 0.0425, scale = "0:-137.5,7400:31.6,9000:68.15", rest = -137.5 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.0994, 0.0171, -0.2561), face = Vector3.new(-0.0000, 0.2588, 0.9659), length = 0.0190, scale = "0:90,1:0", rest = 90 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.0986, -0.0096, -0.2490), face = Vector3.new(-0.0000, 0.2588, 0.9659), length = 0.0175, scale = "0:180,1:90", rest = 180 },
	},
	pleiad_gdb = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0020, 0.0039, -0.2739), face = Vector3.new(-0.0000, 0.4833, 0.8755), length = 0.0375, scale = "0:-126,9000:126", rest = -126 },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0965, -0.0179, -0.2659), face = Vector3.new(-0.0000, 0.4833, 0.8755), length = 0.0320, scale = "0:-125,260:125", rest = -125 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1160, -0.0188, -0.2654), face = Vector3.new(-0.0000, 0.4833, 0.8755), length = 0.0145, scale = "0:-134,1:-46", rest = -62 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(-0.0850, -0.0188, -0.2654), face = Vector3.new(-0.0000, 0.4833, 0.8755), length = 0.0145, scale = "0:127,1:53", rest = 127 },
	},
	nisun_r34 = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0526, 0.0676, -0.1579), face = Vector3.new(-0.0000, 0.3300, 0.9440), length = 0.0378, scale = "0:-125,1000:-116,2000:-100,3000:-86,4000:-56,5000:-23,6000:5,7000:36,8000:67,9000:95,10000:123", rest = -125 },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.0535, 0.0676, -0.1579), face = Vector3.new(-0.0000, 0.3300, 0.9440), length = 0.0378, scale = "0:-125,180:125", rest = -125 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(-0.1256, 0.0374, -0.1473), face = Vector3.new(-0.0000, 0.3300, 0.9440), length = 0.0193, scale = "0:129,1:52", rest = 129 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.1256, 0.0374, -0.1473), face = Vector3.new(-0.0000, 0.3300, 0.9440), length = 0.0193, scale = "0:-131,1:-50", rest = -131 },
	},
	nisun_gtr = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0820, 0.0243, -0.2299), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0345, scale = "0:-232.5,20:-211.0,40:-189.5,60:-168.0,80:-146.5,100:-125.0,130:-103.5,160:-82.0,190:-60.5,220:-39.0,250:-17.5,280:4.0,310:25.5,340:47.0", rest = -232.5 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0020, 0.0331, -0.2304), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0440, scale = "0:-133,8000:71", rest = -133 },
		{ kind = "fuel", unit = "share", at = Vector3.new(0.0810, 0.0092, -0.2247), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0215, scale = "0:-131,1:-48", rest = -72 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.1165, 0.0300, -0.2319), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0205, scale = "0:-131,1:-48", rest = -92 },
	},
	nisun_350z = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "rpm", unit = "redline", at = Vector3.new(-0.0035, 0.0554, -0.1575), face = Vector3.new(-0.0000, 0.1908, 0.9816), length = 0.0440, scale = "0:-125,9000:125", rest = -125 },
		{ kind = "speed", unit = "kmh", at = Vector3.new(0.1100, 0.0373, -0.1540), face = Vector3.new(-0.0000, 0.1908, 0.9816), length = 0.0370, scale = "0:-126,180:108", rest = -126 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1390, 0.0373, -0.1540), face = Vector3.new(-0.0000, 0.1908, 0.9816), length = 0.0200, scale = "0:132,1:46", rest = 132 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(-0.0940, 0.0373, -0.1540), face = Vector3.new(-0.0000, 0.1908, 0.9816), length = 0.0200, scale = "0:-137,1:-51", rest = -137 },
		{ kind = "volt", unit = "volt", at = Vector3.new(-0.4844, 0.0850, -0.2524), face = Vector3.new(0.2502, 0.0500, 0.9669), length = 0.0226, scale = "8:-60,16:60", rest = -60 },
		{ kind = "oilBar", unit = "bar", at = Vector3.new(-0.4069, 0.0850, -0.2729), face = Vector3.new(0.2502, 0.0500, 0.9669), length = 0.0226, scale = "0:-60,8:60", rest = -60 },
	},
	toyoka_chaser = { -- (27 Dec 2026) its new cabin, tools/cabins
		{ kind = "speed", unit = "kmh", at = Vector3.new(-0.0590, 0.0554, -0.2515), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0360, scale = "0:-135,180:135", rest = -135 },
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0770, 0.0554, -0.2515), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0360, scale = "0:-135,8000:135", rest = -135 },
		{ kind = "fuel", unit = "share", at = Vector3.new(-0.1230, 0.0535, -0.2508), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0190, scale = "0:-145,1:-35", rest = -52 },
		{ kind = "waterCH", unit = "share", at = Vector3.new(0.1590, 0.0535, -0.2508), face = Vector3.new(-0.0000, 0.3256, 0.9455), length = 0.0190, scale = "0:-145,1:-35", rest = -145 },
	},
	bugotti_veyron = {
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0010, 0.0546, -0.2309), face = Vector3.new(-0.0006, 0.3105, 0.9506), length = 0.0511, scale = "0:-123.9,1000:-93.5,2000:-62.7,3000:-32.0,4000:0.0,5000:33.4,6000:63.4,7000:93.5,8000:124.1", rest = 125.8 },
		{ kind = "speed", unit = "mph", at = Vector3.new(0.0950, 0.0147, -0.2081), face = Vector3.new(-0.0127, 0.3023, 0.9531), length = 0.0359, scale = "0:-132.7,20:-116.3,40:-98.2,60:-79.1,80:-58.3,100:-38.4,120:-16.4,140:4.9,160:25.1,180:45.8,200:62.0,220:80.2,240:97.2,260:113.4,280:129.6", rest = 127.8 },
		{ kind = "power", unit = "ps", at = Vector3.new(-0.0946, 0.0117, -0.2075), face = Vector3.new(0.0098, 0.2984, 0.9544), length = 0.0331, scale = "0:-125.3,100:-101.8,200:-76.7,300:-51.9,400:-26.9,500:2.5,600:28.0,700:55.0,800:77.5,900:101.6,1001:125.3", rest = 124.2 },
		{ kind = "fuel", unit = "gal", at = Vector3.new(0.0870, 0.0795, -0.2271), face = Vector3.new(-0.0118, 0.1568, 0.9876), length = 0.0163, scale = "0:-122.5,5:-71.1,10:-23.5,15:26.1,20:73.9,25:124.1", rest = 122.6 },
		{ kind = "oil", unit = "f", at = Vector3.new(-0.0852, 0.0796, -0.2270), face = Vector3.new(0.0119, 0.1534, 0.9881), length = 0.0161, scale = "50:-122.7,100:-72.2,150:-23.8,200:22.2,250:73.2,300:126.9", rest = 122.4 },
	},
	bugotti_veyron_sport = {
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0037, 0.0509, -0.1961), face = Vector3.new(-0.0015, 0.2749, 0.9615), length = 0.0517, scale = "0:-123.8,1000:-93.3,2000:-62.6,3000:-31.9,4000:0.2,5000:33.5,6000:63.5,7000:93.6,8000:124.2", rest = 125.9 },
		{ kind = "speed", unit = "mph", at = Vector3.new(0.0990, 0.0094, -0.1743), face = Vector3.new(-0.0478, 0.2899, 0.9559), length = 0.0364, scale = "0:-133.1,20:-116.8,40:-98.6,60:-79.6,80:-58.8,100:-38.8,120:-16.8,140:4.5,160:24.7,180:45.3,200:61.6,220:79.7,240:96.8,260:112.9,280:129.1", rest = 127.4 },
		{ kind = "power", unit = "ps", at = Vector3.new(-0.0935, 0.0066, -0.1741), face = Vector3.new(-0.0325, 0.2622, 0.9645), length = 0.0336, scale = "0:-125.9,100:-102.4,200:-77.2,300:-52.4,400:-27.4,500:1.9,600:27.4,700:54.4,800:77.0,900:101.0,1001:124.8", rest = 123.6 },
		{ kind = "fuel", unit = "gal", at = Vector3.new(0.0911, 0.0759, -0.1911), face = Vector3.new(-0.0078, 0.1365, 0.9906), length = 0.0164, scale = "0:-122.3,5:-71.0,10:-23.3,15:26.2,20:74.1,25:124.3", rest = 122.9 },
		{ kind = "oil", unit = "f", at = Vector3.new(-0.0838, 0.0763, -0.1913), face = Vector3.new(0.0061, 0.0766, 0.9970), length = 0.0162, scale = "50:-122.6,100:-72.2,150:-23.8,200:22.2,250:73.2,300:126.9", rest = 122.2 },
	},
	bugotti_veyron_top = {
		{ kind = "rpm", unit = "redline", at = Vector3.new(0.0050, 0.0513, -0.1909), face = Vector3.new(-0.0014, 0.2748, 0.9615), length = 0.0517, scale = "0:-123.7,1000:-93.3,2000:-62.6,3000:-31.9,4000:0.2,5000:33.5,6000:63.5,7000:93.6,8000:124.2", rest = 125.9 },
		{ kind = "speed", unit = "mph", at = Vector3.new(0.1002, 0.0097, -0.1691), face = Vector3.new(-0.0478, 0.2898, 0.9559), length = 0.0363, scale = "0:-133.1,20:-116.8,40:-98.6,60:-79.5,80:-58.8,100:-38.8,120:-16.8,140:4.5,160:24.7,180:45.4,200:61.6,220:79.7,240:96.8,260:113.0,280:129.2", rest = 127.4 },
		{ kind = "power", unit = "ps", at = Vector3.new(-0.0921, 0.0070, -0.1689), face = Vector3.new(-0.0324, 0.2621, 0.9645), length = 0.0335, scale = "0:-125.9,100:-102.4,200:-77.2,300:-52.4,400:-27.4,500:1.9,600:27.5,700:54.4,800:77.0,900:101.0,1001:124.8", rest = 123.6 },
		{ kind = "fuel", unit = "gal", at = Vector3.new(0.0923, 0.0762, -0.1859), face = Vector3.new(-0.0077, 0.1364, 0.9906), length = 0.0164, scale = "0:-122.3,5:-70.9,10:-23.3,15:26.3,20:74.1,25:124.3", rest = 122.9 },
		{ kind = "oil", unit = "f", at = Vector3.new(-0.0824, 0.0766, -0.1861), face = Vector3.new(0.0061, 0.0765, 0.9971), length = 0.0162, scale = "50:-122.6,100:-72.2,150:-23.8,200:22.3,250:73.3,300:126.9", rest = 122.2 },
	},
} :: { [string]: { OwnNeedle } }

-- cars that take another model's cabin (dash, seats, steering wheel, gauges), lined up on the
-- driver's eye; rear: how far behind the eye the swap reaches (studs: front seats only, or rear too)
CarSkin.INTERIOR_DONOR = {
	-- (porsha_gt3 has its own cabin since its 2019 model, 2026-11-13; before: the 718 cockpit, owner 2026-10-16)
	-- owner (2026-10-13): the Panamera's own cluster is broken; the 718 Boxster's cockpit goes in
	porsha_panamera = { from = "porsha_boxster", rear = 1.8 },
	-- owner (2026-10-13): the 458 Italia keeps its body and takes the 458 Speciale's cabin (a cabin
	-- donor only, not a car in the roster); its own Ferrari cluster design stays
	ferrara_458 = { from = "ferrara_458s", rear = 1.8 },
	-- owner (2026-10-18): the GLE takes the 2017 C63 AMG coupe's cockpit (a cabin
	-- donor only, not a car in the roster)
	bentz_gle53 = { from = "bentz_c63c", rear = 1.8 },
} :: { [string]: { from: string, rear: number } }

-- cars that keep their model's own cluster as it is, with nothing of ours drawn over it. (The LP750
-- was here, 2026-10-23, but its own screen is only a picture: owner, the same day, "the SV cluster
-- isn't working". It now has the live AventadorSV screen exactly over its own one.)
CarSkin.KEEP_OWN_CLUSTER = {} :: { [string]: boolean }

-- a drawn cluster's line-up over the car's own hood where it isn't measured (CLUSTER_RECT):
-- { right, up, forward } in studs and a size factor, checked from the driver's eye in Studio
-- cabin colours by texture, for converted cabins whose plain-colour textures came out wrong (the
-- Aventador SV's dash, door cards and floor came out white; the real SV cabin is black Alcantara and
-- leather: owner, 2026-10-24, "fix those white stuffs like dashboard and doors on the lp 700-4 and
-- lp 750"). Keyed by the cabin's car id (so the LP700, in the SV's cabin, gets it too).
type CabinLook = { color: Color3, material: Enum.Material, variant: string? }
CarSkin.CABIN_RECOLOUR = {
} :: { [string]: { [string]: CabinLook } }

-- model parts hidden by name, per cabin (the SV's own cluster screen is only a picture: the live
-- AventadorSV / LP700 designs cover it; owner, 2026-10-24: "hide the old already in cluster")
CarSkin.HIDE_PARTS = {
	lambrini_lp750 = { Body_Screen = true, Body_Screen2 = true, Body_Screen3 = true }, -- (the live screen stands in for them, behind the frame)
} :: { [string]: { [string]: boolean } }

-- a matte black panel behind a swapped-in dash, closing gaps where the donor cabin doesn't meet
-- the car's own body (the LP700 in the SV's cabin: its front wheel showed through the passenger
-- side of the dash). Studs from the eye: back / front (forward), top / bottom (down).
CarSkin.FIREWALL = {
} :: { [string]: { back: number, front: number, top: number, bottom: number } }

-- steering wheels modelled on each car's real one, without makers' logos or badges (owner,
-- 2026-10-24: "re model all cars steering wheel to match like the actual real life one"). Made
-- with Studio's mesh generator from a description of each real wheel and kept in
-- ReplicatedStorage.SteeringWheels (one MeshPart per design, facing -Z, rim across its width).
-- STEER_FIT: how much of the car's own wheel diameter the new rim fills.
CarSkin.STEER_FIT = 1.02
CarSkin.STEER_MODEL = {
	-- Lamborghini
	-- (the LP700 and the SV keep their models' own wheels: owner, 2026-11-04)
	lambrini_urus = "AventadorFlat",
	-- Ferrari
	ferrara_f430 = "FerrariF430",
	ferrara_458 = "Ferrari458",
	-- the other supercars and hypercars
	lexis_lc500 = "LexusSport", -- (audy_r8 keeps its 2010 model's own wheel, bnw_m5_e60 its 2009 model's)
	porsha_boxster = "Porsche", porsha_panamera = "Porsche", maseroti_levante = "LexusSport", -- (porsha_gt3 keeps its 2019 model's own wheel)
	-- (nisun_gtr keeps its 2013 model's own wheel)
	-- BMW
	bnw_530i = "BMWM", bnw_540i = "BMWM", -- (bnw_m4_f82 keeps its 2018 model's own wheel; bnw_m3_e92 wears the 2009 E60 model's wheel, owner 2026-11-13: parts SteeringWheel_t20 in its own model)
	bnw_m6_v10 = "BMWM", bnw_m8gc = "BMWM", bnw_x6 = "BMWM", bnw_x7 = "BMWM", bnw_750li = "BMWM",
	bnw_m5_f10 = "BMWM", -- (bnw_m5_f90 keeps its 2022 model's own wheel)
	-- Mercedes
	bentz_gle53 = "AMGFlat", brabos_g63 = "AMGFlat", -- (28 Dec: the CLA 45, CLS 63 and G63 have their new cabins' own wheels)
	bentz_e63s = "AMGFlat", bentz_e400 = "AMGFlat",
	bentz_e300 = "MercLuxury", bentz_s63 = "MercLuxury", 
	bentz_190e = "Merc90s", bentz_s65_w221 = "Merc90s",
	-- luxury
	rolls_wraith = "Rolls", rolls_cullinan = "Rolls", -- (bentlee_bentayga keeps its 2018 model's own wheel)
	astin_db9 = "Aston", astin_vantage = "Aston",
	-- American
	chevo_c6 = "AmericanFlat", chevo_c7 = "AmericanFlat", chevo_camaro = "AmericanFlat", dodger_challenger = "Dodge", bentz_gt63s = "Dodge",
	-- Japanese and the rest
	mazdo_rx7 = "JDM90s", -- (toyoka_chaser, toyoka_supra_mk4 and nisun_r34 keep their models' own wheels since their conversions of 2026-11-14 / 11-21)
	mazdo_rx8 = "RX8",
	-- (bugotti_veyron had the generated "Veyron" wheel; the new Veyrun models of 2026-11-03 keep their
	-- own, owner: "use the steering wheel which came from the model")
	toyoka_camri = "ToyotaModern", toyoka_crown = "ToyotaModern", toyoka_alfard = "ToyotaModern", toyoka_lc200 = "ToyotaModern",
	toyoka_lc300 = "ToyotaModern", lexis_lx700 = "ToyotaModern",
	xiaomo_su7 = "EV", byt_u8 = "EV", byt_seal = "EV", kio_ev6 = "EV",
	suzaki_swift = "Compact", toyoka_belta = "Compact",
} :: { [string]: string }

CarSkin.CLUSTER_SHIFT = {} :: { [string]: { number } }

-- steering wheels (owner, 2026-10-24: "fix all of the steering wheels bad color and if it doesnt
-- match the actual real one fix it", then "the steering wheels looks too rough make it better like
-- a mix of carbon and alcantara"). Leather's bumpy texture read as rough, so: the rim is smooth matte
-- Alcantara, the spokes and trim carbon weave (the "CL_Carbon" material variant in MaterialService:
-- the Creator Store's "SEAMLESS CARBON FIBER TEXTURE", image 6648098751). A wheel made of several
-- parts gets both (its biggest plain part is the rim); textured, metal and chrome parts stay. A
-- converted car whose wheel came in as one part with one texture (grey, or the wrong patches) can
-- only take one finish, the Alcantara; the per-material wheels in the import packs cars_21-34 then
-- get the mix.
local ALCANTARA = { color = Color3.fromRGB(34, 34, 37), material = Enum.Material.SmoothPlastic, variant = "" }
local CARBON = { color = Color3.fromRGB(62, 62, 68), material = Enum.Material.Plastic, variant = "CL_Carbon" }

local function finish(p: BasePart, look: { color: Color3, material: Enum.Material, variant: string })
	if p:IsA("MeshPart") then
		p.TextureID = ""
	end
	for _, d in p:GetChildren() do
		if d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") then
			d:Destroy()
		end
	end
	p.Color = look.color
	p.Material = look.material
	p.MaterialVariant = look.variant
end

-- a wheel part that is plain (no texture of its own, not metal, chrome, glass or a light)
local function plainSteerPart(p: BasePart): boolean
	local mat = p.Material
	return not (p:IsA("MeshPart") and p.TextureID ~= "")
		and not p:FindFirstChildOfClass("SurfaceAppearance")
		and mat ~= Enum.Material.Metal
		and mat ~= Enum.Material.Neon
		and mat ~= Enum.Material.Glass
		and mat ~= Enum.Material.DiamondPlate
		and mat ~= Enum.Material.Foil
		and p.Reflectance < 0.3
		and p.Transparency < 0.5
end

-- the steering wheel's clones: one part (a converted single-texture wheel) or several
local function restyleSteer(parts: { BasePart })
	local meshes = {}
	for _, p in parts do
		if p:IsA("MeshPart") then
			table.insert(meshes, p)
		end
	end
	if #meshes == 1 then
		for _, p in parts do
			finish(p, ALCANTARA)
		end
		return
	end
	local plain = {}
	for _, p in parts do
		if plainSteerPart(p) then
			table.insert(plain, p)
		end
	end
	local rim, best = nil, 0
	for _, p in plain do
		local extent = math.max(p.Size.X, p.Size.Y, p.Size.Z)
		if extent > best then
			rim, best = p, extent
		end
	end
	for _, p in plain do
		finish(p, if p == rim then ALCANTARA else CARBON)
	end
end

-- cars that take only another model's steering wheel, put where their own one sits
CarSkin.STEER_DONOR = {
	bnw_x6 = "bnw_750li", -- owner (2026-10-22): the X6's own wheel looked bad; the 7 Series' one
	toyoka_alfard = "toyoka_lc300", -- its own wheel has the maker's logo printed on (owner: no logos)
} :: { [string]: string }

type Template = { part: MeshPart, offset: CFrame }
type GenericWheel = { x: number, parts: { Template }, fixed: { Template }? }
type Imported = {
	body: { [string]: Template },
	wheel: { [string]: Template },
	plate: CFrame?,
	exhausts: { Vector3 },
	-- set for any other car model (Creator Store, bought, hand-made): parts keep
	-- their own look and each corner's wheel parts ride on our wheel
	generic: { [string]: GenericWheel }?,
	-- the model's own steering wheel (turns with the steering) and driver's eye, in ground space
	steer: { mount: CFrame, parts: { Template }, radius: number }?,
	eye: Vector3?,
	-- where the live gauges go: on the dash surface behind the wheel, facing the driver (ground space)
	cluster: CFrame?,
	-- the model's own gauge needles (parts), turned by Driving; ownGauges also counts on-screen needles
	gauges: { { kind: string, pivot: CFrame, parts: { Template }, scale: string?, rest: number?, unit: string? } }?,
	ownGauges: boolean?,
	ownNeedles: boolean?, -- its needles are our converted model's own (OWN_NEEDLES): no drawn cluster
	clusterSize: Vector2?,
	-- where the red glow behind the tail lamps goes (ground space)
	tailGlow: Vector3?,
	-- (2026-11-08) scissor doors cut from the model (CarModels.<id>@doors): each door's hinge (ground space, its X axis
	-- the turning axis), its parts round the hinge and how far it opens (degrees). The same parts also sit in body,
	-- closed (attribute DoorSide), for the lite bodies.
	doors: { [string]: { hinge: CFrame, parts: { Template }, open: number } }?,
}
type Look = { material: Enum.Material, color: Color3?, reflectance: number, transparency: number, shadow: boolean }

local TRIM = Color3.fromRGB(16, 16, 18)
local LOOKS: { [string]: Look } = {
	Paint = { material = Enum.Material.SmoothPlastic, reflectance = 0.2, transparency = 0, shadow = true },
	Accent = { material = Enum.Material.SmoothPlastic, reflectance = 0.2, transparency = 0, shadow = true },
	Trim = { material = Enum.Material.SmoothPlastic, color = TRIM, reflectance = 0.05, transparency = 0, shadow = true },
	Chrome = { material = Enum.Material.SmoothPlastic, color = Color3.fromRGB(196, 200, 208), reflectance = 0.45, transparency = 0, shadow = false },
	Glass = { material = Enum.Material.SmoothPlastic, color = Color3.new(0, 0, 0), reflectance = 0, transparency = 0.9, shadow = false }, -- (owner, 2026-10-23: every windshield black SmoothPlastic, 0.9)
	Lamp = { material = Enum.Material.Neon, color = Color3.fromRGB(236, 243, 255), reflectance = 0, transparency = 0, shadow = false },
	Tail = { material = Enum.Material.Neon, color = Color3.fromRGB(150, 0, 6), reflectance = 0, transparency = 0, shadow = false },
	Drl = { material = Enum.Material.Neon, reflectance = 0, transparency = 0, shadow = false },
	Plate = { material = Enum.Material.SmoothPlastic, color = Color3.fromRGB(232, 232, 228), reflectance = 0, transparency = 0, shadow = false },
	Interior = { material = Enum.Material.SmoothPlastic, color = Color3.fromRGB(22, 22, 26), reflectance = 0, transparency = 0, shadow = false },
	Tire = { material = Enum.Material.SmoothPlastic, color = Color3.fromRGB(20, 20, 22), reflectance = 0, transparency = 0, shadow = true },
	Rim = { material = Enum.Material.SmoothPlastic, reflectance = 0.3, transparency = 0, shadow = true },
	Caliper = { material = Enum.Material.SmoothPlastic, reflectance = 0.1, transparency = 0, shadow = false },
}

local bodyCache: { [string]: { [string]: Template } | false } = {}
local bodyMeta: { [string]: { [string]: any } } = {}
local importCache: { [string]: Imported | false } = {}
local wheelCache: { [string]: { [string]: Template } | false } = {}
local keepAlive: { any } = {} -- EditableMeshes must stay alive while their MeshParts render
local warned = false

local function build(layer: CarMesh.Layer): Template
	local minV = Vector3.one * math.huge
	local maxV = -Vector3.one * math.huge
	for _, v in layer.verts do
		minV = minV:Min(v)
		maxV = maxV:Max(v)
	end
	local center = (minV + maxV) / 2
	local em = AssetService:CreateEditableMesh()
	local vids = table.create(#layer.verts, 0)
	local nids = table.create(#layer.verts, 0)
	for i, v in layer.verts do
		vids[i] = em:AddVertex(v - center)
		nids[i] = em:AddNormal(layer.normals[i])
	end
	local tris = layer.tris
	for i = 1, #tris, 3 do
		local a, b, c = tris[i], tris[i + 1], tris[i + 2]
		local face = em:AddTriangle(vids[a], vids[b], vids[c])
		em:SetFaceNormals(face, { nids[a], nids[b], nids[c] })
	end
	local part = AssetService:CreateMeshPartAsync(Content.fromObject(em))
	part.Size = (maxV - minV):Max(Vector3.one * 0.05)
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	table.insert(keepAlive, em)
	return { part = part, offset = CFrame.new(center) }
end

-- (2026-10-31 bug hunt: when the place doesn't allow EditableMesh, every new car tried again,
-- built its whole mesh for nothing and filled the Output with errors; now the first "not
-- accessible" switches runtime meshes off for the session)
local meshesBlocked = false
local function fail(err: any)
	if string.find(tostring(err), "not accessible", 1, true) then
		meshesBlocked = true
	end
	if not warned then
		warned = true
		warn("[CityLegends] Runtime car meshes unavailable (allow Mesh / Image APIs, or import CarModels):", err)
	end
end

local function bodyFor(id: string, class: string, lite: boolean): { [string]: Template }?
	local key = id .. (if lite then "/lite" else "")
	local cached = bodyCache[key]
	if cached ~= nil then
		return if cached then cached else nil
	end
	if meshesBlocked then
		return nil
	end
	local ok, result = pcall(function()
		local layers, meta = CarMesh.build(id, class, CarBuilder.getDims(class, id) :: any, lite)
		bodyMeta[key] = meta
		local out = {}
		for name, layer in layers do
			out[name] = build(layer)
		end
		return out
	end)
	if ok then
		bodyCache[key] = result
		return result
	end
	bodyCache[key] = false
	fail(result)
	return nil
end

local function wheelFor(style: string, R: number, width: number, rimFrac: number, lite: boolean): { [string]: Template }?
	local key = string.format("%s/%.3f/%.3f/%.3f/%s", style, R, width, rimFrac, tostring(lite))
	local cached = wheelCache[key]
	if cached ~= nil then
		return if cached then cached else nil
	end
	if meshesBlocked then
		return nil
	end
	local ok, result = pcall(function()
		local out = {}
		for name, layer in CarMesh.wheel(style, R, width, rimFrac, lite) do
			out[name] = build(layer)
		end
		return out
	end)
	if ok then
		wheelCache[key] = result
		return result
	end
	wheelCache[key] = false
	fail(result)
	return nil
end

-- Imported model for a car (see header), read once
local readGeneric: (src: Instance, dims: { [string]: number }) -> Imported -- defined below
local transplantInterior: (out: Imported, donor: Imported, rear: number) -> () -- defined below
local MARK_REF = 4 -- Mark_RefX / Mark_RefZ sit this many studs from Mark_Origin
local function readImported(src: Instance): Imported
	local function mark(name: string): Vector3?
		local m = src:FindFirstChild(name, true)
		return if m and m:IsA("BasePart") then m.Position else nil
	end
	local o, rx, rz = mark("Mark_Origin"), mark("Mark_RefX"), mark("Mark_RefZ")
	if not (o and rx and rz) then
		local spec = Cars.get((src:GetAttribute("CarId") :: string?) or src.Name)
		local dims = CarBuilder.getDims(spec.Class, spec.Id) :: any
		local out = readGeneric(src, dims)
		-- another model's cabin (dash, seats, wheel, gauges) swapped in: see INTERIOR_DONOR
		local swap = CarSkin.INTERIOR_DONOR[src.Name]
		local folder = ReplicatedStorage:FindFirstChild("CarModels", true)
		local donorSrc = if swap and folder then folder:FindFirstChild(swap.from, true) else nil
		if swap and donorSrc then
			local dspec = Cars.ById[swap.from]
			local ok, err = pcall(function()
				-- a donor not in the roster: the car's class at the donor's own wheelbase (REAL_WB)
				local donorDims = if dspec then CarBuilder.getDims(dspec.Class, dspec.Id) :: any else CarBuilder.getDims(spec.Class, swap.from) :: any
				transplantInterior(out, readGeneric(donorSrc :: Instance, donorDims), swap.rear)
			end)
			if not ok then
				warn("[CityLegends] interior from " .. swap.from .. " could not be used:", err)
			end
		end
		local steerFrom = CarSkin.STEER_DONOR[src.Name]
		local steerSrc = if steerFrom and folder then folder:FindFirstChild(steerFrom, true) else nil
		if steerFrom and steerSrc and out.steer then
			local dspec = Cars.ById[steerFrom]
			local ok, err = pcall(function()
				local donorDims = if dspec then CarBuilder.getDims(dspec.Class, dspec.Id) :: any else dims
				local donor = readGeneric(steerSrc :: Instance, donorDims)
				local own = out.steer
				if donor.steer and own then
					-- same spot and tilt as the car's own wheel, the donor's rim, spokes and size
					out.steer = { mount = own.mount, parts = donor.steer.parts, radius = donor.steer.radius }
				end
			end)
			if not ok then
				warn("[CityLegends] steering wheel from " .. steerFrom .. " could not be used:", err)
			end
		end
		return out
	end
	local ex, ez = rx - o, rz - o
	local scale = MARK_REF / ex.Magnitude
	local frame = CFrame.fromMatrix(o, ex.Unit, ez.Unit:Cross(ex.Unit), ez.Unit)
	local function local_(p: Vector3): Vector3
		return frame:PointToObjectSpace(p) * scale
	end
	local hubW = mark("Mark_Hub")
	local hub = if hubW then local_(hubW) else Vector3.zero
	local out: Imported = { body = {}, wheel = {}, exhausts = {} }
	for _, d in src:GetDescendants() do
		if not d:IsA("MeshPart") or d.Name:sub(1, 5) == "Mark_" then
			continue
		end
		local rel = frame:ToObjectSpace(d.CFrame)
		local isWheel = d.Name:sub(1, 5) == "Wheel"
		local part = d:Clone()
		part:ClearAllChildren() -- importer SurfaceAppearances etc.; LOOKS styles the parts
		part.Size = d.Size * scale
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		local pos = rel.Position * scale - (if isWheel then hub else Vector3.zero)
		local t = { part = part, offset = CFrame.new(pos) * rel.Rotation }
		if isWheel then
			out.wheel[d.Name:sub(6)] = t
		else
			out.body[d.Name] = t
		end
	end
	local plate = mark("Mark_Plate")
	if plate then
		local p = local_(plate)
		out.plate = CFrame.lookAt(p, p + Vector3.zAxis)
	end
	local i = 1
	while true do
		local e = mark("Mark_Exhaust" .. i)
		if not e then
			break
		end
		table.insert(out.exhausts, local_(e))
		i += 1
	end
	if next(out.body) == nil then
		error("no body parts")
	end
	return out
end

--[[
	Any other car model (Toolbox / Creator Store, bought, made in Blender):
	  * forward = its VehicleSeat (A-Chassis "DriveSeat"), else its PrimaryPart,
	    else the longest side. Set a Reverse = true attribute on the model if
	    it comes out backwards.
	  * wheels = the FL / FR / RL / RR children of a "Wheels" folder (A-Chassis),
	    else parts named wheel / tire / tyre / rim, split into four corners
	  * scaled so its wheelbase matches ours; its wheels spin on our wheels
	  * only visible parts are used, and only their looks are copied (mesh,
	    colour, material, textures): scripts and everything else stay behind
]]
local KEEP_CHILD = { SurfaceAppearance = true, SpecialMesh = true, Decal = true, Texture = true, SurfaceGui = true }

-- real makers' badges, logos and names come off every car (owner, 2026-10-17): parts and decals
-- named as badges or logos, at any depth ("BMW SIGN" models, "MAZDA LOGO" decals, "Trunk Badge")
local MARK_WORDS = { "badge", "logo", "emblem", "bmw sign", "lettering", "шильд", "Шильд" } -- (lower() leaves Cyrillic capitals as they are)
local function isMarkName(name: string): boolean
	local n = name:lower()
	for _, w in MARK_WORDS do
		if n:find(w, 1, true) then
			return true
		end
	end
	return false
end

-- the decal images on the Roblox-built cars that are makers' logos, names or badges (each one
-- looked at, 2026-10-23, owner: "remove all of the car logo and badges in the game"): Toyota,
-- BMW roundels, M and M5 badges, BBS, Suzuki, the Porsche crest, the Lamborghini shield, "mazda",
-- "Bathurst R", an "RX-7" plate and a maker's icon. Decals and textures showing them are dropped
local LOGO_IMAGES: { [string]: boolean } = {}
for _, id in { 7353079011, 124404822, 150796126, 549310095, 1111196998, 185213509, 271533176, 7353077878, 93175644, 1324215539, 225753371, 68743221, 11794838576, 10812234871, 5005906333 } do
	LOGO_IMAGES["rbxassetid://" .. id] = true
	LOGO_IMAGES["http://www.roblox.com/asset/?id=" .. id] = true
end

-- owner (2026-10-22): "remove all of the logo in the game": badge spots get plain covers, no
-- fictional emblems either (set true to bring them back)
local SHOW_EMBLEMS = false

-- our fictional emblems (similar to the real makers', not the same), drawn on a SurfaceGui
local EMBLEM_SILVER = Color3.fromRGB(206, 210, 218)
local function ring(parent: Instance, size: UDim2, aspect: number, color: Color3, thickness: number, fill: Color3?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = size
	f.BackgroundColor3 = fill or Color3.new()
	f.BackgroundTransparency = if fill then 0 else 1
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	local st = Instance.new("UIStroke")
	st.Color = color
	st.Thickness = thickness
	st.Parent = f
	if aspect ~= 1 then
		local a = Instance.new("UIAspectRatioConstraint")
		a.AspectRatio = aspect
		a.Parent = f
	end
	f.Parent = parent
	return f
end
local function bar(parent: Instance, x: number, y: number, w: number, h: number, rot: number, color: Color3, z: number?)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.Rotation = rot
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.ZIndex = z or 2
	f.Parent = parent
	return f
end
-- BNW: a black roundel with a silver edge, the name round the top and a blue and white centre
-- quartered on the diagonal (the real one is quartered straight). Mercer: a silver ring round a
-- three-pointed star standing on one point. Lexis: a silver oval round a slanted, mirrored L.
local function drawEmblem(part: BasePart, brand: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Emblem"
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(200, 200)
	gui.LightInfluence = 1
	gui.Parent = part
	if brand == "BNW" then
		ring(gui, UDim2.fromScale(0.96, 0.96), 1, EMBLEM_SILVER, 4, Color3.fromRGB(14, 14, 16))
		local inner = Instance.new("CanvasGroup")
		inner.AnchorPoint = Vector2.new(0.5, 0.5)
		inner.Position = UDim2.fromScale(0.5, 0.5)
		inner.Size = UDim2.fromScale(0.56, 0.56)
		inner.BackgroundColor3 = Color3.fromRGB(245, 246, 248)
		inner.BorderSizePixel = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = inner
		inner.Parent = gui
		-- two blue quarters, top and bottom, on the diagonal
		for _, y in { 0.25, 0.75 } do
			local q = bar(inner, 0.5, y, 0.72, 0.72, 45, Color3.fromRGB(38, 122, 206), 3)
			q.Position = UDim2.fromScale(0.5, if y < 0.5 then -0.01 else 1.01)
		end
		local st = Instance.new("UIStroke")
		st.Color = EMBLEM_SILVER
		st.Thickness = 2
		st.Parent = inner
		for i, l in { "B", "N", "W" } do
			local a = math.rad((i - 2) * 34)
			local t = Instance.new("TextLabel")
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromScale(0.5 + math.sin(a) * 0.37, 0.5 - math.cos(a) * 0.37)
			t.Size = UDim2.fromScale(0.13, 0.13)
			t.Rotation = math.deg(a)
			t.BackgroundTransparency = 1
			t.Text = l
			t.TextScaled = true
			t.Font = Enum.Font.GothamBold
			t.TextColor3 = EMBLEM_SILVER
			t.ZIndex = 4
			t.Parent = gui
		end
	elseif brand == "Mercer" then
		ring(gui, UDim2.fromScale(0.92, 0.92), 1, EMBLEM_SILVER, 9)
		-- points at 6, 10 and 2 o'clock (the real star stands on two)
		for _, a in { 180, 300, 60 } do
			local r = math.rad(a)
			bar(gui, 0.5 + math.sin(r) * 0.23, 0.5 - math.cos(r) * 0.23, 0.07, 0.46, a, EMBLEM_SILVER)
			bar(gui, 0.5 + math.sin(r) * 0.12, 0.5 - math.cos(r) * 0.12, 0.13, 0.22, a, EMBLEM_SILVER)
		end
		ring(gui, UDim2.fromScale(0.13, 0.13), 1, EMBLEM_SILVER, 3, EMBLEM_SILVER)
	elseif brand == "Lexis" then
		ring(gui, UDim2.fromScale(0.94, 0.94), 1.42, EMBLEM_SILVER, 7)
		bar(gui, 0.56, 0.48, 0.07, 0.48, -16, EMBLEM_SILVER)
		bar(gui, 0.45, 0.715, 0.32, 0.07, -8, EMBLEM_SILVER)
	end
end

-- a thin cover over a badge spot (base colour) with, for emblems, ours drawn on top; its back
-- face sits on the car's surface, `cf` looking out of it
local function coverParts(cf: CFrame, w: number, h: number, color: Color3, disc: boolean, brand: string?): { Template }
	local thick = math.max(0.004, w * 0.04)
	local base = Instance.new("Part")
	base.Name = "MarkCover"
	base.Color = color
	base.Material = Enum.Material.SmoothPlastic
	base.CastShadow = false
	base.CanCollide = false
	base.CanQuery = false
	base.CanTouch = false
	base.Massless = true
	local out: { Template } = {}
	if disc then
		base.Shape = Enum.PartType.Cylinder
		base.Size = Vector3.new(thick, w, w)
		table.insert(out, { part = base, offset = cf * CFrame.new(0, 0, -thick / 2) * CFrame.Angles(0, math.pi / 2, 0) })
	else
		base.Size = Vector3.new(w, h, thick)
		table.insert(out, { part = base, offset = cf * CFrame.new(0, 0, -thick / 2) })
	end
	if brand and SHOW_EMBLEMS then
		local e = Instance.new("Part")
		e.Name = "MarkEmblem"
		e.Transparency = 1
		e.Size = Vector3.new(w * 0.94, w * 0.94, 0.01)
		e.CastShadow = false
		e.CanCollide = false
		e.CanQuery = false
		e.CanTouch = false
		e.Massless = true
		drawEmblem(e, brand)
		table.insert(out, { part = e, offset = cf * CFrame.new(0, 0, -thick - 0.006) })
	end
	return out
end

-- (29 Dec 2026, owner: "car brands logo") our own made-up make's badge: a see-through square with one cell of the badge
-- picture on its Front face (a Texture: one draw, no SurfaceGui). nil = the make has no badge
local function badgePart(name: string, side: number): Part?
	local image, at, size = BrandLogos.get(Cars.makeOf(name))
	if not image or not at or not size then
		return nil
	end
	local p = Instance.new("Part")
	p.Name = "MakeBadge"
	p.Size = Vector3.new(side, side, 0.01)
	p.Transparency = 1
	p.CastShadow = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	local t = Instance.new("Texture")
	t.Face = Enum.NormalId.Front
	t.Texture = image
	t.StudsPerTileU = side * BrandLogos.SHEET / size.X
	t.StudsPerTileV = side * BrandLogos.SHEET / size.Y
	t.OffsetStudsU = side * at.X / size.X
	t.OffsetStudsV = side * at.Y / size.Y
	t.Parent = p
	return p
end

-- a round leather cap over a maker's mark that is pressed into the hub's own shape (metres from the wheel's centre at
-- wheelbase wb, +Z towards the driver; w = across). It fills the round pad, so it reads as the pad itself. No words on it.
-- (28 Dec 2026: the Focus's square plate is gone, its hub has a blank oval of its own; measured with tools/cars/carfix_geo.py)
local HUB_PLATES: { [string]: { at: Vector3, w: number, wb: number } } = {
	bentlee_bentayga = { at = Vector3.new(0, -0.0296, 0.0592), w = 0.091, wb = 2.995 },
}

local function hubPlateParts(plate: { at: Vector3, w: number, wb: number }, spm: number): { Template }
	local pos = plate.at * spm
	local out = coverParts(CFrame.lookAt(pos, pos + Vector3.zAxis), plate.w * spm, plate.w * spm, Color3.fromRGB(49, 50, 52), true, nil)
	out[1].part.MaterialVariant = "CL_CabinLeather"
	return out
end

-- tail lamps (owner, 2026-10-17: "add rear tail light for all cars"): a lamp part of the model gets
-- a red glowing copy over it, a hair bigger; Driving and Traffic brighten it when braking
local TAIL_COLOR = Color3.fromRGB(150, 0, 6)
-- (27 Dec, looked at one by one) on these cars the red glass isn't the lamp itself: the lamp-shaped cover lights up
local NO_OWN_LENS = { ferrara_458speciale = true, ferrara_599 = true } -- (the Lamborghinis and LFAs were here too: their lenses were invisible, tools/cars/GlassBack.luau)
local TAIL_WORDS = { "lens_red", "taillight", "tail light", "tail_light", "brakelight", "brake light", "brake_light", "rearlight", "rear light", "rear_light", "stoplight", "stop light" }
local function isTailName(name: string): boolean
	local n = name:lower()
	for _, w in TAIL_WORDS do
		if n:find(w, 1, true) then
			return n:find("cover", 1, true) == nil and n:find("frame", 1, true) == nil and n:find("bucket", 1, true) == nil
		end
	end
	return false
end
local function hasTexture(m: MeshPart): boolean
	local ok, id = pcall(function()
		return m.TextureID
	end)
	return not ok or id ~= ""
end
local function tailShell(p: BasePart, grow: number, transparency: number)
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("SurfaceGui") then
			c:Destroy()
		elseif c:IsA("SpecialMesh") then
			c.TextureId = ""
			c.Scale *= grow
		end
	end
	if p:IsA("MeshPart") then
		pcall(function()
			(p :: MeshPart).TextureID = ""
		end)
	end
	p.Size *= grow
	p.Material = Enum.Material.Neon
	p.Color = TAIL_COLOR
	p.Transparency = transparency
	p.CastShadow = false
	p:SetAttribute("TailLight", true)
	p:SetAttribute("TailOff", transparency)
end

-- a car's windows and windshield (not lamp lenses, mirrors or the black rubber round the glass)
local function isWindow(d: BasePart): boolean
	local n = d.Name:lower()
	for _, w in { "light", "lamp", "lens", "indicator", "drl", "mirror", "reflector", "frame", "trim", "seal", "rubber", "wiper" } do
		if n:find(w, 1, true) then
			return false
		end
	end
	if n:sub(1, 10) == "seethrough" or n:find("window", 1, true) or n:find("windshield", 1, true) or n:find("windscreen", 1, true) or n:find("glass", 1, true) then
		return true
	end
	return d.Material == Enum.Material.Glass
end

-- every window the same: black SmoothPlastic at 0.9 transparency (owner, 2026-10-23; before that
-- a lightly tinted glass, as some came out white and milky): the model's own texture and surface
-- look come off, the windshield stays see-through from the driver's seat. Legends Customs' tint
-- works from this ("Window" attribute)
local function clearGlass(p: BasePart)
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then
			c:Destroy()
		end
	end
	if p:IsA("MeshPart") then
		pcall(function()
			(p :: MeshPart).TextureID = ""
		end)
	end
	p.Color = Color3.new(0, 0, 0)
	p.Material = Enum.Material.SmoothPlastic
	p.Transparency = 0.9
	p.Reflectance = 0
	p.CastShadow = false
	p:SetAttribute("Window", true)
end

local function visualClone(d: BasePart, scale: number): BasePart
	local p = d:Clone()
	for _, c in p:GetChildren() do
		if not KEEP_CHILD[c.ClassName] or ((c:IsA("Decal") or c:IsA("SurfaceGui")) and isMarkName(c.Name)) or ((c:IsA("Decal") or c:IsA("Texture")) and LOGO_IMAGES[(c :: Decal).Texture]) then
			c:Destroy()
		end
	end
	p.Size = d.Size * scale
	local sm = p:FindFirstChildOfClass("SpecialMesh")
	if sm then
		if sm.MeshType == Enum.MeshType.FileMesh then
			sm.Scale *= scale -- file meshes don't follow the part size
		end
		sm.Offset *= scale
	end
	p.Anchored = false
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	return p
end

function readGeneric(src: Instance, dims: { [string]: number }): Imported
	-- several cars imported from one file carry Blender's ".001" name endings (Wheels.001, FL.001,
	-- SteeringWheel_t21.001): take them off so the names below are found
	for _, d in src:GetDescendants() do
		local base = d.Name:match("^(.-)%.%d%d%d$")
		if base and base ~= "" then
			d.Name = base
		end
	end
	-- the model's steering wheel: an "SW" group (A-Chassis) or anything named steering wheel
	local steerRoots: { Instance } = {}
	local function isSteerName(n: string): boolean
		-- importer names like "Meshes/sw9 (1)" count too
		local k = n:lower():gsub("^meshes/", ""):gsub("%(%d+%)", ""):gsub("[%s_%-]", "")
		return k:match("^sw%d*$") ~= nil or k:find("steeringwheel") ~= nil
	end
	-- some kits call it just "Wheel", inside Misc (road wheels live in "Wheels")
	local function isMiscWheel(d: Instance): boolean
		return d.Name:lower() == "wheel" and d.Parent ~= nil and d.Parent.Name:lower() == "misc"
	end
	for _, d in src:GetDescendants() do
		if isSteerName(d.Name) or isMiscWheel(d) then
			local nested = false
			for _, r in steerRoots do
				if d:IsDescendantOf(r) then
					nested = true
					break
				end
			end
			if not nested then
				table.insert(steerRoots, d)
			end
		end
	end
	-- our converted cars name the wheel "SteeringWheel_t<tilt>": then that is the wheel, and other
	-- names with "steering wheel" in them (the column left in the dash) stay put
	local tagged: { Instance } = {}
	for _, r in steerRoots do
		if r.Name:match("^SteeringWheel_t%d+") then
			table.insert(tagged, r)
		end
	end
	if #tagged > 0 then
		steerRoots = tagged
	end
	-- nothing named: the round, thin part right in front of the driver's seat
	if #steerRoots == 0 then
		local ds = src:FindFirstChild("DriveSeat", true)
		if ds and ds:IsA("BasePart") then
			local best: BasePart? = nil
			local bestScore = math.huge
			for _, d in src:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 0.98 and not d:IsA("Seat") and not d:IsA("VehicleSeat") then
					local rel = ds.CFrame:PointToObjectSpace(d.Position)
					local sz = { d.Size.X, d.Size.Y, d.Size.Z }
					table.sort(sz)
					-- a flat disc, or a disc joined to its column (two sides equal, the third different)
					local disc = sz[2] >= 0.8 and sz[3] <= 2.4 and sz[3] / sz[2] < 1.35 and sz[1] < sz[2] * 0.6
					local onColumn = sz[1] >= 0.9 and sz[2] <= 2.0 and sz[2] / sz[1] < 1.15 and sz[3] <= 2.6 and sz[3] > sz[2] * 1.2
					local round = disc or onColumn
					if round and math.abs(rel.X) < 0.8 and rel.Y > 0.6 and rel.Y < 3.5 and rel.Z < -0.5 and rel.Z > -3.5 then
						local score = math.abs(rel.X) + math.abs(rel.Z + 1.6) * 0.5
						if score < bestScore then
							best, bestScore = d, score
						end
					end
				end
			end
			if best then
				table.insert(steerRoots, best)
				-- the other pieces of the same wheel (spokes, centre, buttons) sit right around it
				local bigSide = math.max(best.Size.X, best.Size.Y, best.Size.Z)
				for _, d in src:GetDescendants() do
					if d ~= best and d:IsA("BasePart") and d.Transparency < 0.98 and not d:IsA("Seat") and not d:IsA("VehicleSeat") then
						local close = (d.Position - best.Position).Magnitude < bigSide * 0.35
						if close and math.max(d.Size.X, d.Size.Y, d.Size.Z) <= bigSide * 1.1 then
							table.insert(steerRoots, d)
						end
					end
				end
			end
		end
	end
	local function inSteer(d: Instance): boolean
		for _, r in steerRoots do
			if d == r or d:IsDescendantOf(r) then
				return true
			end
		end
		return false
	end

	-- makers' badges and logos stay behind: by name (the part or a group it is in), and the ones
	-- measured on our converted cars (BrandMarks: by name, and by size where the name is shared)
	-- (the new imports: logos are out of the models, and these spots were measured on the old ones)
	local marks = if CarFinish.CARS[src.Name] then nil else BrandMarks[src.Name]
	local function isMark(d: BasePart): boolean
		if marks then
			if marks.keep and table.find(marks.keep, d.Name) then
				return false
			end
			for _, h in marks.hide do
				if d.Name == h.name and (h.size == nil or (d.Size - h.size).Magnitude < 0.01) then
					return true
				end
			end
		end
		local a: Instance? = d
		while a and a ~= src do
			if isMarkName(a.Name) then
				return true
			end
			a = a.Parent
		end
		return false
	end
	-- tail lamps: parts named as tail / brake lights, the converted cars' measured lamp parts
	-- (TailLights), and A-Chassis brake-light glow meshes (a "Brake" group, invisible when off)
	-- (LampFx_Tail: a lens cut from the model's own lamp, tools/lamps, in place of measured spots)
	local cutTail = src:FindFirstChild("LampFx_TailL") ~= nil
	local tails = if cutTail then nil else TailLights[src.Name]
	local function isTail(d: BasePart): boolean
		-- (owner, 2026-11-21: headlights and taillights without bugs, like the real cars): the cut lens is the lamp, no second glow over the whole red lens
		if cutTail then
			return false
		end
		if tails then
			for _, sh in tails.shells do
				if d.Name == sh.name and (sh.size == nil or (d.Size - sh.size).Magnitude < 0.01) then
					return true
				end
			end
		end
		return isTailName(d.Name) or (d.Parent ~= nil and d.Parent ~= src and isTailName(d.Parent.Name))
	end
	local lampGlows: { BasePart } = {}
	for _, d in src:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency >= 0.98 and d.Parent then
			local n, pn = d.Name:lower(), d.Parent.Name:lower()
			local lampGroup = pn == "brake" or pn == "lights" or isTailName(pn)
			if (d:IsA("MeshPart") and (pn == "brake" or isTailName(pn))) or (lampGroup and (isTailName(n) or n:match("^brake%d*$") ~= nil or n == "tail")) then
				table.insert(lampGlows, d)
			end
		end
	end
	local visible: { BasePart } = {}
	for _, d in src:GetDescendants() do
		-- HideInGame: a piece we replace ourselves (e.g. a wheel centre fused with the gauge pod)
		if d:IsA("BasePart") and d.Transparency < 0.98 and not d:IsA("Seat") and not d:IsA("VehicleSeat") and not d:GetAttribute("HideInGame") and not isMark(d) then
			table.insert(visible, d)
		end
	end
	if #visible == 0 then
		error("no visible parts")
	end
	local minV, maxV = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, d in visible do
		minV = minV:Min(d.Position)
		maxV = maxV:Max(d.Position)
	end
	-- forward direction
	local driveSeat = src:FindFirstChild("DriveSeat", true)
	local seat = if driveSeat and driveSeat:IsA("VehicleSeat") then driveSeat else src:FindFirstChildWhichIsA("VehicleSeat", true)
	local primary = if src:IsA("Model") then src.PrimaryPart else nil
	local f: Vector3
	if seat then
		f = seat.CFrame.LookVector
	elseif primary then
		f = primary.CFrame.LookVector
	else
		-- chassis corner parts (FL / FR / RL / RR, on their own or in "Wheels") tell the front from the back
		local wheelsGroup = src:FindFirstChild("Wheels", true)
		local function corner(n: string): Vector3?
			local p = src:FindFirstChild(n) or (if wheelsGroup then wheelsGroup:FindFirstChild(n) else nil)
			return if p and p:IsA("BasePart") then p.Position else nil
		end
		local fl, fr, rl, rr = corner("FL"), corner("FR"), corner("RL"), corner("RR")
		if fl and fr and rl and rr then
			f = (fl + fr - rl - rr) / 2
		else
			local ext = maxV - minV
			f = if ext.X > ext.Z then Vector3.xAxis else -Vector3.zAxis
		end
	end
	f = Vector3.new(f.X, 0, f.Z)
	if f.Magnitude < 1e-3 then
		error("can't tell which way the car faces")
	end
	f = f.Unit
	if src:GetAttribute("Reverse") == true then
		f = -f
	end
	local right = f:Cross(Vector3.yAxis)

	-- wheel groups
	type Group = { parts: { BasePart }, center: Vector3 }
	local groups: { Group } = {}
	local inWheel: { [BasePart]: boolean } = {}
	local function centerOf(list: { BasePart }): Vector3
		local a, b = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, d in list do
			a = a:Min(d.Position - d.Size / 2)
			b = b:Max(d.Position + d.Size / 2)
		end
		return (a + b) / 2
	end
	local wheelsNode = src:FindFirstChild("Wheels", true)
	if wheelsNode then
		for _, c in wheelsNode:GetChildren() do
			local list: { BasePart } = {}
			for _, d in visible do
				if d == c or d:IsDescendantOf(c) then
					table.insert(list, d)
				end
			end
			if #list > 0 then
				table.insert(groups, { parts = list, center = if c:IsA("BasePart") then c.Position else centerOf(list) })
			end
		end
	end
	if #groups ~= 4 then
		groups = {}
		local cand: { BasePart } = {}
		for _, d in visible do
			local n = d.Name:lower():gsub("trim", "") -- "trims" is not a rim
			if (n:find("wheel") or n:find("tire") or n:find("tyre") or n:find("rim")) and not n:find("steer") and not inSteer(d) then
				table.insert(cand, d)
			end
		end
		if #cand >= 4 then
			local c0 = centerOf(cand)
			local quads: { [string]: { BasePart } } = {}
			for _, d in cand do
				local rel = d.Position - c0
				local key = (if rel:Dot(f) > 0 then "F" else "R") .. (if rel:Dot(right) > 0 then "R" else "L")
				quads[key] = quads[key] or {}
				table.insert(quads[key], d)
			end
			for _, list in quads do
				table.insert(groups, { parts = list, center = centerOf(list) })
			end
		end
	end
	if #groups ~= 4 then
		error("couldn't find 4 wheels: put them in a 'Wheels' folder as FL, FR, RL, RR")
	end
	for _, g in groups do
		for _, d in g.parts do
			inWheel[d] = true
		end
	end
	-- the rest of each wheel: a tyre found by name often shares its own small group with the rim
	-- and hub (named anything); those parts spin with it too
	for _, g in groups do
		local size = 0
		for _, d in g.parts do
			size = math.max(size, d.Size.X, d.Size.Y, d.Size.Z)
		end
		local seen: { [Instance]: boolean } = {}
		for _, d in table.clone(g.parts) do
			local holder = d.Parent
			if not holder or holder == src or seen[holder] or not (holder:IsA("Model") or holder:IsA("Folder")) then
				continue
			end
			seen[holder] = true
			local all: { BasePart } = {}
			local tight = true
			for _, x in visible do
				if x:IsDescendantOf(holder) then
					table.insert(all, x)
					if (x.Position - g.center).Magnitude > size * 0.75 then
						tight = false
					end
				end
			end
			if tight and #all <= 16 then
				for _, x in all do
					if not inWheel[x] then
						inWheel[x] = true
						table.insert(g.parts, x)
					end
				end
			end
		end
	end
	local mid = Vector3.zero
	for _, g in groups do
		mid += g.center / 4
	end
	local frontZ, rearZ, nf, nr = 0, 0, 0, 0
	for _, g in groups do
		local a = (g.center - mid):Dot(f)
		if a > 0 then
			frontZ += a
			nf += 1
		else
			rearZ += a
			nr += 1
		end
	end
	if nf ~= 2 or nr ~= 2 then
		error("wheels are not two at the front and two at the back")
	end
	local wheelbase = (frontZ - rearZ) / 2
	local scale = math.clamp(dims.wb / math.max(wheelbase, 1e-3), 0.02, 50)
	-- wheel radius in the model's own studs (dims.wheelR is the same wheel at our scale)
	local modelR = dims.wheelR / scale
	-- stray props shipped with some models (stands, spare parts beside the car): anything whose
	-- centre is well outside the body around the wheels is left out
	do
		local track = 0
		for _, g in groups do
			track = math.max(track, math.abs((g.center - mid):Dot(right)))
		end
		local kept: { BasePart } = {}
		for _, d in visible do
			local rel = d.Position - mid
			local along, side, up = math.abs(rel:Dot(f)), math.abs(rel:Dot(right)), rel.Y
			if inWheel[d] or (along <= wheelbase * 1.0 and side <= track + wheelbase * 0.25 and up <= wheelbase * 0.8 and up >= -wheelbase * 0.3) then
				table.insert(kept, d)
			end
		end
		visible = kept
	end
	-- ground frame: its wheel centres land at our wheel height
	local origin = Vector3.new(mid.X, mid.Y - modelR, mid.Z)
	-- (2026-11-08) a kit-v2 model (each axle its own real tyre, CarBuilder gives each its own radius): the ground is
	-- under its tyres, so a bigger rear tyre doesn't lift the body
	if src:GetAttribute("WheelKit") == 2 then
		local sum, n = 0, 0
		for _, g in groups do
			local low = math.huge
			for _, d in g.parts do
				low = math.min(low, d.Position.Y - d.Size.Y / 2)
			end
			if low < math.huge then
				sum += low
				n += 1
			end
		end
		if n == 4 then
			origin = Vector3.new(mid.X, sum / n, mid.Z)
		end
	end
	local frame = CFrame.lookAt(origin, origin + f)
	local function tmpl(d: BasePart, about: Vector3): Template
		local rel = frame:ToObjectSpace(d.CFrame)
		return { part = visualClone(d, scale) :: any, offset = CFrame.new(rel.Position * scale - about) * rel.Rotation }
	end
	local out: Imported = { body = {}, wheel = {}, exhausts = {}, generic = {} }

	-- steering wheel: turns about its own thinnest axis, pointing into the dash
	local steerParts: { BasePart } = {}
	local biggest: BasePart? = nil
	for _, d in visible do
		if not inWheel[d] and inSteer(d) then
			table.insert(steerParts, d)
			if not biggest or d.Size.Magnitude > biggest.Size.Magnitude then
				biggest = d
			end
		end
	end
	if biggest then
		-- the whole wheel's extent along the biggest piece's own sides (one piece can be just part
		-- of the rim, e.g. the Urus's flat-bottomed wheel)
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, d in steerParts do
			local h = d.Size / 2
			for _, c in { Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1), Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1) } do
				local q = biggest.CFrame:PointToObjectSpace(d.CFrame:PointToWorldSpace(h * c))
				lo = lo:Min(q)
				hi = hi:Max(q)
			end
		end
		local sz = hi - lo
		-- the turning axis is the side that differs most from the other two (thin disc, or long column)
		local ex = { sz.X, sz.Y, sz.Z }
		local vecs = { biggest.CFrame.RightVector, biggest.CFrame.UpVector, biggest.CFrame.LookVector }
		local odd, oddScore = 1, -1
		for i = 1, 3 do
			local a2, b2 = ex[i % 3 + 1], ex[(i + 1) % 3 + 1]
			local score = math.min(math.abs(ex[i] - a2), math.abs(ex[i] - b2))
			if score > oddScore then
				odd, oddScore = i, score
			end
		end
		-- a steering wheel turns about an axis running down the car: a side that points sideways or
		-- up can't be it (a tilted wheel whose part isn't turned with it), so take the most forward one
		if math.abs(vecs[odd]:Dot(f)) < 0.5 then
			local bestDot = -1
			for i = 1, 3 do
				local dot = math.abs(vecs[i]:Dot(f))
				if dot > bestDot then
					odd, bestDot = i, dot
				end
			end
		end
		local axis = vecs[odd]
		local discSize = math.max(ex[odd % 3 + 1], ex[(odd + 1) % 3 + 1])
		if axis:Dot(f) < 0 then
			axis = -axis
		end
		-- our converted cars carry the wheel's tilt in its name ("SteeringWheel_t21"): Studio's
		-- importer flattens the part's own turn, so the tilt can't be read from the part
		local tiltTag = tonumber(biggest.Name:match("^SteeringWheel_t(%d+)") or "")
		if tiltTag then
			local t = math.rad(tiltTag)
			axis = (f * math.cos(t) - Vector3.yAxis * math.sin(t)).Unit
		elseif biggest.Name:match("^SteeringWheel") then
			-- the importer keeps the part's own turn in its pivot: its look is the turning axis
			local look = (biggest.CFrame * biggest.PivotOffset).LookVector
			local along = look:Dot(f)
			if math.abs(along) > 0.6 and math.abs(along) < 0.9999 then
				axis = if along > 0 then look else -look
			end
		end
		local a, b = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, d in steerParts do
			a = a:Min(d.Position)
			b = b:Max(d.Position)
		end
		local center = (a + b) / 2
		if tiltTag then
			-- our converted wheel, one piece per material (buttons and badge sit off to one side):
			-- the middle of all the pieces' extents
			center = biggest.CFrame:PointToWorldSpace((lo + hi) / 2)
		end
		if ex[odd] > discSize and #steerParts == 1 then
			-- wheel and column in one piece: the rim is at the driver's end
			center -= axis * (ex[odd] / 2 - 0.2)
		end
		local mountWorld = CFrame.lookAt(center, center + axis)
		local mountRel = frame:ToObjectSpace(mountWorld)
		local mount = CFrame.new(mountRel.Position * scale) * mountRel.Rotation
		local parts = {}
		for _, d in steerParts do
			local t = tmpl(d, Vector3.zero)
			t.offset = mount:Inverse() * t.offset
			table.insert(parts, t)
		end
		local radius = discSize / 2 * scale * 0.9
		if not (marks and marks.hub) and not CarFinish.CARS[src.Name] then
			-- a maker's logo as its own little piece in the middle of the hub goes (owner,
			-- 2026-10-22: no logos); buttons sit out on the spokes and stay
			local kept = {}
			for _, t in parts do
				local p = t.offset.Position
				local s = t.part.Size
				if Vector2.new(p.X, p.Y).Magnitude < radius * 0.3 and math.max(s.X, s.Y, s.Z) < radius * 0.45 then
					continue
				end
				table.insert(kept, t)
			end
			parts = kept
		end
		if src:GetAttribute("AddSteerHub") then
			-- the model's wheel centre is fused with something else and hidden: build one
			local function hubPiece(size: Vector3, color: Color3, material: Enum.Material, z: number): Template
				local p = Instance.new("Part")
				p.Shape = Enum.PartType.Cylinder
				p.Size = size
				p.Color = color
				p.Material = material
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Massless = true
				p.CastShadow = false
				return { part = p, offset = CFrame.new(0, 0, z) * CFrame.Angles(0, math.pi / 2, 0) }
			end
			table.insert(parts, hubPiece(Vector3.new(0.18, radius * 0.95, radius * 0.95), Color3.fromRGB(16, 16, 18), Enum.Material.SmoothPlastic, 0.02))
			table.insert(parts, hubPiece(Vector3.new(0.04, radius * 0.2, radius * 0.2), Color3.fromRGB(235, 190, 20), Enum.Material.SmoothPlastic, 0.12)) -- small yellow dot, no glow
			for _, ang in { 0, math.pi } do
				local spoke = Instance.new("Part")
				spoke.Size = Vector3.new(radius * 0.75, 0.16, 0.08)
				spoke.Color = Color3.fromRGB(232, 232, 236)
				spoke.Material = Enum.Material.SmoothPlastic
				spoke.CanCollide = false
				spoke.CanQuery = false
				spoke.CanTouch = false
				spoke.Massless = true
				spoke.CastShadow = false
				table.insert(parts, { part = spoke, offset = CFrame.Angles(0, 0, ang) * CFrame.new(radius * 0.55, -0.04, 0) })
			end
		end
		-- the maker's logo on the hub: covered, with our emblem for the brands that have one
		local hub = marks and marks.hub
		if marks and hub then
			local spm = dims.wb / marks.wb -- game studs per metre of the converted file
			local face = hub.face.Unit
			local pos = hub.at * spm + face * 0.008 * spm
			for _, t in coverParts(CFrame.lookAt(pos, pos + face), hub.r * 2 * spm, hub.r * 2 * spm, hub.color, true, marks.brand) do
				table.insert(parts, t)
			end
		end
		local hubPlate = HUB_PLATES[src.Name]
		if hubPlate then
			for _, t in hubPlateParts(hubPlate, dims.wb / hubPlate.wb) do
				table.insert(parts, t)
			end
		end
		local badge = BadgeSpots.of(src.Name)
		local onHub = badge and badge.hub
		local badgeSpec = onHub and Cars.get(src.Name)
		if onHub and badgeSpec then
			local k = scale / 3 -- (measured in studs at the usual 3 studs per metre)
			local p = badgePart(badgeSpec.Name, onHub[4] * k)
			if p then
				local face = CFrame.new(0, onHub[1] * k, onHub[2] * k) * CFrame.Angles(-math.rad(onHub[3]), math.pi, 0)
				table.insert(parts, { part = p, offset = face * CFrame.new(0, 0, 0.005) })
			end
		end
		out.steer = { mount = mount, parts = parts, radius = radius }
	end

	local roofTop: number? = nil
	-- driver's eye: above the driver's seat, at 80% of the roof height there
	local seatPart = seat or src:FindFirstChildWhichIsA("Seat", true)
	local sp: Vector3? = if seatPart then frame:PointToObjectSpace(seatPart.Position) else nil
	if not sp then
		-- no seat in the model: put the driver where a real one sits, left of centre
		-- (left-hand drive) and a little behind the front axle (sports coupe: ~1.35 m)
		local m = 3 / scale -- model studs per metre (game is 3 studs per metre)
		local axleZ, n = 0, 0
		for _, g in groups do
			local c = frame:PointToObjectSpace(g.center)
			if c.Z < 0 then
				axleZ += c.Z
				n += 1
			end
		end
		if n > 0 then
			sp = Vector3.new(-0.37 * m, 0.35 * m, axleZ / n + 1.35 * m)
		end
		-- with the model's own steering wheel found, the driver sits a real reach behind it
		-- (~63 cm), in line with it
		if out.steer and sp then
			local w = out.steer.mount.Position / scale
			sp = Vector3.new(w.X, sp.Y, w.Z + 0.53 * m) -- (the eye goes 0.1 m further back below)
		end
	end
	if sp then
		local roof = 0
		-- (roofTop below keeps the levelled eye under the roof)
		for _, d in visible do
			if inWheel[d] then
				continue
			end
			local rel = frame:ToObjectSpace(d.CFrame)
			local h = d.Size / 2
			local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, c in { Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1), Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1) } do
				local q = rel * (h * c)
				lo = lo:Min(q)
				hi = hi:Max(q)
			end
			if sp.X >= lo.X and sp.X <= hi.X and sp.Z >= lo.Z and sp.Z <= hi.Z then
				roof = math.max(roof, hi.Y)
			end
		end
		if roof > 0 then
			local lift = (src:GetAttribute("EyeHeight") :: number?) or 0 -- per-car tweak, in studs
			out.eye = Vector3.new(sp.X * scale, roof * scale * 0.8 + lift, sp.Z * scale + 0.3)
			roofTop = roof * scale
		end
	end

	-- no separate steering wheel in the model (fused into one interior mesh, or none at all):
	-- build our own round wheel where a real one sits, a short reach in front of the driver
	if not out.steer and out.eye then
		local R, tube = 0.56, 0.14 -- real wheel: ~37 cm across, ~4.5 cm thick grip
		local center = out.eye + Vector3.new(0, -1.05, -1.75)
		local tilt = math.rad(24)
		local mount = CFrame.lookAt(center, center + Vector3.new(0, -math.sin(tilt), -math.cos(tilt)))
		local function piece(shape: Enum.PartType, size: Vector3, color: Color3, material: Enum.Material): Part
			local p = Instance.new("Part")
			p.Shape = shape
			p.Size = size
			p.Color = color
			p.Material = material
			p.Anchored = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			return p
		end
		local leather = Color3.fromRGB(24, 24, 27)
		local silver = Color3.fromRGB(196, 200, 208)
		-- Mercer: flat-bottomed rim, silver spokes and a three-pointed star (ours, upside down)
		local merc = src.Name:sub(1, 6) == "bentz_" or src.Name:sub(1, 7) == "brabos_"
		local parts: { Template } = {}
		local segs = 28
		for i = 0, segs - 1 do
			local ang = i / segs * math.pi * 2
			if merc and math.abs(ang - math.pi * 1.5) < math.rad(32) then
				continue -- the flat bottom goes here
			end
			local seg = piece(Enum.PartType.Cylinder, Vector3.new(2 * math.pi * R / segs * 1.18, tube, tube), leather, Enum.Material.SmoothPlastic)
			table.insert(parts, { part = seg :: any, offset = CFrame.new(R * math.cos(ang), R * math.sin(ang), 0) * CFrame.Angles(0, 0, ang + math.pi / 2) })
		end
		if merc then
			local half = R * math.sin(math.rad(36))
			local flat = piece(Enum.PartType.Cylinder, Vector3.new(half * 2, tube, tube), leather, Enum.Material.SmoothPlastic)
			table.insert(parts, { part = flat :: any, offset = CFrame.new(0, -R * math.cos(math.rad(36)), 0) })
		end
		-- three spokes (left, right, bottom) and a round airbag hub
		for _, ang in { 0, math.pi, -math.pi / 2 } do
			local spoke = piece(Enum.PartType.Block, Vector3.new(R * 0.9, 0.13, 0.07), if merc then silver else Color3.fromRGB(46, 46, 52), if merc then Enum.Material.Metal else Enum.Material.SmoothPlastic)
			table.insert(parts, { part = spoke :: any, offset = CFrame.Angles(0, 0, ang) * CFrame.new(R * 0.5, 0, 0.03) })
		end
		local hub = piece(Enum.PartType.Cylinder, Vector3.new(0.16, R * 0.78, R * 0.78), Color3.fromRGB(20, 20, 22), Enum.Material.SmoothPlastic)
		table.insert(parts, { part = hub :: any, offset = CFrame.new(0, 0, 0.06) * CFrame.Angles(0, math.pi / 2, 0) })
		if merc then
			-- the star: a thin silver ring with three points
			local ring = R * 0.13
			for i = 0, 15 do
				local ang = i / 16 * math.pi * 2
				local seg = piece(Enum.PartType.Block, Vector3.new(2 * math.pi * ring / 16 * 1.2, 0.012, 0.02), silver, Enum.Material.Metal)
				table.insert(parts, { part = seg :: any, offset = CFrame.new(ring * math.cos(ang), ring * math.sin(ang), 0.15) * CFrame.Angles(0, 0, ang + math.pi / 2) })
			end
			-- (standing on one point, not the real star's two: owner, 2026-10-17, no real badges)
			for _, ang in { -math.pi / 2, -math.pi / 2 + math.pi * 2 / 3, -math.pi / 2 - math.pi * 2 / 3 } do
				local point = piece(Enum.PartType.Block, Vector3.new(ring, 0.014, 0.02), silver, Enum.Material.Metal)
				table.insert(parts, { part = point :: any, offset = CFrame.Angles(0, 0, ang) * CFrame.new(ring / 2, 0, 0.15) })
			end
		else
			local badge = piece(Enum.PartType.Cylinder, Vector3.new(0.02, R * 0.22, R * 0.22), silver, Enum.Material.Metal)
			table.insert(parts, { part = badge :: any, offset = CFrame.new(0, 0, 0.15) * CFrame.Angles(0, math.pi / 2, 0) })
		end
		local column = piece(Enum.PartType.Cylinder, Vector3.new(0.9, 0.26, 0.26), leather, Enum.Material.SmoothPlastic)
		table.insert(parts, { part = column :: any, offset = CFrame.new(0, 0, -0.5) * CFrame.Angles(0, math.pi / 2, 0) })
		out.steer = { mount = mount, parts = parts, radius = R * 0.95 }
	end

	-- the driver sits a real reach behind the wheel (~60 cm): some models' seats put the eye too close
	if out.steer and out.eye then
		local wz = out.steer.mount.Position.Z
		local eye = out.eye :: Vector3
		-- (27 Dec) and not further back either: some seats put it 12 cm too far, so the roof filled the picture
		local reach = Config.Camera.EyeReach
		out.eye = Vector3.new(eye.X, eye.Y, math.clamp(wz + reach, eye.Z - 0.6, eye.Z + 0.3))
	end
	-- every car the same view (owner, 2026-10-23): the eye sits where a driver's eyes are in a real
	-- car, under the roof line above the seat by a sixth of the roof's height (~16 cm in a
	-- supercar, ~30 cm in an SUV), so the head never goes through the roof; and always a little over
	-- the top of the steering wheel, so the windshield isn't hidden behind it. Without a roof (a
	-- convertible's windshield frame counts) it sits 0.8 studs over the wheel. An EyeHeight
	-- attribute still nudges it.
	if out.eye then
		local eye = out.eye :: Vector3
		local lift = (src:GetAttribute("EyeHeight") :: number?) or 0
		local wheelTop = if out.steer then out.steer.mount.Position.Y + out.steer.radius * 0.9 else nil
		local y: number? = nil
		if roofTop then
			y = roofTop - math.clamp(roofTop * 0.17, 0.5, 0.95)
			if wheelTop then
				y = math.min(math.max(y :: number, wheelTop + 0.35), roofTop - 0.4)
			end
		elseif out.steer then
			y = out.steer.mount.Position.Y + 0.8
		end
		if y and out.steer then
			-- (27 Dec, all 58 measured: 0.8 to 1.0 over the wheel's middle, 30 cm like a real driver; one sat on the roof at 1.5)
			y = math.min(y :: number, out.steer.mount.Position.Y + 1.0)
		end
		if y then
			out.eye = Vector3.new(eye.X, y + lift, eye.Z)
		end
	end

	-- gauges: look from the eye through the top half of the wheel and stop at the first
	-- dash surface past it (that's where the car's own instrument cluster is)
	if out.eye then
		local eyeW = frame:PointToWorldSpace(out.eye / scale)
		local fwdW = frame.LookVector
		local target: Vector3
		local minDist: number
		local rm: number -- wheel radius, model studs
		if out.steer then
			local mountW = frame * CFrame.new(out.steer.mount.Position / scale)
			rm = out.steer.radius / scale
			target = mountW.Position + Vector3.yAxis * rm * 0.35
			minDist = (target - eyeW).Magnitude + 0.15 / scale
		else
			rm = 0.5 / scale
			target = eyeW + fwdW * (2.2 / scale) - Vector3.yAxis * (0.75 / scale)
			minDist = 1.2 / scale
		end
		local dir = (target - eyeW).Unit
		local best = math.huge
		for _, d in visible do
			if inWheel[d] or inSteer(d) then
				continue
			end
			local o = d.CFrame:PointToObjectSpace(eyeW)
			local h = d.Size / 2
			if math.abs(o.X) <= h.X and math.abs(o.Y) <= h.Y and math.abs(o.Z) <= h.Z then
				continue -- a shell around the driver (whole-cabin mesh): not a dash surface
			end
			local v = d.CFrame:VectorToObjectSpace(dir)
			local tmin, tmax = -math.huge, math.huge
			local hit = true
			for _, ax in { "X", "Y", "Z" } do
				local oa, va, ha = (o :: any)[ax], (v :: any)[ax], (h :: any)[ax]
				if math.abs(va) < 1e-6 then
					if math.abs(oa) > ha then
						hit = false
						break
					end
				else
					local t1, t2 = (-ha - oa) / va, (ha - oa) / va
					tmin = math.max(tmin, math.min(t1, t2))
					tmax = math.min(tmax, math.max(t1, t2))
				end
			end
			if hit and tmax >= tmin and tmin > minDist and tmin < best then
				best = tmin
			end
		end
		local ownDesign = CarSkin.CLUSTER_STYLE[src.Name] ~= nil
		-- how far past the wheel the car's real cluster sits (studs); the Aventador's is deep in its hood
		local depth = if src.Name == "lambrini_lp700" then 1.0 else 0.45
		local t = if best < 4 / scale * 3 and not ownDesign then best - 0.03 / scale else (target - eyeW).Magnitude + depth / scale
		local posW = eyeW + dir * t
		local pos = frame:PointToObjectSpace(posW) * scale
		local eyeG = out.eye
		out.cluster = CFrame.lookAt(pos, pos + (pos - eyeG).Unit) -- back face looks at the driver
		local r = rm * scale
		-- full-width clusters (rev counter + two side screens) are about as wide as the wheel
		out.clusterSize = if ownDesign then Vector2.new(r * 2.3, r * 0.85) else Vector2.new(r * 1.7, r * 0.62)
	end

	-- the model's own gauge needles: turned live by Driving (speed / revs)
	local gaugeOf: { [BasePart]: boolean } = {}
	if out.eye then
		local function kindOf(d: Instance): string?
			local a: Instance? = d.Parent
			while a and a ~= src do
				local n = a.Name:lower()
				if n == "spdn" or n == "tacn" then
					return nil -- tick marks, not needles
				end
				if n:find("speed") or n:find("spd") then
					return "speed"
				end
				if n:find("tach") or n:find("tac") or n:find("rpm") then
					return "rpm"
				end
				a = a.Parent
			end
			local n = d.Name:lower()
			return if n:find("speed") then "speed" elseif n:find("rpm") or n:find("tach") then "rpm" else nil
		end
		local gauges = {}
		local pivots: { { pos: Vector3, kind: string } } = {}
		-- our converted cars' own needle parts (OWN_NEEDLES): each turns about its dial's middle
		local ownSpecs = CarSkin.OWN_NEEDLES[src.Name]
		if ownSpecs then
			local steer = out.steer
			for _, d in visible do
				local kind = d.Name:match("^Needle_(%a+)")
				if kind then
					gaugeOf[d] = true -- not a body part
					for _, own in ownSpecs do
						if own.kind == kind and steer then
							local m = CarBuilder.STUDS_PER_METRE
							local face = own.face.Unit
							local upV = (Vector3.yAxis - face * face.Y).Unit
							local pv = steer.mount.Position + own.at * m
							local pivot = CFrame.lookAt(pv, pv - face, upV) -- +Z looks at the driver
							local t = tmpl(d, Vector3.zero)
							table.insert(gauges, { kind = kind, pivot = pivot, parts = { { part = t.part, offset = pivot:Inverse() * t.offset } }, scale = own.scale, rest = own.rest, unit = own.unit })
							out.ownNeedles = true
						end
					end
				end
			end
		end
		for _, d in visible do
			local n = d.Name:lower()
			if out.ownNeedles then
				break -- (its needles are all done above)
			end
			if not inWheel[d] and not inSteer(d) and (n:find("needle") or n:find("arrow")) and not n:find("blinker") then
				local kind = kindOf(d)
				-- one needle per dial: a second piece of the same dial only hides
				local dup = false
				if kind then
					for _, pv in pivots do
						if pv.kind == kind and (pv.pos - d.Position).Magnitude < 0.5 then
							dup = true
						end
					end
				end
				if dup or (kind and CarSkin.CLUSTER_STYLE[src.Name]) then
					gaugeOf[d] = true
				elseif kind then
					-- turns about the small hub part next to it, else about itself
					local pivotPos = d.Position
					for _, sib in (d.Parent :: Instance):GetChildren() do
						if sib ~= d and sib:IsA("BasePart") and not sib.Name:lower():find("needle") and (sib.Position - d.Position).Magnitude < 0.6 then
							pivotPos = sib.Position
							break
						end
					end
					table.insert(pivots, { pos = pivotPos, kind = kind })
					local pv = frame:PointToObjectSpace(pivotPos) * scale
					local eyeG = out.eye :: Vector3
					local pivot = CFrame.lookAt(pv, pv + (pv - eyeG).Unit) -- +Z looks at the driver
					-- a slim red needle from the hub, pointing where the model's needle rests
					local tip = pivot:PointToObjectSpace(frame:PointToObjectSpace(d.Position) * scale)
					local rest = Vector3.new(tip.X, tip.Y, 0)
					local len: number
					if rest.Magnitude > 0.02 then
						len = rest.Magnitude * 2
						rest = rest.Unit
					else
						len = math.max(d.Size.X, d.Size.Y, d.Size.Z) * scale
						rest = Vector3.new(-0.7, -0.7, 0).Unit -- needle at rest: about 7 o'clock
					end
					len = math.clamp(len, 0.2, 0.6) * (CarSkin.NEEDLE_LENGTH[src.Name] or 1)
					-- a thin red line (no neon glow: it made the needle look thick)
					local needle = Instance.new("Part")
					needle.Size = Vector3.new(0.016, 0.016, len)
					needle.Color = Color3.fromRGB(235, 30, 30)
					needle.Material = Enum.Material.SmoothPlastic
					needle.CanCollide = false
					needle.CanQuery = false
					needle.CanTouch = false
					needle.Massless = true
					needle.CastShadow = false
					local offset = CFrame.lookAt(rest * len / 2 + Vector3.new(0, 0, 0.01), rest * len + Vector3.new(0, 0, 0.01))
					gaugeOf[d] = true
					table.insert(gauges, { kind = kind, pivot = pivot, parts = { { part = needle, offset = offset } } })
				end
			end
		end
		-- the model's own static needles next to a dial we drive (e.g. "Gauge Arrows") are hidden
		for _, d in visible do
			local n = d.Name:lower()
			if not gaugeOf[d] and (n:find("needle") or n:find("arrow")) and not n:find("blinker") then
				for _, pv in pivots do
					if (pv.pos - d.Position).Magnitude < 0.6 then
						gaugeOf[d] = true
						break
					end
				end
			end
		end
		out.gauges = gauges
		out.ownGauges = #gauges > 0
		for _, d in visible do
			local gui = d:FindFirstChildWhichIsA("SurfaceGui")
			if gui and gui:FindFirstChild("Needle", true) then
				out.ownGauges = true
				break
			end
		end
	end

	-- every rough surface becomes smooth: Roblox's Sand / Fabric / Leather / Concrete etc. carry a
	-- bumpy pattern that makes interiors look grainy up close
	local ROUGH = {
		Sand = true, Fabric = true, Leather = true, Concrete = true, Granite = true, Slate = true,
		Cobblestone = true, Pebble = true, Brick = true, Wood = true, WoodPlanks = true, Marble = true,
		CorrodedMetal = true, DiamondPlate = true, Foil = true, Plastic = true, Rubber = true, Asphalt = true,
		Basalt = true, Rock = true, Ground = true,
	}
	local function cabinMaterial(d: BasePart, p: BasePart)
		if ROUGH[d.Material.Name] then
			p.Material = Enum.Material.SmoothPlastic
			p:SetAttribute("Trim", true) -- upholstery-like: a cabin swap can take out bigger pieces of it
		end
	end

	-- (2026-11-08) scissor doors: Doors/Door_L and Door_R (tools/doors.py, tools/riviera/DoorsApply.luau): their parts
	-- turn on the door's Hinge (its X axis); they also stay in body, closed (DoorSide), for the lite bodies
	local doorOf: { [BasePart]: string } = {}
	local doorHinges: { [string]: BasePart } = {}
	local doorParts: { [string]: { Template } } = {}
	local doorsNode = src:FindFirstChild("Doors")
	if doorsNode then
		for _, dm in doorsNode:GetChildren() do
			local side = dm.Name:match("^Door_(%a%d?)$") -- (2026-11-14: Door_L2 / Door_R2, the rear doors)
			local hinge = dm:FindFirstChild("Hinge")
			if side and hinge and hinge:IsA("BasePart") then
				doorHinges[side] = hinge
				for _, d in dm:GetDescendants() do
					if d:IsA("BasePart") and d ~= hinge then
						doorOf[d] = side
					end
				end
			end
		end
	end

	local k = 0
	local baseId = src.Name:match("^[^@]+") or src.Name
	local redPart, redShell = CarFinish.RED_PART[baseId], CarFinish.RED_SHELL[baseId]
	local redParts: { { d: BasePart, t: Template } } = {}
	for _, d in visible do
		if not inWheel[d] and not (out.steer and inSteer(d)) and not gaugeOf[d] then
			local doorSide = doorOf[d]
			local glowSkin = CarFinish.isGlowSkin(baseId, d.Name)
			if glowSkin and doorSide ~= "L" and doorSide ~= "R" then
				continue -- (27 Dec: the lit picture of the lamps, lying in the lamps themselves: CarFinish.GLOW_SKIN)
			end
			k += 1
			local t = tmpl(d, Vector3.zero)
			t.part:SetAttribute("SrcName", if redPart == d.Name then "SeeThrough_Lens_Red" else d.Name) -- on-screen gauges are found by these names
			if doorSide then
				t.part:SetAttribute("DoorSide", doorSide)
				doorParts[doorSide] = doorParts[doorSide] or {}
				table.insert(doorParts[doorSide], t)
			end
			-- the lamp shells (CarLamps): dark until CarLamps lights them; the tail ones work like any tail lamp
			if d.Name:sub(1, 7) == "LampFx_" then
				if d.Name:sub(8, 11) == "Tail" then
					tailShell(t.part, 1, 0.3)
					t.part:SetAttribute("Solid", true) -- (24 Dec: lit = opaque, Driving.tailsLook)
					t.part:SetAttribute("RedOff", redShell)
					if d:FindFirstChild("LampOn") then -- (27 Dec, the R34) a drawn lit lens in place of a glowing disc
						t.part.Material = Enum.Material.SmoothPlastic
						t.part.Transparency = 1
					end
				else
					t.part.Transparency = 1
				end
			end
			cabinMaterial(d, t.part)
			if isWindow(d) then
				clearGlass(t.part)
			end
			if glowSkin then
				CarFinish.mirrorLamp(t.part, doorSide :: string)
			end
			out.body["Part" .. k] = t
			if isTail(d) then
				local sh = tmpl(d, Vector3.zero)
				tailShell(sh.part, 1.012, 0.45)
				out.body["Tail" .. k] = sh
			elseif not d:IsA("MeshPart") or not hasTexture(d :: MeshPart) then
				-- plain red parts at the back may be the lamps of a car with nothing named (below)
				local c = d.Color
				if c.R > 0.45 and c.R > c.G * 2.2 and c.R > c.B * 2.2 and d.Transparency < 0.6 then
					table.insert(redParts, { d = d, t = t })
				end
			end
		end
	end
	for i, d in lampGlows do
		local sh = tmpl(d, Vector3.zero)
		tailShell(sh.part, 1, 0.3)
		out.body["TailGlow" .. i] = sh
	end
	if tails and tails.wb then
		local spm = dims.wb / tails.wb
		for i, spot in tails.spots do
			local face = spot.face.Unit
			local pos = Vector3.new(spot.at.X * spm, spot.at.Y * spm + modelR * scale, spot.at.Z * spm) + face * 0.006 * spm
			local p = Instance.new("Part")
			p.Name = "TailSpot"
			p.Size = Vector3.new(spot.w * spm, spot.h * spm, 0.02)
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			tailShell(p, 1, 0.3)
			local up = if math.abs(face.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
			out.body["TailSpot" .. i] = { part = p, offset = CFrame.lookAt(pos, pos + face, up) }
		end
	end
	-- the red glow behind the lamps: level with them, just behind the car
	do
		local back, ySum, n = -math.huge, 0, 0
		for name, t in out.body do
			local ocf = t.offset
			local h = t.part.Size / 2
			local ext = math.abs(ocf.RightVector.Z) * h.X + math.abs(ocf.UpVector.Z) * h.Y + math.abs(ocf.LookVector.Z) * h.Z
			back = math.max(back, ocf.Position.Z + ext)
			if t.part:GetAttribute("TailLight") then
				ySum += ocf.Position.Y
				n += 1
			end
		end
		-- nothing named or measured: plain red parts in the last sixth of the car, above the axles
		if n == 0 and back > -math.huge then
			local front = math.huge
			for _, t in out.body do
				front = math.min(front, t.offset.Position.Z)
			end
			local len = back - front
			for i, rp in redParts do
				local o = rp.t.offset.Position
				local sz = rp.t.part.Size
				if o.Z > back - len / 6 and o.Y > dims.wheelR * 0.9 and math.max(sz.X, sz.Y, sz.Z) < 2.4 then
					local sh = tmpl(rp.d, Vector3.zero)
					tailShell(sh.part, 1.012, 0.45)
					out.body["TailRed" .. i] = sh
					ySum += o.Y
					n += 1
				end
			end
		end
		if back > -math.huge then
			out.tailGlow = Vector3.new(0, if n > 0 then ySum / n else dims.wheelR * 1.6, back + 0.8)
		end
	end
	local generic = out.generic :: { [string]: GenericWheel }
	for _, g in groups do
		local c = frame:PointToObjectSpace(g.center) * scale
		local key = (if c.Z < 0 then "F" else "R") .. (if c.X < 0 then "L" else "R")
		local parts = {}
		-- our converted cars: "<corner>_static_*" pieces (calipers) steer with the wheel but don't spin
		local fixed = {}
		for _, d in g.parts do
			table.insert(if d.Name:lower():find("_static_", 1, true) then fixed else parts, tmpl(d, c))
		end
		-- the maker's logo on the wheel's centre cap: covered (our emblem for the brands with one)
		-- (2026-11-08) our wheel kit v2 has a blank cap of its own: no cover over where the model's cap was
		local kit2 = false
		for _, d in g.parts do
			if d:GetAttribute("WheelRole") then
				kit2 = true
				break
			end
		end
		local cap = if kit2 then nil else marks and marks.caps[key]
		if marks and cap then
			local spm = dims.wb / marks.wb
			local side = if c.X < 0 then -1 else 1
			local pos = Vector3.new(side * (cap.surface + 0.003) * spm, 0, 0)
			local look = Vector3.new(side, 0, 0)
			for _, t in coverParts(CFrame.lookAt(pos, pos + look), cap.r * 2 * spm, cap.r * 2 * spm, cap.color, true, marks.brand) do
				table.insert(parts, t)
			end
		end
		generic[key] = { x = c.X, parts = parts, fixed = if #fixed > 0 then fixed else nil }
	end
	-- logos printed on the paint or a plate: covered in the colour round them, or with our emblem
	if marks then
		local spm = dims.wb / marks.wb
		local n = 0
		for _, cv in marks.covers do
			local face = cv.face.Unit
			-- (the frame's origin is on the ground, the measures from the wheel centres' height)
			local pos = Vector3.new(cv.at.X * spm, cv.at.Y * spm + modelR * scale, cv.at.Z * spm) + face * 0.003 * spm
			local up = if math.abs(face.Y) > 0.95 then Vector3.zAxis else Vector3.yAxis
			for _, t in coverParts(CFrame.lookAt(pos, pos + face, up), cv.w * spm, cv.h * spm, cv.color, cv.disc, if cv.emblem then marks.brand else nil) do
				n += 1
				out.body["Mark" .. n] = t
			end
		end
	end
	-- our own side lettering (SideDecals), both sides: a see-through flat part just off the door
	local lettering = SideDecals.lettering[src.Name]
	if lettering then
		local spm = dims.wb / lettering.wb
		for _, side in { 1, -1 } do
			local face = Vector3.new(side, 0, -lettering.slope).Unit
			local middle = lettering.centre or 0
			local pos = Vector3.new((middle + side * lettering.at.X) * spm, lettering.at.Y * spm + modelR * scale, lettering.at.Z * spm)
			local thick = 0.02
			local part = Instance.new("Part")
			part.Name = "Lettering"
			part.Size = Vector3.new(lettering.w * spm, lettering.h * spm, thick)
			part.Transparency = 1
			part.CastShadow = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
			local decal = Instance.new("Decal")
			decal.Face = Enum.NormalId.Front
			decal.Texture = lettering.image
			decal.Parent = part
			local t = { part = part, offset = CFrame.lookAt(pos, pos + face, Vector3.yAxis) * CFrame.new(0, 0, thick / 2) } :: any
			out.body["Lettering" .. side] = t
			-- (on the door: it goes up with it; +X is the car's right)
			local doorSide = if side > 0 then "R" else "L"
			if doorHinges[doorSide] then
				part:SetAttribute("DoorSide", doorSide)
				doorParts[doorSide] = doorParts[doorSide] or {}
				table.insert(doorParts[doorSide], t)
			end
		end
	end
	if next(doorHinges) then
		local doors = {}
		for side, hinge in doorHinges do
			local rel = frame:ToObjectSpace(hinge.CFrame)
			local hingeT = CFrame.new(rel.Position * scale) * rel.Rotation
			local parts = {}
			local list = doorParts[side]
			if list then
				for _, t in list do
					table.insert(parts, { part = t.part, offset = hingeT:Inverse() * t.offset })
				end
			end
			doors[side] = { hinge = hingeT, parts = parts, open = (hinge:GetAttribute("Open") :: number?) or 70 }
		end
		out.doors = doors
	end
	return out
end

-- cabin parts: inside the body around the driver, not glass, and not a whole-body shell (big
-- upholstered shells narrower than the body are the old cabin's lining and seats: they go too)
local function inCabin(t: Template, eye: Vector3, halfW: number, rear: number): boolean
	local p, s = t.offset.Position, t.part.Size
	if t.part.Transparency >= 0.3 or t.part.Material == Enum.Material.Glass then
		return false
	end
	if math.max(s.X, s.Y, s.Z) > 9 then
		local cf = t.offset
		local width = math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z
		if not (t.part:GetAttribute("Trim") and width <= halfW * 2.64 and math.max(s.X, s.Y, s.Z) <= 12) then
			return false
		end
	end
	return math.abs(p.X) < halfW and p.Z > eye.Z - 3.4 and p.Z < eye.Z + rear and p.Y > 0.3 and p.Y < eye.Y + 0.4
end

local function cabinHalfWidth(out: Imported): number
	local w = math.huge
	local generic = out.generic
	if generic then
		for _, g in generic do
			w = math.min(w, math.abs(g.x))
		end
	end
	return if w < math.huge then w * 0.85 else 2
end

function transplantInterior(out: Imported, donor: Imported, rear: number)
	local eye, deye = out.eye, donor.eye
	if not (eye and deye) then
		error("no driver's seat to line the cabins up on")
	end
	local halfW = math.min(cabinHalfWidth(out), cabinHalfWidth(donor))
	-- lined up on the eye's height and seat position; sideways the donor's own layout is kept
	-- (both are centred on the car), and the camera moves to its driver's seat
	local shift = CFrame.new(0, eye.Y - deye.Y, eye.Z - deye.Z)
	out.eye = Vector3.new(deye.X, eye.Y, eye.Z)
	local body: { [string]: Template } = {}
	for name, t in out.body do
		if not inCabin(t, eye, halfW, rear) then
			body[name] = t
		end
	end
	local k = 0
	for _, t in donor.body do
		if inCabin(t, deye, halfW, rear) then
			k += 1
			body["Cabin" .. k] = { part = t.part, offset = shift * t.offset }
		end
	end
	out.body = body
	out.steer = if donor.steer then { mount = shift * donor.steer.mount, parts = donor.steer.parts, radius = donor.steer.radius } else nil
	local gauges = {}
	if donor.gauges then
		for _, gauge in donor.gauges do
			table.insert(gauges, { kind = gauge.kind, pivot = shift * gauge.pivot, parts = gauge.parts, scale = gauge.scale, rest = gauge.rest, unit = gauge.unit })
		end
	end
	out.gauges = gauges
	out.ownGauges = donor.ownGauges
	out.cluster = if donor.cluster then shift * donor.cluster else nil
	out.clusterSize = donor.clusterSize
end

-- traffic on an imported model (when the lite meshes can't be made): only what shows from outside.
-- A part goes when it sits wholly inside the cabin box: between the dash and the rear axle, inside
-- the wheels' track, under the roof line (owner, 2026-10-23: no interiors in traffic)
local exteriorCache: { [string]: { [string]: Template } } = {}
local function exteriorOf(id: string, out: Imported, wb: number): { [string]: Template }
	local cached = exteriorCache[id]
	if cached then
		return cached
	end
	local eye = out.eye
	if not (eye and out.generic and next(out.generic)) then
		exteriorCache[id] = out.body
		return out.body
	end
	local halfW = cabinHalfWidth(out)
	local front, back, top = eye.Z - 3.4, wb / 2 - 0.3, eye.Y + 0.4
	local body: { [string]: Template } = {}
	for name, t in out.body do
		local cf, h = t.offset, t.part.Size / 2
		local p = cf.Position
		local ex = math.abs(cf.RightVector.X) * h.X + math.abs(cf.UpVector.X) * h.Y + math.abs(cf.LookVector.X) * h.Z
		local ey = math.abs(cf.RightVector.Y) * h.X + math.abs(cf.UpVector.Y) * h.Y + math.abs(cf.LookVector.Y) * h.Z
		local ez = math.abs(cf.RightVector.Z) * h.X + math.abs(cf.UpVector.Z) * h.Y + math.abs(cf.LookVector.Z) * h.Z
		local inside = math.abs(p.X) + ex < halfW and p.Z - ez > front and p.Z + ez < back and p.Y + ey < top and p.Y - ey > 0.3
		-- (bolt-sized detail is left off traffic too: nobody sees it on a passing car)
		local tiny = math.max(t.part.Size.X, t.part.Size.Y, t.part.Size.Z) < 0.3 and t.part.Material ~= Enum.Material.Neon
		-- (24 Dec: paint always stays: Body_Paint_Fill covers the holes of a maker's letters)
		if string.find(name, "^Body_Paint") or (not inside or t.part.Transparency >= 0.3 or t.part.Material == Enum.Material.Glass) and not tiny then
			body[name] = t
		end
	end
	exteriorCache[id] = body
	return body
end

-- (28 Dec) a trim may have a copy of its body with its own inside: CarModels.<trim>@doors (the R35 Zenith); else it is
-- the car it borrows. Everything else (lamps, dials, screens, plates) stays under the body's name
local function insideOf(trim: string): string
	local model = Cars.modelOf(trim)
	if model == trim then
		return trim
	end
	local folder = ReplicatedStorage:FindFirstChild("CarModels", true)
	return if folder and folder:FindFirstChild(trim .. "@doors") then trim else model
end

local function importedFor(id: string): Imported?
	local cached = importCache[id]
	if cached ~= nil then
		return if cached then cached else nil
	end
	local folder = ReplicatedStorage:FindFirstChild("CarModels", true) -- anywhere in ReplicatedStorage
	local alias = CarBuilder.MODEL_ALIAS[id]
	local src = if folder then folder:FindFirstChild(id, true) or (if alias then folder:FindFirstChild(alias, true) else nil) else nil
	-- (2026-11-08) scissor doors: with the car's switch on, its model with doors (CarModels.<id>@doors), read under
	-- the car's own name (every table here is keyed by it); with it off, the old model, exactly as before
	local doorsOn = (Config :: any).Doors and (Config :: any).Doors[Cars.modelOf(id)] == true
	local withDoors = if doorsOn and folder then folder:FindFirstChild(id .. "@doors", true) else nil
	if withDoors then
		local copy = withDoors:Clone()
		copy.Name = Cars.modelOf(id)
		src = copy
	end
	local result: Imported? = nil
	if src then
		local ok, res = pcall(readImported, src)
		if ok then
			result = res
		else
			warn("[CityLegends] CarModels/" .. id .. " could not be used:", res)
		end
	end
	importCache[id] = result or false
	return result
end

-- Build the meshes ahead of time (loading screen): every traffic design plus the given full ones
function CarSkin.preload(fullIds: { string }?)
	-- lite meshes only for the cars traffic uses (all 55 would exceed the mesh memory budget)
	for _, id in CarBuilder.TRAFFIC_POOL do
		local spec = Cars.get(id)
		bodyFor(spec.Id, spec.Class, true)
		task.wait()
	end
	-- read every imported model in the background, so opening one in the garage doesn't hitch
	task.spawn(function()
		for _, spec in Cars.List do
			importedFor(insideOf(spec.Id))
			task.wait(0.05)
		end
	end)
	local full: { string } = fullIds or {}
	for _, id in full do
		local spec = Cars.get(id)
		if not importedFor(spec.Id) then
			bodyFor(spec.Id, spec.Class, false)
			task.wait()
		end
	end
end

local function place(t: Template, name: string, look: Look, color: Color3, cf: CFrame, weldTo: BasePart, parent: Instance, scale: number?): MeshPart
	local p = t.part:Clone()
	local k = scale or 1
	p.Name = name
	p.Material = look.material
	p.Color = look.color or color
	p.Reflectance = look.reflectance
	p.Transparency = look.transparency
	p.CastShadow = look.shadow
	if k ~= 1 then
		p.Size *= k
		p.CFrame = cf * CFrame.new(t.offset.Position * k) * t.offset.Rotation
	else
		p.CFrame = cf * t.offset
	end
	p.Parent = parent
	local w = Instance.new("WeldConstraint")
	w.Part0 = weldTo
	w.Part1 = p
	w.Parent = p
	return p
end

-- real names that are part of a model's shape: covered, with our name on top (SideDecals)
local function addPatches(id: string, skin: Instance, root: BasePart)
	for i, patch in SideDecals.patches[id] or {} do
		for _, side in (if patch.both then { 1, -1 } else { 1 }) :: { number } do
			local flip = Vector3.new(side, 1, 1)
			local at = Vector3.new((patch.centre or 0) + side * patch.at.X, patch.at.Y, patch.at.Z)
			local face = patch.face.Unit * flip
			local thick = patch.thick or 0.02
			local p = Instance.new("Part")
			p.Name = "SkinPatch" .. i
			p.Anchored = false
			p.CastShadow = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.Material = Enum.Material.SmoothPlastic
			local cf = root.CFrame * CFrame.lookAt(at, at + face, (patch.up or Vector3.yAxis) * flip) * CFrame.new(0, 0, thick / 2)
			if patch.disc then
				p.Shape = Enum.PartType.Cylinder
				p.Size = Vector3.new(thick, patch.w, patch.w)
				cf *= CFrame.Angles(0, math.pi / 2, 0)
			else
				p.Size = Vector3.new(patch.w, patch.h, thick)
			end
			p.CFrame = cf
			if patch.image then
				p.Transparency = 1
				local decal = Instance.new("Decal")
				decal.Face = Enum.NormalId.Front
				decal.Texture = patch.image
				if patch.tint then
					decal.Color3 = patch.tint
				end
				decal.Parent = p
			elseif patch.match then
				for _, d in skin:GetChildren() do
					if d:IsA("BasePart") and d:GetAttribute("SrcName") == patch.match then
						p.Color = d.Color
						p.Material = d.Material
						p.MaterialVariant = d.MaterialVariant
						p.Reflectance = d.Reflectance
						break
					end
				end
				p:SetAttribute("SrcName", patch.src)
			elseif patch.color then
				p.Color = patch.color
			end
			p.Parent = skin
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
		end
	end
end

--[[
	destroyReplaced: true for local-only models (traffic, cutscene, garage
	preview) - the old bodywork is deleted. For replicated player cars it is
	hidden with LocalTransparencyModifier instead.
	lite: lighter meshes (traffic)
]]
local DEFAULT_LOOK = {
	r = 115, face = Color3.fromRGB(12, 12, 14), bezel = Color3.fromRGB(170, 174, 184), bezelW = 4, tick = Color3.fromRGB(235, 238, 245),
	tickR = 110, major = { 13, 3 }, minor = { 7, 1.5 }, minors = 1, num = Color3.fromRGB(240, 242, 248), numR = 84, size = 20,
	font = "GothamBold", step = 20, needle = Color3.fromRGB(235, 40, 30), needleW = 6, hub = Color3.fromRGB(24, 24, 26), hubR = 14,
}

-- our own dial over one of the car's dials, drawn like the real one (DialLooks: colours, numbers,
-- red zone, needle, logos), in canvas pixels where 100 is the needle length. Returns the canvas
-- radius in those pixels.
local function drawDialFace(sg: SurfaceGui, dl: DialSpec, look: { [string]: any }): number
	local pts: { { number } } = {}
	for v, a in string.gmatch(dl.scale, "(%-?[%d%.]+):(%-?[%d%.]+)") do
		table.insert(pts, { tonumber(v) :: number, tonumber(a) :: number })
	end
	if look.faceless then
		-- only the needle (drawn by the caller) over the model's own dial
		sg.CanvasSize = Vector2.new(200, 200)
		sg.LightInfluence = 0
		if look.image then
			local R = look.faceR or 100
			sg.CanvasSize = Vector2.new(2 * R, 2 * R)
			sg.LightInfluence = 0.35 -- (white faces: lit, not burning; night stays readable)
			sg.Brightness = 1.15
			local face = Instance.new("ImageLabel")
			face.BackgroundTransparency = 1
			face.Image = look.image
			face.Size = UDim2.fromScale(1, 1)
			face.ZIndex = 1
			face.Parent = sg
			return R
		end
		return 100
	end
	local R = look.r + (look.bezelW or 0) + 4
	sg.CanvasSize = Vector2.new(2 * R, 2 * R)
	if #pts < 2 then
		return R
	end
	local function angleOf(v: number): number
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			if v <= b[1] or i == #pts - 1 then
				return a[2] + (b[2] - a[2]) * (v - a[1]) / (b[1] - a[1])
			end
		end
		return pts[#pts][2]
	end
	local function frame(z: number, color: Color3?): Frame
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BackgroundColor3 = color or Color3.new()
		f.BackgroundTransparency = if color then 0 else 1
		f.ZIndex = z
		f.Parent = sg
		return f
	end
	local function circle(x: number, y: number, r: number, fill: Color3?, stroke: Color3?, w: number?, z: number)
		local f = frame(z, fill)
		f.Position = UDim2.fromOffset(R + x, R + y)
		f.Size = UDim2.fromOffset(2 * r, 2 * r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		if stroke then
			local st = Instance.new("UIStroke")
			st.Color = stroke
			st.Thickness = w or 2
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = f
		end
	end
	-- a bar along the radius at angle a (degrees clockwise from 12), from r0 to r1
	local function bar(a: number, r0: number, r1: number, w: number, color: Color3, z: number)
		local t = math.rad(a)
		local mid = (r0 + r1) / 2
		local f = frame(z, color)
		f.Position = UDim2.fromOffset(R + mid * math.sin(t), R - mid * math.cos(t))
		f.Size = UDim2.fromOffset(w, r1 - r0)
		f.Rotation = a
	end
	local function text(t: string, x: number, y: number, size: number, color: Color3, font: string?, z: number)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromOffset(R + x, R + y)
		l.Size = UDim2.fromOffset(math.max(40, size * #t), size + 6)
		local okFont, f = pcall(function()
			return (Enum.Font :: any)[font or "GothamMedium"]
		end)
		l.Font = if okFont and f then f else Enum.Font.GothamMedium
		l.TextSize = size
		l.TextColor3 = color
		l.Text = t
		l.ZIndex = z
		l.Parent = sg
	end
	-- numbers never touch: at most the gap to their neighbour along the arc
	local function fitSize(size: number, r: number, vals: { number }, labels: { string }, toMain: (number) -> number): number
		local gap, chars = math.huge, 1
		for i, v in vals do
			chars = math.max(chars, #labels[i])
			if i > 1 then
				gap = math.min(gap, math.abs(angleOf(toMain(v)) - angleOf(toMain(vals[i - 1]))) * math.pi / 180 * r)
			end
		end
		return if gap < math.huge then math.min(size, gap * 0.92 / (0.62 * chars)) else size
	end
	local top = pts[#pts][1]
	if look.bezelW then
		circle(0, 0, look.r + look.bezelW, look.bezel, nil, nil, 1)
	end
	circle(0, 0, look.r, look.face, nil, nil, 2)
	if look.inner then
		circle(0, 0, look.innerR, look.inner, nil, nil, 3)
	end
	for _, l in look.lines or {} do
		circle(0, 0, l.r, nil, l.c, l.w, 4)
	end
	for _, c in look.circles or {} do
		circle(c.x, c.y, c.r, c.fill, c.stroke, c.w, 4)
	end
	for _, b in look.bands or {} do
		local a0, a1 = angleOf(b.from), angleOf(b.to)
		local n = math.max(2, math.floor(math.abs(a1 - a0) / 3))
		for i = 0, n - 1 do
			local a = a0 + (a1 - a0) * (i + 0.5) / n
			bar(a, b.r - b.w / 2, b.r + b.w / 2, math.abs(a1 - a0) / n * math.pi / 180 * b.r + 1.5, b.c, 5)
		end
	end
	for _, rc in look.rects or {} do
		local f = frame(6, rc.c)
		f.Position = UDim2.fromOffset(R + rc.x, R + rc.y)
		f.Size = UDim2.fromOffset(rc.w, rc.h)
	end
	-- ticks and numbers
	local step = look.step
	local v0 = look.start or math.ceil(pts[1][1] / step) * step
	local vals, labels = {}, {}
	local v = v0
	while v <= top + 1e-6 do
		table.insert(vals, v)
		table.insert(labels, tostring(math.floor(v / (look.div or 1) + 0.5)))
		v += step
	end
	local size = fitSize(look.size, look.numR, vals, labels, function(x)
		return x
	end)
	local minors = look.minors or 1
	for i, val in vals do
		for k = 0, minors do
			local vv = val + step * k / (minors + 1)
			if vv <= top + 1e-6 and not (k > 0 and i == #vals and vv > val) then
				local major = k == 0
				local dims = if major then look.major else look.minor
				local red = look.red ~= nil and vv >= look.red
				bar(angleOf(vv), look.tickR - dims[1], look.tickR, dims[2], if red then look.redC or Color3.fromRGB(225, 35, 28) else look.tick, 6)
			end
		end
		local t = math.rad(angleOf(val))
		local red = look.numRed ~= nil and look.red ~= nil and val >= look.red
		text(labels[i], look.numR * math.sin(t), -look.numR * math.cos(t), size, if red then look.numRed else look.num, look.font, 7)
	end
	-- a second scale in another unit (km/h round the outside of a mph dial)
	local alt = look.alt
	if alt then
		local avals, alabels = {}, {}
		local av = alt.start or 0
		while av <= top * alt.mul + 1e-6 do
			table.insert(avals, av)
			table.insert(alabels, tostring(math.floor(av + 0.5)))
			av += alt.step
		end
		local function toMain(x: number): number
			return x / alt.mul
		end
		local asize = fitSize(alt.size, alt.numR, avals, alabels, toMain)
		for i, x in avals do
			local t = math.rad(angleOf(toMain(x)))
			text(alabels[i], alt.numR * math.sin(t), -alt.numR * math.cos(t), asize, alt.c, look.font, 7)
		end
	end
	for _, tx in look.texts or {} do
		text(tx.t, tx.x, tx.y, tx.size, tx.c, tx.font, 7)
	end
	return R
end

local IMPORT_GREY = Color3.fromRGB(163, 162, 165) -- a part whose colour was never set
function CarSkin.apply(model: Model, destroyReplaced: boolean?, lite: boolean?): boolean
	if model:GetAttribute("Skinned") then
		return true
	end
	local rawId = model:GetAttribute("CarId")
	local class = model:GetAttribute("Class")
	local root = model.PrimaryPart
	if type(rawId) ~= "string" or type(class) ~= "string" or not root then
		return false
	end
	-- a trim on another car's model looks exactly like that car
	local id = Cars.modelOf(rawId)
	local liteMode = lite == true
	-- the real model always first, lite = without its cabin (24 Dec: lite cars, i.e. parked ones and the dealer's and
	-- market's pictures, still tried the old hand-made meshes first and ate the EditableMesh memory)
	local imported = importedFor(insideOf(rawId))
	local body = if not imported then bodyFor(id, class, liteMode)
		elseif liteMode then exteriorOf(id, imported, CarBuilder.getDims(class, id).wb)
		else imported.body
	if not body then
		return false
	end
	local meta = if imported then { plate = imported.plate, exhausts = imported.exhausts } else bodyMeta[id .. (if liteMode then "/lite" else "")]
	local spec = Cars.get(id)
	local dims = CarBuilder.getDims(class, id)
	local design = CarMesh.design(id, class, dims :: any)
	local height = (model:GetAttribute("Height") :: number?) or dims.H
	local groundCF = root.CFrame * CFrame.new(0, -height / 2, 0)

	-- paint comes from the built car (traffic gets random colours)
	local paintSrc = model:FindFirstChild("DoorL") or model:FindFirstChild("Tail")
	local paint = if paintSrc and paintSrc:IsA("BasePart") then paintSrc.Color else spec.Color
	local accent = spec.Accent or Color3.fromRGB(18, 18, 20)

	local skin = Instance.new("Model")
	skin.Name = "Skin"
	skin.Parent = model
	local drl = if design.drl then Color3.fromRGB(design.drl[1], design.drl[2], design.drl[3]) else Color3.new(1, 1, 1)
	local generic = if imported then imported.generic else nil
	local doors = if imported and generic and not liteMode then imported.doors else nil
	for name, t in body do
		if generic then
			if doors and t.part:GetAttribute("DoorSide") then
				continue -- (on its hinge below)
			end
			local p = t.part:Clone()
			p.Name = "Skin" .. name
			p.CFrame = groundCF * t.offset
			p.Parent = skin
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
			continue
		end
		local base = name:match("^%a+") or name -- "Paint2" is the second half of a big layer
		local look = LOOKS[base] or LOOKS.Paint
		local color = if base == "Accent" then accent elseif base == "Drl" then drl else paint
		local p = place(t, "Skin" .. name, look, color, groundCF, root, skin)
		if base == "Tail" then
			p:SetAttribute("TailLight", true)
		end
	end

	addPatches(id, skin, root)

	-- (2026-11-08) scissor doors: each door's parts are welded to an invisible part on a Motor6D at the hinge (its X
	-- axis the turning axis); client/CarDoors turns it from the car's DoorOpenL / DoorOpenR attributes
	if doors then
		for side, door in doors do
			local hingeCF = groundCF * door.hinge
			local holder = Instance.new("Part")
			holder.Name = "SkinDoor" .. side
			holder.Size = Vector3.one * 0.2
			holder.Transparency = 1
			holder.CanCollide = false
			holder.CanQuery = false
			holder.CanTouch = false
			holder.Massless = true
			holder.CastShadow = false
			holder.CFrame = hingeCF
			holder.Parent = skin
			local motor = Instance.new("Motor6D")
			motor.Name = "SkinDoor" .. side
			motor.Part0 = root
			motor.Part1 = holder
			-- (28 Dec: measured from the model alone, never from where the parts happen to be: on the car tour two cars drove
			-- round with their left door a hand's width off)
			motor.C0 = CFrame.new(0, -height / 2, 0) * door.hinge
			motor:SetAttribute("Open", door.open)
			motor.Parent = root
			for i, t in door.parts do
				local p = t.part:Clone()
				p.Name = "SkinDoor" .. side .. "_" .. i
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Massless = true
				p.CFrame = hingeCF * t.offset
				p.Parent = skin
				local w = Instance.new("Weld")
				w.C0 = t.offset
				w.Part0 = holder
				w.Part1 = p
				w.Parent = p
			end
		end
		model:SetAttribute("HasDoors", true)
	end

	if generic and imported and imported.tailGlow and not liteMode then
		local LampLook = (require(script.Parent:WaitForChild("LampLife")) :: any).LOOK
		-- a soft red glow on the road and bumper behind the tail lamps (brighter when braking)
		local att = Instance.new("Attachment")
		att.Name = "RearGlow"
		-- (the Z223's long cabin: the glow reached the rear seats through the body and showed red in the pillars;
		-- the Lightweight's engine and red roll cage under the rear glass turned red when braking; the Sovereign Highlands'
		-- boot and rear seats glowed red through its big tailgate glass)
		att.Position = root.CFrame:PointToObjectSpace((groundCF * CFrame.new(imported.tailGlow)).Position) + Vector3.new(0, 0, if id == "bentz_s680" then 4 elseif id == "audy_r8_lw" then 3 elseif id == "bentlee_bentayga" then 4.5 else 1.6) -- (24 Dec: at 0 the light sat on the bumper: a red dot)
		att.Parent = root
		local glow = Instance.new("PointLight")
		glow.Name = "RearGlow"
		glow.Color = Color3.fromRGB(255, 30, 20)
		glow.Brightness = LampLook.RearGlow.tail
		glow.Range = LampLook.RearGlow.range -- (28 Dec: was 9; every number of the lamps: LampLife.LOOK)
		glow.Shadows = false
		glow.Enabled = false -- (Driving switches it on with the lights or the brake)
		glow.Parent = att
	end
	if generic and imported then
		-- the model's own steering wheel: welded still here; Driving turns it on the local player's car
		local steer = imported.steer
		local eyeRoot = if imported.eye then imported.eye - Vector3.new(0, height / 2, 0) else nil
		if steer then
			local mountRoot = root.CFrame:Inverse() * groundCF * steer.mount
			model:SetAttribute("SteerMount", mountRoot)
			-- the steering wheel: the real car's design (STEER_MODEL) when there is one, else the
			-- model's own wheel
			local wheelDesign = CarSkin.STEER_MODEL[id]
			local wheels = ReplicatedStorage:FindFirstChild("SteeringWheels")
			local src = if wheelDesign and wheels then wheels:FindFirstChild(wheelDesign) else nil
			local mesh = if src then (if src:IsA("MeshPart") then src else src:FindFirstChildWhichIsA("MeshPart", true)) else nil
			local function mountPart(p: BasePart, i: number, offset: CFrame)
				p.Name = "SkinSteer" .. i
				p.Anchored = false
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Massless = true
				p.CFrame = groundCF * steer.mount * offset
				p:SetAttribute("SteerOffset", offset)
				p.Parent = skin
				local w = Instance.new("Weld")
				w.Part0 = root
				w.Part1 = p
				w.C0 = mountRoot * offset
				w.Parent = p
			end
			if mesh and not liteMode then
				local p = (mesh :: MeshPart):Clone()
				-- sized to the car's own wheel (the rim fills the mesh's width), facing the driver
				local k = steer.radius * 2 * CarSkin.STEER_FIT / p.Size.X
				p.Size *= k
				mountPart(p, 1, CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, -p.Size.Z * 0.15))
			else
				local clones: { BasePart } = {}
				for i, t in steer.parts do
					local p = t.part:Clone()
					table.insert(clones, p)
					mountPart(p, i, t.offset)
				end
				if not CarFinish.CARS[id] then -- (the new models keep their own wheel)
					restyleSteer(clones)
				end
			end
			-- where Driving's arms grip (10 and 2) and where the shoulders sit
			if eyeRoot then
				local r = steer.radius
				model:SetAttribute("SteerRadius", r)
				-- (owner's rule: hands at 9 and 3, never over the cluster: these cars' arms sit lower)
				local low = true -- (27 Dec: every car; it was only for CarSkin.LOW_ARMS)
				for side, ang in { L = math.rad(if low then 186 else 160), R = math.rad(if low then -6 else 20) } do
					local sx = if side == "L" then -1 else 1
					model:SetAttribute("Grip" .. side, Vector3.new(r * 0.9 * math.cos(ang), r * 0.9 * math.sin(ang), 0.24))
					model:SetAttribute("Shoulder" .. side, eyeRoot + Vector3.new(sx * (if low then 0.72 else 0.62), if low then -1 else -0.7, 0.43))
				end
				model:SetAttribute("ArmsFitted", true)
			end
		end
		-- the model's own needles: welded still here; Driving turns them on the local player's car
		for gi, gauge in imported.gauges or {} do
			local pivotRoot = root.CFrame:Inverse() * groundCF * gauge.pivot
			for i, t in gauge.parts do
				local p = t.part:Clone()
				p.Name = "SkinGauge" .. gi .. "_" .. i
				p.CFrame = groundCF * gauge.pivot * t.offset
				p:SetAttribute("GaugeKind", gauge.kind)
				p:SetAttribute("GaugePivot", pivotRoot)
				if gauge.scale then
					p:SetAttribute("GaugeScale", gauge.scale)
					p:SetAttribute("GaugeRest", gauge.rest or 0)
					p:SetAttribute("GaugeUnit", gauge.unit or "")
				end
				p:SetAttribute("GaugeOffset", t.offset)
				p.Parent = skin
				local w = Instance.new("Weld")
				w.Part0 = root
				w.Part1 = p
				w.C0 = pivotRoot * t.offset
				w.Parent = p
			end
		end
		-- live instrument cluster on the car's own gauge spot, when it has no working gauges of its own
		-- (cars with their own design here, like the Ferrari, always get it)
		local ownDesign = CarSkin.CLUSTER_STYLE[id] ~= nil and not imported.ownNeedles
		-- a car with another model's cabin uses that cabin's dials and cluster spot
		local swap = CarSkin.INTERIOR_DONOR[id]
		local cabinId = if swap then swap.from else id
		-- (a car with its own drawn cluster over its cabin's hood skips that cabin's dial needles)
		local dials = if ownDesign and CarSkin.CLUSTER_RECT[id] then nil else CarSkin.DIAL_NEEDLES[cabinId]
		local rect = CarSkin.CLUSTER_RECT[id] or CarSkin.CLUSTER_RECT[cabinId]
		if (rect or (imported.cluster and imported.clusterSize)) and not liteMode and not dials and (ownDesign or not imported.ownGauges) and not CarSkin.KEEP_OWN_CLUSTER[id] then
			local cluster = Instance.new("Part")
			cluster.Name = "DashCluster"
			local cs = imported.clusterSize or Vector2.new(1, 0.4)
			cluster.Size = Vector3.new(cs.X, cs.Y, 0.02)
			cluster.Transparency = 1
			cluster.CanCollide = false
			cluster.CanQuery = false
			cluster.CanTouch = false
			cluster.Massless = true
			cluster.CastShadow = false
			-- per-car nudges set in Studio on the model: ClusterUp / ClusterForward (studs), ClusterSize (x)
			local src = (ReplicatedStorage:FindFirstChild("CarModels", true) :: Instance):FindFirstChild(id, true)
			local up = if src then (src:GetAttribute("ClusterUp") :: number?) or 0 else 0
			local fwd = if src then (src:GetAttribute("ClusterForward") :: number?) or 0 else 0
			local k = if src then (src:GetAttribute("ClusterSize") :: number?) or 1 else 1
			cluster.Size = Vector3.new(cluster.Size.X * k, cluster.Size.Y * k, cluster.Size.Z)
			if rect and imported.steer then
				-- right over the car's own cluster screen, just in front of it
				local m = CarBuilder.STUDS_PER_METRE
				local face = rect.face.Unit
				local upV = (Vector3.yAxis - face * face.Y).Unit
				local pos = imported.steer.mount.Position + rect.at * m + face * ((if CarSkin.FRAMED[id] then 0.004 else FLOAT) + LivePush(id, "DashCluster")) * m
				cluster.Size = Vector3.new(rect.w * m * k, rect.h * m * k, 0.02)
				cluster.CFrame = groundCF * CFrame.lookAt(pos, pos - face, upV) * CFrame.new(0, up, -fwd) -- back face looks at the driver
				cluster:SetAttribute("Placed", true) -- Driving leaves it where it is
			else
				local sh = CarSkin.CLUSTER_SHIFT[id]
				if sh then
					cluster.Size = Vector3.new(cluster.Size.X * sh[4], cluster.Size.Y * sh[4], cluster.Size.Z)
				end
				cluster.CFrame = groundCF * (imported.cluster :: CFrame) * CFrame.new(if sh then sh[1] else 0, up + (if sh then sh[2] else 0), -fwd - (if sh then sh[3] else 0))
			end
			cluster.Parent = skin
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = cluster
			w.Parent = cluster
			cluster:SetAttribute("Style", CarSkin.CLUSTER_STYLE[id] or (if id:sub(1, 8) == "lambrini" then "Lambo" else "Modern"))
			if ownDesign then
				model:SetAttribute("OwnCluster", true) -- the model's own gauge screens stay off
			end
		end
		local mfd = CarSkin.MFD_RECT[id]
		if mfd and imported.steer and not liteMode then
			local m = CarBuilder.STUDS_PER_METRE
			local face = mfd.face.Unit
			local pos = imported.steer.mount.Position + mfd.at * m + face * (FLOAT + LivePush(id, "DashMfd")) * m
			local p = Instance.new("Part")
			p.Name = "DashMfd"
			p.Size = Vector3.new(mfd.w * m, mfd.h * m, 0.02)
			p.Transparency = 1
			p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
			p.CFrame = groundCF * CFrame.lookAt(pos, pos - face, (Vector3.yAxis - face * face.Y).Unit)
			p.Parent = skin
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = root, p
			w.Parent = p
		end
		-- our own dial over each of the car's dials (owner: "create your own cluster and replace that
		-- old cluster"): a solid face with the car's scale, numbers and a red needle, so the old needle
		-- and any washed-out print are covered (Driving turns the needles)
		if dials and imported.steer and not liteMode then
			local m = CarBuilder.STUDS_PER_METRE
			for i, dl in dials do
				local face = dl.face.Unit
				local up = (Vector3.yAxis - face * face.Y).Unit
				local digits = dl.kind == "digits" or dl.kind == "gear"
				local pos = imported.steer.mount.Position + dl.at * m + face * ((if digits then FLOAT + 0.002 else FLOAT) + LivePush(id, "DialPanel" .. i)) * m
				local size = if digits then dl.length * m * (dl.grow or 1) else dl.length * 2.3 * m
				local p = Instance.new("Part")
				p.Name = "DialPanel" .. i
				p.Size = if digits then Vector3.new(size, size * (dl.aspect or 0.45), 0.01) else Vector3.new(size, size, 0.01)
				p.Transparency = 1
				p.CanCollide = false
				p.CanQuery = false
				p.CanTouch = false
				p.Massless = true
				p.CastShadow = false
				p.CFrame = groundCF * CFrame.lookAt(pos, pos - face, up) -- back face looks at the driver
				p.Parent = skin
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = p
				w.Parent = p
				local sg = Instance.new("SurfaceGui")
				sg.Face = Enum.NormalId.Back
				sg.LightInfluence = if digits and dl.bg then 0 else 1 -- (a lit screen read-out glows)
				sg.Brightness = if digits and dl.bg then 1.3 else 1
				sg.MaxDistance = 40
				sg.Parent = p
				if digits and dl.withGear then
					-- one bright plate: the gear on the left, the speed big on the right
					sg.CanvasSize = Vector2.new(240, 100)
					local plate = Instance.new("Frame")
					plate.BackgroundColor3 = dl.bg or Color3.fromRGB(10, 10, 12)
					plate.BorderSizePixel = 0
					plate.Size = UDim2.fromScale(1, 1)
					plate.Parent = sg
					local corner = Instance.new("UICorner")
					corner.CornerRadius = UDim.new(0.18, 0)
					corner.Parent = plate
					for _, row in { { "Gear", UDim2.fromScale(0.04, 0.12), UDim2.fromScale(0.24, 0.76), "N", Enum.TextXAlignment.Center }, { "Speed", UDim2.fromScale(0.3, 0.06), UDim2.fromScale(0.66, 0.88), "0", Enum.TextXAlignment.Right } } do
						local label = Instance.new("TextLabel")
						label.Name = row[1]
						label.BackgroundTransparency = 1
						label.Position = row[2]
						label.Size = row[3]
						label.Font = Enum.Font.GothamBlack
						label.TextScaled = true
						label.TextColor3 = if row[1] == "Gear" then Color3.fromRGB(150, 200, 255) else (dl.fg or Color3.new(1, 1, 1))
						label.TextXAlignment = row[5]
						label.Text = row[4]
						if row[1] == "Speed" then
							label:SetAttribute("GaugeUnit", dl.unit)
						end
						label.Parent = plate
					end
					p.Size = Vector3.new(size, size * 100 / 240, 0.01)
					continue
				end
				if digits then
					-- the speed in the dial's own unit, like the car's display (Driving fills it in), on
					-- a dark plate over the fixed number
					sg.CanvasSize = Vector2.new(200, 200 * (dl.aspect or 0.45))
					local label = Instance.new("TextLabel")
					label.Name = if dl.kind == "gear" then "Gear" else "Speed"
					label.BackgroundColor3 = dl.bg or Color3.fromRGB(10, 10, 12)
					label.BackgroundTransparency = if dl.clear then 1 else 0
					label.BorderSizePixel = 0
					label.Size = UDim2.fromScale(1, 1)
					label.Font = if dl.font then (Enum.Font :: any)[dl.font] else Enum.Font.GothamBold
					label.TextScaled = true
					label.TextColor3 = dl.fg or Color3.fromRGB(235, 240, 255)
					label.TextXAlignment = if dl.kind == "gear" then Enum.TextXAlignment.Center else Enum.TextXAlignment.Right
					label.Text = if dl.kind == "gear" then "N" else "0"
					label:SetAttribute("GaugeUnit", dl.unit)
					label.Parent = sg
					continue
				end
				-- our dial, drawn like the real one; the panel grows to the dial's size (100 px = one
				-- needle length)
				local faceless = CarSkin.FACELESS_DIALS[cabinId]
				local look = if faceless then faceless[i] or faceless[1] else (DialLooks[cabinId] and DialLooks[cabinId][i] or nil)
				if type(look) ~= "table" then
					look = DEFAULT_LOOK
				end
				local R = drawDialFace(sg, dl, look :: any)
				local side = 2 * R / 100 * dl.length * m
				p.Size = Vector3.new(side, side, 0.01)
				-- the needle turns about its own middle, which sits on the hub: it runs 100 px up to
				-- the tip, and of the lower half only a 22 px tail shows
				local needle = Instance.new("Frame")
				needle.Name = "DialNeedle"
				needle.BorderSizePixel = 0
				needle.BackgroundColor3 = look.needle
				needle.AnchorPoint = Vector2.new(0.5, 0.5)
				needle.Position = UDim2.fromScale(0.5, 0.5)
				needle.Size = UDim2.fromOffset(look.needleW or 6, 200)
				needle.Rotation = -125
				needle.ZIndex = 8
				needle:SetAttribute("GaugeKind", dl.kind)
				needle:SetAttribute("GaugeUnit", dl.unit)
				needle:SetAttribute("GaugeScale", dl.scale)
				needle.Parent = sg
				local fade = Instance.new("UIGradient")
				fade.Rotation = 90 -- top to bottom
				fade.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.61, 0),
					NumberSequenceKeypoint.new(0.615, 1),
					NumberSequenceKeypoint.new(1, 1),
				})
				fade.Parent = needle
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0.5, 0)
				corner.Parent = needle
				local hubR = look.hubR or 14
				for k, c in { look.hubRing or false, if look.faceless then false else (look.hub or Color3.fromRGB(24, 24, 26)) } do
					if c then
						local cap = Instance.new("Frame")
						cap.BorderSizePixel = 0
						cap.BackgroundColor3 = c
						cap.AnchorPoint = Vector2.new(0.5, 0.5)
						cap.Position = UDim2.fromScale(0.5, 0.5)
						local r = if k == 1 then hubR + 3 else hubR
						cap.Size = UDim2.fromOffset(2 * r, 2 * r)
						cap.ZIndex = 8 + k
						cap.Parent = sg
						local round = Instance.new("UICorner")
						round.CornerRadius = UDim.new(0.5, 0)
						round.Parent = cap
					end
				end
			end
		end
		-- the camera sits at the model's own driver's seat
		if imported.eye then
			model:SetAttribute("Eye", imported.eye - Vector3.new(0, height / 2, 0))
		end
		-- the model has its own cabin: ours (dash, seats, wheel, driver, arms) is hidden below
		model:SetAttribute("OwnInterior", true)
	end

	-- licence plate text (the plate itself is part of the mesh)
	-- (27 Dec, owner: "it look like its just a flat paper with license plate numbers") the real pressed plate, Plates.mount;
	-- cf = where the bodywork is, looking out of the car: the plate's tray sits on it
	local function plateAt(cf: CFrame, size: Vector2)
		-- (2026-11-19) a car with no Plate (showcases) gets a random one, the same one front and back (24 Dec: it rolled one
		-- for each side)
		local plateText = model:GetAttribute("Plate") or model:GetAttribute("ShowPlate")
		if type(plateText) ~= "string" then
			plateText = Plates.roll(Random.new())
			model:SetAttribute("ShowPlate", plateText)
		end
		local kind = model:GetAttribute("PlateKind")
		Plates.mount({
			root = root,
			parent = skin,
			cf = cf * CFrame.new(0, 0, -Plates.DEEP),
			size = size,
			text = plateText,
			kind = if type(kind) == "string" then kind else nil,
			car = string.upper((Cars.get(id) or { Name = "" }).Name), -- (today's plates carry the car's name)
		})
	end
	if meta and meta.plate and not liteMode then
		plateAt(groundCF * (meta.plate :: CFrame), Vector2.new(0.88, 0.4))
	elseif imported and not liteMode then
		-- (2026-11-19) imported models carry no plate mark (their plates were painted out): a real-size
		-- Myanmar plate (358 x 162 mm) front and back where a ray at bumper height first meets the body
		local parts = {}
		for _, d in skin:GetDescendants() do
			if d:IsA("BasePart") and not d.CanQuery and d.Transparency < 0.5 then
				d.CanQuery = true
				table.insert(parts, d)
			end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { skin }
		local up = root.CFrame.UpVector
		-- (owner, 2026-11-21: "make the license plates in the proper place? Some cars already have an license plate
		-- thing") a model with its own plate holder gets our plate on it (PlateSpots: measured from the model), sized to
		-- cover it; placed from the skin's own box in root space, like the exhaust tips
		local spots = PlateSpots.of(id)
		local badges, spec = BadgeSpots.of(id), Cars.get(id)
		local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		if spots or badges then
			for _, d in skin:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "PlateText" then
					local cf = root.CFrame:ToObjectSpace(d.CFrame)
					local h = d.Size / 2
					for sx = -1, 1, 2 do
						for sy = -1, 1, 2 do
							for sz = -1, 1, 2 do
								local c = cf * Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)
								lo = lo:Min(c)
								hi = hi:Max(c)
							end
						end
					end
				end
			end
		end
		local long = hi.Z - lo.Z
		require(script.Parent:WaitForChild("CarWords")).add(skin, root, id, lo, hi, height) -- (1 Jan 2027: model words, key signs, seat emblems: shared/CarWordSpots)
		for _, side in { -1, 1 } do
			local spot = badges and spec and (badges :: any)[if side < 0 then "front" else "rear"]
			local p = if spot and long > 4 and long < 80 then badgePart((spec :: any).Name, spot[4] * long) else nil
			if p then
				local t = math.rad(spot[3])
				local n = Vector3.new(0, math.sin(t), side * math.cos(t))
				local z = if side > 0 then hi.Z - spot[2] * long else lo.Z + spot[2] * long
				local at = root.CFrame * Vector3.new((lo.X + hi.X) / 2, -height / 2 + spot[1] * long, z)
				local out = root.CFrame:VectorToWorldSpace(n)
				p.CFrame = CFrame.lookAt(at, at + out, up) * CFrame.new(0, 0, 0.005)
				p.Parent = skin
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = p
				w.Parent = p
				if BadgeSpots.BACK[id] then
					local disc = Instance.new("Part")
					disc.Name = "MakeBadgeBack"
					disc.Shape = Enum.PartType.Cylinder
					disc.Size = Vector3.new(0.012, p.Size.X * 0.94, p.Size.X * 0.94)
					disc.Color = Color3.fromRGB(14, 14, 15)
					disc.Material = Enum.Material.SmoothPlastic
					disc.CastShadow, disc.CanCollide, disc.CanQuery, disc.CanTouch, disc.Massless = false, false, false, false, true
					disc.CFrame = p.CFrame * CFrame.new(0, 0, 0.018) * CFrame.Angles(0, math.pi / 2, 0)
					disc.Parent = skin
					local dw = Instance.new("WeldConstraint")
					dw.Part0, dw.Part1, dw.Parent = root, disc, disc
				end
			end
		end
		for _, side in { { -1, { 1.5, 1.8, 1.25, 2.1 }, "front" }, { 1, { 2.3, 2.0, 2.7, 1.7 }, "rear" } } do
			local spot = spots and (spots :: any)[side[3]]
			local len = hi.Z - lo.Z
			if spot and len > 4 and len < 80 then
				local t = math.rad(spot[3])
				local n = Vector3.new(0, math.sin(t), side[1] * math.cos(t))
				local z = if side[1] > 0 then hi.Z - spot[2] * len else lo.Z + spot[2] * len
				-- (up from the ground line, not the skin's lowest point: the wheels are not on yet at this moment)
				local at = Vector3.new((lo.X + hi.X) / 2, -height / 2 + spot[1] * len, z) + n * 0.01
				local w, h = spot[4] * len, spot[5] * len
				local wp, wn = root.CFrame * at, root.CFrame:VectorToWorldSpace(n)
				if w / h < 1.7 or w / h > 2.8 then
					-- (a long holder: a plain black plate over all of it (some models print their own number there),
					-- then our plate's own shape in its middle)
					local back = Instance.new("Part")
					back.Name = "PlateBack"
					back.Size = Vector3.new(w * 1.03, h * 1.03, 0.06)
					back.Color = Color3.fromRGB(12, 12, 13)
					back.Material = Enum.Material.SmoothPlastic
					back.CanCollide = false
					back.CanQuery = false
					back.CanTouch = false
					back.Massless = true
					back.CastShadow = false
					back.CFrame = CFrame.lookAt(wp - wn * 0.032, wp + wn, up)
					back.Parent = skin
					local bw = Instance.new("WeldConstraint")
					bw.Part0 = root
					bw.Part1 = back
					bw.Parent = back
					h = math.min(h, w / 2.2)
					w = h * 2.2
				else
					w *= 1.03 -- (covers the model's blank plate)
					h *= 1.03
				end
				plateAt(CFrame.lookAt(wp, wp + wn, up), Vector2.new(w, h))
				continue
			end
			local out = root.CFrame:VectorToWorldSpace(Vector3.new(0, 0, side[1])) -- -Z is the front
			for _, y in side[2] do
				local from = (groundCF * CFrame.new(0, y, side[1] * 20)).Position
				local hit = workspace:Raycast(from, -out * 20, params)
				if hit and hit.Normal:Dot(out) > 0.6 then
					local n = (hit.Normal - up * hit.Normal:Dot(up) * 0.3).Unit -- (follows a sloped bumper, a bit less)
					local pos = hit.Position + n * 0.01
					plateAt(CFrame.lookAt(pos, pos + n, up), Plates.SIZE)
					break
				end
			end
		end
		for _, d in parts do
			d.CanQuery = false
		end
	end

	-- exhaust tips in root space (Driving puts the backfire flames there)
	if meta and meta.exhausts then
		for i, p in meta.exhausts :: { Vector3 } do
			model:SetAttribute("Exhaust" .. i, p - Vector3.new(0, height / 2, 0))
		end
	end

	-- wheels
	local rim = Color3.fromRGB(design.rim[1], design.rim[2], design.rim[3])
	local caliper = Color3.fromRGB(design.caliper[1], design.caliper[2], design.caliper[3])
	for _, j in root:GetChildren() do
		if not (j:IsA("Motor6D") and j.Name:sub(1, 6) == "Wheel_") then
			continue
		end
		local tire = j.Part1
		if not tire then
			continue
		end
		local R = (j:GetAttribute("Radius") :: number?) or dims.wheelR
		local front = j:GetAttribute("Front") == true
		if generic then
			-- the model's own wheel for this corner, spinning with ours (kept at its own track width)
			local gw = generic[(if front then "F" else "R") .. (if j.C0.Position.X < 0 then "L" else "R")]
			if gw then
				local base = tire.CFrame * CFrame.new(gw.x - j.C0.Position.X, 0, 0)
				for i, t in gw.parts do
					local p = t.part:Clone()
					p.Name = "SkinWheel" .. i
					p.CFrame = base * t.offset
					-- (2026-11-08, wheel kit v2) the blurred spinning face starts hidden: Driving fades it in at speed
					if p:GetAttribute("WheelRole") == "Blur" then
						p.Transparency = 1
					end
					p.Parent = skin
					local w = Instance.new("WeldConstraint")
					w.Part0 = tire
					w.Part1 = p
					w.Parent = p
				end
				local fixed = gw.fixed
				if fixed then
					-- calipers ride on a knuckle: it steers with the wheel (Driving turns the front
					-- ones) but doesn't spin
					local knuckle = Instance.new("Part")
					knuckle.Name = "Knuckle" .. j.Name:sub(6)
					knuckle.Size = Vector3.one * 0.2
					knuckle.Transparency = 1
					knuckle.CanCollide = false
					knuckle.CanQuery = false
					knuckle.CanTouch = false
					knuckle.Massless = true
					knuckle.CFrame = root.CFrame * j.C0
					knuckle.Parent = skin
					local km = Instance.new("Motor6D")
					km.Name = "Knuckle" .. j.Name:sub(6)
					km.Part0 = root
					km.Part1 = knuckle
					km.C0 = j.C0
					km.Parent = root
					-- (2026-11-10) from the wheel's rest pose: the tyre's own CFrame carries the joint's spin, steering and
					-- spring travel when the skin goes on while the car moves (another player's car), and the caliper
					-- kept that offset on its knuckle for good
					local restBase = root.CFrame * j.C0 * j.C1:Inverse() * CFrame.new(gw.x - j.C0.Position.X, 0, 0)
					for i, t in fixed do
						local p = t.part:Clone()
						p.Name = "SkinCaliper" .. i
						p.CFrame = restBase * t.offset
						p.Parent = skin
						local w = Instance.new("WeldConstraint")
						w.Part0 = knuckle
						w.Part1 = p
						w.Parent = p
					end
				end
			end
			continue
		end
		-- imported wheels were exported at the front radius: scale to this one
		local wheel = if imported and next(imported.wheel) then imported.wheel else wheelFor(design.wheel, R, dims.wheelW, design.rimFrac, liteMode)
		local wheelScale = if imported and wheel == imported.wheel then R / dims.wheelR else 1
		if not wheel then
			break
		end
		local rest = root.CFrame * j.C0
		local left = j.C0.Position.X < 0
		local turn = if left then CFrame.Angles(0, math.pi, 0) else CFrame.new()
		local spinCF = tire.CFrame * turn
		-- knuckle: follows steering only, carries the caliper
		local knuckle = Instance.new("Part")
		knuckle.Name = "Knuckle" .. j.Name:sub(6)
		knuckle.Size = Vector3.one * 0.2
		knuckle.Transparency = 1
		knuckle.CanCollide = false
		knuckle.CanQuery = false
		knuckle.CanTouch = false
		knuckle.Massless = true
		knuckle.CFrame = rest
		knuckle.Parent = skin
		local km = Instance.new("Motor6D")
		km.Name = "Knuckle" .. j.Name:sub(6)
		km.Part0 = root
		km.Part1 = knuckle
		km.C0 = j.C0
		km.Parent = root
		for name, t in wheel do
			local base = name:match("^%a+") or name
			local look = LOOKS[base] or LOOKS.Rim
			if base == "Caliper" then
				-- sit the caliper towards the middle of the car
				local towards = (if front then 1 else -1) * (if left then -1 else 1)
				local cf = rest * turn * (if towards < 0 then CFrame.Angles(math.rad(-86), 0, 0) else CFrame.new())
				place(t, "SkinCaliper", look, caliper, cf, knuckle, skin, wheelScale)
			else
				place(t, "Skin" .. name, look, if base == "Rim" then rim else look.color or rim, spinCF, tire, skin, wheelScale)
			end
		end
	end

	-- hide the part bodywork (and, under an imported model, our whole cabin)
	local ownInterior = generic ~= nil
	local function hide(d: Instance)
		if not d:IsA("BasePart") or d == root or d:IsDescendantOf(skin) or d.Name == "Underglow" or d.Name == "OwnDial" or d.Name == "HopKey" or string.sub(d.Name, 1, 4) == "Hop_" then -- (OwnDial: the small dials and lamps of client/OwnDials; HopKey: the bounce button)
			return
		end
		if not (d:GetAttribute("Ext") or ownInterior) then
			return
		end
		if ownInterior then
			-- screens drawn on our hidden dash (old cluster, infotainment) go too, and the hidden
			-- body's red tail glow: it shone into the model's cabin (pink mirrors, a red screen)
			for _, g in d:GetChildren() do
				if g:IsA("SurfaceGui") then
					g.Enabled = false
				elseif g:IsA("PointLight") and g.Name == "TailGlow" then
					g.Enabled = false
				end
			end
		end
		local isWheel = d.Name:sub(1, 5) == "Wheel" and d.Parent == model
		if destroyReplaced and d:GetAttribute("Ext") and not isWheel and not d:FindFirstChildWhichIsA("Light") then
			d:Destroy()
		elseif destroyReplaced or ownInterior then
			-- a local change: the server never touches these parts again, so it sticks
			d.Transparency = 1
		else
			d.LocalTransparencyModifier = 1
		end
	end
	for _, d in model:GetDescendants() do
		hide(d)
	end
	-- parts that replicate after the skin went on
	model.DescendantAdded:Connect(function(d)
		task.defer(function()
			if d:IsA("SurfaceGui") and d.Parent and d.Parent:IsA("BasePart") and not d:IsDescendantOf(skin) then
				hide(d.Parent)
			else
				hide(d)
			end
		end)
	end)
	-- (27 Dec) a car nobody drives has its tail lamps off, like a parked car: the model's own red lens shows, not the flat glowing
	-- copy over it, and no red light turns a white car pink. Driving's tailsLook switches them on. A car with its own red lens
	-- (OwnLens) lights that lens, so its pattern shows through and no two see-through skins lie on each other; the copy (Solid)
	-- then only carries the soft bloom
	local lenses, shells = {}, {}
	for _, d in skin:GetDescendants() do
		if not d:IsA("BasePart") then
			continue
		end
		if d:GetAttribute("TailOff") then
			CarFinish.shellOff(d)
			local pic = d:FindFirstChild("LampOn") :: SurfaceGui?
			if pic then
				pic.Enabled = false
			elseif d:GetAttribute("Solid") then
				table.insert(shells, d)
			end
		elseif (d:GetAttribute("SrcName") or ""):find("Lens_Red", 1, true) and d.Transparency < 0.9 then
			local c = root.CFrame:ToObjectSpace(d.CFrame)
			local half = d.Size / 2
			local z = math.abs(c.RightVector.Z) * half.X + math.abs(c.UpVector.Z) * half.Y + math.abs(c.LookVector.Z) * half.Z
			if c.Z - z > 0 then -- (all of it behind the car's middle: no side lamp at the front lights up)
				table.insert(lenses, d)
			end
		end
	end
	if #shells > 0 and #lenses > 0 and not liteMode and not NO_OWN_LENS[id] then
		for _, d in lenses do
			d:SetAttribute("OwnLens", d.Transparency)
			d:SetAttribute("LensColour", d.Color)
			d:SetAttribute("LensMaterial", d.Material.Name)
		end
		for _, d in shells do
			d:SetAttribute("Bloom", true)
		end
	end
	-- cabin fixes (see CABIN_RECOLOUR, HIDE_PARTS, FIREWALL)
	if not liteMode then
		local swapTo = CarSkin.INTERIOR_DONOR[id]
		local cabinOf = if swapTo then swapTo.from else id
		local recolour = CarSkin.CABIN_RECOLOUR[cabinOf]
		local hideNames = CarSkin.HIDE_PARTS[cabinOf]
		if recolour or hideNames then
			local src = (ReplicatedStorage:FindFirstChild("CarModels", true) :: Instance):FindFirstChild(cabinOf, true)
			-- the source parts' textures that are to be hidden, so their clones can be found
			local hideTex: { [string]: boolean } = {}
			if src and hideNames then
				for _, d in src:GetDescendants() do
					if d:IsA("MeshPart") and hideNames[d.Name] then
						hideTex[d.MeshId] = true
					end
				end
			end
			for _, d in skin:GetDescendants() do
				if d:IsA("MeshPart") then
					local look = recolour and recolour[d.TextureID:match("%d+") or ""]
					if look and d.Name:sub(1, 9) == "SkinWheel" then
						look = { color = Color3.fromRGB(24, 24, 26), material = Enum.Material.SmoothPlastic }
					end
					if look then
						d.TextureID = ""
						d.Color = look.color
						d.Material = look.material
						d.MaterialVariant = look.variant or ""
					end
					if hideTex[d.MeshId] then
						d.Transparency = 1
					end
				end
			end
		end
		local fw = CarSkin.FIREWALL[id]
		local eyeAt = model:GetAttribute("Eye")
		local carWidth = model:GetAttribute("Width")
		if fw and typeof(eyeAt) == "Vector3" and type(carWidth) == "number" then
			local p = Instance.new("Part")
			p.Name = "Firewall"
			p.Color = Color3.fromRGB(14, 14, 16)
			p.Material = Enum.Material.SmoothPlastic
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			p.Size = Vector3.new(carWidth - 0.9, fw.bottom - fw.top, fw.front - fw.back)
			p.CFrame = root.CFrame * CFrame.new(0, eyeAt.Y - (fw.top + fw.bottom) / 2, eyeAt.Z - (fw.back + fw.front) / 2)
			p.Parent = skin
			local w = Instance.new("WeldConstraint")
			w.Part0 = root
			w.Part1 = p
			w.Parent = p
		end
	end
	-- traffic and parked cars (lite): only their few biggest pieces cast shadows, which is all
	-- a car's shadow needs (55 traffic cars cast thousands; owner 2026-10-24: optimise)
	if liteMode then
		local parts = {}
		for _, d in skin:GetDescendants() do
			if d:IsA("BasePart") then
				d.CastShadow = false
				if d.Transparency < 0.5 then
					table.insert(parts, d)
				end
			end
		end
		table.sort(parts, function(a, b)
			return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z
		end)
		for i = 1, math.min(4, #parts) do
			parts[i].CastShadow = true
		end
	end
	-- the paint a car comes in. Five models came in without it (plain import grey), and a trim has its own colour
	if generic then
		local own = Cars.get(rawId)
		local trim = rawId ~= id and own.Color ~= spec.Color
		for _, d in skin:GetDescendants() do
			local src = d:GetAttribute("SrcName")
			if d:IsA("MeshPart") and type(src) == "string" and src:sub(1, 10) == "Body_Paint" and d.TextureID == "" and (trim or d.Color == IMPORT_GREY) then
				d.Color = own.Color
			end
		end
	end
	if not liteMode then
		CarFinish.apply(id, skin) -- real surfaces on the new imports
	end
	model:SetAttribute("Skinned", true)
	return true
end

return CarSkin
