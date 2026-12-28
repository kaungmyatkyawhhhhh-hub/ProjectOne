--[[ Flame tunes per car, from real life (2026-12-28). Sources and limits: City Legends/2026-12-28 Flame tunes - what real cars do.md
EVERY NUMBER HERE IS AN ESTIMATE from the engine type. No source gave rpm, gear or seconds for one of these cars.
  can    true = can take a flame tune | false = no real one found (its numbers are only a fallback)
  how    "map" = software + no catalyst | "kit" = spark plug (and extra fuel) in the tailpipe | "none"
  kind   "one" = one big pop, one big flame | "few" = 2 to 4 | "chain" = anti-lag
  lift   lowest real rpm where lifting off after hard throttle makes a flame
  shift  lowest real rpm for a flame on a full-throttle upshift (nil = none)
  gears  { lowest, highest } gear in which it happens
  heat   seconds of hard driving before the exhaust is hot enough
  wait   seconds until the next flame
  size   0.5 to 1.6 | blue 0 (orange) to 1 (blue)
  src    what is SOURCED: "car" = flames reported on this model or its close relative
         "tool" = a tune tool, or flames / pops, documented for this engine family or tuning route | "est" = nothing found, engine type only
]]
return {
	-- Japanese: all can (owner's rule)
	nisun_350z = { can = true, how = "map", kind = "one", lift = 5200, shift = 6500, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.8, blue = 0.25, src = "tool" }, -- VQ35HR, UpRev: extra fuel before the cut
	toyoka_supra_mk4 = { can = true, how = "map", kind = "one", lift = 4600, shift = 6000, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.4, blue = 0.3, src = "car" }, -- 2JZ-GTE, stand-alone ECU (ProEFI anti-lag car seen)
	nisun_r34 = { can = true, how = "map", kind = "one", lift = 5200, shift = 7000, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.4, blue = 0.35, src = "tool" }, -- RB26, Haltech / Link stand-alone ECU
	nisun_gtr = { can = true, how = "map", kind = "one", lift = 4600, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.4, blue = 0.35, src = "tool" }, -- VR38, EcuTek / Cobb, no-cat Y-pipe
	nisun_gtr_nismo = { can = true, how = "map", kind = "one", lift = 4600, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.5, blue = 0.4, src = "tool" }, -- VR38 Nismo, same tools
	toyoka_chaser = { can = true, how = "map", kind = "one", lift = 4600, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.3, blue = 0.3, src = "tool" }, -- 1JZ-GTE, Link G4X plug-in
	toyoka_ae86 = { can = true, how = "kit", kind = "one", lift = 5800, shift = nil, gears = { 2, 3 }, heat = 16, wait = 8, size = 0.6, blue = 0.15, src = "est" }, -- 4A-GE 1.6: spark-plug kit, or stand-alone ECU
	lexis_lfa = { can = true, how = "map", kind = "one", lift = 6500, shift = 8300, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.9, blue = 0.5, src = "est" }, -- V10, no known flame map: stand-alone ECU + no cats
	lexis_lfa_circuit = { can = true, how = "map", kind = "one", lift = 6500, shift = 8300, gears = { 2, 4 }, heat = 14, wait = 6, size = 1.0, blue = 0.5, src = "est" }, -- as the LFA
	lexis_lx570 = { can = true, how = "kit", kind = "one", lift = 4300, shift = nil, gears = { 2, 3 }, heat = 20, wait = 9, size = 0.7, blue = 0.1, src = "est" }, -- 3UR V8, rare: spark-plug kit
	ronin_cp9a = { can = true, how = "map", kind = "one", lift = 4600, shift = 6300, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.25, src = "tool" }, -- 4G63, anti-lag possible through its air system
	ronin_cp9a_champ = { can = true, how = "map", kind = "chain", lift = 3500, shift = 5800, gears = { 1, 5 }, heat = 6, wait = 3, size = 1.2, blue = 0.2, src = "tool" }, -- 4G63 with a rally anti-lag map
	ronin_ct9a = { can = true, how = "map", kind = "one", lift = 4500, shift = 6000, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.25, src = "tool" }, -- 4G63 MIVEC, ECUFlash
	ronin_cz4a = { can = true, how = "map", kind = "one", lift = 4500, shift = 6000, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.25, src = "car" }, -- 4B11T, EvoScan / TephraX (armed from 3,000 rpm)
	pleiad_gc8 = { can = true, how = "map", kind = "few", lift = 4600, shift = 6500, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.2, src = "est" }, -- EJ22T, stand-alone ECU; anti-lag possible
	pleiad_gdb = { can = true, how = "map", kind = "one", lift = 4300, shift = 5900, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.2, blue = 0.2, src = "tool" }, -- EJ257, Cobb burble map / Carberry
	pleiad_zc6 = { can = true, how = "map", kind = "one", lift = 5500, shift = 6800, gears = { 2, 3 }, heat = 15, wait = 7, size = 0.7, blue = 0.2, src = "car" }, -- FA20, EcuTek (a tuner says he did flames on these)
	-- BMW
	bnw_330i_g20 = { can = true, how = "map", kind = "one", lift = 4000, shift = 5700, gears = { 2, 4 }, heat = 9, wait = 5, size = 0.9, blue = 0.2, src = "tool" }, -- B48, bootmod3 + downpipe
	bnw_m3_e92 = { can = true, how = "map", kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.8, blue = 0.4, src = "est" }, -- S65 V8, custom tune + no cats
	bnw_m3_f80 = { can = true, how = "map", kind = "few", lift = 4300, shift = 6300, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.2, blue = 0.3, src = "tool" }, -- S55, bootmod3 / MHD / EcuTek + downpipes
	bnw_m4_f82 = { can = true, how = "map", kind = "few", lift = 4300, shift = 6400, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.2, blue = 0.3, src = "tool" }, -- S55, the same
	bnw_m5_e60 = { can = true, how = "map", kind = "one", lift = 6000, shift = 7500, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.9, blue = 0.4, src = "est" }, -- S85 V10, custom tune + no cats
	bnw_m5_f90 = { can = true, how = "map", kind = "few", lift = 4200, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.3, blue = 0.3, src = "tool" }, -- S63 V8, Weistec W1 (burble off / mild / aggressive)
	-- Mercedes-AMG
	bentz_cls63s = { can = true, how = "map", kind = "few", lift = 3900, shift = 5600, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.3, blue = 0.2, src = "tool" }, -- M157, tuned CLS 63 pops on lift and downshift
	bentz_cla45 = { can = true, how = "map", kind = "few", lift = 4100, shift = 5800, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.0, blue = 0.2, src = "tool" }, -- M133, VR Tuned pops and bangs flash
	bentz_a45s = { can = true, how = "map", kind = "few", lift = 4300, shift = 6200, gears = { 2, 4 }, heat = 8, wait = 5, size = 1.0, blue = 0.25, src = "tool" }, -- M139, remap (CLA 45 S: pops from mid rpm)
	bentz_g63 = { can = true, how = "map", kind = "one", lift = 3900, shift = 5500, gears = { 2, 3 }, heat = 10, wait = 6, size = 1.2, blue = 0.15, src = "tool" }, -- M157, side pipes, map + downpipes
	bentz_sl65bs = { can = true, how = "map", kind = "one", lift = 3700, shift = 5300, gears = { 2, 3 }, heat = 9, wait = 6, size = 1.4, blue = 0.2, src = "est" }, -- M275 V12 biturbo, custom map
	bentz_sls = { can = true, how = "map", kind = "one", lift = 5600, shift = 7200, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.35, src = "tool" }, -- M159 V8 (seen: a twin-turbo SLS, not this one)
	bentz_gls = { can = false, how = "none", kind = "one", lift = 4200, shift = nil, gears = { 2, 3 }, heat = 14, wait = 9, size = 0.7, blue = 0.1, src = "est" }, -- Maybach GLS 600: no flame tune found
	bentz_s680 = { can = false, how = "none", kind = "one", lift = 4000, shift = nil, gears = { 2, 3 }, heat = 14, wait = 9, size = 0.7, blue = 0.1, src = "est" }, -- Maybach S 680: no flame tune found
	-- Audi, Porsche, McLaren, Bentley, Aston, Ford
	audy_r8 = { can = true, how = "map", kind = "one", lift = 6000, shift = 7800, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4, src = "tool" }, -- 5.2 V10, VR Tuned burble (full race exhaust only)
	audy_r8_lw = { can = true, how = "map", kind = "one", lift = 6000, shift = 7800, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4, src = "tool" }, -- the same
	audy_r8_4s = { can = true, how = "map", kind = "one", lift = 6000, shift = 7800, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4, src = "tool" }, -- the same
	porsha_gt3 = { can = true, how = "map", kind = "one", lift = 6500, shift = 8200, gears = { 2, 4 }, heat = 13, wait = 6, size = 0.9, blue = 0.5, src = "car" }, -- 4.0 flat-6: a valved exhaust is sold for upshift flames
	mclaran_12c = { can = true, how = "map", kind = "one", lift = 5200, shift = 7200, gears = { 2, 5 }, heat = 8, wait = 5, size = 1.6, blue = 0.4, src = "car" }, -- 3.8 V8 turbo, straight exhaust: 6-foot flames, melted a bumper
	bentlee_contgt = { can = true, how = "map", kind = "one", lift = 4000, shift = 5700, gears = { 2, 3 }, heat = 11, wait = 7, size = 1.0, blue = 0.15, src = "tool" }, -- W12, Viezu pops and bangs (off-road only)
	bentlee_bentayga = { can = false, how = "none", kind = "one", lift = 3900, shift = nil, gears = { 2, 3 }, heat = 14, wait = 9, size = 0.7, blue = 0.1, src = "est" }, -- W12 SUV: pops from the exhaust, no flame tune found
	astin_dbx = { can = true, how = "map", kind = "one", lift = 4100, shift = 5700, gears = { 2, 3 }, heat = 10, wait = 6, size = 1.0, blue = 0.2, src = "est" }, -- AMG 4.0 V8, map + downpipes
	dearb_focus_rs = { can = true, how = "map", kind = "few", lift = 4000, shift = 5800, gears = { 2, 4 }, heat = 7, wait = 5, size = 1.0, blue = 0.2, src = "tool" }, -- 2.3 EcoBoost, Cobb / EcuTek + no-cat downpipe
	-- Ferrari
	ferrara_458spider = { can = true, how = "map", kind = "one", lift = 6300, shift = 7800, gears = { 2, 5 }, heat = 12, wait = 5, size = 1.1, blue = 0.5, src = "car" }, -- no cats: big flames on full-throttle upshifts
	ferrara_458speciale = { can = true, how = "map", kind = "one", lift = 6300, shift = 7800, gears = { 2, 5 }, heat = 12, wait = 5, size = 1.2, blue = 0.5, src = "car" }, -- as the 458
	ferrara_599 = { can = true, how = "map", kind = "one", lift = 6000, shift = 7400, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.1, blue = 0.5, src = "est" }, -- F140 V12, no cats + map
	ferrara_california = { can = true, how = "map", kind = "one", lift = 5800, shift = 7200, gears = { 2, 4 }, heat = 14, wait = 6, size = 0.8, blue = 0.4, src = "est" }, -- 4.3 V8, no cats + map
	-- Lamborghini
	lambrini_countach = { can = true, how = "kit", kind = "one", lift = 5000, shift = nil, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.1, src = "est" }, -- 5.2 V12, no ECU to map: kit, or rich carburettors
	lambrini_lp640 = { can = true, how = "map", kind = "one", lift = 5500, shift = 7100, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.2, blue = 0.15, src = "car" }, -- Murcielago, no cats: yellow flames on lift and downshift
	lambrini_lp670 = { can = true, how = "map", kind = "one", lift = 5500, shift = 7100, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.3, blue = 0.15, src = "car" }, -- as the LP640
	lambrini_lp560 = { can = true, how = "map", kind = "one", lift = 6000, shift = 7500, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.6, src = "car" }, -- Gallardo, bypass pipes: blue flames on shifts
	lambrini_lp570 = { can = true, how = "map", kind = "one", lift = 6000, shift = 7500, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.1, blue = 0.6, src = "car" }, -- as the LP560
	lambrini_huracan = { can = true, how = "map", kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.1, blue = 0.45, src = "tool" }, -- 5.2 V10, VR Tuned / Motec M1
	lambrini_performante = { can = true, how = "map", kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.2, blue = 0.45, src = "tool" }, -- the same
	lambrini_sto = { can = true, how = "map", kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 12, wait = 5, size = 1.2, blue = 0.45, src = "tool" }, -- the same
	lambrini_sterrato = { can = true, how = "map", kind = "one", lift = 6000, shift = 7600, gears = { 2, 4 }, heat = 13, wait = 6, size = 1.0, blue = 0.4, src = "tool" }, -- the same
	lambrini_lp700 = { can = true, how = "map", kind = "one", lift = 5800, shift = 7500, gears = { 1, 5 }, heat = 10, wait = 5, size = 1.5, blue = 0.4, src = "car" }, -- Aventador V12, VR Tuned + Capristo exhaust
	lambrini_lp750 = { can = true, how = "map", kind = "one", lift = 5800, shift = 7500, gears = { 1, 5 }, heat = 10, wait = 5, size = 1.5, blue = 0.4, src = "car" }, -- as the LP700
	lambrini_svj = { can = true, how = "map", kind = "one", lift = 5800, shift = 7600, gears = { 1, 5 }, heat = 9, wait = 5, size = 1.6, blue = 0.45, src = "car" }, -- flames at a launch when warm; F1 straight pipes
	lambrini_svj63 = { can = true, how = "map", kind = "one", lift = 5800, shift = 7600, gears = { 1, 5 }, heat = 9, wait = 5, size = 1.6, blue = 0.45, src = "car" }, -- as the SVJ
	lambrini_revuelto = { can = true, how = "map", kind = "one", lift = 6500, shift = 8500, gears = { 2, 5 }, heat = 11, wait = 5, size = 1.4, blue = 0.45, src = "car" }, -- V12 hybrid, Gintani exhaust: flames on the dyno
	lambrini_urusp = { can = true, how = "map", kind = "few", lift = 4200, shift = 5900, gears = { 2, 4 }, heat = 9, wait = 5, size = 1.2, blue = 0.25, src = "tool" }, -- 4.0 V8 turbo, Unitronic downpipes + map
	-- Bugatti
	bugotti_veyron = { can = false, how = "none", kind = "one", lift = 4300, shift = 5700, gears = { 2, 4 }, heat = 11, wait = 7, size = 1.1, blue = 0.6, src = "est" }, -- W16: no flame tune found
	bugotti_veyron_sport = { can = false, how = "none", kind = "one", lift = 4300, shift = 5700, gears = { 2, 4 }, heat = 11, wait = 7, size = 1.1, blue = 0.6, src = "est" }, -- as the Veyron
	bugotti_veyron_top = { can = false, how = "none", kind = "one", lift = 4300, shift = 5700, gears = { 2, 4 }, heat = 11, wait = 7, size = 1.1, blue = 0.6, src = "est" }, -- as the Veyron
	bugotti_chiron = { can = true, how = "map", kind = "one", lift = 4500, shift = 6000, gears = { 2, 4 }, heat = 10, wait = 6, size = 1.2, blue = 0.9, src = "car" }, -- no tune found; the Pur Sport makes blue flames itself
	bugotti_chiron_pursport = { can = true, how = "map", kind = "one", lift = 4500, shift = 6100, gears = { 2, 4 }, heat = 9, wait = 5, size = 1.3, blue = 0.9, src = "car" }, -- steady blue flames at full throttle, standard car
	bugotti_chiron_supersport = { can = true, how = "map", kind = "one", lift = 4500, shift = 6100, gears = { 2, 4 }, heat = 10, wait = 6, size = 1.3, blue = 0.9, src = "car" }, -- as the Chiron
}
