--!strict
--[[ InnoCity30 (Edit): Inno City, five towers and the shopping block at Parami Road and Waizayandar Road, 31 Dec 2026. Written by tools/yangon/city/tower_luau30.py from place.json.
	W = loadstring(text)()   W.look()  what stands on the lot now, and the ground there (changes nothing)
	W.go(newModelId, { win =, winR =, winN = (only if there is one), lit =, litE =, wall =, wallN =, pod =, podN = })   W.undo() ]]
local CS, IS = game:GetService("CollectionService"), game:GetService("InsertService")
local V, C = Vector3.new, Color3.fromRGB
local NEW: any = {FAC={{38702.9,178.68,18542.5},{402.995,293.4,448.836}},GRY={{38720.6,174.343,18563.2},{438.286,330.915,490.202}},LTC={{38706.1,179.77,18542},{391.874,286.06,444.158}},LTW={{38702.2,178.54,18542},{399.565,290.52,444.158}},POD={{38764.6,28.593,18681.2},{353.826,39.415,257.616}},WHT={{38721.5,174.343,18564.1},{440.058,330.915,491.973}}}
local BOX: any = {{{38675.3,168.59,18714.5},{108.8,319.41,58.8},{0.87,-0.493}},{{38654.8,168.59,18678.3},{127.8,319.41,24.4},{0.87,-0.493}},{{38842.6,168.59,18618.2},{108.8,319.41,58.8},{0.87,-0.493}},{{38822.1,168.59,18582},{127.8,319.41,24.4},{0.87,-0.493}},{{38564.8,160.09,18586},{98,302.41,63},{0.87,-0.493}},{{38699.5,160.09,18482.8},{98,302.41,63},{0.87,-0.493}},{{38834.3,160.09,18372.6},{98,302.41,63},{0.87,-0.493}},{{38764.6,27.09,18681.2},{351.9,36.41,96.7},{0.87,-0.493}}}
local GROUND: any = {{38635.3,18810,15.51},{38587.7,18725.9,14.8},{38686.4,18781.1,15.41},{38638.7,18697,14.58},{38737.4,18752.2,15.37},{38689.7,18668.1,14.4},{38788.4,18723.3,15.3},{38740.7,18639.2,14.27},{38839.4,18694.4,15.33},{38791.8,18610.3,14.17},{38890.5,18665.5,15.41},{38842.8,18581.3,14.16},{38941.5,18636.6,15.4},{38893.8,18552.4,14.09},{38501.9,18585.7,13.71},{38622.5,18589.7,13.55},{38636.7,18482.8,12.75},{38758.6,18485,12.77},{38770.7,18372.4,12.01},{38892.2,18376,11.89}} -- x, z, ground height in the map's files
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
	m.Name = "InnoCity30"
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^INNO30_(%u+)")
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
			elseif k == "GRY" then look(d, { ColorMap = pic.wall, NormalMap = pic.wallN })
			elseif k == "POD" then look(d, { ColorMap = pic.pod, NormalMap = pic.podN })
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
	return ("%d of 6 meshes in, moved %.2f up"):format(n, dy)
end
function M.undo()
	local old = parent():FindFirstChild("InnoCity30")
	if old then old:Destroy() end
end
return M
