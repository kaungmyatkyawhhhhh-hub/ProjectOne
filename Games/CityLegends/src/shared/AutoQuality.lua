--[[
	AutoQuality (28 Dec 2026, owner: "as default, people should have 60+ fps even on low end devices ... people with high end pc
	should have the HIGHEST quality if they still maintain 60+ fps"): which graphics level a device gets on Settings > Quality AUTO.
	Only the decision, no Roblox calls: client/LowEnd.lua measures and does what it says. Test: python tools/perf/auto_quality_test.py
	Vault: "City Legends/2026-12-28 Automatic quality - 60 fps on every device.md".

	Down is quick (5 to 10 s under 60), up is slow (20 s of 60 with room to spare) and a try: a level that did not hold is left
	alone, first 5 minutes, then for the rest of the visit. So the picture never swings to and fro.
]]
local A = {}

A.Levels = { [0] = "Low", "Low", "Medium", "High", "Ultra" } -- (Low = low-end mode, client/LowEnd; 0 = Low with fewer cars and people, only AUTO goes there)
A.Window = 5 -- s per measurement
A.Good = 57 -- fps that count as 60 (a frame is lost now and then)
A.Bad = 45 -- under this one window is enough to step down...
A.Awful = 30 -- ...and under this it goes down two steps
A.UpWindows = 4 -- good windows in a row before it tries the next level
A.GpuRoom = 0.011 -- s: the graphics chip may be busy this long per frame (of 0.0167) before a higher level is tried
A.TryWindows = 6 -- a new level has this many windows to prove itself
A.Again = 60 -- windows (5 minutes) until a level that failed once may be tried again
A.Start, A.StartIdle = 4, 8 -- (30 Dec) a PC's first windows while the city loads: 4 say nothing, up to 8 nothing when the graphics chip is idle (a strong PC went to Low for its first minute)
-- a phone's memory, MB: over In it goes down whatever its fps (Roblox closes on a 2-4 GB phone at 1,300 to 2,000), up only under Out
A.PhoneIn, A.PhoneOut = 1600, 1200

export type State = { level: number, top: number, good: number, bad: number, n: number, tryUntil: number, failed: { [number]: number }, blocked: { [number]: number } }

function A.new(phone: boolean): State
	return {
		level = if phone then 1 else 3, -- a phone starts low: loading is when it runs out of memory
		top = if phone then 3 else 4,
		good = 0, bad = 0, n = 0, tryUntil = 0, failed = {}, blocked = {},
	}
end

-- one window: fps, memory in MB, gpu = the graphics chip's s per frame (0 = not known), calm = nothing happens that a change of
-- picture would disturb. Returns the new level, or nil when it stays
function A.step(s: State, phone: boolean, fps: number, mem: number, gpu: number, calm: boolean): number?
	s.n += 1
	if not phone and fps < A.Good and (s.n <= A.Start or (s.n <= A.StartIdle and gpu > 0 and gpu < A.GpuRoom)) then
		s.good = 0
		return nil
	end
	local full = phone and mem > A.PhoneIn
	-- held at 30 by the phone itself (battery saver) while the chip has nothing to do: less quality would not help
	local capped = fps > 28.5 and fps < 31 and gpu > 0 and gpu < 0.008
	local down = 0
	if full then
		down = 1
	elseif fps < A.Good and not capped then
		s.bad += 1
		s.good = 0
		if s.level == 1 then
			down = if s.bad >= 2 then 1 else 0 -- (one busy moment does not send cars away)
		elseif fps < A.Awful then
			down = 2
		elseif fps < A.Bad or s.bad >= 2 then
			down = 1
		end
	else
		s.bad = 0
		s.good += 1
	end
	if down > 0 and s.level > 0 then
		if s.n <= s.tryUntil or full then
			local times = (s.failed[s.level] or 0) + 1
			s.failed[s.level] = times
			s.blocked[s.level] = if times >= 2 then math.huge else s.n + A.Again
		end
		local least = if s.level > 1 then 1 else 0 -- (0 only after a look at 1)
		s.level = math.max(least, s.level - down)
		s.good, s.bad, s.tryUntil = 0, 0, 0
		return s.level
	end
	local nextUp = s.level + 1
	if not full and calm and not capped and s.good >= A.UpWindows and nextUp <= s.top and s.n >= (s.blocked[nextUp] or 0)
		and gpu < A.GpuRoom and not (phone and mem > A.PhoneOut)
	then
		s.level = nextUp
		s.good, s.bad, s.tryUntil = 0, 0, s.n + A.TryWindows
		return s.level
	end
	return nil
end

return A
