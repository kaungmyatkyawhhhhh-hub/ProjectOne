--!nocheck
--[[ PlazaPark35: Myanmar Plaza's car park B-1 (1 Jan 2027): hotel ramp, hall of two lanes (39 bays), hotel lobby, link to our old basement.
Goes in AFTER the stretch (swarm35/transition/build/stretch35.luau), comes out BEFORE it. What is seen and what is guessed: build/swarm35/plaza_in/STUDY.md and build/HANDOVER.md.
Made by build/swarm35/plaza_in/build/pack2.py: change the numbers there. First fill IDS. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())   -- reads only: what is missing, what lies in the way
	print(M.go())     -- builds; stops before any change if something unknown is in the way
	print(M.check())  -- must say FINE
	print(M.undo())   -- everything back, the ground too
Nothing old is deleted: it waits in ServerStorage.PlazaPark35Old. ]]
local M = {}
local IDS = {
	rooms = 78313645713934,  -- plaza_hall35.glb
	floor = 89669288071200, floor_r = 131975458904335, shell = 99958743504802, ramp = 119790431533917, kit = 113223975443340, kit_e = 131055936814897, words = 116388205991078, -- tex/pk_<name>.png
}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, OLD, STRETCH = "PlazaPark35", "PlazaPark35Old", "Stretch35"
-- meshes: middle of the first one, size, picture, modules it stands on
local MESH: any = {
	PK_RMP = { { 34699.975, 36.391, 27643.625 }, { 108.25, 15.909, 25.55 }, "RMP", { 0 } },
	PK_KIT = { { 34691.775, 38.535, 27768.075 }, { 89.45, 20.924, 272.05 }, "KIT", { 0 } },
	PK_WAL = { { 34692.5, 32.315, 27783.9 }, { 91, 14.243, 255 }, "SHL", { 0 } },
	PK_LNF = { { 34711.25, 28.435, 27692.3 }, { 53.5, 1.382, 30.2 }, "FLR", { 0 } },
	PK_SGN = { { 34657.285, 31.25, 27900.865 }, { 20.43, 3.74, 20.93 }, "SGN", { 0 } },
	PK_LOB = { { 34703.25, 29.969, 27922.95 }, { 29.5, 9.97, 24.9 }, "KIT", { 0 } },
	PK_FBW = { { 34665.75, 28.349, 27669.15 }, { 37.5, 0.672, 25.5 }, "FLR", { 0, 3, 4, 5, 6, 7, 8 } },
	PK_FPW = { { 34665.75, 28.349, 27669.15 }, { 37.5, 0.672, 25.5 }, "FLR", { 1, 2 } },
	PK_FHW = { { 34665.75, 28.349, 27669.15 }, { 37.5, 0.672, 25.5 }, "FLR", { 9 } },
	PK_SHW = { { 34665.75, 34.032, 27668.55 }, { 37.5, 11.305, 26.7 }, "SHL", { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 } },
	PK_K2W = { { 34665.9, 38.55, 27669.15 }, { 37.2, 1.571, 25.5 }, "KIT", { 2, 4, 6, 8 } },
	PK_K3W = { { 34665.9, 38.164, 27669.15 }, { 37.2, 2.345, 25.5 }, "KIT", { 3, 5, 7, 9 } },
	PK_STW = { { 34681.9, 28.415, 27669.15 }, { 0.5, 0.684, 20.8 }, "KIT", { 3, 4, 5, 6, 7, 8 } },
	PK_FBE = { { 34703.25, 27.945, 27669.15 }, { 37.5, 0.672, 25.5 }, "FLR", { 3, 4, 5, 6, 7, 8 } },
	PK_FPE = { { 34703.25, 27.945, 27669.15 }, { 37.5, 0.672, 25.5 }, "FLR", { 2 } },
	PK_FHE = { { 34703.25, 27.945, 27669.15 }, { 37.5, 0.672, 25.5 }, "FLR", { 9 } },
	PK_SHE = { { 34703.25, 33.439, 27668.55 }, { 37.5, 11.659, 26.7 }, "SHL", { 2, 3, 4, 5, 6, 7, 8, 9 } },
	PK_K2E = { { 34703.1, 37.985, 27669.15 }, { 37.2, 1.89, 25.5 }, "KIT", { 2, 4, 6, 8 } },
	PK_K3E = { { 34703.1, 37.885, 27669.15 }, { 37.2, 2.09, 25.5 }, "KIT", { 3, 5, 7, 9 } },
	PK_STE = { { 34687.1, 28.359, 27669.15 }, { 0.5, 0.684, 20.8 }, "KIT", { 3, 4, 5, 6, 7, 8 } },
}
-- solid, unseen: name, middle, size, up, right
local BOX: any = {
	{ "Floor", 34658, 28.2, 27643.7, 24, 1, 25.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Floor", 34665.25, 26.641, 27784.4, 38.5, 1, 256, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Floor", 34703.75, 25.835, 27821.65, 38.5, 1, 230.5, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Ceiling", 34665.25, 38.401, 27784.4, 38.5, 0.48, 256, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Ceiling", 34703.75, 37.595, 27821.65, 38.5, 0.48, 230.5, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34646.5, 32.976, 27771.7, 1, 11, 281.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34646.5, 41.973, 27643.7, 1, 4.3, 25.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34700, 36.027, 27631.5, 108, 15.3, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34712, 35.656, 27654.5, 84, 15.3, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34677.75, 33.861, 27655.7, 15.5, 11, 1.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Lintel", 34658.5, 41.123, 27655.2, 23, 5.5, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34685, 33.642, 27669.15, 1, 11, 25.5, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34703.75, 33.043, 27706.9, 38.5, 11, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34722.5, 31.762, 27809.4, 1, 11, 204, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34666.25, 31.288, 27911.9, 38.5, 11, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34690.875, 31.023, 27911.9, 12.75, 11, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34715.625, 30.757, 27911.9, 12.75, 11, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Lintel", 34703.25, 35.04, 27911.9, 12, 2.7, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Lintel", 34684.8, 38.325, 27694.65, 0.6, 1.1, 25.5, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34688, 30.922, 27924.4, 1, 11, 24, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34719.25, 30.586, 27924.4, 5.5, 11, 24, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Wall", 34703.25, 30.637, 27935.9, 29.5, 11, 1, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Chairs", 34696.5, 26.381, 27933.85, 11, 2.3, 2.9, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 33.136, 27681.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 32.868, 27707.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 32.621, 27707.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 32.599, 27732.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 32.352, 27732.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 32.331, 27758.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 32.084, 27758.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 32.063, 27783.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 31.815, 27783.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 31.794, 27809.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 31.547, 27809.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 31.526, 27834.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 31.278, 27834.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 31.257, 27860.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 31.01, 27860.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 30.989, 27885.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 30.742, 27885.9, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34673, 30.72, 27911.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Column", 34696, 30.473, 27911.4, 2.4, 10, 2.4, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Cabinet", 34650.6, 30.477, 27672.4, 1.4, 4, 1.8, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Slope", 34687.753, 27.428, 27691.995, 6.6, 1, 32, -0.00679, 0.99992, 0.01053, 0.99998, 0.00679, 0.00000 },
	{ "Slope", 34700.013, 27.677, 27691.995, 18.106, 1, 32, -0.02513, 0.99963, 0.01053, 0.99968, 0.02513, 0.00000 },
	{ "Slope", 34718.013, 28.14, 27691.995, 18.106, 1, 32, -0.02629, 0.99960, 0.01053, 0.99965, 0.02630, -0.00000 },
	{ "Slope", 34732.502, 28.404, 27691.995, 11.1, 1, 32, -0.00498, 0.99993, 0.01053, 0.99999, 0.00498, -0.00000 },
	{ "Wall", 34711.206, 32.675, 27679.052, 53.709, 9.85, 1, 0.00975, 0.99995, -0.00086, 0.99612, -0.00979, -0.08751 },
	{ "Wall", 34711.352, 32.441, 27702.289, 54.662, 9.85, 1, 0.00819, 0.99997, -0.00171, 0.97875, -0.00837, -0.20490 },
	{ "Ceiling", 34711.25, 37.779, 27692, 53.5, 0.58, 32, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Slope", 34752.758, 39.312, 27642.992, 2.6, 1.5, 22, -0.01019, 0.99989, 0.01053, 0.99995, 0.01019, 0.00011 },
	{ "Slope", 34750.289, 39.236, 27642.992, 2.603, 1.5, 22, -0.05201, 0.99859, 0.01053, 0.99865, 0.05201, 0.00055 },
	{ "Slope", 34747.82, 39.055, 27642.992, 2.611, 1.5, 22, -0.09356, 0.99556, 0.01053, 0.99561, 0.09356, 0.00099 },
	{ "Slope", 34745.351, 38.771, 27642.992, 2.623, 1.5, 22, -0.13463, 0.99084, 0.01053, 0.99090, 0.13462, 0.00143 },
	{ "Slope", 34712.116, 33.586, 27642.992, 64.882, 1.5, 22, -0.15491, 0.98787, 0.01053, 0.98793, 0.15491, 0.00165 },
	{ "Slope", 34678.851, 28.395, 27642.992, 2.623, 1.5, 22, -0.13463, 0.99084, 0.01053, 0.99090, 0.13462, 0.00143 },
	{ "Slope", 34676.32, 28.105, 27642.992, 2.611, 1.5, 22, -0.09356, 0.99556, 0.01053, 0.99561, 0.09356, 0.00099 },
	{ "Slope", 34673.789, 27.92, 27642.992, 2.603, 1.5, 22, -0.05201, 0.99859, 0.01053, 0.99865, 0.05201, 0.00055 },
	{ "Slope", 34671.258, 27.841, 27642.992, 2.6, 1.5, 22, -0.01019, 0.99989, 0.01053, 0.99995, 0.01019, 0.00011 },
	{ "Post", 34649.3, 44.842, 27681.8, 0.6, 8.1, 0.6, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
	{ "Post", 34660.8, 44.535, 27699.2, 0.6, 8.1, 0.6, 0.01075, 0.99989, 0.01053, 0.99994, -0.01075, -0.00011 },
}

local LOOK: any = { -- lit = how much of the painted light shows at night (to be judged in the game)
	FLR = { C = "floor", R = "floor_r", lit = 0.3 }, SHL = { C = "shell", lit = 0.38 },
	RMP = { C = "ramp" }, KIT = { C = "kit", mask = "kit_e", lit = 1.4 }, SGN = { C = "words", alpha = true },
}
local XW, XF, XE, ZN, ZS, Z0, BAY = 34647, 34670, 34754, 27632, 27654, 27656.4, 25.5
local X1, X2, ZE = XW + 37.5, XW + 75, Z0 + 255
local FL, SURF = -12.2, 0.2
local function py(x: number, z: number): number return 40.40851827 - 0.010750666 * (x - 34875) - 0.01052687 * (z - 27468.75) end
-- five real lamps without shadows: x, z, height over the floor, range, brightness
local LAMP = { { XW + 12, Z0 + 20, 9.2, 38, 0.8 }, { X1, Z0 + 90, 9.2, 44, 0.8 }, { X1, Z0 + 165, 9.2, 44, 0.8 }, { X1, Z0 + 238, 9.2, 44, 0.8 }, { X1 + 18, ZE + 12, 8.2, 24, 0.9 } }
local function rampH(x: number): number -- height of the ramp over the site plane
	local L, D, e = XE - XF, SURF - FL, 10
	local s = math.clamp(XE - x, 0, L)
	local m = D / (L - e)
	local d = if s < e then m * s * s / (2 * e) elseif s > L - e then D - m * (L - s) ^ 2 / (2 * e) else m * (s - e / 2)
	return SURF - d
end
local function lands(): any return (workspace :: any).Yangon1to1.Landmarks end
local function store(): Instance
	local s = SS:FindFirstChild(OLD)
	if not s then
		s = Instance.new("Folder")
		s.Name, s.Parent = OLD, SS
	end
	return s
end
local function park(i: Instance)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = i.Name, i.Parent, store()
	i.Parent = h
end
-- solid parts of the old hotel ramp: its steps, slabs, walls and roof (none reaches past the trench)
local function oldRamp(): { any }
	local out, mc = {}, lands().MyanmarCentre
	for _, k in { "Collide", "RampSlopes28" } do
		local r = mc:FindFirstChild(k)
		for _, p in (if r then r:GetDescendants() else {}) do
			if p:IsA("BasePart") then
				local d = V(p.Position.X - 34689.4, 0, p.Position.Z - 27671.2)
				local a, b = d.X * 0.959 + d.Z * 0.284, -d.X * 0.284 + d.Z * 0.959
				local top = p.Position.Y - py(p.Position.X, p.Position.Z)
				if a > -3 and a < 57 and math.abs(b) < 12.5 and top > -14 and top < 3.5 and math.max(p.Size.X, p.Size.Z) < 62 then table.insert(out, p) end
			end
		end
	end
	return out
end
-- the old basement's mouth: the lintel and the wall the stretch put under it. Both go, so that our link comes through, 8 high
local function mouth(): { any }
	local out, b = {}, lands().MyanmarCentre:FindFirstChild("Basement")
	for _, p in (if b then b:GetChildren() else {}) do
		if p:IsA("BasePart") and (p.Name == "WallLintel" or p.Name == "ExitSign" or p.Name == "Wall" and p:GetAttribute(STRETCH)) and (p.Position - V(34740, p.Position.Y, 27686.7)).Magnitude < 4 then table.insert(out, p) end
	end
	return out
end
-- the stretch's own floor, lid and ground meshes lie round the hole and stay; its walls and columns are still reported
local function ours(p: any): boolean
	local s = p:FindFirstAncestor(STRETCH)
	return s ~= nil and (p:IsA("MeshPart") or p.Name == "Floor" or p.Name == "Lid")
end
-- the lid on the hole, like S.lid(on) of stretch35.luau
local function lid(on: boolean)
	local s = lands():FindFirstChild(STRETCH)
	if not s then return end
	if s:FindFirstChild("LID") then s.LID.Transparency = if on then 0 else 1 end
	for _, d in (if s:FindFirstChild("Solid") then s.Solid:GetChildren() else {}) do
		if d.Name == "Lid" then d.CanCollide, d.CanQuery = on, on end
	end
end
local function inTheWay(): { any }
	local seen, out, op = {}, {}, OverlapParams.new()
	op.MaxParts = 300
	local function zone(x0, x1, z0, z1, lo, hi)
		local x, z = (x0 + x1) / 2, (z0 + z1) / 2
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, py(x, z) + (lo + hi) / 2, z), V(x1 - x0, hi - lo, z1 - z0), op) do
			if not seen[p] and not p:FindFirstAncestor(NAME) and not p:IsA("Terrain") and not ours(p) then
				seen[p] = true
				table.insert(out, p)
			end
		end
	end
	for x = XF, XE - 4, 4 do zone(x, x + 4, ZN, ZS, rampH(x + 2) + 0.4, SURF + 2.5) end
	zone(XW, XF, ZN, ZS, FL + 0.2, SURF + 2.5)
	for z = Z0, ZE - 20, 25.5 do
		zone(XW, X1, z, z + 25.5, FL + 0.2, FL + 11)
		if z > Z0 + 50 then zone(X1, X2, z, z + 25.5, FL + 0.2, FL + 11) end
	end
	zone(X1, X2, ZE, ZE + 25, FL + 0.2, FL + 11)
	zone(X1, 34737, 27680, 27700, FL + 1.8, -2.4)
	return out
end
local function sort(): ({ any }, { string }, { string })
	local open, unknown, seen, known = {}, {}, {}, {}
	for _, p in oldRamp() do known[p] = true end
	for _, p in mouth() do known[p] = true end
	for _, p in inTheWay() do
		if known[p] then continue end
		if p.CanCollide then
			if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.CFrame.UpVector.Y > 0.98 and p.Position.Y > py(p.Position.X, p.Position.Z) - 3.5 then table.insert(open, p) else table.insert(unknown, p:GetFullName()) end
		elseif p.Transparency < 1 then
			table.insert(seen, p:GetFullName())
		end
	end
	return open, unknown, seen
end
local function missing(): { string }
	local miss = {}
	for k, v in IDS do if v == 0 then table.insert(miss, "id " .. k) end end
	local s = lands():FindFirstChild(STRETCH)
	if not s or not s:FindFirstChild("LID") or not s:FindFirstChild("Solid") then table.insert(miss, "the stretch: run stretch35.luau first") end
	if #mouth() < 2 then table.insert(miss, "the closed mouth of the old basement (lintel and the wall under it)") end
	return miss
end
function M.look(): string
	local miss, n = missing(), {}
	local open, unknown, seen = sort()
	for _, p in open do table.insert(n, ("%s (%.0f x %.0f x %.0f)"):format(p:GetFullName(), p.Size.X, p.Size.Y, p.Size.Z)) end
	return ("missing: %s\nold ramp: %d solid parts go\nsolid boxes that get a hole: %s\nunknown solid things (go() stops): %s\nvisible boxes touching the place, look at them: %s"):format(
		#miss == 0 and "nothing" or table.concat(miss, ", "), #oldRamp(), table.concat(n, "; "), table.concat(unknown, "; "), table.concat(seen, "; "))
end
-- a box with a hole: up to four pieces that look like it
local function split(p: any, x0: number, x1: number, z0: number, z1: number, into: Instance)
	local lo, hi = V(1e9, 0, 1e9), V(-1e9, 0, -1e9)
	for _, q in { V(x0, 0, z0), V(x1, 0, z0), V(x0, 0, z1), V(x1, 0, z1) } do
		local l = p.CFrame:PointToObjectSpace(V(q.X, p.Position.Y, q.Z))
		lo, hi = V(math.min(lo.X, l.X), 0, math.min(lo.Z, l.Z)), V(math.max(hi.X, l.X), 0, math.max(hi.Z, l.Z))
	end
	local a, b = p.Size.X / 2, p.Size.Z / 2
	local u0, u1, w0, w1 = math.clamp(lo.X, -a, a), math.clamp(hi.X, -a, a), math.clamp(lo.Z, -b, b), math.clamp(hi.Z, -b, b)
	for _, r in { { -a, u0, -b, b }, { u1, a, -b, b }, { u0, u1, -b, w0 }, { u0, u1, w1, b } } do
		if r[2] - r[1] > 0.05 and r[4] - r[3] > 0.05 then
			local c = p:Clone()
			c.Size = V(r[2] - r[1], p.Size.Y, r[4] - r[3])
			c.CFrame = p.CFrame * CFrame.new((r[1] + r[2]) / 2, 0, (r[3] + r[4]) / 2)
			c:SetAttribute("Park35", true)
			c.Parent = into
		end
	end
	park(p)
end
local function dress(d: any, name: string)
	local e = MESH[name]
	local l = LOOK[e[3]]
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = name, true, false, false, false, false
	d.CollisionFidelity, d.RenderFidelity, d.DoubleSided = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise, false
	d.Size, d.CFrame, d.TextureID = V(unpack(e[2])), CFrame.new(unpack(e[1])), ""
	d.Material, d.Color = Enum.Material.SmoothPlastic, C(255, 255, 255)
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local s: any = Instance.new("SurfaceAppearance")
	s.ColorMap = "rbxassetid://" .. IDS[l.C]
	if l.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
	if l.R then s.RoughnessMap = "rbxassetid://" .. IDS[l.R] end
	if l.lit then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. IDS[l.mask or l.C]), l.lit end
	s.Parent = d
end
local function solid(name: string, size: Vector3, cf: CFrame, into: Instance): Part
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency, p.Material = name, true, false, false, 1, Enum.Material.Concrete
	p.Size, p.CFrame, p.Parent = size, cf, into
	return p
end
local function dig(x0, x1, z0, z1, lo, hi)
	local x, z = (x0 + x1) / 2, (z0 + z1) / 2
	workspace.Terrain:FillBlock(CFrame.new(x, py(x, z) + (lo + hi) / 2, z), V(x1 - x0, hi - lo, z1 - z0), Enum.Material.Air)
end
function M.go(): string
	if SS:FindFirstChild(OLD) or lands():FindFirstChild(NAME) then return "already in: M.undo() first" end
	local miss = missing()
	if #miss > 0 then return "nothing changed, missing: " .. table.concat(miss, ", ") end
	local open, unknown = sort()
	if #unknown > 0 then return "nothing changed, unknown solid things in the way: " .. table.concat(unknown, "; ") end
	local a, new = IS:LoadAsset(IDS.rooms), {}
	for _, d in a:GetDescendants() do if d:IsA("MeshPart") then new[d.Name:match("^PK_%w+") or ""] = d end end
	for k in MESH do if not new[k] then a:Destroy() return "nothing changed, no mesh " .. k end end
	-- 1. the ground: keep a copy, then dig
	local T = workspace.Terrain
	local r0, r1 = V(XW - 12, 16, ZN - 12), V(XE + 4, 48, ZE + 40)
	local cell = function(v: Vector3) return Vector3int16.new(math.floor(v.X / 4), math.floor(v.Y / 4), math.floor(v.Z / 4)) end
	local keep = T:CopyRegion(Region3int16.new(cell(r0), cell(r1)))
	keep.Name, keep.Parent = "Ground", store()
	keep:SetAttribute("At", V(cell(r0).X, cell(r0).Y, cell(r0).Z))
	for x = XF, XE - 6, 6 do dig(x, x + 6, ZN - 5, ZS + 5, rampH(x) - 4, -0.9) end
	dig(XW - 5, XF, ZN - 5, Z0, FL - 4, -0.9)
	for z = Z0 - 2, ZE, 32 do dig(XW - 5, X1 + 5, z, z + 34, FL - 4, -1.4) end
	for z = Z0 + 48, ZE, 32 do dig(X1, X2 + 5, z, z + 34, FL - 4, -1.4) end
	dig(X1, X2 + 5, ZE, ZE + 30, FL - 4, -1.4)
	dig(X1, 34738, 27671, 27712, FL - 4, -1.9)
	-- 2. what is left of the old ramp out, mouth open, holes in the solid boxes; the old basement's ceiling only loses the corner the ramp comes through
	for _, p in oldRamp() do park(p) end
	for _, p in mouth() do park(p) end
	local top = Instance.new("Model")
	top.Name = NAME
	local patched = false
	for _, p in open do
		if p.Name == "Ceiling" and p:FindFirstAncestor("Basement") then
			split(p, 34737, 34743, ZN - 0.5, ZS + 0.5, p.Parent)
			if not patched then
				patched = true
				local q = solid("Patch", V(5.6, 0.4, ZS - ZN + 1), CFrame.new(34740.4, py(34740, 27643) - 2.6, 27643), top)
				q.Transparency, q.Color, q.Material = 0, p.Color, p.Material
			end
		else
			split(p, XW - 1, XE, ZN - 1, ZS + 1, p.Parent)
		end
	end
	-- 3. the new pieces; repeated ones are the same mesh, one module of 25.5 further
	local near = Instance.new("Model")
	near.Name = "Hall"
	near:SetAttribute("Center", V(X1, 30, Z0 + 130))
	near:SetAttribute("Range", 250)
	near:SetAttribute("NoScale", true)
	near.Parent = top
	for k, e in MESH do
		dress(new[k], k)
		for _, i in e[4] do
			local d = new[k]:Clone()
			d.CFrame += V(0, -0.01052687 * BAY * i, BAY * i)
			d.Parent = if k == "PK_RMP" then top else near
		end
	end
	for _, q in LAMP do
		local p = solid("Lamp", V(0.2, 0.2, 0.2), CFrame.new(q[1], py(q[1], q[2]) + FL + q[3], q[2]), near)
		p.CanCollide, p.CanQuery = false, false
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = q[4], q[5], C(244, 245, 250), false, p
		CS:AddTag(l, "LODLight")
	end
	local walls = Instance.new("Model")
	walls.Name, walls.Parent = "Walls", top
	for _, q in BOX do
		solid(q[1], V(q[5], q[6], q[7]), CFrame.fromMatrix(V(q[2], q[3], q[4]), V(q[11], q[12], q[13]).Unit, V(q[8], q[9], q[10]).Unit), walls)
	end
	a:Destroy()
	top.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CS:AddTag(near, "LOD")
	top.Parent = lands()
	lid(false)
	return ("%s in, %d boxes opened. Now M.check()"):format(NAME, #open)
end
function M.check(): string
	local top, bad, points = lands():FindFirstChild(NAME), {}, 0
	if not top then return "not built" end
	local rp, op = RaycastParams.new(), OverlapParams.new()
	rp.RespectCanCollide, op.RespectCanCollide = true, true
	local function drive(name: string, way: any)
		local last
		for i, q in way do
			points += 1
			local at = V(q[1], py(q[1], q[2]) + q[3], q[2])
			local h = workspace:Raycast(at + V(0, 3, 0), V(0, -6, 0), rp)
			if not h then table.insert(bad, ("%s: no floor at %.0f %.0f"):format(name, q[1], q[2])) continue end
			if math.abs(h.Position.Y - at.Y) > 0.4 then table.insert(bad, ("%s: floor %.2f off at %.0f %.0f (%s)"):format(name, h.Position.Y - at.Y, q[1], q[2], h.Instance:GetFullName())) end
			if last and math.abs(h.Position.Y - last) > 0.45 then table.insert(bad, ("%s: step at %.0f %.0f"):format(name, q[1], q[2])) end
			last = h.Position.Y
			local n = way[math.min(i + 1, #way)]
			local d = V(n[1] - q[1], 0, n[2] - q[2])
			d = if d.Magnitude > 0.01 then d.Unit else Vector3.zAxis
			local tall = q[4] or 7.6
			for _, p in workspace:GetPartBoundsInBox(CFrame.lookAt(h.Position + V(0, 1.5 + tall / 2, 0), h.Position + V(0, 1.5 + tall / 2, 0) + d), V(7, tall, 2), op) do
				table.insert(bad, ("%s: %s in the way at %.0f %.0f"):format(name, p:GetFullName(), q[1], q[2])) break
			end
		end
	end
	local function line(w: any, x0, z0, x1, z1, h, tall)
		local n = math.ceil(V(x1 - x0, 0, z1 - z0).Magnitude)
		for i = 0, n do local x, z = x0 + (x1 - x0) * i / n, z0 + (z1 - z0) * i / n table.insert(w, { x, z, if typeof(h) == "function" then h(x) else h, tall }) end
	end
	local w = {}
	line(w, 34690, 27662, 34666, 27678, SURF, 5)
	line(w, 34666, 27678, 34650, 27695, SURF, 5)
	drive("court, under our bar", w)
	w = {}
	line(w, 34768, 27680, 34772, 27655, SURF)
	line(w, 34772, 27655, 34763, 27643, SURF)
	line(w, 34763, 27643, XF + 4, 27643, rampH)
	for t = 0, 1, 0.05 do
		local u = t * math.pi / 2
		table.insert(w, { XF + 4 - 14 * math.sin(u), 27643 + 14 * (1 - math.cos(u)), FL })
	end
	line(w, XF - 10, 27658, XF - 10, ZE - 14, FL)
	drive("ramp and west lane", w)
	w = {}
	line(w, XF - 10, ZE - 13, X2 - 12, ZE - 13, FL)
	drive("crossing south", w)
	w = {}
	line(w, X2 - 11, ZE - 10, X2 - 11, Z0 + 64, FL)
	drive("east lane", w)
	w = {}
	line(w, X2 - 11, Z0 + 64, XF - 10, Z0 + 64, FL)
	drive("crossing north", w)
	w = {}
	line(w, XF - 10, 27694.6, X1, 27694.6, FL)
	line(w, X1, 27694.6, 34737, 27687, function(x) local t = math.clamp((x - X1 - 2) / 47, 0, 1) return FL + 1.6 * (t * t * (3 - 2 * t) * 0.35 + t * 0.65) end, 5.5)
	line(w, 34737, 27687, 34752, 27687, -10.6, 5.5)
	drive("link", w)
	local _, _, seen = sort()
	return (#bad == 0 and "FINE" or "WRONG:\n" .. table.concat(bad, "\n", 1, math.min(#bad, 25))) .. (" (%d points; visible things touching the place: %s)"):format(points, #seen == 0 and "none" or table.concat(seen, "; "))
end
function M.undo(): string
	local top, s = lands():FindFirstChild(NAME), SS:FindFirstChild(OLD)
	if top then top:Destroy() end
	if not s then return "nothing to undo" end
	lid(true)
	for _, d in lands():GetDescendants() do if d:GetAttribute("Park35") then d:Destroy() end end
	local n = 0
	for _, h: any in s:GetChildren() do
		if h:IsA("ObjectValue") then
			for _, x in h:GetChildren() do x.Parent = h.Value n += 1 end
		elseif h:IsA("TerrainRegion") then
			local c = h:GetAttribute("At")
			workspace.Terrain:PasteRegion(h, Vector3int16.new(c.X, c.Y, c.Z), true)
		end
	end
	s:Destroy()
	return n .. " old pieces back, the ground too"
end
return M
