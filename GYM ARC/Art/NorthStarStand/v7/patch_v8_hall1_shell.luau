-- v8 hall extension: back wall z -90 -> -124 full width, one roof rectangle at 16 (north-star, 8 Dec)
-- Parks (never destroys) the old back wall, bay walls and yard pieces inside the new footprint.
local SS = game:GetService("ServerStorage")
local SG = workspace.Gym.StarterGym
local Shell, NB, Y = SG.Shell, SG.NorthBay, SG.Xmas.Yard
local parkRoot = SS:FindFirstChild("Removed_NorthBay_v7") or Instance.new("Folder", SS)
parkRoot.Name = "Removed_NorthBay_v7"
local park = parkRoot:FindFirstChild("v8_backhall") or Instance.new("Folder", parkRoot)
park.Name = "v8_backhall"
if SG:FindFirstChild("BackHall") then return "already built" end
local BH = Instance.new("Folder"); BH.Name = "BackHall"; BH.Parent = SG

local function pos(c) if c:IsA("Model") then return c:GetPivot().Position elseif c:IsA("BasePart") then return c.Position end end
local function box(tpl, name, x0, x1, y0, y1, z0, z1, parent, keepAttrs)
	local p = tpl:Clone(); p.Name = name
	for _, c in p:GetChildren() do c:Destroy() end
	if not keepAttrs then for k in p:GetAttributes() do p:SetAttribute(k, nil) end end
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Parent = parent; return p
end
local n = 0
local function parkIt(c) c.Parent = park; n += 1 end

-- templates (cloned before parking)
local brick = Shell.WestWall
local ceilT = Shell.Ceiling
local frameT = Shell:FindFirstChild("WindowFrame")
local skirtT, corniceT = nil, nil
for _, c in Shell:GetChildren() do
	if c.Name == "Skirting" and not skirtT then skirtT = c end
	if c.Name == "Cornice" and not corniceT then corniceT = c end
end
local beamT, flangeT
for _, c in Shell:GetChildren() do
	if c.Name == "Beam" and not beamT then beamT = c end
	if c.Name == "BeamFlange" and not flangeT then flangeT = c end
end
local ductT, strapT
for _, c in Shell:GetChildren() do
	if c.Name == "Duct" and not ductT then ductT = c end
	if c.Name == "DuctStrap" and not strapT then strapT = c end
end
local seamT = workspace.Town.GymRoofs:FindFirstChild("RoofSeam")
local parapetT
for _, c in workspace.Town.GymFront:GetChildren() do if c.Name == "Parapet" and math.abs(c.Position.Z + 90.1) < 0.2 and c.Position.Y < 18 then parapetT = c end end
skirtT = skirtT:Clone(); corniceT = corniceT:Clone(); frameT = frameT:Clone(); parapetT = parapetT:Clone() -- templates survive parking
local floorT = NB.BayFloor
local threshT = NB.BayThreshold

-- 1. park the old back wall line + bay shell
for _, c in Shell:GetChildren() do
	local p = pos(c)
	if ({ BackWall = 1, Window = 1, WindowFrame = 1, Mullion = 1, Skirting = 1, Cornice = 1 })[c.Name] and math.abs(p.Z + 89.2) < 0.8 then parkIt(c) end
end
for _, c in SG.Xmas.Opening:GetChildren() do if c.Name:match("^StarterWin") then parkIt(c) end end
for _, c in workspace.Town.GymFront:GetChildren() do
	if c.Name == "Parapet" and math.abs(c.Position.Z + 90.1) < 0.2 and c.Position.Y < 18 then parkIt(c) end
end
for _, c in SG.WallDecor:GetChildren() do
	if c.Name == "MirrorPanel" and math.abs(pos(c).Z + 88.9) < 0.3 then parkIt(c) end
end

-- 2. yard pieces inside the new footprint (x -46..46, z -89..-126)
local function inFoot(c, pad)
	local cf, s
	if c:IsA("Model") then cf, s = c:GetBoundingBox() elseif c:IsA("BasePart") then cf, s = c.CFrame, c.Size else return false end
	pad = pad or 0
	return cf.X + s.X / 2 > -46 - pad and cf.X - s.X / 2 < 46 + pad and cf.Z - s.Z / 2 < -89 and cf.Z + s.Z / 2 > -126 - pad
end
for _, c in Y.Fence:GetChildren() do local p = pos(c) if p.X < -40 and p.Z > -126 and p.Z < -90 then parkIt(c) end end
for _, c in Y.Pines:GetChildren() do if inFoot(c) then parkIt(c) end end
for _, c in Y.Decor:GetChildren() do
	if c.Name == "Snowbank" and inFoot(c) then parkIt(c) end
end
for _, c in Y.Islands:GetChildren() do if c.Name == "Island5" or c.Name == "Island6" then parkIt(c) end end
for _, c in Y.GymWallDecor:GetChildren() do if c:IsA("Model") or c:IsA("BasePart") then parkIt(c) end end

-- snow floor: strips inside the hall go, the big one starts at z -125 west of x 45
for _, c in Y:GetChildren() do
	if c.Name == "SnowFloor" and c:IsA("BasePart") then
		local x0, x1 = c.Position.X - c.Size.X / 2, c.Position.X + c.Size.X / 2
		local z0, z1 = c.Position.Z - c.Size.Z / 2, c.Position.Z + c.Size.Z / 2
		local y0, y1 = c.Position.Y - c.Size.Y / 2, c.Position.Y + c.Size.Y / 2
		if x1 <= 46 and z0 >= -126 then parkIt(c)
		elseif z1 > -125 and x0 < 45 then
			box(c, "SnowFloor", x0, 45, y0, y1, z0, -125, Y, true)
			box(c, "SnowFloor", 45, x1, y0, y1, z0, z1, Y, true)
			parkIt(c)
		end
	end
end
-- event-off town boundary: only east of the hall now
for _, b in workspace.Town:GetChildren() do
	if b.Name == "Boundary" and b:GetAttribute("XmasHide") and math.abs(b.Position.Z + 98) < 1 then
		local x1 = b.Position.X + b.Size.X / 2
		b.Size = Vector3.new(x1 - 45, b.Size.Y, b.Size.Z); b.Position = Vector3.new((x1 + 45) / 2, b.Position.Y, b.Position.Z)
	end
end

-- 3. floor, threshold, ceiling
local fl = box(floorT, "HallFloorN", -44, 44, -0.6, 0.32, -124, -90, BH, true)
fl:SetAttribute("AuditNote", "Back-hall floor laid over the old yard: covers the yard's stone path mesh (top 0.32; hall 0.15 via the HallThreshold ramp)")
local th = threshT:Clone(); th.Name = "HallThreshold"; th.Parent = BH
for _, p in th:GetDescendants() do if p:IsA("BasePart") then p.Size = Vector3.new(88, p.Size.Y, p.Size.Z); p.Position = Vector3.new(0, p.Position.Y, p.Position.Z) end end
local ce = box(ceilT, "HallCeilingN", -45, 45, 16, 17, -125, -90, BH, true)
ce:SetAttribute("Floating", true)

-- 4. walls. windows: sill 2.5, head 12
local SILL, HEAD, TOP = 2.5, 12, 16
local glassT = Instance.new("Part")
glassT.Anchored = true; glassT.Material = Enum.Material.SmoothPlastic; glassT.Color = Color3.fromRGB(214, 236, 255)
glassT.Transparency = 0.9; glassT.Reflectance = 0; glassT.CastShadow = false
glassT.TopSurface = Enum.SurfaceType.Smooth; glassT.BottomSurface = Enum.SurfaceType.Smooth
local walls = Instance.new("Folder"); walls.Name = "Walls"; walls.Parent = BH
local wins = Instance.new("Folder"); wins.Name = "Windows"; wins.Parent = BH
-- a wall along an axis with openings {a,b,kind}; axis "x" (back wall, depth z0..z1) or "z" (side wall, x0..x1)
local function wallRun(axis, from, to, d0, d1, openings, name)
	local function seg(a, b, y0, y1, nm)
		if b - a < 0.01 or y1 - y0 < 0.01 then return end
		if axis == "x" then return box(brick, nm or name, a, b, y0, y1, d0, d1, walls)
		else return box(brick, nm or name, d0, d1, y0, y1, a, b, walls) end
	end
	local cur = from
	table.sort(openings, function(p, q) return p[1] < q[1] end)
	for _, o in openings do
		seg(cur, o[1], 0, TOP)
		if o[3] == "door" then
			seg(o[1], o[2], o[4], TOP, name .. "Lintel")
		else
			seg(o[1], o[2], 0, SILL, name .. "Sill")
			seg(o[1], o[2], HEAD, TOP, name .. "Head")
			-- frame: jambs + sill board + head board (0.3), glass between, mullions every <=6
			local fw = 0.3
			local function fr(a, b, y0, y1, nm)
				if axis == "x" then return box(frameT, nm, a, b, y0, y1, d0 - 0.05, d1 + 0.05, wins)
				else return box(frameT, nm, d0 - 0.05, d1 + 0.05, y0, y1, a, b, wins) end
			end
			fr(o[1], o[1] + fw, SILL, HEAD, "WinJamb"); fr(o[2] - fw, o[2], SILL, HEAD, "WinJamb")
			fr(o[1] + fw, o[2] - fw, SILL, SILL + fw, "WinSillBoard"); fr(o[1] + fw, o[2] - fw, HEAD - fw, HEAD, "WinHeadBoard")
			local a0, a1 = o[1] + fw, o[2] - fw
			local panes = math.max(1, math.ceil((a1 - a0) / 6))
			local w = (a1 - a0) / panes
			local mid = (d0 + d1) / 2
			for i = 1, panes do
				local pa, pb = a0 + (i - 1) * w, a0 + i * w
				if i > 1 then fr(pa - 0.1, pa + 0.1, SILL + fw, HEAD - fw, "WinMullion"); pa += 0.1 end
				if i < panes then pb -= 0.1 end
				local g
				if axis == "x" then g = box(glassT, "WinGlass", pa, pb, SILL + fw, HEAD - fw, mid - 0.1, mid + 0.1, wins)
				else g = box(glassT, "WinGlass", mid - 0.1, mid + 0.1, SILL + fw, HEAD - fw, pa, pb, wins) end
			end
		end
		cur = o[2]
	end
	seg(cur, to, 0, TOP)
end
-- back wall z -125..-124: windows + yard door x 12..22 (9 high)
wallRun("x", -45, 45, -125, -124, {
	{ -42, -34, "win" }, { -32, -24, "win" }, { -20, -8, "win" }, { -5, 8, "win" },
	{ 12, 22, "door", 9.3 }, { 25, 33, "win" }, { 35, 43, "win" },
}, "BackWallN")
-- west wall x -45..-44 (z -124..-90): two big windows to the Strongman yard
wallRun("z", -124, -90, -45, -44, { { -122, -107, "win" }, { -104, -92, "win" } }, "WestWallN")
-- east wall x 44..45
wallRun("z", -124, -90, 44, 45, { { -121, -109, "win" }, { -105, -93, "win" } }, "EastWallN")
-- door fill when the event is off (AdventService hides XmasHide parts while the event is on)
local fill = box(brick, "YardDoorFill", 12, 22, 0, 9.3, -125, -124, walls); fill:SetAttribute("XmasHide", true)
-- door frame
box(frameT, "DoorJamb", 12, 12.4, 0.32, 9.3, -125.1, -123.9, wins); box(frameT, "DoorJamb", 21.6, 22, 0.32, 9.3, -125.1, -123.9, wins)
box(frameT, "DoorHeadBoard", 12, 22, 9.3, 9.7, -125.1, -123.9, wins).Parent = wins

-- skirting + cornice (inside faces)
local trim = Instance.new("Folder"); trim.Name = "Trim"; trim.Parent = BH
local function sk(x0, x1, z0, z1) local p = box(skirtT, "Skirting", x0, x1, 0.32, 0.67, z0, z1, trim) end
sk(-44, 12, -124, -123.88); sk(22, 44, -124, -123.88)
sk(-44, -43.88, -124, -90); sk(43.88, 44, -124, -90)
local function co(x0, x1, z0, z1) local p = box(corniceT, "Cornice", x0, x1, 15.7, 16, z0, z1, trim); p:SetAttribute("Floating", true) end
co(-44, 44, -124, -123.8); co(-44, -43.8, -123.8, -90); co(43.8, 44, -123.8, -90)

-- 5. beams every 8 (continuing -83), ducts, roof seams, parapets
local st = Instance.new("Folder"); st.Name = "Structure"; st.Parent = BH
for _, z in { -91, -99, -107, -115, -123 } do
	local m = Instance.new("Model"); m.Name = "HallBeam"
	local b = beamT:Clone(); b.Size = Vector3.new(88, beamT.Size.Y, beamT.Size.Z); b.Position = Vector3.new(0, beamT.Position.Y, z); b.Parent = m
	local f = flangeT:Clone(); f.Size = Vector3.new(88, flangeT.Size.Y, flangeT.Size.Z); f.Position = Vector3.new(0, flangeT.Position.Y, z); f.Parent = m
	m.Parent = st; m:SetAttribute("Floating", true)
end
for _, x in { 32, 5, -25 } do
	local d = box(ductT, "Duct", x - ductT.Size.X / 2, x + ductT.Size.X / 2, ductT.Position.Y - ductT.Size.Y / 2, ductT.Position.Y + ductT.Size.Y / 2, -123, -90, st, true)
	d:SetAttribute("Floating", true)
end
for x = -39, 39, 6 do
	local s = seamT:Clone(); s.Size = Vector3.new(seamT.Size.X, seamT.Size.Y, 35); s.Position = Vector3.new(x, seamT.Position.Y, -107.5); s.Parent = st
	s:SetAttribute("Floating", true)
end
local pY0, pY1 = parapetT.Position.Y - parapetT.Size.Y / 2, parapetT.Position.Y + parapetT.Size.Y / 2
for _, p in {
	box(parapetT, "Parapet", -45.9, 45.4, pY0, pY1, -125.3, -124.5, st),
	box(parapetT, "Parapet", -45.9, -45.1, pY0, pY1, -124.5, -90.5, st),
	box(parapetT, "Parapet", 44.6, 45.4, pY0, pY1, -124.5, -90.5, st),
} do p:SetAttribute("Floating", true) end

-- 6. lights: fills for the two side zones; pendants over the side zones
local fills = SG.FillLights
local fillT = fills:FindFirstChild("Fill")
for _, p in { Vector3.new(-30, 13, -100), Vector3.new(30, 13, -100), Vector3.new(-30, 13, -117), Vector3.new(30, 13, -117) } do
	local f = fillT:Clone(); f.Position = p; f.Parent = fills
end
local pend = {}
for _, c in NB:GetChildren() do if c.Name == "Pendant" then table.insert(pend, c) end end
local pp = { Vector3.new(-32, 0, -101), Vector3.new(-32, 0, -115), Vector3.new(32, 0, -101), Vector3.new(32, 0, -115) }
for i, c in pend do
	local cf = c:GetPivot()
	c:PivotTo(cf - cf.Position + Vector3.new(pp[i].X, cf.Position.Y, pp[i].Z)); c.Parent = BH
end
-- wall washers onto the new back wall
for _, w in SG.LightingPass.WallWashers:GetChildren() do
	local p = w:GetPivot().Position
	if math.abs(p.Z + 88.34) < 0.2 then w:PivotTo(w:GetPivot() + Vector3.new(0, 0, -35))
	elseif math.abs(p.Z + 117.34) < 0.2 then w:PivotTo(w:GetPivot() + Vector3.new((p.X < 0 and -38 or 38) - p.X, 0, -6)) end
end
for _, c in NB:GetChildren() do parkIt(c) end -- bay shell (pendants moved to BackHall above)
NB.Parent = park
return "parked " .. n .. "; BackHall built"
