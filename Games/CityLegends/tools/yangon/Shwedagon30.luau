--!nonstrict
--[[ Shwedagon30 (Edit; 31 Dec 2026). Puts Shwedagon's new SOUTH gate, lions, forecourt and covered stair in as Landmarks.Shwedagon.South30
	and moves the old stair and the two old big lions to ServerStorage.ShwedagonOld30 (nothing is deleted). The gold stupa is not touched.
	W = loadstring(text)()  W.look()  W.go(newModelId)  W.trees(kitTree, onlyNear)   back: W.undo()
	First upload the pictures of build/famous30/shwedagon/tex and fill in PIC: go() stops while one is still 0.
	Stone, wood and roofs carry baked shadow in their corner colours: TextureID only. Gold, cut-outs and the lion (shadow is in its picture): SurfaceAppearance.
	Generated: change build/famous30/shwedagon/work/Shwedagon30.template.luau, then run make_luau.py ]]
local CS, IS, SS = game:GetService("CollectionService"), game:GetService("InsertService"), game:GetService("ServerStorage")
local V, C = Vector3.new, Color3.fromRGB
local M = {}
local PIC = {
	main = 98121393450330, main_n = 87848028714895, main_r = 114514759884269, main_m = 100440236291315, main_e = 126367205287561,
	cut = 126969691579171, cut_e = 110097286983668,
	lion = 129040976132676, lion_n = 129741443302493, lion_r = 75104515895972, lion_m = 135366279224877, lion_e = 125544997734397,
}
-- middle and size of every mesh (build/famous30/shwedagon/place.json); LION2 is a copy of LION
local NEW = {
	COR = { 33230.441, 169.325, 37767.279, 208.798, 128.250, 590.293 },
	CORC = { 33231.669, 171.307, 37760.681, 211.023, 90.573, 576.855 },
	CORG = { 33231.013, 168.902, 37760.595, 209.942, 110.304, 576.747 },
	GAT = { 33315.661, 148.925, 38061.388, 40.395, 78.450, 46.355 },
	GATC = { 33316.572, 139.983, 38061.950, 42.497, 52.233, 47.757 },
	GATG = { 33315.676, 144.135, 38061.587, 40.975, 63.470, 47.302 },
	YAR = { 33293.270, 122.575, 38067.496, 186.444, 44.151, 103.857 },
	YARC = { 33293.373, 118.873, 38070.369, 185.218, 30.268, 96.401 },
	YARG = { 33308.048, 125.834, 38033.927, 57.184, 25.968, 23.237 },
	LION = { 33335.367, 126.783, 38052.353, 16.819, 33.635, 23.045 },
	LION2 = { 33292.908, 126.783, 38064.049, 16.819, 33.635, 23.045 },
}
local GOLD = { c = "main", n = "main_n", r = "main_r", m = "main_m", e = "main_e", glow = 1.1 }
local CARD = { c = "cut", e = "cut_e", glow = 1.0, clear = true }
local BEAST = { c = "lion", n = "lion_n", r = "lion_r", m = "lion_m", e = "lion_e", glow = 0.55 }
local LOOK = { GATG = GOLD, CORG = GOLD, YARG = GOLD, GATC = CARD, CORC = CARD, YARC = CARD, LION = BEAST, LION2 = BEAST } -- not here = colour picture only
-- old things that go: whole Visual.StairS (8 meshes); the two big south lions and their boxes; the stair's side rails that cross the new gate
local LIONS = { V(33281.1, 0, 38080.4), V(33355.1, 0, 38060.2) } -- where the two old lions stand (x, z)
local FOOT, OUT, E = V(33314.900, 110.150, 38058.800), V(0.2656, 0, 0.9641), V(0.9641, 0, -0.2656)
-- what stops a car or a player: right, forward, up from the stair's foot (metres), half sizes (metres), tilt, turn (degrees)
local BOX = {
	{ -7.34, -0.3, 4.9, 2.1, 4.95, 3.7 },
	{ 7.34, -0.3, 4.9, 2.1, 4.95, 3.7 },
	{ -8.1, -8.6, 3.5, 1.35, 3.5, 1.35 },
	{ 8.1, -8.6, 3.5, 1.35, 3.5, 1.35 },
	{ -1.96, 6.1, 1.6, 0.28, 1.75, 0.28 },
	{ -3.75, 3.2, 1.6, 0.28, 1.75, 0.28 },
	{ -3.75, 0.3, 1.6, 0.28, 1.75, 0.28 },
	{ -3.75, -2.6, 1.6, 0.28, 1.75, 0.28 },
	{ -3.75, -5.2, 1.6, 0.28, 1.75, 0.28 },
	{ 1.96, 6.1, 1.6, 0.28, 1.75, 0.28 },
	{ 3.75, 3.2, 1.6, 0.28, 1.75, 0.28 },
	{ 3.75, 0.3, 1.6, 0.28, 1.75, 0.28 },
	{ 3.75, -2.6, 1.6, 0.28, 1.75, 0.28 },
	{ 3.75, -5.2, 1.6, 0.28, 1.75, 0.28 },
	{ -8.6, -1.25, -1.62, 2.1, 1.6, 10.75 },
	{ 7.95, -1.25, -1.62, 2.75, 1.6, 10.75 },
	{ -0.6, 1, -1.62, 5.9, 1.6, 6.4 },
	{ -0.6, 9.87, -1.22, 5.4, 0.1, 2.72, 24.1 },
	{ -6.25, 9.9, -0.9, 0.25, 1.6, 2.9 },
	{ 5.05, 9.9, -0.9, 0.25, 1.6, 2.9 },
	{ -8.6, 9.35, -0.9, 2.1, 2.1, 0.2 },
	{ 8, 9.35, -0.9, 2.7, 2.1, 0.2 },
	{ -6.45, -8.8, 2.6, 0.12, 2.6, 3.2 },
	{ 6.45, -8.8, 2.6, 0.12, 2.6, 3.2 },
	{ -5.4, -5.6, 1.6, 1.1, 1.7, 0.12 },
	{ 5.4, -5.6, 1.6, 1.1, 1.7, 0.12 },
	{ -39, 9.7, -1.417, 3.059, 1.8, 0.15, 0, 11.31 },
	{ -33, 10.9, -1.417, 3.059, 1.8, 0.15, 0, 11.31 },
	{ -27, 11.8, -1.417, 3.015, 1.8, 0.15, 0, 5.71 },
	{ -21, 12.233, -1.417, 3.003, 1.8, 0.15, 0, 2.54 },
	{ -15, 12.633, -1.417, 3.012, 1.8, 0.15, 0, 5.08 },
	{ -9.5, 13.067, -1.417, 2.506, 1.8, 0.15, 0, 3.81 },
	{ 7.35, 12.015, -1.417, 1.84, 1.8, 0.15, 0, -26.29 },
	{ 10.5, 10.25, -1.417, 1.776, 1.8, 0.15, 0, -32.35 },
	{ 13.5, 8.45, -1.417, 1.724, 1.8, 0.15, 0, -29.54 },
	{ 16.5, 6.95, -1.417, 1.635, 1.8, 0.15, 0, -23.43 },
	{ 19.5, 5.55, -1.417, 1.677, 1.8, 0.15, 0, -26.57 },
	{ 22.5, 3.6, -1.417, 1.921, 1.8, 0.15, 0, -38.66 },
}
local TREES = { -- x, y (ground), z, scale of the kit tree, height, turn
	{ 33168.7, 111.9, 38023.2, 0.99, 64.8, 289 },
	{ 33149.3, 117.5, 37956.1, 0.76, 51, 133 },
	{ 33342, 133.4, 37707.7, 0.82, 53.1, 345 },
	{ 33399.5, 116, 37889.8, 1.09, 64.3, 329 },
	{ 33141.3, 134.5, 37783.5, 1.09, 60.5, 96 },
	{ 33127.2, 126.6, 37858.7, 0.72, 47.9, 254 },
	{ 33173.3, 125.3, 37862.4, 0.76, 45.8, 88 },
	{ 33181, 114.1, 37990.3, 0.91, 51, 38 },
	{ 33083, 149.5, 37667.5, 0.97, 54.2, 161 },
	{ 33114.7, 140.8, 37734.3, 0.75, 47.9, 217 },
	{ 33330.4, 139.5, 37651.8, 0.78, 44.6, 36 },
	{ 33365.9, 125.3, 37787.9, 0.87, 51.6, 175 },
	{ 33419.3, 110.3, 37961.7, 0.75, 46.7, 51 },
	{ 33217.3, 106.1, 38093.5, 0.72, 49.2, 334 },
	{ 33321.7, 145.2, 37598.8, 0.8, 47.3, 309 },
	{ 33190.3, 118.7, 37932.7, 0.99, 67.7, 345 },
	{ 33368.3, 121.4, 37832.9, 0.88, 59.3, 307 },
	{ 33094.5, 138.8, 37757.4, 0.92, 54.5, 349 },
	{ 33198.3, 108.7, 38060, 1.03, 60.7, 178 },
	{ 33085.2, 143.2, 37718.6, 0.8, 46.2, 274 },
	{ 33158.3, 128.6, 37831.1, 0.9, 52.9, 0 },
	{ 33354.1, 128.1, 37759, 1.02, 59.3, 67 },
	{ 33396.8, 118.2, 37858.7, 0.79, 52.9, 106 },
	{ 33427.2, 108.3, 37987.8, 0.88, 51.8, 244 },
	{ 33418.3, 113, 37918.8, 0.93, 63.1, 323 },
	{ 33259, 109.7, 38029.9, 0.54, 32.2, 160 },
	{ 33246, 105.5, 38093.7, 1.02, 59.6, 225 },
	{ 33394.8, 107.7, 38006.3, 0.53, 33, 199 },
	{ 33185.1, 106.1, 38100.3, 0.85, 50.2, 178 },
	{ 33386.5, 110.9, 37964.3, 0.48, 32.6, 90 },
	{ 33234.6, 110.8, 38021.6, 0.76, 51.3, 344 },
	{ 33392.1, 109.5, 37984.4, 0.56, 32.7, 70 },
	{ 33399.2, 112.2, 37940.4, 0.79, 50.9, 359 },
	{ 33188.4, 121.6, 37902, 0.75, 50.3, 293 },
	{ 33201.4, 111.1, 38026.2, 0.97, 56.1, 350 },
	{ 33387.6, 122.9, 37804.8, 0.72, 42.4, 134 },
	{ 33367.3, 130.2, 37729.8, 0.79, 53.1, 196 },
	{ 33212.2, 113.2, 37996.7, 0.93, 60.6, 182 },
	{ 33368.6, 118.9, 37862, 0.51, 31.5, 228 },
	{ 33337, 136.6, 37680.3, 0.72, 43.1, 333 },
	{ 33196.6, 116.1, 37965.6, 0.74, 44.5, 165 },
	{ 33133, 138.4, 37753.7, 0.73, 45.9, 272 },
	{ 33153.9, 115.5, 37981.9, 0.73, 48.9, 276 },
	{ 33151.6, 124.6, 37877.3, 0.77, 47.4, 153 },
	{ 33129.7, 114, 38004.6, 0.95, 55.7, 139 },
	{ 33377.1, 137.6, 37641.9, 0.92, 52.9, 128 },
	{ 33351.8, 155.5, 37487.4, 0.95, 57.6, 158 },
	{ 32947.1, 152.5, 37630.9, 0.91, 60.4, 74 },
	{ 33428.6, 120.6, 37813.3, 0.87, 52.6, 199 },
	{ 33003.9, 142.2, 37726.3, 0.92, 59.4, 7 },
	{ 32912.6, 154.1, 37603.1, 0.93, 63.1, 45 },
	{ 33042.1, 161.4, 37592.4, 0.77, 43, 327 },
	{ 33104.3, 110.7, 38051.3, 0.8, 46.1, 47 },
	{ 33040.4, 149.8, 37667.2, 0.88, 56.3, 156 },
	{ 32952.7, 146.3, 37682.8, 1, 62.8, 143 },
	{ 33024.7, 138.1, 37764.4, 0.92, 63.2, 177 },
	{ 33467.3, 110.1, 37944.9, 0.77, 43.1, 62 },
	{ 33400.7, 140, 37587.4, 0.8, 55, 129 },
	{ 32966.5, 134.5, 37785.9, 0.93, 59.2, 34 },
	{ 33069.8, 115.1, 37994.2, 0.96, 60.7, 299 },
	{ 33437.8, 123.8, 37762.7, 0.74, 43.8, 290 },
	{ 33359.3, 141.8, 37602.2, 1.09, 71.7, 161 },
	{ 32999.6, 127.6, 37853.5, 0.79, 47.1, 15 },
	{ 32970.7, 141.9, 37724.5, 0.97, 61.4, 253 },
	{ 33454.1, 126.3, 37716.6, 0.77, 52, 263 },
	{ 33411.4, 133.4, 37660.2, 1.12, 70.7, 230 },
	{ 33441.9, 129.9, 37681.9, 0.8, 47, 242 },
	{ 33114.9, 117.4, 37965.5, 0.81, 51.9, 242 },
	{ 33458.2, 112.6, 37907, 0.8, 54.1, 277 },
	{ 33483.4, 118.5, 37806, 0.78, 47.9, 45 },
	{ 33105.4, 121.5, 37914, 1.04, 59.7, 182 },
	{ 33043, 109.4, 38074.9, 0.9, 60.6, 350 },
	{ 33163.3, 108.4, 38073.9, 1.04, 62.6, 147 },
	{ 33506.2, 114, 37862.4, 0.89, 50.7, 284 },
	{ 33479.2, 116.5, 37838.8, 0.8, 49.2, 160 },
	{ 32981.4, 149.6, 37663.9, 1.06, 67, 109 },
	{ 33040.2, 155.5, 37624.8, 0.88, 55.9, 346 },
	{ 33385.6, 153.1, 37469.1, 0.85, 50.7, 48 },
	{ 33409.1, 143, 37539.2, 1.05, 70.7, 15 },
	{ 33084, 117.9, 37958.2, 0.86, 53.2, 184 },
	{ 33342.9, 149.2, 37533.5, 1.06, 67.3, 297 },
	{ 33394.2, 128, 37736.2, 0.81, 51, 270 },
	{ 33310.8, 149.5, 37558.1, 1.11, 63.8, 328 },
	{ 33072.4, 109.8, 38067.9, 0.92, 59.8, 145 },
}

local function url(k) return "rbxassetid://" .. string.format("%d", PIC[k]) end
local function flat(a, b) return V(a.X - b.X, 0, a.Z - b.Z).Magnitude end

local function away(d, store)
	local f = Instance.new("Folder")
	f.Name = d.Name
	local was = Instance.new("ObjectValue")
	was.Name, was.Value, was.Parent = "Was", d.Parent, f
	f.Parent = store
	d.Parent = f
end

-- the old parts, found first; go() changes nothing when the count is wrong
local function oldParts(L)
	local list, n = {}, { stair = 0, lion = 0, box = 0, rail = 0 }
	local vis, col = L.Visual, L.Collision
	for _, d in ipairs(L:GetDescendants()) do -- (they sit in Visual.StairS or, for the far view, in FarVisible)
		if d:IsA("MeshPart") and string.match(d.Name, "^SHW_StairS_") then n.stair += 1 table.insert(list, d) end
	end
	for _, d in ipairs(vis:GetDescendants()) do
		if d:IsA("MeshPart") and string.match(d.Name, "^SHW_Chinthe_") then
			for _, p in ipairs(LIONS) do
				if flat(d.Position, p) < 14 then n.lion += 1 table.insert(list, d) break end
			end
		end
	end
	for _, d in ipairs(col:GetDescendants()) do
		if d:IsA("BasePart") then
			local lion = false
			for _, p in ipairs(LIONS) do if flat(d.Position, p) < 8 and d.Size.Y > 15 and d.Size.Y < 30 then lion = true end end
			local r = d.Position - FOOT
			local e, f = r:Dot(E) / 3, r:Dot(OUT) / 3
			local thin = math.min(d.Size.X, d.Size.Z) < 2 and d.Size.Y > 6
			if lion then n.box += 1 table.insert(list, d)
			elseif thin and math.abs(e) > 5.5 and math.abs(e) < 7.5 and f > -12 and f < 6 then n.rail += 1 table.insert(list, d) end
		end
	end
	return list, n
end

local function dress(d, k)
	for _, x in ipairs(d:GetChildren()) do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local l = LOOK[k]
	d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
	d.CollisionFidelity = Enum.CollisionFidelity.Box
	d.RenderFidelity = (l == GOLD or l == CARD) and Enum.RenderFidelity.Precise or Enum.RenderFidelity.Automatic
	d.Material, d.Color, d.CastShadow, d.DoubleSided = Enum.Material.SmoothPlastic, C(255, 255, 255), l ~= CARD, l == CARD
	if not l then d.TextureID = url("main") return end
	d.TextureID = ""
	local s = Instance.new("SurfaceAppearance")
	s.ColorMap = url(l.c)
	if l.n then s.NormalMap, s.RoughnessMap, s.MetalnessMap = url(l.n), url(l.r), url(l.m) end
	if l.clear then s.AlphaMode = Enum.AlphaMode.Transparency end
	s.EmissiveMaskContent = Content.fromUri(url(l.e))
	s.EmissiveStrength, s.EmissiveTint = 0, C(255, 206, 128)
	s.Parent = d
	d:SetAttribute("Glow", l.glow) -- with the tag: seen all day, shines with the street lamps
	CS:AddTag(d, "FacadeNight")
end

-- run this first: everything that is not Shwedagon's own but stands where the gate goes (a kit house and its garden wall are expected, see HANDOVER)
function M.look()
	local out, own = {}, workspace.Yangon1to1.Landmarks.Shwedagon
	for _, r in ipairs({ { 0, 1, 10.4, 11 }, { 0, -106, 9.4, 94 } }) do
		local at = FOOT + (E * r[1] + OUT * r[2] + V(0, 8, 0)) * 3
		for _, d in ipairs(workspace:GetPartBoundsInBox(CFrame.lookAt(at, at + OUT), V(r[3], 30, r[4]) * 6)) do
			if d.Name ~= "Terrain" and not d:IsDescendantOf(own) and #out < 60 then
				table.insert(out, ("%s  at %.0f, %.0f, %.0f  size %.0f x %.0f x %.0f"):format(d:GetFullName(), d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z))
			end
		end
	end
	return #out == 0 and "nothing in the way" or table.concat(out, "\n")
end

function M.go(newId)
	for k, id in pairs(PIC) do if id == 0 then return "STOP: picture " .. k .. " has no id yet" end end
	local L = workspace.Yangon1to1.Landmarks.Shwedagon
	if SS:FindFirstChild("ShwedagonOld30") or L:FindFirstChild("South30") then return "STOP: already in, undo() first" end
	local list, n = oldParts(L)
	local found = ("old stair %d of 8 meshes, big lions %d of 8 meshes, lion boxes %d of 2, side rails %d"):format(n.stair, n.lion, n.box, n.rail)
	if n.stair ~= 8 or n.lion ~= 8 or n.box ~= 2 then return "STOP, nothing changed: " .. found end
	local a = IS:LoadAsset(newId)
	local got, m = {}, Instance.new("Model")
	for _, d in ipairs(a:GetDescendants()) do
		local k = d:IsA("MeshPart") and string.match(d.Name, "^SG30_(%u+)")
		if k and NEW[k] then got[k] = d end
	end
	if got.LION then got.LION2 = got.LION:Clone() end
	for k in pairs(NEW) do if not got[k] then a:Destroy() return "STOP, nothing changed: not in the model: " .. k end end
	m.Name = "South30"
	for k, d in pairs(got) do
		local e = NEW[k]
		dress(d, k)
		d.Name, d.Size, d.CFrame = k, V(e[4], e[5], e[6]), CFrame.new(e[1], e[2], e[3])
		d.Parent = m
	end
	a:Destroy()
	for _, b in ipairs(BOX) do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Transparency, p.CastShadow, p.CanTouch = "Solid", true, 1, false, false
		local at = FOOT + (E * b[1] + OUT * b[2] + V(0, b[3], 0)) * 3
		p.Size, p.CFrame = V(b[4], b[5], b[6]) * 6, CFrame.lookAt(at, at - (OUT + E * math.tan(math.rad(-(b[8] or 0))))) * CFrame.Angles(math.rad(b[7] or 0), 0, 0)
		p.Parent = m
	end
	m.ModelStreamingMode = L:IsA("Model") and L.ModelStreamingMode or Enum.ModelStreamingMode.Default
	local store = Instance.new("Folder")
	store.Name, store.Parent = "ShwedagonOld30", SS
	for _, d in ipairs(list) do away(d, store) end
	m.Parent = L
	return "in; moved away: " .. found
end

-- a second step, on its own: clones the game's textured tree (give the template); row 1 = the 44 nearest the gate
function M.trees(template, onlyNear)
	local L = workspace.Yangon1to1.Landmarks.Shwedagon
	if L:FindFirstChild("Trees30") then return "trees are in already" end
	local g = Instance.new("Model")
	g.Name = "Trees30"
	for i, t in ipairs(TREES) do
		if onlyNear and i > 44 then break end
		local c = template:Clone()
		if c:IsA("Model") then c:ScaleTo(c:GetScale() * t[4]) else c.Size *= t[4] end
		local size = c:IsA("Model") and c:GetExtentsSize() or c.Size
		c:PivotTo(CFrame.new(t[1], t[2] + size.Y / 2, t[3]) * CFrame.Angles(0, math.rad(t[6]), 0))
		if c:IsA("Model") then local b, s = c:GetBoundingBox() c:PivotTo(c:GetPivot() + V(0, t[2] - (b.Position.Y - s.Y / 2), 0)) end
		c.Parent = g
	end
	g.Parent = L
	return #g:GetChildren() .. " trees"
end

function M.undo()
	local L, store, n = workspace.Yangon1to1.Landmarks.Shwedagon, SS:FindFirstChild("ShwedagonOld30"), 0
	if not store then return "nothing to undo" end
	for _, f in ipairs(store:GetChildren()) do
		local was = f:FindFirstChild("Was")
		if not (was and was.Value) then return "STOP: " .. f.Name .. " has no old place" end
	end
	for _, f in ipairs(store:GetChildren()) do
		for _, d in ipairs(f:GetChildren()) do if d.Name ~= "Was" then d.Parent, n = f.Was.Value, n + 1 end end
	end
	store:Destroy()
	for _, k in ipairs({ "South30", "Trees30" }) do local x = L:FindFirstChild(k) if x then x:Destroy() end end
	return n .. " old things back, new gate out"
end

return M
