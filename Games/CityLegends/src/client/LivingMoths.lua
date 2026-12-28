--[[
	LivingMoths (28 Dec 2026), item "moths" of LivingMap: after dark small insects fly round the street lamps next to you. In the
	minutes after rain there are many more: winged termites come out then and go to the light. A fast car, a gust or a bang and they
	are gone for some seconds, then they come back.
	Only on foot or in a slow car (nobody sees them at speed). No sound of their own: real ones are silent, LivingNight has the
	crickets. Weak phones: one lamp, few of them.
]]

local Moths = { id = "moths", ready = false }

local LAMPS, LAMPS_LOW = 2, 1
local RANGE, KEEP = 60, 75 -- studs from the camera, flat
local SLOW = 25 -- studs/s
local EVERY = 0.4 -- s between two handfuls
local DRY, SOAKED = 1, 3 -- in a handful, at each lamp
local GONE = 4 -- s they stay away
local CAR_SPEED, CAR_NEAR = 45, 26 -- studs/s, studs from under the lamp
local CALM = 0.45 -- the emitter's clock: at 1 those in the air dart off

type Swarm = { p: any, e: any, lamp: any, back: number }
local swarms: { Swarm } = {}
local handT, lampT, gustNo, heard, scares = 0, 0, 0, 0, 0

function Moths.start(L: any): boolean
	heard = L.loudAt
	for _ = 1, LAMPS do
		local p = L.part(Instance.new("Part"), "Moths")
		p.Transparency = 1
		p.Size = Vector3.new(5, 3, 5)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Rate = 0
		e.Shape = Enum.ParticleEmitterShape.Sphere
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		e.ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut -- (through the light and out again)
		e.Lifetime = NumberRange.new(1.2, 2)
		e.Speed = NumberRange.new(2, 6)
		e.SpreadAngle = Vector2.new(50, 50)
		e.RotSpeed = NumberRange.new(-300, 300)
		e.Rotation = NumberRange.new(0, 360)
		e.Size = NumberSequence.new(0.32)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.25), NumberSequenceKeypoint.new(0.8, 0.35), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new(Color3.fromRGB(236, 224, 198))
		e.LightEmission = 0.3
		e.LightInfluence = 0 -- (they are in the lamp's light, which phones do not have as a real light)
		e.TimeScale = CALM
		e.Parent = p
		table.insert(swarms, { p = p, e = e, lamp = nil, back = 0 })
	end
	return true
end

local function leave(L: any, s: Swarm)
	if s.lamp then
		s.lamp = nil
		L.put(s.p, L.PARK)
	end
end

local function choose(L: any)
	local near = {}
	for _, lamp in L.lamps(L.eye, RANGE) do
		if not L.holyAt(lamp.at) and L.flat(lamp.at - L.eye):Dot(L.look) > 0 then
			table.insert(near, { lamp = lamp, d = L.flat(lamp.at - L.eye).Magnitude })
		end
	end
	table.sort(near, function(a, b)
		return a.d < b.d
	end)
	for i, s in swarms do
		if s.lamp and (i > (if L.low then LAMPS_LOW else LAMPS) or L.flat(s.lamp.at - L.eye).Magnitude > KEEP) then
			leave(L, s)
		end
	end
	for i = 1, if L.low then LAMPS_LOW else LAMPS do
		local s = swarms[i]
		for _, n in if s.lamp then {} else near do
			local taken = false
			for _, other in swarms do
				taken = taken or other.lamp == n.lamp
			end
			if not taken then
				s.lamp, s.back = n.lamp, 0
				L.place(s.p, CFrame.new(n.lamp.at - Vector3.new(0, 1.8, 0)))
				break
			end
		end
	end
end

local function scare(L: any, s: Swarm)
	if L.now >= s.back then
		scares += 1
		s.e.TimeScale = 1
	end
	s.back = L.now + GONE
end

function Moths.step(L: any, _dt: number)
	if L.now < handT then
		return
	end
	handT = L.now + EVERY
	local night = L.hour > 18.6 or L.hour < 5.4
	if not night or L.raining or L.speed > SLOW then
		for _, s in swarms do
			leave(L, s)
		end
		return
	end
	if L.now >= lampT then
		lampT = L.now + 1
		choose(L)
	end
	local all = L.loudAt > heard or (L.gust > 0.75 and gustNo ~= L.gustNo)
	if L.gust > 0.75 then
		gustNo = L.gustNo
	end
	heard = L.loudAt
	for _, s in swarms do
		if s.lamp then
			if all then
				scare(L, s)
			else
				L.cars(s.lamp.at, CAR_NEAR, function(_pos: Vector3, _fwd: Vector3, speed: number)
					if speed > CAR_SPEED then
						scare(L, s)
					end
				end)
			end
			if L.now >= s.back then
				if s.e.TimeScale ~= CALM then
					s.e.TimeScale = CALM
				end
				L.emit(s.e, if L.low then 1 else DRY + math.floor((SOAKED - DRY) * L.wet + 0.5))
			end
		end
	end
end

function Moths.reset(L: any)
	for _, s in swarms do
		leave(L, s)
	end
	lampT = 0
end

function Moths.stats(): any
	local n = 0
	for _, s in swarms do
		n += if s.lamp then 1 else 0
	end
	return { lamps = n, scares = scares }
end

return Moths
