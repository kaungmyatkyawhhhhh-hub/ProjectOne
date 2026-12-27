--[[
	Place.luau (Studio, Edit; 27 Dec 2026): puts the shop corner of The Central (central_corner_a.glb: the CB BANK glass
	building and the dark shop block) in the place of the plain boxes "units 1 to 4" of tools/yangon/TheCentral.luau.
	Set MODE, paste the whole text into Studio's Edit, read what it returns.

	  look  changes nothing: counts the old parts, lists everything that stands where the model comes, checks the ground
	  do    loads the model, checks it, builds it with its invisible walls, then parks the old parts in
	        ServerStorage.TheCentral_old.Corner27 (never deletes one). Refuses when an id is missing or a count is wrong.
	  undo  takes the new model out and puts every parked part back into its old folder. A parked part is only moved,
	        nothing on it is changed, so it comes back exactly. Undo this BEFORE TheCentral.luau is built again.

	Night: no loop of its own. WorldFx.lua switches the tags it knows already: FacadeNight + attribute Glow (the picture's
	glow), LampGlow (strips and letters: Neon at night, SmoothPlastic by day), LODLight + DayOff (the two lamps).

	NOT SEEN IN STUDIO. Check these first (paste one line at a time, Edit):
	 1 The old boxes are still there, 5 parts a unit, 24 units (expect 120 or more):
	     print(#workspace.Yangon1to1.Landmarks.TheCentral.Boulevard:GetChildren())
	 2 Nobody put this in before (expect nil nil):
	     print(workspace.Yangon1to1.Landmarks.TheCentral:FindFirstChild("Corner27"), game.ServerStorage:FindFirstChild("Corner27", true))
	 3 The map's landmarks still stream in the normal way (expect Default):
	     print(workspace.Yangon1to1.Landmarks.TheCentral.ModelStreamingMode)
	 4 The upload kept the six meshes with these names (corner_shell, strips, white, green, glass, red):
	     for _, d in game.InsertService:LoadAsset(MODEL_ID):GetDescendants() do if d:IsA("MeshPart") then print(d.Name, d.Parent.Name, d.Size) end end
	 5 The night switch still reads these tags (expect true true):
	     local s = game.StarterPlayer:FindFirstChild("WorldFx", true).Source print(s:find('"FacadeNight"') ~= nil, s:find('GetAttribute("Glow")', 1, true) ~= nil)
	 6 A SurfaceAppearance takes the glow picture (expect true):
	     print(pcall(function() local a = Instance.new("SurfaceAppearance") a.EmissiveMaskContent = Content.fromUri("rbxassetid://1") a.EmissiveStrength = 1 end))
	 7 The painted corner shadows (vertex colours) show together with a SurfaceAppearance, and GLOW is right: only a picture
	   says so. After "do", in a Play at night, stand the camera where the photo was taken (the line is at the end of the
	   "do" report) and hold it beside the owner's photo (refs_2026-11-27/IMG_0797).
]]
local MODE = "look" -- "look" | "do" | "undo"
local IDS = {
	model = 132451083245983, -- central_corner_a.glb, uploaded as a Model
	color = 127096889142673, -- central_corner_a_color.png   (Image ids, not Decal ids)
	normal = 125381880626520, -- central_corner_a_normal.png
	glow = 93630581591498, -- central_corner_a_glow.png
}
-- Units 8 and 9 stand back to back with 1 and 2, INSIDE the back half of the new bank. "leave" = they stay as they are:
-- unit 8 then sticks 9.7 studs out through the bank's north front and hides its far part. "park" = they are parked too:
-- the walking street behind then sees the bank's plain back wall instead of two shop fronts.
local BEHIND = "park" -- "leave" | "park"
-- The glow at night. The sheet is painted for 2.6 at exposure 0; the night's exposure is 0.75, so 2.6 / 2^0.75 = 1.55.
local GLOW = 1.55

local NAME = "Corner27"
local G, LIFT = 45.3, 1.3 -- the paving; the shop floor lies this much higher
local ZERO = Vector3.new(34999.5, G + LIFT, 25096.9) -- the model's x 1.4, y 0, z 0: the line between units 2 and 3
local EX, EY, UP = Vector3.new(-0.139, 0, 0.990).Unit, Vector3.new(0.990, 0, 0.139).Unit, Vector3.new(0, 1, 0)
-- the model's numbers: x along the street to the south, y into the building, z up from the shop floor

-- name, middle x y z, size x y z, look (all from the .glb of 27 Dec, 6,347 triangles)
local MESHES = {
	{ "corner_shell", 6.33, 26.1999, 16.3, 104.66, 68.3997, 37.4, "sheet" },
	{ "corner_green", 8.2, -8.2262, 0.0181, 97.6, 2.689, 2.6362, "sheet" },
	{ "corner_strips", -19.665, 26.7368, 24.8, 28.79, 48.1936, 17.36, "neon", Color3.fromRGB(255, 250, 186) },
	{ "corner_white", 11.2975, 9.7218, 10.7689, 94.685, 32.2636, 5.4022, "neon", Color3.fromRGB(250, 253, 255) },
	{ "corner_red", 8.0944, 3.14, 10.1056, 1.6484, 0.16, 2.0887, "neon", Color3.fromRGB(238, 30, 48) },
	{ "corner_glass", -15.9, 14.2168, 25.01, 34.6, 21.4336, 17.18, "glass", Color3.fromRGB(20, 22, 26) },
}
local SHADOW = "corner_shell" -- the only piece that casts one, as the old boxes did

-- invisible walls and floors: what it is, x from to, y from to, z from to
local SOLID = {
	{ "Bank", -25.2, 1.28, 3.5, 59.5, 0, 34 },
	{ "BankNorth", -33.2, -25.2, 11.5, 51.5, 0, 34 },
	{ "Pier", -33.55, -33.1, 24.93, 35.13, -2.4, 35 },
	{ "Shops", 1.4, 55.05, 4, 31, 0, 12.7 },
	{ "ShopsUpper", 1.4, 28.6, 0, 31, 12.75, 28.9 },
	{ "ShopsUpperTall", 28.6, 56.4, 0, 31, 12.75, 32.4 },
	{ "Pillar", 0.3, 3, 1.5, 4, 0, 12.7 },
	{ "Pillar", 26.1, 28.6, 1.5, 4, 0, 12.7 },
	{ "Pillar", 52.6, 55.1, 1.5, 4, 0, 12.7 },
	{ "Floor", -33.2, 56.4, -6.7, 4, -2.4, 0 },
	{ "FloorNorth", -46, -31.5, 7, 58, -2.4, 1.65 },
	{ "Plinth", -38, -31.5, 1.9, 7, -2.4, 1.65 },
	{ "Landing", -46, -33.2, 0, 3, -2.4, -0.35 },
	{ "Rail", -31.6, -18.2, -6.25, -5.95, 0, 2.7 },
	{ "Rail", 4, 26, -6.25, -5.95, 0, 2.7 },
	{ "Rail", 31, 55, -6.25, -5.95, 0, 2.7 },
	{ "Rail", -45.8, -34.4, -0.55, -0.25, -1.3, 2.7 },
	{ "Hedge", -40.6, 57, -9.3, -7.1, -1.3, 1.2 },
	{ "Pylon", -24.25, -22.95, -6.3, -5, 0, 13.5 },
	{ "Pylon", 1.15, 2.45, -6.3, -5, 0, 13.5 },
	{ "Pylon", 28.25, 29.55, -6.3, -5, 0, 13.5 },
	{ "Pylon", 56.41, 57.71, -6.5, -5.2, -1.3, 13.5 },
	{ "SignPost", -35.3, -33.6, -8, -6, -1.3, 10.6 },
}
local ROUND = { { -25.2, 11.5 }, { -25.2, 51.5 } } -- the bank's two round corners: middle x y, 8 studs
local STEPS = { -46, -38, 3, 7, -0.35, 1.65 } -- one ramp under the five thin steps

-- the two lamps of the reference: on the floor, the people and the cars. x y z, colour
local LAMPS = {
	{ -16, -4.5, 9.5, Color3.fromRGB(255, 221, 180) },
	{ 28, -4, 8.5, Color3.fromRGB(206, 220, 255) },
}

-- the old units, from TheCentralData.luau: number -> x, z, front x z, w, d
local UNITS: { [number]: { number } } = {
	[1] = { 35017.9, 25065.2, -0.990, -0.139, 20.5, 28.1 },
	[2] = { 35015.1, 25087.1, -0.990, -0.139, 23.8, 28.1 },
	[3] = { 35011.9, 25112.3, -0.990, -0.139, 27.0, 28.2 },
	[4] = { 35008.2, 25139.5, -0.990, -0.139, 27.9, 28.4 },
	[8] = { 35046.8, 25069.0, 0.990, 0.139, 20.3, 30.5 },
	[9] = { 35043.9, 25091.0, 0.990, 0.139, 24.1, 30.1 },
}
local KINDS = { "Unit", "Roof", "RoofUnit", "Canopy", "Sign" } -- one of each in a unit
-- the old bronze pylons that the new row replaces: before unit 1, on the line of 2 and 3, on the line of 4 and 5
-- (the last one was made with unit 5, but it stands in the new floor and touches the new pylon)
local PYLONS = { { -42.78, -5.23 }, { 1.43, -4.67 }, { 56.22, -4.75 } }

local History = game:GetService("ChangeHistoryService")
local ServerStorage = game:GetService("ServerStorage")
local out: { string } = {}
local function say(...)
	table.insert(out, string.format(...))
end

local function at(x: number, y: number, z: number): Vector3
	return ZERO + EX * (x - 1.4) + EY * y + UP * z
end
local function here(p: Vector3): (number, number, number)
	local d = p - ZERO
	return d:Dot(EX) + 1.4, d:Dot(EY), d.Y
end
-- turned = the importer's half turn, as on every .glb of this map (LandmarkPlace3D.luau); "do" measures it
local function frame(x: number, y: number, z: number, straight: boolean?): CFrame
	if straight then
		return CFrame.fromMatrix(at(x, y, z), EX, UP, -EY)
	end
	return CFrame.fromMatrix(at(x, y, z), -EX, UP, EY)
end
-- a part's box in the model's numbers: middle and half size
local function boxOf(p: BasePart): ({ number }, { number })
	local x, y, z = here(p.Position)
	local c, s = p.CFrame, p.Size / 2
	local half = {}
	for i, axis in { EX, EY, UP } do
		half[i] = math.abs(c.XVector:Dot(axis)) * s.X + math.abs(c.YVector:Dot(axis)) * s.Y + math.abs(c.ZVector:Dot(axis)) * s.Z
	end
	return { x, y, z }, half
end
local function meets(c: { number }, h: { number }, b: { any }, gap: number): boolean
	for i = 1, 3 do
		if c[i] + h[i] <= b[i * 2] - gap or c[i] - h[i] >= b[i * 2 + 1] + gap then
			return false
		end
	end
	return true
end

local function central(): Instance
	local y = workspace:FindFirstChild("Yangon1to1")
	local l = y and y:FindFirstChild("Landmarks")
	local c = l and l:FindFirstChild("TheCentral")
	assert(c, "workspace.Yangon1to1.Landmarks.TheCentral is not in this place")
	assert(c:FindFirstChild("Boulevard") and c:FindFirstChild("Street"), "TheCentral has no Boulevard or no Street")
	return c
end
local function parked(): Instance?
	local s = ServerStorage:FindFirstChild("TheCentral_old")
	return s and s:FindFirstChild(NAME)
end

-- the old parts, found by where they stand (they carry no unit number)
local function oldParts(c: Instance, behind: boolean): ({ BasePart }, { string })
	local list, wrong = {}, {}
	local count, strange = {}, {}
	for n, u in UNITS do
		if n > 4 and not behind then
			continue
		end
		local pos = Vector3.new(u[1], G + 10.5, u[2])
		local cf = CFrame.lookAt(pos, pos + Vector3.new(u[3], 0, u[4]))
		local got = {}
		for _, p in c.Boulevard:GetChildren() do
			if p:IsA("BasePart") then
				local o = cf:PointToObjectSpace(p.Position)
				if math.abs(o.X) < u[5] / 2 and o.Z > -u[6] / 2 - 4 and o.Z < u[6] / 2 then
					if table.find(KINDS, p.Name) then
						got[p.Name] = (got[p.Name] or 0) + 1
						count[p.Name] = (count[p.Name] or 0) + 1
						table.insert(list, p)
					else
						strange[p.Name] = (strange[p.Name] or 0) + 1
					end
				end
			end
		end
		for _, k in KINDS do
			if (got[k] or 0) ~= 1 then
				table.insert(wrong, string.format("unit %d has %d %s, not 1", n, got[k] or 0, k))
			end
		end
	end
	for i, q in PYLONS do
		local a, b = 0, 0
		for _, p in c.Street:GetChildren() do
			if p:IsA("BasePart") and (p.Name == "Pylon" or p.Name == "PylonGlow") then
				local x, y = here(p.Position)
				if math.abs(x - q[1]) < 1 and math.abs(y - q[2]) < 1 then
					a, b = a + (if p.Name == "Pylon" then 1 else 0), b + (if p.Name == "PylonGlow" then 1 else 0)
					count[p.Name] = (count[p.Name] or 0) + 1
					table.insert(list, p)
				end
			end
		end
		if a ~= 1 or b ~= 1 then
			table.insert(wrong, string.format("old pylon %d: %d Pylon and %d PylonGlow, not 1 and 1", i, a, b))
		end
	end
	local names = {}
	for k, n in count do
		table.insert(names, k .. " " .. n)
	end
	table.sort(names)
	say("old parts that the model replaces: %d (%s)", #list, table.concat(names, ", "))
	for k, n in strange do
		say("  WARNING: %d x %s lies in an old unit and is unknown here: it stays, look at it", n, k)
	end
	return list, wrong
end

-- what works for a player: must not be parked and must not end up in a wall
local WORKS = { "ProximityPrompt", "ClickDetector", "Seat", "VehicleSeat", "SpawnLocation", "LuaSourceContainer", "TouchTransmitter" }
local function works(d: Instance): string?
	for _, k in WORKS do
		if d:IsA(k) then
			return k
		end
	end
	return nil
end

local function wayOf(d: Instance): string
	local t = {}
	local cur: Instance? = d
	while cur and cur ~= workspace do
		table.insert(t, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(t, ".")
end

-- everything else that stands where the model comes
local function around(c: Instance, goes: { BasePart })
	local leave = {}
	for _, p in goes do
		leave[p] = true
	end
	local mine = c:FindFirstChild(NAME)
	local hit, where, under, seen, found = {}, {}, 0, 0, 0
	local middle = at(6, 26, 12)
	for _, d in workspace:GetDescendants() do
		seen += 1
		if seen % 20000 == 0 then
			task.wait()
		end
		if d:IsA("BasePart") and not d:IsA("Terrain") then
			if leave[d] or (d.Position - middle).Magnitude > 75 + d.Size.Magnitude / 2 or (mine and d:IsDescendantOf(mine)) then
				continue
			end
			local m, h = boxOf(d)
			for _, b in SOLID do
				if meets(m, h, b, 0) then
					if m[3] + h[3] <= 0.02 and b[6] <= -1.3 then
						under += 1 -- (paving under the new floor)
					else
						local key = wayOf(d) .. "  in " .. b[1]
						hit[key] = (hit[key] or 0) + 1
						where[key] = string.format("x %.1f y %.1f z %.1f", m[1], m[2], m[3])
					end
					break
				end
			end
		end
		local kind = works(d)
		if kind then
			local host: Instance? = d
			while host and not (host:IsA("BasePart") or host:IsA("Attachment")) do
				host = host.Parent
			end
			if host and not (mine and d:IsDescendantOf(mine)) then
				local p = if host:IsA("Attachment") then host.WorldPosition else (host :: BasePart).Position
				local x, y, z = here(p)
				if x > -58 and x < 70 and y > -22 and y < 72 then
					local inWall = ""
					for _, b in SOLID do
						if meets({ x, y, z }, { 0, 0, 0 }, b, 0) then
							inWall = "  WARNING: inside the new " .. b[1]
						end
					end
					found += 1
					say("  %s: %s at x %.1f y %.1f z %.1f%s", kind, wayOf(d), x, y, z, inWall)
				end
			end
		end
	end
	say("things a player uses within 12 studs (prompts, seats, scripts): %d", found)
	local keys = {}
	for k in hit do
		table.insert(keys, k)
	end
	table.sort(keys)
	say("other parts that stand in the new walls or floors: %d kinds; under the new floor (hidden): %d parts", #keys, under)
	for i, k in keys do
		if i > 40 then
			say("  ... and %d kinds more", #keys - 40)
			break
		end
		say("  %d x %s (%s)", hit[k], k, where[k])
	end
	for _, m in c.Street:GetChildren() do
		if m:IsA("Model") then
			local cf, s = m:GetBoundingBox()
			local x, y = here(cf.Position)
			if x > -60 and x < 72 then
				local reach = math.abs(cf.XVector:Dot(EY)) * s.X / 2 + math.abs(cf.ZVector:Dot(EY)) * s.Z / 2
				say("  street: %s at x %.1f, reaches y %.1f (hedge starts at -9.6)%s", m.Name, x, y + reach, if m.Name == "ParkedCar" and x < 64 and y + reach > -9.6 then "  WARNING: touches the hedge" else "")
			end
		end
	end
end

local function ground(c: Instance)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local not_ = { c.Boulevard, c.Street }
	if c:FindFirstChild(NAME) then
		table.insert(not_, c:FindFirstChild(NAME))
	end
	params.FilterDescendantsInstances = not_
	local lo, hi, holes = math.huge, -math.huge, 0
	for _, q in { { -45.8, 0.5 }, { -45.8, 20 }, { -45.8, 40 }, { -45.8, 57.5 }, { -40, -9.7 }, { -20, -9.7 }, { 0, -9.7 }, { 20, -9.7 }, { 40, -9.7 }, { 56, -9.7 }, { 56.2, -3 } } do
		local r = workspace:Raycast(at(q[1], q[2], 9), Vector3.new(0, -30, 0), params)
		if r then
			local _, _, z = here(r.Position)
			lo, hi = math.min(lo, z), math.max(hi, z)
		else
			holes += 1
		end
	end
	say("ground round the edge: z %.2f to %.2f (wanted -1.30), %d points without ground%s", lo, hi, holes, if hi > -1.2 or lo < -2.3 or holes > 0 then "  WARNING: the model would sink in or float there" else "")
end

local function ready(): string?
	for _, k in { "model", "color", "normal", "glow" } do
		if IDS[k] == 0 then
			return "IDS." .. k .. " is empty"
		end
	end
	return nil
end

-- the six meshes in the uploaded model: names, sizes, and which way the importer turned them
local function meshes(): ({ [string]: MeshPart }, boolean)
	local model = game:GetService("InsertService"):LoadAsset(IDS.model)
	local got = {}
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then
			for _, m in MESHES do
				if d.Name == m[1] or (d.Parent and string.gsub(d.Parent.Name, "_Node$", "") == m[1]) then
					assert(not got[m[1]], "two meshes are called " .. m[1])
					got[m[1]] = d
				end
			end
		end
	end
	local scale: number? = nil
	for _, m in MESHES do
		local d = got[m[1]]
		assert(d, "the uploaded model has no mesh " .. m[1])
		local want = Vector3.new(m[5], m[7], m[6])
		scale = scale or d.Size.X / want.X
		local rest = d.Size / scale - want
		assert(math.max(math.abs(rest.X), math.abs(rest.Y), math.abs(rest.Z)) < 0.1, string.format("%s is %s, wanted %s: another version of the .glb? Then the numbers in MESHES must be new too", m[1], tostring(d.Size), tostring(want)))
	end
	local first, a = MESHES[1], got[MESHES[1][1]]
	local turned, straight = 0, 0
	for i = 2, #MESHES do
		local m = MESHES[i]
		local o = a.CFrame:PointToObjectSpace(got[m[1]].Position) / scale
		local x, y, z = m[2] - first[2], m[3] - first[3], m[4] - first[4]
		turned = math.max(turned, (o - Vector3.new(-x, z, y)).Magnitude)
		straight = math.max(straight, (o - Vector3.new(x, z, -y)).Magnitude)
	end
	say("uploaded model: 6 meshes, scale %.4f, half turn off by %.2f studs, no turn off by %.2f", scale, turned, straight)
	assert(math.min(turned, straight) < 0.3, "the meshes do not lie as in the .glb: look at the uploaded model by hand")
	return got, straight < turned
end

local function mesh(src: MeshPart, m: { any }, straight: boolean): MeshPart
	local q = src:Clone()
	q:ClearAllChildren()
	q.Name = m[1]
	q.Size = Vector3.new(m[5], m[7], m[6])
	q.CFrame = frame(m[2], m[3], m[4], straight)
	q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = true, false, false, false, true
	q.CastShadow = m[1] == SHADOW
	q.DoubleSided = false
	q.TextureID = ""
	q.MaterialVariant = ""
	q.Transparency, q.Reflectance = 0, 0
	local ok = pcall(function() -- (needs plugin rights: the command bar and the MCP have them)
		q.RenderFidelity = Enum.RenderFidelity.Precise
		q.CollisionFidelity = Enum.CollisionFidelity.Box
	end)
	if not ok then
		say("  WARNING: %s did not take RenderFidelity Precise / CollisionFidelity Box: set them by hand", m[1])
	end
	if m[8] == "sheet" then
		q.Material = Enum.Material.SmoothPlastic
		q.Color = Color3.new(1, 1, 1)
		local s = Instance.new("SurfaceAppearance")
		s.Name = "Night"
		s.ColorMapContent = Content.fromUri("rbxassetid://" .. IDS.color)
		s.NormalMapContent = Content.fromUri("rbxassetid://" .. IDS.normal)
		s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. IDS.glow)
		s.EmissiveTint = Color3.new(1, 1, 1)
		s.EmissiveStrength = 0 -- (WorldFx sets it to Glow when the lamps go on)
		s.Parent = q
		q:SetAttribute("Glow", GLOW)
		q:AddTag("FacadeNight")
	elseif m[8] == "neon" then
		q.Color = m[9]
		q.Material = Enum.Material.Neon
		q:AddTag("LampGlow")
	else
		q.Color = m[9]
		q.Material = Enum.Material.Glass
		q.Transparency, q.Reflectance = 0.85, 0.05
	end
	return q
end

local function solid(parent: Instance, name: string, class: string, size: Vector3, cf: CFrame): BasePart
	local p = Instance.new(class) :: BasePart
	p.Name = "Solid" .. name
	p.Size, p.CFrame = size, cf
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, true, true, false
	p.CastShadow, p.Transparency = false, 1
	p.Material = Enum.Material.Concrete
	p.Parent = parent
	return p
end

local function build(got: { [string]: MeshPart }, straight: boolean): Model
	local new = Instance.new("Model")
	new.Name = NAME
	new.ModelStreamingMode = Enum.ModelStreamingMode.Default
	new.WorldPivot = frame(1.4, 0, 0)
	new:SetAttribute("Source", "tools/yangon/central_corner, model " .. IDS.model)
	for _, m in MESHES do
		mesh(got[m[1]], m, straight).Parent = new
	end
	local walls = Instance.new("Folder")
	walls.Name = "Collide"
	walls.Parent = new
	for _, b in SOLID do
		solid(walls, b[1], "Part", Vector3.new(b[3] - b[2], b[7] - b[6], b[5] - b[4]), frame((b[2] + b[3]) / 2, (b[4] + b[5]) / 2, (b[6] + b[7]) / 2))
	end
	for _, r in ROUND do
		local p = solid(walls, "Round", "Part", Vector3.new(34, 16, 16), frame(r[1], r[2], 17) * CFrame.Angles(0, 0, math.pi / 2))
		p.Shape = Enum.PartType.Cylinder
	end
	-- (a wedge is high at its back, +Z: here that is into the building)
	local s = STEPS
	solid(walls, "Steps", "WedgePart", Vector3.new(s[2] - s[1], s[6] - s[5], s[4] - s[3]), frame((s[1] + s[2]) / 2, (s[3] + s[4]) / 2, (s[5] + s[6]) / 2))
	local floor = walls:FindFirstChild("SolidFloor") :: BasePart
	for _, l in LAMPS do
		local a = Instance.new("Attachment")
		a.Name = "CornerLamp"
		a.CFrame = CFrame.new(floor.CFrame:PointToObjectSpace(at(l[1], l[2], l[3])))
		a.Parent = floor
		local p = Instance.new("PointLight")
		p.Color, p.Range, p.Brightness, p.Shadows, p.Enabled = l[4], 26, 0.8, false, false
		p:SetAttribute("LodRange", 200)
		p:AddTag("LODLight")
		p:AddTag("DayOff")
		p.Parent = a
	end
	return new
end

local function folder(parent: Instance, name: string): Instance
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local function look(c: Instance): ({ BasePart }, { string })
	local goes, wrong = oldParts(c, BEHIND == "park")
	for _, w in wrong do
		say("  WARNING: %s", w)
	end
	for _, p in goes do
		for _, d in p:GetDescendants() do
			local kind = works(d)
			if kind then
				table.insert(wrong, wayOf(d) .. " is a " .. kind .. " on an old part")
				say("  WARNING: %s", wrong[#wrong])
			end
		end
	end
	if BEHIND == "leave" then
		say("units 8 and 9 stay. WARNING: they stand inside the back half of the new bank; unit 8 sticks 9.7 studs out of its north front (BEHIND at the top)")
	end
	around(c, goes)
	ground(c)
	return goes, wrong
end

-- six lit windows of an ordinary house that stood here once: white boxes in the air as soon as the old corner is gone.
-- (cut out of the night-window mesh of this cell on 27 Dec; a hair-thin triangle keeps the mesh's old box)
local NIGHT = { old = 131568362317387, new = 136493507231640 }
local function nightWindows(on: boolean)
	local cell = workspace.Yangon1to1.Buildings.Night:FindFirstChild("Cell_19x13")
	local p = cell and cell:FindFirstChild("NWH") :: MeshPart?
	assert(p, "the night windows of this cell are not there")
	local from, to = if on then NIGHT.old else NIGHT.new, if on then NIGHT.new else NIGHT.old
	if string.find(p.MeshId, tostring(to), 1, true) then
		return
	end
	assert(string.find(p.MeshId, tostring(from), 1, true), "somebody changed the night windows: " .. p.MeshId)
	local size, cf, render, solidity = p.Size, p.CFrame, p.RenderFidelity, p.CollisionFidelity
	p:ApplyMesh(game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. to), { RenderFidelity = render, CollisionFidelity = solidity }))
	p.Size, p.CFrame = size, cf
	say("night windows of the old house: %s", if on then "out" else "back")
end

local function run(): string
	assert(not game:GetService("RunService"):IsRunning(), "Edit only")
	assert(MODE == "look" or MODE == "do" or MODE == "undo", "MODE?")
	assert(BEHIND == "leave" or BEHIND == "park", "BEHIND?")
	local c = central()
	local new, store = c:FindFirstChild(NAME), parked()
	if MODE == "look" then
		say("LOOK, nothing is changed. New model in: %s. Parked parts: %d", if new then "yes" else "no", if store then #store.Boulevard:GetChildren() + #store.Street:GetChildren() else 0)
		if not new then
			look(c)
		end
		say("new: 6 meshes, 6,347 triangles, 3 pictures of 1024; %d invisible boxes; 2 lamps without shadows", #SOLID + #ROUND + 1)
		say("ids: %s", ready() or "all four are filled in")
	elseif MODE == "do" then
		local missing = ready()
		assert(not missing, "nothing done: " .. tostring(missing))
		assert(not new and not store, "nothing done: it is in already, run undo first")
		local goes, wrong = look(c)
		assert(#wrong == 0, "nothing done:\n" .. table.concat(out, "\n"))
		local got, straight = meshes()
		local made = build(got, straight)
		History:SetWaypoint("Corner27 before do")
		local s = folder(folder(ServerStorage, "TheCentral_old"), NAME)
		folder(s, "Boulevard")
		folder(s, "Street")
		s:SetAttribute("Count", #goes)
		for _, p in goes do
			p.Parent = s:FindFirstChild((p.Parent :: Instance).Name)
		end
		made.Parent = c
		nightWindows(true)
		History:SetWaypoint("Corner27 do")
		say("DONE: parked %d old parts, new parts %d", #s.Boulevard:GetChildren() + #s.Street:GetChildren(), #made:GetDescendants())
		say("the photo's camera (Studio, or a Play at night with CameraType Scriptable), cut the middle to 3 : 4:")
		say("workspace.CurrentCamera.FieldOfView = 69.37 workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(34930.62, 48.80, 25015.49), Vector3.new(35005.54, 62.43, 25080.31), Vector3.new(-0.1144, 0.9905, -0.0761))")
	else
		assert(new or store, "nothing to undo")
		assert(store, "the parked parts are gone: nothing done")
		local n, want = 0, store:GetAttribute("Count")
		for _, f in store:GetChildren() do
			n += #f:GetChildren()
		end
		assert(n == want, string.format("nothing done: %d parked parts, %s went in", n, tostring(want)))
		-- (somebody built the old row again meanwhile? then the parked ones would stand in it twice)
		local before = #out
		local twice = oldParts(c, false)
		assert(#twice == 0, "nothing done: old parts stand there already")
		while #out > before do
			table.remove(out)
		end
		History:SetWaypoint("Corner27 before undo")
		for _, f in store:GetChildren() do
			for _, p in f:GetChildren() do
				p.Parent = c:FindFirstChild(f.Name)
			end
		end
		local old = store.Parent :: Instance
		store:Destroy()
		if #old:GetChildren() == 0 then
			old:Destroy() -- (made by "do")
		end
		if new then
			new:Destroy()
		end
		nightWindows(false)
		History:SetWaypoint("Corner27 undo")
		say("UNDONE: %d old parts back, the new model is out", n)
		local _, wrong = oldParts(c, false)
		say("check: %s", if #wrong == 0 then "every old unit is whole" else "WARNING: " .. table.concat(wrong, "; "))
	end
	return table.concat(out, "\n")
end

return run()
