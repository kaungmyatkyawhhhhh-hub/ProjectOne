-- test_prison.lua: see test_prison.py. arg: 1 = this folder, 2 = folder of the converted scripts, 3 = "big" | "client" | "old"
local F = dofile(arg[1] .. "/fake.lua")
local MODE = arg[3]
local BIG, CLIENT = MODE ~= "old", MODE == "client"
math.randomseed(27)

local bad, good = 0, 0
local function want(ok, what, ...)
	if ok then good = good + 1 else bad = bad + 1 print("  FAIL  " .. what .. "  " .. table.concat({ ... }, " ")) end
end
local function near(a, b, e) return type(a) == "number" and math.abs(a - b) <= (e or 0.01) end

---------------------------------------------------------------------
-- the stand-ins
---------------------------------------------------------------------
local map = F.inst("Folder", "Map", workspace)
local Config = { BigPrison = BIG, mapRoot = function() return map end, Theme = {} }
F.put(F.Shared, "Config", Config)
F.put(F.Shared, "JailData", arg[2] .. "/JailData.lua")
if BIG then F.put(F.Shared, "PrisonData", arg[2] .. "/PrisonData.lua") end
local J = require(F.Shared:FindFirstChild(BIG and "PrisonData" or "JailData"))
local home = F.inst("Model", J.Model, map)
F.inst("Folder", "Solid", home) F.inst("Folder", "Clear", home)
local powerBox = F.inst("Part", "FuseBox", home:FindFirstChild("Solid"))
F.inst("Folder", J.Room, home):SetAttribute("Pieces", 1)
F.inst("Part", "Floor", home:FindFirstChild(J.Room))
-- (a ray down finds the floor, a camera's ray finds nothing in its way)
F.M.Raycast = function(_, _, dir) return dir.X == 0 and dir.Z == 0 and { Distance = 3 } or nil end

local server = F.inst("Folder", "Server", game)
local profiles, cars, spawnAt, notes, stars, outs, told = {}, F.inst("Folder", "PlayerCars", workspace), {}, {}, {}, {}, {}
F.put(server, "PlayerData", { get = function(p) return profiles[p] end, addCash = function(p, n) profiles[p].Cash = profiles[p].Cash + n end })
local function body(p, cf)
	local c = F.inst("Model", p.Name)
	F.inst("Part", "HumanoidRootPart", c)
	F.inst("Humanoid", "Humanoid", c)
	for _, n in ipairs({ "LeftShoulder", "RightShoulder", "LeftHip", "RightKnee" }) do
		local m = F.inst("Motor6D", n, c)
		m.C0, m.Transform = CFrame.new(0, 1, 0), CFrame.identity
	end
	c:PivotTo(cf or CFrame.new(0, 100, 0))
	c.Parent = workspace
	p.Character = c
end
F.put(server, "OnFoot", { standUp = function(p, cf)
	task.wait(0.14) -- (it waits for the character; never the same moment as the judge, who looks every 0.1 s)
	if not p.Character then body(p, cf) end
	if cf then p.Character:PivotTo(cf) end
end })
-- (server/Punch: the same count of Hits, and who may break it)
local Punch = {}
F.put(server, "Punch", Punch)
local function punch(p, thing)
	local need, hits = thing:GetAttribute("Need"), thing:GetAttribute("Hits") or 0
	if hits >= need then return false end
	thing:SetAttribute("Hits", hits + 1)
	if Punch.onHit(p, thing, need - hits - 1) == false then thing:SetAttribute("Hits", hits) return false end
	return true
end
local function getCar(p) return cars:FindFirstChild(p.Name) end
local ctx = {
	playerCars = cars, getCar = getCar,
	setSpawnAt = function(p, cf) spawnAt[p] = cf end,
	spawnCar = function(p, id, opts)
		local car = F.inst("Model", p.Name)
		F.inst("Part", "HumanoidRootPart", car)
		car:PivotTo(spawnAt[p] or CFrame.identity)
		car.Parent = cars
		if opts and opts.wait then car:SetAttribute("Parked", true) return end
		if p.Character then p.Character:Destroy() p.Character = nil end
	end,
	despawn = function(p) local car = getCar(p) if car then car:Destroy() end end,
	note = function(p, what, n) notes[p] = notes[p] or {} notes[p][what] = (notes[p][what] or 0) + n end,
}
local Police = { setWanted = function(p, n) stars[p] = n end }
local remotes = F.inst("Folder", "Remotes", F.service("ReplicatedStorage"))
local event, call = F.inst("RemoteEvent", "CrimeEvent", remotes), F.inst("RemoteFunction", "CrimeCall", remotes)
event._p.sent = function(p, info)
	told[p] = told[p] or {}
	table.insert(told[p], info)
	if p == F.service("Players").LocalPlayer then event.OnClientEvent:Fire(info) end
end
local Jail = require(F.put(server, "Jail", arg[2] .. "/Jail.lua"))
Jail.onOut = function(p, way) outs[p] = way end

local Players = F.service("Players")
local function newPlayer(name, cash, ping)
	local p = F.inst("Player", name, Players)
	p.DisplayName, p.ping, p.CameraMaxZoomDistance = name, ping or 0.05, 60
	F.inst("Folder", "PlayerGui", p)
	profiles[p] = { Cash = cash or 1000, Selected = "Mochi", Owned = { Mochi = true } }
	table.insert(F.players, p)
	body(p)
	return p
end
local function leaves(p)
	table.remove(F.players, table.find(F.players, p))
	Players.PlayerRemoving:Fire(p)
	p.Parent, p.Character = nil, nil
end
local function forget(p)
	ctx.despawn(p)
	outs[p], told[p], stars[p], notes[p], spawnAt[p] = nil, nil, nil, nil, nil
	if not p.Character then body(p) end
end
local function said(p, kind) for _, i in ipairs(told[p] or {}) do if i.kind == kind then return i end end end
local function place(p) return J.Frame:PointToObjectSpace(p.Character.HumanoidRootPart.Position) end
local function zone(p) return p.Character and J.zone(place(p)) or "car" end
local function putAt(p, x, y, z) p.Character:PivotTo(CFrame.new(J.Frame:PointToWorldSpace(Vector3.new(x, y, z)))) end
local frames = nil
local function run(s) F.run(s, frames) end
local function till(f, most) local t = 0 while not f() and t < most do run(0.05) t = t + 0.05 end return t end
local function inCell(p) return zone(p) == "cell" and p:GetAttribute("Lockup") ~= nil end
Jail.init(ctx, Police, event)
local function lock(p, how) task.spawn(Jail.lock, p, how) end
run(1)

---------------------------------------------------------------------
-- both prisons: arrested, time, bail, leaving
---------------------------------------------------------------------
local cop = newPlayer("Cop")
cop:SetAttribute("Officer", true)
local bystander = newPlayer("Bystander")
local a = newPlayer("Aung", 1000)
local LOCK = { "Lockup", "Bail", "JailCell", "CellOpen", "PrisonRide" }
local function clean(p) for _, k in ipairs(LOCK) do if p:GetAttribute(k) ~= nil then return false end end return true end

if not CLIENT then
	ctx.spawnCar(a, "Mochi")
	local t = F.now
	lock(a)
	want(near(a:GetAttribute("Lockup"), t + J.Seconds, 0.1), "arrested: free after Seconds")
	want(a:GetAttribute("Bail") == math.min(math.floor(1000 * J.BailFrac), J.BailMost), "arrested: the bail", tostring(a:GetAttribute("Bail")))
	want(till(function() return inCell(a) end, 5) >= 1.4, "arrested: the BUSTED banner first")
	run(0.3)
	want(inCell(a) and not getCar(a), "arrested: on his feet in the cell, no car")
	want(near(a:GetAttribute("CellOpen"), t + 1.5 + J.DoorAfter, 0.4), "arrested: the door's time")
	lock(a)
	want(near(a:GetAttribute("Lockup"), t + J.Seconds, 0.1), "locked twice changes nothing")
	run(J.Seconds - 3)
	want(inCell(a), "still in just before the time is up")
	run(2)
	want(clean(a) and getCar(a) ~= nil and not a.Character, "the time is up: in his car, no attributes left")
	want(said(a, "free").how == "time" and not stars[a] and not notes[a] and outs[a] == "time" and not said(cop, "breakout"), "the time is up: no stars, nobody is told")
	want(spawnAt[a] == J.Exits[1], "the time is up: the car stands at the station's exit")
	-- bail
	forget(a)
	lock(a)
	want(Jail.call(a, "bail").ok == false, "no bail while the banner is up")
	run(3)
	local bail = a:GetAttribute("Bail")
	profiles[a].Cash = bail - 1
	want(Jail.call(a, "bail").ok == false and inCell(a), "bail: not enough cash")
	profiles[a].Cash = 1000
	want(Jail.call(a, "bail").ok == true and profiles[a].Cash == 1000 - bail, "bail: paid once")
	run(0.2)
	want(clean(a) and outs[a] == "bail" and not stars[a] and getCar(a) ~= nil, "bail: out, no stars")
	want(Jail.call(a, "bail").ok == false and profiles[a].Cash == 1000 - bail, "bail: not twice")
	-- a car from a menu, a respawn, nowhere: the cell again
	forget(a)
	lock(a) run(3)
	ctx.spawnCar(a, "Mochi") run(0.6)
	want(inCell(a) and not getCar(a), "a car from a menu: the cell again")
	a.Character:Destroy() a.Character = nil run(0.6)
	want(inCell(a), "a respawn: the cell again")
	putAt(a, -200, -60, 200) run(0.6)
	want(inCell(a), "fell out of the world: the cell again")
	-- seen (the station: back to the cell; the big prison: the alarm, below)
	if not BIG then
	local C = J.Cams[1]
	local function before(k) -- (a place in the middle of its light at the moment the server looks at)
		local t2 = F.now - 0.15
		local ang = J.camAngle(C, t2)
		return C.at.X + math.cos(ang) * 14, C.floor + 3, C.at.Z + math.sin(ang) * 14
	end
	told[a] = nil
	local from = F.now
	repeat putAt(a, before()) run(1 / 60) until said(a, "spotted") or F.now > from + 3
	want(near(F.now - from, J.SeenSeconds + 0.1, 0.15), "a camera sees him after SeenSeconds", ("%.2f s"):format(F.now - from))
	run(1.3)
	want(inCell(a) and near(a:GetAttribute("CellOpen"), F.now + J.DoorAgain - 0.6, 0.5), "seen: the cell again, its door a little later")
	end
	-- leaving in the middle, at every kind of moment
	for _, when in ipairs({ 0.2, 1.55, 3, 7 }) do
		local p = newPlayer("Leaver" .. when)
		task.spawn(Jail.lock, p, when > 5 and "start" or nil)
		run(when)
		leaves(p)
		run(3)
		want(not outs[p] and not getCar(p), "left after " .. when .. " s: forgotten")
	end
	local p = newPlayer("Leaver")
	lock(p) run(3)
	leaves(p) run(3)
	want(#F.errors == 0, "left in his cell: no error")
	-- everybody gets a cell of his own, more than cells share one
	Jail.call(a, "bail") run(0.3)
	local crowd, count, places = {}, {}, {}
	for i = 1, #J.Cells + 2 do
		crowd[i] = newPlayer("Crowd" .. i)
		task.spawn(Jail.lock, crowd[i], i % 2 == 0 and "start" or nil)
	end
	run(2.2)
	local most, close = 0, 99
	for i, q in ipairs(crowd) do
		local c = q:GetAttribute("JailCell")
		count[c] = (count[c] or 0) + 1
		most = math.max(most, count[c])
		for _, o in ipairs(places) do close = math.min(close, (o - place(q)).Magnitude) end
		places[i] = place(q)
		want(inCell(q), "crowd: everybody stands in a cell")
	end
	want(most == 2 and close > 2, "crowd: the emptiest cell first, nobody inside another", most, close)
	for _, q in ipairs(crowd) do leaves(q) end
	run(0.5)
end

---------------------------------------------------------------------
-- the station's four cells (Config.BigPrison = false): as before
---------------------------------------------------------------------
if MODE == "old" then
	for _, w in ipairs({ { "through the front door", -12, 3, -10 }, { "over the garage", -100, 3, 60 } }) do
		forget(a)
		lock(a) run(3)
		putAt(a, w[2], w[3], w[4]) run(0.4)
		want(outs[a] == "breakout" and stars[a] == 1 and notes[a].breakouts == 1 and spawnAt[a] == J.Exits[1], "old: out " .. w[1], J.zone(Vector3.new(w[2], w[3], w[4])))
		want(said(cop, "breakout") == nil, "old: no message to the police, as before")
	end
	forget(a)
	lock(a) run(3)
	local T = J.Truck
	run(20)
	want(J.truck(F.now).idle and J.truck(F.now).z == T.Yard and J.gateOpen(3, F.now) == 0, "old: nobody in the truck: it stands, its gate is shut")
	local from = F.now
	putAt(a, T.X, 5, T.Yard) run(0.6)
	want(not J.truck(F.now).idle, "old: he hides in it: it goes")
	while not outs[a] and F.now < from + T.Home do
		local truck = J.truck(F.now - 0.15)
		putAt(a, T.X, 5, truck.z)
		run(1 / 60)
	end
	want(outs[a] == "truck" and stars[a] == 1, "old: out in the truck", tostring(outs[a]))
	want(a.Character ~= nil and getCar(a):GetAttribute("Parked"), "old: on his feet, his car stands there")
	run(T.Home) want(J.truck(F.now).idle, "old: a truck stands in the yard again")
	forget(a)
	lock(a) run(3)
	for _, h in ipairs({ "pull", "fuse", "cable", "x", 5 }) do want(Jail.call(a, h, 1).ok == false, "old: no hands") end
	local n = 0
	for _ in pairs({ J.Cells[1], J.Cells[2], J.Cells[3], J.Cells[4] }) do n = n + 1 end
	want(n == 4 and #J.Cells == 4, "old: four cells")
	want(near(J.gateOpen(1, 1) , 1) and near(J.gateOpen(2, 1), 0) and near(J.gateOpen(2, 5), 1), "old: one gate opens while the other is shut")
end

---------------------------------------------------------------------
-- the big prison
---------------------------------------------------------------------
if BIG then
	local W = dofile(arg[1] .. "/walk.lua")(J)
	local WAYS = dofile(arg[2] .. "/ways.lua")
	local v = Vector3.new
	-- the way as places to go to; where he stands still for a while is one place
	local PATHS = {}
	for way, pts in pairs(WAYS) do
		local out = {}
		for _, s in ipairs(W.path(pts, 16)) do
			local l = out[#out]
			if l and l.p == s.p then l.does = s.does or l.does else out[#out + 1] = s end
		end
		PATHS[way] = out
	end
	local G, U, CB, T = J.Grate, J.Fuse, J.Cable, J.Truck
	local kitchenLock = home:FindFirstChild("KitchenLock")
	want(kitchenLock ~= nil and powerBox:HasTag("Punchable") and kitchenLock:HasTag("Punchable"), "the box and the lock take punches")
	local function clear() for _, k in ipairs({ "PrisonDark", "PrisonGrate", "PrisonKitchen", "PrisonTruck" }) do workspace:SetAttribute(k, nil) end powerBox:SetAttribute("Hits", nil) kitchenLock:SetAttribute("Hits", nil) end
	local function alarmed(p) return (p:GetAttribute("PrisonAlarm") or 0) > F.now end
	local function calm(p) till(function() return not alarmed(p) end, 20) end

	-- somebody who looks where he goes. hands[what](p, clock) does it, true when it is done
	-- behind = how far back the judge looks (his line); lag = the same, but 0 when the real client moves him with the truck
	local function walk(p, way, hands, lag, behind)
		local P = PATHS[way]
		local function clock() return F.now - (behind or lag) end
		local i, last, seen, back, start = 1, nil, 0, 0, F.now
		local patience, bold, on = 0, 0, false
		while p:GetAttribute("Lockup") and p.Parent and F.now < start + 200 do
			run(0.1)
			if not p:GetAttribute("Lockup") or not p.Character then break end
			local t = clock()
			if p:GetAttribute("PrisonRide") then goto next end
			if last and (place(p) - last).Magnitude > 1.5 then -- (the server put him somewhere else)
				back = back + 1
				i, last = 1, nil
			end
			if alarmed(p) and not on then seen = seen + 1 end
			on = alarmed(p)
			if t < (p:GetAttribute("CellOpen") or 1e9) and i == 1 then last = nil goto next end
			if P[i].does == "truck" then
				local truck = J.truck(t)
				if lag > 0 then -- (his own screen does this: JailClient)
					local dz = 0
					local z = truck.z
					local from = F.now
					while p:GetAttribute("Lockup") and p.Character and F.now < from + 40 do
						run(1 / 60)
						if not p.Character then break end
						local now = J.truck(clock())
						local q = place(p)
						putAt(p, q.X, q.Y, q.Z + now.z - z)
						z = now.z
					end
				else run(20) end
				goto next
			end
			do
				local j = math.min(i + 1, #P)
				local ok = W.free(P[j], t)
				bold = bold - 0.1
				if ok and bold <= 0 then
					local touch = 0
					for k = 1, 10 do
						local s = P[math.min(i + k, #P)]
						if J.lit(t + k * 0.1, s.p, s.zone, -0.4) then touch = touch + 1 end
					end
					ok = touch <= 1
					patience = ok and 0 or patience + 0.1
					if patience > 6 then bold, patience = 1, 0 end
				end
				if ok then
					i = j
					putAt(p, P[i].p.X, P[i].p.Y, P[i].p.Z)
					last = P[i].p
					local does = P[i].does
					if does and hands[does] and not hands[does](p, clock) and not inCell(p) then return nil, seen, back end -- (in the cell: caught at it, from the start)
				else
					last = place(p)
				end
			end
			::next::
		end
		return F.now - start, seen, back
	end

	if not CLIENT then
		-- he chose to be a robber
		forget(a)
		local t = F.now
		lock(a, "start")
		run(0.2)
		want(a:GetAttribute("Bail") == nil and inCell(a), "start: straight in the cell, no bail")
		want(near(a:GetAttribute("CellOpen"), t + 2.1, 0.15), "start: his door opens after 2 s")
		want(a:GetAttribute("JailCell") == 4, "start: alone in the middle cell")
		want(Jail.call(a, "bail").ok == false, "start: nothing to pay")
		run(J.StartSeconds - 3)
		want(inCell(a), "start: he has two minutes")
		run(5)
		want(outs[a] == "time" and not stars[a], "start: then he is let out")

		-- each way out, from several moments, on a good and on a bad line
		local HANDS = {
			pull = function(p, clock)
				local from = F.now
				while F.now < from + 12 do
					run(0.3)
					local r = Jail.call(p, "pull")
					if r.open then run(0.5) return true end
				end
			end,
			fuse = function(p) for _ = 1, 40 do run(0.45) if J.isDark(F.now) then return true end punch(p, powerBox) end end,
			lock = function(p) for _ = 1, 40 do run(0.45) if J.lockBroken(F.now - 0.7) then return true end punch(p, kitchenLock) end end,
			ride = function(p) calm(p) return Jail.call(p, "cable").ok end,
		}
		print(("  %-6s %4s  %-22s %s"):format("way", "out", "seconds", "seen, taken back"))
		for _, way in ipairs({ "drain", "cable", "truck", "gate" }) do
			local lo, hi, n, all, eyes, wrong = 999, 0, 0, 0, 0, 0
			for k = 1, 24 do
				local ping = k % 3 == 0 and 0.3 or 0.05
				clear()
				forget(a) forget(cop) forget(bystander)
				a.ping = ping
				run(k * 1.37 % 17)
				-- k even: the first visit. A police player is on, but not for k = 1, 5, 9...: only then nobody looks for him
				cop:SetAttribute("Officer", k % 4 ~= 1 and 2 or nil)
				local hunted = k % 4 == 3
				lock(a, k % 2 == 0 and "start" or nil)
				a:SetAttribute("Test", nil)
				local s, seen, back = walk(a, way, HANDS, ping + 0.1)
				all, eyes, wrong = all + 1, eyes + (seen or 0), wrong + (back or 0)
				if k % 2 == 0 then want(outs[a] == way and seen == 0 and s < 60, "a first visit: always out, never an alarm", tostring(outs[a]), seen, s) end
				if outs[a] == way then
					n, lo, hi = n + 1, math.min(lo, s), math.max(hi, s)
					run(0.1)
					local info, news = said(a, "free"), said(cop, "breakout")
					local spot = false
					for _, cf in ipairs(J.CarsBy[way]) do spot = spot or cf == spawnAt[a] end
					want(info.how == "breakout" and info.way == way and stars[a] == (hunted and 1 or nil) and notes[a].breakouts == 1 and clean(a) and (info.hunted == true) == hunted, way .. ": looked for only when police are on, noted once")
					want(spot and getCar(a) ~= nil and J.zone(J.Frame:PointToObjectSpace(spawnAt[a].Position)) == "out", way .. ": his car waits outside that way")
					want(a.Character ~= nil and getCar(a):GetAttribute("Parked") == true and zone(a) == "out", way .. ": he stands outside on his own feet, the car is empty")
					want((news ~= nil) == hunted and not told[bystander], way .. ": only the police hear of it")
				else
					print(("    not out: %s, start %d, line %.2f s: %s after %.0f s, seen %d"):format(way, k, ping, tostring(outs[a]), s or -1, seen or -1))
					ctx.despawn(a)
					outs[a] = nil
					if a:GetAttribute("Lockup") then leaves(a) a = newPlayer("Aung", 1000) end
				end
			end
			print(("  %-6s %2d/%d  %4.1f .. %-13.1f %d, %d"):format(way, n, all, lo, hi, eyes, wrong))
			want(n >= all * 0.8, way .. ": he gets out", n, "of", all)
			want(wrong == 0, way .. ": nobody honest is taken back by the gates", wrong)
		end
		a.ping = 0.05
		cop:SetAttribute("Officer", true)
		J.StartSeconds = 300 -- (what follows keeps one man in there for longer than a first visit)

		-- (in the cell: from there, before the judge looks for the first time, he may be put anywhere)
		local function begin(p)
			if p:GetAttribute("Lockup") then putAt(p, place(p).X, -60, place(p).Z) else lock(p, "start") end
			for _ = 1, 300 do if inCell(p) and p:GetAttribute("CellOpen") < F.now + 5 then return end run(1 / 60) end
			want(false, "back in the cell")
		end

		-- somewhere in there
		local function inside(x, y, z)
			clear() forget(a)
			for _ = 1, 9 do -- (the judge looked in the very moment he stood in the cell: again)
				begin(a) putAt(a, x, y, z) run(0.12)
				if (place(a) - v(x, y, z)).Magnitude < 1 then return end
			end
			want(false, "put at a place")
		end

		-- nobody does anything: nothing moves but the lamps and the cameras
		clear() forget(a)
		local moved = 0
		for x = 0, 200, 0.5 do
			for i, g in ipairs(J.Gates) do if J.gateOpen(i, F.now + x) ~= (g.open or 0) then moved = moved + 1 end end
			local truck = J.truck(F.now + x)
			if not truck.idle or truck.moving or truck.z ~= T.Yard or truck.doors ~= 1 or J.lidOpen(F.now + x) ~= 0 then moved = moved + 1 end
		end
		want(moved == 0, "nobody touches anything: no gate, no lid, no truck moves", moved)

		-- the lid
		inside(G.At.X - 5, 3.4, G.At.Z - 3)
		local function pull() return Jail.call(a, "pull") end
		want(pull().n == 1, "lid: the first heave")
		want(not pull().ok, "lid: not faster than hands") run(0.2)
		for i = 2, G.Pulls - 1 do want(pull().n == i and J.lidOpen(F.now) == 0, "lid: one more") run(0.2) end
		want(pull().open == true, "lid: the last one opens it")
		run(0.5) want(J.lidOpen(F.now) == 1 and pull().open, "lid: it is up")
		run(G.Stay + 1) want(J.lidOpen(F.now) == 0, "lid: it falls back")
		pull() run(G.Rest + 0.5) want(pull().n == 1, "lid: an old heave is forgotten")
		inside(G.At.X - 30, 3.4, G.At.Z) want(not pull().ok, "lid: not from far away")
		want(not Jail.call(a, "fuse").ok and not Jail.call(a, {}).ok, "no such hands")

		-- the power box and the dark
		inside(U.At.X - 4, 3.4, U.At.Z)
		want(not punch(bystander, powerBox) and not punch(cop, powerBox) and (powerBox:GetAttribute("Hits") or 0) == 0, "box: only prisoners break it")
		local b2 = newPlayer("Second") begin(b2)
		for i = 1, U.Need - 1 do run(0.1) want(punch(i % 2 == 0 and b2 or a, powerBox) and not J.isDark(F.now), "box: two men's punches count together") end
		run(0.2) want(punch(a, powerBox) and J.isDark(F.now), "box: the last one, dark")
		leaves(b2)
		local dark = F.now
		run(1)
		local shut, saw = {}, 0
		for x = 0.8, J.DARK - 0.8, 0.1 do
			for i, g in ipairs(J.Gates) do if g.dark and J.gateOpen(i, dark + x) < 0.99 then shut[#shut + 1] = g.id end end
			for _, way in pairs(PATHS) do for i = 1, #way, 7 do if J.lit(dark + x, way[i].p, way[i].zone, 0) then saw = saw + 1 end end end
		end
		want(#shut == 0 and saw == 0, "dark: its gates stand open, nothing sees", table.concat(shut, " "), saw)
		local open = {}
		for i, g in ipairs(J.Gates) do if g.dark then open[g.id] = true if g.id == "Fence" then want(J.gateOpen(i, dark + J.DARK + 0.1) == 0 and J.gateOpen(i, dark - 1) == 0, "dark: the fence gate is shut before and after") end end end
		want(open.Fence and open.Kitchen2 and open.MainIn and open.MainOut, "dark: fence, kitchen and both main gates")
		want(not punch(a, powerBox), "box: it is broken already")
		run(U.Again - 2.5) want(not J.isDark(F.now) and not punch(a, powerBox), "box: not again before 45 s")
		run(2.5) want(punch(a, powerBox), "box: again after 45 s")

		-- the kitchen's lock and the truck
		inside(-186, 3.4, 154)
		want(J.gateOpen(3, F.now) == 0 and J.blocked(v(-184, 3, 154), v(-180, 3, 154), F.now), "lock: shut")
		for _ = 1, J.Lock.Need do run(0.3) want(punch(a, kitchenLock), "lock: a punch") end
		run(0.7) want(J.gateOpen(3, F.now) == 1 and not punch(a, kitchenLock), "lock: broken, the gate is open")
		run(J.Lock.Stay + 1) want(J.gateOpen(3, F.now) == 0 and punch(a, kitchenLock), "lock: later it is shut again")
		inside(T.X, 5, T.Yard) run(0.7)
		want(not J.truck(F.now).idle and J.truck(F.now).z == T.Yard, "truck: he hides in it: it counts down")
		run(T.Leave - 1.2) putAt(a, T.X, 3, T.Yard + 14) run(1.5)
		want(inCell(a) == false and a:GetAttribute("Lockup") ~= nil, "truck: he gets out again before it goes: still in the yard")
		run(T.Gone - 3) want(J.truck(F.now).gone and not outs[a], "truck: it is gone without him")
		run(T.Home - T.Gone + 1) want(J.truck(F.now).idle, "truck: one stands in the yard again")

		-- the alarm
		local C = J.Cams[1]
		local function inLight()
			local ang = J.camAngle(C, F.now - 0.15)
			local d = J.camReach(C, ang) - 3
			putAt(a, C.at.X + math.cos(ang) * d, C.floor + 3, C.at.Z + math.sin(ang) * d)
		end
		J.StartSeconds = 300
		clear() forget(a) if a:GetAttribute("Lockup") then Jail.call(a, "bail") end
		local function arrested() -- (a first visit has no alarm)
			if a:GetAttribute("Lockup") then leaves(a) a = newPlayer("Aung", 1000) end
			forget(a) lock(a) till(function() return inCell(a) end, 5)
		end
		arrested() inLight() told[cop] = nil
		local from = F.now
		repeat inLight() run(1 / 60) until said(a, "alarm") or F.now > from + 4
		want(near(F.now - from, J.SeenSeconds + 0.1, 0.2) and alarmed(a), "alarm: after SeenSeconds in the light", F.now - from)
		want(not inCell(a) and said(cop, "prisonalarm") ~= nil and not said(bystander, "prisonalarm"), "alarm: he stays where he is, only the police hear it")
		want(not punch(a, powerBox) and not Jail.call(a, "pull").ok and not Jail.call(a, "cable").ok, "alarm: his hands do nothing")
		putAt(a, T.X, 5, T.Yard) run(1) putAt(a, T.X, 5, T.Yard) run(1)
		want(J.truck(F.now).idle, "alarm: the truck doesn't go")
		run(J.AlarmSeconds) want(not alarmed(a), "alarm: over when he was out of the light")

		-- a police player opens his gates, a prisoner slips through behind him, and takes his card
		inside(-181, 3.4, 213)
		local i4 = 4
		want(J.Gates[i4].id == "Fence" and J.gateOpen(i4, F.now) == 0, "card: the fence is shut")
		if not cop.Character then body(cop) end
		cop.Character:PivotTo(J.Frame * CFrame.lookAt(v(-186, 3, 213), v(-196, 3, 213))) run(0.8)
		want(J.gateOpen(i4, F.now) == 1, "card: it opens for a police player")
		want(not Jail.call(a, "pull").ok and Jail.call(a, "card").ok and a:GetAttribute("PrisonCard") == true and said(cop, "cardgone") ~= nil, "card: taken from behind his back")
		want(not Jail.call(a, "card").ok, "card: one is enough")
		putAt(cop, 0, 3, -300) run(2.2)
		want(J.gateOpen(i4, F.now) == 1, "card: the gate opens for the one who took it")
		putAt(a, -150, 3.4, 213) run(2.5)
		want(J.gateOpen(i4, F.now) == 0, "card: and shuts when he is away")
		inside(-181, 3.4, 213)
		cop.Character:PivotTo(J.Frame * CFrame.lookAt(v(-186, 3, 213), v(-176, 3, 213))) run(21)
		want(not Jail.call(a, "card").ok, "card: not from the front")
		cop.Character:PivotTo(CFrame.new(0, 100, 0)) run(2)

		inside(-300, 3.4, 156) want(not Jail.call(a, "cable").ok, "cable: not from the hall")

		-- the cable
		inside(CB.Stand.X, CB.Stand.Y + 3, CB.Stand.Z)
		t = F.now
		want(Jail.call(a, "cable").ok and not Jail.call(a, "cable").ok and a:GetAttribute("PrisonRide") == F.now, "cable: one handle, once")
		run(CB.Seconds - 0.2) want(a:GetAttribute("Lockup") ~= nil, "cable: not out before he is down")
		run(0.4) want(outs[a] == "cable" and clean(a), "cable: out at its end")
		want((J.cableAt(0) - CB.From).Magnitude < 0.01 and (J.cableAt(CB.Seconds) - CB.To).Magnitude < 0.01, "cable: from one end to the other")
		inside(CB.Stand.X, CB.Stand.Y + 3, CB.Stand.Z) Jail.call(a, "cable")
		a.Character:Destroy() a.Character = nil run(0.4)
		want(inCell(a) and not a:GetAttribute("PrisonRide"), "cable: he dies on it: the cell again")
		local r = newPlayer("Rider") begin(r) putAt(r, CB.Stand.X, CB.Stand.Y + 3, CB.Stand.Z) Jail.call(r, "cable") run(1) leaves(r) run(5)
		want(not outs[r] and not getCar(r), "cable: he leaves the game on it: forgotten")

		-- through a shut gate, over the wall, further than legs go
		local g = J.Gates[3].at
		inside(g.X - 4, 3.4, g.Z)
		run(0.3) putAt(a, g.X + 4, 3.4, g.Z) run(0.2)
		want(place(a).X < g.X, "a shut gate: taken back", place(a).X)
		workspace:SetAttribute("PrisonKitchen", F.now) run(1.2) putAt(a, g.X + 4, 3.4, g.Z) run(0.2)
		want(place(a).X > g.X, "an open gate: he is through")
		inside(-398.5, 3.4, 156) run(0.3) putAt(a, -300, 3, 300) run(0.2)
		want(place(a).Z < 200, "100 studs in one jump: taken back")
		inside(-300, 3, 316) run(0.3) for z = 316, 340, 3 do putAt(a, -300, 3, z) run(0.1) end run(0.5)
		want(not outs[a] and inCell(a), "through the outer wall: the cell, not freedom", tostring(outs[a]))
		-- a new player without a car: never left standing inside the walls
		clear() forget(a)
		profiles[a].Owned = {}
		inside(CB.Stand.X, CB.Stand.Y + 3, CB.Stand.Z) Jail.call(a, "cable") run(CB.Seconds + 0.3)
		want(outs[a] == "cable" and not getCar(a) and zone(a) == "out", "no car of his own yet: on his feet outside", zone(a))

		-- the numbers of the plan
		local P = dofile(arg[2] .. "/plan.lua")
		for i, x in ipairs(P.cells) do want(near(J.Cells[i].door.X, x) and near(J.Cells[i].door.Z, P.bars, 0.6), "plan: cell " .. i) end
		for _, x in ipairs(J.Gates) do local at = P.gates[x.id] want(at and near(x.at.X, at[1], 0.8) and near(x.at.Y, at[2]) and near(x.at.Z, at[3], 0.1), "plan: gate " .. x.id) end
		want(T.X == P.truck.x and T.Yard == P.truck.yard and T.Road == P.truck.road, "plan: truck")
		local function same(p, q) return near(p.X, q[1]) and near(p.Y, q[2]) and near(p.Z, q[3]) end
		want(same(G.At, P.grate) and same(U.At, P.fuse) and same(CB.From, P.cable.frm) and same(CB.To, P.cable.to) and CB.Hang == P.cable.hang, "plan: lid, box, cable")
		for i, l in ipairs(J.Lamps) do local ok = false for _, w in ipairs(P.towers) do ok = ok or (near(l.Head.X, w[1], 8) and near(l.Head.Z, w[2], 8)) end want(ok, "plan: lamp " .. i .. " on a tower") end
		for way, c in pairs(P.cars) do
			local cf = J.CarsBy[way][1]
			local p, d = J.Frame:PointToObjectSpace(cf.Position), J.Frame:VectorToObjectSpace(cf.LookVector)
			want(near(p.X, c[1], 0.1) and near(p.Z, c[3], 0.1) and near(d.X, c[4], 0.05) and near(d.Z, c[5], 0.05), "plan: car of " .. way, p.X, p.Y, p.Z, d.X, d.Z)
		end
		for name, b in pairs(P.zones) do
			local p = v((b[1] + b[2]) / 2, 3, (b[3] + b[4]) / 2)
			want(J.zone(p) == name, "plan: zone " .. name, J.zone(p))
		end
		want(near(J.Tree.At.X, P.tree[1]) and near(J.Tree.At.Z, P.tree[2]), "plan: the tree")
		for _, x in ipairs(J.Rows.x) do want(x > P.lines[1] and x < P.lines[2], "plan: the washing") end
		-- three signs at most, from everywhere
		local worst = 0
		for _, z in ipairs({ "cell", "hall", "gallery", "roof", "passage", "yard", "canteen", "kitchen", "power", "laundry", "loading", "gatehouse", "tunnel", "out", "far" }) do
			for _, x in ipairs({ F.now, dark + 5 }) do
				workspace:SetAttribute("PrisonDark", x == F.now and nil or dark)
				local n = 0
				J.signs(z, x, function(_, _, at, word) if at then n = n + 1 want(#word > 0 and #word < 20, "signs: short words", word) end end)
				worst = math.max(worst, n)
				for _, al in ipairs({ 0, 4 }) do want(#J.hint(z, x, false, 0, false, al) < 48, "hint: short", J.hint(z, x, false, 0, false, al)) end
			end
		end
		want(worst <= 3, "signs: three at most", worst)
		clear()
	end

	---------------------------------------------------------------------
	-- the real client on top: the same ways, his own screen does the lid, the fuses, the ride and the truck
	---------------------------------------------------------------------
	if CLIENT then
		local ANY = setmetatable({}, { __index = function() return function() return F.inst("Frame") end end })
		local colour = { __index = { Lerp = function(c) return c end } }
		Color3 = setmetatable({}, { __index = function() return function(...) return setmetatable({ ... }, colour) end end })
		F.service("TweenService")._p.Create = function() return { Play = function() end } end
		local played, screen = {}, F.inst("ScreenGui", "Screen")
		if not workspace:FindFirstChild("Terrain") then workspace.Terrain.Parent = workspace end
		local client = F.inst("Folder", "Client", game)
		local function nothing() end
		F.put(client, "UI", setmetatable({ isTouch = true, modalOpen = false, screen = function() return screen end, formatCash = tostring }, { __index = function() return nothing end }))
		F.put(client, "Audio", { play = function(key) played[key] = (played[key] or 0) + 1 return F.inst("Sound") end, ui = nothing })
		F.put(client, "SoundPlay", { has = function() return false end, play = function() return false end })
		F.put(client, "Driving", { isDriving = function() return false end, park = nothing })
		F.put(client, "OnFoot", { footMode = nothing })
		F.put(client, "Minimap", { setWaypoint = nothing })
		F.put(F.Shared, "SoundBank", { get = nothing })
		F.put(client, "PackKit", setmetatable({ WHITE = 1, FONT_BOLD = 1, mid = function() return 0 end, isUp = function() return false end, hop = nothing, paint = nothing,
			button = function() return F.inst("TextButton"), F.inst("TextLabel") end,
			new = function(class, props) local o = F.inst(class) for k, x in pairs(props) do o[k] = x end return o end }, getmetatable(ANY)))
		-- (HandGames' camera, arms and field belong to Studio: here only what the two games themselves do)
		local open
		local HG = {}
		HG.kit = { games = {}, places = {}, q = function(x) return x end, glow = function() return F.inst("ImageLabel") end, at = function() return v(0, 0, 0) end,
			make = function() return { p = F.inst("MeshPart") } end, reach = function(_, p) want(p == nil or p.X == p.X, "a hand's place is a number") end, say = nothing, shake = nothing, flash = nothing, buzz = nothing, puff = nothing }
		function HG.isUp() return open ~= nil end
		function HG.open() return open end
		function HG.start(l) open = { game = HG.kit.games[l.game], tall = HG.kit.places[l.what].tall, plane = CFrame.lookAt(l.at, l.at - l.dir), field = F.inst("Frame") } open.game.build(open) open.game.step(open) end
		function HG.stop(done) local me = open if me and done then me.over = true task.delay(0.65, function() if open == me then open = nil end end) else open = nil end end
		F.put(client, "HandGames", HG)
		F.put(client, "GoalLight", { On = true, COLOR = 1 })
		F.put(client, "Ask", arg[2] .. "/Ask.lua")
		F.put(client, "PrisonBits", arg[2] .. "/PrisonBits.lua")
		local kit = F.inst("Folder", "PrisonKit", F.service("ReplicatedStorage"))
		for _, n in ipairs({ "CellDoor", "Gate", "MainGate", "FenceGate", "FenceGateNet", "Truck", "TruckDoorL", "TruckDoorR", "CamArm", "CamHead", "CamEye", "LampHead", "LampGlass", "Grate", "WaterGate", "FuseHandle", "CableHandle", "Beacon", "BeaconGlass" }) do
			F.inst("MeshPart", n, kit):SetAttribute("Off", CFrame.identity)
		end
		local bulb = F.inst("PointLight", "Bulb", home) bulb.Brightness = 3 bulb:AddTag("PrisonLight")
		Players.LocalPlayer = a
		a.ping = 0
		call._p.asked = function(what, x) task.wait(0.03) local r = Jail.call(a, what, x) task.wait(0.03) return r end
		local JC = require(F.put(client, "JailClient", arg[2] .. "/JailClient.lua"))
		JC.init()
		local cam, pre = workspace.CurrentCamera, F.service("RunService").PreSimulation
		-- a phone's picture (812 x 375, 70 degrees high), for the pointer to a sign that is outside it
		cam.ViewportSize = v(812, 375, 0)
		F.M.WorldToViewportPoint = function(me, at)
			local r, h = me.CFrame:PointToObjectSpace(at), 375 / 2 / math.tan(math.rad(35))
			local z = math.max(math.abs(r.Z), 1e-3)
			return v(406 + r.X / z * h, 187.5 - r.Y / z * h, -r.Z)
		end
		local x, y = JC.edge(v(10, 1, -2)) want(x > 0.95, "client: the pointer: a sign to the right is on the right", tostring(x))
		x, y = JC.edge(v(-10, 0, 3)) want(x < -0.9 and y > 0, "client: the pointer: left and a bit behind", tostring(x))
		x, y = JC.edge(v(0.1, 5, 20)) want(y > 0.99, "client: the pointer: behind you is down", tostring(y))
		x, y = JC.edge(v(0, 0, 0)) want(x == 0 and y == 1, "client: the pointer: on the spot")
		local ptAll, ptOn, ptFree = 0, 0, 0
		frames = function(dt)
			if a.Character and cam.CameraType ~= Enum.CameraType.Scriptable then cam.CFrame = a.Character.HumanoidRootPart.CFrame * CFrame.new(0, 3, 8) end
			F.binds.JailRig(dt)
			if open and not open.over then open.game.frame(open, dt, 0) end
			F.binds.JailCamera(dt)
			pre:Fire(dt)
			local arrow = screen:FindFirstChild("JailPointer")
			if a:GetAttribute("Lockup") then ptAll = ptAll + 1 if arrow and arrow.Visible then ptOn = ptOn + 1 end
			elseif arrow and arrow.Visible then ptFree = ptFree + 1 end
		end
		local function prompt(id) return workspace:FindFirstChild("JailRig"):FindFirstChild("Prison" .. id, true) end
		local function use(id, times)
			run(0.3)
			local o = prompt(id)
			want(o.Enabled, "client: the prompt " .. id .. " is there")
			for _ = 1, times or 1 do o.Triggered:Fire() run(0.35) end
			return true
		end
		local function hit(thing, done) for _ = 1, 40 do run(0.45) if done() then return true end punch(a, thing) end end
		local crawled = 0
		local HANDS = {
			pull = function() use("Lid", G.Pulls) run(0.3) return J.lidOpen(F.now) > 0.5 end,
			fuse = function() local ok = hit(powerBox, function() return J.isDark(F.now) end) run(0.3) want(bulb.Brightness == 0, "client: the lights are out") return ok end,
			lock = function() return hit(kitchenLock, function() return J.lockBroken(F.now - 0.7) end) end,
			ride = function(p) local ok = use("Cable") run(1.8) want(p.Character and place(p).X < -430 and cam.CameraType == Enum.CameraType.Scriptable, "client: the ride carries him over the wall") run(1.4)
				want(p.Character and (place(p) - (CB.To - v(0, CB.Hang, 0))).Magnitude < 4, "client: he hangs at the end of the cable") return ok end,
		}
		for _, way in ipairs({ "drain", "cable", "truck", "gate" }) do
			clear() forget(a) run(3)
			lock(a, "start")
			local s, seen, back = walk(a, way, HANDS, 0, 0.15)
			want(outs[a] == way and back == 0, "client: out by " .. way, tostring(outs[a]), tostring(back))
			print(("  %-6s %4.1f s, seen %d"):format(way, s or 0, seen or 0))
			run(1)
			want(cam.CameraType ~= Enum.CameraType.Scriptable and not (a:GetAttribute("PrisonRide")), "client: the camera is his again")
		end
		print(("  the pointer: on in %d of %d frames inside, %d outside"):format(ptOn, ptAll, ptFree))
		want(ptOn > 0 and ptOn < ptAll and ptFree > 0, "client: the pointer comes and goes, and outside it shows his car", tostring(ptFree))
		run(50)
		local late = ptFree run(5) want(ptFree == late, "client: after a while it is away outside", ptFree - late)
		want(bulb.Brightness == 3, "client: the lights are on again")
		-- standing in the cell: what is written every frame
		clear() forget(a) lock(a, "start") run(5)
		local n = F.writes run(5) n = (F.writes - n) / 300
		print(("  %.0f properties written a frame, standing in his cell"):format(n))
		-- far away: nothing is there any more, and it comes back
		Jail.call(a, "bail") a:SetAttribute("Lockup", nil)
		local far = frames
		frames = function(dt) cam.CFrame = CFrame.new(J.Center + v(3000, 0, 0)) F.binds.JailRig(dt) end
		run(1) want(not workspace:FindFirstChild("JailRig"), "client: far away the rig is gone")
		n = F.writes run(2) want(F.writes - n < 200, "client: far away it does nothing", F.writes - n)
		frames = far run(1) want(workspace:FindFirstChild("JailRig") ~= nil, "client: and it comes back")
		local keys = {} for k in pairs(played) do keys[#keys + 1] = k end table.sort(keys)
		print("  sounds played: " .. table.concat(keys, " "))
	end
end

for _, e in ipairs(F.errors) do bad = bad + 1 print("  ERROR " .. e) if bad > 12 then break end end
print(("  %d checks fine, %d not"):format(good, bad))
os.exit(bad == 0 and 0 or 1)
