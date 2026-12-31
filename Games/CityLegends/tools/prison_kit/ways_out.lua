-- ways_out.lua: see ways_out.py. arg: 1 = this folder, 2 = folder of the converted scripts, 3 = "show": where they are seen
local F = dofile(arg[1] .. "/fake.lua")
F.put(F.Shared, "JailData", arg[2] .. "/JailData.lua")
local J = require(F.put(F.Shared, "PrisonData", arg[2] .. "/PrisonData.lua"))
local WAYS = dofile(arg[2] .. "/ways.lua")
local ORDER = { "drain", "cable", "truck", "gate" }
local DT, WALK, LIMIT, N = 0.1, 16, J.Seconds, 24
-- s a careful player waits for a light to go away; how old what he sees is; how often he goes at the wrong moment all the same
local PATIENCE, LATE, SLIP = 4, 0.25, 0.06
math.randomseed(27)

local W = dofile(arg[1] .. "/walk.lua")(J)
local path, free = W.path, W.free
local function seen(step, t, less)
	if step.safe then return nil end
	return J.lit(t, step.p, step.zone, less)
end
local RIDE = 0.4 + J.Truck.Out -- (hidden: it leaves)
local function light(at) workspace:SetAttribute("PrisonDark", at) end
local function does(what, t) if what == "fuse" then light(t) elseif what == "lock" then workspace:SetAttribute("PrisonKitchen", t) end end

-- one player. how = "best" is done by search (below), "runs", "careful"
local where = {}
local function play(way, P, t0, careful)
	local n, i, t, s, hold, times, tired, bold, alarm = #P, 1, t0, 0, 0, 0, 0, 0, 0
	light(nil) does("lock", nil)
	while t < t0 + LIMIT do
		t, hold = t + DT, hold - DT
		local j = math.min(i + 1, n)
		local ok = hold <= 0 and free(P[j], t) and not (P[j].does and t < alarm)
		bold = bold - DT
		if careful and ok and bold <= 0 then
			-- (would the next second of walking touch a light for longer than a blink? what he judges is a quarter second old)
			local touch = 0
			for k = 1, 10 do if seen(P[math.min(i + k, n)], t + DT * k - LATE, -0.4) then touch = touch + 1 end end
			if touch > 2 then ok, hold = false, 0.1 + math.random() * 0.3 end
			if not ok and math.random() < SLIP then bold = 0.8 end
		end
		if careful and bold <= 0 then -- (nobody waits for ever: after a while he just goes for it)
			tired = ok and math.max(0, tired - DT / 4) or tired + DT
			if tired > PATIENCE then tired, bold, hold = 0, 1, 0 end
		end
		if P[i].does == "truck" and i == n then
			if t >= alarm then return t - t0 + RIDE, times end
		elseif i == n then
			return t - t0, times
		end
		-- (a light comes at him while he stands there: back, if that helps)
		if careful and bold <= 0 and not ok and i > 1 and not P[i].does and seen(P[i], t + 0.4 - LATE, -0.4) and free(P[i - 1], t) then i = i - 1 end
		if ok and j ~= i then
			i = j
			does(P[i].does, t)
		end
		local kind, which = seen(P[i], t, 0.7)
		s = kind and math.min(s + DT, J.SeenSeconds + 0.2) or math.max(0, s - DT / 2)
		if kind and s >= J.SeenSeconds then
			if t > alarm then
				local key = way .. " " .. kind .. which
				where[key] = (where[key] or 0) + 1
				times = times + 1
			end
			alarm = t + J.AlarmSeconds
		end
	end
	local p = P[i].p
	local key = ("%s stuck at %.0f, %.0f, %.0f"):format(way, p.X, p.Y, p.Z)
	where[key] = (where[key] or 0) + 1
	return nil, times
end

-- the shortest way there is: every place he can be, with how long he has been in the light (0.8 s are allowed: no alarm)
local function best(P, t0)
	light(nil) does("lock", nil)
	local n, stops = #P, {}
	for i, x in ipairs(P) do if x.does == "fuse" or x.does == "lock" then stops[#stops + 1] = i end end
	stops[#stops + 1] = n
	local live, t, k = { [1] = 0 }, t0, 1
	while t < t0 + LIMIT do
		t = t + DT
		local new, eye, stop = {}, {}, stops[k]
		for i, s in pairs(live) do
			for j = i, math.min(i + 1, stop) do
				if j == i or free(P[j], t) then
					if eye[j] == nil then eye[j] = seen(P[j], t, 0.5) ~= nil end
					local q = eye[j] and s + 2 or math.max(0, s - 1)
					if q <= 16 and q < (new[j] or 99) then new[j] = q end
				end
			end
		end
		live = new
		if live[stop] then
			if stop == n then return t - t0 + (P[n].does == "truck" and RIDE or 0) end
			does(P[stop].does, t) -- (dark, or the kitchen's gate is open: on from there)
			live, k = { [stop] = live[stop] }, k + 1
		end
	end
end

local bad = 0
local function sum(list, k) local s, m = 0, 0 for _, x in ipairs(list) do if x[k] then s, m = s + x[k], m + 1 end end return s, m end
local function text(list)
	local s, m = sum(list, 1)
	return ("%3d%% out, %4.1f s, seen %.2f"):format(100 * m / #list, s / math.max(1, m), sum(list, 2) / #list)
end
print(("%-6s %6s | %-24s | %-30s | %-30s | %s"):format("way", "walk", "best", "just runs, walking", "just runs, sprinting", "careful"))
for _, way in ipairs(ORDER) do
	local P, Q = path(WAYS[way], WALK), path(WAYS[way], WALK * 1.6)
	local b, runs, fast, normal = {}, {}, {}, {}
	for k = 0, N - 1 do
		local t0 = 1000 + k * 5.37
		if k % 3 == 0 and arg[3] ~= "quick" then b[#b + 1] = { best(P, t0) } end
		runs[#runs + 1], fast[#fast + 1] = { play(way .. "/runs", P, t0) }, { play(way .. "/fast", Q, t0) }
		for _ = 1, 8 do normal[#normal + 1] = { play(way, P, t0, true) } end
	end
	local s, m = sum(b, 1)
	local lo, hi = 999, 0
	for _, x in ipairs(b) do if x[1] then lo, hi = math.min(lo, x[1]), math.max(hi, x[1]) end end
	print(("%-6s %4.1f s | %3d%%, %4.1f s (%.0f..%.0f)%s | %-30s | %-30s | %s"):format(way, #P * DT, 100 * m / math.max(1, #b), s / math.max(1, m), lo, hi, (" "):rep(4), text(runs), text(fast), text(normal)))
	local ts, tm = sum(normal, 1)
	local time, eyes = ts / math.max(1, tm), sum(normal, 2) / #normal
	local function want(ok, what) if not ok then bad = bad + 1 print("  FAIL  " .. way .. ": " .. what) end end
	want(time >= 18 and time <= 60, ("a careful player needs %.1f s, wanted 18 to 60"):format(time))
	want(eyes <= 0.9, ("a careful player sets the alarm off %.2f times, wanted 0.9 at most"):format(eyes))
	want(tm / #normal > 0.9 and m == #b, "not every moment works")
	local _, rm = sum(runs, 1)
	want(rm / #runs >= 0.5, "somebody who just runs hardly ever gets out in the time: too hard for a first-timer")
end
if arg[3] then local keys = {} for k in pairs(where) do keys[#keys + 1] = k end table.sort(keys) for _, k in ipairs(keys) do if arg[3] == "show" or not k:find("stuck") then print(("  %-24s %d"):format(k, where[k])) end end end
for _, e in ipairs(F.errors) do bad = bad + 1 print("ERROR " .. e) end
print(bad == 0 and "ALL FOUR WAYS WORK" or bad .. " things to look at")
os.exit(bad == 0 and 0 or 1)
