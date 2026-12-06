-- NOTE (6 Dec, after use): this is the FIRST pass only. It moved stacks inward (cheapest) and floated them; the
-- shipped version (v2735) instead (1) merges stacks on one post line, (2) moves them OUTWARD from the machine's centre to
-- the frame's outer face found by rays, biggest plate first, (3) adds / re-sizes a peg through every hub, (4) checks
-- plates and pegs by hand-made math (plates are CanQuery off). Plate trees were laid out by hand. See Decisions 6 Dec 09:30.
-- GYM ARC: restack the static storage plates so no plate cuts into a post, step, base or the floor
-- (6 Dec 2026, owner screenshot "these are overlapping": the Flat Bench's 45/25/10 sat inside its upright and sank
-- into the floor; 241 of 380 static plates clashed with something). Run in Studio Edit (execute_luau). DRY = true only reports.
-- Per peg group (plates of one machine sharing a hub line): try small moves along the plate axis and UP (never down),
-- cheapest first, until every plate's disc is clear; then make sure a peg runs from the frame behind the stack through
-- every hub (extend the existing Horn, or add a StoragePeg in the Horn's look).
local DRY = (...) ~= "apply"
local pm = game.ReplicatedStorage.GymAssets.PlateMeshes
local ids = {}
for _, m in pm:GetChildren() do if m:IsA("MeshPart") then ids[m.MeshId] = true end end

local function isPlateBody(q) return q:IsA("MeshPart") and ids[q.MeshId] == true end

-- the plate disc (centre cf, axis = cf.RightVector, thickness t, radius r) against part q
local function hits(cf: CFrame, t: number, r: number, q: BasePart): boolean
	local rel = cf:ToObjectSpace(q.CFrame)
	local hs = q.Size / 2
	local R, U, L = rel.RightVector * hs.X, rel.UpVector * hs.Y, rel.LookVector * hs.Z
	local ex = Vector3.new(math.abs(R.X) + math.abs(U.X) + math.abs(L.X), math.abs(R.Y) + math.abs(U.Y) + math.abs(L.Y), math.abs(R.Z) + math.abs(U.Z) + math.abs(L.Z))
	local p = rel.Position
	if math.abs(p.X) >= ex.X + t / 2 - 0.005 then return false end
	-- a thin peg / bar through the hub hole is the support, not a clash
	if math.abs(p.Y) < 0.2 and math.abs(p.Z) < 0.2 and ex.Y < 0.16 and ex.Z < 0.16 then return false end
	local ny, nz = math.max(0, math.abs(p.Y) - ex.Y), math.max(0, math.abs(p.Z) - ex.Z)
	return math.sqrt(ny * ny + nz * nz) < r - 0.01
end

local params = OverlapParams.new()
local function clear(cf, t, r, skip): (boolean, string?)
	for _, q in workspace:GetPartBoundsInBox(cf, Vector3.new(t, 2 * r, 2 * r), params) do
		if not skip[q] and q.Transparency < 0.95 and not (isPlateBody(q) and skip[q.Parent]) and hits(cf, t, r, q) then
			return false, q.Name
		end
	end
	return true
end

-- groups
local groups = {}
for _, d in workspace:GetDescendants() do
	if isPlateBody(d) and d.Parent:IsA("Model") and d.Parent.Name:match("^Plate%d") then
		local model = d.Parent
		local owner = model.Parent
		local a = d.CFrame.RightVector
		local key = owner:GetFullName() .. "#" .. tostring(model:GetAttribute("Peg") or string.format("%.1f,%.1f", d.Position.X, d.Position.Y))
		groups[key] = groups[key] or { owner = owner, plates = {} }
		table.insert(groups[key].plates, { model = model, body = d })
	end
end

local stats = { groups = 0, clean = 0, moved = 0, failed = 0, pegs = 0, extended = 0 }
local report = {}
local gi = 0
for key, g in groups do
	gi += 1
	if gi % 10 == 0 then task.wait() end
	stats.groups += 1
	local skip = {}
	for _, p in g.plates do skip[p.model] = true; skip[p.body] = true end
	local function groupClear(dx, dy): (boolean, string?)
		for _, p in g.plates do
			local cf = p.body.CFrame
			local moved = cf + cf.RightVector * dx + Vector3.new(0, dy, 0)
			local ok, by = clear(moved, p.body.Size.X, p.body.Size.Y / 2, skip)
			if not ok then return false, by end
		end
		return true
	end
	local ok0, by0 = groupClear(0, 0)
	if ok0 then
		stats.clean += 1
	else
		local cands = {}
		for i = -30, 30 do for j = 0, 20 do table.insert(cands, { i * 0.1, j * 0.1, math.abs(i * 0.1) + 1.5 * j * 0.1 }) end end
		table.sort(cands, function(x, y) return x[3] < y[3] end)
		local found
		for n, c in cands do
			if n % 200 == 0 then task.wait() end
			if groupClear(c[1], c[2]) then found = c break end
		end
		if found then
			stats.moved += 1
			table.insert(report, string.format("%s: was hitting %s -> move %.1f along axis, up %.1f", key, tostring(by0), found[1], found[2]))
			if not DRY then
				for _, p in g.plates do
					local cf = p.model:GetPivot()
					p.model:PivotTo(cf + p.body.CFrame.RightVector * found[1] + Vector3.new(0, found[2], 0))
					p.model:SetAttribute("Restacked6Dec", true)
				end
			end
		else
			stats.failed += 1
			table.insert(report, key .. ": NO clear spot (hits " .. tostring(by0) .. ")")
		end
	end
end
table.insert(report, 1, string.format("%s groups=%d clean=%d moved=%d failed=%d", if DRY then "DRY" else "APPLIED", stats.groups, stats.clean, stats.moved, stats.failed))
return table.concat(report, "\n")
