-- t9: receipts, gifts and passes with the real PlayerData and Rewards (written by the independent reviewer, 24 Dec 2026)
dofile((arg[0]:gsub("[^/\\]*$", "")) .. "common.lua")
debug.info = function() return "", 0 end
local Shop = require("Shop")
for i, p in ipairs(Shop.Cash) do p.id = 100 + i end
Shop.Boost.id, Shop.Bundle.id, Shop.Launch.id = 201, 202, 203
Shop.Truck.id, Shop.Robber[1].id, Shop.Robber[2].id = 204, 401, 402
Shop.Gifts.Cash2x, Shop.Gifts.DoublePay, Shop.Gifts.Vip = 301, 302, 303
local function copy(v) if type(v) ~= "table" then return v end local o = {} for k, x in pairs(v) do o[k] = copy(x) end return o end
local disk = {}
local failKey -- a key whose writes fail
R.services.DataStoreService = { GetDataStore = function(_, name) return {
	GetAsync = function(_, k) task.wait(0.1) return copy(disk[name .. k]) end,
	UpdateAsync = function(_, k, f) task.wait(0.3) if failKey and (name .. k):find(failKey, 1, true) then error("502", 0) end local new = f(copy(disk[name .. k])) if new ~= nil then disk[name .. k] = copy(new) end return new end,
	IncrementAsync = function(_, k, n) task.wait(0.1) disk[name .. k] = (disk[name .. k] or 0) + n return disk[name .. k] end,
} end }
local gid = 0
R.services.HttpService = R.services.HttpService or {}
R.services.HttpService.GenerateGUID = function() gid = gid + 1 return "g" .. gid end
local MS = R.services.MarketplaceService
local owns = {}
MS.UserOwnsGamePassAsync = function(_, _, id) return owns[id] == true end
local windowClosed
MS.PromptGamePassPurchaseFinished = { Connect = function(_, f) windowClosed = f end }
R.services.Players.PlayerMembershipChanged = { Connect = function() end }
for _, name in ipairs({ "PolicyService", "GroupService", "SocialService", "TextService", "AnalyticsService", "BadgeService", "ServerStorage" }) do R.services[name] = R.services[name] or {} end
local PD = require("PlayerData")
local Rewards, Store = require("Rewards"), require("Store")
local giftCall
Store.init({ remote = function() return setmetatable({}, { __newindex = function(_, k, f) if k == "OnServerInvoke" then giftCall = f end end }) end }, {
	Rewards = { data = Rewards.data, send = function() end, refresh = function() end },
	Houses = { bayRoom = function() return nil end, rebuild = function() end },
	Cars = { forSale = function() return true end, ById = {} }, notify = function() end, wear = function() end })
local function dress(p) p.p.MembershipType, p.p.HasRobloxSubscription, p.p.CharacterAdded = 0, false, R.signal() return p end
local function join(id, noRun)
	local p = dress(newPlayer(id, "P" .. id))
	task.spawn(function() PD.load(p) end)
	R.services.Players.PlayerAdded:Fire(p)
	if not noRun then R.run(4) end
	return p
end
local function leave(p)
	for i, q in ipairs(players) do if q == p then table.remove(players, i) end end
	p.Parent = nil
	task.spawn(function() PD.release(p) end)
end
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted
local function receipt(p, id, pid) local out = {} task.spawn(function() out.d = Store.processReceipt({ PlayerId = p.UserId, PurchaseId = pid, ProductId = id }) end) return out end

-- A: one paid gift, the buyer leaves while the gift is on its way
local f1, f2, f3 = join(1), join(2), join(3)
local b = join(9)
assert(PD.get(b) and PD.get(b).Loaded, "not loaded")
local got = {}
for i, f in ipairs({ f1, f2, f3 }) do
	R.run(1)
	info("pick " .. i .. ": " .. tostring(giftCall(b, "choose", "Vip", f.UserId).ok))
	local r = receipt(b, 303, "ONE_PAYMENT")
	R.run(0.1)
	leave(b)
	R.run(4)
	got[i] = f:GetAttribute("Vip") == true
	info("receipt -> " .. (r.d == GRANTED and "granted" or "not processed yet") .. ", friend " .. i .. " has VIP: " .. tostring(got[i]) .. ", saved: " .. tostring(Rewards.data(PD.get(f)).Gifted.Vip))
	b = join(9)
end
check("cheat", "A one payment = one gift", not (got[1] and got[2]))

-- A2: honest: only the buyer's own save fails once; the friend left the server meanwhile? the friend stays: a free second gift
R.run(1)
giftCall(b, "choose", "Cash2x", 1)
failKey = "p_9"
local r = receipt(b, 301, "SECOND") R.run(3)
failKey = nil
local r2 = receipt(b, 301, "SECOND") R.run(3)
check("honest", "A2 buyer's save fails once: friend has it and no spare gift is left", f1:GetAttribute("Cash2x") == true and (Rewards.data(PD.get(b)).GiftCredit.Cash2x or 0) == 0, "credits " .. tostring(Rewards.data(PD.get(b)).GiftCredit.Cash2x))

-- B: the faked pass window, a new visit each time (another server in life: `doubted` is this server's table)
local c = join(20)
local on = 0
for visit = 1, 3 do
	windowClosed(c, C.Passes.Cash2x, true)
	for _ = 1, 25 do R.run(10) if c:GetAttribute("Cash2x") then on = on + 10 end end
	leave(c) R.run(3)
	c = join(20)
end
check("cheat", "B faked window, leave after 250 s, come back, again", on < 300, on .. " s of 2x Cash in 750 s, never paid")

local hb = join(21)
owns[C.Passes.Vip] = true
windowClosed(hb, C.Passes.Vip, true) R.run(1)
check("honest", "B2 a real buy, Roblox says yes: on within 1 s", hb:GetAttribute("Vip") == true)
owns[C.Passes.Vip] = nil
local hc = join(22)
windowClosed(hc, C.Passes.DoublePay, true) R.run(20)
owns[C.Passes.DoublePay] = true R.run(40)
check("honest", "B3 Roblox slow to say yes (20 s): on after it", hc:GetAttribute("DoublePay") == true)
owns[C.Passes.DoublePay] = nil

-- C: joining with a receipt that waits (bought on the store page, or a failed save before): Roblox asks at the join
local e = join(30, true)
local rc = receipt(e, 101, "WAITING")
R.run(6)
check("honest", "C receipt asked at the join, before the save is loaded: given in this visit without another purchase", rc.d == GRANTED, "cash " .. tostring(PD.get(e).Cash))

-- D: boost at the cap
local g = join(40)
for i = 1, 24 do receipt(g, 201, "b" .. i) R.run(0.5) end
R.run(1)
local before = Rewards.data(PD.get(g)).BoostLeft
local rb = receipt(g, 201, "b25") R.run(1)
info("D boost 25: " .. before .. " -> " .. Rewards.data(PD.get(g)).BoostLeft .. (rb.d == GRANTED and " (paid, granted)" or ""))

-- E: two spare gifts to one friend, two different passes in the same second
local h, k = join(50), join(51)
receipt(h, 301, "e1") R.run(1) receipt(h, 302, "e2") R.run(1.5)
R.wall = nil
local t = os.time
local fixed = t() os.time = function() return fixed end
local e1 = nil task.spawn(function() e1 = giftCall(h, "send", "Cash2x", 51) end) R.run(0.6)
local e2 = nil task.spawn(function() e2 = giftCall(h, "send", "DoublePay", 51) end) R.run(3)
os.time = t
info("E send ok: " .. tostring(e1 and e1.ok) .. " " .. tostring(e2 and e2.ok) .. "; friend has 2x Cash " .. tostring(k:GetAttribute("Cash2x")) .. ", Double Pay " .. tostring(k:GetAttribute("DoublePay")) .. "; credits left " .. tostring(Rewards.data(PD.get(h)).GiftCredit.DoublePay))
-- the robbers' offers (1 Jan): one truck for one payment, the two passes
do
	failKey = nil local p = join(151)
	check("honest", "before: no bigger bag, no gold price", not p:GetAttribute("BigBag") and not p:GetAttribute("MostWanted"))
	local a = receipt(p, 204, "TRUCK_ONE") R.run(4)
	local b2 = receipt(p, 204, "TRUCK_ONE") R.run(4)
	check("honest", "call the cash truck: paid once, one call, also when Roblox asks twice", a.d == GRANTED and b2.d == GRANTED and PD.get(p).Rewards.TruckCalls == 1, PD.get(p).Rewards.TruckCalls)
	owns[401], owns[402] = true, true
	local q = join(152) R.run(6)
	check("honest", "who has the passes: the bigger bag and the gold price", q:GetAttribute("BigBag") == true and q:GetAttribute("MostWanted") == true)
end
finish()
