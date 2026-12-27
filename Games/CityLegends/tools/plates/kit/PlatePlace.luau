--!nocheck
-- PlatePlace.luau (Edit): makes ReplicatedStorage.PlateKit from the uploaded pieces and pictures (imports/sync/plates, made by
-- tools/plates/kit/build.py, which also writes AT below). Fill in the four ids, run once in Edit. Plates.mount (shared/Plates.lua)
-- puts the pieces on a car; the fifth picture (plate_names3.png) goes into Plates.NAME_ART there.
-- Back to the kit before: git show 3635bec1b:Games/CityLegends/tools/plates/kit/PlatePlace.luau (ASSET 74118793676050).
local ASSET = 79070047808493 -- PlatePieces3.glb (as a Model)
local COLOR = 139559405349115 -- plate_color3.png: see-through where the sheet's paint shows
local NORMAL = 84374062699983 -- plate_normal3.png
local ROUGH = 96991371849048 -- plate_rough3.png
local AT = { Body = Vector3.new(0.00000, 0.00000, -0.09120), Blank = Vector3.new(0.00000, 0.00000, -0.09120), Plain = Vector3.new(0.00000, 0.00000, -0.09105), PlainTaxi = Vector3.new(0.00000, 0.00000, -0.09105), Bolts1 = Vector3.new(0.00015, 0.16500, 0.00435), Bolts2 = Vector3.new(-0.00450, 0.16350, 0.00360), Big_0 = Vector3.new(0.00005, 0.00012, 0.00180), Big_1 = Vector3.new(-0.00293, 0.00005, 0.00180), Big_2 = Vector3.new(-0.00004, -0.00011, 0.00180), Big_3 = Vector3.new(0.00030, 0.00004, 0.00180), Big_4 = Vector3.new(0.00021, -0.00000, 0.00180), Big_5 = Vector3.new(0.00056, 0.00003, 0.00180), Big_6 = Vector3.new(-0.00004, 0.00006, 0.00180), Big_7 = Vector3.new(-0.00021, 0.00005, 0.00180), Big_8 = Vector3.new(0.00005, -0.00001, 0.00180), Big_9 = Vector3.new(0.00003, -0.00006, 0.00180), Big_A = Vector3.new(-0.00010, -0.00006, 0.00180), Big_B = Vector3.new(-0.00005, -0.00000, 0.00180), Big_C = Vector3.new(-0.00032, 0.00007, 0.00180), Big_D = Vector3.new(0.00000, -0.00000, 0.00180), Big_E = Vector3.new(-0.00000, 0.00000, 0.00180), Big_F = Vector3.new(-0.00000, 0.00000, 0.00180), Big_G = Vector3.new(-0.00000, -0.00014, 0.00180), Big_H = Vector3.new(-0.00000, 0.00000, 0.00180), Big_J = Vector3.new(-0.00109, 0.00000, 0.00180), Big_K = Vector3.new(-0.00000, 0.00000, 0.00180), Big_L = Vector3.new(-0.00005, -0.00005, 0.00180), Big_M = Vector3.new(-0.00000, -0.00000, 0.00180), Big_N = Vector3.new(-0.00000, -0.00000, 0.00180), Big_P = Vector3.new(-0.00005, -0.00000, 0.00180), Big_Q = Vector3.new(-0.00000, 0.00000, 0.00180), Big_R = Vector3.new(-0.00017, -0.00000, 0.00180), Big_S = Vector3.new(0.00071, -0.00006, 0.00180), Big_T = Vector3.new(-0.00005, 0.00005, 0.00180), Big_U = Vector3.new(0.00000, 0.00004, 0.00180), Big_V = Vector3.new(-0.00015, 0.00006, 0.00180), Big_W = Vector3.new(-0.00003, 0.00000, 0.00180), Big_X = Vector3.new(0.00000, 0.00000, 0.00180), Big_Y = Vector3.new(-0.00021, 0.00005, 0.00180), Big_Z = Vector3.new(0.00000, 0.00000, 0.00180), Small_0 = Vector3.new(-0.00000, -0.00001, 0.00150), Small_1 = Vector3.new(-0.00057, -0.00000, 0.00150), Small_2 = Vector3.new(0.00001, -0.00008, 0.00150), Small_3 = Vector3.new(0.00032, -0.00003, 0.00150), Small_4 = Vector3.new(0.00004, 0.00000, 0.00150), Small_5 = Vector3.new(0.00055, 0.00004, 0.00150), Small_6 = Vector3.new(-0.00001, 0.00007, 0.00150), Small_7 = Vector3.new(-0.00000, 0.00000, 0.00150), Small_8 = Vector3.new(0.00000, -0.00017, 0.00150), Small_9 = Vector3.new(0.00003, -0.00006, 0.00150) } -- the middle of every piece on the plate, studs (written by build.py)
local PAINT = { private = Color3.fromRGB(24, 25, 28), taxi = Color3.fromRGB(184, 18, 28) } -- (as in Plates.lua)
assert(ASSET > 0 and COLOR > 0 and NORMAL > 0 and ROUGH > 0, "fill in the four ids first")
local RS = game:GetService("ReplicatedStorage")
local model = game:GetService("InsertService"):LoadAsset(ASSET)
local all = {}
for _, d in model:GetDescendants() do
	if d:IsA("MeshPart") then
		all[d.Name] = d
	end
end
local a, b, c = all.KitRef, all.KitRefX, all.Body
assert(a and b and c, "markers missing")
local span = b.Position - a.Position
local scale = span.Magnitude / 100 -- studs for one unit of the file (the file is ten times the real size)
local x = span.Unit
local y = Vector3.yAxis
local turn = CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y)) -- the file's axes in the place
local look = Instance.new("SurfaceAppearance")
look.Name = "Pbr"
look.AlphaMode = Enum.AlphaMode.Overlay -- (see-through shows the part's Color: black or red)
look.ColorMap = "rbxassetid://" .. COLOR
look.NormalMap = "rbxassetid://" .. NORMAL
look.RoughnessMap = "rbxassetid://" .. ROUGH
local kit = Instance.new("Folder")
kit.Name = "PlateKit"
local n, bad = 0, {}
for name, at in AT do
	local p = all[name]
	if not p then
		table.insert(bad, name)
		continue
	end
	local q = p:Clone()
	q:ClearAllChildren()
	q.Name = name
	q.Size = p.Size / scale / 10
	q.CFrame = CFrame.new()
	q.TextureID = ""
	q.Material = Enum.Material.SmoothPlastic
	q.Anchored = false
	q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Massless = false, false, false, false, true
	q.CollisionFidelity = Enum.CollisionFidelity.Box
	if string.sub(name, 1, 5) == "Plain" then
		q.Color = Color3.new(1, 1, 1) -- the cheap one for street cars: corner colours, no pictures
	else
		q.Color = PAINT.private
		look:Clone().Parent = q
	end
	q:SetAttribute("At", at)
	q:SetAttribute("Turn", CFrame.Angles(0, math.pi, 0) * turn:Inverse() * p.CFrame.Rotation)
	q.Parent = kit
	n += 1
end
local red = kit.Body:Clone() -- the same mesh, painted red
red.Name = "BodyTaxi"
red.Color = PAINT.taxi
red.Parent = kit
local old = RS:FindFirstChild("PlateKit")
if old then
	old:Destroy()
end
kit.Parent = RS
-- (27 Dec: on Automatic an "8" stayed on its coarsest shape, close up; it only sticks on parts that are in the place)
for _, p in kit:GetChildren() do
	p.RenderFidelity = Enum.RenderFidelity.Precise
end
return n .. " pieces + BodyTaxi, scale " .. string.format("%.4f", scale) .. ", Body " .. tostring(kit.Body.Size) .. " (must be 1.074, 0.486, 0.190), turn " .. tostring(kit.Body:GetAttribute("Turn")) .. " | missing " .. table.concat(bad, ",") .. " | y up " .. tostring((c.Position - a.Position) / scale)
