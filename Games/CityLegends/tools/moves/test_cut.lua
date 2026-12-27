-- test_cut.lua: tools/cars/CutMoves.luau on a made-up car with made-up editable meshes (loaded by test_moves.lua, whose stand-ins it uses)
return function(DIR, check, make, V)
	local EM = {}
	EM.__index = EM
	local function newMesh() return setmetatable({ v = {}, f = {}, n = 0 }, EM) end
	function EM:id() self.n = self.n + 1 return self.n end
	function EM:AddVertex(p) assert(p.X == p.X, "nan") local i = self:id() self.v[i] = p return i end
	function EM:AddTriangle(a, b, c) assert(self.v[a] and self.v[b] and self.v[c], "no such vertex") local i = self:id() self.f[i] = { a, b, c, N = {}, U = {}, C = {} } return i end
	function EM:GetVertices() local o = {} for i in pairs(self.v) do o[#o + 1] = i end table.sort(o) return o end
	function EM:GetFaces() local o = {} for i in pairs(self.f) do o[#o + 1] = i end table.sort(o) return o end
	function EM:GetPosition(i) return assert(self.v[i]) end
	function EM:SetPosition(i, p) self.v[i] = p end
	function EM:GetFaceVertices(i) local t = assert(self.f[i], "no such face") return { t[1], t[2], t[3] } end
	function EM:GetFaceNormals() return { 1, 1, 1 } end
	function EM:GetFaceUVs() return { 2, 2, 2 } end
	function EM:GetFaceColors() return { 3, 3, 3 } end
	function EM:GetNormal() return V(0, 1, 0) end
	function EM:GetUV() return { X = 0, Y = 0 } end
	function EM:GetColor() return Color3.new(1, 1, 1) end
	function EM:GetColorAlpha() return 1 end
	function EM:AddNormal() return self:id() end
	function EM:AddUV() return self:id() end
	function EM:AddColor() return self:id() end
	function EM:SetFaceNormals(i) assert(self.f[i]) end
	function EM:SetFaceUVs(i) assert(self.f[i]) end
	function EM:SetFaceColors(i) assert(self.f[i]) end
	function EM:RemoveFace(i) assert(self.f[i], "removed twice") self.f[i] = nil end
	function EM:RemoveUnused() local used = {} for _, t in pairs(self.f) do used[t[1]], used[t[2]], used[t[3]] = 1, 1, 1 end for i in pairs(self.v) do if not used[i] then self.v[i] = nil end end end
	function EM:Destroy() end
	local store, uploads, broken, during = {}, 0, nil, nil -- broken: uploads with this in their name fail; during: called with every upload
	local function copy(m) local o = newMesh() o.n = m.n for i, p in pairs(m.v) do o.v[i] = p end for i, t in pairs(m.f) do o.f[i] = { t[1], t[2], t[3] } end return o end
	local AS = {
		CreateEditableMeshAsync = function(_, c) return copy(assert(store[c], "no mesh " .. tostring(c))) end,
		CreateEditableMesh = function() return newMesh() end,
		CreateAssetAsync = function(_, em, _, info)
			if during then during() end
			if broken and info.Name:find(broken, 1, true) then return "Failed" end
			uploads = uploads + 1 store["m" .. uploads] = copy(em) return Enum.CreateAssetResult.Success, "m" .. uploads end,
		CreateMeshPartAsync = function(_, c) return { mesh = assert(store[c] and c) } end,
	}
	Content = { fromAssetId = function(i) return i end, fromUri = function(i) return i end }
	local old = game.GetService
	game.GetService = function(g, n) if n == "AssetService" then return AS end return old(g, n) end
	task = { wait = function() end, spawn = function(f, ...) f(...) end }
	local CM = assert(loadfile(DIR .. "/CutMoves.lua"))()

	-- a box as an island of its own: 12 faces
	local function box(em, lo, hi)
		local c = {}
		for i = 0, 7 do c[i] = em:AddVertex(V(i % 2 == 0 and lo.X or hi.X, i // 2 % 2 == 0 and lo.Y or hi.Y, i // 4 == 0 and lo.Z or hi.Z)) end
		for _, q in ipairs({ { 0, 1, 3, 2 }, { 4, 6, 7, 5 }, { 0, 4, 5, 1 }, { 2, 3, 7, 6 }, { 0, 2, 6, 4 }, { 1, 5, 7, 3 } }) do
			em:AddTriangle(c[q[1]], c[q[2]], c[q[3]]) em:AddTriangle(c[q[1]], c[q[3]], c[q[4]])
		end
	end
	local K, YAW, AT = 1 / 3, CFrame.Angles(0, math.pi / 2, 0), V(40, 3, -7) -- (the pack: a third of the size, turned, somewhere)
	local models = make("Folder", "CarModels")
	game.ReplicatedStorage = { FindFirstChild = function(_, n) return n == "CarModels" and models or nil end }
	game.ServerStorage = { FindFirstChild = function() end }
	local function part(parent, name, boxes, tilt)
		local em, lo, hi = newMesh(), V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
		for _, b in ipairs(boxes) do lo = V(math.min(lo.X, b[1]), math.min(lo.Y, b[2]), math.min(lo.Z, b[3])) hi = V(math.max(hi.X, b[4]), math.max(hi.Y, b[5]), math.max(hi.Z, b[6])) end
		local mid = (lo + hi) * 0.5
		-- (the mesh's own numbers are twice as big and start anywhere)
		for _, b in ipairs(boxes) do box(em, (V(b[1], b[2], b[3]) - mid) * 2 + V(9, 9, 9), (V(b[4], b[5], b[6]) - mid) * 2 + V(9, 9, 9)) end
		store[name] = store[name] or em
		local p = make("MeshPart", name, parent, { Size = (hi - lo) * K, CFrame = CFrame.new(AT) * YAW * CFrame.new(mid * K), MeshId = name, MeshContent = name, Transparency = 0, Color = Color3.new(), RenderFidelity = 1 })
		rawset(p, "ApplyMesh", function(self, m) self.MeshId, self.MeshContent = m.mesh, m.mesh end)
		return p, { name, mid.X, mid.Y, mid.Z, hi.X - lo.X, hi.Y - lo.Y, hi.Z - lo.Z }
	end
	local clone = getmetatable(models).__index(models, "Clone")
	local function car(name)
		local m = make("Model", name, models)
		local refs = {}
		local function add(...) local _, r = part(m, ...) refs[#refs + 1] = r end
		add("Body_Paint", { { -3, -1, -7, 3, 1, 6 }, { -2, 1.05, 5, 2, 1.2, 6.4 } })                                     -- body, wing
		add("Body_Trim_p2", { { -2, 0, -3, 2, 0.4, -2.5 }, { -1.5, 0.6, -2.4, 0.3, 0.7, -2.3 } })                       -- dash, wiper
		add("SeeThrough_Red", { { -0.5, 1.21, 6, 0.5, 1.3, 6.1 } })                                                    -- third brake lamp
		add("LampFx_TurnRL", { { -2.2, 0, 6, -1, 0.3, 6.3 } })
		add("LampFx_HeadCoreL", { { -2.2, 0, -7, -1, 0.3, -6.7 } })
		return m, refs
	end
	local main, refs = car("testcar@doors")
	car("testcar")
	CM.DATA = { testcar = { refs = refs, rows = {
		{ what = "Wing", kind = "copy", name = "LampFx_Stop", proud = 0.012, piv = { 0, 1.1, 5 }, rest = { -10, 0, 0 }, boxes = { { -0.51, 1.2, 5.99, 0.51, 1.31, 6.11, 12, "SeeThrough_Red" } } },
		{ what = "Wing", piv = { 0, 1.1, 5 }, rest = { -10, 0, 0 }, double = true, well = 0.06, boxes = { { -2.01, 1.04, 4.99, 2.01, 1.21, 6.41, 12, "Body_Paint" } } },
		{ what = "Wiper1", piv = { 0.3, 0.6, -2.3 }, boxes = { { -1.51, 0.59, -2.41, 0.31, 0.71, -2.29, 12, "Body_Trim" } } },
		{ what = "PopL", kind = "whole", piv = { 0, 0, -6.7 }, rest = { -50, 0, 0 }, parts = { "LampFx_HeadCoreL" } },
		{ what = "", kind = "slices", n = 6, name = "LampFx_SeqRL", piv = { 0, 0, 0 }, boxes = { { -2.3, -0.1, 5.9, -0.9, 0.4, 6.4, -1, "LampFx_TurnRL" } } },
		{ what = "Lever", piv = { 0, 0, 0 }, boxes = { { -0.1, -0.1, 0, 0.1, 0.1, 0.1, 50, "Body_Cabin" } } }, -- (not there: said and left alone)
	} } }
	local before = #main.kids
	CM.check()
	check(#CM.failed == 1 and CM.failed[1]:find("Lever", 1, true) and uploads == 0 and #main.kids == before, "check only counts: " .. table.concat(CM.failed, "; "))
	check(CM.log[1] and CM.log[1]:find("Wiper1 12/12", 1, true) ~= nil, "check says what it found: " .. tostring(CM.log[1]))
	CM.run({ "testcar" })
	check(#CM.failed == 1, "run: " .. table.concat(CM.failed, "; "))
	local seen, car_ = {}, CFrame.new(AT) * YAW
	for _, p in ipairs(main.kids) do seen[p.Name] = seen[p.Name] or {} table.insert(seen[p.Name], p) end
	check(seen.Body_Paint and #seen.Body_Paint == 2 and seen.LampFx_Stop and seen.Body_MoveWell and seen.LampFx_SeqRL6 and #seen.Body_Trim_p2 == 2, "the pieces are in the car")
	if seen.Body_Paint and #seen.Body_Paint == 2 then
		local rest, wing = seen.Body_Paint[1], seen.Body_Paint[2]
		local n = 0 for _ in pairs(store[rest.MeshId].f) do n = n + 1 end
		check(n == 12 + 2, "the body keeps its other faces: " .. n)
		local lo, hi = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
		for _, q in pairs(store[rest.MeshId].v) do lo = V(math.min(lo.X, q.X), math.min(lo.Y, q.Y), math.min(lo.Z, q.Z)) hi = V(math.max(hi.X, q.X), math.max(hi.Y, q.Y), math.max(hi.Z, q.Z)) end
		check(math.abs((hi - lo).Y * K / 2 - rest.Size.Y) < 1e-6, "the body keeps its box")
		check(wing:GetAttribute("Move") == "Wing" and math.abs(wing.Size.X - 4 * K) < 1e-3, "the wing is as wide as before")
		-- the pivot, back in the car: where the list has it
		local piv = car_:PointToObjectSpace(wing.CFrame * (wing:GetAttribute("MovePivot") * wing.Size)) * 3
		check((piv - V(0, 1.1, 5)).Magnitude < 1e-3, "hinge at " .. piv.X .. " " .. piv.Y .. " " .. piv.Z)
		local axes = car_:Inverse() * (wing.CFrame * wing:GetAttribute("MoveAxes"))
		check((axes.XVector - V(1, 0, 0)).Magnitude < 1e-3, "the car's axes")
		-- closed: turned 10 degrees back about the hinge
		local want = CFrame.new(0, 1.1, 5) * CFrame.Angles(math.rad(-10), 0, 0) * CFrame.new(0, -1.1, -5) * V(0, 1.125, 5.7)
		local at = car_:PointToObjectSpace(wing.CFrame.Position) * 3
		check((at - want).Magnitude < 1e-3, "the wing is saved closed")
	end
	if seen.LampFx_Stop then
		local s = seen.LampFx_Stop[1]
		check(s.Material == Enum.Material.Neon and s.Transparency == 0.9 and s:GetAttribute("Move") == "Wing", "the third brake lamp rides on the wing")
	end
	if seen.LampFx_SeqRL1 and seen.LampFx_SeqRL6 then
		local a, b = car_:PointToObjectSpace(seen.LampFx_SeqRL1[1].CFrame.Position) * 3, car_:PointToObjectSpace(seen.LampFx_SeqRL6[1].CFrame.Position) * 3
		check(math.abs(a.X) < math.abs(b.X) and math.abs(a.X + 1.1) < 0.01 and math.abs(b.X + 2.1) < 0.01, "the running indicator starts inside: " .. a.X .. " " .. b.X)
	end
	check(seen.LampFx_HeadCoreL[1]:GetAttribute("Move") == "PopL", "a whole part that moves")
	local plain = models:FindFirstChild("testcar")
	check(#plain.kids == #main.kids, "the model without doors has the same pieces: " .. #plain.kids .. " / " .. #main.kids)
	CM.run({ "testcar" })
	check(#CM.failed == 1 and CM.failed[1]:find("undo", 1, true) ~= nil, "never cut twice")
	CM.undo({ "testcar" })
	check(#main.kids == before and #plain.kids == before and main.kids[1].MeshId == "Body_Paint" and not main:GetAttribute("MovesCut"), "undo: as it was")
	local head = main:FindFirstChild("LampFx_HeadCoreL")
	check((car_:PointToObjectSpace(head.CFrame.Position) * 3 - V(-1.6, 0.15, -6.85)).Magnitude < 1e-3 and not head:GetAttribute("Move"), "undo: the whole part back")

	-- a mesh that can't be uploaded: that part stays whole, the others are cut, nothing is there twice
	local function faces(m, name) local n = 0 for _, p in ipairs(m.kids) do if p.Name == name then for _ in pairs(store[p.MeshId].f) do n = n + 1 end end end return n end
	for _, what in ipairs({ "CarRest_Body_Paint", "CarMove_Wing" }) do
		broken = what
		CM.run({ "testcar" })
		broken = nil
		check(faces(main, "Body_Paint") == 24 and not main:FindFirstChild("Body_MoveWell"), what .. " fails: the paint stays whole: " .. faces(main, "Body_Paint"))
		check(faces(main, "Body_Trim_p2") == 26 and faces(plain, "Body_Trim_p2") == 26 and faces(plain, "Body_Paint") == 24, what .. " fails: the other meshes are cut all the same")
		CM.undo({ "testcar" })
		check(#main.kids == before and #plain.kids == before and faces(main, "Body_Trim_p2") == 24, what .. " fails: undo")
	end
	-- a box of two faces: the part it is said to be in has none there, another has them (lexis_lfa stopped half way here)
	local two = { what = "StalkTurn", piv = { 0, 0, 0 }, boxes = { { -1.51, 0.59, -2.41, 0.31, 0.71, -2.29, 2, "Body_Paint" } } }
	local keep = CM.DATA.testcar.rows
	CM.DATA.testcar.rows = { two, keep[2] }
	CM.run({ "testcar" })
	check(#CM.failed == 1 and CM.failed[1]:find("StalkTurn", 1, true) ~= nil and faces(main, "Body_Paint") == 26, "a row with nothing in it: " .. table.concat(CM.failed, "; "))
	CM.undo({ "testcar" })
	-- one mesh that stands twice in the car: only the one in the box is cut
	CM.DATA.testcar.rows = { keep[3] }
	for _, m in ipairs({ main, plain }) do
		local p = m:FindFirstChild("Body_Trim_p2"):Clone()
		p.CFrame = p.CFrame * CFrame.new(0, 2, 0)
		p.Parent = m
	end
	CM.run({ "testcar" })
	check(#CM.failed == 0 and #main.kids == before + 2 and #plain.kids == before + 2, "a mesh that stands twice: " .. table.concat(CM.failed, "; ") .. " " .. #main.kids .. " " .. #plain.kids)
	check(main.kids[2].MeshId ~= "Body_Trim_p2" and plain.kids[2].MeshId == main.kids[2].MeshId and main.kids[before + 1].MeshId == "Body_Trim_p2" and plain.kids[before + 1].MeshId == "Body_Trim_p2", "the twin of a mesh stays")
	CM.undo({ "testcar" })
	-- only one job at a time
	local said, w = nil, warn
	warn = function(t) said = t end
	during = function() during = nil said = CM.undo() == false and CM.check() == false and said end
	CM.run({ "testcar" })
	warn = w
	check(type(said) == "string" and said:find("still busy", 1, true) ~= nil and CM.what == "run" and CM.say() == true and _G.CutMovesBusy == nil, "a second job while one runs: " .. tostring(said))
	CM.undo({ "testcar" })
	-- near: what stands where a row is not found
	CM.DATA.testcar.rows = { { what = "Wiper1", piv = { 0, 0, 0 }, boxes = { { -1.4, 0.55, -2.45, 0.35, 0.75, -2.25, 40, "Body_Trim" } } },
		{ what = "Lever", piv = { 0, 0, 0 }, boxes = { { -2.1, 0.38, -3.1, 2.1, 0.5, -2.4, 40, "Body_Trim" } } }, keep[2] }
	CM.near()
	local all = table.concat(CM.lines, "\n")
	check(all:find("testcar|Wiper1|0|Body_Trim_p2|12|-1.500 0.600 -2.400|0.300 0.700 -2.300", 1, true) and all:find("testcar|Lever|1|Body_Trim_p2|2/12|-2.000 0.400 -3.000|2.000 0.400 -2.500", 1, true) and not all:find("Wing", 1, true), "near: " .. all)
	check(#main.kids == before + 1 and faces(main, "Body_Paint") == 24, "near changes nothing")
	game.GetService = old
end
