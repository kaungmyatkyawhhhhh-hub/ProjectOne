--!nocheck
-- PlatePlace.luau (Edit): makes ReplicatedStorage.PlateKit from the uploaded PlatePieces.glb (tools/plates/kit/build.py).
-- ASSET and AT come from the upload and out/kit_at.luau. Plates.mount (shared/Plates.lua) puts the pieces on a car.
local ASSET = 74118793676050
local AT = { Body = Vector3.new(0.00000, 0.00000, -0.08430), BodyTaxi = Vector3.new(0.00000, 0.00000, -0.08430), Plain = Vector3.new(0.00000, 0.00000, -0.08430), PlainTaxi = Vector3.new(0.00000, 0.00000, -0.08430), Big_0 = Vector3.new(0.00000, 0.00000, 0.00600), Big_1 = Vector3.new(-0.00792, 0.00000, 0.00600), Big_2 = Vector3.new(0.00003, 0.00011, 0.00600), Big_3 = Vector3.new(0.00018, 0.00002, 0.00600), Big_4 = Vector3.new(-0.00001, -0.00000, 0.00600), Big_5 = Vector3.new(0.00073, -0.00021, 0.00600), Big_6 = Vector3.new(0.00000, 0.00001, 0.00600), Big_7 = Vector3.new(0.00001, 0.00000, 0.00600), Big_8 = Vector3.new(-0.00000, -0.00000, 0.00600), Big_9 = Vector3.new(-0.00000, 0.00001, 0.00600), Big_A = Vector3.new(0.00004, -0.00003, 0.00600), Big_B = Vector3.new(0.00106, -0.00003, 0.00600), Big_C = Vector3.new(-0.00051, -0.00000, 0.00600), Big_D = Vector3.new(0.00083, 0.00000, 0.00600), Big_E = Vector3.new(0.00148, 0.00000, 0.00600), Big_F = Vector3.new(0.00148, -0.00024, 0.00600), Big_G = Vector3.new(0.00000, 0.00001, 0.00600), Big_H = Vector3.new(-0.00023, 0.00000, 0.00600), Big_J = Vector3.new(-0.00291, -0.00001, 0.00600), Big_K = Vector3.new(0.00002, -0.00001, 0.00600), Big_L = Vector3.new(0.00231, 0.00000, 0.00600), Big_M = Vector3.new(0.00000, -0.00000, 0.00600), Big_N = Vector3.new(0.00007, -0.00001, 0.00600), Big_P = Vector3.new(0.00124, 0.00000, 0.00600), Big_Q = Vector3.new(0.00000, -0.00000, 0.00600), Big_R = Vector3.new(0.00108, -0.00003, 0.00600), Big_S = Vector3.new(0.00118, -0.00000, 0.00600), Big_T = Vector3.new(0.00000, -0.00023, 0.00600), Big_U = Vector3.new(0.00000, 0.00000, 0.00600), Big_V = Vector3.new(-0.00004, 0.00003, 0.00600), Big_W = Vector3.new(0.00000, 0.00000, 0.00600), Big_X = Vector3.new(0.00000, 0.00000, 0.00600), Big_Y = Vector3.new(0.00000, 0.00003, 0.00600), Big_Z = Vector3.new(0.00001, 0.00023, 0.00600), Small_0 = Vector3.new(0.00000, 0.00000, 0.00600), Small_1 = Vector3.new(-0.00556, 0.00000, 0.00600), Small_2 = Vector3.new(-0.00001, 0.00005, 0.00600), Small_3 = Vector3.new(0.00026, -0.00000, 0.00600), Small_4 = Vector3.new(-0.00000, -0.00004, 0.00600), Small_5 = Vector3.new(0.00070, -0.00012, 0.00600), Small_6 = Vector3.new(0.00000, 0.00000, 0.00600), Small_7 = Vector3.new(-0.00013, -0.00014, 0.00600), Small_8 = Vector3.new(0.00006, -0.00000, 0.00600), Small_9 = Vector3.new(0.00000, -0.00000, 0.00600) }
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
	q.Color = Color3.new(1, 1, 1)
	q.TextureID = ""
	q.Material = Enum.Material.SmoothPlastic
	q.Anchored = false
	q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Massless = false, false, false, false, true
	q.CollisionFidelity = Enum.CollisionFidelity.Box
	q.RenderFidelity = Enum.RenderFidelity.Automatic
	q:SetAttribute("At", at)
	q:SetAttribute("Turn", CFrame.Angles(0, math.pi, 0) * turn:Inverse() * p.CFrame.Rotation)
	q.Parent = kit
	n += 1
end
local old = RS:FindFirstChild("PlateKit")
if old then
	old:Destroy()
end
kit.Parent = RS
return n .. " pieces, scale " .. string.format("%.4f", scale) .. ", Body " .. tostring(kit.Body.Size) .. ", turn " .. tostring(kit.Body:GetAttribute("Turn")) .. " | missing " .. table.concat(bad, ",") .. " | y up " .. tostring((c.Position - a.Position) / scale)
