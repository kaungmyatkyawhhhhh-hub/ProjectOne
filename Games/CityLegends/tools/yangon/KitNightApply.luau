--[[
	KitNightApply.luau (Studio, Edit; 26 Dec 2026, judge: "shops that look dead at night"): puts the kit_night.py meshes into
	ReplicatedStorage.YgnKit.Templates: KGG_<pid> (the window glass, now with one picture for all: dark glass, lit rooms, lit
	shops, and the inside of open shops and the sign boards' faces) and KGR_<pid> (the same metal without those faces).
	Same triangles, same number of meshes. The look is one SurfaceAppearance; client/WorldFx.setFacadeNight switches its glow
	with the street lamps (tag FacadeNight, attribute Glow = the strength at night). YangonKitStream needs no change.

	local A = loadstring(source)()
	A.apply(A.IDS)     -> "kgr n, kgg n, skipped ..."
	A.look()           -> the look again on every KGG (after a new picture)
]]
local InsertService = game:GetService("InsertService")
local CollectionService = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")

local A = {}
A.IDS = { 111311149509476, 95381990663353, 130618712047790, 138207885680291, 103268665589333, 89849896333313, 115499619753652 }
A.COLOR = "rbxassetid://77259954026311"
A.GLOW = "rbxassetid://82659348575109"
A.GLOW3 = "rbxassetid://108333797478499" -- (26 Dec, colour study: shops brighter than flats; to try: A.GLOW = A.GLOW3, then A.look())
A.ROUGH = "rbxassetid://139069748056879"
A.METAL = "rbxassetid://93633537337741"
A.STRENGTH = 10

function A.dress(q: MeshPart)
	local sa = q:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
	local s = sa :: any
	s.ColorMapContent = Content.fromUri(A.COLOR)
	s.RoughnessMapContent = Content.fromUri(A.ROUGH)
	s.MetalnessMapContent = Content.fromUri(A.METAL)
	s.EmissiveMaskContent = Content.fromUri(A.GLOW)
	s.EmissiveTint = Color3.new(1, 1, 1)
	s.EmissiveStrength = 0
	sa.Name = "Night"
	sa.Parent = q
	q.Material, q.MaterialVariant = Enum.Material.SmoothPlastic, ""
	q.Color, q.Reflectance = Color3.new(1, 1, 1), 0
	q:SetAttribute("Glow", A.STRENGTH)
	CollectionService:AddTag(q, "FacadeNight")
end


-- "KGG_<pid>_<centre x y z>_<size x y z>" (tools/yangon/city/glb.py code: hundredths of a stud, n = minus)
local function number(s: string): number
	return tonumber((string.gsub(s, "^n", "-"))) :: number / 100
end
local function parse(name: string)
	local kind, id, cx, cy, cz, sx, sy, sz = string.match(name, "^(%u+%d*)_(%w+)_(n?%d+)_(n?%d+)_(n?%d+)_(n?%d+)_(n?%d+)_(n?%d+)")
	if not kind then
		return nil
	end
	return kind, id, Vector3.new(number(cx), number(cy), number(cz)), Vector3.new(number(sx), number(sy), number(sz))
end

function A.apply(ids: { number }): string
	local store = RS.YgnKit.Templates
	local kgr, kgg, skipped = 0, 0, {}
	for _, id in ids do
		local model = InsertService:LoadAsset(id)
		for _, d in model:GetDescendants() do
			if not d:IsA("MeshPart") then
				continue
			end
			local kind, pid, c, size = parse(d.Name)
			if not kind and d.Parent then
				kind, pid, c, size = parse((string.gsub(d.Parent.Name, "_Node$", "")))
			end
			local name = kind and (kind .. "_" .. pid)
			local old = name and store:FindFirstChild(name)
			if not old or (kind ~= "KGR" and kind ~= "KGG") then
				table.insert(skipped, d.Name)
				continue
			end
			local q = d:Clone()
			q:ClearAllChildren()
			q.Name = name
			q.Size = size
			q.TextureID = ""
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = true, false, false, false, true
			q.CastShadow = false
			q.DoubleSided = false
			q.RenderFidelity = Enum.RenderFidelity.Precise
			q.CollisionFidelity = Enum.CollisionFidelity.Box
			for k, v in old:GetAttributes() do
				q:SetAttribute(k, v)
			end
			q:SetAttribute("C", c)
			q:SetAttribute("S", size)
			if kind == "KGR" then
				q.Material, q.MaterialVariant, q.Color, q.Reflectance = old.Material, old.MaterialVariant, old.Color, old.Reflectance
				kgr += 1
			else
				A.dress(q)
				kgg += 1
			end
			for _, t in CollectionService:GetTags(old) do
				CollectionService:AddTag(q, t)
			end
			old:Destroy()
			q.Parent = store
		end
		model:Destroy()
		task.wait()
	end
	return string.format("kgr %d, kgg %d, skipped %d %s", kgr, kgg, #skipped, table.concat(skipped, " ", 1, math.min(5, #skipped)))
end

function A.look(): number
	local n = 0
	for _, q in RS.YgnKit.Templates:GetChildren() do
		if q:IsA("MeshPart") and string.sub(q.Name, 1, 4) == "KGG_" then
			A.dress(q)
			n += 1
		end
	end
	return n
end

return A
