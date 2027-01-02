--!nocheck
--[[ CabinMat35 (Studio, Edit): real materials in the cabins (owner, 2 Jan 2027: "the cars interiors too"). Data: build/swarm35/cabin_pbr/HANDOVER.md.
	local M = loadstring(source)() M.split = loadstring(UvSplit35b)() (the DBX: UvSplit35)
	M.cut("astin_dbx")          faces on one dot of the picture -> a part of their own (uploads meshes)
	M.go("astin_dbx", ids)      pictures and variants; M.check(car, ids) must say 0 bad; M.undo(car)
A row: part name, `pic` = only a part wearing this picture, v = variant + c colour, or maps n/r/m (k = new colour picture, "" = none). ]]
local M = {}
local CAB = "109217765664719"
local function maps(k, n, r, m, c, pic) return { k = k, n = n, r = r, m = m, c = c, pic = pic } end
local function v(name, c, pic) return { v = name, c = c, pic = pic } end
local cab = maps("dbx_cabin_c", "dbx_cabin_n", "dbx_cabin_r", "dbx_cabin_m", nil, CAB)
-- (2 Jan 2027: the trim's metal squares and the grilles' dot fields stay out: they look like a printed code; never upload them)
local ROWS = {
	astin_dbx = {
		Body_Cabin_p1 = { cab }, Body_Cabin_p2 = { cab }, Body_Cabin_p3 = { cab }, Body_Cabin_p4 = { cab },
		SteeringWheel_t20 = { cab, v("CL_LuxTwill", { 50, 50, 53 }, "133573555723480") },
		Body_Grille7 = { v("CL_LuxHoles", { 41, 42, 45 }) },
		Body_Carbon = { v("CL_LuxTwill", { 50, 50, 53 }) }, Body_Carbon_Fix7 = { v("CL_LuxSatin", { 74, 75, 79 }) }, SteeringWheel_t20_Fix5 = { v("CL_LuxSatin", { 74, 75, 79 }) }, -- (were white chrome)
		Body_Carbon_Fix6 = { v("CL_LuxTwill", { 50, 50, 53 }) },
	},
	toyoka_lc300 = { -- (example only, NOT placed: a retired car, players cannot drive it. Only cars of Cars.List are worth the work)
		Body_White_Leather_Seats = { v("CL_LuxNappa", { 206, 194, 174 }) }, Body_White_Leather_Body = { v("CL_LuxNappa", { 206, 194, 174 }) },
		Body_Leather_Points = { v("CL_LuxHoles", { 210, 198, 178 }) }, Body_Black_Leather = { v("CL_LuxNappa", { 42, 42, 44 }) },
		Body_Leather_Handles = { v("CL_LuxNappa", { 206, 194, 174 }) }, Body_Plastic_Beige = { v("CL_CabinHard", { 176, 164, 145 }) },
		Body_BlackPlastic_Rough = { v("CL_CabinHard", { 38, 38, 40 }) }, Body_BlackPlastic_Shiny = { v("CL_CabinPiano", { 14, 14, 16 }) },
		Body_Wood = { v("CL_LuxPore", { 92, 86, 83 }) }, Body_Metal_Grey = { v("CL_LuxSatin", { 150, 150, 152 }) },
		Body_Chrome = { maps("", nil, "plain_satin_r", "plain_white", { 198, 199, 201 }) },
		Body_Fabric = { v("CL_LuxLining", { 200, 190, 173 }) },
		Body_Textures_A = { maps("lc300_textures_c", "lc300_textures_n", "lc300_textures_r") },
	},
	bentlee_contgt = {
		Body_Leather = { v("CL_LuxNappa", { 132, 40, 38 }) },
		Body_Belt = { v("CL_LuxNappa", { 132, 40, 38 }) },
		Body_Leather2 = { v("CL_LuxNappa", { 40, 40, 42 }) },
		Body_Cabin2 = { v("CL_CabinSuede", { 140, 34, 32 }) },
		Body_Cabin4 = { v("CL_LuxPile", { 38, 38, 40 }) },
		Body_Carbon = { v("CL_LuxTwill", { 58, 58, 61 }) },
		Body_Trim2 = { v("CL_LuxSatin", { 110, 111, 115 }) },
		Body_Grille = { v("CL_LuxHoles", { 40, 40, 42 }) },
		SteeringWheel_t16 = { v("CL_CabinHard", { 36, 36, 38 }, "139354659829850") },
		Body_Cabin = { maps("bent_cabin_c", "bent_cabin_n", "bent_cabin_r", "bent_cabin_m") },
		["SteeringWheel_t16.001"] = { maps("bent_wheel_c", nil, "bent_wheel_r", "bent_wheel_m", nil, "105148896051601") },
		Body_Cabin5 = { maps("bent_wheel_c", nil, "bent_wheel_r", "bent_wheel_m", nil, "105148896051601") },
	},
	bugotti_chiron = {
		Body_ChironMI_Cabin_Leather_A = { v("CL_LuxNappa", { 181, 128, 90 }) },
		Body_ChironMI_Cabin_Suede_A1 = { v("CL_LuxPile", { 150, 104, 72 }) },
		SteeringWheel_t16 = { v("CL_LuxTwill", { 58, 58, 61 }, "79458979373462") },
	},
	bugotti_veyron = {
		Body_CUERO = { v("CL_LuxNappa", { 38, 38, 40 }) },
		Body_CUERO_NEG = { v("CL_LuxNappa", { 38, 38, 40 }) },
		SteeringWheel_t13 = { v("CL_LuxNappa", { 38, 38, 40 }, "76745121905719") },
		Body_MOTOSO = { v("CL_LuxLining", { 150, 150, 152 }) },
		Body_MOTOSO_NEGRO = { v("CL_LuxPile", { 40, 40, 42 }) },
		Body_PLASTIC = { v("CL_CabinHard", { 36, 36, 38 }) },
		Body_PLASTIC_COLOR_2 = { v("CL_LuxNappa", { 128, 128, 130 }) },
		Body_METAL_INTERIOR = { v("CL_LuxSatin", { 150, 151, 154 }) },
	},
	audy_r8 = {
		["SteeringWheel_t17.002"] = { v("CL_LuxNappa", { 36, 37, 39 }, "108078589554023") },
	},
	dearb_focus_rs = {
		Body_Leather2 = { v("CL_LuxNappa", { 36, 36, 38 }) },
		Body_Suede = { v("CL_CabinSuede", { 44, 44, 47 }) },
		Body_Cabin3 = { v("CL_LuxLining", { 44, 44, 46 }) },
	},
}
local MS = game:GetService("MaterialService")
local function models(car)
	local t = {}
	for _, n in { car, car .. "@doors" } do table.insert(t, game.ReplicatedStorage.CarModels:FindFirstChild(n)) end
	return t
end
local function store()
	local f = game.ServerStorage:FindFirstChild("CabinMat35Old") or Instance.new("Folder")
	f.Name, f.Parent = "CabinMat35Old", game.ServerStorage
	return f
end
local function each(car, fn)
	for _, m in models(car) do
		for _, p in m:GetDescendants() do
			local rows = p:IsA("MeshPart") and not p:GetAttribute("Piece35") and ROWS[car][p.Name]
			if not rows then continue end
			local s = p:FindFirstChildOfClass("SurfaceAppearance")
			local wears = p:GetAttribute("Cab35Pic") or p.TextureID .. " " .. (if s then s.ColorMap else "")
			for _, r in rows do if not r.pic or string.find(wears, r.pic, 1, true) then fn(p, r, s, wears, m) break end end
		end
	end
end
function M.cut(car) for _, m in models(car) do M.split.run(m) end end
function M.go(car, ids)
	local n = 0
	each(car, function(p, r, s, wears)
		if p:GetAttribute("Cab35Pic") then return end
		local id = function(k) return if k and k ~= "" then "rbxassetid://" .. assert(ids[k], k) else nil end
		local old = Instance.new("Folder")
		old.Name = p.Name
		old:SetAttribute("Tex", p.TextureID) old:SetAttribute("Col", p.Color) old:SetAttribute("Mat", p.Material.Name) old:SetAttribute("Var", p.MaterialVariant)
		local link = Instance.new("ObjectValue") link.Name, link.Value, link.Parent = "Part", p, old
		local pic = if s and s.ColorMap ~= "" then s.ColorMap else p.TextureID
		if s then s.Parent = old end
		old.Parent = store()
		p:SetAttribute("Cab35Pic", wears)
		if r.c then p.Color = Color3.fromRGB(unpack(r.c)) end
		if r.v then
			local mv = MS:FindFirstChild(r.v, true)
			p.TextureID, p.Material, p.MaterialVariant = "", if mv then mv.BaseMaterial else Enum.Material.SmoothPlastic, r.v
		else
			local a = Instance.new("SurfaceAppearance")
			a.AlphaMode = Enum.AlphaMode.Opaque
			if r.k ~= "" then a.ColorMap = id(r.k) or pic end
			if r.k == "" then p.TextureID = "" a.Color = p.Color end
			if s then a.Color = s.Color end
			if r.n then a.NormalMap = id(r.n) end
			if r.r then a.RoughnessMap = id(r.r) end
			if r.m then a.MetalnessMap = id(r.m) end
			a.Parent = p
		end
		n += 1
	end)
	return car .. ": " .. n .. " parts dressed"
end
function M.check(car)
	local bad, seen = {}, {}
	each(car, function(p, r)
		seen[p.Name] = true
		local s = p:FindFirstChildOfClass("SurfaceAppearance")
		if r.v and (p.MaterialVariant ~= r.v or s or not MS:FindFirstChild(r.v, true)) then table.insert(bad, p.Name .. " variant") end
		if not r.v and not (s and s.AlphaMode == Enum.AlphaMode.Opaque and (s.RoughnessMap ~= "")) then table.insert(bad, p.Name .. " maps") end
	end)
	for k in ROWS[car] do if not seen[k] then table.insert(bad, k .. " missing") end end
	return car .. ": " .. #bad .. " bad " .. table.concat(bad, ", ")
end
function M.undo(car)
	for _, f in store():GetChildren() do
		local p = f.Part.Value
		if not p or not (function() for _, m in models(car) do if p:IsDescendantOf(m) then return true end end end)() then continue end
		for _, c in p:GetChildren() do if c:IsA("SurfaceAppearance") then c:Destroy() end end
		p.TextureID, p.Color, p.Material, p.MaterialVariant = f:GetAttribute("Tex"), f:GetAttribute("Col"), Enum.Material[f:GetAttribute("Mat")], f:GetAttribute("Var")
		local s = f:FindFirstChildOfClass("SurfaceAppearance")
		if s then s.Parent = p end
		p:SetAttribute("Cab35Pic", nil)
		f:Destroy()
	end
	for _, m in models(car) do M.split.undo(m) end
end
-- more cars: a file like CabinRows12.luau
function M.add(f)
	for k, r in f(maps, v) do ROWS[k] = r end
end
return M
