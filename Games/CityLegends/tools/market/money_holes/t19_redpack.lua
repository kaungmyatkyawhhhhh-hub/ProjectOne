-- 19: "The red pack", every street ATM (server/RedPack, shared/RedPackData): runners quiet and loud, who steps on a pack, every cheat, what a minute of it pays
dofile(arg[3] or ((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua"))
plainData()
local make = Instance.new
Instance.new = function(c, q) local o = make(c, q) o.p._loose = true return o end
workspace.p.GetServerTimeNow = function() return 1e6 + R.now end
Random = { new = function(seed)
	local s = (seed or 4711) % 2147483647
	if s == 0 then s = 1 end
	local function nxt() s = s * 16807 % 2147483647 return s / 2147483647 end
	nxt() nxt() nxt()
	return { NextNumber = function(_, a, b) local k = nxt() return a and a + (b - a) * k or k end, NextInteger = function(_, a, b) return a + math.floor(nxt() * (b - a + 1)) end }
end }
local got = {}
local function spy(name) remotes[name] = { FireClient = function(_, p, m) got[p] = got[p] or {} got[p][m.kind] = (got[p][m.kind] or 0) + 1 end, FireAllClients = function(_, m) got[m.kind] = (got[m.kind] or 0) + 1 if m.kind == "start" then got.last = m end end } end
spy("RedPackPush")
local shaken = 0
local D, P = require("RedPackData"), require("RedPack")
P.init(ctx)
local AT, FACE = Vector3.new(1000, 40, 2000), Vector3.new(0.6, 0, 0.8)
local function person(id)
	local p = newPlayer(id, "P" .. id)
	local root = make("Part")
	local b = { p = p, x = 0, z = 4 }
	p.p.Character = { FindFirstChildOfClass = function() return { Health = b.dead and 0 or 100 } end, FindFirstChild = function() return root end }
	function b.put(x, z) b.x, b.z = x, z root.Position = D.world(AT, FACE, x, 3, z) end
	b.put(0, 4)
	return b
end
local function open(b, loud)
	local s = { share = 0, n = 0 } got = {}
	s.ok = P.open(b.p, { id = "atm1", at = AT, face = FACE, loud = loud, pay = function(k) s.share = s.share + k return not s.stop end, painted = function() shaken = shaken + D.Cost end, done = function(n) s.over, s.n = true, n end })
	s.plan = got.last and D.plan(got.last.seed, loud) s.t0 = R.now
	return s
end
-- a runner: nearest note he can still reach; careful = goes round a ticking pack
local function play(b, loud, speed, late, careful)
	b.put(0, 4)
	local s = open(b, loud) shaken = 0
	local dt = 1 / 20
	while not s.over and R.now - s.t0 < 90 do
		R.run(dt)
		local t = R.now - s.t0
		if t > late then
			local best, bd
			for i, n in ipairs(s.plan.notes) do
				if not n.red then
					local x, z, h = D.at(s.plan, n, t + .1)
					if x and not (s.had and s.had[i]) then
						local d = math.sqrt((x - b.x) ^ 2 + (z - b.z) ^ 2)
						if d < 1.2 and h == 0 then s.had = s.had or {} s.had[i] = true end
						if d / speed < n.t + D.Air + n.life - t and (not bd or d < bd) then best, bd = { x, z }, d end
					end
				end
			end
			local dx, dz = 0, 0
			if best then dx, dz = best[1] - b.x, best[2] - b.z end
			if careful then for i, n in ipairs(s.plan.notes) do if n.red and not (s.gone and s.gone[i]) then
				local d = math.sqrt((n.x - b.x) ^ 2 + (n.z - b.z) ^ 2)
				if t > n.t + D.Air and d < D.Arm then s.seen = s.seen or {} s.seen[i] = s.seen[i] or t end
				if s.seen and s.seen[i] then
					if t - s.seen[i] > D.Fuse + .1 then s.gone = s.gone or {} s.gone[i] = true elseif t - s.seen[i] > .2 then dx, dz = (b.x - n.x) * 9, (b.z - n.z) * 9 end
				end
			end end end
			local d = math.sqrt(dx * dx + dz * dz)
			if d > .1 then b.put(b.x + dx / d * math.min(d, speed * dt), math.max(1, b.z + dz / d * math.min(d, speed * dt))) end
		end
	end
	s.time = R.now - s.t0 s.painted = (got[b.p] or {}).painted or 0
	return s
end
local b = person(1)
local sides, top = {}, 0
for i = 1, 400 do local p = D.plan(i * 7919, i % 2 == 0) local sum, reds = 0, 0 sides[p.wind > 0] = true
	for _, n in ipairs(p.notes) do sum = sum + n.pay if n.red then reds = reds + 1 end end
	top = math.max(top, sum) assert(reds == D.Reds and p.ends < 45, "reds " .. reds .. " ends " .. p.ends) end
check("honest", "400 throws: six red ones each, the wind from both sides, never more than today's money", sides[true] and sides[false] and top < 1.0001, top)
local N = 60
local function many(words, loud, speed, late, careful)
	local r = { share = 0, time = 0, paint = 0 }
	for _ = 1, N do local s = play(b, loud, speed, late, careful) r.share, r.time, r.paint = r.share + s.share, r.time + s.time, r.paint + s.painted R.run(2) end
	r.share, r.time, r.paint = r.share / N, r.time / N, r.paint / N
	info(string.format("%s: %d%% of the money, %.0f s, painted %.2f times", words, r.share * 100, r.time, r.paint)) return r
end
local quiet = many("quiet, runs", false, 24, .3, true)
local loud = many("loud, runs", true, 24, .3, true)
local slow = many("loud, walks, slow", true, 16, .8, true)
local blind = many("loud, walks, never looks at the packs", true, 16, .3, false)
check("honest", "quiet is safe and smaller, loud is more", loud.share > quiet.share and quiet.share > .5, string.format("%.2f %.2f", quiet.share, loud.share))
check("honest", "loud and slow gets less than quiet and quick: not free money", slow.share < loud.share)
check("honest", "not looking at the packs costs", blind.paint > slow.paint + .4, string.format("%.2f %.2f", blind.paint, slow.paint))
check("honest", "a round: 22 to 42 s", quiet.time > 22 and loud.time > 22 and loud.time < 42, string.format("%.0f %.0f", quiet.time, loud.time))
-- cheats and endings
local s = open(b, true) R.run(3)
for i, n in ipairs(s.plan.notes) do if not n.red then local x, z = D.at(s.plan, n, R.now - s.t0) if x then b.put(x, z) R.run(.05) end end end
check("cheat", "jumps from note to note", (got.took or 0) <= 4, got.took)
check("cheat", "two ATMs at once", P.open(b.p, { id = "x", at = AT, face = FACE }) == false)
b.put(0, 200) R.run(.2) check("honest", "runs away: it is over, what he has stays his", s.over)
s = open(b, true) R.run(.1) b.dead = true R.run(.2) check("honest", "falls over: over", s.over) b.dead = false
s = open(b, true) R.run(.1) b.p:SetAttribute("Lockup", 1) R.run(.2) check("honest", "caught: over", s.over) b.p:SetAttribute("Lockup", nil)
s = open(b, false) s.stop = true b.put(0, 4) for _ = 1, 400 do if s.over then break end local n = s.plan.notes[1] local x, z = D.at(s.plan, n, R.now - s.t0) if x then b.put(x, z) end R.run(.05) end
check("honest", "the ATM says no more: it ends", s.over and s.n == 1, s.n)
-- a pack by itself: kicked away, run away, stands still
local function pack(f) b.put(0, 60) local q = open(b, false) local n for _, m in ipairs(q.plan.notes) do if m.red then n = m break end end shaken = 0 R.run(n.t + D.Air + .2) b.put(n.x, n.z + 5) R.run(.1) f(n) R.run(2) b.put(0, 300) R.run(.3) return shaken, got.kick end
local a1 = pack(function() end) local a2 = pack(function(n) b.put(n.x, n.z + 16) end) local a3, kicked = pack(function(n) b.put(n.x, n.z - 2) end)
check("honest", "stands by a pack: painted. Runs off: clean. Right at it: kicked away, clean", a1 == D.Cost and a2 == 0 and a3 == 0 and kicked == 1, a1 .. " " .. a2 .. " " .. a3)
local avg = (C and 1500) * loud.share
info("loud: about " .. money(avg) .. " in " .. math.floor(loud.time) .. " s and one star; each ATM shut for 240 s: ten of them and the hour's limit as before")
finish()
