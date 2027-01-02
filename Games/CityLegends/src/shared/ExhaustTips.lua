-- Exhaust tips for the flames and smoke (owner, 2026-11-21: "add exhaust flames and exhaust smoke for super cars and
-- only 5 cars for hyper cars, which is the 4 aventador and 1 revuelto", "find the exact exhaust area for it").
-- Measured from each car's own model file (imports/.../*.glb, rear view renders, the openings picked by eye, depth from
-- the mesh): { across, up, in } as a share of the car's LENGTH, from the middle of its width, its lowest point (tyre
-- bottom) and its rear-most point. Driving turns them into root space from the skin's own box, so they follow any scale.
-- Cars with no row here (no model file: Murcielago LP640 uses the LP650 roadster's file) get no flames.
-- (21 Nov, PC) every row checked in Studio with a marker at each tip, straight from behind: 19 right, 5 re-measured from
-- the car's own mesh in CarModels (loose round pieces low at the rear; tools/exhaust/ExhaustCheck.luau).
local Cars = require(script.Parent.Cars)
local FlameRule = require(script.Parent.FlameRule)

local ExhaustTips = {}

ExhaustTips.CARS = {
	bentz_cla45 = { { -0.1326, 0.0629, 0.0227 }, { -0.1171, 0.0644, 0.0146 }, { 0.1171, 0.0644, 0.0145 }, { 0.1326, 0.0629, 0.0227 } },
	-- (28 Dec: every car that can have a Flame Tune; tools/exhaust/tips_offline.py, each point looked at)
	astin_dbx = { { -0.1554, 0.0994, 0.0508 }, { -0.1319, 0.0995, 0.0366 }, { 0.1319, 0.0995, 0.0365 }, { 0.1554, 0.0994, 0.0508 } },
	bentlee_contgt = { { -0.1147, 0.0811, 0.0236 }, { 0.1150, 0.0811, 0.0240 } },
	bentz_cls63s = { { -0.1367, 0.0698, 0.0236 }, { -0.1104, 0.0691, 0.0125 }, { 0.1091, 0.0691, 0.0125 }, { 0.1353, 0.0698, 0.0236 } },
	bentz_g63 = { { -0.1964, 0.0625, 0.3869, -1 }, { -0.1964, 0.0625, 0.4169, -1 }, { 0.1964, 0.0625, 0.3869, 1 }, { 0.1964, 0.0625, 0.4169, 1 } }, -- pipes out of the SIDE in front of the rear wheels: 4th value -1 = left, 1 = right
	bentz_sl65bs = { { -0.1240, 0.0552, 0.0323 }, { -0.1040, 0.0555, 0.0293 }, { 0.1040, 0.0555, 0.0293 }, { 0.1240, 0.0552, 0.0323 } },
	bnw_330i_g20 = { { -0.1159, 0.0658, 0.0200 }, { 0.1183, 0.0658, 0.0200 } },
	bnw_m3_e92 = { { -0.0697, 0.0734, 0.0083 }, { -0.0514, 0.0734, 0.0063 }, { 0.0514, 0.0734, 0.0063 }, { 0.0697, 0.0734, 0.0083 } },
	bnw_m3_f80 = { { -0.0777, 0.0705, 0.0073 }, { -0.0562, 0.0705, 0.0073 }, { 0.0562, 0.0705, 0.0073 }, { 0.0777, 0.0705, 0.0073 } },
	bnw_m4_f82 = { { -0.0775, 0.0658, 0.0119 }, { -0.0563, 0.0661, 0.0090 }, { 0.0563, 0.0661, 0.0090 }, { 0.0776, 0.0659, 0.0120 } },
	bnw_m5_e60 = { { -0.1126, 0.0546, 0.0130 }, { -0.0940, 0.0541, 0.0110 }, { 0.0940, 0.0537, 0.0110 }, { 0.1126, 0.0545, 0.0130 } },
	bnw_m5_f90 = { { -0.1176, 0.0672, 0.0193 }, { -0.0977, 0.0674, 0.0151 }, { 0.0976, 0.0674, 0.0152 }, { 0.1177, 0.0672, 0.0193 } },
	bugotti_chiron = { { -0.0340, 0.0666, 0.0309 }, { -0.0157, 0.0667, 0.0103 }, { 0.0157, 0.0667, 0.0103 }, { 0.0340, 0.0666, 0.0309 } }, -- the four in the middle; two small ones under them left out
	bugotti_chiron_pursport = { { -0.0344, 0.0625, 0.0402 }, { -0.0132, 0.0625, 0.0094 }, { 0.0132, 0.0625, 0.0094 }, { 0.0344, 0.0625, 0.0402 } }, -- the four in the middle; two small ones beside them left out
	bugotti_chiron_supersport = { { -0.0912, 0.0863, 0.0017 }, { -0.0912, 0.0639, 0.0017 }, { 0.0911, 0.0639, 0.0017 }, { 0.0912, 0.0863, 0.0017 } },
	dearb_focus_rs = { { -0.0913, 0.0714, 0.0210 }, { 0.0913, 0.0713, 0.0210 } },
	lambrini_urusp = { { -0.1599, 0.0615, 0.0660 }, { -0.1367, 0.0627, 0.0486 }, { 0.1367, 0.0627, 0.0486 }, { 0.1599, 0.0615, 0.0660 } },
	lexis_lfa = { { -0.0150, 0.0723, 0.0059 }, { 0.0150, 0.0723, 0.0059 }, { 0.0000, 0.0544, 0.0087 } },
	lexis_lfa_circuit = { { -0.0150, 0.0733, 0.0059 }, { 0.0150, 0.0733, 0.0059 }, { 0.0000, 0.0555, 0.0086 } },
	lexis_lx570 = { { -0.0919, 0.0724, 0.0195 } },
	nisun_350z = { { -0.0919, 0.0624, 0.0153 }, { 0.0919, 0.0624, 0.0153 } },
	nisun_gtr = { { -0.1518, 0.0770, 0.0275 }, { -0.1215, 0.0748, 0.0192 }, { 0.1217, 0.0747, 0.0192 }, { 0.1518, 0.0770, 0.0275 } }, -- also the R35 Zenith (same body)
	nisun_r34 = { { -0.0985, 0.0764, 0.0042 }, { -0.0754, 0.0764, 0.0042 } },
	pleiad_gc8 = { { -0.0797, 0.0582, 0.0141 } },
	pleiad_gdb = { { -0.0803, 0.0699, 0.0102 } },
	pleiad_zc6 = { { -0.1049, 0.0665, 0.0260 }, { 0.1049, 0.0665, 0.0260 } },
	ronin_cp9a = { { -0.1078, 0.0837, 0.0172 } },
	ronin_cp9a_champ = { { -0.1143, 0.0808, 0.0140 } },
	ronin_ct9a = { { 0.1090, 0.0611, 0.0195 } },
	ronin_cz4a = { { -0.0923, 0.0709, 0.0173 }, { 0.0923, 0.0709, 0.0173 } },
	toyoka_ae86 = { { -0.1043, 0.0690, 0.0171 } },
	toyoka_chaser = { { -0.0875, 0.0439, 0.0028 } },
	toyoka_supra_mk4 = { { -0.1171, 0.0701, 0.0104 } },
	audy_r8 = { { -0.1564, 0.0781, 0.0249 }, { -0.1394, 0.0798, 0.0249 }, { 0.1434, 0.0797, 0.0249 }, { 0.1606, 0.0782, 0.0249 } },
	audy_r8_4s = { { -0.1620, 0.0654, 0.0212 }, { -0.1378, 0.0650, 0.0121 }, { 0.1403, 0.0650, 0.0121 }, { 0.1648, 0.0654, 0.0212 } },
	audy_r8_lw = { { -0.1510, 0.0800, 0.0284 }, { 0.1546, 0.0800, 0.0284 } },
	bentz_sls = { { -0.1376, 0.0754, 0.0312 }, { -0.1086, 0.0754, 0.0248 }, { 0.1086, 0.0754, 0.0248 }, { 0.1376, 0.0754, 0.0312 } }, -- (21 Nov, measured in Studio from the mesh: the old row was the centre fog lamp)
	ferrara_458speciale = { { -0.0718, 0.0852, 0.0057 }, { 0.0718, 0.0852, 0.0057 } }, -- (21 Nov, measured: was 7 cm low)
	ferrara_458spider = { { -0.0255, 0.0749, 0.0004 }, { 0, 0.0749, 0 }, { 0.0255, 0.0749, 0.0004 } },
	ferrara_599 = { { -0.1356, 0.0742, 0.0266 }, { -0.1152, 0.0755, 0.0204 }, { 0.1152, 0.0755, 0.0204 }, { 0.1356, 0.0742, 0.0266 } }, -- (21 Nov, measured: was 3 cm low)
	ferrara_california = { { -0.156, 0.0892, 0.0239 }, { -0.156, 0.0669, 0.0231 }, { 0.156, 0.0892, 0.0231 }, { 0.156, 0.0669, 0.0239 } },
	lambrini_countach = { { -0.0818, 0.0881, 0 }, { -0.0638, 0.0881, 0 }, { 0.0638, 0.0881, 0 }, { 0.0818, 0.0881, 0 } },
	lambrini_huracan = { { -0.0785, 0.1277, 0.0083 }, { 0.0785, 0.1277, 0.0083 } },
	lambrini_lp560 = { { -0.1509, 0.0842, 0.0144 }, { -0.1255, 0.0864, 0.0095 }, { 0.1255, 0.0864, 0.0095 }, { 0.1510, 0.0845, 0.0144 } },
	lambrini_lp570 = { { -0.15, 0.094, 0.0184 }, { -0.1255, 0.094, 0.012 }, { 0.1255, 0.094, 0.012 }, { 0.15, 0.094, 0.0184 } }, -- (21 Nov, measured: the old row was the centre fog lamp)
	lambrini_lp640 = { { 0, 0.0947, 0.0042 } },
	lambrini_lp670 = { { 0, 0.0835, 0.0042 } },
	lambrini_lp700 = { { -0.0293, 0.0670, 0.0176 }, { -0.0100, 0.0669, 0.0177 }, { 0.0100, 0.0670, 0.0178 }, { 0.0293, 0.0670, 0.0177 } },
	lambrini_lp750 = { { -0.0287, 0.057, 0.0348 }, { -0.0099, 0.057, 0.0348 }, { 0.0099, 0.057, 0.0348 }, { 0.0287, 0.057, 0.0348 } },
	lambrini_performante = { { -0.0786, 0.1248, 0.0053 }, { 0.0786, 0.1248, 0.0053 } },
	lambrini_revuelto = { { -0.0422, 0.1599, 0.0277 }, { -0.0241, 0.1599, 0.0277 }, { 0.0241, 0.1599, 0.0277 }, { 0.0422, 0.1599, 0.0277 } },
	lambrini_sterrato = { { -0.0784, 0.1327, 0.0085 }, { 0.0784, 0.1327, 0.0085 } },
	lambrini_sto = { { -0.0780, 0.1268, 0.0118 }, { 0.0781, 0.1268, 0.0118 } },
	lambrini_svj = { { -0.0569, 0.1213, 0.0251 }, { 0.0569, 0.1213, 0.0251 } },
	lambrini_svj63 = { { -0.0569, 0.1218, 0.0220 }, { 0.0569, 0.1218, 0.0220 } },
	mclaran_12c = { { -0.0513, 0.1532, 0.0082 }, { 0.0513, 0.1532, 0.0082 } },
	porsha_gt3 = { { -0.0132, 0.0662, 0.0011 }, { 0.0132, 0.0662, 0.0011 } }, -- (21 Nov, measured: was 8 cm high, 3 cm wide)
	fire_pumper = { { 0.0930, 0.0713, 0.3736, 1 } }, -- (smoke only: FlameRule has no row for these two)
	fire_rescue = { { 0.1144, 0.0738, 0.0535 } },
	fire_ladder = { { 0.0771, 0.0514, 0.4194, 1 } },
}

local function base(id: string): string
	local spec = Cars.get(id) :: any
	return if spec and spec.BaseId then spec.BaseId else id
end

function ExhaustTips.allowed(id: string): boolean
	local b = base(id)
	local spec = Cars.get(b) :: any
	if not spec then
		return false
	end
	-- (owner, 28 Dec: "every jdm car can install a flame tune kit in real life") now every car that can have one in real life
	return FlameRule.can(b, nil)
end

function ExhaustTips.tipsOf(id: string): { { number } }?
	return ExhaustTips.CARS[base(id)]
end

return ExhaustTips
