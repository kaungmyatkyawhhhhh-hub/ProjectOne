--[[
	LivingCrows (26 Dec 2026), item "crows" of LivingMap: house crows, Yangon's own bird, that lift off in front of your car.
	One flock in the world at a time. By day it sits on a wire or on the kerb; after dark on the kerb in a lamp's light (up
	on a wire a crow can hardly be seen against the night sky). Your fast car comes, it pops or crashes close by, or you run at them: they go up one after
	another, away from the road, circle once and fly off; from a wire they mostly come back to it. Real ones sleep in groups
	by bright, busy streets.
	Where they fly is looked for when they sit down (nothing solid in the way), never at the take-off: no place found = no
	flock there. Sitting costs nothing: now and then one hops. Weak phones: 4 birds, no circle, out and gone.
	Off until LivingMap's MESH.crowBody and MESH.crowWing have ids.
]]

local Crows = { id = "crows", ready = false }

local BIRDS, BIRDS_LOW = 8, 4
local AHEAD_MIN, AHEAD_MAX, FOOT_MIN, FOOT_MAX = 120, 230, 55, 170 -- studs: where a flock is put, driving (and as many studs
	-- more as you do in a second: finding their place takes about that long) and on foot (lamps stand 105 apart: a
	-- shorter stretch can fall between two of them, and who stands still would never see a crow)
local SEEN = 70 -- never put down nearer than this
local FAR, GONE, BEHIND = 330, 270, 90 -- taken away past this (sitting, flying), and this far behind the camera
local REST, REST_DUSK = 40, 25 -- s between two flocks; they gather at dusk
local CAR_SPEED, CAR_TIME, CAR_SIDE = 32, 1.3, 28 -- studs/s, s before it is there, studs beside its line
local LOUD, STEPS = 90, 14 -- studs: a pop or a crash, running feet
local ON_WIRE = 0.6 -- so often by day
local OUT, UP = 42, 26 -- studs: the way out and up
local ROUND, FLY = 10, 32 -- studs: the circle; studs/s
local BEAT = 4 -- wing beats a second
local ON_KERB = 0.02
-- the meshes (tools/living/make_birds.py), studs from the middle of each part's box
local SHOULDER, JOINT = CFrame.new(0, 0.1103, -0.223), 0.082 -- between the shoulders; each joint so far to its side
local WING = CFrame.new(0.516, 0, 0.0765) -- a wing's middle from its joint
local FEET = Vector3.new(0, 0.218, 0.03) -- the body over its feet when it sits
local SIT = CFrame.Angles(math.rad(30), 0, 0) -- beak up
-- folded: the wing lies back along the body, shorter and narrower
local FOLD = Vector3.new(0.68, 1, 0.42)

type Bird = {
	body: any, right: any, left: any, seat: Vector3, face: number, state: string, -- "gone", "sit", "wait", "out", "circle", "land", "leave"
	t: number, pos: Vector3, from: Vector3, by: Vector3, to: Vector3, long: number, high: number, phase: number, turn: number?,
}
local birds: { Bird } = {}
local state = "none" -- "none", "looking", "sit", "fly"
local flock: any = nil
local nextAt, hopAt, callAt, calls, flights, odd = 0, 0, 0, 0, 0, false
local rng = Random.new()
local function folded(side: number): CFrame
	local x = Vector3.new(-0.115 * side, 0.125, 1).Unit
	local z = Vector3.new(-side * math.cos(math.rad(70)), math.sin(math.rad(70)), 0)
	z = (z - x * z:Dot(x)).Unit
	return SHOULDER * CFrame.fromMatrix(Vector3.new(0.1245 * side, -0.06, -0.03), x, z:Cross(x), z) * CFrame.new(WING.X * FOLD.X, 0, WING.Z * FOLD.Z)
end
local FOLD_R, FOLD_L = folded(1), folded(-1)
local open, shut = Vector3.one, Vector3.one -- a wing's sizes

function Crows.start(L: any): boolean
	local body = L.mesh("crowBody")
	local wing = body and L.mesh("crowWing")
	if not wing then
		return false
	end
	open = L.SIZE.crowWing
	shut = open * FOLD
	for _ = 1, BIRDS do
		table.insert(birds, {
			body = L.part(body:Clone(), "Crow"), right = L.part(wing:Clone(), "CrowWing"), left = L.part(wing:Clone(), "CrowWing"),
			seat = Vector3.zero, face = 0, state = "gone", t = 0, pos = Vector3.zero, from = Vector3.zero, by = Vector3.zero, to = Vector3.zero,
			long = 1, high = 0, phase = rng:NextNumber(0, 6),
		})
	end
	return true
end

-- the wings: up (radians) while flying; folded along the body while sitting (the left one is the right one turned over)
local function pose(send: any, b: Bird, cf: CFrame, up: number?)
	local size = if up then open else shut
	if b.right.Size ~= size then
		b.right.Size, b.left.Size = size, size
	end
	send(b.body, cf)
	if up then
		local mid = cf * SHOULDER
		send(b.right, mid * CFrame.new(JOINT, 0, 0) * CFrame.Angles(0, 0, up) * WING)
		send(b.left, mid * CFrame.new(-JOINT, 0, 0) * CFrame.Angles(0, 0, math.pi - up) * WING)
	else
		send(b.right, cf * FOLD_R)
		send(b.left, cf * FOLD_L)
	end
end
-- on its feet: seat = where they stand
local function sitting(b: Bird, up: number?, turn: number?): CFrame
	return CFrame.new(b.seat + Vector3.new(0, up or 0, 0)) * CFrame.Angles(0, b.face + (turn or 0), 0) * CFrame.new(FEET) * SIT
end
local function park(L: any, b: Bird)
	if b.state ~= "gone" then
		b.state = "gone"
		for _, p in { b.body, b.right, b.left } do
			L.put(p, L.PARK)
		end
	end
end
local function dusk(hour: number): boolean
	return hour > 17.4 and hour < 18.6
end
local function over(L: any, rest: number?)
	for _, b in birds do
		park(L, b)
	end
	L.perch = nil
	state, flock = "none", nil
	nextAt = L.now + (rest or (if dusk(L.hour) then REST_DUSK else REST))
end

---------------------------------------------------------------------
-- a place to sit, and a free way out: a little a frame
---------------------------------------------------------------------
local why = "" -- the last place was refused: what for (LivingStats)
local function look(L: any)
	local driving = L.driving and L.speed > 10
	local min, max = if driving then AHEAD_MIN + L.speed else FOOT_MIN, if driving then AHEAD_MAX + L.speed else FOOT_MAX
	local list = {}
	for _, lamp in L.lamps(L.pos + L.dir * (min + max) / 2, (max - min) / 2) do
		local d = L.flat(lamp.at - L.pos)
		if d.Magnitude > min and d.Magnitude < max and d.Unit:Dot(L.dir) > 0.8 and not lamp.side then
			table.insert(list, lamp)
		end
	end
	if #list == 0 then
		why = "no lamp ahead"
		nextAt = L.now + 2
		return
	end
	local lamp = list[rng:NextInteger(1, #list)]
	local night = L.hour < 5.8 or L.hour > 18.2
	L.want(lamp.at)
	flock = { lamp = lamp, wire = not night and rng:NextNumber() < ON_WIRE, by = L.now + 6, wireBy = L.now + 1.5, n = if L.low then BIRDS_LOW elseif dusk(L.hour) then BIRDS else rng:NextInteger(5, BIRDS), way = 0, dir = L.dir }
	state = "looking"
end

-- the ways out, best first: off the road and on in your direction
local function ways(kerb: any, dir: Vector3): { Vector3 }
	local on = if kerb.along:Dot(dir) > 0 then kerb.along else -kerb.along
	return { kerb.out * 0.7 + on * 0.7, kerb.out + on * 0.1, kerb.out * 0.35 + on * 0.94, kerb.out * 0.6 - on * 0.8, kerb.out * 0.12 + on * 0.6 }
end

local function prepare(L: any): boolean
	local f = flock
	if L.now > f.by then
		return false
	end
	if not f.kerb then
		local kerb = L.lampKerb(f.lamp)
		if kerb == false then
			return false
		end
		f.kerb = kerb
		return true
	end
	local kerb = f.kerb
	if f.wire and not f.curve then
		-- a wire along the road, not one over it
		local w, curve = L.wireAt(kerb.edge, 45)
		if w and L.flat(curve(0.7) - curve(0.3)).Unit:Dot(kerb.along) ^ 2 > 0.8 and w.beam.Width0 < 0.5 then
			f.curve = curve
			L.perch = w
		elseif L.now > f.wireBy then
			f.wire = false
		end
		return true
	end
	-- where each one sits
	if not f.seated then
		local middle = (f.n + 1) / 2
		if f.curve then
			local step = 1.7 / math.max((f.curve(0.75) - f.curve(0.25)).Magnitude * 2, 20)
			for i = 1, f.n do
				local b = birds[i]
				b.seat = f.curve(0.5 + (i - middle + rng:NextNumber(-0.25, 0.25)) * step)
				b.face = math.atan2(kerb.out.X, kerb.out.Z) + rng:NextNumber(-0.3, 0.3) + (if rng:NextNumber() < 0.3 then math.pi else 0)
			end
			f.seated = true
			return true
		end
		-- (the pavement's height at both ends of their row, straight between the two)
		local half = middle * 2
		local at = kerb.edge + kerb.out * 1.6 + kerb.along * (if f.y0 then half else -half)
		local asked, y, kind = L.ground(Vector3.new(at.X, kerb.paveY, at.Z), 3, 5)
		if not asked then
			return true
		elseif not y or kind == "R" or kind == "D" then
			return false
		elseif not f.y0 then
			f.y0 = y
			return true
		end
		for i = 1, f.n do
			local b = birds[i]
			local x = (i - middle) * 2 + rng:NextNumber(-0.6, 0.6)
			local p = kerb.edge + kerb.along * x + kerb.out * rng:NextNumber(0.7, 2.6)
			b.seat = Vector3.new(p.X, f.y0 + (y - f.y0) * (x / half + 1) / 2 + ON_KERB, p.Z)
			b.face = rng:NextNumber(0, 6.28)
		end
		f.seated = true
		return true
	end
	-- the way out
	if not f.out then
		f.way += 1
		local list = ways(kerb, f.dir)
		local way = list[f.way]
		if not way then
			return false
		end
		local from = birds[1].seat + Vector3.new(0, 4, 0)
		local top = from + way.Unit * OUT * math.min(way.Magnitude, 1) + Vector3.new(0, UP, 0)
		local ahead = L.flat(top - from).Unit
		local side = ahead:Cross(Vector3.yAxis) -- (the circle: on the side of the road, where it is open)
		side = if side:Dot(kerb.out) > 0 then -side else side
		local asked, free = L.free(from, top, 4, 0)
		if not asked then
			f.way -= 1
		elseif free then
			f.out = { top = top, ahead = ahead, side = side }
		end
		return true
	end
	local out = f.out
	if out.round == nil then
		local mid = out.top + out.side * ROUND
		local asked, free = L.free(mid, mid + Vector3.new(0, 1, 0), 1, ROUND + 4)
		if asked then
			out.round = free and not L.low
		end
		return true
	end
	if out.leave == nil then
		local asked, free = L.free(out.top, out.top + out.ahead * 150 + Vector3.new(0, 52, 0), 4, 0)
		if asked then
			out.leave = free
			if not free and not (f.curve and out.round) then
				f.out = nil -- (another way out; from a wire they can always circle and come back to it)
			end
		end
		return true
	end
	if (L.flat(birds[1].seat - L.pos)).Magnitude < (if L.driving then SEEN else FOOT_MIN - 15) then
		return false -- (you are there already)
	end
	for i = 1, f.n do
		local b = birds[i]
		b.state, b.pos = "sit", b.seat + Vector3.new(0, FEET.Y, 0)
		pose(L.put, b, sitting(b), nil)
	end
	f.at = birds[math.ceil(f.n / 2)].seat
	state = "sit"
	hopAt = L.now + 2
	return true
end

---------------------------------------------------------------------
-- up they go
---------------------------------------------------------------------
local function takeOff(L: any)
	local f = flock
	state = "fly"
	flights += 1
	f.hop = nil
	-- (on foot you may stand on their way: then they go up steeply, over your head)
	local line = f.out.top - f.at
	local near = math.clamp((L.eye - f.at):Dot(line) / line:Dot(line), 0, 1)
	local steep = (f.at + line * near - L.eye).Magnitude < 12
	for i = 1, f.n do
		local b = birds[i]
		if b.state == "gone" then
			continue -- (that one did not come back to the wire)
		end
		b.state, b.t = "wait", -rng:NextNumber(0.05, 0.3) - (i - 1) * 0.07
		b.from = b.pos
		b.to = f.out.top + Vector3.new(rng:NextNumber(-3, 3), rng:NextNumber(-3, 3), rng:NextNumber(-3, 3))
		-- (from a wire they drop first)
		b.by = b.from + (if steep then Vector3.new(0, 17, 0) else f.out.ahead * 15 + Vector3.new(0, if f.curve then -2.5 else 7, 0))
		b.long = (b.to - b.from).Magnitude / FLY * rng:NextNumber(0.95, 1.2)
		b.high = rng:NextNumber(-1.5, 1.5)
		b.turn = nil
	end
	f.back = f.curve ~= nil and f.out.round and (not f.out.leave or rng:NextNumber() < 0.6)
	L.shot("Wings", f.at, 1)
	calls, callAt = rng:NextInteger(1, 2), L.now + 0.35
end

local function scared(L: any): boolean
	local at = flock.at
	if L.now - L.loudAt < 0.3 and (at - L.pos).Magnitude < LOUD then
		return true
	end
	if L.running and (at - L.pos).Magnitude < STEPS then
		return true
	end
	local function comes(pos: Vector3, dir: Vector3, speed: number): boolean
		if speed < CAR_SPEED then
			return false
		end
		local d = L.flat(at - pos)
		local along = d:Dot(dir)
		return along > -5 and along < speed * CAR_TIME + 8 and (d - dir * along).Magnitude < CAR_SIDE
	end
	if L.driving and comes(L.pos, L.dir, L.speed) then
		return true
	end
	return false
end

local function bend(a: Vector3, b: Vector3, c: Vector3, t: number): Vector3
	local u = 1 - t
	return a * (u * u) + b * (2 * u * t) + c * (t * t)
end

local function flyOne(L: any, b: Bird, dt: number)
	local f = flock
	b.t += dt
	local p, beat = b.pos, 0.8
	if b.state == "wait" then
		if b.t < 0 then
			return
		end
		b.state = "out"
	end
	if b.state == "out" then
		local t = math.min(b.t / b.long, 1)
		p = bend(b.from, b.by, b.to, t ^ 1.25)
		if t == 1 then
			b.state, b.t = if f.out.round then "circle" else "leave", 0
			b.from = b.to
		end
	elseif b.state == "circle" then
		local a = b.t * FLY / ROUND
		beat = 0.45
		local s, h = f.out.side, f.out.ahead
		p = b.from + s * (ROUND * (1 - math.cos(a))) + h * (ROUND * math.sin(a)) + Vector3.new(0, b.high * math.sin(a), 0)
		if a >= 2 * math.pi then
			p = b.from
			b.t = 0
			if f.back then
				b.state, b.to, b.by = "land", b.seat + Vector3.new(0, FEET.Y, 0), b.from + h * 12 - Vector3.new(0, 3, 0)
				b.long = (b.to - b.from).Magnitude / FLY * 1.35
			else
				b.state = "leave"
			end
		end
	elseif b.state == "land" then
		local t = math.min(b.t / b.long, 1)
		p = bend(b.from, b.by, b.to, 1 - (1 - t) ^ 1.3)
		beat = 0.6 + 0.3 * t
		if t == 1 then
			b.state, b.pos = "sit", b.to
			local d = L.flat(b.to - b.by)
			b.face = math.atan2(-d.X, -d.Z)
			pose(L.put, b, sitting(b), nil)
			return
		end
	elseif b.state == "leave" then
		p = b.from + f.out.ahead * (FLY * b.t) + Vector3.new(0, 11 * b.t + b.high * math.min(b.t, 1), 0)
		if b.t > 4.5 or (p - L.eye).Magnitude > GONE or (b.t > 0.5 and (p - L.eye):Dot(L.look) < 0) then
			park(L, b)
			return
		end
	else
		return
	end
	-- (never through the camera, nor where it will be in a quarter of a second)
	local off = p - L.eye
	if (off - L.dir * math.clamp(off:Dot(L.dir), 0, L.speed * 0.25)).Magnitude < 5 then
		park(L, b)
		return
	end
	local way = p - b.pos
	b.pos = p
	if way.Magnitude < 0.01 then
		way = Vector3.new(-math.sin(b.face), 0, -math.cos(b.face))
	else
		b.face = math.atan2(-way.X, -way.Z)
	end
	local cf = CFrame.lookAt(p, p + way.Unit + Vector3.new(0, 0.12, 0))
	if b.state == "circle" then
		cf *= CFrame.Angles(0, 0, if f.out.side:Dot(cf.RightVector) > 0 then -0.45 else 0.45)
	end
	pose(L.move, b, cf, 0.15 + beat * math.sin((L.now + b.phase) * BEAT * 2 * math.pi))
end

function Crows.step(L: any, dt: number)
	if state == "none" then
		if L.now >= nextAt then
			nextAt = L.now + 1
			look(L)
		end
		return
	elseif state == "looking" then
		if not prepare(L) then
			local f = flock
			why = if L.now > f.by then "too slow" elseif not f.kerb then "no kerb" elseif not f.seated then "no pavement" elseif not f.out then "no free way out" else "you are there"
			over(L, 4)
		end
		return
	end
	local f = flock
	if state == "sit" then
		local d = L.flat(f.at - L.eye)
		if d.Magnitude > FAR or (d.Magnitude > BEHIND and d:Dot(L.look) < 0) then
			over(L)
			return
		end
		if scared(L) then
			takeOff(L)
			return
		end
		-- now and then one of them hops and turns
		local b = f.hop
		if b then
			b.t += dt / 0.3
			local t = math.min(b.t, 1)
			if t < 1 then
				pose(L.move, b, sitting(b, 0.3 * math.sin(math.pi * t), (b.turn or 0) * t), nil)
			else
				b.face += b.turn or 0
				b.turn, f.hop = nil, nil
				pose(L.put, b, sitting(b), nil)
			end
		elseif L.now > hopAt then
			hopAt = L.now + rng:NextNumber(3, 6)
			if d.Magnitude < 160 then
				b = birds[rng:NextInteger(1, f.n)]
				if b.state == "sit" then
					b.t, b.turn, f.hop = 0, rng:NextNumber(-1.4, 1.4), b
				end
			end
		end
		return
	end
	-- in the air
	if calls > 0 and L.now > callAt then
		calls -= 1
		callAt = L.now + rng:NextNumber(0.5, 1.3)
		L.shot("Caw", birds[1].pos, 0.9)
	end
	-- (far off half the steps are enough)
	odd = not odd
	f.late = (f.late or 0) + dt
	if odd and (birds[1].pos - L.eye).Magnitude > 120 then
		return
	end
	local up, down = 0, 0
	for i = 1, f.n do
		local b = birds[i]
		flyOne(L, b, f.late)
		up += if b.state ~= "gone" and b.state ~= "sit" then 1 else 0
		down += if b.state == "sit" then 1 else 0
	end
	f.late = 0
	if up == 0 then
		if down > 0 then
			state = "sit"
			hopAt = L.now + 2
		else
			over(L)
		end
	end
end

function Crows.reset(L: any)
	if state ~= "none" then
		over(L, 10)
	end
end

function Crows.stats(): any
	return { flock = state, birds = if flock then flock.n else 0, flights = flights, no = why }
end

return Crows
