-- North bay (option a), part 1: shell. Opening x -21..23 in the back wall (z -90), bay 44 x 28 (z -90..-118), walls 1 thick.
-- Removed pieces are parked in ServerStorage.Removed_NorthBay_v7 (not destroyed).
local SS = game:GetService("ServerStorage")
local SG = workspace.Gym.StarterGym
local Shell, Op = SG.Shell, SG.Xmas.Opening
local park = SS:FindFirstChild("Removed_NorthBay_v7") or Instance.new("Folder")
park.Name = "Removed_NorthBay_v7"; park.Parent = SS
local bay = SG:FindFirstChild("NorthBay") or Instance.new("Folder")
bay.Name = "NorthBay"; bay.Parent = SG

local function box(tpl, name, x0, x1, y0, y1, z0, z1, parent, keepAttrs)
	local p = tpl:Clone()
	p.Name = name
	for _, c in p:GetChildren() do c:Destroy() end
	if not keepAttrs then for k in p:GetAttributes() do p:SetAttribute(k, nil) end end
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Parent = parent
	return p
end
-- split a long X-axis part into the pieces outside the opening [a, b]
local function splitX(part, a, b, parent)
	local cx, sx = part.Position.X, part.Size.X
	local x0, x1 = cx - sx / 2, cx + sx / 2
	local y0, y1 = part.Position.Y - part.Size.Y / 2, part.Position.Y + part.Size.Y / 2
	local z0, z1 = part.Position.Z - part.Size.Z / 2, part.Position.Z + part.Size.Z / 2
	local w = box(part, part.Name, x0, a, y0, y1, z0, z1, parent or part.Parent, true)
	local e = box(part, part.Name, b, x1, y0, y1, z0, z1, parent or part.Parent, true)
	part.Parent = park
	return w, e
end

-- 1. old wall pieces in the opening
local A, B = -21, 23
splitX(Shell.BackWall, A, B)
for _, n in { "Skirting", "Cornice" } do
	for _, p in Shell:GetChildren() do
		if p.Name == n and p.Position.Z < -88 and p.Position.X - p.Size.X / 2 < A and p.Position.X + p.Size.X / 2 > B then splitX(p, A, B) end
	end
end
for _, p in workspace.Town.GymFront:GetChildren() do
	if p.Name == "Parapet" and math.abs(p.Position.Z + 90.1) < 0.2 and math.abs(p.Position.Y - 17.6) < 0.2 then splitX(p, -22, 24) end
end
for _, p in Op:GetChildren() do
	local n = p.Name
	local inSpan = p:IsA("BasePart") and p.Position.X > -21.3 and p.Position.X < 21.3 and math.abs(p.Position.Z + 89.5) < 1
	if inSpan and (n:find("^StarterWin") or n == "Header" or n:find("^DoorCasing")) and n ~= "StarterWinLWallA" and n ~= "StarterWinRWallB" then p.Parent = park end
end
local rb = Op.StarterWinRWallB
rb.Size = Vector3.new(44.5 - B, rb.Size.Y, rb.Size.Z); rb.CFrame = CFrame.new((B + 44.5) / 2, rb.Position.Y, rb.Position.Z)

-- 2. bay shell (copies of the hall's own parts: same brick, floor tile, concrete ceiling, steel beams)
local wallT = Shell:FindFirstChild("BackWall") -- a split piece (brick)
box(wallT, "BayWallW", -22, -21, 0, 16, -119, -90, bay)
box(wallT, "BayWallE", 23, 24, 0, 16, -119, -90, bay)
box(wallT, "BayWallN", -21, 11, 0, 16, -119, -118, bay)
box(wallT, "BayWallN", 22, 23, 0, 16, -119, -118, bay)
box(wallT, "BayDoorLintel", 11, 22, 10, 16, -119, -118, bay)
local fill = box(wallT, "BayYardDoorFill", 11, 22, 0.32, 10, -119, -118, bay)
fill:SetAttribute("XmasHide", true) -- the yard door is open only while the event (and the yard) is on
box(Shell.Floor, "BayFloor", A, B, -0.6, 0.32, -118, -90, bay)
local sk; for _, p in Shell:GetChildren() do if p.Name == "Skirting" then sk = p break end end
box(sk, "BayThreshold", A, B, 0.05, 0.32, -90, -89, bay)
box(Shell.Ceiling, "BayCeiling", -22, 24, 16, 17, -119, -90, bay)
local beam, flange
for _, p in Shell:GetChildren() do if p.Name == "Beam" then beam = p elseif p.Name == "BeamFlange" then flange = p end end
for _, z in { -91, -99, -107, -115 } do
	box(beam, "Beam", A, B, 15.1, 16.0, z - 0.25, z + 0.25, bay)
	box(flange, "BeamFlange", A, B, 15.05, 15.15, z - 0.4, z + 0.4, bay)
end
-- skirting + cornice round the bay's inside
local co; for _, p in Shell:GetChildren() do if p.Name == "Cornice" then co = p break end end
box(sk, "Skirting", -21, -20.88, 0.32, 0.5, -118, -90, bay)
box(sk, "Skirting", 22.88, 23, 0.32, 0.5, -118, -90, bay)
box(sk, "Skirting", -20.88, 11, 0.32, 0.5, -118, -117.88, bay)
box(co, "Cornice", -21, -20.8, 15.7, 16, -118, -90, bay)
box(co, "Cornice", 22.8, 23, 15.7, 16, -118, -90, bay)
box(co, "Cornice", -20.8, 22.8, 15.7, 16, -118, -117.8, bay)
-- roof edge (parapet) round the bay
local par; for _, p in workspace.Town.GymFront:GetChildren() do if p.Name == "Parapet" and math.abs(p.Position.Z + 90.1) < 0.2 then par = p break end end
box(par, "BayParapet", -22, -21.2, 17, 18.2, -119, -89.7, bay)
box(par, "BayParapet", 23.2, 24, 17, 18.2, -119, -89.7, bay)
box(par, "BayParapet", -21.2, 23.2, 17, 18.2, -119, -118.2, bay)

-- 3. the yard's snow floor stops at the bay (no snow inside, no coplanar floors)
local snow = SG.Xmas.Yard.SnowFloor
local sy0, sy1 = snow.Position.Y - snow.Size.Y / 2, snow.Position.Y + snow.Size.Y / 2
box(snow, "SnowFloor", -44, 112, sy0, sy1, -208, -119, snow.Parent, true)
box(snow, "SnowFloor", -44, -22, sy0, sy1, -119, -90, snow.Parent, true)
box(snow, "SnowFloor", 24, 112, sy0, sy1, -119, -90, snow.Parent, true)
snow.Parent = park
return "shell ok"
