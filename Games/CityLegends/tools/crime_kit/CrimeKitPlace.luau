-- CrimeKitPlace: turns the two imported .glb models into the plain Models the game uses.
-- Insert the assets first (ids.json) as ServerStorage.CrimeKitHold_LightBar and ServerStorage.CrimeKitHold_Lockup.
-- Import yaw and place come from the KitRef / KitRefX markers (skill 4c). Run in Edit, under the studio lock.
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local WHITE = Color3.new(1, 1, 1)
-- name = { material, colour, reflectance }
local LOOK = {
	LightBar = {
		Base = { Enum.Material.SmoothPlastic, Color3.fromRGB(176, 176, 178), 0.02 },
		Red = { Enum.Material.SmoothPlastic, Color3.fromRGB(226, 44, 40), 0.03 },
		Blue = { Enum.Material.SmoothPlastic, Color3.fromRGB(44, 104, 232), 0.03 },
	},
	Lockup = {
		Walls = { Enum.Material.SmoothPlastic, WHITE },
		Floor = { Enum.Material.SmoothPlastic, Color3.fromRGB(255, 253, 250) },
		Ceiling = { Enum.Material.SmoothPlastic, WHITE },
		Bars = { Enum.Material.SmoothPlastic, WHITE, 0.03 },
		Wood = { Enum.Material.Wood, WHITE },
		Props = { Enum.Material.SmoothPlastic, WHITE },
		BackDoor = { Enum.Material.SmoothPlastic, WHITE, 0.03 },
		Lamp = { Enum.Material.SmoothPlastic, Color3.fromRGB(120, 22, 20) },
		Tubes = { Enum.Material.Neon, Color3.fromRGB(190, 200, 204) },
		Outside = { Enum.Material.Neon, Color3.fromRGB(165, 160, 160) },
	},
}

local function find(hold, name)
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name == name or d.Name:match("^(.-)_Node") == name or d.Name:match("([^%.]+)$") == name) then return d end
	end
	error("no part " .. name .. " in " .. hold.Name)
end

local function parts(which, folder)
	local hold = SS:FindFirstChild("CrimeKitHold_" .. which)
	assert(hold, "insert the asset first")
	local a, b = find(hold, "KitRef"), find(hold, "KitRefX")
	local d = b.Position - a.Position
	assert(math.abs(d.Magnitude - 100) < 0.05, "scale is off: " .. d.Magnitude)
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30, 0)
	local old = folder:FindFirstChild(which)
	if old then old:Destroy() end
	local m = Instance.new("Model")
	m.Name = which
	for name, look in LOOK[which] do
		local p = find(hold, name):Clone()
		p:ClearAllChildren()
		p.Name = name
		p.TextureID = ""
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Color, p.Reflectance, p.Transparency = look[1], look[2], look[3] or 0, 0
		p.CFrame = origin:ToObjectSpace(p.CFrame)
		p.Parent = m
	end
	m.WorldPivot = CFrame.identity
	m.Parent = folder
	for _, p in m:GetChildren() do -- these two stick only once the part is in the place
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = which == "Lockup" and Enum.RenderFidelity.Precise or Enum.RenderFidelity.Automatic
		task.wait()
	end
	return m
end

local function folder(parent)
	local f = parent:FindFirstChild("CrimeKit") or Instance.new("Folder")
	f.Name = "CrimeKit"
	f.Parent = parent
	return f
end

local M = {}
function M.lightbar() return parts("LightBar", folder(RS)) end

function M.lockup()
	local m = parts("Lockup", folder(SS))
	local c = Instance.new("Folder")
	c.Name = "Collide"
	local function box(name, lo, hi, query)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = name, hi - lo, CFrame.new((lo + hi) / 2)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, true, query == true, false, false, 1
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = c
	end
	local v = Vector3.new
	box("Floor", v(-21, -1, -19), v(21, 0, 16), true)
	box("Ceiling", v(-21, 12, -19), v(21, 13, 16))
	box("WallLeft", v(-21, 0, -19), v(-20, 12, 14)) -- -X, window side
	box("WallRight", v(20, 0, -19), v(21, 12, 14)) -- +X, bench side
	box("WallFront", v(-20, 0, -19), v(20, 12, -18)) -- -Z, the corridor's back wall
	box("WallBackA", v(-20, 0, 13), v(-2.5, 12, 14)) -- +Z in three pieces round the door
	box("WallBackB", v(2.5, 0, 13), v(20, 12, 14))
	box("WallBackTop", v(-2.5, 8, 13), v(2.5, 12, 14))
	box("DoorBlock", v(-2.5, 0, 13), v(2.5, 8, 14)) -- the closed door
	box("BarsLine", v(-20, 0, -13.25), v(20, 12, -12.75))
	box("Bench", v(17.86, 0, -8), v(20, 1.62, 8))
	box("PotStand", v(-20, 0, -5), v(-17.6, 1.85, 0.8))
	c.Parent = m
	-- Shade: solid boxes round the outside. The meshes cast no shadow, so without these the sun and the sky's light
	-- fall straight through the room (washed out at noon). They also stop the camera just outside the walls.
	local shade = Instance.new("Folder")
	shade.Name = "Shade"
	for _, s in {
		{ "Top", v(-23.2, 13.2, -21), v(23, 15.2, 18.2) }, { "Bottom", v(-23.2, -3.2, -21), v(23, -1.2, 18.2) },
		{ "Left", v(-23.2, -1.2, -21), v(-21.2, 13.2, 18.2) }, { "Right", v(21.2, -1.2, -21), v(23, 13.2, 18.2) },
		{ "Front", v(-21.2, -1.2, -21), v(21.2, 13.2, -19.2) },
		{ "BackA", v(-21.2, -1.2, 14.2), v(-2.8, 13.2, 18.2) }, { "BackB", v(2.8, -1.2, 14.2), v(21.2, 13.2, 18.2) },
		{ "BackDoorTop", v(-2.8, 8.3, 14.2), v(2.8, 13.2, 18.2) }, { "BackDoorEnd", v(-2.8, -1.2, 16.2), v(2.8, 8.3, 18.2) },
	} do
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = s[1], s[3] - s[2], CFrame.new((s[2] + s[3]) / 2)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, true, true, false, true
		p.Material, p.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(120, 118, 112)
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = shade
	end
	shade.Parent = m
	local function mark(name, pos)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = name, v(1, 1, 1), CFrame.lookAt(pos, pos + v(0, 0, 1)) -- facing the back door
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Parent = m
	end
	-- on the floor (the marker's bottom sits on it), clear of the bench, the pots and the door
	for i, q in { { -11, -7 }, { 0, -8.5 }, { 11, -7 }, { -9, 3 }, { 1, 0.5 }, { 11, 4 } } do mark("Spawn" .. i, v(q[1], 0.5, q[2])) end
	mark("DoorSpot", v(0, 3, 11))
	-- the two lights hang under the tube lamps
	local tubes = m.Tubes
	for i, x in { -9, 9 } do
		local a = Instance.new("Attachment")
		a.Name = "TubeLight" .. i
		a.Parent = tubes
		a.WorldPosition = v(x, 9.6, 0)
		local l = Instance.new("PointLight")
		l.Name, l.Color, l.Brightness, l.Range, l.Shadows = "Light", Color3.fromRGB(238, 242, 255), 0.42, 26, false
		l.Parent = a
	end
	return m
end

function M.report(m)
	local out, tris = {}, 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local s, q = p.Size, p.Position
			table.insert(out, ("%s %s  size %.2f %.2f %.2f  at %.2f %.2f %.2f%s"):format(p.ClassName, p.Name, s.X, s.Y, s.Z, q.X, q.Y, q.Z, p:IsA("MeshPart") and (" " .. p.CollisionFidelity.Name .. " " .. p.RenderFidelity.Name) or ""))
		elseif not p:IsA("Attachment") and not p:IsA("Light") and not p:IsA("Folder") then
			table.insert(out, "OTHER " .. p.ClassName .. " " .. p:GetFullName())
		end
	end
	return table.concat(out, "\n")
end
return M
