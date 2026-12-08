-- North bay, part 2: the stand moves into the bay (rigid), yard props off the bay footprint, decor re-hung inside/outside the bay.
local G = workspace.Gym
local SG = G.StarterGym
local Y, M = SG.Xmas.Yard, SG.Xmas.Makeover
-- stand: F (35.5, 0.15, -57.5) yaw 90  ->  (-1, 0.32, -108.8) yaw 180 (front = +Z, faces spawn down the aisle)
local Fold = CFrame.new(35.5, 0.15, -57.5) * CFrame.Angles(0, math.rad(90), 0)
local Fnew = CFrame.new(-1, 0.32, -108.8) * CFrame.Angles(0, math.pi, 0)
local T = Fnew * Fold:Inverse()
for _, n in { "NorthStarStandV6", "NorthStarStand" } do local m = G[n]; m:PivotTo(T * m:GetPivot()) end

local function moveBy(m, dx, dz, rotY)
	local cf = m:GetPivot()
	local p = cf.Position
	local r = rotY and CFrame.Angles(0, rotY, 0) or CFrame.new()
	m:PivotTo(CFrame.new(p.X + dx, p.Y, p.Z + dz) * r * cf.Rotation)
end
local function moveTo(m, x, z, rotY) local p = m:GetPivot().Position; moveBy(m, x - p.X, z - p.Z, rotY) end
local function bottomTo(m, y) local cf, s = m:GetBoundingBox(); m:PivotTo(m:GetPivot() + Vector3.new(0, y - (cf.Y - s.Y / 2), 0)) end
local function near(folder, name, x, z) for _, c in folder:GetChildren() do if c.Name == name then local p = c:GetBoundingBox().Position; if math.abs(p.X - x) < 0.6 and math.abs(p.Z - z) < 0.6 then return c end end end end

-- yard props off the bay
local arch = Y.EntranceArch
arch:ScaleTo(arch:GetScale() * 0.6)
local acf, as = arch:GetBoundingBox(); moveBy(arch, 16.5 - acf.X, -116.9 - acf.Z); bottomTo(arch, 0.32)
moveTo(near(Y.Lamps, "StreetLamp", 17.5, -99.5), 26, -122)
moveTo(near(Y.Lamps, "StreetLamp", -2.5, -110.9), 7, -124)
moveTo(Y.Islands.Island3, 45, -118)
moveTo(Y.Decor.Signpost, 2, -123.5)
moveTo(near(Y.Decor, "CaneCrate", -19.3, -117.8), -12, -122)
moveTo(near(Y.Decor, "CaneCrate", -20.7, -114.9), -8, -122)
-- outside garland + wreaths from the old back wall onto the bay's outer walls
for _, x in { -15.3, -9.9, -4.5, 0.9, 6.3, 11.7, 17.1 } do moveBy(near(Y.GymWallDecor, "GarlandMesh", x, -90.7), 0, -29) end
moveBy(near(Y.GymWallDecor, "GarlandMesh", -20.7, -90.7), -2 + 0, -13.8, math.pi / 2)
local gE = near(Y.GymWallDecor, "GarlandMesh", 22.5, -90.7); moveTo(gE, 24.7, -104.5, -math.pi / 2)
local gW = Y.GymWallDecor:FindFirstChild("GarlandMesh") -- (placed above)
moveBy(near(Y.GymWallDecor, "WreathMesh", -18.0, -90.7), 8, -29)
moveBy(near(Y.GymWallDecor, "WreathMesh", 18.0, -90.7), -16, -29)
-- inside garland: 3 on each side wall, facing in
local zs = { -97, -103.6, -110.2 }
local i = 0
for _, x in { -19.1, -14.7, 10.2 } do i += 1; moveTo(near(M.Garland, "GarlandMesh", x, -88.2), -20.2, zs[i], math.pi / 2) end
i = 0
for _, x in { 14.7, 19.1, 23.5 } do i += 1; moveTo(near(M.Garland, "GarlandMesh", x, -88.2), 22.2, zs[i], -math.pi / 2) end
-- wreaths + wall washers to the bay's back wall (same facing, 29 studs back)
moveBy(near(M.Wreaths, "WreathMesh", -17.9, -88.7), 1.9, -29)
moveTo(near(M.Wreaths, "WreathMesh", 18.1, -88.7), -20.2, -114, math.pi / 2)
moveBy(near(SG.LightingPass.WallWashers, "WallWasher", -13, -88.3), -2, -29)
moveBy(near(SG.LightingPass.WallWashers, "WallWasher", 16, -88.3), -3, -29)
-- the long mirror goes on the hall's back wall west of the bay, behind the dumbbell rack (x -43.4..-23)
local mp = near(SG.WallDecor, "MirrorPanel", 2.4, -88.86)
local mcf, ms = mp:GetBoundingBox()
local ox0, nx0, k = mcf.X - ms.X / 2, -43.4, 20.4 / ms.X
for _, p in mp:GetChildren() do
	if p:IsA("BasePart") then
		local nx = nx0 + (p.Position.X - ox0) * k
		local wide = p.Size.X > 1
		p.Size = Vector3.new(wide and p.Size.X * k or p.Size.X, p.Size.Y, p.Size.Z)
		p.CFrame = CFrame.new(nx, p.Position.Y, p.Position.Z) * p.CFrame.Rotation
	end
end
return "decor ok"
