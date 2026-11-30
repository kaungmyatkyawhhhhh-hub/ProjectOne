-- VenueFixes30Nov (30 Nov 2026): small 1:1 fixes to venues already built, compared with dated photos.
-- Edit mode, ServerStorage.ClaudeTools: `require(tools.VenueFixes30Nov:Clone()).central()`.
-- Each step can be run again (it rebuilds its own folder); undo with `.centralUndo()`.
--
-- The Central (Irrawaddy photo, Oct 2026: build/landmarks/central/refs/2026-10_corner_sign_round_building_irrawaddy.jpg;
-- tenant plan Sep 2025: ...2025-09_boulevard_directory_plan.jpg):
--   1. the lawn round the letters: a low clipped hedge (not bushy clumps) and steel posts with chain swags
--   2. the round building: clear glass in dark frames (the glass tile toned to neutral grey, not blue)
--   3. the shop row and other glass: the same tile toned warm grey; shopfront tile toned warm
--   4. the plan's "Water Fountain": ground jets on a granite pad on the paving south-east of the round building
--   5. the towers: bare grey-beige concrete frame with deep balconies (tile central_tower_frame, Image 105855964181294,
--      drawn by tools/yangon/city/landmark_textures_central2.py, file imports/textures/central/central_tower_frame_b.png; working upload 70897962339117) in place of the grey
--      window tile 119279946372388, on the new wall skins AND on the map's old shells (Massing) that stand outside them
-- Not built: the bronze "Thinker" on a cream plinth at the walking street's corner end (the mesh generator refuses a
-- human figure; the only Creator Store "thinker" models are Roblox avatars).
local M = {}

local function root()
	return workspace.Yangon1to1.Landmarks.TheCentral
end

local function keepFolder()
	local old = game:GetService("ServerStorage"):FindFirstChild("TheCentral_old")
	local keep = old:FindFirstChild("Look30Nov")
	if not keep then
		keep = Instance.new("Folder")
		keep.Name = "Look30Nov"
		keep.Parent = old
	end
	return keep
end

local function part(parent, name, size, cf, color, mat, props)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	for k, v in props or {} do
		p[k] = v
	end
	p.Parent = parent
	return p
end

-- (the first upload of the frame tile, 105855964181294, was approved but never loaded: the re-saved copy works)
local TOWER_OLD, TOWER_NEW = "rbxassetid://119279946372388", "rbxassetid://70897962339117"
local GLASS, SHOP2 = "rbxassetid://96608371119569", "rbxassetid://75906236450941"

function M.central(): string
	local R = root()
	local cs = R.CornerSign
	local keep = keepFolder()
	local notes = {}
	-- 1. hedge and chains
	local sx, sz, n, gy = 0, 0, 0, 0
	for _, d in cs:GetChildren() do
		if d.Name == "Lawn" then
			sx += d.Position.X
			sz += d.Position.Z
			n += 1
			gy = math.max(gy, d.Position.Y + d.Size.Y / 2)
		end
	end
	local cx, cz = sx / n, sz / n
	local pts = {}
	for _, d in cs:GetChildren() do
		if d:IsA("Model") and d.Name == "Low" then
			d:SetAttribute("OrigParent", "TheCentral.CornerSign")
			d.Parent = keep
		end
	end
	for _, d in keep:GetChildren() do
		if d:IsA("Model") and d.Name == "Low" then
			local cf = d:GetBoundingBox()
			table.insert(pts, { cf.Position, math.atan2(cf.Position.Z - cz, cf.Position.X - cx) })
		end
	end
	table.sort(pts, function(a, b)
		return a[2] < b[2]
	end)
	local old = cs:FindFirstChild("Hedge")
	if old then
		old:Destroy()
	end
	local hedge = Instance.new("Folder")
	hedge.Name = "Hedge"
	for i = 1, #pts do
		local a, b = pts[i][1], pts[i % #pts + 1][1]
		local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
		if d.Magnitude < 24 and d.Magnitude > 0.5 then
			local mid = Vector3.new((a.X + b.X) / 2, gy + 0.75 - 0.2, (a.Z + b.Z) / 2)
			part(hedge, "HedgeBox", Vector3.new(2.2, 1.5, d.Magnitude + 2.6), CFrame.lookAt(mid, mid + d), Color3.fromRGB(62, 96, 44), Enum.Material.LeafyGrass, { CastShadow = true })
		end
	end
	local bl = {}
	for _, d in cs:GetChildren() do
		if d.Name == "Bollard" then
			table.insert(bl, { d, math.atan2(d.Position.Z - cz, d.Position.X - cx) })
		end
	end
	table.sort(bl, function(a, b)
		return a[2] < b[2]
	end)
	for i = 1, #bl do
		local A, B = bl[i][1], bl[i % #bl + 1][1]
		local a = A.Position + Vector3.new(0, A.Size.Y / 2 - 0.5, 0)
		local b = B.Position + Vector3.new(0, B.Size.Y / 2 - 0.5, 0)
		local L = (b - a).Magnitude
		if L < 30 then
			local m = (a + b) / 2 - Vector3.new(0, math.min(1.2, L * 0.08), 0)
			for _, seg in { { a, m }, { m, b } } do
				part(hedge, "Chain", Vector3.new(0.18, 0.18, (seg[2] - seg[1]).Magnitude), CFrame.lookAt((seg[1] + seg[2]) / 2, seg[2]), Color3.fromRGB(196, 198, 200), Enum.Material.Metal)
			end
		end
	end
	hedge.Parent = cs
	table.insert(notes, "hedge " .. #pts)
	-- 2, 3, 5. glass and tower tiles
	local nt = 0
	for _, t in R:GetDescendants() do
		if t:IsA("Texture") then
			if t:GetAttribute("LookOrigColor") == nil then
				t:SetAttribute("LookOrigColor", t.Color3)
			end
			local par = t.Parent
			if t.Texture == SHOP2 then
				t.Color3 = Color3.fromRGB(214, 204, 194)
			elseif t.Texture == GLASS and par.Parent and par.Parent.Name == "Rotunda" then
				t.Color3 = Color3.fromRGB(150, 148, 146)
			elseif t.Texture == GLASS then
				t.Color3 = Color3.fromRGB(168, 166, 162)
			elseif t.Texture == TOWER_OLD then
				t:SetAttribute("LookOrigTexture", TOWER_OLD)
				t.Texture = TOWER_NEW
				nt += 1
			end
		end
	end
	for _, g in R.Rotunda:GetChildren() do
		if g.Name == "Glass" then
			if g:GetAttribute("LookOrigColor") == nil then
				g:SetAttribute("LookOrigColor", g.Color)
			end
			g.Color = Color3.fromRGB(58, 66, 70)
		end
	end
	for _, w in R.Towers:GetDescendants() do
		if w:IsA("BasePart") and w.Name == "Wall" then
			if w:GetAttribute("LookOrigColor") == nil then
				w:SetAttribute("LookOrigColor", w.Color)
			end
			w.Color = Color3.fromRGB(176, 172, 160)
		end
	end
	-- the map's old tower shells (Massing) stand up to a few studs outside the new wall skins, so their window
	-- pattern showed: plain concrete colour and the frame tile on their four sides too
	local tw0
	for _, w in R.Towers:GetDescendants() do
		if w:IsA("BasePart") and w.Name == "Wall" and w:FindFirstChildOfClass("Texture") then
			tw0 = w:FindFirstChildOfClass("Texture")
			break
		end
	end
	for _, m in R.Massing:GetChildren() do
		if m:IsA("BasePart") and not m:FindFirstChild("FrameTile30Nov") then
			m:SetAttribute("LookOrigColor", m.Color)
			m:SetAttribute("LookOrigMaterial", m.Material.Name)
			m:SetAttribute("LookOrigVariant", m.MaterialVariant)
			m.Material = Enum.Material.SmoothPlastic
			m.MaterialVariant = ""
			m.Color = Color3.fromRGB(176, 172, 160)
			for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
				local t = Instance.new("Texture")
				t.Name = "FrameTile30Nov"
				t.Texture = TOWER_NEW
				t.Face = face
				t.StudsPerTileU = tw0.StudsPerTileU
				t.StudsPerTileV = tw0.StudsPerTileV
				t.OffsetStudsV = tw0.OffsetStudsV
				t.Color3 = tw0.Color3
				t.Parent = m
			end
		end
	end
	table.insert(notes, "tower tiles " .. nt)
	-- 4. ground jets
	local f = R:FindFirstChild("Fountain")
	if f then
		f:Destroy()
	end
	local F = Instance.new("Folder")
	F.Name = "Fountain"
	local C = Vector3.new(35025, 45.3, 25529)
	local U = Vector3.new(0.82, 0, 0.57).Unit
	local V = Vector3.new(-U.Z, 0, U.X)
	local function at(u, v, y)
		return C + U * u + V * v + Vector3.new(0, y, 0)
	end
	local face = CFrame.lookAt(Vector3.zero, U)
	local PAD = Color3.fromRGB(92, 90, 88)
	part(F, "Pad", Vector3.new(0.12, 30, 18), CFrame.new(at(0, 0, 0.06)) * face * CFrame.Angles(0, 0, math.pi / 2), PAD, Enum.Material.Slate)
	for _, e in { { -15, 0, 18 }, { 15, -3, 12 } } do
		part(F, "PadEnd", Vector3.new(0.12, e[3], e[3]), CFrame.new(at(e[1], e[2], 0.06)) * CFrame.Angles(0, 0, math.pi / 2), PAD, Enum.Material.Slate, { Shape = Enum.PartType.Cylinder })
	end
	local CS = game:GetService("CollectionService")
	local jets = 0
	for ri, r in { { -15, 5 }, { -10, 5 }, { -5, 5 }, { 0, 4 }, { 5, 4 }, { 10, 3 }, { 15, 2 } } do
		local u, cnt = r[1], r[2]
		for k = 1, cnt do
			local v = (k - (cnt + 1) / 2) * 3.2 - (u > 0 and u * 0.15 or 0)
			part(F, "Nozzle", Vector3.new(0.14, 1.1, 1.1), CFrame.new(at(u, v, 0.1)) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(150, 150, 152), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
			local glow = part(F, "NozzleLight", Vector3.new(0.16, 0.5, 0.5), CFrame.new(at(u, v, 0.11)) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(190, 225, 255), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
			CS:AddTag(glow, "LampGlow")
			local h = 3.5 + ((ri * 7 + k * 3) % 5) * 0.9
			part(F, "Jet", Vector3.new(h, 0.32, 0.32), CFrame.new(at(u, v, h / 2 + 0.1)) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(214, 232, 242), Enum.Material.Glass, { Shape = Enum.PartType.Cylinder, Transparency = 0.4 })
			part(F, "Crown", Vector3.new(0.9, 0.9, 0.9), CFrame.new(at(u, v, h + 0.2)), Color3.fromRGB(226, 240, 248), Enum.Material.Glass, { Shape = Enum.PartType.Ball, Transparency = 0.55 })
			jets += 1
		end
	end
	F.Parent = R
	table.insert(notes, "jets " .. jets)
	return "central: " .. table.concat(notes, ", ")
end

-- Novotel towers at night (the owner's dusk photo: a dark tower with scattered lit rooms; ours stayed day-bright):
-- every tower wall face with the white or taupe window tile gets a SurfaceGui tagged LampHalo (WorldFx shows it at
-- night only) holding the night picture tiled on the same grid (it covers 2 x 2 day tiles: 4 bays x 4 floors).
-- Picture: tools/yangon/city/novotel_tower_night.py -> imports/textures/novotel/tower_night.png.
local NOVO_TILES = { ["rbxassetid://71582834479580"] = true, ["rbxassetid://124788211599817"] = true }
local NOVO_NIGHT = "rbxassetid://119253815445326"
function M.novotelNight(): string
	local N = workspace.Yangon1to1.Landmarks.NovotelYangonMax
	local CS = game:GetService("CollectionService")
	local n = 0
	for _, t in N:GetDescendants() do
		if t:IsA("Texture") and NOVO_TILES[t.Texture] then
			local p = t.Parent :: BasePart
			local nm = "TowerNight_" .. t.Face.Name
			if not p:FindFirstChild(nm) then
				local w = if t.Face == Enum.NormalId.Left or t.Face == Enum.NormalId.Right then p.Size.Z else p.Size.X
				local h = if t.Face == Enum.NormalId.Top or t.Face == Enum.NormalId.Bottom then p.Size.Z else p.Size.Y
				local pps = math.clamp(700 / math.max(w, h), 2, 10)
				local g = Instance.new("SurfaceGui")
				g.Name = nm
				g.Face = t.Face
				g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				g.PixelsPerStud = pps
				g.LightInfluence = 0.2
				g.MaxDistance = 2500
				g.Enabled = false
				local img = Instance.new("ImageLabel")
				img.Size = UDim2.fromScale(1, 1)
				img.BackgroundTransparency = 1
				img.Image = NOVO_NIGHT
				img.ScaleType = Enum.ScaleType.Tile
				img.TileSize = UDim2.fromOffset(t.StudsPerTileU * 2 * pps, t.StudsPerTileV * 2 * pps)
				img.Parent = g
				g.Parent = p
				CS:AddTag(g, "LampHalo")
				n += 1
			end
		end
	end
	return "novotel night faces " .. n
end

-- The Central's towers at night: the concrete frame tile's night picture (same grid, 1 : 1), about half the balcony
-- rooms lit (tools/yangon/city/landmark_textures_central2.py night); the picture covers 2 x 2 day tiles.
function M.centralNight(): string
	local R = workspace.Yangon1to1.Landmarks.TheCentral
	local CS = game:GetService("CollectionService")
	local n = 0
	for _, t in R:GetDescendants() do
		if t:IsA("Texture") and t.Texture == TOWER_NEW then
			local p = t.Parent :: BasePart
			local nm = "TowerNight_" .. t.Face.Name
			if not p:FindFirstChild(nm) then
				local w = if t.Face == Enum.NormalId.Left or t.Face == Enum.NormalId.Right then p.Size.Z else p.Size.X
				local h = p.Size.Y
				local pps = math.clamp(700 / math.max(w, h), 1, 10)
				local g = Instance.new("SurfaceGui")
				g.Name = nm
				g.Face = t.Face
				g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				g.PixelsPerStud = pps
				g.LightInfluence = 0.2
				g.MaxDistance = 2500
				g.Enabled = false
				local img = Instance.new("ImageLabel")
				img.Size = UDim2.fromScale(1, 1)
				img.BackgroundTransparency = 1
				img.Image = "rbxassetid://136973388111863" -- (4 bays x 4 floors: covers 2 x 2 day tiles)
				img.ScaleType = Enum.ScaleType.Tile
				img.TileSize = UDim2.fromOffset(t.StudsPerTileU * 2 * pps, t.StudsPerTileV * 2 * pps)
				img.Parent = g
				g.Parent = p
				CS:AddTag(g, "LampHalo")
				n += 1
			end
		end
	end
	return "central night faces " .. n
end

function M.centralUndo(): string
	local R = root()
	local cs = R.CornerSign
	local h = cs:FindFirstChild("Hedge")
	if h then
		h:Destroy()
	end
	local f = R:FindFirstChild("Fountain")
	if f then
		f:Destroy()
	end
	for _, d in keepFolder():GetChildren() do
		if d:GetAttribute("OrigParent") == "TheCentral.CornerSign" then
			d.Parent = cs
		end
	end
	for _, x in R:GetDescendants() do
		if x:IsA("Texture") and x.Name == "FrameTile30Nov" then
			x:Destroy()
		elseif x:IsA("BasePart") and x:GetAttribute("LookOrigMaterial") then
			x.Material = Enum.Material[x:GetAttribute("LookOrigMaterial")]
			x.MaterialVariant = x:GetAttribute("LookOrigVariant") or ""
			x.Color = x:GetAttribute("LookOrigColor")
		elseif x:IsA("Texture") then
			if x:GetAttribute("LookOrigTexture") then
				x.Texture = x:GetAttribute("LookOrigTexture")
			end
			if x:GetAttribute("LookOrigColor") then
				x.Color3 = x:GetAttribute("LookOrigColor")
			end
		elseif x:IsA("BasePart") and x:GetAttribute("LookOrigColor") then
			x.Color = x:GetAttribute("LookOrigColor")
		end
	end
	return "central undone"
end

return M
