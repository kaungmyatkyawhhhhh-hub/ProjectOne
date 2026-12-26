-- GunKitPlace (26 Dec 2026): asset 87466817263060 (tools/guns/kit/GunKit.glb) -> ServerStorage.GunKit (two Tools, the crate,
-- the shutter) and ReplicatedStorage.GunKitClient (the cash bag). Run in Edit, in your Studio turn; running it again replaces both.
-- The import's turn and place come from the KitRef / KitRefX markers, as in tools/crime_kit/CrimeKitPlace.luau.
local ASSET = 87466817263060
local hold = game:GetService("InsertService"):LoadAsset(ASSET)
hold.Name = "GunKitHold"
hold.Parent = game:GetService("ServerStorage")
local function find(name)
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^(.-)_Node") == name or d.Name:match("([^%.]+)$") == name) then
			return d
		end
	end
	error("no part " .. name)
end
local a, b = find("KitRef"), find("KitRefX")
local d = b.Position - a.Position
assert(math.abs(d.Magnitude - 100) < 0.05, "scale is off: " .. d.Magnitude)
local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
local WHITE = Color3.new(1, 1, 1)
-- a copy, standing as in the kit (its own origin = the kit's 0,0,0)
local function part(name, material, reflect)
	local p = find(name):Clone()
	p:ClearAllChildren()
	p.Name, p.TextureID = name, ""
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, false, true
	p.Material, p.Color, p.Reflectance, p.Transparency = material, WHITE, reflect or 0, 0
	p.CFrame = origin:ToObjectSpace(p.CFrame)
	return p
end
local function folder(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end
local PLASTIC = Enum.Material.SmoothPlastic
local kit = folder(game:GetService("ServerStorage"), "GunKit")
local kitClient = folder(game:GetService("ReplicatedStorage"), "GunKitClient")
local late = {} -- { part, precise? }: these two stick only once the part is in the place

for id, o in { kite = { "Kite", Vector3.new(0, 0.56, -1.64) }, monsoon = { "Monsoon", Vector3.new(0, 0.547, -2.29) } } do
	local h = part(o[1], PLASTIC, 0.04)
	local at = h.CFrame
	h.Name = "Handle"
	h.CastShadow = true
	local muzzle = Instance.new("Attachment")
	muzzle.Name = "Muzzle"
	muzzle.CFrame = at:Inverse() * CFrame.new(o[2])
	muzzle.Parent = h
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Shadows, light.Enabled = Color3.fromRGB(255, 214, 140), 5, 14, false, false
	light.Parent = muzzle
	local f = part("Flash", Enum.Material.Neon)
	f.Color = Color3.fromRGB(255, 226, 160)
	if id == "monsoon" then
		f.Size *= 1.5
	end
	f.CFrame = CFrame.new(o[2]) * CFrame.new(0, 0, -f.Size.Z * 0.42)
	f.Transparency = 1
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = h, f, f
	f.Parent = h
	local tool = Instance.new("Tool")
	tool.Name, tool.RequiresHandle, tool.CanBeDropped, tool.ManualActivationOnly = id, true, false, true
	tool.Grip = at:Inverse() -- (the kit's origin is where the hand holds it)
	h.Parent = tool
	tool.Parent = kit
	table.insert(late, { h, true })
	table.insert(late, { f, true })
end

local crate = Instance.new("Model")
crate.Name = "Crate"
local box = part("Crate", PLASTIC)
box.Anchored, box.CanCollide, box.CanQuery, box.CastShadow = true, true, true, true
box.PivotOffset = box.CFrame:Inverse()
box.Parent = crate
crate.PrimaryPart = box
-- one of each lies on the foam, on its side
for name, cf in { Kite = CFrame.new(-1.45, 1.6, -0.35) * CFrame.Angles(0, math.rad(-76), 0) * CFrame.Angles(0, 0, math.rad(90)), Monsoon = CFrame.new(1.35, 1.62, 0.32) * CFrame.Angles(0, math.rad(82), 0) * CFrame.Angles(0, 0, math.rad(-90)) } do
	local p = part(name, PLASTIC, 0.04)
	p.Anchored = true
	p.CFrame = cf * p.CFrame
	p.Parent = crate
	table.insert(late, { p, false })
end
crate.Parent = kit
table.insert(late, { box, false })
local shutter = part("Shutter", PLASTIC, 0.03)
shutter.Anchored = true
shutter.CastShadow = true
shutter.Parent = kit
table.insert(late, { shutter, true })
local bag = part("Bag", Enum.Material.Fabric)
bag.Anchored = true
bag.Size *= 1.7 -- (seen from a car at 60 mph)
bag.Parent = kitClient
table.insert(late, { bag, false })
for _, l in late do
	l[1].CollisionFidelity = Enum.CollisionFidelity.Box
	l[1].RenderFidelity = if l[2] then Enum.RenderFidelity.Precise else Enum.RenderFidelity.Automatic
end
hold:Destroy()
local out = {}
for _, l in late do
	table.insert(out, l[1]:GetFullName() .. " " .. tostring(l[1].Size) .. " " .. l[1].RenderFidelity.Name .. " " .. l[1].CollisionFidelity.Name)
end
return table.concat(out, "\n")
