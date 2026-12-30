--!strict
--[[ SedonaWing30 (Edit; 30 Dec 2026, owner: "Our sedona looks so bad"). Puts tools/yangon/city/sedona_wing30.py's meshes in:
	the new Garden Wing, entrance roof and fountain (Landmarks.SedonaWing30), and takes the old wing out of the merged meshes.
	W = loadstring(text)()  W.go(newModelId, cutModelId)   Undo: version 3306. Photos: build/places29/sedona. ]]
local CS, IS = game:GetService("CollectionService"), game:GetService("InsertService")
local V, C = Vector3.new, Color3.fromRGB
local PIC = { tiles = 74283285213863, tilesN = 84398244553668, win = 130744553151415, lit = 80324544112694, litE = 118981273162514, glassR = 89783877079751, chq = 118118268322040, jet = 123517562006758 }
local NEW: any = {BAS={{34943.230,55.500,26783.075},{256.548,31.000,598.568}},CAP={{34933.001,159.650,26783.542},{287.030,195.099,608.588}},CHQ={{34762.000,49.250,26878.000},{43.200,7.500,43.200}},DRK={{34941.767,116.950,26780.945},{252.994,139.900,594.193}},EAV={{34932.551,143.300,26783.683},{287.552,166.199,608.174}},GLD={{34808.475,67.800,26886.562},{36.800,12.400,93.125}},JET={{34762.018,57.050,26877.983},{34.609,9.500,34.626}},LIN={{34942.837,123.167,26781.878},{232.230,96.132,570.788}},LIT={{34942.922,116.700,26782.993},{252.508,139.400,594.261}},ROF={{34932.601,154.200,26783.683},{287.452,185.999,608.174}},TAN={{34943.196,131.300,26783.257},{259.845,162.199,601.578}},WHT={{34933.514,124.400,26783.273},{279.478,131.200,601.829}},WIN={{34943.023,118.600,26782.609},{253.006,136.800,595.030}},WOD={{34871.851,53.600,26889.219},{5.143,15.200,41.927}}}
local CUT: any = {{k='CEL',s={442.688,8.254,685.460},n='CUT_CEL_0',nc={35100.343,57.292,26925.728}},{k='DRK',s={526.024,301.349,715.297},n='CUT_DRK_1',nc={34995.610,187.890,26812.370}},{k='EAV',s={488.426,166.532,714.597},n='CUT_EAV_2',nc={35017.530,72.596,26566.467}},{k='GLD',s={2.250,7.717,2.250}},{k='GLL',s={452.887,138.671,678.412},n='CUT_GLL_3',nc={35100.151,50.149,26925.226}},{k='MUL',s={436.946,20.141,672.375},n='CUT_MUL_4',nc={35150.175,49.421,26922.108}},{k='MUW',s={531.062,138.668,730.993},n='CUT_MUW_5',nc={34991.620,46.304,26855.270}},{k='NWH',s={440.554,264.655,683.655},n='CUT_NWH_6',nc={35148.124,188.740,26930.637}},{k='POL',s={358.688,32.178,141.562},n='CUT_POL_7',nc={35049.746,77.268,26930.342}},{k='ROF',s={442.688,304.103,692.395},n='CUT_ROF_8',nc={35080.874,199.020,26821.200}},{k='SED',s={518.808,182.478,739.193},n='CUT_SED_9',nc={35000.590,58.711,26942.659}},{k='SEW',s={474.701,126.364,648.243},n='CUT_SEW_10',nc={35020.300,66.618,26741.657}},{k='TER',s={470.180,160.570,640.304},n='CUT_TER_11',nc={35093.657,82.534,26615.834}},{k='WAT',s={357.180,30.408,140.055},n='CUT_WAT_12',nc={35049.753,78.198,26930.339}}}
local MAT: any = {
	BAS = { "Plaster", "YgnRenderStained", C(168, 151, 132) }, TAN = { "Plaster", "YgnRenderPainted", C(196, 183, 163) },
	WHT = { "Plaster", "YgnRenderPainted", C(226, 224, 217) }, CAP = { "SmoothPlastic", "", C(112, 48, 38) },
	EAV = { "SmoothPlastic", "", C(74, 46, 38) }, LIN = { "SmoothPlastic", "", C(168, 122, 104) },
	GLD = { "Plaster", "YgnRenderPainted", C(178, 152, 106) }, DRK = { "SmoothPlastic", "", C(34, 38, 36) },
	WOD = { "Wood", "", C(66, 42, 30) },
}
local NOSHADOW: any = { DRK = true, LIN = true, WIN = true, LIT = true, JET = true, CHQ = true }
local M = {}
local function sa(p: BasePart, t: any): any
	local s: any = Instance.new("SurfaceAppearance")
	for k, v in t do
		if k == "E" then s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. v) else s[k] = "rbxassetid://" .. v end
	end
	s.Parent = p
	return s
end
function M.go(newId: number, cutId: number): string
	local o: { string } = {}
	local L = (workspace :: any).Yangon1to1.Landmarks
	if L:FindFirstChild("SedonaWing30") then L.SedonaWing30:Destroy() end
	local a, b = IS:LoadAsset(newId), IS:LoadAsset(cutId)
	local m = Instance.new("Model")
	m.Name = "SedonaWing30"
	for _, d: any in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^SW30_(%u+)")
		local e = k and NEW[k]
		if e then
			for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
			local mat = MAT[k] or { "SmoothPlastic", "", C(255, 255, 255) }
			d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = k, true, false, false, false
			d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
			d.DoubleSided, d.TextureID, d.Size, d.CFrame = false, "", V(unpack(e[2])), CFrame.new(unpack(e[1]))
			d.Material, d.MaterialVariant, d.Color, d.CastShadow = (Enum.Material :: any)[mat[1]], mat[2], mat[3], not NOSHADOW[k]
			if k == "ROF" then sa(d, { ColorMap = PIC.tiles, NormalMap = PIC.tilesN })
			elseif k == "WIN" then sa(d, { ColorMap = PIC.win, RoughnessMap = PIC.glassR })
			elseif k == "CHQ" then sa(d, { ColorMap = PIC.chq, RoughnessMap = PIC.glassR })
			elseif k == "JET" then
				sa(d, { ColorMap = PIC.jet }).AlphaMode = Enum.AlphaMode.Transparency
				d.Transparency = 0.02
			elseif k == "LIT" then
				local s = sa(d, { ColorMap = PIC.lit, RoughnessMap = PIC.glassR, E = PIC.litE })
				s.EmissiveStrength, s.EmissiveTint = 0, C(255, 214, 160)
				d:SetAttribute("Glow", 2)
				CS:AddTag(d, "FacadeNight")
			end
			d.Parent = m
		end
	end
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- seen over the trees from far
	m.Parent = L
	for _, e in CUT do
		local hit: any = nil
		for _, d in L.Sedona:GetDescendants() do
			if d:IsA("MeshPart") and d.Name == e.k and ((d.Size - V(unpack(e.s))).Magnitude < 0.6 or (e.n and d:GetAttribute("OldMesh30"))) then hit = d end
		end
		local n: any = e.n and b:FindFirstChild(e.n, true)
		if hit and n then
			if not hit:GetAttribute("OldMesh30") then hit:SetAttribute("OldMesh30", hit.MeshId) end
			hit:ApplyMesh(n)
			hit.Size, hit.CFrame = n.Size, CFrame.new(unpack(e.nc))
		elseif hit and not e.n then hit:Destroy()
		else table.insert(o, "missing " .. e.k) end
	end
	for _, n in { "GardenWing", "RoofTowers" } do
		local f = L.SedonaLook:FindFirstChild(n)
		if f then f:Destroy() end
	end
	-- the old entrance set: its block roof and pole jets go, columns, lamps, planters and flags stay
	local E = L.SedonaEntrance
	local KEEP: any = { Pavilion = { LightSource = true, Downlight = true, Ceiling = true }, Fountain = { FountainLight = true, Water = true } }
	for g, keep in KEEP do
		for _, d in E[g]:GetChildren() do if not keep[d.Name] then d:Destroy() end end
	end
	for _, d in E.CoveredWay:GetChildren() do
		if d.Name == "Roof" or d.Name == "Ceiling" then d:Destroy()
		elseif d.Name == "Downlight" and d.Position.Y > 60.05 then d.CFrame += V(0, 60.05 - d.Position.Y, 0) end
	end
	for _, d in E.Grounds:GetChildren() do if d.Name == "Flag" then d:Destroy() end end -- the photos show bare poles
	E.Pavilion.Ceiling.Size = V(35, E.Pavilion.Ceiling.Size.Y, 100.4)
	for _, d in E:GetDescendants() do
		if d:IsA("BasePart") and d.Color == C(246, 244, 238) and d.Transparency < 1 then
			d.Color, d.Material, d.MaterialVariant = C(208, 205, 196), Enum.Material.Plaster, "YgnRenderPainted"
		end
	end
	local w = E.Fountain.Water
	w.Color, w.Material, w.Reflectance, w.Position = C(58, 78, 74), Enum.Material.SmoothPlastic, 0.12, V(w.Position.X, 52.35, w.Position.Z)
	w.Size = V(w.Size.X, 40.2, 40.2)
	for i, q in { { 34771, 26887, 4.4 }, { 34775, 26882, 3.6 }, { 34766, 26891, 3.4 } } do
		local s = Instance.new("Part")
		s.Name, s.Shape, s.Size, s.Anchored = "StoneBall", Enum.PartType.Ball, V(q[3], q[3], q[3]), true
		s.CanCollide, s.CanQuery, s.CanTouch = false, false, false
		s.Material, s.MaterialVariant, s.Color, s.Position = Enum.Material.Limestone, "RivLimestone", C(176, 160, 122), V(q[1], 52.2 + q[3] * 0.4, q[2])
		s.Parent = E.Fountain
	end
	a:Destroy()
	b:Destroy()
	return "in; " .. table.concat(o, ", ")
end
return M
