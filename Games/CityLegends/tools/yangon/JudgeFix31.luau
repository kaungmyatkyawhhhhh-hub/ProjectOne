--!nocheck
--[[ JudgeFix31 (Edit): what was still open of judge 3's list. Written offline, 1 Jan 2027, by build/swarm31/judgefix/src (HANDOVER.md there).
	local J = loadstring(<this file>)()
	J.ids = { model = 0, rider = 0, pics = { dots_warm = 0, dots_cold = 0, dots_e = 0, novo_pal = 0, strand_lit = 0, rider_mix = 0, rm_sgn = 0, rm_sgn_e = 0 } }
	print(J.look("trees"))   changes nothing, says what go would do
	print(J.go("trees"))     print(J.check("trees"))     print(J.undo("trees"))
	J.clean("trees")         only after the owner's yes: throws the old parts out of ServerStorage (undo is over then)
Parts: cones, patch, cables, trees, novotel, rider, lights, night. All stand alone. Old parts wait in ServerStorage.JudgeFix31Old. ]]
local J = { ids = { model = 121808325300849, rider = 95398284447073, pics = { dots_warm = 74189846763611, dots_cold = 133191222623049, dots_e = 129010771387048, novo_pal = 92032514822719, strand_lit = 83210430303470, rider_mix = 76023149790830, rm_sgn = 100957916853128, rm_sgn_e = 74094247939257 } }, P = {} }
local CS, SS, IS, RS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService"), game:GetService("ReplicatedStorage")
local C, V = Color3.fromRGB, Vector3.new
local NAME = "JudgeFix31"
local MAP = workspace.Yangon1to1
local LM = MAP.Landmarks
-- mesh: middle, size (map studs; ROY and TRK: from the foot)
local NEW = {
	PLS = { { 34711.910, 148.942, 27691.300 }, { 256.899, 221.243, 536.573 } },
	STR = { { 34623.160, 41.966, 27824.520 }, { 76.623, 3.918, 249.797 } },
	WIN = { { 37296.195, 53.550, 46652.009 }, { 257.355, 45.700, 261.627 } },
	PAL = { { 27567.243, 77.577, 30010.455 }, { 51.445, 34.010, 141.301 } },
	TWL = { { 27572.150, 70.447, 30011.385 }, { 41.519, 14.055, 139.369 } },
	ROY = { { 0.688, 53.391, 1.134 }, { 21.674, 15.630, 21.588 } },
	TRK = { { 0.000, 22.700, 0.000 }, { 2.500, 46.600, 2.500 } },
}
local RIDER = { MIX = { { 31685.200, 88.100, 31563.500 }, { 102.400, 33.600, 129.800 } }, tris = 747 }
local function tag(part) return NAME .. "_" .. part end
local function store(part)
	local s = SS:FindFirstChild(NAME .. "Old") or Instance.new("Folder")
	s.Name, s.Parent = NAME .. "Old", SS
	local f = s:FindFirstChild(part) or Instance.new("Folder")
	f.Name, f.Parent = part, s
	return f
end
local function away(part, p)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = "HomeJF", p.Parent, p
	p.Parent = store(part)
end
local function twin(part, p) -- a copy in the place of p; p waits in the store
	local c, home = p:Clone(), p.Parent
	away(part, p)
	CS:AddTag(c, tag(part))
	c.Parent = home
	return c
end
local function mine(part)
	local m = LM:FindFirstChild(tag(part))
	if not m then
		m = Instance.new("Model")
		m.Name = tag(part)
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		CS:AddTag(m, tag(part))
		m.Parent = LM
	end
	return m
end
local loaded = {}
local function mesh(name, which)
	local id = J.ids[which or "model"]
	assert(id and id > 0, "J.ids." .. (which or "model") .. " is missing")
	loaded[id] = loaded[id] or IS:LoadAsset(id)
	return assert(loaded[id]:FindFirstChild(name, true), "no mesh " .. name .. " in " .. id)
end
local function pic(n)
	local id = J.ids.pics[n]
	assert(id and id > 0, "J.ids.pics." .. n .. " is missing")
	return "rbxassetid://" .. string.format("%d", id)
end
local function find(path) -- "A.B.C" under Landmarks
	local o = LM
	for w in path:gmatch("[^.]+") do o = o and o:FindFirstChild(w) end
	return o
end
local function put(d, e) d.Size, d.CFrame = V(unpack(e[2])), CFrame.new(unpack(e[1])) end
local function swap(part, path, src, e, which) -- new shape, same skin, same tags
	local o = assert(find(path), path .. " is not in the map")
	local n = twin(part, o)
	n:ApplyMesh(mesh(src, which))
	put(n, e)
	return n
end
local function skin(d, map, mask, clear)
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local s = Instance.new("SurfaceAppearance")
	s.ColorMap = map
	if mask then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri(mask), 0 end
	if clear then s.AlphaMode = Enum.AlphaMode.Transparency end
	s.Parent = d
	return s
end
local function plain(d, name)
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = name, true, false, false, false
	d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
	d.Material, d.Color, d.TextureID = Enum.Material.Fabric, C(255, 255, 255), ""
end
local function nightSheet(part, src, e, map, mask, clear) -- hidden by day, shown with the street lamps (WorldFx, tag FacadeNight)
	local d = mesh(src):Clone()
	plain(d, src)
	put(d, e)
	d.CastShadow, d.DoubleSided, d.Transparency = false, clear == true, 1
	skin(d, map, mask, clear)
	d.Parent = mine(part)
	CS:AddTag(d, "FacadeNight")
	return d
end
local function gone(part) -- everything of this part out, the old parts home
	local n = 0
	for _, x in CS:GetTagged(tag(part)) do if x:IsDescendantOf(workspace) or x:IsDescendantOf(RS) then x:Destroy() end end
	local s = SS:FindFirstChild(NAME .. "Old")
	local f = s and s:FindFirstChild(part)
	for _, d in f and f:GetChildren() or {} do
		local h = d:FindFirstChild("HomeJF")
		if h and h.Value then d.Parent = h.Value h:Destroy() n += 1 end
	end
	if f then f:Destroy() end
	if s and #s:GetChildren() == 0 then s:Destroy() end
	return n
end
local function stands(part) return #CS:GetTagged(tag(part)) > 0 end
local function has(list)
	local o = {}
	for _, p in list do table.insert(o, (find(p) and "there: " or "NOT THERE: ") .. p) end
	return table.concat(o, "\n")
end

-- 1. cones: Melia's four dark cones are 28 triangles inside PLS (and 28 inside STR at night). New PLS and STR without them
local MEL = "PlazaMelia31."
J.P.cones = {
	look = function() return has({ MEL .. "PLS", MEL .. "STR" }) .. "\nPLS 4,232 -> 4,848 triangles, STR 50 -> 166; no new part, light or draw" end,
	go = function()
		swap("cones", MEL .. "PLS", "JF31_PLS", NEW.PLS)
		local s = swap("cones", MEL .. "STR", "JF31_STR", NEW.STR)
		skin(s, pic("dots_warm"), pic("dots_e"), true)
		return "cones out, 12 clipped bushes in, hedge lights are small dots"
	end,
	check = function()
		local a, b = find(MEL .. "PLS"), find(MEL .. "STR")
		return (a and (a.Size - V(unpack(NEW.PLS[2]))).Magnitude < 0.1 and b and b.Size.Y < 5 and b:HasTag("FacadeNight")) and "PASS" or "FAIL: old PLS or STR still there"
	end,
}
-- 2. patch and 3. cables are drawn by the client while playing: nothing in Edit can be removed. These boxes tell the two scripts
-- to stay out (they need the few lines of HANDOVER.md in src first; without them the boxes do nothing)
local function calm(part, name, what, at, size, turn)
	local kit = assert(RS:FindFirstChild("YgnKit"), "no YgnKit")
	local f = kit:FindFirstChild("Calm") or Instance.new("Folder")
	f.Name, f.Parent = "Calm", kit
	local b = Instance.new("Part")
	b.Name, b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.Transparency = name, true, false, false, false, 1
	b.Size, b.CFrame = size, CFrame.new(at) * CFrame.Angles(0, math.rad(turn), 0)
	b:SetAttribute(what, true)
	CS:AddTag(b, tag(part))
	b.Parent = f
	return b
end
local function hooked(script, word) -- is the change in Studio's script already?
	for _, d in game:GetDescendants() do
		if d:IsA("LuaSourceContainer") and d.Name == script then
			local ok, s = pcall(function() return game:GetService("ScriptEditorService"):GetEditorSource(d) end)
			if ok and s:find(word, 1, true) then return true end
		end
	end
	return false
end
J.P.patch = {
	look = function() return "one box in ReplicatedStorage.YgnKit.Calm round (34638.6, 45.8, 27115.3), Kabar Aye Pagoda Road, inner lane; RoadWear reads it: " .. tostring(hooked("RoadWear", "Calm")) end,
	go = function() calm("patch", "PlazaFront", "Wear", V(34638.6, 46, 27115.3), V(14, 16, 14), 0) return J.P.patch.look() end,
	check = function() return stands("patch") and (hooked("RoadWear", "Calm") and "PASS (look in a Play)" or "FAIL: box stands, src/client/RoadWear.lua does not read it yet") or "FAIL: no box" end,
}
J.P.cables = {
	look = function() return "one box in ReplicatedStorage.YgnKit.Calm along the south front (x 38190 to 38310, the wires of the side street); YangonRoadside reads it: " .. tostring(hooked("YangonRoadside", "Calm")) end,
	go = function() calm("cables", "SecretariatSouth", "Wires", V(38250, 48, 45053), V(120, 60, 26), -2.4) return J.P.cables.look() end,
	check = function() return stands("cables") and (hooked("YangonRoadside", "Calm") and "PASS (look in a Play)" or "FAIL: box stands, src/client/YangonRoadside.lua does not read it yet") or "FAIL: no box" end,
}

-- 4. trees. kind, x, z, turn, crown width, height. More spots than wanted: a spot that is not free is passed over
local SRC = {
	Shade = 91489683436845, RainA = 91489683436845, RainB = 91489683436845,
}
local LEAF, ROUGH = "rbxassetid://131985179606788", "rbxassetid://129339459957618"
local GROVE = {
	{ name = "Strand", y = 30, want = 5, at = { -- on the pavement in front of the first flats, east of the hotel
		{ "Shade", 37334, 46801.3, 20, 20, 40 }, { "Shade", 37351, 46802, 110, 19, 37 }, { "Shade", 37368, 46802.7, 200, 21, 42 }, { "Shade", 37385, 46803.4, 300, 19, 38 },
		{ "Shade", 37402, 46804, 70, 20, 40 }, { "Shade", 37470, 46806.8, 10, 20, 40 }, { "Shade", 37490, 46807.6, 150, 20, 38 } } },
	{ name = "Plaza", y = 46.5, want = 4, at = { -- left and right of the corner front
		{ "RainA", 34686, 27195, 40, 30, 42 }, { "RainB", 34772, 27150, 120, 28, 42 }, { "RainA", 34803, 27162, 250, 28, 41 }, { "RainB", 34683, 27222, 10, 26, 40 },
		{ "RainB", 34830, 27172, 80, 24, 38 }, { "RainA", 34678, 27292, 190, 24, 38 } } },
	{ name = "Optima", y = 73.5, want = 5, at = {
		{ "RainB", 31629.5, 31531, 30, 30, 40 }, { "RainA", 31594, 31562, 100, 32, 41 }, { "RainB", 31597, 31592, 220, 32, 40 }, { "RainA", 31587, 31430, 300, 30, 40 },
		{ "Shade", 31589.5, 31404, 60, 24, 37 }, { "Shade", 31588, 31385, 170, 24, 38 }, { "Shade", 31630, 31548, 250, 20, 36 } } },
	{ name = "Rider", y = 73.5, want = 2, at = { -- two old trunks right of the opening, hanging over the lane
		{ "Shade", 31644.4, 31626, 60, 24, 42 }, { "RainB", 31640.5, 31634, 140, 33, 41 }, { "RainA", 31656, 31628, 30, 24, 38 } } },
}
local ROYAL = {}
for i = 0, 5 do
	local z = 15 * i
	table.insert(ROYAL, { 38224.5 - 0.04 * z, 45066 + z, 47 * i, 0.98 + 0.03 * (i * 3 % 4) })
	table.insert(ROYAL, { 38267.5 - 0.04 * z, 45067.5 + z, 90 + 61 * i, 0.96 + 0.03 * (i * 5 % 4) })
end
local function foot(x, z, y0, skip) -- height and what lies there; nil + why when no trunk may stand here
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances, rp.IgnoreWater = Enum.RaycastFilterType.Exclude, skip, false
	local h = workspace:Raycast(V(x, y0 + 13, z), V(0, -26, 0), rp)
	if not h then return nil, "no ground" end
	local box = h.Instance:GetAttribute("RoadBox")
	if box == "R" or box == "D" or box == "M" then return nil, "road" end
	if h.Normal.Y < 0.85 or h.Material == Enum.Material.Water then return nil, "slope or water" end
	if h.Instance.Name:find("Trunk") or h.Position.Y - y0 > 4.5 then return nil, "on " .. h.Instance:GetFullName() end
	local over = workspace:Raycast(h.Position + V(0, 3, 0), V(0, 45, 0), rp)
	if over and (over.Instance:GetAttribute("RoadBox") or over.Instance.CanCollide) then return nil, "under " .. over.Instance:GetFullName() end
	return h.Position.Y, box == "P"
end
local function solid(cf, size, skip, small)
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, skip
	for _, p in workspace:GetPartBoundsInBox(cf, size, op) do
		if p.CanCollide and p ~= workspace.Terrain and not p:GetAttribute("RoadBox") and (small or math.max(p.Size.X, p.Size.Y, p.Size.Z) > 6) and not p.Name:find("Floor") then return p:GetFullName() end
	end
end
local function skipList()
	local t = { workspace.CurrentCamera }
	for _, x in CS:GetTagged(tag("trees")) do table.insert(t, x) end
	local r = LM:FindFirstChild("RiderFront31") -- (the young tree there: go() puts it away)
	for _, q in r and r:GetChildren() or {} do if q:IsA("BasePart") and (q.Name == "Shade" or q.Name == "Wall_Trunk") then table.insert(t, q) end end
	return t
end
local function plan(g, skip)
	local got, say = {}, {}
	for _, s in g.at do
		if #got >= g.want then break end
		local y, note = foot(s[2], s[3], g.y, skip)
		local why = not y and note
		if y then
			why = solid(CFrame.new(s[2], y + 8, s[3]), V(2.2, 13, 2.2), skip, true)
			if not why then
				why = "crown"
				for _, k in { 1, 0.85, 0.72 } do -- a smaller crown before no tree
					local w = s[5] * k * 0.78 -- (the crown is round: its box corners are air)
					local hit = solid(CFrame.new(s[2], y + s[6] * 0.66, s[3]), V(w, s[6] * 0.6, w), skip)
					if not hit then why = nil table.insert(got, { s, y, note, s[5] * k }) break end
					why = "crown in " .. hit
				end
			end
		end
		table.insert(say, ("  %s %.0f, %.0f: %s"):format(s[1], s[2], s[3], why and "passed over, " .. why or "free"))
	end
	return got, g.name .. " " .. #got .. " of " .. g.want .. "\n" .. table.concat(say, "\n")
end
local function hidden(m, size, cf)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency, p.Size, p.CFrame, p.Parent = "Wall_Trunk", true, false, false, 1, size, cf, m
end
local function keepOff(x, y, z) -- the client builds no house, fence or tree of its own on the trunk
	local ko = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("KeepOut")
	if not ko then return end
	local k = Instance.new("Part")
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch, k.Size, k.CFrame = NAME, true, 1, false, false, false, V(4, 40, 4), CFrame.new(x, y + 15, z)
	CS:AddTag(k, tag("trees"))
	k.Parent = ko
end
J.P.trees = {
	look = function()
		local o, skip = {}, skipList()
		for _, g in GROVE do local _, t = plan(g, skip) table.insert(o, t) end
		local bad = 0
		for _, r in ROYAL do
			local y, why = foot(r[1], r[2], 24, skip)
			local hit = y and solid(CFrame.new(r[1], y + 8, r[2]), V(2.6, 13, 2.6), skip, true)
			if not y or hit then bad += 1 table.insert(o, ("  royal palm %.0f, %.0f: %s"):format(r[1], r[2], y and hit or why)) end
		end
		table.insert(o, "Secretariat royal palms free: " .. 12 - bad .. " of 12")
		return table.concat(o, "\n")
	end,
	go = function()
		local skip, m, n, o = skipList(), nil, 0, {}
		local ready, rider = {}, false
		for _, g in GROVE do
			local got, t = plan(g, skip)
			table.insert(o, (t:match("[^\n]+")))
			for _, e in got do table.insert(ready, e) if g.name == "Rider" then rider = true end end
		end
		if rider then -- the young tree at the same foot goes
			local d = LM:FindFirstChild("RiderFront31")
			for _, q in d and d:GetChildren() or {} do if q:IsA("BasePart") and (q.Name == "Shade" or q.Name == "Wall_Trunk") then away("trees", q) end end
		end
		m = mine("trees")
		for _, e in ready do
			local s, y = e[1], e[2]
			local id = SRC[s[1]]
			loaded[id] = loaded[id] or IS:LoadAsset(id)
			local src = loaded[id]:FindFirstChild(s[1], true)
			local w = e[4] / math.max(src.Size.X, src.Size.Z)
			local k = V(w, s[6] / src.Size.Y, w)
			local q = src:Clone()
			plain(q, "BigTree")
			q.Material, q.CastShadow = Enum.Material.Plastic, true
			q.Size = src.Size * k
			q.CFrame = CFrame.new(s[2], y - 0.15, s[3]) * CFrame.Angles(0, math.rad(s[4]), 0) * CFrame.new(src.Position * k)
			skin(q, LEAF, nil, true).RoughnessMap = ROUGH
			q.Parent = m
			hidden(m, V(1.8, 12, 1.8), CFrame.new(s[2], y + 6, s[3]))
			if e[3] == true then -- a square of earth in the paving
				local b = Instance.new("Part")
				b.Name, b.Anchored, b.CanCollide, b.CastShadow, b.Material, b.Color = "Earth", true, false, false, Enum.Material.Ground, C(88, 76, 62)
				b.Size, b.CFrame, b.Parent = V(3.4, 0.4, 3.4), CFrame.new(s[2], y - 0.13, s[3]), m
			end
			keepOff(s[2], y, s[3])
			n += 1
		end
		local r = 0
		for _, e in ROYAL do
			local y = foot(e[1], e[2], 24, skip)
			if y and not solid(CFrame.new(e[1], y + 8, e[2]), V(2.6, 13, 2.6), skip, true) then
				local cf = CFrame.new(e[1], y, e[2]) * CFrame.Angles(0, math.rad(e[3]), 0)
				for _, key in { "ROY", "TRK" } do
					local q = mesh("JF31_" .. key):Clone()
					plain(q, "Royal_" .. key)
					q.Size, q.CFrame, q.CastShadow = V(unpack(NEW[key][2])) * e[4], cf * CFrame.new(V(unpack(NEW[key][1])) * e[4]), true
					if key == "ROY" then
						q.Material = Enum.Material.Plastic
						local a = skin(q, "rbxassetid://109044795390662", nil, true) -- (the City Hall palms' picture, in the game already)
						a.RoughnessMap, a.Color = ROUGH, C(195, 200, 180)
					end
					q.Parent = m
				end
				hidden(m, V(2, 14, 2), cf * CFrame.new(0, 7, 0))
				keepOff(e[1], y, e[2])
				r += 1
			end
		end
		return table.concat(o, "; ") .. ("; %d trees and %d royal palms stand"):format(n, r)
	end,
	check = function()
		local m, bad, n = LM:FindFirstChild(tag("trees")), {}, 0
		if not m then return "FAIL: no trees" end
		local skip = { m }
		for _, p in m:GetChildren() do
			if p.Name == "Wall_Trunk" then
				n += 1
				local low = p.Position - V(0, p.Size.Y / 2, 0)
				local rp = RaycastParams.new()
				rp.FilterDescendantsInstances = skip
				local h = workspace:Raycast(low + V(0, 3, 0), V(0, -8, 0), rp)
				local box = h and h.Instance:GetAttribute("RoadBox")
				if not h or math.abs(h.Position.Y - low.Y) > 0.3 or box == "R" or box == "D" then table.insert(bad, ("%.0f, %.0f"):format(p.Position.X, p.Position.Z)) end
			end
		end
		return (#bad == 0 and n == 28 and "PASS: " or "FAIL: ") .. n .. " of 28 trunks, off the ground or on a road: " .. (#bad > 0 and table.concat(bad, "; ") or "none")
	end,
}

-- 5. Novotel: slim round trunk sleeves from the hedge to the leaves; the palms themselves 19% narrower, their feet stay
local NB = "NovotelYangonMax.Novotel31b"
local TODDY = { size = V(18.871, 64.621, 18.966), mid = V(0.122, 31.860, 0.369) } -- (Novotel31b.luau, SRC)
local KX = 12.8 / 15.8
local function toddies()
	local o, m = {}, find(NB)
	for _, d in m and m:GetChildren() or {} do if d.Name == "ToddyPalm" and d:IsA("MeshPart") then table.insert(o, d) end end
	return o
end
J.P.novotel = {
	look = function() return has({ NB .. ".PAL" }) .. "\npalms: " .. #toddies() .. " of 8, widest now " .. (function() local w = 0 for _, d in toddies() do w = math.max(w, d.Size.X, d.Size.Z) end return ("%.1f"):format(w) end)() .. "\nPAL 416 -> 1,248 triangles, no new part or draw" end,
	go = function()
		local list = toddies()
		assert(#list == 8, "8 palms expected, " .. #list .. " found")
		local s = swap("novotel", NB .. ".PAL", "JF31_PAL", NEW.PAL)
		s.TextureID = pic("novo_pal")
		for _, o in list do
			local k = o.Size / TODDY.size
			local at = o.CFrame * CFrame.new(-TODDY.mid * k) -- the foot
			local n = twin("novotel", o)
			local k2 = V(k.X * KX, k.Y, k.Z * KX)
			n.Size, n.CFrame = TODDY.size * k2, at * CFrame.new(TODDY.mid * k2)
		end
		return "8 trunks"
	end,
	check = function()
		local bad, p = 0, find(NB .. ".PAL")
		for _, o in toddies() do
			local k = o.Size / TODDY.size
			local at = (o.CFrame * CFrame.new(-TODDY.mid * k)).Position
			local d = p and p.Position - at
			if not d or k.X * 18.87 > 14 or math.abs(at.Y - 62.2) > 2 then bad += 1 end
		end
		return (bad == 0 and #toddies() == 8 and p and stands("novotel")) and "PASS" or "FAIL: " .. bad .. " palms wide or off their foot"
	end,
}
-- 6. Rider: one joined R + A (our own drawing) and grey ribbed metal, both branches
J.P.rider = {
	look = function() return has({ "RiderFront31.MIX", "RiderMain31.SGN" }) .. "\nRider31b MIX 703 -> " .. RIDER.tris .. " triangles; the Sanchaung branch only gets a new sign picture" end,
	go = function()
		local a = swap("rider", "RiderFront31.MIX", "JF31RIDER_MIX", RIDER.MIX, "rider")
		a.TextureID = pic("rider_mix")
		local b = twin("rider", assert(find("RiderMain31.SGN"), "RiderMain31.SGN is not in the map"))
		skin(b, pic("rm_sgn"), pic("rm_sgn_e"))
		return "new mark on both branches"
	end,
	check = function()
		local a, b = find("RiderFront31.MIX"), find("RiderMain31.SGN")
		return (a and a:HasTag(tag("rider")) and a.TextureID:find("%d") and b and b:HasTag(tag("rider")) and b:HasTag("FacadeNight")) and "PASS" or "FAIL"
	end,
}
-- 7. small lights as pictures: Novotel trunks, Strand windows (Melia's hedge lights come with "cones")
J.P.lights = {
	look = function() return has({ "Strand30.LIT", NB }) .. "\nNovotel: 1 night sheet, 192 triangles; Strand LIT 218 -> 298 triangles, every window upstairs lit; no lamps" end,
	go = function()
		assert(find(NB), "Novotel31b is not in the map")
		nightSheet("lights", "JF31_TWL", NEW.TWL, pic("dots_cold"), pic("dots_e"), true)
		local w = swap("lights", "Strand30.LIT", "JF31_WIN", NEW.WIN)
		local s = w:FindFirstChildWhichIsA("SurfaceAppearance")
		local mask = s.EmissiveMaskContent
		s:Destroy()
		skin(w, pic("strand_lit"), mask.Uri) -- (the light mask stays the live one)
		return "trunks and windows lit"
	end,
	check = function()
		local w, m = find("Strand30.LIT"), LM:FindFirstChild(tag("lights"))
		local s = w and w:FindFirstChildWhichIsA("SurfaceAppearance")
		return (w and w:HasTag("FacadeNight") and s and s.EmissiveMaskContent.Uri ~= "" and m and #m:GetChildren() == 1) and "PASS (look at 21:00 in a Play)" or "FAIL"
	end,
}
-- 8. night: two of the game's own street lamps on the strip between road and service lane at Melia (the black hole). LampPools
-- lays its light on the road under them by itself. Strand and Novotel get none: the judge measured them too bright, not too dark
local POST = { { 34589.6, 27822 }, { 34570.3, 27935 } }
local ROADWARD = V(-0.991, 0, -0.131)
local function lampSpot(e, skip)
	for _, d in { 0, 5, -5, 10, -10, 15, -15 } do
		for _, off in { 0, 1, -1, 2, -2 } do
			local x, z = e[1] - 0.131 * d + off, e[2] + 0.991 * d
			local y, note = foot(x, z, 40, skip)
			if y and note == true and not solid(CFrame.new(x, y + 14, z), V(1.6, 25, 1.6), skip, true) then return V(x, y, z) end
		end
	end
end
local function lampPieces()
	local t, o = RS:FindFirstChild("YgnKit") and RS.YgnKit:FindFirstChild("Templates"), {}
	for _, q in t and t:GetChildren() or {} do if q:IsA("BasePart") and q.Name:match("^%u+_lamp1$") then table.insert(o, q) end end
	return o
end
J.P.night = {
	look = function()
		local o, skip = { "pieces of the kit's street lamp: " .. #lampPieces() }, {}
		for _, e in POST do local p = lampSpot(e, skip) table.insert(o, p and ("lamp at %.1f, %.1f, %.1f"):format(p.X, p.Y, p.Z) or ("no free pavement near %.0f, %.0f"):format(e[1], e[2])) end
		return table.concat(o, "\n") .. "\n2 SpotLights, no shadows, off by day and far away (the kit's own tags)"
	end,
	go = function()
		local t, n = lampPieces(), 0
		assert(#t > 0, "no lamp1 in YgnKit.Templates")
		local spots = {}
		for _, e in POST do local p = lampSpot(e, {}) if p then table.insert(spots, p) end end
		for _, p in spots do
			local cf = CFrame.lookAt(p, p + ROADWARD) * CFrame.Angles(0, math.pi, 0) -- (the kit's arm points along +Z)
			for _, q in t do
				local c = q:Clone()
				c.Size = q:GetAttribute("S") or q.Size
				c.CFrame = cf * CFrame.new(q:GetAttribute("C") or Vector3.zero) * (q:GetAttribute("R") or CFrame.identity)
				c.Anchored, c.CanCollide, c.Transparency = true, false, 0
				for _, l in c:GetDescendants() do if l:IsA("Light") then l.Enabled, l.Shadows = false, false end end
				c.Parent = mine("night")
			end
			local post = Instance.new("Part")
			post.Name, post.Anchored, post.CanTouch, post.CastShadow, post.Transparency, post.Size, post.CFrame = "Wall_Post", true, false, false, 1, V(0.8, 14, 0.8), CFrame.new(p + V(0, 7, 0))
			post.Parent = mine("night")
			n += 1
		end
		return n .. " of 2 lamps stand"
	end,
	check = function()
		local m, l, h = LM:FindFirstChild(tag("night")), 0, 0
		for _, d in m and m:GetDescendants() or {} do
			if d:IsA("Light") then l += 1 if not (d:HasTag("LODLight") and d:HasTag("DayOff")) then return "FAIL: a lamp light without its tags" end end
			if d:HasTag("LampHalo") and d.Parent:FindFirstChild("LampLight") then h += 1 end
		end
		return (l == 2 and h == 2 and "PASS" or "FAIL") .. (": %d lights, %d heads that LampPools can see"):format(l, h)
	end,
}
local function part(p) return assert(J.P[p], "no such part: " .. tostring(p) .. " (cones, patch, cables, trees, novotel, rider, lights, night)") end
function J.look(p) return p .. (stands(p) and " (stands already)" or "") .. ":\n" .. part(p).look() end
function J.go(p)
	local q = part(p)
	gone(p)
	local ok, s = pcall(q.go)
	if not ok then gone(p) return p .. ": STOP, everything of it is back as it was. " .. tostring(s) end
	return p .. ": " .. s
end
function J.undo(p) part(p) return p .. ": " .. gone(p) .. " old parts back" end
function J.check(p) return p .. ": " .. part(p).check() end
function J.clean(p)
	part(p)
	local s = SS:FindFirstChild(NAME .. "Old")
	local f = s and s:FindFirstChild(p)
	local n = f and #f:GetChildren() or 0
	if f then f:Destroy() end
	if s and #s:GetChildren() == 0 then s:Destroy() end
	return p .. ": " .. n .. " old parts thrown away"
end
return J
