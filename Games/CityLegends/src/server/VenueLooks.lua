--[[
	VenueLooks (server): gives the code-built venues that stand beside a real Yangon place that place's colours
	(owner, 2026-11-21: "for the venues make it look like the actual real life ... as close as possible").
	Only colours, materials and a roof crown are changed, after the venues are built; nothing a venue's own code
	looks up by name is touched. Yangon map only.

	  the hotel (beside Novotel Yangon Max): white walls, red trim, the green tiered Myanmar roof with a gold edge
	  Tower "aurum" (beside Lotte Hotel Yangon, on Inya Lake): white bands and blue-green glass

	VenueLooks.apply()
]]

local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local VenueLooks = {}

local function near(c: Color3, r: number, g: number, b: number): boolean
	return math.abs(c.R * 255 - r) < 3 and math.abs(c.G * 255 - g) < 3 and math.abs(c.B * 255 - b) < 3
end

-- rules: { r, g, b, fromMaterial or nil, toColor, toMaterial or nil, reflectance or nil }
local function recolour(model: Instance, rules: { any }): number
	local n = 0
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			for _, rule in rules do
				if near(p.Color, rule[1], rule[2], rule[3]) and (rule[4] == nil or p.Material == rule[4]) then
					p.Color = rule[5]
					if rule[6] then
						p.Material = rule[6]
					end
					if rule[7] then
						p.Reflectance = rule[7]
					end
					n += 1
					break
				end
			end
		end
		if n % 1500 == 1499 then
			task.wait()
		end
	end
	return n
end

local function slab(parent: Instance, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- the Novotel's roof line: a green eave with a gold edge round each roof slab of the tower (rings: the roof decks,
-- the pool and the suites on top stay open)
local function novotelCrown(hotel: Instance)
	local crown = Instance.new("Model")
	crown.Name = "RealLookCrown"
	local GREEN, GOLD = Color3.fromRGB(36, 104, 66), Color3.fromRGB(226, 182, 64)
	for _, r in hotel:GetDescendants() do
		if r:IsA("BasePart") and r.Name == "Roof" and r.Size.X > 60 and r.Size.Z > 60 then
			local c, w, d = r.Position, r.Size.X, r.Size.Z
			local out, th = 7, 2.2
			local y = c.Y - r.Size.Y / 2 - th / 2 - 0.1
			for side = -1, 1, 2 do
				slab(crown, Vector3.new(w + 2 * out, th, out), Vector3.new(c.X, y, c.Z + side * (d + out) / 2), GREEN, Enum.Material.Slate)
				slab(crown, Vector3.new(out, th, d), Vector3.new(c.X + side * (w + out) / 2, y, c.Z), GREEN, Enum.Material.Slate)
				slab(crown, Vector3.new(w + 2 * out + 0.6, 0.6, 0.5), Vector3.new(c.X, y - th / 2 - 0.3, c.Z + side * (d / 2 + out)), GOLD, Enum.Material.SmoothPlastic)
				slab(crown, Vector3.new(0.5, 0.6, d + 2 * out + 0.6), Vector3.new(c.X + side * (w / 2 + out), y - th / 2 - 0.3, c.Z), GOLD, Enum.Material.SmoothPlastic)
			end
		end
	end
	crown.Parent = hotel
end

-- (31 Dec 2026) a front made after real photos stands in the map as one mesh model (build/swarm31/hotels): with it in the
-- place the drawn front below is left out, and what the venue's own code put in front of its wall goes
local function front31(name: string): boolean
	local map = workspace:FindFirstChild("Yangon1to1")
	local lms = map and map:FindFirstChild("Landmarks")
	return lms ~= nil and lms:FindFirstChild(name) ~= nil
end

local function optima31(model: Instance, base: CFrame, Z0: number, W: number)
	local tag = Instance.new("Folder")
	tag.Name = "RealLookOptima"
	tag.Parent = model
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local l = base:PointToObjectSpace(d.Position)
			local skin = l.Z < Z0 - 0.82 and l.Z > Z0 - 12 and math.abs(l.X) < W + 6 and l.Y > 0.6 and d.Size.Z < 12
			if skin and d:FindFirstChildWhichIsA("Light") then
				d.Transparency = 1 -- the lamps keep shining: under the canopy, and over the red band
				if l.Y > 18 then
					d.CFrame = base * CFrame.new(l.X, 26.4, Z0 - 6) * CFrame.Angles(math.rad(-24), 0, 0)
				end
			elseif skin then
				d:Destroy()
			elseif d.Name == "SideWall" or d.Name == "BackWall" then
				d.Color, d.Material = Color3.fromRGB(58, 60, 64), Enum.Material.Concrete -- (the mesh has its own skin outside)
			elseif d.Name == "Roof" then
				d.Color, d.Reflectance = Color3.fromRGB(52, 54, 58), 0
			elseif l.Z > Z0 + 0.9 and l.Y < 22 and math.abs(l.X) < W and d.Name ~= "Forecourt" then
				-- the hall looks black from the street by day, as in the photos (31 Dec 2026)
				for _, q in d:GetChildren() do
					if q:IsA("Light") then
						game:GetService("CollectionService"):AddTag(q, "DayOff")
					end
				end
				local s = d.Size
				if s.Y < 0.3 and s.X * s.Z > 200 then
					d.Color, d.Material, d.Reflectance = Color3.fromRGB(50, 52, 56), Enum.Material.Concrete, 0
				elseif math.min(d.Color.R, d.Color.G, d.Color.B) > 0.6 and math.max(s.X * s.Y, s.Y * s.Z, s.X * s.Z) > 40 then
					d.Color = Color3.fromRGB(104, 106, 110)
				end
			elseif d.Name == "FrontWall" or d.Name == "Lintel" then
				d.Color, d.Material = Color3.fromRGB(150, 149, 151), Enum.Material.Concrete
			elseif d.Name == "Forecourt" then
				d.Color, d.Material = Color3.fromRGB(150, 141, 126), Enum.Material.Concrete
			end
		end
	end
end

-- (owner, 2026-11-22, a photo of the real workshop: "build optima werkz to look exactly like this") the compact
-- Optima Werkz front: a red fascia with gold OPTIMA WERKZ YANGON and a chequered flag, a grey band under it, a yellow
-- canopy over the bays, grey concrete pillars and walls, a tan paved forecourt. Numbers follow Customs.block's compact
-- frame (lot 110 deep, 80 wide: half width 32, front wall 29 towards the street, 26 high, doors 18).
local function optima(model: Instance)
	local site = (Config.YangonVenues and Config.YangonVenues.Sites or {}).customs
	if not site or not site.size or site.size >= 150 then
		return
	end
	local c = Vector3.new(site.x, site.y, site.z)
	local base = CFrame.lookAt(c, c + Vector3.new(site.fx, 0, site.fz).Unit)
	local half, wide = site.size / 2, site.w or site.size
	local W, Z0, H = math.min(wide / 2 - 8, 86), -half + 26, 26
	if front31("OptimaFront31") then
		optima31(model, base, Z0, W)
		return
	end
	local look = Instance.new("Model")
	look.Name = "RealLookOptima"
	local function box(name: string, size: Vector3, x: number, y: number, z: number, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Size, p.CFrame, p.Color = name, true, size, base * CFrame.new(x, y, z), color
		p.Material = material or Enum.Material.SmoothPlastic
		p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = look
		return p
	end
	local GREY, RED, YELLOW = Color3.fromRGB(172, 171, 172), Color3.fromRGB(196, 38, 44), Color3.fromRGB(206, 156, 92) -- (29 Dec: measured from the photos)
	-- the old name band and the dark walls
	for _, d in model:GetDescendants() do
		if d:IsA("TextLabel") and string.find(string.upper(d.Text), "OPTIMA", 1, true) then
			local g = d:FindFirstAncestorWhichIsA("SurfaceGui")
			if g then
				g.Enabled = false
			end
		elseif d:IsA("BasePart") and d.Transparency < 0.2 and (d.Size.Y > 12 or (d.Size.Y > 3 and math.max(d.Size.X, d.Size.Z) > 30)) and d.Color.R < 0.26 and d.Color.G < 0.26 and d.Color.B < 0.28 then
			d.Color, d.Material = GREY, Enum.Material.Concrete
		elseif d:IsA("BasePart") and d.Name == "Forecourt" then
			d.Color, d.Material = Color3.fromRGB(176, 150, 118), Enum.Material.Pavement
		end
	end
	local full = W * 2 + 4
	box("GreyBand", Vector3.new(full, 6, 0.8), 0, 23.4, Z0 - 0.75, GREY, Enum.Material.Concrete)
	local fascia = box("Fascia", Vector3.new(full, 9.4, 1.2), 0, 31, Z0 - 0.95, RED)
	local pitch = (2 * W - 2.4) / 4 -- (four bays: Customs.block's compact pitch)
	-- (29 Dec, street photos: the canopy is one curved bulge per bay that dips back at every column, never straight)
	local STEPS = 6
	for _, k in { -1.5, -0.5, 0.5, 1.5 } do
		for j = 0, STEPS - 1 do
			local u0, u1 = j / STEPS, (j + 1) / STEPS
			local out0, out1 = 2.4 + 3.6 * math.sin(u0 * math.pi), 2.4 + 3.6 * math.sin(u1 * math.pi)
			local x0, x1 = (k - 0.5 + u0) * pitch, (k - 0.5 + u1) * pitch
			local a0, b0 = Vector3.new(x0, 0, Z0 - out0), Vector3.new(x1, 0, Z0 - out1)
			local long = (b0 - a0).Magnitude
			local edge = box("CanopyEdge", Vector3.new(long + 0.1, 1.3, 0.35), 0, 0, 0, YELLOW, Enum.Material.Concrete)
			edge.CFrame = base * CFrame.lookAt((a0 + b0) / 2 + Vector3.new(0, 19.5, 0), (a0 + b0) / 2 + Vector3.new(0, 19.5, 0) + (b0 - a0):Cross(Vector3.yAxis))
			local deep = math.min(out0, out1)
			box("CanopyUnder", Vector3.new(x1 - x0, 0.3, deep), (x0 + x1) / 2, 19.2, Z0 - deep / 2, Color3.fromRGB(104, 78, 56), Enum.Material.Concrete)
			box("CanopyTop", Vector3.new(x1 - x0, 0.3, deep), (x0 + x1) / 2, 19.9, Z0 - deep / 2, Color3.fromRGB(96, 140, 168), Enum.Material.Metal)
		end
		local lamp = box("CanopyLamp", Vector3.new(0.2, 1.2, 1.2), k * pitch, 18.98, Z0 - 3, Color3.fromRGB(232, 230, 222))
		lamp.Shape = Enum.PartType.Cylinder
		lamp.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	end
	for _, k in { -2, -1, 0, 1, 2 } do
		box("Pillar", Vector3.new(2.5, 15.6, 1.3), k * pitch, 10.8, Z0 - 0.7, GREY, Enum.Material.Concrete)
		box("PillarFoot", Vector3.new(2.6, 3, 1.4), k * pitch, 1.5, Z0 - 0.75, Color3.fromRGB(150, 40, 46), Enum.Material.Concrete)
	end
	box("PriceSign", Vector3.new(1.9, 4.2, 0.2), pitch, 9, Z0 - 1.5, Color3.fromRGB(24, 24, 26))
	box("PriceSignTop", Vector3.new(1.9, 0.9, 0.22), pitch, 11.6, Z0 - 1.5, RED)
	-- the shed's roof rises to the back of the red front, so that it isn't a board standing on a box
	local roof = Instance.new("WedgePart")
	roof.Name, roof.Anchored, roof.CanCollide, roof.CanQuery = "RoofSlope", true, false, false
	roof.Size, roof.CFrame = Vector3.new(full - 0.6, 6.6, half * 2 - 36), base * CFrame.new(0, 30.95, Z0 + half - 17.4) * CFrame.Angles(0, math.pi, 0)
	roof.Color, roof.Material, roof.MaterialVariant = Color3.fromRGB(150, 156, 160), Enum.Material.Metal, "YgnCorrugatedZinc"
	roof.Parent = look
	-- the first design's flat steel canopy hides the curved one
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Size.X > W * 1.8 and d.Size.Y < 1 and d.Size.Z < 7 then
			local l = base:PointToObjectSpace(d.Position)
			if l.Z < Z0 - 2 and l.Y > 18 and l.Y < 20 then
				d:Destroy()
			end
		end
	end
	-- the old lounge stood outside the narrower walls: chair, palm and lamp by the side street
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and math.max(d.Size.X, d.Size.Y, d.Size.Z) < 14 then
			local l = base:PointToObjectSpace(d.Position)
			if math.abs(l.X) > W + 1.2 and l.Y < 17 and l.Z > Z0 + 1 then
				d:Destroy()
			end
		end
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30, 1
	gui.Parent = fascia
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency, name.Size, name.Position = 1, UDim2.fromScale(0.62, 0.42), UDim2.fromScale(0.19, 0.1)
	name.Text, name.TextScaled, name.Font, name.TextColor3 = "OPTIMA WERKZ YANGON", true, Enum.Font.GothamBlack, Color3.fromRGB(214, 172, 84)
	name.Parent = gui
	local flag = Instance.new("Frame")
	flag.BackgroundTransparency, flag.Size, flag.Position = 1, UDim2.fromScale(0.16, 0.26), UDim2.fromScale(0.42, 0.6)
	flag.Rotation = -4
	flag.Parent = gui
	for i = 0, 7 do
		for j = 0, 2 do
			local sq = Instance.new("Frame")
			sq.BorderSizePixel, sq.Size, sq.Position = 0, UDim2.fromScale(1 / 8, 1 / 3), UDim2.fromScale(i / 8, j / 3)
			sq.BackgroundColor3 = if (i + j) % 2 == 0 then Color3.fromRGB(20, 20, 22) else Color3.fromRGB(245, 245, 245)
			sq.Parent = flag
		end
	end
	-- the red front is three rows of square panels: thin pale joints
	for j = 1, 2 do
		local line = Instance.new("Frame")
		line.BorderSizePixel, line.BackgroundColor3, line.BackgroundTransparency = 0, Color3.fromRGB(226, 170, 168), 0.45
		line.Size, line.Position, line.ZIndex = UDim2.new(1, 0, 0, 3), UDim2.fromScale(0, j / 3), 0
		line.Parent = gui
	end
	local columns = math.floor(full / 3.13 + 0.5)
	for i = 1, columns - 1 do
		local line = Instance.new("Frame")
		line.BorderSizePixel, line.BackgroundColor3, line.BackgroundTransparency = 0, Color3.fromRGB(226, 170, 168), 0.45
		line.Size, line.Position, line.ZIndex = UDim2.new(0, 3, 1, 0), UDim2.fromScale(i / columns, 0), 0
		line.Parent = gui
	end
	look.Parent = model
end

-- (29 Dec 2026, from the real street photo of the Premium Exclusive hall) Rider Auto: one long low hall, white square
-- columns, a blue-grey ribbed sheet with quiet black letters over the openings, a smooth grey eave, a white fence.
-- It stands 2.5 studs in front of the old showroom, which stays behind it as the inside. Street = -z, left = +x.
local function rider(model: Instance)
	local site = (Config.YangonVenues and Config.YangonVenues.Sites or {}).dealership
	if not site or not site.size or site.size >= 150 then
		return
	end
	local c = Vector3.new(site.x, site.y, site.z)
	local base = CFrame.lookAt(c, c + Vector3.new(site.fx, 0, site.fz).Unit)
	local half, W = site.size / 2, (site.w or 80) / 2 - 0.8
	local FRONT, BACK = -43, 47
	local look = Instance.new("Model")
	look.Name = "RealLookRider"
	local mesh31 = front31("RiderFront31") -- the mesh draws columns, sheet, eave, roof, sign, cables and fence; glass and side walls stay
	local DRAWN = { Column = true, Ribbed = true, Eave = true, Roof = true, Header = true, SideWall = false, BackWall = false, Mullion = true, Sill = true, ShutterBox = true, Letters = true, Cable = true, FenceWall = true, FenceRail = true, FencePost = true, FenceBoard = true }
	local function box(name: string, size: Vector3, x: number, y: number, z: number, color: Color3, material: Enum.Material?, variant: string?, solid: boolean?): Part
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Size, p.CFrame, p.Color = name, true, size, base * CFrame.new(x, y, z), color
		p.Material = material or Enum.Material.SmoothPlastic
		p.MaterialVariant = variant or ""
		p.CanCollide, p.CanQuery, p.CanTouch = solid == true, solid == true, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = look
		return p
	end
	local WHITE, SHEET, EAVE = Color3.fromRGB(246, 247, 247), Color3.fromRGB(166, 184, 212), Color3.fromRGB(118, 136, 148)
	-- the tall sign tower and the old black sign: the real place has neither
	local pylon = model:FindFirstChild("Pylon", true)
	if pylon and pylon:IsA("BasePart") then
		local at = pylon.Position
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and math.abs(d.Position.X - at.X) < 7 and math.abs(d.Position.Z - at.Z) < 7 and d.Size.X < 12 and d.Size.Z < 12 then
				d:Destroy()
			end
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("TextLabel") and (string.find(string.upper(d.Text), "RIDER", 1, true) or string.find(string.upper(d.Text), "EXCLUSIVE", 1, true)) then
			local g = d:FindFirstAncestorWhichIsA("SurfaceGui")
			local on = g and g.Parent
			if g and on and on:IsA("BasePart") and base:PointToObjectSpace(on.Position).Z < -30 then
				g.Enabled = false
			end
		end
	end
	local pitch = 2 * W / 5
	if mesh31 then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d.Name == "Forecourt" then
				d.Color, d.Material = Color3.fromRGB(138, 137, 131), Enum.Material.Concrete
			end
		end
	end
	for k = 0, 5 do
		local high = if k == 3 then 14.2 else 20.4 -- (the sign's sheet runs over this one, as in the photo)
		box("Column", Vector3.new(1.9, high, 1.9), math.clamp(-W + k * pitch, -W + 0.95, W - 0.95), high / 2, FRONT, WHITE, Enum.Material.Plaster, "YgnRenderPainted", k ~= 2 and k ~= 3)
	end
	box("Ribbed", Vector3.new(2 * W - 0.2, 5.8, 0.5), 0, 17.4, FRONT + 0.35, SHEET, Enum.Material.Metal, "YgnCorrugatedZinc")
	box("Eave", Vector3.new(2 * W + 2.4, 2.2, 3.4), 0, 21.5, FRONT - 0.6, EAVE, Enum.Material.Metal)
	box("Roof", Vector3.new(2 * W + 1.4, 0.7, BACK - FRONT), 0, 22.3, (FRONT + BACK) / 2 + 1.2, Color3.fromRGB(126, 134, 140), Enum.Material.Metal, "YgnCorrugatedZinc")
	box("Header", Vector3.new(2 * W - 0.4, 0.5, 0.8), 0, 14.35, FRONT + 0.35, Color3.fromRGB(36, 40, 44), Enum.Material.Metal)
	for _, side in { -1, 1 } do
		box("SideWall", Vector3.new(0.5, 21.2, BACK - FRONT - 1.6), side * (W + 0.1), 10.6, (FRONT + BACK) / 2 + 0.9, SHEET, Enum.Material.Metal, "YgnCorrugatedZinc", true)
	end
	box("BackWall", Vector3.new(2 * W, 21.2, 0.5), 0, 10.6, BACK, SHEET, Enum.Material.Metal, "YgnCorrugatedZinc", true)
	-- the bays, right to left as seen from the street: drive-out open, glass, the door bay open, glass, glass
	for _, k in { 1, 3, 4 } do
		local x = -W + (k + 0.5) * pitch
		local pane = box("Glass", Vector3.new(pitch - 2, 13.9, 0.2), x, 7.1, FRONT + 0.3, Color3.fromRGB(96, 112, 114), Enum.Material.Glass, nil, true)
		pane.Transparency, pane.Reflectance, pane.CastShadow = 0.5, 0.12, false
		for _, dx in { -pitch / 6, pitch / 6 } do
			box("Mullion", Vector3.new(0.25, 13.9, 0.45), x + dx, 7.1, FRONT + 0.3, Color3.fromRGB(34, 38, 42), Enum.Material.Metal)
		end
		box("Sill", Vector3.new(pitch - 2, 0.5, 0.7), x, 0.3, FRONT + 0.3, Color3.fromRGB(34, 38, 42), Enum.Material.Metal)
	end
	for _, k in { 0, 2 } do
		box("ShutterBox", Vector3.new(pitch - 2, 1.5, 1.5), -W + (k + 0.5) * pitch, 13.3, FRONT + 1.2, Color3.fromRGB(44, 48, 52), Enum.Material.Metal)
	end
	-- the letters: black, quiet, on the sheet between the second and fourth column
	local plate = box("Letters", Vector3.new(27, 5, 0.1), pitch / 2, 17.5, FRONT - 0.02, SHEET)
	plate.Transparency = 1
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 1
	gui.Parent = plate
	for _, row in { { "RIDER AUTO", 0.06, 0.58 }, { "PREMIUM EXCLUSIVE", 0.7, 0.2 } } do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Size, t.Position = 1, UDim2.fromScale(1, row[3] :: number), UDim2.fromScale(0, row[2] :: number)
		t.Text, t.TextScaled, t.Font, t.TextColor3 = row[1] :: string, true, Enum.Font.GothamBlack, Color3.fromRGB(16, 20, 23)
		t.Parent = gui
	end
	-- thick black cables run along the eave
	for i = 0, 2 do
		local cable = box("Cable", Vector3.new(2 * W + 2, 0.18, 0.18), 0, 20.9 + i * 0.35, FRONT - 2.5, Color3.fromRGB(20, 20, 22))
		cable.CastShadow = false
	end
	-- the white fence at the street, open where cars drive in and out
	local line = -half + 1.2
	local FENCE = Color3.fromRGB(240, 242, 242)
	for _, run in { { 13, W }, { -20, -9 } } do
		local x0, x1 = run[1], run[2]
		box("FenceWall", Vector3.new(x1 - x0, 3.6, 0.7), (x0 + x1) / 2, 0.2, line, FENCE, Enum.Material.Plaster, "YgnRenderPainted", true)
		box("FenceRail", Vector3.new(x1 - x0, 0.25, 0.2), (x0 + x1) / 2, 3.5, line + 0.2, FENCE)
		for _, x in { x0, x1 } do
			box("FencePost", Vector3.new(1.3, 6.4, 1.3), x, 1.7, line, FENCE, Enum.Material.Plaster, "YgnRenderPainted", true)
		end
		for x = x0 + 1.5, x1 - 1.4, 1.35 do
			box("FenceBoard", Vector3.new(0.7, 2.7, 0.15), x, 3.3, line, FENCE).CastShadow = false
		end
	end
	if mesh31 then
		for _, d in look:GetChildren() do
			if DRAWN[d.Name] then
				d:Destroy()
			end
		end
	end
	look.Parent = model
end

function VenueLooks.apply()
	if Config.activeMap() ~= "Yangon" then
		return
	end
	local city = workspace:FindFirstChild("City")
	if not city then
		return
	end
	local hotel = city:FindFirstChild("LegendsGrandHotel")
	if hotel and not hotel:FindFirstChild("RealLookCrown") then
		recolour(hotel, {
			{ 214, 182, 132, Enum.Material.Limestone, Color3.fromRGB(240, 238, 232), Enum.Material.SmoothPlastic },
			{ 230, 208, 168, Enum.Material.Limestone, Color3.fromRGB(250, 248, 244), Enum.Material.SmoothPlastic },
			{ 186, 152, 106, Enum.Material.Limestone, Color3.fromRGB(178, 44, 40), Enum.Material.SmoothPlastic },
		})
		novotelCrown(hotel)
	end
	local customs = city:FindFirstChild("LegendsCustoms", true)
	if customs and not customs:FindFirstChild("RealLookOptima") then
		optima(customs)
	end
	local motors = city:FindFirstChild("LegendsMotors", true)
	if motors and not motors:FindFirstChild("RealLookRider") then
		rider(motors)
	end
	local tower = city:FindFirstChild("Tower_aurum", true)
	if tower and not tower:GetAttribute("RealLook") then
		tower:SetAttribute("RealLook", true)
		recolour(tower, {
			{ 204, 170, 122, Enum.Material.Sandstone, Color3.fromRGB(236, 238, 240), Enum.Material.SmoothPlastic },
			{ 224, 204, 168, Enum.Material.Sandstone, Color3.fromRGB(214, 220, 226), Enum.Material.SmoothPlastic },
			{ 16, 22, 32, Enum.Material.Glass, Color3.fromRGB(52, 104, 140), nil, 0.22 },
		})
	end
end

return VenueLooks
