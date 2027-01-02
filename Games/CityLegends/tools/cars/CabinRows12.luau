-- rows_next12: rows for ROWS in tools/cars/CabinMat35.luau (same helpers: maps(k, n, r, m, c, pic), v(variant, colour, pic)).
-- Order per car: M.cut(car) with UvSplit35c as M.split FIRST, then M.go(car, ids): the rows here never touch a cut piece.
-- pic = OFFLINE picture id (maybe stale): compare with the live part before use. Shared materials only, no uploads.
return function(maps, v) return {
	bnw_m5_e60 = {
		Body_Leather2 = { v("CL_LuxNappa", { 36, 36, 38 }) },
		Body_Leather = { v("CL_LuxNappa", { 36, 36, 38 }) },
		Body_Cabin3 = { v("CL_LuxPile", { 38, 38, 40 }) },
		SteeringWheel_t21 = { v("CL_LuxNappa", { 36, 36, 38 }, "114625238452458") },
		["SteeringWheel_t21.001"] = { v("CL_LuxNappa", { 36, 36, 38 }, "123666697533417") },
		["SteeringWheel_t21.003"] = { v("CL_LuxSatin", { 74, 75, 79 }, "71000990287659") },
	},
	bnw_m3_e92 = {
		Body_CabinCarbon = { v("CL_LuxTwill", { 58, 58, 61 }) },
	},
	lambrini_lp560 = {
		Body_Suede = { v("CL_CabinSuede", { 44, 44, 47 }) },
	},
	bentz_sls = {
	},
	bugotti_chiron_pursport = {
		SteeringWheel_t16 = { v("CL_LuxTwill", { 58, 58, 61 }, "106574091592216") },
	},
	bugotti_chiron_supersport = {
		Body_CUERO = { v("CL_LuxNappa", { 36, 36, 38 }) },
		SteeringWheel_t16 = { v("CL_LuxTwill", { 58, 58, 61 }, "106574091592216") },
	},
	bnw_m5_f90 = {
	},
	bugotti_veyron_sport = {
		SteeringWheel_t15 = { v("CL_LuxNappa", { 36, 36, 38 }, "131885204567166") },
	},
	bugotti_veyron_top = {
		SteeringWheel_t15 = { v("CL_LuxNappa", { 36, 36, 38 }, "131885204567166") },
	},
	audy_r8_4s = {
	},
	audy_r8_lw = {
		Body_Leather = { v("CL_LuxNappa", { 36, 36, 38 }) },
		Body_Suede = { v("CL_CabinSuede", { 44, 44, 47 }) },
		Body_Cabin = { v("CL_CabinHard", { 34, 34, 36 }) },
		SteeringWheel_t17 = { v("CL_CabinHard", { 34, 34, 36 }, "124177915694402") },
		["SteeringWheel_t17.001"] = { v("CL_CabinSuede", { 44, 44, 47 }) },
		["SteeringWheel_t17.002"] = { v("CL_LuxSatin", { 74, 75, 79 }, "116509679065190") },
	},
	lambrini_svj63 = {
	},
} end
