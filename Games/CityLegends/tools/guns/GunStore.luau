--!nocheck
--[[ GunStore (1 Jan 2027, owner: "we need a gun store"): the small counter shop where everybody buys and takes his guns. Our own design, no real shop.
In the yard of the criminal base (tools/yangon/CriminalBase33.luau: build that FIRST, it lays the slab), its door to the street: anybody walks in from
the pavement, police too. (Until 1 Jan 2027, 5 AM: alone on the lot by Myanmar Plaza's drop-off, V(35688, 36.84, 27464), V(-0.6524, 0, 0.7579).) In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())      -- reads only: the ground's height and what stands in the way
	print(M.go())        -- builds it. Stands something in the way: it stops and names it; M.go(true) puts that into ServerStorage.GunStoreOld first
	print(M.check())     -- after go(): must say FINE
	print(M.undo())      -- the shop away, what stood there back
	print(M.done())      -- only after the owner's yes: deletes what stood there
server/Guns.lua hangs the prompt on the part Counter (wherever the shop stands) and takes the whole shop out of a server where the guns are
off (Config.Guns.On). Up to six guns of ServerStorage.GunKit hang on the wall. Test without Studio: python tools/guns/test_store.py ]]
local M = {}
local SS, RS, CS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("CollectionService")
local V, C = Vector3.new, Color3.fromRGB
local NAME, OLD = "GunStore", "GunStoreOld"
local SPOT, LOOK = V(38690.31, 34, 29693.63), V(-0.9801, 0, 0.1986) -- (LOOK = where its door looks)
local W, D, H = 26, 18, 11 -- wide, deep, high

local E = Enum.Material
local WALL = { E.Plaster, "YgnRenderPainted", C(196, 182, 150) }
local DARK = { E.Plaster, "YgnRenderPainted", C(92, 84, 74) }
local FLOOR = { E.Granite, "YgnTerrazzoGrey", C(170, 168, 162) }
local TOP = { E.Granite, "YgnTerrazzoGrey", C(96, 94, 92) }
local ROOF = { E.Concrete, "YgnConcreteBare", C(150, 148, 142) }
local TEAK = { E.WoodPlanks, "YgnTeakPanel", C(122, 88, 60) }
local STEEL = { E.Metal, "YgnSteelPainted", C(52, 56, 60) }
local ZINC = { E.Metal, "YgnCorrugatedZinc", C(150, 154, 156) }
local GLASS = { E.Glass, "", C(196, 214, 218) }
local LAMP = { E.Neon, "", C(255, 236, 204) }

local function landmarks()
	local map = workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
	return map and map:FindFirstChild("Landmarks")
end
local function shop()
	local l = landmarks()
	return l and l:FindFirstChild(NAME)
end
local function frame(y)
	return CFrame.lookAt(V(SPOT.X, y, SPOT.Z), V(SPOT.X, y, SPOT.Z) + LOOK) -- (its own -Z = the door's side)
end

-- the ground under it: lowest, highest (terrain or any part)
local function ground()
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { shop() }
	local low, high, miss = math.huge, -math.huge, 0
	for i = -2, 2 do
		for j = -2, 2 do
			local p = frame(SPOT.Y) * V(i * W / 4, 6, j * D / 4)
			local hit = workspace:Raycast(p, V(0, -30, 0), rp)
			if hit then
				low, high = math.min(low, hit.Position.Y), math.max(high, hit.Position.Y)
			else
				miss = miss + 1
			end
		end
	end
	return low, high, miss
end

-- parts that stand where the shop comes (over the ground), with its porch
local function inTheWay(y)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { shop() }
	local list = {}
	for _, p in workspace:GetPartBoundsInBox(frame(y) * CFrame.new(0, H / 2 + 1.2, -2.5), V(W + 2, H + 1, D + 7), op) do
		if not p:IsA("Terrain") then
			table.insert(list, p)
		end
	end
	return list
end

function M.look()
	local low, high, miss = ground()
	if miss == 25 then
		return "NO GROUND there: is the map loaded?"
	end
	local names = {}
	for _, p in inTheWay(high) do
		table.insert(names, p:GetFullName())
	end
	return ("ground %.2f to %.2f (%d of 25 points without ground), in the way: %d\n%s"):format(low, high, miss, #names, table.concat(names, "\n", 1, math.min(#names, 20)))
end

-- every part: name, size, middle (from the floor's top, own directions), look, turn. deep = how far the walls go into the ground
local function plan(deep)
	local list = {}
	local function add(name, size, at, look, more)
		table.insert(list, { name = name, size = size, at = at, look = look, more = more or {} })
	end
	-- a wall piece from x0 to x1, y0 to y1 in the front
	local function front(name, x0, x1, y0, y1, look)
		add(name, V(x1 - x0, y1 - y0, 0.6), V((x0 + x1) / 2, (y0 + y1) / 2, -D / 2 + 0.3), look)
	end
	add("Floor", V(W - 1.2, 0.3 + deep, D - 1.2), V(0, -(0.3 + deep) / 2, 0), FLOOR)
	front("Sill", -4, 4, -0.3 - deep, 0, FLOOR)
	add("BackWall", V(W, H + 0.3 + deep, 0.6), V(0, (H - 0.3 - deep) / 2, D / 2 - 0.3), WALL)
	for _, s in { -1, 1 } do
		add("SideWall", V(0.6, H + 0.3 + deep, D - 1.2), V(s * (W / 2 - 0.3), (H - 0.3 - deep) / 2, 0), WALL)
		local a, b = math.min(s * 4, s * 5.4), math.max(s * 4, s * 5.4)
		front("Pier", a, b, -0.3 - deep, 8.5, WALL)
		a, b = math.min(s * 5.4, s * 11.6), math.max(s * 5.4, s * 11.6)
		front("Parapet", a, b, -0.3 - deep, 3, DARK)
		add("Window", V(6.2, 5.5, 0.2), V(s * 8.5, 5.75, -D / 2 + 0.4), GLASS, { clear = 0.55 })
		for k = -2, 2 do
			add("Bar", V(0.12, 5.4, 0.12), V(s * 8.5 + k * 1.2, 5.75, -D / 2 + 0.12), STEEL, { quiet = true })
		end
		a, b = math.min(s * 11.6, s * 13), math.max(s * 11.6, s * 13)
		front("Corner", a, b, -0.3 - deep, 8.5, WALL)
		add("Post", V(0.35, 8.05 + 0.3 + deep, 0.35), V(s * 12.3, (8.05 - 0.3 - deep) / 2, -13.7), STEEL)
	end
	front("Lintel", -W / 2, W / 2, 8.5, H, WALL)
	add("Roof", V(W + 1.6, 0.5, D + 1.6), V(0, H + 0.25, 0), ROOF)
	add("Porch", V(W, 0.15, 5), V(0, 8.55, -11.62), ZINC, { tilt = -math.rad(8) })
	add("PorchBeam", V(W - 2, 0.3, 0.3), V(0, 7.88, -13.7), STEEL)
	add("Sign", V(14, 1.7, 0.25), V(0, 9.95, -9.2), TEAK, { sign = true })
	add("Shutter", V(8.6, 1, 0.9), V(0, 9.05, -7.85), { E.Metal, "YgnRollerShutter", C(120, 124, 126) })
	add("PorchLamp", V(8, 0.12, 0.25), V(0, 8.4, -11.2), LAMP, { quiet = true, light = 18 })
	for _, z in { -3.5, 4.8 } do
		add("Tube", V(9, 0.15, 0.3), V(0, H - 0.2, z), LAMP, { quiet = true, light = 20 })
	end
	-- the counter, wall to wall: nobody gets behind it
	add("CounterFront", V(24.4, 3.15, 2), V(0, 1.575, 3.3), TEAK)
	add("CounterKick", V(24.4, 0.4, 0.1), V(0, 0.3, 2.2), STEEL)
	add("Counter", V(24.6, 0.25, 2.7), V(0, 3.275, 3.2), TOP)
	-- behind it: cupboards, and the wall the guns hang on
	add("Cupboard", V(22, 3.1, 1.4), V(0, 1.55, 7.6), TEAK)
	add("CupboardTop", V(22.4, 0.2, 1.65), V(0, 3.2, 7.5), TOP)
	for k = -3, 3 do
		add("CupboardDoor", V(2.9, 2.5, 0.1), V(k * 3.1, 1.6, 6.8), STEEL, { quiet = true })
		add("Handle", V(0.12, 0.7, 0.12), V(k * 3.1 + 1.1, 1.9, 6.62), ZINC, { quiet = true })
	end
	add("Rack", V(22, 5.6, 0.2), V(0, 6.6, 8.24), TEAK)
	for _, y in { 5, 7.6 } do
		add("Rail", V(21, 0.18, 0.2), V(0, y, 7.98), STEEL, { quiet = true })
	end
	-- the customers' side
	for _, s in { -1, 1 } do
		add("Bench", V(1.5, 0.25, 6), V(s * 11.5, 1.75, -4), TEAK)
		for _, z in { -6.4, -1.6 } do
			add("BenchLeg", V(1.2, 1.625, 0.25), V(s * 11.5, 0.8125, z), STEEL)
		end
	end
	return list
end
M.plan = plan

local function put(q, at, parent)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Anchored = q.name, q.size, true
	p.CFrame = at * CFrame.new(q.at.X, q.at.Y, q.at.Z) * (if q.more.tilt then CFrame.Angles(q.more.tilt, 0, 0) else CFrame.new(0, 0, 0))
	p.Material, p.MaterialVariant, p.Color = q.look[1], q.look[2], q.look[3]
	p.CanCollide, p.CanTouch, p.CastShadow = not q.more.quiet, false, not q.more.quiet and not q.more.clear
	if q.more.clear then
		p.Transparency = q.more.clear
	end
	if q.more.light then
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Shadows = C(255, 226, 184), 1.1, q.more.light, false
		CS:AddTag(l, "DayOff") -- (night only, and off from far away: client/WorldFx)
		CS:AddTag(l, "LODLight")
		l.Parent = p
	end
	if q.more.sign then
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0.35, 260
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Size, t.Position = 1, UDim2.fromScale(0.9, 0.76), UDim2.fromScale(0.05, 0.12)
		t.Text, t.TextScaled, t.FontFace, t.TextColor3 = "GUN STORE", true, Font.fromEnum(Enum.Font.Montserrat), C(244, 232, 204)
		CS:AddTag(t, "LangText") -- (client/LangUI: the player's language)
		t.Parent = g
		g.Parent = p
	end
	p.Parent = parent
	return p
end

-- the kit's own guns on the wall: only what can be seen of them
local function hang(kit, name, at, parent)
	local tool = kit and kit:FindFirstChild(name)
	local handle = tool and tool:FindFirstChild("Handle")
	if not handle then
		return 0
	end
	local pivot = handle:FindFirstChild("Pivot")
	local from = (if pivot and pivot:IsA("Attachment") then handle.CFrame * pivot.CFrame else handle.CFrame):Inverse()
	local n = 0
	for _, d in tool:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.9 then
			local p = d:Clone()
			for _, x in p:GetChildren() do
				if not (x:IsA("SurfaceAppearance") or x:IsA("SpecialMesh") or x:IsA("Decal") or x:IsA("Texture")) then
					x:Destroy()
				end
			end
			p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = "WallGun", true, false, false, false, false
			p.CFrame = at * (from * d.CFrame)
			p.Parent = parent
			n = n + 1
		end
	end
	return n
end

local function keepOut()
	local kit = RS:FindFirstChild("YgnKit")
	return kit and kit:FindFirstChild("KeepOut")
end

function M.go(move)
	local marks = landmarks()
	if not marks then
		return "NO Landmarks folder: is the map loaded?"
	end
	local low, high, miss = ground()
	if miss > 0 or high - low > 2.5 then
		return ("STOPPED: the ground isn't fit (%.2f to %.2f, %d points without ground)"):format(low, high, miss)
	end
	local list = inTheWay(high)
	if #list > 0 and not move then
		return "STOPPED, something stands there. " .. M.look()
	end
	local old = shop()
	if old then
		old:Destroy()
	end
	if #list > 0 then
		local store = SS:FindFirstChild(OLD) or Instance.new("Folder")
		store.Name, store.Parent = OLD, SS
		for _, p in list do
			local v = Instance.new("ObjectValue")
			v.Name, v.Value, v.Parent = "Was", p.Parent, p
			p.Parent = store
		end
	end
	local at = frame(high + 0.3)
	local m = Instance.new("Model")
	m.Name = NAME
	for _, q in plan(high - low + 0.5) do
		put(q, at, m)
	end
	local kit = SS:FindFirstChild("GunKit")
	local guns = 0
	local spots = { { "Rifle", -5.5, 7.6 }, { "Smg", 1, 7.6 }, { "Shotgun", 7, 7.6 }, { "Shotgun", -6, 5 }, { "Kite", 0.5, 5 }, { "Rifle", 7, 5 } }
	for _, g in spots do
		guns = guns + hang(kit, g[1], at * CFrame.new(g[2], g[3] + 0.35, 7.6) * CFrame.Angles(0, math.rad(90), 0), m)
	end
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = marks
	local ko = keepOut()
	if ko then
		local box = ko:FindFirstChild(NAME) or Instance.new("Part")
		box.Name, box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.Transparency = NAME, true, false, false, false, 1
		box.Size, box.CFrame = V(W + 6, 40, D + 14), at * CFrame.new(0, 10, -3)
		box.Parent = ko
	end
	return ("built: %d parts, %d of them guns on the wall; floor at %.2f%s. Away: %d. Now M.check()"):format(#m:GetDescendants(), guns, high + 0.3, ko and "" or "; NO KeepOut folder", #list)
end

function M.check()
	local m = shop()
	if not m then
		return "not built"
	end
	local bad, n = {}, 0
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			n = n + 1
			if not p.Anchored then
				table.insert(bad, p.Name .. " is loose")
			end
		end
	end
	if n > 150 then
		table.insert(bad, n .. " parts")
	end
	local counter = m:FindFirstChild("Counter")
	if not counter then
		return "NO Counter"
	end
	-- a player walks from the porch through the door up to the counter: floor all the way, nothing in his way
	local at = counter.CFrame * CFrame.new(0, -3.275, -3.2)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { m }
	for _, x in { -3, 0, 3 } do
		for z = -8.8, 1, 0.7 do
			local hit = workspace:Raycast(at * V(x, 3, z), V(0, -4, 0), rp)
			if not hit or math.abs(hit.Position.Y - at.Position.Y) > 0.1 then
				table.insert(bad, ("no floor at %.1f, %.1f"):format(x, z))
			end
		end
		local a = at * V(x, 3, -16)
		local hit = workspace:Raycast(a, at * V(x, 3, 1.5) - a, rp)
		if hit then
			table.insert(bad, "the way in is shut by " .. hit.Instance.Name)
		end
	end
	return (if #bad == 0 then "FINE" else "WRONG: " .. table.concat(bad, "; ")) .. (" (%d parts, counter at %.1f, %.1f, %.1f)"):format(n, counter.Position.X, counter.Position.Y, counter.Position.Z)
end

function M.undo()
	local m = shop()
	if m then
		m:Destroy()
	end
	local ko = keepOut()
	local box = ko and ko:FindFirstChild(NAME)
	if box then
		box:Destroy()
	end
	local store, n = SS:FindFirstChild(OLD), 0
	if store then
		for _, p in store:GetChildren() do
			local was = p:FindFirstChild("Was")
			if was and was.Value then
				p.Parent = was.Value
				was:Destroy()
				n = n + 1
			end
		end
		if #store:GetChildren() == 0 then
			store:Destroy()
		end
	end
	return "shop away, " .. n .. " parts back"
end

function M.done()
	local store = SS:FindFirstChild(OLD)
	if store then
		store:Destroy()
	end
	return "old parts deleted"
end

return M
