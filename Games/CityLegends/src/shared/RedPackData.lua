--[[
	RedPackData (1 Jan 2027): "The red pack", every street ATM (before: you stood still and snatched notes on a flat picture). The ATM
	throws its notes into the street and the wind takes them: run after them. Three red paint packs fly along: come close and they
	tick: run on, run back, or run right at one and kick it off. The last bundle always flies furthest.
	Quiet = fewer notes, close by, one after the other. Loud = all at once, far, more money, alarm and a star.
	Numbers and places for server/RedPack (decides), client/RedPackClient (draws) and money_holes/t19_redpack.lua. D.plan(seed, loud) is
	the same for both. Places: x along the wall, z out into the street, from the ATM's foot. Off: Config.Robberies.RedPack.
]]

local D = {}

-- (1 Jan, owner: too fast: 9 to 13 s before.) It coughs them out in waves, wait = s between two: you can always run off with what you have
D.Quiet = { notes = 21, waves = 3, every = 0.95, wait = 2.4, near = 4, far = 16, wide = 19, share = 0.75 }
D.Loud = { notes = 30, waves = 3, every = 0.16, wait = 8.2, near = 7, far = 32, wide = 36, share = 1 }
D.Reds = 6 -- two in every wave
D.Air = 1.1 -- s a note is in the air
D.Life = { 7, 12 } -- s it lies and slides in the wind, then it is gone
D.Wind = { 0.8, 2.2 } -- studs/s
D.Last = 2.5 -- the last bundle: worth this many notes...
D.LastFar = { 34, 50 } -- ...and this far along the street, with the wind
D.Reach = 4.2
D.Arm = 8 -- this close to a red pack it starts to tick...
D.Fuse = 0.8 -- ...this long
D.Burst = 8.5 -- and paints everybody this close
D.Kick = 2.8 -- this close while it ticks: kicked away...
D.KickFar = 17 -- ...so far
D.Cost = 0.15 -- of what the rest of the notes is worth, when it paints you
D.Fastest = 34
D.Leash = 80

export type Note = { t: number, x: number, z: number, life: number, pay: number, red: boolean?, last: boolean? }

function D.plan(seed: number, loud: boolean): any
	local rng = Random.new(seed)
	local K = if loud then D.Loud else D.Quiet
	local side = if rng:NextInteger(0, 1) == 0 then -1 else 1
	local wind = side * rng:NextNumber(D.Wind[1], D.Wind[2])
	local notes: { Note } = {}
	local each = K.share / (K.notes - 1 + D.Last)
	local reds = {}
	for i = 1, D.Reds do
		reds[math.floor((i - 0.4) * K.notes / D.Reds)] = true -- (spread out, never the first or the last)
	end
	local t = 0.35
	for i = 1, K.notes do
		local last = i == K.notes
		if last then
			t += 0.7
		end
		table.insert(notes, {
			t = t,
			x = if last then side * rng:NextNumber(D.LastFar[1], D.LastFar[2]) else rng:NextNumber(-K.wide, K.wide),
			z = if last then rng:NextNumber(5, 9) else rng:NextNumber(K.near, K.far),
			life = rng:NextNumber(D.Life[1], D.Life[2]),
			pay = if last then each * D.Last else each,
			last = last,
		})
		if reds[i] then -- it lands beside the note before it
			local n = notes[#notes]
			table.insert(notes, { t = t + 0.15, x = n.x + rng:NextNumber(-2.5, 2.5), z = math.max(3, n.z + rng:NextNumber(-2, 2)), life = 30, pay = 0, red = true })
		end
		t += if i % (K.notes // K.waves) == 0 then K.wait else K.every
	end
	local ends = 0
	for _, n in notes do
		if not n.red then
			ends = math.max(ends, n.t + D.Air + n.life)
		end
	end
	return { notes = notes, wind = wind, ends = ends, loud = loud }
end

-- where it is at t: x, z, how high (0 = lies); nil = not out yet, or gone
function D.at(plan: any, n: Note, t: number): (number?, number?, number?)
	local age = t - n.t
	if age < 0 or age > D.Air + n.life then
		return nil
	elseif age < D.Air then
		local k = age / D.Air
		return n.x * k, 1 + (n.z - 1) * k, 4 * (1 - k) + 22 * k * (1 - k)
	end
	return n.x + (if n.red then 0 else plan.wind * (age - D.Air)), n.z, 0
end

-- the ATM's own numbers of a place: along the wall, out into the street
function D.own(at: Vector3, face: Vector3, pos: Vector3): (number, number)
	local dx, dz = pos.X - at.X, pos.Z - at.Z
	return dx * -face.Z + dz * face.X, dx * face.X + dz * face.Z
end
function D.world(at: Vector3, face: Vector3, x: number, y: number, z: number): Vector3
	return at + Vector3.new(-face.Z * x + face.X * z, y, face.X * x + face.Z * z)
end

return D
