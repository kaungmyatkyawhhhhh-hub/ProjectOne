--!strict
-- CalmBoxes (1 Jan 2027, outside judge): boxes in ReplicatedStorage.YgnKit.Calm where a drawing script leaves something out.
-- A box carries an attribute with what is left out: "Wear" (RoadWear's stains) or "Wires" (YangonRoadside's cables).
-- Set by tools/yangon/JudgeFix31.luau. No folder = nothing is left out.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CalmBoxes = {}

function CalmBoxes.has(p: Vector3, what: string): boolean
	local kit = ReplicatedStorage:FindFirstChild("YgnKit")
	local folder = kit and kit:FindFirstChild("Calm")
	if not folder then
		return false
	end
	for _, b in folder:GetChildren() do
		if b:IsA("BasePart") and b:GetAttribute(what) then
			local q, h = b.CFrame:PointToObjectSpace(p), b.Size / 2
			if math.abs(q.X) < h.X and math.abs(q.Y) < h.Y and math.abs(q.Z) < h.Z then
				return true
			end
		end
	end
	return false
end

return CalmBoxes
