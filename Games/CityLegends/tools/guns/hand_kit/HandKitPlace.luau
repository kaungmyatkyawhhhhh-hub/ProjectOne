-- HandKitPlace (26 Dec 2026): asset 93350133981005 (tools/guns/hand_kit/HandKit.glb) -> ReplicatedStorage.HandKit, one MeshPart per
-- piece, its pivot = the kit's own 0,0,0 with the front to +Z. Run in Edit, in your Studio turn; running it again replaces it.
-- Used by client/HandGames.lua (your hands) and server/Bank.lua (the vault door's lock, the cash carts).
local ASSET, TEX = 93350133981005, "rbxassetid://122340231991946"
local hold = game:GetService("InsertService"):LoadAsset(ASSET)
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
local RS = game:GetService("ReplicatedStorage")
local old = RS:FindFirstChild("HandKit")
if old then
	old:Destroy()
end
local kit = Instance.new("Folder")
kit.Name = "HandKit"
local PLASTIC, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local o = {}
for name, look in {
	Ring = { PLASTIC, 0.06 }, Wheel = { PLASTIC, 0.05 }, Lamp = { PLASTIC, 0.1 }, Pane = { PLASTIC, 0.25, 0.45 },
	Note1 = { PLASTIC }, Note2 = { PLASTIC }, Dye = { PLASTIC }, Bundle = { PLASTIC }, Heap = { PLASTIC }, Cart = { PLASTIC, 0.03 },
	Cctv = { PLASTIC, 0.05 }, CctvEye = { NEON }, CctvArm = { PLASTIC }, Cutter = { PLASTIC, 0.08 }, Gem = { PLASTIC, 0.12 },
} do
	local p = find(name):Clone()
	p:ClearAllChildren()
	p.Name, p.TextureID, p.Material, p.Reflectance, p.Transparency, p.Color = name, TEX, look[1], look[2] or 0, look[3] or 0, Color3.new(1, 1, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
	pcall(function()
		p.CollisionFidelity = Enum.CollisionFidelity.Box
	end)
	p.RenderFidelity = Enum.RenderFidelity.Precise -- (small and seen from close: Roblox's rougher copies made them eight-sided)
	p.PivotOffset = p.CFrame:ToObjectSpace(origin)
	p:PivotTo(CFrame.identity)
	if name == "Lamp" or name == "CctvEye" or name == "Gem" then -- (they change their colour: a mesh with a picture on it never does)
		p.TextureID, p.Reflectance = "", if name == "Gem" then 0.22 else 0
	end
	p.Parent = kit
	table.insert(o, string.format("%s %.2f %.2f %.2f", name, p.Size.X, p.Size.Y, p.Size.Z))
end
kit.Parent = RS
hold:Destroy()
return "HandKit: " .. #kit:GetChildren() .. " pieces\n" .. table.concat(o, "\n")
