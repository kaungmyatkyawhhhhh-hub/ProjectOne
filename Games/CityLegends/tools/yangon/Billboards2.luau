--[[
	Billboards2.luau (Studio, Edit; 24 Dec 2026, owner: "These billboards make the game look bad, they stand out because
	its so bad. and also some billboards are on roads and overhead roads"): the real steel billboards with printed ads.
	The boards along the roads are built by client/YangonRoadside.lua from the two templates this tool puts in the place.

	  M.install()    ReplicatedStorage.RoadsideKit.Billboard_L (12 x 4 m, printed on both sides) and Billboard_S (8 x 2.7 m)
	                 from the uploaded model M.MODEL: Steel (mesh), Lens (lamp glass, mesh), Ad (the Part the prints go on)
	  M.retire()     the six saved boards of 21 Nov (Landmarks.IrlSigns21Nov.Billboards) -> ServerStorage.Billboards_old21Nov.
	                 All six break the placement rule (on or over a road or lane edge, in a tree, in P1's wires); the new list
	                 has boards near them on the same two streets
	  M.junction()   Junction Square's five code-drawn adverts -> the printed ads (3:1, so the panels get lower)
	  M.check()      every place in YangonRoadside's BOARDS list asked with rays on the map as it is now -> "111 of 111 ok"
	  M.preview(n)   board number n of the list in workspace._BillboardPreview, for a picture; M.unpreview() takes it away
	  M.undo()       templates out, the old boards and adverts back

	Model + pictures: tools/yangon/billboards/ (board_mesh.py, board_tex.py, ads/ads.py; places: find_spots.py,
	pick_spots.py, prove.py, proof.txt). Mesh names carry middle and size: BB_L_<cx>_<cy>_<cz>_<sx>_<sy>_<sz> in 1/100 studs,
	n = minus; origin = the ground at the middle of the foot, the print looks along -Z.
]]
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local M = {}

M.MODEL = 112406746986658 -- "MC billboards v1" (4 meshes: 1,916 + 12 and 1,200 + 4 triangles)
M.STEEL = "rbxassetid://139909905712914"
M.WIDE = { "rbxassetid://117090113536963", "rbxassetid://76511835829729" }
-- the Part under the prints (model/boards.json)
M.AD = {
	L = { size = Vector3.new(35.5, 11.5, 2.52), at = Vector3.new(0, 26, 0) },
	S = { size = Vector3.new(23.5, 7.5, 0.2), at = Vector3.new(0, 21, -1.86) },
}
local SHAPE = { L = { 36.8, 5.2, 5.2, 18.4, 33.7, 2.65 }, S = { 24.8, 5.2, 2.6, 15.8, 26.7, 2.2 } } -- (BOARD_RULE in YangonRoadside.lua)

local function number(s: string): number
	if string.sub(s, 1, 1) == "n" then
		return -(tonumber(string.sub(s, 2)) :: number) / 100
	end
	return (tonumber(s) :: number) / 100
end

local function still(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end

-- print n (1..8) on a face; lit at night by YangonRoadside's RoadsideAd switch
local function wide(p: BasePart, face: Enum.NormalId, n: number)
	n = (n - 1) % 8
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Print"
	sg.Face = face
	sg.LightInfluence = 1
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(768, 256)
	sg.MaxDistance = 700
	local im = Instance.new("ImageLabel")
	im.Size = UDim2.fromScale(1, 1)
	im.BorderSizePixel = 0
	im.BackgroundColor3 = Color3.fromRGB(196, 190, 180)
	im.Image = M.WIDE[n // 4 + 1]
	im.ImageRectOffset = Vector2.new(2, n % 4 * 256 + 2)
	im.ImageRectSize = Vector2.new(1020, 252)
	im.Parent = sg
	CS:AddTag(sg, "RoadsideAd")
	sg.Parent = p
end

function M.install(): string
	local kit = RS:FindFirstChild("RoadsideKit")
	assert(kit, "no ReplicatedStorage.RoadsideKit")
	assert(M.MODEL > 0, "no model id")
	local box = game:GetService("InsertService"):LoadAsset(M.MODEL)
	local parts = { L = {}, S = {} }
	for _, q in box:GetDescendants() do
		if q:IsA("MeshPart") then
			local kind, size, cx, cy, cz, sx, sy, sz = string.match(q.Name, "^(%u%u)_([LS])_(n?%d+)_(n?%d+)_(n?%d+)_(%d+)_(%d+)_(%d+)")
			if kind then
				parts[size][kind] = { q, Vector3.new(number(cx), number(cy), number(cz)), Vector3.new(number(sx), number(sy), number(sz)) }
			end
		end
	end
	for size, got in parts do
		assert(got.BB and got.LN, "mesh missing in the model: " .. size)
	end
	for size, got in parts do
		local old = kit:FindFirstChild("Billboard_" .. size)
		if old then
			old:Destroy()
		end
		local m = Instance.new("Model")
		m.Name = "Billboard_" .. size
		m.WorldPivot = CFrame.identity
		m.Parent = kit
		for kind, g in got do
			local q: MeshPart = g[1]
			q.Name = if kind == "BB" then "Steel" else "Lens"
			q.Size = g[3]
			q.CFrame = CFrame.new(g[2])
			still(q)
			q.CastShadow = kind == "BB"
			q.Material = Enum.Material.SmoothPlastic
			q.Color = if kind == "BB" then Color3.new(1, 1, 1) else Color3.fromRGB(236, 234, 226)
			q.TextureID = if kind == "BB" then M.STEEL else ""
			q.Parent = m
			q.CollisionFidelity = Enum.CollisionFidelity.Box -- (after parenting: it doesn't stick before)
		end
		local ad = Instance.new("Part")
		ad.Name = "Ad"
		ad.Size = M.AD[size].size
		ad.CFrame = CFrame.new(M.AD[size].at)
		ad.Color = Color3.fromRGB(196, 190, 180)
		ad.Material = Enum.Material.SmoothPlastic
		ad.CastShadow = false
		still(ad)
		ad.Parent = m
	end
	box:Destroy()
	return "Billboard_L and Billboard_S are in RoadsideKit"
end

function M.retire(): string
	local f = workspace.Yangon1to1.Landmarks:FindFirstChild("IrlSigns21Nov")
	local old = f and f:FindFirstChild("Billboards")
	if not old then
		return "no old boards"
	end
	old.Name = "Billboards_old21Nov"
	old.Parent = SS
	return #old:GetChildren() .. " old boards taken off the map (in ServerStorage)"
end

function M.junction(): string
	local ring = workspace.Yangon1to1.Landmarks.JunctionSquare:FindFirstChild("RoofRing")
	assert(ring, "no JunctionSquare.RoofRing")
	local n = 0
	for _, p in ring:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Billboard" or p.Name == "Advert") and not p:GetAttribute("OldSize") then
			p:SetAttribute("OldSize", p.Size)
			p:SetAttribute("OldColor", p.Color)
			if p.Name == "Billboard" then
				p.Size = Vector3.new(15, 5.4, 0.6)
				p.Color = Color3.fromRGB(150, 152, 152)
			else
				n += 1
				p.Size = Vector3.new(14.4, 4.8, 0.1)
				p.Color = Color3.fromRGB(196, 190, 180)
				for _, g in p:GetChildren() do
					if g:IsA("SurfaceGui") then
						g.Enabled = false -- (the typed text, kept for undo)
					end
				end
				wide(p, Enum.NormalId.Front, n + 3)
			end
		end
	end
	return n .. " adverts printed"
end

-- the list in the client script: { size, position, direction }
local function spots(): { any }
	local s = game:GetService("StarterPlayer"):FindFirstChild("YangonRoadside", true)
	assert(s and s:IsA("ModuleScript"), "YangonRoadside not found in StarterPlayer")
	local list = {}
	local data = string.match((s :: any).Source, 'local BOARDS = "([^"]+)"')
	assert(data, "no BOARDS list: copy the new YangonRoadside in first")
	for size, x, y, z, fx, fz in string.gmatch(data, "(%a) (%S+) (%S+) (%S+) (%S+) ([^;]+);") do
		table.insert(list, { size, Vector3.new(tonumber(x), tonumber(y), tonumber(z)), Vector3.new(tonumber(fx), 0, tonumber(fz)).Unit })
	end
	return list
end

function M.check(): string
	local root = workspace.Yangon1to1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { root.Roads, workspace.Terrain }
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { root.Roads, workspace.Terrain }
	op.MaxParts = 1
	local list, bad = spots(), {}
	for n, s in list do
		local k, at, f = SHAPE[s[1]], s[2], s[3]
		local r = f:Cross(Vector3.yAxis)
		local why: string? = nil
		local function level(a: number, d: number, up: number, down: number)
			local p = at + r * a + f * d
			local h = workspace:Raycast(Vector3.new(p.X, at.Y + 90, p.Z), Vector3.new(0, -150, 0), rp)
			local kind = h and (if h.Instance == workspace.Terrain then "T" else h.Instance:GetAttribute("RoadBox") or h.Instance.Name)
			if not h or not (kind == "P" or kind == "T") then
				why = "over " .. tostring(kind)
			elseif h.Position.Y > at.Y + up or h.Position.Y < at.Y - down then
				why = string.format("ground %.1f off", h.Position.Y - at.Y)
			end
		end
		for a = -1, 1 do
			for d = -1, 1 do
				level(a * k[6], d * k[6], 0.7, 0.7)
			end
		end
		local hw, front, back = k[1] / 2 + 3, k[2] + 3, k[3] + 3
		local na, nd = math.ceil(2 * hw / 3), math.ceil((front + back) / 3)
		for i = 0, na do
			for j = 0, nd do
				level(-hw + 2 * hw * i / na, -back + (front + back) * j / nd, 2.6, 4.1)
			end
		end
		local cf = CFrame.lookAt(at, at + f)
		for _, b in {
			{ CFrame.new(0, (k[4] + k[5]) / 2, (k[3] - k[2]) / 2), Vector3.new(k[1] + 1, k[5] - k[4], k[2] + k[3]) },
			{ CFrame.new(0, k[4] / 2 + 0.6, 0), Vector3.new(5, k[4] - 1, 5) },
			{ CFrame.new(0, 4.5, 0), Vector3.new(17, 7, 17) },
		} do
			local q = workspace:GetPartBoundsInBox(cf * b[1], b[2], op)[1]
			if q then
				why = "touches " .. q:GetFullName()
			end
		end
		if why then
			table.insert(bad, string.format("%d (%.0f, %.0f): %s", n, at.X, at.Z, why))
		end
	end
	return string.format("%d of %d ok\n%s", #list - #bad, #list, table.concat(bad, "\n"))
end

function M.unpreview()
	local f = workspace:FindFirstChild("_BillboardPreview")
	if f then
		f:Destroy()
	end
end

function M.preview(n: number): string
	M.unpreview()
	local s = spots()[n]
	local f = Instance.new("Folder")
	f.Name = "_BillboardPreview"
	f.Archivable = false -- (never saved)
	local m = RS.RoadsideKit["Billboard_" .. s[1]]:Clone()
	m:PivotTo(CFrame.lookAt(s[2], s[2] + s[3]))
	wide(m.Ad, Enum.NormalId.Front, n)
	if s[1] == "L" then
		wide(m.Ad, Enum.NormalId.Back, n + 3)
	end
	m.Parent = f
	f.Parent = workspace
	return string.format("board %d (%s) at %s, its print looks along %s", n, s[1], tostring(s[2]), tostring(s[3]))
end

-- Myanmar Plaza's wall LED (24 Dec): one picture in place of the typed words on a pink gradient (billboards/ads/led.py)
M.LED = "rbxassetid://75492474435303"
function M.led(): string
	local p = workspace.Yangon1to1.Landmarks.IrlSigns21Nov.MyanmarPlaza_LED
	local sg = p:FindFirstChildOfClass("SurfaceGui")
	sg:ClearAllChildren()
	sg.Brightness = 1.4
	local im = Instance.new("ImageLabel")
	im.Name = "Print"
	im.Size = UDim2.fromScale(1, 1)
	im.BorderSizePixel = 0
	im.BackgroundColor3 = Color3.fromRGB(10, 30, 40)
	im.Image = M.LED
	im.Parent = sg
	return "wall LED set"
end

function M.undo(): string
	M.unpreview()
	for _, size in { "L", "S" } do
		local t = RS.RoadsideKit:FindFirstChild("Billboard_" .. size)
		if t then
			t:Destroy()
		end
	end
	local signs = workspace.Yangon1to1.Landmarks:FindFirstChild("IrlSigns21Nov")
	local old = SS:FindFirstChild("Billboards_old21Nov")
	if old and signs then
		old.Name = "Billboards"
		old.Parent = signs
	end
	local ring = workspace.Yangon1to1.Landmarks.JunctionSquare:FindFirstChild("RoofRing")
	for _, p in (ring and ring:GetChildren()) or {} do
		local size = p:GetAttribute("OldSize")
		if size then
			p.Size = size
			p.Color = p:GetAttribute("OldColor")
			p:SetAttribute("OldSize", nil)
			p:SetAttribute("OldColor", nil)
			for _, g in p:GetChildren() do
				if g.Name == "Print" then
					g:Destroy()
				elseif g:IsA("SurfaceGui") then
					g.Enabled = true
				end
			end
		end
	end
	return "undone"
end

return M
