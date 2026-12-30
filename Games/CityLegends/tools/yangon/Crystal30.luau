--!strict
--[[ Crystal30 (Edit): Crystal Tower and Crystal Residences beside Junction Square, 31 Dec 2026. Written by tools/yangon/city/tower_luau30.py from place.json.
	W = loadstring(text)()   W.look()  what stands on the lot now, and the ground there (changes nothing)
	W.go(newModelId, { win =, winR =, winN = (only if there is one), lit =, litE =, wall =, wallN =, pod =, podN = })   W.undo() ]]
local CS, IS = game:GetService("CollectionService"), game:GetService("InsertService")
local V, C = Vector3.new, Color3.fromRGB
local NEW: any = {FAC={{26878.8,200.3,30750.4},{388.264,238.2,224.93}},GRY={{26899.5,234.3,30726},{349.36,177.2,164.859}},LTC={{26873.4,196.686,30750.5},{377.612,229.587,224.831}},LTW={{26875.5,196.936,30750.5},{381.852,230.087,224.831}},POD={{26876.4,97.89,30783.6},{383.526,95.62,303.006}},WHT={{26879,202.475,30783.6},{390.313,243.65,304.283}}}
local BOX: any = {{{26747.8,184.74,30789.1},{89.7,269.32,124.8},{0.942252,-0.334906}},{{26920.9,97.89,30724},{278.6,95.62,96},{0.942252,-0.334906}},{{26828.2,68.89,30867},{197,37.62,74.5},{0.942252,-0.334906}},{{26846.5,235.7,30753.5},{21.5,153,58},{0.942252,-0.334906}},{{27055.8,235.7,30679.2},{18.3,153,58},{0.942252,-0.334906}},{{26951.6,241.75,30715.2},{202.2,165.1,92},{0.942252,-0.334906}}}
local GROUND: any = {{26683.2,30753.2,53.84},{26703.3,30809.8,53.84},{26722.8,30864.4,53.61},{26746.9,30932.2,53.08},{26771.3,30726.2,55.72},{26833.6,30901.4,56.51},{26865.5,30692.7,57.4},{26927.8,30867.9,59.18},{26959.7,30659.2,58.88},{26991.2,30747.8,60.3},{27035.1,30632.4,59.9},{27066.6,30721,61.33}} -- x, z, ground height in the map's files
local M = {}
local function parent(): any return (workspace :: any).Yangon1to1.Landmarks end
local function shift(): (number, number) -- how far the real ground lies above the files (middle value), and how many points answered
	local rp, d = RaycastParams.new(), {}
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for _, p in GROUND do
		local h = workspace:Raycast(V(p[1], p[3] + 300, p[2]), V(0, -600, 0), rp)
		if h then table.insert(d, h.Position.Y - p[3]) end
	end
	table.sort(d)
	return if #d > 0 then d[math.ceil(#d / 2)] else 0, #d
end
local function frame(b: any, dy: number): CFrame
	local x = V(b[3][1], 0, b[3][2])
	return CFrame.fromMatrix(V(b[1][1], b[1][2] + dy, b[1][3]), x, Vector3.yAxis)
end
local function inside(p: BasePart, grow: number): boolean -- does its middle stand in one of the footprints?
	for _, b in BOX do
		local q = frame(b, 0):PointToObjectSpace(p.Position)
		if math.abs(q.X) < b[2][1] / 2 + grow and math.abs(q.Z) < b[2][3] / 2 + grow then return true end
	end
	return false
end
-- the map's own far shells and far trees on the footprint: { part }, and what is too large to be one house (left alone, named)
local function kit(): ({ BasePart }, { string })
	local Y: any, o, big = (workspace :: any).Yangon1to1, {}, {}
	for _, f in { Y:FindFirstChild("Buildings") and Y.Buildings:FindFirstChild("Shell"), Y:FindFirstChild("Green") and Y.Green:FindFirstChild("Far") } do
		if f then
			for _, p in f:GetDescendants() do
				if p:IsA("BasePart") and inside(p, 3) then
					if math.max(p.Size.X, p.Size.Z) < 170 then table.insert(o, p) else table.insert(big, p:GetFullName()) end
				end
			end
		end
	end
	return o, big
end
local function clear(): string
	local SS, KO = game:GetService("ServerStorage"), (game:GetService("ReplicatedStorage") :: any).YgnKit.KeepOut
	local box = Instance.new("Folder")
	box.Name = "Crystal30Old"
	local parts, big = kit()
	for _, p in parts do
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home30", p.Parent, p
		p.Parent = box
	end
	box.Parent = SS
	for _, b in BOX do -- the near houses and trees are built by the client: nothing is built in these boxes
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "Crystal30", true, 1, false, false, false
		k.Size, k.CFrame = V(b[2][1] + 6, 500, b[2][3] + 6), frame(b, 0)
		k.Parent = KO
	end
	return ("%d far houses and trees put away%s"):format(#parts, if #big > 0 then "; too large, left: " .. table.concat(big, ", ") else "")
end
function M.look(): string
	local dy, n = shift()
	local seen: { [string]: number }, o = {}, {}
	for _, b in BOX do
		for _, p in workspace:GetPartBoundsInBox(frame(b, dy), V(b[2][1], b[2][2], b[2][3])) do
			local k = p:GetFullName()
			seen[k] = (seen[k] or 0) + 1
		end
	end
	for k, c in seen do table.insert(o, k .. " x" .. c) end
	local parts, big = kit()
	for _, p in parts do table.insert(o, "goes away in go(): " .. p:GetFullName() .. " " .. tostring(p.Position)) end
	for _, k in big do table.insert(o, "LARGE, stays: " .. k) end
	return ("ground %.2f from the files at %d points; on the lot: %s"):format(dy, n, table.concat(o, "\n"))
end
local function look(p: MeshPart, t: any): any
	local s: any = Instance.new("SurfaceAppearance")
	for k, id in t do
		if k == "E" then s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. id) elseif id then s[k] = "rbxassetid://" .. id end
	end
	s.Parent = p
	return s
end
function M.go(id: number, pic: any, groundShift: number?): string
	M.undo()
	local dy = groundShift or (shift())
	local a, m, n = IS:LoadAsset(id), Instance.new("Model"), 0
	m.Name = "Crystal30"
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^CRYS30_(%u+)")
		local e = k and NEW[k]
		if e then
			for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
			d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
			d.DoubleSided, d.TextureID, d.Size, d.CFrame = false, "", V(unpack(e[2])), CFrame.new(e[1][1], e[1][2] + dy, e[1][3])
			d.Material, d.Color, d.CastShadow = Enum.Material.SmoothPlastic, C(255, 255, 255), k == "WHT" or k == "GRY"
			if k == "WHT" then d.Material, d.MaterialVariant, d.Color = Enum.Material.Plaster, "YgnRenderPainted", C(206, 203, 196)
			elseif k == "GRN" then d.Material, d.Color = Enum.Material.LeafyGrass, C(84, 112, 58)
			elseif k == "FAC" then look(d, { ColorMap = pic.win, RoughnessMap = pic.winR, NormalMap = pic.winN })
			elseif k == "GRY" then d.TextureID = "rbxassetid://" .. pic.wall -- no SurfaceAppearance: it would hide the corner colours (dark joints)
			elseif k == "POD" then d.TextureID = "rbxassetid://" .. pic.pod
			else -- LTW, LTC: rooms with somebody at home, warm and cool
				local s = look(d, { ColorMap = pic.lit, RoughnessMap = pic.winR, E = pic.litE })
				s.EmissiveStrength, s.EmissiveTint = 0, if k == "LTW" then C(255, 214, 160) else C(214, 232, 255)
				d:SetAttribute("Glow", 2)
				CS:AddTag(d, "FacadeNight")
			end
			d.Parent = m
			n += 1
		end
	end
	for _, b in BOX do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = "Wall", true, false, true, false, 1
		p.Size, p.CFrame = V(b[2][1], b[2][2], b[2][3]), frame(b, dy)
		p.Parent = m
	end
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- a tower is seen over the trees from far
	m.Parent = parent()
	a:Destroy()
	return ("%d of 6 meshes in, moved %.2f up; %s"):format(n, dy, clear())
end
function M.undo()
	local old = parent():FindFirstChild("Crystal30")
	if old then old:Destroy() end
	local box = game:GetService("ServerStorage"):FindFirstChild("Crystal30Old")
	if box then
		for _, d in box:GetChildren() do
			local h: any = d:FindFirstChild("Home30")
			if h then d.Parent = h.Value h:Destroy() end
		end
		box:Destroy()
	end
	for _, k in (game:GetService("ReplicatedStorage") :: any).YgnKit.KeepOut:GetChildren() do
		if k.Name == "Crystal30" then k:Destroy() end
	end
end
return M
