-- WorkKitPlace (1 Jan 2027): the uploaded tools/jobs/work_kit/WorkKit.glb -> ReplicatedStorage.WorkKit, one MeshPart per thing, standing as
-- in the kit (front = -Z). 1. Upload the glb as a Model, put its number into ASSET. 2. Run in Edit, in your Studio turn; again = replaces it.
-- Its colours sit in the mesh's corners: no picture. Used by client/WorkPad (pictures), client/WorkWorld (world, hand), tools/yangon/CafeCentral33.
-- Undo: delete ReplicatedStorage.WorkKit (the jobs still run, without pictures).
local ASSET = 137815198638087
assert(ASSET ~= 0, "upload WorkKit.glb first and put its asset number into ASSET")
local SLOT = { CounterBody = 0, CounterTop = 1, CounterGear = 2, Glass = 3, Tea = 4, Coffee = 5, Milk = 6, Ice = 7, Lime = 8, Cake = 9, Fuse = 10, Nozzle = 11, Powder = 12, Mop = 13, Bin = 14, Litter1 = 15, Litter2 = 16, Litter3 = 17, Gum = 18, Spill = 19, Bowl = 20, Box = 21, Cone = 22, Scraper = 23 }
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
local kit = Instance.new("Folder")
kit.Name = "WorkKit"
local o = {}
for name, slot in SLOT do
	local p = find(name):Clone()
	p:ClearAllChildren()
	p.CFrame = (origin * CFrame.new(slot * 14, 0, 0)):ToObjectSpace(p.CFrame) -- (its place in the kit; the kit's own 0,0,0 = the foot)
	p.Name, p.TextureID, p.Material, p.Color = name, "", Enum.Material.SmoothPlastic, Color3.new(1, 1, 1)
	p.Reflectance = if name == "Glass" or name == "Spill" or name == "Ice" then 0.06 else 0
	p.Transparency = if name == "Spill" then 0.25 else 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, name:match("^Counter") ~= nil
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise -- (small, seen from close)
	p.Parent = kit
	table.insert(o, string.format("%s %.2f %.2f %.2f", name, p.Size.X, p.Size.Y, p.Size.Z))
end
local old = RS:FindFirstChild("WorkKit")
if old then
	old:Destroy()
end
kit.Parent = RS
hold:Destroy()
return "WorkKit: " .. #kit:GetChildren() .. " of 24 pieces\n" .. table.concat(o, "\n")
