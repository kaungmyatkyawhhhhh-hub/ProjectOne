--[[
	CrateKit (Studio, Edit): puts the container of the crate opening into the place, once, after container.glb is uploaded
	(assetType Model, group 33151111, file imports/market/crate_container.glb). client/CrateArt must be installed first:
	its `box` table says how big each piece is and where it stands.
	Roblox's import turns every mesh half round its own middle (the back wall of `Inside` came to the front and closed the
	box): the pieces stay like that here, client/CrateOpening turns them back when it builds the stage.
	Run it in the command bar or with execute_luau. It makes ReplicatedStorage.CrateKit (9 MeshParts, 2,853
	triangles) and prints a line for each piece; "OK 9 of 9" = done. Running it again replaces the folder.
]]
local ID = 130283382522250 -- the Model (v2, 24 Dec 2026: the doors' inner side has bends and a seal)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local art = game:GetService("StarterPlayer"):FindFirstChild("CrateArt", true)
assert(ID ~= 0, "CrateKit: set ID first")
assert(art, "CrateKit: install client/CrateArt first")
art = require(art:Clone())
assert(art.box, "CrateKit: client/CrateArt is the old one")

local model = game:GetService("InsertService"):LoadAsset(ID)
local found = {}
for _, d in model:GetDescendants() do
	if d:IsA("MeshPart") then
		for name in art.box do
			if d.Name == name or d.Name == name .. "_Node" or (d.Parent and d.Parent.Name == name .. "_Node") then
				found[name] = d
			end
		end
	end
end
local kit = Instance.new("Folder")
kit.Name = art.kit
local n, all = 0, 0
for name, b in art.box do
	all += 1
	local src = found[name]
	if not src then
		warn("CrateKit: no piece " .. name)
		continue
	end
	local p = src:Clone()
	p:ClearAllChildren()
	p.Name = name
	-- (the ground is a flat sheet: its own thickness stays)
	p.Size = Vector3.new(b[4], if name == "Ground" then p.Size.Y else b[5], b[6])
	p.CFrame = CFrame.new(b[1], b[2], b[3])
	p.Color = Color3.new(1, 1, 1)
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = kit
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	n += 1
	print("CrateKit", name, p.Size, p.MeshId)
end
model:Destroy()
local old = ReplicatedStorage:FindFirstChild(art.kit)
if old then
	old:Destroy()
end
kit.Parent = ReplicatedStorage
print(("CrateKit: %s %d of %d"):format(if n == all then "OK" else "NOT COMPLETE", n, all))
