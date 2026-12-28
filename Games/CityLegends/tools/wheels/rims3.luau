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
	-- (28 Dec: the four dealership cars and the M3; sizes from build/wheels4/<car>/<Name>.json, discs and calipers from the same photos)
	bentz_cla45 = { ratio = { 0.733, 0.733 }, tyre = "sport", realF = { 0.235, 0.645 }, realR = { 0.235, 0.645 }, wb = 2.702, disc = "drilled", discSize = { 0.76, 0.72 }, cal = { "4", "1" }, calRGB = { 196, 20, 26 } },
	bentz_cls63s = { ratio = { 0.75, 0.758 }, tyre = "sport", realF = { 0.255, 0.661 }, realR = { 0.285, 0.654 }, wb = 2.874, disc = "drilled", discSize = { 0.78, 0.72 }, cal = { "6", "1" }, calRGB = { 196, 20, 26 } },
	bentz_g63 = { ratio = { 0.669, 0.669 }, tyre = "touring", realF = { 0.275, 0.783 }, realR = { 0.275, 0.783 }, wb = 2.85, disc = "drilled", discSize = { 0.74, 0.66 }, cal = { "6", "1" }, calRGB = { 200, 22, 22 } },
	lexis_lx570 = { ratio = { 0.68, 0.68 }, tyre = "touring", realF = { 0.275, 0.808 }, realR = { 0.275, 0.808 }, wb = 2.85, disc = "plain", discSize = { 0.68, 0.66 }, cal = { "4", "1" }, calRGB = { 120, 122, 126 } },
	bnw_m3_f80 = { ratio = { 0.78, 0.77 }, tyre = "sport", realF = { 0.255, 0.661 }, realR = { 0.275, 0.675 }, wb = 2.812, disc = "drilled", discSize = { 0.73, 0.68 }, cal = { "4", "1" }, calRGB = { 26, 46, 130 } },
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
	lambrini_performante = { ratio = { 0.83, 0.8 }, tyre = "sport", realF = { 0.245, 0.655 }, realR = { 0.305, 0.691 }, wb = 2.62, disc = "ceramic", discSize = { 0.7, 0.65 }, cal = { "6", "4" }, calRGB = { 240, 180, 0 }, lock = true, hide = { "auto" } },
	lambrini_sto = { ratio = { 0.81, 0.79 }, tyre = "cup", realF = { 0.245, 0.655 }, realR = { 0.305, 0.691 }, wb = 2.62, disc = "ceramic", discSize = { 0.67, 0.65 }, cal = { "6", "4" }, calRGB = { 235, 95, 20 }, lock = true },
	lambrini_sterrato = { ratio = { 0.79, 0.78 }, tyre = "terrain", realF = { 0.235, 0.671 }, realR = { 0.285, 0.711 }, wb = 2.63, disc = "ceramic", discSize = { 0.72, 0.68 }, cal = { "6", "4" }, calRGB = { 235, 120, 20 } },
	lambrini_urusp = { ratio = { 0.8, 0.81 }, tyre = "sport", realF = { 0.285, 0.787 }, realR = { 0.325, 0.786 }, wb = 3.003, disc = "ceramic", discSize = { 0.68, 0.63 }, cal = { "6", "6" }, calRGB = { 235, 185, 10 }, brakeIn = { 0.02, 0.03 } }, -- 23 inch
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
	nisun_350z = { ratio = { 0.75, 0.73 }, tyre = "sport", realF = { 0.225, 0.66 }, realR = { 0.245, 0.678 }, wb = 2.65, disc = "plain", discSize = { 0.71, 0.68 }, cal = { "4", "4" }, calRGB = { 190, 120, 40 }, front = "ahead", brakeIn = { 0.02, 0.035 } }, -- the photo gave 0.77 / 0.80, 18 inch on these tyres is 0.75 / 0.73 (so says the design too)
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
	pleiad_gc8 = { mode = "own", ratio = { 0.78, 0.78 }, tyre = "sport", realF = { 0.235, 0.62 }, realR = { 0.235, 0.62 }, wb = 2.52, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "4", "4" }, calRGB = { 200, 25, 25 }, rear = "behind", paint = { how = "tint", rgb = { 231, 210, 139 }, metal = 0.55, rough = 0.45 } }, -- ours is cream (215,200,165): times this = satin gold (195,165,90)
	toyoka_ae86 = { mode = "own", ratio = { 0.67, 0.67 }, tyre = "touring", realF = { 0.185, 0.589 }, realR = { 0.185, 0.589 }, wb = 2.4, disc = "plain", discSize = { 0.7, 0.67 }, cal = { "1", "1" }, calRGB = { 88, 88, 90 }, front = "ahead", bolts = 4, paint = { how = "plain", rgb = { 187, 192, 190 }, metal = 0.85, rough = 0.35 } }, -- ours is painted white: brushed metal. The dark slots and nut holes are pieces or pictures of their own? look first
}

-- DESIGNS >>> (rims3_fill.py)
local DESIGNS: { [string]: any } = {
	Artiglio5 = { cars = { "lambrini_lp640" }, ratio = { 0.78, 0.78 }, bolts = 5, tint = { 21, 21, 23 }, metal = 0.25, rough = 0.25, cap = { 26, 26, 28 }, capInFace = false, bolt = { 38, 38, 41 }, barrel = { 24, 24, 26 } },
	Astin20 = { cars = { "astin_dbx" }, ratio = { 0.82, 0.82 }, bolts = 5, tint = { 93, 95, 102 }, metal = 0.5, rough = 0.36, cap = { 40, 41, 45 }, capInFace = false, bolt = { 22, 22, 24 }, barrel = { 58, 60, 65 } },
	Bentlee10 = { cars = { "bentlee_contgt" }, ratio = { 0.79, 0.79 }, bolts = 5, tint = { 98, 99, 104 }, metal = 0.95, rough = 0.14, cap = { 40, 40, 43 }, capInFace = false, bolt = { 40, 40, 43 }, barrel = { 40, 40, 43 } },
	Bentlee5 = { cars = { "bentlee_bentayga" }, ratio = { 0.78, 0.78 }, bolts = 5, tint = { 186, 185, 183 }, metal = 1, rough = 0.13, cap = { 60, 60, 62 }, capInFace = false, bolt = { 26, 26, 28 }, barrel = { 58, 58, 60 } },
	BentzCla45 = { cars = { "bentz_cla45" }, ratio = { 0.733, 0.733 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzCla45_face", rough = 0.32, cap = { 24, 24, 27 }, capInFace = true, bolt = { 150, 153, 156 }, barrel = { 74, 76, 82 } },
	BentzCls63s = { cars = { "bentz_cls63s" }, ratio = { 0.75, 0.758 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzCls63s_face", rough = 0.31, cap = { 140, 143, 148 }, capInFace = true, bolt = { 176, 180, 180 }, barrel = { 84, 84, 88 } },
	BentzDisc24 = { cars = { "bentz_gls" }, ratio = { 0.765, 0.765 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzDisc24_face", rough = 0.1, cap = { 238, 239, 242 }, capInFace = true, bolt = { 90, 90, 92 }, barrel = { 236, 237, 241 } },
	BentzG63 = { cars = { "bentz_g63" }, ratio = { 0.669, 0.669 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzG63_face", rough = 0.29, cap = { 196, 198, 200 }, capInFace = true, bolt = { 190, 192, 194 }, barrel = { 120, 123, 128 } },
	BentzTulip34 = { cars = { "bentz_s680" }, ratio = { 0.79, 0.775 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzTulip34_face", rough = 0.19, cap = { 18, 18, 20 }, capInFace = true, bolt = { 60, 60, 62 }, barrel = { 26, 26, 29 } },
	BentzTwin12 = { cars = { "bentz_sl65bs" }, ratio = { 0.775, 0.77 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzTwin12_face", rough = 0.28, cap = { 18, 18, 21 }, capInFace = true, bolt = { 60, 60, 62 }, barrel = { 48, 50, 57 } },
	BentzVee10 = { cars = { "bentz_sls" }, ratio = { 0.77, 0.77 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BentzVee10_face", rough = 0.34, cap = { 18, 18, 20 }, capInFace = true, bolt = { 12, 12, 13 }, barrel = { 30, 30, 33 } },
	Bnw791 = { cars = { "bnw_330i_g20" }, ratio = { 0.78, 0.78 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Bnw791_face", rough = 0.35, cap = { 26, 27, 30 }, capInFace = true, bolt = { 58, 59, 62 }, barrel = { 66, 68, 73 } },
	BnwFlare10 = { cars = { "bnw_m5_e60" }, ratio = { 0.755, 0.76 }, bolts = 5, tint = { 180, 181, 178 }, metal = 0.55, rough = 0.36, cap = { 24, 24, 27 }, capInFace = false, bolt = { 15, 15, 17 }, barrel = { 150, 151, 149 } },
	BnwFork14 = { cars = { "bnw_m5_f90" }, ratio = { 0.775, 0.77 }, bolts = 5, tint = { 190, 163, 132 }, metal = 0.5, rough = 0.42, cap = { 26, 26, 28 }, capInFace = false, bolt = { 17, 16, 16 }, barrel = { 150, 128, 104 } },
	BnwFork16 = { cars = { "bnw_m3_e92" }, ratio = { 0.78, 0.79 }, bolts = 5, tint = { 42, 42, 45 }, metal = 0.4, rough = 0.4, cap = { 22, 22, 25 }, capInFace = false, bolt = { 128, 130, 136 }, barrel = { 42, 42, 45 } },
	BnwM3F80 = { cars = { "bnw_m3_f80" }, ratio = { 0.78, 0.77 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BnwM3F80_face", rough = 0.2, cap = { 20, 20, 22 }, capInFace = true, bolt = { 66, 67, 70 }, barrel = { 26, 26, 28 } },
	BnwTwin10 = { cars = { "bnw_m4_f82" }, ratio = { 0.78, 0.77 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BnwTwin10_face", rough = 0.18, cap = { 20, 20, 22 }, capInFace = true, bolt = { 128, 130, 135 }, barrel = { 26, 26, 28 } },
	BugottiC10 = { cars = { "bugotti_chiron" }, ratio = { 0.82, 0.82 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BugottiC10_face", rough = 0.12, cap = { 15, 15, 17 }, capInFace = true, bolt = { 24, 24, 27 }, barrel = { 22, 22, 24 } },
	BugottiC5 = { cars = { "bugotti_chiron_supersport" }, ratio = { 0.82, 0.82 }, bolts = 5, tint = { 11, 11, 12 }, metal = 0.1, rough = 0.07, cap = { 12, 12, 13 }, capInFace = false, bolt = { 15, 15, 16 }, barrel = { 15, 15, 16 } },
	BugottiP10 = { cars = { "bugotti_chiron_pursport" }, ratio = { 0.82, 0.82 }, bolts = 5, tint = { 40, 41, 45 }, metal = 0.55, rough = 0.16, cap = { 12, 12, 13 }, capInFace = false, bolt = { 26, 26, 28 }, barrel = { 30, 31, 34 } },
	BugottiV10 = { cars = { "bugotti_veyron_top" }, ratio = { 0.78, 0.8 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_BugottiV10_face", rough = 0.15, cap = { 232, 74, 24 }, capInFace = true, bolt = { 200, 201, 205 }, barrel = { 214, 66, 22 } },
	BugottiV12 = { cars = { "bugotti_veyron" }, ratio = { 0.78, 0.8 }, bolts = 0, tint = { 255, 255, 255 }, metal = "mtl_BugottiV12_face", rough = 0.06, cap = { 214, 215, 217 }, capInFace = true, bolt = { 60, 60, 62 }, barrel = { 150, 151, 154 } },
	BugottiV20 = { cars = { "bugotti_veyron_sport" }, ratio = { 0.78, 0.8 }, bolts = 5, tint = { 246, 90, 8 }, metal = 0.05, rough = 0.1, cap = { 246, 90, 8 }, capInFace = false, bolt = { 205, 206, 210 }, barrel = { 228, 80, 8 } },
	Dearb19 = { cars = { "dearb_focus_rs" }, ratio = { 0.8, 0.8 }, bolts = 5, tint = { 47, 48, 51 }, metal = 0.6, rough = 0.29, cap = { 24, 24, 26 }, capInFace = false, bolt = { 196, 198, 202 }, barrel = { 44, 46, 49 } },
	Doppio10 = { cars = { "lambrini_lp570" }, ratio = { 0.8, 0.785 }, bolts = 5, tint = { 114, 116, 115 }, metal = 0.85, rough = 0.22, cap = { 22, 22, 24 }, capInFace = false, bolt = { 66, 62, 59 }, barrel = { 78, 79, 78 } },
	Dunaseven = { cars = { "lambrini_sterrato" }, ratio = { 0.79, 0.78 }, bolts = 5, tint = { 26, 26, 28 }, metal = 0.25, rough = 0.14, cap = { 17, 17, 19 }, capInFace = false, bolt = { 40, 40, 43 }, barrel = { 32, 32, 34 } },
	Elevestar = { cars = { "lambrini_sto" }, ratio = { 0.81, 0.79 }, bolts = 0, tint = { 255, 255, 255 }, metal = "mtl_Elevestar_face", rough = 0.18, cap = { 18, 18, 20 }, capInFace = true, bolt = { 34, 34, 37 }, barrel = { 30, 30, 33 } },
	Enf724 = { cars = { "lambrini_huracan" }, ratio = { 0.82, 0.8 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Enf724_face", rough = 0.21, cap = { 14, 14, 15 }, capInFace = true, bolt = { 38, 38, 40 }, barrel = { 20, 20, 22 } },
	Enf724p = { cars = { "lambrini_performante" }, ratio = { 0.82, 0.8 }, bolts = 0, tint = { 26, 26, 28 }, metal = 0.3, rough = 0.25, cap = { 18, 18, 20 }, capInFace = false, bolt = { 36, 36, 38 }, barrel = { 22, 22, 24 } },
	Enf744 = { cars = { "lambrini_revuelto" }, ratio = { 0.81, 0.81 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Enf744_face", rough = 0.21, cap = { 14, 14, 16 }, capInFace = true, bolt = { 38, 38, 40 }, barrel = { 22, 22, 24 } },
	Enf834 = { cars = { "lambrini_lp700" }, ratio = { 0.76, 0.78 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Enf834_face", rough = 0.15, cap = { 14, 14, 16 }, capInFace = true, bolt = { 30, 30, 32 }, barrel = { 20, 20, 22 } },
	Enf834x = { cars = { "lambrini_svj" }, ratio = { 0.82, 0.8 }, bolts = 0, tint = { 30, 30, 32 }, metal = 0.3, rough = 0.2, cap = { 18, 18, 20 }, capInFace = false, bolt = { 40, 40, 42 }, barrel = { 24, 24, 26 } },
	Enf834x63 = { cars = { "lambrini_svj63" }, ratio = { 0.82, 0.8 }, bolts = 0, tint = { 82, 83, 87 }, metal = 0.5, rough = 0.33, cap = { 18, 18, 20 }, capInFace = false, bolt = { 196, 20, 26 }, barrel = { 24, 24, 26 } },
	Enfbravap = { cars = { "lambrini_urusp" }, ratio = { 0.8, 0.81 }, bolts = 5, tint = { 16, 16, 18 }, metal = 0.15, rough = 0.1, cap = { 14, 14, 16 }, capInFace = false, bolt = { 52, 52, 56 }, barrel = { 20, 20, 22 } },
	Enfclassico = { cars = { "lambrini_countach" }, ratio = { 0.69, 0.67 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Enfclassico_face", rough = 0.36, cap = { 205, 208, 213 }, capInFace = true, bolt = { 222, 225, 230 }, barrel = { 205, 206, 203 } },
	Gabel20 = { cars = { "audy_r8_4s" }, ratio = { 0.82, 0.785 }, bolts = 5, tint = { 21, 21, 23 }, metal = 0.3, rough = 0.15, cap = { 24, 24, 26 }, capInFace = false, bolt = { 52, 53, 56 }, barrel = { 24, 24, 26 } },
	Grigiofork = { cars = { "ferrara_599" }, ratio = { 0.82, 0.78 }, bolts = 5, tint = { 149, 150, 154 }, metal = 0.6, rough = 0.32, cap = { 236, 190, 10 }, capInFace = false, bolt = { 150, 149, 147 }, barrel = { 122, 123, 126 } },
	Gruppe20 = { cars = { "audy_r8_lw" }, ratio = { 0.8, 0.785 }, bolts = 5, tint = { 134, 134, 130 }, metal = 0.55, rough = 0.38, cap = { 140, 140, 136 }, capInFace = false, bolt = { 104, 104, 101 }, barrel = { 116, 117, 114 } },
	Knick10 = { cars = { "audy_r8" }, ratio = { 0.8, 0.785 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Knick10_face", rough = 0.32, cap = { 134, 141, 150 }, capInFace = true, bolt = { 124, 131, 140 }, barrel = { 112, 117, 123 } },
	Lamadoppia = { cars = { "ferrara_458speciale" }, ratio = { 0.82, 0.81 }, bolts = 5, tint = { 124, 125, 126 }, metal = 0.6, rough = 0.35, cap = { 240, 190, 8 }, capInFace = false, bolt = { 128, 128, 132 }, barrel = { 96, 97, 99 } },
	Lexis20 = { cars = { "lexis_lfa" }, ratio = { 0.783, 0.786 }, bolts = 5, tint = { 112, 113, 116 }, metal = 0.8, rough = 0.27, cap = { 22, 22, 24 }, capInFace = false, bolt = { 205, 206, 210 }, barrel = { 58, 59, 61 } },
	Lexis20C = { cars = { "lexis_lfa_circuit" }, ratio = { 0.783, 0.786 }, bolts = 5, tint = { 104, 106, 111 }, metal = 0.7, rough = 0.34, cap = { 22, 22, 24 }, capInFace = false, bolt = { 118, 120, 125 }, barrel = { 84, 86, 90 } },
	LexisLx570 = { cars = { "lexis_lx570" }, ratio = { 0.68, 0.68 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_LexisLx570_face", rough = 0.29, cap = { 70, 71, 76 }, capInFace = true, bolt = { 60, 60, 62 }, barrel = { 52, 54, 60 } },
	Loopfive = { cars = { "mclaran_12c" }, ratio = { 0.83, 0.82 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Loopfive_face", rough = 0.32, cap = { 20, 20, 22 }, capInFace = true, bolt = { 38, 38, 41 }, barrel = { 74, 74, 78 } },
	Maglia20 = { cars = { "lambrini_lp560" }, ratio = { 0.8, 0.785 }, bolts = 5, tint = { 160, 162, 169 }, metal = 0.85, rough = 0.22, cap = { 22, 22, 24 }, capInFace = false, bolt = { 38, 38, 41 }, barrel = { 116, 118, 124 } },
	Nisun34 = { cars = { "nisun_r34" }, ratio = { 0.753, 0.753 }, bolts = 5, tint = { 173, 170, 163 }, metal = 0.5, rough = 0.36, cap = { 24, 24, 26 }, capInFace = false, bolt = { 168, 163, 154 }, barrel = { 74, 71, 67 } },
	Nisun35 = { cars = { "nisun_gtr" }, ratio = { 0.763, 0.767 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Nisun35_face", rough = 0.22, cap = { 122, 125, 132 }, capInFace = true, bolt = { 172, 173, 176 }, barrel = { 38, 39, 42 } },
	Nisun350 = { cars = { "nisun_350z" }, ratio = { 0.75, 0.73 }, bolts = 5, tint = { 185, 187, 190 }, metal = 0.75, rough = 0.3, cap = { 150, 152, 156 }, capInFace = false, bolt = { 165, 167, 170 }, barrel = { 120, 121, 124 } },
	Rete15 = { cars = { "lambrini_lp750" }, ratio = { 0.82, 0.8 }, bolts = 0, tint = { 21, 21, 23 }, metal = 0.25, rough = 0.27, cap = { 30, 29, 29 }, capInFace = false, bolt = { 186, 136, 66 }, barrel = { 24, 24, 26 } },
	Stellaridge = { cars = { "ferrara_458spider" }, ratio = { 0.81, 0.79 }, bolts = 5, tint = { 188, 190, 194 }, metal = 0.55, rough = 0.37, cap = { 240, 190, 8 }, capInFace = false, bolt = { 226, 227, 230 }, barrel = { 150, 152, 156 } },
	Tasca10 = { cars = { "lambrini_lp670" }, ratio = { 0.78, 0.78 }, bolts = 5, tint = { 102, 102, 104 }, metal = 0.9, rough = 0.15, cap = { 26, 26, 28 }, capInFace = false, bolt = { 100, 100, 104 }, barrel = { 24, 24, 26 } },
	Toyoka16 = { cars = { "toyoka_chaser" }, ratio = { 0.698, 0.699 }, bolts = 5, tint = { 190, 192, 196 }, metal = 0.5, rough = 0.36, cap = { 178, 180, 184 }, capInFace = false, bolt = { 196, 198, 202 }, barrel = { 205, 207, 211 } },
	Toyoka17 = { cars = { "toyoka_supra_mk4" }, ratio = { 0.726, 0.734 }, bolts = 5, tint = { 186, 188, 192 }, metal = 0.5, rough = 0.36, cap = { 178, 180, 184 }, capInFace = false, bolt = { 150, 151, 154 }, barrel = { 200, 202, 206 } },
	Vcoast10 = { cars = { "ferrara_california" }, ratio = { 0.8, 0.78 }, bolts = 5, tint = { 255, 255, 255 }, metal = "mtl_Vcoast10_face", rough = 0.29, cap = { 240, 190, 8 }, capInFace = true, bolt = { 170, 171, 174 }, barrel = { 104, 104, 107 } },
	Zentra10 = { cars = { "porsha_gt3" }, ratio = { 0.8, 0.8 }, bolts = 0, tint = { 36, 36, 38 }, metal = 0.5, rough = 0.27, cap = { 18, 18, 20 }, capInFace = false, bolt = { 30, 30, 33 }, barrel = { 28, 28, 30 } },
}
-- <<< DESIGNS

-- IDS >>> (rims3_fill.py)
local IDS: { [string]: number } = {
	ao_Artiglio5_barrel = 105454855967712,
	ao_Artiglio5_face = 137148854619094,
	ao_Astin20_barrel = 82829155944995,
	ao_Astin20_face = 110474558254794,
	ao_Bentlee10_barrel = 108462095854825,
	ao_Bentlee10_face = 133727704062164,
	ao_Bentlee5_barrel = 133291130503647,
	ao_Bentlee5_face = 86294717551264,
	ao_BentzCla45_barrel = 136304835169725,
	ao_BentzCla45_face = 127328142587745,
	ao_BentzCls63s_barrel = 86303974118321,
	ao_BentzCls63s_face = 124208488386778,
	ao_BentzDisc24_barrel = 79125781711366,
	ao_BentzDisc24_face = 129364340585783,
	ao_BentzG63_barrel = 138011676277007,
	ao_BentzG63_face = 79380034579195,
	ao_BentzTulip34_barrel = 130463462882751,
	ao_BentzTulip34_face = 138278198786297,
	ao_BentzTwin12_barrel = 105230782747249,
	ao_BentzTwin12_face = 125939021348436,
	ao_BentzVee10_barrel = 75405960461924,
	ao_BentzVee10_face = 104755302713620,
	ao_Bnw791_barrel = 125365453767797,
	ao_Bnw791_face = 108208872499013,
	ao_BnwFlare10_barrel = 79674888405505,
	ao_BnwFlare10_face = 116216885533979,
	ao_BnwFork14_barrel = 72551704552867,
	ao_BnwFork14_face = 103566248991104,
	ao_BnwFork16_barrel = 82678307693145,
	ao_BnwFork16_face = 128702559855217,
	ao_BnwM3F80_barrel = 77936189511463,
	ao_BnwM3F80_face = 134012077516436,
	ao_BnwTwin10_barrel = 77244864655060,
	ao_BnwTwin10_face = 109266783208842,
	ao_BugottiC10_barrel = 125367131882226,
	ao_BugottiC10_face = 105837969041462,
	ao_BugottiC5_barrel = 83091961174903,
	ao_BugottiC5_face = 140601210904276,
	ao_BugottiP10_barrel = 139823624886439,
	ao_BugottiP10_face = 107741859852177,
	ao_BugottiV10_barrel = 73723873981206,
	ao_BugottiV10_face = 135577722776167,
	ao_BugottiV12_barrel = 72423624504517,
	ao_BugottiV12_face = 125422037443023,
	ao_BugottiV20_barrel = 108476233299449,
	ao_BugottiV20_face = 115122212493812,
	ao_Dearb19_barrel = 75646493858991,
	ao_Dearb19_face = 87680953674287,
	ao_Doppio10_barrel = 80596994987868,
	ao_Doppio10_face = 91525001265816,
	ao_Dunaseven_barrel = 84967543435124,
	ao_Dunaseven_face = 88460981784061,
	ao_Elevestar_barrel = 136788353726535,
	ao_Elevestar_face = 134239334165164,
	ao_Enf724_barrel = 90218563958060,
	ao_Enf724_face = 80461206556302,
	ao_Enf724p_barrel = 94681129639802,
	ao_Enf724p_face = 130428764032832,
	ao_Enf744_barrel = 70436803634604,
	ao_Enf744_face = 123869745602646,
	ao_Enf834_barrel = 123509192467079,
	ao_Enf834_face = 119259230695273,
	ao_Enf834x63_barrel = 106207150348909,
	ao_Enf834x63_face = 102589234183808,
	ao_Enf834x_barrel = 91751758251520,
	ao_Enf834x_face = 80544354654184,
	ao_Enfbravap_barrel = 109452865580466,
	ao_Enfbravap_face = 109521798590453,
	ao_Enfclassico_barrel = 108537549247429,
	ao_Enfclassico_face = 84893693078933,
	ao_Gabel20_barrel = 122639773407533,
	ao_Gabel20_face = 100080036720661,
	ao_Grigiofork_barrel = 127141011430052,
	ao_Grigiofork_face = 95877965252236,
	ao_Gruppe20_barrel = 78316052064672,
	ao_Gruppe20_face = 70752308019416,
	ao_Knick10_barrel = 94690771903857,
	ao_Knick10_face = 101371997505023,
	ao_Lamadoppia_barrel = 76724594573474,
	ao_Lamadoppia_face = 106333242840355,
	ao_Lexis20C_barrel = 78768062645950,
	ao_Lexis20C_face = 91526233304469,
	ao_Lexis20_barrel = 86056961595298,
	ao_Lexis20_face = 101071827724418,
	ao_LexisLx570_barrel = 84095518870909,
	ao_LexisLx570_face = 113274967571809,
	ao_Loopfive_barrel = 110036730994679,
	ao_Loopfive_face = 95951057090488,
	ao_Maglia20_barrel = 81155344947856,
	ao_Maglia20_face = 108800925006786,
	ao_Nisun34_barrel = 80860128384697,
	ao_Nisun34_face = 119525763476897,
	ao_Nisun350_barrel = 112816447276715,
	ao_Nisun350_face = 127700172517369,
	ao_Nisun35_barrel = 124188209379011,
	ao_Nisun35_face = 119650571440688,
	ao_Rete15_barrel = 98482473265692,
	ao_Rete15_face = 118411866723633,
	ao_Stellaridge_barrel = 105472649467812,
	ao_Stellaridge_face = 88625525526808,
	ao_Tasca10_barrel = 103647969867283,
	ao_Tasca10_face = 138239421141647,
	ao_Toyoka16_barrel = 107436678197706,
	ao_Toyoka16_face = 123667256765592,
	ao_Toyoka17_barrel = 123415259095532,
	ao_Toyoka17_face = 97969127534887,
	ao_Vcoast10_barrel = 74463866863210,
	ao_Vcoast10_face = 115424375253679,
	ao_Zentra10_barrel = 120686612532007,
	ao_Zentra10_face = 97152106208456,
	ao_caliperA = 94057656293009,
	ao_caliperB = 88481487746640,
	blur_Artiglio5 = 106324389764785,
	blur_Astin20 = 82201523281093,
	blur_Bentlee10 = 72131323897548,
	blur_Bentlee5 = 120243108645835,
	blur_BentzCla45 = 100587154402798,
	blur_BentzCls63s = 103508051847086,
	blur_BentzDisc24 = 106288951822714,
	blur_BentzG63 = 136936806050534,
	blur_BentzTulip34 = 96254800187680,
	blur_BentzTwin12 = 104699424632683,
	blur_BentzVee10 = 122143538824334,
	blur_Bnw791 = 82778156175243,
	blur_BnwFlare10 = 118528516145725,
	blur_BnwFork14 = 121727789897115,
	blur_BnwFork16 = 88225039998066,
	blur_BnwM3F80 = 139420289774047,
	blur_BnwTwin10 = 124964682710642,
	blur_BugottiC10 = 140205852618381,
	blur_BugottiC5 = 73499191582026,
	blur_BugottiP10 = 86804208265684,
	blur_BugottiV10 = 127223778116681,
	blur_BugottiV12 = 104788295129096,
	blur_BugottiV20 = 102292921556076,
	blur_Dearb19 = 95351236646584,
	blur_Doppio10 = 135597645140749,
	blur_Dunaseven = 129436181720306,
	blur_Elevestar = 128010956202830,
	blur_Enf724 = 109221546158701,
	blur_Enf724p = 127125767943774,
	blur_Enf744 = 90315368885492,
	blur_Enf834 = 83521346149128,
	blur_Enf834x = 96780464490736,
	blur_Enf834x63 = 123965783855922,
	blur_Enfbravap = 102144446751245,
	blur_Enfclassico = 115632363438262,
	blur_Gabel20 = 112054248640574,
	blur_Grigiofork = 81468210426533,
	blur_Gruppe20 = 127076982113542,
	blur_Knick10 = 95428163849174,
	blur_Lamadoppia = 137291489750759,
	blur_Lexis20 = 126380336042146,
	blur_Lexis20C = 90629318841418,
	blur_LexisLx570 = 100159391431545,
	blur_Loopfive = 97962005599840,
	blur_Maglia20 = 102716289633757,
	blur_Nisun34 = 104632829088838,
	blur_Nisun35 = 119324986957369,
	blur_Nisun350 = 72803618694703,
	blur_Rete15 = 114333555601300,
	blur_Stellaridge = 102484667853853,
	blur_Tasca10 = 114301849483594,
	blur_Toyoka16 = 130533499805554,
	blur_Toyoka17 = 135653248941010,
	blur_Vcoast10 = 136120952326131,
	blur_Zentra10 = 81857239701640,
	cal3_col = 93084354414080,
	cal3_mtl = 97689222727511,
	cal3_rgh = 76651251967769,
	disc3_col = 129280478736796,
	disc3_glow = 83846561801191,
	disc3_mtl = 102304820842562,
	disc3_nrm = 131273866557693,
	disc3_rgh = 75802967104162,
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
	mtl_BentzCla45_face = 135674827889945,
	mtl_BentzCls63s_face = 100853937855342,
	mtl_BentzDisc24_face = 96405965413792,
	mtl_BentzG63_face = 84216641672784,
	mtl_BentzTulip34_face = 105973117571934,
	mtl_BentzTwin12_face = 111798170919949,
	mtl_BentzVee10_face = 116089683210957,
	mtl_Bnw791_face = 125778404436022,
	mtl_BnwM3F80_face = 88438960748407,
	mtl_BnwTwin10_face = 127623652802927,
	mtl_BugottiC10_face = 80501138952731,
	mtl_BugottiV10_face = 83068647249165,
	mtl_BugottiV12_face = 96405965413792,
	mtl_Elevestar_face = 94523720662127,
	mtl_Enf724_face = 93259806930107,
	mtl_Enf744_face = 114472678846306,
	mtl_Enf834_face = 104711210554121,
	mtl_Enfclassico_face = 87713287848691,
	mtl_Knick10_face = 110566015007455,
	mtl_LexisLx570_face = 93786113709237,
	mtl_Loopfive_face = 103932883095097,
	mtl_Nisun35_face = 110668203687546,
	mtl_Vcoast10_face = 85361646518543,
	nrm_flat = 107287543019005,
	tyre3_cup_col = 84429029678577,
	tyre3_cup_nrm = 82664791526139,
	tyre3_cup_rgh = 74397374770975,
	tyre3_sport_col = 71332069581540,
	tyre3_sport_nrm = 137728179019839,
	tyre3_sport_rgh = 78005938731338,
	tyre3_terrain_col = 118960430937424,
	tyre3_terrain_nrm = 108512299045753,
	tyre3_terrain_rgh = 125724428417677,
	tyre3_touring_col = 101324279156412,
	tyre3_touring_nrm = 89502946064485,
	tyre3_touring_rgh = 106576315932296,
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
