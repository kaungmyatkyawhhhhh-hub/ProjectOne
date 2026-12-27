--[[
	Opening-day balloon -> ReplicatedStorage.PedKit.OpeningBalloon (Studio, Edit; 27 Dec 2026). client/FirstCustomer clones it
	over the first drop. Model from make.py + build.py, uploaded as MODEL; two meshes, one picture set.
	Attribute Offset on each mesh = its middle seen from the rope's foot. Glow at night: tag FacadeNight + attribute Glow (WorldFx).
	Run again after a new upload: it replaces the one in the kit. Undo: delete PedKit.OpeningBalloon (the game runs without it).
]]
local MODEL, COLOR, NORMAL, GLOWMAP = 81582851891832, 86702132679744, 117610329989732, 100159318362243
local OFFSET = { Balloon = Vector3.new(0, 51.85, 0), Tether = Vector3.new(0, 27.393, 0) }
local GLOW = 1.15
local kit = game:GetService("ReplicatedStorage"):FindFirstChild("PedKit")
local src = game:GetService("InsertService"):LoadAsset(MODEL)
local m = Instance.new("Model")
m.Name = "OpeningBalloon"
local out = {}
for name, offset in OFFSET do
	local p = src:FindFirstChild(name, true)
	assert(p and p:IsA("MeshPart"), name .. " is not in the model")
	for _, c in p:GetChildren() do
		c:Destroy()
	end
	p.TextureID = ""
	p.Color, p.Material = Color3.new(1, 1, 1), Enum.Material.Fabric
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, name == "Balloon"
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise -- (seen from 800 studs: it must keep its shape)
	p.DoubleSided = false
	p.CFrame = CFrame.new(offset)
	p:SetAttribute("Offset", offset)
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMapContent = Content.fromUri("rbxassetid://" .. COLOR)
	sa.NormalMapContent = Content.fromUri("rbxassetid://" .. NORMAL)
	if name == "Balloon" then
		sa.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. GLOWMAP)
		sa.EmissiveTint = Color3.fromRGB(255, 233, 204)
		sa.EmissiveStrength = 0
		p:SetAttribute("Glow", GLOW)
		p:AddTag("FacadeNight")
	end
	sa.Parent = p
	p.Parent = m
	table.insert(out, string.format("%s size %.2f %.2f %.2f", name, p.Size.X, p.Size.Y, p.Size.Z))
end
src:Destroy()
local old = kit:FindFirstChild("OpeningBalloon")
if old then
	old:Destroy()
end
m.Parent = kit
return table.concat(out, "\n")
