--[[ JobYardPlace (26 Dec 2026): the taxi rank and the parcel depot beside the police station. Edit, in your Studio turn, after
	JobYard (ids.json) was inserted as ServerStorage.JailHold_JobYard. Running it again makes everything anew. Boxes: plan_jobs.json. ]]
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local v, rgb = Vector3.new, Color3.fromRGB
local JD = require(RS.Shared.JailData:Clone())
local F = JD.Frame * CFrame.new(0, 0.12, 0) -- (a low lip over the lane: no two surfaces at one height)
local M = Enum.Material
local WHITE = Color3.new(1, 1, 1)
local BOXES = {
	{"Kerb","s",-142.8,0,0,-142,1.6,37},
	{"Kerb","s",-217.2,0,36.2,-142.8,1.6,37},
	{"Kerb","s",-292,0,-8,-291.2,1.6,63},
	{"Kerb","s",-218.8,0,37,-218,1.6,63},
	{"Yard","s",-292,-4,-10.8,-218,0,63},
	{"Yard","s",-218,-4,-5.2,-142,0,37},
	{"Post","s",-214.5,0,5.5,-213.5,12.6,6.5},
	{"Post","s",-214.5,0,27.5,-213.5,12.6,28.5},
	{"Post","s",-190.5,0,5.5,-189.5,12.6,6.5},
	{"Post","s",-190.5,0,27.5,-189.5,12.6,28.5},
	{"Post","s",-166.5,0,5.5,-165.5,12.6,6.5},
	{"Post","s",-166.5,0,27.5,-165.5,12.6,28.5},
	{"Office","w",-163.45,0,12.15,-149.75,11.6,26.85},
	{"Bench","s",-157.4,0,10,-151,1.95,11.5},
	{"Pots","s",-171.4,0,27,-167.8,5.4,28.6},
	{"Rack","s",-241.6,0,36.4,-230.4,11.2,39.4},
	{"Rack","s",-261.6,0,36.4,-250.4,11.2,39.4},
	{"Rack","s",-281.6,0,36.4,-270.4,11.2,39.4},
	{"Dock","s",-289,0,20,-223,2.4,36.4},
	{"Step","s",-220.6,0,24,-219.4,0.6,29},
	{"Step","s",-221.8,0,24,-220.6,1.2,29},
	{"Step","s",-223,0,24,-221.8,1.8,29},
	{"Pallet","s",-248,2.4,23.9,-244,5.8,27.3},
	{"Pallet","s",-268.4,2.4,24.3,-264.4,5.8,27.7},
	{"Pallet","s",-285,2.4,23.7,-281,4.4,27.1},
	{"Depota0","w",-287.87,0,30.13,-281.73,15.87,30.97},
	{"Depotb0","w",-281.73,0,30.13,-270.27,2.27,30.97},
	{"Depott0","w",-281.73,11.33,30.13,-270.27,15.87,30.97},
	{"Depota1","w",-270.27,0,30.13,-261.73,15.87,30.97},
	{"Depotb1","w",-261.73,0,30.13,-250.27,2.27,30.97},
	{"Depott1","w",-261.73,11.33,30.13,-250.27,15.87,30.97},
	{"Depota2","w",-250.27,0,30.13,-241.73,15.87,30.97},
	{"Depotb2","w",-241.73,0,30.13,-230.27,2.27,30.97},
	{"Depott2","w",-241.73,11.33,30.13,-230.27,15.87,30.97},
	{"Depotz","w",-230.27,0,30.13,-224.13,15.87,30.97},
	{"DepotBack","w",-287.8,0,39.4,-224.2,16,59.8},
	{"Depotz","w",-287.87,0,31.13,-286.93,15.87,39.47},
	{"Depotz","w",-225.07,0,31.13,-224.13,15.87,39.47},
}
local LOOK = { JobYard = {
	Render = { M.Plaster, "YgnRenderPainted" }, Concrete = { M.Concrete, "YgnConcreteBare" }, Ground = { M.Asphalt, "YgnAsphaltWorn" }, Lines = { M.SmoothPlastic, "CL_RoadPaintWorn" },
	Steel = { M.Metal, "YgnSteelPainted" }, Wood = { M.WoodPlanks, "YgnWoodPainted" }, Glass = { M.SmoothPlastic, "", WHITE, 0.12 }, GlassLit = { M.SmoothPlastic, "", rgb(214, 222, 255) }, Things = { M.SmoothPlastic, "" },
} }
local function find(hold, name)
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^(.-)_Node") == name or d.Name:match("([^%.]+)$") == name) then return d end
	end
	error("no part " .. name .. " in " .. hold.Name)
end
local function pieces(which)
	local hold = SS:FindFirstChild("JailHold_" .. which)
	assert(hold, "insert JailHold_" .. which .. " first")
	local a, b = find(hold, "KitRef"), find(hold, "KitRefX")
	local d = b.Position - a.Position
	assert(math.abs(d.Magnitude - 100) < 0.05, "scale is off: " .. d.Magnitude)
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
	local out = {}
	for name, look in LOOK[which] do
		local p = find(hold, name):Clone()
		p:ClearAllChildren()
		p.Name, p.TextureID = name, ""
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.MaterialVariant, p.Color, p.Reflectance, p.Transparency = look[1], look[2], look[3] or WHITE, look[4] or 0, look[5] or 0
		out[name] = { part = p, at = origin:ToObjectSpace(p.CFrame) }
	end
	return out
end

local map = workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
local old = map:FindFirstChild("JobYard")
if old then old:Destroy() end
local yard = Instance.new("Model")
yard.Name = "JobYard"
local function group(name, center, range)
	local f = Instance.new("Folder")
	f.Name = name
	if range then
		f:SetAttribute("Center", F:PointToWorldSpace(center))
		f:SetAttribute("Range", range)
		f:AddTag("LOD")
	end
	f.Parent = yard
	return f
end
local solid, shell, near = group("Solid"), group("Shell", v(-220, 8, 28), 800), group("Things", v(-220, 5, 28), 260)
for _, b in BOXES do
	local lo, hi = v(b[3], b[4], b[5]), v(b[6], b[7], b[8])
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = b[1], hi - lo, F * CFrame.new((lo + hi) / 2)
	p.Anchored, p.CanTouch = true, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material, p.Color = M.SmoothPlastic, rgb(214, 206, 186)
	p.Transparency = if b[2] == "w" then 0 else 1
	p.CastShadow = b[2] == "w"
	p.Parent = solid
end
local later = {}
for name, q in pieces("JobYard") do
	q.part.CFrame = F * q.at
	q.part.Parent = if name == "Things" or name == "Lines" or name == "Wood" then near else shell
	q.part.CastShadow = name == "Steel" -- (the two open roofs: shade under them)
	table.insert(later, q.part)
	if name == "GlassLit" then q.part:AddTag("LampGlow") end -- (client/WorldFx: Neon at night, plain by day)
end
local function words(name, size, at, col, big, small)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, F * CFrame.new(at)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Brightness, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 24, 0.35, 1.2, 700
	for _, w in { big, small } do
		local t = Instance.new("TextLabel")
		t.Name, t.Text, t.BackgroundTransparency, t.TextScaled = "Word", w[1], 1, true
		t.Font, t.TextColor3 = Enum.Font.GothamBold, col
		t.Position, t.Size = UDim2.fromScale(w[2], w[3]), UDim2.fromScale(w[4], w[5])
		t:SetAttribute("NoTranslate", true)
		t.Parent = g
	end
	g.Parent = p
	p.Parent = shell
end
words("TaxiWords", v(47, 3, 0.05), v(-190, 13.9, 2.64), rgb(44, 40, 34), { "TAXI", 0.2, 0.08, 0.28, 0.84 }, { "တက္ကစီ", 0.5, 0.04, 0.3, 0.92 })
words("DepotWords", v(29, 3, 0.05), v(-256, 15.5, 18.64), WHITE, { "PARCEL DEPOT", 0.03, 0.14, 0.52, 0.72 }, { "ပါဆယ်ဂိုဒေါင်", 0.58, 0.06, 0.39, 0.88 })
local function light(name, at, props)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, v(0.4, 0.4, 0.4), F * CFrame.new(at)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
	local l = Instance.new("PointLight")
	l.Shadows = false
	for k, x in props do l[k] = x end
	l:AddTag("LODLight")
	l:AddTag("DayOff")
	l.Parent = p
	p.Parent = shell
end
local COLD, WARM = rgb(236, 242, 255), rgb(255, 226, 178)
light("Rank1", v(-202, 11.2, 15), { Color = COLD, Range = 30, Brightness = 1.3 })
light("Rank2", v(-178, 11.2, 15), { Color = COLD, Range = 30, Brightness = 1.3 })
light("TaxiBoard", v(-190, 16, -3), { Color = WARM, Range = 24, Brightness = 1 })
light("Dock1", v(-272, 11.6, 22), { Color = WARM, Range = 32, Brightness = 1.3 })
light("Dock2", v(-240, 11.6, 22), { Color = WARM, Range = 32, Brightness = 1.3 })
light("DepotBoard", v(-256, 18, 13), { Color = COLD, Range = 22, Brightness = 1 })
yard.Parent = map
-- both yards' fronts run askew along the lane: the floor was drawn there but not solid, a car dropped through (27 Dec)
for _, p in yard:GetDescendants() do
	if p:IsA("BasePart") and p.Name == "Yard" and p.Size.X > 70 then
		local taxi = p.Size.X > 75
		local k = if taxi then 0.071 else 0.023
		local e, back = p:Clone(), v(-k, 0, 1).Unit
		e.Name, e.Size = "YardEdge", if taxi then v(76.4, 4, 8) else v(74, 4, 5)
		e.CFrame = F * CFrame.fromMatrix((if taxi then v(-180, -1.9, -8.44) + back * 3.7 else v(-255, -1.9, -12.61) + back * 2.5), v(1, 0, k).Unit, Vector3.yAxis, back)
		e.Parent = p.Parent
	end
end
-- the grass under it goes a little lower: nothing grows through the floor
for _, r in { { -292, -218, -8, 63 }, { -218, -142, -3, 37 } } do
	workspace.Terrain:FillBlock(F * CFrame.new((r[1] + r[2]) / 2, 2, (r[3] + r[4]) / 2), v(r[2] - r[1], 6, r[4] - r[3]), M.Air)
	workspace.Terrain:FillBlock(F * CFrame.new((r[1] + r[2]) / 2, -5, (r[3] + r[4]) / 2), v(r[2] - r[1] - 6, 14, r[4] - r[3] - 6), M.Air) -- (deeper: from afar the ground is drawn coarser and comes up)
end
for x = -290, -146, 6 do -- (and the strip along the lane, whose edge runs askew)
	local front = -5.6 - (-140 - x) * 0.071
	workspace.Terrain:FillBlock(F * CFrame.new(x, -1.5, front + 4.2), v(7, 7, 8), M.Air)
end
for _, p in later do
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
	task.wait()
end
return ("job yard: %d boxes, shell %d, things %d"):format(#solid:GetChildren(), #shell:GetChildren(), #near:GetChildren())
