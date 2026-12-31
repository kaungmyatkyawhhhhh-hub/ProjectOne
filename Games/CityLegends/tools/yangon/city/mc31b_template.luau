--!strict
--[[ PlazaMelia31b (Studio, Edit; 31 Dec 2026, round 2 after JUDGE_2, on top of PlazaMelia31 = version 3418).
	One stone floor from the road to the hotel, kerbed islands with joined hedges, big trees, darker matt bands and glass, a warm night.
	Written by tools/yangon/city/mc31b_luau.py: change mc31b_template.luau, not this file.
	  local W = loadstring(text)()
	  W.go(newModelId, cutModelId, { clad = id, glt = id, glp = id, lit = id, litE = id, site = id, pave = id, glassR = id, dots = id, dotsE = id })
	  W.check()   the drive and the doors: must say "0 bad"        W.undo()   version 3418 back
	  W.done()    throws the parked old parts away (after the owner's yes) ]]
local CS, IS, SS, RS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local PLANTS = 109044795390662 -- the City Hall palms' picture, already on Roblox
local OLD, NAME = "PlazaMelia31bOld", "PlazaMelia31"
-- middle and size of every mesh
local NEW: any = {
--@NEW@
}
-- old meshes: size and middle now -> what is left of them (n), or gone
local CUT: any = {
--@CUT@
}
-- walls of planters, columns: x y z, sx sy sz, turn
local COLL: any = {
--@COLL@
}
-- the floor that carries wheels: x y z, sx sy sz, the way up; the last ones also: the way down the steps
local FLOOR: any = {
--@FLOOR@
}
-- big trees: x y z, height, which of the map's own trees
local TREES: any = {
--@TREES@
}
-- the drive, driven as a line: x, z
local PATHS: any = {
	{ "in and to the ramp", { 34594, 27789 }, { 34606, 27789 }, { 34620, 27786 }, { 34632, 27770 }, { 34636, 27740 }, { 34642, 27706 }, { 34660, 27686 }, { 34684, 27676 } },
	{ "in and south", { 34594, 27791 }, { 34612, 27793 }, { 34620, 27812 }, { 34620, 27840 }, { 34613, 27880 }, { 34610, 27940 }, { 34611, 27960 } },
	{ "mall ramp out", { 34616, 27566 }, { 34626, 27567 }, { 34634, 27568 } },
	{ "mall ramp in", { 34612, 27603 }, { 34622, 27604 }, { 34630, 27605 } },
}
local DOOR = { V(34650, 0, 27788), V(34681, 0, 27792) }
-- picture (nil = corner colours only), see-through, own colour, night = hidden by day
local LOOK: any = {
	MAL = { tex = "clad" }, TWR = { tex = "clad" }, HTL = { tex = "clad" }, SIT = { tex = "site" }, PAV = { tex = "pave" }, LET = { mat = "Metal" },
	GLT = { sa = "glt", rough = true }, GLP = { sa = "glp", rough = true }, LIT = { sa = "lit", rough = true, glow = "litE", night = true },
	GLR = { color = C(150, 178, 180), mat = "Glass", tr = 0.72 }, WAT = { color = C(62, 92, 86), mat = "Glass", tr = 0.08 },
	PLT = { sa = "plants", tint = C(200, 225, 190) }, PLM = { sa = "plants", tint = C(200, 225, 190) }, PLS = { sa = "plants", tint = C(148, 165, 135) },
	NIT = { color = C(72, 74, 88), mat = "Fabric", night = true }, -- dark sheets before the upper bands
	NAM = { color = C(168, 146, 108), mat = "Neon", night = true }, -- the name's soft face
	STR = { sa = "dots", glow = "dotsE", night = true }, -- string lights
}
local M = {}
local function lands(): any return (workspace :: any).Yangon1to1.Landmarks end
local function park(i: Instance)
	local f = SS:FindFirstChild(OLD)
	if not f then
		f = Instance.new("Folder")
		f.Name = OLD
		f.Parent = SS
	end
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = i.Name, i.Parent, f
	i.Parent = h
end
local function skin(p: any, k: string, pic: any)
	local l = LOOK[k]
	for _, x in p:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	p.TextureID = if l.tex then "rbxassetid://" .. pic[l.tex] else ""
	p.Material = if l.mat then (Enum.Material :: any)[l.mat] elseif l.tex then Enum.Material.Fabric else Enum.Material.SmoothPlastic -- Fabric: matt
	p.Color, p.Transparency = l.color or C(255, 255, 255), if l.night then 1 else l.tr or 0
	p.CastShadow = not (l.tr or l.night or k == "SIT" or k == "PAV")
	if l.sa then
		local s: any = Instance.new("SurfaceAppearance")
		s.ColorMap = "rbxassetid://" .. (if l.sa == "plants" then PLANTS else pic[l.sa])
		if l.rough then s.RoughnessMap = "rbxassetid://" .. pic.glassR end
		if l.tint or l.sa == "dots" then s.AlphaMode = Enum.AlphaMode.Transparency end
		if l.tint then s.Color = l.tint end
		if l.glow then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. pic[l.glow]), 0 end
		s.Parent = p
	end
	if l.night then CS:AddTag(p, "FacadeNight") end -- no Glow attribute: hidden by day (client WorldFx)
end
local function hidden(m: Instance, name: string, size: Vector3, cf: CFrame)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Transparency, p.CanTouch, p.CastShadow = name, true, 1, false, false
	p.Size, p.CFrame, p.Parent = size, cf, m
end
-- lamps and lights over the forecourt that nothing holds
local function loose(o: { string })
	local mid, half = V(34645, 70, 27800), V(90, 34, 175)
	for _, d in workspace:GetPartBoundsInBox(CFrame.new(mid), half * 2) do
		local n = d.Name:lower()
		local light = n:find("lamp") or n:find("light") or n:find("bulb") or d.Material == Enum.Material.Neon or d:FindFirstChildWhichIsA("Light")
		if light and d.Anchored and d.Size.Magnitude < 14 and d:IsDescendantOf((workspace :: any).Yangon1to1) and d.Position.Y > 44 and not d:FindFirstAncestor(NAME) then
			local held = false
			for _, q in workspace:GetPartBoundsInBox(d.CFrame, d.Size + V(0.6, 0.6, 0.6)) do
				if q ~= d and q.Transparency < 1 and not q:FindFirstAncestor(NAME) and q.Size.Magnitude < 400 then held = true break end
			end
			if not held then
				table.insert(o, string.format("loose lamp out: %s at %.0f %.0f %.0f", d.Name, d.Position.X, d.Position.Y, d.Position.Z))
				park(d)
			end
		end
	end
end
function M.go(newId: number, cutId: number, pic: any): string
	local L, o = lands(), {} :: { string }
	assert(not SS:FindFirstChild(OLD), "already in: M.undo() first")
	for _, k in { "clad", "glt", "glp", "lit", "litE", "site", "pave", "glassR", "dots", "dotsE" } do assert(pic[k], "no picture id: " .. k) end
	local MC, a, b = L.MyanmarCentre, IS:LoadAsset(newId), IS:LoadAsset(cutId)
	local m = Instance.new("Model")
	m.Name = NAME
	m.ModelStreamingMode = MC.ModelStreamingMode
	m:SetAttribute("Round", 2)
	local n = 0
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^MC31_(%u+)")
		local e = k and NEW[k]
		if e then
			n += 1
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.DoubleSided = k, true, false, false, false, k == "STR"
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			d.RenderFidelity = Enum.RenderFidelity.Precise
			d.Size, d.CFrame = V(unpack(e[2])), CFrame.new(unpack(e[1]))
			skin(d, k, pic)
			d.Parent = m
		end
	end
	for k in NEW do if not m:FindFirstChild(k) then table.insert(o, "NO MESH " .. k) end end
	for _, q in COLL do hidden(m, "Col", V(q[4], q[5], q[6]), CFrame.new(q[1], q[2], q[3]) * CFrame.Angles(0, q[7], 0)) end
	for _, q in FLOOR do
		local up = V(q[7], q[8], q[9]).Unit
		local right = if q[10] then V(q[10], q[11], q[12]).Unit else (Vector3.xAxis - up * up.X).Unit
		hidden(m, "Floor", V(q[4], q[5], q[6]), CFrame.fromMatrix(V(q[1], q[2], q[3]), right, up))
	end
	local kit = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("Templates")
	for i, t in TREES do
		local q: any = kit and (kit:FindFirstChild("OKA_ot1" .. (if t[5] == 1 then "" else "v" .. t[5])) or kit:FindFirstChild("OKA_ot1"))
		if q then
			local S, c = q:GetAttribute("S") or q.Size, q:GetAttribute("C") or V(0, q.Size.Y / 2, 0)
			local s, r = t[4] / S.Y, q:Clone()
			r.Name, r.Anchored, r.CanCollide, r.CanTouch, r.CanQuery, r.CastShadow, r.Transparency = "BigTree", true, false, false, false, true, 0
			r.Size, r.CFrame = S * s, CFrame.new(t[1], t[2], t[3]) * CFrame.Angles(0, i * 2.1, 0) * CFrame.new(c * s)
			r.Parent = m
			hidden(m, "Col", V(1.6, 12, 1.6), CFrame.new(t[1], t[2] + 6, t[3]))
		else table.insert(o, "no tree mesh " .. t[5]) end
	end
	-- round 1 away, then the old pieces it had left standing
	if L:FindFirstChild(NAME) then park(L[NAME]) else table.insert(o, "PlazaMelia31 was not there") end
	if MC:FindFirstChild("RampAprons") then park(MC.RampAprons) else table.insert(o, "RampAprons not there") end
	for _, e in CUT do
		local hit: any = nil
		for _, d in MC:GetDescendants() do
			if d:IsA("MeshPart") and not d:GetAttribute("PlazaMelia31b") and d.Name:match("^%w+") == e.k and (d.Size - V(unpack(e.s))).Magnitude < 0.6 and (d.Position - V(unpack(e.c))).Magnitude < 1.5 then hit = d break end
		end
		local new: any = e.n and b:FindFirstChild(e.n, true)
		if not hit then table.insert(o, "not there: " .. e.k)
		elseif e.n and not new then table.insert(o, "no cut mesh: " .. e.n)
		else
			if new then
				local r = hit:Clone()
				r:ApplyMesh(new)
				r.Size, r.CFrame = V(unpack(e.ns)), CFrame.new(unpack(e.nc))
				r:SetAttribute("PlazaMelia31b", true)
				r.Parent = hit.Parent
			end
			park(hit)
		end
	end
	m.Parent = L
	loose(o)
	a:Destroy()
	b:Destroy()
	return n .. " new meshes, " .. #FLOOR .. " floor boxes; " .. table.concat(o, ", ")
end
function M.check(): string
	local rp, op, bad, o = RaycastParams.new(), OverlapParams.new(), 0, {} :: { string }
	rp.RespectCanCollide, op.RespectCanCollide = true, true
	local function say(s: string) bad += 1 if #o < 25 then table.insert(o, s) end end
	for _, w in PATHS do
		local last: number? = nil
		for i = 2, #w - 1 do
			local a, b = V(w[i][1], 0, w[i][2]), V(w[i + 1][1], 0, w[i + 1][2])
			local d = (b - a).Unit
			for s = 0, (b - a).Magnitude do
				local p = a + d * s
				local h = workspace:Raycast(p + V(0, (last or 44) + 5, 0), V(0, -14, 0), rp)
				if not h then say(string.format("%s: no floor at %.0f %.0f", w[1], p.X, p.Z)) continue end
				if last and math.abs(h.Position.Y - last) > 0.45 then say(string.format("%s: step of %.2f at %.0f %.0f (%s)", w[1], h.Position.Y - last, p.X, p.Z, h.Instance:GetFullName())) end
				last = h.Position.Y
				local at = V(p.X, h.Position.Y + 3.7, p.Z)
				for _, q in workspace:GetPartBoundsInBox(CFrame.lookAt(at, at + d), V(6, 4.4, 2), op) do say(string.format("%s: %s stands in the way at %.0f %.0f", w[1], q:GetFullName(), p.X, p.Z)) break end
			end
		end
	end
	local d, last = DOOR[2] - DOOR[1], nil :: number?
	for s = 0, 1, 0.03 do
		local p = DOOR[1] + d * s
		local h = workspace:Raycast(p + V(0, (last or 41) + 4, 0), V(0, -10, 0), rp)
		if not h then say("door: no floor") continue end
		if last and math.abs(h.Position.Y - last) > 1 then say(string.format("door: step of %.2f at %.0f %.0f (%s)", h.Position.Y - last, p.X, p.Z, h.Instance.Name)) end
		last = h.Position.Y
		for _, q in workspace:GetPartBoundsInBox(CFrame.new(p.X, h.Position.Y + 3.6, p.Z), V(2, 4.4, 4), op) do say("door: in the way " .. q:GetFullName()) break end
	end
	return bad .. " bad" .. (if bad > 0 then ": " .. table.concat(o, "; ") else "")
end
function M.undo(): string
	local L, f = lands(), SS:FindFirstChild(OLD)
	if not f then return "nothing to undo" end
	local now = L:FindFirstChild(NAME)
	if now and now:GetAttribute("Round") == 2 then now:Destroy() end
	for _, d in L.MyanmarCentre:GetDescendants() do if d:GetAttribute("PlazaMelia31b") then d:Destroy() end end
	for _, h: any in f:GetChildren() do
		for _, x in h:GetChildren() do x.Parent = h.Value end
	end
	f:Destroy()
	return "round 1 (version 3418) is back"
end
function M.done() local f = SS:FindFirstChild(OLD) if f then f:Destroy() end end
return M
