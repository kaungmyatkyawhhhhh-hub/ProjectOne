--[[ LaneLife (Studio, Edit; 28 Dec 2026): patches, cracks, oil and dirt over the small concrete streets. One see-through copy of each
street mesh (RMeshRC -> RMeshRCL), 0.05 higher, one picture for all (lane_life.py). Tag LowHide: a weak phone does without.
return M.apply() / M.undo() ]]
local PIC = 81981861836856 -- imports/sync/roads/lane_life.png
local M = {}
function M.apply()
	M.undo()
	local n = 0
	for _, q in workspace.Yangon1to1.Roads.Meshes:GetDescendants() do
		if q:IsA("MeshPart") and string.match(q.Name, "^RMeshRC") and q.Name ~= "RMeshRCL" then
			local c = q:Clone()
			c:ClearAllChildren()
			c.Name, c.MaterialVariant, c.Material, c.Color = "RMeshRCL", "", Enum.Material.Concrete, Color3.new(1, 1, 1)
			c.Transparency, c.CastShadow = 0.02, false -- (0.02: at 0 Roblox draws a soft picture in hard steps)
			c.CanCollide, c.CanQuery, c.CanTouch = false, false, false
			c.CFrame = q.CFrame + Vector3.new(0, 0.05, 0)
			local sa = Instance.new("SurfaceAppearance")
			sa.AlphaMode = Enum.AlphaMode.Transparency
			sa.ColorMapContent = Content.fromAssetId(PIC)
			sa.Parent = c
			c:AddTag("LowHide")
			c.Parent = q.Parent
			n += 1
		end
	end
	return n .. " streets"
end
function M.undo()
	for _, q in workspace.Yangon1to1.Roads.Meshes:GetDescendants() do
		if q.Name == "RMeshRCL" then
			q:Destroy()
		end
	end
end
return M
