-- builds ReplicatedStorage.WorkKit.Outfit37 (six MeshParts) from the uploaded model; once, in Edit
local A = game:GetService("AssetService")
local kit = game.ReplicatedStorage.WorkKit
local old = kit:FindFirstChild("Outfit37") if old then old:Destroy() end
local m = game:GetService("InsertService"):LoadAsset(113926414178059)
local f = Instance.new("Folder") f.Name = "Outfit37"
for _, d in m:GetDescendants() do
	if d:IsA("MeshPart") then
		local p = A:CreateMeshPartAsync(Content.fromUri(d.MeshId), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic })
		p.Name, p.Size, p.CFrame = d.Name, d.Size, CFrame.new()
		p.Material, p.Color, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1), true, false, false, false
		p.TextureID = "rbxassetid://106068850921042"
		local s = Instance.new("SurfaceAppearance")
		s.AlphaMode = Enum.AlphaMode.Opaque
		s.ColorMapContent = Content.fromUri("rbxassetid://106068850921042")
		s.NormalMapContent = Content.fromUri("rbxassetid://73868375372478")
		s.RoughnessMapContent = Content.fromUri("rbxassetid://108943811551446")
		s.Parent = p
		game:GetService("CollectionService"):AddTag(s, "Bumps")
		p.Parent = f
	end
end
m:Destroy() f.Parent = kit
return #f:GetChildren()
