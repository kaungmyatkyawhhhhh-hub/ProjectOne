--[[
	TrafficBodies (client)
	Traffic cars from ReplicatedStorage.TrafficModels (owner, 2026-11-01: the "Low Poly cars pack"
	by matisosanimation, CC BY 4.0, split by tools/split_cars.py and brought in with Import 3D).
	Each model is Traffic_<type><n>: a Body plus FL / FR / RL / RR wheels. Import 3D renames them
	"Body2_Node", "FL2_Node" ... (a model of mesh parts each) and turns the car round: its front is
	+Z, its left +X. The first time a model is used it is scaled to its real length
	(Config.Traffic.ModelLengths, by type letter) and given what Traffic expects: an anchored
	"Chassis" root (the hitbox), Wheel_* Motor6Ds on the root (lights at night: TrafficLamps, 29 Dec), and
	Length / Width / Height attributes. Every car after that is a clone of the ready one.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local TrafficMix = require(Shared:WaitForChild("TrafficMix"))
local Plates = require(Shared:WaitForChild("Plates"))
local PlateSpots = require(Shared:WaitForChild("PlateSpots"))
local Cars = require(Shared:WaitForChild("Cars"))
local CarFinish = require(script.Parent:WaitForChild("CarFinish"))
-- the number plate's third line for the street cars nobody can buy
local PLATE_NAMES = { probox = "Apex Proline", hiace = "Apex Longvan", carry = "Sompact Carrier", ybs = "Kingline City Bus" }

local TrafficBodies = {}

local WHEELS = { "FL", "FR", "RL", "RR" }
local UNTEXTURED = Color3.fromRGB(26, 26, 28)
local GLASS, GLASS_DARK = Color3.fromRGB(30, 34, 40), Color3.fromRGB(12, 14, 16) -- (tools/yangon/TrafficFix31 and the import gave every window the first one)

local ready: { [Model]: Model } = {}

-- "FL2_Node" -> "FL", "Body29" -> "Body"
local function key(name: string): string
	return string.match(name, "^(%a+)%d*_Node$") or string.match(name, "^(%a+)%d*$") or name
end

local function partOf(m: Instance, k: string): Instance?
	for _, c in m:GetChildren() do
		if key(c.Name) == k then
			return c
		end
	end
	return nil
end

local function folder(): Instance?
	return ReplicatedStorage:FindFirstChild("TrafficModels")
end

local function templates(): { Model }
	local out = {}
	local f = folder()
	if f then
		for _, m in f:GetChildren() do
			-- (20 Nov 2026) no copies of put-away old-model cars: TrafficMix.spawns (moving and parked cars)
			if m:IsA("Model") and partOf(m, "Body") and TrafficMix.spawns(m.Name) then
				table.insert(out, m)
			end
		end
	end
	return out
end

function TrafficBodies.available(): boolean
	return #templates() > 0
end

local function partsOf(inst: Instance): { BasePart }
	local out = {}
	if inst:IsA("BasePart") then
		table.insert(out, inst)
	end
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, d)
		end
	end
	return out
end

local function centreOf(parts: { BasePart }): Vector3
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in parts do
		local h = p.Size / 2
		for _, c in { Vector3.new(-1, -1, -1), Vector3.new(1, 1, 1) } do
			local w = p.CFrame:PointToWorldSpace(h * c)
			lo, hi = lo:Min(w), hi:Max(w)
		end
	end
	return (lo + hi) / 2
end

-- the world box size round the parts (a wheel's height = its diameter: Traffic spins it at the real speed)
local function sizeOf(parts: { BasePart }): Vector3
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in parts do
		local c, h = p.Position, p.CFrame:VectorToWorldSpace(p.Size / 2)
		local e = Vector3.new(math.abs(h.X), math.abs(h.Y), math.abs(h.Z))
		lo, hi = lo:Min(c - e), hi:Max(c + e)
	end
	return hi - lo
end

local function weld(a: BasePart, b: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = b
end

-- (2026-11-19) where the rear Myanmar plate goes: our own street cars say it themselves (PlateK / PlateIn, shares of the
-- height and the length), the others have the player car's measured row (27 Dec, PlateSpots; before that a ray looked for a
-- place and stopped at the parts' boxes). The plate itself comes per car, with its number (buildFrom)
local function rearPlate(m: Model, cf: CFrame, box: Vector3)
	local e = TrafficMix.byName[m.Name]
	local row = e and PlateSpots.of(e.id)
	local rear = row and row.rear
	local k, inset = m:GetAttribute("PlateK"), m:GetAttribute("PlateIn")
	if not k and not rear then
		return
	end
	local up = if k then box.Y * k else rear[1] * box.Z
	local t = if k then 0 else math.rad(rear[3])
	local n = Vector3.new(0, math.sin(t), -math.cos(t)) -- (these cars' tails look along -Z)
	local pos = cf.Position + Vector3.new(0, up - box.Y / 2, box.Z * ((if k then inset else rear[2]) - 0.5)) + n * (0.01 + Plates.DEEP)
	local at = Instance.new("Part")
	at.Name = "PlateAt"
	at.Size = Vector3.new(0.2, 0.2, 0.2)
	at.Transparency = 1
	at.CFrame = CFrame.lookAt(pos, pos + n)
	if not k and rear[4] / rear[5] > 1.7 and rear[4] / rear[5] < 2.8 then
		at:SetAttribute("Size", Vector2.new(rear[4], rear[5]) * box.Z * 1.03) -- (covers the model's own blank plate)
	end
	at.Parent = m
end

local function prepare(template: Model): Model
	local m = template:Clone()
	m:PivotTo(CFrame.new())
	local kind = string.match(m.Name, "_(%a)") or "A"
	-- (2026-11-19) the Yangon set: each car at its own real length (TrafficMix), the old pack by type letter
	local entry = TrafficMix.byName[template.Name]
	local target = if entry then entry.len else Config.Traffic.ModelLengths[kind] or 13
	local keepColors = template:GetAttribute("KeepColors") == true
	local _, size = m:GetBoundingBox()
	m:ScaleTo(m:GetScale() * target / math.max(size.Z, 0.1))
	local cf, box = m:GetBoundingBox()
	rearPlate(m, cf, box)
	m.Parent = nil
	cf = CFrame.new(cf.Position) * CFrame.Angles(0, math.pi, 0) -- the root's front (-Z) is the car's +Z

	local root = Instance.new("Part")
	root.Name = "Chassis"
	root.Size = Vector3.new(box.X - 0.1, box.Y - 0.05, box.Z - 0.1)
	root.CFrame = cf
	root.Transparency = 1
	root.CanCollide = true
	root.CanQuery = true
	root.CanTouch = true
	root.Anchored = true
	root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1)
	root.Parent = m
	m.PrimaryPart = root

	local wheelParts: { [BasePart]: boolean } = {}
	local hubY, hubs, wheelR = 0, 0, 0
	for _, name in WHEELS do
		local w = partOf(m, name)
		local parts = if w then partsOf(w) else {}
		if #parts > 0 then
			local main = parts[1]
			for i = 2, #parts do
				weld(main, parts[i])
			end
			local hub = CFrame.new(centreOf(parts)) * cf.Rotation
			local motor = Instance.new("Motor6D")
			motor.Name = "Wheel_" .. name
			motor.Part0 = root
			motor.Part1 = main
			motor.C0 = cf:ToObjectSpace(hub)
			motor.C1 = main.CFrame:ToObjectSpace(hub)
			motor.Parent = root
			for _, p in parts do
				wheelParts[p] = true
			end
			hubY += motor.C0.Position.Y
			hubs += 1
			wheelR += math.max(sizeOf(parts).Y, 0.4) / 2
		end
	end
	-- (27 Nov, owner: "none of our good car physics") the body hangs on its own Motor6D (BodyTilt) at the wheel hubs'
	-- height, so Traffic can roll and pitch it on the chassis while the wheels stay on the road
	local pivot = cf * CFrame.new(0, if hubs > 0 then hubY / hubs else -box.Y * 0.25, 0)
	local body = Instance.new("Part")
	body.Name = "BodyRoot"
	body.Size = Vector3.new(0.2, 0.2, 0.2)
	body.Transparency = 1
	body.CFrame = pivot
	body.Parent = m
	local tilt = Instance.new("Motor6D")
	tilt.Name = "BodyTilt"
	tilt.Part0 = root
	tilt.Part1 = body
	tilt.C0 = cf:ToObjectSpace(pivot)
	tilt.Parent = root
	for _, p in partsOf(m) do
		if p ~= root then
			p.Anchored = false
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			-- Import 3D drops the plain colours: the untextured pieces (tyres, trim, glass) are near-black
			if p:IsA("MeshPart") and p.TextureID == "" and not keepColors then
				p.Color = UNTEXTURED
			end
			-- (31 Dec, judge: "toys with flat black windows") the window colour of these models was dull plastic: now real glass, dark
			if p.Color == GLASS and p.Material == Enum.Material.SmoothPlastic and not wheelParts[p] then
				p.MaterialVariant = "CL_GlassGloss"
				p.Color = GLASS_DARK
			end
			-- (27 Nov, owner: "car paint need to be more glossy ... traffic cars too") the players' clear coat: one shared
			-- MaterialVariant (CarFinish's gloss), so it costs nothing per car
			if p:GetAttribute("TrafficPaint") then
				p.Material = Enum.Material.SmoothPlastic
				p.MaterialVariant = "CL_PaintGloss"
				p.Reflectance = 0
			end
			if not wheelParts[p] and p ~= body then
				weld(body, p)
			end
		end
	end
	-- (27 Nov, owner: "traffic will have shadows that are light in fps") the car's big solid pieces cast the shadow
	-- (the bodies are cut into many paint pieces: each one at least 15% of the biggest, at most 10); wheels, small trim
	-- and glass stay off
	local solids = {}
	for _, p in partsOf(m) do
		if p ~= root and p ~= body and not wheelParts[p] and p.Transparency < 0.3 then
			table.insert(solids, p)
		end
	end
	table.sort(solids, function(a, b)
		return a.Size.X * a.Size.Y * a.Size.Z > b.Size.X * b.Size.Y * b.Size.Z
	end)
	for i = 1, math.min(10, #solids) do
		local v = solids[i].Size
		local v1 = solids[1].Size
		if v.X * v.Y * v.Z >= 0.15 * v1.X * v1.Y * v1.Z then
			solids[i].CastShadow = true
		end
	end
	-- (26 Dec) the soft dark patch under the car, the same as under your own: phones draw no real shadows
	CarFinish.footShadow(root, root.CFrame:PointToObjectSpace((cf * CFrame.new(0, -box.Y / 2, 0)).Position), box)
	-- (26 Dec) every Probox is a Yangon taxi: yellow band and black door plate (tools/taxi_band.py). One see-through
	-- piece as wide as the car, a picture on each side
	if entry and entry.id == "probox" then
		local band = Instance.new("Part")
		band.Name = "TaxiBand"
		band.Size = Vector3.new(5.24, 0.82, 7.7)
		band.CFrame = cf * CFrame.new(0, -0.7, 1.05)
		band.Transparency = 1
		band.CanCollide = false
		band.CanQuery = false
		band.CanTouch = false
		band.CastShadow = false
		band.Massless = true
		band.Parent = m
		for face, id in { Left = "rbxassetid://137326033485262", Right = "rbxassetid://121283615961397" } do
			local d = Instance.new("Decal")
			d.Face = (Enum.NormalId :: any)[face]
			d.Texture = id
			d.Parent = band
		end
		weld(body, band)
	end
	-- (no brake-light strips here: TrafficLamps does the lights since 29 Dec)
	m:SetAttribute("Length", box.Z)
	m:SetAttribute("Width", box.X)
	m:SetAttribute("Height", box.Y)
	m:SetAttribute("WheelR", if hubs > 0 then wheelR / hubs else 1.1)
	m:SetAttribute("TrafficBody", m.Name)
	if entry then
		m:SetAttribute("TrafficId", entry.id)
		if entry.rare then
			-- the hook for a later chase bonus (17 Nov design): rare NPC supercars carry RareTraffic = their cap group
			m:SetAttribute("RareTraffic", entry.rare)
			m:SetAttribute("RacerMph", entry.mph and entry.mph * (TrafficMix.TrimSpeed[entry.trim or "BASE"] or 1))
			m:SetAttribute("RareTrim", entry.trim)
		end
	end
	return m
end

local function buildFrom(list: { Model }, rng: Random, pick: Model?): Model?
	if #list == 0 and not pick then
		return nil
	end
	local template = pick or list[rng:NextInteger(1, #list)]
	local done = ready[template]
	if not done then
		local ok, result = pcall(prepare, template)
		if not ok then
			warn("[CityLegends] Traffic model " .. template.Name .. " failed:", result)
			return nil
		end
		done = result
		ready[template] = done
	end
	local car = done:Clone()
	-- (2026-11-19) its number plate: private black; a Probox has the taxi sign on its roof, so always red; a share of the others too
	local spot = car:FindFirstChild("PlateAt")
	local bodyRoot = car:FindFirstChild("BodyRoot")
	if spot and bodyRoot then
		local e = TrafficMix.byName[template.Name]
		local taxi = e ~= nil and not e.rare and rng:NextNumber() < (if e.id == "probox" then 1 else 0.12)
		Plates.mount({
			root = bodyRoot,
			parent = car,
			cf = spot.CFrame,
			size = spot:GetAttribute("Size"),
			text = if taxi then Plates.taxi(rng) else Plates.roll(rng),
			kind = if taxi then "taxi" else "private",
			drawn = true,
			-- (owner, 27 Dec: "it depends on the year too") one private car in five still has its plate of before 2021
			car = if e and (taxi or e.rare or rng:NextNumber() > 0.2) then string.upper(PLATE_NAMES[e.id] or (Cars.get(e.id) or { Name = "" }).Name) else "",
		})
		spot:Destroy()
	end
	-- livery: the parts marked TrafficPaint take one of the car's colours (TrafficMix)
	local entry = TrafficMix.byName[template.Name]
	if entry and #entry.paint > 0 then
		local color = entry.paint[rng:NextInteger(1, #entry.paint)]
		for _, d in car:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("TrafficPaint") then
				d.Color = color
			end
		end
	end
	return car
end

-- a new traffic car (nil when there are no TrafficModels). With the Yangon set in the place the car comes from
-- TrafficMix.pick: `counts` = live cars per rare group, `main` = the spot is on a main road
function TrafficBodies.build(rng: Random, counts: { [string]: number }?, main: boolean?): Model?
	local all = templates()
	local have, byName = {}, {}
	for _, m in all do
		if TrafficMix.byName[m.Name] then
			have[m.Name] = true
			byName[m.Name] = m
		end
	end
	if next(have) then
		local name = TrafficMix.pick(rng, have, counts or {}, main == true)
		return if name then buildFrom({}, rng, byName[name]) else nil
	end
	return buildFrom(all, rng)
end

-- (26 Dec 2026) one model by its name (the cash truck: client/TruckClient)
function TrafficBodies.buildNamed(name: string, rng: Random): Model?
	for _, m in templates() do
		if m.Name == name then
			return buildFrom({}, rng, m)
		end
	end
	return nil
end

-- (2026-11-14, YangonStreetLife's parked cars) a car of one type letter (Config.Traffic.ModelLengths: A hatch,
-- B people carrier, C small van, D minibus, E saloon, F pickup); any type when the place has none of that one
function TrafficBodies.buildType(kind: string, rng: Random): Model?
	local all = {}
	for _, m in templates() do
		local e = TrafficMix.byName[m.Name]
		if kind == "T" and e and e.id == "probox" then -- (a taxi that waits at the rank)
			return buildFrom({ m }, rng)
		end
		if not (e and (e.rare or e.main)) then -- (no parked supercars or buses)
			table.insert(all, m)
		end
	end
	local list = {}
	for _, m in all do
		if (string.match(m.Name, "_(%a)") or "A") == kind then
			table.insert(list, m)
		end
	end
	return buildFrom(if #list > 0 then list else all, rng)
end

return TrafficBodies
