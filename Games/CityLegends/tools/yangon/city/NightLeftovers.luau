--[[
	NightLeftovers (Studio, Edit; 27 Dec 2026): lit windows that hang in the air. The lit windows of the ordinary houses are one
	mesh per map square (Yangon1to1.Buildings.Night.Cell_*.NWH). Where a house was taken away for a real building, its windows
	stayed: white boxes in front of The Central at night. This finds them all: a pane with nothing solid within REACH studs
	before or behind it.
	Reads only. local F = loadstring(...)()  F.start()  (works in the background)  F.say() -> what it found so far
	Cutting them out: F.cut(cellName) makes a new mesh, uploads it to the group and swaps it (hair-thin corner triangles keep the
	box, so size and place stay). F.back(cellName) = the old mesh again.
]]
local AS = game:GetService("AssetService")
local REACH = 2.5
local map = workspace.Yangon1to1
local night = map.Buildings.Night
local F = { rows = {}, done = false, i = 0, bad = {}, t0 = os.clock() }
_G.NIGHT = F

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { night, workspace.Terrain, workspace.CurrentCamera }

local function solid(c: Vector3, n: Vector3): boolean
	local a = workspace:Raycast(c + n * REACH, n * -2 * REACH, params) or workspace:Raycast(c - n * REACH, n * 2 * REACH, params)
	if a then
		return true
	end
	-- (inside a closed box no ray starts: ask for a part that holds the point)
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = params.FilterType, params.FilterDescendantsInstances
	return #workspace:GetPartBoundsInRadius(c, 0.6, op) > 0
end

function F.cell(folder: Instance)
	local part = folder:FindFirstChild("NWH")
	if not (part and part:IsA("MeshPart")) then
		return nil
	end
	local em = AS:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
	local s, cf = part.Size / part.MeshSize, part.CFrame
	local faces = em:GetFaces()
	local loose, where = {}, {}
	for k, f in faces do
		local v = em:GetFaceVertices(f)
		local a, b, c = cf * (em:GetPosition(v[1]) * s), cf * (em:GetPosition(v[2]) * s), cf * (em:GetPosition(v[3]) * s)
		local n = (b - a):Cross(c - a)
		if n.Magnitude > 1e-4 and not solid((a + b + c) / 3, n.Unit) then
			table.insert(loose, f)
			where[#where + 1] = (a + b + c) / 3
		end
		if k % 400 == 0 then
			task.wait()
		end
	end
	em:Destroy()
	return { name = folder.Name, faces = #faces, loose = loose, where = where }
end

function F.start()
	task.spawn(function()
		local cells = night:GetChildren()
		F.of = #cells
		for i, c in cells do
			local ok, r = pcall(F.cell, c)
			if not ok then
				table.insert(F.bad, c.Name .. " " .. tostring(r))
			elseif r then
				table.insert(F.rows, r)
			end
			F.i = i
			task.wait()
		end
		F.done = true
	end)
	return "going, " .. #night:GetChildren() .. " cells"
end

-- loose panes in groups of 40 studs: one line per group
function F.groups(r)
	local g = {}
	for _, p in r.where do
		local mine
		for _, o in g do
			if (o.at - p).Magnitude < 40 then
				mine = o
				break
			end
		end
		if mine then
			mine.n += 1
		else
			table.insert(g, { at = p, n = 1 })
		end
	end
	return g
end

function F.say(least: number?)
	local out, all, sum = {}, 0, 0
	for _, r in F.rows do
		all += r.faces
		sum += #r.loose
		if #r.loose >= (least or 1) then
			local s = {}
			for _, o in F.groups(r) do
				table.insert(s, string.format("%d at (%.0f, %.0f, %.0f)", o.n, o.at.X, o.at.Y, o.at.Z))
			end
			table.insert(out, string.format("%s: %d of %d loose: %s", r.name, #r.loose, r.faces, table.concat(s, "; ", 1, math.min(#s, 6))))
		end
	end
	return string.format("%d of %d cells%s, %d of %d triangles loose, %d failed %s\n", F.i, F.of or 0, if F.done then " DONE" else "", sum, all, #F.bad,
		F.bad[1] or "") .. table.concat(out, "\n")
end

return F
