--[[
	MCInteriors2026 (2026-12-24, owner: "the myanmar plaza , melia , sedona interiors are inaccurate rn" + "dont mess up
	with outdated pics"): puts city/mc_int26_patch.py's result into the placed Myanmar Centre
	(Workspace.Yangon1to1.Landmarks.MyanmarCentre): the 2026 mall atrium and the 2026 Melia lobby.
	  local M = require(...:Clone()); M.data = HttpService:JSONDecode(<mc1_int26.json>)
	  M.variants()        the three polished interior stones / woods as MaterialVariants
	  M.check(holding)    reads only: which old meshes / boxes / lights of the patch are found in the place
	  M.meshes(holding)   swaps, removes and adds the meshes. holding = Folder with the LoadAsset'ed mc1_int26_<n>.glb
	  M.collide()         drops / adds the collision boxes; a pitched box becomes an EscalatorRamp (tag MallEscalator)
	                      running the other way than the escalator beside it
	  M.lights()          drops / adds the point lights
	  M.texts()           the few plain-text plates (SurfaceGui)
	  M.undo()            everything back, from ServerStorage.MCInt26Old
	  M.clean()           deletes the undo copy (the place is at its size limit)
	Everything it makes carries attribute Int26. Edit mode only; each call is short.
]]
local CollectionService = game:GetService("CollectionService")
local MaterialService = game:GetService("MaterialService")
local ServerStorage = game:GetService("ServerStorage")

local M = {}
M.data = nil :: any
local MC = workspace.Yangon1to1.Landmarks.MyanmarCentre

-- colour map, roughness map, base material, studs a tile (tools/yangon/materials/interior_textures.py)
local VARIANTS = {
	YgnGranitePolished = { 71482403930739, 84330558597884, "Granite", 8 },
	YgnMarbleVein = { 100891196588799, 110420297340493, "Marble", 12 },
	YgnOakVeneer = { 112106611257801, 85350884133372, "Wood", 10.8 },
}
-- tools/yangon/materials/interior_signs.py
local PICTURES = { SG1 = 122672224223330, SG2 = 75834413282515, RB1 = 135864269253665, RB3 = 101245642633104 }
-- the mall floor and its band: grey polished granite and the amber inlay
local FLOOR = { MAR = Color3.fromRGB(236, 231, 224), CAR = Color3.fromRGB(226, 178, 118) }
-- the same numbers as P1Refit's SPEC
local LIGHT = {
	mall = { 22, 0.9, Color3.fromRGB(255, 250, 242) },
	atrium = { 30, 1.0, Color3.fromRGB(255, 252, 246) },
	shop = { 14, 0.7, Color3.fromRGB(250, 252, 255) },
	lobby = { 26, 1.2, Color3.fromRGB(255, 240, 214) },
	soffit = { 16, 0.8, Color3.fromRGB(255, 226, 180) },
}

local function store(): Folder
	local f = ServerStorage:FindFirstChild("MCInt26Old")
	if not f then
		f = Instance.new("Folder")
		f.Name = "MCInt26Old"
		f.Parent = ServerStorage
	end
	return f
end

local function keep(inst: Instance, where: string)
	local s = store()
	local f = s:FindFirstChild(where) or Instance.new("Folder")
	f.Name = where
	f.Parent = s
	inst.Parent = f
end

local function num(s: string): number
	return tonumber((string.gsub(s, "n", "-"))) / 100
end

-- "GRP_tag_cx_cy_cz_sx_sy_sz" (hundredths)
local function parse(name: string): (string?, Vector3?, Vector3?)
	local p = string.split((string.gsub(name, "_Node$", "")), "_")
	if #p < 8 then
		return nil
	end
	return p[1], Vector3.new(num(p[3]), num(p[4]), num(p[5])), Vector3.new(num(p[6]), num(p[7]), num(p[8]))
end

local function placed(name: string): MeshPart?
	local grp, c, s = parse(name)
	for _, d in MC.Meshes:GetDescendants() do
		if d:IsA("MeshPart") and d.Name == grp and (d.Position - c).Magnitude < 0.08 and (d.Size - s).Magnitude < 0.08 then
			return d
		end
	end
	return nil
end

local function sources(holding: Instance): { [string]: MeshPart }
	local out = {}
	for _, d in holding:GetDescendants() do
		if d:IsA("MeshPart") then
			local n = if parse(d.Name) then d.Name elseif d.Parent and parse(d.Parent.Name) then d.Parent.Name else nil
			if n then
				out[(string.gsub(n, "_Node$", ""))] = d
			end
		end
	end
	return out
end

local function boxPart(v): BasePart?
	local at, size = Vector3.new(v[1], v[2], v[3]), Vector3.new(math.max(v[4], 0.05), math.max(v[5], 0.05), math.max(v[6], 0.05))
	for _, p in workspace:GetPartBoundsInRadius(at, 0.5, M.params) do
		if (p.Position - at).Magnitude < 0.06 and (p.Size - size).Magnitude < 0.06 then
			return p
		end
	end
	for _, p in MC.Collide:GetChildren() do -- a box whose own middle is far from every face still counts
		if p:IsA("BasePart") and (p.Position - at).Magnitude < 0.06 and (p.Size - size).Magnitude < 0.06 then
			return p
		end
	end
	return nil
end

local function lightAt(l): Instance?
	for _, p in MC.Lights:GetChildren() do
		if p.Name == "Light_" .. l[1] and (p.Position - Vector3.new(l[2][1], l[2][2], l[2][3])).Magnitude < 0.1 then
			return p
		end
	end
	return nil
end

local function params()
	local o = OverlapParams.new()
	o.FilterType = Enum.RaycastFilterType.Include
	o.FilterDescendantsInstances = { MC.Collide }
	M.params = o
end

function M.variants(): string
	local out = {}
	for name, v in VARIANTS do
		local old = MaterialService:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		local mv = Instance.new("MaterialVariant")
		mv.Name = name
		mv.BaseMaterial = Enum.Material[v[3]]
		mv.StudsPerTile = v[4]
		mv.ColorMap = "rbxassetid://" .. v[1]
		mv.RoughnessMap = "rbxassetid://" .. v[2]
		mv.Parent = MaterialService
		table.insert(out, name)
	end
	return table.concat(out, ", ")
end

function M.check(holding: Instance?): string
	params()
	local D = M.data
	local out = {}
	local src = holding and sources(holding) or {}
	for _, s in D.swap do
		if not placed(s.old) then
			table.insert(out, "swap: not placed " .. s.old)
		end
		if holding and not src[s.new] then
			table.insert(out, "swap: not in holding " .. s.new)
		end
	end
	for _, n in D.destroy do
		if not placed(n) then
			table.insert(out, "destroy: not placed " .. n)
		end
	end
	local nLooks = 0
	for n in D.looks do
		nLooks += 1
		if holding and not src[n] then
			table.insert(out, "new: not in holding " .. n)
		end
	end
	local miss, ramps, lost = 0, 0, 0
	for _, v in D.drop do
		local p = boxPart(v)
		if not p then
			miss += 1
		elseif p.Name == "EscalatorRamp" then
			ramps += 1
		end
	end
	for _, l in D.lights_drop do
		if not lightAt(l) then
			lost += 1
		end
	end
	table.insert(out, string.format("swap %d, destroy %d, new %d | boxes: drop %d (not found %d, ramps among them %d), add %d | lights drop %d (not found %d), add %d",
		#D.swap, #D.destroy, nLooks, #D.drop, miss, ramps, #D.add, #D.lights_drop, lost, #D.lights_add))
	return table.concat(out, "\n")
end

local function dress(q: MeshPart, name: string, grp: string, c: Vector3, s: Vector3)
	for _, ch in q:GetChildren() do
		ch:Destroy()
	end
	q.Name = grp
	q.Size = s
	q.CFrame = CFrame.new(c)
	q.Anchored = true
	q.CanCollide, q.CanQuery, q.CanTouch = false, false, false
	q.CastShadow = false
	q.Reflectance = 0
	q.DoubleSided = false
	q.TextureID = ""
end

function M.meshes(holding: Instance): string
	local D = M.data
	local src = sources(holding)
	local swapped, gone, made = 0, 0, 0
	local folder = MC.Meshes:FindFirstChild("Interior2026")
	if folder then
		folder:Destroy()
	end
	folder = Instance.new("Model")
	folder.Name = "Interior2026"
	folder:SetAttribute("Int26", true)
	for _, sw in D.swap do
		local old = placed(sw.old)
		local from = src[sw.new]
		if old and from then
			local grp, c, s = parse(sw.new)
			local q = old:Clone()
			q:ApplyMesh(from)
			q.Size = s
			q.CFrame = CFrame.new(c)
			q:SetAttribute("Int26", true)
			if FLOOR[grp] then
				q.Material = Enum.Material.Granite
				q.MaterialVariant = "YgnGranitePolished"
				q.Color = FLOOR[grp]
				q.Reflectance = 0
			end
			q.Parent = old.Parent
			q.CollisionFidelity = Enum.CollisionFidelity.Box
			keep(old, "Meshes")
			swapped += 1
		end
	end
	for _, n in D.destroy do
		local old = placed(n)
		if old then
			keep(old, "Meshes")
			gone += 1
		end
	end
	for n, look in D.looks do
		local from = src[n]
		if from then
			local grp, c, s = parse(n)
			local q = from:Clone()
			dress(q, n, grp, c, s)
			q.Material = Enum.Material[look.mat]
			q.MaterialVariant = look.var or ""
			q.Color = Color3.fromRGB(look.rgb[1], look.rgb[2], look.rgb[3])
			q.Transparency = look.tr
			if PICTURES[grp] then
				q.TextureID = "rbxassetid://" .. PICTURES[grp]
				q.Color = Color3.new(1, 1, 1)
			end
			q.Parent = folder
			q.CollisionFidelity = Enum.CollisionFidelity.Box
			made += 1
		end
	end
	folder.Parent = MC.Meshes
	return string.format("swapped %d, removed %d, new %d", swapped, gone, made)
end

function M.collide(): string
	params()
	local D = M.data
	local dropped, missing, added, ramps = 0, 0, 0, {}
	for _, v in D.drop do
		local p = boxPart(v)
		if p then
			keep(p, "Collide")
			dropped += 1
		else
			missing += 1
		end
	end
	local old = {}
	for _, p in CollectionService:GetTagged("MallEscalator") do
		if p:IsDescendantOf(MC) and not p:GetAttribute("Int26") then
			table.insert(old, p)
		end
	end
	for _, v in D.add do
		local p = Instance.new("Part")
		p.Name = "Col"
		p.Anchored = true
		p.Size = Vector3.new(math.max(v[4], 0.05), math.max(v[5], 0.05), math.max(v[6], 0.05))
		p.CFrame = CFrame.new(v[1], v[2], v[3]) * CFrame.Angles(0, v[7], 0) * CFrame.Angles(0, 0, v[8] or 0)
		p.Transparency = 1
		p.CanTouch = false
		p.CastShadow = false
		p:SetAttribute("Int26", true)
		if v[8] then
			local best, bd = nil, 25
			for _, o in old do
				local d = (o.Position - p.Position).Magnitude
				if d < bd then
					best, bd = o, d
				end
			end
			p.Name = "EscalatorRamp"
			if best then
				for _, k in { "Speed" } do
					p:SetAttribute(k, best:GetAttribute(k))
				end
				p.CustomPhysicalProperties = best.CustomPhysicalProperties
				p:SetAttribute("Up", best:GetAttribute("Up") == false)
			end
			CollectionService:AddTag(p, "MallEscalator")
			table.insert(ramps, string.format("%s beside %s (%.1f studs) Up=%s", tostring(p.Position), best and tostring(best.Position) or "none", bd, tostring(p:GetAttribute("Up"))))
		end
		p.Parent = MC.Collide
		added += 1
	end
	return string.format("boxes: dropped %d (not found %d), added %d\n%s", dropped, missing, added, table.concat(ramps, "\n"))
end

function M.lights(): string
	local D = M.data
	local dropped, added = 0, 0
	for _, l in D.lights_drop do
		local p = lightAt(l)
		if p then
			keep(p, "Lights")
			dropped += 1
		end
	end
	for _, l in D.lights_add do
		local s = LIGHT[l[1]] or LIGHT.mall
		local p = Instance.new("Part")
		p.Name = "Light_" .. l[1]
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.Position = Vector3.new(l[2][1], l[2][2], l[2][3])
		p:SetAttribute("Int26", true)
		local pl = Instance.new("PointLight")
		pl.Range, pl.Brightness, pl.Color, pl.Shadows = s[1], s[2], s[3], false
		pl.Parent = p
		p.Parent = MC.Lights
		added += 1
	end
	return string.format("lights: dropped %d of %d, added %d", dropped, #D.lights_drop, added)
end

function M.texts(): string
	local f = MC.Meshes.Interior2026
	for _, t in M.data.texts do
		local at, n = Vector3.new(t.p[1], t.p[2], t.p[3]), Vector3.new(t.n[1], 0, t.n[2]).Unit
		local p = Instance.new("Part")
		p.Name = "PlainText"
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		p.Transparency = 1
		p.Size = Vector3.new(t.w, t.h, 0.05)
		p.CFrame = CFrame.lookAt(at, at + n)
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = math.min(90, 95 / t.h) -- text stops at 100 px
		g.LightInfluence = 0
		g.MaxDistance = 160
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1, 1)
		l.Text = t.text
		l.TextScaled = true
		l.TextColor3 = Color3.fromRGB(t.rgb[1], t.rgb[2], t.rgb[3])
		pcall(function()
			l.Font = Enum.Font[t.font]
		end)
		l.Parent = g
		g.Parent = p
		p.Parent = f
	end
	return "texts " .. #M.data.texts
end

function M.undo(): string
	local s = ServerStorage:FindFirstChild("MCInt26Old")
	if not s then
		return "nothing to undo"
	end
	for _, d in MC:GetDescendants() do
		if d.Parent and d:GetAttribute("Int26") then
			d:Destroy()
		end
	end
	local home = { Meshes = MC.Meshes, Collide = MC.Collide, Lights = MC.Lights }
	for _, f in s:GetChildren() do
		for _, d in f:GetChildren() do
			d.Parent = home[f.Name]
		end
	end
	s:Destroy()
	return "undone"
end

function M.clean(): string
	local s = ServerStorage:FindFirstChild("MCInt26Old")
	if s then
		s:Destroy()
	end
	return "undo copy deleted"
end

return M
