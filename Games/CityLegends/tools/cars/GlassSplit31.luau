--!nocheck
--[[
	GlassSplit31 (Studio, Edit; 31 Dec 2026): seven cars had their windows and lamp covers in one mesh, so dark windows made black lamps.
	The old part goes out, two come in: SeeThrough_Window and SeeThrough_LampCover. Files: imports/sync/glass31/<model>.glb (tools/cars/glass_split.py);
	"_doors" in a file's name = the model <id>@doors. Upload each as a Model.

	    local GS = loadstring(source of this file)()
	    print(GS.check())                                        changes nothing: is every old part there, with the faces we expect
	    print(GS.go({ bentz_s680 = 123, ["bugotti_veyron@doors"] = 456 }))      asset ids of the uploaded models
	    print(GS.go(ids, true))                                  the same, also when the old mesh has other faces than expected (look first why)
	    print(GS.undo("bugotti_veyron"))                         the old part back, in <id> and in <id>@doors

	The old parts wait in ServerStorage.OldGlass31. Before a publish: look, then delete that folder.
	CutMoves / CarFix27 rows that name an old part do not find it any more: undo here first, then run those, then this again.
]]
local AS, SS = game:GetService("AssetService"), game:GetService("ServerStorage")
local V = Vector3.new
local GS = {}

-- NUMBERS (written by tools/cars/glass_split.py, metres = CarModels studs; at = from the old part's middle, mid = the old part's middle in the file)
local CARS = {
	["bentz_s680"] = { part = "SeeThrough_Window", mid = V(0.010187, 0.246723, -0.042700), size = V(1.835633, 0.808033, 5.381213), faces = 2870, new = {
		{ "Window", at = V(-0.000000, 0.206131, 0.490999), size = V(1.653860, 0.395772, 3.343146), faces = 1050 },
		{ "LampCover", at = V(0.000000, -0.022656, 0.000000), size = V(1.835633, 0.762721, 5.381213), faces = 1820 },
	} },
	["bentz_gls"] = { part = "SeeThrough_Window", mid = V(-0.000013, 0.340250, 0.007443), size = V(1.786973, 0.831727, 4.910390), faces = 1271, new = {
		{ "Window", at = V(-0.000000, 0.167566, -0.613932), size = V(1.625566, 0.496595, 1.366104), faces = 392 },
		{ "LampCover", at = V(-0.000000, -0.201919, 0.000000), size = V(1.786973, 0.427889, 4.910390), faces = 879 },
	} },
	["bugotti_chiron_pursport"] = { part = "SeeThrough_Bugatti_ChironRMS_2020Wi", mid = V(0.000010, 0.219113, 0.096340), size = V(2.180493, 0.604713, 4.177323), faces = 1818, new = {
		{ "Window", at = V(0.000000, 0.151667, -0.485531), size = V(1.639278, 0.301380, 1.738923), faces = 814 },
		{ "LampCover", at = V(0.000000, -0.128465, 0.000000), size = V(2.180493, 0.347783, 4.177323), faces = 1004 },
	} },
	["bugotti_chiron_supersport"] = { part = "SeeThrough_csBugatti_ChironSuperSpo", mid = V(0.000027, 0.227310, 0.080163), size = V(2.182147, 0.604767, 4.340963), faces = 1682, new = {
		{ "Window", at = V(-0.000000, 0.150665, -0.567431), size = V(1.639469, 0.303436, 1.739839), faces = 798 },
		{ "LampCover", at = V(-0.000000, -0.128583, -0.000000), size = V(2.182147, 0.347601, 4.340963), faces = 884 },
	} },
	["bugotti_veyron"] = { part = "SeeThrough_GLASS", mid = V(-0.062697, 0.220780, 0.046087), size = V(1.819703, 0.638619, 4.232601), faces = 6497, new = {
		{ "Window", at = V(0.062653, 0.164031, -0.441297), size = V(1.694397, 0.310557, 1.783990), faces = 1248 },
		{ "LampCover", at = V(-0.015587, -0.111058, -0.000000), size = V(1.788529, 0.416503, 4.232601), faces = 5249 },
	} },
	["bugotti_veyron@doors"] = { part = "SeeThrough_GLASS", mid = V(-0.000197, 0.220780, 0.046087), size = V(1.632040, 0.638620, 4.232600), faces = 5422, new = {
		{ "Window", at = V(0.000155, 0.164031, -0.441297), size = V(1.388752, 0.310557, 1.783990), faces = 582 },
		{ "LampCover", at = V(0.000157, -0.138029, -0.000000), size = V(1.632041, 0.362562, 4.232601), faces = 4840 },
	} },
	["bugotti_veyron_sport"] = { part = "SeeThrough_Bugatti_VeyronSuperSport", mid = V(-0.000033, 0.222100, 0.060063), size = V(2.102919, 0.607346, 4.254989), faces = 1855, new = {
		{ "Window", at = V(-0.000000, 0.141788, -0.458688), size = V(1.693438, 0.323769, 1.768485), faces = 814 },
		{ "LampCover", at = V(-0.000000, -0.097209, -0.000000), size = V(2.102919, 0.412928, 4.254989), faces = 1041 },
	} },
	["bugotti_veyron_sport@doors"] = { part = "SeeThrough_Bugatti_VeyronSuperSport", mid = V(-0.000033, 0.222100, 0.060063), size = V(1.629057, 0.607347, 4.254990), faces = 1349, new = {
		{ "Window", at = V(-0.000000, 0.153193, -0.458688), size = V(1.394940, 0.300959, 1.768485), faces = 458 },
		{ "LampCover", at = V(-0.000000, -0.178785, -0.000000), size = V(1.629056, 0.249776, 4.254989), faces = 891 },
	} },
	["bugotti_veyron_top"] = { part = "SeeThrough_Bugatti_VeyronGrandSport", mid = V(0.000173, 0.254597, 0.060050), size = V(2.102919, 0.666936, 4.254989), faces = 2723, new = {
		{ "Window", at = V(-0.000000, 0.141788, -0.450384), size = V(1.693438, 0.383359, 1.781152), faces = 1266 },
		{ "LampCover", at = V(-0.000000, -0.127004, 0.000000), size = V(2.102919, 0.412928, 4.254989), faces = 1457 },
	} },
	["bugotti_veyron_top@doors"] = { part = "SeeThrough_Bugatti_VeyronGrandSport", mid = V(0.000173, 0.254597, 0.060050), size = V(2.102920, 0.666937, 4.254990), faces = 2551, new = {
		{ "Window", at = V(-0.000000, 0.141788, -0.450384), size = V(1.693438, 0.383359, 1.781152), faces = 1230 },
		{ "LampCover", at = V(-0.000000, -0.179909, 0.000000), size = V(1.629056, 0.307118, 4.254989), faces = 1321 },
	} },
}
-- END NUMBERS

local NAME = { Window = "SeeThrough_Window", LampCover = "SeeThrough_LampCover" }
-- notes of CarFix27, CutMoves and GlassBack about the old mesh: on a new part their undo would bring the joined glass back
local HISTORY = { "MeshFix27", "MineFix27", "MeshBeforeMove", "MoveOldCFrame", "MeshNoGlass" }
-- @doors of this one: the door cut may have left the doors' glass in the body mesh too (then it was there twice)
local ALSO = { ["bugotti_veyron_top@doors"] = 2723 }

local function models()
	return game:GetService("ReplicatedStorage"):FindFirstChild("CarModels") or SS:FindFirstChild("CarModels", true)
end
local function vaultOf(id)
	local vault = SS:FindFirstChild("OldGlass31")
	return vault and vault:FindFirstChild(id)
end
local function far(a, b)
	return (a - b).Magnitude
end

-- the joined part: in the model, or in our store when this ran before. Name and size, because one Veyron has three parts of that name
local function oldPart(id)
	local car, model = CARS[id], models():FindFirstChild(id)
	assert(car, id .. ": no numbers for this model")
	assert(model, id .. ": no such model in CarModels")
	local kept, found = vaultOf(id), {}
	for _, d in if kept then kept:GetChildren() else model:GetChildren() do
		if d:IsA("MeshPart") and d.Name == car.part and far(d.Size, car.size) < 0.004 then
			table.insert(found, d)
		end
	end
	assert(#found == 1, string.format("%s: %d parts %s with the size we know, not 1", id, #found, car.part))
	return found[1], model, car
end

local function facesOf(content)
	local ok, n = pcall(function()
		local em = AS:CreateEditableMeshAsync(content)
		local count = #em:GetFaces()
		em:Destroy()
		return count
	end)
	return if ok then n else nil
end

-- "" when the old mesh is the one the files were made from (a few faces without area may be missing)
local function strange(id, old, car)
	local n = facesOf(old.MeshContent)
	if not n then
		return "its faces can't be counted"
	end
	if math.abs(n - car.faces) <= 8 or (ALSO[id] and math.abs(n - ALSO[id]) <= 8) then
		return ""
	end
	return string.format("the old mesh has %d faces, not %d", n, car.faces)
end

function GS.check()
	local out = {}
	for id in CARS do
		local ok, why = pcall(function()
			local old, _, car = oldPart(id)
			local odd = strange(id, old, car)
			return if odd == "" then "good" else odd
		end)
		table.insert(out, id .. ": " .. tostring(why) .. (if ok and vaultOf(id) then " (split already)" else ""))
	end
	table.sort(out)
	return table.concat(out, "\n")
end

-- the two new meshes of one uploaded file, with how the import turned them (two markers 100 units apart, 30 units = 1 metre; as CabinPlace27)
local function load(id, car, asset)
	local hold = game:GetService("InsertService"):LoadAsset(asset)
	local all = {}
	for _, d in hold:GetDescendants() do
		if d:IsA("MeshPart") then
			all[d.Name:match("^(.-)_Node") or d.Name:match("([^%.]+)$") or d.Name] = d
		end
	end
	local a, b = all.KitRef, all.KitRefX
	assert(a and b, id .. ": no KitRef / KitRefX in the upload")
	local d = b.Position - a.Position
	local unit = d.Magnitude / 100
	local origin = CFrame.new(a.Position) * CFrame.Angles(0, math.atan2(-d.Z, d.X), 0) * CFrame.new(0, 30 * unit, 0)
	local k = unit * 30
	local got = {}
	for _, r in car.new do
		local p = all[r[1]]
		assert(p, id .. ": the upload has no part " .. r[1])
		local at = origin:ToObjectSpace(p.CFrame)
		local s = at.Rotation:VectorToWorldSpace(p.Size / k)
		local off = math.max(far(at.Position / k, car.mid + r.at), far(V(math.abs(s.X), math.abs(s.Y), math.abs(s.Z)), r.size))
		assert(off < 0.003, string.format("%s %s: the upload is %.4f off, wrong file?", id, r[1], off))
		local n = facesOf(p.MeshContent)
		assert(not n or math.abs(n - r.faces) <= 8, string.format("%s %s: the upload has %s faces, not %d", id, r[1], tostring(n), r.faces))
		local own = at.Rotation:VectorToObjectSpace(r.size)
		table.insert(got, {
			row = r,
			turn = at.Rotation,
			size = V(math.abs(own.X), math.abs(own.Y), math.abs(own.Z)),
			mesh = AS:CreateMeshPartAsync(p.MeshContent, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise }),
		})
	end
	hold:Destroy()
	return got
end

local function clearNew(model)
	for _, d in model:GetChildren() do
		if d:GetAttribute("Glass31") then
			d:Destroy()
		end
	end
end

local function one(id, asset, force)
	local old, model, car = oldPart(id)
	local odd = strange(id, old, car)
	assert(odd == "" or force, id .. ": " .. odd .. ", left alone")
	local got = load(id, car, asset)
	-- everything is loaded and checked: from here nothing waits
	local new = {}
	for _, g in got do
		local q = old:Clone() -- (material, colour, picture, attributes)
		q:ApplyMesh(g.mesh)
		q.Name, q.Size, q.TextureID = NAME[g.row[1]], g.size, old.TextureID
		q.CFrame = old.CFrame * CFrame.new(g.row.at) * g.turn
		q.DoubleSided = old.DoubleSided
		for _, a in HISTORY do
			q:SetAttribute(a, nil)
		end
		if g.row[1] == "LampCover" then
			-- client/CarSkin isWindow passes over every name with "lamp" in it, so nobody would clear this one and it would stay a solid grey
			-- plate over the lamps: it gets here what clearGlass gave the joined part
			for _, c in q:GetChildren() do
				if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then
					c:Destroy()
				end
			end
			q.TextureID, q.Material, q.MaterialVariant = "", Enum.Material.SmoothPlastic, ""
			q.Color, q.Transparency, q.Reflectance, q.CastShadow = Color3.new(0, 0, 0), 0.9, 0, false
		end
		q:SetAttribute("Glass31", true)
		table.insert(new, q)
	end
	clearNew(model)
	if not vaultOf(id) then
		local vault = SS:FindFirstChild("OldGlass31") or Instance.new("Folder")
		vault.Name, vault.Parent = "OldGlass31", SS
		local kept = Instance.new("Folder")
		kept.Name, kept.Parent = id, vault
		old.Parent = kept
	end
	for _, q in new do
		q.Parent = model
	end
	return id .. ": split" .. (if odd ~= "" then " (" .. odd .. ")" else "")
end

function GS.go(ids, force)
	local out = {}
	for id, asset in ids do
		local ok, why = pcall(one, id, asset, force)
		table.insert(out, (if ok then "" else "NOT DONE ") .. tostring(why))
	end
	table.sort(out)
	return table.concat(out, "\n")
end

function GS.undo(id)
	local out = {}
	for _, name in { id, id .. "@doors" } do
		local kept, model = vaultOf(name), models():FindFirstChild(name)
		if kept and model then
			clearNew(model)
			for _, p in kept:GetChildren() do
				p.Parent = model
			end
			kept:Destroy()
			table.insert(out, name .. ": old glass back")
		end
	end
	local vault = SS:FindFirstChild("OldGlass31")
	if vault and #vault:GetChildren() == 0 then
		vault:Destroy()
	end
	return if #out > 0 then table.concat(out, "\n") else id .. ": nothing to undo"
end

return GS
