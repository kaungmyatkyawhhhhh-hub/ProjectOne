-- WorkKitPlace2 (1 Jan 2027, second round): the uploaded tools/jobs/work_kit/WorkKit2.glb -> 13 more things INTO ReplicatedStorage.WorkKit
-- (WorkKitPlace.luau first). 1. Upload the glb as a Model, put its number into ASSET. 2. Run in Edit, in your Studio turn; again = replaces them.
-- Used by client/WorkStreet, WorkHotel, WorkWorld, WorkFlames and server/WorkWear (hats). Undo: delete these 13 from the folder.
local ASSET = 129942414855074
assert(ASSET ~= 0, "upload WorkKit2.glb first and put its asset number into ASSET")
local SLOT = { Cabinet = 0, Lever = 1, Wire = 2, Meter = 3, Cap = 4, HardHat = 5, FireHelmet = 6, BellCap = 7, Trolley = 8, Suitcase = 9, KeyTag = 10, IceBag = 11, Bottle = 12 }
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
local kit = assert(RS:FindFirstChild("WorkKit"), "no WorkKit: run WorkKitPlace.luau first")
local o = {}
for name, slot in SLOT do
	local p = find(name):Clone()
	p:ClearAllChildren()
	p.CFrame = (origin * CFrame.new(slot * 14, 0, 0)):ToObjectSpace(p.CFrame) -- (its place in the kit; the kit's own 0,0,0 = the foot)
	p.Name, p.TextureID, p.Material, p.Color = name, "", Enum.Material.SmoothPlastic, Color3.new(1, 1, 1)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, name == "Trolley" or name == "Suitcase"
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise -- (small, seen from close)
	local old = kit:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	p.Parent = kit
	table.insert(o, string.format("%s %.2f %.2f %.2f", name, p.Size.X, p.Size.Y, p.Size.Z))
end
hold:Destroy()
return "WorkKit: " .. #kit:GetChildren() .. " pieces in the folder (must be 37)\n" .. table.concat(o, "\n")
