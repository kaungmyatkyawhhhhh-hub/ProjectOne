--!strict
--[[ JunctionCity31 (Studio, Edit; 31 Dec 2026, owner: "the junction city is soo unrealistic too"). New outside of Junction City:
	hotel tower, office tower, shopping centre with screen and canopy, footbridge, forecourt, back lane.
	Written by tools/yangon/city/jc31_luau.py: change jc31_template.luau, not this file. How to: build/swarm31/junction_city/HANDOVER.md.
	  local W = loadstring(text)()
	  W.go(newModelId, { clad = id, glt = id, glp = id, lit = id, litE = id, site = id, pave = id, leaf = id, led = id, ledE = id, glassR = id })
	  W.check()   what of others still stands in the new ground, and terrain above the paving (both must say 0)
	  W.undo()    everything back       W.done()   throws the old parts away (after the owner's yes) ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local OLD = "JunctionCity31Old"
-- middle and size of every new mesh
local NEW: any = {
--@NEW@
}
-- invisible boxes: middle, size, turn about y, tilt about their own z
local COLL: any = {
--@COLL@
}
-- the solid floor under the paving
local FLOOR: any = {
--@FLOOR@
}
-- no old street poles, cables or kit houses here: x0, z0, x1, z1
local KEEP: any = {
--@KEEP@
}
-- the new ground (outline, x z)
local OUTLINE: any = --@OUTLINE@
-- picture on a plain mesh (tex) or as a SurfaceAppearance (sa); see-through; own colour
local LOOK: any = {
	HTL = { tex = "clad" }, OFF = { tex = "clad" }, POD = { tex = "clad" }, CAN = { tex = "clad" }, FBR = { tex = "clad" }, SIT = { tex = "site" }, PAV = { tex = "pave" },
	GLT = { sa = "glt", rough = true }, GLP = { sa = "glp", rough = true }, LIT = { sa = "lit", glow = true, night = true },
	LET = { sa = "lit", glow = true, night = true, day = 1.6 }, LED = { sa = "led", glow = true, own = 1.1 }, LEA = { sa = "leaf", alpha = true },
	BLK = { color = C(38, 38, 40) }, SIG = { color = C(28, 44, 110) }, WAT = { color = C(48, 122, 128), mat = "Glass", tr = 0.08 }, GLR = { color = C(196, 208, 208), mat = "Glass", tr = 0.55 },
}
local SOFT: any = { CAN = true, SIT = true, PAV = true, LIT = true, LET = true, LED = true, GLR = true, BLK = true, SIG = true, WAT = true } -- these throw no shadow (the canopy does: see below)
local M = {}
local function lands(): any return (workspace :: any).Yangon1to1.Landmarks end
local function park(i: Instance)
	local f = SS:FindFirstChild(OLD) or Instance.new("Folder")
	f.Name, f.Parent = OLD, SS
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = i.Name, i.Parent, f
	i.Parent = h
end
local function inside(x: number, z: number): boolean
	local r, j = false, #OUTLINE
	for i = 1, #OUTLINE do
		local a, b = OUTLINE[i], OUTLINE[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then r = not r end
		j = i
	end
	return r
end
local function skin(p: MeshPart, k: string, pic: any)
	local l = LOOK[k]
	for _, x in p:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	p.TextureID = if l.tex then "rbxassetid://" .. pic[l.tex] else ""
	p.Material = if l.mat then (Enum.Material :: any)[l.mat] else Enum.Material.SmoothPlastic
	p.Color, p.Transparency, p.CastShadow = l.color or C(255, 255, 255), l.tr or 0, k == "CAN" or not SOFT[k]
	p.DoubleSided = k == "LEA"
	if l.sa then
		local s: any = Instance.new("SurfaceAppearance")
		s.ColorMap = "rbxassetid://" .. pic[l.sa]
		if l.rough then s.RoughnessMap = "rbxassetid://" .. pic.glassR end
		if l.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
		if l.glow then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. (if k == "LED" then pic.ledE else pic.litE)), l.own or 0 end
		s.Parent = p
	end
	if l.day then p:SetAttribute("Glow", l.day) end -- names and lamps: seen by day too, they shine at night
	if l.night then CS:AddTag(p, "FacadeNight") end -- LIT has no Glow: the lit rooms are hidden by day
end
local function solid(m: Instance, q: any, n: string)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = n, true, 1, false, false
	p.Size, p.CFrame = V(q[4], q[5], q[6]), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0) * CFrame.Angles(0, 0, q[8])
	p.Parent = m
end
function M.go(newId: number, pic: any): string
	local L, o = lands(), {} :: { string }
	assert(not SS:FindFirstChild(OLD), "already in: M.undo() first")
	for _, k in { "clad", "glt", "glp", "lit", "litE", "site", "pave", "leaf", "led", "ledE", "glassR" } do assert(pic[k], "picture missing: " .. k) end
	local old, a = L.JunctionCity, IS:LoadAsset(newId)
	local m = Instance.new("Model")
	m.Name = "JunctionCity31"
	m.ModelStreamingMode = old.ModelStreamingMode
	local n = 0
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^JC31_(%u+)")
		local e = k and NEW[k]
		if e then
			n += 1
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			d.RenderFidelity = Enum.RenderFidelity.Precise
			d.Size, d.CFrame = V(unpack(e[2])), CFrame.new(unpack(e[1]))
			skin(d, k, pic)
			d.Parent = m
		end
	end
	for _, q in COLL do solid(m, q, "Col") end
	for _, q in FLOOR do solid(m, q, "Floor") end
	-- the old outside
	park(old)
	for _, e in { { "IrlSigns21Nov", "JunctionCity_NameWall" }, { "IrlSigns21Nov", "JunctionCity_RoofSign" }, { "IrlBuild21Nov", "JunctionCityCanopy" } } do
		local f = L:FindFirstChild(e[1])
		local d = f and f:FindFirstChild(e[2], true)
		if d then park(d) else table.insert(o, "not there: " .. e[2]) end
	end
	local B, c = (workspace :: any).Yangon1to1:FindFirstChild("Buildings"), 0
	local sh = B and B:FindFirstChild("Shell")
	for _, d in if sh then sh:GetDescendants() else {} do
		if d:IsA("BasePart") and inside(d.Position.X, d.Position.Z) then park(d) c += 1 end
	end
	local ko = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("KeepOut")
	for i, q in if ko then KEEP else {} do
		local b = Instance.new("Part")
		b.Name, b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.Transparency = "jc31_" .. i, true, false, false, false, 1
		b.Size, b.Position = V(q[3] - q[1], 400, q[4] - q[2]), V((q[1] + q[3]) / 2, 200, (q[2] + q[4]) / 2)
		b.Parent = ko
	end
	m.Parent = L
	a:Destroy()
	return n .. " new meshes (must be @N@), " .. c .. " old shells out; " .. table.concat(o, ", ")
end
function M.check(): string
	local m, n, o, t, seen = lands().JunctionCity31, 0, {} :: { string }, 0, {} :: any
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { m, (workspace :: any).Yangon1to1.Roads }
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	for _, q in FLOOR do
		local at, top = CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0), q[2] + q[5] / 2
		for _, d in workspace:GetPartBoundsInBox(at + V(0, 12, 0), V(q[4] - 1, 18, q[6] - 1), op) do
			if not seen[d] and d.Transparency < 1 then
				seen[d] = true
				n += 1
				if n < 40 then table.insert(o, d:GetFullName()) end
			end
		end
		for x = -q[4] / 2 + 2, q[4] / 2 - 2, 6 do
			for z = -q[6] / 2 + 2, q[6] / 2 - 2, 6 do
				local p = (at * CFrame.new(x, 0, z)).Position
				local h = workspace:Raycast(V(p.X, top + 12, p.Z), V(0, -11.95, 0), rp)
				if h then t += 1 end
			end
		end
	end
	return n .. " foreign parts in the new ground, " .. t .. " places with terrain above the paving: " .. table.concat(o, "; ")
end
function M.undo(): string
	local L, f = lands(), SS:FindFirstChild(OLD)
	if L:FindFirstChild("JunctionCity31") then L.JunctionCity31:Destroy() end
	local ko = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("KeepOut")
	for _, b in if ko then ko:GetChildren() else {} do if b.Name:sub(1, 5) == "jc31_" then b:Destroy() end end
	for _, h: any in if f then f:GetChildren() else {} do
		for _, x in h:GetChildren() do x.Parent = h.Value end
	end
	if f then f:Destroy() end
	return "old outside back"
end
function M.done() local f = SS:FindFirstChild(OLD) if f then f:Destroy() end end
return M
