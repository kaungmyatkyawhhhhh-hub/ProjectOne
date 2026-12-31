-- 2: cut-ups (server/Main.server.lua's CutUp handler): the client says there was a pass
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
PlayerData = plainData()
Config, CarStats = C, require("CarStats")
Store = { earnMult = function(p) return (p:GetAttribute("Cash2x") and 2 or 1) * (p:GetAttribute("Premium") and C.PremiumBonus or 1) * (p:GetAttribute("Vip") and C.VipCutBonus or 1) end }
Goals, Brands = { note = function() end }, { add = function() end }
FirstDrive, CarJobs = { running = function() return false end }, { pass = function() end } -- (neither is on here)
grantXp = ctx.grantXp
Shared = { WaitForChild = function(_, n) return n end } -- (it loads HourCap itself)
CutUp, Earned = { OnServerEvent = R.signal() }, { FireClient = function() end }
local sessions = {}
function getSession(p) sessions[p] = sessions[p] or { car = cars[p], combo = 0, lastCut = 0, cutTimes = {} } return sessions[p] end
function horizontalSpeed(part) return part.AssemblyLinearVelocity.Magnitude end
require("CutUps")
local E = C.Economy
local function hour(p, mph, every, cut, seconds)
	PlayerData.get(p).Cash = 0
	at(cars[p], Vector3.new(0, 0, 0), C.mphToSps(mph))
	local n, stop = 0, R.now + (seconds or 3600)
	while R.now < stop do
		n = n + 1
		CutUp.OnServerEvent:Fire(p, cut(n))
		R.now = R.now + every
	end
	return PlayerData.get(p).Cash, n
end
local id = 0
local function driver()
	id = id + 1
	local p = newPlayer(id, "P" .. id)
	cars[p] = newCar("bugotti_chiron_supersport")
	R.now = R.now + 10
	return p
end
local fake = function() return { closeness = 1, oncoming = true, thread = true } end

local p = driver()
local got = hour(p, 260, 0.34, fake)
check("cheat", "every pass faked, 3 a second at 260 mph, for an hour: under $400,000", got < 400000, money(got))
local slow = driver()
got = hour(slow, 60, 2, function(n) return { closeness = 1, oncoming = true, thread = true } end)
check("cheat", "the quieter fake: just under the minute cap all hour: under $250,000", got < 250000, money(got))
-- (a rejoin every 20 minutes)
local r, sum = driver(), 0
for _ = 1, 3 do
	sum = sum + hour(r, 260, 0.34, fake, 1200)
	sessions[r] = nil
	local c = cars[r]
	r = rejoin(r)
	cars[r] = c
end
check("cheat", "leaving and coming back doesn't start the hour again", sum < 400000, money(sum))

-- honest: what a pass pays, worked out here from Config (nothing capped)
local function fair(mph, closeness, combo, oncoming, thread)
	return E.CutBase * (0.6 + 0.8 * closeness) * math.clamp(mph / 100, 0.6, 2.6) * (1 + E.ComboStep * (combo - 1)) * (oncoming and E.OncomingBonus or 1) * (thread and E.ThreadBonus or 1)
end
-- the economy model's grinder: 8 a minute
local g = driver()
local want = 0
got = hour(g, 130, 7.5, function(n) want = want + math.floor(fair(130, 0.6, 1)) return { closeness = 0.6 } end)
check("honest", "a pass every 7.5 s at 130 mph for an hour: every dollar", got == want, money(got))
-- far better than that: a pass every 3 s for a whole hour, the combo never lost, one in 5 oncoming, one in 20 through the needle
local function best(passes)
	local b = driver()
	for _, k in ipairs(passes) do b:SetAttribute(k, true) end
	local m = Store.earnMult(b)
	local full = 0
	local cash = hour(b, 130, 3, function(n) full = full + math.floor(fair(130, 0.6, math.min(n, E.ComboMax), n % 5 == 0, n % 20 == 0) * m) return { closeness = 0.6, oncoming = n % 5 == 0, thread = n % 20 == 0 } end)
	return cash, full
end
local cash, full = best({})
check("honest", "a pass every 3 s all hour, combo x12 never lost: every dollar", cash == full, money(cash))
cash, full = best({ "Cash2x", "Vip", "Premium" })
check("honest", "the same with 2x Cash, VIP and Premium: every dollar", cash == full, money(cash))
-- the next hour starts at zero
R.now = R.now + 3601
sessions[p] = nil
got = hour(p, 130, 3, function() return { closeness = 0.6 } end, 60)
local again = 0
for n = 1, 20 do again = again + math.floor(fair(130, 0.6, math.min(n, E.ComboMax))) end
check("honest", "an hour later the pay is whole again", got == again, money(got))
finish()
