--!nocheck
--[[ CentralBank33: the rooms of the CB Bank branch in The Central, 1 Jan 2027, for the robbery "The last shutter" (server/Trolley,
shared/TrolleyData: its numbers decide where everything stands). They lie inside the north block, where there was only an invisible
solid box. HONEST: the branch and its corner are real (owner's photo 20 Nov 2026), nobody has a photo of its inside: the hall follows
CB Bank's own blue and white, the back rooms are made up. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.count())   -- reads only: parts, triangles, materials that miss, what stands in the way
	print(M.go())      -- builds Landmarks.CentralBank, switches the block's box off and puts a hollow one round the rooms. Safe to run again
	print(M.check())   -- must say FINE
	print(M.undo())    -- the rooms away, the box solid again ]]
local M = {}
local RS, MS, CS = game:GetService("ReplicatedStorage"), game:GetService("MaterialService"), game:GetService("CollectionService")
local C, V = Color3.fromRGB, Vector3.new
local NAME = "CentralBank"
local DATA = (function() -- (fresh copies: Edit keeps the old ones)
	local sh = game:GetService("ReplicatedStorage").Shared
	if not pcall(function() return sh:GetChildren() end) then return require(sh.TrolleyData) end -- (the test under Lua 5.4)
	local f = Instance.new("Folder")
	for _, c in game:GetService("ReplicatedStorage").Shared:GetChildren() do
		if c:IsA("ModuleScript") and (c.Name:find("^Work") or c.Name:find("^Trolley")) then c:Clone().Parent = f end
	end
	f.Parent = game:GetService("ReplicatedStorage")
	local d = require(f.TrolleyData)
	f:Destroy()
	return d
end)()
local function data() return DATA end
-- a material of the game, its colour (the base material comes from the variant itself)
local L = {
	TERRAZZO = { "YgnTerrazzoGrey", C(214, 216, 216) }, VINYL = { "YgnVinyl", C(176, 184, 188) }, CONCRETE = { "YgnConcreteStained", C(188, 186, 180) },
	WALL = { "YgnPaintClean", C(226, 230, 232) }, BLUE = { "YgnPaintClean", C(22, 82, 156) }, GREY = { "YgnPaintClean", C(168, 174, 178) },
	BARE = { "YgnRenderStained", C(190, 186, 176) }, CEIL = { "YgnPaintClean", C(206, 208, 208) },
	STEEL = { "YgnSteelPainted", C(92, 100, 108) }, DARK = { "YgnSteelPainted", C(46, 50, 56) }, SAFE = { "YgnSteelPainted", C(62, 84, 78) }, BLUESTEEL = { "YgnSteelPainted", C(38, 84, 142) },
	WOOD = { "YgnWoodPainted", C(122, 94, 70) }, CRATE = { "YgnWoodRaw", C(206, 186, 152) }, MARBLE = { "YgnMarbleWhite", C(236, 236, 234) },
}
---------------------------------------------------------------- the plan: every part in the room's numbers (x0, y0, z0, x1, y1, z1)
local function plan(D)
	local list, R, H = {}, D.Room, D.Room.high
	local function add(name, x0, y0, z0, x1, y1, z1, look, more)
		local q = { name = name, a = { x0, y0, z0 }, b = { x1, y1, z1 }, look = look, more = more or {} }
		table.insert(list, q)
		return q
	end
	local DECO = { quiet = true }
	-- floors and walls of the five rooms, each with its own face
	local edge = { R.x0, D.Walls[1], D.Walls[2], D.Walls[3], D.Walls[4], R.x1 }
	local FLOOR = { L.TERRAZZO, L.VINYL, L.VINYL, L.CONCRETE, L.CONCRETE }
	local SIDE = { L.WALL, L.WALL, L.GREY, L.BARE, L.BARE }
	local f, g, w = D.Front, D.Goods, D.Wide / 2
	for i = 1, 5 do
		add("Floor", edge[i], -0.5, R.z0, edge[i + 1], 0, R.z1, FLOOR[i])
		add("Ceiling", edge[i], H, R.z0, edge[i + 1], H + 0.3, R.z1, L.CEIL)
		if i == 1 then
			add("Wall", edge[1], -0.5, R.z0 - 0.45, f.x - w, H + 0.3, R.z0, SIDE[1])
			add("Wall", f.x + w, -0.5, R.z0 - 0.45, edge[2], H + 0.3, R.z0, SIDE[1])
			add("Wall", f.x - w, D.High, R.z0 - 0.45, f.x + w, H + 0.3, R.z0, SIDE[1])
		else
			add("Wall", edge[i], -0.5, R.z0 - 0.45, edge[i + 1], H + 0.3, R.z0, SIDE[i])
		end
		add("Wall", edge[i], -0.5, R.z1, edge[i + 1], H + 0.3, R.z1 + 0.45, SIDE[i])
		if i <= 3 then -- a skirting
			add("Skirting", edge[i] + (if i > 1 then 0.5 else 0), 0, R.z1 - 0.12, edge[i + 1] - 0.5, 0.6, R.z1, L.DARK, DECO)
		end
	end
	add("Wall", R.x0 - 0.5, -0.5, R.z0 - 0.45, R.x0, H + 0.3, R.z1 + 0.45, L.WALL)
	local gw = D.GoodsWide / 2
	add("Wall", R.x1, -0.5, R.z0 - 0.45, R.x1 + 0.5, H + 0.3, g.z - gw, L.BARE)
	add("Wall", R.x1, -0.5, g.z + gw, R.x1 + 0.5, H + 0.3, R.z1 + 0.45, L.BARE)
	add("Wall", R.x1, D.High, g.z - gw, R.x1 + 0.5, H + 0.3, g.z + gw, L.BARE)
	-- the doors to the outside: you go through them by their prompt
	add("StreetDoor", f.x - w, 0, R.z0 - 0.42, f.x - 0.05, D.High, R.z0 - 0.3, L.BLUESTEEL)
	add("StreetDoor", f.x + 0.05, 0, R.z0 - 0.42, f.x + w, D.High, R.z0 - 0.3, L.BLUESTEEL)
	add("GoodsDoor", R.x1 + 0.3, 0, g.z - gw, R.x1 + 0.42, D.High, g.z + gw, L.STEEL)
	-- the walls between, with two openings each
	for i, x in D.Walls do
		local a, b = D.Rows[1], D.Rows[2]
		local look = if i <= 2 then L.WALL else L.GREY
		for _, z in { { R.z0, a - w }, { a + w, b - w }, { b + w, R.z1 } } do add("Partition", x - 0.5, 0, z[1], x + 0.5, H, z[2], look) end
		for _, z in D.Rows do
			add("Header", x - 0.5, D.High, z - w, x + 0.5, H, z + w, L.STEEL)
			for _, s in { -1, 1 } do -- the rails the shutter runs in
				add("Rail", x - 0.62, 0, z + s * w - (if s > 0 then 0 else 0.2), x + 0.62, D.High - 0.06, z + s * w + (if s > 0 then 0.2 else 0), L.DARK, { quiet = true, over = true })
			end
		end
	end
	-- what stands in the rooms
	local at = {}
	for _, s in D.Solid do at[s[1]] = s end
	local function box(name, part, dx0, y0, dz0, dx1, y1, dz1, look, more) -- inside a solid, from its corner; negative = from the other end
		local s = at[name]
		local function px(d) return if d < 0 then s[3] + d else s[2] + d end
		local function pz(d) return if d < 0 then s[5] + d else s[4] + d end
		return add(part, px(dx0), y0, pz(dz0), if dx1 == 0 then s[3] else px(dx1), y1, if dz1 == 0 then s[5] else pz(dz1), look, more)
	end
	box("Counter", "Counter", 0, 0, 0.3, -0.2, 3.2, -0.3, L.BLUE)
	box("Counter", "CounterTop", 0, 3.2, 0, 0, 3.6, 0, L.MARBLE)
	box("Counter", "Glass", 0, 3.6, 1.2, -0.6, 6.6, 1.3, nil, { glass = true })
	for k = 0, 2 do box("Counter", "Screen", 4 + k * 8, 3.6, 1.7, 6 + k * 8, 4.9, 1.85, L.DARK, DECO) end
	box("WriteDesk", "DeskTop", 0, 3, 0, 0, 3.3, 0, L.MARBLE)
	box("WriteDesk", "DeskFoot", 0.5, 0, 0.4, -0.5, 3, -0.4, L.WOOD)
	for k = 0, 4 do -- steel cupboards, every one with its handle
		box("Files", "Cupboard", k * 3, 0, 0, k * 3 + 2.94, 6.4 - (k % 2) * 0.5, 0, if k == 3 then L.BLUESTEEL else L.STEEL)
		add("Handle", at.Files[2] + k * 3 + 2.3, 2.8, at.Files[4] - 0.15, at.Files[2] + k * 3 + 2.45, 3.8, at.Files[4], L.DARK, DECO)
		add("Handle", at.Safes[2] + k * 3 + 2.1, 2.6, at.Safes[4] - 0.2, at.Safes[2] + k * 3 + 2.5, 3.6, at.Safes[4], L.DARK, DECO)
		box("Safes", "Safe", k * 3, 0, 0, k * 3 + 2.94, 6.2, 0, L.SAFE)
	end
	for k = 0, 1 do
		box("Desks", "DeskTop", k * 7.8, 2.6, 0, k * 7.8 + 7.2, 2.9, 0, L.WOOD)
		box("Desks", "DeskSide", k * 7.8 + 0.2, 0, 0.2, k * 7.8 + 2.4, 2.6, -0.2, L.STEEL)
		box("Desks", "DeskSide", k * 7.8 + 6.7, 0, 0.2, k * 7.8 + 7, 2.6, -0.2, L.STEEL)
		box("Desks", "Screen", k * 7.8 + 3, 2.9, 1.3, k * 7.8 + 5, 4.3, 1.45, L.DARK, DECO)
	end
	box("CountTable", "DeskTop", 0, 2.8, 0, 0, 3.1, 0, L.STEEL)
	for _, dx in { 0.3, 7.2, 14.2 } do box("CountTable", "DeskFoot", dx, 0, 0.3, dx + 0.5, 2.8, -0.3, L.DARK) end
	for k = 0, 3 do box("CountTable", "Counter2", 1.4 + k * 3.4, 3.1, 0.5, 2.8 + k * 3.4, 4, 1.5, L.GREY, DECO) end
	for _, dx in { 0, 4.9, 9.8, 14.7 } do box("Shelves", "Post", dx, 0, 0, dx + 0.3, 7, 0, L.DARK) end
	for k = 0, 2 do
		for _, y in { 0.5, 2.9, 5.3 } do
			box("Shelves", "Board", k * 4.9 + 0.3, y, 0.05, k * 4.9 + 4.9, y + 0.15, -0.05, L.STEEL)
			if (k + math.floor(y)) % 3 > 0 then box("Shelves", "Carton", k * 4.9 + 0.8, y + 0.15, 0.3, k * 4.9 + 3.9, y + 1.9, -0.3, L.CRATE) end
		end
	end
	for _, c in { { 0, 0, 3.3, 2.1, 3.2 }, { 3.5, 0, 7, 2.3, 3.1 }, { 7.3, 0, 10.9, 2, 3.3 }, { 1.2, 2.3, 4.6, 4.2, 2.8 }, { 7.6, 2, 10.2, 3.9, 2.9 } } do
		box("Crates", "Crate", c[1], if c[2] == 2.3 then 2.35 else c[2], 0.1, c[3], c[4], c[5], L.CRATE)
	end
	for _, z in { 0.2, 4.6 } do
		box("Pallets", "Pallet", 0.2, 0, z, 6.8, 0.45, z + 3.7, L.CRATE)
		box("Pallets", "Carton", 0.5, 0.45, z + 0.3, 6.5, 4.6 - z * 0.3, z + 3.4, L.GREY)
	end
	for _, x in { 0, -0.25 } do for _, z in { 0, 4.1, -0.25 } do
		local s = at.Cage
		local x0, z0 = if x < 0 then s[3] + x else s[2], if z < 0 then s[5] + z else s[4] + z
		add("CagePost", x0, 0, z0, x0 + 0.25, 6.6, z0 + 0.25, L.BLUESTEEL)
	end end
	for _, y in { 0.5, 3.3, 6.2 } do box("Cage", "CageFloor", 0.3, y, 0.3, -0.3, y + 0.15, -0.3, L.STEEL) end
	box("Cage", "Carton", 0.7, 0.65, 0.7, -0.7, 3, 4, L.CRATE) box("Cage", "Carton", 0.9, 3.45, 3.6, -0.9, 5.6, -0.8, L.BLUE)
	-- the bank's sign on the wall behind the counter, EXIT over both doors
	add("BankSign", -28, 6.6, R.z1 - 0.3, -8, 10.6, R.z1 - 0.1, L.BLUE, { quiet = true, text = "CB BANK", face = "Back", color = C(255, 255, 255) })
	add("Exit", f.x - 2, D.High + 1.5, R.z0 + 0.1, f.x + 2, D.High + 2.9, R.z0 + 0.25, L.DARK, { quiet = true, text = "EXIT", face = "Front", color = C(110, 255, 160) })
	add("Exit", R.x1 - 0.25, D.High + 1.5, g.z - 2, R.x1 - 0.1, D.High + 2.9, g.z + 2, L.DARK, { quiet = true, text = "EXIT", face = "Left", color = C(110, 255, 160) })
	-- lamps: long tubes under the ceiling, a third of them with a light
	for i = 1, 5 do
		for k = 1, 2 do
			for _, z in { 17, 29, 41 } do
				local x = edge[i] + (edge[i + 1] - edge[i]) * (k - 0.5) / 2
				add("Tube", x - 2.4, H - 0.32, z - 0.3, x + 2.4, H - 0.12, z + 0.3, nil, { quiet = true, neon = true, light = (z == 29) })
			end
		end
	end
	-- the hollow box: outside everything is as solid as before (the block was one box: x -32.5..136.5, z 4..54)
	local G = { ghost = true }
	add("Shell", -32.5, -6, 4, 136.5, H + 0.4, 6, nil, G)
	add("Shell", -32.5, -6, 52, 136.5, H + 0.4, 54, nil, G)
	add("Shell", -32.5, -6, 6, -31.6, H + 0.4, 52, nil, G)
	add("Shell", 135.6, -6, 6, 136.5, H + 0.4, 52, nil, G)
	return list
end
M.plan = plan
---------------------------------------------------------------- building
local function frame(D) return CFrame.fromMatrix(D.Origin, D.Along, Vector3.yAxis, -D.In) end
local function put(m, D, q)
	local o, a, b = q.more, q.a, q.b
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch = q.name, true, false
	p.Size = V(b[1] - a[1], b[2] - a[2], b[3] - a[3])
	p.CFrame = frame(D) * CFrame.new((a[1] + b[1]) / 2, (a[2] + b[2]) / 2, -(a[3] + b[3]) / 2)
	if q.look then
		local v = MS:FindFirstChild(q.look[1], true)
		p.Material, p.MaterialVariant, p.Color = v.BaseMaterial, q.look[1], q.look[2]
	end
	if o.ghost then p.Transparency, p.CastShadow = 1, false end
	if o.glass then p.Material, p.Transparency, p.Color, p.CastShadow = Enum.Material.Glass, 0.7, C(190, 215, 225), false end
	if o.neon then p.Material, p.Color = Enum.Material.Neon, C(240, 244, 250) end
	if o.quiet then p.CanCollide, p.CanQuery, p.CastShadow = false, false, false end
	if o.light then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = C(236, 242, 255), 32, 1.1, false, p
		CS:AddTag(l, "LODLight")
	end
	if o.text then
		local g, t = Instance.new("SurfaceGui"), Instance.new("TextLabel")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = Enum.NormalId[o.face], Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 0, 150
		t.Size, t.BackgroundTransparency, t.Text, t.TextColor3, t.TextScaled, t.Font = UDim2.fromScale(1, 1), 1, o.text, o.color, true, Enum.Font.GothamBold
		t.Parent, g.Parent = g, p
	end
	p.Parent = m
end
local function marks() return workspace.Yangon1to1.Landmarks end
local function block() -- the invisible solid box of the north block
	for _, p in workspace:GetDescendants() do
		if (p.Name == "Wall_North" or p.Name == "North") and p:IsA("BasePart") and (p.Position - V(35021.183, 57, 25151.041)).Magnitude < 3 then return p end
	end
	return nil
end
local function missing()
	local out, seen = {}, {}
	for _, l in L do if not seen[l[1]] and not MS:FindFirstChild(l[1], true) then seen[l[1]] = true table.insert(out, l[1]) end end
	return out
end
local function inTheWay(D) -- anything else inside the rooms
	local R, out, n = D.Room, {}, 0
	local mine = marks():FindFirstChild(NAME)
	local op = OverlapParams.new()
	op.MaxParts = 300
	local cf = frame(D) * CFrame.new((R.x0 + R.x1) / 2, R.high / 2, -(R.z0 + R.z1) / 2)
	for _, p in workspace:GetPartBoundsInBox(cf, V(R.x1 - R.x0 - 1, R.high - 1, R.z1 - R.z0 - 1), op) do
		if not (mine and p:IsDescendantOf(mine)) and p.Name ~= "Wall_North" and p.Name ~= "North" and p.Transparency < 1 then n += 1 out[p:GetFullName()] = true end
	end
	local names = {}
	for k in out do if #names < 8 then table.insert(names, k) end end
	return n, table.concat(names, "; ")
end
function M.count()
	local D = data()
	local list, miss = plan(D), missing()
	local n, who = inTheWay(D)
	return ("%d parts, %d triangles, 10 lights without shadow. Block: %s. %s. Inside the rooms now: %d (%s)"):format(#list, #list * 12, block() and "there" or "NOT FOUND", #miss == 0 and "Materials: all there" or "MISSING " .. table.concat(miss, " "), n, who)
end
function M.undo()
	local m, b = marks():FindFirstChild(NAME), block()
	if m then m:Destroy() end
	if b then b.CanCollide = true end
	return "the rooms are gone, the block is " .. (b and "solid again" or "NOT FOUND")
end
function M.go()
	local miss, b = missing(), block()
	if #miss > 0 then return "nothing changed: the place has no material " .. table.concat(miss, " ") end
	if not b then return "nothing changed: the block's box North was not found" end
	M.undo()
	local D = data()
	local m = Instance.new("Model")
	m.Name = NAME
	for i, q in plan(D) do put(m, D, q) if i % 40 == 0 then task.wait() end end
	m.WorldPivot, m.ModelStreamingMode = CFrame.new(D.Pos), Enum.ModelStreamingMode.Atomic
	m.Parent = marks()
	b.CanCollide = false
	return ("%s in: %d parts. Now M.check()"):format(NAME, #m:GetChildren())
end
function M.check() -- a person's way: every opening, both doors inside and outside
	local D, bad, n = data(), {}, 0
	local m, b = marks():FindFirstChild(NAME), block()
	if not m then return "not built" end
	if not b or b.CanCollide then table.insert(bad, "the block is still solid") end
	local op, rp = OverlapParams.new(), RaycastParams.new()
	op.RespectCanCollide, rp.RespectCanCollide = true, true
	local function free(x, z, what, out)
		n += 1
		local hit = workspace:Raycast(D.world(x, 6, z), V(0, -12, 0), rp)
		local y = hit and hit.Position.Y - D.Origin.Y
		if not y or (not out and math.abs(y) > 0.1) or (out and (y < -2 or y > 1)) then table.insert(bad, ("%s: ground %s"):format(what, tostring(y))) return end
		local p = workspace:GetPartBoundsInBox(frame(D) * CFrame.new(x, y + 3, -z), V(3, 4.6, 3), op)[1]
		if p then table.insert(bad, what .. ": " .. p:GetFullName()) end
	end
	for i, x in D.Walls do for _, z in D.Rows do for _, d in { -5, 0, 5 } do free(x + d, z, ("wall %d z %d %+d"):format(i, z, d)) end end end
	for r, list in D.Spots do for k, s in list do free(s[1], s[2], ("block %d in room %d"):format(k, r)) end end
	free(D.Front.x, D.Room.z0 + 5, "in by the front") free(D.Room.x1 - 6, D.Goods.z, "in by the goods door")
	free(D.Front.x, -6, "out at the front", true) free(D.Goods.x + 8, D.Goods.z, "out at the goods door", true)
	local k, who = inTheWay(D)
	if k > 0 then table.insert(bad, k .. " other things inside: " .. who) end
	return (#bad == 0 and "FINE" or "WRONG: " .. table.concat(bad, "; ", 1, math.min(#bad, 12))) .. (" (%d places)"):format(n)
end
return M
