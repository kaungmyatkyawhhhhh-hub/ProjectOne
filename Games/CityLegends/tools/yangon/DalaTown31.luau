--[[ DalaTown31 (Studio, Edit; 31 Dec 2026). The Dala side as it is: toll at its real place and open, crossing with Dala-Twante Road, petrol station
	"MAX" (plain text) behind it, blue shed, old house, flats. Owner: "where is the gas station in the other side of dala bridge like from the studies?"
	Order: DalaFloor31 F.go(), DalaNight31 N.go(), then this. Undo the other way round.
	T = loadstring(this text)()
	T.check()	reads only
	T.go(id)	id = Open Cloud model id of build/swarm31/dala/out/dala_town31.glb. Checks everything before it changes anything
	T.undo()	the old closed toll, its boxes, trees and boards come back
	Pumps and islands are copies of the three petrol stations' own (Landmarks.GasStations29), lamps are copies of the bridge's.
	Fuel works only with the line in fuel_config.txt in Config.Fuel.Stations; traffic comes this far with lanes_town.json (lanes_apply.py town) ]]
local T = {}
local CS, SS = game:GetService("CollectionService"), game:GetService("ServerStorage")
local rgb, V, Mat = Color3.fromRGB, Vector3.new, Enum.Material
local NAME, STORE, FLOOR = "DalaTown31", "DalaTownOld31", "CollideFix_DalaTown31"
local LAMP = rgb(255, 252, 244)
-- the corner colours in the file do the painting; m = the game's material
local LOOK = {
	ccroad = { sa = 106544653208747, m = Mat.Concrete, c = rgb(196, 190, 180) }, conc = { m = Mat.Concrete }, slab = { m = Mat.Concrete, v = "YgnLaneConcrete" },
	panel = { m = Mat.SmoothPlastic, r = 0.04 }, steel = { m = Mat.Metal }, tin = { m = Mat.Metal }, glass = { m = Mat.Glass, c = rgb(40, 56, 66), night = rgb(112, 98, 74) },
	lamp = { m = Mat.SmoothPlastic, c = rgb(240, 240, 236), night = LAMP }, warm = { m = Mat.SmoothPlastic, c = rgb(236, 222, 180), night = rgb(255, 226, 168) },
	red = { m = Mat.SmoothPlastic, c = rgb(186, 30, 38), night = rgb(104, 16, 20), r = 0.04 }, soft = { m = Mat.SmoothPlastic, c = rgb(232, 232, 228), night = rgb(176, 177, 172) }, dglass = { m = Mat.Glass, c = rgb(34, 44, 52) },
	go = { m = Mat.Neon, c = rgb(40, 230, 130) }, stop = { m = Mat.Neon, c = rgb(236, 44, 38) }, amber = { m = Mat.Neon, c = rgb(255, 170, 40) },
	white = { m = Mat.SmoothPlastic, v = "CL_RoadPaintWorn" }, yellow = { m = Mat.SmoothPlastic, v = "CL_RoadPaintWorn" }, wire = { m = Mat.SmoothPlastic, both = true },
}
-- name, look, triangles, middle x100, size x100
local PIECES = [[
town_road ccroad 71 3077750 1460 5031988 47659 0 128539
town_slab slab 2 3088091 1459 5071320 14384 0 9905
town_kerb conc 584 3077750 1472 5079365 46490 85 32261
town_white white 242 3076800 1466 5030844 43568 0 124523
town_yellow yellow 410 3077750 1466 5024900 44924 0 114373
town_rail steel 6090 3080908 1625 5017149 20158 330 98905
town_median conc 390 3081275 1480 5017326 13181 75 98577
toll_panel panel 3746 3079465 2935 5040507 9852 2790 7473
toll_solid conc 950 3079465 1655 5040507 7426 410 7232
toll_glass glass 40 3079465 2050 5040507 6386 380 1917
toll_lamp lamp 360 3079465 3166 5040507 8051 0 6109
toll_name warm 4 3079465 4020 5040507 6274 500 6760
toll_go go 15 3080204 3032 5040639 5011 205 6947
toll_stop stop 28 3079465 3035 5040113 8615 190 6428
toll_amber amber 20 3079465 1995 5040507 6488 130 3884
town_gantry steel 616 3086029 2710 5003583 6931 2500 1201
max_panel panel 852 3087361 2910 5070145 14497 2900 9330
max_solid conc 424 3087773 2605 5070394 13760 2310 6860
max_glass glass 40 3089034 2465 5069779 10426 1990 4409
max_lamp lamp 216 3086912 3382 5070400 7927 582 4503
max_roof tin 1044 3087527 3106 5068962 14902 3252 6922
max_strip lamp 8 3085200 3288 5070400 5850 55 5850
max_band red 12 3084626 2770 5070558 7107 1900 6275
max_field soft 48 3085191 3560 5070391 5907 660 5733
side_tin tin 1114 3079528 4468 5073297 42394 4245 29794
side_solid conc 1238 3079737 4580 5075270 42110 6260 33739
side_glass glass 60 3079699 3995 5074043 41808 5010 28486
side_dark dglass 90 3080092 3995 5073593 41022 5010 29386
side_pole steel 1300 3076000 3010 5075963 40124 3100 16500
side_wire wire 180 3076000 4088 5075963 40000 907 16420
]]
-- kind, middle x100, forward x1e5 (x, z), size x100
local BOXES = [[
W 3087278 1660 4969465 4527 99897 90 600 2847;W 3087407 1660 4972308 4527 99897 90 600 2847;W 3087536 1660 4975152 4527 99897 90 600 2847;W 3087653 1660 4977996 3715 99931 90 600 2847;W 3087726 1660 4980842 1387 99990 90 600 2847;W 3087731 1660 4983688 -1028 99995 90 600 2847
W 3087668 1660 4986534 -3404 99942 90 600 2847;W 3087536 1660 4989378 -5827 99830 90 600 2847;W 3087337 1660 4992217 -8188 99664 90 600 2847;W 3087078 1660 4995052 -9990 99500 90 600 2847;W 3086772 1660 4997882 -11489 99338 90 600 2847;W 3086424 1660 5000707 -12993 99152 90 600 2847
W 3086032 1660 5003527 -14499 98943 90 600 2847;W 3085598 1660 5006340 -16005 98711 90 600 2847;W 3085122 1660 5009146 -17490 98459 90 600 2847;W 3084613 1660 5011947 -18209 98328 90 600 2847;W 3084096 1660 5014747 -18171 98335 90 600 2847;W 3083580 1660 5017546 -18059 98356 90 600 2847
W 3083068 1660 5020346 -17941 98377 90 600 2847;W 3082558 1660 5023147 -17826 98398 90 600 2847;W 3082053 1660 5025949 -17708 98420 90 600 2847;W 3081550 1660 5028751 -17593 98440 90 600 2847;W 3081051 1660 5031553 -17475 98461 90 600 2847;W 3080555 1660 5034356 -17392 98476 90 600 2847
W 3080183 1660 5036459 -17421 98471 90 600 1423;W 3078614 1660 5045276 -17611 98437 90 600 2887;W 3078105 1660 5048118 -17673 98426 90 600 2887;W 3077594 1660 5050960 -17734 98415 90 600 2887;W 3077081 1660 5053802 -17791 98405 90 600 2887;W 3076567 1660 5056643 -17802 98403 90 600 2888
W 3076054 1660 5059485 -17725 98417 90 600 2887;W 3075547 1660 5062327 -17411 98473 90 600 2887;W 3075049 1660 5065171 -17084 98530 90 600 2887;W 3090465 1660 4969100 4527 99897 90 600 2807;W 3090592 1660 4971904 4527 99897 90 600 2807;W 3090719 1660 4974709 4527 99897 90 600 2807
W 3090839 1660 4977539 3939 99922 90 600 2860;W 3090919 1660 4980409 1686 99986 90 600 2883;W 3090934 1660 4983292 -658 99998 90 600 2883;W 3090881 1660 4986174 -3037 99954 90 600 2881;W 3090759 1660 4989054 -5396 99854 90 600 2885;W 3090570 1660 4991930 -7740 99700 90 600 2881
W 3090320 1660 4994788 -9699 99529 90 600 2855;W 3090022 1660 4997627 -11164 99375 90 600 2854;W 3089682 1660 5000462 -12647 99197 90 600 2856;W 3089300 1660 5003291 -14128 98997 90 600 2854;W 3088923 1660 5006122 -12246 99247 90 600 2857;W 3088645 1660 5008973 -7185 99742 90 600 2873
W 3088404 1660 5011814 -9766 99522 90 600 2831;W 3088110 1660 5014620 -11058 99387 90 600 2812;W 3087801 1660 5017414 -10950 99399 90 600 2809;W 3087480 1660 5020204 -11861 99294 90 600 2808;W 3087123 1660 5022987 -13627 99067 90 600 2804;W 3086742 1660 5025766 -13513 99083 90 600 2804
W 3086365 1660 5028545 -13396 99099 90 600 2804;W 3085967 1660 5031319 -15013 98867 90 600 2802;W 3085532 1660 5034088 -16000 98712 90 600 2803;W 3085083 1660 5036859 -16004 98711 90 600 2810;W 3084632 1660 5039633 -16063 98701 90 600 2810;W 3084157 1660 5042403 -17778 98407 90 600 2810
W 3083653 1660 5045167 -18082 98352 90 600 2810;W 3083144 1660 5047931 -18141 98341 90 600 2810;W 3082621 1660 5050692 -19061 98167 90 600 2810;W 3082058 1660 5053446 -21035 97763 90 600 2812;W 3081466 1660 5056193 -21069 97755 90 600 2809;W 3080875 1660 5058937 -21066 97756 90 600 2806
W 3080289 1660 5061675 -20757 97822 90 600 2794;W 3079878 1660 5063729 -17339 98485 90 600 1396;W 3084071 1660 4969390 4527 99897 90 600 2807;W 3084198 1660 4972194 4527 99897 90 600 2807;W 3084325 1660 4974998 4527 99897 90 600 2807;W 3084443 1660 4977777 3948 99922 90 600 2754
W 3084521 1660 4980518 1685 99986 90 600 2731;W 3084535 1660 4983249 -657 99998 90 600 2731;W 3084484 1660 4985980 -3038 99954 90 600 2733;W 3084369 1660 4988708 -5396 99854 90 600 2729;W 3084190 1660 4991434 -7739 99700 90 600 2733;W 3083950 1660 4994169 -9700 99528 90 600 2759
W 3083662 1660 4996913 -11164 99375 90 600 2760;W 3083334 1660 4999652 -12647 99197 90 600 2758;W 3082964 1660 5002386 -14127 98997 90 600 2760;W 3082506 1660 5005107 -19097 98160 90 600 2760;W 3081866 1660 5007794 -27180 96235 90 600 2770;W 3081118 1660 5010479 -26494 96427 90 600 2804
W 3080392 1660 5013193 -25225 96766 90 600 2817;W 3079682 1660 5015921 -25120 96794 90 600 2819;W 3078990 1660 5018653 -24010 97075 90 600 2817;W 3078341 1660 5021393 -22053 97538 90 600 2815;W 3077722 1660 5024139 -21940 97563 90 600 2815;W 3077106 1660 5026886 -21826 97589 90 600 2815
W 3076517 1660 5029638 -20007 97978 90 600 2814;W 3075971 1660 5032397 -18813 98214 90 600 2811;W 3075443 1660 5035154 -18817 98214 90 600 2804;W 3074915 1660 5037909 -18876 98202 90 600 2804;W 3074408 1660 5040667 -17281 98495 90 600 2804;W 3073926 1660 5043429 -17097 98528 90 600 2804
W 3073445 1660 5046192 -17157 98517 90 600 2804;W 3072975 1660 5048956 -16353 98654 90 600 2804;W 3072543 1660 5051728 -14478 98946 90 600 2806;W 3072136 1660 5054505 -14513 98941 90 600 2808;W 3071728 1660 5057285 -14510 98942 90 600 2812;W 3071321 1660 5060073 -14423 98954 90 600 2823
W 3070995 1660 5062165 -17339 98485 90 600 1411;R 3087313 1360 4970240 4527 99897 6180 200 4800;R 3087530 1360 4975036 4508 99898 6180 200 4800;R 3087692 1360 4979832 2234 99975 6180 200 4800;R 3087702 1360 4984631 -1821 99983 6180 200 4800;R 3087518 1360 4989426 -5848 99829 6180 200 4800
R 3087149 1360 4994211 -9493 99548 6180 200 4800;R 3086632 1360 4998982 -12078 99268 6180 200 4800;R 3085991 1360 5003739 -14610 98927 6191 200 4800;R 3085229 1360 5008478 -17134 98521 7171 200 4800;R 3084381 1360 5013202 -18197 98330 7872 200 4800;R 3083512 1360 5017923 -18043 98359 8539 200 4800
R 3082650 1360 5022645 -17846 98395 8950 200 4800;R 3081798 1360 5027368 -17650 98430 9362 200 4800;R 3080956 1360 5032094 -17455 98465 9524 200 4800;R 3080119 1360 5036820 -17428 98470 9662 200 4800;R 3079280 1360 5041546 -17530 98451 9665 200 4800;R 3078436 1360 5046272 -17633 98433 9665 200 4800
R 3077587 1360 5050996 -17735 98415 9617 200 4800;R 3076734 1360 5055720 -17800 98403 9396 200 4800;R 3075884 1360 5060444 -17621 98435 9076 200 4800;R 3075051 1360 5065171 -17084 98530 8800 200 4800;R 3074056 1360 5071009 -16620 98609 8800 200 7045;R 3077750 1360 5076346 98242 18666 6400 200 47332
R 3070588 1360 5084750 -24254 97014 6400 200 22162;R 3075000 1360 5075700 99504 9950 9000 200 10050;R 3088054 1359 5071051 99619 8716 8200 200 13800;R 3069000 1360 5070500 0 100000 3000 200 3000;R 3080000 1360 5071250 0 100000 3000 200 2500;R 3077500 1360 5080500 0 100000 3000 200 2000
W 3054795 1960 5071984 -18666 98242 150 1400 8800;W 3100705 1960 5080707 -18666 98242 150 1400 8800;W 3067973 1960 5095209 -97026 -24206 150 1400 8800;W 3060000 1960 5068773 98242 18666 150 1400 11197;W 3067250 1960 5069409 97376 -22758 150 1400 3594;W 3069985 1960 5065683 -28459 95865 150 1400 6920
W 3060750 1960 5077316 98242 18666 150 1400 12724;W 3065350 1960 5087002 -19059 98167 150 1400 17314;W 3075300 1960 5088294 40586 -91394 150 1400 15769;W 3089750 1960 5083026 98549 16972 150 1400 22831;W 3088425 1960 5066817 99619 8716 150 1400 14100;W 3095167 1960 5070645 -8716 99619 150 1400 6450
W 3097943 1960 5075210 91447 40466 150 1400 6686;W 3079750 1960 5067660 -1398 99990 150 1400 7080;W 3079900 1960 5072250 18711 98234 150 1400 2138;W 3080751 1960 5065851 87984 47527 150 1400 1479;W 3082419 1860 5041033 -17509 98455 450 1000 6200;W 3080942 1860 5040770 -17509 98455 450 1000 6200
W 3079465 1860 5040507 -17509 98455 450 1000 6200;W 3077988 1860 5040245 -17509 98455 450 1000 6200;W 3076512 1860 5039982 -17509 98455 450 1000 6200;W 3076246 1710 5037193 -98455 -17509 150 700 1000;W 3075300 1710 5042509 -98455 -17509 150 700 1000;W 3083846 1860 5041287 -17509 98455 120 1000 6200
W 3075084 1860 5039728 -17509 98455 120 1000 6200;W 3083910 1810 5069083 99619 8716 340 900 1680;W 3083701 1810 5071473 99619 8716 340 900 1680;W 3086699 1810 5069327 99619 8716 340 900 1680;W 3086490 1810 5071717 99619 8716 340 900 1680;W 3081408 2610 5073582 99619 8716 180 2500 800
W 3090883 2560 5069693 -8716 99619 150 2400 4200;W 3092493 2560 5071942 99619 8716 150 2400 3600;W 3094470 2560 5070006 8716 -99619 150 2400 4200;W 3092859 2560 5067758 -99619 -8716 150 2400 3600;W 3084067 1860 5067289 99619 8716 600 1000 600;W 3081500 2560 5061550 0 100000 150 2400 6300
W 3085431 2910 5084641 98229 18738 150 3100 5800;W 3093050 2910 5086243 98229 18738 150 3100 4800;W 3098775 2910 5087835 98229 18738 150 3100 4000;H 3085400 1460 5061500 0 100000 8000 100 6600;H 3062200 1460 5062800 18700 -98200 7200 100 4800;H 3085000 1460 5086900 18700 -98200 6000 100 5000
H 3092600 1460 5088600 18700 -98200 5000 100 5200;H 3098400 1460 5089800 18700 -98200 4200 100 4400
]]
local LAMPS = "30909.29 14.6 49760.27 -0.0453 -0.999;30843.89 14.6 49836.43 -0.0097 1.0;30907.68 14.6 49914.13 0.0731 -0.9973;30833.63 14.6 49982.34 -0.1187 0.9929;30889.57 14.6 50065.9 0.1585 -0.9874;30803.64 14.6 50127.07 -0.1821 0.9833;30874.6 14.6 50216.35 0.1792 -0.9838;30768.5 14.6 50273.41 -0.1761 0.9844;30853.0 14.6 50364.61 0.174 -0.9847;30826.84 14.6 50512.48 0.1772 -0.9842;30716.37 14.6 50568.75 -0.178 0.984;30590.0 15.1 50764.33 -0.9824 -0.1867;30650.0 15.1 50702.73 0.9824 0.1867;30826.0 15.1 50809.17 -0.9824 -0.1867;30900.0 15.1 50823.23 -0.9824 -0.1867;30975.0 15.1 50764.48 0.9824 0.1867;30803.0 14.6 50650.0 -0.17 0.98;30691.0 15.1 50701.0 -0.7894 0.6139;30800.0 15.1 50728.0 -0.3738 -0.9275;30775.0 15.1 50812.0 0.8051 -0.5932;30668.0 15.1 50790.0 0.4741 0.8805;30736.25 15.1 50879.0 0.242 -0.97"
local PUMPS = "30835.21 15.26 50690.49;30842.98 15.26 50691.17;30833.12 15.26 50714.39;30840.89 15.26 50715.07;30863.11 15.26 50692.93;30870.88 15.26 50693.61;30861.02 15.26 50716.83;30868.79 15.26 50717.51"
local ISLES = "30839.1 14.6 50690.83 180;30837.01 14.6 50714.73 0;30866.99 14.6 50693.27 180;30864.9 14.6 50717.17 0"
local TEXTS = "max 30822.92 35.6 50707.48 -0.9962 -0.0872;max 30843.52 35.6 50732.04 -0.0872 0.9962;max 30858.48 35.6 50675.79 0.0872 -0.9962;max 30880.91 35.6 50702.51 0.9962 0.0872;name 30799.86 40.2 50375.81 0.1751 -0.9846;name 30789.45 40.2 50434.34 -0.1751 0.9846;tower 30814.16 27.6 50734.9 0.0872 -0.9962;tower 30814.0 27.6 50736.73 -0.0872 0.9962;inn 30884.29 21.2 50747.98 -0.9962 -0.0872;signl 30854.37 36.4 50033.54 0.1453 -0.9894;signm 30843.88 36.4 50032.0 0.1453 -0.9894;signr 30833.39 36.4 50030.46 0.1453 -0.9894"
local BOOMS = "30822.47 18.0 50421.7 0.9846 0.1751 0;30807.7 18.0 50419.08 0.9846 0.1751 0;30792.93 18.0 50416.45 0.9846 0.1751 0;30796.37 18.0 50393.7 -0.9846 -0.1751 0;30781.6 18.0 50391.07 -0.9846 -0.1751 0;30766.83 18.0 50388.45 -0.9846 -0.1751 1"
local GAS_YAW = -5
local function map() return workspace.Yangon1to1 end
local function bridge() return map().Landmarks:FindFirstChild("DalaBridge29") end
local function nums(s) local t = {} for v in string.gmatch(s, "%-?%d+%.?%d*") do table.insert(t, tonumber(v)) end return t end
local function look(x, y, z, fx, fz) return CFrame.lookAt(V(x, y, z), V(x + fx, y, z + fz)) end
-- what has to go: the old end of the road, its boxes, and trees or signs that stand where something new comes
local function old()
	local b, out = bridge(), {}
	for _, p in b:GetDescendants() do
		if p:IsA("BasePart") and (p.Name:match("^toll_") or p.Name:match("^RC_") or p.Name == "guard_end" or p.Name == "L_end" or p.Name:match("_rumble$") or p.Name == "TollName") then table.insert(out, p) end
	end
	local function boxes(f) for _, p in f and f:GetChildren() or {} do if p:GetAttribute("RoadBox") and p.Position.Z > 49683 then table.insert(out, p) end end end
	boxes(b:FindFirstChild("Collide"))
	boxes(map().Roads.Collide:FindFirstChild("CollideFix_Dala29"))
	local solid = {}
	for s in string.gmatch(BOXES, "[^;\n]+") do if s:sub(1, 1) == "R" or s:sub(1, 1) == "H" then table.insert(solid, nums(s)) end end
	local side = b:FindFirstChild("DalaSide")
	for _, p in side and side:GetChildren() or {} do
		if p.Name == "Tree" or p.Name == "SignPost" or p.Name == "SpeedSign" then
			for _, n in solid do
				local q = look(n[1] / 100, 0, n[3] / 100, n[4] / 1e5, n[5] / 1e5):PointToObjectSpace(V(p.Position.X, 0, p.Position.Z))
				if math.abs(q.X) < n[6] / 200 + 13 and math.abs(q.Z) < n[8] / 200 + 13 then table.insert(out, p) break end
			end
		end
	end
	return out
end
local function kit()
	local g = map().Landmarks:FindFirstChild("GasStations29")
	local m = g and g:FindFirstChild("KabarAyeFuel")
	local b = bridge()
	return m and m:FindFirstChild("Pump"), m and m:FindFirstChild("Island"), m and m:FindFirstChild("BarrierA"), b and b:FindFirstChild("lamp", true), b and b:FindFirstChild("lamphead", true), m
end
function T.check()
	if not bridge() then return "no DalaBridge29" end
	local p, i, a, l, h = kit()
	return string.format("in now: %s; would go: %d parts; pump %s, island %s, barrier %s, lamp %s %s; floor31 %s; YgnLaneConcrete %s", tostring(map().Landmarks:FindFirstChild(NAME) ~= nil), SS:FindFirstChild(STORE) and 0 or #old(),
		tostring(p ~= nil), tostring(i ~= nil), tostring(a ~= nil), tostring(l ~= nil), tostring(h ~= nil), map().Roads.Collide:FindFirstChild("CollideFix_Dala29") and "yes" or "NO", tostring(game:GetService("MaterialService"):FindFirstChild("YgnLaneConcrete", true) ~= nil))
end
-- which way round the upload left the meshes: the totem and shop make max_panel uneven
local function turnOf(p)
	local em = game:GetService("AssetService"):CreateEditableMeshAsync(p.MeshContent)
	local sum, area, lo, hi = 0, 0, 1e9, -1e9
	for _, f in em:GetFaces() do
		local v = em:GetFaceVertices(f)
		local a, b, c = em:GetPosition(v[1]), em:GetPosition(v[2]), em:GetPosition(v[3])
		local w = (b - a):Cross(c - a).Magnitude
		sum += (a.X + b.X + c.X) / 3 * w
		area += w
		lo, hi = math.min(lo, a.X, b.X, c.X), math.max(hi, a.X, b.X, c.X)
	end
	em:Destroy()
	local lean = (sum / area - (lo + hi) / 2) / (hi - lo)
	if math.abs(math.abs(lean) - 0.1344) > 0.02 then return nil end
	return (lean > 0) == false and 0 or 180
end
local function plain(name, size, cf, m, c, parent)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Material, p.Color = name, true, size, cf, m, c
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Parent = parent
	return p
end
local function words(cf, w, h, text, color, edge, parent, lit, font)
	local p = plain("Words", V(w, h, 0.05), cf, Mat.SmoothPlastic, rgb(255, 255, 255), parent)
	p.Transparency = 1
	local g, l = Instance.new("SurfaceGui"), Instance.new("TextLabel")
	g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(math.floor(w * 32), math.floor(h * 32)), lit and 0.1 or 1, 900
	l.BackgroundTransparency, l.Size, l.Text, l.TextScaled, l.TextColor3, l.Font = 1, UDim2.fromScale(1, 1), text, true, color, font or Enum.Font.GothamBold
	if edge then local k = Instance.new("UIStroke") k.Thickness, k.Color, k.Parent = 4, edge, l end
	l.Parent, g.Parent = g, p
end
local function light(at, b, r, parent)
	local a, l = Instance.new("Attachment"), Instance.new("PointLight")
	a.Parent = parent
	a.WorldPosition = at
	l.Color, l.Brightness, l.Range, l.Shadows, l.Enabled, l.Parent = LAMP, b, r, false, false, a
	for _, t in { "LODLight", "DayOff", "LowKeep" } do CS:AddTag(l, t) end
end
function T.undo()
	local st, f, c, n = SS:FindFirstChild(STORE), map().Landmarks:FindFirstChild(NAME), map().Roads.Collide:FindFirstChild(FLOOR), 0
	if f then f:Destroy() end
	if c then c:Destroy() end
	for _, p in st and st:GetChildren() or {} do
		local h = p:FindFirstChild("Home31")
		if h and h.Value then p.Parent = h.Value h:Destroy() n += 1 end
	end
	if st and #st:GetChildren() == 0 then st:Destroy() end
	return n .. " old parts back"
end
function T.go(id)
	if not bridge() then return "nothing changed: DalaBridge29 is not in" end
	local pump, isle, afr, lamp, head, station = kit()
	if not (pump and isle and afr and lamp and head) then return "nothing changed: " .. T.check() end
	local pack
	for try = 1, 6 do
		local ok, r = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok then pack = r break end
		task.wait(4 * try)
	end
	if not pack then return "nothing changed: the model does not load" end
	local mesh = {}
	for _, p in pack:GetDescendants() do if p:IsA("MeshPart") then mesh[p.Name] = p end end
	for n in string.gmatch(PIECES, "(%l+_%l+) %l+ %d+") do if not mesh[n] then return "nothing changed: no mesh " .. n end end
	local turn = turnOf(mesh.max_panel)
	if not turn then return "nothing changed: max_panel has another shape than the file" end
	local flip = CFrame.Angles(0, math.rad(turn), 0)
	T.undo()
	local st = Instance.new("Folder")
	st.Name, st.Parent = STORE, SS
	local gone = 0
	for _, p in old() do
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home31", p.Parent, p
		p.Parent = st
		gone += 1
	end
	local f, made, tris = Instance.new("Folder"), 0, 0
	f.Name = NAME
	for row in string.gmatch(PIECES, "[^\n]+") do
		local name, lk = row:match("^(%S+) (%S+)")
		local n, L = nums(row:match("^%S+ %S+ (.+)$")), LOOK[lk]
		local p = mesh[name]:Clone()
		for _, x in p:GetChildren() do x:Destroy() end
		p.Name, p.Size, p.CFrame = name, V(math.max(n[5], 5), math.max(n[6], 5), math.max(n[7], 5)) / 100, CFrame.new(n[2] / 100, n[3] / 100, n[4] / 100) * flip
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.TextureID = true, false, false, false, ""
		p.Material, p.MaterialVariant, p.Color, p.Reflectance, p.DoubleSided = L.m, L.v or "", L.c or Color3.new(1, 1, 1), L.r or 0, L.both or false
		p.CastShadow = lk == "panel" or name == "side_solid" or name == "side_tin"
		if L.sa then
			local a = Instance.new("SurfaceAppearance")
			a.ColorMapContent = Content.fromUri("rbxassetid://" .. L.sa)
			a.Color, a.Parent = L.c, p
		end
		-- (glass of flats and shop: lit rooms at night)
		if L.night then p:SetAttribute("NightColor", L.night) CS:AddTag(p, "LampGlow") end
		p.Parent = f
		p.CollisionFidelity, p.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		made += 1
		tris += n[1]
	end
	-- lamps like on the bridge: where the bridge's own first lamp stands against its foot tells how to set a copy
	local hf = head.CFrame.Position
	local best, bd = nil, 1e9
	for _, q in bridge():GetDescendants() do if q:IsA("MeshPart") and q.Name == "lamp" and (q.Position - hf).Magnitude < bd then best, bd = q, (q.Position - hf).Magnitude end end
	-- (kit frame: pole foot at 0, middle of the lamp at (-3.92, 17.36, 0), of the head at (-7.26, 34.37, 0))
	local d = hf - best.Position
	local right = -V(d.X, 0, d.Z).Unit
	local lampFlip = CFrame.fromMatrix(Vector3.zero, right, Vector3.yAxis):Inverse() * best.CFrame.Rotation
	for s in string.gmatch(LAMPS, "[^;]+") do
		local n = nums(s)
		local foot = look(n[1], n[2], n[3], n[4], n[5])
		local a, b = best:Clone(), head:Clone()
		a.CFrame, b.CFrame = foot * CFrame.new(-3.9225, 17.3625, 0) * lampFlip, foot * CFrame.new(-7.26, 34.365, 0) * lampFlip
		a.Parent, b.Parent = f, f
	end
	-- the station: pumps, islands (their columns are ours)
	local yaw = CFrame.Angles(0, math.rad(GAS_YAW), 0)
	-- (a kit piece's place in its station: the kit's own middle numbers, GasStations29 PIECE)
	local kf = station.WorldPivot.Rotation:Inverse()
	local function put(src, x, y, z, back, mid)
		local p = src:Clone()
		local r = kf * src.CFrame.Rotation
		p.CFrame = CFrame.new(x, y, z) * yaw * (back and CFrame.Angles(0, math.pi, 0) or CFrame.identity) * CFrame.new(mid) * r
		p.Parent = f
	end
	-- (clone a piece that stands at turn 0 in its station: then its own turn is only the upload's)
	local function atZero(name, x, z)
		for _, p in station:GetChildren() do
			if p.Name == name then
				local q = station.WorldPivot:PointToObjectSpace(p.Position)
				if (q.X > 0) == (x > 0) and (q.Z > 0) == (z > 0) then return p end
			end
		end
		return station:FindFirstChild(name)
	end
	local p0, i0
	for _, p in station:GetChildren() do
		if not p:IsA("BasePart") then continue end
		local q = station.WorldPivot:PointToObjectSpace(p.Position)
		if p.Name == "Island" and q.Z > 0 then i0 = p end
		if p.Name == "Pump" and math.abs(math.abs(q.X) - 9.51) < 0.8 and q.X > 0 then p0 = p end -- (x - 3.9 of the island at +13.41)
	end
	p0, i0 = p0 or atZero("Pump", 1, 1), i0 or isle
	local k = 0
	for s in string.gmatch(PUMPS, "[^;]+") do local n = nums(s) k += 1 put(p0, n[1], n[2], n[3], k % 2 == 0, V(0, 2.9211, -0.0263)) end
	for s in string.gmatch(ISLES, "[^;]+") do local n = nums(s) put(i0, n[1], n[2], n[3], n[4] == 180, V(0, 1.4309, 0.937)) end
	light(V(30852.0, 27.5, 50704.0), 2.6, 60, f.max_panel)
	light(V(30794.65, 28, 50405.07), 2.2, 60, f.toll_panel)
	-- words
	for s in string.gmatch(TEXTS, "[^;]+") do
		local kind, rest = s:match("^(%l+) (.+)$")
		local n = nums(rest)
		local cf = look(n[1], n[2], n[3], n[4], n[5])
		if kind == "max" then words(cf, 11.5, 5, "MAX", rgb(255, 200, 40), rgb(196, 30, 34), f, true, Enum.Font.GothamBlack)
		elseif kind == "name" then words(cf, 50, 4.2, "မြန်မာ-ကိုရီးယား ချစ်ကြည်ရေး(ဒလ)တံတား", rgb(120, 78, 22), nil, f, true)
		elseif kind == "tower" then words(cf, 6, 17.6, "MAX\n\n92   2.60\n95   2.60\n97   2.60\nDIESEL   2.60", rgb(255, 214, 60), nil, f, true)
		elseif kind == "inn" then plain("InBoard", V(1.8, 1.8, 0.12), cf, Mat.Metal, rgb(24, 70, 160), f) words(cf * CFrame.new(0, 0, -0.12), 1.4, 1.4, "IN", rgb(240, 240, 240), nil, f)
		else words(cf, 9.4, 6, kind == "signr" and "တွံတေးမြို့နယ်\nTwante Township\n→" or kind == "signm" and "Sat Ein Tann Beach\n↑" or "ဒလမြို့နယ်\nDala Township\n←", rgb(240, 242, 240), nil, f) end
	end
	-- booms: hinge, reach, shut lane. They lift for you with TollGate31.lua; without it they stay up
	for s in string.gmatch(BOOMS, "[^;]+") do
		local n = nums(s)
		local hinge = look(n[1], n[2], n[3], n[4], n[5])
		local b = plain("TollBoom", V(0.3, 0.45, 9), hinge * CFrame.Angles(math.rad(n[6] == 1 and 0 or 84), 0, 0) * CFrame.new(0, 0, -4.5), Mat.SmoothPlastic, rgb(228, 228, 224), f)
		for i = 0, 2 do plain("BoomRed", V(0.34, 0.49, 1.4), b.CFrame * CFrame.new(0, 0, -3 + i * 3), Mat.SmoothPlastic, rgb(196, 44, 38), b) end
		b:SetAttribute("Hinge", hinge)
		b:SetAttribute("Shut", n[6] == 1)
		CS:AddTag(b, "TollBoom")
	end
	-- the closed ends: the kit's red and white A-frames
	for s in string.gmatch("30551.0 50720.42 79.24;31004.0 50806.49 79.24;30680.5 50949.0 -14.0", "[^;]+") do
		local n = nums(s)
		for i = -2, 2 do
			local p = afr:Clone()
			p.CFrame = CFrame.new(n[1], 14.6 + 1.68, n[2]) * CFrame.Angles(0, math.rad(n[3] + i * 2), 0) * CFrame.new(i * 11, 0, 0)
			p.Parent = f
		end
	end
	local floor = Instance.new("Folder")
	floor.Name = FLOOR
	local solid = Instance.new("Folder")
	solid.Name, solid.Parent = "Collide", f
	for s in string.gmatch(BOXES, "[^;\n]+") do
		local kind, n = s:sub(1, 1), nums(s)
		if kind == "H" then continue end
		local p = plain("RCol", V(n[6], n[7], n[8]) / 100, look(n[1] / 100, n[2] / 100, n[3] / 100, n[4] / 1e5, n[5] / 1e5), Mat.Concrete, rgb(160, 160, 160), kind == "R" and floor or solid)
		p.Transparency, p.CanCollide, p.CanQuery = 1, true, true
		p:SetAttribute("RoadBox", kind)
	end
	floor.Parent = map().Roads.Collide
	f.Parent = map().Landmarks
	pack:Destroy()
	return string.format("OK %d meshes, %d triangles (kit pieces apart), %d old parts stored", made, tris, gone)
end
return T
