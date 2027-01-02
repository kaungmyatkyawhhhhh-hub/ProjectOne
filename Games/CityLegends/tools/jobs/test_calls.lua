-- test_calls.lua: the fires of the city (server/WorkCalls, WorkFire, WorkEpc) without Roblox around: nobody chooses, one is always near,
-- any other one may be taken, two at one fire share it, nothing burns twice as fast, an old one goes out, a closed one is off the map.
local Calls, Fire, Epc, D = require("WorkCalls"), require("WorkFire"), require("WorkEpc"), require("WorkData")
local bad = 0
local function check(ok, what) if not ok then bad = bad + 1 end print((ok and "ok    " or "FAIL  ") .. what) end
math.randomseed(5)
local roll = function(a, b) return math.random(a, b) end
local V = Vector3.new
local folder = function() return R.services.ReplicatedStorage:FindFirstChild("CityCalls") end
local function count(job) local n = 0 for _, c in ipairs(folder():GetChildren()) do if c:GetAttribute("Job") == job then n = n + 1 end end return n end
local now = 1000
for i = 0, 20 do Calls.tick(now + i * 2, roll) end now = now + 42
check(count("fire") == D.Call.many.fire and count("epc") == D.Call.many.epc, "the city burns by itself: " .. count("fire") .. " fires, " .. count("epc") .. " power cuts")
local function man(pos) local m = { w = {}, paid = 0, got = {} } m.e = function(p, dt, tool, car) return { now = now, dt = dt or 0.2, pos = p, car = car, tool = tool, roll = roll, pay = function(a) m.paid = m.paid + a end, send = function(x) m.got[x.kind] = (m.got[x.kind] or 0) + 1 end } end Fire.new(m.w, m.e(nil, 0, nil, pos)) return m end
local far, worst = 0, 0
for i = 1, 60 do local s = D.Fires[roll(1, #D.Fires)] local m = man(s.pos + V(60, 0, 20)) local d = (m.w.task.pos - s.pos).Magnitude worst = math.max(worst, d) if m.w.task.phase ~= "drive" then far = far + 1 end end
check(far == 0 and worst < D.fire.Near[2] + 70, "at once on the way, never further than " .. math.floor(worst) .. " studs")
check(count("fire") <= D.Call.many.fire + 1, "the map stays calm: " .. count("fire"))
-- he touches another one
local m = man(D.Fires[1].pos + V(50, 0, 0))
local other for _, c in ipairs(folder():GetChildren()) do if c:GetAttribute("Job") == "fire" and c.Name ~= m.w.call.id then other = c end end
check(Fire.act(m.w, m.e(nil), "go", other.Name).ok and m.w.task.pos == other:GetAttribute("At"), "another one on the map: the line leads there")
check(not Fire.act(m.w, m.e(nil), "go", "nonsense").ok and not Fire.act(m.w, m.e(nil), "go", nil).ok, "rubbish: no")
-- one man puts it out
local function aimAt(p, t) return (t + V(0, 1.2, 0) - (p + V(0, 1.5, 0))).Unit end
local function fight(men, secs)
	local t0 = now
	while now - t0 < secs do now = now + 0.2
		local open = false
		for _, x in ipairs(men) do local t = x.w.task if t.phase == "fight" then open = true
			local f = t.call.f local i = nil for k, hp in ipairs(f.hp) do if hp > 0 and (not i or k % #men == x.k % #men) then i = k end end
			if i then x.w.spray = { dir = aimAt(x.at, f.at[i]), at = now } end end
			local before = t.phase x.changed = Fire.step(x.w, x.e(x.at, 0.2, D.fire.Right[x.w.task.kind], x.at)) end
		if not open then return now - t0 end
	end
	return nil
end
m.at, m.k = m.w.task.pos + V(14, 0, 0), 0 now = now + 0.2
local id = m.w.call.id Fire.step(m.w, m.e(m.at, 0.2, "water", m.at))
check(m.w.task.phase == "fight", "on foot beside it: the fight begins")
local alone = fight({ m }, 90)
check(alone and m.paid > 0 and not folder():FindFirstChild(id), "put out alone in " .. tostring(alone and math.floor(alone)) .. " s, paid " .. math.floor(m.paid) .. ", off the map")
check(m.w.task.phase == "rest" and not m.w.task.lost, "then the short rest")
-- two at one fire
local a = man(D.Fires[1 + 40 % #D.Fires].pos + V(50, 0, 0)) local b = man(D.Fires[1 + 40 % #D.Fires].pos + V(50, 0, 0))
check(a.w.call == b.w.call, "two in the same street go to the same fire")
a.at, b.at, a.k, b.k = a.w.task.pos + V(14, 0, 0), a.w.task.pos + V(-14, 0, 0), 0, 1
Fire.step(a.w, a.e(a.at, 0.2, "water", a.at)) Fire.step(b.w, b.e(b.at, 0.2, "water", b.at))
check(a.w.task.call.f == b.w.task.call.f and a.w.task.call.f ~= nil, "it is one fire with the same flames")
local two = fight({ a, b }, 90)
check(two and two < alone, "together faster: " .. tostring(two and math.floor(two)) .. " s") 
now = now + 0.2 Fire.step(a.w, a.e(a.at)) Fire.step(b.w, b.e(b.at))
check(a.paid > 0 and b.paid > 0, "both are paid: " .. math.floor(a.paid) .. " and " .. math.floor(b.paid))
-- an onlooker gets nothing and is led on
local c = man(D.Fires[1 + 80 % #D.Fires].pos + V(50, 0, 0)) local o = man(D.Fires[1 + 80 % #D.Fires].pos + V(50, 0, 0))
c.at, c.k, o.at, o.k = c.w.task.pos + V(14, 0, 0), 0, c.w.task.pos + V(20, 0, 20), 0
Fire.step(o.w, o.e(o.at)) Fire.step(c.w, c.e(c.at, 0.2, "water", c.at)) fight({ c }, 90) now = now + 0.2 Fire.step(o.w, o.e(o.at))
check(o.paid == 0 and o.w.task.phase == "drive", "who only looks on gets nothing, the line leads to the next one")
-- the speed of burning with one and with two who do nothing
local function burn(n) local men = {} for i = 1, n do men[i] = man(D.Fires[1 + 120 % #D.Fires].pos + V(50, 0, 0)) end local p = men[1].w.task.pos + V(20, 0, 0) for _, x in ipairs(men) do Fire.step(x.w, x.e(p)) end local f = men[1].w.task.call.f f.gas = nil
	for _ = 1, 25 do now = now + 0.2 for _, x in ipairs(men) do Fire.step(x.w, x.e(p)) end end local r = f.burnt Calls.close(men[1].w.task.call, "test") return r end
local one, twin = burn(1), burn(2)
check(math.abs(one - twin) < 0.5, ("two who look on don't make it burn faster: %.1f and %.1f"):format(one, twin))
-- old ones
now = now + D.Call.life + 400 for i = 0, 20 do Calls.tick(now + i * 2, roll) end
check(count("fire") == D.Call.many.fire, "old ones went out, new ones started: " .. count("fire"))
-- the electrician
local e = man(D.Boxes[1].pos) e.w = {} Epc.new(e.w, e.e(D.Boxes[5].pos + V(300, 0, 0)))
local box = e.w.call
check(e.w.task.phase == "drive" and Epc.view(e.w).call == box.id, "the electrician: on the way at once")
Epc.step(e.w, e.e(box.spot.pos + V(3, 0, 0)))
check(e.w.task.phase == "fix" and not folder():FindFirstChild(box.id), "at the box: it is his, off the map")
print(bad == 0 and "ALL GOOD" or bad .. " FAILED") os.exit(bad == 0 and 0 or 1, true)
