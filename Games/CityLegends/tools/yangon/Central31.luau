--!nocheck
--[[ The Central, Yangon (Kabar Aye Pagoda Road): shops, canopy, towers, forecourt, letters after satellite, OpenStreetMap and photos of 2025 and 2026.
Made by build/swarm31/central/spec.py (kit: hotels/luau31.py), 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { amb = 0, amb_e = 0, brk = 0, cgl = 0, fac = 0, gla = 0, gla_e = 0, gla_r = 0, hdg = 0, jet = 0, led = 0, lit = 0, pav = 0, sgn = 0, sgn_e = 0, tow = 0, wet = 0, wet_r = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.Central31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "Central31", function() return workspace.Yangon1to1.Landmarks:FindFirstChild("TheCentral") end
-- mesh: middle, size (map studs)
local NEW = {
	AMB = { { 34997.166, 65.195, 25297.303 }, { 128.453, 40.310, 467.728 } },
	BAL = { { 35168.243, 183.000, 25246.979 }, { 226.108, 214.000, 328.508 } },
	BRK = { { 34992.077, 46.110, 25317.595 }, { 147.846, 2.920, 519.190 } },
	CAN = { { 35003.496, 69.000, 25284.060 }, { 84.473, 49.300, 108.040 } },
	CGL = { { 35003.496, 90.410, 25284.060 }, { 82.916, 6.120, 106.482 } },
	FAC = { { 35099.330, 168.000, 25195.282 }, { 367.340, 254.000, 776.451 } },
	GLA = { { 35115.466, 166.975, 25153.299 }, { 334.376, 243.250, 710.382 } },
	HDG = { { 34944.985, 47.988, 25340.622 }, { 58.450, 4.865, 485.570 } },
	JET = { { 34956.969, 50.236, 25523.214 }, { 19.102, 8.343, 19.005 } },
	LED = { { 34976.447, 80.000, 25469.905 }, { 57.339, 7.700, 28.787 } },
	LET = { { 34938.589, 54.246, 25563.479 }, { 39.491, 10.789, 30.702 } },
	LIT = { { 35166.738, 175.075, 25247.274 }, { 217.079, 182.500, 321.151 } },
	OBJ = { { 35009.372, 60.600, 25179.117 }, { 157.585, 36.000, 766.156 } },
	PAV = { { 35011.500, 46.725, 25310.086 }, { 165.000, 2.750, 507.827 } },
	RAI = { { 34953.734, 52.820, 25321.351 }, { 66.673, 15.540, 504.492 } },
	SGN = { { 35015.007, 55.660, 25280.172 }, { 125.439, 8.480, 431.994 } },
	STL = { { 35114.801, 65.250, 25274.592 }, { 337.687, 38.400, 423.059 } },
	STP = { { 35032.299, 45.060, 25486.684 }, { 87.402, 6.120, 93.367 } },
	TOW = { { 35167.848, 172.000, 25247.454 }, { 219.377, 192.000, 322.170 } },
	WET = { { 34956.852, 46.215, 25522.814 }, { 27.296, 0.510, 26.858 } },
	WLK = { { 34935.395, 44.767, 25292.220 }, { 58.510, 1.107, 416.340 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 35021.183, 57.000, 25151.041 }, { 169.000, 34.000, 50.000 }, -1.71029, "North" },
	{ { 35021.183, 66.850, 25151.041 }, { 169.000, 16.300, 57.500 }, -1.71029, "NorthUp" },
	{ { 34983.196, 56.825, 25392.610 }, { 124.000, 33.650, 48.000 }, -1.67659, "South" },
	{ { 34983.196, 66.500, 25392.610 }, { 124.000, 16.300, 56.000 }, -1.67659, "SouthUp" },
	{ { 34938.697, 57.825, 25459.158 }, { 6.127, 35.650, 16.000 }, -1.56382, "Round" },
	{ { 34939.624, 57.825, 25466.854 }, { 6.127, 35.650, 16.000 }, -1.33827, "Round" },
	{ { 34942.247, 57.825, 25474.148 }, { 6.127, 35.650, 16.000 }, -1.11272, "Round" },
	{ { 34946.436, 57.825, 25480.671 }, { 6.127, 35.650, 16.000 }, -0.88717, "Round" },
	{ { 34951.977, 57.825, 25486.091 }, { 6.127, 35.650, 16.000 }, -0.66162, "Round" },
	{ { 34958.590, 57.825, 25490.136 }, { 6.127, 35.650, 16.000 }, -0.43607, "Round" },
	{ { 34965.941, 57.825, 25492.598 }, { 6.127, 35.650, 16.000 }, -0.21052, "Round" },
	{ { 34973.655, 57.825, 25493.355 }, { 6.127, 35.650, 16.000 }, 0.01503, "Round" },
	{ { 34981.344, 57.825, 25492.367 }, { 6.127, 35.650, 16.000 }, 0.24058, "Round" },
	{ { 34988.617, 57.825, 25489.684 }, { 6.127, 35.650, 16.000 }, 0.46613, "Round" },
	{ { 34995.105, 57.825, 25485.443 }, { 6.127, 35.650, 16.000 }, 0.69168, "Round" },
	{ { 35000.481, 57.825, 25479.858 }, { 6.127, 35.650, 16.000 }, 0.91723, "Round" },
	{ { 35004.472, 57.825, 25473.213 }, { 6.127, 35.650, 16.000 }, 1.14278, "Round" },
	{ { 35008.736, 57.825, 25466.357 }, { 14.343, 35.650, 16.000 }, 0.97244, "Round" },
	{ { 35073.500, 58.000, 25237.500 }, { 331.813, 36.000, 24.000 }, -1.64145, "Podium" },
	{ { 35120.000, 58.000, 25245.000 }, { 316.644, 36.000, 70.000 }, -1.63522, "Podium" },
	{ { 35175.000, 58.000, 25180.000 }, { 168.788, 36.000, 60.000 }, -1.75614, "Podium" },
	{ { 35238.500, 58.000, 25137.500 }, { 71.069, 36.000, 42.000 }, -0.76366, "Podium" },
	{ { 35096.778, 183.000, 25222.377 }, { 96.873, 214.000, 35.413 }, 1.40905, "TowerA" },
	{ { 35143.930, 183.000, 25215.588 }, { 85.211, 214.000, 68.504 }, 1.03497, "TowerB" },
	{ { 35167.001, 183.000, 25144.885 }, { 123.802, 214.000, 35.791 }, 0.95814, "TowerC" },
	{ { 35226.416, 183.000, 25145.984 }, { 83.334, 214.000, 72.135 }, -2.53897, "TowerD" },
	{ { 35114.818, 183.000, 25345.483 }, { 131.578, 214.000, 99.342 }, 1.45971, "TowerE" },
	{ { 34957.476, 45.189, 25177.000 }, { 159.366, 6.377, 3.000 }, -1.70180, "Hedge" },
	{ { 34936.899, 45.001, 25355.000 }, { 94.236, 6.001, 3.000 }, -1.64151, "Hedge" },
	{ { 34923.176, 45.490, 25509.000 }, { 46.533, 6.981, 3.000 }, -1.72228, "Hedge" },
	{ { 34985.868, 52.690, 25070.000 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34983.235, 52.525, 25090.600 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34980.603, 52.360, 25111.200 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34977.970, 52.250, 25131.800 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34975.337, 52.250, 25152.400 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34972.705, 52.250, 25173.000 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34970.072, 52.250, 25193.600 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34967.439, 52.250, 25214.200 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34964.807, 52.250, 25234.800 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34952.129, 52.250, 25334.000 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34949.496, 52.250, 25354.600 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34946.863, 52.250, 25375.200 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34944.231, 52.250, 25395.800 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34941.598, 52.250, 25416.400 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34938.965, 52.250, 25437.000 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34936.333, 52.250, 25457.600 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34933.700, 52.250, 25478.200 }, { 1.600, 15.800, 1.600 }, -1.69793, "Post" },
	{ { 34979.328, 46.662, 25111.000 }, { 78.634, 4.400, 0.400 }, -1.69791, "Rail" },
	{ { 34968.976, 46.550, 25192.000 }, { 72.586, 4.400, 0.400 }, -1.69791, "Rail" },
	{ { 34946.228, 46.550, 25370.000 }, { 60.488, 4.400, 0.400 }, -1.69791, "Rail" },
	{ { 34937.026, 46.550, 25442.000 }, { 72.586, 4.400, 0.400 }, -1.69791, "Rail" },
	{ { 35036.323, 42.863, 25078.000 }, { 107.354, 5.726, 40.000 }, 0.00000, "Pave" },
	{ { 35033.767, 42.729, 25118.000 }, { 112.466, 5.458, 40.000 }, 0.00000, "Pave" },
	{ { 35031.211, 42.675, 25158.000 }, { 117.578, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35028.655, 42.675, 25198.000 }, { 122.690, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35026.099, 42.675, 25238.000 }, { 127.802, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35023.543, 42.675, 25278.000 }, { 132.914, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35020.987, 42.675, 25318.000 }, { 138.026, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35018.431, 42.675, 25358.000 }, { 143.138, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35015.875, 42.675, 25398.000 }, { 148.250, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35013.319, 42.675, 25438.000 }, { 153.362, 5.350, 40.000 }, 0.00000, "Pave" },
	{ { 35011.210, 42.684, 25471.000 }, { 157.580, 5.369, 26.000 }, 0.00000, "Pave" },
	{ { 34980.220, 65.000, 25264.122 }, { 3.200, 50.000, 3.200 }, -1.69108, "Column" },
	{ { 35028.867, 65.000, 25270.002 }, { 3.200, 50.000, 3.200 }, -1.69108, "Column" },
	{ { 34976.140, 65.000, 25297.878 }, { 3.200, 50.000, 3.200 }, -1.69108, "Column" },
	{ { 35024.787, 65.000, 25303.758 }, { 3.200, 50.000, 3.200 }, -1.69108, "Column" },
	{ { 35003.470, 45.325, 25474.189 }, { 30.575, 4.650, 5.200 }, -1.43373, "Step" },
	{ { 34998.411, 44.875, 25475.566 }, { 33.175, 3.750, 5.200 }, -1.43373, "Step" },
	{ { 34993.352, 44.425, 25476.943 }, { 35.775, 2.850, 5.200 }, -1.43373, "Step" },
	{ { 35011.902, 45.325, 25497.536 }, { 21.300, 4.650, 5.200 }, -0.92730, "Step" },
	{ { 35007.707, 44.875, 25500.609 }, { 23.900, 3.750, 5.200 }, -0.92730, "Step" },
	{ { 35003.511, 44.425, 25503.682 }, { 26.500, 2.850, 5.200 }, -0.92730, "Step" },
	{ { 35028.745, 45.325, 25511.279 }, { 23.661, 4.650, 5.200 }, -0.46365, "Step" },
	{ { 35026.235, 44.875, 25515.838 }, { 26.261, 3.750, 5.200 }, -0.46365, "Step" },
	{ { 35023.725, 44.425, 25520.397 }, { 28.861, 2.850, 5.200 }, -0.46365, "Step" },
	{ { 35052.403, 45.325, 25518.539 }, { 27.606, 4.650, 5.200 }, -0.15265, "Step" },
	{ { 35051.210, 44.875, 25523.616 }, { 30.206, 3.750, 5.200 }, -0.15265, "Step" },
	{ { 35050.016, 44.425, 25528.694 }, { 32.806, 2.850, 5.200 }, -0.15265, "Step" },
	{ { 35040.000, 45.050, 25473.000 }, { 66.000, 6.100, 30.000 }, 0.00000, "Terrace" },
	{ { 35045.000, 45.050, 25495.000 }, { 56.000, 6.100, 14.000 }, 0.00000, "Terrace" },
	{ { 35053.000, 45.050, 25507.000 }, { 34.000, 6.100, 10.000 }, 0.00000, "Terrace" },
	{ { 35057.500, 45.050, 25514.500 }, { 19.000, 6.100, 5.000 }, 0.00000, "Terrace" },
	{ { 35040.000, 44.825, 25455.000 }, { 64.000, 5.650, 6.000 }, 0.00000, "Terrace" },
	{ { 35040.500, 44.425, 25449.000 }, { 63.000, 4.850, 6.000 }, 0.00000, "Terrace" },
	{ { 35042.000, 44.000, 25442.500 }, { 60.000, 4.000, 7.000 }, 0.00000, "Terrace" },
	{ { 35027.941, 55.600, 25475.050 }, { 28.000, 17.000, 0.800 }, -1.23755, "Wall" },
	{ { 35022.000, 54.100, 25488.500 }, { 5.000, 12.000, 5.000 }, -2.44346, "Plinth" },
	{ { 35058.000, 52.600, 25503.500 }, { 32.000, 9.000, 9.000 }, 0.02000, "Container" },
	{ { 35061.000, 52.600, 25491.000 }, { 24.000, 9.000, 9.000 }, 0.02000, "Container" },
	{ { 35062.000, 61.600, 25491.500 }, { 28.000, 9.000, 9.000 }, 0.02000, "Container" },
	{ { 34937.460, 51.546, 25562.667 }, { 46.000, 9.000, 3.000 }, -0.65990, "Letters" },
	{ { 34930.000, 45.373, 25573.000 }, { 40.000, 6.746, 11.000 }, -0.55000, "Bed" },
	{ { 34933.156, 46.449, 25487.185 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34932.303, 46.572, 25493.676 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34931.450, 46.695, 25500.167 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34930.900, 46.818, 25506.645 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34931.278, 46.941, 25513.082 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34931.657, 47.063, 25519.519 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34933.051, 47.181, 25525.729 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34934.956, 47.297, 25531.825 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34937.107, 47.410, 25537.787 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34940.976, 47.506, 25542.816 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34944.845, 47.601, 25547.846 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34949.656, 47.677, 25551.853 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34954.996, 47.742, 25555.286 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34960.441, 47.803, 25558.476 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34966.657, 47.829, 25559.858 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34972.873, 47.856, 25561.239 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34979.143, 47.868, 25561.876 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34985.526, 47.850, 25560.964 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34991.908, 47.833, 25560.052 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34998.272, 47.813, 25559.012 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35004.485, 47.774, 25556.941 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35010.698, 47.735, 25554.870 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35016.910, 47.695, 25552.799 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35023.123, 47.656, 25550.728 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35029.234, 47.610, 25548.331 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35035.320, 47.563, 25545.852 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35041.405, 47.516, 25543.373 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35047.490, 47.469, 25540.894 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35053.496, 47.419, 25538.239 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 35059.374, 47.363, 25535.301 }, { 0.700, 4.000, 0.700 }, 0.00000, "Bollard" },
	{ { 34969.400, 52.920, 25088.000 }, { 4.600, 15.000, 1.000 }, -0.12713, "ParkSign" },
	{ { 35047.300, 60.300, 24847.425 }, { 62.000, 36.600, 88.000 }, -0.15384, "Gallery" },
	{ { 35006.612, 43.732, 25488.000 }, { 152.376, 3.464, 8.000 }, 0.00000, "Fore" },
	{ { 35006.677, 43.808, 25496.000 }, { 153.846, 3.616, 8.000 }, 0.00000, "Fore" },
	{ { 35005.483, 43.884, 25504.000 }, { 152.799, 3.768, 8.000 }, 0.00000, "Fore" },
	{ { 35003.529, 43.960, 25512.000 }, { 148.235, 3.920, 8.000 }, 0.00000, "Fore" },
	{ { 35001.647, 44.036, 25520.000 }, { 143.529, 4.072, 8.000 }, 0.00000, "Fore" },
	{ { 35000.526, 44.112, 25528.000 }, { 137.301, 4.224, 8.000 }, 0.00000, "Fore" },
	{ { 34998.188, 44.188, 25536.000 }, { 127.625, 4.376, 8.000 }, 0.00000, "Fore" },
	{ { 34992.126, 44.264, 25544.000 }, { 105.021, 4.528, 8.000 }, 0.00000, "Fore" },
	{ { 34985.778, 44.340, 25552.000 }, { 78.444, 4.680, 8.000 }, 0.00000, "Fore" },
	{ { 34980.000, 44.416, 25560.000 }, { 42.000, 4.832, 8.000 }, 0.00000, "Fore" },
	{ { 34980.586, 43.713, 25068.082 }, { 22.671, 3.425, 6.400 }, -1.69791, "Lane" },
	{ { 34974.139, 43.753, 25067.258 }, { 22.671, 3.506, 6.600 }, -1.69791, "Lane" },
	{ { 34977.903, 43.638, 25089.082 }, { 22.671, 3.276, 6.400 }, -1.69791, "Lane" },
	{ { 34971.455, 43.669, 25088.258 }, { 22.671, 3.339, 6.600 }, -1.69791, "Lane" },
	{ { 34975.219, 43.550, 25110.082 }, { 22.671, 3.101, 6.400 }, -1.69791, "Lane" },
	{ { 34968.771, 43.602, 25109.258 }, { 22.671, 3.204, 6.600 }, -1.69791, "Lane" },
	{ { 34972.535, 43.492, 25131.082 }, { 22.671, 2.985, 6.400 }, -1.69791, "Lane" },
	{ { 34966.087, 43.546, 25130.258 }, { 22.671, 3.092, 6.600 }, -1.69791, "Lane" },
	{ { 34969.851, 43.490, 25152.082 }, { 22.671, 2.980, 6.400 }, -1.69791, "Lane" },
	{ { 34963.404, 43.540, 25151.258 }, { 22.671, 3.079, 6.600 }, -1.69791, "Lane" },
	{ { 34967.167, 43.473, 25173.082 }, { 22.671, 2.947, 6.400 }, -1.69791, "Lane" },
	{ { 34960.720, 43.490, 25172.258 }, { 22.671, 2.980, 6.600 }, -1.69791, "Lane" },
	{ { 34964.484, 43.444, 25194.082 }, { 22.671, 2.888, 6.400 }, -1.69791, "Lane" },
	{ { 34958.036, 43.438, 25193.258 }, { 22.671, 2.876, 6.600 }, -1.69791, "Lane" },
	{ { 34961.800, 43.448, 25215.082 }, { 22.671, 2.896, 6.400 }, -1.69791, "Lane" },
	{ { 34955.352, 43.414, 25214.258 }, { 22.671, 2.829, 6.600 }, -1.69791, "Lane" },
	{ { 34959.116, 43.440, 25236.082 }, { 22.671, 2.881, 6.400 }, -1.69791, "Lane" },
	{ { 34952.668, 43.392, 25235.258 }, { 22.671, 2.784, 6.600 }, -1.69791, "Lane" },
	{ { 34956.432, 43.438, 25257.082 }, { 22.671, 2.876, 6.400 }, -1.69791, "Lane" },
	{ { 34949.985, 43.385, 25256.258 }, { 22.671, 2.769, 6.600 }, -1.69791, "Lane" },
	{ { 34953.748, 43.434, 25278.082 }, { 22.671, 2.868, 6.400 }, -1.69791, "Lane" },
	{ { 34947.301, 43.373, 25277.258 }, { 22.671, 2.746, 6.600 }, -1.69791, "Lane" },
	{ { 34951.065, 43.434, 25299.082 }, { 22.671, 2.868, 6.400 }, -1.69791, "Lane" },
	{ { 34944.617, 43.373, 25298.258 }, { 22.671, 2.747, 6.600 }, -1.69791, "Lane" },
	{ { 34948.381, 43.437, 25320.082 }, { 22.671, 2.874, 6.400 }, -1.69791, "Lane" },
	{ { 34941.933, 43.382, 25319.258 }, { 22.671, 2.764, 6.600 }, -1.69791, "Lane" },
	{ { 34945.697, 43.437, 25341.082 }, { 22.671, 2.874, 6.400 }, -1.69791, "Lane" },
	{ { 34939.249, 43.407, 25340.258 }, { 22.671, 2.813, 6.600 }, -1.69791, "Lane" },
	{ { 34943.013, 43.458, 25362.082 }, { 22.671, 2.917, 6.400 }, -1.69791, "Lane" },
	{ { 34936.566, 43.446, 25361.258 }, { 22.671, 2.891, 6.600 }, -1.69791, "Lane" },
	{ { 34940.329, 43.470, 25383.082 }, { 22.671, 2.941, 6.400 }, -1.69791, "Lane" },
	{ { 34933.882, 43.481, 25382.258 }, { 22.671, 2.962, 6.600 }, -1.69791, "Lane" },
	{ { 34937.646, 43.472, 25404.082 }, { 22.671, 2.944, 6.400 }, -1.69791, "Lane" },
	{ { 34931.198, 43.485, 25403.258 }, { 22.671, 2.970, 6.600 }, -1.69791, "Lane" },
	{ { 34934.962, 43.553, 25425.082 }, { 22.671, 3.107, 6.400 }, -1.69791, "Lane" },
	{ { 34932.278, 43.580, 25446.082 }, { 22.671, 3.160, 6.400 }, -1.69791, "Lane" },
	{ { 34929.594, 43.642, 25467.082 }, { 22.671, 3.284, 6.400 }, -1.69791, "Lane" },
	{ { 34926.977, 43.704, 25491.193 }, { 28.618, 3.409, 6.400 }, -1.66407, "Lane" },
	{ { 34926.206, 43.799, 25513.694 }, { 18.529, 3.597, 6.400 }, -1.51204, "Lane" },
	{ { 34919.717, 43.855, 25514.075 }, { 18.529, 3.711, 6.600 }, -1.51204, "Lane" },
	{ { 34929.350, 43.940, 25530.984 }, { 18.263, 3.881, 6.400 }, -1.26791, "Lane" },
	{ { 34923.146, 43.966, 25532.923 }, { 18.263, 3.931, 6.600 }, -1.26791, "Lane" },
	{ { 34937.384, 44.067, 25546.512 }, { 17.901, 4.134, 6.400 }, -0.91510, "Lane" },
	{ { 34932.232, 44.071, 25550.475 }, { 17.901, 4.142, 6.600 }, -0.91510, "Lane" },
	{ { 34950.215, 44.246, 25558.276 }, { 18.143, 4.491, 6.400 }, -0.57134, "Lane" },
	{ { 34946.701, 44.383, 25563.744 }, { 18.143, 4.766, 6.600 }, -0.57134, "Lane" },
	{ { 34967.284, 44.334, 25565.221 }, { 19.939, 4.669, 6.400 }, -0.21867, "Lane" },
	{ { 34965.874, 44.512, 25571.567 }, { 19.939, 5.023, 6.600 }, -0.21867, "Lane" },
	{ { 34987.967, 44.381, 25565.767 }, { 22.713, 4.763, 6.400 }, 0.14190, "Lane" },
	{ { 34988.886, 44.636, 25572.202 }, { 22.713, 5.271, 6.600 }, 0.14190, "Lane" },
}
local MAT = {
	FAC = { tex = "fac", shadow = true, thin = true },
	STL = { tex = "fac", thin = true },
	CAN = { tex = "fac", shadow = true, thin = true },
	BAL = { tex = "fac", thin = true },
	RAI = { tex = "fac", thin = true },
	OBJ = { tex = "fac", shadow = true, thin = true },
	STP = { tex = "fac", thin = true },
	LET = { tex = "fac", shadow = true, thin = true },
	TOW = { tex = "tow", shadow = true, thin = true },
	PAV = { tex = "pav", thin = true },
	WLK = { tex = "pav", thin = true },
	BRK = { tex = "brk", thin = true },
	HDG = { tex = "hdg", thin = true },
	GLA = { sa = { C = "gla", E = "gla_e", R = "gla_r" }, glow = 1.3, thin = true },
	AMB = { sa = { C = "amb", E = "amb_e" }, glow = 1.4, thin = true },
	LED = { sa = { C = "led", E = "led" }, glow = 1.5, thin = true },
	SGN = { sa = { C = "sgn", E = "sgn_e" }, glow = 1.1, thin = true },
	CGL = { sa = { C = "cgl" }, alpha = true, thin = true },
	WET = { sa = { C = "wet", R = "wet_r" }, thin = true },
	LIT = { sa = { C = "lit", E = "lit" }, nightonly = true, thin = true },
	JET = { sa = { C = "jet", E = "jet" }, nightonly = true, alpha = true, two = true, thin = true },
}
local FR = CFrame.fromMatrix(V(0.0, 0, 0.0), V(1.0, 0, 0.0), Vector3.yAxis) -- a = X, b = Z of this frame
local function put(a, y, b) return FR * CFrame.new(a, y, b) end

local T = { n = 0, m = 0 }
local function store()
	local s = SS:FindFirstChild(NAME .. "Old") or Instance.new("Folder")
	s.Name, s.Parent = NAME .. "Old", SS
	return s
end
function T.note(o, key, v)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = key, v, o
end
function T.away(p) -- out of the world, back with undo()
	if not p then return end
	T.note(p, "Home31", p.Parent)
	p.Parent = store()
	T.n += 1
end
function T.alter(p, props) -- the old one waits in the store, a changed copy stands in its place under the same name
	if not p then return nil end
	local c, home = p:Clone(), p.Parent
	for k, v in props do
		if k == "bare" then for _, x in c:GetChildren() do if x:IsA("Texture") or x:IsA("Decal") or x:IsA("SurfaceGui") then x:Destroy() end end else c[k] = v end
	end
	T.away(p)
	CS:AddTag(c, NAME .. "New")
	c.Parent = home
	T.m += 1
	return c
end
function T.span(p, a0, a1, y0, y1, b0, b1, more) -- the same part with other ends
	local t = more or {}
	t.Size, t.CFrame = V(a1 - a0, y1 - y0, b1 - b0), put((a0 + a1) / 2, (y0 + y1) / 2, (b0 + b1) / 2)
	return T.alter(p, t)
end
function T.each(folder, names, fn) -- fn(part, a, y, b) for every child (deep) with one of the names
	if not folder then return end
	local want = {}
	for _, n in names do want[n] = true end
	for _, d in folder:GetDescendants() do
		if want[d.Name] and (d:IsA("BasePart") or d:IsA("Model")) and d:IsDescendantOf(folder) then
			local q = FR:PointToObjectSpace(d:GetPivot().Position)
			fn(d, q.X, q.Y, q.Z)
		end
	end
end
function T.new(parent, name, a0, a1, y0, y1, b0, b1, props)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = name, true, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame = V(a1 - a0, y1 - y0, b1 - b0), put((a0 + a1) / 2, (y0 + y1) / 2, (b0 + b1) / 2)
	for k, v in props or {} do p[k] = v end
	CS:AddTag(p, NAME .. "New")
	p.Parent = parent
	return p
end
function T.save(a0, a1, y0, y1, b0, b1) -- keeps the ground of this box for undo()
	local lo, hi = V(1e9, y0, 1e9), V(-1e9, y1, -1e9)
	for _, a in { a0, a1 } do for _, b in { b0, b1 } do local q = put(a, 0, b).Position lo, hi = V(math.min(lo.X, q.X), y0, math.min(lo.Z, q.Z)), V(math.max(hi.X, q.X), y1, math.max(hi.Z, q.Z)) end end
	local r0, r1 = V(lo.X // 4 - 1, lo.Y // 4 - 1, lo.Z // 4 - 1), V(hi.X // 4 + 1, hi.Y // 4 + 1, hi.Z // 4 + 1)
	local s = workspace.Terrain:CopyRegion(Region3int16.new(Vector3int16.new(r0.X, r0.Y, r0.Z), Vector3int16.new(r1.X, r1.Y, r1.Z)))
	s.Name = "Ground"
	s:SetAttribute("Corner", r0)
	s.Parent = store()
end
function T.paint(a0, a1, y0, y1, b0, b1, from, to) -- other ground material inside this turned box (call T.save first)
	for a = a0 + 2, a1 - 2, 4 do
		for b = b0 + 2, b1 - 2, 4 do
			local c = put(a, 0, b).Position
			local x, z = c.X // 4 * 4, c.Z // 4 * 4
			for _, f in from do workspace.Terrain:ReplaceMaterial(Region3.new(V(x, y0 // 4 * 4, z), V(x + 4, y1 // 4 * 4 + 4, z + 4)), 4, f, to) end
		end
	end
end
function T.top(a, b, ex) -- height of what lies under a point (parts of `ex` do not count)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, ex or {}
	local h = workspace:Raycast(put(a, 200, b).Position, V(0, -190, 0), rp)
	return h and h.Position.Y
end
local function look(p, t, pic)
	local s = Instance.new("SurfaceAppearance")
	local W = { C = "ColorMap", N = "NormalMap", R = "RoughnessMap", M = "MetalnessMap" }
	for k, n in t do
		if k == "E" then s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. pic[n]) else s[W[k]] = "rbxassetid://" .. pic[n] end
	end
	s.EmissiveStrength = 0
	s.Parent = p
	return s
end
local function dress(d, k, e, pic)
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local t = MAT[k]
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
	d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, t.thin and Enum.RenderFidelity.Precise or Enum.RenderFidelity.Automatic
	d.DoubleSided, d.TextureID, d.Size, d.CFrame = t.two == true, "", V(unpack(e[2])), CFrame.new(unpack(e[1]))
	-- (Fabric is matte: SmoothPlastic mirrors the sun and headlights as a white glare on flat walls and floors)
	d.Material, d.Color, d.CastShadow = t.tex and Enum.Material.Fabric or Enum.Material.SmoothPlastic, C(255, 255, 255), t.shadow == true
	if t.tex then d.TextureID = "rbxassetid://" .. pic[t.tex] end
	if t.sa then
		local s = look(d, t.sa, pic)
		if t.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
		if t.tint then s.EmissiveTint = t.tint end
		if t.color then s.Color = t.color end
	end
	if t.glow then d:SetAttribute("Glow", t.glow) end
	if t.glow or t.nightonly then CS:AddTag(d, "FacadeNight") end -- (without Glow the game hides it by day)
end
local SITE = { { 34917.1, 25578.2 }, { 34919.3, 25580.5 }, { 34928.4, 25583.5 }, { 34958.0, 25582.1 }, { 34965.0, 25581.1 }, { 34974.3, 25578.7 }, { 34974.9, 25577.1 }, { 34994.3, 25574.9 }, { 35002.5, 25572.7 }, { 35042.0, 25559.3 }, { 35065.7, 25548.9 }, { 35065.9, 25534.2 }, { 35084.0, 25500.0 }, { 35078.0, 25440.0 }, { 35060.0, 25418.0 }, { 35057.9, 25412.4 }, { 35158.0, 25414.0 }, { 35163.0, 25366.0 }, { 35176.0, 25287.0 }, { 35180.0, 25232.0 }, { 35202.0, 25206.0 }, { 35256.0, 25177.0 }, { 35283.0, 25147.0 }, { 35241.0, 25090.0 }, { 35212.0, 25099.9 }, { 35190.0, 25083.0 }, { 35171.8, 25095.9 }, { 35120.0, 25077.0 }, { 35094.4, 25073.2 }, { 35094.0, 25064.5 }, { 35044.9, 25058.6 }, { 35018.4, 25056.2 }, { 34971.1, 25058.3 }, { 34930.8, 25363.9 }, { 34932.1, 25436.9 }, { 34918.2, 25528.1 }, { 34919.3, 25532.4 }, { 34917.3, 25533.9 }, { 34915.8, 25546.7 }, { 34915.7, 25568.3 } } -- everything the new place covers
local WALLS = { { { 35016.8, 25061.6 }, { 35013.4, 25062.5 }, { 35004.1, 25071.5 }, { 34981.9, 25230.5 }, { 34985.3, 25233.9 }, { 35037.5, 25241.0 }, { 35040.8, 25237.6 }, { 35063.8, 25073.1 }, { 35060.9, 25069.8 } }, { { 34967.2, 25325.5 }, { 34964.3, 25326.4 }, { 34962.8, 25329.1 }, { 34948.7, 25461.8 }, { 34958.7, 25481.1 }, { 34961.9, 25482.8 }, { 34978.6, 25479.7 }, { 35006.5, 25455.6 }, { 35019.5, 25334.7 }, { 35018.6, 25332.2 }, { 35016.3, 25330.8 } }, { { 35079.1, 25070.0 }, { 35078.0, 25070.8 }, { 35065.0, 25149.8 }, { 35052.0, 25249.9 }, { 35044.0, 25319.9 }, { 35040.0, 25391.3 }, { 35043.1, 25402.5 }, { 35054.8, 25413.0 }, { 35158.2, 25415.0 }, { 35164.0, 25366.1 }, { 35177.0, 25287.2 }, { 35181.0, 25232.4 }, { 35202.6, 25206.8 }, { 35256.6, 25177.8 }, { 35284.0, 25146.8 }, { 35241.3, 25089.1 }, { 35212.2, 25098.9 }, { 35189.9, 25082.0 }, { 35171.8, 25094.9 }, { 35120.2, 25076.0 } }, { { 34990.6, 25454.8 }, { 34990.1, 25460.9 }, { 34994.8, 25492.7 }, { 35010.5, 25514.3 }, { 35037.9, 25527.8 }, { 35066.7, 25532.0 }, { 35072.2, 25530.6 }, { 35076.6, 25527.1 }, { 35088.2, 25506.8 }, { 35090.0, 25500.4 }, { 35085.8, 25437.7 }, { 35084.5, 25433.6 }, { 35081.0, 25429.2 }, { 35074.6, 25426.2 }, { 35032.6, 25418.2 }, { 35026.1, 25418.6 }, { 35004.8, 25427.0 }, { 35000.2, 25430.0 }, { 34997.1, 25434.5 } } } -- both shop blocks, podium, terrace: nothing old may stand in here
local LEDS = { { 34947.677, 25459.13, 5.697, -1.0, 0.007, 0.0 }, { 34948.362, 25464.785, 5.767, -0.9731, 0.2304, 5.63 }, { 34950.302, 25470.177, 5.767, -0.8969, 0.4422, 11.25 }, { 34953.398, 25474.999, 5.767, -0.7753, 0.6316, 16.88 }, { 34957.495, 25479.006, 5.767, -0.6144, 0.789, 22.51 }, { 34962.383, 25481.996, 5.767, -0.4224, 0.9064, 28.13 }, { 34967.817, 25483.816, 5.767, -0.209, 0.9779, 33.76 }, { 34973.52, 25484.376, 5.767, 0.015, 0.9999, 39.39 }, { 34979.204, 25483.645, 5.767, 0.2383, 0.9712, 45.01 }, { 34984.581, 25481.662, 5.767, 0.4494, 0.8933, 50.64 }, { 34989.377, 25478.527, 5.767, 0.6378, 0.7702, 56.27 }, { 34993.352, 25474.398, 5.767, 0.7939, 0.608, 61.89 }, { 34996.276, 25469.542, 5.644, 0.9098, 0.4151, 67.52 }, { 35001.332, 25461.277, 13.79, 0.8263, 0.5633, 73.15 } } -- x, z, width, looks to x z, distance along the ring
local function inside(poly, x, z)
	local hit, j = false, #poly
	for i = 1, #poly do
		local p, q = poly[i], poly[j]
		if (p[2] > z) ~= (q[2] > z) and x < (q[1] - p[1]) * (z - p[2]) / (q[2] - p[2]) + p[1] then hit = not hit end
		j = i
	end
	return hit
end
local function walled(x, z)
	for _, w in WALLS do if inside(w, x, z) then return true end end
	return false
end
local function old(T, home, m, pic)
	-- 1. the whole old drawing: towers, paving, canopy, shop boxes, drum, letters, showroom, bank corner, lane
	for _, n in { "Massing", "Towers", "Ground", "Canopy", "Podium", "Boulevard", "Rotunda", "CornerSign", "Showroom", "Corner27", "Lane30" } do T.away(home:FindFirstChild(n)) end
	-- 2. Street: lamps (Pylon) and fan palms go, the lattice posts replace them; a parked car stays when it stands free on the paving
	local street, cars = home:FindFirstChild("Street"), 0
	if street then
		for _, d in street:GetChildren() do
			local q = d:GetPivot().Position
			local free = d:IsA("Model") and not d.Name:lower():find("palm") and not d.Name:lower():find("fan")
			for _, o in { { 0, 0 }, { 8, 0 }, { -8, 0 }, { 0, 8 }, { 0, -8 } } do if walled(q.X + o[1], q.Z + o[2]) or not inside(SITE, q.X + o[1], q.Z + o[2]) then free = false end end
			if free then cars += 1 else T.away(d) end
		end
	end
	-- 3. ordinary houses, trees and bushes of the map inside the new outline
	local map = workspace.Yangon1to1
	for _, n in { "Buildings", "Green" } do
		local f = map:FindFirstChild(n)
		for _, d in f and f:GetDescendants() or {} do
			if d:IsA("BasePart") and d.Parent then
				local q = d.Position
				if q.X > 34900 and q.X < 35300 and q.Z > 24780 and q.Z < 25600 and (inside(SITE, q.X, q.Z) or (q.X > 35005 and q.X < 35090 and q.Z > 24795 and q.Z < 24900)) then
					local top = d
					while n == "Green" and top.Parent and top.Parent ~= f and not top.Parent.Name:match("^Cell_") do top = top.Parent end
					if top:IsDescendantOf(f) and not top:IsA("Folder") then T.away(top) end
				end
			end
		end
	end
	-- 4. ground: nothing above the new paving, stone colour under it
	T.save(34900, 35300, 36, 96, 25040, 25600)
	local MA, TR = Enum.Material, workspace.Terrain
	for x = 34902, 35298, 4 do
		for z = 25042, 25598, 4 do
			if inside(SITE, x, z) then
				TR:FillBlock(CFrame.new(x, 64.3, z), V(4, 40, 4), MA.Air) -- top of the ground at 44.3, the paving lies at 45 to 47
				local x0, z0 = x // 4 * 4, z // 4 * 4
				for _, f in { MA.Grass, MA.LeafyGrass, MA.Ground, MA.Mud } do TR:ReplaceMaterial(Region3.new(V(x0, 36, z0), V(x0 + 4, 48, z0 + 4)), 4, f, MA.Pavement) end
			end
		end
	end
	-- 5. client houses, fences and trees stay off (the old central_look_* boxes stay too)
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	if KO then
		for _, b in { { 34972, 35072, 25060, 25250 }, { 34930, 35030, 25318, 25566 }, { 35030, 35180, 25060, 25420 }, { 35170, 35285, 25082, 25240 }, { 35005, 35088, 24795, 24899 } } do
			local k = Instance.new("Part")
			k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = NAME, true, 1, false, false, false
			k.Size, k.Position = V(b[2] - b[1], 400, b[4] - b[3]), V((b[1] + b[2]) / 2, 200, (b[3] + b[4]) / 2)
			CS:AddTag(k, NAME .. "New")
			k.Parent = KO
		end
	end
	-- 6. the LED ring that moves: 14 thin screens in front of the still ring; the small script LedRing31 slides the picture
	for i, q in LEDS do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = "LedPanel", true, false, false, false, false, 1
		p.Size = V(q[3], 7.7, 0.05)
		p.CFrame = CFrame.lookAlong(V(q[1], 80.00, q[2]), V(q[4], 0, q[5]))
		local g, im = Instance.new("SurfaceGui"), Instance.new("ImageLabel")
		g.Face, g.LightInfluence, g.Brightness, g.MaxDistance, g.ClipsDescendants = Enum.NormalId.Front, 0, 1.3, 450, true
		g.SizingMode, g.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 20
		im.Name, im.Image, im.BackgroundTransparency, im.ScaleType = "Film", "rbxassetid://" .. pic.led, 1, Enum.ScaleType.Tile
		im.Size, im.TileSize, im.Position = UDim2.new(1, 580, 1, 0), UDim2.fromOffset(580, 154), UDim2.fromOffset(-((q[6] * 20) % 580), 0)
		im.Parent, g.Parent = g, p
		p:SetAttribute("Shift", q[6] * 20)
		p:SetAttribute("Tile", 580)
		CS:AddTag(p, "LedRing31")
		p.Parent = m
	end
	-- 7. two lamps under the canopy, at night only, no shadows
	for _, z in { 25268, 25300 } do
		local p = T.new(m, "CanopyLamp", 35000, 35001, 84, 84.4, z, z + 1, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows = 48, 1.1, C(255, 232, 198), false
		l.Parent = p
		CS:AddTag(l, "DayOff")
	end
	-- 8. how the new edges meet what lies there (wanted: 0.0 to 0.7 above the road's own pavement)
	local lo, hi = 9, -9
	for _, q in { { 34967.0, 25080, 45.45 }, { 34961.7, 25120, 45.29 }, { 34956.4, 25160, 45.00 }, { 34951.1, 25200, 44.75 }, { 34945.9, 25240, 44.71 }, { 34940.6, 25280, 44.61 }, { 34935.4, 25320, 44.68 }, { 34930.1, 25360, 44.87 }, { 34930.3, 25400, 44.97 }, { 34930.4, 25440, 45.26 } } do
		local y = T.top(q[1], q[2], { m })
		if y then lo, hi = math.min(lo, q[3] - y), math.max(hi, q[3] - y) end
	end
	print(NAME, cars .. " parked cars stay", ("lane edge over the road's pavement: %.2f to %.2f"):format(lo, hi))
end
function M.look()
	local seen, o = {}, {}
	for _, b in BOX do
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(unpack(b[1])) * CFrame.Angles(0, b[3], 0), V(unpack(b[2]))) do seen[p:GetFullName()] = (seen[p:GetFullName()] or 0) + 1 end
	end
	for k, n in seen do table.insert(o, k .. " x" .. n) end
	table.sort(o)
	return "in the way of the new walls now:\n" .. table.concat(o, "\n")
end
function M.go(id, pic)
	M.undo()
	local home = HOME()
	assert(home, NAME .. ": the old place is not there")
	local a, m, n, miss = IS:LoadAsset(id), Instance.new("Model"), 0, {}
	m.Name = NAME
	for k in MAT do if NEW[k] then miss[k] = true end end
	for _, d in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^CB31_(%u+)")
		if k and NEW[k] then
			dress(d, k, NEW[k], pic)
			d.Parent, miss[k] = m, nil
			n += 1
		end
	end
	a:Destroy()
	for _, b in BOX do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = "Wall_" .. b[4], true, false, false, 1
		p.Size, p.CFrame = V(unpack(b[2])), CFrame.new(unpack(b[1])) * CFrame.Angles(0, b[3], 0)
		p.Parent = m
	end
	T.n, T.m = 0, 0
	old(T, home, m, pic)
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 21 meshes in%s; %d old pieces put away, %d changed"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m)
end
function M.undo()
	local n = 0
	for _, p in CS:GetTagged(NAME .. "New") do p:Destroy() end
	local home = HOME()
	local cur = home and home:FindFirstChild(NAME)
	if cur then cur:Destroy() end
	local s = SS:FindFirstChild(NAME .. "Old")
	if s then
		for _, d in s:GetChildren() do
			local h = d:FindFirstChild("Home31")
			if d:IsA("TerrainRegion") then
				local c = d:GetAttribute("Corner")
				workspace.Terrain:PasteRegion(d, Vector3int16.new(c.X, c.Y, c.Z), true)
			elseif h then
				d.Parent = h.Value
				h:Destroy()
				n += 1
			end
		end
		s:Destroy()
	end
	return NAME .. ": " .. n .. " old pieces back"
end
return M
