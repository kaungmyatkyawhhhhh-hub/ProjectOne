--!nonstrict
--[[ Strand30 (Edit; 31 Dec 2026). The Strand hotel (tools/yangon/city/strand30.py). Written by tools/yangon/city/ot30_luau.py, do not edit by hand.
	W = loadstring(text)()   W.look()   W.go(newModelId, { art=, cut=, lit=, litE=, rof=, wal= })   W.undo()
	go() checks everything first and changes nothing when a mesh or a picture is missing. Old model, loose things in the footprint and the
	ground go to ServerStorage.Strand30Old; undo() brings them back. ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local NAME, STORE, FLOOR = "Strand30", "Strand30Old", 29.2
-- middle and size of every mesh; y counts from the floor
local NEW = {
	ART = { 37293.811, 30.7, 46657.722, 263.825, 67.4, 278.847 },
	CUT = { 37217.396, 30.148, 46783.883, 99.675, 51.504, 21.439 },
	LIT = { 37296.195, 24.35, 46652.009, 257.356, 45.7, 261.627 },
	ROF = { 37300.346, 49.175, 46645.781, 248.504, 30.35, 252.714 },
	WAL = { 37295.551, 29.85, 46656.674, 258.503, 65.7, 274.91 },
}
local TEX = { ART = "art", ROF = "rof", WAL = "wal" }
local OLD = { "strand_hotel" }
-- invisible solids: name, middle, size (all turned with the building)
local BOX = {
	{ "Step", 37217.87, 0.35, 46772.53, 13.8, 4.7, 0.9 },
	{ "Step", 37217.85, 0.01, 46773.43, 13.8, 4.03, 0.9 },
	{ "Step", 37217.83, -0.32, 46774.33, 13.8, 3.35, 0.9 },
	{ "Step", 37217.81, -0.66, 46775.23, 13.8, 2.67, 0.9 },
	{ "Column", 37171.42, 7.5, 46790.59, 2.8, 17, 2.7 },
	{ "Column", 37179.68, 7.5, 46790.77, 2.8, 17, 2.7 },
	{ "Column", 37188.14, 7.5, 46790.96, 2.8, 17, 2.7 },
	{ "Column", 37196.59, 7.5, 46791.16, 2.8, 17, 2.7 },
	{ "Column", 37204.95, 7.5, 46791.34, 2.8, 17, 2.7 },
	{ "Column", 37211.19, 7.5, 46791.49, 2.8, 17, 2.7 },
	{ "Column", 37223.68, 7.5, 46791.77, 2.8, 17, 2.7 },
	{ "Column", 37229.93, 7.5, 46791.91, 2.8, 17, 2.7 },
	{ "Column", 37238.29, 7.5, 46792.1, 2.8, 17, 2.7 },
	{ "Column", 37246.74, 7.5, 46792.29, 2.8, 17, 2.7 },
	{ "Column", 37255.2, 7.5, 46792.48, 2.8, 17, 2.7 },
	{ "Column", 37263.46, 7.5, 46792.67, 2.8, 17, 2.7 },
	{ "Pier", 37168.26, 7.5, 46790.16, 3.6, 17, 3.4 },
	{ "Pier", 37207.97, 7.5, 46791.06, 3.35, 17, 3.4 },
	{ "Pier", 37226.92, 7.5, 46791.49, 3.35, 17, 3.4 },
	{ "Pier", 37266.63, 7.5, 46792.39, 3.6, 17, 3.4 },
	{ "Kerb", 37188.65, -0.55, 46790.88, 44.4, 2.9, 2.9 },
	{ "Kerb", 37246.23, -0.55, 46792.18, 44.4, 2.9, 2.9 },
	{ "Roof", 37217.64, 17.4, 46782.53, 102, 3.2, 20.9 },
	{ "Parapet", 37217.42, 20.25, 46792.63, 102, 2.5, 0.7 },
	{ "Parapet", 37167.01, 20.25, 46781.38, 0.7, 2.5, 20.9 },
	{ "Parapet", 37268.28, 20.25, 46783.67, 0.7, 2.5, 20.9 },
	{ "Column", 37168.15, 7.5, 46775.16, 2.8, 17, 2.8 },
	{ "Column", 37267.42, 7.5, 46777.4, 2.8, 17, 2.8 },
	{ "Drive", 37216.86, -1.5, 46782.01, 105.6, 3, 19.9 },
	{ "Annexe", 37379.8, 16.75, 46578.19, 87.4, 37.5, 116 },
	{ "House", 37180.31, 26, 46699.66, 23.6, 58, 143.1 },
	{ "House", 37258.69, 26, 46701.44, 23.6, 58, 143.1 },
	{ "House", 37219.99, 26, 46678.96, 54.8, 58, 99.9 },
	{ "House", 37218.37, 35.45, 46750.49, 54.8, 39.1, 43.2 },
	{ "Floor", 37218.37, -0.15, 46750.49, 54.8, 5.7, 43.2 },
	{ "Wall", 37202, 9.3, 46771.02, 23, 13.2, 1.4 },
	{ "Wall", 37233.79, 9.3, 46771.74, 23, 13.2, 1.4 },
	{ "Wall", 37217.9, 14.65, 46771.38, 8.8, 2.5, 1.4 },
}
-- ground you stand on: 9 numbers a triangle, the same as drawn
local TRIS = {
	37166.792, -0.883, 46792.326, 37166.643, -0.844, 46790.829, 37166.612, -0.883, 46792.203, 37166.643, -0.844, 46790.829, 37166.792, -0.883, 46792.326, 37168.427, -0.91, 46793.019, 37192.137, -1.393, 46791.405, 37169.775, -0.918, 46793.293, 37193.41, -1.393, 46794.256, 37264.315, -0.811, 46797.146, 37243.124, -1.34, 46792.557, 37240.68, -1.34, 46796.183,
	37268.617, -0.599, 46793.134, 37264.315, -0.811, 46797.146, 37265.938, -0.778, 46796.64, 37268.617, -0.599, 46793.134, 37267.326, -0.732, 46795.832, 37268.431, -0.675, 46794.852, 37268.431, -0.675, 46794.852, 37268.583, -0.675, 46794.639, 37268.617, -0.599, 46793.134, 37166.643, -0.844, 46790.829, 37169.775, -0.918, 46793.293, 37192.137, -1.393, 46791.405,
	37166.643, -0.844, 46790.829, 37168.427, -0.91, 46793.019, 37169.775, -0.918, 46793.293, 37217.63, -1.36, 46791.981, 37240.68, -1.34, 46796.183, 37243.124, -1.34, 46792.557, 37267.326, -0.732, 46795.832, 37268.617, -0.599, 46793.134, 37265.938, -0.778, 46796.64, 37192.137, -1.393, 46791.405, 37193.41, -1.393, 46794.256, 37217.63, -1.36, 46791.981,
	37217.63, -1.36, 46791.981, 37193.41, -1.393, 46794.256, 37217.045, -1.36, 46795.22, 37264.315, -0.811, 46797.146, 37268.617, -0.599, 46793.134, 37243.124, -1.34, 46792.557, 37240.68, -1.34, 46796.183, 37217.63, -1.36, 46791.981, 37217.045, -1.36, 46795.22, 37272.101, 3.079, 46630.171, 37271.694, 2.979, 46648.166, 37275.859, 2.979, 46648.26,
	37275.859, 2.979, 46648.26, 37276.637, 3.079, 46630.273, 37272.101, 3.079, 46630.171, 37271.697, 2.979, 46648.066, 37271.29, 2.708, 46666.062, 37275.085, 2.708, 46666.147, 37275.085, 2.708, 46666.147, 37275.863, 2.979, 46648.16, 37271.697, 2.979, 46648.066, 37274.623, 2.708, 46676.825, 37270.885, 2.708, 46683.957, 37274.316, 2.708, 46684.035,
	37274.623, 2.708, 46676.825, 37275.089, 2.708, 46666.048, 37271.292, 2.708, 46665.962, 37274.623, 2.708, 46676.825, 37270.885, 2.708, 46683.957, 37274.623, 2.708, 46676.825, 37270.885, 2.708, 46683.957, 37274.623, 2.708, 46676.825, 37271.292, 2.708, 46665.962, 37273.606, 2.3, 46700.727, 37270.481, 2.3, 46701.853, 37273.548, 2.3, 46701.922,
	37270.887, 2.708, 46683.857, 37273.606, 2.3, 46700.727, 37274.32, 2.708, 46683.935, 37270.481, 2.3, 46701.853, 37273.606, 2.3, 46700.727, 37270.887, 2.708, 46683.857, 37272.908, 2.06, 46716.697, 37270.076, 2.06, 46719.748, 37272.759, 2.06, 46719.809, 37270.076, 2.06, 46719.748, 37272.908, 2.06, 46716.697, 37273.214, 2.238, 46708.794,
	37273.214, 2.238, 46708.793, 37273.552, 2.3, 46701.822, 37270.483, 2.3, 46701.753, 37270.076, 2.06, 46719.748, 37273.214, 2.238, 46708.794, 37270.483, 2.3, 46701.753, 37273.214, 2.238, 46708.793, 37273.214, 2.238, 46708.793, 37270.483, 2.3, 46701.753, 37270.483, 2.3, 46701.753, 37273.214, 2.238, 46708.794, 37273.214, 2.238, 46708.794,
	37273.214, 2.238, 46708.794, 37273.214, 2.238, 46708.793, 37270.483, 2.3, 46701.753, 37272.197, 1.806, 46732.687, 37269.672, 1.738, 46737.643, 37271.978, 1.738, 46737.696, 37270.078, 2.06, 46719.648, 37272.197, 1.806, 46732.687, 37272.521, 2.002, 46724.765, 37272.521, 2.002, 46724.764, 37272.764, 2.06, 46719.709, 37270.078, 2.06, 46719.648,
	37272.197, 1.806, 46732.687, 37270.078, 2.06, 46719.648, 37269.672, 1.738, 46737.643, 37272.521, 2.002, 46724.764, 37272.521, 2.002, 46724.764, 37270.078, 2.06, 46719.648, 37270.078, 2.06, 46719.648, 37272.521, 2.002, 46724.765, 37272.521, 2.002, 46724.765, 37272.521, 2.002, 46724.765, 37272.521, 2.002, 46724.764, 37270.078, 2.06, 46719.648,
	37271.844, 1.738, 46740.745, 37269.267, 1.375, 46755.539, 37271.184, 1.375, 46755.582, 37269.674, 1.738, 46737.543, 37271.844, 1.738, 46740.745, 37271.982, 1.738, 46737.596, 37269.267, 1.375, 46755.539, 37271.844, 1.738, 46740.745, 37269.674, 1.738, 46737.543, 37270.514, 0.714, 46772.793, 37268.867, 0.714, 46773.234, 37270.492, 0.714, 46773.271,
	37268.867, 0.714, 46773.234, 37270.514, 0.714, 46772.793, 37270.76, 0.977, 46764.759, 37269.269, 1.375, 46755.439, 37271.131, 1.375, 46756.79, 37271.189, 1.375, 46755.482, 37270.76, 0.977, 46764.759, 37268.867, 0.714, 46773.234, 37270.76, 0.977, 46764.759, 37271.131, 1.375, 46756.79, 37269.269, 1.375, 46755.439, 37270.76, 0.977, 46764.758,
	37268.867, 0.714, 46773.234, 37270.76, 0.977, 46764.759, 37269.269, 1.375, 46755.439, 37270.76, 0.977, 46764.759, 37270.76, 0.977, 46764.758, 37269.269, 1.375, 46755.439, 37269.269, 1.375, 46755.439, 37270.76, 0.977, 46764.759, 37270.76, 0.977, 46764.759, 37169.72, 2.501, 46645.861, 37170.127, 2.501, 46627.866, 37168.859, 2.501, 46627.837,
	37168.859, 2.501, 46627.837, 37168.06, 2.501, 46645.823, 37169.72, 2.501, 46645.861, 37169.316, 2.602, 46663.756, 37169.723, 2.501, 46645.761, 37168.064, 2.501, 46645.724, 37168.064, 2.501, 46645.724, 37167.265, 2.602, 46663.71, 37169.316, 2.602, 46663.756, 37166.76, 2.602, 46675.059, 37169.318, 2.602, 46663.656, 37167.269, 2.602, 46663.61,
	37166.76, 2.602, 46675.059, 37166.463, 2.406, 46681.597, 37168.911, 2.406, 46681.652, 37169.318, 2.602, 46663.656, 37166.76, 2.602, 46675.059, 37168.911, 2.406, 46681.652, 37166.76, 2.602, 46675.059, 37166.76, 2.602, 46675.059, 37168.911, 2.406, 46681.652, 37166.396, 2.406, 46683.056, 37168.913, 2.406, 46681.552, 37166.467, 2.406, 46681.497,
	37168.913, 2.406, 46681.552, 37166.396, 2.406, 46683.056, 37166.046, 2.346, 46691.058, 37168.507, 2.152, 46699.547, 37165.688, 2.152, 46699.098, 37165.671, 2.152, 46699.483, 37168.913, 2.406, 46681.552, 37166.046, 2.346, 46691.058, 37168.507, 2.152, 46699.547, 37165.688, 2.152, 46699.098, 37168.507, 2.152, 46699.547, 37166.046, 2.346, 46691.058,
	37168.507, 2.152, 46699.547, 37166.046, 2.346, 46691.058, 37166.046, 2.346, 46691.058, 37168.102, 1.4, 46717.443, 37168.509, 2.152, 46699.447, 37165.675, 2.152, 46699.383, 37165.675, 2.152, 46699.383, 37164.874, 1.4, 46717.37, 37168.102, 1.4, 46717.443, 37164.379, 1.301, 46728.494, 37168.104, 1.4, 46717.343, 37164.879, 1.4, 46717.27,
	37164.379, 1.301, 46728.494, 37164.078, 1.523, 46735.256, 37167.698, 1.523, 46735.338, 37168.104, 1.4, 46717.343, 37164.379, 1.301, 46728.494, 37167.698, 1.523, 46735.338, 37163.91, 1.523, 46739.028, 37167.7, 1.523, 46735.238, 37164.083, 1.523, 46735.156, 37167.293, 1.141, 46753.234, 37163.91, 1.523, 46739.028, 37163.284, 1.141, 46753.143,
	37167.7, 1.523, 46735.238, 37163.91, 1.523, 46739.028, 37167.293, 1.141, 46753.234, 37163.199, 1.141, 46755.037, 37167.295, 1.141, 46753.134, 37163.288, 1.141, 46753.043, 37166.893, -0.406, 46770.929, 37163.199, 1.141, 46755.037, 37162.503, -0.295, 46770.83, 37167.295, 1.141, 46753.134, 37163.199, 1.141, 46755.037, 37166.893, -0.406, 46770.929,
}
-- boxes in the building's own frame (u0, u1, v0, v1, height): what is cleared, where the ground is cut under the floor, where the client builds nothing
local CLEAR = {
	{ -53.2, 50.8, -178.6, -34.5, 64 },
	{ -52.2, 49.8, -34.5, -13.6, 22 },
	{ 112, 200.5, -291, -173.5, 40 },
}
local CUT = {
}
local KEEP = {
	{ -57, 53, -178.6, -11 },
	{ 110, 201, -292, -172 },
}
-- lamps: x, y from the floor, z, range, brightness, 1 = off by day
local LAMPS = {
	{ 37218.38, 12.3, 46750.05, 36, 1.6, 0 },
	{ 37203.16, 10.2, 46759.76, 24, 0.8, 0 },
	{ 37233.63, 10.2, 46739.45, 24, 0.8, 0 },
	{ 37179.68, 12.4, 46780.67, 24, 1.2, 1 },
	{ 37196.67, 12.4, 46781.05, 24, 1.2, 1 },
	{ 37217.67, 12.4, 46781.53, 24, 1.2, 1 },
	{ 37238.66, 12.4, 46782, 24, 1.2, 1 },
	{ 37255.66, 12.4, 46782.39, 24, 1.2, 1 },
}
local M = {}
local FR = CFrame.new(37218.3, FLOOR, 46806.6) * CFrame.Angles(0, math.rad(-1.295), 0)
local TURN = CFrame.Angles(0, math.rad(-1.295), 0)
local function marks() return workspace.Yangon1to1.Landmarks end
local function box(q, y0, y1) return FR * CFrame.new((q[1] + q[2]) / 2, (y0 + y1) / 2, (q[3] + q[4]) / 2), V(q[2] - q[1], y1 - y0, q[4] - q[3]) end
-- loose things standing in the footprint: small ones go to storage, big ones are only named
local function inside()
	local op, small, big, seen = OverlapParams.new(), {}, {}, {}
	local skip = { workspace.Terrain, workspace.Yangon1to1.Roads }
	for _, n in { NAME, unpack(OLD) } do table.insert(skip, marks():FindFirstChild(n)) end
	op.FilterType, op.MaxParts, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, 9000, skip
	for _, q in CLEAR do
		local cf, s = box(q, 1, q[5])
		for _, p in workspace:GetPartBoundsInBox(cf, s, op) do
			if not seen[p] and (p.Transparency < 1 or p.CanCollide) and p.Archivable then
				seen[p] = true
				table.insert(if math.max(p.Size.X, p.Size.Z) > 120 then big else small, p)
			end
		end
	end
	return small, big
end
local function names(l)
	local o = {}
	for i, p in l do if i <= 40 then table.insert(o, p:GetFullName() .. " " .. tostring(p.Position)) end end
	return #l .. (if #l > 0 then "\n" .. table.concat(o, "\n") else "")
end
function M.look()
	local small, big = inside()
	local rp, lo, hi = RaycastParams.new(), 1e9, -1e9
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for _, q in CLEAR do
		for u = q[1], q[2], 12 do
			for v = q[3], q[4], 12 do
				local h = workspace:Raycast((FR * CFrame.new(u, 60, v)).Position, V(0, -120, 0), rp)
				if h then lo, hi = math.min(lo, h.Position.Y), math.max(hi, h.Position.Y) end
			end
		end
	end
	return string.format("floor %.2f, ground under it %.2f to %.2f\nto storage: %s\ntoo big to move, look at them: %s", FLOOR, lo, hi, names(small), names(big))
end
local function solid(m, n, s, cf, wedge)
	local p = Instance.new(if wedge then "WedgePart" else "Part")
	p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch, p.Size, p.CFrame, p.Parent = n, true, 1, false, false, s, cf, m
	return p
end
-- a triangle as two wedges, its top face exactly on the drawn one
local function slope(m, a, b, c)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then c, a = a, c elseif ac:Dot(ac) > bc:Dot(bc) and ac:Dot(ac) > ab:Dot(ab) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local n = ac:Cross(ab)
	if n.Magnitude < 0.02 then return end
	local right, back = n.Unit, bc.Unit
	local up = back:Cross(right).Unit
	local h, t = math.abs(ab:Dot(up)), 1
	local dn = if right.Y > 0 then -right * t / 2 else right * t / 2
	for _, w in { { ab, (a + b) / 2, 1 }, { ac, (a + c) / 2, -1 } } do
		local s = V(t, h, math.abs(w[1]:Dot(back)))
		if s.Z > 0.05 then solid(m, "Ground", s, CFrame.fromMatrix(w[2] + dn, right * w[3], up, back * w[3]), true) end
	end
end
local function dress(m, got, ids)
	local function url(k) return "rbxassetid://" .. string.format("%d", ids[k]) end
	for k, e in NEW do
		local d = got["SH30_" .. k]
		for _, x in d:GetChildren() do x:Destroy() end
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
		d.Size, d.CFrame, d.Transparency, d.DoubleSided = V(e[4], e[5], e[6]), CFrame.new(e[1], e[2] + FLOOR, e[3]), 0, k == "CUT"
		d.Material, d.Color, d.CastShadow = Enum.Material.Fabric, C(255, 255, 255), k ~= "LIT" -- (Fabric is matte: SmoothPlastic glares in the sun)
		if TEX[k] then
			d.TextureID = url(TEX[k])
		else -- only the see-through and the night picture need a SurfaceAppearance (it hides the baked shadow)
			local s = Instance.new("SurfaceAppearance")
			d.TextureID, s.ColorMap = "", url(string.lower(k))
			if k == "CUT" then s.AlphaMode = Enum.AlphaMode.Transparency else s.EmissiveMaskContent, s.EmissiveStrength, d.Transparency = Content.fromUri(url("litE")), 0, 1 end
			s.Parent = d
		end
		d.Parent = m
		if k == "LIT" then CS:AddTag(d, "FacadeNight") end
	end
	for _, b in BOX do solid(m, b[1], V(b[5], b[6], b[7]), CFrame.new(b[2], b[3] + FLOOR, b[4]) * TURN) end
	for _, b in LAMPS do
		local p, l = solid(m, "Lamp", V(0.4, 0.4, 0.4), CFrame.new(b[1], b[2] + FLOOR, b[3])), Instance.new("PointLight")
		p.CanCollide, p.CanQuery = false, false
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = b[4], b[5], C(255, 222, 176), false, p
		CS:AddTag(l, "LODLight") -- the game switches these: near players only
		if b[6] == 1 then CS:AddTag(l, "DayOff") end
	end
	for i = 1, #TRIS - 8, 9 do
		local p = {}
		for j = 0, 6, 3 do table.insert(p, V(TRIS[i + j], TRIS[i + j + 1] + FLOOR, TRIS[i + j + 2])) end
		slope(m, p[1], p[2], p[3])
	end
end
-- the ground of the game lower than our floor, a copy kept for undo()
local function dig(store)
	local lo, hi = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
	for _, q in CUT do
		for _, u in { q[1], q[2] } do for _, v in { q[3], q[4] } do local p = (FR * CFrame.new(u, 0, v)).Position lo, hi = lo:Min(p), hi:Max(p) end end
	end
	if #CUT == 0 then return end
	local a, b = V(lo.X // 4 - 2, (FLOOR - 16) // 4, lo.Z // 4 - 2), V(hi.X // 4 + 2, (FLOOR + 44) // 4, hi.Z // 4 + 2)
	local r = workspace.Terrain:CopyRegion(Region3int16.new(Vector3int16.new(a.X, a.Y, a.Z), Vector3int16.new(b.X, b.Y, b.Z)))
	r.Name = "Ground"
	r:SetAttribute("Corner", a)
	r.Parent = store
	for _, q in CUT do
		local cf, s = box(q, q[5], 40)
		workspace.Terrain:FillBlock(cf, s, Enum.Material.Air)
	end
end
function M.undo()
	local store = SS:FindFirstChild(STORE)
	if not store then return "nothing to undo" end
	local cur, ko = marks():FindFirstChild(NAME), RS.YgnKit.KeepOut
	if cur then cur:Destroy() end
	for _, k in ko:GetChildren() do if k.Name == string.lower(NAME) then k:Destroy() end end
	local r = store:FindFirstChild("Ground")
	if r then
		local c = r:GetAttribute("Corner")
		workspace.Terrain:PasteRegion(r, Vector3int16.new(c.X, c.Y, c.Z), true)
		r:Destroy()
	end
	for _, d in store:GetChildren() do
		local h = d:FindFirstChild("Home30")
		if h then d.Parent = h.Value h:Destroy() end
	end
	if #store:GetChildren() > 0 then return "back, but something stayed in ServerStorage." .. STORE .. ": look" end
	store:Destroy()
	return "the old place is back"
end
function M.go(id, ids)
	if SS:FindFirstChild(STORE) then return "STOP: it is in already, W.undo() first" end
	for _, k in { "art", "cut", "lit", "litE", "rof", "wal" } do if not (ids and tonumber(ids[k])) then return "STOP, nothing changed: no picture id " .. k end end
	local old = {}
	for _, n in OLD do
		local o = marks():FindFirstChild(n)
		if not o then return "STOP, nothing changed: Landmarks." .. n .. " is missing" end
		table.insert(old, o)
	end
	local a, got, miss = IS:LoadAsset(id), {}, {}
	for _, d in a:GetDescendants() do if d:IsA("MeshPart") then got[d.Name] = d end end
	for k in NEW do if not got["SH30_" .. k] then table.insert(miss, k) end end
	if #miss > 0 then a:Destroy() return "STOP, nothing changed: not in the model: " .. table.concat(miss, " ") end
	local m = Instance.new("Model")
	m.Name, m.ModelStreamingMode = NAME, old[1].ModelStreamingMode
	m:SetAttribute("Source", "tools/yangon/" .. NAME .. ".luau")
	dress(m, got, ids)
	a:Destroy()
	local small, big = inside()
	local store = Instance.new("Folder")
	store.Name, store.Parent = STORE, SS
	local function away(p)
		if not p.Parent or p:IsDescendantOf(store) then return end
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home30", p.Parent, p
		p.Parent = store
	end
	for _, o in old do away(o) end
	for _, p in small do away(p) end
	dig(store)
	m.Parent = marks()
	for _, q in KEEP do -- the client builds no kit houses, trees or poles in this box
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = string.lower(NAME), true, 1, false, false, false
		k.Size, k.CFrame, k.Parent = V(q[2] - q[1], 400, q[4] - q[3]), FR * CFrame.new((q[1] + q[2]) / 2, 200, (q[3] + q[4]) / 2), RS.YgnKit.KeepOut
	end
	return string.format("in: floor %.2f, %d things to storage; too big to move, look at them: %s", FLOOR, #small, names(big))
end
return M
