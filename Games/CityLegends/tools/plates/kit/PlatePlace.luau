--!nocheck
-- PlatePlace.luau (Edit): makes ReplicatedStorage.PlateKit from the uploaded pieces and pictures (imports/sync/plates, made by
-- tools/plates/kit/build.py, which also writes AT and SET below). VERSION 5 (letters are flat tiles with pictures), to load it:
--   1. upload PlatePieces5.glb (a Model) and put its id into ASSET; 2. upload plate5_pics.glb and put the nine picture ids into PICS;
--   3. run this once in Edit. Plates.mount (shared/Plates.lua) puts the pieces on a car; Plates.NAME_ART (third line) stays as it is.
-- NEVER put back the pictures of version 3 or 4 (139559405349115) or a plate5_*.png without the "b": they hold a small made-up code
-- square. Roblox reads any QR-like square as an off-site link and takes the picture down. The version 4 pieces need such a picture too.
local ASSET = 94445751003414 -- version 5 (PlatePieces5.glb)
local PICS = { -- COLOR is see-through where the sheet's paint shows
	{ COLOR = 70392215051128, NORMAL = 118271191617582, ROUGH = 105268187033636 }, -- plate5b_color1.png, plate5b_normal1.png, plate5b_rough1.png
	{ COLOR = 81385440998233, NORMAL = 76415494446972, ROUGH = 77651304171681 }, -- plate5b_color2.png, plate5b_normal2.png, plate5b_rough2.png
	{ COLOR = 131002469118132, NORMAL = 129999862553342, ROUGH = 129622563128633 }, -- plate5b_color3.png, plate5b_normal3.png, plate5b_rough3.png
}
local AT = { Body = Vector3.new(0.00000, 0.00000, -0.08940), Body2 = Vector3.new(0.00000, 0.00000, -0.08940), Blank = Vector3.new(0.00000, 0.00000, -0.08940), Plain = Vector3.new(0.00000, 0.00000, -0.09105), PlainTaxi = Vector3.new(0.00000, 0.00000, -0.09105), Fill = Vector3.new(0.00000, 0.00000, -0.00360), Big_0 = Vector3.new(0.00000, 0.00000, -0.00360), Big_1 = Vector3.new(0.00000, 0.00000, -0.00360), Big_2 = Vector3.new(0.00000, 0.00000, -0.00360), Big_3 = Vector3.new(0.00000, 0.00000, -0.00360), Big_4 = Vector3.new(0.00000, 0.00000, -0.00360), Big_5 = Vector3.new(0.00000, 0.00000, -0.00360), Big_6 = Vector3.new(0.00000, 0.00000, -0.00360), Big_7 = Vector3.new(0.00000, 0.00000, -0.00360), Big_8 = Vector3.new(0.00000, 0.00000, -0.00360), Big_9 = Vector3.new(0.00000, 0.00000, -0.00360), Big_A = Vector3.new(0.00000, 0.00000, -0.00360), Big_B = Vector3.new(0.00000, 0.00000, -0.00360), Big_C = Vector3.new(0.00000, 0.00000, -0.00360), Big_D = Vector3.new(0.00000, 0.00000, -0.00360), Big_E = Vector3.new(0.00000, 0.00000, -0.00360), Big_K = Vector3.new(0.00000, 0.00000, -0.00360), Big_L = Vector3.new(0.00000, 0.00000, -0.00360), Big_M = Vector3.new(0.00000, 0.00000, -0.00360), Big_N = Vector3.new(0.00000, 0.00000, -0.00360), Big_P = Vector3.new(0.00000, 0.00000, -0.00360), Big_Q = Vector3.new(0.00000, 0.00000, -0.00360), Big_R = Vector3.new(0.00000, 0.00000, -0.00360), Big_S = Vector3.new(0.00000, 0.00000, -0.00360), Big_T = Vector3.new(0.00000, 0.00000, -0.00360), Big_U = Vector3.new(0.00000, 0.00000, -0.00360), Big_V = Vector3.new(0.00000, 0.00000, -0.00360), Big_W = Vector3.new(0.00000, 0.00000, -0.00360), Big_X = Vector3.new(0.00000, 0.00000, -0.00360), Big_Y = Vector3.new(0.00000, 0.00000, -0.00360), Big_Z = Vector3.new(0.00000, 0.00000, -0.00360), Big_F = Vector3.new(0.00000, 0.00000, -0.00360), Big_G = Vector3.new(0.00000, 0.00000, -0.00360), Big_H = Vector3.new(0.00000, 0.00000, -0.00360), Big_J = Vector3.new(0.00000, 0.00000, -0.00360), Small_0 = Vector3.new(0.00000, -0.00600, -0.00360), Small_1 = Vector3.new(0.00000, -0.00600, -0.00360), Small_2 = Vector3.new(0.00000, -0.00600, -0.00360), Small_3 = Vector3.new(0.00000, -0.00600, -0.00360), Small_4 = Vector3.new(0.00000, -0.00600, -0.00360), Small_5 = Vector3.new(0.00000, -0.00600, -0.00360), Small_6 = Vector3.new(0.00000, -0.00600, -0.00360), Small_7 = Vector3.new(0.00000, -0.00600, -0.00360), Small_8 = Vector3.new(0.00000, -0.00600, -0.00360), Small_9 = Vector3.new(0.00000, -0.00600, -0.00360) } -- the middle of every piece on the plate, studs (written by build.py)
local SET = { Big_0 = 1, Big_1 = 1, Big_2 = 1, Big_3 = 1, Big_4 = 1, Big_5 = 1, Big_6 = 1, Big_7 = 1, Big_8 = 1, Big_9 = 1, Big_A = 1, Big_B = 1, Big_C = 1, Big_D = 1, Big_E = 1, Big_K = 2, Big_L = 2, Big_M = 2, Big_N = 2, Big_P = 2, Big_Q = 2, Big_R = 2, Big_S = 2, Big_T = 2, Big_U = 2, Big_V = 2, Big_W = 2, Big_X = 2, Big_Y = 2, Big_Z = 2, Big_F = 3, Big_G = 3, Big_H = 3, Big_J = 3, Small_0 = 3, Small_1 = 3, Small_2 = 3, Small_3 = 3, Small_4 = 3, Small_5 = 3, Small_6 = 3, Small_7 = 3, Small_8 = 3, Small_9 = 3 } -- which set of pictures a piece uses; not listed = 3 (written by build.py)
local PAINT = { private = Color3.fromRGB(40, 41, 45), taxi = Color3.fromRGB(184, 18, 28) } -- (as in Plates.lua)
for i, q in PICS do
	assert(q.COLOR > 0 and q.NORMAL > 0 and q.ROUGH > 0, "PICS: fill in the three ids of set " .. i)
end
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
assert(all.Body2 and all.Fill, "ASSET is still version 4: put the id of PlatePieces5.glb there")
local span = b.Position - a.Position
local scale = span.Magnitude / 100 -- studs for one unit of the file (the file is ten times the real size)
local x = span.Unit
local y = Vector3.yAxis
local turn = CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y)) -- the file's axes in the place
local looks = {}
for i, q in PICS do
	local l = Instance.new("SurfaceAppearance")
	l.Name = "Pbr"
	l.AlphaMode = Enum.AlphaMode.Overlay -- (see-through shows the part's Color: black or red)
	l.ColorMap = "rbxassetid://" .. q.COLOR
	l.NormalMap = "rbxassetid://" .. q.NORMAL
	l.RoughnessMap = "rbxassetid://" .. q.ROUGH
	looks[i] = l
end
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
		looks[SET[name] or 3]:Clone().Parent = q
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
return n .. " pieces + BodyTaxi, scale " .. string.format("%.4f", scale) .. ", Body " .. tostring(kit.Body.Size) .. " (must be 1.074, 0.486, 0.193), turn " .. tostring(kit.Body:GetAttribute("Turn")) .. " | missing " .. table.concat(bad, ",") .. " | y up " .. tostring((c.Position - a.Position) / scale)
