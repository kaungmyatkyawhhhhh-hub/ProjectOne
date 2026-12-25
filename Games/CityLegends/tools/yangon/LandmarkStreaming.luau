--[[
	LandmarkStreaming (26 Dec 2026): twelve landmarks (6,900+ parts) were ModelStreamingMode Persistent: in every phone's memory
	and drawn from anywhere in the city (from Shwedagon, 10,000 studs away: 80-170 draw calls, up to 350,000 triangles).
	Now they load near the player like every other landmark. Myanmar Centre and Sedona stand out over Inya Lake from beyond the
	streaming distance, so their tower shells (meshes over 200 studs high) stay always there, in a Persistent child model
	"FarVisible", the way Shwedagon does it. Run in Edit (safe to run twice).
]]
local L = workspace.Yangon1to1.Landmarks
local out = {}
for _, m in L:GetChildren() do
	if m:IsA("Model") and m.ModelStreamingMode == Enum.ModelStreamingMode.Persistent then
		local moved = 0
		if m.Name == "MyanmarCentre" or m.Name == "Sedona" then
			local far = m:FindFirstChild("FarVisible") or Instance.new("Model")
			far.Name = "FarVisible"
			far.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
			local tall = {}
			for _, p in m:GetDescendants() do
				if p:IsA("MeshPart") and p.Size.Y > 200 and p.Transparency < 1 then
					table.insert(tall, p)
				end
			end
			far.Parent = m
			for _, p in tall do
				p.Parent = far
				moved += 1
			end
		end
		for _, c in m:GetDescendants() do
			if c:IsA("Model") and c.Name ~= "FarVisible" and c.ModelStreamingMode == Enum.ModelStreamingMode.Persistent then
				c.ModelStreamingMode = Enum.ModelStreamingMode.Default
			end
		end
		m.ModelStreamingMode = Enum.ModelStreamingMode.Default
		m:SetAttribute("Streams26Dec", true)
		table.insert(out, m.Name .. " (" .. moved .. " kept far)")
	end
end
return #out .. " landmarks stream now: " .. table.concat(out, ", ")
