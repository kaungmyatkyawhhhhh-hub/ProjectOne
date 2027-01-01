-- 15: Lights Out, the bank robbery (server/LightsOut, shared/LightsOutData): 400 plans, a slow thumb that plays whole rounds, every way
-- it ends, every cheat I could think of, and what it pays a minute and an hour
dofile(arg[3] or ((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua"))
plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) if c == "ProximityPrompt" then o.p._loose = true end return o end
Instance.remade = true
C.Robberies = { Risk = true, Streak = true, LightsOut = true }
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
workspace.p.GetPartBoundsInRadius = function() return {} end
Random = { new = function(seed)
	local s = (seed or 4711) % 2147483647
	if s == 0 then s = 1 end
	local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end }
end }
R.services.ServerStorage = R.services.ServerStorage or Instance.new("Folder")
local MAX = C.Bank.MaxLoot
local got, wanted, told = {}, {}, 0
for _, n in ipairs({ "LightsOutPush", "RobPush" }) do
	remotes[n] = { FireClient = function(_, p, m) got[p] = got[p] or {} if type(m) == "table" then got[p][m.kind] = (got[p][m.kind] or 0) + 1 end end }
end
local Police = { onBusted = {}, getWanted = function(p) return wanted[p] or 0 end, setWanted = function(p, n) wanted[p] = n end,
	mayRob = function(p) return p:GetAttribute("Officer") == nil and p:GetAttribute("Lockup") == nil end, robbed = function() end }
loaded.Luxe = { addLoot = function(p, n, cap) local c = p:GetAttribute("Loot") or 0 local t = math.max(c, math.min(cap, c + math.floor(n))) p:SetAttribute("Loot", t > 0 and t or nil) return t, t - c end,
	levelBoost = function(_, n) return n end, fire = function() end }
workspace:SetAttribute("Dropoff", Vector3.new(38000, 18, 47000))
local D = require("LightsOutData")
local Rob, L = require("Rob"), require("LightsOut")
Rob.init(ctx, Police)
local O, F = Vector3.new(38843.75, 18.9, 45133.71), Vector3.new(-0.0468, 0, 0.9989)
F = F * (1 / math.sqrt(F.X ^ 2 + F.Z ^ 2))
local FRONT, BACK = { Position = D.world(O, F, 0, 3, -62) }, { Position = D.world(O, F, 40, 3, -62) }
local vaults, locked = 0, 0
L.init(ctx, Police, { origin = O, look = F, front = FRONT, back = BACK,
	noise = function() told = told + 1 end, wanted = function(p) wanted[p] = math.max(wanted[p] or 0, C.Bank.Stars) end,
	vault = function() vaults = vaults + 1 end, over = function(s) locked = s end, free = function() return true end })
local prompt
for _, o in ipairs(workspace:GetDescendants()) do if o.Name == "LightsOut" then prompt = o end end
assert(prompt, "no prompt")

local function person(id, x, z)
	local p = newPlayer(id, "P" .. id)
	local root = Instance.new("Part") root.Name = "HumanoidRootPart"
	local b = { p = p, root = root, x = x or D.Switch.x, z = z or D.Switch.z, feet = 0 }
	p.p.Character = { FindFirstChildOfClass = function() return { Health = b.dead and 0 or 100 } end, FindFirstChild = function() return root end,
		PivotTo = function(_, cf) root.Position = cf.Position b.x, b.z = D.own(O, F, cf.Position) end }
	function b.put(nx, nz, feet) b.x, b.z, b.feet = nx or b.x, nz or b.z, feet or 0 root.Position = D.world(O, F, b.x, D.Stand + b.feet, b.z) end
	b.put()
	return b
end
local function began() local a = workspace:GetAttribute("LightsOut") if a then local s, t = a:match("(%d+),([%d.]+)") return D.plan(tonumber(s)), tonumber(t) end end
local function reopen(...) for _, b in ipairs({ ... }) do b.put(0, -80) end R.run(D.Close + 100 + C.Bank.CooldownSeconds + C.Bank.OpenSeconds) for _, b in ipairs({ ... }) do b.p:SetAttribute("Loot", nil) wanted[b.p] = 0 got[b.p] = {} end end
local function press(b) got[b.p] = {} b.put(D.Switch.x, D.Switch.z) prompt.Triggered:Fire(b.p) return began() end

---------------------------------------------------------------------
-- a person. speed studs/s; late = s he reacts behind; the way round things is by points on foot
---------------------------------------------------------------------
local function play(b, plan, t0, o)
	local s = { still = 0, most = 0, alone = 0, last = 0, jumps = 0 }
	local dt, air = 1 / 30, nil
	local function t() return workspace:GetServerTimeNow() - t0 end
	local function over() return not L.isIn(b.p) end
	local function frame(dx, dz)
		-- a beam close by, as he saw it `late` ago: jump. A camera's circle in the way: stop
		local stop = false
		local before = t() - o.late
		if D.power(plan, before) ~= "dark" and not o.blind then
			for _, m in ipairs(plan.movers) do
				local p, q = D.at(m, before), D.at(m, before + .1)
				local own, across = m.along == "x" and b.x or b.z, m.along == "x" and b.z or b.x
				if m.kind == "beam" and not air and across > m.from - 1 and across < m.to + 1 and D.power(plan, before) == "light" then
					local v = (m.along == "x" and dx or dz) * o.speed - (q - p) / .1
					local gap = p + (q - p) / .1 * o.late - own
					if gap * v > 0 and math.abs(gap) < math.abs(v) * .22 + 1 then air = 0 s.jumps = s.jumps + 1 end
				elseif m.kind == "cam" then
					local nx, nz = b.x + dx * 5, b.z + dz * 5
					local mx, mz = m.along == "x" and p or m.from, m.along == "x" and m.from or p
					local dn, dh = math.sqrt((nx - mx) ^ 2 + (nz - mz) ^ 2), math.sqrt((b.x - mx) ^ 2 + (b.z - mz) ^ 2)
					if dn < D.See + 1.5 and dn < dh then stop = true end
					if dh < D.See + 2.5 then dx, dz = (b.x - mx) / math.max(dh, .1), (b.z - mz) / math.max(dh, .1) stop = false end -- (out of it)
				end
			end
		end
		if stop then dx, dz = 0, 0 end
		local feet = 0
		if air then air = air + dt feet = math.max(0, 50 * air - 98.1 * air * air) if feet == 0 then air = nil end end
		if dx == 0 and dz == 0 then s.still = s.still + dt s.most = math.max(s.most, s.still) else s.still = 0 end
		b.put(b.x + dx * o.speed * dt, b.z + dz * o.speed * dt, feet)
		R.run(dt)
	end
	local function go(x, z, near)
		local stuck = R.now + 25
		while not over() and R.now < stuck do
			local d = math.sqrt((x - b.x) ^ 2 + (z - b.z) ^ 2)
			if d < (near or 1.5) then return end
			frame((x - b.x) / d, (z - b.z) / d)
		end
	end
	local function rest(n) local e = R.now + n while R.now < e and not over() do frame(0, 0) end end
	local T = plan.trays
	local function open() return workspace:GetAttribute("LightsOutVault") end
	local function tray(...) for _, i in ipairs({ ... }) do go(T[i].x, T[i].z, 3) end end
	-- up the right side to its lock, along the vault wall to the other one, then the rest of the trays while the vault wakes up
	go(27, -36) tray(5, 15, 6, 16)
	if o.noVault then go(19, 4) tray(2, 7) else
		tray(8, 18) go(31, 21, 2)
		s.key = t()
		go(-31, 22.5, 2) go(31, 22.5, 2) go(-31, 22.5, 2)
		for _ = 1, 6 do if not open() and not over() then s.again = (s.again or 0) + 1 go(31, 22.5, 2) go(-31, 22.5, 2) end end
		tray(19, 9, 14, 4, 20, 10, 13, 3)
		if o.lobby then go(-16, -25) go(-6, -43) go(T[1].x, T[1].z, 3) go(T[11].x, T[11].z, 3) go(-6, -43) end
		tray(17, 7, 2, 12) go(-19, 4) go(-19, 23)
	end
	if not o.noVault then
		go(4, 24)
		while not over() and workspace:GetAttribute("LightsOutVault") and workspace:GetServerTimeNow() < workspace:GetAttribute("LightsOutVault") + D.Swing do frame(math.sin(R.now * 3) * .5, 0) end
		s.vault = t()
		go(4, 33)
		-- the piles behind the door, the next one always; then the carts
		local left = {} for i = D.HallTrays + 1, #T do left[#left + 1] = T[i] end
		while #left > 0 and not over() and (b.p:GetAttribute("Loot") or 0) < MAX do
			table.sort(left, function(p, q) return (p.x - b.x) ^ 2 + (p.z - b.z) ^ 2 < (q.x - b.x) ^ 2 + (q.z - b.z) ^ 2 end)
			local n = table.remove(left, 1) go(n.x, n.z, 3)
		end
		for _, i in ipairs(b.x < 0 and { 1, 2, 3, 4 } or { 4, 3, 2, 1 }) do
			if not over() and (b.p:GetAttribute("Loot") or 0) < MAX then go(D.Carts[i].x, 35, 4) rest(D.HandTime * D.CartHands - .2) end
			if o.greed and i == o.greed then break end
		end
		go(4, 33) go(4, 24)
		s.full = t()
	end
	-- the way out: the door while he gets through, else the lift
	local extra = workspace:GetAttribute("LightsOutLit") or 0
	if not over() then
		if D.gap(plan, t() + 7, extra) > D.Gap + .8 or o.door then
			go(24, 22) go(22, -6) go(0, -34) go(0, -46, 1) go(0, -53)
			s.way = "door"
		else
			go(24, 20) go(22, 14)
			local e = R.now + 60
			while not over() and R.now < e do if math.abs(b.x - 29.8) > 1 then go(29.8, 12, 1) else frame(0, 0) end end
			s.way = "lift"
		end
	end
	s.time = t()
	s.bag = b.p:GetAttribute("Loot") or 0
	return s
end

---------------------------------------------------------------------
-- the plans
---------------------------------------------------------------------
local long, lit, falses, first, bad, waits, shut = 0, 0, 0, 0, 0, 0, {}
local seen = {}
for seed = 1, 400 do
	local plan = D.plan(seed * 7919)
	for i, p in ipairs(plan.power) do
		local after = plan.power[i + 1]
		if after then
			long = math.max(long, after.t - p.t)
			if after.t <= p.t then bad = bad + 1 end
			if p.s == "dark" and after.s == "light" then waits = waits + 1 end
			if p.s == "cough" and after.s == "dark" then falses = falses + 1 end
		end
	end
	local k = 0
	while k < plan.close and D.gap(plan, k, 0) >= D.Gap do k = k + .5 end
	shut[#shut + 1] = k
	local key = "" for _, tr in ipairs(plan.trays) do key = key .. tr.x .. "," .. tr.z .. ";" end
	seen[key .. math.floor(plan.power[4].t * 10)] = true
end
table.sort(shut)
local n = 0 for _ in pairs(seen) do n = n + 1 end
check("honest", "400 nights: something changes at least every 8 s", bad == 0 and long <= 8, string.format("longest %.1f s", long))
check("honest", "never light without a cough first; a false start now and then", waits == 0 and falses > 100, falses .. " false starts")
check("honest", "hardly two nights alike", n > 380, n)
check("honest", "the front door closes about a minute and a half in", shut[1] > 70 and shut[400] < 140, string.format("%d to %d s, middle %d", shut[1], shut[400], shut[200]))

---------------------------------------------------------------------
-- whole rounds
---------------------------------------------------------------------
local function many(words, o, rounds)
	local r = { n = 0, again = 0, bag = 0, time = 0, out = 0, quiet = 0, hits = 0, still = 0, door = 0, lift = 0, full = 0, vault = 0 }
	for i = 1, rounds do
		local b = person(1000 + i)
		local plan, t0 = press(b)
		assert(plan, "did not start")
		local s = play(b, plan, t0, o)
		local g = got[b.p]
		r.again = r.again + (s.again or 0) r.n, r.time, r.hits, r.still = r.n + 1, r.time + s.time, r.hits + (g.caught or 0), math.max(r.still, s.most)
		if (g.out or 0) > 0 then r.out = r.out + 1 r.bag = r.bag + s.bag if s.way then r[s.way] = r[s.way] + 1 end end
		if (g.caught or 0) == 0 then r.quiet = r.quiet + 1 end
		if s.bag >= MAX then r.full = r.full + 1 end
		if s.vault then r.vault = r.vault + s.vault end
		reopen(b)
		table.remove(players, #players)
	end
	r.bag, r.time, r.hits, r.vault = r.bag / math.max(1, r.out), r.time / r.n, r.hits / r.n, r.vault / r.n
	info(string.format("%s: out %d of %d (door %d, lift %d), bag %s, full %d, %d s, vault at %d s, caught %.1f times, never seen %d, longest still %.1f s, locks again %d", words, r.out, r.n, r.door, r.lift, money(r.bag), r.full, r.time, r.vault, r.hits, r.quiet, r.still, r.again))
	return r
end
local N = tonumber(os.getenv("ROUNDS") or 40)
local good = many("good, sprints", { speed = 24, late = .2, lobby = true }, N)
local slow = many("slow thumb, walks", { speed = 16, late = .4 }, N)
local greedy = many("quick grab, no vault", { speed = 22, late = .3, noVault = true, short = true, door = true }, N)
local blind = many("runs through everything", { speed = 22, late = 0, blind = true, lobby = true }, N)
check("honest", "a good player gets out nearly always", good.out >= N * .9, good.out)
check("honest", "a slow thumb gets out more often than not", slow.out >= N * .6, slow.out)
check("honest", "a round of somebody who knows the way by heart: 60 s at the very least (and nothing stands in his way here), never over 175", good.time > 58 and slow.time < 176, string.format("%d / %d", good.time, slow.time))
check("honest", "nobody ever stands longer than one dark at the lift or the vault door", math.max(good.still, slow.still) < 13, slow.still)
check("honest", "looking pays: who runs through everything has less", blind.bag < good.bag * .85, money(blind.bag))
check("honest", "a quick grab without the vault is worth less than half", greedy.bag < good.bag * .5 and greedy.bag > 1000, money(greedy.bag))

---------------------------------------------------------------------
-- every ending
---------------------------------------------------------------------
local b = person(1)
local plan, t0 = press(b)
R.run(1)
check("honest", "the switch: running, prompt gone, not wanted", plan and not prompt.Enabled and (wanted[b.p] or 0) == 0 and b.p:GetAttribute("InBlackout"))
b.put(plan.trays[5].x, plan.trays[5].z) R.run(1.2)
local had = b.p:GetAttribute("Loot") or 0
check("honest", "a tray: walk over it and it is yours, once", had >= D.TrayPay[1] and had <= D.TrayPay[2], money(had))
R.run(2)
check("honest", "...only once", b.p:GetAttribute("Loot") == had)
for i = 1, 6 do b.put(b.x * (1 - i / 6), b.z + (-46 - b.z) * i / 6) R.run(.5) end
b.put(0, -52) R.run(.2)
check("honest", "out of the open door: the bag is his", got[b.p].out == 1 and b.p:GetAttribute("Loot") >= had)
R.run(4)
check("honest", "nobody left inside: over, shut for five minutes", workspace:GetAttribute("LightsOut") == nil and locked >= C.Bank.CooldownSeconds and not prompt.Enabled)
reopen(b)
check("honest", "...then it can be robbed again", prompt.Enabled)

local two = person(2, -31, 22.5)
plan, t0 = press(b)
b.put(20, 10) R.run(2)
two.put(-31, 22.5) R.run(.1)
check("honest", "a friend on the left lock: it waits", workspace:GetAttribute("LightsOutKey") ~= nil and workspace:GetAttribute("LightsOutVault") == nil)
b.put(31, 22.5) R.run(.1)
check("honest", "...the second lock in time: one bolt is out, two to go", workspace:GetAttribute("LightsOutBolts") == 1 and workspace:GetAttribute("LightsOutVault") == nil)
R.run(D.BoltTime - .3) check("honest", "...two friends do not open it in one moment", workspace:GetAttribute("LightsOutBolts") == 1) R.run(D.BoltTime + .6)
check("honest", "...the third time the vault opens", workspace:GetAttribute("LightsOutVault") ~= nil)
b.put(11, 38) R.run(1)
local swing = workspace:GetAttribute("LightsOutVault")
check("cheat", "a cart while the door still swings", not got[b.p].took)
check("honest", "the motor waits for the light", D.power(plan, swing - t0 + .01) == "light" and D.power(plan, swing - t0 + D.Swing - .05) == "light")
R.run(swing + D.Swing - workspace:GetServerTimeNow())
two.put(11, 38) R.run(4)
check("honest", "two at one cart: each his own money", got[b.p].took == D.CartHands and got[two.p].took == D.CartHands, (got[b.p].took or 0) .. " " .. (got[two.p].took or 0))
b.dead = true R.run(.1)
check("honest", "falls over inside: the bag is gone", b.p:GetAttribute("Loot") == nil and got[b.p].lost == 1)
b.dead = false
local st = person(3, 20, -30)
R.run(plan.close - (workspace:GetServerTimeNow() - t0) + .3)
check("honest", "still inside when it shuts: the bag is gone, he stands outside", two.p:GetAttribute("Loot") == nil and two.z < D.Hall.z0)
check("honest", "somebody who only stood there: outside, no stars", st.z < D.Hall.z0 and (wanted[st.p] or 0) == 0)
reopen(b, two, st)

-- the light
plan, t0 = press(b)
b.put(plan.trays[5].x, plan.trays[5].z) R.run(1.2)
local cam for _, m in ipairs(plan.movers) do if m.kind == "cam" and m.along == "z" then cam = m end end
local w = function() return workspace:GetServerTimeNow() - t0 end
while w() < D.First - .1 do b.put(cam.from, D.at(cam, w())) R.run(.05) end
check("honest", "in the dark no camera sees anybody", not got[b.p].caught)
local before, piles = b.p:GetAttribute("Loot"), got[b.p].took
while w() < D.First + 1 do b.put(cam.from, D.at(cam, w())) R.run(.05) end
check("honest", "in the light it does: once, stars, a part of the bag, the grille further", got[b.p].caught == 1 and wanted[b.p] == C.Bank.Stars and b.p:GetAttribute("Loot") < before + (got[b.p].took - piles) * D.TrayPay[1] and workspace:GetAttribute("LightsOutLit") == D.HitLight, money(before) .. " -> " .. money(b.p:GetAttribute("Loot")))
b.put(29.8, 12) R.run(D.LiftTime + .2)
check("honest", "the lift in the light: out with the bag", got[b.p].out == 1 and b.p:GetAttribute("Loot"), b.z)
reopen(b)
plan, t0 = press(b)
b.put(plan.trays[5].x, plan.trays[5].z) R.run(1.2)
b.put(29.8, 12) R.run(4)
check("honest", "the lift in the dark: nothing", not got[b.p].out)
b.put(0, 0) R.run(1)
reopen(b)

---------------------------------------------------------------------
-- cheats
---------------------------------------------------------------------
plan, t0 = press(b)
for i = 1, 10 do b.put(plan.trays[i].x, plan.trays[i].z) R.run(.05) end
check("cheat", "jumps from tray to tray", (got[b.p].took or 0) <= 1, got[b.p].took)
b.put(-31, 22.5) R.run(.1) b.put(31, 22.5) R.run(.1)
check("cheat", "jumps from lock to lock", workspace:GetAttribute("LightsOutVault") == nil)
b.put(0, -80) R.run(.2)
check("cheat", "jumps out of the building (fast travel): the bag is gone", b.p:GetAttribute("Loot") == nil and got[b.p].lost == 1)
reopen(b)
plan, t0 = press(b)
R.run(D.First + .1)
while D.gap(plan, w(), workspace:GetAttribute("LightsOutLit") or 0) >= D.Gap - .3 and w() < plan.close - 5 do b.put(8, -20) R.run(.5) end
b.p:SetAttribute("Loot", 5000)
b.put(0, -46) R.run(.7) b.put(0, -51) R.run(.2)
check("cheat", "through the closed grille", b.p:GetAttribute("Loot") == nil and got[b.p].out == nil)
reopen(b)
plan, t0 = press(b)
b.put(plan.trays[5].x, plan.trays[5].z) R.run(1.2)
local once = got[b.p].took
b.put(8, -46) R.run(1.5) b.put(4, -52) R.run(.2)
b.put(4, -47) R.run(1) b.put(plan.trays[5].x, plan.trays[5].z) R.run(1.5)
check("cheat", "out, in again, the same tray", once == 1 and got[b.p].out == 1 and got[b.p].took == 1, got[b.p].took)
reopen(b)
local cop = person(9) cop.p:SetAttribute("Officer", true)
check("cheat", "a police player presses the switch", press(cop) == nil)
cop.p:SetAttribute("Officer", nil) cop.p:SetAttribute("Loot", MAX)
check("cheat", "with a full bag", press(cop) == nil and got[cop.p].full == 1)
cop.p:SetAttribute("Loot", nil)
plan = press(b)
prompt.Triggered:Fire(cop.p)
check("cheat", "a second switch while it runs starts nothing new", select(2, began()) == select(2, began()) and plan ~= nil)
for _, f in ipairs(Police.onBusted) do f(b.p) end
check("honest", "caught by a police player: no longer in it", not L.isIn(b.p))
reopen(b, cop)

---------------------------------------------------------------------
-- the pay
---------------------------------------------------------------------
local row = good.bag * 1.2 / ((good.time + 20 + 80 + 150) / 60)
check("honest", "in a row of robberies: like the bank before ($3,350) or less", row > 900 and row < 3450, money(row) .. " a minute")
local p = person(77)
R.run(4000)
local cash, from, rounds = 0, R.now, 0
while R.now < from + 3600 do
	local pl, s0 = press(p)
	if pl then
		play(p, pl, s0, { speed = 24, late = .2, lobby = true })
		if p.p:GetAttribute("Loot") then R.run(30) cash = cash + Rob.payout(p.p, p.p:GetAttribute("Loot")) p.p:SetAttribute("Loot", nil) end
		rounds = rounds + 1
	end
	R.run(5)
end
check("honest", "an hour of nothing else: under the hour's limit", cash <= 180000 and cash > 60000, rounds .. " rounds, " .. money(cash) .. " = " .. money(cash / 60) .. " a minute")
finish()
