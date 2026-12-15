-- GYM ARC Arm Wrestling Hall (15 Dec 2026). Run in the Edit datamodel after the kit (ArmTable.glb) is inserted
-- as workspace.ArmTableKitImport. Everything new lives in Gym.Facility.ArmRoom.Hall15Dec (undo = destroy that folder).
-- Contract (arm-ladder, 15 Dec): each hall table is a copy of Workspace.ArmWrestleTable (tag ArmWrestleTable, Top, Stool1/Stool2
-- Seats with ArmWrestlePrompt) with its Part visuals hidden (PreHallT attribute) and the Blender kit under Visual.
-- Extra: ArmTable=true, HallTable=true, TableId, tag ArmHallTable. The stage table gets Stage=true.
local CS = game:GetService("CollectionService")
local imp = workspace:FindFirstChild("ArmTableKitImport")
assert(imp, "insert the kit first")
-- Open Cloud Model inserts come as a package with each mesh under a *_Node Model: drop the link, free the KitRef names
local pl = imp:FindFirstChildWhichIsA("PackageLink"); if pl then pl:Destroy() end
for _, c in ipairs(imp:GetChildren()) do if c:IsA("Model") and (c.Name == "KitRef" or c.Name == "KitRefX") then local p = c:FindFirstChildWhichIsA("BasePart"); if p then p.Name = c.Name end; c.Name = c.Name .. "_Node" end end
local ref, refx = imp:FindFirstChild("KitRef", true), imp:FindFirstChild("KitRefX", true)
local dx = refx.Position - ref.Position
local th = math.atan2(-dx.Z, dx.X)
local origin = CFrame.new(ref.Position) * CFrame.Angles(0, th, 0) * CFrame.new(0, -0.15, -30)

-- kit groups (local CFrames, stool/lamp/rail moved back to their own origin)
local OFF = { Stool_ = Vector3.new(6, 0, 0), Lamp_ = Vector3.new(14, 0, 0), Rail_ = Vector3.new(20, 0, 0), Mat_ = Vector3.zero }
local kit = { Table = {}, Stool_ = {}, Lamp_ = {}, Rail_ = {}, Mat_ = {} }
for _, p in ipairs(imp:GetDescendants()) do
	if p:IsA("MeshPart") and not p.Name:find("^KitRef") then
		local g = "Table"
		for pre in pairs(OFF) do if p.Name:sub(1, #pre) == pre then g = pre end end
		local rel = origin:ToObjectSpace(p.CFrame)
		if g ~= "Table" then rel = CFrame.new(-OFF[g]) * rel end
		table.insert(kit[g], { part = p, rel = rel, name = (g == "Table") and p.Name or p.Name:sub(#g + 1) })
	end
end

-- looks
local MS = game:GetService("MaterialService")
local function mv(n) return MS:FindFirstChild(n, true) and n or "" end
local LOOK = {
	Top = { Enum.Material.SmoothPlastic, "#282A2D", "" },
	Mount = { Enum.Material.Metal, "#60656B", "" },
	Collar = { Enum.Material.Metal, "#858C94", "" },
	Grip = { Enum.Material.Rubber, "#1A1C20", "" },
	Bolt = { Enum.Material.Metal, "#92989E", "" },
	Badge = { Enum.Material.SmoothPlastic, "#141619", "" },
	Welt = { Enum.Material.SmoothPlastic, "#141518", "" },
	Trim = { Enum.Material.Metal, "#16181B", "" },
	Accent = { Enum.Material.SmoothPlastic, "#B07C2C", "" },
	Pad = { Enum.Material.SmoothPlastic, "#303237", "" },
	Seat = { Enum.Material.SmoothPlastic, "#1E2024", "" },
	Piping = { Enum.Material.SmoothPlastic, "#141518", "" },
	Stitch = { Enum.Material.SmoothPlastic, "#2E3034", "" },
	Frame = { Enum.Material.Metal, "#41464C", "" },
	Steel = { Enum.Material.Metal, "#2E3238", mv("GA_BrushedMetal") },
	Rubber = { Enum.Material.Rubber, "#121315", "" },
	Plate = { Enum.Material.SmoothPlastic, "#2A2E35", "" },
	Mat = { Enum.Material.Rubber, "#18191C", "" },
	MatEdge = { Enum.Material.SmoothPlastic, "#5E4318", "" },
	Shade = { Enum.Material.Metal, "#1E1F22", mv("GA_PowderCoat") },
	Glow = { Enum.Material.Neon, "#FFD9A8", "" },
	LampSteel = { Enum.Material.Metal, "#3A3C40", mv("GA_PowderCoat") },
	RailPost = { Enum.Material.Metal, "#1E1F22", mv("GA_PowderCoat") },
	RailBar = { Enum.Material.Metal, "#464B53", mv("GA_ChromeGloss") },
}
-- r5 tried tiled PBR SurfaceAppearances (tex/): Studio drew them at a low mip as camo blotches, so r6 uses plain materials.
-- r9: one PBR atlas set per group (tex/atlas_<group>[_normal|_rough|_metal].png); ONE prototype SurfaceAppearance per group,
-- colour maps = atlas_*_d2 / atlas_mat_d (x0.5 of the bake: the recipe palette #30-#41 read beige under the warm hall lamps).
-- cloned onto every part (each unique SA makes Studio upload a TexturePack: many unique ones hit HTTP 429).
local ATLAS = {
	Table = { ColorMap = "rbxassetid://127197856672423", NormalMap = "rbxassetid://122326382972489", RoughnessMap = "rbxassetid://79698510816984", MetalnessMap = "rbxassetid://93542216496723" },
	Stool_ = { ColorMap = "rbxassetid://75919797299708", NormalMap = "rbxassetid://101074944052496", RoughnessMap = "rbxassetid://80412524962144", MetalnessMap = "rbxassetid://132387953636563" },
	Mat_ = { ColorMap = "rbxassetid://81386729198978", NormalMap = "rbxassetid://70699732073476", RoughnessMap = "rbxassetid://93892007409018" },
}
local PROTO = {}
for g, maps in pairs(ATLAS) do local sa = Instance.new("SurfaceAppearance"); for k, v in pairs(maps) do sa[k] = v end; PROTO[g] = sa end
local function place(g, cf, parent, scale)
	local out = {}
	for _, e in ipairs(kit[g]) do
		local c = e.part:Clone()
		c.Name = e.name
		local rel = e.rel
		if scale then
			rel = CFrame.new(rel.Position * scale) * rel.Rotation
			c.Size = c.Size * scale
		end
		c.CFrame = cf * rel
		c.Anchored = true
		c.CanCollide = (e.name == "Top" or e.name == "Frame" or e.name == "Seat" or e.name == "RailBar" or e.name == "RailPost")
		c.CanTouch = false
		c.CastShadow = not (e.name == "Glow" or e.name == "Stitch" or e.name == "Mat" or e.name == "MatEdge")
		local lk = LOOK[e.name]
		if g == "Stool_" and e.name == "Steel" then lk = { Enum.Material.Metal, "#22252B", mv("GA_PowderCoat") } end
		if lk then c.Material = lk[1]; c.Color = Color3.fromHex(lk[2]); c.MaterialVariant = lk[3] end
		-- r7: one baked colour+AO atlas per group (tex/atlas_*.png, kit UVs are the atlas); lamp/rail keep plain materials.
		if PROTO[g] then PROTO[g]:Clone().Parent = c end
		c.Parent = parent
		out[e.name] = c
	end
	return out
end

local AR = workspace.Gym.Facility.ArmRoom
local old = AR:FindFirstChild("Hall15Dec"); if old then old:Destroy() end
local hall = Instance.new("Folder"); hall.Name = "Hall15Dec"; hall.Parent = AR
local wf = AR.WoodFloor
local FY = wf.Position.Y + wf.Size.Y / 2

-- floor extension south of the room for the first row (x -159..-141, z -10.5..-3)
local ext = wf:Clone(); ext.Name = "FloorExt"
ext.Size = Vector3.new(18.5, wf.Size.Y, 7.6)
ext.CFrame = CFrame.new(-150.25, wf.Position.Y, -6.75)
ext.Parent = hall

local MONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
local function label(host, face, text, col, ppu)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = ppu or 120; g.LightInfluence = 1; g.Parent = host
	local t = Instance.new("TextLabel"); t.BackgroundTransparency = 1; t.Size = UDim2.fromScale(1, 0.84); t.Position = UDim2.fromScale(0, 0.08)
	t.Text = text; t.TextScaled = true; t.FontFace = MONT; t.TextColor3 = col; t.Parent = g
	return g
end
local function host(name, cf, size, parent)
	local h = Instance.new("Part"); h.Name = name; h.Anchored = true; h.CanCollide = false; h.CanQuery = false; h.CanTouch = false
	h.Transparency = 1; h.CastShadow = false; h.Size = size; h.CFrame = cf; h.Parent = parent
	return h
end

local TEMPLATE = workspace:FindFirstChild("ArmWrestleTable")
assert(TEMPLATE and TEMPLATE:FindFirstChild("Top") and TEMPLATE:FindFirstChild("Stool1"), "template table missing")
-- template frame: stools along its local X; pivot height above the floor it stands on
local tpv = TEMPLATE:GetPivot()
local tfloor = TEMPLATE.Foot.Position.Y - TEMPLATE.Foot.Size.Y / 2
local PIV_H = tpv.Y - tfloor
local s1 = tpv:PointToObjectSpace(TEMPLATE.Stool1.Position)
local TROT = (math.abs(s1.X) > math.abs(s1.Z)) and CFrame.new() or CFrame.Angles(0, math.pi / 2, 0)
TEMPLATE:SetAttribute("Stage", true)   -- the main stage table (contract); not tagged BullyTable
local SPOTS = {
	{ -152.5, -6.5 }, { -145.0, -6.5 },
	{ -152.5, 2.0 }, { -145.0, 2.0 },
	{ -152.5, 10.5 }, { -145.0, 10.5 },
	{ -116.5, 12.5 }, -- (item 15: moved off the feature wall, was -119.5, 1.5)
}
local LAMP_Y = 7.6
for i, s in ipairs(SPOTS) do
	-- contract (arm-ladder note): a copy of Workspace.ArmWrestleTable keeps Top, Stool1/Stool2 Seats + ArmWrestlePrompt;
	-- its old Part visuals are hidden and the Blender mesh is the look.
	local m = TEMPLATE:Clone(); m.Name = string.format("ArmTable_%02d", i)
	for _, t in ipairs(CS:GetTags(m)) do if t ~= "ArmWrestleTable" then CS:RemoveTag(m, t) end end
	for k in pairs(m:GetAttributes()) do m:SetAttribute(k, nil) end
	local cf = CFrame.new(s[1], FY, s[2])
	m:PivotTo(cf * CFrame.new(0, PIV_H, 0) * TROT)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d:SetAttribute("PreHallT", d.Transparency)
			d.Transparency = 1; d.CastShadow = false
			if not d:IsA("Seat") then d.CanCollide = false; d.CanQuery = (d.Name == "Top") end
		end
	end
	local vis = Instance.new("Model"); vis.Name = "Visual"; vis.Parent = m
	local parts = place("Table", cf, vis)
	parts.Top.Name = "TopMesh"
	-- low-contrast branded deck markings (SurfaceGui, no mesh text)
	for _, sz in ipairs({ -1, 1 }) do
		local h = host("DeckMark", cf * CFrame.new(0, 3.214, sz * 0.99) * CFrame.Angles(-math.pi / 2, 0, sz > 0 and math.pi or 0), Vector3.new(1.0, 0.2, 0.002), vis)
		label(h, Enum.NormalId.Front, "GYM ARC", Color3.fromHex("#3A3D43"), 120)
	end
	place("Mat_", cf, vis, 0.88)   -- r2 mat is 0.1 thick with a bevel
	for _, sx in ipairs({ -1, 1 }) do
		local st = Instance.new("Model"); st.Name = sx < 0 and "StoolMeshA" or "StoolMeshB"; st.Parent = vis
		local sp = place("Stool_", cf * CFrame.new(sx * 2.2, 0, 0), st)
		for _, c in pairs(sp) do c.CanCollide = false end
	end
	local lamp = Instance.new("Model"); lamp.Name = "Lamp"; lamp.Parent = vis
	local lp = place("Lamp_", cf * CFrame.new(0, LAMP_Y, 0), lamp)
	local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Bottom; sl.Color = Color3.fromHex("#FFE2B8")
	sl.Brightness = 0.9; sl.Range = 12; sl.Angle = 85; sl.Shadows = true; sl.Parent = lp.Glow
	-- number plates (SurfaceGui text, both long sides)
	for _, sx in ipairs({ -1, 1 }) do
		local h = host("NumberHost", cf * CFrame.new(sx * 1.2715, 2.885, 0) * CFrame.Angles(0, sx > 0 and -math.pi / 2 or math.pi / 2, 0), Vector3.new(0.5, 0.18, 0.002), vis)
		label(h, Enum.NormalId.Front, string.format("%02d", i), Color3.fromHex("#F59E0B"), 160)
	end
	m:SetAttribute("ArmTable", true); m:SetAttribute("HallTable", true); m:SetAttribute("TableId", i)
	CS:AddTag(m, "ArmWrestleTable"); CS:AddTag(m, "ArmHallTable")
	m.Parent = hall
end

-- stage: crowd rail on both long edges of the raised stage + 2 lamps over the stage table, "MAIN STAGE" on the riser
local stage = workspace.Gym.ArmWrestleStage
local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
for _, p in ipairs(stage:GetDescendants()) do if p:IsA("BasePart") then mn = mn:Min(p.Position - p.Size / 2); mx = mx:Max(p.Position + p.Size / 2) end end
local rails = Instance.new("Model"); rails.Name = "StageRail"; rails.Parent = hall
for _, x in ipairs({ mn.X - 0.6, mx.X + 0.6 }) do
	for _, zc in ipairs({ -1.0, 3.2, 7.4, 11.6 }) do
		place("Rail_", CFrame.new(x, FY, zc) * CFrame.Angles(0, math.pi / 2, 0), rails)
	end
end
local sl = Instance.new("Model"); sl.Name = "StageLamps"; sl.Parent = hall
local stcf = workspace:FindFirstChild("ArmWrestleTable") and workspace.ArmWrestleTable:GetPivot() or CFrame.new((mn + mx) / 2)
for _, dz in ipairs({ -1.4, 1.4 }) do
	local lp = place("Lamp_", CFrame.new(stcf.X, mx.Y + LAMP_Y, stcf.Z + dz), sl)
	local s2 = Instance.new("SpotLight"); s2.Face = Enum.NormalId.Bottom; s2.Color = Color3.fromHex("#FFE9CC")
	s2.Brightness = 2.2; s2.Range = 14; s2.Angle = 80; s2.Shadows = true; s2.Parent = lp.Glow
end
local riser = host("StageSign", CFrame.new((mn.X + mx.X) / 2, mn.Y + (mx.Y - mn.Y) / 2, mn.Z - 0.02), Vector3.new(mx.X - mn.X - 2, mx.Y - mn.Y - 0.1, 0.02), hall)
label(riser, Enum.NormalId.Front, "MAIN STAGE", Color3.fromHex("#E8A33A"), 60)

local store = game.ServerStorage:FindFirstChild("GymAssets") or game.ServerStorage
local oldKit = store:FindFirstChild("ArmHallKit"); if oldKit then oldKit:Destroy() end
imp.Parent = store; imp.Name = "ArmHallKit"
return "tables " .. #SPOTS .. " floorY " .. FY
