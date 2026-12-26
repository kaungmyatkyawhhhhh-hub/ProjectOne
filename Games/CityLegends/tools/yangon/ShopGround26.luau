--[[ Concrete ground in front of shops (26 Dec 2026, owner: "so many things still look unrealistic"). Studio, Edit.
Our shops stood on lawn. In Yangon a shop has a concrete forecourt (photo survey of 16 Nov, part 1C). Only the ground's material changes:
no parts, no triangles, no height. The Concrete, Asphalt and Pavement grounds are drawn as jagged blocks that poke through pavements; Mud is
smooth. So Mud wears our own pavement picture (MaterialVariant YgnForecourt, override on Mud, ground colour 116,113,106), and
Driving/init.lua, PedSounds.lua and ConfigFeel's Surface table treat Mud as concrete.
	local G = <this text>()
	G.find()      every shop edge (flag 4) of the ordinary buildings, out of their data (YangonKitData): from the front, every 3 studs along
	              it, outwards to the first road or pavement box, at most FAR studs; 8 studs if there is none. ~9 minutes for the whole map
	G.fill(G.all) closes single gaps
	G.paint(G.all, Enum.Material.Mud)     ~5 minutes a million squares; undo = the same with Enum.Material.Grass
Done on 26 Dec: 74,443 shop edges, 3,003,282 squares of 4 studs, 2,606,590 changed. ]]
local T, RS = workspace.Terrain, game:GetService("ReplicatedStorage")
local G = { all = {}, FAR = 26, edges = 0 }
local FROM = { [Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true, [Enum.Material.Ground] = true, [Enum.Material.Concrete] = true }
function G.find()
	-- the decoder with its drawing step replaced by ours (a copy: the game's module stays as it is)
	local copy = RS.Shared.YangonKitData:Clone()
	local src, n = string.gsub(copy.Source, "building%(arch, floors, wall, flags, base, ring, edges, seed%)\r?\n", "KD.hook(arch, base, ring, edges)\n", 2)
	assert(n >= 1, "YangonKitData has changed")
	copy.Source = src
	copy.Parent = RS.Shared
	local KD = require(copy)
	copy:Destroy()
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { T, workspace.Yangon1to1.Roads.Collide }
	local keep = {}
	for _, b in RS.YgnKit.KeepOut:GetChildren() do if b:IsA("BasePart") then table.insert(keep, b) end end
	local last = os.clock()
	local function mark(x, z, y) local k = (x // 4) * 100000 + z // 4 if not G.all[k] then G.all[k] = y end end
	local function front(p, d)
		local h = workspace:Raycast(p + d * 3 + Vector3.new(0, 6, 0), Vector3.new(0, -26, 0), rp)
		if not h then return end
		local y, stop, way = h.Position.Y, 8, { { -2, h.Position.Y }, { 1, h.Position.Y } }
		for s = 3, G.FAR, 2 do
			local q = p + d * s
			local g = workspace:Raycast(Vector3.new(q.X, y + 4, q.Z), Vector3.new(0, -9, 0), rp)
			if not g then stop = math.min(stop, s - 2) break end
			table.insert(way, { s, y })
			if g.Instance ~= T then stop = s + 3 table.insert(way, { s + 2, y }) break end
			y = g.Position.Y
		end
		for _, w in way do if w[1] <= stop then mark(p.X + d.X * w[1], p.Z + d.Z * w[1], w[2]) end end
	end
	KD.hook = function(_, base, ring, edges)
		for i, e in edges do
			local flag = if type(e) == "table" then e.flags or e[1] else e
			if bit32.btest(flag, 4) then
				local a, b = ring[i], ring[i % #ring + 1]
				local ax, az, bx, bz = a.X or a[1], a.Z or a.Y or a[2], b.X or b[1], b.Z or b.Y or b[2]
				local len = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
				if len > 1 then
					local ux, uz = (bx - ax) / len, (bz - az) / len
					local mid, out = Vector3.new((ax + bx) / 2, base, (az + bz) / 2), Vector3.new(uz, 0, -ux)
					local inside = false
					for _, k in keep do local l = k.CFrame:PointToObjectSpace(mid) if math.abs(l.X) < k.Size.X / 2 and math.abs(l.Z) < k.Size.Z / 2 then inside = true break end end
					if not inside then
						G.edges += 1
						for s = 0, len, 3 do front(Vector3.new(ax + ux * s, base, az + uz * s), out) end
					end
				end
			end
		end
		if os.clock() - last > 0.1 then task.wait() last = os.clock() end
	end
	for _, f in RS.YgnKit:GetChildren() do
		if f.Name:match("^Data_P%d+$") then
			local meta = KD.meta(f)
			for _, v in f:GetChildren() do
				local i, j = v.Name:match("^(%-?%d+)_(%-?%d+)$")
				if i and v:IsA("StringValue") and string.byte(v.Value, 1) == 33 then pcall(KD.expand, v.Value, tonumber(i), tonumber(j), meta) end
			end
		end
	end
	return G.edges
end
function G.fill(cells)
	local add = 0
	for _ = 1, 2 do
		local new = {}
		for k, y in cells do for _, d in { 1, -1, 100000, -100000 } do
			local q = k + d
			if not cells[q] and not new[q] then
				local c = 0
				for _, e in { 1, -1, 100000, -100000 } do if cells[q + e] then c += 1 end end
				if c >= 3 then new[q] = y end
			end
		end end
		for k, y in new do cells[k] = y add += 1 end
		task.wait()
	end
	return add
end
function G.paint(cells, to)
	local n, i, back = 0, 0, to ~= Enum.Material.Mud
	for k, y in cells do
		local x, z, y0 = (k // 100000) * 4, (k % 100000) * 4, (y - 10) // 4 * 4
		local r = Region3.new(Vector3.new(x, y0, z), Vector3.new(x + 4, y0 + 20, z + 4))
		local m, o = T:ReadVoxels(r, 4)
		local ch
		for j = 1, 5 do
			local w = m[1][j][1]
			if o[1][j][1] > 0 and (if back then w == Enum.Material.Mud else FROM[w]) then m[1][j][1] = to ch = true end
		end
		if ch then T:WriteVoxels(r, 4, m, o) n += 1 end
		i += 1
		if i % 1500 == 0 then task.wait() end
	end
	return n
end
return G
