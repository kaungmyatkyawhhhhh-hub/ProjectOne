-- 11: robberies and guns (server/Rob, Guns, CashTruck): the hand games (shared/HandData), the bag, the shutter, the streak and the hour's limit, every
-- rule of a shot, the truck's bags; and what a good player makes a minute
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
getmetatable(Vector3.new(0, 0, 0)).Lerp = function(p, q, k) return p + (q - p) * k end
C.Robberies = { Locks = true, Shutter = true, Risk = true, Streak = true, Truck = true }
C.Guns = { On = true }
workspace.p.GetServerTimeNow = function() return 1e9 + R.now end
os.clock = function() return R.now end
local busy = {}
loaded.Activities = { isBusy = function(p) return busy[p] == true end }
loaded.HolyPlaces = { at = function(pos) return pos.X > 90000 end }
loaded.FirstDrive = { running = function(p) return p:GetAttribute("Guide") == 1 end }
loaded.RivieraTraffic = { build = function()
	local lanes = {}
	for _, r in ipairs(require("RobData").Truck.Routes) do
		local pts = {}
		for i = 0, 700 do pts[#pts + 1] = 0 pts[#pts + 1] = 30 pts[#pts + 1] = 20000 + r.way * i * 24 end
		lanes[#lanes + 1] = { road = require("RobData").Truck.Road, way = r.way, lane = r.lane, pts = pts }
	end
	return { lanesData = lanes }
end }
require("RobData") require("GunData") -- (they make their places with the stand-in's own CFrame)
CFrame = { new = function() return {} end, lookAt = function(p) return { Position = p } end, Angles = function() return {} end }
local box = { PointToObjectSpace = function(_, p) return p end }
box = setmetatable(box, { __mul = function(a) return a end })
local kit = { FindFirstChild = function(_, id) return (id == "kite" or id == "monsoon") and { Clone = function() return kitTool(id) end } or nil end }
R.services.ServerStorage = { FindFirstChild = function(_, n) return n == "GunKit" and kit or nil end, WaitForChild = function(_, n) return n == "GunKit" and kit or nil end }
ctx.playerCars = Instance.new("Folder")
ctx.goals = { feature = function() end }
local got, wanted, told = {}, {}, 0
local function remote(name) remotes[name] = { FireClient = function(_, p, m) got[p] = got[p] or {} if type(m) == "table" and rawget(m, "kind") then got[p][m.kind] = m got[p].n = (got[p].n or 0) + 1 end end, FireAllClients = function() end, OnServerEvent = R.signal() } end
for _, n in ipairs({ "RobPush", "GunPush", "GunFx", "TruckPush", "GunShot", "TruckCall" }) do remote(n) end
local Police = { onBusted = {}, getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n p:SetAttribute("Wanted", n) end,
	mayRob = function(p) return p:GetAttribute("Officer") == nil and p:GetAttribute("Lockup") == nil end, robbed = function() told = told + 1 end }
workspace:SetAttribute("Dropoff", Vector3.new(0, 0, 0))
workspace:SetAttribute("Dropoff2", Vector3.new(20000, 0, 0))
loaded.Luxe = nil
local boost = 1.4 -- (level 20)
loaded.Luxe = { addLoot = function(p, n, cap) local c = p:GetAttribute("Loot") or 0 local t = math.max(c, math.min(cap, c + math.floor(n))) p:SetAttribute("Loot", t > 0 and t or nil) return t, t - c end,
	levelBoost = function(_, n) return math.floor(n * boost) end, fire = function() end }
local D, G = require("RobData"), require("GunData")
local Rob, Guns, Truck = require("Rob"), require("Guns"), require("CashTruck")
Rob.init(ctx, Police) Guns.init(ctx, Police)
local T0 = R.now
Truck.init(ctx, Police)
local function rob(p, what, a) return remotes.RobCall.OnServerInvoke(p, what, a) end
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "hotbar.lua")
local function gun(p, what, a) if what == "out" then return press(p, a, got) end return remotes.GunCall.OnServerInvoke(p, what, a) end

local walk = body
local function drive(p, pos, sps) noBody(p) cars[p] = cars[p] or newCar("kio_ev6") at(cars[p], pos, sps) end
local function person(id) local p = newPlayer(id, "P" .. id) got[p] = {} R.services.Players.PlayerAdded:Fire(p) return p end
local function lock(p, kind, o) o = o or {} o.kind = kind o.at = o.at or p.Character.root.Position o.miss = o.miss or function() end o.done = o.done or function() end return Rob.openLock(p, o) end
local H = require("HandData")
local function at_(p, dt) R.run(math.max(0, got[p].lock.t0 + dt - (1e9 + R.now)) + 0.03) end -- waits until dt s after its start
local function send(p, a) a.t = a.t or 1e9 + R.now return rob(p, "hand", a) end
-- plays the open one: how = nil: well, "bad": the thing that makes a noise, once
local play = {
	catch = function(p, l, how)
		local n = 0
		for i, note in ipairs(l.p.notes) do
			if (not note.red) or how == "bad" then
				if got[p].lock ~= l then return n end
				at_(p, note.t + 0.5)
				if send(p, { i = i }) == "good" then n = n + 1 end
			end
		end
		R.run(3)
		return n
	end,
	dial = function(p, l, how)
		if how == "bad" then at_(p, 0.6) return send(p, { loud = true }) end
		at_(p, l.p.turn / 200)
		return send(p, { turned = l.p.turn + 3 })
	end,
	grab = function(p, l, how)
		local dt, left = 0.1, l.p.taps
		if how == "bad" then
			at_(p, l.p.looks[1][1] + 0.3)
			return send(p, { taps = { l.p.looks[1][1] + 0.2, l.p.looks[1][1] + 0.3 } })
		end
		while left > 0 and got[p].lock == l and dt < 40 do
			local taps = {}
			for _ = 1, 3 do
				if not H.camera(l.p, dt) and left > 0 then taps[#taps + 1] = dt left = left - 1 end
				dt = dt + 0.12
			end
			at_(p, dt)
			if #taps > 0 then send(p, { taps = taps }) end
		end
		return dt
	end,
	cut = function(p, l, how)
		if how == "bad" then at_(p, 0.6) return send(p, { loud = true }) end
		local path = {}
		for a = 5, 360, 8 do for _, v in ipairs({ a, H.radius(l.p, a) + 0.05, a / 200 }) do path[#path + 1] = v end end
		at_(p, 1.9)
		return send(p, { path = path }), path
	end,
}
local function hands(p, how) local l = got[p].lock return play[l.game](p, l, how) end

---------------- the hand games
local p = person(1) walk(p, Vector3.new(100, 0, 0))
local done, miss, off, good = 0, 0, 0, 0
local function count(o) o = o or {} o.done = function() done = done + 1 end o.miss = function() miss = miss + 1 end o.letgo = function() off = off + 1 end o.good = o.good or function() good = good + 1 return true end return o end
local function zero() done, miss, off, good = 0, 0, 0, 0 end
local function tries(kind, o, name, fn) for _ = 1, 25 do zero() assert(lock(p, kind, count(o and { hands = o.hands, narrow = o.narrow }))) local ok, why = fn() Rob.letgo(p) R.run(1) if not ok then check("honest", name, false, why) return end end check("honest", name, true) end
tries("atm", nil, "ATM: every note he snatches is his, no alarm", function() local n = hands(p) return n == H.Notes and good == n and miss == 0 and done == 1, n end)
tries("atm", nil, "ATM: the red packs are heard, the notes stay his", function() hands(p, "bad") return good == H.Notes and miss >= H.Reds - 1, miss end) -- (two in one moment are one noise)
tries("vault", nil, "vault: four numbers", function() for k = 1, 4 do if got[p].lock.k ~= k or hands(p) ~= "good" then return false, k end end return done == 1 and miss == 0 end)
tries("vault", nil, "vault: too fast is heard, and it still opens", function() hands(p, "bad") for _ = 1, 4 do hands(p) end return done == 1 and miss == 1 end)
local slow = 0
tries("cart", { hands = 3 }, "cart: 24 good taps are three handfuls, none while it looks", function() slow = math.max(slow, hands(p)) return done == 1 and good == 3 and miss == 0, good .. " " .. miss end)
info(string.format("a cart at 8 taps a second: %.0f s at the most", slow))
tries("cart", { hands = 3 }, "cart: a tap while it looks is heard once a look", function() hands(p, "bad") return miss == 1 and good == 0, miss end)
tries("scoop", nil, "broken case: only fast", function() hands(p) return done == 1 and miss == 0 end)
tries("case", { narrow = 0.6 }, "case: along the narrowest line", function() return hands(p) == "good" and done == 1 and miss == 0 end)
tries("dome", nil, "dome: two of them", function() hands(p) hands(p) return done == 1 end)
zero() lock(p, "atm", count()) walk(p, Vector3.new(200, 0, 0)) R.run(0.6)
check("honest", "walks away: it closes, free for the next", off == 1)

lock(p, "atm", count()) zero()
local l = got[p].lock
check("cheat", "from the future, before the start, no number, no note, a text", not send(p, { i = 1, t = l.t0 + 99 }) and not send(p, { i = 1, t = l.t0 - 1 }) and not send(p, { i = 1, t = 0 / 0 }) and not rob(p, "hand", "x") and not send(p, { i = 99, t = 1e9 + R.now }) and good == 0)
at_(p, 0.2) for _ = 1, 20 do send(p, { i = 1 }) for i = 5, 15 do send(p, { i = i }) end end
check("cheat", "the same note twenty times, notes that aren't out yet", good == 1, good)
check("cheat", "a second one at the same time", not lock(p, "vault", count()))
walk(p, Vector3.new(260, 0, 0)) check("cheat", "from far away", not send(p, { i = 2 })) walk(p, Vector3.new(200, 0, 0)) Rob.letgo(p) R.run(1)
zero() lock(p, "vault", count()) l = got[p].lock at_(p, 0.02)
check("cheat", "the vault's number in no time: heard, not opened", send(p, { turned = l.p.turn }) == "miss" and got[p].lock.k == 1 and miss == 1)
check("cheat", "a wrong number, no number", not send(p, { turned = l.p.turn + 40 }) and not send(p, { turned = 0 / 0 }) and not send(p, {})) Rob.letgo(p) R.run(1)
zero() lock(p, "scoop", count()) l = got[p].lock at_(p, 0.3)
do local all = {} for i = 1, 40 do all[i] = 0.001 * i end send(p, { taps = all }) send(p, { taps = all }) end
check("cheat", "forty taps in a blink: one", good == 0 and done == 0) at_(p, 0.6) Rob.letgo(p) R.run(1)
zero() lock(p, "cart", count({ hands = 3 })) l = got[p].lock at_(p, 0.2)
do local n = 0 while n < 300 and got[p].lock == l do local t = 1e9 + R.now - l.t0 send(p, { taps = { t - 0.12, t - 0.06, t } }) R.run(0.1) n = n + 1 end end
check("cheat", "hammers through every look: heard", miss >= 1, miss) Rob.letgo(p) R.run(1)
zero() lock(p, "case", count({ narrow = 1 })) l = got[p].lock
local path
path = {} for a = 5, 360, 8 do for _, v in ipairs({ a, H.radius(l.p, a), a / 200 }) do path[#path + 1] = v end end
at_(p, 0.1) check("cheat", "a whole cut in a tenth of a second", not send(p, { path = path }))
at_(p, 2) local part, far, jump = {}, {}, {}
for i = 1, #path do part[i] = path[i] far[i] = path[i] end
for i = #path, #path / 2, -1 do part[i] = nil end while #part % 3 ~= 0 do part[#part] = nil end
for i = 2, #far, 3 do far[i] = far[i] + 0.4 end
for i = 1, #path, 3 do if (i // 3) % 5 == 0 then for k = 0, 2 do jump[#jump + 1] = path[i + k] end end end while #jump < 30 do jump[#jump + 1] = 1 end
check("cheat", "half a cut, beside the line, with jumps, no table, a text in it", not send(p, { path = part }) and not send(p, { path = far }) and not send(p, { path = jump }) and not send(p, { path = 5 }) and not send(p, { path = { "a", "b", "c" } }) and done == 0)
check("honest", "...and the right one still counts", send(p, { path = path }) == "good" and done == 1) R.run(1)

---------------- the bag
p = person(2) drive(p, Vector3.new(5250, 0, 0))
Rob.addLoot(p, 10000, 15000, true)
local late = p:GetAttribute("LootMelt") - (1e9 + R.now)
check("honest", "loud: time for the way to the nearest drop-off, and 14 s", math.abs(late - 5250 / D.Sps - D.Grace) < 0.5, string.format("%.0f s", late))
Rob.hit(p) Rob.hit(p)
check("honest", "a crash takes nothing out of the bag (owner, 28 Dec)", p:GetAttribute("Loot") == 10000, p:GetAttribute("Loot"))
R.run(late + 10)
local now = p:GetAttribute("Loot")
check("honest", "10 s late: about a tenth of it gone", now < 9150 and now > 8750, now)
R.run(300)
check("honest", "the bag never goes under its floor", p:GetAttribute("Loot") == 4000, p:GetAttribute("Loot"))
local cash, lines = Rob.payout(p, p:GetAttribute("Loot"))
check("honest", "the card's lines add up to the pay", lines.bag - lines.crash - lines.late - lines.shot + lines.extra - lines.limit == cash and cash == 4000 and p:GetAttribute("Loot") == nil)
Rob.addLoot(p, 1000, 15000)
check("honest", "a quiet bag has no clock", p:GetAttribute("LootMelt") == nil)
cash, lines = Rob.payout(p, 1000)
check("honest", "the second bag in time: x1.1", cash == 1100 and lines.streak == 2, cash)
R.run(D.StreakTime + 5) Rob.addLoot(p, 1000, 15000)
check("honest", "too late for the streak: x1 again", (Rob.payout(p, 1000)) == 1000)
Rob.addLoot(p, 1000, 15000) Rob.payout(p, 1000) Rob.addLoot(p, 1000, 15000) for _, f in ipairs(Police.onBusted) do f(p) end p:SetAttribute("Loot", nil) R.run(1)
Rob.addLoot(p, 1000, 15000)
check("honest", "caught: the streak starts again", (Rob.payout(p, 1000)) == 1000)
local all = 0
for _ = 1, 40 do Rob.addLoot(p, 15000, 15000) all = all + (Rob.payout(p, 15000)) end
check("cheat", "forty full bags in an hour (nobody can): the limit, then a tenth", all < D.Hour * 1.5, money(all))

---------------- the shutter
local out = { Position = Vector3.new(0, 0, 500) }
Rob.addShutter("bank", { cf = box, size = Vector3.new(80, 80, 80), out = out, doorCF = setmetatable({}, { __mul = function(a) return a end }), doorSize = Vector3.new(10, 10, 1) })
local a, b = person(3), person(4)
walk(a, Vector3.new(0, 0, 0)) walk(b, Vector3.new(100, 0, 0))
Rob.addLoot(a, 5000, 15000) Rob.addLoot(b, 5000, 15000)
Rob.startShutter("bank", 50) Rob.startShutter("bank", 500)
Rob.moveShutter("bank", 5)
R.run(53)
check("honest", "still time: nothing lost", a:GetAttribute("Loot") == 5000)
R.run(4)
check("honest", "inside when it is down: the bag is gone and you stand outside", a:GetAttribute("Loot") == nil and got[a].locked ~= nil and a.Character.root.Position.Z == 500)
check("honest", "out in time: you keep it", b:GetAttribute("Loot") == 5000)
R.run(20)
check("honest", "open again later", Rob.shutterLeft("bank") == nil)

-- no way round the shutter
local rideOut, dies, runs = person(21), person(22), person(23)
for _, q in ipairs({ rideOut, dies, runs }) do walk(q, Vector3.new(0, 0, 30)) Rob.addLoot(q, 5000, 15000) end
Rob.startShutter("bank", 50) R.run(2)
check("honest", "in there: known", Rob.trapped(rideOut) == "bank")
drive(rideOut, Vector3.new(900, 0, 0), 0) dies.Character.hum.Health = 0
for i = 1, 12 do walk(runs, Vector3.new(0, 0, 30 + i * 4)) R.run(0.25) end
check("cheat", "a car called in there, far away in a blink: the bag is gone", rideOut:GetAttribute("Loot") == nil)
check("cheat", "falls over in there to stand up outside: the bag is gone", dies:GetAttribute("Loot") == nil)
check("honest", "runs out of the door: he keeps it", runs:GetAttribute("Loot") == 5000)
R.run(80)

-- one nobody plays, and one that a police player holds
p = person(24) walk(p, Vector3.new(700, 0, 0)) zero()
lock(p, "vault", count()) R.run(D.LockTime + 3)
check("cheat", "stands at a lock for ever: it lets go", off == 1)
zero() lock(p, "vault", count()) for _ = 1, 8 do R.run(15) send(p, { turned = 1 }) end
check("cheat", "looks busy at a lock for ever: it lets go too", off == 1, off)
zero() lock(p, "vault", count()) for _ = 1, 3 do R.run(15) send(p, { turned = 1 }) end
check("honest", "a slow beginner at the wheel stays in after 45 s", off == 0, off) Rob.letgo(p) R.run(1)
lock(p, "atm", count()) p:SetAttribute("Officer", true)
at_(p, 0.3) check("cheat", "becomes police with it open: no robbery", send(p, { i = 1 }) == false and done == 0)
R.run(1) check("honest", "...and the lock is free", off == 2)

---------------- shots
local function arm(q, pos) walk(q, G.Store) assert(gun(q, "pick", "kite").ok) q.Character.hum:UnequipTools() walk(q, pos) assert(gun(q, "out") == true, "gun not out") end
local EAST = Vector3.new(1, 0, 0)
local function if_(c, a, b) if c then return a end return b end
local function fire(q, dir) remotes.GunShot.OnServerEvent:Fire(q, dir or EAST) end
local hits = 0
local here = Vector3.new(0, 1.5, 3000)
Guns.target("t", { at = function() return Vector3.new(50, 1.5, 3000) end, radius = 2, hit = function(_, n) hits = hits + n return 1, 1 end })
p = person(5) walk(p, Vector3.new(0, 0, 3000))
fire(p) check("cheat", "shoots without a gun", hits == 0)
check("cheat", "draws a gun he doesn't have", gun(p, "out") == "none")
arm(p, Vector3.new(0, 0, 3000))
fire(p) check("honest", "a shot at the target counts", hits == 1)
for _ = 1, 50 do fire(p) end
check("cheat", "50 shots in one moment: only the first", hits == 1, hits)
R.run(1)
local h0, t0 = hits, R.now
while R.now < t0 + 60 do fire(p) R.run(0.05) end
local most = 60 / (G.Guns.kite.mag * G.Guns.kite.gap + G.Guns.kite.reload - G.Guns.kite.gap) * G.Guns.kite.mag
check("cheat", "a minute of fastest firing: not more than its magazine and reload allow", hits - h0 <= most * 1.1, (hits - h0) .. " of " .. math.floor(most))
-- a shaky connection: every shot 0 to 0.12 s late, four magazines
R.run(3) h0 = hits
do
	math.randomseed(7)
	local send, last, sent = R.now, 0, 0
	for _ = 1, 4 do
		for i = 1, G.Guns.kite.mag do
			local comes = math.max(last, send + math.random() * 0.12)
			R.run(comes - R.now) last = R.now sent = sent + 1 fire(p)
			send = send + (if_(i == G.Guns.kite.mag, G.Guns.kite.reload, G.Guns.kite.gap))
		end
	end
	check("honest", "a shaky connection: every shot he hears counts", hits - h0 == sent, (hits - h0) .. " of " .. sent)
end
R.run(3) h0 = hits
fire(p, Vector3.new(-1, 0, 0)) R.run(1) fire(p, Vector3.new(0 / 0, 0, 0)) fire(p, "x") fire(p, Vector3.new(900, 0, 0))
check("cheat", "the wrong way, no number, a huge number: nothing", hits == h0)
R.run(3) walk(p, Vector3.new(-400, 0, 3000)) fire(p)
check("cheat", "out of range: nothing", hits == h0)
R.run(3) walk(p, Vector3.new(95000, 0, 0)) R.run(1)
check("honest", "near a holy place the gun goes away and stays away", p:GetAttribute("Gun") == nil and gun(p, "out") == "holy")
walk(p, Vector3.new(0, 0, 3000)) busy[p] = true
check("honest", "on a job: no gun", gun(p, "out") == "no") busy[p] = nil
p:SetAttribute("Guide", 1) check("honest", "in the first drive: no gun", gun(p, "out") == "no") p:SetAttribute("Guide", nil)
Guns.target("t", nil)

-- players: only police and wanted, only each other
local cop, thief, driver = person(6), person(7), person(8)
cop:SetAttribute("Officer", true)
local z = 6000
walk(thief, Vector3.new(20, 0, z)) drive(driver, Vector3.new(20, 0, z), 0)
walk(cop, Vector3.new(0, 0, z)) assert(gun(cop, "out") == true)
local caught = 0
Guns.onOfficerHit = function() caught = caught + 1 end
got[cop].hit = nil fire(cop) check("honest", "police can't hit somebody who isn't wanted, nor a driver", got[cop].hit == nil and caught == 0)
R.run(1) wanted[thief] = 2 Rob.addLoot(thief, 10000, 15000)
fire(cop) check("honest", "a wanted player: the catch bar and a part of the bag", caught == 1 and thief:GetAttribute("Loot") == 9700, thief:GetAttribute("Loot"))
local was = thief.Character.root.Position arm(thief, was)
R.run(3)
walk(driver, Vector3.new(0, 0, z - 20)) drive(driver, Vector3.new(0, 0, z - 20), 0)
for _ = 1, G.Shield do fire(thief, Vector3.new(-1, 0, 0)) R.run(1) end
check("honest", "five hits: the officer is dazed, and only for a while", cop:GetAttribute("Dazed") == true)
R.run(G.Dazed) check("honest", "...and back", cop:GetAttribute("Dazed") == nil)
R.run(3) got[thief].hit = nil fire(thief, Vector3.new(0, 0, -1)) check("honest", "a robber can't hit a driver", got[thief].hit == nil)
wanted[thief] = 0 R.run(3) got[thief].hit = nil fire(thief, Vector3.new(-1, 0, 0)) check("honest", "not wanted: no fight with the police", got[thief].hit == nil)
cop.p.Character = false thief.p.Character = false cars[cop], cars[thief], cars[driver] = nil, nil, nil

-- buying
p = person(9) walk(p, G.Store) PD.get(p).Cash = 1000
check("honest", "the Kite costs nothing", gun(p, "pick", "kite").ok == true and PD.get(p).Cash == 1000)
check("cheat", "the Monsoon without the cash", gun(p, "pick", "monsoon").why == "cash" and PD.get(p).Guns.monsoon == nil)
PD.get(p).Cash = 50000 gun(p, "pick", "monsoon") gun(p, "pick", "monsoon")
check("honest", "the Monsoon: paid once, kept", PD.get(p).Cash == 50000 - G.Guns.monsoon.price and PD.get(p).Guns.monsoon == true, money(PD.get(p).Cash))
walk(p, Vector3.new(5000, 0, 0)) check("cheat", "buys from far away", gun(p, "pick", "kite").ok == false)
p.p.Character = false

---------------- the truck
local Path = require("TruckPath")
local function waitTruck() while workspace:GetAttribute("TruckStart") do R.run(1) end while not workspace:GetAttribute("TruckStart") do R.run(1) end end -- (a fresh one)
waitTruck()
local function chase(list, seconds, firing, beside) -- drives behind it in the lane of its lock (beside: never), shoots, runs over the bags
	local stop = R.now + seconds
	while R.now < stop do
		local pos, dir = Path.now(1e9 + R.now)
		if not pos then R.run(0.1) return end
		for _, q in ipairs(list) do
			local at0 = Path.lane(1e9 + R.now, 45)
			if beside or not firing then at0 = pos - dir * 45 + dir:Cross(Vector3.yAxis) * (if_(beside, -Path.spot(1e9 + R.now) * D.Truck.SpotOff + if_(Path.spot(1e9 + R.now) == 0, D.Truck.SpotOff, 0), 0)) end
			drive(q, Vector3.new(at0.X, at0.Y, at0.Z), 78)
			if firing then remotes.GunShot.OnServerEvent:Fire(q, dir) end
		end
		R.run(0.1)
	end
end
local x, y, w = person(10), person(11), person(12)
carry(x, PD, { "kite" }) carry(y, PD, { "kite" })
for _, q in ipairs({ x, y, w }) do drive(q, Vector3.new(0, 30, 0), 0) end
local still = Path.now(1e9 + R.now)
drive(x, Vector3.new(still.X, still.Y, still.Z), 0) at(cars[x], still + Vector3.new(0, 0, 30), 0) for _ = 1, 40 do remotes.GunShot.OnServerEvent:Fire(x, Vector3.new(0, 0, -1)) remotes.GunShot.OnServerEvent:Fire(x, Vector3.new(0, 0, 1)) R.run(0.3) end
check("cheat", "shoots the truck while it still waits: nothing", workspace:GetAttribute("TruckOpen") == nil and wanted[x] == nil)
R.run(math.max(0, workspace:GetAttribute("TruckStart") - (1e9 + R.now)) + 1)
do
	local pos, dir = Path.now(1e9 + R.now)
	local ahead = pos + dir * 60 drive(x, Vector3.new(ahead.X, ahead.Y, ahead.Z), 78)
	remotes.GunShot.OnServerEvent:Fire(x, dir * -1)
	check("cheat", "from in front of it: nothing", wanted[x] == nil)
	R.run(2)
end
local before = R.now
while not workspace:GetAttribute("TruckOpen") and R.now < before + 60 do chase({ x, y }, 0.1, true) end
check("honest", "two robbers open it together", workspace:GetAttribute("TruckOpen") ~= nil, string.format("%.0f s", R.now - before))
chase({ x, y, w }, D.Truck.Bags * D.Truck.BagEvery + 4, false)
local lx, ly = x:GetAttribute("Loot") or 0, y:GetAttribute("Loot") or 0
check("honest", "each has his own bags, all of them", lx >= D.Truck.Bags * D.Truck.Min * boost and ly >= D.Truck.Bags * D.Truck.Min * boost or lx == C.Bank.MaxLoot, money(lx) .. " and " .. money(ly))
check("cheat", "somebody who didn't hit it gets nothing", w:GetAttribute("Loot") == nil)
check("honest", "stars for both", wanted[x] == D.Truck.Stars and wanted[y] == D.Truck.Stars and wanted[w] == nil)
for _, q in ipairs({ x, y, w }) do cars[q] = nil q:SetAttribute("Loot", nil) end
local function alone(id, beside)
	waitTruck()
	local q = person(id) carry(q, PD, { "kite" })
	R.run(math.max(0, workspace:GetAttribute("TruckStart") - (1e9 + R.now)) + 1)
	local since = R.now
	while not workspace:GetAttribute("TruckOpen") and R.now < since + 60 do chase({ q }, 0.1, true, beside) end
	cars[q] = nil
	return R.now - since
end
local lane, off_ = alone(13, false), alone(14, true)
check("honest", "alone: three times as quick from the lane of the lock", lane > 5 and lane < 11 and off_ > lane * 2 and off_ < 30, string.format("%.0f s, beside it %.0f s", lane, off_))

---------------- NEXT on the pay card brings you to the next robbery (Config.Robberies.Jump, Rob.jump)
do
	local j = person(77)
	j:SetAttribute("CopNear", nil)
	Rob.addLoot(j, 1000, 15000) Rob.payout(j, 1000) j:SetAttribute("Loot", nil)
	check("cheat", "switched off: nobody is brought anywhere", Rob.jump(j, "bank", true) == nil)
	C.Robberies.Jump = true
	check("cheat", "a place that isn't on the list", Rob.jump(j, "gems", true) == nil and Rob.jump(j, "x", true) == nil)
	j:SetAttribute("CopNear", true)
	check("cheat", "not away from a police player close by", Rob.jump(j, "bank", true) == nil)
	j:SetAttribute("CopNear", nil)
	workspace:SetAttribute("Rob_bank", 1)
	check("honest", "a place that is shut", Rob.jump(j, "bank", true) == nil)
	workspace:SetAttribute("Rob_bank", nil)
	check("honest", "the card asks for the streets, then he goes", Rob.jump(j, "bank", false) ~= nil)
	check("cheat", "asks for streets again and again: once", Rob.jump(j, "bank", false) == nil and Rob.jump(j, "atm1", false) == nil)
	local cop = person(78) cop:SetAttribute("Officer", 1)
	walk(j, Vector3.new(0, 0, -60000)) walk(cop, Vector3.new(D.JumpCop - 10, 0, -60000)) -- (far from the older tests' officers)
	check("cheat", "a police player still on his track: no way out by the card", Rob.jump(j, "bank", true) == nil)
	walk(cop, D.Jump.bank[1] + Vector3.new(200, 0, 0))
	check("honest", "a police player waits at the bank: he isn't put in front of him", Rob.jump(j, "bank", true) == nil)
	walk(cop, Vector3.new(-90000, 0, 0))
	local first = Rob.jump(j, "bank", true)
	check("honest", "the police far away: he goes", first ~= nil)
	check("cheat", "one pay, one trip", Rob.jump(j, "atm1", true) == nil)
	Rob.jumpBack(j) -- (31 Dec: Main.server refused him: "Get in your car first")
	check("honest", "refused after all: NEXT is still his, once", Rob.jump(j, "atm1", true) ~= nil and Rob.jump(j, "atm1", true) == nil)
	local j2 = person(79) walk(j2, Vector3.new(0, 0, -60000))
	Rob.addLoot(j2, 1000, 15000) Rob.payout(j2, 1000) j2:SetAttribute("Loot", nil)
	local second = Rob.jump(j2, "bank", true)
	local gx, gz = second[1].X - first[1].X, second[1].Z - first[1].Z
	check("honest", "a friend right after him comes out behind him, not in him", (gx * gx + gz * gz) ^ 0.5 > 20, string.format("%.0f studs", (gx * gx + gz * gz) ^ 0.5))
	cop:SetAttribute("Officer", nil)
	Rob.addLoot(j, 1000, 15000) Rob.payout(j, 1000) j:SetAttribute("Loot", nil) R.run(D.JumpTime + 1)
	check("cheat", "later on it is no free taxi", Rob.jump(j, "atm1", true) == nil)
	for id, at in pairs(D.Jump) do
		local home
		for _, l in ipairs({ require("CrimeData").Atms, require("CrimeData").Places }) do for _, q in ipairs(l) do if q.id == id then home = q end end end
		local dx, dz = home.pos.X - at[1].X, home.pos.Z - at[1].Z
		check("honest", id .. ": the car comes out before the door and looks at it", dx * at[2].X + dz * at[2].Z > 60 and dx * dx + dz * dz < 230 ^ 2, string.format("%.0f studs", (dx * dx + dz * dz) ^ 0.5))
	end
	C.Robberies.Jump = nil
end

---------------- the truck without a gun: the cable (1 Jan)
local hookOn = function(q) remotes.TruckCall.OnServerEvent:Fire(q) end
local way = Path.way(1)
info(string.format("the truck's ways: %.0f s and %.0f s of road", way.length / D.Truck.Sps, Path.way(2).length / D.Truck.Sps))
local function behind(q, back, side) -- side 0 = in the lane of its lock, 1 = the other side of the doors
	local t = 1e9 + R.now
	local pos, dir = Path.now(t)
	if not pos then return false end
	local p0 = Path.lane(t, back)
	if side ~= 0 then p0 = pos - dir * back + dir:Cross(Vector3.yAxis) * (Path.spot(t) == 0 and side * 7 or -Path.spot(t) * 5) end
	drive(q, Vector3.new(p0.X, p0.Y, p0.Z), 78)
	return true
end
local function fresh(id)
	waitTruck()
	local q = person(id)
	R.run(math.max(0, workspace:GetAttribute("TruckStart") - (1e9 + R.now)) + 1)
	return q
end
local function pulls(q, side, most, slow) -- slow = s until he follows when the lock slides
	local since, at0, want = R.now, Path.spot(1e9 + R.now), R.now
	while not workspace:GetAttribute("TruckOpen") and R.now < since + most do
		local spot = Path.spot(1e9 + R.now)
		if spot ~= at0 then at0, want = spot, R.now + (slow or 0) end
		if not behind(q, 25, R.now < want and 1 or side) then break end
		R.run(0.1)
	end
	return R.now - since
end
p = fresh(21) behind(p, 25, 0) R.run(0.1)
check("honest", "behind the truck without touching anything: no star", wanted[p] == nil and not p:GetAttribute("Hooked"))
R.run(2) behind(p, 70, 0) hookOn(p) check("cheat", "throws the hook from too far", not p:GetAttribute("Hooked"))
behind(p, 25, 0) hookOn(p)
check("honest", "the hook holds: stars, and the police hear it", p:GetAttribute("Hooked") == true and wanted[p] == D.Truck.Stars)
local quickest = pulls(p, 0, 90, 0.5)
check("honest", "alone, half a second late every time: open in 18 to 30 s, its way is longer than that", workspace:GetAttribute("TruckOpen") ~= nil and quickest >= 17 and quickest <= 30 and Path.way(1).length / D.Truck.Run > 120, string.format("%.0f s", quickest))
check("honest", "the cable is off again", p:GetAttribute("Hooked") == nil)
chase({ p }, D.Truck.Bags * D.Truck.BagEvery + 4, false)
check("honest", "all the bags fall before the truck is gone", (p:GetAttribute("Loot") or 0) >= D.Truck.Bags * D.Truck.Min * boost * 0.99, money(p:GetAttribute("Loot") or 0))
cars[p] = nil p:SetAttribute("Loot", nil)
p = fresh(22) behind(p, 25, 0) hookOn(p) local plain = pulls(p, 1, 60)
check("honest", "1 Jan: never in the light, only close behind it: it opens too, slower", workspace:GetAttribute("TruckOpen") ~= nil and plain > quickest * 1.3 and plain < 42, string.format("%.0f s", plain))
chase({ p }, D.Truck.Bags * D.Truck.BagEvery + 4, false) cars[p] = nil p:SetAttribute("Loot", nil)
p = fresh(24) behind(p, 25, 0) hookOn(p)
local function far(back, side, s) local stop = R.now + s while R.now < stop do local pos, dir = Path.now(1e9 + R.now) local q = pos - dir * back + dir:Cross(Vector3.yAxis) * side drive(p, Vector3.new(q.X, q.Y, q.Z), 78) R.run(0.1) end end
far(25, 14, 20) check("honest", "two lanes beside it, or next to it: nothing moves", (workspace:GetAttribute("TruckDoors") or 1) > 0.95, workspace:GetAttribute("TruckDoors"))
far(95, 0, 0.8) far(40, 0, 0.5) check("honest", "1 Jan: one moment too far: the cable holds", p:GetAttribute("Hooked") == true)
far(95, 0, 2)
check("honest", "falls back too far: the cable tears", p:GetAttribute("Hooked") == nil and got[p].torn ~= nil)
cars[p] = nil
p = fresh(23) p:SetAttribute("Officer", true) behind(p, 25, 0) hookOn(p)
check("cheat", "a police player hooks it", p:GetAttribute("Hooked") == nil) p:SetAttribute("Officer", nil)
p:SetAttribute("Loot", C.Bank.MaxLoot) hookOn(p) check("cheat", "with a full bag", p:GetAttribute("Hooked") == nil) p:SetAttribute("Loot", nil)
cars[p] = nil hookOn(p) check("cheat", "without a car", p:GetAttribute("Hooked") == nil)
-- a truck somebody paid for
while workspace:GetAttribute("TruckStart") do R.run(1) end R.run(40)
PD.get(p).Loaded, PD.get(p).Rewards = true, { TruckCalls = 1 }
R.run(8)
check("honest", "a truck he called: it comes now, and is used up", workspace:GetAttribute("TruckStart") ~= nil and PD.get(p).Rewards.TruckCalls == 0)
R.run(200) check("honest", "...only one", PD.get(p).Rewards.TruckCalls == 0)

-- a robber with more room in the bag
p = person(24) p:SetAttribute("BigBag", true) local plain = person(25)
check("honest", "the bigger bag: a fifth more room, for the others as before", Rob.cap(p) == math.floor(C.Bank.MaxLoot * 1.2 + 0.5) and Rob.cap(plain) == C.Bank.MaxLoot, money(Rob.cap(p)))
local sums = {}
for i, q in ipairs({ p, plain }) do local sum = 0 for _ = 1, 40 do q:SetAttribute("Loot", Rob.cap(q)) sum = sum + Rob.payout(q, Rob.cap(q)) q:SetAttribute("Loot", nil) R.run(60) end sums[i] = sum end
check("cheat", "the bigger bag, forty full ones in an hour: the same limit, past it a tenth", sums[1] <= sums[2] * 1.08, money(sums[1]) .. " / " .. money(sums[2]))


---------------- what a good player makes a minute (level 20, average luck): the pay of a visit / the time it takes
boost = 1.4
local mean = function(k, v) return (k + v) / 2 * boost end
local B, S, cd = C.Bank, C.Luxe.Showcase, require("CrimeData")
local mid = D.Streak[3]
local rows = {
	{ "one ATM after another, loud, every note", mean(cd.Atm.Min, cd.Atm.Max), 5 + 30 + 35, 1 }, -- (1 Jan: cash at once, so no drop-off and no streak)
	{ "the bank, quiet, out in time", math.min(B.MaxLoot, 12 * mean(B.GrabMin, B.GrabMax)), 12 + 60 + 20 + 80 + 150 }, -- (vault, carts, out, to the river, the way there)
	{ "the Gems Museum, ten cases", math.min(S.MaxLoot, 10 * mean(S.CaseMin, S.CaseMax)), 10 * 6 + 20 + 110 + 110 },
	{ "the cash truck, eleven bags", math.min(B.MaxLoot, 11 * mean(D.Truck.Min, D.Truck.Max)), 40 + 45 + 60 + 60 },
}
for _, r in ipairs(rows) do
	local per = r[2] * (r[4] or mid) / (r[3] / 60)
	info(string.format("%-34s %s a bag, %s a minute with a streak of 3", r[1], money(r[2]), money(per)))
	check("honest", "worth it next to a delivery ($1,370), not twice the bank", per > 900 and per < 5000)
end
-- with Jump: the bank every 5 minutes and cash machines in between (6 s black, no way there)
local bankS, atmS = 6 + 12 + 60 + 20 + 30 + 5, 6 + 5 + 25 + 20 + 5
local n = (300 - bankS) / atmS
info(string.format("with NEXT bringing you there: %s a minute with a streak of 3, %.0f%% of the time at the wheel (test only: lower the pay before it goes live)",
	money((math.min(B.MaxLoot, 12 * mean(B.GrabMin, B.GrabMax)) + n * mean(cd.Atm.Min, cd.Atm.Max)) * mid / 5), 100 * (30 + n * 20) / 300))
finish()
