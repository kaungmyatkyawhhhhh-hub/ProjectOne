-- t8: everything sold for Robux (server/Store.lua, shared/Shop.lua): paid once = given once, a save that fails gives nothing,
-- nothing is lost, a faked window gives nothing for long
dofile((arg[0]:gsub("[^/\\]+$", "")) .. "common.lua")
local Shop = require("Shop")
for i, p in ipairs(Shop.Cash) do p.id = 100 + i end
Shop.Boost.id, Shop.Bundle.id, Shop.Launch.id = 201, 202, 203
Shop.Gifts.Cash2x, Shop.Gifts.DoublePay, Shop.Gifts.Vip = 301, 302, 303

local PD = plainData()
PD.storeName = "test"
local saveOk, during = true, nil
function PD.save() if during then during() end return saveOk end

-- Roblox's own store: one table over all servers
local disk, diskOk, sold = {}, true, 0
R.services.DataStoreService = { GetDataStore = function(_, name)
	return {
		GetAsync = function(_, k) if not diskOk then error("down") end return disk[name .. k] end,
		UpdateAsync = function(_, k, f) if not diskOk then error("down") end disk[name .. k] = f(disk[name .. k]) end,
		IncrementAsync = function(_, _k, n) if not diskOk then error("down") end sold = sold + n return sold end,
	}
end }
local MS = R.services.MarketplaceService
local owns = {}
MS.UserOwnsGamePassAsync = function(_, _, id) return owns[id] == true end
local windowClosed
MS.PromptGamePassPurchaseFinished = { Connect = function(_, f) windowClosed = f end }
R.services.Players.PlayerMembershipChanged = { Connect = function() end }

for _, name in ipairs({ "PolicyService", "GroupService", "SocialService", "TextService", "AnalyticsService", "BadgeService", "ServerStorage" }) do
	R.services[name] = R.services[name] or {}
end
local Rewards = require("Rewards")
local Store = require("Store")
local function data(p) return Rewards.data(PD.get(p)) end
local giftCall
local function init()
	Store.init({ remote = function() return setmetatable({}, { __newindex = function(_, k, f) if k == "OnServerInvoke" then giftCall = f end end }) end }, {
		Rewards = { data = Rewards.data, send = function() end, refresh = function() end },
		Houses = { bayRoom = function() return nil end, rebuild = function() end },
		Cars = { forSale = function() return true end, ById = {} },
		notify = function() end, wear = function() end,
	})
end
init()
local n = 0
local function pay(p, id, pid)
	n = n + 1
	local d = Store.processReceipt({ PlayerId = p.UserId, PurchaseId = pid or ("p" .. n), ProductId = id })
	return d == Enum.ProductPurchaseDecision.PurchaseGranted
end
local ids = 50
-- what Store asks of a player besides newPlayer's
local function dress(p)
	p.p.MembershipType, p.p.HasRobloxSubscription, p.p.CharacterAdded = 0, false, R.signal()
	return p
end
local plainRejoin = rejoin
function rejoin(p) return dress(plainRejoin(p)) end
local function fresh()
	ids = ids + 1
	local p = dress(newPlayer(ids, "P" .. ids))
	PD.get(p).Loaded = true
	PD.get(p).Customs = {}
	R.services.Players.PlayerAdded:Fire(p)
	return p
end
local function cash(p) return PD.get(p).Cash end

-- every product: once, the same receipt again, a failed save, the receipt after it
local function snap(p)
	local d = data(p)
	local g = {}
	for k in pairs(d.Gifted) do g[#g + 1] = k end
	table.sort(g)
	return table.concat({ cash(p), d.BoostLeft, d.Spins.wheel or 0, table.concat(g, "+"), tostring(d.Launch), tostring(PD.get(p).Owned[Shop.Launch.car]), tostring(d.StarterPack), tostring(PD.get(p).Customs[Shop.Launch.car] ~= nil) }, "|")
end
local all = { [C.Products.Spin] = "5 spins", [C.Products.StarterPack] = "Starter Pack", [C.Products.GarageSpace] = "Garage Space, no house", [201] = "boost", [202] = "bundle", [203] = "Launch car" }
for i, p in ipairs(Shop.Cash) do all[100 + i] = "cash " .. p.cash end
for id, name in pairs(all) do
	local p = fresh()
	local before = snap(p)
	saveOk = false
	local no = pay(p, id, "x" .. id)
	check("honest", name .. ": the save failed, nothing given, Roblox asks again", not no and snap(p) == before, snap(p))
	saveOk = true
	local yes = pay(p, id, "x" .. id)
	local after = snap(p)
	check("honest", name .. ": given", yes and after ~= before, after)
	local again = pay(p, id, "x" .. id)
	check("cheat", name .. ": the same receipt twice gives it once", again and snap(p) == after)
end

local p = fresh()
for i, c in ipairs(Shop.Cash) do
	local was = cash(p)
	pay(p, 100 + i)
	check("honest", "pack " .. i .. " pays its cash", cash(p) - was == c.cash)
end
-- the same receipt asked again while its save is on the way
p = fresh()
local inside
during = function() during = nil inside = pay(p, 101, "same") end
saveOk = false
local first = pay(p, 101, "same")
saveOk = true
check("cheat", "asked again during a save that fails: not counted as done", inside == false and first == false and cash(p) == 0)
check("honest", "and paid on the next try", pay(p, 101, "same") and cash(p) == Shop.Cash[1].cash)

-- things that can be given once, bought again
p = fresh()
pay(p, C.Products.StarterPack)
local was = cash(p)
pay(p, C.Products.StarterPack)
check("cheat", "Starter Pack again pays 40,000", cash(p) - was == 40000)
p = fresh()
for _, c in ipairs(C.Menu.StarterChoices) do PD.get(p).Owned[c.id] = true if c.fallback then PD.get(p).Owned[c.fallback] = true end end
pay(p, C.Products.StarterPack)
check("honest", "Starter Pack with all three cars: cash in place of the car, none to pick", cash(p) == C.StarterPackCash + C.StarterPackNoCar and not data(p).StarterPick, cash(p))
p = fresh()
pay(p, 202)
R.run(1)
check("honest", "bundle: the three passes work at once", p:GetAttribute("Cash2x") and p:GetAttribute("DoublePay") and p:GetAttribute("Vip"))
pay(p, 202)
check("honest", "bundle again pays cash", cash(p) == Shop.Bundle.cash)
local q = rejoin(p)
R.services.Players.PlayerAdded:Fire(q)
R.run(2)
check("honest", "bundle: still there at the next visit", q:GetAttribute("Cash2x") and q:GetAttribute("Vip"))

-- what the pay is multiplied by
local function mult(t, kind) local x = fresh() for k, v in pairs(t) do x:SetAttribute(k, v) end return Store.earnMult(x, kind) * ((kind == "job" and t.DoublePay) and 2 or 1) end
local function near(a, b) return math.abs(a - b) < 1e-6 end
check("honest", "2x Cash alone x2, boost alone x2, Double Pay alone x2 on jobs", near(mult({ Cash2x = true }, "drive"), 2) and near(mult({ BoostLeft = 9 }, "job"), 2) and near(mult({ DoublePay = true }, "job"), 2))
check("honest", "2x Cash + Double Pay x4, boost + Double Pay x3", near(mult({ Cash2x = true, DoublePay = true }, "job"), 4) and near(mult({ BoostLeft = 9, DoublePay = true }, "job"), 3))
check("honest", "VIP +20% on all three", near(mult({ Vip = true }, "drive"), 1.2) and near(mult({ Vip = true }, "cut"), 1.2) and near(mult({ Vip = true }, "job"), 1.2))
check("honest", "a boost run out does nothing", near(mult({ BoostLeft = 0 }, "job"), 1))

-- the boost's clock
p = fresh()
pay(p, 201)
R.run(1)
local a = p:GetAttribute("BoostLeft")
R.run(30)
local b = p:GetAttribute("BoostLeft")
check("honest", "boost runs down in the game", a == 3600 and b < a and b >= a - 36, tostring(a) .. " -> " .. tostring(b))

-- the Launch Edition
p = fresh()
pay(p, 203)
R.run(1)
local no1 = data(p).LaunchNo
q = fresh()
pay(q, 203)
R.run(1)
local look = PD.get(q).Customs[Shop.Launch.car]
check("honest", "Launch Edition: numbers count up, the plate says it", no1 >= 1 and data(q).LaunchNo == no1 + 1 and look.plate == "LAUNCH " .. (no1 + 1) and PD.get(q).Owned[Shop.Launch.car], look.plate)
pay(q, 203)
check("honest", "bought again: cash, same number", cash(q) == Shop.Launch.cash and data(q).LaunchNo == no1 + 1)
p = fresh()
diskOk = false
pay(p, 203)
R.run(1)
check("honest", "Roblox's store is down: the car is there, the number waits", PD.get(p).Owned[Shop.Launch.car] and data(p).LaunchNo == 0)
diskOk = true
q = rejoin(p)
R.services.Players.PlayerAdded:Fire(q)
R.run(2)
check("honest", "and comes at the next visit", data(q).LaunchNo == no1 + 2, data(q).LaunchNo)

-- gifts
local giver, friend = fresh(), fresh()
R.run(1)
check("cheat", "a gift for yourself is refused", giftCall(giver, "choose", "Vip", giver.UserId).ok == false)
R.run(1)
check("honest", "a friend can be picked", giftCall(giver, "choose", "Vip", friend.UserId).ok)
check("honest", "gift paid", pay(giver, 303, "gift1"))
R.run(1)
check("honest", "the friend has VIP, the giver hasn't", friend:GetAttribute("Vip") == true and data(friend).Gifted.Vip and giver:GetAttribute("Vip") ~= true)
pay(giver, 303, "gift1")
R.run(1)
check("cheat", "the gift's receipt twice: no second gift", (data(giver).GiftCredit.Vip or 0) == 0)
R.run(1)
check("honest", "somebody who has it can't be picked", giftCall(giver, "choose", "Vip", friend.UserId).ok == false)
-- paid with nobody picked: kept, and given later
pay(giver, 301, "gift2")
R.run(1)
check("honest", "paid with nobody picked: the gift is kept", data(giver).GiftCredit.Cash2x == 1)
R.run(1)
check("honest", "and given later", giftCall(giver, "send", "Cash2x", friend.UserId).ok and data(giver).GiftCredit.Cash2x == 0)
R.run(1)
check("honest", "it arrived", friend:GetAttribute("Cash2x") == true)
R.run(1)
check("cheat", "a gift not paid for is refused", giftCall(giver, "send", "DoublePay", friend.UserId).ok == false and friend:GetAttribute("DoublePay") ~= true)
-- the friend left before the receipt came
R.run(1)
giftCall(giver, "choose", "DoublePay", friend.UserId)
local gone = friend
for i, x in ipairs(players) do if x == gone then table.remove(players, i) break end end
pay(giver, 302, "gift3")
R.run(1)
players[#players + 1] = gone
local back = rejoin(gone)
R.services.Players.PlayerAdded:Fire(back)
R.run(2)
check("honest", "the friend left: the gift waits for the next visit", back:GetAttribute("DoublePay") == true)
diskOk = false
R.run(1)
giftCall(giver, "choose", "Vip", fresh().UserId)
local spare = data(giver).GiftCredit.Vip or 0
pay(giver, 303, "gift4")
R.run(1)
check("honest", "the gift store is down: the paid gift is kept as a spare one", data(giver).GiftCredit.Vip == spare + 1)
diskOk = true

-- the pass window's word (it may be faked: only Roblox's own yes counts)
p = fresh()
R.run(1)
windowClosed(p, C.Passes.Cash2x, true)
check("cheat", "a faked window gives nothing at once", p:GetAttribute("Cash2x") ~= true)
R.run(400)
check("cheat", "nor later", p:GetAttribute("Cash2x") ~= true)
p = fresh()
owns[C.Passes.Cash2x] = true
windowClosed(p, C.Passes.Cash2x, true)
R.run(1)
check("honest", "a real buy is on within a second", p:GetAttribute("Cash2x") == true)
owns[C.Passes.Cash2x] = nil
-- the car of a Starter Pack still to be picked, and all three bought meanwhile
p = fresh()
pay(p, C.Products.StarterPack)
was = cash(p)
for _, c in ipairs(C.Menu.StarterChoices) do PD.get(p).Owned[c.id] = true if c.fallback then PD.get(p).Owned[c.fallback] = true end end
R.run(12)
check("honest", "Starter Pack: no car left to pick, the cash comes once", cash(p) - was == C.StarterPackNoCar and not data(p).StarterPick, cash(p) - was)
owns[C.Passes.Vip] = true
p = fresh()
owns[C.Passes.Vip] = nil
windowClosed(p, C.Passes.DoublePay, true)
owns[C.Passes.DoublePay] = true
R.run(400)
check("honest", "a real buy stays", p:GetAttribute("DoublePay") == true)
finish()
