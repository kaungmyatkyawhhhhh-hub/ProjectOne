--!nocheck
-- DrainSkirt (Edit, 1 Jan 2027): the prison's drain and its open channel have no drawn outer sides, and the grass beside them
-- lies up to 4 studs under their rim: from outside you looked under the wall into the channel. Four concrete slabs close it.
-- return { go, undo }. Again after a new Prison (PrisonPlace).
local M = {}
local function home() return workspace.Yangon1to1.Prison end
function M.undo()
	local f = home():FindFirstChild("DrainSkirt")
	if f then f:Destroy() end
	return f ~= nil
end
function M.go()
	M.undo()
	local F = require(game.ReplicatedStorage.Shared.PrisonData).Frame
	local look = home():FindFirstChild("DrainConcrete", true)
	local f = Instance.new("Folder")
	f.Name = "DrainSkirt"
	for i, b in { { -40.9, -5.9, 293.91, 294.4, -1.1 }, { -40.9, -5.9, 277.6, 278.09, -1.1 }, { -98, -41, 291.66, 292.1, -2.3 }, { -98, -41, 279.9, 280.34, -2.3 } } do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow = "Skirt" .. i, true, false, false
		p.Material, p.MaterialVariant, p.Color = look.Material, look.MaterialVariant, look.Color
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size = Vector3.new(b[2] - b[1], b[5] + 12, b[4] - b[3])
		p.CFrame = F * CFrame.new((b[1] + b[2]) / 2, (b[5] - 12) / 2, (b[3] + b[4]) / 2)
		p.Parent = f
	end
	f.Parent = home()
	return #f:GetChildren(), look.Material.Name, look.MaterialVariant, look:FindFirstChildOfClass("SurfaceAppearance") ~= nil
end
return M
