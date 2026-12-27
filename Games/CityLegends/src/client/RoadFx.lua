--[[
	RoadFx (26 Dec 2026, owner: "and VFX too"): what a car throws up, on your own screen.
	  * sparks : hot streaks along their flight where metal grinds on a wall
	  * burst  : a crash = sparks, glass and dark bits of trim from the spot that hit, and a little dust. It replaces the
	             red screen flash. Particles only, no physics parts; Reduced Motion keeps it (nothing moves the camera)
	  * mode   : one tyre emitter plays tyre smoke, dust off a dirt verge, or spray off a wet road
	Pictures: tools/fx_pictures.py.
]]

local RoadFx = {}

local STREAK = "rbxassetid://103346597005733"
local PIECE = "rbxassetid://81696347677167"
local PUFF = "rbxasset://textures/particles/smoke_main.dds"

local function seq(...: number): NumberSequence
	local v, out = { ... }, {}
	for i = 1, #v, 2 do
		table.insert(out, NumberSequenceKeypoint.new(v[i], v[i + 1]))
	end
	return NumberSequence.new(out)
end

local at: BasePart? = nil
local E: { [string]: ParticleEmitter } = {}

local function emitter(name: string, props: { [string]: any })
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Rate = 0
	for k, v in props do
		local any = e :: any
		any[k] = v
	end
	e.Parent = at
	E[name] = e
end

local function build()
	if at then
		return
	end
	local p = Instance.new("Part")
	p.Name = "RoadFx"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.4, 0.4, 0.2)
	at = p
	emitter("Sparks", {
		Texture = STREAK, Orientation = Enum.ParticleOrientation.VelocityParallel, EmissionDirection = Enum.NormalId.Front,
		Rotation = NumberRange.new(90), -- (the streak picture stands upright: a quarter turn lays it along the flight)
		Lifetime = NumberRange.new(0.18, 0.55), Speed = NumberRange.new(16, 46), SpreadAngle = Vector2.new(50, 50),
		Acceleration = Vector3.new(0, -75, 0), Drag = 1.6, Size = seq(0, 0.3, 0.6, 0.22, 1, 0), Transparency = seq(0, 0, 0.7, 0.1, 1, 1),
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 244, 214)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 190, 90)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 96, 24)) }),
		LightEmission = 1, LightInfluence = 0, Brightness = 4,
	})
	local bits = {
		Texture = PIECE, EmissionDirection = Enum.NormalId.Front, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(9, 30),
		SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, -62, 0), Drag = 0.8, Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-620, 620), Transparency = seq(0, 0, 0.85, 0, 1, 1), LightInfluence = 1,
	}
	local glass = table.clone(bits)
	glass.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.085, 0.045), NumberSequenceKeypoint.new(1, 0.08, 0.04) })
	glass.Color = ColorSequence.new(Color3.fromRGB(226, 238, 240))
	emitter("Glass", glass)
	local trim = table.clone(bits)
	trim.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15, 0.09), NumberSequenceKeypoint.new(1, 0.14, 0.08) })
	trim.Color = ColorSequence.new(Color3.fromRGB(26, 26, 28))
	trim.Speed = NumberRange.new(6, 20)
	emitter("Trim", trim)
	emitter("Dust", {
		Texture = PUFF, EmissionDirection = Enum.NormalId.Front, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(60, 60),
		Drag = 3, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Size = seq(0, 1, 1, 4.5), Transparency = seq(0, 0.72, 1, 1),
		Color = ColorSequence.new(Color3.fromRGB(170, 164, 154)), LightInfluence = 1,
	})
	p.Parent = workspace
end

function RoadFx.sparks(where: Vector3, normal: Vector3, count: number)
	build()
	local p = at :: BasePart
	p.CFrame = CFrame.lookAt(where, where + normal + Vector3.new(0, 0.4, 0))
	E.Sparks:Emit(math.max(1, math.floor(count)))
end

-- `push`: the way the car was going into what it hit; `hard`: the speed lost (studs a second); `q`: 0.3-1 by graphics level
function RoadFx.burst(where: Vector3, push: Vector3, hard: number, q: number)
	build()
	local p = at :: BasePart
	local back = if push.Magnitude > 0.1 then -push.Unit else Vector3.yAxis
	p.CFrame = CFrame.lookAt(where, where + back + Vector3.new(0, 0.55, 0))
	local k = math.clamp(hard / 45, 0.5, 1.6) * q
	E.Sparks:Emit(math.floor(34 * k))
	E.Trim:Emit(math.floor(9 * k))
	E.Dust:Emit(math.floor(5 * k))
	if hard > 30 then
		E.Glass:Emit(math.floor(38 * k))
	end
end

local SMOKE_SIZE = seq(0, 1.2, 0.4, 3.5, 1, 7)
local MODES = {
	smoke = { Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(1, 3), Acceleration = Vector3.new(0, 2.5, 0), Drag = 1.5, Size = SMOKE_SIZE,
		Transparency = seq(0, 0.7, 0.3, 0.6, 1, 1), Color = ColorSequence.new(Color3.fromRGB(214, 214, 216), Color3.fromRGB(168, 168, 172)) },
	dust = { Lifetime = NumberRange.new(0.9, 1.7), Speed = NumberRange.new(1, 4), Acceleration = Vector3.new(0, 1, 0), Drag = 2, Size = seq(0, 0.9, 0.4, 3, 1, 6),
		Transparency = seq(0, 0.74, 0.3, 0.7, 1, 1), Color = ColorSequence.new(Color3.fromRGB(170, 150, 118), Color3.fromRGB(140, 124, 98)) },
	spray = { Lifetime = NumberRange.new(0.3, 0.55), Speed = NumberRange.new(5, 11), Acceleration = Vector3.new(0, -14, 0), Drag = 2.5, Size = seq(0, 0.6, 0.5, 2.4, 1, 4.4),
		Transparency = seq(0, 0.62, 0.4, 0.7, 1, 1), Color = ColorSequence.new(Color3.fromRGB(206, 212, 220)) },
} :: { [string]: { [string]: any } }

-- night (0 to 1): smoke is only as bright as the light on it. With its daylight grey a burnout at night glowed like a floodlight
function RoadFx.mode(e: ParticleEmitter, mode: string, night: number?)
	for k, v in MODES[mode] do
		local any = e :: any
		any[k] = v
	end
	local n = night or 0
	local c = e.Color.Keypoints
	local dark = 1 - 0.57 * n
	local function tone(x: Color3): Color3
		return Color3.new(x.R * dark, x.G * dark, x.B * dark)
	end
	e.Color = ColorSequence.new(tone(c[1].Value), tone(c[#c].Value))
	e.LightInfluence = 0.7 + 0.3 * n
end

return RoadFx
