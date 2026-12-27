--!nocheck
--[[ CabinPlace (27 Dec 2026): the new cabin of lambrini_lp750 (Edit, in your Studio turn). Made by build/cabin_lp750/v2/scripts/place.py.
	Needs: imports/sync/cabin/lp750_cabin.glb and lp750_wheel.glb uploaded (ids below), the CL_Cabin... MaterialVariants in MaterialService,
	and the pictures uploaded. It works on CarModels.lambrini_lp750 and lambrini_lp750@doors.
	The old parts go to ServerStorage.OldCabin27. MODE = "undo" brings them back. Before a publish: look, then delete OldCabin27.
	Running it again replaces the new parts, the old ones stay safe. ]]
local MODE = "place" -- or "undo"
local CABIN, WHEEL = 140236545402973, 118909870964948 -- asset ids of the two models (0 = take the models ServerStorage.CabinHold / WheelHold)
local PIC = { -- picture ids (0 = not there yet: the part stays plain)
	Detail = 75212877818470, -- cabin_detail_1024.png
	DetailRough = 104065322185275, -- cabin_detail_rough.png
	Screen = 103277820072510, -- screen_radio.png
	Emblem = 127978928758926, -- emblem.png
	Mirror = 128016283553022, -- a picture out of the back of the car, taken as a normal photo (the faces mirror it)
}
local OLD_NORMAL = "rbxassetid://117838243800717" -- the old bump picture: same layout, still right
local SS, RS, MS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("MaterialService")
local v = Vector3.new
-- the car's root seen from the middle of Body_Paint, in CarModels' own size (a third of the game's)
local ROOT = v(0.00000, -0.02665, 0.09782)
-- { part in the file, name in the game, where in the model with doors, where in the one without, middle from the root, size } ("" = the model, nil = not used)
local PARTS = {
	{ "Cabin_Suede", "Body_Cabin_Suede", "", "", v(0.00000, 0.02109, -0.38663), v(1.68652, 0.99236, 1.76807) },
	{ "Cabin_Leather", "Body_Cabin_Leather", "", "", v(0.00000, 0.01097, -0.40360), v(1.59668, 0.86902, 1.39233) },
	{ "Cabin_Hard", "Body_Cabin_Hard", "", "", v(0.00000, 0.00557, -0.62516), v(1.59961, 0.91986, 1.71484) },
	{ "Cabin_Gloss", "Body_Cabin_Gloss", "", "", v(-0.21838, -0.00160, -0.80069), v(0.62770, 0.53186, 0.95361) },
	{ "Cabin_Carpet", "Body_Cabin_Carpet", "", "", v(0.00000, -0.30772, -0.83158), v(1.29492, 0.27106, 0.61646) },
	{ "Cabin_Metal", "Body_Cabin_Metal", "", "", v(0.00000, -0.16480, -0.59400), v(1.88574, 0.57214, 1.13849) },
	{ "Cabin_Red", "Body_Cabin_Red", "", "", v(-0.00098, 0.03474, -0.27013), v(1.36621, 0.96836, 1.32723) },
	{ "Cabin_Detail", "Body_Cabin_Detail", "", "", v(0.00024, 0.00877, -0.47977), v(1.52197, 0.93593, 1.60522) },
	{ "Cabin_Boot", "Body_Cabin_Boot", "", "", v(0.00000, -0.15102, -1.87809), v(1.58398, 0.64711, 0.82617) },
	{ "Cabin_Screen", "Body_Cabin_Screen", "", "", v(0.00000, 0.02318, -0.66383), v(0.14533, 0.07587, 0.03058) },
	{ "Cabin_Hinges", "Body_Cabin_Hinges", nil, "", v(0.00000, -0.01740, -0.95792), v(1.89746, 0.20801, 0.16748) },
	{ "DoorL_Dull", "Body_Cabin_Dull", "Door_L", "", v(-0.80103, -0.02568, -0.35807), v(0.29053, 0.70013, 1.25098) },
	{ "DoorL_Red", "Body_Cabin_Red", "Door_L", "", v(-0.73047, -0.02204, -0.42716), v(0.02734, 0.13232, 0.07373) },
	{ "DoorL_Detail", "Body_Cabin_Detail", "Door_L", "", v(-0.77783, -0.07057, -0.31595), v(0.24023, 0.52722, 1.17700) },
	{ "DoorR_Dull", "Body_Cabin_Dull", "Door_R", "", v(0.80103, -0.02568, -0.35807), v(0.29053, 0.70013, 1.25098) },
	{ "DoorR_Red", "Body_Cabin_Red", "Door_R", "", v(0.71265, -0.02204, -0.54410), v(0.06299, 0.13232, 0.30762) },
	{ "DoorR_Detail", "Body_Cabin_Detail", "Door_R", "", v(0.77783, -0.07057, -0.31595), v(0.24023, 0.52722, 1.17700) },
	{ "Mirror_In", "Body_Mirror", "", "", v(-0.00815, 0.37713, -0.61576), v(0.19904, 0.05664, 0.07544) },
	{ "DoorL_Mirror", "Body_Mirror", "Door_L", "", v(-1.01123, 0.24065, -0.75211), v(0.22168, 0.10791, 0.05566) },
	{ "DoorR_Mirror", "Body_Mirror", "Door_R", "", v(1.01123, 0.24065, -0.75211), v(0.22168, 0.10791, 0.05566) },
	{ "Cover_Body", "Body_JambCover", "", nil, v(-0.01578, 0.01000, -0.09440), v(1.99934, 0.99790, 3.32323) },
	{ "Wheel_Suede", "SteeringWheel_t16_Suede", "", "", v(-0.37476, 0.12652, -0.46854), v(0.35693, 0.33521, 0.11987) },
	{ "Wheel_Hard", "SteeringWheel_t16_Hard", "", "", v(-0.38019, 0.07927, -0.50650), v(0.36267, 0.24023, 0.19531) },
	{ "Wheel_Detail", "SteeringWheel_t16_Detail", "", "", v(-0.37451, 0.12517, -0.49930), v(0.36621, 0.28223, 0.13940) },
	-- (never "badge", "logo" or "emblem" in a part's name: CarSkin.MARK_WORDS takes those parts out)
	{ "Wheel_Emblem", "SteeringWheel_t16_Crest", "", "", v(-0.37477, 0.13564, -0.43714), v(0.03000, 0.03290, 0.01248) },
}
local VARIANT = { Suede = "CL_CabinSuede", Leather = "CL_CabinLeather", Red = "CL_CabinLeather", Hard = "CL_CabinHard", Dull = "CL_CabinHard", Boot = "CL_CabinHard", Carpet = "CL_CabinCarpet", Metal = "CL_CabinMetal", Hinges = "CL_CabinMetal", Gloss = "CL_CabinCarbon" }

local cars = RS:FindFirstChild("CarModels", true) or SS:FindFirstChild("CarModels", true)
assert(cars, "no CarModels")
local MODELS = { ["lambrini_lp750@doors"] = 3, lambrini_lp750 = 4 }
local vault = SS:FindFirstChild("OldCabin27")
local function home(model, where)
	return if where == "" then model else model.Doors[where]
end
local function clearNew(model)
	for _, d in model:GetDescendants() do
		if d:GetAttribute("Cabin27") then
			d:Destroy()
		end
	end
end
if MODE == "undo" then
	assert(vault, "no OldCabin27")
	local n = 0
	for id in MODELS do
		local model = cars:FindFirstChild(id)
		if model and vault:FindFirstChild(id) then
			clearNew(model)
			for _, p in vault[id]:GetChildren() do
				local where = p:GetAttribute("From") or ""
				p:SetAttribute("From", nil)
				p.Parent = home(model, where)
				n += 1
			end
		end
	end
	vault:Destroy()
	return n .. " old parts are back"
end

-- 1. the new pieces and how the import turned them
local function pieces(asset, holdName)
	local hold = if asset ~= 0 then game:GetService("InsertService"):LoadAsset(asset) else SS:FindFirstChild(holdName)
	assert(hold, "give the asset id or put the model in ServerStorage." .. holdName)
	local all = {}
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") then
			all[d.Name:match("^(.-)_Node") or d.Name:match("([^%.]+)$") or d.Name] = d
		end
	end
	local a, b = all.KitRef, all.KitRefX
	assert(a and b, "no KitRef / KitRefX in " .. holdName)
	local d = b.Position - a.Position
	local unit = d.Magnitude / 100 -- studs for one unit of the file (the file is ten times the game's size)
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30 * unit, 0)
	return all, origin, unit * 30 -- (10 for the file, 3 for CarModels)
end
local got = {}
for _, set in { { CABIN, "CabinHold" }, { WHEEL, "WheelHold" } } do
	local all, origin, k = pieces(set[1], set[2])
	for name, p in all do
		got[name] = { part = p, at = origin:ToObjectSpace(p.CFrame), k = k }
	end
end
local worst, bad = 0, {}
for _, r in PARTS do
	local g = got[r[1]]
	assert(g, "missing in the import: " .. r[1])
	local size = g.at.Rotation:VectorToWorldSpace(g.part.Size / g.k)
	local off = math.max((g.at.Position / g.k - r[5]).Magnitude, (v(math.abs(size.X), math.abs(size.Y), math.abs(size.Z)) - r[6]).Magnitude)
	worst = math.max(worst, off)
	if off > 0.002 then
		table.insert(bad, r[1] .. " " .. string.format("%.4f", off))
	end
end
assert(#bad == 0, "the import does not sit where it should: " .. table.concat(bad, ", "))
local noVariant = {}
for _, name in VARIANT do
	if not MS:FindFirstChild(name, true) and not table.find(noVariant, name) then
		table.insert(noVariant, name)
	end
end

-- 2. the old ones out, the new ones in
if not vault then
	vault = Instance.new("Folder")
	vault.Name = "OldCabin27"
	vault.Parent = SS
end
local function isOld(p, where, plain)
	if not p:IsA("MeshPart") or p:GetAttribute("Cabin27") then
		return false
	end
	local n = p.Name
	return n:match("^Body_Cabin_p%d") ~= nil or n == "Body_Mirror" or (n:match("^SteeringWheel_t16") ~= nil and where == "") or (n == "Body_JambCover" and where == "" and not plain)
end
local function picture(p, id, rough, normal)
	local s = Instance.new("SurfaceAppearance")
	s.ColorMap = "rbxassetid://" .. id
	if normal then
		s.NormalMap = normal
	end
	if rough and rough ~= 0 then
		s.RoughnessMap = "rbxassetid://" .. rough
	end
	s.Parent = p
	return s
end
local report, later = {}, {}
for id, col in MODELS do
	local model = cars:FindFirstChild(id)
	assert(model, "no CarModels." .. id)
	local paint = model:FindFirstChild("Body_Paint")
	assert(paint, id .. ": no Body_Paint")
	local root = paint.Position + ROOT
	clearNew(model)
	local keep = vault:FindFirstChild(id) or Instance.new("Folder")
	keep.Name, keep.Parent = id, vault
	local places = { "" }
	if col == 3 then
		places = { "", "Door_L", "Door_R" }
	end
	local coverLook, mirrorLook
	for _, where in places do
		for _, p in home(model, where):GetChildren() do
			if isOld(p, where, col == 4) then
				p:SetAttribute("From", where)
				p.Parent = keep
			end
		end
	end
	for _, p in keep:GetChildren() do
		coverLook = if p.Name == "Body_JambCover" then p else coverLook
		mirrorLook = if p.Name == "Body_Mirror" then p:FindFirstChildOfClass("SurfaceAppearance") else mirrorLook
	end
	local n = 0
	for _, r in PARTS do
		local where = r[col]
		if where then
			local g = got[r[1]]
			local kind = r[1]:match("_(%a+)$")
			local p = g.part:Clone()
			p:ClearAllChildren()
			p.Name, p.TextureID = r[2], ""
			p.Size = g.part.Size / g.k
			p.CFrame = CFrame.new(root + r[5]) * g.at.Rotation
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, true, true
			p.Color, p.Material, p.MaterialVariant, p.Reflectance, p.Transparency = Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, VARIANT[kind] or "", 0, 0
			if kind == "Detail" and PIC.Detail ~= 0 then
				picture(p, PIC.Detail, PIC.DetailRough, OLD_NORMAL)
			elseif kind == "Emblem" then
				p.CastShadow = false
				if PIC.Emblem ~= 0 then picture(p, PIC.Emblem) else p.Color = Color3.fromRGB(16, 16, 17) end
			elseif kind == "Screen" then
				p.CastShadow = false
				if PIC.Screen ~= 0 then picture(p, PIC.Screen) else p.Color = Color3.fromRGB(8, 8, 10) end
			elseif kind == "Mirror" or kind == "In" then
				if PIC.Mirror ~= 0 then p.TextureID = "rbxassetid://" .. PIC.Mirror p:AddTag("MirrorFace") elseif mirrorLook then mirrorLook:Clone().Parent = p end
			elseif r[1] == "Cover_Body" and coverLook then
				p.Color, p.CastShadow = coverLook.Color, false
			end
			if where ~= "" then
				p:SetAttribute("Door", where:sub(6))
			end
			p:SetAttribute("Cabin27", true)
			p.Parent = home(model, where)
			table.insert(later, p)
			n += 1
		end
	end
	table.insert(report, id .. ": " .. n .. " new, " .. #keep:GetChildren() .. " old kept")
end
for _, p in later do -- (these two stick only once the part is in the place)
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
end
-- the two long strips at the roof were red tubes (judges: "floating red sticks"), but they close a gap over which the yellow roof
-- showed: they stay, as a part of their own in the lining's suede
local AS = game:GetService("AssetService")
for id in MODELS do
	for _, d in cars[id]:GetDescendants() do
		if d.Name == "Body_Cabin_RoofSeam" then
			d:Destroy()
		end
	end
	local red = home(cars[id], ""):FindFirstChild("Body_Cabin_Red")
	local seam = red:Clone()
	for part, mesh in { [red] = 103153550068113, [seam] = 82094347927644 } do
		local size, at = part.Size, part.CFrame
		local new = AS:CreateMeshPartAsync(Content.fromAssetId(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
		part:ApplyMesh(new)
		part.Size, part.CFrame = size, at
		new:Destroy()
	end
	seam.Name, seam.TextureID, seam.Color = "Body_Cabin_RoofSeam", "", Color3.fromRGB(32, 32, 33)
	seam.MaterialVariant = "CL_CabinSuede"
	seam.Parent = red.Parent
end
return table.concat(report, " | ") .. " | biggest gap to the plan " .. string.format("%.5f", worst) .. " | variants missing: " .. (if #noVariant > 0 then table.concat(noVariant, ", ") else "none")
