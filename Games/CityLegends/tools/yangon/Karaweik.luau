--[[
	Karaweik (Studio, Edit mode; 2026-12-26): puts the imported Karaweik Palace on Kandawgyi lake, 1:1 (3 studs = 1 m).

	Model: imports/sync/karaweik/karaweik.glb, made by tools/yangon/karaweik.py (6 MeshParts, 33,982 triangles).
	Vault note: "City Legends/2026-12-26 Karaweik - study and model.md".

	1. The mesh is online: Model 86361911924926 (InsertService:LoadAsset). Or import karaweik.glb (no scaling: 1 unit = 1 stud) and upload the four pictures from the same folder.
	2. local K = require(<this as a ModuleScript>:Clone())
	   print(K.place(importedModel, workspace.Yangon1to1.Landmarks, {
	       color = "rbxassetid://132786830892424", -- karaweik_atlas.png
	       metal = "rbxassetid://90292037810190", -- karaweik_metal.png
	       rough = "rbxassetid://73455523362888", -- karaweik_rough.png
	       glow = "rbxassetid://80619724629929",  -- karaweik_glow.png (night: floodlit gold and white walls); leave out = no glow
	   }))
	3. print(K.clearGate(), K.shoreRamp()): the false block of flats on the shore goes, a paved ramp comes.
	Undo: destroy Landmarks.Karaweik. Running it again replaces the old one.

	Frame of the model: X = north side, Y = up from the water, Z = to the stern; the birds look along -Z (west, over the lake).
]]
local M = {}

-- the model's zero: middle line of the barge, on the water. From the mapped outline (OpenStreetMap way 117381678) through
-- geo.py's numbers; water = the lake level in terrain_P8_state (12.0 m x 3). Birds look west, 9.92 degrees north of it.
M.ORIGIN = Vector3.new(38934.83, 36, 38213.19)
M.LOOK = Vector3.new(-0.98505, 0, -0.17227)
M.GLOW = 0.3 -- strength of the night glow (Shwedagon near the camera: 0.16 on plain gold; this mask is darker, mean 0.35)
M.TINT = Color3.fromRGB(255, 226, 176)

-- box centre and size of every mesh in the model's frame, studs (karaweik_place.json); thin = many thin parts
local MESHES = {
	Karaweik_Birds = { centre = Vector3.new(0, 24.3, -60.9498), size = Vector3.new(137.52, 54.6, 112.5996), thin = false },
	Karaweik_Hull = { centre = Vector3.new(0, 26.88, 24.45), size = Vector3.new(134.16, 62.76, 228.9), thin = false },
	Karaweik_Hall = { centre = Vector3.new(0, 34.665, 9.3), size = Vector3.new(123.66, 43.17, 157.0269), thin = false },
	Karaweik_Roofs = { centre = Vector3.new(0, 45.4103, 8.1), size = Vector3.new(133.0778, 38.1795, 162.7178), thin = true },
	Karaweik_Tower = { centre = Vector3.new(0, 77.625, 8.55), size = Vector3.new(46.8937, 94.05, 46.8937), thin = true },
	Karaweik_Details = { centre = Vector3.new(0, 28.425, 58.0867), size = Vector3.new(131.853, 74.85, 271.4265), thin = true },
}

-- What you can bump into or stand on: simple unseen boxes, metres in the build frame.
-- { along0, along1, side0, side1, up0, up1 }; "both" = the same on the south hull.
local BOXES = {
	{ -30, 32.4, 5, 22.2, -1.5, 4.42, both = true }, -- hull and deck
	{ -38.4, -30.2, 9.4, 17.8, -1, 8.4, both = true }, -- bird
	{ -33.8, -26.2, 5.2, 22, -1, 4.2, both = true }, -- wings
	{ -19.35, 25.35, 7.25, 19.95, 4.42, 9.4, both = true }, -- hall
	{ -22.4, 28.6, 10.35, 16.85, 4.42, 12.5, both = true }, -- its end bays
	{ -16.3, 21.85, 10.85, 16.35, 9.4, 16.5, both = true }, -- upper hall
	{ -11.4, 17.1, -7.3, 7.3, 3.4, 11, both = false }, -- middle house
	{ -11.4, 17.1, -3.4, 3.4, 11, 17.5, both = false },
	{ -3.1, 8.8, -6, 6, 11, 23, both = false }, -- tower
	{ -14.4, -11.4, -5.1, 5.1, 3.45, 4.36, both = false }, -- front and rear terrace
	{ 17.1, 21.45, -5.1, 5.1, 3.45, 4.36, both = false },
	{ 21.45, 56, -1.95, 1.95, 3.63, 4.38, both = false }, -- bridge
	{ -25.7, 32.2, 21.72, 21.88, 4.42, 5.75, both = true }, -- railings
	{ -24.6, -15, 5.32, 5.48, 4.42, 5.75, both = true },
	{ 21.9, 32.2, 5.32, 5.48, 4.42, 5.75, both = true },
	{ -14.28, -14.12, -4.9, 4.9, 4.36, 5.7, both = false },
	{ 21.17, 21.33, 2.3, 4.9, 4.36, 5.7, both = true },
	{ 21.8, 56, 1.71, 1.87, 4.38, 5.43, both = true },
}

-- sloping floors: { along0, up0, along1, up1, side, half width, thickness }, the top runs from the first to the second point
local SLOPES = {
	{ 32.2, 4.42, 34.9, 5.2, 13.6, 7.9, 0.8, both = true }, -- the stern climbs
	{ 34.9, 5.2, 39.5, 8.1, 13.6, 6.5, 0.8, both = true },
	{ 39.5, 8.1, 42.55, 12.2, 13.6, 4.9, 0.8, both = true },
	{ 42.55, 12.2, 44.65, 19.3, 13.6, 3.9, 0.8, both = true },
	{ 56, 4.38, 64.6, 2.75, 0, 1.95, 0.7, both = false }, -- the bridge comes down to the shore
	{ 56, 5.43, 64.4, 3.85, 1.79, 0.08, 1, both = true }, -- with its railings
}

local S = 3 -- studs a metre

function M.frame(): CFrame
	return CFrame.lookAlong(M.ORIGIN, M.LOOK)
end

local function baseName(name: string): string?
	for key in MESHES do
		if string.sub(name, 1, #key) == key then
			return key
		end
	end
	return nil
end

-- How the importer set the whole model down (turned or moved), found from where the birds stand from the tower.
-- Undoing that and adding our own frame puts every part right, whatever the importer did with the file's axes.
local function importFrame(parts: { [string]: MeshPart }): CFrame
	local a, b = MESHES.Karaweik_Tower.centre, MESHES.Karaweik_Birds.centre
	local want = b - a
	local got = parts.Karaweik_Birds.Position - parts.Karaweik_Tower.Position
	if math.abs(got.Magnitude - want.Magnitude) > 1 or math.abs(got.Y - want.Y) > 1 then
		return CFrame.identity -- the places in the file got lost: handled by the caller
	end
	local turn = CFrame.Angles(0, math.atan2(-got.X, -got.Z) - math.atan2(-want.X, -want.Z), 0)
	return CFrame.new(parts.Karaweik_Birds.Position - turn * b) * turn
end

local function collider(cf: CFrame, size: Vector3, parent: Instance)
	local p = Instance.new("Part")
	p.Name = "Solid"
	p.Anchored = true
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
end

local function solids(frame: CFrame, parent: Instance): number
	local n = 0
	for _, b in BOXES do
		for _, side in if b.both then { 1, -1 } else { 1 } do
			-- model frame: X = 3 x side (north), Y = 3 x up, Z = 3 x along
			local mid = Vector3.new(side * (b[3] + b[4]) / 2, (b[5] + b[6]) / 2, (b[1] + b[2]) / 2) * S
			collider(frame * CFrame.new(mid), Vector3.new(b[4] - b[3], b[6] - b[5], b[2] - b[1]) * S, parent)
			n += 1
		end
	end
	for _, s in SLOPES do
		for _, side in if s.both then { 1, -1 } else { 1 } do
			local p = Vector3.new(side * s[5], s[2], s[1]) * S
			local q = Vector3.new(side * s[5], s[4], s[3]) * S
			local cf = CFrame.lookAt((p + q) / 2, q) * CFrame.new(0, -s[7] * S / 2, 0)
			collider(frame * cf, Vector3.new(s[6] * 2, s[7], (q - p).Magnitude / S) * S, parent)
			n += 1
		end
	end
	return n
end

type Pictures = { color: string, metal: string?, rough: string?, glow: string? }

function M.place(imported: Instance, parent: Instance, ids: Pictures): string
	local parts: { [string]: MeshPart } = {}
	for _, d in imported:GetDescendants() do
		local key = if d:IsA("MeshPart") then baseName(d.Name) else nil
		if key then
			assert(not parts[key], "two meshes named " .. key)
			parts[key] = d :: MeshPart
		end
	end
	for key in MESHES do
		assert(parts[key], key .. " is missing: import karaweik.glb again")
	end

	local frame = M.frame()
	local from = importFrame(parts)
	local lost = from == CFrame.identity and (parts.Karaweik_Birds.Position - MESHES.Karaweik_Birds.centre).Magnitude > 1
	local notes = {}

	local model = Instance.new("Model")
	model.Name = "Karaweik"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	for key, m in MESHES do
		local p = parts[key]
		local off = (p.Size - m.size).Magnitude
		if off > 0.5 then -- the importer scaled the file: the true size counts
			table.insert(notes, string.format("%s came in %.1f studs off in size, corrected", key, off))
			p.Size = m.size
		end
		-- places lost: the project's rule for .glb files is that a part stands right without any turn
		p.CFrame = if lost then frame * CFrame.new(m.centre) else frame * from:Inverse() * p.CFrame
		local miss = (p.Position - frame * m.centre).Magnitude
		assert(miss < 0.5, string.format("%s would stand %.1f studs off its place", key, miss))
		p.Name = key
		p.Anchored = true
		p.CanCollide = false -- the Solid boxes do that
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = key ~= "Karaweik_Details"
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.new(1, 1, 1)
		p.TextureID = ""
		for _, c in p:GetChildren() do
			if c:IsA("SurfaceAppearance") then
				c:Destroy()
			end
		end
		local sa = Instance.new("SurfaceAppearance")
		sa.ColorMapContent = Content.fromUri(ids.color)
		if ids.metal then
			sa.MetalnessMapContent = Content.fromUri(ids.metal)
		end
		if ids.rough then
			sa.RoughnessMapContent = Content.fromUri(ids.rough)
		end
		if ids.glow then
			sa.EmissiveMaskContent = Content.fromUri(ids.glow)
			sa.EmissiveTint = M.TINT
			sa.EmissiveStrength = 0 -- (WorldFx turns it on with the street lamps: tag FacadeNight, attribute Glow)
			p:SetAttribute("Glow", M.GLOW)
			p:AddTag("FacadeNight")
		end
		sa.Parent = p
		p.Parent = model
		-- after parenting (it does not stick before)
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = if m.thin then Enum.RenderFidelity.Precise else Enum.RenderFidelity.Automatic
	end
	local solid = Instance.new("Folder")
	solid.Name = "Solids"
	solid.Parent = model
	local n = solids(frame, solid)
	model.PrimaryPart = parts.Karaweik_Hull
	model.WorldPivot = frame

	local old = parent:FindFirstChild("Karaweik")
	if old then
		old:Destroy()
	end
	model.Parent = parent
	table.insert(notes, string.format("6 meshes and %d unseen boxes at (%.1f, %.1f, %.1f)", n, frame.X, frame.Y, frame.Z))
	return "Karaweik placed: " .. table.concat(notes, "; ")
end

-- The generator had made a 22 m block of flats of the small gate on the shore (OpenStreetMap way 1557971603), right where
-- the bridge lands. Its one shell and its one kit record go (26 Dec). The gate itself is not built: no photo found.
function M.clearGate(): string
	local root = workspace.Yangon1to1.Buildings.Shell.Cell_21_21
	for _, c in root:GetChildren() do
		if c.Name == "KW4" and c:GetAttribute("T") == "152_149" then
			c:Destroy()
			local d = game:GetService("ReplicatedStorage").YgnKit.Data_P8:FindFirstChild("152_149")
			if d then
				d:Destroy()
			end
			return "block at the gate removed"
		end
	end
	return "already gone"
end

-- The access road lies 6 studs lower than the lawn: a paved ramp from its kerb up to the bridge (26 Dec), cut into the bank.
function M.shoreRamp(): string
	local k = workspace.Yangon1to1.Landmarks.Karaweik
	local old = k:FindFirstChild("Shore")
	if old then
		old:Destroy()
	end
	local shore = Instance.new("Folder")
	shore.Name = "Shore"
	local frame = M.frame()
	local a, b = Vector3.new(0, 8.3, 192.5), Vector3.new(0, 1.45, 221) -- top of the ramp: at the bridge, at the kerb
	local long = (b - a).Magnitude
	local at = frame * CFrame.lookAt((a + b) / 2, b)
	local T = workspace.Terrain
	-- (the smoothed ground stands about 1 stud over what is cut: 2.4 under the paving)
	T:FillBlock(at * CFrame.new(0, -6.4, 0), Vector3.new(16, 8, long), Enum.Material.Grass)
	T:FillBlock(at * CFrame.new(0, 3, 0), Vector3.new(16, 10.8, long), Enum.Material.Air)
	local function slab(name: string, x: number, up: number, size: Vector3, tone: Color3, variant: string)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size = size
		p.Material = Enum.Material.Pavement
		p.MaterialVariant = variant
		p.Color = tone
		p.CFrame = at * CFrame.new(x, up, 0)
		p.Parent = shore
	end
	slab("Ramp", 0, -1.5, Vector3.new(12, 3, long), Color3.fromRGB(178, 187, 203), "YgnPaversMall")
	for _, x in { -6.45, 6.45 } do
		slab("Kerb", x, -1.25, Vector3.new(0.9, 3.6, long), Color3.fromRGB(150, 150, 146), "")
	end
	shore.Parent = k
	return "ramp placed"
end

return M
