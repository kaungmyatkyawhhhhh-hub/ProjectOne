--[[
	HandData (26 Dec 2026): the robberies' hand games (owner: "its not just holding the proximityprompt and instead its super
	fun"). Every place asks for another movement:
	  catch   ATM: the notes fly out of the slot, snatch them out of the air, but not the red pack
	  dial    vault: turn the heavy wheel until its lamp is green and let go. Too fast is loud
	  grab    cash cart: as fast as you can, and stop while the camera looks
	  cut     glass case: along the line with your finger. Next to it the glass cracks
	HandData.new makes one (the server, the player's game gets the same table), the others judge a movement. Both sides judge
	with this file: the player sees it at once, the server decides. Used by server/Rob.lua, client/HandGames.lua and
	tools/market/money_holes/t11_robberies.lua. Times are seconds from the start (t0), angles degrees.
]]

local H = {}

-- leash = how far you may stand from it
H.Kinds = {
	atm = { game = "catch", steps = 1, leash = 12 },
	vault = { game = "dial", steps = 4, leash = 16 },
	cart = { game = "grab", steps = 1, leash = 12 },
	scoop = { game = "grab", steps = 1, leash = 12, calm = true }, -- the stones behind broken glass: only fast
	case = { game = "cut", steps = 1, leash = 11 },
	dome = { game = "cut", steps = 2, leash = 13 },
}
H.Slack = 0.12 -- s between what he sees and what the server's clock says

---------------------------------------------------------------------
-- catch: places are shares of the field, x from the left, y from the foot up
---------------------------------------------------------------------
H.Notes, H.Reds = 12, 3
H.Slot = Vector2.new(0.5, 0.4)
local FALL = 1.9

function H.noteAt(note: any, age: number): (number, number)
	return H.Slot.X + note.vx * age, H.Slot.Y + note.vy * age - 0.5 * FALL * age * age
end

local function catch(rng: any): any
	local n = H.Notes + H.Reds
	local red = {}
	for i = 1, H.Reds do
		red[1 + i * 4 - rng:NextInteger(0, 2)] = true -- (one in every four, never the first)
	end
	local notes, t, side = {}, 0, if rng:NextInteger(0, 1) == 0 then -1 else 1
	for i = 1, n do
		local vy = rng:NextNumber(0.95, 1.3)
		side = if rng:NextNumber() < 0.75 then -side else side
		notes[i] = {
			t = t,
			vx = side * rng:NextNumber(0.07, 0.29),
			vy = vy,
			life = (vy + math.sqrt(vy * vy + 2 * FALL * H.Slot.Y)) / FALL,
			red = red[i],
		}
		-- (faster and faster, and now and then two at once)
		t += if i > 4 and rng:NextNumber() < 0.2 then 0.14 else 0.64 - 0.24 * i / n
	end
	return { notes = notes, ends = t + 1.6 }
end

-- his hand on note i at dt: "good", "red", nil = it isn't there
function H.catch(p: any, i: any, dt: number): string?
	local note = if type(i) == "number" then p.notes[i] else nil
	if not note or dt < note.t or dt > note.t + note.life + H.Slack then
		return nil
	end
	return if note.red then "red" else "good"
end

---------------------------------------------------------------------
-- dial
---------------------------------------------------------------------
H.Fast = 330 -- degrees a second: faster is heard
H.Half = { 13, 11, 9.5, 8 } -- half the green part, one per number
H.Warm = 75 -- the lamp starts to glow this far away from it

local function dial(rng: any, k: number): any
	return { dir = if k % 2 == 1 then 1 else -1, turn = rng:NextInteger(120, 300), half = H.Half[k] }
end

-- he let go after `turned` degrees the right way: "good", "miss" = nobody turns it that fast and stays quiet, nil = not there
function H.dial(p: any, turned: any, dt: number): string?
	if type(turned) ~= "number" or not (math.abs(turned - p.turn) <= p.half + 1.5) then
		return nil
	end
	return if dt < (p.turn - p.half) / (H.Fast * 2) then "miss" else "good"
end

---------------------------------------------------------------------
-- grab
---------------------------------------------------------------------
H.Taps = 8 -- for one handful
H.Quickest = 0.07 -- s between two (two thumbs do 12 a second)
H.Warn = 0.5 -- the camera's lamp blinks this long before it looks

local function grab(rng: any, hands: number, calm: boolean?): any
	local looks, t = {}, rng:NextNumber(0.9, 1.6)
	while not calm and t < 40 do
		local long = rng:NextNumber(0.9, 1.5)
		table.insert(looks, { t, t + long })
		t += long + rng:NextNumber(1.2, 2.4)
	end
	return { taps = hands * H.Taps, looks = looks }
end

-- what the camera does at dt: "red" = it sees you, "warn", nil. Also which look
function H.camera(p: any, dt: number): (string?, number)
	for i, l in p.looks do
		if dt < l[2] then
			return if dt >= l[1] then "red" elseif dt >= l[1] - H.Warn then "warn" else nil, i
		end
	end
	return nil, 0
end
-- (a tap in its first moment or in its last is forgiven)
function H.seen(p: any, dt: number): number?
	for i, l in p.looks do
		if dt > l[1] + H.Slack and dt < l[2] - H.Slack then
			return i
		end
	end
	return nil
end

---------------------------------------------------------------------
-- cut: the line round the middle, 1 = its usual distance from there. `a` = degrees from its start, the way he cuts
---------------------------------------------------------------------
H.Step = 26 -- the most degrees between two places of the cut
H.Shortest = 0.9 -- s for a whole one

local function cut(rng: any, narrow: number, dome: boolean, k: number): any
	return {
		from = rng:NextInteger(0, 359),
		dir = if rng:NextInteger(0, 1) == 0 then -1 else 1,
		lobes = if dome then (if k == 1 then 6 else 4) else rng:NextInteger(2, 4),
		amp = if dome then 0.14 else 0.05 + (1 - narrow) * 0.28, -- (every case you empty makes the next line wilder)
		phase = rng:NextInteger(0, 359),
		half = math.max(0.115, 0.17 * narrow),
	}
end

function H.radius(p: any, a: number): number
	return 1 + p.amp * math.cos(math.rad(p.lobes * a + p.phase))
end

-- on the line?
function H.onLine(p: any, a: number, r: number): boolean
	return math.abs(r - H.radius(p, a)) <= p.half
end

-- the whole cut as he sent it, { a, r, t, a, r, t, ... } with t from t0: all the way round, on the line, not faster than a hand
function H.trace(p: any, path: any, dt: number): boolean
	if type(path) ~= "table" or #path < 30 or #path > 400 or #path % 3 ~= 0 then
		return false
	end
	local a0, t0 = 0, 0
	for i = 1, #path, 3 do
		local a, r, t = path[i], path[i + 1], path[i + 2]
		if type(a) ~= "number" or type(r) ~= "number" or type(t) ~= "number" then
			return false
		end
		if not (a >= a0 - 1 and a <= a0 + H.Step and t >= t0 and t <= dt + 0.2) or not (math.abs(r - H.radius(p, a)) <= p.half + 0.03) then
			return false
		end
		a0, t0 = a, t
	end
	return a0 >= 352 and t0 - path[3] >= H.Shortest
end

---------------------------------------------------------------------
-- narrow: 1, or smaller = harder. hands: how many handfuls are on the cart
function H.new(kind: string, rng: any, k: number, narrow: number?, hands: number?): any
	local row = H.Kinds[kind]
	if row.game == "catch" then
		return catch(rng)
	elseif row.game == "dial" then
		return dial(rng, k)
	elseif row.game == "grab" then
		return grab(rng, hands or 1, row.calm)
	end
	return cut(rng, narrow or 1, kind == "dome", k)
end

return H
