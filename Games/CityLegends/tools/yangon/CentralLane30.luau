-- CentralLane30 (30 Dec 2026): the strip between the road's walk and The Central's pavement, from the photos in build/places29/central.
-- It was a sunken grass ditch with the pavement floating over it. Real: hedge in a raised kerb, brick service lane, black rail,
-- black posts with a gold core that glow amber at night.  local C = loadstring(src)()  C.run()  C.undo()
local C = {}
local L = workspace.Yangon1to1.Landmarks.TheCentral
local rgb = Color3.fromRGB
local TOP = 45.15
local function edge(z) return 34976 - (z - 25130) * 0.1278 end -- the pavement's edge
local function kerb(z) return 34960 - (z - 25130) * 0.1028 end -- the walk's edge
function C.undo() local f = L:FindFirstChild("Lane30") if f then f:Destroy() end return "out" end
function C.run()
	C.undo()
	local f = Instance.new("Folder")
	f.Name = "Lane30"
	local n = 0
	local function part(name, size, cf, mat, var, col, solid)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
		p.Material, p.MaterialVariant, p.Color = mat, var, col
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CanCollide, p.CanQuery, p.CanTouch = solid, solid, false
		p.CastShadow = size.Magnitude > 3
		p.Parent = f
		n += 1
		return p
	end
	-- from a to b on the ground, y = middle
	local function span(name, fx, off, z0, z1, wide, high, y, mat, var, col, solid)
		local a, b = Vector3.new(fx(z0) + off, y, z0), Vector3.new(fx(z1) + off, y, z1)
		return part(name, Vector3.new(wide, high, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), mat, var, col, solid)
	end
	local M = Enum.Material
	local BLACK, GOLD = rgb(27, 27, 29), rgb(158, 141, 106)
	-- the brick lane, 20 studs a piece: its left side follows the walk, its right side runs in under the pavement (0.15 lower)
	for z = 25150, 25470, 20 do
		local z1 = math.min(z + 20, 25484)
		local a, b = kerb(z) + 0.6, edge(z1) + 2.2
		local mid, w = Vector3.new((a + b) / 2, TOP - 3.5, (z + z1) / 2), b - a
		local e = Vector3.new(edge(z), 0, z) - Vector3.new(edge(z1), 0, z1)
		part("Lane", Vector3.new(w, 7, e.Magnitude + 0.02), CFrame.lookAlong(mid, e.Unit), M.Pavement, "RivPaveBasket", rgb(196, 189, 178), true)
	end
	-- raised kerb and hedge, open in front of the canopy
	local green = L.Corner27:FindFirstChild("corner_green", true)
	for _, r in { { 25152, 25258 }, { 25306, 25482 } } do
		span("HedgeKerb", kerb, 1.9, r[1], r[2], 3.4, 7.7, TOP - 3.5, M.Concrete, "YgnConcreteBare", rgb(150, 147, 140), true)
		local len, long = r[2] - r[1], green.Size.X
		local k = math.max(1, math.round(len / long))
		for i = 1, k do
			local z0, z1 = r[1] + len * (i - 1) / k, r[1] + len * i / k
			local h = green:Clone()
			h.Name, h.CanCollide, h.CanQuery, h.CanTouch, h.Anchored = "Hedge", false, false, false, true
			local a, b = Vector3.new(kerb(z0) + 1.9, 0, z0), Vector3.new(kerb(z1) + 1.9, 0, z1)
			h.Size = Vector3.new((b - a).Magnitude - 0.1, 2.6, 2.6)
			h.CFrame = CFrame.lookAt((a + b) / 2 + Vector3.new(0, TOP + 1.55, 0), b + Vector3.new(0, TOP + 1.55, 0)) * CFrame.Angles(0, math.pi / 2, 0)
			h.Parent = f
			n += 1
		end
	end
	-- drop-off at the canopy: a slope up from the walk
	do
		local a, b = Vector3.new(kerb(25260) - 1.9, 0, 25260), Vector3.new(kerb(25304) - 1.9, 0, 25304)
		local w = Instance.new("WedgePart")
		w.Name, w.Anchored, w.CanTouch = "Drop", true, false
		w.Size = Vector3.new((b - a).Magnitude + 6, 1, 6.2)
		w.CFrame = CFrame.lookAlong((a + b) / 2 + Vector3.new(0, TOP - 0.52, 0), (b - a).Unit:Cross(Vector3.yAxis))
		w.Material, w.MaterialVariant, w.Color = M.Pavement, "RivPaveBasket", rgb(196, 189, 178)
		w.Parent = f
		n += 1
	end
	-- black rail on the pavement's edge (not where cars stand over it), posts in it
	local G = 45.3
	for _, r in { { 25207, 25250 }, { 25318, 25420 }, { 25457, 25481 } } do
		span("RailTop", edge, 0.9, r[1], r[2], 0.42, 0.16, G + 3.3, M.Metal, "YgnSteelPainted", BLACK, false)
		for i = 1, 3 do
			local w = span("RailWire", edge, 0.9, r[1], r[2], 0.07, 0.07, G + 0.75 * i, M.Metal, "", rgb(120, 120, 122), false)
			w:AddTag("LowHide")
		end
		local s = span("RailSolid", edge, 0.9, r[1], r[2], 0.3, 3.2, G + 1.6, M.Metal, "", BLACK, true)
		s.Transparency = 1
		local k = math.ceil((r[2] - r[1]) / 5)
		for i = 0, k do
			local z = r[1] + (r[2] - r[1]) * i / k
			part("RailLeg", Vector3.new(0.24, 3.22, 0.36), CFrame.new(edge(z) + 0.9, G + 1.61, z), M.Metal, "YgnSteelPainted", BLACK, false)
		end
	end
	for _, z in { 25207, 25228.5, 25250, 25318, 25343.5, 25369, 25394.5, 25420, 25457, 25481 } do
		local at = CFrame.lookAt(Vector3.new(edge(z) + 2.1, G, z), Vector3.new(edge(z + 1) + 2.1, G, z + 1))
		part("PostFoot", Vector3.new(1.5, 3.4, 1.5), at * CFrame.new(0, 1.7, 0), M.Metal, "YgnSteelPainted", BLACK, true)
		part("PostCore", Vector3.new(1.3, 9.3, 1.3), at * CFrame.new(0, 8.05, 0), M.Metal, "YgnSteelPainted", GOLD, true)
		part("PostHead", Vector3.new(1.5, 2, 1.5), at * CFrame.new(0, 13.7, 0), M.Metal, "YgnSteelPainted", BLACK, false)
		part("PostArm", Vector3.new(1.7, 0.18, 0.5), at * CFrame.new(1.5, 13.9, 0), M.Metal, "YgnSteelPainted", BLACK, false)
		for _, c in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
			part("PostEdge", Vector3.new(0.16, 9.3, 0.16), at * CFrame.new(c[1] * 0.68, 8.05, c[2] * 0.68), M.Metal, "YgnSteelPainted", BLACK, false):AddTag("LowHide")
		end
		-- WorldFx: a FacadeNight part without Glow is invisible by day and shown at night
		local g = part("PostGlow", Vector3.new(1.42, 9.2, 1.42), at * CFrame.new(0, 8.05, 0), M.Neon, "", rgb(150, 96, 44), false)
		g.Transparency, g.CastShadow = 1, false
		g:AddTag("FacadeNight")
	end
	f.Parent = L
	return n .. " parts"
end
-- the old street kit's housing block that stood inside the mall, and its compound walls across the pavement: out of the packed tiles.
-- (old text kept in ServerStorage.CentralUndo30: C.blockBack())
local LEN = { B = 25, P = 21, Q = 27, L = 31, K = 25, T = 22 }
local WANT = { ["Data_P1 136_99"] = 96, ["Data_P2 136_98"] = 83 }
function C.block()
	local RS, SS = game.ReplicatedStorage, game.ServerStorage
	local KD, o = require(RS.Shared.YangonKitData), {}
	local keepIn = SS:FindFirstChild("CentralUndo30") or Instance.new("Folder")
	keepIn.Name, keepIn.Parent = "CentralUndo30", SS
	for key, want in WANT do
		local fn, t = key:match("(%S+) (%S+)")
		local f = RS.YgnKit[fn]
		local v, m = f[t], KD.meta(f)
		local kept = keepIn:FindFirstChild(key)
		local s = kept and kept.Value or v.Value
		local i, j = t:match("(%d+)_(%d+)")
		local keep, gone, p = {}, 0, 1
		while p <= #s do
			local k = s:sub(p, p)
			local r = s:sub(p, p + assert(LEN[k], "strange record") - 1)
			p += #r
			local out = false
			if k == "P" or k == "Q" or k == "B" then
				local a = k == "B" and 2 or 4
				local x = KD.num(r, a, 4) / 500 - 16384 + i * m.tile
				local z = KD.num(r, a + 7, 4) / 500 - 16384 + j * m.tile
				local d = x - edge(z)
				out = z > 25135 and z < 25470 and d > -9 and d < 95
			end
			if out then gone += 1 else table.insert(keep, r) end
		end
		assert(gone == want, key .. ": " .. gone .. " instead of " .. want)
		if not kept then
			local c = Instance.new("StringValue")
			c.Name, c.Value, c.Parent = key, s, keepIn
		end
		v.Value = table.concat(keep)
		table.insert(o, key .. " out " .. gone)
	end
	return table.concat(o, ", ")
end
function C.blockBack()
	for _, c in game.ServerStorage.CentralUndo30:GetChildren() do
		local fn, t = c.Name:match("(%S+) (%S+)")
		game.ReplicatedStorage.YgnKit[fn][t].Value = c.Value
	end
	return "back"
end
return C
