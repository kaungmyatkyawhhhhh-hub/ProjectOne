-- Where the number plates go on each imported model, front and back (owner, 2026-11-21: "make the license plates in the
-- proper place? Some cars already have an license plate thing"; 2026-12-27: the plate floated in front of the Lamborghini's
-- nose). { up, in, tilt, w, h } with up / in / w / h as a share of the car's LENGTH (up from the ground to the plate's
-- middle, in from that end's outer-most point to the bodywork behind the plate) and tilt in degrees (the face leaning back,
-- + = looking up). EVERY model needs both rows (check: python tools/plates/test_plates.py): the old way without a row, a ray
-- at one height, hit the parts' boxes and not the bodywork. A new car: tools/plates/PlateScan.luau measures the real outline;
-- its fitAll() says whether bodywork cuts a corner off the plate or it hangs in the air (32 of 116 did, 27 Dec).
-- (31 Dec, owner: "there is like license holder place but license plate is somewhere else") the row must be the car's OWN recess:
-- look at the bare rear first. The R34, GC8, LP560 and LP570 had it in the bumper, with our plate on the boot.
local Cars = require(script.Parent.Cars)

local PlateSpots = {}

PlateSpots.CARS = {
	astin_dbx = { rear = { 0.1232, 0.0202, 12.1, 0.0600, 0.0293 }, front = { 0.0792, 0.0105, 0.0, 0.0686, 0.0313 } },
	audy_r8 = { rear = { 0.1360, 0.0200, 17.0, 0.0786, 0.0359 }, front = { 0.0983, 0.0010, 0.0, 0.0786, 0.0359 } },
	audy_r8_4s = { rear = { 0.1263, 0.0209, 15.7, 0.0689, 0.0332 }, front = { 0.0753, 0.0049, 0.0, 0.0784, 0.0358 } },
	audy_r8_lw = { rear = { 0.1377, 0.0199, 17.0, 0.0787, 0.0359 }, front = { 0.0945, 0.0007, 0.0, 0.0787, 0.0359 } },
	bentlee_bentayga = { rear = { 0.1756, 0.0235, 17.0, 0.0604, 0.0300 }, front = { 0.0858, 0.0010, 0.0, 0.0661, 0.0302 } },
	bentlee_contgt = { rear = { 0.1179, 0.0056, 14.8, 0.0630, 0.0288 }, front = { 0.0935, -0.0003, 0.0, 0.0720, 0.0329 } },
	bentz_gls = { rear = { 0.1724, 0.0107, 0.0, 0.0669, 0.0305 }, front = { 0.0997, 0.0013, 0.0, 0.0669, 0.0305 } },
	bentz_s680 = { rear = { 0.1475, 0.0209, 12.1, 0.0565, 0.0273 }, front = { 0.0698, 0.0005, 0.0, 0.0632, 0.0289 } },
	bentz_sl65bs = { rear = { 0.1470, 0.0244, 17.4, 0.0669, 0.0318 }, front = { 0.0819, 0.0010, 0.0, 0.0740, 0.0338 } },
	bentz_sls = { rear = { 0.0926, 0.0109, 0.0, 0.0747, 0.0341 }, front = { 0.0574, 0.0055, 0.0, 0.0747, 0.0341 } },
	bnw_330i_g20 = { rear = { 0.1610, 0.0231, 15.0, 0.0738, 0.0337 }, front = { 0.0944, 0.0000, 0.0, 0.0738, 0.0337 } },
	bnw_m3_e92 = { rear = { 0.1759, 0.0257, 12.1, 0.0940, 0.0293 }, front = { 0.0962, 0.0164, 0.0, 0.0741, 0.0338 } },
	bnw_m3_f80 = { rear = { 0.1685, 0.0240, 4.0, 0.0644, 0.0322 }, front = { 0.0896, 0.0004, 0.0, 0.0744, 0.0340 } },
	bnw_m4_f82 = { rear = { 0.1646, 0.0295, 15.0, 0.0644, 0.0322 }, front = { 0.0894, 0.0004, 0.0, 0.0744, 0.0340 } },
	bnw_m5_e60 = { rear = { 0.1563, 0.0218, 16.0, 0.0720, 0.0329 }, front = { 0.0921, 0.0000, 0.0, 0.0720, 0.0329 } },
	bnw_m5_f90 = { rear = { 0.1569, 0.0246, 13.3, 0.0609, 0.0297 }, front = { 0.0898, 0.0037, 0.0, 0.0692, 0.0316 } },
	bugotti_chiron = { rear = { 0.1151, 0.0284, 4.0, 0.0762, 0.0348 }, front = { 0.0476, 0.0006, 0.0, 0.0762, 0.0348 } },
	bugotti_chiron_pursport = { rear = { 0.1123, 0.0350, 7.0, 0.0703, 0.0321 }, front = { 0.0539, 0.0203, 0.0, 0.0748, 0.0342 } },
	bugotti_chiron_supersport = { rear = { 0.1102, 0.0380, 8.0, 0.0640, 0.0292 }, front = { 0.0524, 0.0065, 0.0, 0.0727, 0.0332 } },
	bugotti_veyron = { rear = { 0.1230, 0.0124, 14.0, 0.0776, 0.0354 }, front = { 0.0432, 0.0032, 0.0, 0.0776, 0.0354 } },
	bugotti_veyron_sport = { rear = { 0.1173, 0.0079, 16.0, 0.0777, 0.0355 }, front = { 0.0485, 0.0015, 0.0, 0.0777, 0.0355 } },
	bugotti_veyron_top = { rear = { 0.1177, 0.0070, 14.0, 0.0777, 0.0355 }, front = { 0.0485, 0.0005, 0.0, 0.0777, 0.0355 } },
	dearb_focus_rs = { rear = { 0.1703, 0.0281, 4.0, 0.0787, 0.0359 }, front = { 0.1135, 0.0084, 0.0, 0.0787, 0.0359 } },
	ferrara_458speciale = { rear = { 0.1230, 0.0084, 15.0, 0.0668, 0.0323 }, front = { 0.0644, 0.0048, 0.0, 0.0761, 0.0348 } },
	ferrara_458spider = { rear = { 0.1180, 0.0084, 19.0, 0.0663, 0.0309 }, front = { 0.0847, -0.0004, 0.0, 0.0766, 0.0350 } },
	ferrara_599 = { rear = { 0.1459, 0.0187, 19.0, 0.0600, 0.0280 }, front = { 0.0673, 0.0089, 0.0, 0.0737, 0.0337 } },
	ferrara_california = { rear = { 0.1258, 0.0177, 14.0, 0.0679, 0.0329 }, front = { 0.0876, 0.0042, 0.0, 0.0759, 0.0347 } },
	lambrini_countach = { rear = { 0.1186, 0.0366, 0.6, 0.0724, 0.0363 }, front = { 0.0812, 0.0005, 0.0, 0.0845, 0.0386 } },
	lambrini_huracan = { rear = { 0.1287, 0.0210, 6.3, 0.0675, 0.0334 }, front = { 0.0774, 0.0038, 0.0, 0.0767, 0.0350 } },
	lambrini_lp560 = { rear = { 0.0875, 0.0156, 0.0, 0.0700, 0.0319 }, front = { 0.0762, 0.0013, 0.0, 0.0793, 0.0362 } },
	lambrini_lp570 = { rear = { 0.0944, 0.0215, 0.0, 0.0695, 0.0317 }, front = { 0.0831, 0.0054, 0.0, 0.0786, 0.0359 } },
	lambrini_lp640 = { rear = { 0.1323, 0.0197, 21.2, 0.0654, 0.0307 }, front = { 0.0690, 0.0004, 0.0, 0.0755, 0.0345 } },
	lambrini_lp670 = { rear = { 0.1216, 0.0284, 23.0, 0.0644, 0.0298 }, front = { 0.0603, 0.0010, 0.0, 0.0737, 0.0337 } },
	lambrini_lp700 = { rear = { 0.1314, 0.0311, 19.3, 0.0639, 0.0303 }, front = { 0.0532, 0.0096, 0.0, 0.0728, 0.0333 } },
	lambrini_lp750 = { rear = { 0.1234, 0.0353, 18.1, 0.0621, 0.0290 }, front = { 0.0428, 0.0024, 0.0, 0.0718, 0.0328 } },
	lambrini_performante = { rear = { 0.0781, 0.0149, 6.3, 0.0665, 0.0332 }, front = { 0.0628, 0.0061, 0.0, 0.0768, 0.0351 } },
	lambrini_revuelto = { rear = { 0.0873, 0.0146, 18.6, 0.0617, 0.0292 }, front = { 0.0484, 0.0103, 0.0, 0.0699, 0.0319 } },
	lambrini_sterrato = { rear = { 0.1331, 0.0203, 7.0, 0.0664, 0.0332 }, front = { 0.0657, 0.0053, 0.0, 0.0767, 0.0351 } },
	lambrini_sto = { rear = { 0.0853, 0.0172, 5.1, 0.0660, 0.0330 }, front = { 0.0696, 0.0044, 0.0, 0.0762, 0.0348 } },
	lambrini_svj = { rear = { 0.0751, 0.0280, -10.4, 0.0618, 0.0304 }, front = { 0.0378, 0.0023, 0.0, 0.0701, 0.0320 } },
	lambrini_svj63 = { rear = { 0.0751, 0.0280, -10.4, 0.0618, 0.0304 }, front = { 0.0351, 0.0030, 0.0, 0.0702, 0.0321 } },
	lambrini_urusp = { rear = { 0.1587, 0.0261, 13.3, 0.0593, 0.0289 }, front = { 0.0864, 0.0013, 0.0, 0.0676, 0.0309 } },
	lexis_lfa = { rear = { 0.1486, 0.0200, 16.3, 0.0671, 0.0321 }, front = { 0.0849, 0.0019, 0.0, 0.0768, 0.0351 } },
	lexis_lfa_circuit = { rear = { 0.1471, 0.0199, 16.3, 0.0669, 0.0320 }, front = { 0.0847, 0.0047, 0.0, 0.0766, 0.0350 } },
	mclaran_12c = { rear = { 0.1116, 0.0053, 15.0, 0.0667, 0.0333 }, front = { 0.0704, 0.0004, 0.0, 0.0770, 0.0352 } },
	nisun_350z = { rear = { 0.1513, 0.0169, 13.0, 0.0807, 0.0368 }, front = { 0.1164, -0.0002, 0.0, 0.0807, 0.0368 } },
	nisun_gtr = { rear = { 0.1362, 0.0108, 11.0, 0.0650, 0.0321 }, front = { 0.0948, 0.0065, -0.6, 0.0650, 0.0325 } },
	nisun_r34 = { rear = { 0.1058, 0.0146, -5.0, 0.0757, 0.0346 }, front = { 0.1091, -0.0003, 0.0, 0.0757, 0.0346 } },
	pleiad_gc8 = { rear = { 0.0878, 0.0109, 6.0, 0.0790, 0.0361 }, front = { 0.1064, -0.0002, 0.0, 0.0790, 0.0361 } },
	pleiad_gdb = { rear = { 0.1069, 0.0052, 9.5, 0.0837, 0.0381 }, front = { 0.1009, -0.0003, 0.0, 0.0777, 0.0355 } },
	pleiad_zc6 = { rear = { 0.1693, 0.0226, 13.0, 0.0819, 0.0374 }, front = { 0.1103, -0.0003, 0.0, 0.0819, 0.0374 } },
	porsha_gt3 = { rear = { 0.1131, 0.0087, 12.1, 0.0671, 0.0327 }, front = { 0.0914, 0.0031, 0.0, 0.0760, 0.0347 } },
	ronin_cp9a = { rear = { 0.1928, 0.0270, 13.0, 0.0796, 0.0363 }, front = { 0.1071, 0.0006, 0.0, 0.0796, 0.0363 } },
	ronin_cp9a_champ = { rear = { 0.1954, 0.0209, 13.0, 0.0797, 0.0364 }, front = { 0.1035, 0.0000, 0.0, 0.0797, 0.0364 } },
	ronin_ct9a = { rear = { 0.0919, 0.0071, 13.0, 0.0816, 0.0371 }, front = { 0.0983, 0.0042, 0.0, 0.0757, 0.0346 } },
	ronin_cz4a = { rear = { 0.0918, 0.0111, 0.0, 0.0681, 0.0326 }, front = { 0.1036, 0.0004, 0.0, 0.0770, 0.0352 } },
	toyoka_ae86 = { rear = { 0.1627, 0.0285, 11.0, 0.0791, 0.0359 }, front = { 0.1198, 0.0002, 0.0, 0.0831, 0.0379 } },
	toyoka_chaser = { rear = { 0.1570, 0.0196, 4.0, 0.0736, 0.0336 }, front = { 0.0919, 0.0045, 0.0, 0.0736, 0.0336 } },
	toyoka_lc300 = { rear = { 0.1898, 0.0205, 3.0, 0.0991, 0.0258 }, front = { 0.1054, 0.0020, 0.0, 0.0991, 0.0258 } },
	toyoka_supra_mk4 = { rear = { 0.1341, 0.0133, 1.1, 0.0675, 0.0337 }, front = { 0.1103, 0.0002, 0.0, 0.0765, 0.0349 } },
	-- (28 Dec 2026) the four new models, worked out from the shape; the G63's spare wheel sticks out, so its rear plate is far in
	bentz_cla45 = { rear = { 0.1660, 0.0290, 21.8, 0.0669, 0.0305 }, front = { 0.0941, 0.0003, 0.0, 0.0669, 0.0305 } },
	bentz_cls63s = { rear = { 0.1610, 0.0259, 8.3, 0.0664, 0.0302 }, front = { 0.0781, 0.0035, 0.0, 0.0664, 0.0302 } },
	bentz_g63 = { rear = { 0.1106, 0.0578, 0.0, 0.0730, 0.0333 }, front = { 0.1335, 0.0000, 0.0, 0.0730, 0.0333 } },
	lexis_lx570 = { rear = { 0.1682, 0.0260, 0.7, 0.0645, 0.0294 }, front = { 0.1211, 0.0025, 0.0, 0.0645, 0.0294 } },
	fire_pumper = { rear = { 0.0969, 0.0217, 0.0, 0.0465, 0.0209 }, front = { 0.0713, 0.0093, 0.0, 0.0465, 0.0209 } },
	fire_rescue = { rear = { 0.0923, 0.0000, 0.0, 0.0517, 0.0231 }, front = { 0.0923, 0.0000, 0.0, 0.0517, 0.0231 } },
	fire_ladder = { rear = { 0.0713, 0.0160, 0.0, 0.0345, 0.0155 }, front = { 0.0666, 0.1062, 0.0, 0.0345, 0.0155 } }, -- (from the cage's front, 0.92 m ahead of the bumper)
	police_hilux = { rear = { 0.1197, 0.0285, 0.0, 0.0573, 0.0256 }, front = { 0.1204, 0.0000, 0.0, 0.0573, 0.0256 } },
	police_mark2 = { rear = { 0.0926, 0.0001, 0.0, 0.0589, 0.0263 }, front = { 0.0825, 0.0000, 0.0, 0.0589, 0.0263 } },
	police_crown = { rear = { 0.1621, 0.0074, 0.0, 0.0575, 0.0257 }, front = { 0.0893, 0.0000, 0.0, 0.0575, 0.0257 } },
} :: { [string]: { rear: { number }?, front: { number }? } }

function PlateSpots.of(id: string): { rear: { number }?, front: { number }? }?
	local m = Cars.modelOf(id)
	local row = PlateSpots.CARS[m] or PlateSpots.CARS[id]
	if not row then
		local spec = Cars.get(id) :: any
		if spec and spec.BaseId then
			row = PlateSpots.CARS[Cars.modelOf(spec.BaseId)] or PlateSpots.CARS[spec.BaseId]
		end
	end
	return row
end

return PlateSpots
