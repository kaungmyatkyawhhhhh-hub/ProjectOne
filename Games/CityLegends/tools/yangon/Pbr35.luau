--!nocheck
--[[ Pbr35 (Studio, Edit; 1 Jan 2027): real surfaces for the buildings that wear one colour picture.
	Written by build/swarm35/pbr/luau.py: change Pbr35.template.luau, not this file. Never run in Studio by its maker.
	  local M = loadstring(text)()
	  M.look()                       reads only: every mesh it needs, by name and size, and every material
	  M.go("Stretch35", ids)         ids = { glb = model id, clad_n = , clad_r = , ... }; 0 or missing = that map is skipped
	  M.check("Stretch35")           must say "0 bad"
	  M.undo("Stretch35")            everything back
	What it does
	  dress    a mesh that stays gets a SurfaceAppearance: its own picture + bumps + shine. TextureID stays on the mesh, so
	           destroying the SurfaceAppearance (weak phones, undo) gives the old look at once.
	           A mesh that has one already (glass with night glow) gets a CLONE with the new maps: picture, glow mask, tint, strength stay.
	  variant  a mesh that stays wears one of our own MaterialVariants; its corner colours (baked shade) go on showing
	  pieces   meshes cut by material (out/pbr35_<place>.glb) take the place of the old ones, which wait in ServerStorage.Pbr35Old
]]
local SS, IS, MS, CS = game:GetService("ServerStorage"), game:GetService("InsertService"), game:GetService("MaterialService"), game:GetService("CollectionService")
local V, C = Vector3.new, Color3.fromRGB
local OLD, TAG = "Pbr35Old", "Pbr35"
local PLACES = {
	Stretch35 = {
		home = { "Stretch35" },
		dress = {
			PAV = { s = { 225.348, 59.787, 838.172 }, set = "pave", tint = { 230, 229, 228 } },
			GLT = { s = { 466.812, 216.517, 637.625 }, set = "glt", old = true },
			GLP = { s = { 539.527, 83.813, 779.625 }, set = "trglass", old = true, pic = "glass35" },
		},
		variant = {
			PVA = { s = { 115.953, 12.511, 163.621 }, v = "YgnRoadAsphalt", color = { 255, 250, 232 } },
			PVC = { s = { 248.113, 6.263, 424.963 }, v = "YgnConcreteLaneSlab", color = { 255, 255, 255 } },
			LID = { s = { 108.000, 1.414, 25.400 }, v = "YgnConcreteLaneSlab", color = { 255, 255, 255 } },
		},
		gone = {
			MAL = { s = { 487.547, 101.356, 632.752 } },
			TWR = { s = { 439.086, 246.700, 271.678 } },
			HTL = { s = { 307.512, 291.845, 470.041 } },
			SIT = { s = { 196.984, 214.348, 878.562 } },
			EXT = { s = { 237.391, 24.308, 454.779 } },
		},
		pieces = {
			PAN = { c = { 34881.673, 200.847, 27570.579 }, s = { 551.622, 323.507, 782.664 }, set = "clad", from = "MAL", pic = "clad35", tint = { 232, 230, 226 }, shadow = true },
			PLN = { c = { 34885.645, 198.272, 27528.170 }, s = { 543.678, 336.656, 867.483 }, v = "YgnPaintClean", color = { 205, 202, 196 }, two = true, shadow = true },
			GRB = { c = { 34752.764, 172.638, 27562.307 }, s = { 197.286, 270.445, 745.124 }, v = "YgnGranitePolished", shadow = true },
			DEK = { c = { 34737.228, 150.905, 27516.713 }, s = { 157.052, 211.210, 844.569 }, set = "site", from = "SIT", tint = { 254, 214, 190 } },
			SIP = { c = { 34707.725, 73.561, 27451.132 }, s = { 127.302, 62.798, 740.131 }, set = "site", from = "SIT", tint = { 232, 229, 224 } },
			HED = { c = { 34675.930, 41.198, 27807.935 }, s = { 113.385, 3.649, 276.068 }, v = "YgnGrassLawn", two = true, shadow = true },
			LEA = { c = { 34723.837, 73.102, 27691.291 }, s = { 234.444, 66.515, 536.676 }, v = "YgnLeafLitter", two = true },
			EXP = { c = { 34719.305, 47.816, 27719.391 }, s = { 237.390, 22.808, 454.779 }, set = "extra", from = "EXT", pic = "extra35", tint = { 212, 212, 212 }, two = true, shadow = true },
		},
	},
	Central31 = {
		home = { "TheCentral", "Central31" },
		dress = {
			LET = { s = { 39.491, 10.789, 30.702 }, set = "fac", tint = { 192, 182, 178 } },
			TOW = { s = { 219.377, 192.000, 322.170 }, set = "tow", tint = { 230, 230, 230 } },
			PAV = { s = { 165.000, 2.750, 507.827 }, set = "pav" },
			WLK = { s = { 58.510, 1.107, 416.340 }, set = "pav", tint = { 214, 214, 214 } },
			BRK = { s = { 147.846, 2.920, 519.190 }, set = "brk" },
			GLA = { s = { 334.376, 243.250, 710.382 }, set = "gla", old = true },
			AMB = { s = { 128.453, 40.310, 467.728 }, set = "amb", old = true },
		},
		variant = {
		},
		gone = {
			FAC = { s = { 367.340, 254.000, 776.451 } },
			STL = { s = { 337.687, 38.400, 423.059 } },
			CAN = { s = { 84.473, 49.300, 108.040 } },
			BAL = { s = { 226.108, 214.000, 328.508 } },
			RAI = { s = { 66.673, 15.540, 504.492 } },
			OBJ = { s = { 157.585, 36.000, 766.156 } },
			STP = { s = { 87.402, 6.120, 93.367 } },
		},
		pieces = {
			PIC = { c = { 35115.639, 62.425, 25263.837 }, s = { 334.722, 42.850, 385.771 }, set = "fac", from = "FAC", tint = { 252, 252, 252 }, shadow = true },
			MET = { c = { 35102.021, 169.500, 25318.330 }, s = { 363.247, 251.000, 510.534 }, v = "YgnSteelPainted" },
			STN = { c = { 34995.830, 45.235, 25320.754 }, s = { 160.340, 6.470, 525.507 }, v = "YgnPavementFine", shadow = true },
			PLN = { c = { 35115.658, 166.300, 25147.519 }, s = { 334.683, 247.400, 702.961 }, v = "YgnPaintClean", shadow = true },
			BRZ = { c = { 35059.760, 65.950, 25220.779 }, s = { 39.664, 14.000, 300.272 }, set = "fac", from = "FAC", tint = { 178, 182, 190 } },
			CNT = { c = { 35059.000, 57.100, 25497.290 }, s = { 34.174, 17.800, 22.058 }, set = "fac", from = "FAC", tint = { 74, 79, 85 }, shadow = true },
		},
	},
	NovotelYangonMax = {
		home = { "NovotelYangonMax" },
		dress = {
			WIN = { s = { 288.062, 88.400, 166.449 }, set = "win", old = true },
			GLS = { s = { 220.983, 151.360, 158.726 }, set = "gls", tint = { 255, 255, 255 }, pic = "gls35" },
		},
		variant = {
			GRN = { s = { 279.019, 151.600, 185.913 }, v = "YgnGrassLawn", color = { 214, 214, 214 } },
		},
		gone = {
			PAN = { s = { 373.406, 172.000, 263.794 } },
			TOW = { s = { 375.029, 168.000, 268.245 } },
			FLD = { s = { 147.684, 4.510, 193.864 } },
		},
		pieces = {
			PNL = { c = { 27394.299, 137.500, 30045.765 }, s = { 286.053, 167.000, 263.317 }, set = "pnl", from = "PAN", tint = { 231, 231, 231 }, col = { 157, 150, 142 }, shadow = true },
			MET = { c = { 27356.210, 138.445, 30049.399 }, s = { 375.144, 175.110, 268.319 }, v = "YgnSteelPainted" },
			PLN = { c = { 27353.010, 137.500, 30046.004 }, s = { 368.631, 167.000, 263.794 }, v = "YgnPaintClean", color = { 212, 209, 203 }, shadow = true },
			REN = { c = { 27356.210, 134.000, 30049.419 }, s = { 375.029, 168.000, 268.245 }, v = "YgnRenderPainted", color = { 212, 209, 203 }, shadow = true },
			SET = { c = { 27527.020, 61.735, 30018.229 }, s = { 147.684, 4.510, 193.864 }, set = "crt", from = "FLD", tint = { 255, 255, 255 }, col = { 143, 135, 122 }, pic = "crt35" },
		},
	},
	JunctionCity31 = {
		home = { "JunctionCity31" },
		dress = {
			GLT = { s = { 513.840, 276.200, 268.129 }, set = "jgt", old = true },
			GLP = { s = { 513.738, 87.000, 268.008 }, set = "jgp", old = true },
			PAV = { s = { 558.828, 1.836, 287.227 }, set = "jcp", tint = { 255, 255, 255 } },
		},
		variant = {
		},
		gone = {
			POD = { s = { 525.875, 126.900, 284.273 } },
			HTL = { s = { 73.922, 270.819, 180.773 } },
			OFF = { s = { 99.320, 309.024, 206.738 } },
			CAN = { s = { 405.832, 3.450, 195.938 } },
			SIT = { s = { 549.250, 70.600, 279.879 } },
		},
		pieces = {
			CLD = { c = { 34547.933, 183.512, 43613.969 }, s = { 532.601, 317.024, 284.274 }, set = "jcc", from = "POD", tint = { 228, 228, 228 }, col = { 176, 172, 163 }, shadow = true },
			PLN = { c = { 34547.393, 186.833, 43616.232 }, s = { 531.354, 307.667, 278.549 }, v = "YgnPaintClean", color = { 212, 209, 203 }, shadow = true },
			MET = { c = { 34568.440, 186.900, 43616.824 }, s = { 494.044, 305.800, 271.217 }, v = "YgnSteelPainted" },
			STE = { c = { 34544.221, 35.188, 43616.094 }, s = { 547.660, 18.376, 279.881 }, set = "jcs", from = "SIT", tint = { 241, 241, 241 }, col = { 131, 127, 110 }, shadow = true },
			ROA = { c = { 34546.907, 34.914, 43614.780 }, s = { 545.466, 1.470, 202.548 }, v = "YgnRoadAsphalt" },
		},
	},
	OptimaFront31 = {
		home = { "OptimaFront31" },
		dress = {
			RED = { s = { 13.800, 7.300, 78.800 }, set = "red", tint = { 226, 226, 226 }, pic = "red35" },
		},
		variant = {
		},
		gone = {
			MIX = { s = { 216.600, 32.600, 154.500 } },
			YRD = { s = { 52.694, 3.727, 91.300 } },
		},
		pieces = {
			REN = { c = { 31650.550, 83.900, 31452.100 }, s = { 17.100, 18.000, 81.800 }, v = "YgnRenderPainted", shadow = true },
			SHD = { c = { 31707.650, 95.735, 31455.000 }, s = { 108.700, 14.330, 77.400 }, set = "opm", from = "MIX", tint = { 169, 169, 169 }, col = { 57, 90, 112 }, shadow = true },
			MET = { c = { 31633.100, 90.700, 31455.450 }, s = { 75.800, 31.600, 91.100 }, v = "YgnSteelPainted" },
			PLN = { c = { 31602.900, 88.750, 31447.600 }, s = { 115.000, 31.700, 154.500 }, v = "YgnPaintClean", shadow = true },
			YAR = { c = { 31647.653, 75.575, 31456.650 }, s = { 52.694, 2.105, 91.300 }, v = "YgnConcreteLaneSlab" },
		},
	},
	RiderFront31 = {
		home = { "RiderFront31" },
		dress = {
		},
		variant = {
		},
		gone = {
			MIX = { s = { 102.400, 33.600, 129.800 } },
			YRD = { s = { 65.000, 3.627, 103.347 } },
			FEN = { s = { 4.422, 6.000, 90.759 } },
		},
		pieces = {
			SHD = { c = { 31685.700, 86.200, 31574.000 }, s = { 101.400, 26.400, 80.200 }, set = "rim", from = "MIX", tint = { 179, 180, 181 }, col = { 50, 62, 72 }, shadow = true },
			REN = { c = { 31640.840, 82.450, 31580.180 }, s = { 12.320, 19.300, 90.760 }, v = "YgnRenderPainted", shadow = true },
			MET = { c = { 31641.100, 88.100, 31563.300 }, s = { 14.200, 33.600, 129.400 }, v = "YgnSteelPainted" },
			PLN = { c = { 31661.500, 86.800, 31585.375 }, s = { 55.000, 32.600, 102.949 }, v = "YgnPaintClean", shadow = true },
			YAR = { c = { 31656.500, 73.561, 31585.673 }, s = { 65.000, 1.130, 103.347 }, v = "YgnConcreteLaneSlab" },
		},
	},
	RiderMain31 = {
		home = { "RiderMain31" },
		dress = {
			PAV = { s = { 58.747, 0.000, 72.921 }, set = "rmp", tint = { 218, 218, 218 } },
		},
		variant = {
		},
		gone = {
			MIX = { s = { 59.162, 18.100, 84.585 } },
			CON = { s = { 47.000, 2.910, 10.113 } },
		},
		pieces = {
			WAL = { c = { 28389.502, 76.050, 33723.108 }, s = { 58.396, 14.900, 84.585 }, set = "rmm", from = "MIX", tint = { 207, 203, 201 }, col = { 109, 116, 120 }, shadow = true },
			REN = { c = { 28389.047, 74.200, 33730.199 }, s = { 58.706, 11.200, 70.002 }, v = "YgnRenderPainted", shadow = true },
			MET = { c = { 28389.199, 77.850, 33728.103 }, s = { 54.002, 17.700, 73.994 }, v = "YgnSteelPainted" },
			PLN = { c = { 28389.269, 76.050, 33727.964 }, s = { 59.462, 14.900, 94.297 }, v = "YgnPaintClean", shadow = true },
			YAR = { c = { 28395.500, 70.788, 33770.056 }, s = { 47.000, 1.443, 10.113 }, v = "YgnConcreteLaneSlab" },
		},
	},
	Lotte31 = {
		home = { "LotteHotelYangon", "Lotte31" },
		dress = {
			GLT = { s = { 186.780, 313.919, 136.500 }, set = "lgl", old = true },
			GLH = { s = { 276.000, 148.500, 164.000 }, set = "lgl", old = true },
			POG = { s = { 717.343, 32.000, 238.551 }, set = "lpo", tint = { 240, 240, 240 }, pic = "pod35" },
			PAV = { s = { 160.000, 5.163, 165.000 }, set = "lpa", tint = { 176, 174, 172 } },
		},
		variant = {
			ASP = { s = { 428.063, 5.092, 245.290 }, v = "YgnRoadAsphalt", color = { 146, 145, 150 } },
		},
		gone = {
			FNT = { s = { 188.034, 330.019, 137.987 } },
			FNH = { s = { 841.422, 194.736, 261.547 } },
			STN = { s = { 840.408, 54.500, 262.424 } },
		},
		pieces = {
			MET = { c = { 29105.697, 225.082, 21847.530 }, s = { 841.422, 332.236, 307.185 }, v = "YgnSteelPainted" },
			SLT = { c = { 29166.381, 71.250, 21869.556 }, s = { 720.054, 54.500, 259.960 }, set = "lst", from = "STN", tint = { 255, 255, 255 }, col = { 185, 183, 184 }, pic = "sto35", shadow = true },
			SDK = { c = { 29105.553, 77.807, 21875.000 }, s = { 839.106, 38.385, 254.000 }, set = "lst", from = "STN", tint = { 158, 156, 154 }, col = { 113, 111, 110 }, pic = "sto35", shadow = true },
			SWM = { c = { 28854.936, 60.898, 21963.561 }, s = { 330.129, 8.953, 75.123 }, set = "lst", from = "STN", tint = { 236, 214, 182 }, col = { 175, 157, 135 }, pic = "sto35", shadow = true },
		},
	},
	Secretariat30 = {
		home = { "Secretariat30" },
		dress = {
			BRKA = { s = { 382.466, 84.900, 580.680 }, set = "seb", tint = { 205, 218, 180 }, pic = "brk35" },
			BRKB = { s = { 409.523, 87.400, 561.945 }, set = "seb", tint = { 205, 218, 180 }, pic = "brk35" },
			ROF = { s = { 733.915, 49.000, 580.421 }, set = "ser", tint = { 212, 210, 208 } },
		},
		variant = {
		},
		gone = {
			ARTA = { s = { 338.659, 65.661, 351.483 } },
			ARTB = { s = { 367.622, 67.523, 336.380 } },
			ARTC = { s = { 738.116, 97.800, 377.181 } },
		},
		pieces = {
			ART = { c = { 38269.236, 52.600, 44739.613 }, s = { 738.116, 77.200, 585.342 }, set = "sea", from = "ARTC", tint = { 210, 210, 210 }, col = { 101, 88, 68 }, shadow = true },
			PLN = { c = { 38269.236, 62.900, 44800.186 }, s = { 737.996, 97.800, 706.369 }, v = "YgnPaintClean", shadow = true },
		},
	},
	Strand30 = {
		home = { "Strand30" },
		dress = {
			ROF = { s = { 248.504, 30.350, 252.714 }, set = "shr", tint = { 240, 240, 238 } },
		},
		variant = {
			WAL = { s = { 258.503, 65.700, 274.910 }, v = "YgnPaintClean", color = { 223, 212, 178 } },
		},
		gone = {
			ART = { s = { 263.825, 67.400, 278.847 } },
		},
		pieces = {
			ART = { c = { 37293.351, 60.700, 46656.674 }, s = { 262.905, 63.800, 274.910 }, set = "sha", from = "ART", tint = { 233, 233, 233 }, col = { 149, 141, 118 }, shadow = true },
			MET = { c = { 37270.012, 50.600, 46709.198 }, s = { 2.396, 33.600, 79.251 }, v = "YgnSteelPainted", shadow = true },
			PLN = { c = { 37294.114, 59.900, 46657.722 }, s = { 263.220, 67.400, 278.847 }, v = "YgnPaintClean", shadow = true },
		},
	},
	Station30 = {
		home = { "Station30" },
		dress = {
			ROF = { s = { 596.506, 41.000, 135.251 }, set = "str", tint = { 230, 229, 226 } },
		},
		variant = {
		},
		gone = {
			ARTA = { s = { 421.083, 95.200, 263.972 } },
			ARTB = { s = { 246.981, 95.200, 257.877 } },
			WALA = { s = { 395.543, 65.100, 126.472 } },
			WALB = { s = { 226.460, 65.100, 118.463 } },
			YRD = { s = { 606.072, 6.201, 336.101 } },
		},
		pieces = {
			ART = { c = { 36801.325, 53.500, 42695.144 }, s = { 595.126, 63.400, 265.741 }, set = "sta", from = "ARTA", tint = { 194, 194, 194 }, col = { 56, 54, 52 }, shadow = true },
			GLD = { c = { 36885.464, 72.375, 42695.946 }, s = { 426.841, 65.650, 47.027 }, v = "YgnGoldLeaf", shadow = true },
			MET = { c = { 36780.681, 41.600, 42694.073 }, s = { 534.320, 36.000, 264.969 }, v = "YgnSteelPainted", shadow = true },
			REN = { c = { 36802.401, 69.400, 42691.991 }, s = { 597.279, 95.200, 272.046 }, v = "YgnRenderPainted", shadow = true },
			WLL = { c = { 36803.747, 55.400, 42713.913 }, s = { 594.586, 61.200, 133.348 }, set = "stw", from = "WALA", tint = { 227, 227, 227 }, col = { 169, 165, 151 }, shadow = true },
			WLD = { c = { 36802.560, 55.400, 42714.887 }, s = { 595.584, 61.200, 131.401 }, set = "stw", from = "WALA", tint = { 177, 177, 177 }, col = { 132, 129, 118 }, shadow = true },
			YLT = { c = { 36792.453, 27.660, 42657.468 }, s = { 606.072, 4.281, 320.924 }, set = "sty", from = "YRD", tint = { 196, 212, 243 }, col = { 126, 114, 95 } },
			YWM = { c = { 36798.445, 23.600, 42809.139 }, s = { 589.934, 0.000, 47.934 }, set = "sty", from = "YRD", tint = { 150, 154, 158 }, col = { 88, 71, 52 } },
		},
	},
	CityHall30 = {
		home = { "CityHall30" },
		dress = {
			ORN = { s = { 368.939, 106.850, 284.217 }, set = "cho", tint = { 206, 205, 201 }, pic = "orn35" },
			PAN = { s = { 367.486, 49.600, 260.701 }, set = "chp", tint = { 208, 207, 203 } },
			ROF = { s = { 354.458, 12.600, 253.857 }, set = "chr", tint = { 226, 226, 226 } },
			WIN = { s = { 364.982, 110.868, 260.407 }, set = "chw", old = true },
			LTH = { s = { 45.581, 24.700, 1.318 }, set = "none", old = true, pic = "lit35", mask = "litE35", glow = { 255, 236, 205 } },
		},
		variant = {
			WAL = { s = { 369.342, 105.785, 284.732 }, v = "YgnPaintClean", color = { 212, 209, 203 } },
		},
		gone = {
		},
		pieces = {
		},
	},
}
local M = {}
local function land(): any return (workspace :: any).Yangon1to1.Landmarks end
local function home(place) -- the model that holds the meshes
	local r: any = land()
	for _, n in PLACES[place].home do r = r and r:FindFirstChild(n) end
	return r
end
local function find(h, k, s) -- by name AND size, so a changed place is noticed
	for _, d in h:GetDescendants() do
		if d:IsA("MeshPart") and d.Name == k and not d:GetAttribute(TAG) and (d.Size - V(unpack(s))).Magnitude < 0.6 then return d end
	end
	return nil
end
local function asset(ids, k) local v = ids[k] return v and v ~= 0 and "rbxassetid://" .. v or nil end
local function look(s, ids, set)
	local n, r, m = asset(ids, set .. "_n"), asset(ids, set .. "_r"), asset(ids, set .. "_m")
	if n then s.NormalMap = n end
	if r then s.RoughnessMap = r end
	if m then s.MetalnessMap = m end
end
local function room(place, make)
	local a = SS:FindFirstChild(OLD)
	if not a and make then a = Instance.new("Folder") a.Name, a.Parent = OLD, SS end
	local b = a and a:FindFirstChild(place)
	if a and not b and make then b = Instance.new("Folder") b.Name, b.Parent = place, a end
	return b
end
local function keep(place, d) -- out of the world, with its way back
	local box = Instance.new("ObjectValue")
	box.Name, box.Value, box.Parent = d.Name, d.Parent, room(place, true)
	d.Parent = box
end
local function variant(name)
	local v = MS:FindFirstChild(name, true)
	return v and v:IsA("MaterialVariant") and v or nil
end
function M.look()
	local o = {}
	for place, p in PLACES do
		local h = home(place)
		if not h then table.insert(o, place .. ": NOT THERE") continue end
		if room(place) then table.insert(o, place .. ": already done") continue end
		local miss = {}
		for _, l in { p.dress, p.variant, p.gone } do
			for k, t in l do
				local d = find(h, k, t.s)
				if not d then table.insert(miss, "MISSING " .. k) continue end
				local sa = d:FindFirstChildOfClass("SurfaceAppearance")
				if t.old and not sa then table.insert(miss, k .. " has no SurfaceAppearance (expected one)") end
				if not t.old and l == p.dress and d.TextureID == "" then table.insert(miss, k .. " has no TextureID") end
			end
		end
		for _, l in { p.variant, p.pieces } do
			for k, t in l do if t.v and not variant(t.v) then table.insert(miss, "NO MATERIAL " .. t.v .. " for " .. k) end end
		end
		table.insert(o, place .. ": " .. (#miss == 0 and "all there" or table.concat(miss, "; ")))
	end
	return table.concat(o, "\n")
end
function M.go(place, ids)
	local p, h = assert(PLACES[place], "no such place"), home(place)
	assert(h, place .. " is not in the map")
	assert(not room(place), place .. " is done already: M.undo first")
	assert(next(ids) and (next(p.pieces) == nil or (ids.glb and ids.glb ~= 0)), "nothing changed: ids.glb is missing")
	-- everything is found, loaded and checked before anything changes
	local hit, pic = {}, {}
	for _, l in { p.dress, p.variant, p.gone } do
		for k, t in l do
			hit[k] = assert(find(h, k, t.s), "nothing changed, mesh not there: " .. k)
			if l == p.dress and t.old then assert(hit[k]:FindFirstChildOfClass("SurfaceAppearance"), "nothing changed, no SurfaceAppearance on " .. k) end
		end
	end
	for k, t in p.pieces do
		if t.from then
			pic[k] = t.pic and asset(ids, t.pic) or hit[t.from].TextureID -- a picture drawn again, else the one it wears now
			assert(pic[k] ~= "", "nothing changed, no picture on " .. t.from)
		end
		if t.v then assert(variant(t.v), "nothing changed, no material " .. t.v) end
	end
	for k, t in p.variant do assert(variant(t.v), "nothing changed, no material " .. t.v) end
	local file, new = next(p.pieces) and IS:LoadAsset(ids.glb) or Instance.new("Folder"), {}
	for k in p.pieces do
		for _, d in file:GetDescendants() do if d:IsA("MeshPart") and d.Name:match("^PB35_(%u+)") == k then new[k] = d end end
		assert(new[k], "nothing changed, the model has no mesh " .. k)
	end
	local n = 0
	for k, t in p.dress do
		local d = hit[k]
		local was = d:FindFirstChildOfClass("SurfaceAppearance")
		local s
		if was then
			s = was:Clone() -- picture, glow mask, tint and strength stay as they are
			s.AlphaMode = Enum.AlphaMode.Opaque
			keep(place, was)
		else
			s = Instance.new("SurfaceAppearance")
			s.ColorMap = d.TextureID
			s.AlphaMode = Enum.AlphaMode.Opaque
			if t.tint then s.Color = C(unpack(t.tint)) end -- a SurfaceAppearance does not show corner colours: their even part sits here
		end
		local again = t.pic and asset(ids, t.pic)
		if again then
			s.ColorMap = again
			if d.TextureID ~= "" then d:SetAttribute("PB35_was", d.TextureID); d.TextureID = again end -- weak phones drop the SurfaceAppearance (tag Bumps) and show this one
		end
		if t.mask and asset(ids, t.mask) then s.EmissiveMaskContent, s.EmissiveTint = Content.fromUri(asset(ids, t.mask)), C(unpack(t.glow)) end -- a night picture drawn again
		look(s, ids, t.set)
		s:SetAttribute(TAG, true)
		if not d:GetAttribute("Glow") then CS:AddTag(s, "Bumps") end -- (weak phones take it off: LowEnd.lua)
		s.Parent = d
		n += 1
	end
	for k, t in p.variant do
		local d = hit[k]
		local c, v = d:Clone(), variant(t.v)
		c.TextureID, c.Color = "", C(unpack(t.color))
		c.Material, c.MaterialVariant = v.BaseMaterial, t.v
		c:SetAttribute(TAG, true)
		c.Parent = d.Parent
		keep(place, d)
		n += 1
	end
	for k, t in p.pieces do
		local d = new[k]
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.Size, d.CFrame, d.Color, d.Transparency = V(unpack(t.s)), CFrame.new(unpack(t.c)), t.col and C(unpack(t.col)) or t.color and C(unpack(t.color)) or C(255, 255, 255), 0 -- col: the mean of its picture, seen while the picture still loads
		d.CastShadow, d.DoubleSided, d.TextureID = t.shadow == true, t.two == true, ""
		for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
		if t.v then
			d.Material, d.MaterialVariant = variant(t.v).BaseMaterial, t.v
		else
			d.Material, d.TextureID = Enum.Material.Fabric, pic[k]
			local s = Instance.new("SurfaceAppearance")
			s.ColorMap, s.Color = pic[k], C(unpack(t.tint))
			s.AlphaMode = Enum.AlphaMode.Opaque -- Overlay lost some pictures: the bare part colour showed
			look(s, ids, t.set)
			s:SetAttribute(TAG, true)
		if not d:GetAttribute("Glow") then CS:AddTag(s, "Bumps") end -- (weak phones take it off: LowEnd.lua)
			s.Parent = d
		end
		d:SetAttribute(TAG, true)
		d.Parent = h
		n += 1
	end
	for k in p.gone do keep(place, hit[k]) end
	file:Destroy()
	return string.format("%s: %d meshes dressed, %d old ones parked", place, n, #room(place):GetChildren())
end
function M.check(place)
	local p, h, bad = PLACES[place], home(place), {}
	local function one(k, want)
		for _, d in h:GetDescendants() do if d:IsA("MeshPart") and d.Name == k and d:GetAttribute(TAG) == want then return d end end
		return nil
	end
	for k, t in p.dress do
		local d = one(k, nil)
		local l = {}
		for _, x in (d and d:GetChildren() or {}) do if x:IsA("SurfaceAppearance") then table.insert(l, x) end end
		if #l ~= 1 or not l[1]:GetAttribute(TAG) then table.insert(bad, k .. ": " .. #l .. " SurfaceAppearances") continue end
		if not t.mask and l[1].NormalMap == "" and l[1].RoughnessMap == "" then table.insert(bad, k .. ": no new maps") end
		if d:GetAttribute("Glow") and not CS:HasTag(d, "FacadeNight") then table.insert(bad, k .. ": lost its night tag") end
		if d:GetAttribute("Glow") and l[1].EmissiveMaskContent == Content.none then table.insert(bad, k .. ": lost its glow mask") end
	end
	for k, t in p.variant do local d = one(k, true) if not d or d.MaterialVariant ~= t.v or d.TextureID ~= "" then table.insert(bad, k) end end
	for k, t in p.pieces do
		local d = one(k, true)
		if not d or (d.Position - V(unpack(t.c))).Magnitude > 0.05 or (t.v and d.MaterialVariant ~= t.v) then table.insert(bad, k) end
	end
	for k, t in p.gone do if find(h, k, t.s) then table.insert(bad, k .. " still stands") end end
	return string.format("%s: %d bad %s", place, #bad, table.concat(bad, "; "))
end
function M.undo(place)
	local r, h = room(place), home(place)
	if not r then return place .. ": nothing to undo" end
	local out = {}
	for _, d in h:GetDescendants() do if d:GetAttribute(TAG) then table.insert(out, d) end end
	for _, d in out do d:Destroy() end
	for _, d in h:GetDescendants() do -- the old plain picture back
		local was = d:GetAttribute("PB35_was")
		if was then d.TextureID = was; d:SetAttribute("PB35_was", nil) end
	end
	for _, box in r:GetChildren() do
		local d = box:GetChildren()[1]
		if d then d.Parent = box.Value end
	end
	r:Destroy()
	if #SS[OLD]:GetChildren() == 0 then SS[OLD]:Destroy() end
	return place .. ": old look back"
end
return M
