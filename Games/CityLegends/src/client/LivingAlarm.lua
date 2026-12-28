--[[
	LivingAlarm (28 Dec 2026), item "alarm" of LivingMap: a bang beside a parked car sets off its alarm: the horn in short blasts,
	its four corners blink amber. Your exhaust pop or crash does it, and on foot: standing on somebody's car.
	Rare on purpose (1.5 to 3 minutes between two after a bang), so it stays a surprise. Not to be mixed up with the car jobs'
	alarm: that is a bell. Weak phones: half as long.
]]

local Alarm = { id = "alarm", ready = false }

local BANG = 45 -- studs: a pop or a crash reaches this far
local REST_MIN, REST_MAX, REST_FEET = 90, 180, 25 -- s; REST_FEET: after you stood on one
local BLASTS, BLASTS_LOW = 9, 5
local BEAT = 0.55 -- s from one blast to the next
local AMBER = Color3.fromRGB(255, 150, 40)

local glow: any
local corners: { any } = {} -- { at = Attachment, e = ParticleEmitter, x, z }
local ringing: any = nil -- { root, cf, left, pitch }
local beatT, feetT, nextBang, nextFeet, heard, alarms = 0, 0, 0, 0, 0, 0
local rng = Random.new()

function Alarm.start(L: any): boolean
	heard = L.loudAt
	glow = L.part(Instance.new("Part"), "AlarmGlow")
	glow.Transparency = 1
	glow.Size = Vector3.new(0.2, 0.2, 0.2)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local at = Instance.new("Attachment")
			at.Parent = glow
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			e.Rate = 0
			e.Lifetime = NumberRange.new(0.27)
			e.Speed = NumberRange.new(0)
			e.Size = NumberSequence.new(1.5)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
			e.Color = ColorSequence.new(AMBER)
			e.LightEmission = 1
			e.LightInfluence = 0
			e.Parent = at
			table.insert(corners, { at = at, e = e, x = x, z = z })
		end
	end
	return true
end

local function off(L: any)
	if ringing then
		ringing = nil
		L.put(glow, L.PARK)
	end
end

local function blast(L: any): boolean
	if not L.shot("Alarm", ringing.cf.Position, 1, ringing.pitch) then
		return false
	end
	for _, c in corners do
		L.emit(c.e, 1)
	end
	return true
end

local function ring(L: any, car: any): boolean
	local root = car.PrimaryPart
	local wide, long = car:GetAttribute("Width") or 5.5, car:GetAttribute("Length") or 14
	ringing = { root = root, cf = root.CFrame, left = if L.low then BLASTS_LOW else BLASTS, pitch = rng:NextNumber(0.92, 1.08) }
	for _, c in corners do
		c.at.Position = Vector3.new(c.x * wide * 0.4, -0.2, c.z * (long / 2 + 0.1))
	end
	L.place(glow, ringing.cf)
	if not blast(L) then
		off(L) -- (no sound now, a holy place: no alarm)
		return false
	end
	ringing.left -= 1
	beatT = L.now + BEAT
	alarms += 1
	return true
end

-- the parked car nearest to you; on = only one you stand on
local function find(L: any, reach: number, on: boolean): any
	local best, bd = nil, reach
	for _, car in L.parked() do
		local root = car.PrimaryPart
		if root then
			local d = (root.Position - L.pos).Magnitude
			if d < bd then
				if on then
					local p = root.CFrame:PointToObjectSpace(L.pos)
					if p.Y < 2.5 or math.abs(p.X) > root.Size.X / 2 + 0.5 or math.abs(p.Z) > root.Size.Z / 2 + 0.5 then
						continue
					end
				end
				best, bd = car, d
			end
		end
	end
	return best
end

function Alarm.step(L: any, _dt: number)
	if ringing then
		if ringing.left <= 0 or not ringing.root:IsDescendantOf(workspace) or (ringing.root.Position - ringing.cf.Position).Magnitude > 1 then
			off(L) -- (over, or its car went back to the pool)
		elseif L.now >= beatT then
			beatT = L.now + BEAT
			ringing.left -= 1
			blast(L)
		end
		heard = L.loudAt
		return
	end
	if L.loudAt > heard then
		heard = L.loudAt
		if L.now >= nextBang then
			local car = find(L, BANG, false)
			if car and ring(L, car) then
				nextBang = L.now + rng:NextNumber(REST_MIN, REST_MAX)
			end
		end
	elseif not L.driving and L.now >= feetT then
		feetT = L.now + 0.5
		if L.now >= nextFeet then
			local car = find(L, 14, true)
			if car and ring(L, car) then
				nextFeet = L.now + REST_FEET
			end
		end
	end
end

function Alarm.reset(L: any)
	off(L)
	heard = L.loudAt
end

function Alarm.stats(): any
	return { alarms = alarms, ringing = if ringing then 1 else 0 }
end

return Alarm
