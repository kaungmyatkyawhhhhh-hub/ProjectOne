--[[
	One row per car for RimSwap3.luau (27 Dec 2026). The rows are edited by hand; the two blocks DESIGNS and IDS are
	written by  python tools/wheels/rims3_fill.py  from imports/sync/wheels3/*.json, kit2_ids.json and kit3_ids.json:
	run it after every new design and after every upload. A design's file says which cars wear it, so a row needs no
	design name; design = "Name" in a row wins over that.

	Rims3.get(id) -> the row with its design, Rims3.IDS -> every picture id, Rims3.missing() -> cars without a design yet

	ratio     rim / tyre, front and rear. From the photos (build/tour/wheels_*.json). The design's own ratio, measured with
	          the drawing, wins on the first car in its file. The tyre with the nearest opening is taken: 66 71 75 78 80 82
	tyre      "sport" "cup" "touring"
	realF/R   the real tyre: width, height in metres; wb the real wheelbase
	size      nil = as big as the kit tyre that is on now (a car without kit wheels: from its axle height and the real width);
	          "exact" = realF / realR
	hide      pieces of the body to take away: names, or "auto" = whatever of the body stands on the ground (old tyres)
	disc      "plain" "drilled" "ceramic";  discSize = its diameter as a share of the rim's
	cal       caliper front, rear: "6" pistons, "4" pistons, "1" = sliding;  calRGB its colour
	front     where the front caliper sits: "behind" the axle (nil) or "ahead" of it (nose side)
	rear      where the rear caliper sits: "ahead" of the axle (nil) or "behind" it (boot side)
	deep      true / false: the deeper face at the rear (nil = when the rear tyre is more than 5% wider)
	brakeIn   { front, rear }: disc and caliper deeper in, as a share of the rim's width
	lock      centre lock (bolts = 4: four bolts, else five): only to compare with the design
	mode "own" keeps the car's own rim: paint = { how = "plain" | "tint", rgb, metal, rough, only = { names without FL_ } }
	          (without only: every piece as big as the rim, so nuts and caps keep their colour),
	          parts = { ["name without FL_"] = "Rim" | "Tyre" | "Disc" | "Caliper" | "Other" } where list(id) guesses wrong,
	          keepBrakes = true: its own disc and caliper stay, only what is missing comes, a wrong side is turned
]]
local Rims3 = {}

local ROWS: { [string]: any } = {
	-- BMW and Ford
	bnw_330i_g20 = { ratio = { 0.78, 0.78 }, tyre = "sport", realF = { 0.225, 0.66 }, realR = { 0.255, 0.661 }, wb = 2.851, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "1" }, calRGB = { 25, 50, 130 }, rear = "behind" }, -- the finished example
	bnw_m3_e92 = { ratio = { 0.77, 0.79 }, tyre = "cup", realF = { 0.255, 0.661 }, realR = { 0.285, 0.654 }, wb = 2.761, disc = "drilled", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 170, 172, 175 } },
	bnw_m4_f82 = { ratio = { 0.8, 0.8 }, tyre = "sport", realF = { 0.255, 0.661 }, realR = { 0.275, 0.675 }, wb = 2.812, disc = "drilled", discSize = { 0.68, 0.66 }, cal = { "4", "1" }, calRGB = { 26, 46, 130 } },
	bnw_m5_e60 = { ratio = { 0.77, 0.77 }, tyre = "sport", realF = { 0.255, 0.687 }, realR = { 0.285, 0.682 }, wb = 2.889, disc = "drilled", discSize = { 0.64, 0.64 }, cal = { "1", "1" }, calRGB = { 60, 60, 62 }, rear = "behind" },
	bnw_m5_f90 = { ratio = { 0.78, 0.77 }, tyre = "cup", realF = { 0.275, 0.701 }, realR = { 0.285, 0.708 }, wb = 2.982, disc = "ceramic", discSize = { 0.74, 0.7 }, cal = { "6", "1" }, calRGB = { 225, 57, 66 } },
	dearb_focus_rs = { ratio = { 0.8, 0.8 }, tyre = "sport", realF = { 0.235, 0.647 }, realR = { 0.235, 0.647 }, wb = 2.65, disc = "plain", discSize = { 0.68, 0.61 }, cal = { "4", "1" }, calRGB = { 31, 89, 135 }, front = "ahead", rear = "behind" },
	-- Mercedes and Audi
	bentz_sl65bs = { ratio = { 0.78, 0.8 }, tyre = "sport", realF = { 0.265, 0.668 }, realR = { 0.325, 0.703 }, wb = 2.56, disc = "drilled", discSize = { 0.73, 0.68 }, cal = { "6", "4" }, calRGB = { 175, 175, 178 }, rear = "behind" },
	bentz_sls = { ratio = { 0.8, 0.79 }, tyre = "sport", realF = { 0.265, 0.668 }, realR = { 0.295, 0.685 }, wb = 2.68, disc = "ceramic", discSize = { 0.73, 0.68 }, cal = { "6", "4" }, calRGB = { 200, 130, 40 } },
	bentz_gls = { ratio = { 0.77, 0.78 }, tyre = "touring", realF = { 0.285, 0.815 }, realR = { 0.325, 0.819 }, wb = 3.135, disc = "drilled", discSize = { 0.62, 0.59 }, cal = { "6", "1" }, calRGB = { 55, 55, 58 } }, -- caliper sides not seen on a photo
	bentz_s680 = { ratio = { 0.8, 0.81 }, tyre = "touring", realF = { 0.255, 0.737 }, realR = { 0.285, 0.733 }, wb = 3.396, disc = "drilled", discSize = { 0.7, 0.67 }, cal = { "4", "1" }, calRGB = { 120, 120, 122 } },
	audy_r8 = { ratio = { 0.81, 0.8 }, tyre = "sport", realF = { 0.235, 0.647 }, realR = { 0.295, 0.66 }, wb = 2.65, disc = "drilled", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 20, 20, 22 } },
	audy_r8_lw = { ratio = { 0.81, 0.8 }, tyre = "sport", realF = { 0.235, 0.647 }, realR = { 0.295, 0.66 }, wb = 2.65, disc = "ceramic", discSize = { 0.72, 0.67 }, cal = { "6", "4" }, calRGB = { 200, 40, 35 } },
	audy_r8_4s = { ratio = { 0.82, 0.8 }, tyre = "sport", realF = { 0.245, 0.655 }, realR = { 0.305, 0.691 }, wb = 2.65, disc = "ceramic", discSize = { 0.68, 0.65 }, cal = { "6", "4" }, calRGB = { 110, 112, 115 } },
	-- Lamborghini
	lambrini_countach = { ratio = { 0.69, 0.67 }, tyre = "sport", realF = { 0.225, 0.606 }, realR = { 0.345, 0.623 }, wb = 2.45, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 70, 71, 74 } },
	lambrini_lp560 = { ratio = { 0.82, 0.77 }, tyre = "sport", realF = { 0.235, 0.647 }, realR = { 0.295, 0.66 }, wb = 2.56, disc = "drilled", discSize = { 0.68, 0.62 }, cal = { "6", "4" }, calRGB = { 235, 185, 10 } },
	lambrini_lp570 = { ratio = { 0.81, 0.79 }, tyre = "sport", realF = { 0.235, 0.647 }, realR = { 0.295, 0.66 }, wb = 2.56, disc = "ceramic", discSize = { 0.68, 0.64 }, cal = { "6", "4" }, calRGB = { 25, 25, 27 } },
	lambrini_lp640 = { ratio = { 0.78, 0.77 }, tyre = "sport", realF = { 0.245, 0.629 }, realR = { 0.335, 0.658 }, wb = 2.665, disc = "drilled", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 225, 95, 25 } },
	lambrini_lp670 = { ratio = { 0.79, 0.8 }, tyre = "sport", realF = { 0.245, 0.629 }, realR = { 0.335, 0.658 }, wb = 2.665, disc = "ceramic", discSize = { 0.71, 0.68 }, cal = { "6", "4" }, calRGB = { 230, 110, 20 } },
	lambrini_lp700 = { ratio = { 0.76, 0.78 }, tyre = "sport", realF = { 0.255, 0.661 }, realR = { 0.335, 0.709 }, wb = 2.7, disc = "ceramic", discSize = { 0.76, 0.7 }, cal = { "6", "4" }, calRGB = { 16, 16, 16 } },
	lambrini_svj = { ratio = { 0.81, 0.79 }, tyre = "sport", realF = { 0.255, 0.661 }, realR = { 0.355, 0.711 }, wb = 2.7, disc = "ceramic", discSize = { 0.75, 0.62 }, cal = { "6", "4" }, calRGB = { 16, 16, 16 }, lock = true },
	lambrini_svj63 = { ratio = { 0.82, 0.8 }, tyre = "sport", realF = { 0.255, 0.661 }, realR = { 0.355, 0.711 }, wb = 2.7, disc = "ceramic", discSize = { 0.75, 0.62 }, cal = { "6", "4" }, calRGB = { 16, 16, 16 }, lock = true },
	lambrini_revuelto = { ratio = { 0.81, 0.83 }, tyre = "sport", realF = { 0.265, 0.694 }, realR = { 0.345, 0.74 }, wb = 2.78, disc = "ceramic", discSize = { 0.68, 0.62 }, cal = { "6", "4" }, calRGB = { 16, 16, 16 } },
	lambrini_huracan = { ratio = { 0.83, 0.8 }, tyre = "sport", realF = { 0.245, 0.655 }, realR = { 0.305, 0.691 }, wb = 2.62, disc = "ceramic", discSize = { 0.68, 0.65 }, cal = { "6", "4" }, calRGB = { 10, 10, 10 } },
	lambrini_performante = { ratio = { 0.83, 0.8 }, tyre = "sport", realF = { 0.245, 0.655 }, realR = { 0.305, 0.691 }, wb = 2.62, disc = "ceramic", discSize = { 0.7, 0.65 }, cal = { "6", "4" }, calRGB = { 240, 180, 0 }, lock = true },
	lambrini_sto = { ratio = { 0.81, 0.79 }, tyre = "cup", realF = { 0.245, 0.655 }, realR = { 0.305, 0.691 }, wb = 2.62, disc = "ceramic", discSize = { 0.67, 0.65 }, cal = { "6", "4" }, calRGB = { 235, 95, 20 }, lock = true },
	lambrini_sterrato = { ratio = { 0.79, 0.78 }, tyre = "touring", realF = { 0.235, 0.671 }, realR = { 0.285, 0.711 }, wb = 2.63, disc = "ceramic", discSize = { 0.72, 0.68 }, cal = { "6", "4" }, calRGB = { 235, 120, 20 } },
	lambrini_urusp = { ratio = { 0.8, 0.81 }, tyre = "sport", realF = { 0.285, 0.787 }, realR = { 0.325, 0.786 }, wb = 3.003, disc = "ceramic", discSize = { 0.68, 0.63 }, cal = { "6", "6" }, calRGB = { 235, 185, 10 } }, -- 23 inch
	-- McLaren, Porsche, Ferrari, Bentley, Aston
	mclaran_12c = { ratio = { 0.83, 0.82 }, tyre = "sport", realF = { 0.235, 0.647 }, realR = { 0.305, 0.691 }, wb = 2.67, disc = "drilled", discSize = { 0.68, 0.6 }, cal = { "4", "4" }, calRGB = { 150, 152, 155 } },
	porsha_gt3 = { ratio = { 0.8, 0.8 }, tyre = "cup", realF = { 0.265, 0.694 }, realR = { 0.325, 0.728 }, wb = 2.453, disc = "ceramic", discSize = { 0.75, 0.7 }, cal = { "6", "4" }, calRGB = { 240, 190, 0 }, lock = true },
	ferrara_599 = { ratio = { 0.82, 0.78 }, tyre = "sport", realF = { 0.245, 0.679 }, realR = { 0.305, 0.722 }, wb = 2.75, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 175, 25, 30 } },
	ferrara_458spider = { ratio = { 0.81, 0.79 }, tyre = "sport", realF = { 0.235, 0.672 }, realR = { 0.295, 0.715 }, wb = 2.65, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 175, 20, 25 } },
	ferrara_458speciale = { ratio = { 0.82, 0.81 }, tyre = "cup", realF = { 0.245, 0.679 }, realR = { 0.305, 0.691 }, wb = 2.65, disc = "ceramic", discSize = { 0.69, 0.66 }, cal = { "6", "4" }, calRGB = { 175, 20, 25 } },
	ferrara_california = { ratio = { 0.8, 0.78 }, tyre = "sport", realF = { 0.245, 0.679 }, realR = { 0.285, 0.711 }, wb = 2.67, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 175, 20, 25 } },
	bentlee_contgt = { ratio = { 0.79, 0.79 }, tyre = "sport", realF = { 0.275, 0.753 }, realR = { 0.315, 0.754 }, wb = 2.746, disc = "drilled", discSize = { 0.75, 0.7 }, cal = { "6", "1" }, calRGB = { 22, 22, 24 }, rear = "behind" },
	bentlee_bentayga = { ratio = { 0.79, 0.79 }, tyre = "touring", realF = { 0.285, 0.79 }, realR = { 0.285, 0.79 }, wb = 2.995, disc = "plain", discSize = { 0.66, 0.59 }, cal = { "6", "1" }, calRGB = { 25, 25, 27 } },
	astin_dbx = { ratio = { 0.82, 0.82 }, tyre = "sport", realF = { 0.285, 0.787 }, realR = { 0.325, 0.786 }, wb = 3.06, disc = "ceramic", discSize = { 0.66, 0.62 }, cal = { "6", "1" }, calRGB = { 235, 205, 30 } },
	-- Japan
	nisun_350z = { ratio = { 0.75, 0.73 }, tyre = "sport", realF = { 0.225, 0.66 }, realR = { 0.245, 0.678 }, wb = 2.65, disc = "plain", discSize = { 0.71, 0.68 }, cal = { "4", "4" }, calRGB = { 190, 120, 40 }, front = "ahead" }, -- the photo gave 0.77 / 0.80, 18 inch on these tyres is 0.75 / 0.73 (so says the design too)
	nisun_r34 = { ratio = { 0.81, 0.8 }, tyre = "sport", realF = { 0.245, 0.653 }, realR = { 0.245, 0.653 }, wb = 2.665, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 195, 135, 35 }, front = "ahead" },
	nisun_gtr = { ratio = { 0.8, 0.8 }, tyre = "sport", realF = { 0.255, 0.712 }, realR = { 0.285, 0.708 }, wb = 2.78, disc = "drilled", discSize = { 0.77, 0.75 }, cal = { "6", "4" }, calRGB = { 215, 125, 20 }, front = "ahead" },
	lexis_lfa = { ratio = { 0.82, 0.82 }, tyre = "sport", realF = { 0.265, 0.694 }, realR = { 0.305, 0.691 }, wb = 2.605, disc = "ceramic", discSize = { 0.68, 0.66 }, cal = { "6", "4" }, calRGB = { 200, 20, 30 } },
	lexis_lfa_circuit = { ratio = { 0.8, 0.8 }, tyre = "cup", realF = { 0.265, 0.694 }, realR = { 0.305, 0.691 }, wb = 2.605, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "4" }, calRGB = { 25, 25, 27 } },
	toyoka_chaser = { ratio = { 0.71, 0.71 }, tyre = "sport", realF = { 0.205, 0.632 }, realR = { 0.205, 0.632 }, wb = 2.73, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "1", "1" }, calRGB = { 120, 118, 115 }, rear = "behind" }, -- wears its model's own wheels now; rear caliper side not seen on a photo, taken from the Supra
	toyoka_supra_mk4 = { ratio = { 0.755, 0.76 }, tyre = "sport", realF = { 0.235, 0.643 }, realR = { 0.255, 0.636 }, wb = 2.55, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 175, 178, 180 }, rear = "behind" }, -- wears its model's own wheels now
	-- Bugatti: the old tyres are still a piece of the body; what is left in the corner is only the rim, so the new wheel takes the real size
	bugotti_veyron = { ratio = { 0.78, 0.8 }, tyre = "sport", realF = { 0.265, 0.68 }, realR = { 0.365, 0.71 }, wb = 2.71, size = "exact", hide = { "auto" }, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "6" }, calRGB = { 25, 25, 28 } },
	bugotti_veyron_sport = { ratio = { 0.79, 0.79 }, tyre = "sport", realF = { 0.265, 0.68 }, realR = { 0.365, 0.71 }, wb = 2.71, size = "exact", hide = { "auto" }, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "6" }, calRGB = { 22, 22, 24 } },
	bugotti_veyron_top = { ratio = { 0.81, 0.8 }, tyre = "sport", realF = { 0.265, 0.68 }, realR = { 0.365, 0.71 }, wb = 2.71, size = "exact", hide = { "auto" }, disc = "ceramic", discSize = { 0.74, 0.72 }, cal = { "6", "6" }, calRGB = { 22, 22, 24 } },
	bugotti_chiron = { ratio = { 0.82, 0.83 }, tyre = "cup", realF = { 0.285, 0.679 }, realR = { 0.355, 0.711 }, wb = 2.711, size = "exact", hide = { "auto" }, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "6" }, calRGB = { 20, 110, 190 } },
	bugotti_chiron_pursport = { ratio = { 0.84, 0.83 }, tyre = "cup", realF = { 0.285, 0.679 }, realR = { 0.355, 0.711 }, wb = 2.711, size = "exact", hide = { "auto" }, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "6" }, calRGB = { 20, 110, 190 } },
	bugotti_chiron_supersport = { ratio = { 0.82, 0.82 }, tyre = "cup", realF = { 0.285, 0.679 }, realR = { 0.355, 0.711 }, wb = 2.711, size = "exact", hide = { "auto" }, disc = "ceramic", discSize = { 0.7, 0.67 }, cal = { "6", "6" }, calRGB = { 20, 20, 22 } },
	-- cars that keep their own wheel: disc and caliper of the kit, the rim only repainted / resized
	ronin_ct9a = { mode = "own", ratio = { 0.75, 0.75 }, tyre = "sport", realF = { 0.235, 0.643 }, realR = { 0.235, 0.643 }, wb = 2.625, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 170, 20, 30 }, front = "ahead", rear = "behind", paint = { how = "plain", rgb = { 130, 138, 150 }, metal = 0.55, rough = 0.45 } }, -- ours is near black: satin grey
	ronin_cz4a = { mode = "own", ratio = { 0.765, 0.765 }, tyre = "sport", realF = { 0.245, 0.653 }, realR = { 0.245, 0.653 }, wb = 2.65, disc = "plain", discSize = { 0.75, 0.7 }, cal = { "4", "4" }, calRGB = { 170, 20, 30 }, front = "ahead", rear = "behind", paint = { how = "plain", rgb = { 84, 84, 88 }, metal = 0.85, rough = 0.25 } }, -- ours is matte (42): shiny dark chrome
	ronin_cp9a = { mode = "own", ratio = { 0.78, 0.78 }, tyre = "sport", realF = { 0.225, 0.634 }, realR = { 0.225, 0.634 }, wb = 2.51, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 180, 25, 30 }, front = "ahead", rear = "behind" }, -- colour is right
	ronin_cp9a_champ = { mode = "own", ratio = { 0.78, 0.78 }, tyre = "sport", realF = { 0.225, 0.634 }, realR = { 0.225, 0.634 }, wb = 2.51, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 180, 25, 30 }, front = "ahead", rear = "behind" }, -- colour is right
	pleiad_gdb = { mode = "own", ratio = { 0.75, 0.75 }, tyre = "sport", realF = { 0.225, 0.634 }, realR = { 0.225, 0.634 }, wb = 2.525, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 200, 130, 40 }, rear = "behind", paint = { how = "plain", rgb = { 175, 148, 100 }, metal = 0.55, rough = 0.45 } }, -- ours is olive: satin gold
	pleiad_zc6 = { mode = "own", ratio = { 0.76, 0.76 }, tyre = "touring", realF = { 0.215, 0.625 }, realR = { 0.215, 0.625 }, wb = 2.57, disc = "plain", discSize = { 0.65, 0.61 }, cal = { "1", "1" }, calRGB = { 110, 110, 112 }, front = "ahead", rear = "behind" }, -- only the BACKGROUND between the spokes must go from (110,100,102) to (40,40,43): list(id), then paint = { how = "plain", only = { "<that piece>" }, rgb = { 40, 40, 43 }, metal = 0.2, rough = 0.4 }
	pleiad_gc8 = { mode = "own", ratio = { 0.78, 0.78 }, tyre = "sport", realF = { 0.235, 0.62 }, realR = { 0.235, 0.62 }, wb = 2.52, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 200, 25, 25 }, rear = "behind", paint = { how = "tint", rgb = { 231, 210, 139 } } }, -- ours is cream (215,200,165): times this = satin gold (195,165,90)
	toyoka_ae86 = { mode = "own", ratio = { 0.67, 0.67 }, tyre = "touring", realF = { 0.185, 0.589 }, realR = { 0.185, 0.589 }, wb = 2.4, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "1", "1" }, calRGB = { 88, 88, 90 }, front = "ahead", bolts = 4, paint = { how = "plain", rgb = { 187, 192, 190 }, metal = 0.85, rough = 0.35 } }, -- ours is painted white: brushed metal. The dark slots and nut holes are pieces or pictures of their own? look first
}

-- DESIGNS >>> (rims3_fill.py)
local DESIGNS: { [string]: any } = {
	Bnw791 = { cars = { "bnw_330i_g20" }, ratio = { 0.78, 0.78 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Bnw791_face", rough = 0.35, cap = { 26, 27, 30 }, capInFace = true, bolt = { 58, 59, 62 }, barrel = { 66, 68, 73 } },
	Enfclassico = { cars = { "lambrini_countach" }, ratio = { 0.69, 0.67 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Enfclassico_face", rough = 0.36, cap = { 176, 179, 184 }, capInFace = true, bolt = { 188, 191, 196 }, barrel = { 205, 206, 203 } },
	Nisun350 = { cars = { "nisun_350z" }, ratio = { 0.75, 0.73 }, bolts = 5, tint = { 185, 187, 190 }, metal = 0.75, rough = 0.3, cap = { 150, 152, 156 }, capInFace = false, bolt = { 165, 167, 170 }, barrel = { 120, 121, 124 } },
}
-- <<< DESIGNS

-- IDS >>> (rims3_fill.py)
local IDS: { [string]: number } = {
	ao_caliperA = 94057656293009,
	ao_caliperB = 88481487746640,
	disc_ceramic_col = 120982207450870,
	disc_ceramic_glow = 102642302960623,
	disc_ceramic_mtl = 136336349979246,
	disc_ceramic_nrm = 135308064091687,
	disc_ceramic_rgh = 91928240193764,
	disc_drilled_col = 79440957789577,
	disc_drilled_glow = 140579935285740,
	disc_drilled_mtl = 135566849610939,
	disc_drilled_nrm = 121544203734638,
	disc_drilled_rgh = 70576333230765,
	disc_slotted_col = 109457566424137,
	disc_slotted_glow = 98016656599572,
	disc_slotted_mtl = 137579080811102,
	disc_slotted_nrm = 122284848822448,
	disc_slotted_rgh = 139288257285375,
	disc_steel_col = 86221054096473,
	disc_steel_glow = 82708825344792,
	disc_steel_mtl = 127188348919832,
	disc_steel_nrm = 80597096422755,
	disc_steel_rgh = 127206501821745,
	nrm_flat = 107287543019005,
	tyre_cup_col = 79034840361856,
	tyre_cup_nrm = 80556612340809,
	tyre_cup_rgh = 102174844514601,
	tyre_offroad_col = 112150558013050,
	tyre_offroad_nrm = 123176838237226,
	tyre_offroad_rgh = 128733156235664,
	tyre_sport_col = 137107692734681,
	tyre_sport_nrm = 94220864114270,
	tyre_sport_rgh = 101632939518981,
	tyre_touring_col = 94385215756618,
	tyre_touring_nrm = 107518373324676,
	tyre_touring_rgh = 139265639370056,
	v000 = 96774947775061,
	v015 = 111380218761763,
	v025 = 81561386036113,
	v035 = 84552599674376,
	v045 = 88362276336030,
	v055 = 88044628865338,
	v070 = 96824295680758,
	v085 = 121358281875180,
	v100 = 121944280172600,
}
-- <<< IDS

Rims3.ROWS, Rims3.DESIGNS, Rims3.IDS = ROWS, DESIGNS, IDS

function Rims3.get(id: string)
	local row = ROWS[id]
	assert(row, "no row for " .. id)
	local out = table.clone(row)
	if row.mode == "own" then
		return out
	end
	for name, d in DESIGNS do
		if row.design == name or (not row.design and table.find(d.cars, id)) then
			out.design, out.look = name, d
			if d.cars[1] == id then
				out.ratio = d.ratio
			end
			local lock = d.bolts <= 1
			if lock ~= (row.lock == true) then
				warn(string.format("%s: the row says %s, the design %s has %s", id, if row.lock then "centre lock" else "bolts", name, if lock then "a centre lock" else d.bolts .. " bolts"))
			end
		end
	end
	return out
end

function Rims3.missing(): string
	local out = {}
	for id, row in ROWS do
		if row.mode ~= "own" and not Rims3.get(id).look then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return #out .. " cars without a design: " .. table.concat(out, ", ")
end

return Rims3
