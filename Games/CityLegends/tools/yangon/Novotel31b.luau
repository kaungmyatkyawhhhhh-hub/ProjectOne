--!nocheck
--[[ Novotel, second round (JUDGE_2.md): one level grey paving from the lane to Pyay Road and from the hotel to its lane, 8 fan palms in clipped hedge drums, 8 steel poles, bronze mirror columns in thin upright lines.
Made by build/swarm31/hotels/luau31b.py, 31 Dec 2026. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.check())                -- the ground as it is; run it again after go()
	print(M.look())                 -- what stands there now and what go() would move (changes nothing)
	print(M.go(modelId, { fld = 0, gol = 0, hdg = 0, pal = 0 }))   -- picture ids; the model = new.glb uploaded
	print(M.undo())                 -- everything back as it was
Old parts are never deleted: they wait in ServerStorage.Novotel31bOld. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, HOME = "Novotel31b", function() return workspace.Yangon1to1.Landmarks:FindFirstChild("NovotelYangonMax") end
-- mesh: middle, size (map studs)
local NEW = {
	FLD = { { 27540.736, 61.209, 30027.459 }, { 116.203, 8.418, 192.231 } },
	GOL = { { 27509.755, 73.804, 30046.428 }, { 42.000, 23.292, 51.274 } },
	HDG = { { 27572.149, 63.557, 30011.452 }, { 46.327, 5.674, 144.184 } },
	PAL = { { 27567.309, 77.577, 30010.538 }, { 51.576, 34.010, 141.467 } },
}
-- walls the player touches: middle, size, turn (radians round Y)
local BOX = {
	{ { 27552.189, 61.870, 29942.497 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27541.809, 66.972, 29940.093 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27557.899, 62.235, 29962.186 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27547.518, 67.391, 29959.782 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27563.608, 62.612, 29981.875 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27553.228, 67.771, 29979.471 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27569.317, 62.997, 30001.564 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27558.937, 68.152, 29999.160 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27575.027, 63.386, 30021.253 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27564.647, 68.537, 30018.849 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27580.736, 63.763, 30040.942 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27570.356, 68.918, 30038.538 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27586.446, 64.115, 30060.631 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27576.065, 69.282, 30058.227 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
	{ { 27592.155, 64.524, 30080.320 }, { 5.200, 3.500, 5.200 }, 0.28224, "Drum" },
	{ { 27581.775, 69.682, 30077.916 }, { 0.400, 12.000, 0.400 }, 0.28224, "Pole" },
}
local MAT = {
	FLD = { tex = "fld" },
	HDG = { tex = "hdg", thin = true, shadow = true },
	GOL = { tex = "gol", thin = true, shadow = true },
	PAL = { tex = "pal", thin = true, shadow = true },
}
local FR = CFrame.fromMatrix(V(27215.6, 0, 30211.9), V(0.96044, 0, -0.27851), Vector3.yAxis) -- a = X, b = Z of this frame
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
-- floors under the drawn sheets: middle of the top (a, y, b), slope along a, slope along b, size
local FLOOR = {
	{ 375.23, 61.009, -167.12, -0.00179, 0.02424, 11.31, 2.0, 13.10 },
	{ 375.07, 61.331, -152.19, -0.00179, 0.01863, 11.62, 2.0, 16.77 },
	{ 375.29, 61.636, -135.42, -0.00024, 0.01747, 11.19, 2.0, 16.77 },
	{ 375.56, 61.939, -118.65, 0.00093, 0.01814, 10.64, 2.0, 16.77 },
	{ 375.83, 62.268, -101.89, -0.00146, 0.01834, 10.10, 2.0, 16.77 },
	{ 376.10, 62.570, -85.12, 0.00093, 0.01863, 9.57, 2.0, 16.77 },
	{ 376.36, 62.894, -68.36, -0.00193, 0.01706, 9.04, 2.0, 16.77 },
	{ 376.63, 63.189, -51.59, -0.00076, 0.01757, 8.50, 2.0, 16.77 },
	{ 376.90, 63.497, -34.83, -0.00006, 0.01776, 7.96, 2.0, 16.77 },
	{ 377.17, 63.819, -18.86, 0.00056, 0.02064, 7.43, 2.0, 15.17 },
	{ 386.69, 60.980, -168.66, 0.00233, 0.02233, 11.62, 2.0, 16.18 },
	{ 386.69, 61.323, -152.19, 0.00021, 0.01928, 11.62, 2.0, 16.77 },
	{ 386.69, 61.636, -135.42, 0.00008, 0.01833, 11.62, 2.0, 16.77 },
	{ 386.69, 61.945, -118.65, 0.00009, 0.01867, 11.62, 2.0, 16.77 },
	{ 386.69, 62.261, -101.89, -0.00028, 0.01879, 11.62, 2.0, 16.77 },
	{ 386.69, 62.574, -85.12, 0.00011, 0.01877, 11.62, 2.0, 16.77 },
	{ 386.69, 62.886, -68.36, -0.00024, 0.01800, 11.62, 2.0, 16.77 },
	{ 386.69, 63.185, -51.59, -0.00047, 0.01793, 11.62, 2.0, 16.77 },
	{ 386.69, 63.497, -34.83, -0.00045, 0.01958, 11.62, 2.0, 16.77 },
	{ 386.69, 63.867, -18.06, 0.00315, 0.02498, 11.62, 2.0, 16.77 },
	{ 397.47, 61.011, -168.95, 0.00517, 0.02108, 9.95, 2.0, 16.77 },
	{ 397.55, 61.329, -152.19, 0.00071, 0.01766, 10.09, 2.0, 16.77 },
	{ 397.63, 61.636, -135.42, -0.00004, 0.01865, 10.26, 2.0, 16.77 },
	{ 397.71, 61.941, -118.65, -0.00076, 0.01865, 10.42, 2.0, 16.77 },
	{ 397.80, 62.258, -101.89, -0.00030, 0.01899, 10.59, 2.0, 16.77 },
	{ 397.88, 62.576, -85.12, 0.00020, 0.01895, 10.76, 2.0, 16.77 },
	{ 397.97, 62.889, -68.36, 0.00089, 0.01801, 10.94, 2.0, 16.77 },
	{ 398.10, 63.177, -51.59, -0.00080, 0.01765, 11.19, 2.0, 16.77 },
	{ 398.22, 63.479, -34.83, -0.00281, 0.01930, 11.45, 2.0, 16.77 },
	{ 398.31, 63.851, -18.06, -0.00723, 0.02721, 11.62, 2.0, 16.76 },
	{ 305.34, 61.522, -11.23, 0.03530, -0.03377, 10.29, 2.0, 12.64 },
	{ 320.11, 65.251, -49.37, -0.06228, -0.11561, 1.33, 2.0, 2.37 },
	{ 320.11, 64.374, -40.97, -0.01567, -0.08992, 1.33, 2.0, 14.42 },
	{ 320.11, 63.278, -26.55, 0.01198, -0.07277, 1.33, 2.0, 14.42 },
	{ 315.63, 62.066, -12.52, 0.05930, -0.03702, 10.29, 2.0, 13.63 },
	{ 330.36, 61.567, -170.79, -0.06772, 0.02482, 1.42, 2.0, 14.42 },
	{ 330.36, 61.930, -156.36, -0.06246, 0.02528, 1.42, 2.0, 14.42 },
	{ 330.36, 62.293, -141.94, -0.05751, 0.02502, 1.42, 2.0, 14.42 },
	{ 330.36, 62.653, -127.52, -0.05881, 0.02493, 1.42, 2.0, 14.42 },
	{ 330.36, 63.012, -113.09, -0.06085, 0.02495, 1.42, 2.0, 14.42 },
	{ 330.36, 63.372, -98.67, -0.06293, 0.02492, 1.42, 2.0, 14.42 },
	{ 330.36, 63.732, -84.24, -0.06522, 0.02493, 1.42, 2.0, 14.42 },
	{ 330.36, 64.091, -69.82, -0.06825, 0.02485, 1.42, 2.0, 14.42 },
	{ 325.92, 64.744, -55.40, -0.07246, 0.01296, 10.29, 2.0, 14.42 },
	{ 325.92, 64.213, -40.97, -0.03214, -0.06874, 10.29, 2.0, 14.42 },
	{ 325.92, 63.345, -26.55, 0.01120, -0.05609, 10.29, 2.0, 14.42 },
	{ 325.92, 62.625, -12.91, 0.04348, -0.04660, 10.29, 2.0, 12.84 },
	{ 336.21, 61.163, -170.79, -0.07184, 0.02789, 10.29, 2.0, 14.42 },
	{ 336.21, 61.608, -156.36, -0.05414, 0.03115, 10.29, 2.0, 14.42 },
	{ 336.21, 62.016, -141.94, -0.04611, 0.02509, 10.29, 2.0, 14.42 },
	{ 336.21, 62.360, -127.52, -0.04937, 0.02345, 10.29, 2.0, 14.42 },
	{ 336.21, 62.702, -113.09, -0.05249, 0.02405, 10.29, 2.0, 14.42 },
	{ 336.21, 63.043, -98.67, -0.05568, 0.02327, 10.29, 2.0, 14.42 },
	{ 336.21, 63.382, -84.24, -0.05927, 0.02377, 10.29, 2.0, 14.42 },
	{ 336.21, 63.718, -69.82, -0.06300, 0.02230, 10.29, 2.0, 14.42 },
	{ 336.21, 63.995, -55.40, -0.07049, 0.01329, 10.29, 2.0, 14.42 },
	{ 336.21, 63.836, -40.97, -0.03697, -0.02568, 10.29, 2.0, 14.42 },
	{ 336.21, 63.450, -26.55, 0.00961, -0.02708, 10.29, 2.0, 14.42 },
	{ 336.21, 63.082, -13.30, 0.04205, -0.02980, 10.29, 2.0, 12.08 },
	{ 344.23, 60.570, -170.79, -0.07233, 0.03913, 5.75, 2.0, 14.42 },
	{ 344.47, 61.177, -156.36, -0.04806, 0.04062, 6.21, 2.0, 14.42 },
	{ 344.70, 61.642, -141.94, -0.04109, 0.02229, 6.68, 2.0, 14.42 },
	{ 344.93, 61.929, -127.52, -0.04883, 0.02166, 7.14, 2.0, 14.42 },
	{ 345.16, 62.232, -113.09, -0.05202, 0.02451, 7.61, 2.0, 14.42 },
	{ 345.39, 62.533, -98.67, -0.05557, 0.01971, 8.07, 2.0, 14.42 },
	{ 345.62, 62.822, -84.24, -0.06009, 0.02248, 8.53, 2.0, 14.42 },
	{ 345.85, 63.126, -69.82, -0.05932, 0.01825, 8.98, 2.0, 14.42 },
	{ 346.08, 63.369, -55.40, -0.05492, 0.01669, 9.45, 2.0, 14.42 },
	{ 346.31, 63.511, -40.97, -0.02660, 0.00552, 9.90, 2.0, 14.42 },
	{ 346.50, 63.560, -26.55, 0.01315, 0.00197, 10.29, 2.0, 14.42 },
	{ 346.41, 63.534, -13.76, 0.03941, -0.00876, 10.11, 2.0, 11.16 },
}
-- trees and palms of the game: kind, x, y (foot), z, turn, width, height
local PLANT = {
	{ "ToddyPalm", 27552.19, 60.82, 29942.50, 0, 15.8, 31.0 },
	{ "ToddyPalm", 27557.90, 61.18, 29962.19, 77, 16.6, 32.5 },
	{ "ToddyPalm", 27563.61, 61.56, 29981.87, 154, 14.7, 28.8 },
	{ "ToddyPalm", 27569.32, 61.95, 30001.56, 231, 16.7, 32.7 },
	{ "ToddyPalm", 27575.03, 62.34, 30021.25, 308, 15.6, 30.6 },
	{ "ToddyPalm", 27580.74, 62.71, 30040.94, 25, 15.2, 29.8 },
	{ "ToddyPalm", 27586.45, 63.06, 30060.63, 102, 16.9, 33.1 },
	{ "ToddyPalm", 27592.16, 63.47, 30080.32, 179, 14.8, 29.1 },
}
local SRC = { -- (assets that are in the game already: Palms.luau, Trees31.luau)
	ToddyPalm = { model = 71632052131304, atlas = "rbxassetid://86989180507805", size = V(18.871, 64.621, 18.966), mid = V(0.122, 31.860, 0.369) },
	Shade = { model = 91489683436845, atlas = "rbxassetid://131985179606788" },
	RainA = { model = 91489683436845, atlas = "rbxassetid://131985179606788" },
	RainB = { model = 91489683436845, atlas = "rbxassetid://131985179606788" },
}
local function tilt(f, dy) -- frame of a floor: x and z along its slopes
	local x = FR:VectorToWorldSpace(V(1, f[4], 0)).Unit
	local z = FR:VectorToWorldSpace(V(0, f[5], 1)).Unit
	local y = z:Cross(x).Unit
	return CFrame.fromMatrix(put(f[1], f[2], f[3]).Position + y * dy, x, y)
end
local function floors(m)
	for _, f in FLOOR do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = "Wall_Floor", true, false, false, 1
		p.Size, p.CFrame = V(f[6], f[7], f[8]), tilt(f, -f[7] / 2)
		p.Parent = m
	end
end
local function cut() -- (T.save first) no ground above 1.6 under a sheet
	for _, f in FLOOR do workspace.Terrain:FillBlock(tilt(f, -1.6 + 9), V(f[6], 18, f[8]), Enum.Material.Air) end
end
local function plants(m)
	local got, n = {}, 0
	for _, e in PLANT do
		local s = SRC[e[1]]
		got[s.model] = got[s.model] or IS:LoadAsset(s.model)
		local q = got[s.model]:FindFirstChild(e[1], true):Clone()
		local size, mid = s.size or q.Size, s.mid or q.Position
		local k = V(e[6] / math.max(size.X, size.Z), e[7] / size.Y, e[6] / math.max(size.X, size.Z))
		for _, x in q:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
		q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.DoubleSided = true, false, false, false, true, e[1] == "ToddyPalm"
		q.Material, q.Color, q.CollisionFidelity, q.RenderFidelity = Enum.Material.Plastic, C(255, 255, 255), Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		q.Size, q.CFrame = size * k, CFrame.new(e[2], e[3], e[4]) * CFrame.Angles(0, math.rad(e[5]), 0) * CFrame.new(mid * k)
		local a = Instance.new("SurfaceAppearance")
		a.ColorMap, a.RoughnessMap, a.AlphaMode = s.atlas, "rbxassetid://129339459957618", Enum.AlphaMode.Transparency
		a.Parent = q
		q.Parent = m
		if e[1] ~= "ToddyPalm" then -- (a palm's drum has its own box)
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanTouch, p.Transparency, p.Size, p.CFrame = "Wall_Trunk", true, false, 1, V(1.8, 12, 1.8), CFrame.new(e[2], e[3] + 6, e[4])
			p.Parent = m
		end
		n += 1
	end
	for _, a in got do a:Destroy() end
	return n
end
local function keep(a0, a1, b0, b1, turn) -- the client builds none of its trees, fences or houses in this box
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	if not KO then return end
	local k = Instance.new("Part")
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = NAME, true, 1, false, false, false
	k.Size, k.CFrame = V(a1 - a0, 60, b1 - b0), put((a0 + a1) / 2, 70, (b0 + b1) / 2) * CFrame.Angles(0, turn or 0, 0)
	CS:AddTag(k, NAME .. "New")
	k.Parent = KO
end
local function old(T, home, m, pic)
	local live = home:FindFirstChild("Novotel31")
	assert(live, "Novotel31 has to stand in the map first")
	-- 1. burnt gold columns and the few old hedge boxes go
	for _, d in live:GetChildren() do if d.Name == "GOL" or d.Name == "HDG" then T.away(d) end end
	-- 2. our two floor slabs south of the glass box stood up to 5 over the side street (the open edge): the new sheet runs down to its pavement
	for _, p in home.Forecourt:GetChildren() do
		if p.Name == "Paving" and p:IsA("BasePart") then
			local q = FR:PointToObjectSpace(p.Position)
			if q.Z > -49 then T.away(p) end
		end
	end
	-- 3. what stands on the strip between lane and Pyay Road
	T.each(home.Forecourt, { "Flagpole", "FlagBall", "Flag", "Hedge", "BUSH", "ToddyPalm", "Palm", "LampPole" }, function(p, a, _, b)
		if a > 352 and a < 410 and b > -180 and b < 0 then T.away(p) end
	end)
	local green = workspace.Yangon1to1:FindFirstChild("Green")
	for _, d in green and green:GetDescendants() or {} do
		if d:IsA("Model") or d:IsA("MeshPart") and not d.Parent:IsA("Model") then
			local s = d:IsA("Model") and d:GetExtentsSize() or d.Size
			local q = FR:PointToObjectSpace(d:GetPivot().Position)
			if math.max(s.X, s.Z) < 70 and q.X > 368 and q.X < 402 and q.Z > -178 and q.Z < -12 then T.away(d) end
		end
	end
	keep(369.5, 401.5, -177, -13)
	-- 4. the grass hump and the broken block go: nothing of the ground stands above the sheets
	T.save(299, 403, 48, 84, -182, 2)
	cut()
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
		local k = d:IsA("MeshPart") and d.Name:match("^NOVB31_(%u+)")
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
	floors(m)
	local grown = plants(m)
	CS:AddTag(m, NAME .. "New")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	m.Parent = home
	local bad = {}
	for k in miss do table.insert(bad, k) end
	return ("%s: %d of 4 meshes in%s; %d old pieces put away, %d changed, %d trees or palms"):format(NAME, n, #bad > 0 and ", MISSING " .. table.concat(bad, " ") or "", T.n - T.m, T.m, grown)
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
function M.check() -- before go(): what is wrong now; after go(): must say "floors fine"
	local bad, o = 0, {}
	for _, f in FLOOR do
		local top = tilt(f, 0).Position
		local h = workspace:Raycast(top + V(0, 9, 0), V(0, -16, 0))
		local d = h and h.Position.Y - top.Y
		if not d or math.abs(d) > 0.3 then
			bad += 1
			if #o < 14 then table.insert(o, ("  a %.0f b %.0f: %s"):format(f[1], f[3], d and ("%s %+.1f"):format(h.Instance:GetFullName(), d) or "nothing")) end
		end
	end
	local cur = HOME() and HOME():FindFirstChild(NAME)
	local t = { cur and "stands in the map" or "not in the map", bad == 0 and ("floors fine (%d)"):format(#FLOOR) or ("%d of %d floor points are not on the sheet"):format(bad, #FLOOR) }
	if cur then
		local n, p, blank = 0, 0, {}
		for _, d in cur:GetChildren() do
			if d:IsA("MeshPart") then
				if SRC[d.Name] then
					p += 1
				else
					n += 1
				end
				if d.TextureID == "" and not d:FindFirstChildWhichIsA("SurfaceAppearance") then table.insert(blank, d.Name) end
			end
		end
		table.insert(t, ("%d meshes, %d trees or palms, without a picture: %s"):format(n, p, #blank > 0 and table.concat(blank, " ") or "none"))
	end
	return NAME .. ": " .. table.concat(t, "; ") .. (#o > 0 and "\n" .. table.concat(o, "\n") or "")
end
return M
