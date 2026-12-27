-- The rules of the moving car parts and the lamp shows (27 Dec 2026): when a wing goes up, how a wiper runs, what the lamps do
-- when you unlock. No Roblox objects in here, so it is tested on the PC: python tools/moves/test_moves.py
-- Used by CarMoves (wings, wipers, pedals ...) and LampLife (lamps).
local MoveState = {}

-- a wing: at = { up, down, max?, brake? } in km/h. Up at one speed, down again at a lower one, so it never flutters.
-- The air brake stands up while you brake hard above at.brake, and goes back when you let go or are nearly slow.
function MoveState.wing(at, was, kmh, brake)
	if at.brake and brake > 0.35 and kmh > (if was == "brake" then at.brake * 0.45 else at.brake) then
		return "brake"
	end
	if at.max and kmh > (if was == "max" then at.max - 20 else at.max) then
		return "max"
	end
	if kmh > (if was == "rest" then at.up else at.down) then
		return "up"
	end
	return "rest"
end
-- how long the way to a place takes (seconds)
MoveState.WING_TIME = { up = 1.1, max = 0.9, brake = 0.4, rest = 1.6 }

-- a step towards a value at an even speed
function MoveState.toward(cur, want, step)
	if math.abs(want - cur) <= step then
		return want
	end
	return if want > cur then cur + step else cur - step
end

-- wipers: st = { p = place in the stroke 0..1, wait = seconds left at rest }. Gives 0 (parked) .. 1 (up) and true when a
-- stroke starts. Drizzle: a stroke, then a pause; rain: one after the other; a downpour: fast. A started stroke is finished.
function MoveState.wiper(st, wet, dt)
	local on = wet > 0.04
	if st.p == 0 then
		st.wait = (st.wait or 0) - dt
		if not on then
			st.wait = 0
			return 0, false
		end
		if st.wait > 0 then
			return 0, false
		end
	end
	local starts = st.p == 0
	local long = if wet > 0.75 then 0.85 elseif wet > 0.35 then 1.3 else 1.6 -- there and back
	st.p += dt / long
	if st.p >= 1 then
		if on and wet > 0.35 then
			st.p = math.max(st.p % 1, 1e-6)
			return 0.5 - 0.5 * math.cos(st.p * math.pi * 2), true
		end
		st.p, st.wait = 0, if on then 2.6 - 4 * wet else 0
		return 0, false
	end
	return 0.5 - 0.5 * math.cos(st.p * math.pi * 2), starts
end

-- a list of values with even gaps, read in between
function MoveState.read(list, k)
	local at = math.clamp(k, 0, 1) * (#list - 1) + 1
	local i = math.min(math.floor(at), #list - 1)
	return list[i] + (list[i + 1] - list[i]) * (at - i)
end

-- where a gear lever stands: side (-1 to the driver's left, 0, 1) and way (1 pushed forward, -1 pulled back, 0 neutral)
function MoveState.gate(gear)
	if gear == "R" then
		return 1.6, -1
	end
	local n = tonumber(gear)
	if not n or n < 1 then
		return 0, 0
	end
	n = math.min(n, 6)
	return (n - 1) // 2 - 1, if n % 2 == 1 then 1 else -1
end

---------------------------------------------------------------------
-- the lamp show when the owner comes to the parked car or walks off
---------------------------------------------------------------------
MoveState.NEAR, MoveState.FAR = 12, 20 -- studs from the car: opens within, locks beyond
MoveState.UNLOCK, MoveState.LOCK = 2.2, 1.5 -- seconds

-- "open" | "shut": was = what it is now (nil = just seen: no show)
function MoveState.lock(was, dist, driving)
	if driving then
		return "open"
	end
	return if dist < (if was == "open" then MoveState.FAR else MoveState.NEAR) then "open" else "shut"
end

-- t seconds into the show: indicators on, front strips 0..1, tail 0..1, over
function MoveState.show(kind, t)
	local function ramp(a, b)
		return math.clamp((t - a) / (b - a), 0, 1)
	end
	if kind == "unlock" then
		-- two blinks; the strips fade up, the tail lamps a moment later
		local turn = t < 0.35 or t >= 0.7 and t < 1.05
		return turn, ramp(0.25, 1.15), ramp(0.6, 1.4), t >= MoveState.UNLOCK
	end
	-- one long blink; the tail goes first, then the front
	return t < 0.45, 1 - ramp(0.45, 1.35), 1 - ramp(0.15, 0.9), t >= MoveState.LOCK
end

-- a strip that wakes up with the engine (cars whose maker does this): a short flicker up, down, then full
function MoveState.wake(t)
	if t < 0.35 then
		return t / 0.35 * 0.7
	elseif t < 0.6 then
		return 0.7 - (t - 0.35) / 0.25 * 0.5
	end
	return math.min(1, 0.2 + (t - 0.6) / 0.5 * 0.8)
end

-- a running indicator: how many of its n pieces are lit, t seconds after the blink began (from the inside out, all lit after 0.3 s, the blink ends at 0.4)
function MoveState.run(t, n)
	return math.clamp(math.floor(t / 0.3 * n) + 1, 1, n)
end

return MoveState
