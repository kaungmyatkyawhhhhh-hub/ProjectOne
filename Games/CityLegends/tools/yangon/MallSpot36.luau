--!nocheck
--[[ MallSpot36 (Studio, Edit; 2 Jan 2027): the watch and phone counters of Myanmar Plaza's floor 1, after the film of 18 Jun 2026.
	Second version. The first one is in the place and its undo is thrown away: go() sees that, leaves the cut old meshes as they are and only
	changes the folder MallSpot36 (the first version waits in ServerStorage.MallSpot36Old). In a place without it, go() does the whole work.
	Written by build/swarm36/plaza_melia/mallspot/luauspot.py: change mallspot_template.luau, not this file.
	  local M = loadstring(text)()
	  M.ids({ spot = , cut = , atlas = , atlas_r = , atlas_m = , glow = , floor = , floor_r = , ceil = })
	      spot = spot.glb, cut = spotcut.glb (models); the rest = tex/mallspot_<name>.png
	  M.look()       reads only
	  M.go()         old shops out of the spot (they wait in ServerStorage.MallSpot36Old), new ones in
	  M.check()      must say FINE
	  M.cam(1)       camera 1 to 5 of the film walk (1 and 4 = the two film frames); M.cam() gives the camera back
	  M.light(k)     the 6 lamps times k;  M.glow(ceiling, fronts, signs) = how strongly they shine by themselves
	  M.metal(false) the watches without the metal picture, to compare
	  M.undo()       everything back (after a change of folders: the first version)        M.done()  throws the parked old parts away
	Order with Passage36 and MallIn36: both cut the same old meshes. Anything else that cuts them goes in BEFORE this one,
	or first M.undo(), then the other, then M.go() again. MallHall36 comes after this one. ]]
local M = {}
local IDS = { spot = 0, cut = 0, atlas = 0, atlas_r = 0, atlas_m = 0, glow = 0, floor = 0, floor_r = 0, ceil = 0, white = 84668478346960 }
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, OLD, MARK, PRE = "MallSpot36", "MallSpot36Old", "MallSpot36", "MSP36_"
-- mesh -> middle, size (world studs)
local NEW = {
	Counters = { { 34837.059, 62.32, 27276.377 }, { 75.837, 4.8, 104.88 } },
	Glow = { { 34832.443, 64.889, 27271.649 }, { 114.672, 9.938, 116.545 } },
	Glass = { { 34832.299, 64.225, 27267.129 }, { 66.205, 4.29, 62.2 } },
	Cases = { { 34841.555, 63.656, 27272.226 }, { 84.736, 7.473, 112.469 } },
	Goods = { { 34841.701, 63.656, 27272.226 }, { 84.444, 7.473, 112.469 } },
	Furniture = { { 34829.253, 66.478, 27279.875 }, { 118.707, 13.144, 121.75 } },
	ShopGlow = { { 34829.869, 64.915, 27279.847 }, { 119.939, 9.99, 121.695 } },
	Floor = { { 34830.46, 59.92, 27275.682 }, { 121.245, 0, 145.117 } },
	Field = { { 34808.707, 59.971, 27252.511 }, { 87.352, 0.078, 70.45 } },
	Ceiling = { { 34828.057, 69.79, 27275.682 }, { 126.052, 0.24, 145.117 } },
	CeilFit = { { 34826.634, 69.399, 27271.645 }, { 103.157, 1.034, 116.681 } },
	HallEdge = { { 34828.057, 71.35, 27275.682 }, { 126.052, 3.4, 145.117 } },
}
-- old meshes of Myanmar Centre: kind, size, middle now -> what is left (n); p = its version after Passage36
local CUT = {
	{ k = "CAR", s = { 116.25, 46.51, 127.5 }, c = { 34813.69, 66.69, 27333.19 }, n = "SPC_CAR_0", nc = { 34813.69, 66.69, 27333.19 }, ns = { 116.25, 46.505, 127.5 } },
	{ k = "CEL", s = { 505.688, 76.316, 779.625 }, c = { 34902.84, 81.577, 27570.75 }, n = "SPC_CEL_1", nc = { 34902.84, 81.577, 27570.75 }, ns = { 505.688, 76.316, 779.625 } },
	{ k = "CHR", s = { 422.894, 61.5, 260.331 }, c = { 34940.94, 74.11, 27376.64 }, n = "SPC_CHR_2", nc = { 34940.94, 74.11, 27376.64 }, ns = { 422.894, 61.5, 260.331 } },
	{ k = "DRK", s = { 479.436, 54.592, 648.22 }, c = { 34911.099, 65.939, 27513.58 }, n = "SPC_DRK_3", nc = { 34911.099, 65.939, 27513.58 }, ns = { 479.436, 54.592, 648.22 } },
	{ k = "EXS", s = { 96.82, 45.74, 106.56 }, c = { 34813.69, 79.61, 27333.19 }, n = "SPC_EXS_4", nc = { 34813.69, 79.61, 27333.19 }, ns = { 96.817, 45.743, 106.56 } },
	{ k = "GLS", s = { 472.956, 57.007, 648.222 }, c = { 34910.13, 71.98, 27513.58 }, n = "SPC_GLS_5", nc = { 34910.13, 71.98, 27513.58 }, ns = { 472.956, 57.007, 648.222 } },
	{ k = "GRA", s = { 119.25, 59.62, 130.5 }, c = { 34813.69, 73.17, 27333.19 }, n = "SPC_GRA_6", nc = { 34813.69, 73.17, 27333.19 }, ns = { 119.25, 59.625, 130.5 } },
	{ k = "LIT", s = { 312.97, 57.84, 275.51 }, c = { 34844.41, 74.38, 27372.62 }, n = "SPC_LIT_7", nc = { 34844.41, 74.38, 27372.62 }, ns = { 312.972, 57.838, 275.506 } },
	{ k = "LT2", s = { 93.44, 56.76, 105.15 }, c = { 34813.69, 79.52, 27333.19 }, n = "SPC_LT2_8", nc = { 34813.69, 79.52, 27333.19 }, ns = { 93.438, 56.765, 105.146 } },
	{ k = "MAR", s = { 480.582, 61.442, 440.367 }, c = { 34913.32, 74.14, 27403.07 }, n = "SPC_MAR_9", nc = { 34913.32, 74.14, 27403.07 }, ns = { 480.582, 61.442, 440.367 } },
	{ k = "MIX", s = { 109.72, 64.56, 120.87 }, c = { 34813.69, 75.7, 27333.19 }, n = "SPC_MIX_10", nc = { 34813.69, 75.7, 27333.19 }, ns = { 109.72, 64.565, 120.874 } },
	{ k = "MUW", s = { 170.925, 91.281, 182.179 }, c = { 34813.685, 89, 27333.185 }, n = "SPC_MUW_11", nc = { 34813.685, 89, 27333.185 }, ns = { 170.925, 91.281, 182.179 } },
	{ k = "PRA", s = { 176.32, 50.55, 181.33 }, c = { 34813.98, 68.63, 27333.19 }, n = "SPC_PRA_12", nc = { 34813.98, 68.63, 27333.351 }, ns = { 176.323, 50.55, 181.004 } },
	{ k = "PRB", s = { 176.8, 49.95, 179.92 }, c = { 34814.22, 68.94, 27333.19 }, n = "SPC_PRB_13", nc = { 34814.22, 68.94, 27333.19 }, ns = { 176.802, 49.95, 179.921 } },
	{ k = "PRC", s = { 176.32, 49.95, 180.68 }, c = { 34813.98, 68.94, 27333.19 }, n = "SPC_PRC_14", nc = { 34813.98, 68.94, 27333.19 }, ns = { 176.323, 49.95, 180.681 } },
	{ k = "PRD", s = { 176.8, 39.7, 182.23 }, c = { 34814.22, 63.21, 27333.19 }, n = "SPC_PRD_15", nc = { 34814.22, 63.21, 27335.668 }, ns = { 176.802, 39.7, 177.276 } },
	{ k = "PRE", s = { 176.32, 49.95, 179.99 }, c = { 34813.98, 68.94, 27333.28 }, n = "SPC_PRE_16", nc = { 34813.98, 68.94, 27334.206 }, ns = { 176.323, 49.95, 178.14 } },
	{ k = "PRF", s = { 176.8, 49.95, 180.95 }, c = { 34814.22, 68.94, 27333 }, n = "SPC_PRF_17", nc = { 34814.22, 68.94, 27333 }, ns = { 176.802, 49.95, 180.947 } },
	{ k = "SG1", s = { 116.25, 17.25, 127.5 }, c = { 34813.69, 64.36, 27333.19 }, n = "SPC_SG1_18", nc = { 34813.69, 64.36, 27333.19 }, ns = { 116.25, 17.25, 127.5 } },
	{ k = "SG2", s = { 116.25, 47.99, 127.5 }, c = { 34813.69, 78.99, 27333.19 }, n = "SPC_SG2_19", nc = { 34813.69, 78.99, 27333.19 }, ns = { 116.25, 47.993, 127.5 } },
	{ k = "SH2", s = { 30.64, 5.4, 33.49 }, c = { 34887.44, 62.56, 27314.84 }, n = "SPC_SH2_20", nc = { 34889.412, 62.56, 27314.84 }, ns = { 26.693, 5.4, 33.493 } },
	{ k = "STL", s = { 211.54, 49.2, 263.96 }, c = { 34793.49, 67.96, 27375.03 }, n = "SPC_STL_21", nc = { 34793.49, 67.96, 27375.03 }, ns = { 211.544, 49.2, 263.963 } },
	{ k = "WOD", s = { 173.07, 49.9, 181.94 }, c = { 34812.49, 68.31, 27333.19 }, n = "SPC_WOD_22", nc = { 34812.49, 68.31, 27333.19 }, ns = { 173.066, 49.9, 181.937 } },
	{ k = "CEL", s = { 505.688, 76.316, 779.625 }, c = { 34902.84, 81.577, 27570.75 }, p = true, n = "SPC_CEL_23", nc = { 34902.84, 81.577, 27570.75 }, ns = { 505.688, 76.316, 779.625 } },
	{ k = "DRK", s = { 479.436, 54.592, 648.22 }, c = { 34911.099, 65.939, 27513.58 }, p = true, n = "SPC_DRK_24", nc = { 34911.099, 65.939, 27513.58 }, ns = { 479.436, 54.592, 648.22 } },
	{ k = "GLS", s = { 472.956, 57.007, 648.222 }, c = { 34910.13, 71.98, 27513.58 }, p = true, n = "SPC_GLS_25", nc = { 34910.13, 71.98, 27513.58 }, ns = { 472.956, 57.007, 648.222 } },
	{ k = "MAR", s = { 480.582, 61.442, 440.367 }, c = { 34913.32, 74.14, 27403.07 }, p = true, n = "SPC_MAR_26", nc = { 34913.32, 74.14, 27403.07 }, ns = { 480.582, 61.442, 440.367 } },
}
-- the spot's outline; solid blocks are cut between lo and hi, the floor under it stays
local VOL = { poly = { { 34891.12, 27262.63 }, { 34848.79, 27225.32 }, { 34839.26, 27222.52 }, { 34817.2, 27203.08 }, { 34807, 27210.95 }, { 34788.63, 27216.4 }, { 34764.99, 27243.23 }, { 34779.58, 27267.98 }, { 34799.47, 27285.51 }, { 34804.99, 27283.85 }, { 34810.2, 27283.04 }, { 34815.45, 27282.92 }, { 34818.95, 27283.23 }, { 34822.41, 27283.85 }, { 34827.5, 27285.34 }, { 34830.79, 27286.71 }, { 34833.98, 27288.36 }, { 34838.52, 27291.36 }, { 34844.02, 27296.25 }, { 34847.67, 27300.52 }, { 34850.84, 27305.24 }, { 34853.5, 27310.35 }, { 34855.61, 27315.78 }, { 34857.14, 27321.45 }, { 34858.06, 27327.29 }, { 34858.37, 27333.2 }, { 34858.06, 27339.14 }, { 34868.43, 27348.28 }, { 34873.81, 27342.18 }, { 34880.81, 27325.15 }, { 34879.91, 27310.74 }, { 34870.39, 27297.96 }, { 34874.52, 27292.82 } }, lo = 60, hi = 71.5 }
local FLOOR = 59.86
-- solid and unseen: x y z, size, turn
local COLL = {
	{ 34811.861, 62.309, 27265.273, 1.62, 4.778, 1.74, 0.071 },
	{ 34809.078, 61.694, 27265.473, 3.96, 3.548, 1.74, 0.071 },
	{ 34805.128, 61.694, 27265.756, 3.96, 3.548, 1.74, 0.071 },
	{ 34801.178, 61.694, 27266.038, 3.96, 3.548, 1.74, 0.071 },
	{ 34818.013, 62.309, 27262.309, 5.34, 4.778, 1.65, -1.371 },
	{ 34821.893, 62.309, 27263.406, 5.82, 4.778, 1.65, 0.2 },
	{ 34823.053, 62.309, 27269.539, 3.39, 4.778, 1.68, -0.259 },
	{ 34829.596, 62.125, 27266.241, 13.508, 4.41, 1.722, -1.401 },
	{ 34829.503, 61.9, 27270.882, 1.697, 3.96, 1.697, -1.401 },
	{ 34816.737, 62.17, 27268.701, 1.8, 4.5, 0.9, -1.613 },
	{ 34830.433, 64.915, 27276.65, 3.289, 9.99, 1.86, -1.378 },
	{ 34839.086, 61.638, 27271.763, 1.024, 3.435, 1.575, -0.836 },
	{ 34843.62, 61.48, 27273.398, 1.76, 3.12, 1.8, -1.522 },
	{ 34839.53, 61.405, 27275.244, 1.771, 2.97, 1.53, -1.982 },
	{ 34848.451, 61.705, 27281.651, 5.111, 3.57, 1.86, -0.651 },
	{ 34828.519, 64.795, 27244.652, 4.395, 9.75, 3.06, -0.879 },
	{ 34846.995, 63.46, 27233.717, 8.974, 7.08, 6, -1.135 },
	{ 34856.206, 64.795, 27234.901, 7.178, 9.75, 0.9, -0.722 },
	{ 34857.561, 64.795, 27240.547, 3.559, 9.75, 2.4, -0.978 },
	{ 34864.299, 64.795, 27240.434, 3.692, 9.75, 0.9, -0.722 },
	{ 34877.257, 64.795, 27252.934, 32.38, 9.75, 1.32, -0.722 },
	{ 34880.314, 64.795, 27277.157, 33.888, 9.75, 0.6, -2.177 },
	{ 34866.051, 62.426, 27246.577, 1.827, 5.013, 0.96, -0.722 },
	{ 34868.023, 62.485, 27247.515, 1.827, 5.131, 0.96, -0.722 },
	{ 34871.029, 62.544, 27251.364, 1.827, 5.248, 0.96, -0.722 },
	{ 34875.675, 62.426, 27254.259, 1.827, 5.013, 0.96, -0.722 },
	{ 34876.629, 62.485, 27255.9, 1.827, 5.131, 0.96, -0.722 },
	{ 34879.806, 62.544, 27259.1, 1.827, 5.248, 0.96, -0.722 },
	{ 34883.156, 62.426, 27261.652, 1.827, 5.013, 0.96, -0.722 },
	{ 34883.095, 62.485, 27270.796, 1.827, 5.131, 0.96, -2.293 },
	{ 34879.181, 62.544, 27276.144, 1.827, 5.248, 0.96, -2.293 },
	{ 34878.216, 62.426, 27277.693, 1.827, 5.013, 0.96, -2.293 },
	{ 34874.131, 62.485, 27283.689, 1.827, 5.131, 0.96, -2.293 },
	{ 34877.526, 62.544, 27320.672, 1.827, 5.248, 0.96, -2.293 },
	{ 34877.576, 62.426, 27314.717, 1.827, 5.013, 0.96, -2.293 },
	{ 34873.509, 62.485, 27307.534, 1.827, 5.131, 0.96, -2.293 },
	{ 34868.25, 62.117, 27251.114, 3.404, 4.395, 1.32, -0.813 },
	{ 34873.333, 62.117, 27254.195, 3.09, 4.395, 1.32, -0.722 },
	{ 34877.941, 62.117, 27259.855, 3.69, 4.395, 1.32, -0.722 },
	{ 34879.86, 62.117, 27271.744, 3.444, 4.395, 1.32, -2.113 },
	{ 34874.413, 62.117, 27279.739, 3.444, 4.395, 1.32, -2.113 },
	{ 34814.454, 62.117, 27217.098, 4.115, 4.395, 1.32, -0.259 },
	{ 34822.772, 62.117, 27219.23, 3.601, 4.395, 1.32, -0.374 },
	{ 34871.363, 62.117, 27303.844, 3.511, 4.395, 1.32, -0.989 },
	{ 34814.173, 64.795, 27223.311, 58.965, 9.75, 1.32, -0.124 },
	{ 34848.072, 64.795, 27230.001, 11.659, 9.75, 1.32, -0.567 },
	{ 34782.482, 64.795, 27225.424, 13.736, 9.75, 1.32, 1.101 },
	{ 34774.344, 64.795, 27240.725, 20.93, 9.75, 0.3, 1.132 },
	{ 34814.777, 62.17, 27251.073, 2.055, 4.5, 1.05, -0.722 },
	{ 34812.229, 61.72, 27253.354, 1.311, 3.6, 1.674, -0.237 },
	{ 34821.485, 64.27, 27222.335, 6.229, 8.7, 0.96, -0.722 },
	{ 34818.477, 61.645, 27253.197, 3.408, 3.45, 1.722, -0.053 },
	{ 34821.099, 62.309, 27249.3, 4.722, 4.778, 1.674, -0.03 },
	{ 34824.579, 62.309, 27253.077, 3.465, 4.778, 1.674, -1.273 },
	{ 34830.836, 62.309, 27238.034, 4.463, 4.778, 1.674, -0.722 },
	{ 34819.458, 62.309, 27244.037, 4.774, 4.778, 1.674, -0.467 },
	{ 34830.944, 62.309, 27248.945, 3.391, 4.778, 1.674, -0.902 },
	{ 34831.273, 62.309, 27254.032, 3.508, 4.778, 1.674, -0.895 },
	{ 34836.225, 62.309, 27254.412, 2.552, 4.778, 1.674, -0.962 },
	{ 34824.628, 62.309, 27240.561, 3.501, 4.778, 1.674, -0.722 },
	{ 34839.062, 62.309, 27259.884, 3.768, 4.778, 1.674, -0.803 },
	{ 34819.219, 62.245, 27252.689, 0.926, 4.65, 0.3, -0.722 },
	{ 34837.728, 62.355, 27251.034, 2.046, 4.869, 1.8, -1.349 },
	{ 34822.569, 62.234, 27235.687, 2.14, 4.629, 1.86, -1.318 },
	{ 34827.866, 62.228, 27230.224, 3.627, 4.616, 1.86, -1.06 },
	{ 34832.172, 62.359, 27230.01, 3.074, 4.877, 1.8, -1.123 },
	{ 34837.336, 62.031, 27242.125, 6.228, 4.222, 1.86, -0.916 },
	{ 34851.48, 61.961, 27256.999, 6.538, 4.082, 1.86, -0.909 },
	{ 34863.835, 62.074, 27265.896, 4.888, 4.307, 1.86, -0.971 },
	{ 34824.523, 62.596, 27225.369, 2.396, 5.353, 1.86, -1.247 },
	{ 34871.289, 64.915, 27293.822, 8.07, 9.99, 0.3, -1.971 },
	{ 34871.737, 64.915, 27290.376, 2.085, 9.99, 0.3, 0.32 },
	{ 34862.726, 63.149, 27295.6, 4.941, 6.458, 2.82, -2.387 },
	{ 34863.07, 64.915, 27298.89, 3.84, 9.99, 1.98, -1.693 },
	{ 34874.427, 66.485, 27304.05, 16.336, 13.13, 0.3, -0.954 },
	{ 34879.52, 66.485, 27317.892, 14.934, 13.13, 0.3, -1.523 },
	{ 34876.799, 66.485, 27332.734, 17.251, 13.13, 0.3, -1.949 },
	{ 34873.361, 66.485, 27340.617, 0.39, 13.13, 0.3, 2.763 },
	{ 34858.996, 64.915, 27318.561, 2.85, 9.99, 2.1, -1.508 },
	{ 34873.417, 61.435, 27326.175, 4.98, 3.03, 2.4, -1.722 },
}
local LAMPS = {
	{ 34813.7, 66.6, 27257.3 },
	{ 34834.7, 66.6, 27266.1 },
	{ 34831.9, 66.6, 27238.1 },
	{ 34863.7, 66.6, 27267.7 },
	{ 34825.9, 66.6, 27278.9 },
	{ 34861.3, 66.6, 27307.8 },
}
-- cameras: place, right, up, field of view (upright)
local CAMS = {
	{ 34804.338, 64.859, 27275.763, 0.49852, -0.03387, 0.86622, 0.02351, 0.9994, 0.02555, 50.88 },
	{ 34808.358, 64.758, 27274.781, 0.60639, -0.0317, 0.79453, 0.06317, 0.99797, -0.0084, 50.88 },
	{ 34811.6, 64.705, 27275.105, 0.35146, -0.02452, 0.93588, 0.08527, 0.99634, -0.00592, 50.88 },
	{ 34813.718, 64.604, 27274.574, -0.22017, -0.05773, 0.97375, 0.1144, 0.98983, 0.08455, 50.88 },
	{ 34814.03, 64.6, 27272.276, -0.72406, 0, 0.68974, 0.08406, 0.99255, 0.08824, 50.88 },
}
local SPOT = {
	{ "west end of the walk", 34789.5, 27272.5 },
	{ "before the watch case", 34806, 27275.5 },
	{ "green stand", 34818, 27279 },
	{ "pink sheet", 34824, 27277 },
	{ "past the yellow column", 34838, 27282 },
	{ "between the counters", 34823, 27259 },
	{ "back among the counters", 34842, 27262 },
	{ "middle of the walk", 34850, 27292 },
	{ "clothes shops", 34866, 27312 },
	{ "south end of the walk", 34865, 27337 },
}
-- rough / metal = pictures of their own; emit = shines by itself (then never a rough or metal picture with it)
local LOOK = {
	Counters = { tex = "atlas", rough = "atlas_r", metal = "atlas_m" },
	Cases = { tex = "atlas", rough = "atlas_r", metal = "atlas_m" },
	Goods = { tex = "atlas", rough = "atlas_r", metal = "atlas_m" },
	Furniture = { tex = "atlas", rough = "atlas_r" },
	Field = { tex = "atlas", rough = "atlas_r" },
	CeilFit = { tex = "atlas" },
	HallEdge = { tex = "atlas" },
	Floor = { tex = "floor", rough = "floor_r", tint = Color3.new(0.90, 0.87, 0.80) },
	Ceiling = { tex = "ceil", emit = 0.28, tint = Color3.new(0.84, 0.84, 0.84) },
	Glow = { tex = "glow", emit = 0.95 },
	ShopGlow = { tex = "glow", emit = 0.55, tint = Color3.new(0.78, 0.78, 0.78) },
	Glass = {},
}
local LAMP = { range = 42, bright = 0.6, color = C(255, 244, 230) }
local function map() return workspace:FindFirstChild("Yangon1to1") or workspace:FindFirstChild("Yangon") end
local function marks() return map() and map():FindFirstChild("Landmarks") end
local function centre() return marks() and marks():FindFirstChild("MyanmarCentre") end
local function home() return map() and (map():FindFirstChild("Interiors") or marks()) end
local function built() return home() and home():FindFirstChild(NAME) end
local function passage() return marks() and marks():FindFirstChild("Passage36") ~= nil end
local function store()
	local s = SS:FindFirstChild(OLD)
	if not s then
		s = Instance.new("Folder")
		s.Name, s.Parent = OLD, SS
	end
	return s
end
local function away(d)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = "Home36", d.Parent, d
	d.Parent = store()
end
-- ---------- a polygon against a turned box, in the box's own ground plan
local function plan(cf, size) -- half sizes in the ground plan: which local axes lie flat
	local u = cf.UpVector.Y
	if math.abs(u) > 0.9 then return cf.RightVector, -cf.LookVector, size.X / 2, size.Z / 2, size.Y / 2 end
	if math.abs(cf.RightVector.Y) > 0.9 then return cf.UpVector, -cf.LookVector, size.Y / 2, size.Z / 2, size.X / 2 end
	if math.abs(cf.LookVector.Y) > 0.9 then return cf.RightVector, cf.UpVector, size.X / 2, size.Y / 2, size.Z / 2 end
	return nil
end
local function inside(x, z, p)
	local c, j = false, #p
	for i = 1, #p do
		local a, b = p[i], p[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then c = not c end
		j = i
	end
	return c
end
-- 0 = apart, 1 = crosses, 2 = the box lies wholly in the polygon
local function rel(cx, cz, ax, az, bx, bz, ha, hb, p)
	local j = #p
	for i = 1, #p do
		local x0, z0, x1, z1 = p[j][1] - cx, p[j][2] - cz, p[i][1] - cx, p[i][2] - cz
		local u0, v0, u1, v1 = x0 * ax + z0 * az, x0 * bx + z0 * bz, x1 * ax + z1 * az, x1 * bx + z1 * bz
		local t0, t1, ok = 0, 1, true
		for _, q in { { u0, u1 - u0, ha }, { v0, v1 - v0, hb } } do
			if math.abs(q[2]) < 1e-6 then
				if math.abs(q[1]) >= q[3] then ok = false end
			else
				local a, b = (-q[3] - q[1]) / q[2], (q[3] - q[1]) / q[2]
				t0, t1 = math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
			end
		end
		if ok and t1 - t0 > 1e-4 then return 1 end
		j = i
	end
	return if inside(cx, cz, p) then 2 else 0
end
-- a volume: poly, lo, hi; lo / hi over the site's sloping plane when rl / rh, else world heights
local function span(v, x, z) return v.lo + 0, v.hi + 0 end
local function touches(p, v)
	local a, b, ha, hb, hy = plan(p.CFrame, p.Size)
	if not a then return 0 end
	local q = p.Position
	local lo, hi = span(v, q.X, q.Z)
	local tilt = math.abs(p.CFrame.UpVector.X) * ha + math.abs(p.CFrame.UpVector.Z) * hb
	if q.Y + hy + math.min(tilt, 3) < lo + 0.05 or q.Y - hy - math.min(tilt, 3) > hi - 0.05 then return 0 end
	return rel(q.X, q.Z, a.X, a.Z, b.X, b.Z, ha, hb, v.poly)
end
local STEP = 2.6 -- the finest piece along a slanted edge
local function carve(p, v, first) -- an upright or lying block loses the volume; the pieces look like it
	local out, home, made = {}, p.Parent, {}
	local function piece(x0, x1, y0, y1, z0, z1)
		if x1 - x0 < 0.05 or y1 - y0 < 0.05 or z1 - z0 < 0.05 then return end
		table.insert(out, { x0, x1, y0, y1, z0, z1 })
	end
	local up = p.CFrame.UpVector.Y > 0 and 1 or -1
	local h = p.Size.Y / 2
	local function go(x0, x1, z0, z1)
		local c = p.CFrame * V((x0 + x1) / 2, 0, (z0 + z1) / 2)
		local a, b = p.CFrame.RightVector, -p.CFrame.LookVector
		local r = rel(c.X, c.Z, a.X, a.Z, b.X, b.Z, (x1 - x0) / 2, (z1 - z0) / 2, v.poly)
		if r == 0 then piece(x0, x1, -h, h, z0, z1) return end
		local lo, hi = span(v, c.X, c.Z)
		local whole = lo <= c.Y - h - 1 and hi >= c.Y + h + 1
		local wide, deep = x1 - x0, z1 - z0
		if r == 2 and (whole or math.max(wide, deep) < 30) or math.max(wide, deep) <= STEP then
			if r == 1 and not inside(c.X, c.Z, v.poly) then piece(x0, x1, -h, h, z0, z1) return end
			local l0, l1 = (lo - c.Y) * up, (hi - c.Y) * up
			if l0 > l1 then l0, l1 = l1, l0 end
			piece(x0, x1, -h, math.min(h, l0), z0, z1)
			piece(x0, x1, math.max(-h, l1), h, z0, z1)
			return
		end
		if wide >= deep then local m = (x0 + x1) / 2 go(x0, m, z0, z1) go(m, x1, z0, z1)
		else local m = (z0 + z1) / 2 go(x0, x1, z0, m) go(x0, x1, m, z1) end
	end
	go(-p.Size.X / 2, p.Size.X / 2, -p.Size.Z / 2, p.Size.Z / 2)
	-- neighbours become one again: fewer parts
	local again = true
	while again do
		again = false
		for _, ax in { { 1, 2, 3, 4, 5, 6 }, { 5, 6, 3, 4, 1, 2 } } do
			local ix = {}
			for _, q in out do ix[string.format("%.2f %.2f %.2f %.2f %.2f", q[ax[1]], q[ax[3]], q[ax[4]], q[ax[5]], q[ax[6]])] = q end
			local dead = {}
			for _, q in out do
				if dead[q] then continue end
				local n = ix[string.format("%.2f %.2f %.2f %.2f %.2f", q[ax[2]], q[ax[3]], q[ax[4]], q[ax[5]], q[ax[6]])]
				if n and not dead[n] and n ~= q then q[ax[2]], dead[n], again = n[ax[2]], true, true end
			end
			local l = {}
			for _, q in out do if not dead[q] then table.insert(l, q) end end
			out = l
		end
	end
	for _, q in out do
		local c = p:Clone()
		c.Size = V(q[2] - q[1], q[4] - q[3], q[6] - q[5])
		c.CFrame = p.CFrame * CFrame.new((q[1] + q[2]) / 2, (q[3] + q[4]) / 2, (q[5] + q[6]) / 2)
		c:SetAttribute(MARK, true)
		c.Parent = home
		table.insert(made, c)
	end
	if first then away(p) else p:Destroy() end
	return made
end


function M.ids(t)
	for k, v in t do
		assert(IDS[k], "no such id: " .. tostring(k))
		IDS[k] = v
	end
	return "ids set"
end
local function missing()
	local o = {}
	for k, v in IDS do if v == 0 and not (k == "cut" and built()) then table.insert(o, "id " .. k) end end
	if not centre() then table.insert(o, "MyanmarCentre") end
	return o
end
-- the old meshes to open: where Passage36 has changed one already, the second version of it
local function cuts()
	local second, o = {}, {}
	if passage() then for _, e in CUT do if e.p then second[e.k] = true end end end
	for _, e in CUT do if (e.p == true) == (second[e.k] == true) then table.insert(o, e) end end
	return o
end
local function findCut(e)
	for _, d in centre():GetDescendants() do
		if d:IsA("MeshPart") and not d:GetAttribute(MARK) and d.Name:match("^%w+") == e.k and (d.Size - V(e.s[1], e.s[2], e.s[3])).Magnitude < 0.6 and (d.Position - V(e.c[1], e.c[2], e.c[3])).Magnitude < 1.5 then return d end
	end
	return nil
end
-- only its skin is in the spot (under 0.1 studs deep)
local function grazes(p)
	local a, b, ha, hb = plan(p.CFrame, p.Size)
	local q = p.Position
	return rel(q.X, q.Z, a.X, a.Z, b.X, b.Z, math.max(ha - 0.1, 0.02), math.max(hb - 0.1, 0.02), VOL.poly) == 0
end
-- old blocks in the spot: to cut, to park whole, and what stays as it is
local function found()
	local block, whole, rest, op = {}, {}, {}, OverlapParams.new()
	op.MaxParts = 0
	local x0, z0, x1, z1 = 1e9, 1e9, -1e9, -1e9
	for _, q in VOL.poly do x0, z0, x1, z1 = math.min(x0, q[1]), math.min(z0, q[2]), math.max(x1, q[1]), math.max(z1, q[2]) end
	for _, p in workspace:GetPartBoundsInBox(CFrame.new((x0 + x1) / 2, (VOL.lo + VOL.hi) / 2, (z0 + z1) / 2), V(x1 - x0, VOL.hi - VOL.lo, z1 - z0), op) do
		if p:IsA("Terrain") or p:FindFirstAncestor(NAME) or p:GetAttribute(MARK) and p:IsA("MeshPart") or p:FindFirstAncestorWhichIsA("Model") and p:FindFirstAncestorWhichIsA("Model"):FindFirstChildOfClass("Humanoid") then continue end
		local r = touches(p, VOL)
		if r == 1 and grazes(p) then continue end
		if r == 0 then continue end
		local block_ = p:IsA("Part") and p.Shape == Enum.PartType.Block and math.abs(p.CFrame.UpVector.Y) > 0.95
		if not p:IsDescendantOf(centre()) or p:IsA("MeshPart") then table.insert(rest, p)
		elseif r == 2 and p.Position.Y - p.Size.Y / 2 > VOL.lo - 0.1 and p.Position.Y + p.Size.Y / 2 < VOL.hi + 1.6 or p.Size.Magnitude < 7 then table.insert(whole, p)
		elseif block_ then table.insert(block, p)
		else table.insert(rest, p) end
	end
	return block, whole, rest
end
-- a splinter of a cut: too thin to stand on, seen by nobody
local function splinter(p) return p:GetAttribute(MARK) and math.min(p.Size.X, p.Size.Z) < 0.7 end
local function names(t)
	local n, o = {}, {}
	for _, p in t do
		local k = (p:IsA("MeshPart") and "mesh " or "") .. (if p:IsDescendantOf(centre()) then "" else p:GetFullName():gsub("%." .. p.Name .. "$", "") .. ".") .. p.Name .. (p.Transparency >= 1 and " (box)" or "")
		n[k] = (n[k] or 0) + 1
	end
	for k, v in n do table.insert(o, k .. " x" .. v) end
	table.sort(o)
	return table.concat(o, ", ")
end
function M.look()
	local m = missing()
	if not centre() then return "no MyanmarCentre" end
	local o = { "missing: " .. (#m == 0 and "nothing" or table.concat(m, ", ")), "Passage36 is " .. (passage() and "in" or "not in") .. ", the new part is " .. (built() and "in" or "not in") }
	for _, e in cuts() do if not findCut(e) then table.insert(o, ("old mesh not there: %s at %.0f %.0f %.0f"):format(e.k, e.c[1], e.c[2], e.c[3])) end end
	local b, w, r = found()
	table.insert(o, ("%d blocks to cut: %s\n%d go whole: %s\n%d stay (meshes of the cut list are opened by go): %s"):format(#b, names(b), #w, names(w), #r, names(r)))
	return table.concat(o, "\n")
end
-- how an uploaded model lies: scale and turn about the upright axis, measured from the places of its own meshes. rows = name -> { middle, size }
local function fit(rows, got)
	local n, a, b = 0, V(0, 0, 0), V(0, 0, 0)
	for k, r in rows do n += 1 a += got[k].Position b += V(r[1][1], r[1][2], r[1][3]) end
	a, b = a / n, b / n
	local sa, sb = 0, 0
	for k, r in rows do sa += (got[k].Position - a).Magnitude ^ 2 sb += (V(r[1][1], r[1][2], r[1][3]) - b).Magnitude ^ 2 end
	if sa < 1e-6 then return nil, 99, 0 end
	local k_, best, bestErr = math.sqrt(sb / sa), 0, math.huge
	for _, turn in { 0, 180 } do
		local R, worst = CFrame.Angles(0, math.rad(turn), 0), 0
		for k, r in rows do worst = math.max(worst, ((R * ((got[k].Position - a) * k_)) + b - V(r[1][1], r[1][2], r[1][3])).Magnitude) end
		if worst < bestErr then best, bestErr = turn, worst end
	end
	return CFrame.Angles(0, math.rad(best), 0), bestErr, k_, best
end
local function gather(model, want)
	local got = {}
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			local k = if want[d.Name] then d.Name elseif d.Parent and want[d.Parent.Name] then d.Parent.Name else nil
			if k then got[k] = d end
		end
	end
	for k in want do if not got[k] then return nil, k end end
	return got
end
-- the turned box a mesh fills in the world must be the box of the list
local function boxOf(cf, size)
	local a, b, c = cf.RightVector * size.X, cf.UpVector * size.Y, cf.LookVector * size.Z
	return V(math.abs(a.X) + math.abs(b.X) + math.abs(c.X), math.abs(a.Y) + math.abs(b.Y) + math.abs(c.Y), math.abs(a.Z) + math.abs(b.Z) + math.abs(c.Z))
end
local function pic(k) return "rbxassetid://" .. IDS[k] end
local function dress(d, kind)
	local l = LOOK[kind]
	for _, x in d:GetChildren() do x:Destroy() end
	d.Material, d.Color, d.TextureID, d.Reflectance, d.Transparency, d.DoubleSided = Enum.Material.SmoothPlastic, C(255, 255, 255), "", 0, 0, false
	if kind == "Glass" then
		d.Material, d.Transparency, d.Color, d.DoubleSided = Enum.Material.Glass, 0.9, C(200, 224, 218), true
		return
	end
	local s = Instance.new("SurfaceAppearance")
	s.ColorMap, s.AlphaMode = pic(l.tex), Enum.AlphaMode.Opaque
	if l.tint then s.Color = l.tint end
	if l.rough then s.RoughnessMap = pic(l.rough) end
	if l.metal then s.MetalnessMap = pic(l.metal) end
	if l.emit then
		s.EmissiveMaskContent = Content.fromUri(pic("white"))
		s.EmissiveStrength = l.emit
	end
	s.Parent = d
end
function M.go()
	local m = missing()
	if #m > 0 then return "nothing changed, missing: " .. table.concat(m, ", ") end
	local v1 = built()
	if SS:FindFirstChild(OLD) then return "nothing changed, already in or parts still parked: M.undo() or M.done() first" end
	if v1 and v1:GetAttribute("Version") == 2 then return "nothing changed: this version is in" end
	if v1 then for _, e in cuts() do if findCut(e) then return "nothing changed: the first version is in, but an old mesh is still closed: " .. e.k end end end
	-- everything is read and measured before the first old part moves
	local a, b = IS:LoadAsset(IDS.spot), if v1 then Instance.new("Folder") else IS:LoadAsset(IDS.cut)
	local function no(why) a:Destroy() b:Destroy() return "nothing changed: " .. why end
	local want, wantCut, list = {}, {}, if v1 then {} else cuts()
	for k, r in NEW do want[PRE .. k] = r end
	if not v1 then for _, e in CUT do if e.n then wantCut[e.n] = { e.nc, e.ns } end end end
	local got, lost = gather(a, want)
	if not got then return no("not in the spot model: " .. lost) end
	local old, lost2 = gather(b, wantCut)
	if not old then return no("not in the cut model: " .. lost2) end
	local R, err, k, turn = fit(want, got)
	if not R or err > 0.1 then return no(("the new meshes do not lie as in the file (%.2f studs off)"):format(err)) end
	local R2, err2, k2, turn2 = CFrame.new(), 0, 1, 0
	if not v1 then R2, err2, k2, turn2 = fit(wantCut, old) end
	if not R2 or err2 > 0.3 then return no(("the cut meshes do not lie as in the file (%.2f studs off)"):format(err2)) end
	local o = {}
	for name, r in want do if (boxOf(R * got[name].CFrame.Rotation, got[name].Size * k) - V(r[2][1], r[2][2], r[2][3])).Magnitude > 0.1 then table.insert(o, "size of " .. name) end end
	for name, r in wantCut do if (boxOf(R2 * old[name].CFrame.Rotation, old[name].Size * k2) - V(r[2][1], r[2][2], r[2][3])).Magnitude > 0.6 then table.insert(o, "size of " .. name) end end
	if #o > 0 then return no(table.concat(o, ", ")) end
	local block, whole = found()
	for _, e in list do
		local hit = findCut(e)
		if not hit then table.insert(o, ("not there: %s at %.0f %.0f %.0f"):format(e.k, e.c[1], e.c[2], e.c[3])) continue end
		if e.n then
			local src, r = old[e.n], hit:Clone()
			r:ApplyMesh(src)
			r.Size, r.CFrame = src.Size * k2, CFrame.new(e.nc[1], e.nc[2], e.nc[3]) * R2 * src.CFrame.Rotation
			r:SetAttribute(MARK, true)
			r.Parent = hit.Parent
			r.CollisionFidelity = Enum.CollisionFidelity.Box
		end
		away(hit)
	end
	-- cut, look again, cut finer: until nothing old is left inside
	local pieces, pass, nb, nw = 0, 0, #block, #whole
	if v1 then -- only splinters can be left from the first time: thin, unseen, made by the cut. They go, and come back with undo
		away(v1)
		for _, l in { block, whole } do for _, p in l do if splinter(p) then away(p) end end end
		block, whole = found()
		if #block + #whole > 0 then table.insert(o, "still inside, left alone: " .. names(block) .. names(whole)) end
		pass = 7
	end
	while #block + #whole > 0 and pass < 7 do
		pass += 1
		for _, p in whole do if p:GetAttribute(MARK) then p:Destroy() else away(p) end end -- a piece we made is not an old part
		for _, p in block do if splinter(p) then p:Destroy() else pieces += #carve(p, VOL, not p:GetAttribute(MARK)) end end
		STEP = math.max(STEP / 2, 0.15)
		block, whole = found()
	end
	STEP = 2.6
	if not v1 and #block + #whole > 0 then table.insert(o, (#block + #whole) .. " old blocks still touch the spot") end
	local top = Instance.new("Model")
	top.Name = NAME
	top:SetAttribute("Version", 2)
	local walls = Instance.new("Folder")
	walls.Name, walls.Parent = "Walls", top
	top.Parent = home()
	for name, r in want do
		local d, kind = got[name], name:sub(#PRE + 1)
		local cf, size = R * d.CFrame.Rotation, d.Size * k
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = kind, true, false, false, false, false
		d.Size, d.CFrame = size, CFrame.new(r[1][1], r[1][2], r[1][3]) * cf
		dress(d, kind)
		d.Parent = top
		d.CollisionFidelity = Enum.CollisionFidelity.Box -- after it is in the place: before that it is lost
		d.RenderFidelity = Enum.RenderFidelity.Automatic
	end
	for _, q in COLL do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = "Wall", true, false, false, 1
		p.Size, p.CFrame, p.Parent = V(q[4], q[5], q[6]), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0), walls
	end
	for _, q in LAMPS do
		local p, l = Instance.new("Part"), Instance.new("SpotLight")
		p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = "Lamp", true, false, false, false, false, 1
		p.Size, p.Position, p.Parent = V(0.2, 0.2, 0.2), V(q[1], q[2] + 2.4, q[3]), top
		l.Range, l.Brightness, l.Color, l.Shadows = LAMP.range, LAMP.bright, LAMP.color, false
		l.Angle, l.Face = 170, Enum.NormalId.Bottom -- shines down only: a lamp that shines all round makes bright patches on the ceiling
		l:SetAttribute("Full", LAMP.bright)
		l.Parent = p
		CS:AddTag(l, "LODLight")
	end
	top:SetAttribute("LitRoom", V(136, 14, 150)) -- client/DayCycle: shop light at every hour
	top:SetAttribute("LitAt", CFrame.new(34825, 66.4, 27275))
	a:Destroy()
	b:Destroy()
	if v1 then return ("%s: the first version is out, this one is in (model came turned by %d), %d splinters of the first cut parked. %s Now M.check()"):format(NAME, turn, nb + nw, table.concat(o, "; ")) end
	return ("%s in. New model came turned by %d, cut model by %d. %d old meshes opened, %d blocks cut into %d pieces, %d parked whole, %d passes. %s Now M.check()"):format(NAME, turn, turn2, #list, nb, pieces, nw, pass, table.concat(o, "; "))
end
function M.light(k)
	for _, l in built():GetDescendants() do if l:IsA("Light") then l.Brightness = l:GetAttribute("Full") * k end end
	return "lamps x " .. k
end
function M.glow(ceiling, fronts, signs)
	for kind, v in { Ceiling = ceiling, ShopGlow = fronts, Glow = signs } do built()[kind].SurfaceAppearance.EmissiveStrength = v end
	return "ok"
end
function M.metal(on)
	for kind, l in LOOK do if l.metal then built()[kind].SurfaceAppearance.MetalnessMap = if on then pic(l.metal) else "" end end
	return on and "metal" or "no metal"
end
local was
function M.cam(n)
	local c = workspace.CurrentCamera
	if not n then
		if was then c.CameraType, c.CFrame, c.FieldOfView = was[1], was[2], was[3] was = nil end
		return "camera back"
	end
	was = was or { c.CameraType, c.CFrame, c.FieldOfView }
	local q = CAMS[n]
	c.CameraType, c.FieldOfView = Enum.CameraType.Scriptable, q[10]
	c.CFrame = CFrame.fromMatrix(V(q[1], q[2], q[3]), V(q[4], q[5], q[6]), V(q[7], q[8], q[9]))
	return "camera " .. n .. " (window 16 : 9)"
end
function M.check()
	local top, bad = built(), {}
	if not top then return "not built" end
	for kind, r in NEW do
		local d = top:FindFirstChild(kind)
		if not d then table.insert(bad, "no mesh " .. kind) continue end
		if (d.Position - V(r[1][1], r[1][2], r[1][3])).Magnitude > 0.02 or (boxOf(d.CFrame, d.Size) - V(r[2][1], r[2][2], r[2][3])).Magnitude > 0.1 then table.insert(bad, kind .. " is not on its place") end
		if d.CanCollide or d.CollisionFidelity ~= Enum.CollisionFidelity.Box or not d.Anchored then table.insert(bad, kind .. " collides") end
		local s, l = d:FindFirstChildOfClass("SurfaceAppearance"), LOOK[kind]
		if l.tex and (not s or s.AlphaMode ~= Enum.AlphaMode.Opaque or s.ColorMap ~= pic(l.tex)) then table.insert(bad, kind .. " picture") end
	end
	local n = 0
	for _, l in top:GetDescendants() do if l:IsA("Light") then n += 1 if l.Shadows then table.insert(bad, "a lamp with shadow") end end end
	if n > 6 then table.insert(bad, n .. " lamps") end
	local rp, op, PFS = RaycastParams.new(), OverlapParams.new(), game:GetService("PathfindingService")
	rp.RespectCanCollide, op.RespectCanCollide = true, true
	for _, s in SPOT do
		local at = V(s[2], FLOOR, s[3])
		local hit = workspace:Raycast(at + V(0, 4, 0), V(0, -7, 0), rp)
		if not hit or math.abs(hit.Position.Y - at.Y) > 0.25 then table.insert(bad, s[1] .. ": floor at " .. (hit and ("%.2f"):format(hit.Position.Y) or "nothing")) end
		local p = workspace:GetPartBoundsInBox(CFrame.new(at + V(0, 3.1, 0)), V(1.8, 5, 1.8), op)[1]
		if p then table.insert(bad, s[1] .. " is not free: " .. p:GetFullName()) end
	end
	local path = PFS:CreatePath({ AgentRadius = 1, AgentHeight = 5, AgentCanJump = false })
	for i = 2, #SPOT do
		local ok = pcall(path.ComputeAsync, path, V(SPOT[i - 1][2], FLOOR + 1, SPOT[i - 1][3]), V(SPOT[i][2], FLOOR + 1, SPOT[i][3]))
		if not ok or path.Status ~= Enum.PathStatus.Success then table.insert(bad, "no way: " .. SPOT[i - 1][1] .. " to " .. SPOT[i][1]) end
	end
	local b, w = found()
	if #b + #w > 0 then table.insert(bad, "old parts still inside: " .. names(b) .. " / " .. names(w)) end
	for _, e in cuts() do if findCut(e) then table.insert(bad, "old mesh still closed: " .. e.k) end end
	return #bad == 0 and "FINE" or "WRONG:\n" .. table.concat(bad, "\n")
end
function M.undo()
	local n, top, old = 0, built(), SS:FindFirstChild(OLD)
	if top and not old then return "the old parts were thrown away by done(): no way back" end
	if not old then return "nothing to undo" end
	if marks():FindFirstChild("MallHall36") or home():FindFirstChild("MallHall36") then return "first undo MallHall36" end
	local first = old:FindFirstChild(NAME) -- the folder of the first version: then the cut old meshes stay cut
	if top then top:Destroy() end
	if not first then for _, d in centre():GetDescendants() do if d:GetAttribute(MARK) then d:Destroy() end end end
	for _, d in old:GetChildren() do
		local h = d:FindFirstChild("Home36")
		if h and h.Value then
			d.Parent = h.Value
			h:Destroy()
			n += 1
		end
	end
	if #old:GetChildren() == 0 then old:Destroy() end
	return n .. " old parts back"
end
function M.done()
	local old = SS:FindFirstChild(OLD)
	if not old then return "nothing parked" end
	local n = #old:GetChildren()
	old:Destroy()
	return n .. " old parts thrown away, no undo any more"
end
return M
