--!strict
--[[ PlazaMelia31 (Studio, Edit; 31 Dec 2026, owner: "the melia hotel ... needs to be realistic 1:1", "myanmar plaza is
	inaccurate too"). New outside of Myanmar Centre: mall, two office towers, hotel, round platform, forecourt.
	Written by tools/yangon/city/mc31_luau.py: change mc31_template.luau, not this file. Photos: build/places29/plaza_melia.
	  local W = loadstring(text)()
	  W.go(newModelId, cutModelId, { clad = id, glt = id, glp = id, lit = id, litE = id, site = id, pave = id, glassR = id })
	  W.check()   what still stands over a carriageway in front of the place (must say 0)
	  W.undo()    everything back       W.done()   throws the old parts away (after the owner's yes) ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C = Vector3.new, Color3.fromRGB
local PLANTS = 109044795390662 -- the City Hall palms' picture, already on Roblox
local OLD = "PlazaMelia31Old"
-- middle and size of every new mesh
local NEW: any = {
--@NEW@
}
-- old merged meshes: kind and size today; n = what is left of it (in the cut model), no n = the whole part goes
local CUT: any = {
--@CUT@
}
-- invisible boxes: middle, size, turn
local COLL: any = {
--@COLL@
}
-- where new ground pieces lie: x0, z0, x1, z1
local SPOTS: any = {
--@SPOTS@
}
local LED: any = --@LED@
local CB: any = --@CB@
-- picture (nil = corner colours only), see-through, own colour
local LOOK: any = {
	MAL = { tex = "clad" }, TWR = { tex = "clad" }, HTL = { tex = "clad" }, SIT = { tex = "site" }, PAV = { tex = "pave" }, LET = { mat = "Metal" },
	GLT = { sa = "glt", rough = true }, GLP = { sa = "glp", rough = true }, LIT = { sa = "lit", rough = true, night = true },
	GLR = { color = C(150, 178, 180), mat = "Glass", tr = 0.72 }, WAT = { color = C(70, 112, 106), mat = "Glass", tr = 0.08 },
	PLT = { sa = "plants", alpha = true }, PLS = { sa = "plants", alpha = true }, PLM = { sa = "plants", alpha = true },
}
local PRECISE: any = { PLT = true, PLS = true, PLM = true, LET = true, GLR = true, HTL = true, SIT = true, MAL = true, TWR = true, GLT = true, GLP = true, LIT = true }
local M = {}
local function lands(): any return (workspace :: any).Yangon1to1.Landmarks end
local function store(): Folder
	local f = SS:FindFirstChild(OLD) :: Folder?
	if f then return f end
	local n = Instance.new("Folder")
	n.Name = OLD
	n.Parent = SS
	return n
end
local function park(i: Instance)
	local h = Instance.new("ObjectValue")
	h.Name = i.Name
	h.Value = i.Parent
	h.Parent = store()
	i.Parent = h
end
local function skin(p: MeshPart, k: string, pic: any)
	local l = LOOK[k]
	for _, x in p:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	p.TextureID = if l.tex then "rbxassetid://" .. pic[l.tex] else ""
	p.Material = if l.mat then (Enum.Material :: any)[l.mat] else Enum.Material.SmoothPlastic
	p.Color, p.Transparency, p.CastShadow = l.color or C(255, 255, 255), l.tr or 0, not (l.tr or l.night or k == "SIT" or k == "PAV")
	if l.sa then
		local s: any = Instance.new("SurfaceAppearance")
		s.ColorMap = "rbxassetid://" .. (if l.sa == "plants" then PLANTS else pic[l.sa])
		if l.rough then s.RoughnessMap = "rbxassetid://" .. pic.glassR end
		if l.alpha then s.AlphaMode, s.Color = Enum.AlphaMode.Transparency, C(225, 255, 225) end
		if l.night then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. pic.litE), 0 end
		s.Parent = p
	end
	if l.night then CS:AddTag(p, "FacadeNight") end -- no Glow attribute: the lit rooms are hidden by day
end
function M.go(newId: number, cutId: number, pic: any): string
	local L, o = lands(), {} :: { string }
	assert(not SS:FindFirstChild(OLD), "already in: M.undo() first")
	local MC, a, b = L.MyanmarCentre, IS:LoadAsset(newId), IS:LoadAsset(cutId)
	local m = Instance.new("Model")
	m.Name = "PlazaMelia31"
	m.ModelStreamingMode = MC.ModelStreamingMode
	local n = 0
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^MC31_(%u+)")
		local e = k and NEW[k]
		if e then
			n += 1
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.DoubleSided = k, true, false, false, false, false
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			d.RenderFidelity = if PRECISE[k] then Enum.RenderFidelity.Precise else Enum.RenderFidelity.Automatic
			d.Size, d.CFrame = V(unpack(e[2])), CFrame.new(unpack(e[1]))
			skin(d, k, pic)
			d.Parent = m
		end
	end
	for _, q in COLL do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = "Col", true, 1, false, false
		p.Size, p.CFrame = V(q[4], q[5], q[6]), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0)
		p.Parent = m
	end
	-- the old outside
	local used: { [Instance]: boolean } = {}
	for _, e in CUT do
		local hit: any = nil
		for _, d in MC:GetDescendants() do
			if d:IsA("MeshPart") and not used[d] and d.Name:match("^%w+") == e.k and (d.Size - V(unpack(e.s))).Magnitude < 0.6 and (d.Position - V(unpack(e.c))).Magnitude < 1.5 then hit = d break end
		end
		local new: any = e.n and b:FindFirstChild(e.n, true)
		if not hit then table.insert(o, "not there: " .. e.k)
		elseif e.n and not new then table.insert(o, "no cut mesh: " .. e.n)
		else
			used[hit] = true
			if new then
				local r = hit:Clone()
				r:ApplyMesh(new)
				r.Size, r.CFrame = V(unpack(e.ns)), CFrame.new(unpack(e.nc))
				r:SetAttribute("PlazaMelia31", true)
				r.Parent = hit.Parent
				used[r] = true
			end
			park(hit)
		end
	end
	for _, path in { "DroneMatch.Pergola", "DroneMatch.RoundPlaza", "Front2026.GRN", "Front2026.POL", "Front2026.WAT" } do
		local g, x = path:match("^(%w+)%.(%w+)$")
		local f = MC:FindFirstChild(g :: string)
		for _, d in if f then f:GetDescendants() else {} do if d.Name == x and d.Parent then park(d) end end
	end
	for _, d in MC:GetDescendants() do if d.Name == "Col_front26" then park(d) end end
	if L:FindFirstChild("MeliaEntrance") then park(L.MeliaEntrance) end
	-- (29 Dec) beds, parasols and poles that would stand inside the new pieces; its trees stay
	local f29 = MC:FindFirstChild("Front29")
	for _, d in if f29 then f29:GetDescendants() else {} do
		if d:IsA("BasePart") and d.Name ~= "Tree" and d.Parent then
			for _, q in SPOTS do
				if d.Position.X > q[1] - 1 and d.Position.X < q[3] + 1 and d.Position.Z > q[2] - 1 and d.Position.Z < q[4] + 1 then
					table.insert(o, "Front29 out: " .. d.Name)
					park(d)
					break
				end
			end
		end
	end
	-- signs: the hotel's and the mall's names are real letters now; the screen and CB BANK move to their real places
	local s = L:FindFirstChild("IrlSigns21Nov")
	for _, d: any in if s then s:GetChildren() else {} do
		if d.Name:sub(1, 6) == "Melia_" or d.Name == "MyanmarPlaza_Name" then park(d)
		elseif d.Name == "MyanmarPlaza_LEDFrame" or d.Name == "LEDFrame" then park(d)
		elseif d.Name == "MyanmarPlaza_LED" or d.Name == "CBBank_RoofSign" then
			local c = d:Clone()
			park(d)
			c:SetAttribute("PlazaMelia31", true)
			local w = d.Size.X
			if d.Name == "MyanmarPlaza_LED" then
				local at = V(LED[1], 95.2, LED[2])
				c.Size, c.CFrame = V(54.2, 25.3, 0.4), CFrame.lookAt(at, at + V(LED[3], 0, LED[4]))
			else
				local at, k = V(CB[1], CB[2], CB[3]), (CB[6] - 5) / w
				c.Size, c.CFrame = V(w * k, d.Size.Y * k, 0.3), CFrame.lookAt(at, at + V(CB[4], 0, CB[5]))
			end
			for _, g in c:GetChildren() do
				if g:IsA("SurfaceGui") then
					g.PixelsPerStud *= w / c.Size.X
					if g.Face == Enum.NormalId.Back then g:Destroy() end
				end
			end
			c.Parent = s
		end
	end
	m.Parent = L
	a:Destroy()
	b:Destroy()
	return n .. " new meshes; " .. table.concat(o, ", ")
end
function M.check(): string
	local L, n, o = lands(), 0, {} :: { string }
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { (workspace :: any).Yangon1to1.Roads }
	for _, r in { L.MyanmarCentre, L:FindFirstChild("PlazaMelia31") } do
		for _, d in r:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "Col" and d.Size.X < 60 and d.Size.Z < 60 and d.Position.Y < 70 and d.Position.Y > 38 and d.Position.X < 34700 then
				local h = workspace:Raycast(d.Position + V(0, 60, 0), V(0, -90, 0), rp)
				if h and h.Instance:GetAttribute("RoadBox") == "R" then
					n += 1
					if n < 30 then table.insert(o, d:GetFullName():gsub("^.*Landmarks%.", "") .. " " .. tostring(d.Position)) end
				end
			end
		end
	end
	return n .. " over a carriageway: " .. table.concat(o, "; ")
end
function M.undo(): string
	local L, f = lands(), SS:FindFirstChild(OLD)
	if L:FindFirstChild("PlazaMelia31") then L.PlazaMelia31:Destroy() end
	for _, r in { L.MyanmarCentre, L:FindFirstChild("IrlSigns21Nov") } do
		for _, d in r:GetDescendants() do if d:GetAttribute("PlazaMelia31") then d:Destroy() end end
	end
	for _, h: any in if f then f:GetChildren() else {} do
		for _, x in h:GetChildren() do x.Parent = h.Value end
	end
	if f then f:Destroy() end
	return "old outside back"
end
function M.done() local f = SS:FindFirstChild(OLD) if f then f:Destroy() end end
return M
