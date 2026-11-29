--!strict
--[[
	LandmarkLook (Studio; 2026-11-29): the look helpers shared by the landmark tools, in world coordinates.
	Owner on the first Novotel: "they dont look good, make them look a million times better with textures and stuffs".
	Rule since then: no flat-colour wall (a tile in whole bays), no box prop (a mesh from a kit), cars and plants
	where they stand. tools/yangon/Novotel.luau carries its own copy of these (it was first); Sedona and The Central
	use this module.

	local L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone())
	L.part(parent, name, size, cf, color, material, props)        an anchored Part
	L.box(parent, name, x0, x1, y0, y1, z0, z1, color, mat, props)  an axis-aligned box
	L.tex(part, id, su, sv, faces, color, exact)                  tile a texture on faces, in whole tiles unless exact
	L.skin(parent, name, p, q, y0, y1, out, id, su, sv, opts)     a thin textured wall panel from p to q (Vector2 x,z),
	                                                              `out` studs outside the line (left of p->q when
	                                                              opts.left, else right), texture on the outer face
	L.pyramid(parent, name, cx, y, cz, yaw, w, d, h, color, mat)  a hip roof of four corner wedges over a w x d base
	L.prop(parent, kit, name, cf, scale, opts)                    a kit mesh standing on cf (its box bottom on cf.Position,
	                                                              +Z of its box toward cf.LookVector reversed: see FRONT)
	L.green(parent, kit, name, x, y, z, yaw, scale)               a plant from the map's kits
	L.car(parent, name, x, y, z, yaw)                             a parked traffic model
	L.text(part, face, str, color, pps, font, light)              a SurfaceGui label
	L.count()                                                     parts made since the module was required
]]
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MaterialService = game:GetService("MaterialService")

local L = {}
local count = 0
L.NOHIT = { CanCollide = false, CanQuery = false, CanTouch = false }
L.SIDES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }
-- which way each generated piece faces inside its own box ("x": +X is the front, "z": +Z, "-z": -Z)
L.FRONT = { Chair = "x", ChairTeal = "x", Sofa = "z", Desk = "z", Lounger = "z", Hoop = "-z", LoungerTeak = "z" } :: { [string]: string }

function L.count(): number
	return count
end
function L.variant(name: string): string
	return if MaterialService:FindFirstChild(name, true) then name else ""
end
function L.deco(t: { [string]: any }?): { [string]: any }
	local o = table.clone(L.NOHIT)
	for k, v in t or {} do
		o[k] = v
	end
	return o
end
function L.part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, props: { [string]: any }?, class: string?): BasePart
	local p = Instance.new(class or "Part") :: BasePart
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = size.X * size.Y * size.Z > 4000
	for k, v in props or {} do
		(p :: any)[k] = v
	end
	p.Parent = parent
	count += 1
	return p
end
function L.box(parent: Instance, name: string, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?): BasePart
	return L.part(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0), CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), color, mat, props)
end
function L.cyl(parent: Instance, name: string, x: number, z: number, y0: number, y1: number, d: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?): BasePart
	local o = props or {}
	o.Shape = Enum.PartType.Cylinder
	return L.part(parent, name, Vector3.new(y1 - y0, d, d), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.pi / 2), color, mat, o)
end
function L.folder(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
function L.tex(p: BasePart, id: string, su: number, sv: number, faces: { Enum.NormalId }?, color: Color3?, exact: boolean?)
	for _, face in faces or L.SIDES do
		local w = if face == Enum.NormalId.Left or face == Enum.NormalId.Right then p.Size.Z else p.Size.X
		local h = if face == Enum.NormalId.Top or face == Enum.NormalId.Bottom then p.Size.Z else p.Size.Y
		local t = Instance.new("Texture")
		t.Texture = id
		t.Face = face
		t.StudsPerTileU = if exact then su else w / math.max(1, math.round(w / su))
		t.StudsPerTileV = if exact then sv else h / math.max(1, math.round(h / sv))
		if color then
			t.Color3 = color
		end
		t.Parent = p
	end
end
-- a wall panel from p to q; its Front face looks outward
function L.skin(parent: Instance, name: string, p: Vector2, q: Vector2, y0: number, y1: number, out: number, id: string?, su: number, sv: number, opts: { [string]: any }?): BasePart
	local o = opts or {}
	local dir = (q - p)
	local len = dir.Magnitude
	local u = dir / len
	local n = if o.left then Vector2.new(-u.Y, u.X) else Vector2.new(u.Y, -u.X) -- outward normal in (x, z)
	local thick = o.thick or 0.3
	local ext = o.extend or 0
	local mid = (p + q) / 2 + n * (out + thick / 2)
	local pos = Vector3.new(mid.X, (y0 + y1) / 2, mid.Y)
	local cf = CFrame.lookAt(pos, pos + Vector3.new(n.X, 0, n.Y))
	local part = L.part(parent, name, Vector3.new(len + ext * 2, y1 - y0, thick), cf, o.color or Color3.fromRGB(240, 238, 228), o.material or Enum.Material.SmoothPlastic, o.props or L.deco())
	if id then
		L.tex(part, id, su, sv, { Enum.NormalId.Front }, o.tint, o.exact)
	end
	return part
end
-- a hip (pyramid) roof: four CornerWedgeParts meeting at the apex over the middle of a w x d base at height y
function L.pyramid(parent: Instance, name: string, cx: number, y: number, cz: number, yaw: number, w: number, d: number, h: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?): Model
	local m = L.folder(parent, name)
	local base = CFrame.new(cx, y, cz) * CFrame.Angles(0, math.rad(yaw), 0)
	-- a CornerWedgePart's tall corner is at (+X, +Y, -Z); four of them turned by 0, 90, 180, 270 share that corner at the apex
	for k = 0, 3 do
		local sx, sz = if k % 2 == 0 then w / 2 else d / 2, if k % 2 == 0 then d / 2 else w / 2
		local rot = CFrame.Angles(0, math.rad(k * 90), 0)
		local cf = base * rot * CFrame.new(-sx / 2, h / 2, sz / 2)
		L.part(m, "Hip", Vector3.new(sx, h, sz), cf, color, mat or Enum.Material.Slate, props or L.deco({ CastShadow = true }), "CornerWedgePart")
	end
	return m
end
local function finish(m: Model, collide: boolean, shadow: boolean)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = collide
			d.CanTouch = false
			d.CastShadow = shadow
			count += 1
		elseif d:IsA("LuaSourceContainer") or d:IsA("ObjectValue") then
			d:Destroy()
		end
	end
	for _, d in m:GetDescendants() do
		for _, tag in CollectionService:GetTags(d) do
			CollectionService:RemoveTag(d, tag)
		end
	end
	for _, tag in CollectionService:GetTags(m) do
		CollectionService:RemoveTag(m, tag)
	end
end
-- stand a model's bounding box on `pos`, turned `yaw` degrees about Y (hang: its top on pos)
function L.place(m: Model, pos: Vector3, yaw: number, hang: boolean?)
	local cf, size = m:GetBoundingBox()
	local yc = if hang then pos.Y - size.Y / 2 else pos.Y + size.Y / 2
	m:PivotTo(CFrame.new(pos.X, yc, pos.Z) * CFrame.Angles(0, math.rad(yaw), 0) * cf:ToObjectSpace(m:GetPivot()))
end
-- a generated mesh from a ServerStorage kit folder, its front toward the direction (dx, dz)
function L.prop(parent: Instance, kit: string, name: string, pos: Vector3, dx: number, dz: number, scale: number?, opts: { [string]: any }?): Model?
	local nk = ServerStorage:FindFirstChild(kit)
	local src = nk and nk:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return nil
	end
	local o = opts or {}
	local m = src:Clone()
	if scale and scale ~= 1 then
		m:ScaleTo(scale)
	end
	local f = L.FRONT[name] or "z"
	local yaw = if f == "x" then math.atan2(-dz, dx) elseif f == "-z" then math.atan2(-dx, -dz) else math.atan2(dx, dz)
	L.place(m, pos, math.deg(yaw), o.hang)
	finish(m, o.collide ~= false, o.shadow == true)
	m.Parent = parent
	return m
end
function L.green(parent: Instance, kit: Instance?, name: string, pos: Vector3, yaw: number, scale: number?): Model?
	local src = kit and kit:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return nil
	end
	local m = src:Clone()
	if scale and scale ~= 1 then
		m:ScaleTo(scale)
	end
	L.place(m, pos, yaw)
	finish(m, false, name == "ToddyPalm" or name == "FANPALM" or name == "BANKTREE")
	m.Parent = parent
	return m
end
function L.palm(parent: Instance, pos: Vector3, yaw: number, scale: number?): Model?
	return L.green(parent, ReplicatedStorage:FindFirstChild("RoadsideKit"), "ToddyPalm", pos, yaw, scale)
end
function L.fan(parent: Instance, pos: Vector3, yaw: number, scale: number?): Model?
	return L.green(parent, ServerStorage:FindFirstChild("GreenEdgeKit"), "FANPALM", pos, yaw, scale)
end
function L.shrub(parent: Instance, pos: Vector3, i: number, scale: number?): Model?
	return L.green(parent, ReplicatedStorage:FindFirstChild("MedianKit"), if i % 4 == 3 then "Low" else "Shrub", pos, i * 67, scale or 1.15)
end
L.EVERYDAY = { "Traffic_A_suzaki_swift", "Traffic_E_toyoka_belta", "Traffic_A_probox", "Traffic_E_toyoka_camri", "Traffic_F_toyoka_lc200", "Traffic_E_byt_seal", "Traffic_B_toyoka_alfard", "Traffic_E_toyoka_crown", "Traffic_F_toyoka_lc300", "Traffic_C_hiace" }
-- a parked car: one of the map's own traffic models, standing still, turned `yaw` degrees
function L.car(parent: Instance, name: string, pos: Vector3, yaw: number)
	local tm = ReplicatedStorage:FindFirstChild("TrafficModels")
	local src = tm and tm:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return
	end
	local m = src:Clone()
	local _, s0 = m:GetBoundingBox()
	if s0.Z < 10 then
		m:ScaleTo(3.75) -- (some templates are kept at 1 stud = 1 m)
	end
	L.place(m, pos, yaw)
	finish(m, true, false)
	m.Name = "ParkedCar"
	m.Parent = parent
end
function L.text(p: BasePart, face: Enum.NormalId, str: string, color: Color3, pps: number?, font: Enum.Font?, light: number?)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps or 20
	g.LightInfluence = light or 0.4
	g.MaxDistance = 800
	g.Parent = p
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextColor3 = color
	t.Font = font or Enum.Font.GothamMedium
	t.TextScaled = true
	t.Text = str
	t.Parent = g
end
function L.lamp(p: BasePart, range: number, bright: number, color: Color3?)
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Shadows = range, bright, range > 40
	l.Color = color or Color3.fromRGB(255, 226, 170)
	l.Parent = p
end
-- the ground (anything that can be hit) under a point, ignoring `ignore`
function L.groundY(x: number, z: number, from: number, ignore: { Instance }?): number?
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ignore or {}
	local r = workspace:Raycast(Vector3.new(x, from, z), Vector3.new(0, -400, 0), rp)
	return r and r.Position.Y
end

-- a flat triangle a-b-c (world points) as two WedgeParts, `thick` studs thick below the surface
function L.tri(parent: Instance, name: string, a: Vector3, b: Vector3, c: Vector3, thick: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	if height < 0.05 then
		return
	end
	local off = right * (if right.Y > 0 then -thick / 2 else thick / 2) -- keep the top face on the surface
	for _, w in { { (a + b) / 2, right, back, math.abs(ab:Dot(back)) }, { (a + c) / 2, -right, -back, math.abs(ac:Dot(back)) } } do
		if w[4] > 0.05 then
			L.part(parent, name, Vector3.new(thick, height, w[4]), CFrame.fromMatrix(w[1] + off, w[2], up, w[3]), color, mat, props, "WedgePart")
		end
	end
end
-- fill a simple polygon (world x, z pairs; either way round) with triangles; y(x, z) gives the surface height
function L.fill(parent: Instance, name: string, pts: { { number } }, y: (number, number) -> number, thick: number, color: Color3, mat: Enum.Material?, props: { [string]: any }?): number
	local P = {} :: { Vector2 }
	for _, p in pts do
		table.insert(P, Vector2.new(p[1], p[2]))
	end
	local area = 0
	for i = 1, #P do
		local a, b = P[i], P[i % #P + 1]
		area += a.X * b.Y - b.X * a.Y
	end
	if area < 0 then -- make it turn one way
		local R = {}
		for i = #P, 1, -1 do
			table.insert(R, P[i])
		end
		P = R
	end
	local function cross(o: Vector2, a: Vector2, b: Vector2): number
		return (a.X - o.X) * (b.Y - o.Y) - (a.Y - o.Y) * (b.X - o.X)
	end
	local function inTri(p: Vector2, a: Vector2, b: Vector2, c: Vector2): boolean
		local d1, d2, d3 = cross(a, b, p), cross(b, c, p), cross(c, a, p)
		return (d1 > 0 and d2 > 0 and d3 > 0)
	end
	local n = 0
	local guard = 0
	while #P > 3 and guard < 2000 do
		guard += 1
		local cut = false
		for i = 1, #P do
			local a, b, c = P[(i - 2) % #P + 1], P[i], P[i % #P + 1]
			if cross(a, b, c) > 1e-6 then
				local ear = true
				for _, q in P do
					if q ~= a and q ~= b and q ~= c and inTri(q, a, b, c) then
						ear = false
						break
					end
				end
				if ear then
					L.tri(parent, name, Vector3.new(a.X, y(a.X, a.Y), a.Y), Vector3.new(b.X, y(b.X, b.Y), b.Y), Vector3.new(c.X, y(c.X, c.Y), c.Y), thick, color, mat, props)
					table.remove(P, i)
					n += 1
					cut = true
					break
				end
			elseif math.abs(cross(a, b, c)) <= 1e-6 then
				table.remove(P, i) -- a straight corner
				cut = true
				break
			end
		end
		if not cut then
			break
		end
	end
	if #P == 3 then
		L.tri(parent, name, Vector3.new(P[1].X, y(P[1].X, P[1].Y), P[1].Y), Vector3.new(P[2].X, y(P[2].X, P[2].Y), P[2].Y), Vector3.new(P[3].X, y(P[3].X, P[3].Y), P[3].Y), thick, color, mat, props)
		n += 1
	end
	return n
end
-- is (x, z) inside the polygon
function L.inside(pts: { { number } }, x: number, z: number): boolean
	local inside = false
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then
			inside = not inside
		end
	end
	return inside
end

return L
