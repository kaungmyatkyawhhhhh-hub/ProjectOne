--[[
	LivingPuddles (26 Dec 2026), item "puddles" of LivingMap: rain leaves puddles at the kerb by the street lamps. They grow
	in a minute of rain and are gone 8 minutes after it (L.wet). A wheel of your car through one throws water to the side, a
	step a few drops. Always the same spots: a lamp's place decides if it has one, how big and how it lies.
	The shape is made here once (a flat pane of 16 triangles with a rough edge): it needs no upload. See-through, so up to 8 draws. Grip is not changed.
]]

local AssetService = game:GetService("AssetService")

local Puddles = { id = "puddles", ready = false }

local COUNT, COUNT_LOW = 8, 4
local RANGE, BACK = 140, 50 -- studs: ahead, and behind you
local LIFT = 0.12 -- over the road: its paint is at 0.08, the lamps' pools and streaks (LampPools) from 0.16 on
local SHOW = 0.12 -- so wet it must be
local GROW = 1.5 -- s: a new one opens, it does not pop up
local REST = 0.4 -- s between two splashes
local DROPS, DROPS_LOW, DROPS_FOOT = 16, 8, 4
local FULL = 51 -- studs/s (40 mph): the full splash

type Pool = { p: any, spot: any?, grow: number, w: number }
local pools: { Pool } = {}
local spots = setmetatable({}, { __mode = "k" }) :: any -- lamp -> its spot, or false
local splash: BasePart
local water: ParticleEmitter
local listT, nextAt, splashes, shownWet = 0, 0, 0, -1

-- a pane of radius 0.5 with a rough edge, facing up
local function shape(): any
	local em = AssetService:CreateEditableMesh()
	local up = em:AddNormal(Vector3.yAxis)
	local middle = em:AddVertex(Vector3.zero)
	local ring = {}
	local n = 16
	for i = 1, n do
		local a = i / n * 2 * math.pi
		local r = 0.41 + 0.05 * math.sin(a * 3 + 1) + 0.04 * math.sin(a * 5 + 2.2)
		ring[i] = em:AddVertex(Vector3.new(math.cos(a) * r, 0, math.sin(a) * r))
	end
	for i = 1, n do
		local face = em:AddTriangle(middle, ring[i % n + 1], ring[i])
		em:SetFaceNormals(face, { up, up, up })
	end
	-- (as plain mesh data: a living EditableMesh would take memory from the cars' skins)
	local result, data = AssetService:CreateDataModelContentAsync(Content.fromObject(em))
	assert(result == Enum.CreateContentResult.Success, tostring(result))
	local pane = AssetService:CreateMeshPartAsync(data)
	em:Destroy()
	return pane
end

function Puddles.start(L: any): boolean
	local ok, proto = pcall(shape)
	if not ok then
		warn("[LivingMap] no puddles: " .. tostring(proto))
		return false
	end
	proto.Material = Enum.Material.SmoothPlastic
	proto.Color = Color3.fromRGB(14, 16, 19) -- (27 Dec, seen at night: a grey one is lighter than the wet road, a flat sticker)
	proto.Transparency = 0.22
	proto.Reflectance = 0.25
	proto.Size = Vector3.new(4, 0.05, 6)
	for i = 1, COUNT do
		table.insert(pools, { p = L.part(if i == 1 then proto else proto:Clone(), "Puddle"), spot = nil, grow = 0, w = 0 })
	end
	splash = L.part(Instance.new("Part"), "PuddleSplash")
	splash.Transparency = 1
	splash.Size = Vector3.new(0.6, 0.2, 1.6)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate = 0
	e.EmissionDirection = Enum.NormalId.Front
	e.Lifetime = NumberRange.new(0.35, 0.7)
	e.SpreadAngle = Vector2.new(24, 24)
	e.Acceleration = Vector3.new(0, -42, 0)
	e.Drag = 1
	e.Rotation = NumberRange.new(0, 360)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 1.2), NumberSequenceKeypoint.new(1, 1.9) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(0.5, 0.65), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(Color3.fromRGB(206, 214, 224))
	e.LightInfluence = 0.8
	e.Parent = splash
	water = e
	return true
end

local function empty(L: any, pool: Pool)
	if pool.spot then
		pool.spot.pool = nil
		pool.spot, pool.grow, pool.w = nil, 0, 0
		L.put(pool.p, L.PARK)
	end
end

-- a lamp's spot; nil = its kerb is still being looked for, false = none here
local function spotOf(L: any, lamp: any): any
	local s = spots[lamp]
	if s ~= nil then
		return s
	end
	local seed = math.floor(lamp.at.X) * 73 + math.floor(lamp.at.Z) * 179
	if lamp.side or seed % 5 > 1 then -- (main roads, two lamps in five)
		spots[lamp] = false
		return false
	end
	local kerb = L.lampKerb(lamp)
	if kerb == nil then
		return nil
	elseif not kerb then
		spots[lamp] = false
		return false
	end
	local wide, long = 2.6 + seed % 7 * 0.3, 5 + seed % 11 * 0.4 -- across and along the road
	local mid = kerb.edge - kerb.out * (wide / 2 + 0.5) + kerb.along * (seed % 9 - 4)
	local up = kerb.up or Vector3.yAxis
	local x = (kerb.out - up * kerb.out:Dot(up)).Unit
	s = { at = mid, wide = wide, long = long, cf = CFrame.fromMatrix(mid + up * LIFT, x, up), pool = nil }
	spots[lamp] = s
	return s
end

local function choose(L: any)
	local most = if L.low then COUNT_LOW else COUNT
	local near = {}
	for _, lamp in L.lamps(L.pos + L.dir * 45, RANGE - 45) do
		local s = spotOf(L, lamp)
		if s == nil then
			listT = L.now + 0.15 -- (on with it soon: a lamp a frame would sort this list 27 times a second)
			break
		elseif s then
			s.d = (s.at - L.pos).Magnitude
			table.insert(near, s)
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	local keep = {}
	for i = 1, math.min(#near, most) do
		keep[near[i]] = true
	end
	for i, pool in pools do
		local s = pool.spot
		if s and not keep[s] then
			local d = s.at - L.pos
			if d.Magnitude > (if d:Dot(L.dir) > 0 then RANGE else BACK) or i > most then
				empty(L, pool)
			end
		end
	end
	for i = 1, most do
		local pool = pools[i]
		if not pool.spot then
			for _, s in near do
				if keep[s] and not s.pool then
					s.pool, pool.spot, pool.grow = pool, s, 0
					L.put(pool.p, s.cf)
					break
				end
			end
		end
	end
end

-- is a place inside the puddle?
local function inside(s: any, p: Vector3, k: number): boolean
	local q = s.cf:PointToObjectSpace(p)
	local a, b = q.X / (s.wide * 0.5 * k), q.Z / (s.long * 0.5 * k)
	return a * a + b * b < 1 and math.abs(q.Y) < 4
end

local function throw(L: any, at: Vector3, way: Vector3, k: number, n: number)
	nextAt = L.now + REST
	splashes += 1
	splash.CFrame = CFrame.lookAt(at, at + way + Vector3.new(0, 0.75, 0)) -- (at once: the drops come out in this frame)
	water.Speed = NumberRange.new(4 + 8 * k, 9 + 16 * k)
	L.emit(water, n)
end

function Puddles.step(L: any, dt: number)
	if L.wet < SHOW then
		if shownWet >= 0 then
			Puddles.reset(L)
		end
		return
	end
	if L.now >= listT then
		listT = L.now + 0.5
		choose(L)
	end
	shownWet = L.wet
	local size = 0.45 + 0.55 * math.sqrt(L.wet)
	for _, pool in pools do
		local s = pool.spot
		if s then
			pool.grow = math.min(pool.grow + dt / GROW, 1)
			local w = size * (0.3 + 0.7 * pool.grow)
			if math.abs(w - pool.w) > 0.02 then
				pool.w = w
				pool.p.Size = Vector3.new(s.wide * w, 0.05, s.long * w)
			end
		end
	end
	if L.now < nextAt or L.speed < 3 then
		return
	end
	local root = L.root
	for _, pool in pools do
		local s = pool.spot
		if s and (s.at - L.pos).Magnitude < 14 then
			if root and L.speed > 6 then
				local model = root.Parent
				local halfW = ((model and model:GetAttribute("Width")) or 6) / 2 - 0.4
				local halfL = ((model and model:GetAttribute("Length")) or 14) * 0.3
				for _, x in { halfW, -halfW } do
					for _, z in { -halfL, halfL } do
						local wheel = root.CFrame * Vector3.new(x, 0, z)
						if inside(s, wheel, pool.w) then
							local k = math.clamp(L.speed / FULL, 0.25, 1)
							local out = L.flat(root.CFrame.RightVector) * math.sign(x)
							local at = Vector3.new(wheel.X, s.at.Y + 0.3, wheel.Z) + out * 0.6
							throw(L, at, out + L.dir * 0.4, k, (if L.low then DROPS_LOW else DROPS) * k)
							L.shot("Water", at, k)
							return
						end
					end
				end
			elseif not root and inside(s, L.pos, pool.w) then
				throw(L, Vector3.new(L.pos.X, s.at.Y + 0.2, L.pos.Z), L.dir * 0.3, 0.1, DROPS_FOOT)
				L.shot("WetStep", L.pos, 1)
				return
			end
		end
	end
end

function Puddles.reset(L: any)
	for _, pool in pools do
		empty(L, pool)
	end
	L.put(splash, L.PARK)
	listT, shownWet = 0, -1
end

function Puddles.stats(): any
	local n = 0
	for _, pool in pools do
		n += if pool.spot then 1 else 0
	end
	return { lying = n, splashes = splashes }
end

return Puddles
