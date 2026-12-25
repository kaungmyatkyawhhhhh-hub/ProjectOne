--[[
	BarrierLook (26 Dec 2026): the merged road meshes put downtown's white concrete median barrier with its railing into the
	GRASS mesh of the cell (RMeshMG): the wall and the rail wore grass. In the cells where RMeshMG is nearly all barrier
	(wall area about 5x the flat area) it becomes bare concrete. Real grass medians (22x17, 22x18, 23x17-19, 23x29) stay.
	Run in Edit. Undo: RUN = "undo". Run again after a new road bake.
]]
local RUN = "apply"
local n = 0
for _, cell in { "22x19", "22x29", "22x30", "23x30", "24x30", "25x30" } do
	local c = workspace.Yangon1to1.Roads.Meshes:FindFirstChild("Cell_" .. cell)
	local m = c and c:FindFirstChild("RMeshMG")
	if m then
		m.Material = if RUN == "undo" then Enum.Material.Grass else Enum.Material.Concrete
		m.MaterialVariant = if RUN == "undo" then "" else "YgnConcreteBare"
		m.Color = if RUN == "undo" then Color3.fromRGB(84, 116, 58) else Color3.fromRGB(206, 205, 198)
		n += 1
	end
end
return RUN .. ": " .. n .. " cells"
