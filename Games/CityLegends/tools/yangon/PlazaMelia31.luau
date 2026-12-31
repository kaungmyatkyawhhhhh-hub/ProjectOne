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
	GLP = { {34883.1, 83.838, 27570.8}, {545.254, 80.323, 779.625} },
	GLR = { {34750.9, 100.86, 27810.9}, {185.926, 17.5, 257.701} },
	GLT = { {34917.4, 232.761, 27616.2}, {466.812, 216.517, 637.625} },
	HTL = { {34760.8, 183.338, 27821.3}, {305.188, 291.845, 281.166} },
	LET = { {34701.6, 182.199, 27578}, {183.555, 281.58, 478.6} },
	LIT = { {34902.8, 203.68, 27568.8}, {505.848, 274.68, 775.943} },
	MAL = { {34913.7, 88.25, 27432.8}, {487.547, 86.1, 507.104} },
	PAV = { {34798.4, 75.066, 27511.9}, {225.238, 59.787, 838.172} },
	PLM = { {34654.9, 50.347, 27825.7}, {60.695, 22.254, 206.564} },
	PLS = { {34645, 43.658, 27673.7}, {72.734, 7.97, 502.645} },
	PLT = { {34736.6, 169.035, 27842.5}, {166.832, 188.25, 235.207} },
	SIT = { {34724.7, 147.089, 27520.3}, {232.734, 218.842, 878.562} },
	TWR = { {34932.3, 243.25, 27432.2}, {439.086, 246.7, 271.678} },
	WAT = { {34717, 72.361, 27460.9}, {106.809, 64.298, 720.644} },
}
-- old merged meshes: kind and size today; n = what is left of it (in the cut model), no n = the whole part goes
local CUT: any = {
	{ k = "CEL", s = {505.69, 340.44, 779.62}, c = {34902.8, 213.64, 27570.8}, n = "CUT_CEL_0", nc = {34902.8, 81.577, 27570.8}, ns = {505.688, 76.316, 779.625} },
	{ k = "CHR", s = {422.89, 61.5, 260.33}, c = {34940.9, 74.11, 27376.6}, n = "CUT_CHR_1", nc = {34940.9, 74.11, 27376.6}, ns = {422.894, 61.5, 260.331} },
	{ k = "CRN", s = {337.92, 37.75, 205.81}, c = {34984.6, 371.24, 27397.5} },
	{ k = "DRK", s = {542.18, 343.71, 779.62}, c = {34884.6, 210.5, 27570.8}, n = "CUT_DRK_2", nc = {34911.1, 65.939, 27513.6}, ns = {479.436, 54.592, 648.22} },
	{ k = "FAS", s = {236.63, 4.55, 646.43}, c = {34731.2, 58.84, 27481.8}, n = "CUT_FAS_3", nc = {34680.5, 58.84, 27540.9}, ns = {81.334, 4.55, 494.002} },
	{ k = "GLA", s = {227.71, 292.5, 198.4}, c = {35036, 206.11, 27397.5} },
	{ k = "GLB", s = {227.57, 225, 113.47}, c = {34828, 236.11, 27488.5} },
	{ k = "GLD", s = {52.13, 1.59, 17.09}, c = {34712, 51.79, 27098.3} },
	{ k = "GLM", s = {183.15, 213.75, 266.83}, c = {34760.3, 200.48, 27807.7} },
	{ k = "GLP", s = {504.74, 60, 778.75}, c = {34902.8, 89.86, 27570.8} },
	{ k = "GRN", s = {488.04, 81.5, 474.49}, c = {34913.7, 84.11, 27416.2}, n = "CUT_GRN_4", nc = {34906.8, 51.61, 27410.2}, ns = {468.042, 16.5, 425.363} },
	{ k = "LAW", s = {128.47, 68.12, 31.97}, c = {34748.2, 162.67, 27886.4} },
	{ k = "LIT", s = {123.61, 1.18, 154.36}, c = {34738.2, 61.04, 27171.1} },
	{ k = "MEL", s = {277.13, 269.86, 677.29}, c = {34787.3, 192.43, 27623.1}, n = "CUT_MEL_5", nc = {34790.6, 95.867, 27620.1}, ns = {270.462, 76.732, 671.267} },
	{ k = "MUL", s = {480.34, 308.65, 767.44}, c = {34909.2, 198.04, 27570.4}, n = "CUT_MUL_6", nc = {34905.1, 81.79, 27575.1}, ns = {472.171, 76.147, 757.943} },
	{ k = "MUW", s = {250.66, 264, 697.45}, c = {34794.9, 175.36, 27590.8}, n = "CUT_MUW_7", nc = {34813.7, 89, 27333.2}, ns = {170.925, 91.281, 182.179} },
	{ k = "NWA", s = {435.92, 288.5, 245.68}, c = {34932.1, 207.92, 27421} },
	{ k = "NWC", s = {430.2, 288.5, 247.24}, c = {34929.2, 207.92, 27421.8} },
	{ k = "NWH", s = {181.72, 209.12, 248.46}, c = {34761.1, 202.61, 27802.5} },
	{ k = "NWY", s = {435.92, 284.75, 246.46}, c = {34932.1, 206.05, 27421.4} },
	{ k = "ORG", s = {54.18, 5.18, 18.28}, c = {34712.1, 57.87, 27098.3} },
	{ k = "PAV", s = {172.27, 67.5, 90.13}, c = {34755.9, 162.36, 27894.9} },
	{ k = "PBD", s = {72, 6.44, 37.88}, c = {34716, 57.65, 27108.9} },
	{ k = "RAL", s = {190.3, 140.62, 752.56}, c = {34765, 130.17, 27563.7}, n = "CUT_RAL_8", nc = {34773.7, 76.045, 27426.1}, ns = {172.816, 32.375, 162.604} },
	{ k = "RDL", s = {238.97, 259.03, 68}, c = {34733.2, 187.68, 27760.9} },
	{ k = "ROF", s = {503.61, 287.88, 777.67}, c = {34901.8, 237.42, 27571.7} },
	{ k = "SIL", s = {489.21, 45.62, 448.77}, c = {34913.8, 87.67, 27402.8} },
	{ k = "SOF", s = {236.63, 2.12, 646.41}, c = {34731.2, 57.62, 27481.8}, n = "CUT_SOF_9", nc = {34680.5, 57.62, 27540.9}, ns = {81.334, 2.121, 493.983} },
	{ k = "SOL", s = {270.41, 4.38, 129.22}, c = {34934.3, 380.05, 27431} },
	{ k = "SPA", s = {232.79, 285.12, 203.16}, c = {35035.9, 202.18, 27397.5} },
	{ k = "SPB", s = {234.98, 256.5, 121.07}, c = {34828, 251.86, 27488.8} },
	{ k = "STR", s = {89.21, 17.88, 76.79}, c = {34811.3, 133.55, 27184.1} },
	{ k = "WAT", s = {20.62, 0, 11.25}, c = {34774.9, 163.55, 27886.4} },
	{ k = "WLT", s = {10.19, 6.3, 76.55}, c = {34669.5, 64.26, 27359.6} },
}
-- invisible boxes: middle, size, turn
local COLL: any = {
	{34668.7, 43.78, 27422.5, 5.5, 3.2, 0.8, -0.12},
	{34667.4, 43.46, 27454.9, 64.5, 3.2, 0.8, -1.7},
	{34660.7, 43.2, 27486.5, 5.5, 3.2, 0.8, 3.02},
	{34662, 43.52, 27454.2, 64.5, 3.2, 0.8, 1.45},
	{34652.8, 43.84, 27428.7, 4.5, 3.1, 0.8, -0.12},
	{34651.8, 43.57, 27455, 52.41, 3.1, 0.8, -1.7},
	{34646.3, 43.36, 27480.7, 4.5, 3.1, 0.8, 3.02},
	{34647.3, 43.63, 27454.4, 52.41, 3.1, 0.8, 1.45},
	{34629, 41.66, 27678.9, 24.68, 3.5, 0.8, -2.91},
	{34620.7, 42.02, 27653.7, 56.71, 3.5, 0.8, 1.44},
	{34626.7, 42.28, 27622.8, 7.2, 3.5, 0.8, 0.88},
	{34634.5, 42.22, 27620.5, 11.05, 3.5, 0.8, -0.09},
	{34643, 42.06, 27626.5, 12.53, 3.5, 0.8, -1.07},
	{34643.5, 41.77, 27654, 44.28, 3.5, 0.8, -1.68},
	{34631, 46.046, 27626, 2, 6, 0.6, -0.12},
	{34609.9, 40.89, 27748, 3.24, 3, 0.8, 3.02},
	{34612, 41.16, 27719.8, 56.41, 3, 0.8, 1.44},
	{34617.1, 41.4, 27692.1, 2.88, 3, 0.8, -0.12},
	{34615, 41.13, 27720.2, 56.4, 3, 0.8, -1.7},
	{34613, 45.177, 27765, 6.6, 10, 4.8, -1.695},
	{34613, 40.377, 27765, 10.4, 0.7, 7.2, -1.695},
	{34680.4, 39.89, 27747.6, 12.36, 2.5, 0.8, -1.71},
	{34677.8, 39.81, 27757.2, 7.95, 2.5, 0.8, -2.04},
	{34672.3, 39.8, 27763.6, 9.2, 2.5, 0.8, -2.49},
	{34666.3, 39.84, 27766, 4.81, 2.5, 0.8, 2.99},
	{34661.6, 39.94, 27762, 8.73, 2.5, 0.8, 2.13},
	{34659, 40.04, 27754.4, 7.73, 2.5, 0.8, 1.64},
	{34661.4, 40.14, 27742.9, 16.19, 2.5, 0.8, 1.24},
	{34667.7, 40.18, 27732.4, 9.2, 2.5, 0.8, 0.65},
	{34673.7, 40.14, 27730, 4.81, 2.5, 0.8, -0.15},
	{34677.9, 40.07, 27732.5, 5.51, 2.5, 0.8, -0.87},
	{34680.4, 39.99, 27738, 7.07, 2.5, 0.8, -1.34},
	{34653.4, 39.78, 27827.5, 23.03, 3.4, 0.8, 0.13},
	{34656.2, 39.22, 27878, 105.42, 3.4, 0.8, -1.74},
	{34637.3, 38.88, 27930, 20.6, 3.4, 0.8, -3.14},
	{34631.5, 39.43, 27884, 92.44, 3.4, 0.8, 1.47},
	{34639, 39.88, 27833.5, 10.82, 3.4, 0.8, 0.98},
	{34797.2, 54.8, 27195.8, 2.2, 19.4, 2.2, 1.992},
	{34777.5, 54.8, 27201.6, 2.2, 19.4, 2.2, 1.86},
	{34758.5, 54.8, 27207.9, 2.2, 19.4, 2.2, 1.973},
	{34740.2, 54.8, 27216.9, 2.2, 19.4, 2.2, 1.931},
	{34688.9, 50, 27731.8, 3.6, 20, 3.6, -1.735},
	{34683, 50, 27767.3, 3.6, 20, 3.6, -1.735},
	{34675.8, 50, 27810.7, 3.6, 20, 3.6, -1.735},
	{34669.3, 50, 27850.1, 3.6, 20, 3.6, -1.735},
	{34662.7, 50, 27889.6, 3.6, 20, 3.6, -1.735},
	{34656.2, 50, 27929.1, 3.6, 20, 3.6, -1.735},
}
-- where new ground pieces lie: x0, z0, x1, z1
local SPOTS: any = {
	{34688, 27092, 34782, 27186},
	{34658, 27422.2, 34671.5, 27486.9},
	{34644.1, 27428.4, 34655.1, 27480.9},
	{34617, 27620, 34646, 27681.8},
	{34608.3, 27691.9, 34618.5, 27748.2},
	{34608.8, 27759.4, 34617.2, 27770.6},
	{34658.7, 27729.5, 34681.3, 27766.5},
	{34627, 27826, 34664.8, 27930},
}
local LED: any = {34772.8, 27213.3, -0.298, -0.955}
local CB: any = {34955.5, 352.1, 27311.6, -0.785, -0.62, 37.98}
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
	M.keep()
	a:Destroy()
	b:Destroy()
	return n .. " new meshes; " .. table.concat(o, ", ")
end
-- (31 Dec) no street poles and cables of the kit inside the hotel's drive
function M.keep()
	local KO = (game:GetService("ReplicatedStorage") :: any).YgnKit:FindFirstChild("KeepOut")
	if not KO or KO:FindFirstChild("PlazaMelia31") then return end
	local k = Instance.new("Part")
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "PlazaMelia31", true, 1, false, false, false
	k.Size, k.Position = V(134, 600, 250), V(34653, 300, 27755)
	k.Parent = KO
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
	local KO = (game:GetService("ReplicatedStorage") :: any).YgnKit:FindFirstChild("KeepOut")
	if KO and KO:FindFirstChild("PlazaMelia31") then KO.PlazaMelia31:Destroy() end
	return "old outside back"
end
function M.done() local f = SS:FindFirstChild(OLD) if f then f:Destroy() end end
return M
