-- GYM ARC multi-level gym (15 Dec 2026): sunken lifting PIT + front MEZZANINE. Edit datamodel, after LevelsKit.glb is
-- inserted as workspace.LevelsKitImport. New things live in workspace.Gym.Levels15Dec. Undo: ServerStorage.Backup_Levels15Dec
-- holds the cut floors; every moved model/part keeps its old CFrame in the LV15From attribute.
local SS = game:GetService("ServerStorage")
local G = workspace.Gym
local imp = workspace:FindFirstChild("LevelsKitImport"); assert(imp, "insert the kit first")
local pl = imp:FindFirstChildWhichIsA("PackageLink"); if pl then pl:Destroy() end
for _, c in ipairs(imp:GetChildren()) do if c:IsA("Model") and (c.Name == "KitRef" or c.Name == "KitRefX") then local p = c:FindFirstChildWhichIsA("BasePart"); if p then p.Name = c.Name end; c.Name = c.Name .. "_Node" end end
local ref, refx = imp:FindFirstChild("KitRef", true), imp:FindFirstChild("KitRefX", true)
local dx = refx.Position - ref.Position
local origin = CFrame.new(ref.Position) * CFrame.Angles(0, math.atan2(-dx.Z, dx.X), 0) * CFrame.new(0, -0.15, -30)
local OFF = { Pit_ = 0, Mez_ = 30, PRail_ = 60, GRail_ = 70, Col_ = 80, Plat_ = 90 }
local kit = {}
for g in pairs(OFF) do kit[g] = {} end
for _, p in ipairs(imp:GetDescendants()) do
	if p:IsA("MeshPart") and not p.Name:find("^KitRef") then
		for g, ox in pairs(OFF) do
			if p.Name:sub(1, #g) == g then table.insert(kit[g], { part = p, rel = CFrame.new(-ox, 0, 0) * origin:ToObjectSpace(p.CFrame), name = p.Name:sub(#g + 1) }) end
		end
	end
end
local MS = game:GetService("MaterialService")
local function mv(n) return MS:FindFirstChild(n, true) and n or "" end
local LOOK = {   -- [name] = { material, colour, variant, collide }
	Step = { Enum.Material.Concrete, "#3A3B3E", "", false }, Tread = { Enum.Material.Rubber, "#1A1B1D", "", false },
	Nosing = { Enum.Material.SmoothPlastic, "#D9A12A", "", false }, Cheek = { Enum.Material.Concrete, "#2E2F32", "", true },
	Rail = { Enum.Material.Metal, "#1E2024", mv("GA_PowderCoat"), true }, Stringer = { Enum.Material.Metal, "#1E2024", mv("GA_PowderCoat"), false },
	Glass = { Enum.Material.Glass, "#9FB4C0", "", true }, Landing = { Enum.Material.SmoothPlastic, "#D9A12A", "", false },
	Kick = { Enum.Material.SmoothPlastic, "#D9A12A", "", true }, Shoe = { Enum.Material.Metal, "#1E2024", mv("GA_PowderCoat"), true },
	Steel = { Enum.Material.Metal, "#25282D", mv("GA_PowderCoat"), true }, Plate = { Enum.Material.Metal, "#25282D", mv("GA_PowderCoat"), false },
	Edge = { Enum.Material.Metal, "#1E2024", mv("GA_PowderCoat"), true }, Wood = { Enum.Material.WoodPlanks, "#7A5634", "", false },
	Rubber = { Enum.Material.Rubber, "#141516", "", false },
}
local root = G:FindFirstChild("Levels15Dec"); if root then root:Destroy() end
root = Instance.new("Folder"); root.Name = "Levels15Dec"; root.Parent = G
local function place(g, cf, parent, sx)
	local m = Instance.new("Model"); m.Name = g:sub(1, -2); m.Parent = parent
	for _, e in ipairs(kit[g]) do
		local c = e.part:Clone(); c.Name = e.name
		local rel = e.rel
		if sx then rel = CFrame.new(rel.X * sx, rel.Y, rel.Z) * rel.Rotation; c.Size = Vector3.new(c.Size.X * sx, c.Size.Y, c.Size.Z) end
		c.CFrame = cf * rel; c.Anchored = true; c.CanTouch = false
		local lk = LOOK[e.name]
		if lk then c.Material = lk[1]; c.Color = Color3.fromHex(lk[2]); c.MaterialVariant = lk[3]; c.CanCollide = lk[4] else c.CanCollide = false end
		if e.name == "Glass" then c.Transparency = 0.7; c.Reflectance = 0.1 end
		if c.CanCollide then c.CollisionFidelity = Enum.CollisionFidelity.Box end
		c.Parent = m
	end
	return m
end
local function part(name, cf, size, mat, col, parent, props)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanTouch = false; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size; p.CFrame = cf; p.Material = mat; p.Color = Color3.fromHex(col)
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent; return p
end
local function ramp(name, a, b, width, parent)   -- invisible walk ramp whose TOP runs from a to b (stair nosing line)
	local d = b - a; local L = d.Magnitude
	local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -0.5, 0)
	local r = part(name, cf, Vector3.new(width, 1, L), Enum.Material.SmoothPlastic, "#000000", parent, { Transparency = 1, CastShadow = false })
	return r
end

local backup = SS:FindFirstChild("Backup_Levels15Dec") or Instance.new("Folder"); backup.Name = "Backup_Levels15Dec"; backup.Parent = SS
local function moveTo(inst, cf)    -- move a model/part, keep the old pivot for undo
	if inst:GetAttribute("LV15From") == nil then inst:SetAttribute("LV15From", tostring(inst:GetPivot())) end
	inst:PivotTo(cf)
end
-- cut an axis-aligned XZ rectangle out of a flat part: keeps the up-to-4 strips around it, original goes to the backup
local function cut(p, x0, x1, z0, z1)
	local c, s = p.Position, p.Size
	local px0, px1, pz0, pz1 = c.X - s.X / 2, c.X + s.X / 2, c.Z - s.Z / 2, c.Z + s.Z / 2
	if x1 <= px0 or x0 >= px1 or z1 <= pz0 or z0 >= pz1 then return 0 end
	local x0c, x1c, z0c, z1c = math.max(x0, px0), math.min(x1, px1), math.max(z0, pz0), math.min(z1, pz1)
	local rects = { { px0, x0c, pz0, pz1 }, { x1c, px1, pz0, pz1 }, { x0c, x1c, pz0, z0c }, { x0c, x1c, z1c, pz1 } }
	local n = 0
	for i, r in ipairs(rects) do
		if r[2] - r[1] > 0.05 and r[4] - r[3] > 0.05 then
			local q = p:Clone(); q.Name = p.Name; q:SetAttribute("LV15Cut", i)
			q.Size = Vector3.new(r[2] - r[1], s.Y, r[4] - r[3]); q.Position = Vector3.new((r[1] + r[2]) / 2, c.Y, (r[3] + r[4]) / 2)
			for _, t in ipairs(q:GetChildren()) do if t:IsA("Texture") then t.OffsetStudsU += (r[1] - px0); t.OffsetStudsV += (r[3] - pz0) end end
			q.Parent = p.Parent; n += 1
		end
	end
	p.Parent = backup
	return n
end

-- ===================================================================== PIT  x 8..66, z -88.5..-60, floor top -8.9
local PX0, PX1, PZ0, PZ1, FT, DEPTH = 8, 66, -88.5, -60, 0.1, 9
local PFT = FT - DEPTH
local pit = Instance.new("Folder"); pit.Name = "Pit"; pit.Parent = root
-- 1. floor-level things inside the footprint drop with the pit; things that span the edge are cut
local drops, cuts, skipped = 0, 0, {}
local seen = {}
for _, p in ipairs(workspace:GetPartBoundsInBox(CFrame.new((PX0 + PX1) / 2, -0.4, (PZ0 + PZ1) / 2), Vector3.new(PX1 - PX0 - 0.02, 1.4, PZ1 - PZ0 - 0.02))) do
	if not p:IsDescendantOf(root) and not seen[p] then
		seen[p] = true
		local c, s = p.Position, p.Size
		local inside = c.X - s.X / 2 >= PX0 - 0.01 and c.X + s.X / 2 <= PX1 + 0.01 and c.Z - s.Z / 2 >= PZ0 - 0.01 and c.Z + s.Z / 2 <= PZ1 + 0.01
		local inMachine = p:FindFirstAncestor("Machines") or p:FindFirstAncestor("ProMachines") or p:FindFirstAncestor("Props") or p:FindFirstAncestorWhichIsA("Model") and p:FindFirstAncestorWhichIsA("Model"):FindFirstAncestor("NPCs")
		if inMachine or p:FindFirstAncestor("StationPools") then -- moved with its machine below
		elseif inside then moveTo(p, p.CFrame - Vector3.new(0, DEPTH, 0)); drops += 1
		elseif s.Y < 2.5 and p.Rotation.Magnitude < 0.01 and p.ClassName == "Part" then cuts += cut(p, PX0, PX1, PZ0, PZ1)
		else table.insert(skipped, p:GetFullName()) end
	end
end
-- 2. pit shell: floor (same look as the hall floor), slab, retaining walls, amber rim light line
local hallFloor = backup:FindFirstChild("Floor") or G.StarterGym.Shell.Floor
local pf = hallFloor:Clone(); pf.Name = "PitFloor"; pf:ClearAllChildren()
for _, t in ipairs(hallFloor:GetChildren()) do if t:IsA("Texture") or t:IsA("SurfaceAppearance") then t:Clone().Parent = pf end end
pf.Size = Vector3.new(PX1 - PX0, hallFloor.Size.Y, PZ1 - PZ0); pf.CFrame = CFrame.new((PX0 + PX1) / 2, PFT - hallFloor.Size.Y / 2, (PZ0 + PZ1) / 2); pf.Parent = pit
part("PitSlab", CFrame.new((PX0 + PX1) / 2, PFT - 0.6 - hallFloor.Size.Y, (PZ0 + PZ1) / 2), Vector3.new(PX1 - PX0 + 2, 1, PZ1 - PZ0 + 2), Enum.Material.Concrete, "#232427", pit)
local WCOL = "#2C2D31"
local wh = DEPTH - 0.95
local wy = PFT + wh / 2
part("WallN", CFrame.new((PX0 + PX1) / 2, wy, PZ1 + 0.5), Vector3.new(PX1 - PX0 + 2, wh, 1), Enum.Material.Concrete, WCOL, pit)
part("WallS", CFrame.new((PX0 + PX1) / 2, wy, PZ0 - 0.5), Vector3.new(PX1 - PX0 + 2, wh, 1), Enum.Material.Concrete, WCOL, pit)
part("WallE", CFrame.new(PX1 + 0.5, wy, (PZ0 + PZ1) / 2), Vector3.new(1, wh, PZ1 - PZ0), Enum.Material.Concrete, WCOL, pit)
part("WallW", CFrame.new(PX0 - 0.5, wy, (PZ0 + PZ1) / 2), Vector3.new(1, wh, PZ1 - PZ0), Enum.Material.Concrete, WCOL, pit)
-- dark wainscot band + amber light line under the rim (late-night look, one accent colour)
for _, w in ipairs({ { "N", (PX0 + PX1) / 2, PZ1 - 0.02, PX1 - PX0, 0 }, { "S", (PX0 + PX1) / 2, PZ0 + 0.02, PX1 - PX0, 0 }, { "E", PX1 - 0.02, (PZ0 + PZ1) / 2, PZ1 - PZ0, 1 }, { "W", PX0 + 0.02, (PZ0 + PZ1) / 2, PZ1 - PZ0, 1 } }) do
	local sz = w[5] == 0 and Vector3.new(w[4], 1.6, 0.06) or Vector3.new(0.06, 1.6, w[4])
	part("Wainscot" .. w[1], CFrame.new(w[2], PFT + 0.8, w[3]), sz, Enum.Material.Rubber, "#151618", pit)
	local lsz = w[5] == 0 and Vector3.new(w[4] - 1, 0.12, 0.08) or Vector3.new(0.08, 0.12, w[4] - 1)
	local l = part("RimGlow" .. w[1], CFrame.new(w[2], FT - 0.7, w[3]), lsz, Enum.Material.Neon, "#B8742A", pit, { CastShadow = false, CanCollide = false })
	local s = Instance.new("SurfaceLight"); s.Face = Enum.NormalId.Bottom; s.Color = Color3.fromHex("#FFC98A"); s.Brightness = 0.9; s.Range = 10; s.Angle = 80; s.Parent = l
end
-- yellow safety edge on the rim (top of the walls, flush with the hall floor)
part("EdgeN", CFrame.new((PX0 + PX1) / 2, FT + 0.01, PZ1 + 0.2), Vector3.new(PX1 - PX0 + 0.8, 0.04, 0.4), Enum.Material.SmoothPlastic, "#D9A12A", pit, { CanCollide = false })
part("EdgeE", CFrame.new(PX1 + 0.2, FT + 0.01, (PZ0 + PZ1) / 2), Vector3.new(0.4, 0.04, PZ1 - PZ0), Enum.Material.SmoothPlastic, "#D9A12A", pit, { CanCollide = false })
part("EdgeS", CFrame.new((PX0 + 44) / 2, FT + 0.01, PZ0 - 0.2), Vector3.new(44 - PX0, 0.04, 0.4), Enum.Material.SmoothPlastic, "#D9A12A", pit, { CanCollide = false })
part("EdgeW", CFrame.new(PX0 - 0.2, FT + 0.01, (PZ0 + PZ1) / 2), Vector3.new(0.4, 0.04, PZ1 - PZ0), Enum.Material.SmoothPlastic, "#D9A12A", pit, { CanCollide = false })
-- 3. wide stair down from the central walkway (top edge x 8, 12 wide, z -74..-62) + invisible walk ramp
local SZ = -68
place("Pit_", CFrame.new(PX0, FT, SZ), pit)
ramp("StairRamp", Vector3.new(PX0 - 0.4, FT, SZ), Vector3.new(PX0 + 15, PFT, SZ), 12, pit)
-- 4. rails (4-stud segments, stretched to fit each run)
local function railRun(g, a, b, parent, yv)   -- a -> b along the floor at height yv
	local d = b - a; local L = d.Magnitude; local n = math.max(1, math.floor(L / 4 + 0.5)); local sx = L / (4 * n)
	local rot = CFrame.lookAt(Vector3.zero, Vector3.new(d.Z, 0, -d.X)) -- local +x along the run
	for i = 0, n - 1 do
		local mid = a + d * ((i + 0.5) / n)
		place(g, CFrame.new(mid.X, yv, mid.Z) * rot, parent, sx)
	end
end
local rails = Instance.new("Folder"); rails.Name = "Rails"; rails.Parent = pit
railRun("PRail_", Vector3.new(PX0, 0, PZ1 + 0.35), Vector3.new(PX1, 0, PZ1 + 0.35), rails, FT)
railRun("PRail_", Vector3.new(PX1 + 0.35, 0, PZ1), Vector3.new(PX1 + 0.35, 0, PZ0), rails, FT)
railRun("PRail_", Vector3.new(PX0, 0, PZ0 - 0.35), Vector3.new(44, 0, PZ0 - 0.35), rails, FT)
railRun("PRail_", Vector3.new(PX0 - 0.35, 0, PZ0), Vector3.new(PX0 - 0.35, 0, SZ - 6.6), rails, FT)
-- 5. heavy lifts into the pit: 4 squat racks (row z -67) + 4 deadlifts on oak platforms (row z -78)
local COLS = { 30, 39.5, 49, 58.5 }
local racks = {}
for _, m in ipairs(G.Machines:GetChildren()) do if m.Name == "SquatRack" then table.insert(racks, m) end end
for _, m in ipairs(workspace.ProGym.ProMachines:GetChildren()) do if m.Name == "ProSquatRack" then table.insert(racks, m) end end
table.sort(racks, function(a, b) return a:GetPivot().X < b:GetPivot().X end)
local dls = {}
for _, m in ipairs(G.Machines:GetChildren()) do if m.Name == "Deadlift" then table.insert(dls, m) end end
for _, m in ipairs(workspace.ProGym.ProMachines:GetChildren()) do if m.Name == "ProDeadlift" then table.insert(dls, m) end end
table.sort(dls, function(a, b) return a:GetPivot().Z < b:GetPivot().Z end)
-- each machine's baked floor pools travel with it (lighting session binds them by position)
local pools = G.BakedLighting:FindFirstChild("StationPools")
local function carry(m, newPivot)
	local old = m:GetPivot()
	local c, s = m:GetBoundingBox()
	if pools then
		for _, p in ipairs(pools:GetDescendants()) do
			if p:IsA("BasePart") and math.abs(p.Position.X - c.X) < s.X / 2 + 1.5 and math.abs(p.Position.Z - c.Z) < s.Z / 2 + 1.5 and p.Position.Y < 1.5 and p.Position.Y > -1 then
				moveTo(p, newPivot * old:ToObjectSpace(p.CFrame))
			end
		end
	end
	moveTo(m, newPivot)
end
for i, m in ipairs(racks) do
	local p = m:GetPivot(); carry(m, CFrame.new(COLS[i] or COLS[#COLS], p.Y - DEPTH, -67) * p.Rotation)
end
local plats = Instance.new("Folder"); plats.Name = "Platforms"; plats.Parent = pit
for i, m in ipairs(dls) do
	local x = COLS[i] or COLS[#COLS]
	place("Plat_", CFrame.new(x, PFT, -78), plats)
	local p = m:GetPivot(); carry(m, CFrame.new(x, p.Y - DEPTH + 0.29, -78) * p.Rotation)
end
-- plate trees + chalk bowls behind the deadlift row (BackHall side), bench into the corner by the stair
local props = {}
for _, f in ipairs({ G.StarterGym.Props, workspace.ProGym.Props }) do
	for _, m in ipairs(f:GetChildren()) do
		local p = m:GetPivot()
		if p.X > PX0 and p.X < PX1 and p.Z > PZ0 and p.Z < PZ1 and p.Y < 4 then table.insert(props, m) end
	end
end
local trees, bowls = 0, 0
for _, m in ipairs(props) do
	local p = m:GetPivot()
	if m.Name == "PlateTree" then trees += 1; moveTo(m, CFrame.new(20 + trees * 7, p.Y - DEPTH, -85.2) * p.Rotation)
	elseif m.Name == "ChalkBowl" then bowls += 1; moveTo(m, (bowls <= 3 and CFrame.new(23.5 + bowls * 7, p.Y - DEPTH, -85.2) or CFrame.new(12, p.Y - DEPTH, -80)) * p.Rotation)
	elseif m.Name == "Bench" then moveTo(m, CFrame.new(14, p.Y - DEPTH, -86.4) * p.Rotation)
	else moveTo(m, p - Vector3.new(0, DEPTH, 0)) end
end
-- pools that belonged to nothing we carried drop with the floor
if pools then for _, p in ipairs(pools:GetDescendants()) do
	if p:IsA("BasePart") and p.Position.X > PX0 and p.Position.X < PX1 and p.Position.Z > PZ0 and p.Position.Z < PZ1 and p.Position.Y > -1 and p.Position.Y < 1.5 then moveTo(p, p.CFrame - Vector3.new(0, DEPTH, 0)) end
end end
-- 6. PR stage on the back wall (under the leaderboard wall) + the PR bell moved onto it
local stage = part("PRStage", CFrame.new(55, PFT + 0.45, -85.3), Vector3.new(20, 0.9, 6.4), Enum.Material.WoodPlanks, "#3B2A1C", pit)
part("PRStageLip", CFrame.new(55, PFT + 0.86, -82.08), Vector3.new(20, 0.08, 0.08), Enum.Material.SmoothPlastic, "#D9A12A", pit, { CanCollide = false })
local bell = G:FindFirstChild("PRBell")
if bell then local p = bell:GetPivot(); moveTo(bell, p + Vector3.new(55 - p.X, -14, 0)) end

-- ===================================================================== MEZZANINE  x 66..150, z -20..17, deck top 10.1
local MX0, MX1, MZ0, MZ1, DT = 66, 149, -20, 17, FT + 10
local mez = Instance.new("Folder"); mez.Name = "Mezzanine"; mez.Parent = root
-- 1. cardio + its floor bits go upstairs (everything at floor level fully inside the deck footprint)
local lifted, liftedNames = 0, {}
local liftSeen = {}
for _, p in ipairs(workspace:GetPartBoundsInBox(CFrame.new((MX0 + MX1) / 2, 4, (MZ0 + MZ1) / 2), Vector3.new(MX1 - MX0, 8.6, MZ1 - MZ0))) do
	if not p:IsDescendantOf(root) then
		local t = p
		while t.Parent and t.Parent ~= workspace and t.Parent:IsA("Model") and t.Parent ~= workspace.ProGym and t.Parent ~= G.StarterGym do t = t.Parent end
		if not liftSeen[t] then
			liftSeen[t] = true
			local c, s; if t:IsA("Model") then c, s = t:GetBoundingBox() else c, s = t.CFrame, t.Size end
			local inside = c.X - s.X / 2 >= MX0 - 0.5 and c.X + s.X / 2 <= MX1 + 0.5 and c.Z - s.Z / 2 >= MZ0 - 0.5 and c.Z + s.Z / 2 <= MZ1 + 0.5 and c.Y + s.Y / 2 < 9
			local isChar = t:FindFirstChildWhichIsA("Humanoid") ~= nil
			if inside and not isChar then moveTo(t, t:GetPivot() + Vector3.new(0, DT - FT, 0)); lifted += 1; table.insert(liftedNames, t:GetFullName()) end
		end
	end
end
-- 2. deck: slab + the hall floor finish on top + dark steel fascia with a thin amber line
local dk = hallFloor:Clone(); dk.Name = "DeckFloor"; dk:ClearAllChildren()
for _, t in ipairs(hallFloor:GetChildren()) do if t:IsA("Texture") or t:IsA("SurfaceAppearance") then t:Clone().Parent = dk end end
dk.Size = Vector3.new(MX1 - MX0, hallFloor.Size.Y, MZ1 - MZ0); dk.CFrame = CFrame.new((MX0 + MX1) / 2, DT - hallFloor.Size.Y / 2, (MZ0 + MZ1) / 2); dk.Parent = mez
part("DeckSlab", CFrame.new((MX0 + MX1) / 2, DT - hallFloor.Size.Y - 0.5, (MZ0 + MZ1) / 2), Vector3.new(MX1 - MX0, 1, MZ1 - MZ0), Enum.Material.Concrete, "#232427", mez)
part("FasciaS", CFrame.new((MX0 + MX1) / 2, DT - 0.75, MZ0 - 0.1), Vector3.new(MX1 - MX0 + 0.2, 1.5, 0.2), Enum.Material.Metal, "#1B1D21", mez, { MaterialVariant = mv("GA_PowderCoat") })
part("FasciaW", CFrame.new(MX0 - 0.1, DT - 0.75, (MZ0 + MZ1) / 2), Vector3.new(0.2, 1.5, MZ1 - MZ0), Enum.Material.Metal, "#1B1D21", mez, { MaterialVariant = mv("GA_PowderCoat") })
part("FasciaLineS", CFrame.new((MX0 + MX1) / 2, DT - 1.2, MZ0 - 0.22), Vector3.new(MX1 - MX0, 0.08, 0.06), Enum.Material.Neon, "#B8742A", mez, { CanCollide = false, CastShadow = false })
part("FasciaLineW", CFrame.new(MX0 - 0.22, DT - 1.2, (MZ0 + MZ1) / 2), Vector3.new(0.06, 0.08, MZ1 - MZ0), Enum.Material.Neon, "#B8742A", mez, { CanCollide = false, CastShadow = false })
-- 3. columns + under-deck downlights
for _, x in ipairs({ 67.5, 84, 100.5, 117, 133.5, 147.5 }) do
	place("Col_", CFrame.new(x, FT - 0.9, MZ0 + 0.8), mez)
	if x < 140 then
		local h = part("Downlight", CFrame.new(x + 8, DT - 1.6, -2), Vector3.new(2, 0.1, 2), Enum.Material.Neon, "#FFE2B8", mez, { CanCollide = false, CastShadow = false })
		local s = Instance.new("SpotLight"); s.Face = Enum.NormalId.Bottom; s.Color = Color3.fromHex("#FFE2B8"); s.Brightness = 1.2; s.Range = 14; s.Angle = 90; s.Parent = h
	end
end
-- 4. stair from the front strip (foot x 50, top x 66, z 2..12) + walk ramp
local MZ = 7
place("Mez_", CFrame.new(MX0 - 16, FT, MZ), mez)
ramp("StairRamp", Vector3.new(MX0 - 16.4, FT, MZ), Vector3.new(MX0 + 0.3, DT, MZ), 10, mez)
-- 5. glass rails (south edge = view down into the hall, west edge minus the stair opening, front edge by the windows)
local mr = Instance.new("Folder"); mr.Name = "Rails"; mr.Parent = mez
railRun("GRail_", Vector3.new(MX0, 0, MZ0 + 0.3), Vector3.new(MX1, 0, MZ0 + 0.3), mr, DT)
railRun("GRail_", Vector3.new(MX0 + 0.3, 0, MZ0), Vector3.new(MX0 + 0.3, 0, MZ - 5.2), mr, DT)
railRun("GRail_", Vector3.new(MX0 + 0.3, 0, MZ + 5.2), Vector3.new(MX0 + 0.3, 0, MZ1), mr, DT)
railRun("GRail_", Vector3.new(MX0, 0, MZ1 - 0.3), Vector3.new(MX1, 0, MZ1 - 0.3), mr, DT)

local store = SS:FindFirstChild("GymAssets") or SS
local old = store:FindFirstChild("LevelsKit"); if old then old:Destroy() end
imp.Parent = store; imp.Name = "LevelsKit"
return string.format("pit drops %d cuts %d racks %d deadlifts %d props %d | mezz lifted %d\nLIFTED %s\nSKIPPED %s", drops, cuts, #racks, #dls, #props, lifted, table.concat(liftedNames, ", "), table.concat(skipped, ", "))
