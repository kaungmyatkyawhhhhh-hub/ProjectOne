--!strict
--[[ GoldenCity30 (Edit): Golden City, seven towers east of Yankin Road, 31 Dec 2026. Written by tools/yangon/city/tower_luau30.py from place.json.
	W = loadstring(text)()   W.look()  what stands on the lot now, and the ground there (changes nothing)
	W.go(newModelId, { win =, winR =, winN = (only if there is one), lit =, litE =, wall =, wallN =, pod =, podN = })   W.undo() ]]
local CS, IS = game:GetService("CollectionService"), game:GetService("InsertService")
local V, C = Vector3.new, Color3.fromRGB
local NEW: any = {FAC={{38234.8,204.2,27634.7},{288.912,330,517.045}},GRY={{38232.8,205.6,27634.6},{284.912,332.8,517.314}},LTC={{38233.3,198.65,27635.1},{286.082,313.3,516.527}},LTW={{38233.3,203.8,27635.1},{286.082,326.8,516.527}},POD={{38232.8,30.23,27634.7},{284.912,17.94,517.045}},WHT={{38232.8,205.95,27634.7},{286.759,334.7,518.973}}}
local BOX: any = {{{38139.3,190.13,27825.8},{70,337.74,33},{1,0}},{{38139.3,190.13,27867.8},{46,337.74,51},{1,0}},{{38138.1,189.63,27876.2},{95.5,336.74,34},{1,0}},{{38232.3,190.13,27825.8},{70,337.74,33},{1,0}},{{38232.3,190.13,27867.8},{46,337.74,51},{1,0}},{{38235.3,189.63,27876.2},{99,336.74,34},{1,0}},{{38337.2,190.13,27825.8},{70,337.74,33},{1,0}},{{38337.2,190.13,27867.8},{46,337.74,51},{1,0}},{{38330,189.63,27876.2},{90.5,336.74,34},{1,0}},{{38285,190.13,27588.5},{70,337.74,33},{0.121869,0.992546}},{{38326.7,190.13,27583.3},{46,337.74,51},{0.121869,0.992546}},{{38335.4,184.83,27584.8},{103.1,327.14,34},{0.121869,0.992546}},{{38298.2,190.13,27695.8},{70,337.74,33},{0.121869,0.992546}},{{38339.8,190.13,27690.7},{46,337.74,51},{0.121869,0.992546}},{{38348,184.83,27687.2},{103.1,327.14,34},{0.121869,0.992546}},{{38204.4,190.13,27449.1},{70,337.74,93},{0.987688,-0.156434}},{{38303.9,190.13,27427.6},{70,337.74,93},{0.987688,-0.156434}},{{38250.6,183.13,27414.9},{32,323.74,28},{0.987688,-0.156434}}}
local GROUND: any = {{38104.3,27809.3,24.56},{38104.3,27893.3,24.58},{38174.3,27809.3,24.49},{38174.3,27893.3,24.36},{38197.3,27809.3,24.53},{38197.3,27893.3,24.33},{38267.3,27809.3,24.68},{38267.3,27893.3,24.26},{38302.2,27809.3,24.89},{38302.2,27893.3,24.28},{38372.2,27809.3,25.43},{38372.2,27893.3,24.51},{38264.3,27555.7,28.94},{38347.7,27545.5,31.07},{38272.9,27625.2,27.47},{38356.2,27615,29.45},{38277.5,27663.1,26.83},{38360.9,27652.9,28.51},{38286,27732.6,25.73},{38369.4,27722.4,27.02},{38162.5,27408.6,30.14},{38175.7,27491.6,28.47},{38231.7,27397.7,32.27},{38244.8,27480.6,30.31},{38262.1,27387.2,33.5},{38275.2,27470.1,31.36},{38331.2,27376.2,35.72},{38344.3,27459.2,33.71}} -- x, z, ground height in the map's files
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
	box.Name = "GoldenCity30Old"
	local parts, big = kit()
	for _, p in parts do
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home30", p.Parent, p
		p.Parent = box
	end
	box.Parent = SS
	for _, b in BOX do -- the near houses and trees are built by the client: nothing is built in these boxes
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "GoldenCity30", true, 1, false, false, false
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
	m.Name = "GoldenCity30"
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^GOLD30_(%u+)")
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
	local old = parent():FindFirstChild("GoldenCity30")
	if old then old:Destroy() end
	local box = game:GetService("ServerStorage"):FindFirstChild("GoldenCity30Old")
	if box then
		for _, d in box:GetChildren() do
			local h: any = d:FindFirstChild("Home30")
			if h then d.Parent = h.Value h:Destroy() end
		end
		box:Destroy()
	end
	for _, k in (game:GetService("ReplicatedStorage") :: any).YgnKit.KeepOut:GetChildren() do
		if k.Name == "GoldenCity30" then k:Destroy() end
	end
end
return M
