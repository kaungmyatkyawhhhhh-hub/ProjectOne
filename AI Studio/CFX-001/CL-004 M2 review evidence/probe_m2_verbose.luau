-- CL-004 independent M2 probe: random input fuzz over whole sessions.
local Config = require("./src/shared/Config")
local Machine = require("./src/client/Core/Machine")
local LIMIT = 79200
local kinds = { "steer", "drop", "drop", "retry", "next", "door", "face", "final", "endSession", "summary" }
local fails, sessions, ships, outcomes = {}, 0, 0, {}
local function bad(seed, msg) table.insert(fails, ("seed %d: %s"):format(seed, msg)) end
local function nan(x) return x ~= x or x == math.huge or x == -math.huge end
for seed = 1, 40 do
	math.randomseed(seed)
	local m = Machine.new(Config)
	m:input("setup", "code", 1000 + seed)
	m:input("setup", "order", if seed % 2 == 0 then "swingFirst" else "rigidFirst")
	m:input("setup", "side", if seed % 3 == 0 then "left" else "right")
	m:input("start")
	local rate = ({ 0.002, 0.02, 0.2 })[seed % 3 + 1] -- idle, normal, button-mashing testers
	local prev, steps, ended = m.state, 0, false
	while steps < LIMIT + 600 do
		if math.random() < rate then
			local k = kinds[math.random(#kinds)]
			if k == "steer" then m:input(k, math.random() * 50 - 20)
			elseif k == "door" or k == "final" then m:input(k, if math.random() < 0.5 then "left" else "right")
			elseif k == "face" then m:input(k, math.random(1, 3), math.random(1, 5))
			elseif k == "endSession" then if math.random() < 0.002 then m:input(k) end
			else m:input(k) end
		end
		m:step(); steps += 1
		local st = m.state
		if st == "NEW_SHIP" and prev ~= "NEW_SHIP" and not m.session:canStartShip() and m.session.running then
			-- canStartShip is evaluated after entry; record only if the clock is already past the limit
			if m.session.clockTicks > m.session:limitTicks() then bad(seed, "NEW_SHIP after limit") end
		end
		local c = m.crane:state()
		if nan(c.x) or nan(c.theta) or nan(m.ship:state().roll) then bad(seed, "NaN at step " .. steps); break end
		if math.abs(c.theta) > Config.Pendulum.MaxTheta + 1e-9 then bad(seed, "theta beyond clamp") break end
		prev = st
		if st == "SESSION_END" then ended = true; break end
	end
	sessions += 1
	print(("seed %2d rate %.3f end %-12s steps %6d total %6d ships %d reason %s"):format(seed, rate, m.state, steps, m.session.totalTicks, #m.session.records, tostring(m.recorder.endReason or (m.recorder:summary() or {}).endReason)))
	if not ended then bad(seed, "session did not end by 22:00 + 10 s (state " .. m.state .. ")") end
	if m.session.totalTicks > LIMIT then bad(seed, "total ticks " .. m.session.totalTicks .. " > 79200") end
	for _, rec in m.session.records do
		ships += 1
		if rec.outcome == nil then bad(seed, "ship without outcome") end
		if rec.writes ~= 1 then bad(seed, "ship with " .. rec.writes .. " outcome writes") end
		outcomes[tostring(rec.outcome)] = (outcomes[tostring(rec.outcome)] or 0) + 1
	end
	local ok, err = pcall(function() return m.recorder:summary() end)
	if not ok then bad(seed, "summary() error: " .. tostring(err)) end
end
print(("sessions %d, ships %d, outcomes %s"):format(sessions, ships, (function()
	local t = {} for k, v in outcomes do table.insert(t, k .. "=" .. v) end table.sort(t) return table.concat(t, " ") end)()))
print(#fails == 0 and "ALL INVARIANTS HELD" or ("FAILURES: " .. #fails))
for i = 1, math.min(#fails, 15) do print("  " .. fails[i]) end
