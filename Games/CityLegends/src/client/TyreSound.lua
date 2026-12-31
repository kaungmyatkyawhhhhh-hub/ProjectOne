--[[
	TyreSound (client, 31 Dec 2026)
	Owner: "Make the tire screeching sound not repetitive, make it based on ur tire grippiness, tire rubbiness, road conditions".
	Before: one 0.85 s piece of one recording went round and round, only its volume moved.
	Now four layers of real recordings, each cut into pieces that overlap, never the same recording twice running:
	  cry   : the tyre sings (stick and slip). The owner's own screech opens most hard skids; the rest are corner skids
	  scrub : rubber dragged over the road, no note (a locked or spinning wheel, a sticky or a bald tyre)
	  loose : gravel, grass, sand: a tyre can't sing there
	  hiss  : water; a wet road hardly squeals
	What moves them: TyreSound.mix (pure numbers, tested offline: tools/sound/tyres_test.py).
	db and hz of every piece were measured (31 Dec), all are played at the loudness of the old screech.
	Note: City Legends/2026-12-31 Tyre sound - grip, wear, road.md
]]
local TyreSound = {}

TyreSound.wet = 0 -- how wet the road is, 0..1 (Driving sets it; also for the cars of others)

type Take = { id: number, from: number, to: number, db: number, hz: number?, own: boolean?, more: boolean? }
-- more = left out in low-end mode (memory)
local CRY: { Take } = {
	{ id = 5574755868, from = 0.35, to = 1.2, db = -18.1, own = true }, -- the owner's screech (28 Dec), as loud as it was
	{ id = 9120398317, from = 3.1, to = 6.2, db = -34.2, hz = 520 },
	{ id = 9120398317, from = 6.4, to = 9.2, db = -43.2, hz = 540, more = true },
	{ id = 9120398885, from = 6.45, to = 7.6, db = -16.8, hz = 540 },
	{ id = 9120079075, from = 4.05, to = 5.1, db = -18.3, hz = 840 },
	{ id = 9120079331, from = 2.5, to = 3.45, db = -28.6, hz = 880, more = true },
	{ id = 9113661499, from = 3.45, to = 4.5, db = -19.8, hz = 880 },
	{ id = 9126158715, from = 10.4, to = 11.55, db = -15.8, hz = 1000, more = true },
	{ id = 9112984355, from = 5.05, to = 6.7, db = -17.4, hz = 1260 }, -- (in an underground garage: smooth concrete)
	{ id = 9126158449, from = 4.6, to = 6.5, db = -27.5, hz = 1200, more = true },
}
local SCRUB: { Take } = {
	{ id = 9120399077, from = 1.15, to = 4, db = -27.1 },
	{ id = 9120399191, from = 1.15, to = 4.3, db = -24.6 },
	{ id = 9126159053, from = 3, to = 4.6, db = -28.3, more = true },
}
local LOOSE: { Take } = { { id = 9126156706, from = 5, to = 11.5, db = -35.7 } }
local HISS: { Take } = { { id = 9112906167, from = 4.5, to = 7.6, db = -32 }, { id = 9112906167, from = 27.2, to = 29.4, db = -36 } }
TyreSound.TAKES = { cry = CRY, scrub = SCRUB, loose = LOOSE, hiss = HISS }

-- how sticky the rubber is, 0..1: the car's own kind (CarPhysicsData.tyre), or the tyres you bought (PartData)
TyreSound.STICKY = {
	offroad = 0.1, allseason = 0.15, touring = 0.35, sport = 0.6, cup = 0.85,
	ty_street = 0.4, ty_road = 0.5, ty_drift = 0.25, ty_sport = 0.65, ty_rally = 0.3, ty_track = 0.75, ty_drag = 0.8, ty_slick = 0.85, ty_full = 1,
}

export type Tyre = {
	sticky: number?, -- 0..1
	worn: number?, -- 0 new .. 1 no rubber left
	press: number?, -- tyre pressure setting, -1 soft .. 1 hard
	kg: number?, -- the car's weight
	spin: number?, -- 0..1, a wheel spinning or locked
	speed: number?, -- mph
	road: string?, -- "asphalt" | "concrete" | "rough" | "loose"
	wet: number?,
}

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- slip: as Driving works it out (about 0..60); screech 0..1: a hard pull-away without a real slide.
-- Back: how loud each layer is (0..1) and the note of the cry in Hz
function TyreSound.mix(slip: number, screech: number, t: Tyre): (number, number, number, number, number)
	local sticky, worn = math.clamp(t.sticky or 0.45, 0, 1), math.clamp(t.worn or 0, 0, 1)
	local spin, speed = math.clamp(t.spin or 0, 0, 1), t.speed or 40
	local wet = math.clamp(t.wet or TyreSound.wet, 0, 1)
	local road = t.road or "asphalt"
	if road == "loose" then
		local g = math.clamp(math.clamp(slip / 30, 0, 1) * 0.85 + 0.3 * math.clamp((speed - 6) / 60, 0, 1) + 0.5 * screech, 0, 1)
		return 0, 0, g, 0, 700
	end
	-- hard and worn rubber lets go, and sings, sooner; sticky rubber holds on longer
	local from = lerp(5, 14, sticky) * (1 - 0.45 * worn) * (1 + 0.15 * (t.press or 0))
	local much = math.clamp((slip - from) / 40, 0, 1)
	much = math.max(much, math.clamp(screech, 0, 1) * math.clamp(1 - 0.7 * sticky + 0.3 * worn, 0.25, 1))
	-- how much of it is a note: less on sticky rubber, on bald rubber (no tread blocks left to sing) and when the wheel
	-- spins or is locked
	local note = (1 - 0.65 * sticky ^ 1.5) * (1 - 0.6 * math.clamp((worn - 0.6) / 0.4, 0, 1)) * (1 - 0.4 * spin)
	if road == "rough" then
		note *= 0.45
	elseif road == "concrete" then
		note = math.min(1, note * 1.15)
	end
	local cry = much * note * (1 - 0.92 * wet)
	local scrub = much * (0.3 + 0.7 * (1 - note)) * (1 - 0.6 * wet)
	local hiss = wet * math.clamp(0.8 * much + 0.35 * math.clamp((speed - 10) / 70, 0, 1), 0, 1)
	-- the note: low on soft wide rubber and a heavy car, higher on hard rubber, worn (short, stiff) tread and smooth
	-- concrete; it sinks a little the deeper the slide
	local hz = lerp(900, 600, sticky) * (1 + 0.14 * math.min(worn, 0.8)) * (1 - 0.1 * much) * (1500 / math.clamp(t.kg or 1500, 700, 3500)) ^ 0.12
	if road == "concrete" then
		hz *= 1.35
	end
	return cry, scrub, 0, hiss, math.clamp(hz, 480, 1350)
end

local LEVEL = -26.5 -- dB, what the old screech came out at
local function gainOf(take: Take): number
	return math.min(0.95 * 10 ^ ((LEVEL - take.db) / 20), 8)
end
TyreSound.gainOf = gainOf

-- which recording comes next: near the note that is wanted, never the last one again; `opens` = a skid begins hard
function TyreSound.pick(list: { Take }, last: Take?, hz: number, opens: boolean, roll: number): (Take, number)
	local total, w = 0, {}
	for i, take in list do
		local k = 1
		if take.own then
			k = if opens then 3 else 0.6
		elseif take.hz then
			k = math.exp(-(math.log(hz / take.hz) / 0.2) ^ 2) + 0.02
		end
		if take == last or (last and last.id == take.id and #list > 2) then
			k = 0
		end
		w[i] = k
		total += k
	end
	local take = list[1]
	if total > 0 then
		local at = roll * total
		for i, k in w do
			at -= k
			if k > 0 then
				take = list[i]
				if at <= 0 then
					break
				end
			end
		end
	end
	return take, if take.hz then math.clamp(hz / take.hz, 0.84, 1.19) elseif take.own then math.clamp(hz / 780, 0.9, 1.12) else 1
end

local FADE = 0.16 -- seconds two pieces overlap
type Piece = { s: Sound, take: Take, speed: number, from: number, to: number, born: number, seed: number }
type Layer = { list: { Take }, live: { Piece }, last: Take?, level: number, sounds: { [Take]: { Sound } }, eq: { number }? }

function TyreSound.new(holder: Instance, positional: boolean, low: boolean?)
	local self = {}
	local rng = Random.new()
	local tyre: Tyre = {}
	local dead = false

	local function layer(list: { Take }, eq: { number }?): Layer
		local mine = {}
		for _, take in list do
			if not (take.more and (low or positional)) then
				table.insert(mine, take)
			end
		end
		return { list = mine, live = {}, last = nil, level = 0, sounds = {}, eq = eq }
	end
	local cryL, scrubL = layer(CRY), layer(SCRUB)
	local looseL, hissL = layer(LOOSE, { -16, 2, 2 }), layer(HISS, { -30, 0, 6 })

	-- a Sound of this take that is free (two each: a piece may overlap another of the same recording)
	local function soundOf(l: Layer, take: Take): Sound?
		local have = l.sounds[take]
		if not have then
			have = {}
			l.sounds[take] = have
		end
		for _, s in have do
			local busy = false
			for _, p in l.live do
				busy = busy or p.s == s
			end
			if not busy then
				return s
			end
		end
		if #have >= 2 then
			return nil
		end
		local s = Instance.new("Sound")
		s.Name = "Tyre"
		s.SoundId = "rbxassetid://" .. string.format("%d", take.id)
		s.Volume = 0
		if positional then
			s.RollOffMode = Enum.RollOffMode.InverseTapered
			s.RollOffMinDistance = 12
			s.RollOffMaxDistance = 420
		end
		if l.eq then
			local e = Instance.new("EqualizerSoundEffect")
			e.LowGain, e.MidGain, e.HighGain = l.eq[1], l.eq[2], l.eq[3]
			e.Parent = s
		end
		s.Parent = holder
		table.insert(have, s)
		return s
	end

	local function start(l: Layer, hz: number, opens: boolean)
		local take, speed = TyreSound.pick(l.list, l.last, hz, opens, rng:NextNumber())
		local s = soundOf(l, take)
		if not s or not s.IsLoaded then
			-- (still loading: whatever is ready)
			s = nil
			for _, other in l.list do
				local o = soundOf(l, other)
				if o and o.IsLoaded and other ~= l.last then
					take, s = other, o
					speed = if other.hz then math.clamp(hz / other.hz, 0.84, 1.19) else 1
					break
				end
			end
			if not s then
				return
			end
		end
		local room = take.to - take.from
		local long = if take.own then room else math.min(room, rng:NextNumber(0.75, 1.6))
		local from = take.from + rng:NextNumber() * (room - long)
		s.Volume = 0
		s.PlaybackSpeed = speed
		s.TimePosition = from
		s:Play()
		s.TimePosition = from
		l.last = take
		table.insert(l.live, { s = s, take = take, speed = speed * rng:NextNumber(0.97, 1.03), from = from, to = from + long, born = os.clock(), seed = rng:NextNumber(0, 500) })
	end

	local function run(l: Layer, want: number, hz: number, bend: number, vol: number, dt: number)
		local was = l.level
		l.level += (want - was) * math.min(1, dt * (if want > was then 22 else 9)) -- bites at once, dies away softly
		if l.level < 0.015 and want < 0.015 then
			l.level = 0
			if #l.live > 0 then
				for _, p in l.live do
					p.s:Stop()
				end
				table.clear(l.live)
			end
			return
		end
		local now = os.clock()
		local fresh = #l.live == 0
		local more = fresh
		for i = #l.live, 1, -1 do
			local p = l.live[i]
			local at, age = p.s.TimePosition, now - p.born
			local left = (p.to - at) / math.max(p.speed, 0.1)
			if left <= 0 or (age > 0.4 and not p.s.IsPlaying) or age > 4 then
				p.s:Stop()
				table.remove(l.live, i)
				more = more or #l.live == 0
			else
				local open = math.clamp(age / (if (p :: any).opener then 0.02 else FADE), 0, 1)
				local k = math.sin(math.min(open, math.clamp(left / FADE, 0, 1)) * math.pi / 2) -- (equal power: no dip where two overlap)
				p.s.Volume = l.level * gainOf(p.take) * k * vol
				-- a live tyre never holds one note: it wanders a few percent
				p.s.PlaybackSpeed = p.speed * bend * (1 + 0.05 * math.noise(now * 1.9, p.seed))
				if i == #l.live and left <= FADE then
					more = true
				end
			end
		end
		if more and #l.live < 2 then
			start(l, hz, fresh and want > 0.45)
			if fresh and l.live[1] then
				local first = l.live[1] :: any
				first.opener = true
			end
		end
	end

	-- what the tyres and the road are like now (Driving, a few times a second)
	function self.set(_, t: Tyre)
		tyre = t
	end

	local lastAt = os.clock()
	function self.update(_, slip: number, screech: number, ts: number)
		if dead then
			return
		end
		local now = os.clock()
		local dt = math.clamp(now - lastAt, 0, 0.1)
		lastAt = now
		local cry, scrub, loose, hiss, hz = TyreSound.mix(slip, screech, tyre)
		run(cryL, cry, hz, ts, 1, dt)
		run(scrubL, scrub, hz, ts, 0.8, dt)
		run(looseL, loose, hz, ts, 0.9, dt)
		run(hissL, hiss, hz, ts, 0.8, dt)
	end

	function self.playing(_): (number, number)
		return #cryL.live + #scrubL.live + #looseL.live + #hissL.live, cryL.level
	end

	function self.destroy(_)
		dead = true
		for _, l in { cryL, scrubL, looseL, hissL } do
			for _, have in l.sounds do
				for _, s in have do
					s:Destroy()
				end
			end
		end
	end

	-- (the first skid must not be silent: ask for the recordings now)
	if not positional then
		for _, l in { cryL, scrubL, looseL, hissL } do
			for _, take in l.list do
				soundOf(l, take)
			end
		end
	end
	return self
end

return TyreSound
