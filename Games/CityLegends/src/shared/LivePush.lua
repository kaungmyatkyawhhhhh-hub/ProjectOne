--!strict
-- (1 Jan 2027) How much further towards the driver each live face of a cabin (screen, dial, inside mirror) stands, in metres of the car,
-- on top of what its own script gives it: two faces closer than that swap places on a phone and flicker. Made by
-- build/swarm31/cabins/pack.py together with the lifted corners of tools/cars/FlickerLift31.luau.
local PUSH: { [string]: { [string]: number } } = {
	astin_dbx = { ["MirrorView I"] = 0.0150, ["Screen screen"] = 0.0100 },
	audy_r8 = { ["MirrorView I"] = 0.0061, ["Screen screen"] = 0.0052 },
	audy_r8_4s = { ["MirrorView I"] = 0.0091, ["Screen knob"] = 0.0170 },
	audy_r8_lw = { ["MirrorView I"] = 0.0091, ["Screen screen"] = 0.0077 },
	bentlee_bentayga = { ["MirrorView I"] = 0.0139, ["Screen knob"] = 0.0160, ["Screen needle"] = 0.0081, ["Screen screen"] = 0.0150 },
	bentlee_contgt = { ["DashCluster"] = 0.0170, ["MirrorView I"] = 0.0082, ["Screen needle"] = 0.0066, ["Screen screen"] = 0.0062 },
	bentz_cla45 = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0086, ["Screen screen"] = 0.0061 },
	bentz_cls63s = { ["MirrorView I"] = 0.0098, ["OwnDial1 lamps"] = 0.0170, ["Screen needle"] = 0.0061, ["Screen screen"] = 0.0059 },
	bentz_g63 = { ["MirrorView I"] = 0.0096, ["Screen screen"] = 0.0061 },
	bentz_gls = { ["DashCluster"] = 0.0045, ["MirrorView I"] = 0.0119, ["Screen screen"] = 0.0143 },
	bentz_s680 = { ["MirrorView I"] = 0.0062, ["Screen screen"] = 0.0142 },
	bentz_sl65bs = { ["MirrorView I"] = 0.0145, ["Screen screen"] = 0.0046 },
	bentz_sls = { ["MirrorView I"] = 0.0066, ["Screen screen"] = 0.0049 },
	bnw_330i_g20 = { ["MirrorView I"] = 0.0080, ["Screen screen"] = 0.0060 },
	bnw_m3_e92 = { ["DashCluster"] = 0.0012, ["MirrorView I"] = 0.0115, ["Screen line"] = 0.0096 },
	bnw_m3_f80 = { ["MirrorView I"] = 0.0061, ["OwnDial1 lamps"] = 0.0055, ["Screen screen"] = 0.0077 },
	bnw_m4_f82 = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0055, ["Screen screen"] = 0.0077 },
	bnw_m5_e60 = { ["DashCluster"] = 0.0054, ["MirrorView I"] = 0.0074, ["Screen screen"] = 0.0121 },
	bnw_m5_f90 = { ["DashCluster"] = 0.0020, ["MirrorView I"] = 0.0082, ["Screen screen"] = 0.0157 },
	bugotti_chiron = { ["MirrorView I"] = 0.0006, ["Screen dome"] = 0.0170 },
	bugotti_chiron_pursport = { ["MirrorView I"] = 0.0090, ["Screen dome"] = 0.0170 },
	bugotti_chiron_supersport = { ["MirrorView I"] = 0.0065, ["Screen dome"] = 0.0170 },
	bugotti_veyron = { ["Screen needle"] = 0.0058, ["Screen round"] = 0.0162 },
	bugotti_veyron_sport = { ["MirrorView I"] = 0.0133, ["Screen needle"] = 0.0099, ["Screen round"] = 0.0097 },
	bugotti_veyron_top = { ["MirrorView I"] = 0.0127, ["Screen needle"] = 0.0107, ["Screen round"] = 0.0150 },
	dearb_focus_rs = { ["MirrorView I"] = 0.0148, ["Screen dial"] = 0.0170, ["Screen screen"] = 0.0061 },
	ferrara_458speciale = { ["MirrorView I"] = 0.0093 },
	ferrara_458spider = { ["MirrorView I"] = 0.0131 },
	ferrara_599 = { ["MirrorView I"] = 0.0097, ["Screen line"] = 0.0083 },
	ferrara_california = { ["DashCluster"] = 0.0040, ["MirrorView I"] = 0.0154, ["Screen screen"] = 0.0056 },
	lambrini_countach = { ["DialPanel1"] = 0.0016, ["DialPanel2"] = 0.0015, ["MirrorView I"] = 0.0071, ["Screen line"] = 0.0070 },
	lambrini_huracan = { ["MirrorView I"] = 0.0082 },
	lambrini_lp560 = { ["MirrorView I"] = 0.0150, ["OwnDial1"] = 0.0050, ["OwnDial2"] = 0.0050, ["OwnDial3"] = 0.0050, ["OwnDial4"] = 0.0050, ["OwnDial5"] = 0.0050, ["OwnDial6"] = 0.0013, ["Screen screen"] = 0.0073 },
	lambrini_lp570 = { ["MirrorView I"] = 0.0089, ["OwnDial1"] = 0.0013, ["OwnDial2"] = 0.0021, ["OwnDial3"] = 0.0012, ["OwnDial4"] = 0.0050, ["OwnDial5"] = 0.0050, ["OwnDial6"] = 0.0014, ["Screen screen"] = 0.0074 },
	lambrini_lp640 = { ["MirrorView I"] = 0.0145, ["Screen screen"] = 0.0073 },
	lambrini_lp670 = { ["MirrorView I"] = 0.0145, ["Screen screen"] = 0.0061 },
	lambrini_lp700 = { ["DashCluster"] = 0.0170, ["MirrorView I"] = 0.0071, ["Screen screen"] = 0.0065 },
	lambrini_lp750 = { ["DashCluster"] = 0.0115, ["MirrorView I"] = 0.0088, ["Screen screen"] = 0.0081 },
	lambrini_performante = { ["MirrorView I"] = 0.0079, ["Screen trio"] = 0.0047 },
	lambrini_revuelto = { ["DashCluster"] = 0.0160, ["MirrorView I"] = 0.0118, ["Screen screen"] = 0.0066 },
	lambrini_sterrato = { ["MirrorView I"] = 0.0096, ["Screen screen"] = 0.0067 },
	lambrini_sto = { ["MirrorView I"] = 0.0068, ["Screen screen"] = 0.0058 },
	lambrini_svj = { ["DashCluster"] = 0.0034, ["MirrorView I"] = 0.0147, ["Screen screen"] = 0.0121 },
	lambrini_svj63 = { ["DashCluster"] = 0.0092, ["MirrorView I"] = 0.0086 },
	lambrini_urusp = { ["MirrorView I"] = 0.0081, ["Screen climate"] = 0.0093 },
	lexis_lfa = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0009, ["Screen screen"] = 0.0061 },
	lexis_lfa_circuit = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0009, ["Screen screen"] = 0.0061 },
	lexis_lx570 = { ["MirrorView I"] = 0.0096, ["Screen screen"] = 0.0062 },
	mclaran_12c = { ["MirrorView I"] = 0.0082, ["Screen screen"] = 0.0073 },
	nisun_350z = { ["MirrorView I"] = 0.0098, ["OwnDial1 lamps"] = 0.0085, ["Screen dial"] = 0.0096, ["Screen line"] = 0.0093 },
	nisun_gtr = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0053, ["Screen screen"] = 0.0121 },
	nisun_gtr_nismo = { ["MirrorView I"] = 0.0097, ["OwnDial1 lamps"] = 0.0054, ["Screen screen"] = 0.0122 },
	nisun_r34 = { ["DashMfd"] = 0.0007, ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0007, ["Screen climate"] = 0.0061, ["Screen line"] = 0.0061 },
	pleiad_gc8 = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0069 },
	pleiad_gdb = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0049, ["Screen line"] = 0.0082, ["Screen seg"] = 0.0061 },
	pleiad_zc6 = { ["MirrorView I"] = 0.0093, ["Screen climate"] = 0.0062, ["Screen screen"] = 0.0061, ["Screen seg"] = 0.0071 },
	porsha_gt3 = { ["DashCluster"] = 0.0170, ["MirrorView I"] = 0.0080, ["Screen screen"] = 0.0085, ["Screen needle"] = 0.0060 },
	ronin_cp9a = { ["MirrorView I"] = 0.0097, ["OwnDial1 lamps"] = 0.0073, ["Screen climate"] = 0.0061, ["Screen line"] = 0.0061, ["Screen seg"] = 0.0061 },
	ronin_cp9a_champ = { ["MirrorView I"] = 0.0102, ["OwnDial1 lamps"] = 0.0073, ["Screen climate"] = 0.0062, ["Screen line"] = 0.0062, ["Screen seg"] = 0.0061 },
	ronin_ct9a = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0042, ["Screen line"] = 0.0068, ["Screen seg"] = 0.0069 },
	ronin_cz4a = { ["MirrorView I"] = 0.0096, ["Screen screen"] = 0.0062 },
	toyoka_ae86 = { ["MirrorView I"] = 0.0072, ["OwnDial1 lamps"] = 0.0147, ["Screen seg"] = 0.0061 },
	toyoka_chaser = { ["MirrorView I"] = 0.0096, ["OwnDial1 lamps"] = 0.0049, ["Screen climate"] = 0.0062, ["Screen screen"] = 0.0061, ["Screen seg"] = 0.0062 },
	toyoka_supra_mk4 = { ["MirrorView I"] = 0.0096, ["Screen line"] = 0.0093, ["Screen seg"] = 0.0061 },
} :: { [string]: { [string]: number } }

-- the largest of the names asked for; 0 for a car or a face without one
return function(id: string?, ...: string): number
	local car = PUSH[id or ""]
	local most = 0
	if car then
		for _, name in { ... } do
			most = math.max(most, car[name] or 0)
		end
	end
	return most
end
