-- Where our own car brand badges go on each imported model (owner, 29 Dec 2026: use the made-up brand logos he had drawn).
-- Data only, made by build/brand29/make (spots.py finds the bodywork, pins.py = set by hand after looking, to_lua.py writes this,
-- check.py measures the rows again on the models). The pictures: shared/BrandLogos.
-- CARS front / rear = { up, in, tilt, size }, the same frame as PlateSpots: up / in / size as a share of the car's LENGTH (up from
-- the ground to the badge's middle, in from that end's outer-most point), tilt in degrees (the face leaning back, + = looking up).
-- The point is the badge's FACE: it already stands 0.05 studs off the bodywork, on the car's middle line. size = the side of the
-- square picture. No row = no good place there (a hole, a mesh, a lamp).
-- CARS hub = { up, out, tilt, size } in the MODEL's own studs (times CarSkin's `scale`), in the steering wheel's own frame (CarSkin's
-- `mount`: the middle of all its pieces, +Y up along the wheel, +Z to the driver); the face stands 0.012 studs off the pad.
-- CAPS = the wheel designs of kit v3 (attribute "Design" of the "..._RimCap" part): { out front, out rear, size }: the cap's face lies at
-- -X * out * Size.X from the part's middle (attribute "Deep" = the rear figure), size = share of Size.Y.
local Cars = require(script.Parent.Cars)

local BadgeSpots = {}

BadgeSpots.CARS = {
	astin_dbx = { rear = { 0.1833, -0.0021, -0.6, 0.0342 }, front = { 0.1775, 0.0100, 63.8, 0.0342 }, hub = { 0.0004, 0.1535, 1.7, 0.2073 } },
	audy_r8 = { rear = { 0.1706, 0.0209, 26.5, 0.0333 }, front = { 0.1379, 0.0161, 50.9, 0.0333 }, hub = { 0.0004, 0.1534, 1.8, 0.2073 } },
	audy_r8_4s = { rear = { 0.1796, 0.0198, 12.1, 0.0331 }, front = { 0.1481, 0.0391, 63.4, 0.0331 }, hub = { -0.0594, 0.1569, 3.0, 0.2073 } },
	audy_r8_lw = { rear = { 0.1742, 0.0207, 27.0, 0.0333 }, front = { 0.1414, 0.0157, 51.5, 0.0333 }, hub = { 0.0008, 0.1933, 3.7, 0.2073 } },
	bentlee_bentayga = { rear = { 0.2066, 0.0202, 13.6, 0.0336 }, front = { 0.1908, 0.0237, 53.9, 0.0336 }, hub = { -0.0296, 0.1990, 1.9, 0.2073 } },
	bentlee_contgt = { rear = { 0.1682, 0.0116, 16.7, 0.0358 }, front = { 0.1797, 0.0321, 62.5, 0.0358 }, hub = { -0.1206, 0.2683, -3.0, 0.2073 } },
	bentz_cla45 = { rear = { 0.2059, 0.0180, 5.8, 0.0223 }, front = { 0.1284, -0.0003, 0.0, 0.0374 }, hub = { -0.0003, 0.0025, -1.5, 0.2073 } },
	bentz_cls63s = { rear = { 0.1934, 0.0222, 21.2, 0.0209 }, front = { 0.1240, 0.0035, 8.6, 0.0374 }, hub = { 0.0000, -0.0191, 0.2, 0.2073 } },
	bentz_g63 = { rear = { 0.1694, -0.0021, -1.8, 0.0222 }, front = { 0.1917, 0.0173, -0.1, 0.0356 }, hub = { 0.0004, -0.0018, 2.0, 0.2073 } },
	bentz_gls = { rear = { 0.2479, 0.0163, 35.0, 0.0240 }, front = { 0.2100, 0.0100, 52.9, 0.0234 }, hub = { -0.0603, 0.1834, -1.6, 0.2073 } },
	bentz_s680 = { rear = { 0.1894, 0.0137, 26.3, 0.0246 }, front = { 0.1634, 0.0421, 71.9, 0.0157 }, hub = { -0.0599, 0.1844, 0.3, 0.2073 } },
	bentz_sl65bs = { rear = { 0.1796, 0.0205, 19.6, 0.0185 }, front = { 0.1265, 0.0249, 31.7, 0.0369 }, hub = { -0.0299, 0.1812, 0.6, 0.2073 } },
	bentz_sls = { rear = { 0.1684, 0.0194, 28.5, 0.0298 }, front = { 0.0977, 0.0001, 2.0, 0.0387 }, hub = { -0.0587, 0.1957, 6.3, 0.1451 } },
	bnw_330i_g20 = { rear = { 0.1992, 0.0117, -10.2, 0.0184 }, front = { 0.1665, 0.0266, 63.1, 0.0184 }, hub = { -0.0002, 0.1535, -0.8, 0.2073 } },
	bnw_m3_e92 = { rear = { 0.2074, 0.0148, 2.1, 0.0185 }, front = { 0.1524, 0.0369, 52.6, 0.0185 }, hub = { 0.0630, 0.1242, 14.6, 0.2073 } },
	bnw_m3_f80 = { rear = { 0.1976, 0.0136, -7.9, 0.0185 }, front = { 0.1434, 0.0094, 51.0, 0.0185 }, hub = { 0.0000, -0.0172, -0.2, 0.2073 } },
	bnw_m4_f82 = { rear = { 0.1984, 0.0183, -1.2, 0.0185 }, front = { 0.1435, 0.0122, 53.2, 0.0185 }, hub = { 0.0015, 0.1061, 7.4, 0.2073 } },
	bnw_m5_e60 = { rear = { 0.1924, 0.0154, -3.1, 0.0208 }, front = { 0.1569, 0.0236, 56.6, 0.0194 }, hub = { 0.0924, 0.2699, 11.5, 0.1451 } },
	bnw_m5_f90 = { rear = { 0.1945, 0.0114, 2.1, 0.0186 }, front = { 0.1565, 0.0308, 59.6, 0.0186 }, hub = { 0.0626, 0.1807, 12.7, 0.1451 } },
	bugotti_chiron = { rear = { 0.1860, 0.0283, 74.5, 0.0238 }, front = { 0.1405, 0.0255, 55.4, 0.0238 }, hub = { -0.0897, 0.1183, 1.6, 0.2073 } },
	bugotti_chiron_pursport = { front = { 0.1380, 0.0429, 58.8, 0.0232 }, hub = { -0.0899, 0.1201, 0.7, 0.2073 } },
	bugotti_chiron_supersport = { rear = { 0.1518, 0.0121, 30.2, 0.0226 }, front = { 0.1339, 0.0300, 56.7, 0.0226 }, hub = { -0.0899, 0.1203, 0.7, 0.2073 } },
	bugotti_veyron = { rear = { 0.1714, 0.0057, 23.7, 0.0241 }, front = { 0.1433, 0.0381, 63.3, 0.0241 }, hub = { -0.0300, 0.2187, -0.1, 0.2073 } },
	bugotti_veyron_sport = { rear = { 0.1515, 0.0061, 21.2, 0.0243 }, front = { 0.1404, 0.0367, 64.9, 0.0243 }, hub = { -0.0299, 0.1997, 0.3, 0.2073 } },
	bugotti_veyron_top = { rear = { 0.1548, 0.0066, 21.2, 0.0243 }, front = { 0.1441, 0.0412, 67.4, 0.0243 }, hub = { -0.0299, 0.1997, 0.3, 0.2073 } },
	dearb_focus_rs = { rear = { 0.2248, 0.0182, 0.0, 0.0282 }, front = { 0.1757, 0.0140, 54.2, 0.0314 }, hub = { -0.0259, 0.2303, 19.8, 0.1762 } },
	ferrara_458speciale = { rear = { 0.1587, 0.0037, 25.9, 0.0190 }, front = { 0.1091, 0.0125, 52.2, 0.0190 }, hub = { -0.0599, 0.1915, 0.4, 0.2073 } },
	ferrara_458spider = { rear = { 0.1755, 0.0139, 15.1, 0.0191 }, front = { 0.1308, 0.0359, 64.9, 0.0191 }, hub = { -0.0289, 0.1530, 5.1, 0.2073 } },
	ferrara_599 = { rear = { 0.1790, 0.0144, 25.2, 0.0184 }, front = { 0.1255, 0.0374, 56.5, 0.0184 }, hub = { -0.0597, 0.1832, 1.4, 0.2591 } },
	ferrara_california = { rear = { 0.1677, 0.0104, 19.4, 0.0189 }, front = { 0.1294, 0.0056, 33.7, 0.0189 }, hub = { -0.0600, -0.1789, -0.1, 0.1451 } },
	lambrini_countach = { rear = { 0.1747, 0.0001, 7.1, 0.0227 }, front = { 0.1124, 0.0276, 64.3, 0.0253 }, hub = { -0.0885, 0.1661, 7.4, 0.2073 } },
	lambrini_huracan = { front = { 0.1112, 0.0280, 55.1, 0.0206 }, hub = { -0.0285, 0.1941, 7.3, 0.2073 } },
	lambrini_lp560 = { rear = { 0.1196, 0.0011, 10.6, 0.0213 }, front = { 0.1247, 0.0348, 55.4, 0.0213 }, hub = { -0.0284, 0.2082, 7.5, 0.2073 } },
	lambrini_lp570 = { rear = { 0.1323, 0.0054, 12.0, 0.0211 }, front = { 0.1272, 0.0391, 54.3, 0.0211 }, hub = { 0.0035, 0.1872, 16.8, 0.2073 } },
	lambrini_lp640 = { rear = { 0.1811, 0.0236, 40.8, 0.0203 }, front = { 0.1192, 0.0449, 62.6, 0.0203 }, hub = { 0.0022, 0.2133, 10.5, 0.2073 } },
	lambrini_lp670 = { rear = { 0.1603, 0.0273, 30.7, 0.0198 }, front = { 0.1109, 0.0579, 63.4, 0.0198 }, hub = { 0.0022, 0.2133, 10.5, 0.2073 } },
	lambrini_lp700 = { rear = { 0.1615, 0.0130, -21.2, 0.0196 }, front = { 0.1054, 0.0176, 54.1, 0.0196 }, hub = { 0.0024, 0.2208, 11.7, 0.2073 } },
	lambrini_lp750 = { rear = { 0.1526, 0.0201, -21.4, 0.0193 }, front = { 0.0946, 0.0169, 52.5, 0.0193 }, hub = { 0.0116, 0.2184, 7.7, 0.2073 } },
	lambrini_performante = { rear = { 0.1694, 0.0265, 15.1, 0.0207 }, front = { 0.1169, 0.0293, 54.6, 0.0207 }, hub = { -0.0285, 0.1940, 7.1, 0.2073 } },
	lambrini_revuelto = { rear = { 0.1344, 0.0128, -11.6, 0.0188 }, front = { 0.0899, 0.0144, 54.3, 0.0188 }, hub = { -0.0894, 0.2379, 2.7, 0.2073 } },
	lambrini_sterrato = { front = { 0.1049, 0.0225, 52.1, 0.0207 }, hub = { -0.0286, 0.1903, 6.6, 0.2073 } },
	lambrini_sto = { rear = { 0.1423, 0.0143, 22.6, 0.0205 }, front = { 0.1061, 0.0236, 55.7, 0.0205 }, hub = { -0.0285, 0.1928, 7.2, 0.2073 } },
	lambrini_svj = { rear = { 0.1307, 0.0319, 20.3, 0.0189 }, front = { 0.0939, 0.0297, 56.5, 0.0189 }, hub = { -0.0283, 0.2150, 8.2, 0.2073 } },
	lambrini_svj63 = { rear = { 0.1526, 0.0282, -20.7, 0.0189 }, front = { 0.0922, 0.0312, 54.9, 0.0189 }, hub = { 0.0117, 0.2123, 8.2, 0.2073 } },
	lambrini_urusp = { rear = { 0.1868, 0.0146, 12.1, 0.0182 }, front = { 0.1536, 0.0102, 42.8, 0.0182 }, hub = { -0.0556, 0.2000, 21.5, 0.2073 } },
	lexis_lfa = { rear = { 0.1793, 0.0161, 14.9, 0.0207 }, front = { 0.1133, 0.0158, 41.2, 0.0253 }, hub = { -0.0903, 0.1762, -1.5, 0.2073 } },
	lexis_lfa_circuit = { rear = { 0.1789, 0.0157, 15.9, 0.0206 }, front = { 0.1140, 0.0184, 41.6, 0.0252 }, hub = { -0.0905, 0.1786, -2.6, 0.2073 } },
	lexis_lx570 = { rear = { 0.2160, 0.0129, 2.7, 0.0182 }, front = { 0.1783, 0.0016, 13.3, 0.0284 }, hub = { 0.0002, 0.0070, 1.1, 0.2073 } },
	mclaran_12c = { front = { 0.1244, 0.0347, 60.4, 0.0207 }, hub = { 0.0006, 0.1998, 2.7, 0.2073 } },
	nisun_350z = { rear = { 0.1857, 0.0119, 28.6, 0.0217 }, front = { 0.1489, 0.0117, 47.3, 0.0217 }, hub = { -0.0300, 0.1777, -0.0, 0.2073 } },
	nisun_gtr = { rear = { 0.1668, 0.0034, 18.0, 0.0199 }, front = { 0.1556, 0.0263, 49.3, 0.0199 }, hub = { 0.0011, 0.2284, 5.2, 0.2073 } },
	nisun_r34 = { rear = { 0.1929, 0.0135, 6.8, 0.0204 }, front = { 0.1596, 0.0312, 66.9, 0.0204 }, hub = { 0.0003, 0.2432, 1.6, 0.2073 } },
	pleiad_gc8 = { rear = { 0.1953, 0.0190, 24.4, 0.0227 }, front = { 0.1558, 0.0336, 55.5, 0.0227 }, hub = { -0.0005, 0.0915, -2.4, 0.2073 } },
	pleiad_gdb = { rear = { 0.1636, 0.0215, -0.1, 0.0223 }, front = { 0.1668, 0.0329, 57.9, 0.0223 }, hub = { -0.0003, 0.1391, -1.6, 0.2073 } },
	pleiad_zc6 = { rear = { 0.2087, 0.0149, -1.9, 0.0205 }, front = { 0.1501, 0.0161, 62.0, 0.0233 }, hub = { -0.0000, 0.1397, -0.1, 0.2073 } },
	porsha_gt3 = { rear = { 0.1482, -0.0023, 21.1, 0.0205 }, front = { 0.1209, 0.0194, 50.0, 0.0205 }, hub = { -0.0291, 0.2112, 4.1, 0.2073 } },
	ronin_cp9a = { rear = { 0.2330, 0.0166, 1.6, 0.0248 }, front = { 0.1639, 0.0324, 59.2, 0.0248 }, hub = { -0.0598, 0.0799, 0.8, 0.1762 } },
	ronin_cp9a_champ = { rear = { 0.2311, 0.0073, 2.1, 0.0249 }, front = { 0.1814, 0.0571, 54.1, 0.0249 }, hub = { 0.0001, 0.0739, 0.6, 0.2073 } },
	ronin_ct9a = { rear = { 0.1660, 0.0213, -0.1, 0.0236 }, front = { 0.1493, 0.0333, 52.7, 0.0236 }, hub = { 0.0011, 0.1120, 5.1, 0.2073 } },
	ronin_cz4a = { rear = { 0.1322, -0.0037, 0.6, 0.0240 }, front = { 0.1617, 0.0078, 51.8, 0.0240 }, hub = { 0.0011, 0.1601, 5.1, 0.2073 } },
	toyoka_ae86 = { rear = { 0.2090, 0.0262, 25.4, 0.0280 }, front = { 0.1710, 0.0183, 53.9, 0.0280 }, hub = { -0.0000, -0.0258, -0.0, 0.2073 } },
	toyoka_chaser = { rear = { 0.1871, 0.0168, 6.2, 0.0248 }, front = { 0.1547, 0.0380, 53.0, 0.0248 }, hub = { -0.0296, 0.0700, 2.1, 0.2073 } },
	toyoka_supra_mk4 = { rear = { 0.1955, 0.0224, 22.0, 0.0258 }, front = { 0.1409, 0.0232, 54.7, 0.0258 }, hub = { -0.0001, 0.0061, -0.4, 0.2073 } },
} :: { [string]: { rear: { number }?, front: { number }?, hub: { number }? } }

BadgeSpots.CAPS = {
	Artiglio5 = { 0.4145, 0.3879, 0.1091 },
	Astin20 = { 0.3968, 0.3502, 0.1033 },
	Bentlee10 = { 0.3072, 0.3072, 0.1192 },
	Bentlee5 = { 0.1822, 0.1822, 0.1023 },
	BentzCla45 = { 0.4485, 0.4485, 0.1192 },
	BentzCls63s = { 0.4289, 0.4045, 0.1191 },
	BentzDisc24 = { 0.4787, 0.4814, 0.1192 },
	BentzG63 = { 0.3769, 0.3769, 0.1192 },
	BentzTulip34 = { 0.2909, 0.3055, 0.1005 },
	BentzTwin12 = { 0.3999, 0.4147, 0.1168 },
	BentzVee10 = { 0.2868, 0.3121, 0.1184 },
	Bnw791 = { 0.3528, 0.3083, 0.1189 },
	BnwFlare10 = { 0.2296, 0.2583, 0.1126 },
	BnwFork14 = { 0.2414, 0.2146, 0.1052 },
	BnwFork16 = { 0.2867, 0.2535, 0.1192 },
	BnwM3F80 = { 0.2534, 0.2695, 0.1174 },
	BnwTwin10 = { 0.2534, 0.2695, 0.1122 },
	BugottiC10 = { 0.3118, 0.3017, 0.1150 },
	BugottiC5 = { 0.3142, 0.3037, 0.1192 },
	BugottiP10 = { 0.3166, 0.3057, 0.1150 },
	BugottiV10 = { 0.2321, 0.2538, 0.1072 },
	BugottiV12 = { 0.3770, 0.3664, 0.1005 },
	BugottiV20 = { 0.2217, 0.2457, 0.1033 },
	Dearb19 = { 0.3590, 0.3590, 0.1052 },
	Doppio10 = { 0.3039, 0.3115, 0.1121 },
	Dunaseven = { 0.2841, 0.2544, 0.1043 },
	Elevestar = { 0.4195, 0.3789, 0.0902 },
	Enf724 = { 0.3436, 0.3154, 0.1033 },
	Enf724p = { 0.4471, 0.3974, 0.0896 },
	Enf744 = { 0.3336, 0.3167, 0.0984 },
	Enf834 = { 0.2561, 0.2453, 0.1052 },
	Enf834x = { 0.4299, 0.3932, 0.0896 },
	Enf834x63 = { 0.4299, 0.3932, 0.0896 },
	Enfbravap = { 0.1726, 0.1519, 0.0974 },
	Enfclassico = { 0.2303, 0.1848, 0.1192 },
	Gabel20 = { 0.3209, 0.2571, 0.1111 },
	Grigiofork = { 0.3989, 0.3515, 0.0989 },
	Gruppe20 = { 0.3321, 0.3126, 0.1192 },
	Knick10 = { 0.4355, 0.3951, 0.1130 },
	Lamadoppia = { 0.3847, 0.3510, 0.0984 },
	Lexis20 = { 0.2731, 0.3028, 0.1052 },
	Lexis20C = { 0.2151, 0.2524, 0.1150 },
	LexisLx570 = { 0.4805, 0.4805, 0.1091 },
	Loopfive = { 0.3121, 0.2906, 0.0984 },
	Maglia20 = { 0.3200, 0.3137, 0.1192 },
	Nisun34 = { 0.4539, 0.4539, 0.0959 },
	Nisun35 = { 0.2896, 0.2887, 0.1192 },
	Nisun350 = { 0.3346, 0.2964, 0.1150 },
	Rete15 = { 0.4066, 0.3756, 0.0965 },
	Stellaridge = { 0.4803, 0.4253, 0.0984 },
	Tasca10 = { 0.4206, 0.3926, 0.1192 },
	Toyoka16 = { 0.4973, 0.4617, 0.1192 },
	Toyoka17 = { 0.4560, 0.4148, 0.1192 },
	Vcoast10 = { 0.4493, 0.3967, 0.0974 },
	Zentra10 = { 0.4081, 0.3636, 0.0838 },
} :: { [string]: { number } }

-- (31 Dec) the maker's own star is still in these models: a black disc behind our open ring covers it
BadgeSpots.BACK = { bentz_sls = true, bentz_s680 = true, bentz_sl65bs = true, bentz_gls = true } :: { [string]: boolean }

function BadgeSpots.of(id: string): { rear: { number }?, front: { number }?, hub: { number }? }?
	local row = BadgeSpots.CARS[Cars.modelOf(id)] or BadgeSpots.CARS[id]
	if not row then
		local spec = Cars.get(id) :: any
		if spec and spec.BaseId then
			row = BadgeSpots.CARS[Cars.modelOf(spec.BaseId)] or BadgeSpots.CARS[spec.BaseId]
		end
	end
	return row
end

return BadgeSpots
