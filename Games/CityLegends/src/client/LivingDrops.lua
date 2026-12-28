--[[
	LivingDrops (28 Dec 2026), item "drops" of LivingMap: after rain the street trees are still full of water. A gust, a fast car
	close by or you running under one shakes a short shower out of it, with its patter. As long as the puddles last (L.wet),
	never while it rains. One shower at a time, the same tree again after 30 s. Weak phones: fewer drops.
]]

local Drops = { id = "drops", ready = false }

local WET = 0.2
local COUNT, COUNT_LOW = 16, 6
local RANGE = 60 -- studs
local CAR_SPEED, CAR_NEAR, FEET_NEAR = 45, 20, 7 -- studs/s, studs from its foot
local REST, REST_SAME = 6, 30 -- s
local FALL = 50 -- studs/s2

local crown: any
local rain: any
local shaken = setmetatable({}, { __mode = "k" }) :: any -- tree -> when
local lookT, nextAt, gustNo, showers = 0, 0, 0, 0

function Drops.start(L: any): boolean
	crown = L.part(Instance.new("Part"), "TreeDrops")
	crown.Transparency = 1
	crown.Size = Vector3.new(9, 0.4, 9)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Rate = 0
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Speed = NumberRange.new(0, 3)
	e.Acceleration = Vector3.new(0, -FALL, 0)
	e.Orientation = Enum.ParticleOrientation.VelocityParallel
	e.Size = NumberSequence.new(0.22)
	e.Squash = NumberSequence.new(1.2) -- (longer than wide)
	e.Transparency = NumberSequence.new(0.35)
	e.Color = ColorSequence.new(Color3.fromRGB(214, 222, 232))
	e.LightInfluence = 0.7
	e.Parent = crown
	rain = e
	return true
end

local function shake(L: any, tree: any, loud: number)
	shaken[tree] = L.now
	nextAt = L.now + REST
	showers += 1
	local high = math.clamp(tree.cf.Position.Y - tree.foot.Y, 5, 16) -- (its middle: the crown's lower side)
	L.place(crown, CFrame.new(tree.foot + Vector3.new(0, high, 0)))
	local long = math.sqrt(2 * high / FALL)
	rain.Lifetime = NumberRange.new(long * 0.8, long)
	L.emit(rain, if L.low then COUNT_LOW else COUNT)
	L.shot("Shower", tree.foot + Vector3.new(0, 1, 0), loud)
end

function Drops.step(L: any, _dt: number)
	if L.now < lookT then
		return
	end
	lookT = L.now + 0.15
	if L.wet < WET or L.raining or L.now < nextAt then
		return
	end
	local gust = L.gust > 0.5 and gustNo ~= L.gustNo
	for _, tree in L.trees do
		if tree.d > RANGE + 30 then -- (d is up to a second old)
			break
		end
		local away = L.flat(tree.foot - L.pos)
		if away.Magnitude > RANGE or L.now - (shaken[tree] or -1e9) < REST_SAME or L.flat(tree.foot - L.eye):Dot(L.look) < 0 or L.holyAt(tree.foot) then
			continue
		end
		local hit = gust or (L.running and away.Magnitude < FEET_NEAR)
		if not hit then
			L.cars(tree.foot, CAR_NEAR, function(_pos: Vector3, _fwd: Vector3, speed: number)
				hit = hit or speed > CAR_SPEED
			end)
		end
		if hit then
			gustNo = if gust then L.gustNo else gustNo
			shake(L, tree, if gust then 0.7 else 1)
			return
		end
	end
end

function Drops.reset(L: any)
	L.put(crown, L.PARK)
	lookT = 0
end

function Drops.stats(): any
	return { showers = showers }
end

return Drops
