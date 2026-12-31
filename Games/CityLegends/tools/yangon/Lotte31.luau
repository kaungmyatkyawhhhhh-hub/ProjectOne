--!nocheck
--[[ The outside of the Lotte Hotel Yangon after real photos of 2019 to 2026: two glass blades with metal fins, podium with ribbons and planted roofs, oval drive.
Made by build/swarm31/hotels/luau31.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { asp = 0, dot = 0, gla = 0, gla_r = 0, grn = 0, lit = 0, mix = 0, pav = 0, pod = 0, sof = 0, sof_e = 0, sto = 0, white = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.Lotte31Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "Lotte31", function() return workspace.Yangon1to1.Landmarks:FindFirstChild("LotteHotelYangon") end
-- mesh: middle, size (map studs)
local NEW = {
	ASP = { { 28898.461, 61.334, 21874.645 }, { 428.063, 5.092, 245.290 } },
	CRL = { { 29237.103, 248.900, 21853.004 }, { 277.344, 7.600, 164.996 } },
	FNH = { { 29105.697, 156.332, 21870.349 }, { 841.422, 194.736, 261.547 } },
	FNT = { { 28872.153, 226.190, 21762.931 }, { 188.034, 330.019, 137.987 } },
	GLH = { { 29237.000, 168.750, 21853.000 }, { 276.000, 148.500, 164.000 } },
	GLT = { { 28872.035, 218.140, 21762.925 }, { 186.780, 313.919, 136.500 } },
	GRN = { { 29213.031, 80.431, 21842.927 }, { 610.451, 36.139, 156.454 } },
	LET = { { 28826.000, 228.570, 21877.342 }, { 229.600, 311.211, 172.916 } },
	LIT = { { 29151.849, 193.710, 21846.455 }, { 746.699, 266.420, 303.646 } },
	PAV = { { 29110.000, 62.025, 21877.500 }, { 160.000, 5.163, 165.000 } },
	POG = { { 29166.434, 74.000, 21878.947 }, { 717.343, 32.000, 238.551 } },
	SOF = { { 28981.860, 85.000, 21791.926 }, { 405.865, 11.600, 194.503 } },
	STN = { { 29106.204, 71.250, 21870.788 }, { 840.408, 54.500, 262.424 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 28782.618, 74.400, 21826.732 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28803.402, 74.400, 21819.518 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28824.186, 74.400, 21812.305 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28844.970, 74.400, 21805.092 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28865.753, 74.400, 21797.879 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28886.537, 74.400, 21790.666 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28907.321, 74.400, 21783.452 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28927.519, 74.400, 21774.855 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28944.532, 74.400, 21761.123 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28955.590, 74.400, 21742.263 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28960.318, 74.400, 21720.833 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28952.059, 74.400, 21713.894 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28931.869, 74.400, 21721.694 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28910.250, 74.400, 21717.618 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28788.035, 74.400, 21767.546 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28783.963, 74.400, 21789.143 }, { 2.200, 32.800, 2.200 }, 0.00000, "Column" },
	{ { 28780.250, 215.650, 21822.093 }, { 18.104, 249.700, 2.000 }, 1.60659, "Tower" },
	{ { 28780.394, 215.650, 21804.202 }, { 17.891, 249.700, 2.000 }, 1.51845, "Tower" },
	{ { 28782.113, 215.650, 21786.538 }, { 17.819, 249.700, 2.000 }, 1.42890, "Tower" },
	{ { 28785.409, 215.650, 21769.099 }, { 17.891, 249.700, 2.000 }, 1.33935, "Tower" },
	{ { 28790.280, 215.650, 21751.883 }, { 18.104, 249.700, 2.000 }, 1.25121, "Tower" },
	{ { 28799.962, 215.650, 21719.097 }, { 50.192, 249.700, 2.000 }, 1.29537, "Tower" },
	{ { 28869.690, 215.650, 21707.733 }, { 130.357, 249.700, 2.000 }, -0.18634, "Tower" },
	{ { 28950.098, 215.650, 21712.381 }, { 34.761, 249.700, 2.000 }, 0.43663, "Tower" },
	{ { 28963.337, 215.650, 21713.708 }, { 19.514, 249.700, 2.000 }, -1.68322, "Tower" },
	{ { 28961.306, 215.650, 21728.820 }, { 11.111, 249.700, 2.000 }, -1.74161, "Tower" },
	{ { 28958.849, 215.650, 21739.165 }, { 10.457, 249.700, 2.000 }, -1.87030, "Tower" },
	{ { 28955.217, 215.650, 21748.545 }, { 9.998, 249.700, 2.000 }, -2.01340, "Tower" },
	{ { 28950.413, 215.650, 21756.968 }, { 9.760, 249.700, 2.000 }, -2.16680, "Tower" },
	{ { 28944.434, 215.650, 21764.444 }, { 9.760, 249.700, 2.000 }, -2.32396, "Tower" },
	{ { 28937.273, 215.650, 21770.983 }, { 9.998, 249.700, 2.000 }, -2.47736, "Tower" },
	{ { 28928.920, 215.650, 21776.588 }, { 10.457, 249.700, 2.000 }, -2.62047, "Tower" },
	{ { 28919.368, 215.650, 21781.259 }, { 11.111, 249.700, 2.000 }, -2.74916, "Tower" },
	{ { 28846.769, 215.650, 21806.796 }, { 142.945, 249.700, 2.000 }, -2.80754, "Tower" },
	{ { 28820.833, 67.750, 21831.948 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28846.694, 67.750, 21834.363 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28871.648, 67.750, 21827.061 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28896.601, 67.750, 21819.759 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28921.555, 67.750, 21812.457 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28947.447, 67.750, 21811.809 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28973.447, 67.750, 21811.926 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 28999.414, 67.750, 21811.216 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 29025.324, 67.750, 21809.056 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 29051.259, 67.750, 21807.500 }, { 2.200, 23.500, 2.200 }, 0.00000, "Column" },
	{ { 29116.246, 70.500, 21868.482 }, { 8.167, 53.000, 2.000 }, -1.69763, "Podium" },
	{ { 29109.830, 70.500, 21883.115 }, { 23.475, 53.000, 2.000 }, -2.08552, "Podium" },
	{ { 29096.362, 70.500, 21899.864 }, { 19.479, 53.000, 2.000 }, -2.44365, "Podium" },
	{ { 29067.676, 70.500, 21914.948 }, { 45.370, 53.000, 2.000 }, -2.74955, "Podium" },
	{ { 29033.685, 70.500, 21940.278 }, { 43.274, 53.000, 2.000 }, -2.24032, "Podium" },
	{ { 29069.963, 70.500, 21975.444 }, { 106.643, 53.000, 2.000 }, -0.35258, "Podium" },
	{ { 29138.353, 70.500, 21995.513 }, { 37.361, 53.000, 2.000 }, -0.09187, "Podium" },
	{ { 29173.793, 70.500, 21993.516 }, { 35.087, 53.000, 2.000 }, 0.21423, "Podium" },
	{ { 29220.551, 70.500, 21971.103 }, { 70.714, 53.000, 2.000 }, 0.56110, "Podium" },
	{ { 29273.360, 70.500, 21939.421 }, { 52.390, 53.000, 2.000 }, 0.51240, "Podium" },
	{ { 29323.437, 70.500, 21915.384 }, { 58.668, 53.000, 2.000 }, 0.38959, "Podium" },
	{ { 29375.458, 70.500, 21909.905 }, { 49.877, 53.000, 2.000 }, -0.23105, "Podium" },
	{ { 29425.353, 70.500, 21920.739 }, { 52.320, 53.000, 2.000 }, -0.19740, "Podium" },
	{ { 29476.508, 70.500, 21927.281 }, { 51.368, 53.000, 2.000 }, -0.05569, "Podium" },
	{ { 29508.738, 70.500, 21926.705 }, { 14.440, 53.000, 2.000 }, 0.28720, "Podium" },
	{ { 29519.055, 70.500, 21916.902 }, { 18.402, 53.000, 2.000 }, 1.11991, "Podium" },
	{ { 29523.536, 70.500, 21893.401 }, { 31.258, 53.000, 2.000 }, 1.53428, "Podium" },
	{ { 29523.258, 70.500, 21867.961 }, { 19.959, 53.000, 2.000 }, 1.65619, "Podium" },
	{ { 29518.296, 70.500, 21852.162 }, { 15.283, 53.000, 2.000 }, 2.16513, "Podium" },
	{ { 29508.033, 70.500, 21842.983 }, { 14.233, 53.000, 2.000 }, 2.67802, "Podium" },
	{ { 29465.493, 70.500, 21834.196 }, { 73.818, 53.000, 2.000 }, 2.98658, "Podium" },
	{ { 29427.359, 70.500, 21819.019 }, { 17.251, 53.000, 2.000 }, 1.66674, "Podium" },
	{ { 29401.131, 70.500, 21806.982 }, { 53.181, 53.000, 2.000 }, 2.97756, "Podium" },
	{ { 29375.667, 70.500, 21784.802 }, { 33.666, 53.000, 2.000 }, 1.47551, "Podium" },
	{ { 29344.298, 70.500, 21780.048 }, { 71.126, 53.000, 2.000 }, -2.79613, "Podium" },
	{ { 29252.059, 70.500, 21782.910 }, { 118.017, 53.000, 2.000 }, 2.98457, "Podium" },
	{ { 29149.524, 70.500, 21767.173 }, { 89.480, 53.000, 2.000 }, 2.99554, "Podium" },
	{ { 29101.787, 70.500, 21764.232 }, { 11.469, 53.000, 2.000 }, -2.41429, "Podium" },
	{ { 29097.287, 70.500, 21774.612 }, { 14.520, 53.000, 2.000 }, -1.64652, "Podium" },
	{ { 29099.265, 70.500, 21787.118 }, { 12.645, 53.000, 2.000 }, -1.14452, "Podium" },
	{ { 29107.972, 70.500, 21796.110 }, { 14.967, 53.000, 2.000 }, -0.51575, "Podium" },
	{ { 29131.481, 70.500, 21806.306 }, { 36.700, 53.000, 2.000 }, -0.36614, "Podium" },
	{ { 29168.630, 70.500, 21821.454 }, { 43.474, 53.000, 2.000 }, -0.40492, "Podium" },
	{ { 29168.612, 70.500, 21840.427 }, { 43.513, 53.000, 2.000 }, -2.73664, "Podium" },
	{ { 29132.443, 70.500, 21857.086 }, { 36.281, 53.000, 2.000 }, -2.67795, "Podium" },
	{ { 29034.459, 69.000, 21749.699 }, { 114.525, 30.000, 2.000 }, -0.16023, "Plant" },
	{ { 29090.719, 69.000, 21779.287 }, { 42.840, 30.000, 2.000 }, -1.54414, "Plant" },
	{ { 29064.566, 69.000, 21800.530 }, { 55.413, 30.000, 2.000 }, -3.11067, "Plant" },
	{ { 29010.152, 69.000, 21790.609 }, { 58.424, 30.000, 2.000 }, 2.76109, "Plant" },
	{ { 28981.368, 69.000, 21760.022 }, { 41.365, 30.000, 2.000 }, 1.68145, "Plant" },
	{ { 29077.000, 67.500, 21815.000 }, { 2.600, 23.000, 2.600 }, 0.00000, "Column" },
	{ { 29113.000, 67.500, 21822.000 }, { 2.600, 23.000, 2.600 }, 0.00000, "Column" },
	{ { 29121.000, 67.500, 21842.000 }, { 2.600, 23.000, 2.600 }, 0.00000, "Column" },
	{ { 29136.000, 67.500, 21832.000 }, { 2.600, 23.000, 2.600 }, 0.00000, "Column" },
	{ { 29150.000, 67.500, 21838.000 }, { 2.600, 23.000, 2.600 }, 0.00000, "Column" },
	{ { 29103.779, 174.250, 21921.011 }, { 29.498, 159.500, 2.000 }, 1.30932, "Hotel" },
	{ { 29109.233, 174.250, 21901.715 }, { 10.720, 159.500, 2.000 }, 1.25668, "Hotel" },
	{ { 29112.973, 174.250, 21892.055 }, { 10.257, 159.500, 2.000 }, 1.14360, "Hotel" },
	{ { 29117.634, 174.250, 21883.257 }, { 9.937, 159.500, 2.000 }, 1.02155, "Hotel" },
	{ { 29123.217, 174.250, 21875.317 }, { 9.772, 159.500, 2.000 }, 0.89341, "Hotel" },
	{ { 29129.722, 174.250, 21868.229 }, { 9.772, 159.500, 2.000 }, 0.76311, "Hotel" },
	{ { 29137.155, 174.250, 21861.987 }, { 9.937, 159.500, 2.000 }, 0.63497, "Hotel" },
	{ { 29145.522, 174.250, 21856.589 }, { 10.257, 159.500, 2.000 }, 0.51293, "Hotel" },
	{ { 29154.826, 174.250, 21852.036 }, { 10.720, 159.500, 2.000 }, 0.39984, "Hotel" },
	{ { 29267.527, 174.250, 21810.954 }, { 229.309, 159.500, 2.000 }, 0.34721, "Hotel" },
	{ { 29372.850, 174.250, 21783.993 }, { 26.264, 159.500, 2.000 }, -1.65880, "Hotel" },
	{ { 29370.961, 174.250, 21802.029 }, { 10.135, 159.500, 2.000 }, -1.71766, "Hotel" },
	{ { 29368.944, 174.250, 21811.496 }, { 9.523, 159.500, 2.000 }, -1.84775, "Hotel" },
	{ { 29365.830, 174.250, 21820.087 }, { 9.092, 159.500, 2.000 }, -1.99286, "Hotel" },
	{ { 29361.620, 174.250, 21827.812 }, { 8.869, 159.500, 2.000 }, -2.14876, "Hotel" },
	{ { 29356.312, 174.250, 21834.681 }, { 8.869, 159.500, 2.000 }, -2.30862, "Hotel" },
	{ { 29349.899, 174.250, 21840.703 }, { 9.092, 159.500, 2.000 }, -2.46452, "Hotel" },
	{ { 29342.371, 174.250, 21845.885 }, { 9.523, 159.500, 2.000 }, -2.60963, "Hotel" },
	{ { 29333.720, 174.250, 21850.224 }, { 10.135, 159.500, 2.000 }, -2.73971, "Hotel" },
	{ { 29271.887, 174.250, 21872.621 }, { 121.527, 159.500, 2.000 }, -2.79857, "Hotel" },
	{ { 29156.667, 174.250, 21913.557 }, { 123.033, 159.500, 2.000 }, -2.80185, "Hotel" },
	{ { 29062.000, 63.162, 21858.000 }, { 12.800, 3.200, 12.800 }, 0.00000, "Fountain" },
	{ { 28740.936, 60.824, 21932.097 }, { 102.591, 8.000, 1.200 }, -0.10743, "Wall" },
	{ { 28816.923, 61.276, 21940.845 }, { 50.421, 8.000, 1.200 }, -0.12928, "Wall" },
	{ { 28885.851, 61.160, 21955.331 }, { 90.831, 8.000, 1.200 }, -0.25032, "Wall" },
	{ { 28974.788, 60.178, 21983.561 }, { 96.208, 8.000, 1.200 }, -0.36120, "Wall" },
}
local MAT = {
	GLT = { sa = { C = "gla", R = "gla_r" }, shadow = true, thin = true },
	GLH = { sa = { C = "gla", R = "gla_r" }, shadow = true, thin = true },
	FNT = { tex = "mix", thin = true },
	FNH = { tex = "mix", thin = true },
	STN = { tex = "sto", shadow = true, thin = true },
	POG = { tex = "pod", thin = true },
	SOF = { sa = { C = "sof", E = "sof_e" }, glow = 1.4, thin = true },
	ASP = { tex = "asp", thin = true },
	PAV = { tex = "pav", thin = true },
	GRN = { tex = "grn", thin = true },
	LIT = { sa = { C = "lit", E = "white" }, nightonly = true, thin = true },
	LET = { sa = { C = "white", E = "white" }, glow = 1.6, thin = true },
	CRL = { sa = { C = "dot", E = "white" }, nightonly = true, thin = true },
}
local FR = CFrame.fromMatrix(V(0, 0, 0), V(1, 0, 0), Vector3.yAxis) -- a = X, b = Z of this frame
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
local PODIUM = { { 29115.8, 21864.3 }, { 29114.7, 21872.4 }, { 29103.2, 21892.8 }, { 29088.3, 21905.4 }, { 29046.3, 21922.7 }, { 29019.5, 21956.6 }, { 29019.6, 21958.0 }, { 29119.7, 21994.8 }, { 29156.9, 21998.2 }, { 29191.1, 21990.8 }, { 29251.0, 21953.1 }, { 29296.7, 21927.5 }, { 29351.0, 21905.2 }, { 29399.5, 21916.6 }, { 29450.8, 21926.9 }, { 29502.1, 21929.7 }, { 29515.9, 21925.6 }, { 29524.0, 21909.1 }, { 29525.1, 21877.8 }, { 29523.4, 21857.9 }, { 29514.8, 21845.3 }, { 29502.1, 21838.9 }, { 29429.2, 21827.5 }, { 29427.5, 21810.3 }, { 29375.1, 21801.7 }, { 29378.3, 21768.1 }, { 29377.4, 21767.1 }, { 29310.5, 21791.1 }, { 29193.9, 21772.7 }, { 29105.4, 21759.7 }, { 29096.8, 21767.3 }, { 29095.7, 21781.8 }, { 29101.0, 21793.3 }, { 29114.0, 21800.7 }, { 29148.3, 21813.8 }, { 29188.2, 21830.9 }, { 29148.2, 21848.1 } }
local PLANT = { { 28978.1, 21739.6 }, { 29091.1, 21757.8 }, { 29092.3, 21800.7 }, { 29036.9, 21802.4 }, { 28982.7, 21780.7 } }
local DRIVE = { { 28933.1, 21958.1 }, { 29029.5, 21997.3 }, { 29036.5, 21980.7 }, { 28963.4, 21949.8 }, { 29013.9, 21932.8 }, { 29086.9, 21902.7 }, { 29101.1, 21890.7 }, { 29112.0, 21871.2 }, { 29107.6, 21847.0 }, { 29089.4, 21830.5 }, { 29064.2, 21824.7 }, { 29018.4, 21830.8 }, { 28897.4, 21876.6 }, { 28841.5, 21911.2 }, { 28685.6, 21896.0 }, { 28684.4, 21920.0 }, { 28848.9, 21936.0 }, { 28849.1, 21934.3 } }
local YARD = { { 28700.0, 21893.0 }, { 28686.0, 21924.0 }, { 28842.0, 21945.0 }, { 28942.0, 21972.0 }, { 29030.0, 22002.0 }, { 29105.0, 21960.0 }, { 29130.0, 21900.0 }, { 29190.0, 21840.0 }, { 29150.0, 21800.0 }, { 29090.0, 21795.0 }, { 28985.0, 21805.0 }, { 28968.0, 21770.0 }, { 28780.0, 21835.0 }, { 28772.0, 21830.0 }, { 28772.0, 21748.0 }, { 28724.0, 21748.0 } }
local function inside(poly, x, z)
	local hit, j = false, #poly
	for i = 1, #poly do
		local p, q = poly[i], poly[j]
		if (p[2] > z) ~= (q[2] > z) and x < (q[1] - p[1]) * (z - p[2]) / (q[2] - p[2]) + p[1] then hit = not hit end
		j = i
	end
	return hit
end
local function old(T, home, m, pic)
	local MA = Enum.Material
	local R0, L0, W0 = home:FindFirstChild("Residences"), home:FindFirstChild("Lakeside"), home:FindFirstChild("PyayRdFront")
	-- 1. the old blue shells and the small old canopy
	for _, n in { "Podium", "Hotel" } do T.away(home:FindFirstChild(n)) end
	for _, d in home:GetChildren() do
		if d.Name == "Canopy" or d.Name == "CanopyFascia" or d.Name == "CanopyColumn" or d.Name == "Paver" or d.Name == "IslandKerb" or d.Name == "IslandLawn" then T.away(d) end
	end
	if R0 then
		for _, d in R0:GetChildren() do -- GroundPaving and Walkway stay: the penthouse lobby stands on them
			if d.Name ~= "GroundPaving" and d.Name ~= "Walkway" then T.away(d) end
		end
	end
	-- 2. lake side: the real podium wing stands where the made-up pavilion was; pool, loungers, deck and palms stay
	T.each(L0, { "PavilionGlass", "Mullion", "PavilionFloor", "PavilionMidFloor", "PavilionRoof", "PavilionLight" }, T.away)
	if L0 then
		for _, d in L0:GetChildren() do -- a palm and bean bags that would stick through the new wing
			local q = d:GetPivot().Position
			if d.Name ~= "Terrace" and d.Name ~= "TerraceBase" and d.Name ~= "TimberDeck" and inside(PODIUM, q.X, q.Z) then T.away(d) end
		end
	end
	-- 3. Pyay Road: the wall is white in the photos, and open where the drive comes in
	T.each(W0, { "Wall" }, function(p, x, _, z) if z > 21893 then T.away(p) else T.alter(p, { Color = C(222, 221, 215), Material = MA.Concrete }) end end)
	-- 4. whatever else of the map stands inside the new walls or on the drive: ordinary houses, trees, bushes
	local map = workspace.Yangon1to1
	for _, d in map.Buildings:GetDescendants() do
		if d:IsA("BasePart") then
			local q = d.Position
			if q.X > 28690 and q.X < 29540 and q.Z > 21730 and q.Z < 22010 and (inside(PODIUM, q.X, q.Z) or inside(PLANT, q.X, q.Z) or inside(DRIVE, q.X, q.Z)) then T.away(d) end
		end
	end
	if W0 then
		for _, d in W0:GetChildren() do
			local q = d:GetPivot().Position
			if d.Name ~= "Wall" and d.Name ~= "NamePlate" and q.Z > 21890 then T.away(d) end
		end
	end
	-- 5. the ground under the drive and the paving gets their own colour, so nothing green shows at a seam
	T.save(28684, 29200, 50, 74, 21744, 22004)
	local TR = workspace.Terrain
	for x = 28684, 29200, 4 do
		for z = 21744, 22004, 4 do
			if inside(YARD, x, z) or inside(DRIVE, x, z) then
				local to = inside(DRIVE, x, z) and MA.Asphalt or MA.Pavement
				local x0, z0 = x // 4 * 4, z // 4 * 4
				for _, f in { MA.Grass, MA.LeafyGrass, MA.Ground, MA.Mud } do TR:ReplaceMaterial(Region3.new(V(x0, 48, z0), V(x0 + 4, 76, z0 + 4)), 4, f, to) end
			end
		end
	end
	-- 6. client houses, fences and trees stay off the new walls and the drive
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	if KO then
		for _, b in { { 28690, 28970, 21745, 21935 }, { 28840, 29110, 21800, 21960 }, { 28975, 29430, 21765, 21925 }, { 29030, 29240, 21900, 21990 }, { 29420, 29530, 21815, 21930 } } do
			local k = Instance.new("Part")
			k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = NAME, true, 1, false, false, false
			k.Size, k.Position = V(b[2] - b[1], 600, b[4] - b[3]), V((b[1] + b[2]) / 2, 300, (b[3] + b[4]) / 2)
			CS:AddTag(k, NAME .. "New")
			k.Parent = KO
		end
	end
	-- palms on the island, as on the night photo (the same palm the lake side uses)
	local kit = game:GetService("ServerStorage"):FindFirstChild("MonacoKit")
	local palm = kit and kit:FindFirstChild("Palm", true)
	if palm and palm:IsA("Model") then
		for i, q in { { 28915, 62.4, 21911 }, { 28942, 62.6, 21906 }, { 28968, 62.8, 21896 }, { 28994, 63.1, 21886 }, { 29020, 63.3, 21875 }, { 29044, 63.4, 21866 } } do
			local c = palm:Clone()
			c:PivotTo(CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, i * 1.7, 0))
			CS:AddTag(c, NAME .. "New")
			c.Parent = home
		end
	end
	-- 7. how far the drawn drive lies over the real ground (wanted: 0.1 to 0.7)
	local lo, hi = 9, -9
	for _, q in { { 28706, 21909, 60.14 }, { 28844, 21922, 61.24 }, { 28936, 21948, 60.72 }, { 28902, 21886, 62.35 }, { 29021, 21841, 63.59 } } do
		local y = T.top(q[1], q[2], { m })
		if y then lo, hi = math.min(lo, q[3] - y), math.max(hi, q[3] - y) end
	end
	print(NAME, ("drive over the ground: %.2f to %.2f"):format(lo, hi))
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
		local k = d:IsA("MeshPart") and d.Name:match("^LOTT31_(%u+)")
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
	return ("%s: %d of 13 meshes in%s; %d old pieces put away, %d changed"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m)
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
