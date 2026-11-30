--[[
	GemsMuseum (Studio, Edit; 30 Nov 2026, owner: "check google 3d ... how the environments and positions of the
	locations venues ... look for a more realistic yangon map"): the real Myanma Gems Museum and Gems Mart,
	No. 66 Kabar Aye Pagoda Rd (Google pin 16.85516, 96.15634), on the map's shell of it (OSM outline, 125 x 94).

	From the Google Maps photo (Jul 2024, `City Legends/Ref - Gems Museum exterior (Google Maps photo, Jul 2024).png`)
	and the satellite: a cream 5-storey block; the south face is a row of deep balconies (cream slabs and solid
	balustrades in front of a maroon-brown back wall); the east face (to the compound drive and Kabar Aye Pagoda
	Rd) has windows in tall recessed bays, each with a maroon band over it, and the arched entrance porch beside a
	round stair tower at the south-east corner (cream, two columns of small windows, taller than the roof); a red
	tiled roof sloping down all round a flat middle; a lawn with flower beds in red-and-yellow kerbs, a tall pine and
	a flagpole on the south-east side. The game's gem venue goes inside its ground floor (the real ground floor is the
	Gems Mart: jewellery shops with glass counters).

	local G = require(ServerStorage.ClaudeTools.GemsMuseum:Clone())
	G.build() -> report     G.undo()
	Frame (G.frame()): the shell's CFrame at its foot; local -X = east, local -Z = south.
]]

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local G = {}

local SHELL_AT = Vector2.new(35227, 18354)
local W, D = 125, 94 -- along local X (east-west), local Z (north-south)
local FLOORS, FH = 5, 11
local TOP = FLOORS * FH -- the parapet's foot
local CREAM = Color3.fromRGB(212, 194, 156) -- (renders as the photo's beige under the game light)
local CREAM2 = Color3.fromRGB(196, 178, 140)
local MAROON = Color3.fromRGB(122, 62, 50)
local GLASS = Color3.fromRGB(46, 58, 66)
local TILE = Color3.fromRGB(160, 72, 52)

local function findShell(): BasePart?
	local store = ServerStorage:FindFirstChild("GemsMuseum_old")
	for _, holder in { workspace.Yangon1to1.Buildings.Shell, store } do
		for _, d in (if holder then holder:GetDescendants() else {}) do
			if d:IsA("BasePart") and d.Name == "KWG" and (Vector2.new(d.Position.X, d.Position.Z) - SHELL_AT).Magnitude < 3 then
				return d
			end
		end
	end
	return nil
end

function G.frame(): CFrame
	local s = findShell() :: BasePart
	-- (lifted 2.9 over the shell's foot: the lawn on the south side is that much higher than on the east)
	local foot = s.Position - Vector3.new(0, s.Size.Y / 2 - 2.9, 0)
	return CFrame.new(foot) * s.CFrame.Rotation
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, collide: boolean?): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.CanCollide = collide == true
	p.CanQuery = collide == true
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function G.undo(): string
	local m = workspace.Yangon1to1.Landmarks:FindFirstChild("GemsMuseum")
	if m then
		m:Destroy()
	end
	local store = ServerStorage:FindFirstChild("GemsMuseum_old")
	local n = 0
	if store then
		for _, d in store:GetChildren() do
			local path = d:GetAttribute("OrigParent")
			local parent = workspace.Yangon1to1.Buildings.Shell:FindFirstChild(path or "", true) or workspace.Yangon1to1.Buildings.Shell
			d.Parent = parent
			n += 1
		end
		store:Destroy()
	end
	local ko = ReplicatedStorage.YgnKit:FindFirstChild("KeepOut")
	local b = ko and ko:FindFirstChild("gems_museum")
	if b then
		b:Destroy()
	end
	return "undone, " .. n .. " shells back"
end

function G.build(): string
	G.undo()
	local F = G.frame()
	local Y = workspace.Yangon1to1
	local root = Instance.new("Model")
	root.Name = "GemsMuseum"
	root:SetAttribute("Built", "2026-11-30")
	root:SetAttribute("Source", "tools/yangon/GemsMuseum.luau")
	local function at(x: number, y: number, z: number): CFrame
		return F * CFrame.new(x, y, z)
	end
	-- the shell to storage, the client kit kept out of the footprint
	local shell = findShell() :: BasePart
	local store = Instance.new("Folder")
	store.Name = "GemsMuseum_old"
	store.Parent = ServerStorage
	shell:SetAttribute("OrigParent", shell.Parent.Name)
	shell.Parent = store
	local kb = Instance.new("Part")
	kb.Name = "gems_museum"
	kb.Anchored, kb.CanCollide, kb.CanQuery, kb.CanTouch = true, false, false, false
	kb.Transparency = 1
	kb.Size = Vector3.new(W + 30, 400, D + 30)
	kb.CFrame = F + Vector3.new(0, 200, 0)
	kb.Parent = ReplicatedStorage.YgnKit.KeepOut

	-- plinth (the ground slopes ~5 studs across the site) and the ground-floor slab
	part(root, "Plinth", Vector3.new(W + 2, 10, D + 2), at(0, -4, 0), CREAM2, Enum.Material.Concrete, true)
	-- no terrain inside the building (the west ground is higher than the floor)
	workspace.Terrain:FillBlock(at(0, 1.05 + 40, 0), Vector3.new(W + 2, 80, D + 2), Enum.Material.Air)
	-- walls: four sides, solid
	local walls = Instance.new("Folder")
	walls.Name = "Walls"
	walls.Parent = root
	local function wall(name: string, cf: CFrame, len: number)
		part(walls, name, Vector3.new(len, TOP + 1, 1.2), cf * CFrame.new(0, (TOP + 1) / 2 + 1, 0), CREAM, Enum.Material.SmoothPlastic, true)
	end
	-- (each wall's -Z faces out)
	wall("East", at(-W / 2 + 0.6, 0, 0) * CFrame.Angles(0, math.rad(90), 0), D) -- east = local -X
	wall("West", at(W / 2 - 0.6, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), D)
	wall("North", at(0, 0, D / 2 - 0.6) * CFrame.Angles(0, math.pi, 0), W)
	-- the south side is the balcony face: its back wall stands 6 studs in
	part(walls, "SouthBack", Vector3.new(W - 2.4, TOP + 1, 1.2), at(0, (TOP + 1) / 2 + 1, -D / 2 + 6.6), MAROON, Enum.Material.SmoothPlastic, true)

	-- floor lines (a slim cream band at every floor) and windows on the east, west and north faces
	local win = Instance.new("Folder")
	win.Name = "Windows"
	win.Parent = root
	local function face(cf: CFrame, len: number, bay: number, skip: ((number, number) -> boolean)?)
		-- cf: the face's middle at its foot, -Z out
		for f = 0, FLOORS - 1 do
			local y = 1 + f * FH
			part(win, "Band", Vector3.new(len, 0.8, 0.6), cf * CFrame.new(0, y + FH, -0.85), CREAM2)
			local n = math.floor(len / bay)
			for k = 0, n - 1 do
				local x = -len / 2 + bay * (k + 0.5) + (len - n * bay) / 2
				if not (skip and skip(x, f)) then
					-- a tall recessed bay: dark glass, a maroon band over it, cream jambs
					part(win, "Glass", Vector3.new(bay - 4.6, 6.2, 0.2), cf * CFrame.new(x, y + 4.2, -0.65), GLASS, Enum.Material.Glass)
					part(win, "Lintel", Vector3.new(bay - 4.6, 1.6, 0.3), cf * CFrame.new(x, y + 8.3, -0.72), MAROON)
					for _, s in { -1, 1 } do
						part(win, "Jamb", Vector3.new(0.5, 7.8, 0.6), cf * CFrame.new(x + s * (bay - 4.6) / 2, y + 4.9, -0.85), CREAM2)
					end
					part(win, "Sill", Vector3.new(bay - 3.8, 0.4, 0.9), cf * CFrame.new(x, y + 1.0, -1.0), CREAM2)
				end
			end
		end
	end
	local PORCH_Z = -D / 2 + 26 -- the porch's middle along the east face (beside the tower)
	face(at(-W / 2, 0, 0) * CFrame.Angles(0, math.rad(90), 0), D, 10.5, function(x: number, f: number)
		-- (east face local x runs south->north: x = -z) the porch covers the ground and first floors there
		return f <= 1 and math.abs(-x - PORCH_Z) < 11 or -x < -D / 2 + 12
	end)
	face(at(W / 2, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), D, 10.5)
	face(at(0, 0, D / 2) * CFrame.Angles(0, math.pi, 0), W, 10.5)

	-- the south balconies: a slab and a solid cream balustrade at every floor, square columns between bays
	local bal = Instance.new("Folder")
	bal.Name = "Balconies"
	bal.Parent = root
	for f = 0, FLOORS - 1 do
		local y = 1 + f * FH
		if f > 0 then
			part(bal, "Slab", Vector3.new(W - 2, 0.9, 6.4), at(0, y, -D / 2 + 3.2), CREAM2, Enum.Material.Concrete, true)
			part(bal, "Balustrade", Vector3.new(W - 2, 3.4, 0.8), at(0, y + 2.1, -D / 2 + 0.4), CREAM)
		end
		-- doors and windows in the back wall
		for x = -W / 2 + 8, W / 2 - 8, 11 do
			part(bal, "Door", Vector3.new(6, 7, 0.2), at(x, y + 3.6, -D / 2 + 5.9), GLASS, Enum.Material.Glass)
		end
	end
	part(bal, "Roof", Vector3.new(W - 2, 1, 6.4), at(0, TOP + 1.4, -D / 2 + 3.2), CREAM2, Enum.Material.Concrete, true)
	for x = -W / 2 + 1, W / 2 - 1, (W - 2) / 6 do
		part(bal, "Column", Vector3.new(1.4, TOP + 1, 1.4), at(x, (TOP + 1) / 2 + 1, -D / 2 + 0.8), CREAM, Enum.Material.SmoothPlastic, true)
	end

	-- the parapet and the red tiled roof: slopes down all round a flat middle
	part(root, "Parapet", Vector3.new(W + 0.6, 1.6, D + 0.6), at(0, TOP + 2.2, 0), CREAM2)
	local roof = Instance.new("Folder")
	roof.Name = "Roof"
	roof.Parent = root
	part(roof, "Flat", Vector3.new(W - 36, 0.6, D - 36), at(0, TOP + 9.6, 0), Color3.fromRGB(120, 122, 118), Enum.Material.Concrete, true)
	local run, rise = 18, 8
	local slope = math.sqrt(run * run + rise * rise)
	local ang = math.atan2(rise, run)
	for _, s in { { 0, -D / 2 + run / 2 + 0.5, 0, W }, { 0, D / 2 - run / 2 - 0.5, math.pi, W }, { -W / 2 + run / 2 + 0.5, 0, math.pi / 2, D }, { W / 2 - run / 2 - 0.5, 0, -math.pi / 2, D } } do
		-- (-Z of this frame points down the slope, outwards)
		local cf = at(s[1], TOP + 3 + rise / 2, s[2]) * CFrame.Angles(0, s[3], 0) * CFrame.Angles(-ang, 0, 0)
		part(roof, "Slope", Vector3.new(s[4] - 1, 0.8, slope), cf, TILE, Enum.Material.SmoothPlastic, true)
	end

	-- the round stair tower at the south-east corner, taller than the roof, two columns of small windows
	local tc = at(-W / 2 + 3, 0, -D / 2 + 3)
	local R, TH = 9, TOP + 10
	local tw = part(root, "Tower", Vector3.new(TH, R * 2, R * 2), tc * CFrame.new(0, TH / 2 + 1, 0) * CFrame.Angles(0, 0, math.rad(90)), CREAM, Enum.Material.SmoothPlastic, true)
	tw.Shape = Enum.PartType.Cylinder
	local cap = part(root, "TowerCap", Vector3.new(1.2, R * 2 + 1, R * 2 + 1), tc * CFrame.new(0, TH + 1.6, 0) * CFrame.Angles(0, 0, math.rad(90)), CREAM2)
	cap.Shape = Enum.PartType.Cylinder
	-- the windows face south-east (between the two faces)
	local out = Vector3.new(-1, 0, -1).Unit
	for f = 0, FLOORS do
		for _, a in { -24, 24 } do
			local dir = (CFrame.Angles(0, math.rad(a), 0) * CFrame.new(out)).Position
			local p = tc * CFrame.new(dir * (R + 0.1))
			for j = 0, 1 do
				local y = 3 + f * FH + j * 4.4
				local w = part(root, "TowerWindow", Vector3.new(2.6, 2.8, 0.3), CFrame.lookAt((p * CFrame.new(0, y, 0)).Position, (p * CFrame.new(0, y, 0)).Position + (F.Rotation * dir)), GLASS, Enum.Material.Glass)
				local _ = w
			end
		end
	end

	-- the arched entrance porch on the east face beside the tower
	local porch = Instance.new("Folder")
	porch.Name = "Porch"
	porch.Parent = root
	local pf = at(-W / 2, 0, PORCH_Z) * CFrame.Angles(0, math.rad(90), 0) -- -Z out of the east face
	local PW, PD, PH = 20, 9, 21
	local AR = 5.5 -- the arch's radius
	local open = AR * 2
	for _, s in { -1, 1 } do
		part(porch, "Pier", Vector3.new((PW - open) / 2, PH, PD), pf * CFrame.new(s * (open / 2 + (PW - open) / 4), PH / 2 + 1, -PD / 2), CREAM, Enum.Material.SmoothPlastic, true)
	end
	-- the arch: a solid top with a half-round opening cut by stepping blocks round the curve
	local springY = 1 + PH - AR - 3.5
	part(porch, "Head", Vector3.new(PW, PH - (springY + AR) + 1, PD), pf * CFrame.new(0, (springY + AR + PH + 1) / 2, -PD / 2), CREAM, Enum.Material.SmoothPlastic, true)
	part(porch, "Floor", Vector3.new(PW, 6, PD), pf * CFrame.new(0, -2, -PD / 2), CREAM2, Enum.Material.Concrete, true)
	local steps = 9
	for k = 0, steps - 1 do
		local a0 = math.pi * k / steps
		local a1 = math.pi * (k + 1) / steps
		local xa, xb = math.cos(a0) * AR, math.cos(a1) * AR
		local ya = math.sin((a0 + a1) / 2) * AR
		local wv = math.abs(xa - xb)
		local xm = (xa + xb) / 2
		-- fill between the curve and the head above it
		local hgt = AR - ya + 0.05
		part(porch, "ArchFill", Vector3.new(wv + 0.05, hgt, PD), pf * CFrame.new(xm, springY + ya + hgt / 2, -PD / 2), CREAM, Enum.Material.SmoothPlastic, true)
	end
	-- the name on the porch (real name as plain text; a round pediment disc read wrong, left off)
	local sign = part(porch, "Sign", Vector3.new(PW - 2, 3, 0.3), pf * CFrame.new(0, springY + AR + 3.2, -PD - 0.2), Color3.fromRGB(34, 64, 150))
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 30
	g.LightInfluence = 0.4
	g.Parent = sign
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.TextWrapped = true
	t.Text = "MYANMA GEMS MUSEUM\nAND GEMS MART"
	t.Parent = g
	-- the door in the east wall behind the arch (glass, standing open: the doorway is open)
	local ew = walls:FindFirstChild("East") :: BasePart
	-- cut the doorway: split the east wall around it
	do
		local cf, sz = ew.CFrame, ew.Size
		local zc = -(PORCH_Z) -- (in the wall's own X: the east wall's local X runs north->south reversed)
		local lx = (ew.CFrame:PointToObjectSpace((pf * CFrame.new(0, 0, 0)).Position)).X
		local dw, dh = open - 1, springY + AR - 2
		local x0, x1 = lx - dw / 2, lx + dw / 2
		local bottom = -sz.Y / 2
		local function pieceX(a: number, b: number, ya: number, yb: number)
			if b - a > 0.05 and yb - ya > 0.05 then
				local p = ew:Clone()
				p.Size = Vector3.new(b - a, yb - ya, sz.Z)
				p.CFrame = cf * CFrame.new((a + b) / 2, (ya + yb) / 2, 0)
				p.Parent = walls
			end
		end
		pieceX(-sz.X / 2, x0, bottom, sz.Y / 2)
		pieceX(x1, sz.X / 2, bottom, sz.Y / 2)
		pieceX(x0, x1, bottom + dh, sz.Y / 2)
		ew:Destroy()
		local _ = zc
	end
	-- steps up to the floor
	-- (the floor is 1 over the frame; the east ground is ~4-5 under it)
	for k = 0, 5 do
		local top = 1 - k * 0.85
		part(porch, "Step", Vector3.new(open + 2, top + 6, 2), pf * CFrame.new(0, (top - 6) / 2, -PD - 1 - k * 2), CREAM2, Enum.Material.Concrete, true)
	end

	-- the grounds on the south-east: a lawn edge with flower beds in red-and-yellow kerbs, a pine, a flagpole
	local gr = Instance.new("Folder")
	gr.Name = "Grounds"
	gr.Parent = root
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { root, Y.Buildings }
	local function groundAt(cf: CFrame): number?
		local p = cf.Position
		local r = workspace:Raycast(Vector3.new(p.X, p.Y + 40, p.Z), Vector3.new(0, -80, 0), rp)
		return r and r.Position.Y
	end
	for k, z in { -D / 2 - 14, -D / 2 - 26 } do
		local bed = at(-W / 4 + k * 10, 0, z)
		local gy = groundAt(bed)
		if gy then
			local len = 40
			for j = 0, math.floor(len / 2) - 1 do
				part(gr, "Kerb", Vector3.new(2, 0.6, 0.6), CFrame.new(Vector3.new(0, gy + 0.3, 0) + (bed * CFrame.new(-len / 2 + 1 + j * 2, 0, -2.5)).Position * Vector3.new(1, 0, 1)) * F.Rotation, if j % 2 == 0 then Color3.fromRGB(200, 40, 40) else Color3.fromRGB(240, 200, 40), Enum.Material.SmoothPlastic)
			end
			for j = 0, 9 do
				local p = (bed * CFrame.new(-len / 2 + 2 + j * 4, 0, 0)).Position
				local fl = part(gr, "Flowers", Vector3.new(3, 1.6, 3.6), CFrame.new(p.X, gy + 0.6, p.Z) * F.Rotation, if j % 3 == 0 then Color3.fromRGB(200, 40, 60) elseif j % 3 == 1 then Color3.fromRGB(240, 200, 60) else Color3.fromRGB(70, 120, 50), Enum.Material.Grass)
				fl.Shape = Enum.PartType.Ball
			end
		end
	end
	-- the tall pine by the east face (photo: right of the porch)
	local pine = at(-W / 2 - 16, 0, PORCH_Z + 18)
	local py = groundAt(pine)
	if py then
		part(gr, "PineTrunk", Vector3.new(1.4, 40, 1.4), CFrame.new(pine.Position.X, py + 20, pine.Position.Z), Color3.fromRGB(80, 60, 44), Enum.Material.Wood, true)
		for j = 0, 7 do
			local r = 7 - j * 0.75
			local c = part(gr, "PineCrown", Vector3.new(2.6, r * 2, r * 2), CFrame.new(pine.Position.X, py + 12 + j * 4, pine.Position.Z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 70, 44), Enum.Material.Grass)
			c.Shape = Enum.PartType.Cylinder
		end
	end
	-- the flagpole off the south-east corner with the Myanmar flag
	local fp = at(-W / 2 + 22, 0, -D / 2 - 34)
	local fy = groundAt(fp)
	if fy then
		part(gr, "FlagPole", Vector3.new(0.6, 40, 0.6), CFrame.new(fp.Position.X, fy + 20, fp.Position.Z), Color3.fromRGB(220, 220, 224), Enum.Material.Metal, true)
		local fcf = CFrame.new(fp.Position.X, fy + 35, fp.Position.Z) * F.Rotation * CFrame.new(-4.6, 0, 0)
		for i, c in { Color3.fromRGB(254, 203, 0), Color3.fromRGB(52, 178, 51), Color3.fromRGB(234, 40, 57) } do
			part(gr, "Flag", Vector3.new(9, 1.8, 0.1), fcf * CFrame.new(0, 1.8 - (i - 1) * 1.8, 0), c, Enum.Material.Fabric)
		end
		local star = part(gr, "FlagStar", Vector3.new(2.2, 2.2, 0.12), fcf * CFrame.Angles(0, 0, math.rad(45)), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
		local _ = star
	end

	root.Parent = Y.Landmarks
	local n = 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return "GemsMuseum: " .. n .. " parts"
end

return G
