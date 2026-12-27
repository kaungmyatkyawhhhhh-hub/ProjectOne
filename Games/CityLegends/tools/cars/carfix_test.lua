local function make(class, name, parent, props) local o = Instance.new(class) o.Name = name for k, v in pairs(props or {}) do o[k] = v end o.Parent = parent return o end
-- carfix_test.lua: run by carfix_test.py, after the stand-ins of tools/moves/test_moves.lua (vectors, frames, instances)
local D = dofile(DIR .. "/data.lua")
function I:GetAttributes() return table.clone(self.at) end
table.move = table.move
string.split = function(s, by) local o = {} for w in (s .. by):gmatch("(.-)%" .. by) do o[#o + 1] = w end return o end

------------------------------------------------ JSON
local function encode(v)
	if type(v) == "table" then
		local o = {}
		if #v > 0 then for _, x in ipairs(v) do o[#o + 1] = encode(x) end return "[" .. table.concat(o, ",") .. "]" end
		for k, x in pairs(v) do o[#o + 1] = string.format("%q", k) .. ":" .. encode(x) end
		return "{" .. table.concat(o, ",") .. "}"
	elseif type(v) == "string" then return '"' .. v:gsub('[\\"]', "\\%0") .. '"'
	elseif type(v) == "number" then return string.format("%.17g", v) end
	return tostring(v)
end
local function decode(s)
	local at = 1
	local function skip() at = s:find("[^%s]", at) end
	local value
	local function text()
		local o = {}
		at = at + 1
		while true do
			local c = s:sub(at, at)
			if c == '"' then at = at + 1 return table.concat(o) end
			if c == "\\" then at = at + 1 c = s:sub(at, at) if c == "u" then c = utf8.char(tonumber(s:sub(at + 1, at + 4), 16)) at = at + 4 elseif c == "n" then c = "\n" end end
			o[#o + 1] = c
			at = at + 1
		end
	end
	function value()
		skip()
		local c = s:sub(at, at)
		if c == '"' then return text() end
		if c == "{" or c == "[" then
			local o, stop = {}, c == "{" and "}" or "]"
			at = at + 1 skip()
			while s:sub(at, at) ~= stop do
				if c == "{" then local k = value() skip() at = at + 1 o[k] = value() else o[#o + 1] = value() end
				skip()
				if s:sub(at, at) == "," then at = at + 1 skip() end
			end
			at = at + 1
			return o
		end
		local w = s:match("^[%w%.%+%-]+", at)
		at = at + #w
		if w == "true" then return true elseif w == "false" then return false elseif w == "null" then return nil end
		return tonumber(w)
	end
	return value()
end

------------------------------------------------ meshes
local EM = {}
EM.__index = EM
local function newMesh() return setmetatable({ v = {}, f = {}, n = 0, faces = 0 }, EM) end
function EM:id() self.n = self.n + 1 return self.n end
function EM:AddVertex(p) assert(p.X == p.X, "nan") local i = self:id() self.v[i] = p return i end
function EM:AddTriangle(a, b, c) assert(self.v[a] and self.v[b] and self.v[c], "no such vertex") local i = self:id() self.f[i] = { a, b, c } self.faces = self.faces + 1 return i end
local function keys(t) local o = {} for i in pairs(t) do o[#o + 1] = i end table.sort(o) return o end
function EM:GetVertices() return keys(self.v) end
function EM:GetFaces() return keys(self.f) end
function EM:GetPosition(i) return assert(self.v[i]) end
function EM:SetPosition(i, p) self.v[i] = p end
function EM:GetFaceVertices(i) local t = assert(self.f[i], "no such face") return { t[1], t[2], t[3] } end
function EM:GetFaceNormals() return { 1, 1, 1 } end
function EM:GetFaceUVs() return { 2, 2, 2 } end
function EM:GetFaceColors() return {} end
function EM:GetNormal() return V(0, 1, 0) end
function EM:GetUV() return { X = 0, Y = 0 } end
function EM:AddNormal(n) assert(n.X == n.X, "nan") local i = self:id() self.nn = self.nn or {} self.nn[i] = n return i end
function EM:AddUV() return self:id() end
function EM:SetFaceNormals(i, t) assert(self.f[i]) self.fn = self.fn or {} self.fn[i] = t end
function EM:SetFaceUVs(i) assert(self.f[i]) end
function EM:RemoveFace(i) assert(self.f[i], "removed twice") self.f[i] = nil self.faces = self.faces - 1 end
function EM:RemoveUnused() local used = {} for _, t in pairs(self.f) do used[t[1]], used[t[2]], used[t[3]] = 1, 1, 1 end for i in pairs(self.v) do if not used[i] then self.v[i] = nil end end end
function EM:Destroy() end
local store, source, uploads, broken, during, waits = {}, {}, 0, nil, nil, 0 -- broken: uploads with this in their name fail; during: called at every upload; waits: every call that waits
local function copy(m) local o = newMesh() o.n, o.faces = m.n, m.faces for i, p in pairs(m.v) do o.v[i] = p end for i, t in pairs(m.f) do o.f[i] = { t[1], t[2], t[3] } end o.nn, o.fn = m.nn, m.fn return o end
local function meshOf(id)
	if not store[id] then
		local s = assert(source[id], "no mesh " .. tostring(id))
		local f = assert(io.open(DIR .. "/" .. s.car .. ".bin", "rb"))
		f:seek("set", s.first * 36)
		local d, em = f:read(s.n * 36), newMesh()
		f:close()
		local at = 1
		for _ = 1, s.n do
			local t = {}
			for k = 1, 3 do local x, y, z x, y, z, at = string.unpack("<fff", d, at) t[k] = em:AddVertex(V((x - s.at[1]) * 2 + 9, (y - s.at[2]) * 2 + 9, (z - s.at[3]) * 2 + 9)) end -- (its own scale and start)
			em:AddTriangle(t[1], t[2], t[3])
		end
		store[id] = em
	end
	return store[id]
end
local AS = {
	CreateEditableMeshAsync = function(_, c) waits = waits + 1 return copy(meshOf(c)) end,
	CreateEditableMesh = function() return newMesh() end,
	CreateAssetAsync = function(_, em, _, info)
		waits = waits + 1
		if during then during() end
		if broken and info.Name:find(broken, 1, true) then return "Failed" end
		assert(not info.Name:lower():find("bugatti"), "a maker's name goes to Roblox")
		uploads = uploads + 1
		store["m" .. uploads] = copy(em)
		return Enum.CreateAssetResult.Success, "m" .. uploads
	end,
	CreateMeshPartAsync = function(_, c, o) waits = waits + 1 assert(not (broken == "load"), "load failed") assert(store[c] or source[c], "no mesh " .. tostring(c)) return { mesh = c, o = o } end,
}
Content = { fromAssetId = function(i) return i end, fromUri = function(i) return i end }
task = { wait = function() end, spawn = function(f, ...) f(...) end }
services = { AssetService = AS, HttpService = { JSONEncode = function(_, v) return encode(v) end, JSONDecode = function(_, s) return decode(s) end } }
game = { GetService = function(_, n) return assert(services[n], n) end }
local models = make("Folder", "CarModels")
game.ReplicatedStorage = { FindFirstChild = function(_, n) return n == "CarModels" and models or nil end }
game.ServerStorage = { FindFirstChild = function() end }
local CF = assert(loadfile(DIR .. "/CarFix.lua"))()

------------------------------------------------ the cars, a third of the size, turned, somewhere
local K, YAW = 1 / 3, CFrame.Angles(0, math.pi / 2, 0)
local function build(id, name, list, at)
	local m = make("Model", name, models)
	local folders = {}
	local dr = make("Folder", "Doors", m)
	for i, p in ipairs(list) do
		local parent = m
		if p.folder:sub(1, 5) == "Door_" and name:find("@doors") then folders[p.folder] = folders[p.folder] or make("Model", p.folder, dr) parent = folders[p.folder] end
		local id2 = id .. "/" .. i
		source[id2] = { car = id, first = p.first, n = p.n, at = p.at }
		local o = make("MeshPart", p.name, parent, { Size = V(p.size[1], p.size[2], p.size[3]) * K, CFrame = CFrame.new(at) * YAW * CFrame.new(V(p.at[1], p.at[2], p.at[3]) * K), MeshId = id2, MeshContent = id2, TextureID = p.texture,
			Color = Color3.fromRGB(p.colour[1], p.colour[2], p.colour[3]), Transparency = p.transparency, Reflectance = 0.1, Material = Enum.Material.Plastic, MaterialVariant = p.variant, CollisionFidelity = Enum.CollisionFidelity.Hull, RenderFidelity = Enum.RenderFidelity.Automatic })
		rawset(o, "ApplyMesh", function(self, q) self.MeshId, self.MeshContent, self.CollisionFidelity, self.RenderFidelity, self.TextureID = q.mesh, q.mesh, q.o.CollisionFidelity, q.o.RenderFidelity, "" end)
		if p.pictures.c then
			local s = make("SurfaceAppearance", "SA", o, { Color = Color3.new(1, 0.9, 0.8), AlphaMode = Enum.AlphaMode.Overlay, ColorMap = p.pictures.c or "", NormalMap = p.pictures.n or "", RoughnessMap = p.pictures.r or "", MetalnessMap = p.pictures.m or "" })
			s:SetAttribute("Rough27", "mid")
		end
	end
	return m, CFrame.new(at) * YAW
end
local rawNew = Instance.new
Instance.new = function(c) local o = rawNew(c) if c == "SurfaceAppearance" then for _, k in ipairs({ "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" }) do o[k] = "" end o.Color, o.AlphaMode = Color3.new(1, 1, 1), Enum.AlphaMode.Overlay end return o end
local function show(v)
	local t = type(v) == "table" and (v.R and { v.R, v.G, v.B } or v.XVector and { v.X, v.Y, v.Z, v.XVector.X, v.XVector.Y, v.XVector.Z, v.YVector.X, v.YVector.Y, v.YVector.Z } or v.X and { v.X, v.Y, v.Z } or v.Name and { v.Name })
	if type(v) == "number" then return string.format("%.10g", v) end
	for i, x in ipairs(t or {}) do if type(x) == "number" then t[i] = string.format("%.10g", x) end end
	return t and table.concat(t, " ") or type(v) == "function" and "" or tostring(v)
end
-- everything a model is, as text
local function shape(m)
	local out = {}
	local function go(o, path)
		local l = {}
		for k, v in pairs(o) do if k ~= "kids" and k ~= "at" and k ~= "P" and k ~= "tags" then l[#l + 1] = k .. "=" .. show(v) end end
		for k, v in pairs(o.at) do l[#l + 1] = "@" .. k .. "=" .. show(v) end
		table.sort(l)
		out[#out + 1] = path .. ": " .. table.concat(l, "; ")
		for _, c in ipairs(o.kids) do go(c, path .. "/" .. o.Name) end
	end
	go(m, "")
	table.sort(out)
	return table.concat(out, "\n")
end
local function same(a, b, what)
	if check(a == b, what) then return end
	local x, y, n = {}, {}, 0
	for l in a:gmatch("[^\n]+") do x[#x + 1] = l end
	for l in b:gmatch("[^\n]+") do y[#y + 1] = l end
	print("   lines " .. #x .. " / " .. #y)
	local by = {}
	for _, l in ipairs(x) do by[l] = (by[l] or 0) + 1 end
	for _, l in ipairs(y) do by[l] = (by[l] or 0) - 1 end
	for l, k in pairs(by) do if k ~= 0 and n < 6 then n = n + 1 print((k > 0 and "   was  " or "   is   ") .. l:gsub("ApplyMesh=; ", ""):gsub("CFrame=[^;]*; ", "")) end end
end
local function faces(m) local n = 0 for _, p in ipairs(m:GetDescendants()) do if p.ClassName == "MeshPart" then n = n + (store[p.MeshId] and store[p.MeshId].faces or source[p.MeshId].n) - (p:GetAttribute("MeshFix27") and 2 or 0) end end return n end
local function count(m, f) local n = 0 for _, p in ipairs(m:GetDescendants()) do if p.ClassName == "MeshPart" and f(p) then n = n + 1 end end return n end
local piece = function(p) return p:GetAttribute("PieceFix27") end
local function said(w) for _, t in ipairs({ CF.failed, CF.log }) do for _, l in ipairs(t) do if l:find(w, 1, true) then return l end end end end
local function read(n) local f = assert(io.open(DIR .. "/" .. n, "rb")) local t = f:read("a") f:close() return t end

------------------------------------------------ 1. the real rows of bentz_gls
local g, home = build("bentz_gls", "bentz_gls", D.gls, V(40, 3, -7))
check(CF.load(read("gls.json")) == "1 cars", "load")
local first, all = shape(g), faces(g)
CF.check()
check(#CF.failed == 0 and uploads == 0, "check: nothing failed, nothing uploaded: " .. table.concat(CF.failed, "; "))
same(first, shape(g), "check changes nothing")
CF.run({ "bentz_gls" })
check(#CF.failed == 0 and CF.left == 0 and _G.CarFixBusy == nil, "run: " .. table.concat(CF.failed, "; "))
print(CF.log[1])
local splits, got = 0, {}
for _ in pairs(D.want) do splits = splits + 1 end
for _, p in ipairs(g:GetDescendants()) do
	if p.ClassName == "MeshPart" then
		local low = p.Name:lower()
		check(not (low:find("badge") or low:find("logo") or low:find("emblem") or low:find("lettering")), "a name the game removes: " .. p.Name)
		if piece(p) then
			got[p.Name:match("_Fix(%d+)$")] = store[p.MeshId].faces
			check(p.RenderFidelity == Enum.RenderFidelity.Precise and p.CollisionFidelity == Enum.CollisionFidelity.Box, "a new part is Precise and Box")
			local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
			for _, q in pairs(store[p.MeshId].v) do lo, hi = lo:Min(q), hi:Max(q) end
			check((hi - lo - p.Size).Magnitude < 1e-3 and (lo + hi).Magnitude < 1e-3, "a piece is as big as its mesh")
		end
	end
end
for k, n in pairs(D.want) do -- (single faces on the edge of a box may differ: the list has sizes with 2 decimals)
	check(got[k] and math.abs(got[k] - n) <= (D.single[k] and math.max(2, 0.05 * n) or 0), "cut " .. k .. ": " .. tostring(got[k]) .. " faces, carfix.py says " .. n)
end
local keep = all - D.dropped
check(faces(g) == keep and count(g, piece) == splits, "no face is lost or there twice: " .. faces(g) .. " of " .. keep)
do -- where the pieces are: every point of a big one on a point of the old mesh
	local old, bad_ = {}, 0
	local function key(p) return string.format("%.0f %.0f %.0f", p.X * 200, p.Y * 200, p.Z * 200) end
	for i, p in ipairs(D.gls) do if p.name == D.probe[1] then for _, q in pairs(meshOf("bentz_gls/" .. i).v) do local c = (q - V(9, 9, 9)) * 0.5 + V(p.at[1], p.at[2], p.at[3]) for x = -1, 1 do for y = -1, 1 do for z = -1, 1 do old[key(c + V(x, y, z) * 0.005)] = 1 end end end end end end
	local n = 0
	for _, p in ipairs(g:GetDescendants()) do if p.Name == D.probe[1] .. "_Fix" .. D.probe[2] then for _, q in pairs(store[p.MeshId].v) do n = n + 1 if not old[key(home:PointToObjectSpace(p.CFrame * q) * 3)] then bad_ = bad_ + 1 end end end end
	check(n > 100 and bad_ == 0, "the biggest piece stands where it was: " .. bad_ .. " of " .. n .. " points off")
end
check(g:FindFirstChild("Body_Leather2").MaterialVariant == "CL_CabinLeather" and g:FindFirstChild("Body_Leather2").TextureID == "" and not g:FindFirstChild("Body_Leather2"):FindFirstChildOfClass("SurfaceAppearance"), "a cabin material shows: no picture left")
check(g:FindFirstChild("SteeringWheel_t24_Fix4") ~= nil and g:FindFirstChild("Body_Trim_Fix109") ~= nil and not g:FindFirstChild("Body_LampGlow2"), "the wheel's pieces turn with it, the light strips are no lamps any more")
local after, up = shape(g), uploads
CF.run()
same(after, shape(g), "a second run changes nothing")
check(uploads == up and #CF.failed == 0, "a second run uploads nothing: " .. table.concat(CF.failed, "; "))
CF.undo()
same(first, (shape(g):gsub("CollisionFidelity=Box", "CollisionFidelity=Hull")), "undo: every value as it was")
check(#CF.failed == 0 and not shape(g):find("Fix27"), "undo leaves no note")

-- uploads that fail: that row's faces stay, the others go in; the next run adds what is missing
for _, what in ipairs({ "CarFix_bentz_gls_" .. D.probe[2], "CarFix_bentz_gls_rest" }) do
	broken = what
	CF.run()
	broken = nil
	check(#CF.failed > 0 and faces(g) == (what:find("rest") and all or keep), what .. " fails: no face lost: " .. faces(g))
	check(what:find("rest") and count(g, piece) == 0 or count(g, piece) == splits - 1, what .. " fails: the others are in: " .. count(g, piece))
	CF.run()
	-- (a part cut twice keeps the two invisible corner faces of its first rest)
	check(#CF.failed == 0 and count(g, piece) == splits and (faces(g) == keep or faces(g) == keep + 2), what .. ": the next run adds the rest: " .. table.concat(CF.failed, "; ") .. " " .. count(g, piece) .. " of " .. splits .. " pieces, " .. faces(g) .. " of " .. keep .. " faces")
	CF.undo()
	same(first, shape(g), what .. ": undo")
end
broken = "load"
CF.run()
broken = nil
check(count(g, piece) == 0 and faces(g) == all, "a mesh that can't be loaded: nothing is cut")
CF.undo()
same(first, shape(g), "undo after that")
-- undo while Roblox is away: nothing changes, later it works
CF.run()
after = shape(g)
broken = "load"
CF.undo()
broken = nil
same(after, shape(g), "undo without the old mesh changes nothing")
check(said("nothing changed"), "and says so")
CF.undo()
same(first, shape(g), "undo later")
-- one job at a time
local warned, w = nil, warn
warn = function(t) warned = t end
during = function() during = nil warned = CF.undo() == false and CF.run() == false and warned end
CF.run()
warn = w
check(type(warned) == "string" and warned:find("still busy", 1, true) and CF.what == "run" and CF.say() == true, "a second job while one runs is refused")
-- CutMoves on top of ours: refused; its cut undone first: undo works
local src = g:FindFirstChild("Body_Leather4")
local mine = src.MeshId
src:SetAttribute("MeshBeforeMove", mine)
source.moved = source["bentz_gls/1"]
src.MeshId, src.MeshContent = "moved", "moved"
after = shape(g)
CF.undo()
same(after, shape(g), "CutMoves cut after this: undo touches nothing")
check(said("undo CutMoves first"), "and says why")
src:SetAttribute("MeshBeforeMove", nil)
src.MeshId, src.MeshContent = mine, mine
CF.undo()
same(first, shape(g), "undo after CutMoves is undone")
-- a car that isn't where the list says
local refs = CF.DATA.bentz_gls.refs
CF.DATA.bentz_gls.refs = { { "Body_Paint_p1", { 0, 0, 0 }, { 1, 1, 1 } }, { "Body_Paint_p2", { 0, 9, 0 }, { 1, 1, 1 } }, { "Body_Base", { 0, 0, 5 }, { 1, 1, 1 } } }
CF.run()
same(first, shape(g), "a car that doesn't fit stays as it is")
check(said("not where the list has them"), "and is said")
CF.DATA.bentz_gls.refs = refs

------------------------------------------------ 2. a car with doors, its model without doors beside it
local id = D.doors
local m, plain = build(id, id .. "@doors", D.two, V(0, 5, 0)), nil
plain = build(id, id, D.two, V(90, 5, 20))
CF.load(read("two.json"))
-- a piece CutMoves had cut out of the door part before
local function doorPart(q) for _, p in ipairs(q:GetDescendants()) do if p.Name == D.door[1] and p.ClassName == "MeshPart" and p.MeshId == p.MeshContent then local c = (q == m and CFrame.new(V(0, 5, 0)) or CFrame.new(V(90, 5, 20))) * YAW local at = c:PointToObjectSpace(p.CFrame.Position) * 3 if (at - V(D.door[3][1], D.door[3][2], D.door[3][3])).Magnitude < 0.05 then return p end end end end
local dp = doorPart(m)
local wiper = dp:Clone()
wiper.Size, wiper.CFrame = V(0.01, 0.01, 0.01), dp.CFrame * CFrame.new(0, 0.1, 0)
wiper:SetAttribute("MovePiece", true)
wiper.Parent = m
local one, two = shape(m), shape(plain)
local n1, n2 = faces(m), faces(plain)
CF.run()
for _, l in ipairs(CF.log) do print(l) end
for _, l in ipairs(CF.failed) do print("  said: " .. l) end
check(#CF.failed == 4 and said("cut 1 (") and said("looks 3: " .. D.twins .. " parts " .. D.twin) and said("looks 4: no part Body_Nothing") and said("x.png has no id yet"), "a wrong count, twins without a place, a missing part and a picture without an id are said, nothing else")
check(faces(m) == n1 and faces(plain) == n2 and count(m, piece) == 1 and count(plain, piece) == 1, "both models: no face lost")
for _, q in ipairs({ m, plain }) do
	local p
	for _, o in ipairs(q:GetDescendants()) do if piece(o) then p = o end end
	check(p:GetAttribute("RoofSkin") == true, "a roof row's piece is the roof for the paint shop")
	check(p.Parent == doorPart(q).Parent and store[p.MeshId].faces == D.doorfaces, "the piece hangs on the same door")
	local s = p:FindFirstChildOfClass("SurfaceAppearance")
	check(s and s.ColorMap == "rbxassetid://80706608384906" and s.MetalnessMap ~= "", "chrome")
	check(count(q, function(o) return o.Name == D.twin and o.MaterialVariant == "" and math.abs(o.Color.R * 255 - 26) < 0.01 end) == D.twins, "all twins are satin black")
	check(count(q, function(o) return o.Name:sub(1, 10) == "Body_Paint" and math.abs(o.Color.R * 255 - 10) < 0.01 and math.abs(o.Color.B * 255 - 30) < 0.01 end) >= 1, "the paint is new")
	s = doorPart(q):FindFirstChildOfClass("SurfaceAppearance")
	check(s and s.RoughnessMap == "rbxassetid://77" and s.NormalMap == "rbxassetid://4242" and s.Color.R < 0.6, "tint, roughness and a new picture")
end
check(wiper:FindFirstChildOfClass("SurfaceAppearance").RoughnessMap == "rbxassetid://77", "a piece CutMoves cut out of the part gets the same look")
CF.undo()
same(one, (shape(m):gsub("CollisionFidelity=Box", "CollisionFidelity=Hull")), "undo with doors")
same(two, (shape(plain):gsub("CollisionFidelity=Box", "CollisionFidelity=Hull")), "undo without doors")

------------------------------------------------ 3. new shading (mode smooth): the same directions as carfix.py, no face lost, undo
local r = build("nisun_r34", "nisun_r34", D.r34, V(-60, 2, 11))
CF.load(read("r34.json"))
first = shape(r)
local n3 = faces(r)
CF.run({ "nisun_r34" })
check(#CF.failed == 0, "smooth: " .. table.concat(CF.failed, "; "))
local lit
for _, p in ipairs(r:GetDescendants()) do if p.Name == D.lit.part and store[p.MeshId] and store[p.MeshId].fn then lit = store[p.MeshId] end end
local got_, off = 0, 0
for i, t in pairs(lit and lit.fn or {}) do
	got_ = got_ + 1
	local w = D.lit.want[tostring(math.floor(i / 4))] -- (three points and the face: number 4, 8, 12 ...)
	if w then for j = 1, 3 do if (lit.nn[t[j]] - V(w[j * 3 - 2], w[j * 3 - 1], w[j * 3])).Magnitude > 0.02 then off = off + 1 end end end
end
check(math.abs(got_ - D.lit.n) <= math.max(2, 0.05 * D.lit.n) and off <= D.lit.n * 3 * 0.005, "smooth: " .. got_ .. " faces of " .. D.lit.n .. ", " .. off .. " corners other than carfix.py")
check(faces(r) == n3, "smooth: no face is lost")
CF.undo()
same(first, (shape(r):gsub("CollisionFidelity=Box", "CollisionFidelity=Hull")), "smooth: undo")

print(bad == 0 and "ALL PASS (" .. checks .. " checks)" or "FAILED: " .. bad .. " of " .. checks)
os.exit(bad == 0 and 0 or 1)
