-- 22: what follows a robbery (shared/HeatData, server/Heat) and the truth for the maps (server/RobStates): three drivers past the
-- street cameras, the bounty and its cheats, what the folder says
dofile(arg[3] or ((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua"))
plainData()
C.Robberies = { Risk = true, Streak = true, Heat = true, Trolley = true }
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
local got, wanted, cooled = {}, {}, {}
local call = R.signal()
remotes.HeatCall = { OnServerEvent = call }
remotes.HeatPush = { FireClient = function(_, p, m) got[#got + 1] = m.kind end }
local told = 0
local Police = { onBusted = {}, getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n end, cool = function(p, s) cooled[p] = (cooled[p] or 0) + s end }
loaded.Luxe = { addLoot = function(p, n, cap) local t = math.min(cap, (p:GetAttribute("Loot") or 0) + n) p:SetAttribute("Loot", t) return t, n end, levelBoost = function(_, n) return n end, fire = function() end }
local D, Rob, H = require("HeatData"), require("Rob"), require("Heat")
Rob.init(ctx, Police)
H.init(ctx, Police, { FireClient = function() told = told + 1 end })

---------------------------------------------------------------------
-- where the camera stands: a straight road of 2 + 2 lanes, one of a single lane, a dead end
---------------------------------------------------------------------
local V = Vector3.new
local function road(lats, back, len)
	local segs = {}
	local function lane(x, way)
		local last
		for k = 0, 9 do
			local a, b = k * len, (k + 1) * len
			if way < 0 then a, b = 10 * len - a, 10 * len - b end
			local s = { p0 = V(x, 5, a), p1 = V(x, 5, (a + b) / 2), p2 = V(x, 5, b), length = len, next = {} }
			if last then last.next = { s } end
			last = s segs[#segs + 1] = s
		end
	end
	for _, x in ipairs(lats) do lane(x, 1) end
	for _, x in ipairs(back) do lane(x, -1) end
	return function(p, r) local out = {} for _, s in ipairs(segs) do local z0, z1 = math.min(s.p0.Z, s.p2.Z), math.max(s.p0.Z, s.p2.Z) if p.Z > z0 - r and p.Z < z1 + r and math.abs(p.X - s.p0.X) < r then out[#out + 1] = s end end return out end
end
local two = road({ -6, -18 }, { 6, 18 }, 120)
local at, dir, half = D.spot(two, V(-6, 5, 30), V(0, 0, 90), 300)
check("honest", "a road of two lanes each way: 300 studs ahead, over the two lanes that go your way", at and math.abs(at.Z - 330) < 2 and math.abs(at.X + 12) < .5 and half == 12, at and string.format("x %.0f z %.0f half %.0f", at.X, at.Z, half))
at, dir, half = D.spot(road({ -5 }, { 5 }, 120), V(-5, 5, 30), V(0, 0, 90), 300)
check("honest", "a street with one lane each way: over both", at and math.abs(at.X) < .5 and half >= D.Least, half)
check("honest", "the end of the road: none", D.spot(two, V(-6, 5, 1000), V(0, 0, 90), 400) == nil)
check("honest", "off the road: none", D.spot(two, V(200, 5, 30), V(0, 0, 90), 300) == nil)

---------------------------------------------------------------------
-- three drivers. sps = speed, side = studs/s he can go across, eyes = s ahead he looks (nil: never), late = s his thumb needs
---------------------------------------------------------------------
math.randomseed(7)
local function drive(stars, sps, side, late, eyes)
	local red, N = 0, 2000
	for _ = 1, N do
		local turn = D.Turn[stars]
		local e = { at = V(0, 0, 0), dir = V(0, 0, 1), half = 12, turn = turn, t0 = -math.random() * turn }
		local z, lat, t = -math.clamp(sps * D.Ahead, D.Near, D.Far), (math.random() - .5) * 20, 0
		while z < 0 do
			if eyes then
				-- where the green will be when he is there, as he judges it `late` seconds ago
				local when = math.min(-z / sps, eyes)
				local now_ = D.side(turn, t - late + when - e.t0)
				local want = math.abs(now_) > .55 and -now_ * 6 or (lat > 0 and 10 or -10) -- (it slides: along the edge)
				lat = lat + math.clamp(want - lat, -side * .05, side * .05)
			end
			t, z = t + .05, z + sps * .05
		end
		local _, across = D.own(e, V(-lat, 0, 0))
		if D.red(e, across, t) then red = red + 1 end
	end
	return red / N
end
for s = 1, 5 do info(string.format("%d stars, caught by a camera: looks ahead %d%%, slow thumb %d%%, never looks %d%%", s, drive(s, 110, 26, .2, 1.2) * 100, drive(s, 80, 14, .5, .6) * 100, drive(s, 110, 0, 0) * 100)) end
check("honest", "who looks gets through nearly always, at every star", drive(5, 110, 26, .2, 1.2) < .2 and drive(1, 110, 26, .2, 1.2) < .1)
check("honest", "a slow thumb: more often than not", drive(3, 80, 14, .5, .6) < .45)
check("honest", "never looking: about every second one", drive(3, 110, 0, 0) > .33)

---------------------------------------------------------------------
-- the server's word
---------------------------------------------------------------------
local p, o = newPlayer(1, "Robber"), newPlayer(2, "Cop")
o:SetAttribute("Officer", 1)
cars[p] = newCar("x") at = nil cars[p].PrimaryPart.Position = V(30000, 20, 30000)
call:Fire(p, "red")
check("cheat", "red or clean without a star: nothing", #got == 0 and not wanted[p])
Rob.addLoot(p, 10000, 15000, true, "bank") wanted[p] = 3 R.run(10)
call:Fire(p, "red")
check("honest", "red: a star more, 4% of the bag, the police hear where", wanted[p] == 4 and p:GetAttribute("Loot") == 9600 and told == 1, p:GetAttribute("Loot"))
call:Fire(p, "clean") call:Fire(p, "clean")
check("cheat", "a second word in the same breath: nothing", not cooled[p])
R.run(4) call:Fire(p, "clean")
check("honest", "clean: the stars run out sooner", cooled[p] == D.Cool[4])
R.run(4) p:SetAttribute("CopNear", true) call:Fire(p, "clean")
check("cheat", "clean beside a police player: nothing", cooled[p] == D.Cool[4])
p:SetAttribute("CopNear", nil)
for _ = 1, 30 do R.run(4) call:Fire(p, "red") end
check("honest", "never under 40% of the bag, never over 5 stars", p:GetAttribute("Loot") >= 4000 and wanted[p] == 5, p:GetAttribute("Loot"))
local n = 0 R.run(4)
for _ = 1, 60 do local was = cooled[p] call:Fire(p, "clean") if cooled[p] > was then n = n + 1 end R.run(1) end
check("cheat", "a minute of nothing but 'clean': the server takes few", n <= 15, n)
-- the bounty
p:SetAttribute("Loot", 10000)
local cash = Rob.payout(p, 10000)
check("honest", "brought in with stars: 10% of it on his head", p:GetAttribute("Bounty") == math.floor(cash * .1), money(p:GetAttribute("Bounty") or 0))
for _ = 1, 40 do p:SetAttribute("Loot", 15000) Rob.payout(p, 15000) end
check("honest", "never more than $25,000", p:GetAttribute("Bounty") <= D.BountyMost, money(p:GetAttribute("Bounty")))
local b = H.caught(p)
check("honest", "caught: paid out once, then gone", b > 0 and p:GetAttribute("Bounty") == nil and H.caught(p) == 0)
wanted[p] = 0 p:SetAttribute("Loot", 5000) Rob.payout(p, 5000)
check("honest", "without a star: no bounty", p:GetAttribute("Bounty") == nil)

---------------------------------------------------------------------
-- what the maps read
---------------------------------------------------------------------
loaded.TruckPath = { way = function() return {} end, at = function() return V(1, 2, 3) end, now = function() return V(500 + R.now, 20, 500) end }
local RS = require("RobStates")
local make = Instance.new
Instance.new = function(c, q) local x = make(c, q) x.p._loose = true return x end
local box = make("Model") rawset(R.services.ReplicatedStorage, "p", box.p)
RS.init()
local f = box:FindFirstChild("RobStates")
local function s(id) local c = f:FindFirstChild(id) return c and c:GetAttribute("State"), c and c:GetAttribute("OpensAt") end
local now = workspace:GetServerTimeNow()
check("honest", "a folder with the bank, the museum, the hotel, The Central and ten ATMs", f and #f:GetChildren() == 14, f and #f:GetChildren())
local S = require("StringsMore") local S1 = require("Strings")
for _, c in ipairs(f:GetChildren()) do assert(typeof(c:GetAttribute("Spot")) == "Vector3" and c:GetAttribute("Name") and c:GetAttribute("Kind"), c.Name) end
workspace:SetAttribute("Rob_bank", now + 300) H.live("bank") RS.step(now)
check("honest", "the alarm: busy", s("bank") == "busy")
R.run(D.Live + 1) RS.step(workspace:GetServerTimeNow())
check("honest", "then closed, and when it opens", s("bank") == "closed" and select(2, s("bank")) == now + 300)
workspace:SetAttribute("Rob_bank", nil) RS.step(workspace:GetServerTimeNow())
check("honest", "then open, without a time", s("bank") == "open" and select(2, s("bank")) == nil)
workspace:SetAttribute("Trolley", "1,2,0") RS.step(workspace:GetServerTimeNow())
check("honest", "silent robbers in The Central: the map doesn't tell on them", s("central") == "open")
workspace:SetAttribute("Trolley", nil) workspace:SetAttribute("Rob_central", workspace:GetServerTimeNow() + 1e6) RS.step(workspace:GetServerTimeNow())
check("honest", "its room is missing in this place: no entry", s("central") == nil)
workspace:SetAttribute("TruckNext", workspace:GetServerTimeNow() + 99) RS.step(workspace:GetServerTimeNow())
check("honest", "the truck before its time: closed, with the time", s("truck") == "closed" and select(2, s("truck")))
workspace:SetAttribute("TruckStart", workspace:GetServerTimeNow()) RS.step(workspace:GetServerTimeNow())
local one = f:FindFirstChild("truck"):GetAttribute("Spot") R.run(.6) RS.step(workspace:GetServerTimeNow())
local same = f:FindFirstChild("truck"):GetAttribute("Spot") == one R.run(2) RS.step(workspace:GetServerTimeNow())
check("honest", "the truck on its way: open, its place every 2 s", s("truck") == "open" and same and f:FindFirstChild("truck"):GetAttribute("Spot") ~= one)
finish()
