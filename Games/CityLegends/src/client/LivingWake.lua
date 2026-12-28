--[[
	LivingWake (28 Dec 2026), item "wake" of LivingMap: the plants on the middle strips of Pyay Road and Kabar Aye Pagoda Road
	(YangonMedians) bow in the wind of a fast car, swing back and stand still. Your car and the traffic both do it, so you see it
	at the wheel and from the pavement. Weak phones: only your own car, fewer plants.
	Each plant leans round its own foot and is put back exactly where it stood. Off with the phone's Reduced Motion.
]]

local GuiService = game:GetService("GuiService")

local Wake = { id = "wake", ready = false }

local PARTS, PARTS_LOW = 12, 4 -- moved at once
local SPEED, FULL = 45, 110 -- studs/s: 35 mph moves them a little, 86 mph fully
local REACH = 9 -- studs beside the car
local FAR = 90 -- studs from you: further off nobody sees it
local LEAN, LEAN_MORE = math.rad(3), math.rad(7) -- at SPEED, and so much more at FULL
local RISE, LONG, AGAIN = 0.12, 2, 1.3 -- s: up, until it is still, before it can be hit again
local LOOK = 0.1 -- s between two looks at the cars
local BEAT = 1 / 30 -- s between two moves

local swinging: { [any]: any } = {} -- LivingMap's plant -> { t, from, axis, lean }
local parts, lookT, moveT, soundT, bows = 0, 0, 0, 0, 0

function Wake.start(_L: any): boolean
	return true
end

local function upright(L: any, p: any)
	for i, q in p.parts do
		if q.Parent then
			L.put(q, p.cfs[i])
		end
	end
	parts -= #p.parts
	swinging[p] = nil
end

local function pass(L: any, pos: Vector3, fwd: Vector3, speed: number, half: number, width: number)
	local k = math.clamp((speed - SPEED) / (FULL - SPEED), 0, 1)
	local side = fwd:Cross(Vector3.yAxis)
	local most = if L.low then PARTS_LOW else PARTS
	local px, pz = pos.X, pos.Z
	local r = half + speed * LOOK + REACH + 6
	r *= r
	for _, p in L.plants do
		local dx, dz = p.foot.X - px, p.foot.Z - pz
		if dx * dx + dz * dz > r then
			continue -- (most of them, cheaply)
		end
		local d = p.foot - pos
		local along = d:Dot(fwd)
		-- (from its nose to a little behind its tail: at LOOK s a step nothing is jumped over)
		if along > half or along < -half - speed * LOOK - 3 then
			continue
		end
		local off = d:Dot(side)
		if math.abs(off) > width / 2 + REACH or math.abs(d.Y) > 6 then
			continue
		end
		local s = swinging[p]
		if s then
			if s.t < AGAIN then
				continue
			end
		elseif parts + #p.parts > most then
			continue
		else
			parts += #p.parts
		end
		local way = fwd * 0.75 + side * (if off > 0 then 0.65 else -0.65) -- with the car and away from it
		local near = 1 - 0.5 * math.abs(off) / (width / 2 + REACH)
		swinging[p] = { t = 0, from = L.now, axis = Vector3.yAxis:Cross(way).Unit, lean = (LEAN + LEAN_MORE * k) * near }
		bows += 1
		if L.now > soundT and L.shot("Swish", p.foot, 0.5 + 0.5 * k) then
			soundT = L.now + 0.7
		end
	end
end

function Wake.step(L: any, _dt: number)
	if GuiService.ReducedMotionEnabled then
		Wake.reset(L)
		return
	end
	if L.now >= lookT and #L.plants > 0 then
		lookT = L.now + LOOK
		if not L.low then
			L.cars(L.pos, FAR, function(pos: Vector3, fwd: Vector3, speed: number, half: number, width: number)
				if speed > SPEED then
					pass(L, pos, fwd, speed, half, width)
				end
			end)
		elseif L.driving and L.speed > SPEED then
			pass(L, L.pos, L.dir, L.speed, 7, 6)
		end
	end
	if L.now < moveT or parts == 0 then
		return
	end
	moveT = L.now + BEAT - 0.004
	for p, s in swinging do
		s.t = L.now - s.from
		if s.t >= LONG or not p.parts[1].Parent then
			upright(L, p)
			continue
		end
		local a = s.lean * math.min(s.t / RISE, 1) * math.exp(-2.2 * s.t) * math.cos(6 * s.t)
		local turn = CFrame.new(p.foot) * CFrame.fromAxisAngle(s.axis, a)
		for i, q in p.parts do
			if q.Parent then
				L.move(q, turn * (p.cfs[i] - p.foot))
			end
		end
	end
end

function Wake.reset(L: any)
	for p in swinging do
		upright(L, p)
	end
	lookT = 0
end

function Wake.stats(): any
	return { swinging = parts, bows = bows }
end

return Wake
