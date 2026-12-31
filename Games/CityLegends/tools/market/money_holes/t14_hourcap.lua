-- 14: the hour's limit (shared/HourCap.lua, 31 Dec 2026): the same dollars as the four hand-written ones it replaced (Main.server's cut-ups,
-- Challenges, CarJobs, Rob), and the one way of earning that had none: police tickets (server/Jobs.lua), with the real Jobs on a fake clock
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
local HourCap = require("HourCap")

---------------- the old four, copied from the code before
local function old(limit, pay)
	local hours = {}
	return function(id, amount, now)
		local hour = hours[id]
		if not hour or now - hour.at > 3600 then hour = { at = now, paid = 0 } hours[id] = hour end
		amount = pay(amount, limit, hour.paid)
		hour.paid = hour.paid + amount
		return amount
	end
end
local OLD = {
	{ "cut-ups", 200000, false, function(a, l, p) return math.min(a, math.max(a * 0.1, l - p)) end },
	{ "drifts", 60000, true, function(a, l, p) return math.min(a, math.floor(math.max(a * 0.1, l - p))) end },
	{ "car jobs and robberies", 90000, true, function(a, l, p) return math.floor(math.min(a, math.max(a * 0.1, l - p))) end },
}
math.randomseed(31)
for _, o in ipairs(OLD) do
	local before, cap, now, wrong, tenth = old(o[2], o[4]), HourCap.new(o[2]), 0, 0, 0
	for _ = 1, 60000 do
		now = now + math.random() * 60
		local id, amount = math.random(1, 3), o[3] and math.random(0, 9000) or math.random() * 9000
		local a, b = before(id, amount, now), cap:take(id, amount, now, o[3])
		if a ~= b then wrong = wrong + 1 end
		if a < amount then tenth = tenth + 1 end
	end
	check("honest", o[1] .. ": 60,000 payments, the same as before to the last cent", wrong == 0 and tenth > 1000, wrong .. " differ, " .. tenth .. " were over the limit")
end
local a, b = HourCap.new(1000), HourCap.new(1000)
a:take(1, 1000, 0)
check("honest", "each way of earning and each player has his own hour", b:take(1, 500, 0) == 500 and a:take(2, 500, 0) == 500 and a:take(1, 500, 0) == 50)
check("honest", "it starts again after an hour, not before", a:take(1, 500, 3600) == 50 and a:take(1, 500, 3601) == 500)

---------------- tickets
R.services.TeleportService = {}
loaded.Jail, loaded.OnFoot, loaded.Store, loaded.JobBases = {}, {}, { earnMult = function(p) return p:GetAttribute("Cash2x") and 2 or 1 end }, {}
loaded.ActivityData = { dispatch = {}, dropPoints = { { name = "A", pos = Vector3.new(0, 0, 0) }, { name = "B", pos = Vector3.new(4000, 0, 0) } } }
ctx.isBusy = function() return false end
local J = C.Jobs
J.On = true
local get = PD.get
PD.get = function(p) local d = get(p) d.Loaded = true d.Activities = d.Activities or {} return d end
-- (the kiosk and the prompts are parts in the world: not here)
local make, keepCF = Instance.new, CFrame
Instance.new = function() return setmetatable({}, { __index = function(t, k) return k == "Triggered" and { Connect = function() end } or function() return t end end }) end
CFrame = setmetatable({}, { __index = function() return function() return setmetatable({}, { __mul = function(x) return x end, __index = { Position = Vector3.new(0, 0, 0) } }) end end })
require("Jobs").init(ctx)
Instance.new, CFrame = make, keepCF
local jobPush = remotes.JobPush
local tickets = {}
jobPush.FireClient = function(_, p, m) if m.kind == "task" and m.what == "SPEEDER TICKETED" then tickets[p] = (tickets[p] or 0) + m.cash end end

local function part(car) car.PrimaryPart.FindFirstChild = function() return { FindFirstChild = function() return { Text = "" } end, Destroy = function() end } end return car end
local function driver(id) local p = newPlayer(id, "T" .. id) cars[p] = part(newCar("kio_ev6")) return p end
local function officer(id, rank)
	local p = driver(id)
	PD.get(p).Activities.jobs = { cur = "police", xp = { police = J.RankXp[rank] }, day = require("JobRules").day(os.time()), post = 0 }
	return p
end
-- his friends race past him all the time; how much the tickets alone made in `seconds`
local function hour(cop, friends, seconds)
	tickets[cop] = 0
	at(cars[cop], Vector3.new(0, 0, 0), 5)
	for _, f in ipairs(friends) do at(cars[f], Vector3.new(20, 0, 0), 300) end
	R.run(seconds)
	for _, f in ipairs(friends) do at(cars[f], Vector3.new(90000, 0, 0), 0) end
	at(cars[cop], Vector3.new(-90000, 0, 0), 0)
	return tickets[cop]
end
local full = function(rank, double) return math.floor(J.Ticket.Pay * J.RankMult[rank] * (double and J.DoublePayMult or 1) + 0.5) end
for rank = 1, #J.RankMult do
	for _, double in ipairs({ false, true }) do
		local cop = officer(100 + rank * 10 + (double and 1 or 0), rank)
		if double then cop:SetAttribute("DoublePay", true) end
		local f = driver(200 + rank * 10 + (double and 1 or 0))
		local got = hour(cop, { f }, 3)
		check("honest", string.format("rank %d%s: one speeder pays as always", rank, double and ", Double Pay" or ""), got == full(rank, double), money(got))
	end
end
local cop, friends = officer(300, 5), {}
for i = 1, 5 do friends[i] = driver(300 + i) end
local got = hour(cop, friends, 3500)
check("cheat", "five friends speed past a rank 5 officer for an hour: under $90,000", got < 90000 and got >= 60000, money(got))
local c = cars[cop]
local save = PD.get(cop)
cop = rejoin(cop)
cars[cop] = c
got = hour(cop, friends, 60)
check("cheat", "leaving and coming back doesn't start the hour again", got <= 10 * math.ceil(full(5) / 10 + 1), money(got))
R.run(3700)
got = hour(cop, { friends[1] }, 3)
check("honest", "an hour later a ticket pays in full again", got == full(5), money(got))
finish()
