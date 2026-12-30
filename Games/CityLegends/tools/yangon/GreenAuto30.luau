--!strict
--[[ GreenAuto30 (Edit; 31 Dec 2026, owner: famous car places must look like the real ones). Green Auto Car Sale Center, 115/B University Avenue Road:
	an open dark shed, level with the road, in place of the glass-white box on a plinth (Landmarks.Dealers.green, tools/yangon/Dealers.luau).
	W = loadstring(text)()   W.check()   W.go(newModelId, ids)   W.undo()
	newModelId = imports/sync/landmarks/ga30/new.glb uploaded as a model; ids = picture ids by file name (build/famous30/cars/green_auto/tex):
	{ atlas=, atlas_n=, atlas_r=, pave=, pave_n=, roof=, roof_n=, net=, lit=, lit_e= }
	The show cars are the SAME models that stand there now (clones of ReplicatedStorage.TrafficModels), only moved: no car is added, changed or copied. ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C = Vector3.new, Color3.fromRGB
local NEW: any = --[[NEW]] {BDY={{30996.979,65.684,28528.646},{59.795,18.071,75.354}},ROF={{30989.712,72.549,28529.846},{37.980,3.643,72.656}},CLR={{30989.790,72.559,28528.370},{37.333,3.623,60.303}},NET={{30999.186,67.258,28535.129},{55.251,13.385,58.975}},PAV={{31000.922,58.392,28503.061},{62.566,5.767,81.270}},LIT={{30989.879,71.860,28523.947},{21.916,1.319,52.883}}}
-- the frame: u right along the front (seen from the road), y up from the floor, v toward the road; the front line is v = 0
local FLOOR, SLOPE = 61.05, 0.0096
local RIGHT = V(-math.cos(math.rad(27)), 0, -math.sin(math.rad(27)))
local ROAD = V(math.sin(math.rad(27)), 0, -math.cos(math.rad(27)))
local BASE = CFrame.fromMatrix(V(31001.715, FLOOR, 28506.837), RIGHT, Vector3.yAxis, ROAD)
local SLANT = math.tan(math.rad(24)) -- the shed runs back at a slant
local LEFT, WIDE, DEEP = -7, 37.605, 50
-- which car (1 = farthest right today, seen from the road), its place (u, v), turn = degrees from how it stood (54 to the right of the road; + = more to the right)
local CARS: any = {
	{ n = 3, name = "Traffic_F_toyoka_lc200", u = 24.6, v = 0.3, turn = -48 }, -- right bay, nose out
	{ n = 2, name = "Traffic_E_toyoka_crown", u = 13.2, v = -0.8, turn = -61 }, -- middle bay, nose out
	{ n = 1, name = "Traffic_F_toyoka_lc300", u = 1, v = -27, turn = -30 }, -- inside, behind the saloon
	{ n = 4, name = "Traffic_B_toyoka_alfard", u = -24.4, v = -13.5, turn = -144 }, -- the van in the yard on the left, side on
} -- the left bay (u -6 to 6) is the entrance and stays free
local TREES: any = { { -25, -26, 1 }, { -14, -66, 0.6 } } -- u, v, size: the second stood in the house next door at full size
local STREET = V(30995, 0, 28478) -- a street tree of the kit stood on the paving, right in front of the sign
local MAT: any = { -- mesh -> material under the pictures, shadow, pictures
	BDY = { "Metal", true, { ColorMap = "atlas", NormalMap = "atlas_n", RoughnessMap = "atlas_r" } },
	ROF = { "CorrodedMetal", true, { ColorMap = "roof", NormalMap = "roof_n" } },
	NET = { "Fabric", false, { ColorMap = "net" } },
	PAV = { "Concrete", false, { ColorMap = "pave", NormalMap = "pave_n" } },
	LIT = { "SmoothPlastic", false, { ColorMap = "lit" } },
	CLR = { "SmoothPlastic", false },
}
local M = {}
local function ground(u: number): number return 60.93 - FLOOR + SLOPE * u end
local function shed(a: number, y: number, d: number): Vector3 return V(LEFT + a - d * SLANT, y, -d) end
local function places(): any return (workspace :: any).Yangon1to1.Landmarks end
-- what stands on the new place that is not ours: names only, nothing is moved
function M.check(): string
	local o, seen = {}, {}
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { workspace.Terrain, places().Dealers }
	for _, b in { { V(0, 9, -25), V(50, 16, 50) }, { V(10, 9, 15), V(48, 16, 26) } } do
		for _, p in workspace:GetPartBoundsInBox(BASE * CFrame.new(b[1]), b[2], op) do
			if p.Transparency < 1 and not seen[p] and not p:FindFirstAncestor("Roads") and not p:FindFirstAncestor("GreenAuto30") then
				seen[p] = true
				table.insert(o, p:GetFullName() .. " " .. tostring(p.Position))
			end
		end
	end
	local old = places().Dealers:FindFirstChild("green")
	local f = old and old:FindFirstChild("Floor")
	return string.format("old floor %s size %s fit %s (expected middle 30989, 28531; size 58 x 33)\n%d parts in the way:\n%s", f and tostring(f.Position) or "?", f and tostring(f.Size) or "?", old and tostring(old:GetAttribute("Fit")) or "?", #o, table.concat(o, "\n"))
end
local function hit(m: Instance, name: string, size: Vector3, cf: CFrame)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored, p.Transparency = name, size, BASE * cf, true, 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, true, false, false
	p.Parent = m
end
-- the paved ground as level strips along the front: { from u, to u, from v, to v }; never past the pavement's inner edge
local STRIPS: any = {}
for d = 0, 40, 10 do table.insert(STRIPS, { shed(0, 0, d + 5).X, shed(WIDE, 0, d + 5).X, -d - 10, -d }) end
for v = -19, 31, 5 do
	local last = math.min(v + 5, 31.4)
	table.insert(STRIPS, { 1.55 - (24.9 - (v + last) / 2) * 1.035, if v < 0 then 0 else 36, v, last })
end
local function solids(m: Instance)
	local tilt = CFrame.Angles(0, 0, math.atan(SLOPE))
	for _, b in STRIPS do
		local u = (b[1] + b[2]) / 2
		hit(m, "GroundSolid", V(b[2] - b[1], 4, b[4] - b[3]), CFrame.new(u, ground(u), (b[3] + b[4]) / 2) * tilt * CFrame.new(0, -2, 0))
	end
	local mid, back = shed(WIDE, 0, DEEP / 2 + 1), shed(0, 0, DEEP)
	hit(m, "SideSolid", V(0.6, 12, (DEEP - 2) * math.sqrt(1 + SLANT * SLANT)), CFrame.new(mid.X + 0.3, 3.5, mid.Z) * CFrame.Angles(0, math.atan(SLANT), 0))
	hit(m, "BackSolid", V(WIDE + 0.6, 14, 1), CFrame.new(back.X + WIDE / 2, 4, back.Z - 0.7))
	hit(m, "SignSolid", V(WIDE, 5, 1.3), CFrame.new(LEFT + WIDE / 2, 11.2, -0.6))
	hit(m, "GateSolid", V(2.2, 9, 9.8), CFrame.new(32.9, 3.6, -5.4))
	hit(m, "FenceSolid", V(21.5, 9, 0.4), CFrame.new(-27.2, 3, -19.4))
	for _, q in { { 0.45, 1.6 }, { 13.455, 1.6 }, { 26.91, 1.6 }, { WIDE - 0.3, 1.6 }, { 13.455, 20.8 }, { 26.91, 20.8 }, { 13.455, 40 }, { 26.91, 40 }, { 0.45, 11.2 }, { 0.45, 20.8 }, { 0.45, 30.4 }, { 0.45, 40 } } do
		hit(m, "PostSolid", V(0.5, 9, 0.5), CFrame.new(shed(q[1], 4, q[2])))
	end
	for d = 5.5, 45.5, 10 do hit(m, "RoofSolid", V(WIDE, 0.5, 10), CFrame.new(shed(WIDE / 2, 11.4, d))) end
end
-- the lot's own earth must not come through the paving: cut it just under the ground, the old earth is kept for undo()
local function earth(box: Folder): string
	local T, rp, poke = workspace.Terrain, RaycastParams.new(), 0
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { T }
	local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	for _, b in STRIPS do
		for u = b[1], b[2], 3 do
			for v = b[3], b[4], 2.5 do
				local p = (BASE * CFrame.new(u, ground(u), v)).Position
				lo, hi = lo:Min(p), hi:Max(p)
				local r = workspace:Raycast(p + V(0, 12, 0), V(0, -24, 0), rp)
				if r and r.Position.Y > p.Y - 0.1 then poke += 1 end
			end
		end
	end
	if poke == 0 then return "earth: nothing comes through" end
	local a = Vector3int16.new(math.floor(lo.X / 4) - 3, math.floor(lo.Y / 4) - 4, math.floor(lo.Z / 4) - 3)
	local z = Vector3int16.new(math.ceil(hi.X / 4) + 3, math.ceil(hi.Y / 4) + 5, math.ceil(hi.Z / 4) + 3)
	local keep = T:CopyRegion(Region3int16.new(a, z))
	keep.Name = "Earth"
	keep:SetAttribute("Corner", V(a.X, a.Y, a.Z))
	keep.Parent = box
	for _, b in STRIPS do
		local u = (b[1] + b[2]) / 2
		T:FillBlock(BASE * CFrame.new(u, ground(u) + 5.4, (b[3] + b[4]) / 2), V(b[2] - b[1], 12, b[4] - b[3]), Enum.Material.Air)
	end
	return string.format("earth: came through at %d points, cut (old earth kept)", poke)
end
-- stands a model's box on (u, v); turn = nil keeps how it is turned
local function stand(m: Model, u: number, v: number, turn: number?)
	local cf, size = m:GetBoundingBox()
	if not m:GetAttribute("OldPivot30") then m:SetAttribute("OldPivot30", m:GetPivot()) end
	local rot = cf.Rotation
	if turn then rot = CFrame.fromAxisAngle(ROAD, math.atan(SLOPE)) * CFrame.Angles(0, math.rad(turn), 0) * rot end
	local p = (BASE * CFrame.new(u, ground(u) + size.Y / 2 + 0.05, v)).Position
	m:PivotTo((CFrame.new(p) * rot) * cf:ToObjectSpace(m:GetPivot()))
end
function M.undo(): string
	local box, D = SS:FindFirstChild("GreenAutoOld30"), places().Dealers
	local new, old = D:FindFirstChild("GreenAuto30"), box and box:FindFirstChild("green")
	if not (new and old) then return "nothing to undo" end
	for _, d in new:GetChildren() do
		local p = d:GetAttribute("OldPivot30")
		if p then
			if d:GetAttribute("Was30") then d:ScaleTo(d:GetScale() * d:GetAttribute("Was30")) d:SetAttribute("Was30", nil) end
			d:PivotTo(p)
			d:SetAttribute("OldPivot30", nil)
			d.Parent = old
		end
	end
	local e: any = box:FindFirstChild("Earth")
	if e then
		local c = e:GetAttribute("Corner")
		workspace.Terrain:PasteRegion(e, Vector3int16.new(c.X, c.Y, c.Z), true)
	end
	for _, d in box:GetChildren() do
		local h: any = d:FindFirstChild("Home30")
		if h then d.Parent = h.Value h:Destroy() end
	end
	local k = (game:GetService("ReplicatedStorage") :: any).YgnKit.KeepOut:FindFirstChild("green_tree30")
	if k then k:Destroy() end
	new:Destroy()
	old.Parent = D
	box:Destroy()
	return "the old showroom is back"
end
function M.go(newId: number, ids: any): string
	local D = places().Dealers
	M.undo()
	local old = D:FindFirstChild("green")
	if not old then return "Landmarks.Dealers.green is missing: nothing done" end
	for _, k in { "atlas", "atlas_n", "atlas_r", "pave", "pave_n", "roof", "roof_n", "net", "lit", "lit_e" } do
		if not ids[k] then return "picture id missing: " .. k .. ": nothing done" end
	end
	local src = IS:LoadAsset(newId)
	local found = {}
	for _, d: any in src:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^GA30_(%u+)")
		if k and NEW[k] then found[k] = d end
	end
	for k in NEW do
		if not found[k] then
			src:Destroy()
			return "mesh missing in the upload: " .. k .. ": nothing done"
		end
	end
	local m = Instance.new("Model")
	m.Name = "GreenAuto30"
	m:SetAttribute("Name", "GREEN AUTO CAR SALE CENTER")
	m:SetAttribute("Source", "tools/yangon/GreenAuto30.luau")
	m.ModelStreamingMode = old.ModelStreamingMode
	for k, d in found do
		for _, x in d:GetChildren() do x:Destroy() end
		local e, t = NEW[k], MAT[k]
		d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
		d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise -- thin posts, bars and letters
		d.DoubleSided, d.TextureID, d.Size, d.CFrame = false, "", V(unpack(e[2])), CFrame.new(unpack(e[1]))
		d.Material, d.Color, d.CastShadow = (Enum.Material :: any)[t[1]], C(255, 255, 255), t[2]
		if t[3] then
			local s: any = Instance.new("SurfaceAppearance")
			for map, file in t[3] do s[map] = "rbxassetid://" .. ids[file] end
			if k == "PAV" then s.Color = C(196, 188, 176) end -- (31 Dec: too white in the sun)
			if k == "LIT" then -- the lamp tubes shine at night, the green letters only a little
				s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. ids.lit_e)
				s.EmissiveStrength, s.EmissiveTint = 0, C(235, 244, 255)
				d:SetAttribute("Glow", 2.5)
			end
			s.Parent = d
			if k == "LIT" then CS:AddTag(d, "FacadeNight") end
		else
			d.Color, d.Transparency = C(226, 236, 232), 0.45 -- the clear roof sheets
		end
		d.Parent = m
	end
	src:Destroy()
	solids(m)
	local lamp = Instance.new("Part")
	lamp.Name, lamp.Size, lamp.Anchored, lamp.Transparency = "ShedLight", V(1, 1, 1), true, 1
	lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow = false, false, false, false
	lamp.CFrame = BASE * CFrame.new(shed(WIDE / 2, 8, 20))
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = 36, 0.6, C(235, 244, 255), false, lamp
	lamp.Parent = m
	-- the cars and the two trees of the old showroom move over, everything else (plinth, white walls, benches, bins, booth) goes to storage
	local box = Instance.new("Folder")
	box.Name = "GreenAutoOld30"
	box.Parent = SS
	local cars, trees = {}, {}
	for _, d in old:GetChildren() do
		if d:IsA("Model") and d.Name == "ParkedCar" then table.insert(cars, d) elseif d:IsA("Model") and d.Name == "BANKTREE" then table.insert(trees, d) end
	end
	local right = function(d: any): number return BASE:PointToObjectSpace((d:GetBoundingBox()).Position).X end
	table.sort(cars, function(a, b) return right(a) > right(b) end)
	table.sort(trees, function(a, b) return right(a) < right(b) end)
	for _, c in CARS do
		local d = cars[c.n]
		if d then
			stand(d, c.u, c.v, c.turn)
			d:SetAttribute("Show30", c.name)
			d.Parent = m
		end
	end
	for i, d in trees do
		if TREES[i] then
			if TREES[i][3] ~= 1 then d:ScaleTo(d:GetScale() * TREES[i][3]) d:SetAttribute("Was30", 1 / TREES[i][3]) end
			stand(d, TREES[i][1], TREES[i][2])
			d.Parent = m
		end
	end
	old.Parent = box
	m.Parent = D
	for _, d: any in (workspace :: any).Yangon1to1.Green.Far:GetDescendants() do -- its far picture
		if d:IsA("BasePart") and math.abs(d.Position.X - STREET.X) < 8 and math.abs(d.Position.Z - STREET.Z) < 8 then
			local h = Instance.new("ObjectValue")
			h.Name, h.Value, h.Parent = "Home30", d.Parent, d
			d.Parent = box
		end
	end
	local k = Instance.new("Part") -- the near tree is built by the client: nothing is built in this box
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "green_tree30", true, 1, false, false, false
	k.Size, k.Position = V(16, 400, 16), STREET + V(0, 260, 0)
	k.Parent = (game:GetService("ReplicatedStorage") :: any).YgnKit.KeepOut
	return string.format("in: 6 meshes, %d of 4 show cars, %d trees; %s\n%s", #cars, #trees, earth(box), M.check())
end
return M
