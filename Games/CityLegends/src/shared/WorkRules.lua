--!strict
--[[
	WorkRules (1 Jan 2027): the sums both sides of the hands-on jobs share (server/Work*.lua judges with them, client/Work*.lua
	draws the same needle). Pure: no services, no clock of its own. Tests: tools/jobs/test_work.lua
]]
local Rules = {}

function Rules.flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- a needle that goes 0 .. 1 .. 0, `time` seconds from side to side; t = seconds since it began
function Rules.swing(t: number, time: number): number
	local k = (t / time) % 2
	return if k > 1 then 2 - k else k
end

-- a glass that fills once: 1 = it runs over
function Rules.fill(t: number, time: number): number
	return math.max(0, t / time)
end

-- when he tapped, as he says it: nil when that can't be (the future, long ago, before the needle began)
function Rules.tap(said: any, now: number, began: number, early: number, late: number): number?
	if type(said) ~= "number" or said ~= said or said > now + early or said < now - late or said < began then
		return nil
	end
	return math.min(said, now)
end

-- how quick it was: 1 at once .. 0 at twice the time it should take
function Rules.quick(took: number, par: number): number
	return math.clamp(2 - took / math.max(par, 0.1), 0, 1)
end

-- a place between lo and hi studs away, never the last one (none there: the nearest past lo)
function Rules.pick(list: { any }, from: Vector3, lo: number, hi: number, last: any, roll: (number, number) -> number): any
	local fit, beyond, best = {}, nil, math.huge
	for _, s in list do
		local d = Rules.flat(s.pos, from)
		if s ~= last and d >= lo then
			if d <= hi then
				table.insert(fit, s)
			end
			if d < best then
				beyond, best = s, d
			end
		end
	end
	return if #fit > 0 then fit[roll(1, #fit)] else beyond
end

-- what the jet hits: the flame nearest to its line, or nil
function Rules.aim(from: Vector3, dir: Vector3, flames: { Vector3 }, lo: number, hi: number): number?
	local best, bestD = nil, 3.2
	for i, p in flames do
		local to = p + Vector3.new(0, 1.2, 0) - from
		local along = to:Dot(dir)
		if along > lo and along < hi then
			local off = (to - dir * along).Magnitude
			if off < bestD + along * 0.02 and off < bestD then
				best, bestD = i, off
			end
		end
	end
	return best
end

-- does this car do what the guest wants? clue = { k, v }
function Rules.fits(spec: any, clue: any): boolean
	local k, v = clue.k, clue.v
	if k == "class" then
		return spec.Class == v
	elseif k == "electric" then
		return (spec.Electric == true) == v
	elseif k == "under" then
		return spec.Price <= v
	elseif k == "over" then
		return spec.Price >= v
	elseif k == "fast" then
		return spec.TopSpeed >= v
	elseif k == "quick" then
		return spec.ZeroToSixty <= v
	end
	return false
end

function Rules.fitsAll(spec: any, clues: { any }): boolean
	for _, c in clues do
		if not Rules.fits(spec, c) then
			return false
		end
	end
	return true
end

return Rules
