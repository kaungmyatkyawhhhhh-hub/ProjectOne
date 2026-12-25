--[[
	GroundEdge (26 Dec 2026): grey jagged ground stuck out beside the pavements ("concrete" terrain cells that touch grass;
	the smooth terrain lifts them over the lawn). TOP concrete cells that touch grass turn to grass, two cells wide, in
	every 256-stud tile that has a road. Heights stay. Run in Edit ONCE (each run goes two cells further). About 5 minutes;
	progress in _G.edgeState. Undo: the save before it (2863).
]]
local T, M = workspace.Terrain, Enum.Material
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local function edge(x0: number, z0: number, size: number): number
	local r = Region3.new(Vector3.new(x0 - 4, 0, z0 - 4), Vector3.new(x0 + size + 4, 96, z0 + size + 4)):ExpandToGrid(4)
	local m, occ = T:ReadVoxels(r, 4)
	local s = m.Size
	local total = 0
	for _ = 1, 2 do
		local hit = {}
		for x = 2, s.X - 1 do
			for z = 2, s.Z - 1 do
				for y = s.Y - 1, 1, -1 do
					if occ[x][y][z] > 0 and m[x][y][z] ~= M.Air and m[x][y][z] ~= M.Water then
						if m[x][y][z] == M.Concrete then
							for _, d in N4 do
								local a, b = x + d[1], z + d[2]
								if (m[a][y][b] == M.Grass and occ[a][y][b] > 0) or (m[a][y + 1][b] == M.Grass and occ[a][y + 1][b] > 0) then
									table.insert(hit, { x, y, z })
									break
								end
							end
						end
						break
					end
				end
			end
		end
		for _, h in hit do
			m[h[1]][h[2]][h[3]] = M.Grass
			if h[2] > 1 and m[h[1]][h[2] - 1][h[3]] == M.Concrete then
				m[h[1]][h[2] - 1][h[3]] = M.Grass
			end
		end
		total += #hit
		if #hit == 0 then
			break
		end
	end
	if total > 0 then
		T:WriteVoxels(r, 4, m, occ)
	end
	return total
end
local set, n = {}, 0
for _, p in workspace.Yangon1to1.Roads:GetDescendants() do
	if p:IsA("BasePart") and not p:IsA("MeshPart") then
		local x, z = p.CFrame.RightVector * p.Size.X / 2, p.CFrame.LookVector * p.Size.Z / 2
		for _, q in { p.Position, p.Position + x, p.Position - x, p.Position + z, p.Position - z } do
			for _, d in { { 24, 0 }, { -24, 0 }, { 0, 24 }, { 0, -24 } } do
				local a, b = math.floor((q.X + d[1]) / 256), math.floor((q.Z + d[2]) / 256)
				local k = a * 10000 + b
				if not set[k] then
					set[k] = { a * 256, b * 256 }
					n += 1
				end
			end
		end
	end
end
local st = { tiles = n, done = 0, cells = 0, err = nil }
_G.edgeState = st
task.spawn(function()
	local t0 = os.clock()
	for _, c in set do
		local ok, r = pcall(edge, c[1], c[2], 256)
		if ok then
			st.cells += r
		else
			st.err = tostring(r)
		end
		st.done += 1
		if os.clock() - t0 > 1.2 then
			task.wait()
			t0 = os.clock()
		end
	end
end)
return n .. " tiles started"
