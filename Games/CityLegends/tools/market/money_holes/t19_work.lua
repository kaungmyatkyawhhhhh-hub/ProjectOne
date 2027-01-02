-- 19: the hands-on jobs (1 Jan 2027): server/Work.lua with its six jobs and server/Jobs.lua, on a fake clock. A good player plays each
-- for ten minutes with human hands (walks 19 studs a second, drives 45, taps with a small error); then the cheats
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "../../jobs/cframe.lua") -- (a real CFrame)
warn = function(...) print('WARN', ...) end
local PD = plainData()
workspace.p.GetPartBoundsInBox = function() return {} end
local T0 = 50000
workspace.p.GetServerTimeNow = function() return T0 + os.clock() end
R.services.TeleportService = {}
loaded.Jail = { freeSpot = function(l) return l[1] end }
loaded.OnFoot = { standUp = function(p, cf) end }
loaded.Store = { earnMult = function() return 1 end }
loaded.JobBases = { epc = {}, fire = {} }
loaded.WorkWear = { start = function() end, on = function() end, off = function() end, forget = function() end, stale = function() return false end }
-- (the item bar: tool[player] = what he holds)
local tool = {}
loaded.WorkTools = { give = function() end, take = function(p) tool[p] = nil end, inHand = function(p) return tool[p] end }
loaded.ActivityData = { dispatch = {}, dropPoints = { { name = "A", pos = Vector3.new(0, 0, 0) } } }
ctx.isBusy = function() return false end
ctx.onCarJob = function() return false end
local W, Rules = require("WorkData"), require("WorkRules")
local J = C.Jobs
J.On = true
local get = PD.get
PD.get = function(p) local d = get(p) d.Loaded = true d.Activities = d.Activities or {} return d end
local make = Instance.new
make = (function(old) return function(c, ...) local o = old(c, ...) if c == "BillboardGui" then o.p._loose = true end return o end end)(Instance.new)
local Showrooms = require("Showrooms")
Instance.new = function() return setmetatable({}, { __index = function(t, k) return k == "Triggered" and { Connect = function() end } or function() return t end end }) end
require("Jobs").init(ctx)
Instance.new = make
local call, push, jobCall = remotes.WorkCall, remotes.WorkPush, remotes.JobCall
local hears = {}
local lent, ready = {}, nil
push.FireClient = function(_, p, m) if hears[p] then hears[p](m) end end
math.randomseed(7)
-- (the same dice every time)
local seedless = Random.new

---------------- a player with a body
local nextId = 400
local function man(id)
	nextId = nextId + 1
	local p = newPlayer(nextId, "W" .. nextId)
	local rootPart = { Position = Vector3.new(0, 0, 0), SetAttribute = function() end, FindFirstChild = function() return { FindFirstChild = function() return { Text = "" } end, Destroy = function() end } end }
	local hum = { Health = 100 }
	p.p.Character = { FindFirstChildOfClass = function() return hum end, FindFirstChild = function(_, n) return rootPart end }
	p.p.body = p.p.Character
	local b = { p = p, root = rootPart, view = nil, hp = nil }
	hears[p] = function(m)
		if m.kind == "task" then b.view = m.view elseif m.kind == "flames" then b.fl = m end
		b.last = m.kind
	end
	PD.get(p).Activities.jobs = { cur = id, xp = {}, day = require("JobRules").day(os.time()), post = 0 }
	b.ask = function(what, arg) return call.OnServerInvoke(p, what, arg) end
	b.cash = function() return PD.get(p).Cash end
	b.now = function() return workspace:GetServerTimeNow() end
	b.walk = function(to, speed)
		local a, v = rootPart.Position, (speed or 19) * 0.2
		local d = flat(a, to)
		if d <= v then rootPart.Position = Vector3.new(to.X, to.Y + 3, to.Z) return true end
		rootPart.Position = Vector3.new(a.X + (to.X - a.X) / d * v, to.Y + 3, a.Z + (to.Z - a.Z) / d * v)
		return false
	end
	-- into the car, there, out again
	b.drive = function(to, done)
		if not b.trip then b.trip = { at = b.now(), long = flat(rootPart.Position, to) / 45 + 7 } p.p.Character = false cars[p] = b.car end
		if b.now() - b.trip.at >= b.trip.long then
			b.trip = nil p.p.Character = p.p.body
			b.car.PrimaryPart.Position = Vector3.new(to.X + 12, to.Y, to.Z)
			rootPart.Position = Vector3.new(to.X + 9, to.Y + 3, to.Z)
			return true
		end
		b.car.PrimaryPart.Position = rootPart.Position
	end
	b.car = newCar("toyoka_alfard") b.car.at.JobCar = id
	b.car.PrimaryPart.FindFirstChild = rootPart.FindFirstChild
	b.wait = 0
	-- (clocks in and takes the first call, for the checks below)
	b.start = function() for _ = 1, 10 do if not b.view then R.run(0.2) end end end
	-- (a lent car: the server asks for it, it stands there empty; he gets in where it stands)
	lent[b.p] = b
	return b
end
ctx.spawnCar = function(p, id, o)
	local c = newCar(id) c.at.JobCar = o.job
	c.PrimaryPart.FindFirstChild = function() return { FindFirstChild = function() return { Text = '' } end, Destroy = function() end } end
	c.PrimaryPart.Position = o.at.Position c.PrimaryPart.CFrame = o.at c.PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	cars[p] = c
end
ctx.despawn = function(p) cars[p] = nil end
loaded.OnFoot.standUp = function(p, cf) p.p.Character = p.p.body if lent[p] and cf then lent[p].root.Position = cf.Position end end
-- into the lent car, along the way to a place at a speed, and out
local function ride(b, to, speed)
	local c = cars[b.p]
	if not c then return end
	local P = c.PrimaryPart
	if b.p.p.Character then
		if b.walk(P.Position - Vector3.new(0, 3, 0)) or flat(b.root.Position, P.Position) < 6 then if ready(b, 1.2) then b.p.p.Character = false b.wait = b.now() + 1 end end
		return
	end
	local d = flat(P.Position, to.Position)
	local v = math.min(speed, d * 1.1)
	if d < 1.5 then P.AssemblyLinearVelocity = Vector3.new(0, 0, 0) P.CFrame = to return true end
	local step = (to.Position - P.Position) * (math.min(v * 0.2, d) / d)
	P.Position = P.Position + step P.AssemblyLinearVelocity = Vector3.new(v, 0, 0)
end
local function getOut(b) local P = cars[b.p].PrimaryPart b.p.p.Character = b.p.p.body b.root.Position = P.Position + Vector3.new(5, 3, 0) end
local function err(k) return (math.random() + math.random() - 1) * k end -- (seconds beside it)
-- a hand needs time between two things
function ready(b, s) if b.now() < b.wait then return false end b.wait = b.now() + s return true end
-- the moment (from began on, after now) at which the needle is at mid
local function swingAt(began, time, mid, now)
	for k = 0, 40 do
		for _, s in ipairs({ k * 2 + mid, k * 2 + 2 - mid }) do if began + s * time > now then return began + s * time end end
	end
end
-- waits for that moment, then taps: true when done
local function tapAt(b, key, when, slip)
	if b.tapKey ~= key then b.tapKey, b.tapAt = key, when() + err(slip) end
	if b.now() >= b.tapAt then local r = b.ask("tap", b.tapAt) b.tapKey = nil return r end
end

local BOT = {}
-- the shift and the radio, the same for all: true = he is busy with it
local function desk(b)
	local v = b.view
	if v and v.phase == "slip" then
		if v.phase == "slip" and b.slip ~= v.cash then b.slip, b.slips, b.wait = v.cash, (b.slips or 0) + 1, b.now() + 3 end
		return true
	elseif v and v.phase == "call" then
		if b.radio ~= v.untilAt then b.radio, b.wait = v.untilAt, b.now() + 2 return true end
		if ready(b, 1) then b.ask("take", b.far and v.calls[2] and 2 or 1) end
		return true
	end
end
-- in and out of the ring by its opening
local function cafeTo(b, to)
	local D = W.cafe
	local inside = function(p) return flat(p, D.Mid) < 7 end
	if b.dest ~= to then b.dest = to b.via = inside(b.root.Position) ~= inside(to) and not (inside(b.root.Position) and flat(to, D.Work) < 9) end
	if b.via then if b.walk(D.Gate, 20) then b.via = nil end return false end
	return b.walk(to, 20)
end
function BOT.cafe(b, skill)
	local v, D = b.view, W.cafe
	if not v or v.phase == "go" or v.phase == "rest" then cafeTo(b, D.Work) return end
	if v.phase == "make" then
		if v.noIce then b.fetch = true end
		if b.fetch then if v.noIce then cafeTo(b, D.Ice) return elseif flat(b.root.Position, D.Work) > 1 then cafeTo(b, D.Work) return end b.fetch = nil end
		if not cafeTo(b, D.Work) and flat(b.root.Position, D.Work) > D.Reach then return end
		if v.done == 0 and b.seen ~= v.guest then b.seen = v.guest b.wait = b.now() + 1.1 end
		if ready(b, 0.7) then b.ask("put", D.Menu[v.drink].parts[v.done + 1]) end
	elseif v.phase == "pour" then tapAt(b, v.pourAt, function() return v.pourAt + v.line * v.pourTime end, skill)
	elseif v.phase == "carry" then cafeTo(b, D.Tables[v.table]) end
end
function BOT.epc(b, skill)
	local v, D = b.view, W.epc
	if not v or v.phase == "rest" or v.phase == "go" then return end
	if b.at ~= v.pos then b.at, b.i = v.pos, 0 end -- (the next box can be so near that there is no drive between)
	if v.phase == "kick" then local post = v.pos + Vector3.new(45, 0, 0) if b.walk(post) then b.ask("kick", post) end return end
	if v.phase == "drive" then b.i = 0 if b.out ~= v.pos then if b.drive(v.pos) then b.out = v.pos end else b.walk(v.pos) end return end
	if v.phase == "on" then tapAt(b, v.onAt, function() return swingAt(v.onAt, D.On.time, v.mid, b.now() + 0.4) end, skill) return end
	if not ready(b, 0.8) then return end
	if v.fuse and not v.fused then
		local dead for i, r in ipairs(v.read) do if r == 0 then dead = i end end
		if not dead then b.i = b.i % D.Fuses + 1 b.ask("read", b.i) elseif v.main then b.ask("main") else b.ask("fuse", dead) end
		return
	end
	if v.wires then
		for a, j in ipairs(v.joined) do if j == 0 then
			if v.main then b.ask("main") return end
			for k, c in ipairs(v.right) do if c == v.left[a] then b.ask("wire", { a, k }) return end end
		end end
	end
	b.ask("main")
end
function BOT.fire(b)
	local v, D = b.view, W.fire
	if not v or v.phase == "rest" or v.phase == "go" then b.fl = nil return end
	if v.phase == "drive" then b.fl = nil if b.out ~= v.pos or not b.p.p.Character then if b.drive(v.pos) then b.out = v.pos b.root.Position = Vector3.new(v.pos.X + 20, v.pos.Y + 3, v.pos.Z) b.car.PrimaryPart.Position = Vector3.new(v.pos.X + 34, v.pos.Y, v.pos.Z) b.wait = b.now() + 1.5 end end return end
	if not ready(b, 0) then return end
	local want = b.wrong and (D.Right[v.what] == "water" and "powder" or "water") or D.Right[v.what] if v.tool ~= want then tool[b.p] = want b.wait = b.now() + 0.6 return end
	if b.fl and b.fl.tank < 8 then b.dry = true end
	if b.dry then
		if b.sprayed then b.ask("spray", nil) b.sprayed = false end
		b.walk(Vector3.new(b.car.PrimaryPart.Position.X - 5, v.pos.Y, v.pos.Z), 19)
		if b.fl and b.fl.tank > 90 then b.dry = false end
		return
	end
	if flat(b.root.Position, v.pos) > 24 then b.walk(v.pos) return end
	-- the biggest one; a new one costs half a second of aiming
	local best, top = b.aim or 1, 0
	if not (b.fl and b.fl.hp[best] > 0) then for i, h in ipairs(b.fl and b.fl.hp or { 100 }) do if h > top then best, top = i, h end end end
	if b.aim ~= best then b.aim = best b.wait = b.now() + 0.5 return end
	local from = b.root.Position + Vector3.new(0, 1.5, 0)
	local to = v.at[best] + Vector3.new(0, 1.2, 0)
	b.ask("spray", (to - from).Unit) b.sprayed = true
end
function BOT.janitor(b, skill)
	local v, D = b.view, W.janitor
	if not v or v.phase ~= "clean" then b.walk(D.Spots[1]) return end
	if v.needle then
		local N = v.needle local CC = D.Throw
		tapAt(b, N.at, function() return swingAt(N.at, CC.time, N.mid, b.now() + 0.3) end, skill) return
	end
	b.tapKey = nil
	if v.holding > 0 then
		local best, bd = nil, 1e9 for i = 1, 4 do local p = require("WorkJanitor").bin(i) local d = flat(p, b.root.Position) if d < bd then best, bd = p, d end end
		b.walk(best) return
	end
	local best, bd = nil, 1e9
	for i, m in ipairs(v.mess) do if m.left > 0 then local d = flat(m.pos, b.root.Position) if d < bd then best, bd = m, d end end end
	if not best then return end
	if best.kind == "gum" and bd < 4 then if b.gum ~= best.pos.X then b.gum = best.pos.X b.wait = b.now() + 0.7 end if ready(b, 0.35) then b.ask("gum") end return end
	if best.kind == "spill" and bd < 4 then b.side = -(b.side or 1) b.walk(best.pos + Vector3.new(3.4 * b.side, 0, 0)) else b.walk(best.pos) end
end
function BOT.dealer(b, _, asks)
	local v = b.view
	if v and v.phase == "drive" then
		local r for _, x in ipairs(Showrooms.List) do if x.id == v.room then r = x end end
		local c = cars[b.p] if not c then return end
		local P = c.PrimaryPart
		if v.goal == "in" or v.goal == "walk" then b.v = 0 ride(b, r.arrive, 20) return end
		if v.goal == "fast" then b.v = math.min(75, b.v + 4) elseif v.goal == "brake" then b.v = math.max(0, b.v - 6) if b.v == 0 and not v.seen then b.v = 1 end else if ride(b, r.arrive, 45) then end return end
		P.AssemblyLinearVelocity = Vector3.new(b.v, 0, 0) P.Position = P.Position + Vector3.new(b.v * 0.2, 0, 0)
		return
	end
	if not v or v.phase ~= "find" and v.phase ~= "deal" then return end
	local room for _, r in ipairs(Showrooms.List) do if r.id == v.room then room = r end end
	if v.phase == "find" then
		if b.seen ~= v.guest then b.seen = v.guest b.wait = b.now() + 2 + 1.3 * #v.clues return end -- (he reads)
		if b.now() < b.wait then return end
		local cars = require("Cars")
		for i, at in ipairs(Showrooms.slots(room)) do
			if i <= v.specs and Rules.fitsAll(cars.ById[room.cars[i]], v.clues) then
				if b.walk(at.Position) or flat(b.root.Position, at.Position) < 8 then b.ask("show") b.n = 0 b.wait = b.now() + 1 end
				return
			end
		end
	elseif ready(b, 1.1) then
		if b.n < (asks or 2) and v.face > 1 then b.n = b.n + 1 b.ask("ask") else b.ask("deal") end
	end
end

function BOT.valet(b, _, speed)
	local v = b.view
	if not v or v.phase == "rest" then return end
	if v.phase == "fetch" then b.walk(v.pos) return end
	if v.phase == "push" then b.walk(v.pos, b.run or 16) return end
	if v.phase == "go" then b.walk(v.pos) return end
	if not cars[b.p] then b.walk(v.pos) return end
	if ride(b, v.to, speed or 26) and ready(b, 0.8) and v.ready then getOut(b) end
end
-- (every bot sees to the shift first)
for id, play in pairs(BOT) do BOT[id] = function(b, skill, extra) if not desk(b) then play(b, skill, extra) end end end

local START = { valet = W.valet.Hotels[2].guest, cafe = W.cafe.Work, janitor = W.janitor.Base.Position, dealer = Showrooms.List[4].at.Position, epc = Vector3.new(35300, 36, 27600), fire = Vector3.new(35986, 23, 44577) }
local function play(id, seconds, skill, extra)
	local b = man(id)
	local s = START[id]
	b.root.Position = Vector3.new(s.X, s.Y + 3, s.Z)
	R.run(1.2) -- (Jobs' clock gives him the job)
	local c0, steps = b.cash(), math.floor(seconds / 0.2)
	local stuck, was = 0, nil
	for _ = 1, steps do
		BOT[id](b, skill, extra) R.run(0.2)
		local v = b.view local k = v and (v.phase .. tostring(v.guest) .. tostring(v.done) .. tostring(v.goal) .. tostring(v.pos)) stuck = k == was and stuck + 1 or 0 was = k
		if stuck == 400 then info("STUCK " .. id .. " " .. tostring(k) .. " noIce " .. tostring(v and v.noIce) .. " at " .. tostring(b.i) .. " main " .. tostring(v and v.main) .. " fused " .. tostring(v and v.fused) .. " car " .. tostring(cars[b.p] and cars[b.p].PrimaryPart.Position) .. " foot " .. tostring(b.p.p.Character and b.root.Position)) end
	end
	return (b.cash() - c0) / seconds * 60, b
end

local KEEP = W.Hour
for _, id in ipairs({ "cafe", "epc", "fire", "janitor", "dealer", "valet" }) do
	local good, him = play(id, 600, 0.08)
	check("honest", id .. ": a good player at rank 1, a minute (paycheck in it)", good > 650 and good < 1700, money(good))
	check("honest", id .. ": shifts end with a pay slip", (him.slips or 0) >= 2, him.slips)
	local poor = play(id, 600, 0.45, 9)
	info(id .. ": slow hands (dealer: asks until the guest looks at the door) " .. money(poor))
	R.run(1)
	players = {}
	R.services.Players.GetPlayers = function() return players end
end

---------------- cheats
local b = man("cafe") b.root.Position = W.cafe.Work + Vector3.new(0, 3, 0) R.run(1.4) b.start() 
local c0 = b.cash()
for _ = 1, 300 do b.ask("put", W.cafe.Parts[math.random(1, 6)]) b.ask("tap", b.now()) R.run(0.2) end
check("cheat", "cafe: taps everything for a minute and never walks: nothing but the paycheck", b.cash() - c0 <= 130, money(b.cash() - c0))
while b.view.phase ~= "pour" do if b.view.phase == "make" then b.ask("put", W.cafe.Menu[b.view.drink].parts[b.view.done + 1]) end R.run(0.2) end
check("cheat", "cafe: a tap from the future, from long ago, or no number, is none", not b.ask("tap", b.now() + 5).ok and not b.ask("tap", b.now() - 5).ok and not b.ask("tap", 0 / 0).ok and not b.ask("tap", "x").ok)
b.p.p.Character = false
R.run(0.4)
check("cheat", "cafe: in a car there is no work", b.view.phase == "go", b.view.phase)

b = man("epc") b.root.Position = Vector3.new(35300, 39, 27600) cars[b.p] = b.car R.run(1.4) b.start() 
check("cheat", "epc: hands in the box from across the town: no", not b.ask("main").ok and not b.ask("fuse", 1).ok)
b.root.Position = b.view.pos + Vector3.new(2, 3, 0) R.run(0.4)
local t = 0
while not b.view.fuse do b = man("epc") b.root.Position = Vector3.new(35300 + t, 39, 27600) cars[b.p] = b.car R.run(1.4) b.start() b.root.Position = b.view.pos + Vector3.new(2, 3, 0) R.run(0.4) t = t + 1 end
local r = b.ask("fuse", 1)
check("honest", "epc: a fuse with the main switch on is a bang, three seconds nothing", r.bang == true and not b.ask("main").ok)
local leak = false for k, x in pairs(b.view) do if k == "dead" or k == "patience" then leak = true end end
check("cheat", "epc: his game is not told which fuse is dead", not leak)

b = man("fire") b.root.Position = START.fire + Vector3.new(0, 3, 0) cars[b.p] = b.car b.car.PrimaryPart.Position = START.fire R.run(1.4) b.start() 
b.wrong = true c0 = b.cash()
for _ = 1, 400 do BOT.fire(b) R.run(0.2) end
check("honest", "fire: the wrong one never puts it out", b.cash() - c0 <= 220, money(b.cash() - c0))
check("cheat", "fire: a crooked aim does no harm", b.ask("spray", "x") ~= nil and b.ask("spray", Vector3.new(0 / 0, 0, 0)) ~= nil and b.ask("spray", Vector3.new(1e9, 0, 0)) ~= nil)

b = man("dealer") b.root.Position = START.dealer + Vector3.new(0, 3, 0) R.run(1.4) b.start() 
check("cheat", "dealer: his patience stays on the server, only a hint goes out", b.view.patience == nil and b.view.clues ~= nil)
local n = 0
for _ = 1, 30 do if b.ask("show").ok then n = n + 1 end end
check("cheat", "a flood of calls: twelve a second at most", b.ask("show").busy == true)
b.p:SetAttribute("Wanted", 2) R.run(0.4)
check("honest", "with stars there is no work", b.view.phase == "go")
-- every showroom: always one car and only one fits
local bad, short = 0, 0
local Dealer, Cars = require("WorkDealer"), require("Cars")
for _, room in ipairs(Showrooms.List) do
	for _ = 1, 60 do
		local specs = {} for _, id in ipairs(room.cars) do specs[#specs + 1] = Cars.ById[id] end
		local want = specs[math.random(1, #specs)]
		local cl = Dealer.clues(specs, want, function(a, z) return math.random(a, z) end)
		local fit = {} for _, s in ipairs(specs) do if Rules.fitsAll(s, cl) then fit[s.Id] = true end end
		local k = 0 for _ in pairs(fit) do k = k + 1 end
		if k > 2 or k == #specs and #specs > 2 or not fit[want.Id] then bad = bad + 1 end -- (two twins at the same price: both are right)
		if #cl < 2 or #cl > 5 then short = short + 1 end
	end
end
check("honest", "dealer: in all showrooms his own car always fits, at most one twin does too, 2 to 5 clues", bad == 0 and short == 0, bad .. " / " .. short)

---------------- the lent cars
b = man("valet") b.root.Position = START.valet + Vector3.new(0, 3, 0) R.run(1.4) b.start() R.run(0.6)
check("honest", "valet: the guest's car stands at the porch, lent (JobCar), not his", cars[b.p] and cars[b.p].at.JobCar == "valet" and b.view.phase == "key", b.view.phase)
b.p.p.Character = false R.run(0.4)
c0 = b.cash()
cars[b.p].PrimaryPart.Position = START.valet + Vector3.new(2000, 0, 0) R.run(0.6)
check("cheat", "valet: off with the guest's car: it is gone, he stands at the hotel, nothing paid", cars[b.p] == nil and b.p.p.Character and b.view.phase == "slip" and b.cash() == c0, b.view.phase)
b = man("valet") b.root.Position = START.valet + Vector3.new(0, 3, 0) R.run(1.4) b.start() R.run(0.6)
b.p.p.Character = false R.run(0.4) b.p:SetAttribute("Wanted", 2) R.run(0.6)
check("cheat", "valet: wanted in the guest's car: it is gone", cars[b.p] == nil)
b = man("valet") b.root.Position = START.valet + Vector3.new(0, 3, 0) R.run(1.4) b.start() R.run(0.6)
b.p:SetAttribute("WorkJob", nil) PD.get(b.p).Activities.jobs.cur = nil R.run(0.6)
check("cheat", "valet: leaves the job with the car out: it is gone", cars[b.p] == nil)
b = man("valet") b.root.Position = START.valet + Vector3.new(0, 3, 0) R.run(1.4) b.start() R.run(0.6)
b.p.p.Character = false R.run(0.4) cars[b.p].PrimaryPart.Position = b.view.to.Position cars[b.p].PrimaryPart.CFrame = b.view.to c0 = b.cash() R.run(0.6) getOut(b) R.run(0.4)
check("cheat", "valet: thrown into the bay in a second: nothing but the paycheck", b.cash() - c0 <= 110, money(b.cash() - c0))
b = man("valet") b.root.Position = START.valet + Vector3.new(0, 3, 0) R.run(1.4) c0 = b.cash()
for _ = 1, 300 do R.run(0.2) end
check("cheat", "valet: stands about for a minute: nothing", b.cash() - c0 <= 110, money(b.cash() - c0))

---------------- the hour
W.Hour = KEEP
players = {}
b = man("cafe")
PD.get(b.p).Activities.jobs.xp.cafe = 4500
b.p:SetAttribute("DoublePay", true)
b.root.Position = W.cafe.Work + Vector3.new(0, 3, 0) R.run(1.4) b.start() 
c0 = b.cash()
for _ = 1, 3400 * 5 do BOT.cafe(b, 0.05) R.run(0.2) end
local made = b.cash() - c0
check("cheat", "rank 5 with Double Pay, 57 minutes at the cafe: the limit holds (2 x $100,000, a tenth after it, paychecks)", made < 275000, money(made))
finish()
