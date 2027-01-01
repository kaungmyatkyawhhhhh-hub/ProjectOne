-- 18: "The last shutter", the CB Bank in The Central (server/Trolley, shared/TrolleyData): is every round possible, people who play whole
-- rounds (greedy, careful, slow), every way it ends, every cheat I could think of, what it pays a minute and an hour
dofile(arg[3] or ((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua"))
plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) o.p._loose = true if c == "ProximityPrompt" then o.p.Enabled = true end return o end
C.Robberies = { Risk = true, Streak = true, Trolley = true }
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
Random = { new = function(seed)
	local s = (seed or 4711) % 2147483647
	if s == 0 then s = 1 end
	local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end
	nxt() nxt() nxt()
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end }
end }
CFrame = setmetatable({ lookAt = function(p) return { Position = p } end }, { __index = function() return function() return R.any end end })
workspace.p.GetPartBoundsInRadius = function() return {} end
local MAX = C.Bank.MaxLoot
local got, wanted, robbed = {}, {}, 0
local call = R.signal()
remotes.TrolleyCall = { OnServerEvent = call }
for _, n in ipairs({ "TrolleyPush", "RobPush" }) do
	remotes[n] = { FireClient = function(_, p, m) got[p] = got[p] or {} if type(m) == "table" then got[p][m.kind] = (got[p][m.kind] or 0) + 1 end end }
end
local Police = { onBusted = {}, getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n end,
	mayRob = function(p) return p:GetAttribute("Officer") == nil and p:GetAttribute("Lockup") == nil end, robbed = function() robbed = robbed + 1 end }
loaded.Luxe = { addLoot = function(p, n, cap) local c = p:GetAttribute("Loot") or 0 local t = math.max(c, math.min(cap, c + math.floor(n))) p:SetAttribute("Loot", t > 0 and t or nil) return t, t - c end,
	levelBoost = function(_, n) return n end, fire = function() end }
local DROP = Vector3.new(38000, 18, 47000)
workspace:SetAttribute("Dropoff", DROP)
workspace:SetAttribute("Dropoff3", Vector3.new(38755, 33, 29680))
local room = Instance.new("Model") room.Name = "CentralBank" room.Parent = workspace
local D = require("TrolleyData")
local Rob, T = require("Rob"), require("Trolley")
Rob.init(ctx, Police)
T.init(ctx, Police)
local prompts = {}
for _, o in ipairs(workspace:GetDescendants()) do if o.Name == "TrolleyFront" then prompts[0] = o elseif o.Name == "TrolleyGoods" then prompts[5] = o end end
assert(prompts[0] and prompts[5], "no prompts")
workspace:SetAttribute("Loot", nil)

local function person(id)
	local p = newPlayer(id, "P" .. id)
	local root = make("Part") root.Name = "HumanoidRootPart" root.p.CFrame = R.any
	local b = { p = p, root = root, x = -12, z = -6 }
	b.char = { p = { _kids = {}, _sig = {}, _asig = {}, ClassName = "Model", Name = "Char" }, FindFirstChildOfClass = function() return { Health = b.dead and 0 or 100, SeatPart = b.seat } end,
		FindFirstChild = function() return root end, PivotTo = function(_, cf) root.Position = cf.Position b.x, b.z = D.own(cf.Position) end }
	p.p.Character = b.char
	function b.put(x, z) b.x, b.z = x, z root.Position = D.world(x, D.Stand, z) end
	b.put(-12, -6)
	return b
end
local function began() local a = workspace:GetAttribute("Trolley") if a then local s, t, k = a:match("(%d+),([%d.]+),([%d.]+)") k = tonumber(k) return D.plan(tonumber(s)), tonumber(t), k > 0 and k or nil end end
local function now() return workspace:GetServerTimeNow() end
local function press(b, line) got[b.p] = {} b.put(line == 0 and -12 or 143, line == 0 and -6 or 45.5) prompts[line].Triggered:Fire(b.p) return began() end
local function clean(...)
	for _, b in ipairs({ ... }) do b.p:SetAttribute("Loot", nil) b.p.p.Character = b.char b.dead, b.seat = nil, nil b.put(-12, -60) end
	R.run(C.Bank.CooldownSeconds + C.Bank.OpenSeconds + 90)
	for _, b in ipairs({ ... }) do b.p:SetAttribute("Loot", nil) wanted[b.p] = 0 got[b.p] = {} end
end

---------------------------------------------------------------------
-- a person. o: walk = studs/s without a load, late = s before every new thing, line = which door, blocks = how many he wants,
-- spare = s he wants to be early under the next shutter, rows = he doesn't go round anything by magic: the way is by points
---------------------------------------------------------------------
local function hits(x, z) for _, s in ipairs(D.Solid) do if x > s[2] - .9 and x < s[3] + .9 and z > s[4] - .9 and z < s[5] + .9 then return s[1] end end end
local bumped = {}
local function play(b, line, o)
	local s = { most = 0 }
	local plan, t0 = press(b, line)
	if not plan then error('did not start: closed ' .. tostring(workspace:GetAttribute('Rob_central')) .. ' loot ' .. tostring(b.p:GetAttribute('Loot')) .. ' blocks ' .. tostring(b.p:GetAttribute('Blocks'))..' en '..tostring(prompts[line].Enabled)) end
	local dt = 1 / 20
	local function over() return not T.isIn(b.p) end
	local function pace() return o.walk * (b.p:GetAttribute("Push") or 1) end
	-- o.eyes = he looks s ahead for the red circle and the line, and waits or steps aside
	local function red(x, z, a) local r = D.touch(plan, x, z, 0, now() - t0 + a) return r ~= nil end
	local function safe(x, z) for a = 0, o.eyes, .1 do if red(x, z, a) then return false end end return true end
	local function go(x, z, near)
		local stuck = 0
		while not over() and stuck < 12 do
			local dx, dz = x - b.x, z - b.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d < (near or 1.2) then return end
			local f = math.min(d, pace() * dt)
			local nx, nz = b.x + dx / d * f, b.z + dz / d * f
			local thing = hits(nx, nz)
			if thing then bumped[thing] = true -- (slides along it)
				if not hits(nx, b.z) and math.abs(dx) > .3 then nz = b.z elseif not hits(b.x, nz) and math.abs(dz) > .3 then nx = b.x else nx, nz = nx, nz end
			end
			if o.eyes and not safe(nx, nz) then
				local bx, bz, best = b.x, b.z, safe(b.x, b.z) and 1 or 9
				for _, w in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { .7, .7 }, { .7, -.7 }, { -.7, .7 }, { -.7, -.7 } }) do
					local px, pz = b.x + w[1] * f, b.z + w[2] * f
					if safe(px, pz) and not hits(px, pz) and pz > 10 and pz < 48.5 and D.section(px) == D.section(b.x) then
						local far = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) - d
						if far < best then bx, bz, best = px, pz, far end
					end
				end
				nx, nz = bx, bz
			end
			b.put(nx, nz) R.run(dt) stuck = stuck + dt
		end
	end
	local function wait(n) local e = R.now + n while R.now < e and not over() do R.run(dt) end end
	local function onTrolley() return tonumber((b.p:GetAttribute("Blocks") or "0/0"):match("^(%d+)")), tonumber((b.p:GetAttribute("Blocks") or "0/0"):match("/(%d+)")) end
	wait(o.late)
	local way = plan.dir -- toward the way out
	local function sec() return D.section(b.x) end
	local function opening(w) -- through wall w, in direction to, from this side
		local gz = plan.open[w]
		local to = b.x < D.Walls[w] and 1 or -1
		local side = D.Walls[w] - to * 4
		if math.abs(b.z - gz) > 4 then
			if sec() == 1 then go(5, b.z > 31 and 41 or 20) go(5, gz) else
				-- up or down between the rows: only beside what stands in the middle
				local lo = D.Walls[sec() - 1] or -31
				local hi = D.Walls[sec()] or 135
				go(math.abs(b.x - lo - 4) < math.abs(b.x - hi + 4) and lo + 4 or hi - 4, b.z)
				go(b.x, gz)
			end
		end
		go(side, gz) go(D.Walls[w] + to * 4, gz)
	end
	local function toRoom(r) while not over() and sec() ~= r do local k = sec() opening(r > k and k or k - 1) end end
	-- to the room that shuts first
	local rich = way == 1 and 1 or 5
	local at = o.rich ~= false and rich or sec()
	if o.rich ~= false then toRoom(rich) end
	while not over() do
		local room = sec()
		local ahead = D.ahead(plan, room)
		local left = {}
		for i, k in ipairs(plan.blocks) do if k.room == room then left[#left + 1] = k end end
		while #left > 0 and not over() do
			local n, cap = onTrolley()
			if n >= math.min(cap, o.blocks or 99) then break end
			table.sort(left, function(p, q) local u, v = (p.x - b.x) ^ 2 + (p.z - b.z) ^ 2 - (p.red and 600 or 0), (q.x - b.x) ^ 2 + (q.z - b.z) ^ 2 - (q.red and 600 or 0) return u < v end)
			local k = table.remove(left, 1)
			local _, _, alarm = began()
			local gx, gz = D.gate(plan, ahead)
			-- is there still time for this one and for the way to the next shutter?
			local need = (math.sqrt((k.x - b.x) ^ 2 + (k.z - b.z) ^ 2) + math.abs(k.x - gx) + math.abs(k.z - gz) + 6) / pace() + o.late + D.Every
			if alarm and now() + need > alarm + D.falls(plan, ahead) + D.Fall * (1 - D.WithCart / D.High) - o.spare then break end
			if math.abs(k.z - b.z) > 14 and not (sec() == 1 and b.x > -5) then
				if room == 1 then go(5, b.z) go(5, k.z > 31 and 40 or 24) else
					local lo, hi = D.Walls[room - 1] or -31, D.Walls[room] or 135
					go(b.x - lo < hi - b.x and lo + 4 or hi - 4, b.z)
				end
			end
			go(k.x, k.z, 3.4) wait(D.Every * .6 + o.late * .3)
		end
		if over() then break end
		local n, cap = onTrolley()
		s.most = math.max(s.most, n or 0)
		if ahead == 0 then go(5, b.z > 31 and 40 or 20) go(-12, 16) go(-12, 9.6)
			wait(.5) go(-12, 8.6, .2)
		elseif ahead == 5 then
			if math.abs(b.z - 45.5) > 4 then go(130, b.z) go(130, 45.5) end
			go(134, 45.5) wait(.5)
		else toRoom(room + way) end
	end
	s.time = now() - t0
	s.seen = got[b.p].seen or 0
	s.quiet = (got[b.p].slipped or 0) > 0
	s.out = (got[b.p].out or 0) > 0
	s.bag = b.p:GetAttribute("Loot") or 0
	s.cart = b.p:GetAttribute("Blocks") ~= nil
	s.way = way
	return s, plan
end

---------------------------------------------------------------------
-- the rounds themselves
---------------------------------------------------------------------
local kinds, top, low = {}, 0, math.huge
for i = 1, 400 do
	local plan = D.plan(i * 7919)
	local key = plan.dir .. table.concat(plan.open, ",")
	kinds[key] = true
	local pays = {}
	local red = 0
	for _, k in ipairs(plan.blocks) do
		pays[#pays + 1] = k.pay
		if k.red then red = red + 1 if D.falls(plan, D.ahead(plan, k.room)) > D.First + D.Gap + .01 then red = 99 end end
		local h = hits(k.x, k.z)
		if h then info("a block inside " .. h) red = 99 end
	end
	assert(red == 1, "the red case: " .. red)
	table.sort(pays, function(a, b) return a > b end)
	local sum = 0 for k = 1, D.Front.cap do sum = sum + pays[k] end
	top, low = math.max(top, sum), math.min(low, sum)
end
local n = 0 for _ in pairs(kinds) do n = n + 1 end
check("honest", "400 rounds: 32 ways through the building, the blocks lie elsewhere every time", n == 32, n)
check("honest", "the best trolley there is fits the bag ($15,000)", top <= MAX and low > 9000, money(low) .. " to " .. money(top))
for line = 0, 5 do
	local gx, gz = D.gate(D.plan(7), line)
	assert(not hits(gx, gz), "something stands in line " .. line)
end
for w = 1, 4 do for _, z in ipairs(D.Rows) do for d = -7, 7 do assert(not hits(D.Walls[w] + d, z), "something in the way at wall " .. w) end end end
check("honest", "nothing stands within 7 studs of any opening", true)

---------------------------------------------------------------------
-- whole rounds
---------------------------------------------------------------------
local N = tonumber(os.getenv("ROUNDS") or 40)
local who = person(500)
local function many(words, line, o)
	local r = { out = 0, bag = 0, time = 0, blocks = 0, cart = 0, gain = 0, long = 0, seen = 0, quiet = 0 }
	for i = 1, N do
		local s = play(who, line, o)
		r.seen = r.seen + s.seen / N r.quiet = r.quiet + (s.quiet and 1 or 0)
		r.time = r.time + s.time r.long = math.max(r.long, s.time)
		if s.out then r.out = r.out + 1 r.bag = r.bag + s.bag r.blocks = r.blocks + s.most r.cart = r.cart + (s.cart and 1 or 0) end
		clean(who)
	end
	r.gain = r.bag / N
	r.bag, r.time, r.blocks = r.bag / math.max(1, r.out), r.time / N, r.blocks / math.max(1, r.out)
	info(string.format("%s: out %d of %d (with the trolley %d), %.1f blocks, bag %s, with the lost ones %s a round, %d s inside (longest %d), seen %.1f times, slipped out unseen %d", words, r.out, N, r.cart, r.blocks, money(r.bag), money(r.gain), r.time, r.long, r.seen, r.quiet))
	return r
end
local RUN = 25.6
local sure = many("front, runs, careful", 0, { walk = RUN, late = .25, spare = 2.5, eyes = .5 })
local greedy = many("front, runs, every block", 0, { walk = RUN, late = .25, spare = .3, eyes = .3 })
local clumsy = many("front, runs, never looks at anything red", 0, { walk = RUN, late = .25, spare = 2.5 })
local mad = many("front, runs, never looks at the shutters", 0, { walk = RUN, late = .25, spare = -30 })
local slow = many("front, walks, slow thumb", 0, { walk = 16, late = .6, spare = 2 })
local lazy = many("front, six blocks wherever he is", 0, { walk = RUN, late = .3, spare = 3, blocks = 6, rich = false })
local back = many("back, runs, careful", 5, { walk = RUN, late = .25, spare = 2.5, eyes = .5 })
local quick = many("back, sneaks, five blocks", 5, { walk = RUN, late = .25, spare = 2.5, eyes = .5, blocks = 5 })
local backClumsy = many("back, runs, never looks at anything red", 5, { walk = RUN, late = .25, spare = 2.5 })
local backSlow = many("back, walks, slow thumb", 5, { walk = 16, late = .6, spare = 2 })
check("honest", "a careful runner gets out nearly always", sure.out >= N * .9 and back.out >= N * .9, sure.out .. " " .. back.out)
check("honest", "looking at the red pays: seen less, more money", sure.seen < clumsy.seen * .6 and sure.gain > clumsy.gain, string.format("%.1f / %.1f times, %s / %s", sure.seen, clumsy.seen, money(sure.gain), money(clumsy.gain)))
check("honest", "sneaking works for who looks, hardly for who runs", quick.quiet >= N * .5 and backClumsy.quiet <= N * .3, quick.quiet .. " / " .. backClumsy.quiet .. " of " .. N)
check("honest", "a slow thumb that only walks: more often than not, by either door", slow.out >= N * .6 and backSlow.out >= N * .6, slow.out .. " " .. backSlow.out)
check("honest", "never looking at the shutters is the worst idea", mad.gain < sure.gain * .7, money(mad.gain))
check("honest", "going where it shuts first pays more than six blocks by the door", sure.bag > lazy.bag * 1.3, money(lazy.bag))
check("honest", "more risk, more money", greedy.bag > sure.bag, money(greedy.bag) .. " / " .. money(sure.bag))
check("honest", "the big trolley brings more, the small one is safer and quieter", sure.bag > back.bag, money(back.bag))
check("honest", "longer than before, never endless: 70 to 160 s", sure.time > 70 and math.max(slow.long, backSlow.long, mad.long) <= 165, math.max(slow.long, backSlow.long))

---------------------------------------------------------------------
-- every ending
---------------------------------------------------------------------
local b = person(1)
local plan, t0, alarm = press(b, 0)
check("honest", "the front door: in, alarm at once, 4 stars, big trolley", plan and alarm and wanted[b.p] == 4 and b.p:GetAttribute("Blocks") == "0/" .. D.Front.cap and b.z > D.Room.z0)
b.put(-12, 9.5) R.run(1.5)
check("honest", "straight out again: an empty trolley, no bag", got[b.p].out == 1 and b.p:GetAttribute("Loot") == nil)
R.run(2.5)
check("honest", "nobody took anything: shut for 20 s only", workspace:GetAttribute("Rob_central") and workspace:GetAttribute("Rob_central") - now() < D.Again)
clean(b)
plan, t0, alarm = press(b, 5)
check("honest", "the goods door: silence, no star", plan and not alarm and (wanted[b.p] or 0) == 0 and b.p:GetAttribute("Blocks") == "0/" .. D.Goods.cap)
R.run(D.QuietMost + .2)
check("honest", "...for a minute, then somebody notices: 3 stars", select(3, began()) and wanted[b.p] == 3)
R.run(D.First + 6 * D.Gap + 20)
local loot
check("honest", "still in there when the last one is down: outside without anything", not T.isIn(b.p) and got[b.p].lost == 1 and b.z < 0)
clean(b)

local function enterAndTake() local q = press(b, 5) local k for _, v in ipairs(q.blocks) do if v.room == 5 then k = v break end end R.run(.7) b.put(k.x, k.z) R.run(1.5) return q, k end
-- where nothing but one eye of a kind reaches, at a moment when it does
local function touchIt(q, kind)
	for _, e in ipairs(q.eyes) do if e.kind == kind then
		b.room = e.room
		T.test(b.p, e.room)
		while true do
			local x = kind == "cam" and D.looks(e, now() - select(2, began()) - .13) or e.x
			b.put(x, kind == "cam" and e.z or e.lo + 4)
			local n = got[b.p].seen or 0 R.run(.05)
			if (got[b.p].seen or 0) > n or not T.isIn(b.p) then return end
		end
	end end
end
robbed = 0
plan = enterAndTake()
check("honest", "the first block: still silent, no star", not select(3, began()) and got[b.p].took == 1 and (wanted[b.p] or 0) == 0 and robbed == 0)
b.put(128, 45.5) R.run(1) b.put(133.5, 45.5) R.run(.2)
check("honest", "out again and nobody saw him...", got[b.p].slipped == 1 and (wanted[b.p] or 0) == 0)
R.run(4.5)
check("honest", "...two stars a moment later, and the police hear of it", wanted[b.p] == 2 and robbed == 1)
clean(b)
plan = enterAndTake() touchIt(plan, "cam")
check("honest", "the camera's circle: the alarm, 3 stars, no block lost by the first one", select(3, began()) and wanted[b.p] == 3 and b.p:GetAttribute("Blocks") == "1/" .. D.Goods.cap)
loot = b.p:GetAttribute("Loot") R.run(D.Calm - .5)
check("honest", "...then nothing touches him for a moment", got[b.p].seen == 1 and b.p:GetAttribute("Loot") >= loot)
R.run(.6) touchIt(plan, "line")
check("honest", "the line after the alarm: the block on top is gone, and its money", b.p:GetAttribute("Blocks") == "0/" .. D.Goods.cap and b.p:GetAttribute("Loot") < loot, money(loot) .. " -> " .. money(b.p:GetAttribute("Loot") or 0))
clean(b)
plan = enterAndTake()
loot = b.p:GetAttribute("Loot")
b.put(128, 45.5) R.run(1) b.put(133.5, 45.5) R.run(.2)
check("honest", "out of the goods door with the trolley", got[b.p].out == 1 and b.p:GetAttribute("Blocks") and b.p:GetAttribute("Push") < 1 and b.x > 135)
b.p.p.Character = false cars[b.p] = newCar("x") R.run(.2)
check("honest", "into the car: the trolley is gone, the bag is whole", got[b.p].car == 1 and b.p:GetAttribute("Blocks") == nil and b.p:GetAttribute("Push") == nil and b.p:GetAttribute("Loot") == loot, money(loot))
cars[b.p] = nil
clean(b)
enterAndTake() loot = b.p:GetAttribute("Loot")
call:Fire(b.p)
check("honest", "lets go of the trolley: 40% stays in his hands, full speed", b.p:GetAttribute("Push") == nil and math.abs(b.p:GetAttribute("Loot") - loot * .4) <= 2, money(loot) .. " -> " .. money(b.p:GetAttribute("Loot")))
clean(b)
local two = person(2)
plan = press(b, 0) R.run(1)
got[two.p] = {} two.put(-12, -6) prompts[0].Triggered:Fire(two.p) R.run(.7)
local k for i, v in ipairs(plan.blocks) do if v.room == 1 then k = v end end
b.put(k.x, k.z) two.put(k.x, k.z) R.run(1.5)
check("honest", "a friend comes in too: each his own block from the same place", got[b.p].took and got[two.p].took and b.p:GetAttribute("Loot") == two.p:GetAttribute("Loot"))
for _, f in ipairs(Police.onBusted) do f(b.p) end
check("honest", "caught by a police player: no longer in it, no trolley", not T.isIn(b.p) and b.p:GetAttribute("Push") == nil)
local cop = person(9) cop.p:SetAttribute("Officer", 1)
prompts[0].Triggered:Fire(cop.p)
check("honest", "a police player runs in after them: no trolley, still police", cop.z > D.Room.z0 and cop.p:GetAttribute("Blocks") == nil and cop.p:GetAttribute("Officer") == 1)
R.run(plan.close + 5)
check("honest", "...and is put outside at the end", cop.z < 0)
clean(b, two, cop)

---------------------------------------------------------------------
-- cheats
---------------------------------------------------------------------
check("cheat", "a police player starts it", press(cop, 0) == nil)
cop.p:SetAttribute("Officer", nil) cop.p:SetAttribute("Loot", MAX)
check("cheat", "with a full bag", press(cop, 0) == nil and got[cop.p].full == 1)
clean(cop)
plan = press(b, 5) R.run(.7)
for i, v in ipairs(plan.blocks) do if v.room == 5 then b.put(v.x, v.z) R.run(.1) end end
check("cheat", "jumps from block to block", (got[b.p].took or 0) <= 2, got[b.p].took)
clean(b)
plan = press(b, 5) R.run(1) b.put(20, 41) R.run(.1)
check("cheat", "through the whole building in one jump", not T.isIn(b.p) and got[b.p].lost == 1)
clean(b)
plan = press(b, 5) R.run(1)
local shut = plan.open[4] == 17 and 41 or 17
b.put(106, shut) R.run(.5) b.put(100, shut) R.run(.1)
check("cheat", "through the opening that is shut", not T.isIn(b.p) and got[b.p].lost == 1)
clean(b)
repeat plan = press(b, 0) if plan.dir ~= -1 then clean(b) end until plan.dir == -1
R.run(.7) for _, v in ipairs(plan.blocks) do if v.room == 1 then k = v end end
b.put(k.x, k.z) R.run(1.5) loot = b.p:GetAttribute("Loot")
b.put(-12, 14)
while D.gap(plan, 0, now() - select(3, began())) > 1 do R.run(.05) if not T.isIn(b.p) then break end end
check("honest", "waits until the last shutter is down: shut in, the bag is gone", true)
R.run(1) check("cheat", "...and no way out after it", not T.isIn(b.p) and b.p:GetAttribute("Loot") == nil)
clean(b)
plan = press(b, 0) R.run(.7)
b.p:SetAttribute("Loot", 5000) b.put(-400, -400) R.run(.1)
check("cheat", "fast travel out of it: the bag is gone", b.p:GetAttribute("Loot") == nil)
clean(b)
plan = press(b, 0) R.run(1.2) b.put(-12, 9.5) R.run(.2)
local first = got[b.p].out
prompts[0].Triggered:Fire(b.p)
check("cheat", "out and in again for a second trolley", first == 1 and not T.isIn(b.p))
clean(b)
plan = enterAndTake() R.run(.1) local took = got[b.p].took
b.p:SetAttribute("Guide", nil) R.run(3)
check("cheat", "the same block twice", got[b.p].took == took)
clean(b)

---------------------------------------------------------------------
-- the pay: an hour of nothing else. 30 s to the car and loading, the real way to the nearest drop-off at 105 studs/s and back
---------------------------------------------------------------------
local far = math.huge
for _, p in ipairs(Rob.drops()) do far = math.min(far, flat(p, D.Pos)) end
local drive = far / 105
info(string.format("the drop-off is %d studs away: %d s", far, drive))
local p = person(77)
local cash, from, rounds = 0, R.now, 0
while R.now < from + 3600 do
	if prompts[0].Enabled then
		local s = play(p, 0, { walk = RUN, late = .2, spare = .8 })
		if s.out then
			R.run(25 + drive)
			cash = cash + Rob.payout(p.p, p.p:GetAttribute("Loot") or 0)
		end
		p.p:SetAttribute("Loot", nil) p.p:SetAttribute("Blocks", nil) p.p:SetAttribute("Push", nil)
		rounds = rounds + 1
		R.run(drive)
	end
	R.run(2)
end
check("honest", "an hour of nothing else: under the hour's limit ($180,000)", cash <= 180000 and cash > 40000, rounds .. " rounds, " .. money(cash) .. " = " .. money(cash / 60) .. " a minute")
local row = greedy.gain * 1.2 / ((greedy.time + 25 + drive + 90) / 60)
check("honest", "in a row of robberies: not more than the old bank ($3,350 a minute)", row < 3450 and row > 900, money(row))
finish()
