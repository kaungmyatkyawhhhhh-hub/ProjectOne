-- floor_outlines.luau (9 Dec 2026, clean-vibey): a thin glowing outline on the floor round each machine's zone in the
-- Starter Gym (+ back hall), like Winter Arc's white/yellow floor frames. Run in the Edit datamodel. Builds
-- Workspace.Gym.StarterGym.CleanVibey.FloorOutlines (re-run = rebuilt). Never moves a machine or any owner piece.
-- Strips: 0.2 wide, 0.06 tall, sitting ON the floor (their bottom on the floor top: no shared visible face, no flicker),
-- matte brushed-gold Metal (no Neon), no collide / query / touch / shadow. A strip that would cut into
-- another part is pushed out up to 3 times, else left out (logged).
local MODE = "BUILD" -- "BUILD" | "REMOVE"
local BOX = { x0 = -46, x1 = 45, z0 = -126, z1 = 14 } -- the Starter Gym + back hall (GymMoodClient's box)
local PAD, W, H = 1.4, 0.2, 0.06
-- (owner 9 Dec: "not a copycat") NOT their glowing neon frames: a matte brushed-gold metal inlay, our brand gold, like the
-- metal floor trims of a premium gym. It catches the light; it does not glow.
local COLOR = Color3.fromRGB(184, 145, 63)
local MATERIAL = Enum.Material.Metal

local gym = workspace.Gym.StarterGym
local old = gym:FindFirstChild("CleanVibey") and gym.CleanVibey:FindFirstChild("FloorOutlines")
if old then old:Destroy() end
if MODE == "REMOVE" then return "removed" end
local root = gym:FindFirstChild("CleanVibey") or Instance.new("Folder")
root.Name = "CleanVibey"
root:SetAttribute("By", "clean-vibey worker 9 Dec (not owner layout)")
root.Parent = gym
local folder = Instance.new("Folder")
folder.Name = "FloorOutlines"

-- 1. machine rects (world XZ; the machines stand at 0/90/180/270)
local rects = {}
local machines = {}
for _, d in ipairs(workspace.Gym:GetDescendants()) do
	if d:IsA("Model") and (d:GetAttribute("MachineId") or d:GetAttribute("Machine") or d:GetAttribute("Exercise")) then
		local cf, size = d:GetBoundingBox()
		local p = cf.Position
		if p.X > BOX.x0 and p.X < BOX.x1 and p.Z > BOX.z0 and p.Z < BOX.z1 then
			local half = (cf - cf.Position):VectorToWorldSpace(size / 2)
			local hx, hz = math.abs(half.X), math.abs(half.Z)
			table.insert(rects, { x0 = p.X - hx - PAD, x1 = p.X + hx + PAD, z0 = p.Z - hz - PAD, z1 = p.Z + hz + PAD, names = { d.Name } })
			table.insert(machines, d)
		end
	end
end
-- 2. merge rects that touch (dumbbell spots, twin benches) into one frame
local merged = true
while merged do
	merged = false
	for i = 1, #rects do
		for j = i + 1, #rects do
			local a, b = rects[i], rects[j]
			if a.x0 <= b.x1 + 0.6 and b.x0 <= a.x1 + 0.6 and a.z0 <= b.z1 + 0.6 and b.z0 <= a.z1 + 0.6 then
				a.x0, a.x1, a.z0, a.z1 = math.min(a.x0, b.x0), math.max(a.x1, b.x1), math.min(a.z0, b.z0), math.max(a.z1, b.z1)
				for _, n in ipairs(b.names) do table.insert(a.names, n) end
				table.remove(rects, j)
				merged = true
				break
			end
		end
		if merged then break end
	end
end

-- 3. strips
local ignore = { folder }
for _, m in ipairs(machines) do table.insert(ignore, m) end
for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = ignore
local function groundAt(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 12, z), Vector3.new(0, -16, 0), rayParams)
	return hit and hit.Position.Y, hit and hit.Instance
end
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.FilterDescendantsInstances = ignore
local function blocked(cf, size, floorPart)
	for _, p in ipairs(workspace:GetPartBoundsInBox(cf, size, overlap)) do
		if p ~= floorPart and p.Transparency < 0.95 and not p:IsDescendantOf(folder) then return p end
	end
	return nil
end
local log, made = {}, 0
local function strip(name, x0, z0, x1, z1)
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	local y, floorPart = groundAt(cx, cz)
	if not y then table.insert(log, name .. ": no floor") return end
	local y0 = groundAt(x0, z0) local y1 = groundAt(x1, z1)
	if not (y0 and y1) or math.abs(y0 - y) > 0.05 or math.abs(y1 - y) > 0.05 then table.insert(log, name .. ": floor not flat, left out") return end
	local size = Vector3.new(math.max(math.abs(x1 - x0), W), H, math.max(math.abs(z1 - z0), W))
	local cf = CFrame.new(cx, y + H / 2, cz)
	-- (the box test is a hair smaller, so the floor the strip rests on is not "in" it)
	local hit = blocked(cf + Vector3.new(0, 0.01, 0), size - Vector3.new(0.02, 0.03, 0.02), floorPart)
	if hit then table.insert(log, name .. ": cuts " .. hit:GetFullName()) return false end
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material = MATERIAL
	part.Color = COLOR
	part.Size = size
	part.CFrame = cf
	part:SetAttribute("Floating", nil)
	part.Parent = folder
	made += 1
	return true
end
for i, r in ipairs(rects) do
	local tag = "Outline_" .. i .. "_" .. r.names[1]
	for push = 0, 3 do
		local e = push * 0.5
		local x0, x1, z0, z1 = r.x0 - e, r.x1 + e, r.z0 - e, r.z1 + e
		local before = made
		local okN = strip(tag .. "_N", x0, z0, x1, z0 + W)
		local okS = strip(tag .. "_S", x0, z1 - W, x1, z1)
		local okW = strip(tag .. "_W", x0, z0 + W, x0 + W, z1 - W)
		local okE = strip(tag .. "_E", x1 - W, z0 + W, x1, z1 - W)
		if okN ~= false and okS ~= false and okW ~= false and okE ~= false then break end
		-- something was in the way: take this try's strips back and push the frame out
		for _, c in ipairs(folder:GetChildren()) do if string.sub(c.Name, 1, #tag) == tag then c:Destroy() end end
		made = before
		if push == 3 then table.insert(log, tag .. ": left out (blocked at every push)") end
	end
end
folder.Parent = root
return string.format("frames %d, strips %d\n%s", #rects, made, table.concat(log, "\n"))
