--!strict
--[[ DiamondInya30 (Edit): Diamond Inya Palace beside Parami Road, 31 Dec 2026, end walls after the developer aerial. Written by tools/yangon/city/tower_luau30.py from place.json.
	W = loadstring(text)()   W.look()  what stands on the lot now, and the ground there (changes nothing)
	W.go(newModelId, { win =, winR =, winN = (only if there is one), lit =, litE =, wall =, wallN =, pod =, podN = })   W.undo() ]]
local CS, IS = game:GetService("CollectionService"), game:GetService("InsertService")
local V, C = Vector3.new, Color3.fromRGB
local NEW: any = {FAC={{33606.2,260.63,20073.1},{294.177,308.66,385.944}},GRN={{33614.7,411.586,20054.2},{128.96,12.852,363.161}},GRY={{33602.7,230.873,20066.2},{306.639,370.575,403.863}},LTC={{33607,265.44,20065.9},{286.604,299.04,366.498}},LTW={{33602,247.215,20067.7},{296.619,315.89,389.514}},POD={{33610.3,230.943,20073.2},{291.52,370.715,388.966}},WHT={{33604.5,232.043,20069.2},{303.139,372.915,397.181}}}
local BOX: any = {{{33686.5,215.04,20076.1},{109,338.91,91.6},{-0.6094,-0.79287}},{{33593.3,225.37,19966.3},{178.7,359.57,105.6},{-0.6094,-0.79287}},{{33572,225.37,20161.6},{217,359.57,119.6},{0.85312,-0.52172}},{{33709.1,215.04,20111.7},{69,338.91,61.6},{0.85312,-0.52172}}}
local GROUND: any = {{33449.4,20163.6,51.98},{33472,20202.7,50.67},{33494.7,20241.8,49.37},{33542.1,20248.1,48.92},{33639,20188.8,49.52},{33735.9,20129.6,49.22},{33721,20048.4,51.44},{33650.2,19956.3,54.79},{33579.4,19864.2,57.42},{33545,19883.9,57.5},{33510.6,19903.5,57.48},{33502.1,19935.9,56.96},{33545.3,19994,55.36},{33588.5,20052,53.56},{33564.5,20094.4,52.91},{33507,20129,52.56}} -- x, z, ground height in the map's files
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
	box.Name = "DiamondInya30Old"
	local parts, big = kit()
	for _, p in parts do
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home30", p.Parent, p
		p.Parent = box
	end
	box.Parent = SS
	for _, b in BOX do -- the near houses and trees are built by the client: nothing is built in these boxes
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "DiamondInya30", true, 1, false, false, false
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
	m.Name = "DiamondInya30"
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^DIP30_(%u+)")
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
			elseif k == "GRY" then d.Material, d.TextureID = Enum.Material.Fabric, "rbxassetid://" .. pic.wall -- no SurfaceAppearance: it would hide the corner colours (dark joints)
			elseif k == "POD" then d.Material, d.TextureID = Enum.Material.Fabric, "rbxassetid://" .. pic.pod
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
	return ("%d of 7 meshes in, moved %.2f up; %s"):format(n, dy, clear())
end
function M.undo()
	local old = parent():FindFirstChild("DiamondInya30")
	if old then old:Destroy() end
	local box = game:GetService("ServerStorage"):FindFirstChild("DiamondInya30Old")
	if box then
		for _, d in box:GetChildren() do
			local h: any = d:FindFirstChild("Home30")
			if h then d.Parent = h.Value h:Destroy() end
		end
		box:Destroy()
	end
	for _, k in (game:GetService("ReplicatedStorage") :: any).YgnKit.KeepOut:GetChildren() do
		if k.Name == "DiamondInya30" then k:Destroy() end
	end
end
return M
