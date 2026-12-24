-- 3: duels (server/Activities.lua): two friends repeat them all day
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
local PD = plainData()
loaded.Store = { earnMult = function() return 1 end }
local AD, Act, A = require("ActivityData"), require("Activities"), C.Activities
Act.init(ctx)
local function call(p, what, a) return remotes.ActivityCall.OnServerInvoke(p, what, a) end
local finishAt
remotes.RacePush.FireClient = function(_, _, m) if m.kind == "duelGo" then finishAt = m.finish end end
local home = AD.races[1].checkpoints[10]
local function duel(a, b, seconds)
	at(cars[a], home) at(cars[b], home)
	assert(call(a, "duelAsk", b.UserId).ok, "ask")
	assert(call(b, "duelAnswer", true).ok, "answer")
	at(cars[a], finishAt) at(cars[b], finishAt)
	R.now = R.now + (seconds or 8.1)
	local one, two = call(a, "duelFinish"), call(b, "duelFinish")
	assert(one.ok and two.ok and one.place == 1 and two.place == 2)
	return one.cash, two.cash
end
local function driver(id) local p = newPlayer(id, "P" .. id) cars[p] = newCar("kio_ev6") return p end
local a, b = driver(1), driver(2)

-- honest first (nothing counted yet)
local pots = {}
for _ = 1, 3 do local x, y = duel(a, b, 40) pots[#pots + 1] = x + y end
check("honest", "the first 3 duels of the same two: full pay, " .. money(A.DuelPot) .. " and " .. money(A.DuelSecondCash), pots[1] == A.DuelPot + A.DuelSecondCash and pots[2] == pots[1] and pots[3] == pots[1] and PD.get(a).Cash == 3 * A.DuelPot and PD.get(b).Cash == 3 * A.DuelSecondCash and xp[1] == 750 and xp[2] == 240)
local c = driver(3)
local x, y = duel(c, a, 40)
check("honest", "somebody else: full pay", x == A.DuelPot and y == A.DuelSecondCash)

-- cheat: an hour of nothing else
R.now = R.now + 3601
local before = PD.get(a).Cash + PD.get(b).Cash
local stop, n = R.now + 3590, 0
while R.now < stop do
	if n % 2 == 0 then duel(a, b) else duel(b, a) end -- (they take turns at asking and winning)
	n = n + 1
end
local got = PD.get(a).Cash + PD.get(b).Cash - before
check("cheat", "the same two for an hour: the pair makes under $100,000", got < 100000, n .. " duels, " .. money(got))
cars[a], cars[b] = nil, nil
a, b = rejoin(a), rejoin(b)
cars[a], cars[b] = newCar("kio_ev6"), newCar("kio_ev6")
x = duel(a, b)
check("cheat", "leaving and coming back doesn't start the count again", x == A.DuelPot / 10, money(x))
R.now = R.now + 3601
x, y = duel(a, b)
check("honest", "an hour later: full pay again", x == A.DuelPot and y == A.DuelSecondCash)
finish()
