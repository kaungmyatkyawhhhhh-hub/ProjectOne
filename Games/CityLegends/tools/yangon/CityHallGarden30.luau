--[[ CityHallGarden30 (Edit), 31 Dec 2026: what stands in front of the real City Hall (build/famous30/cityhall/real 15-23): level forecourt, white wall
with a dark railing, a row of palms, clipped trees behind them, one round tree left of the middle. Fills the 4-stud dip that was there.
Plants, fence, piers, gates: our own kit from photo 21 (tools/yangon/city/chfront30.py, build/famous30/chfront/HANDOVER.md).
	W = loadstring(text)()   W.go()   W.undo() ]]
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, C = Vector3.new, Color3.fromRGB
local L = workspace.Yangon1to1.Landmarks
local M = {}
local X0, X1, N = 36226, 36448, 18
local WHITE = C(206, 203, 196)

local function ray(x, z)
	local p = RaycastParams.new()
	p.FilterType, p.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Yangon1to1.Roads }
	local h = workspace:Raycast(V(x, 60, z), V(0, -60, 0), p)
	return h and h.Position.Y
end
-- at this x: where the drive ends, where the street pavement starts, and both heights
local function edges(x)
	local za, ya, zb, yb
	for z = 45056, 45100 do local y = ray(x, z) if y then za, ya = z, y end end
	for z = 45140, 45108, -1 do local y = ray(x, z) if y then zb, yb = z, y elseif zb then break end end
	return za, ya, zb, yb
end
local function part(home, name, size, cf, mat, var, col, solid)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Material, p.MaterialVariant, p.Color = name, true, size, cf, mat, var, col
	p.CanCollide, p.CanTouch, p.CastShadow = solid, false, name ~= "Floor"
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = home
	return p
end
-- a flat stone through four corner points (left/right = x, near/far = z), its top on the points
local function slab(home, name, a, b, c, d, mat, var, col, solid, thick)
	local mid, right, back = (a + b + c + d) / 4, ((b + d) - (a + c)) / 2, ((c + d) - (a + b)) / 2
	local r = right.Unit
	local up = back:Cross(r).Unit
	local cf = CFrame.fromMatrix(mid - up * thick / 2, r, up)
	return part(home, name, V(right.Magnitude, thick, back.Magnitude), cf, mat, var, col, solid)
end
local function clone(home, src, name, size, cf)
	local p = src:Clone()
	p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Size, p.CFrame = name, true, false, false, false, size, cf
	p.Parent = home
	return p
end
local PLANTS, IRON = "rbxassetid://109044795390662", "rbxassetid://136054454650871"
local KIT = { -- model, foot of the piece seen from the middle of its box
	palm_tall = { 125152586063456, V(-.04, -13.05, .20) }, palm_young = { 130693592229707, V(-.68, -9.87, -.60) },
	clip_a = { 132063798063409, V(-.18, -4.92, .13) }, clip_b = { 105776129150650, V(.09, -4.86, .04) }, clip_c = { 71278737886906, V(.31, -4.82, -.10) },
	fence = { 76623542754425, V(0, -2.44, 0) }, fence_half = { 104620623012412, V(0, -2.44, 0) },
	pier = { 94178969287032, V(0, -2.93, 0) }, gate = { 111043642688857, V(0, -2.44, 0) },
}
local loaded = {}
local function piece(name)
	if not loaded[name] then
		local m = game:GetService("InsertService"):LoadAsset(KIT[name][1])
		local p = m:FindFirstChildWhichIsA("MeshPart", true)
		p.Parent = nil
		m:Destroy()
		for _, d in ipairs(p:GetChildren()) do d:Destroy() end
		p.Name, p.Material, p.MaterialVariant, p.Color, p.RenderFidelity = name, Enum.Material.SmoothPlastic, "", Color3.new(1, 1, 1), Enum.RenderFidelity.Precise
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.DoubleSided = true, false, false, false, false
		if name == "pier" then -- closed: a plain picture keeps the shade in its corner colours
			p.TextureID = IRON
		else
			local a = Instance.new("SurfaceAppearance")
			a.ColorMap, a.AlphaMode = if name:find("^palm") or name:find("^clip") then PLANTS else IRON, Enum.AlphaMode.Transparency
			a.Parent = p
		end
		loaded[name] = p
	end
	return loaded[name]
end
-- the foot of the piece on this frame, scaled
local function put(home, name, cf, scale)
	local p = piece(name):Clone()
	p.Size *= scale
	p.CFrame = cf * CFrame.new(-KIT[name][2] * scale)
	p.Parent = home
	return p
end
local function first(root, test)
	for _, d in ipairs(root:GetDescendants()) do if d:IsA("MeshPart") and test(d) then return d end end
	error("a piece to copy is missing")
end

function M.undo()
	local g, old, k = L:FindFirstChild("CityHallGarden30"), SS:FindFirstChild("CityHallGardenOld30"), RS.YgnKit.KeepOut
	if g then g:Destroy() end
	for _, d in ipairs(k:GetChildren()) do if d.Name == "ch_tree30" then d:Destroy() end end
	if old then
		for _, d in ipairs(old:GetChildren()) do
			local h = d:FindFirstChild("Home30")
			if h then d.Parent = h.Value h:Destroy() end
		end
		old:Destroy()
	end
end

function M.go()
	M.undo()
	local home, old = Instance.new("Model"), Instance.new("Folder")
	home.Name, old.Name, old.Parent = "CityHallGarden30", "CityHallGardenOld30", SS
	local tree = first(L.MyanmarCentre.Front29, function(d) return d.Name == "Tree" end)
	local E = {}
	for i = 0, N do
		local x = X0 + (X1 - X0) * i / N
		local za, ya, zb, yb = edges(x)
		if not (za and zb) then return "no road edge at x " .. x end
		E[i] = { x = x, za = za, ya = ya, zb = zb, yb = yb }
	end
	local function line(get) -- the straight line that fits the points best
		local sx, sy, sxx, sxy, n = 0, 0, 0, 0, N + 1
		for i = 0, N do local y = get(E[i]) sx, sy, sxx, sxy = sx + i, sy + y, sxx + i * i, sxy + i * y end
		local k = (n * sxy - sx * sy) / (n * sxx - sx * sx)
		return (sy - k * sx) / n, k
	end
	local za, zk = line(function(e) return e.zb end)
	local ya, yk = line(function(e) return e.yb end)
	for i = 0, N do
		local a, b = E[math.max(i - 1, 0)], E[math.min(i + 1, N)]
		E[i].Zb, E[i].Yb, E[i].Ya = math.min(a.zb, b.zb, E[i].zb), math.min(a.yb, b.yb, E[i].yb), (a.ya + b.ya + E[i].ya) / 3
	end
	local function wall(i) return V(E[i].x, ya + yk * i + .25, za + zk * i - 14) end -- the pavement is 4 m wide
	for i = 0, N - 1 do
		local a, b, wa, wb = E[i], E[i + 1], wall(i), wall(i + 1)
		slab(home, "Floor", V(a.x, a.Ya - .12, a.za + .5), V(b.x, b.Ya - .12, a.za + .5), wa, wb, Enum.Material.Concrete, "YgnConcreteStained", C(150, 146, 139), true, 3)
		slab(home, "Pavement", wa, wb, V(a.x, a.Yb - .04, a.Zb + .5), V(b.x, b.Yb - .04, b.Zb + .5), Enum.Material.Pavement, "YgnPavementSlabs", C(134, 108, 100), true, 3)
	end
	-- the fence, from the middle outwards, in the order of photo 21
	local w0, w1 = wall(0), wall(N)
	local dir = (w1 - w0).Unit
	local face = CFrame.fromMatrix(Vector3.zero, dir, (Vector3.yAxis - dir * dir.Y).Unit)
	local total, mid = (w1 - w0).Magnitude, (36306 - X0) / dir.X
	local WIDE = { fence = 24, fence_half = 12.44, gate = 9.97, pier = 1.88, gap = 2 }
	local ROW = { "fence", "pier", "gap", "pier", "fence_half", "gate", "fence", "fence", "pier", "fence", "fence", "pier" }
	for _, s in ipairs({ -1, 1 }) do
		local u, last = mid, if s < 0 then 0 else total
		for _, n in ipairs(ROW) do
			local room = math.abs(last - u)
			if n == "fence" and room < 24 then n = "fence_half" end
			if room < WIDE[n] * .95 then break end
			local c = u + s * WIDE[n] / 2
			if n ~= "gap" then
				put(home, n, face + (w0 + dir * c), Vector3.one)
				if n ~= "pier" then
					local b = part(home, "FenceBox", V(WIDE[n], 4.6, 1), (face + (w0 + dir * c)) * CFrame.new(0, 2.3, 0), Enum.Material.SmoothPlastic, "", WHITE, true)
					b.Transparency, b.CastShadow = 1, false
				end
			end
			u += s * WIDE[n]
		end
	end
	local function at(x, back) -- a point on the forecourt, "back" studs behind the wall
		local f = math.clamp((x - X0) / (X1 - X0) * N, 0, N - .001)
		local i = math.floor(f)
		local w = wall(i):Lerp(wall(i + 1), f - i)
		local e = E[i]
		local t = back / math.max(w.Z - e.za, 1)
		return V(x, w.Y + (e.Ya - w.Y) * t, w.Z - back)
	end
	local rnd = Random.new(30)
	local x, k = X0 + 6, 0
	while x < X1 - 5 do -- a palm every 8 to 20 studs, none alike
		k += 1
		if math.abs(x - 36262) > 9 then
			local g = rnd:NextNumber(.9, 1.12)
			put(home, if k % 4 == 1 then "palm_tall" else "palm_young", CFrame.new(at(x, 5) - V(0, .15, 0)) * CFrame.Angles(0, rnd:NextNumber(0, 6.2), 0), Vector3.one * g)
		end
		x += rnd:NextNumber(8.5, 18)
	end
	local TREES = { clip_a = 9.3, clip_b = 8.4, clip_c = 10.5 }
	local row, i = { "clip_a", "clip_c", "clip_b", "clip_a", "clip_b", "clip_c", "clip_a" }, 0
	x = X0 + 3
	while x < X1 - 6 do -- crowns nearly touch
		i += 1
		local n = row[(i - 1) % #row + 1]
		local g = rnd:NextNumber(.94, 1.06)
		local w = TREES[n] * g
		put(home, n, CFrame.new(at(x + w / 2, 13) - V(0, .1, 0)) * CFrame.Angles(0, if i % 2 == 0 then math.pi else 0, 0), V(g, rnd:NextNumber(.97, 1.03), g))
		x += w * .97
	end
	local t = at(36262, 6)
	clone(home, tree, "RoundTree", tree.Size * V(.56, .74, .56), CFrame.new(t + V(0, tree.Size.Y * .37 - .4, 0)))
	home.Parent = L
	for _, d in ipairs(workspace.Yangon1to1.Green.Far:GetDescendants()) do -- the two big trees that hid the middle and the corner
		if d:IsA("BasePart") then
			for _, p in ipairs({ V(36268.2, 0, 45099.9), V(36462.6, 0, 45083.6) }) do
				if math.abs(d.Position.X - p.X) < 8 and math.abs(d.Position.Z - p.Z) < 8 then
					local h = Instance.new("ObjectValue")
					h.Name, h.Value, h.Parent = "Home30", d.Parent, d
					d.Parent = old
				end
			end
		end
	end
	for _, p in ipairs({ V(36268.2, 100, 45099.9), V(36462.6, 100, 45083.6) }) do
		local k = Instance.new("Part")
		k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "ch_tree30", true, 1, false, false, false
		k.Size, k.Position, k.Parent = V(16, 400, 16), p, RS.YgnKit.KeepOut
	end
	local k = Instance.new("Part") -- the city kit puts its own rain trees on the forecourt: none in photo 21
	k.Name, k.Anchored, k.Transparency, k.CanCollide, k.CanQuery, k.CanTouch = "ch_tree30", true, 1, false, false, false
	k.Size, k.Position, k.Parent = V(236, 400, 58), V(36337, 100, 45084), RS.YgnKit.KeepOut
	return string.format("forecourt in, %d pieces, %d far trees put away", #home:GetChildren(), #old:GetChildren())
end
return M
