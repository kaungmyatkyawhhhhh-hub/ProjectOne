--[[
	KabaAyePlaza (Studio, Edit; 26 Dec 2026): the raised flat round Kaba Aye Pagoda was dry grass; the satellite picture of
	2026 shows a pale tiled plaza. Changes only the terrain's material (no part, no triangle), inside a circle.
	Undo: the same loop with the two materials swapped.
]]
local T = workspace.Terrain
local C, R = Vector3.new(34620, 76, 17804), 116
for x = -R, R - 8, 8 do
	local h = math.floor(math.sqrt(R * R - (x + 4) * (x + 4)) / 4) * 4
	if h > 8 then
		local reg = Region3.new(Vector3.new(C.X + x, 72, C.Z - h), Vector3.new(C.X + x + 8, 84, C.Z + h)):ExpandToGrid(4)
		T:ReplaceMaterial(reg, 4, Enum.Material.Grass, Enum.Material.Pavement)
	end
	if x % 64 == 0 then
		task.wait()
	end
end
return "Kaba Aye plaza paved"
