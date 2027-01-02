-- 12: the gun ladder and the police's tools (server/Guns, Crime, the real PlayerData): who may hit whom, how long each gun takes to stop
-- somebody, speed cheats, the stun gun's slow and safe time, arrests with and without handcuffs, the two shops, save and load, the switch
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
debug.info = function() return "", 0 end
getmetatable(Vector3.new(0, 0, 0)).Lerp = function(p, q, k) return p + (q - p) * k end
C.Robberies = { Locks = true, Shutter = true, Risk = true, Streak = true, Truck = false }
C.Guns = { On = true }
workspace.p.GetServerTimeNow = function() return 1e9 + R.now end
os.clock = function() return R.now end
local store = {}
local function copy(v) if type(v) ~= "table" then return v end local o = {} for k, x in pairs(v) do o[k] = copy(x) end return o end
R.services.DataStoreService = { GetDataStore = function() return {
	GetAsync = function(_, k) return copy(store[k]) end,
	UpdateAsync = function(_, k, f) local new = f(copy(store[k])) if new ~= nil then store[k] = copy(new) end return new end,
} end }
R.services.HttpService = { GenerateGUID = function() return "g" .. R.now end }
local busy = {}
loaded.Activities = { isBusy = function(p) return busy[p] == true end }
loaded.HolyPlaces = { at = function(pos) return pos.X > 90000 end }
loaded.FirstDrive = { running = function(p) return p:GetAttribute("Guide") == 1 end }
loaded.OnFoot = {}
loaded.Luxe = { addLoot = function() return 0, 0 end, levelBoost = function(_, n) return n end, fire = function() end }
local PD = require("PlayerData")
local G, CD = require("GunData"), require("CrimeData")
require("RobData")
local cf = {} cf.__index = cf cf.__mul = function(a) return a end
CFrame = { new = function(x, y, z) return setmetatable({ Position = type(x) == "number" and Vector3.new(x, y, z) or x, Rotation = 1 }, cf) end, lookAt = function(p) return setmetatable({ Position = p, Rotation = 1 }, cf) end, Angles = function() return 1 end }
local kit = { FindFirstChild = function(_, id) return (id == "kite" or id == "monsoon") and { Clone = function() return kitTool(id) end } or nil end }
R.services.ServerStorage = { FindFirstChild = function(_, n) return n == "GunKit" and kit or nil end, WaitForChild = function() end }
ctx.playerCars = Instance.new("Folder")
ctx.goals = { feature = function() end }
local got, wanted, busts, pays = {}, {}, {}, {}
for _, n in ipairs({ "GunPush", "GunFx", "GunShot", "RobPush" }) do
	remotes[n] = { FireClient = function(_, p, m) if type(m) == "table" and rawget(m, "kind") then got[p] = got[p] or {} got[p][m.kind] = m got[p][#got[p] + 1] = m.kind end end, FireAllClients = function() end, OnServerEvent = R.signal() }
end
noBust = true -- (until the arrests: the old one goes on beside everything else)
local Police = { onBusted = {}, getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n end, mayRob = function() return true end, robbed = function() end, officerSaw = function() end,
	bust = function(p, by) if noBust then return end wanted[p] = 0 p:SetAttribute("Loot", nil) busts[#busts + 1] = { who = p, by = by, t = R.now } end }
ctx.jobs = { officerBusy = function() end, officerPay = function(p, base, share) pays[#pays + 1] = { p = p, base = base, share = share } end }
local Guns = require("Guns")

-- the switch
C.Guns.On = false
Guns.init(ctx, Police)
check("honest", "switched off: no remote answers, no shop, nothing", remotes.GunCall == nil and workspace:FindFirstChild("GunLocker") == nil)
C.Guns.On = true
require("Rob").init(ctx, Police)
Guns.init(ctx, Police)
require("Crime").init(ctx, Police)

dofile((arg[0]:gsub("[^/\\]*$", "")) .. "hotbar.lua")
local function walk(p, pos, sps)
	local ch = body(p, pos, function(at) return setmetatable({ Position = at }, { __index = function(t, k) if k == "CFrame" then return CFrame.new(rawget(t, "Position")) end end }) end)
	ch.root.AssemblyLinearVelocity = Vector3.new(sps or 0, 0, 0)
	return ch
end
local function drive(p, pos) noBody(p) cars[p] = cars[p] or newCar("kio_ev6") at(cars[p], pos, 0) end
local function gun(p, what, a)
	if what == "out" then return press(p, a, got) elseif what == "away" then p.Character.hum:UnequipTools() return true end
	return remotes.GunCall.OnServerInvoke(p, what, a) end
local function person(id, officer, stars, pos)
	local p = newPlayer(id, "P" .. id)
	task.spawn(function() PD.load(p) end)
	R.run(0.5)
	assert(PD.get(p), "not loaded")
	if officer then p:SetAttribute("Officer", 1) end
	wanted[p] = stars
	got[p] = {}
	R.services.Players.PlayerAdded:Fire(p)
	walk(p, pos or Vector3.new(0, 0, 0))
	return p
end
local function dir(a, b) local x, y = a.Character.root.Position, b.Character and b.Character.root.Position or cars[b].PrimaryPart.Position return (y - (x + Vector3.new(0, 1.5, 0))).Unit end
local function fire(a, b) remotes.GunShot.OnServerEvent:Fire(a, type(b) == "table" and b.UserId and dir(a, b) or b) end
local function gone(p) for i, q in ipairs(players) do if q == p then table.remove(players, i) end end R.services.Players.PlayerRemoving:Fire(p) end
G.Locker = Vector3.new(36000, 30, 20000) -- (JailData makes it with real CFrames, the stand-in has none)
local SHOP, LOCKER = G.Store, G.Locker

---------------------------------------------------------------------
-- what everybody has
---------------------------------------------------------------------
local cop, thief = person(1, true), person(2, false, 3, Vector3.new(12, 0, 0))
R.run(1)
check("honest", "a police player has handcuffs and the pistol at once, nothing else, handcuffs first", cop:GetAttribute("GunBag") == "cuffs,kite" and #bagOf(cop) == 2 and bagOf(cop)[1].ToolTip == "Handcuffs" and bagOf(cop)[2].TextureId == G.Icons.kite, cop:GetAttribute("GunBag"))
check("honest", "a robber has nothing at first", thief:GetAttribute("GunBag") == nil and #bagOf(thief) == 0 and gun(thief, "out") == "none")
check("honest", "both come out", gun(cop, "out", "cuffs") == true and cop:GetAttribute("Gun") == "cuffs" and gun(cop, "out", "kite") == true and cop:GetAttribute("Gun") == "kite")
do
	local t = inBag(cop, "cuffs") -- (a cheat: somebody else's Tool, or one that isn't his)
	t.Parent = thief.Character R.run(0.1)
	check("cheat", "a robber with a Tool in his hand that the server never gave him: taken away", thief:GetAttribute("Gun") == nil and #thief.Character.p._kids == 0)
	thief:FindFirstChild("Backpack"):ClearAllChildren()
end
cop:SetAttribute("Officer", nil) R.run(1)
check("honest", "quits the job: they go back, out of his hand too", cop:GetAttribute("Gun") == nil and cop:GetAttribute("GunBag") == nil and gun(cop, "out") == "none")
cop:SetAttribute("Officer", 1) R.run(1)

---------------------------------------------------------------------
-- the two shops
---------------------------------------------------------------------
local pc, pt = PD.get(cop), PD.get(thief)
pc.Cash, pt.Cash = 100000, 100000
walk(thief, LOCKER)
check("cheat", "a robber in the locker room: nothing", gun(thief, "pick", "monsoon").ok == false and gun(thief, "all").ok == false and pt.Cash == 100000)
walk(cop, SHOP) check("honest", "the gun store sells to the police too: the stun gun", gun(cop, "pick", "stungun").ok == true and pc.Cash == 100000 - G.Guns.stungun.price and cop:GetAttribute("GunBag") == "cuffs,kite,stungun" and cop:GetAttribute("Gun") == "stungun", cop:GetAttribute("GunBag"))
pc.Cash = 100000
walk(cop, LOCKER) walk(thief, SHOP)
check("cheat", "asks the shop for the tools, a gun that isn't there, rubbish", gun(thief, "pick", "stungun").ok == false and gun(thief, "pick", "cuffs").ok == false and gun(thief, "pick", "bazooka").ok == false and gun(thief, "pick", {}).ok == false and gun(thief, "pick").ok == false)
thief:SetAttribute("Lockup", 5) check("cheat", "locked up: no shop", gun(thief, "pick", "kite").ok == false) thief:SetAttribute("Lockup", nil)
local r = gun(thief, "pick", "cicada") R.run(0.2)
check("honest", "the Cicada: paid, in his hand", r.ok == true and r.out == true and pt.Cash == 100000 - G.Guns.cicada.price and thief:GetAttribute("Gun") == "cicada", money(pt.Cash))
gun(thief, "pick", "cicada") gun(thief, "pick", "cicada")
check("cheat", "...paid once, however often he asks", pt.Cash == 100000 - G.Guns.cicada.price)
r = gun(thief, "pick", "padauk")
check("cheat", "the Padauk without the cash", r.why == "cash" and pt.Cash == 100000 - G.Guns.cicada.price and pt.Guns.padauk == nil)
gun(thief, "pick", "kite")
r = gun(cop, "pick", "monsoon")
check("honest", "police buy in the locker room", r.ok == true and pc.Guns.monsoon == true and pc.Cash == 100000 - G.Guns.monsoon.price) R.run(1)
check("honest", "...and it is in the bar", cop:GetAttribute("GunBag") == "cuffs,kite,stungun,monsoon", cop:GetAttribute("GunBag"))
cop:SetAttribute("Officer", nil) R.run(1)
check("honest", "changes sides: empty bag, but he still owns them", cop:GetAttribute("GunBag") == nil and #bagOf(cop) == 0 and pc.Guns.monsoon and pc.Guns.stungun, cop:GetAttribute("GunBag"))
walk(cop, SHOP) local cash0 = pc.Cash
check("honest", "TAKE in the store: free, and not the stun gun", gun(cop, "pick", "monsoon").ok == true and pc.Cash == cash0 and gun(cop, "pick", "stungun").ok == false and gun(cop, "all").ok == true and cop:GetAttribute("GunBag") == "monsoon", cop:GetAttribute("GunBag"))
cop:SetAttribute("Officer", 1) R.run(1)
PD.save(cop) R.run(3)
R.services.Players.PlayerRemoving:Fire(cop) if PD.release then PD.release(cop) end R.run(3)
for i, q in ipairs(players) do if q == cop then table.remove(players, i) end end
local saved for _, v in pairs(store) do local d = v.Data or v if type(d) == "table" and d.Guns and d.Guns.monsoon then saved = d end end
check("honest", "saved", saved ~= nil and saved.Guns.monsoon == true and saved.Guns.stungun == true and saved.Guns.kite == nil)
R.run(600)
cop = person(1, true) R.run(1)
check("honest", "...and loaded: he comes back with it", PD.get(cop).Guns.monsoon == true and cop:GetAttribute("GunBag") == "cuffs,kite")
walk(cop, LOCKER) gun(cop, "all")
check("honest", "...and takes it all again in one go", cop:GetAttribute("GunBag") == "cuffs,kite,stungun,monsoon", cop:GetAttribute("GunBag"))

---------------------------------------------------------------------
-- who may hit whom
---------------------------------------------------------------------
local other, mate, driver = person(3, true, nil, Vector3.new(0, 0, 500)), person(4, false, 2, Vector3.new(0, 0, 500)), person(5, false, nil, Vector3.new(0, 0, 500))
local hitBy = 0
local crimeHit = Guns.onOfficerHit
Guns.onOfficerHit = function(...) hitBy = hitBy + 1 crimeHit(...) end
for _, p in ipairs({ thief, mate, driver, cop }) do carry(p, PD, { "kite", "monsoon", "cicada", "padauk", "stungun" }) end carry(other, PD, { "stungun" })
local far = Vector3.new(0, 0, 5000)
local function alone(a, b, d) for _, p in ipairs(players) do walk(p, far + Vector3.new(p.UserId * 400, 0, 0)) end walk(a, Vector3.new(0, 0, 0)) walk(b, Vector3.new(d or 10, 0, 0)) end
local function shield(p) return got[p].shield or got[p].dazed end
local function duel(a, b) -- does one shot of every gun do anything?
	local n = 0
	for _, id in ipairs({ "kite", "monsoon", "cicada", "padauk" }) do
		alone(a, b) got[a].hit = nil R.run(3) gun(a, "out", id) R.run(1) fire(a, b)
		if got[a].hit then n = n + 1 end
	end
	gun(a, "away") R.run(8) got[b].shield, got[b].dazed = nil, nil
	return n
end
check("honest", "police and a wanted player: every gun, both ways", duel(cop, thief) == 4 and duel(thief, cop) == 4)
check("cheat", "police on a driver, police on police, robber on robber, driver on police: nothing", duel(cop, driver) == 0 and duel(cop, other) == 0 and duel(thief, mate) == 0 and duel(driver, cop) == 0)
wanted[mate] = 0 mate:SetAttribute("Lockup", 1e9 + R.now + 60)
check("honest", "somebody locked up: no gun works on him", duel(cop, mate) == 0)
mate:SetAttribute("Lockup", nil) wanted[mate] = 2

---------------------------------------------------------------------
-- how long each gun needs: a robber stops an officer (5 Kite hits), nobody moves, he never misses with the thumb
---------------------------------------------------------------------
math.randomseed(12)
local shots = {} -- (bullets used, as his own screen counts them; the duels above used one of each)
local function fillUp(id) -- the rest of the magazine into the air, and loaded again
	local g = G.Guns[id]
	shots[id] = shots[id] or 1
	if shots[id] % g.mag == 0 then return end
	R.run(g.draw)
	repeat shots[id] = shots[id] + 1 fire(thief, Vector3.new(0, 1, 0)) R.run(g.gap) until shots[id] % g.mag == 0
	R.run(g.reload)
end
local function stop(id, d)
	local sum, n = 0, 12
	for _ = 1, n do
		alone(thief, cop, d) R.run(9)
		gun(thief, "out", id) fillUp(id) gun(thief, "away") R.run(1)
		gun(thief, "out", id) got[cop].dazed = nil
		local t0 = R.now
		local g, i = G.Guns[id], 0
		R.run(g.draw)
		while not got[cop].dazed and R.now - t0 < 30 do i = i + 1 fire(thief, cop) if got[cop].dazed then break end R.run(i % g.mag == 0 and g.reload or g.gap) end
		sum = sum + R.now - t0
		shots[id] = i
		gun(thief, "away") cop:SetAttribute("Dazed", nil) R.run(9)
	end
	return sum / n
end
local T = {}
info("seconds to stop an officer, the gun still in the pocket:   10 studs   50   100   160   (in the hand, 10)")
for _, id in ipairs(G.Order) do
	T[id] = {}
	local words = {}
	for _, d in ipairs({ 10, 50, 100, 160 }) do
		T[id][d] = d <= G.Guns[id].range and stop(id, d) or math.huge
		words[#words + 1] = T[id][d] < 99 and string.format("%5.1f", T[id][d]) or "  -  "
	end
	info(string.format("  %-9s %s   (%.1f)", id, table.concat(words, "   "), T[id][10] - G.Guns[id].draw))
end
check("honest", "each has its place: near the Monsoon, middle the Cicada or the Padauk, far the Padauk", T.monsoon[10] < T.kite[10] + 0.25 and T.padauk[160] < T.kite[160] and T.cicada[50] < T.monsoon[50] and T.cicada[50] <= T.kite[50] + 0.1)
check("honest", "the free pistol keeps a chance: nothing stops somebody in less than 0.7 of its time up close", math.min(T.monsoon[10], T.cicada[10], T.padauk[10]) > 0.7 * T.kite[10], string.format("%.1f s", T.kite[10]))
check("honest", "...and it is not better than what costs money at its own work", T.monsoon[10] - G.Guns.monsoon.draw < T.kite[10] and T.cicada[10] - G.Guns.cicada.draw < T.kite[10] and T.padauk[100] < T.kite[100])

---------------------------------------------------------------------
-- speed cheats
---------------------------------------------------------------------
local hits = 0
Guns.target("t", { at = function() return Vector3.new(30, 1.5, 0) end, radius = 2, hit = function() hits = hits + 1 return 1, 1 end })
local E1 = Vector3.new(1, 0, 0)
for _, id in ipairs(G.Order) do
	local g = G.Guns[id]
	alone(thief, cop, 4000) R.run(4) gun(thief, "out", id) R.run(1)
	hits = 0 for _ = 1, 50 do fire(thief, E1) end
	local once = hits
	local t0 = R.now hits = 0
	local i = 0
	while R.now - t0 < 60 do i = i + 1 fire(thief, E1) R.run(i % g.mag == 0 and g.reload - G.Early or g.gap * 0.7) end -- (30% too fast)
	local most = 60 / (g.mag * g.gap + g.reload - g.gap) * g.mag
	check("cheat", id .. ": 50 shots in one moment, and a minute as fast as a cheat can", once <= 1 + math.ceil(G.Early / g.gap) and hits <= most * 1.12 + 2, once .. ", " .. hits .. " of " .. math.floor(most))
end
-- the magazine of one gun isn't filled by taking another
alone(thief, cop, 4000) R.run(5) gun(thief, "out", "padauk") R.run(1)
repeat hits = 0 fire(thief, E1) R.run(0.2) until hits == 0 -- (the last one of this magazine)
R.run(3) hits = 0
for _ = 1, 20 do fire(thief, E1) R.run(0.2) end
local n0 = hits
gun(thief, "out", "kite") R.run(0.15) gun(thief, "out", "padauk") R.run(0.6) fire(thief, E1)
check("cheat", "empty, another gun out and back: still loading", n0 == 20 and hits == n0, hits)
gun(thief, "away")
hits = 0 R.run(5) for _ = 1, 40 do gun(thief, "out", "kite") fire(thief, E1) gun(thief, "out", "cicada") fire(thief, E1) end
check("cheat", "80 changes of gun in 1.6 s, a shot after each: no faster than one gun", hits <= 1.6 / G.Guns.kite.gap + 2, hits)
gun(thief, "away")

---------------------------------------------------------------------
-- the stun gun
---------------------------------------------------------------------
local S = G.Guns.stungun
local function stunUp() alone(cop, thief, 15) R.run(20) got[thief].stunned, got[cop].safe = nil, nil gun(cop, "out", "stungun") R.run(1) end
stunUp() fire(cop, thief) R.run(0.05)
check("honest", "a hit: a crawl", thief:GetAttribute("Slow") == S.slow and thief:GetAttribute("Stunned") ~= nil and got[thief].stunned ~= nil and thief.Character.hum.Health == 100)
R.run(1.8) local still = thief:GetAttribute("Slow") R.run(0.4)
check("honest", "...for 2 s", still == S.slow and thief:GetAttribute("Slow") == nil and thief:GetAttribute("Stunned") == nil)
walk(other, Vector3.new(0, 0, 3)) gun(other, "out", "stungun") R.run(0.5) fire(other, thief) R.run(0.05)
check("honest", "then 6 s safe: another officer's darts do nothing", thief:GetAttribute("Slow") == nil and got[other].safe ~= nil, got[other].safe and got[other].safe.seconds .. " s left")
R.run(6) fire(other, thief) R.run(0.05)
check("honest", "...and not longer", thief:GetAttribute("Slow") == S.slow)
stunUp() fire(cop, thief) R.run(5) gun(cop, "out", "kite") R.run(0.2) gun(cop, "out", "stungun") R.run(0.3) got[cop].safe = nil
fire(cop, thief) local early = got[cop].safe R.run(0.8) fire(cop, thief)
check("cheat", "one shot in 6 s, also when he changes the tool meanwhile", early == nil and got[cop].safe ~= nil)
stunUp() walk(thief, Vector3.new(33, 0, 0)) fire(cop, thief) R.run(0.1)
check("cheat", "too far: nothing", thief:GetAttribute("Slow") == nil)
stunUp() drive(thief, Vector3.new(12, 0, 0)) fire(cop, thief) R.run(0.1)
check("honest", "a car: nothing", thief:GetAttribute("Slow") == nil and got[thief].stunned == nil)
stunUp() walk(driver, Vector3.new(12, 0, 0)) walk(thief, far) fire(cop, driver) R.run(0.1)
check("cheat", "a driver nobody is after: nothing", driver:GetAttribute("Slow") == nil)
alone(cop, mate, 12) wanted[mate] = 0 mate:SetAttribute("Lockup", 1e9 + R.now + 99) R.run(8) fire(cop, mate) R.run(0.1)
check("honest", "somebody who breaks out of prison: it works on him", mate:GetAttribute("Slow") == S.slow)
mate:SetAttribute("Lockup", nil) wanted[mate] = 2
-- his own game doesn't slow him down
local function run(p, sps, obey, seconds)
	local ch, x0 = p.Character, p.Character.root.Position.X
	ch.back = 0
	local t0 = R.now
	while R.now - t0 < seconds do
		local v = sps * (obey and p:GetAttribute("Slow") or 1)
		ch.root.Position = ch.root.Position + Vector3.new(v * 0.05, 0, 0) R.run(0.05)
	end
	return ch.root.Position.X - x0
end
stunUp() fire(cop, thief) local way = run(thief, 16, true, 2)
check("honest", "an honest one crawls and is never pulled back", thief.Character.back == 0 and way < 8, string.format("%.0f studs in 2 s", way))
stunUp() fire(cop, thief) R.run(0.05) thief.Character.root.Position = thief.Character.root.Position + Vector3.new(5, 0, 0) way = run(thief, 16, true, 1.9)
check("honest", "...nor one who hears it 0.2 s late while he sprints", thief.Character.back == 0)
stunUp() fire(cop, thief) way = run(thief, 26, false, 2)
check("cheat", "a changed game runs on: put back", thief.Character.back > 0 and way < 22, string.format("%.0f studs instead of 52", way))
stunUp() fire(cop, thief) R.run(0.3) thief.Character.back = 0 walk(thief, Vector3.new(900, 0, 0)) R.run(0.5)
check("honest", "the server moved him (a cell, a door): he stays there", thief.Character.root.Position.X == 900 and thief.Character.back == 0)
R.run(9)

---------------------------------------------------------------------
-- arrests, with and without the handcuffs
---------------------------------------------------------------------
local K = G.Guns.cuffs
local function meet(d, sps) -- (nothing left over from the last one)
	alone(cop, thief, d) R.run(9) wanted[thief] = 3 thief:SetAttribute("Loot", 10000) pays = {} got[cop], got[thief] = {}, {}
	gun(cop, "out", "cuffs") R.run(0.7) walk(thief, Vector3.new(d, 0, 0), sps)
end
alone(cop, thief, 400) gun(cop, "away") R.run(20) noBust = false alone(cop, thief, 10) wanted[thief] = 3 thief:SetAttribute("Loot", 10000) pays = {}
local n, t0 = #busts, R.now
local function fire2(o, who) fire(o, who) end
local function cuffs(o, who) remotes.GunCall.OnServerInvoke(o, "hold", who) R.run(K.hold) fire(o, who) end -- (E held until the ring is full)
R.run(8)
check("honest", "close by alone arrests nobody any more (2 Jan)", #busts == n)
meet(6) wanted[thief] = 3 n = #busts
check("cheat", "without holding E", (function() fire2(cop, thief) R.run(1) return thief:GetAttribute("Cuffed") == nil and #busts == n end)())
cuffs(cop, thief) t0 = R.now R.run(0.05)
check("honest", "handcuffs on somebody who stands: both see it", thief:GetAttribute("Cuffed") ~= nil and got[thief].cuffed ~= nil and got[cop].cuffing ~= nil)
R.run(1.2)
check("honest", "...shut in half a second, the pay", #busts == n + 1 and busts[#busts].by == cop and math.abs(busts[#busts].t - t0 - K.time) < 0.15 and #pays == 1 and pays[1].share == 2500 and thief:GetAttribute("Cuffed") == nil and thief:GetAttribute("Slow") == nil, string.format("%.1f s", busts[#busts].t - t0))
meet(6, 16) n = #busts cuffs(cop, thief) R.run(0.8)
check("honest", "he runs, the officer keeps up: arrested, like Jailbreak", #busts == n + 1)
meet(6, 16) n = #busts remotes.GunCall.OnServerInvoke(cop, "hold", thief) R.run(0.2) local grabbed = thief:GetAttribute("Grabbed") walk(thief, Vector3.new(40, 0, 0)) R.run(0.8) fire(cop, thief) R.run(0.8)
check("honest", "he gets away while E is held: free, and he was told", #busts == n and grabbed == true and got[thief].grab ~= nil and thief:GetAttribute("Grabbed") == nil)
meet(18) cuffs(cop, thief) R.run(0.1) check("cheat", "from too far", thief:GetAttribute("Cuffed") == nil and got[cop].cuffNo.why == "far")
meet(6) drive(thief, Vector3.new(6, 0, 0)) remotes.GunCall.OnServerInvoke(cop, "hold", thief) R.run(K.hold) fire(cop, E1) R.run(0.1) check("honest", "in a car that stands: pulled out first (1 Jan)", got[cop].pulling ~= nil)
meet(6) cop:SetAttribute("Dazed", true) cuffs(cop, thief) R.run(0.1) check("honest", "his shield is down: no", thief:GetAttribute("Cuffed") == nil and got[cop].cuffNo.why == "dazed") cop:SetAttribute("Dazed", nil)
meet(6) wanted[thief] = 0 cuffs(cop, thief) R.run(0.1) check("cheat", "somebody nobody is after", thief:GetAttribute("Cuffed") == nil)
meet(6) local ray = workspace.p.Raycast workspace.p.Raycast = function(_, a, d) return { Position = a + d * 0.5, Instance = workspace } end cuffs(cop, thief) R.run(0.1) workspace.p.Raycast = ray
check("cheat", "through a wall", thief:GetAttribute("Cuffed") == nil)
meet(6) walk(other, Vector3.new(4, 0, 4)) gun(other, "out", "cuffs") R.run(0.6) wanted[thief] = 3 thief:SetAttribute("Loot", 10000) pays = {} n = #busts
remotes.GunCall.OnServerInvoke(cop, "hold", thief) remotes.GunCall.OnServerInvoke(other, "hold", thief) R.run(K.hold) fire(cop, thief) fire(other, thief) R.run(1.2)
check("cheat", "two officers at once: one arrest, one bag shared between them", #busts == n + 1 and #pays == 2 and pays[1].share + pays[2].share <= 2500 and pays[1].p == cop, #pays)
walk(other, far)
meet(6) wanted[thief] = 3 n = #busts cuffs(cop, thief) R.run(0.3) walk(cop, Vector3.new(-60, 0, 0)) R.run(1)
check("honest", "the officer walks off: nothing, he is free again", #busts == n and got[thief].cuffLost ~= nil and thief:GetAttribute("Cuffed") == nil and thief:GetAttribute("Slow") == nil)
meet(6) wanted[thief] = 3 n = #busts cuffs(cop, thief) R.run(0.3) gone(thief) R.run(1.5)
check("honest", "he leaves the game with them half on: nothing breaks", true)
finish()
