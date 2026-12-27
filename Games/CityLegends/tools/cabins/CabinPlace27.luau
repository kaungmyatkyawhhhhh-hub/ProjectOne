--!nocheck
--[[ CabinPlace27 (27 Dec 2026): puts a new inside made with tools/cabins into a car (Edit, in your Studio turn). One script for every car.
	1. set CAR, 2. upload imports/sync/cabins27/<id>_cabin.glb and its three pictures, write the ids into tools/cabins/ids.json, run
	python tools/cabins/place.py (it fills the table CARS below), 3. run this. (No model id yet: put the imported model in ServerStorage as CabinHold.)
	It works on CarModels.<id> and CarModels.<id>@doors. The old parts go to ServerStorage.OldCabin27.<id>; MODE = "undo" brings them back.
	Running it again replaces the new parts, the old ones stay safe. Before a publish: look, then delete OldCabin27. ]]
local wantCar, wantMode = ... -- _G.run("CabinPlace27", "toyoka_chaser", "place")
local MODE = wantMode or "place" -- "place", "undo", or "check" (changes nothing, only says what it would do)
local CAR = wantCar or "toyoka_chaser"
local v = Vector3.new
-- CARS (written by tools/cabins/place.py, do not type here)
local CARS = {
	toyoka_chaser = {
		model = 85145147742075,
		pic = { c = 99448562021844, r = 107072356351123, m = 92237075146817 },
		old = { "Body_Cabin_p1", "Body_Cabin_p2", "Body_CabinTile", "Body_CabinTrim", "Body_CabinLamp", "SteeringWheel_t18" },
		cover = { Body_JambCover = true, Body_JambCover2 = true },
		mirror = v(0.00000, 0.52300, -0.37200),
		ref = { -- parts that stay: name, middle from the root, size
			{ "Body_Base", v(0.00000, -0.03000, 0.13000), v(1.46333, 0.57000, 4.07000) },
			{ "Body_Chrome", v(0.00000, 0.23333, -0.24333), v(1.33333, 0.74333, 3.99000) },
			{ "Body_Exhaust", v(-0.31000, -0.48000, 1.79333), v(0.31000, 0.18667, 1.12333) },
			{ "Body_ExhaustHole", v(-0.41333, -0.46000, 2.29667), v(0.09333, 0.09667, 0.12000) },
			{ "Body_LampTail", v(-0.00333, 0.05333, 2.16333), v(1.50000, 0.11667, 0.08333) },
			{ "SeeThrough_Lens_Clear", v(0.00333, -0.05333, -2.16000), v(1.39000, 0.13667, 0.13333) },
			{ "SeeThrough_Lens_Orange", v(0.00000, -0.05000, -2.05667), v(1.55000, 0.13000, 0.14333) },
			{ "SeeThrough_Lens_Red", v(0.00000, 0.09000, 2.19667), v(1.54000, 0.17333, 0.16000) },
		},
		parts = { -- file, name in the game, door ("" = the body), middle from the root, size, colour, variant, kind
			{ "Cabin_Hard", "Body_Cabin_Hard", "", v(0.00306, 0.10277, 0.17629), v(1.69397, 1.06523, 3.10959), { 120, 117, 113 }, "CL_CabinHard", "Hard" },
			{ "Cabin_Detail", "Body_Cabin_Detail", "", v(-0.00205, 0.16351, 0.10621), v(1.34810, 0.91832, 1.80684), { 255, 255, 255 }, "", "Detail" },
			{ "Cabin_Dials", "Body_Cabin_Dials", "", v(0.39000, 0.18297, -0.85027), v(0.39486, 0.09871, 0.03399), { 255, 255, 255 }, "", "Dials" },
			{ "Needle_speed", "Needle_speed", "", v(0.31035, 0.17871, -0.84626), v(0.03246, 0.03108, 0.01170), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_rpm", "Needle_rpm", "", v(0.44635, 0.17871, -0.84626), v(0.03246, 0.03108, 0.01170), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_fuel", "Needle_fuel", "", v(0.25188, 0.18889, -0.84977), v(0.02245, 0.01752, 0.00703), { 255, 255, 255 }, "", "Needle" },
			{ "Needle_waterCH", "Needle_waterCH", "", v(0.53513, 0.18187, -0.84735), v(0.01704, 0.02233, 0.00869), { 255, 255, 255 }, "", "Needle" },
			{ "Cabin_Gloss", "Body_Cabin_Gloss", "", v(0.30141, -0.05447, -0.61370), v(0.84019, 0.38232, 0.37305), { 62, 61, 43 }, "CL_CabinCarbon", "Gloss" },
			{ "Cabin_Wheel", "SteeringWheel_t18_Leather", "", v(0.37900, 0.13300, -0.59621), v(0.37214, 0.35401, 0.15673), { 92, 93, 97 }, "CL_CabinLeather", "Wheel" },
			{ "Cabin_Pad", "SteeringWheel_t18_Pad", "", v(0.37900, 0.10344, -0.59242), v(0.23276, 0.17759, 0.07266), { 78, 78, 84 }, "CL_CabinHard", "Pad" },
			{ "GearLever", "GearLever", "", v(0.00000, -0.07777, -0.51327), v(0.04300, 0.10365, 0.04327), { 120, 121, 124 }, "CL_CabinLeather", "GearLever" },
			{ "Cabin_Suede", "Body_Cabin_Suede", "", v(0.00195, 0.11193, 0.36659), v(1.55122, 1.08387, 2.71317), { 160, 156, 150 }, "CL_CabinSuede", "Suede" },
			{ "Pedal_Clutch", "Pedal_Clutch", "", v(0.24500, -0.21278, -0.97612), v(0.06200, 0.24969, 0.12457), { 34, 34, 36 }, "CL_CabinHard", "Pedal" },
			{ "Pedal_Brake", "Pedal_Brake", "", v(0.36500, -0.21016, -0.97359), v(0.07000, 0.24492, 0.12951), { 34, 34, 36 }, "CL_CabinHard", "Pedal" },
			{ "Pedal_Gas", "Pedal_Gas", "", v(0.48700, -0.24807, -0.97519), v(0.05200, 0.31696, 0.10692), { 34, 34, 36 }, "CL_CabinHard", "Pedal" },
			{ "Cabin_Carpet", "Body_Cabin_Carpet", "", v(0.00511, -0.07807, 0.05675), v(1.47801, 0.70962, 2.25423), { 44, 45, 50 }, "CL_CabinCarpet", "Carpet" },
			{ "Door_R_Hard", "Body_Cabin_Hard", "Door_R", v(0.74523, 0.02994, -0.37251), v(0.21068, 0.65789, 1.04138), { 50, 51, 55 }, "CL_CabinHard", "Hard" },
			{ "Door_R_Detail", "Body_Cabin_Detail", "Door_R", v(0.69854, -0.01532, -0.35547), v(0.11591, 0.47436, 0.79578), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L_Hard", "Body_Cabin_Hard", "Door_L", v(-0.73680, 0.03310, -0.38267), v(0.21382, 0.66421, 1.06638), { 50, 51, 55 }, "CL_CabinHard", "Hard" },
			{ "Door_L_Detail", "Body_Cabin_Detail", "Door_L", v(-0.68854, -0.01532, -0.35547), v(0.11591, 0.47436, 0.79578), { 255, 255, 255 }, "", "Detail" },
			{ "Door_L2_Detail", "Body_Cabin_Detail", "Door_L2", v(-0.73485, 0.07451, 0.61907), v(0.23872, 0.86935, 1.01118), { 255, 255, 255 }, "", "Detail" },
			{ "Door_R2_Detail", "Body_Cabin_Detail", "Door_R2", v(0.73027, 0.07451, 0.62762), v(0.23601, 0.86935, 0.99408), { 255, 255, 255 }, "", "Detail" },
			{ "Cover", "Body_JambCover", "", v(-0.00042, 0.05256, 0.08080), v(1.74185, 1.18932, 3.84566), { 5, 5, 5 }, "", "Cover" },
		},
	},
}
-- END CARS
local WHITE = "rbxassetid://84668478346960" -- an all-white picture: what is bright in the dials' own picture glows (place.py fills it from ids.json "white")

local SS, RS, MS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("MaterialService")
local car = CARS[CAR]
assert(car, "no numbers for " .. CAR .. ": run tools/cabins/place.py")
local cars = RS:FindFirstChild("CarModels", true) or SS:FindFirstChild("CarModels", true)
assert(cars, "no CarModels")
local IDS = {}
for _, id in { CAR, CAR .. "@doors" } do
	if cars:FindFirstChild(id) then
		table.insert(IDS, id)
	end
end
assert(#IDS > 0, "no CarModels." .. CAR)
local vault = SS:FindFirstChild("OldCabin27")
local function home(model, where)
	if where == "" then
		return model
	end
	local doors = model:FindFirstChild("Doors")
	return if doors then doors:FindFirstChild(where) else nil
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
	for _, id in IDS do
		local kept = vault:FindFirstChild(id)
		if kept then
			clearNew(cars[id])
			for _, p in kept:GetChildren() do
				local to = home(cars[id], p:GetAttribute("From") or "") or cars[id]
				p:SetAttribute("From", nil)
				p.Parent = to
				n += 1
			end
			kept:Destroy()
		end
	end
	if #vault:GetChildren() == 0 then
		vault:Destroy()
	end
	return n .. " old parts of " .. CAR .. " are back"
end

-- 1. the new pieces and how the import turned them (two marker cubes 100 units apart; the file is ten times the game's size)
local hold = if car.model ~= 0 then game:GetService("InsertService"):LoadAsset(car.model) else SS:FindFirstChild("CabinHold")
assert(hold, "give the model id in ids.json or put the imported model in ServerStorage.CabinHold")
local all = {}
for _, d in hold:GetDescendants() do
	if d:IsA("MeshPart") then
		all[d.Name:match("^(.-)_Node") or d.Name:match("([^%.]+)$") or d.Name] = d
	end
end
local a, b = all.KitRef, all.KitRefX
assert(a and b, "no KitRef / KitRefX in the import")
local d = b.Position - a.Position
local unit = d.Magnitude / 100
local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30 * unit, 0)
local k = unit * 30 -- import studs for a metre of the car (CarModels: 1 stud = 1 metre)
local got, worst, bad = {}, 0, {}
for _, r in car.parts do
	local p = all[r[1]]
	assert(p, "missing in the import: " .. r[1])
	local at = origin:ToObjectSpace(p.CFrame)
	local s = at.Rotation:VectorToWorldSpace(p.Size / k)
	local off = math.max((at.Position / k - r[4]).Magnitude, (v(math.abs(s.X), math.abs(s.Y), math.abs(s.Z)) - r[5]).Magnitude)
	got[r[1]] = { part = p, at = at }
	worst = math.max(worst, off)
	if off > 0.002 then
		table.insert(bad, r[1] .. " " .. string.format("%.4f", off))
	end
end
assert(#bad == 0, "the import does not sit where it should: " .. table.concat(bad, ", "))
local noVariant = {}
for _, r in car.parts do
	if r[7] ~= "" and not MS:FindFirstChild(r[7], true) and not table.find(noVariant, r[7]) then
		table.insert(noVariant, r[7])
	end
end

-- 2. where the car's root is in a model: parts that stay, against their known places (they vote; the middle one of the votes wins)
local function rootOf(model)
	local votes = {}
	for _, r in car.ref do
		for _, p in model:GetChildren() do
			if p:IsA("BasePart") and p.Name == r[1] and (p.Size - r[3]).Magnitude < 0.006 then
				table.insert(votes, p.Position - r[2])
			end
		end
	end
	assert(#votes >= 2, model.Name .. ": too few of the known parts found, can't tell where its root is")
	local mid = {}
	for _, ax in { "X", "Y", "Z" } do
		local t = {}
		for _, q in votes do
			table.insert(t, q[ax])
		end
		table.sort(t)
		table.insert(mid, t[math.ceil(#t / 2)])
	end
	local root, agree = v(mid[1], mid[2], mid[3]), 0
	for _, q in votes do
		if (q - root).Magnitude < 0.004 then
			agree += 1
		end
	end
	assert(agree >= 2 and agree * 2 > #votes, model.Name .. ": the known parts do not agree on the root (" .. agree .. " of " .. #votes .. ")")
	return root
end
local OLD = {}
for _, n in car.old do
	OLD[n] = true
end
local function picture(p, withMetal, glow)
	if car.pic.c == 0 then
		return
	end
	local s = Instance.new("SurfaceAppearance")
	s.Name = "Cabin27"
	s.ColorMap = "rbxassetid://" .. car.pic.c
	if car.pic.r ~= 0 then
		s.RoughnessMap = "rbxassetid://" .. car.pic.r
	end
	if withMetal and car.pic.m ~= 0 then
		s.MetalnessMap = "rbxassetid://" .. car.pic.m
	end
	if glow and WHITE ~= "rbxassetid://0" then
		s.EmissiveMaskContent = Content.fromUri(WHITE)
		s.EmissiveStrength = glow
	end
	s.Parent = p
end

-- everything is checked first, for both models, so that a stop never leaves a car half done
local ROOTS = {}
for _, id in IDS do
	ROOTS[id] = rootOf(cars[id])
	for _, r in car.parts do
		assert(r[3] == "" or not cars[id]:FindFirstChild("Doors") or home(cars[id], r[3]), id .. ": no " .. r[3])
	end
end

-- 3. the old ones out, the new ones in
local report, later = {}, {}
for _, id in IDS do
	local model = cars[id]
	local root = ROOTS[id]
	local hasDoors = model:FindFirstChild("Doors") ~= nil
	local places = if hasDoors then { "", "Door_L", "Door_R", "Door_L2", "Door_R2" } else { "" }
	local out, mirrorLook, coverLook = {}, nil, nil
	for _, where in places do
		local h = home(model, where)
		for _, p in if h then h:GetChildren() else {} do
			if p:IsA("BasePart") and not p:GetAttribute("Cabin27") then
				local inCar = where == "" and hasDoors
				-- in a door the mirror glass outside and the black backs stay; without doors nothing of the backs is touched (they are one piece with the doors')
				if OLD[p.Name] or (inCar and car.cover[p.Name]) or (where == "" and p.Name == "Body_Mirror" and (p.Position - root - car.mirror).Magnitude < 0.12) then
					table.insert(out, { p, where })
				end
			end
		end
	end
	if MODE == "check" then
		table.insert(report, id .. ": " .. #out .. " old parts would go, root at " .. tostring(root))
		continue
	end
	for _, p in model:GetDescendants() do -- a second time, with OldCabin27 already deleted: keep the looks the last new parts had
		if p:GetAttribute("Cabin27") and p:IsA("BasePart") then
			local s = p:FindFirstChildOfClass("SurfaceAppearance")
			mirrorLook = if p.Name == "Body_Mirror" and s then s:Clone() else mirrorLook
			coverLook = if car.cover[p.Name] then { Color = p.Color } else coverLook
		end
	end
	clearNew(model)
	if not vault then
		vault = Instance.new("Folder")
		vault.Name = "OldCabin27"
		vault.Parent = SS
	end
	local keep = vault:FindFirstChild(id) or Instance.new("Folder")
	keep.Name, keep.Parent = id, vault
	for _, o in out do
		o[1]:SetAttribute("From", o[2])
		o[1].Parent = keep
	end
	for _, p in keep:GetChildren() do
		mirrorLook = if p.Name == "Body_Mirror" then p:FindFirstChildOfClass("SurfaceAppearance") else mirrorLook
		coverLook = if car.cover[p.Name] then p else coverLook
	end
	local n = 0
	for _, r in car.parts do
		local g, kind = got[r[1]], r[8]
		if kind == "Cover" and not hasDoors then
			continue
		end
		local where = if hasDoors then r[3] else ""
		local h = home(model, where)
		assert(h, id .. ": no " .. where)
		local p = g.part:Clone()
		p:ClearAllChildren()
		p.Name, p.TextureID = r[2], ""
		p.Size = g.part.Size / k
		p.CFrame = CFrame.new(root + r[4]) * g.at.Rotation
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, true, true
		p.Color, p.Material, p.MaterialVariant, p.Reflectance, p.Transparency = Color3.fromRGB(r[6][1], r[6][2], r[6][3]), Enum.Material.SmoothPlastic, r[7], 0, 0
		if kind == "Detail" then
			picture(p, true)
		elseif kind == "Dials" or kind == "Needle" then
			p.CastShadow = false
			picture(p, false, if kind == "Dials" then 0.8 else 1.1)
		elseif kind == "Mirror_In" then
			p.CastShadow = false
			if mirrorLook then
				mirrorLook:Clone().Parent = p
			else
				p.Color, p.Reflectance = Color3.fromRGB(120, 132, 142), 0.4
			end
		elseif kind == "Cover" then
			p.CastShadow = false
			if coverLook then
				p.Color = coverLook.Color
			end
		end
		if where ~= "" then
			p:SetAttribute("Door", where:sub(6))
		end
		p:SetAttribute("Cabin27", true)
		p.Parent = h
		table.insert(later, p)
		n += 1
	end
	table.insert(report, id .. ": " .. n .. " new, " .. #keep:GetChildren() .. " old kept")
end
for _, p in later do -- (these two stick only once the part is in the place)
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.RenderFidelity = Enum.RenderFidelity.Precise
end
if car.model ~= 0 then
	hold:Destroy()
end
return table.concat(report, " | ") .. " | biggest gap to the plan " .. string.format("%.5f", worst) .. " | variants missing: " .. (if #noVariant > 0 then table.concat(noVariant, ", ") else "none")
