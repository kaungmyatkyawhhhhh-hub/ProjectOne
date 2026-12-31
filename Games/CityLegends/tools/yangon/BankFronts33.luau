--!nocheck
--[[ BankFronts33: four kinds of bank front, a cash machine room and a name board on 15 spots of Yangon. Names are plain text, no logos.
Notes, photo list, what is guessed: build/swarm31/banks/NOTES.md, HANDOVER.md. Made by build/swarm31/banks/spec.py, 1 Jan 2027. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look("hledan"))         -- reads only: what would go. No name = all 15
	print(M.go(MODEL, { det = 0, lit = 0, lit_e = 0 }, "hledan"))   -- model = new.glb uploaded as one model; no name = all 15. Safe to run again
	print(M.check("hledan"))        -- after go(): front, pictures, ground before the front
	print(M.undo("hledan"))         -- everything back as it was; no name = all
	print(M.done("hledan"))         -- only after the yes: deletes the old pieces
Names: parami hledan kabaraye_n insein bogyoke_e kabaraye_s pyay_n pyay_s bahosi myaynigone mahabandula merchant university sule agdtower
Old parts are never deleted: they wait in ServerStorage.BankFronts33Old. ]]
local M = {}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME = "BankFronts33"
-- mesh: middle and size in the front's own frame (X right, Y up, Z out to the road)
local MESH = {
	AD = { { 0, 6.325, 2.625 }, { 32.8, 20.65, 12.05 }, lit = false },
	AL = { { -9.965, 5.85, 5.8 }, { 7.47, 10.7, 5.7 }, lit = true },
	BD = { { 0, 8, 2.8 }, { 45.2, 24, 12.4 }, lit = false },
	CD = { { 0, 14.8, 0.575 }, { 60.6, 37.6, 7.95 }, lit = false },
	CL = { { 1.2, 24.4, 0.2 }, { 57.6, 17.2, 7.2 }, lit = true },
	DD = { { 0, 12.602, 4.048 }, { 44.6, 33.204, 14.896 }, lit = false },
	DL = { { -0, 12.75, 4.1 }, { 30.9, 0.06, 0.9 }, lit = true },
	MD = { { 0, 3.5, 5.5 }, { 16, 15, 11.8 }, lit = false },
	ML = { { 0, 6.25, 9.05 }, { 16, 9.5, 1.5 }, lit = true },
	NAGD = { { 0, -0.023, 0.175 }, { 13.71, 2.022, 0.35 }, lit = true },
	NAYA = { { -0, -0.021, 0.175 }, { 12.789, 2.018, 0.35 }, lit = true },
	NCB = { { 0.002, -0.006, 0.175 }, { 12.667, 2.047, 0.35 }, lit = true },
	NKBZ = { { -0, -0.006, 0.175 }, { 14.292, 1.988, 0.35 }, lit = true },
	NUAB = { { 0, -0.021, 0.175 }, { 14.609, 2.018, 0.35 }, lit = true },
	PD = { { 0, -1.5, 3 }, { 32, 3, 6 }, lit = false },
	SD = { { 0, 2.2, -1.99 }, { 24.3, 4.84, 5.22 }, lit = false },
}
-- walls the player touches, for every kind: a0, a1, y0, y1, b0, b1
local BOX = {
	A = { { -16, 16, -4, 16.6, 0, 3 }, { -16, -13.7, -4, 11.2, 3, 5.2 }, { -7.5, -5.2, -4, 11.2, 3, 5.2 }, { 1.2, 3.5, -4, 11.2, 3, 5.2 }, { 13.7, 16, -4, 11.2, 3, 5.2 }, { 3.5, 13.7, -4, 0.5, 3, 6.7 }, { 3.5, 13.7, -4, 1, 3, 5.8 }, { -13.7, -7.5, -4, 0.5, 3, 5.5 } },
	B = { { -22, 22, -4, 20, 0, 3.4 }, { -22, 22, 12, 20, 3.4, 5.5 }, { -22, -19, -4, 12, 3.4, 5.2 }, { -7.6, -5.8, -4, 12, 3.4, 5.2 }, { 5.8, 7.6, -4, 12, 3.4, 5.2 }, { 19, 22, -4, 12, 3.4, 5.2 }, { -21.5, 5, -4, 3.6, 6, 8.8 } },
	C = { { -30, 30, -4, 33.6, 0, 2.7 }, { -30, 30, 11.6, 33.6, 2.7, 4.2 }, { -30, -27.6, -4, 11.6, 2.7, 4.2 }, { -14.4, -12, -4, 11.6, 2.7, 4.2 }, { 1.2, 3, -4, 11.6, 2.7, 4.2 }, { 14.6, 16.4, -4, 11.6, 2.7, 4.2 }, { 28, 30, -4, 11.6, 2.7, 4.2 } },
	D = { { -22, 22, -4, 27, 0, 2.7 }, { -22, 22, 13, 27, 2.7, 5.2 }, { -22, -19.6, -4, 13, 2.7, 5.2 }, { -1.2, 1.2, -4, 13, 2.7, 5.2 }, { 19.6, 22, -4, 13, 2.7, 5.2 }, { -19.6, 19.6, -4, 0.5, 2.7, 9.6 }, { -19.6, 19.6, -4, 1, 2.7, 8.5 }, { -19.6, 19.6, -4, 1.5, 2.7, 7.4 }, { -19.6, 19.6, -4, 2, 2.7, 6.3 }, { -19.6, 19.6, -4, 2.5, 2.7, 5.2 } },
	M = { { -7.5, 7.5, -4, 11, 0, 8.4 }, { -7.3, 7.3, -4, 0.5, 8.4, 11.4 }, { -7.3, 7.3, -4, 1, 8.4, 10.4 }, { -7.3, 7.3, -4, 1.5, 8.4, 9 } },
	P = { { -16, 16, -3, 0, 0, 6 } },
	S = { { -12, 12, 0, 4.4, 0, 0.5 } },
}
-- kind; at: floor middle on the house wall; out: way to the road (x, z); size: stretch along the wall and of the depth; name: mesh, a, y, b, scale; room: cash machine room a, b; apron: stretch, from b, to b, top height, slope along the wall
-- keep: the client builds nothing in these boxes (a0, a1, b0, b1); goes: filler blocks x, y, z, height; lamps: a, y, b
local ST = {
	parami = { "AYA Parami Road", kind = "C", at = { 33766.3, 58.24, 19736.8 }, out = { 0.0409, -0.9992 }, size = { 0.777, 1 }, name = { "NAYA", 6.99, 29.9, 3.8, 1.75 }, keep = { { -22.7, 22.7, -4, 4.9 } }, goes = {  }, lamps = { { 0, 11, 8 } } },
	hledan = { "KBZ Hledan Road", kind = "B", at = { 26767.9, 41.8, 27793.3 }, out = { 0, 1 }, size = { 1.3, 1 }, name = { "NKBZ", 0, 16, 5.55, 2 }, room = { -40.5, 1 }, keep = { { -29.38, 29.38, 3.35, 9.1 }, { -48.7, -32.3, 0.4, 12.6 } }, goes = {  }, lamps = { { 17.29, 11.4, 10.5 }, { -40.5, 8.8, 13 } } },
	kabaraye_n = { "AYA Kabar Aye Pagoda Road north", kind = "A", at = { 35045.7, 76.3, 30191.9 }, out = { 0.8956, -0.4448 }, size = { 1.05, 1 }, name = { "NAYA", 1.58, 13.7, 5.7, 1.3 }, keep = { { -16.8, 16.8, 2.9, 7 } }, goes = {  }, lamps = { { -11.13, 10.6, 8.2 } } },
	insein = { "CB Insein Road", kind = "A", at = { 26318.6, 23.12, 25049.1 }, out = { -0.9386, 0.3451 }, size = { 0.906, 1 }, name = { "NCB", 1.36, 13.7, 5.7, 1.3 }, apron = { 0.9422, 3.3, 13.1, 23.063, 0.0059 }, keep = { { -14.496, 14.496, 2.9, 7 } }, goes = {  }, lamps = { { -9.6036, 10.6, 8.2 } } },
	bogyoke_e = { "KBZ Bogyoke Road east", kind = "A", at = { 39956.2, 25.2, 43596.6 }, out = { -0.0438, 0.999 }, size = { 0.941, 1 }, name = { "NKBZ", 1.41, 13.7, 5.7, 1.3 }, keep = { { -15.056, 15.056, 2.9, 7 } }, goes = {  }, lamps = { { -9.9746, 10.6, 8.2 } } },
	kabaraye_s = { "AYA Kabar Aye Pagoda Road south", kind = "A", at = { 35196.9, 99.16, 32909.3 }, out = { -0.9762, 0.217 }, size = { 0.869, 1 }, name = { "NAYA", 1.3, 13.7, 5.7, 1.3 }, apron = { 0.9038, 3.3, 11.7, 99.097, 0.0036 }, keep = { { -13.904, 13.904, 2.9, 7 } }, goes = {  }, lamps = { { -9.2114, 10.6, 8.2 } } },
	pyay_n = { "KBZ Pyay Road north", kind = "M", at = { 27769.1, 46.2, 25387.6 }, out = { 0.945, 0.327 }, size = { 1, 1 }, keep = { { -8.2, 8.2, -0.6, 11.6 } }, goes = {  }, lamps = { { 0, 8.8, 12 } } },
	pyay_s = { "AGD Pyay Road", kind = "S", at = { 28961.6, 74.1, 34587.3 }, out = { -0.8931, 0.4499 }, size = { 1, 1 }, name = { "NAGD", 0, 2.2, 0.5, 1.35 }, keep = {  }, goes = {  }, lamps = {  } },
	bahosi = { "KBZ Bahosi", kind = "B", at = { 30148.7, 43.7, 43220.4 }, out = { -0.0399, 0.9992 }, size = { 1.011, 1 }, name = { "NKBZ", 0, 16, 5.55, 2 }, room = { 31.5, 2 }, keep = { { -22.8486, 22.8486, 3.35, 9.1 }, { 23.3, 39.7, 1.4, 13.6 } }, goes = {  }, lamps = { { 13.4463, 11.4, 10.5 }, { 31.5, 8.8, 14 } } },
	myaynigone = { "AGD Myaynigone", kind = "D", at = { 29236.6, 51.34, 35990.2 }, out = { 0.9673, -0.2538 }, size = { 0.891, 0.8 }, name = { "NAGD", -8.02, 20, 4.72, 1.235 }, apron = { 1.2741, 4.36, 12.7, 51.28, -0.0199 }, keep = { { -19.8693, 19.8693, 2.11, 8.06 } }, goes = {  }, lamps = { { 0, 12.2, 6.6 } } },
	mahabandula = { "AYA Maha Bandula Road", kind = "A", at = { 33818.2, 30.7, 45126 }, out = { 0.0294, -0.9996 }, size = { 1.05, 1 }, name = { "NAYA", 1.58, 13.7, 5.7, 1.3 }, keep = { { -16.8, 16.8, 2.9, 7 } }, goes = {  }, lamps = { { -11.13, 10.6, 8.2 } } },
	merchant = { "KBZ Merchant Road", kind = "S", at = { 37013.9, 39.9, 46045.7 }, out = { 0.0427, -0.9991 }, size = { 1, 1 }, name = { "NKBZ", 0, 2.2, 0.5, 1.35 }, keep = {  }, goes = {  }, lamps = {  } },
	university = { "KBZ University Avenue", kind = "B", at = { 30644.8, 67.8, 28202.9 }, out = { 0.356, 0.9345 }, size = { 0.964, 1 }, name = { "NKBZ", 0, 16, 5.55, 2 }, keep = { { -21.7864, 21.7864, 3.35, 9.1 }, { -20.6, 9.8, 2.18, 18.58 } }, goes = { { 30643, 72.52, 28213.6, 15.4 } }, lamps = { { 12.8212, 11.4, 10.5 } } },
	sule = { "United Amara Sule Pagoda Road", kind = "S", at = { 36114.4, 42.9, 43981.2 }, out = { -0.9995, -0.0317 }, size = { 1, 1 }, name = { "NUAB", 0, 2.2, 0.5, 1.35 }, keep = {  }, goes = {  }, lamps = {  } },
	agdtower = { "AGD Bank Tower", kind = "D", at = { 35896.2, 30.2, 45487.6 }, out = { 0.9998, 0.0208 }, size = { 0.959, 1 }, name = { "NAGD", -8.63, 20, 5.9, 1.329 }, keep = { { -21.3857, 21.3857, 2.65, 10 } }, goes = {  }, lamps = { { 0, 12.2, 7 } } },
}
local ORDER = { "parami", "hledan", "kabaraye_n", "insein", "bogyoke_e", "kabaraye_s", "pyay_n", "pyay_s", "bahosi", "myaynigone", "mahabandula", "merchant", "university", "sule", "agdtower" }
local function frame(s) return CFrame.fromMatrix(V(unpack(s.at)), V(s.out[2], 0, -s.out[1]), Vector3.yAxis) end
local function names(key)
	if not key then return ORDER end
	assert(ST[key], NAME .. ": no spot with this name: " .. tostring(key))
	return { key }
end
local function home() return workspace.Yangon1to1.Landmarks end
local function store(key)
	local s = SS:FindFirstChild(NAME .. "Old") or Instance.new("Folder")
	s.Name, s.Parent = NAME .. "Old", SS
	local f = s:FindFirstChild(key) or Instance.new("Folder")
	f.Name, f.Parent = key, s
	return f
end
local function tagOf(key) return NAME .. "_" .. key end
local function list(key) -- filler blocks by name and loose pieces inside the front; never roads, landmarks or our own
	local s, map, out, seen, text = ST[key], workspace.Yangon1to1, {}, {}, {}
	local fr, off = frame(s), { map:FindFirstChild("Roads"), map:FindFirstChild("Landmarks") }
	local function free(p)
		if seen[p] or not p:IsDescendantOf(map) or p:GetAttribute("RoadBox") ~= nil then return false end
		for _, k in off do if p:IsDescendantOf(k) then return false end end
		return true
	end
	for _, g in s.goes do
		local hit = false
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(g[1], g[2], g[3]), V(4, 4, 4)) do
			if free(p) and (p.Position - V(g[1], g[2], g[3])).Magnitude < 2.5 and math.abs(p.Size.Y - g[4]) < 3 then
				seen[p], hit = true, true
				table.insert(out, p)
			end
		end
		table.insert(text, ("block at %.0f, %.0f %s"):format(g[1], g[3], hit and "found" or "NOT FOUND, look at the spot"))
	end
	for _, k in s.keep do
		for _, p in workspace:GetPartBoundsInBox(fr * CFrame.new((k[1] + k[2]) / 2, 9, (k[3] + k[4]) / 2), V(k[2] - k[1], 26, k[4] - k[3])) do
			local q = fr:PointToObjectSpace(p.Position)
			if free(p) and q.X > k[1] and q.X < k[2] and q.Z > k[3] and q.Z < k[4] and math.max(p.Size.X, p.Size.Z) < 24 then
				seen[p] = true
				table.insert(out, p)
				table.insert(text, ("loose %s %.0f, %.0f"):format(p.Name, p.Position.X, p.Position.Z))
			end
		end
	end
	return out, #text > 0 and table.concat(text, "; ") or "nothing in the way"
end
function M.look(key) -- reads only
	local o = {}
	for _, k in names(key) do
		local out, text = list(k)
		table.insert(o, ("%s (%s): %d parts would go. %s"):format(k, ST[k][1], #out, text))
	end
	return table.concat(o, "\n")
end
-- the names glow in their own colour, not white
local TINT = { NAYA = C(255, 70, 90), NKBZ = C(255, 140, 80), NCB = C(80, 150, 255), NAGD = C(90, 150, 255), NUAB = C(70, 255, 190) }
local function dress(src, k, cf, scale, m, pic)
	local e, d = MESH[k], src[k]:Clone()
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.DoubleSided = k, true, false, false, false, false
	d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
	d.Size, d.CFrame = V(unpack(e[2])) * scale, cf * CFrame.new(V(unpack(e[1])) * scale)
	d.Color, d.CastShadow, d.TextureID = C(255, 255, 255), not e.lit, e.lit and "" or "rbxassetid://" .. pic.det
	d.Material = e.lit and Enum.Material.SmoothPlastic or Enum.Material.Fabric -- (Fabric is matte)
	if e.lit then
		local s = Instance.new("SurfaceAppearance")
		s.ColorMap, s.EmissiveMaskContent, s.EmissiveStrength = "rbxassetid://" .. pic.lit, Content.fromUri("rbxassetid://" .. pic.lit_e), 0
		if TINT[k] then s.EmissiveTint = TINT[k] end
		s.Parent = d
		d:SetAttribute("Glow", 1.5)
		CS:AddTag(d, "FacadeNight")
	end
	d.Parent = m
end
local function part(name, cf, size, m, seen)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency, p.CanCollide, p.CanQuery = name, true, false, false, 1, seen, seen
	p.Size, p.CFrame = size, cf
	p.Parent = m
	return p
end
local function one(key, src, pic)
	local s = ST[key]
	local fr, w, sd = frame(s), s.size[1], s.size[2]
	local out, text = list(key)
	for _, p in out do
		local h = Instance.new("ObjectValue")
		h.Name, h.Value, h.Parent = "Home33", p.Parent, p
		p.Parent = store(key)
	end
	local KO = game:GetService("ReplicatedStorage"):FindFirstChild("YgnKit")
	KO = KO and KO:FindFirstChild("KeepOut")
	for _, k in KO and s.keep or {} do
		local p = part(NAME .. "_" .. key, fr * CFrame.new((k[1] + k[2]) / 2, 10, (k[3] + k[4]) / 2), V(k[2] - k[1], 60, k[4] - k[3]), KO, false)
		CS:AddTag(p, tagOf(key))
	end
	local m = Instance.new("Model")
	m.Name = NAME .. "_" .. key
	local function piece(kind, cf, sx, sz)
		for _, l in { "D", "L" } do if MESH[kind .. l] then dress(src, kind .. l, cf, V(sx, 1, sz), m, pic) end end
		for _, b in BOX[kind] do
			part("Wall_" .. kind, cf * CFrame.new((b[1] + b[2]) / 2 * sx, (b[3] + b[4]) / 2, (b[5] + b[6]) / 2 * sz), V((b[2] - b[1]) * sx, b[4] - b[3], (b[6] - b[5]) * sz), m, true)
		end
	end
	piece(s.kind, fr, w, sd)
	if s.room then piece("M", fr * CFrame.new(s.room[1], 0, s.room[2]), 1, 1) end
	if s.apron then -- a strip of concrete from the front to the pavement, 0.06 under the pavement's top
		local q = s.apron
		local x = fr:VectorToWorldSpace(V(1, q[5], 0)).Unit
		local at = fr * CFrame.new(0, 0, q[2])
		piece("P", CFrame.fromMatrix(V(at.Position.X, q[4], at.Position.Z), x, fr:VectorToWorldSpace(V(-q[5], 1, 0)).Unit), q[1], (q[3] - q[2]) / 6)
	end
	if s.name then dress(src, s.name[1], fr * CFrame.new(s.name[2], s.name[3], s.name[4]), V(s.name[5], s.name[5], 1), m, pic) end
	for _, l in s.lamps do -- small lamps: night only, off when far away, no shadows
		local q = Instance.new("PointLight")
		q.Range, q.Brightness, q.Color, q.Shadows = 24, 0.9, C(255, 238, 214), false
		CS:AddTag(q, "DayOff")
		CS:AddTag(q, "LODLight")
		q.Parent = part("NightLamp", fr * CFrame.new(l[1], l[2], l[3]), V(1, 0.4, 1), m, false)
	end
	CS:AddTag(m, tagOf(key))
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = home()
	return ("%s: stands, %d old pieces put away. %s"):format(key, #out, text)
end
function M.go(id, pic, key)
	assert(id and pic and pic.det and pic.lit and pic.lit_e, NAME .. ": go(model id, { det = , lit = , lit_e = }, name)")
	local a, src, o = IS:LoadAsset(id), {}, {}
	for _, d in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^BANK33_(%u+)")
		if k and MESH[k] then src[k] = d end
	end
	for k in MESH do assert(src[k], NAME .. ": mesh missing in the model: " .. k) end -- (nothing changed yet)
	for _, k in names(key) do
		M.undo(k)
		table.insert(o, one(k, src, pic))
	end
	a:Destroy()
	return table.concat(o, "\n")
end
function M.undo(key)
	local n = 0
	for _, k in names(key) do
		for _, p in CS:GetTagged(tagOf(k)) do p:Destroy() end
		local all = SS:FindFirstChild(NAME .. "Old")
		local f = all and all:FindFirstChild(k)
		if f then
			for _, d in f:GetChildren() do
				local h = d:FindFirstChild("Home33")
				if h then
					d.Parent = h.Value
					h:Destroy()
					n += 1
				end
			end
			f:Destroy()
		end
		if all and #all:GetChildren() == 0 then all:Destroy() end
	end
	return NAME .. ": " .. n .. " old pieces back"
end
function M.check(key)
	local o = {}
	for _, k in names(key) do
		local s = ST[k]
		local fr, cur, t, blank, n = frame(s), home():FindFirstChild(NAME .. "_" .. k), {}, 0, 0
		if cur then
			for _, d in cur:GetChildren() do
				if d:IsA("MeshPart") then
					n += 1
					if d.TextureID == "" and not d:FindFirstChildWhichIsA("SurfaceAppearance") then blank += 1 end
				end
			end
		end
		table.insert(t, cur and ("stands, %d meshes, %d without a picture"):format(n, blank) or "not in the map")
		local rp = RaycastParams.new()
		rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, cur and { cur } or {}
		for _, a in { -10, 0, 10 } do -- the ground one step before the front: more than 1.2 off means a gap or a buried step
			local h = workspace:Raycast((fr * CFrame.new(a * s.size[1], 6, 12)).Position, V(0, -24, 0), rp)
			local y = h and h.Position.Y - s.at[2]
			if s.kind ~= "S" and (not y or math.abs(y) > 1.2) then table.insert(t, ("LOOK: ground at a %d is %s"):format(a, y and ("%+.1f (%s)"):format(y, h.Instance.Name) or "not there")) end
		end
		table.insert(o, k .. ": " .. table.concat(t, "; "))
	end
	return table.concat(o, "\n")
end
function M.done(key) -- only after the owner's yes: the old pieces go for good
	local all = SS:FindFirstChild(NAME .. "Old")
	for _, k in names(key) do
		local f = all and all:FindFirstChild(k)
		if f then f:Destroy() end
	end
	if all and #all:GetChildren() == 0 then all:Destroy() end
	return NAME .. ": old pieces deleted"
end
return M
