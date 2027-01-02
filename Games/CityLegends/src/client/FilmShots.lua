--!strict
--[[
	FilmShots (2 Jan 2027): where the camera of client/PhotoMode stands in each shot. Numbers only, no Roblox objects.
	Studied from two car clips of another Roblox game (build/swarm36/cine/STUDY.md): a low camera at the height of the lamps, a longish
	lens, one slow slide per shot, cuts between three-quarter, nose, wheel and tail; and from a chase clip: a camera left at the
	roadside, a high one behind, the driver's seat.

	A place is Vector3(right, up, ahead) in studs from the middle of the car on the ground (3 studs = 1 metre).
	k runs from 0 to 1 over the shot. side = 1 or -1.
]]
local FilmShots = {}

-- how far the body reaches from its middle
export type Body = { nose: number, rear: number, half: number, top: number, car: boolean }
export type View = { from: Vector3, look: Vector3, fov: number, roll: number }

FilmShots.PERSON = { nose = 1, rear = 1, half = 1.6, top = 5.4, car = false } :: Body

-- while you drive. "pass" stays at the roadside and "cabin" is the game's own driver's view: PhotoMode does those two
FilmShots.DRIVE = { "front", "wheel", "pass", "side", "drone", "cabin", "tail" }
-- standing still
FilmShots.STAND = { "quarter", "nose", "rim", "back", "window", "flank", "wide" }
FilmShots.PEOPLE = { "quarter", "nose", "back", "wide" }

FilmShots.SECONDS = { drive = 6, stand = 4.5, pass = 9 }

local AT: { [string]: (Body, number, number) -> View } = {
	-- beside and ahead of the nose, three quarters from the front
	front = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 7 - 3 * k), 2.6, b.nose + 10), look = Vector3.new(0, b.top * 0.45, 0), fov = 42, roll = 0 }
	end,
	-- low beside the front wheel, sliding back to the rear one
	wheel = function(b, s, k)
		local f = b.nose * 0.9 - (b.nose + b.rear) * 0.55 * k
		return { from = Vector3.new(s * (b.half + 4), 1.5, f), look = Vector3.new(s * b.half * 0.5, 1.5, f - 2.5), fov = 58, roll = 0 }
	end,
	-- from the next lane
	side = function(b, s, k)
		local f = -3 + 6 * k
		return { from = Vector3.new(s * (b.half + 15), 2.8, f), look = Vector3.new(0, b.top * 0.45, f * 0.5), fov = 38, roll = 0 }
	end,
	-- high behind
	drone = function(b, s, k)
		return { from = Vector3.new(s * (10 - 14 * k), 15 + 4 * k, -b.rear - 24), look = Vector3.new(0, 1, 8), fov = 50, roll = 0 }
	end,
	-- low behind one corner, the horizon a little off level
	tail = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 4 - 2 * k), 2, -b.rear - 9), look = Vector3.new(0, b.top * 0.5, 4), fov = 56, roll = -3 * s }
	end,

	quarter = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 7.5 - 1.5 * k), 2.3, b.nose + 11), look = Vector3.new(0, b.top * 0.5, 0), fov = 38, roll = 0 }
	end,
	nose = function(b, s, k)
		local r = s * (2.2 - 1.6 * k)
		return { from = Vector3.new(r, 2.3, b.nose + 9), look = Vector3.new(r * 0.6, b.top * 0.45, 0), fov = 40, roll = 0 }
	end,
	rim = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 7), 1.6, b.nose * 0.85 + 2 - 1.5 * k), look = Vector3.new(s * b.half, 1.6, b.nose * 0.5 - 1.2 * k), fov = 44, roll = -4 * s }
	end,
	back = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 6 - 1.5 * k), 2.5, -b.rear - 11), look = Vector3.new(0, b.top * 0.5, 0), fov = 38, roll = 0 }
	end,
	-- through the side window to the steering wheel
	window = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 3), b.top + 0.9, -1.8 + 1.2 * k), look = Vector3.new(0, b.top * 0.62, 1.6), fov = 48, roll = -6 * s }
	end,
	-- along the doors
	flank = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 2.6), b.top * 0.9, -b.rear - 2 + 2.5 * k), look = Vector3.new(s * b.half * 0.7, b.top * 0.5, b.nose), fov = 58, roll = -7 * s }
	end,
	wide = function(b, s, k)
		return { from = Vector3.new(s * (b.half + 27 - 5 * k), 1.8, b.nose + 8), look = Vector3.new(0, b.top, 0), fov = 46, roll = 0 }
	end,
}

function FilmShots.at(name: string, b: Body, side: number, k: number): View
	return AT[name](b, side, k)
end

-- the lens that keeps a passing car about as big on the screen
function FilmShots.passFov(dist: number): number
	return math.clamp(math.deg(2 * math.atan(9 / math.max(dist, 1))), 16, 62)
end

return FilmShots
