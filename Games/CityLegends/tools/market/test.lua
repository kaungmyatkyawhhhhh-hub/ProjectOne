-- Runs the game's own crate and Night Market code under plain Lua (run.py makes data.lua and starts this).
-- arg: 1 = src folder, 2 = data.lua, 3 = crates to open
local SRC, DATA, CRATES = arg[1], arg[2], tonumber(arg[3])
local cars, parts = dofile(DATA)

local fails, checks = 0, 0
local function check(name, ok, more)
	checks = checks + 1
	if not ok then
		fails = fails + 1
		print("FAIL  " .. name .. (more and ("  (" .. tostring(more) .. ")") or ""))
	end
end
local function money(n)
	local s = string.format("%d", math.floor(n + 0.5))
	return "$" .. s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

---------------------------------------------------------------------
-- a small stand-in for Roblox
---------------------------------------------------------------------
Random = { new = function(seed)
	-- xorshift64*: only the interface is Roblox's, not the numbers
	local x = ((seed or os.time()) * 2654435761 + 88172645463325252) | 1
	local r = {}
	function r:NextNumber()
		x = x ~ (x >> 12)
		x = x ~ (x << 25)
		x = x ~ (x >> 27)
		return ((x * 2685821657736338717) >> 11) / 9007199254740992.0
	end
	function r:NextInteger(a, b)
		return a + math.floor(self:NextNumber() * (b - a + 1))
	end
	return r
end }

function table.find(t, v)
	for i, x in ipairs(t) do
		if x == v then return i end
	end
	return nil
end
function table.clone(t)
	local o = {}
	for k, v in pairs(t) do o[k] = v end
	return o
end
local clock = 1766570400
os.time = function() return clock end
local cpu = 0
os.clock = function() return cpu end
local function signal()
	local s = { f = {} }
	function s:Connect(f) table.insert(self.f, f) end
	function s:Fire(...) for _, f in ipairs(self.f) do coroutine.wrap(f)(...) end end
	return s
end
local waiting = {} -- threads in task.wait
task = {
	spawn = function(f, ...) return coroutine.wrap(f)(...) end,
	wait = function(t) table.insert(waiting, { coroutine.running(), t }) coroutine.yield() end,
}
local function wake()
	local now = waiting
	waiting = {}
	for _, w in ipairs(now) do
		local ok, err = coroutine.resume(w[1])
		if not ok then error(err) end
	end
end
Vector3 = { new = function(x, y, z)
	return setmetatable({ x = x, y = y, z = z }, { __sub = function(a, b)
		local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
		return { Magnitude = math.sqrt(dx * dx + dy * dy + dz * dz) }
	end })
end }
local function attributes(o)
	o.attr = {}
	function o:GetAttribute(k) return self.attr[k] end
	function o:SetAttribute(k, v) self.attr[k] = v end
	function o:GetAttributeChangedSignal() return signal() end
	return o
end
workspace = attributes({})
function workspace:FindFirstChild() return true end

local storeData, storeSlow, storeDown = {}, nil, false
local store = {}
function store:GetAsync(k) return storeData[k] end
function store:UpdateAsync(k, f)
	if storeSlow then
		storeSlow[#storeSlow + 1] = coroutine.running()
		coroutine.yield()
	end
	if storeDown then error("down") end
	local v = f(storeData[k])
	if v ~= nil then storeData[k] = v end
	return v
end
local studio = false
local Players = { list = {}, PlayerAdded = signal(), PlayerRemoving = signal() }
function Players:GetPlayers() return self.list end
local restricted, policyDown = {}, false
local services = {
	Players = Players,
	RunService = { IsStudio = function() return studio end },
	DataStoreService = { GetDataStore = function() return store end },
	PolicyService = { GetPolicyInfoForPlayerAsync = function(_, p) if policyDown then error("down") end return { ArePaidRandomItemsRestricted = restricted[p] == true } end },
}
local shared = { WaitForChild = function(_, name) return name end }
services.ReplicatedStorage = { WaitForChild = function() return shared end }
game = { GetService = function(_, name) return assert(services[name], name) end }
script = { Parent = shared }

local profiles, saves = {}, 0
local PlayerData = { storeName = "X" }
function PlayerData.get(p) return profiles[p] end
function PlayerData.addCash(p, n) profiles[p].Cash = math.max(0, math.floor(profiles[p].Cash + n)) end
function PlayerData.save() saves = saves + 1 return true end
PlayerData.saveSoon = PlayerData.save
function PlayerData.snapshot() return {} end
local byId = {}
for _, c in ipairs(cars) do byId[c.Id] = c end
local mods = {
	PlayerData = PlayerData,
	Cars = { List = cars, ById = byId, Swapped = {}, StarterId = "toyoka_ae86" },
	CarStats = { requiredLevel = function(id) return byId[id].X and 50 or 1 end },
	CarLevels = { priceFor = function(_, id) return byId[id].Price end },
	Config = { partCash = function(list) return math.floor(list * 2.5 / 10 + 0.5) * 10 end },
	PartData = { Parts = parts },
	Plates = { BAG_MAX = 20, price = function() return 400000, { "four 7s" } end, ideas = function(r, n)
		local t = {}
		for i = 1, n do t[i] = "9E-" .. r:NextInteger(1000, 9999) end
		return t
	end },
}
function require(name)
	if not mods[name] then
		local path = SRC .. "/shared/" .. name .. ".lua"
		mods[name] = assert(loadfile(path))()
	end
	return mods[name]
end
local remotes = {}
local pushed = {}
local ctx = {
	care = { onBought = function() end },
	getCar = function() return nil end,
	remote = function(_, name)
		remotes[name] = remotes[name] or {
			FireAllClients = function(_, m) pushed[name] = m end,
			FireClient = function(_, _, m) pushed[name] = m end,
		}
		return remotes[name]
	end,
}
local uid = 0
local function join(cash)
	uid = uid + 1
	local p = attributes({ UserId = uid, Parent = Players, Name = "P" .. uid })
	profiles[p] = { Loaded = true, Cash = cash, Owned = { toyoka_ae86 = true }, Level = 1 }
	table.insert(Players.list, p)
	Players.PlayerAdded:Fire(p)
	return p, profiles[p]
end

---------------------------------------------------------------------
-- 1. the roll
---------------------------------------------------------------------
local CrateLogic, CrateRules, NightRules = require("CrateLogic"), require("CrateRules"), require("NightRules")
local pools = CrateLogic.pools(cars)
for _, crate in ipairs({ "Basic", "Premium" }) do
	local rule = CrateRules.Cash[crate]
	local total = 0
	for _, v in pairs(rule.odds) do total = total + v end
	check(crate .. " chances add up to 100", math.abs(total - 100) < 1e-9, total)
	check(crate .. " every rarity has a car", CrateLogic.canSell(rule, pools))
end
do -- the ends of the roll
	local rule = CrateRules.Cash.Premium
	local none = { Legendary = 0, Hypercar = 0 }
	check("roll 0 = the first rarity", CrateLogic.roll(rule, none, 0) == "Rare")
	check("roll 1 = the last rarity", CrateLogic.roll(rule, none, 1) == "Hypercar")
end
-- the ODDS page: "The chances are for one normal crate" (no guarantee due). Every roll from 0 to 1 in 20,000 even steps:
-- each rarity gets exactly its share
for _, crate in ipairs({ "Basic", "Premium" }) do
	local rule = CrateRules.Cash[crate]
	local none, hits, steps = {}, {}, 20000
	for tier in pairs(rule.pity or {}) do none[tier] = 0 end
	for i = 1, steps do
		local name = CrateLogic.roll(rule, none, (i - 0.5) / steps)
		hits[name] = (hits[name] or 0) + 1
	end
	for name, shown in pairs(rule.odds) do
		check(crate .. " " .. name .. ": a normal crate gives the chance that is shown", math.abs((hits[name] or 0) / steps * 100 - shown) < 0.011, (hits[name] or 0) / steps * 100)
	end
end
local rule = CrateRules.Cash.Premium
local got, after = CrateLogic.roll(rule, { Legendary = 7, Hypercar = 7 }, 0)
check("the 8th is a Legendary", got == "Legendary" and after.Legendary == 0 and after.Hypercar == 8, got)
got, after = CrateLogic.roll(rule, { Legendary = 3, Hypercar = 19 }, 0)
check("the 20th is a Hypercar", got == "Hypercar" and after.Legendary == 0 and after.Hypercar == 0, got)
got = CrateLogic.roll(rule, { Legendary = 7, Hypercar = 7 }, 0.999)
check("a better roll stays on the 8th", got == "Hypercar", got)

local function simulate(crate, n)
	local rule = CrateRules.Cash[crate]
	local rng = Random.new(20261224)
	local pity, count, value = {}, {}, 0
	local gap, longest = { Legendary = 0, Hypercar = 0 }, { Legendary = 0, Hypercar = 0 }
	local perCar = {}
	local normal, normals = {}, 0 -- the crates with no guarantee due: the ones the ODDS page speaks of
	local o = {
		rule = rule, pity = pity, count = 1, pools = pools, refund = CrateRules.DupRefund,
		have = function() return false end,
		value = function(id) return byId[id].Price end,
		rnd = function() return rng:NextNumber() end,
	}
	for _ = 1, n do
		local due = false
		for tier, limit in pairs(rule.pity or {}) do
			due = due or (o.pity[tier] or 0) + 1 >= limit
		end
		local out = CrateLogic.open(o)
		o.pity = out.pity
		local r = out.results[1]
		count[r.r] = (count[r.r] or 0) + 1
		if not due then
			normals = normals + 1
			normal[r.r] = (normal[r.r] or 0) + 1
		end
		perCar[r.id] = (perCar[r.id] or 0) + 1
		value = value + byId[r.id].Price
		for tier in pairs(gap) do
			if CrateLogic.RANK[r.r] >= CrateLogic.RANK[tier] then
				gap[tier] = 0
			else
				gap[tier] = gap[tier] + 1
				longest[tier] = math.max(longest[tier], gap[tier])
			end
		end
	end
	print(string.format("\n%s: %d crates at %s", crate, n, money(rule.price)))
	for _, name in ipairs(CrateLogic.ORDER) do
		if count[name] then
			local lo, hi = math.huge, 0
			for _, id in ipairs(pools[name]) do
				lo, hi = math.min(lo, perCar[id] or 0), math.max(hi, perCar[id] or 0)
			end
			local shown, share = rule.odds[name], (normal[name] or 0) / normals * 100
			print(string.format("  %-10s %6.2f%%  (normal crate %6.2f%%, shown %4s%%)  %2d cars, each %d to %d times", name, count[name] / n * 100, share, tostring(shown), #pools[name], lo, hi))
			check(crate .. " " .. name .. " cars are even", hi - lo < 8 * math.sqrt(count[name] / #pools[name]), hi - lo)
			-- (four standard deviations of a fair roll, more and less)
			check(crate .. " " .. name .. " share of the normal crates", math.abs(share - shown) < 4 * math.sqrt(shown * (100 - shown) / normals), share)
		end
	end
	print(string.format("  the car is worth %s on average = %.0f%% of the price", money(value / n), value / n / rule.price * 100))
	print(string.format("  a player who owns every car gets %s back = %.0f%% of the price", money(value / n * CrateRules.DupRefund), value / n * CrateRules.DupRefund / rule.price * 100))
	-- open, pick up, sell at Rider Auto, again and again: the best way to turn a crate into cash
	local usual, now = value / n * 0.6, value / n * CrateRules.DupRefund
	print(string.format("  every car sold at once: %s back = %.0f%% of the price (at the usual 60%% it was %s = %.0f%%)", money(now), now / rule.price * 100, money(usual), usual / rule.price * 100))
	check(crate .. ": selling every car can't make money, even with the 3%% service bonus", now * 1.03 < rule.price)
	check(crate .. ": a full garage can't make money", value / n * CrateRules.DupRefund < rule.price)
	if rule.pity then
		for _, tier in ipairs({ "Legendary", "Hypercar" }) do
			print(string.format("  longest row without %s or better: %d (allowed %d)", tier, longest[tier], rule.pity[tier] - 1))
			check(crate .. " " .. tier .. " pity", longest[tier] == rule.pity[tier] - 1, longest[tier])
		end
	end
end
simulate("Basic", math.floor(CRATES / 5))
simulate("Premium", CRATES)

---------------------------------------------------------------------
-- 2. the crate server
---------------------------------------------------------------------
local Crates = assert(loadfile(SRC .. "/server/Crates.lua"))()
Crates.init(ctx)
local crateCall = remotes.CrateCall
local function crates(p, what, a) return crateCall.OnServerInvoke(p, what, a) end
local function seen(p) -- the client says how many it showed
	local u = crates(p, "state").unseen
	return crates(p, "seen", { n = u and #u.list or 0 })
end

local p, prof = join(750000 * 10 + 10)
local r = crates(p, "open", { crate = "Premium", count = 10 })
check("10x works", r.ok and #r.state.unseen.list == 10)
local back, new = 0, 0
for _, x in ipairs(r.state.unseen.list) do
	back = back + x.back
	new = new + (x.new and 1 or 0)
end
check("10x costs ten", prof.Cash == 10 + back, prof.Cash)
check("the new cars wait", #r.state.waiting == new)
check("nothing is owned yet", next(prof.Owned) == "toyoka_ae86" and next(prof.Owned, "toyoka_ae86") == nil)
prof.Cash = 10000000
local r2 = crates(p, "open", { crate = "Basic", count = 1 })
check("a second open before the first was seen is refused, free", not r2.ok and r2.key == "nm.moment" and prof.Cash == 10000000)
seen(p)
check("seen", prof.Crates.Unseen == nil)
r2 = crates(p, "open", { crate = "Basic", count = 1 })
local b = r2.state.unseen.list[1]
check("and then it opens", r2.ok and prof.Cash == 10000000 - 90000 + b.back)
seen(p)
local SkyRules = require("SkyfreightRules")
local skyId = SkyRules.Packs[1].id
check("a pack for every count", #SkyRules.Packs == #CrateRules.Counts)
for i, pack in ipairs(SkyRules.Packs) do check("the packs are the counts", pack.count == CrateRules.Counts[i]) end
SkyRules.Packs[1].id = 0
for _, bad in ipairs({ { crate = "Skyfreight", count = 1 }, { crate = "Premium", count = 2 }, { crate = "Premium", count = 5 }, { crate = "Premium", count = 0 }, { crate = "Premium", count = 1.5 }, { crate = "Premium", count = "3" }, { crate = "Premium" }, { crate = "Premium", count = {} }, { crate = "Premium", count = -3 }, { crate = "Premium", count = 0 / 0 }, { crate = {}, count = 1 }, 7 }) do
	local cash = prof.Cash
	check("a wrong ask is refused", not crates(p, "open", bad).ok and prof.Cash == cash)
end
check("Skyfreight is not in the state without its product", crates(p, "state").sky == nil)
SkyRules.Packs[1].id = 77
SkyRules.Enabled = false
check("Skyfreight is not in the state while switched off", crates(p, "state").sky == nil)
SkyRules.Enabled = true
check("Skyfreight can't be opened for cash", not crates(p, "open", { crate = "Skyfreight", count = 1 }).ok)
prof.Cash = 749999
check("not enough cash", crates(p, "open", { crate = "Premium", count = 1 }).key == "nm.noCash" and prof.Cash == 749999)

-- a duplicate: he owns every Common car
studio = true
local q, qprof = join(90000)
local commons = 0
for _, c in ipairs(cars) do if c.Rarity == "Common" then commons = commons + 1 qprof.Owned[c.Id] = true end end
q.attr.TestCrateRoll = "Common"
r = crates(q, "open", { crate = "Basic", count = 1 })
check("a duplicate pays 30%", r.ok and not r.state.unseen.list[1].new and qprof.Cash == math.floor(byId[r.state.unseen.list[1].id].Price * 0.3 + 0.5) and #r.state.waiting == 0, qprof.Cash)
-- waiting counts as had; twice in one 3x too
-- (31 Dec: there are two Common cars now, so many players try: each car is new once, every other one is paid back)
local same, wrong = 0, 0
for _ = 1, 60 do
	local q2, q2prof = join(270000)
	q2prof.Owned = {}
	q2.attr.TestCrateRoll = "Common"
	r = crates(q2, "open", { crate = "Basic", count = 3 })
	local had, kinds, pay = {}, 0, 0
	for _, x in ipairs(r.state.unseen.list) do
		if (x.new == true) ~= not had[x.id] then wrong = wrong + 1 end
		if had[x.id] then pay = pay + math.floor(byId[x.id].Price * 0.3 + 0.5) else had[x.id] = true kinds = kinds + 1 end
	end
	if #r.state.unseen.list ~= 3 or #r.state.waiting ~= kinds or q2prof.Cash ~= pay then wrong = wrong + 1 end
	if kinds == 1 then same = same + 1 end
end
check("a double in one 3x: one new, the rest paid back", wrong == 0, wrong .. " wrong")
check("three the same came up", same > 0 and commons > 1, same .. " times, " .. commons .. " Common cars")
-- pity through the server, over many opens and a save in between
studio = false
local w, wprof = join(0)
local since8, since20, worst8, worst20 = 0, 0, 0, 0
for i = 1, 3000 do
	wprof.Cash = 7500000
	wprof.Crates = wprof.Crates and { Pity = wprof.Crates.Pity, Pending = {}, Unseen = nil } -- (as if loaded again)
	r = crates(w, "open", { crate = "Premium", count = CrateRules.Counts[i % 3 + 1] })
	for _, x in ipairs(r.state.unseen.list) do
		since8 = CrateLogic.RANK[x.r] >= 5 and 0 or since8 + 1
		since20 = CrateLogic.RANK[x.r] >= 7 and 0 or since20 + 1
		worst8, worst20 = math.max(worst8, since8), math.max(worst20, since20)
	end
	seen(w)
end
check("pity through the server", worst8 == 7 and worst20 == 19, worst8 .. " " .. worst20)
-- a broken save
wprof.Crates = { Pity = { Premium = { Legendary = "x", Hypercar = 9e9 } }, Pending = { "nope", 5, "nisun_gtr", "nisun_gtr" }, Unseen = { crate = "x", list = 4 } }
r = crates(w, "state")
check("a broken save is cleaned", r.ok and #r.waiting == 1 and r.unseen == nil and r.pity.Premium.Legendary == 0 and r.pity.Premium.Hypercar == 19)
-- the pick-up: only there, once
wprof.Crates = { Pending = { "nisun_350z", "bnw_330i_g20" } }
wprof.Owned = { nisun_350z = true }
wprof.Cash = 0
cpu = cpu + 60
local at = Vector3.new(0, 0, 0)
w.Character = { FindFirstChild = function() return { Position = at } end }
wake()
check("no pick-up far away", #wprof.Crates.Pending == 2)
at = Vector3.new(34972.8, 60, 16233.5)
wake()
check("the pick-up gives the car", wprof.Owned.bnw_330i_g20 and #wprof.Crates.Pending == 0)
check("owned meanwhile: 30% back", wprof.Cash == math.floor(byId.nisun_350z.Price * 0.3 + 0.5), wprof.Cash)
wake()
-- selling: a crate car 30%, until it is sold; kept in the save
check("a crate car is marked and sells for 30%", Crates.isFrom(wprof, "bnw_330i_g20") and Crates.sellShare(wprof, "bnw_330i_g20", 0.6) == 0.3)
check("a car that was owned before sells as always", not Crates.isFrom(wprof, "nisun_350z") and Crates.sellShare(wprof, "nisun_350z", 0.6) == 0.6)
wprof.Crates = { From = { bnw_330i_g20 = true, junk = true, nisun_gtr = true, [3] = 1 } } -- (loaded again)
check("the mark survives a save", Crates.isFrom(wprof, "bnw_330i_g20") and not wprof.Crates.From.junk and not wprof.Crates.From.nisun_gtr)
Crates.sold(wprof, "bnw_330i_g20")
check("sold: the mark is gone", Crates.sellShare(wprof, "bnw_330i_g20", 0.6) == 0.6)
wprof.Shelved = { nisun_gtr = true }
wprof.Crates.From = { nisun_gtr = true }
check("a car put away keeps its mark", Crates.isFrom(wprof, "nisun_gtr"))
check("only once", wprof.Cash == math.floor(byId.nisun_350z.Price * 0.3 + 0.5))
---------------------------------------------------------------------
-- 2b. the Robux crate (Skyfreight), as server/Store calls it: giveSkyfreight -> undo, after
---------------------------------------------------------------------
do
	local sum = 0
	for _, v in pairs(SkyRules.odds) do sum = sum + v end
	check("Skyfreight chances add up to 100", math.abs(sum - 100) < 1e-9, sum)
	-- what the card and the ODDS page show (CrateLogic.now) = what the roll gives, a sure crate too
	for _, case in ipairs({ { SkyRules, { Legendary = 0, Hypercar = 0 } }, { SkyRules, { Legendary = 9, Hypercar = 9 } }, { SkyRules, { Legendary = 3, Hypercar = 99 } }, { CrateRules.Cash.Premium, { Legendary = 7, Hypercar = 7 } }, { CrateRules.Cash.Basic, {} } }) do
		local shown, hits, steps = CrateLogic.now(case[1], case[2]), {}, 20000
		for i = 1, steps do
			local name = CrateLogic.roll(case[1], case[2], (i - 0.5) / steps)
			hits[name] = (hits[name] or 0) + 1
		end
		local total = 0
		for _, name in ipairs(CrateLogic.ORDER) do
			total = total + (shown[name] or 0)
			check("the chance shown is the chance rolled: " .. name, math.abs((hits[name] or 0) / steps * 100 - (shown[name] or 0)) < 0.011, (hits[name] or 0) / steps * 100 .. " / " .. tostring(shown[name]))
		end
		check("the chances shown add up to 100", math.abs(total - 100) < 1e-9, total)
	end
	local function buy(p, n)
		local undo, after = Crates.giveSkyfreight(p, n or 1)
		assert(undo and after)
		return undo, after
	end
	-- never a car the player has, until a rarity is complete; every car can come out
	local s, sp = join(0)
	local had, crateN, doubles, early = {}, 0, 0, 0
	for _ = 1, 900 do
		local _, after = buy(s)
		after()
		crateN = crateN + 1
		local u = crates(s, "state").unseen
		check("one paid crate = one result", #u.list == 1 and u.crate == "Skyfreight")
		local x = u.list[1]
		if had[x.id] then
			doubles = doubles + 1
			for _, id in ipairs(pools[x.r]) do
				if not had[id] then early = early + 1 end
			end
		end
		check("a double pays 30%, a new car nothing", x.back == (x.new and 0 or math.floor(byId[x.id].Price * 0.3 + 0.5)))
		had[x.id] = true
		seen(s)
	end
	check("no double before the rarity is complete", early == 0, early)
	check("and doubles pay back after it", doubles > 0)
	for name in pairs(SkyRules.odds) do
		for _, id in ipairs(pools[name]) do check("every car can come out: " .. id, had[id]) end
	end
	check("a full rarity is told", crates(s, "state").sky.full.Epic == true and #crates(s, "state").sky.left.Epic == #pools.Epic)
	-- 3x and 10x: that many results, no double inside one opening before the rarity is complete, a Legendary in every 10x,
	-- and undone as if nothing was
	for round = 1, 300 do
		local m, mp = join(1000)
		local n = CrateRules.Counts[round % 2 + 2]
		if round % 5 == 0 then for _, id in ipairs(pools.Epic) do mp.Owned[id] = true end end
		crates(m, "state")
		mp.Crates.Pity.Skyfreight = { Legendary = round % 10, Hypercar = round % 100 }
		local undo = buy(m, n)
		undo()
		local now = crates(m, "state")
		check("many undone", #now.waiting == 0 and now.unseen == nil and now.pity.Skyfreight.Legendary == round % 10 and now.pity.Skyfreight.Hypercar == round % 100 and next(mp.Crates.Sky) == nil and mp.Cash == 1000, mp.Cash)
		local _, after = buy(m, n)
		after()
		now = crates(m, "state")
		local here, best, back, fresh = {}, 0, 0, 0
		for _, x in ipairs(now.unseen.list) do
			best, back = math.max(best, CrateLogic.RANK[x.r]), back + x.back
			if x.new then
				fresh = fresh + 1
				check("no car twice in one opening", not here[x.id])
			else
				for _, id in ipairs(pools[x.r]) do check("a double only when all are there", here[id] or mp.Owned[id]) end
			end
			here[x.id] = true
		end
		check("that many results", #now.unseen.list == n and fresh == #now.waiting and mp.Cash == 1000 + back)
		check("a Legendary or better in every 10x", n < 10 or best >= CrateLogic.RANK.Legendary)
		for _, id in ipairs(now.waiting) do check("none of them can be sold", Crates.noSell(mp, id)) end
	end
	-- a new player: the list leaves out what they have (owned and waiting)
	local t, tp = join(500)
	tp.Owned[pools.Mythic[1]] = true
	local before = crates(t, "state")
	check("the list leaves out an owned car", #before.sky.left.Mythic == #pools.Mythic - 1 and not before.sky.full.Mythic)
	-- the save fails: everything is as before, and nobody saw anything
	studio = true
	local leftOf = {}
	for name, list in pairs(before.sky.left) do leftOf[name] = #list end
	for _, tier in ipairs({ "Epic", "Mythic", "Hypercar" }) do
		t.attr.TestCrateRoll = tier
		tp.Crates.Pity.Skyfreight = { Legendary = 4, Hypercar = 44 }
		local undo = buy(t)
		local mid = crates(t, "state")
		check("nothing is shown while it is saved", mid.unseen == nil)
		check("nor what is waiting, the pity or the list", #mid.waiting == 0 and mid.pity.Skyfreight.Legendary == 4 and mid.pity.Skyfreight.Hypercar == 44 and #mid.sky.left[tier] == leftOf[tier])
		for _, n in ipairs({ 0, -1, 0 / 0, "1", {} }) do crates(t, "seen", { n = n }) end
		crates(t, "seen")
		check("and nothing is lost by a 'seen' meanwhile", #tp.Crates.Unseen.list == 1)
		t.Character = { FindFirstChild = function() return { Position = at } end }
		cpu = cpu + 60
		wake()
		check("nor picked up", #tp.Crates.Pending == 1)
		undo()
		local now = crates(t, "state")
		check("undone: " .. tier, #now.waiting == 0 and now.unseen == nil and now.pity.Skyfreight.Legendary == 4 and now.pity.Skyfreight.Hypercar == 44 and next(tp.Crates.Sky) == nil and tp.Cash == 500, tp.Cash)
	end
	-- (a double undone gives its cash back too)
	for _, id in ipairs(pools.Mythic) do tp.Owned[id] = true end
	t.attr.TestCrateRoll = "Mythic"
	local undo = buy(t)
	check("a double pays", tp.Cash > 500)
	undo()
	check("a double undone", tp.Cash == 500 and crates(t, "state").unseen == nil, tp.Cash)
	-- saved: shown, picked up, can't be sold, for good
	t.attr.TestCrateRoll = "Hypercar"
	local _, after = buy(t)
	after()
	local won = crates(t, "state").unseen.list[1].id
	check("saved: shown and waiting", won and Crates.isWaiting(tp, won) and Crates.noSell(tp, won))
	seen(t)
	cpu = cpu + 60
	wake()
	check("picked up", tp.Owned[won] and not Crates.isWaiting(tp, won))
	check("can't be sold", Crates.noSell(tp, won))
	tp.Crates = { Sky = { [won] = true, junk = true, nisun_350z = true }, From = { [won] = true } } -- (loaded again)
	check("still can't after a save", Crates.noSell(tp, won) and not tp.Crates.Sky.junk and not tp.Crates.Sky.nisun_350z)
	check("a cash crate's car can be sold", not Crates.noSell(wprof, "nisun_gtr"))
	t.attr.TestCrateRoll = nil
	studio = false
	-- a paid crate comes in while a cash crate is on the screen: its result stays for later
	do
		local b, bp = join(270000)
		crates(b, "open", { crate = "Basic", count = 3 })
		local _, saved = buy(b)
		saved()
		local rest = crates(b, "seen", { n = 3 }).unseen
		check("a paid result is never wiped unseen", rest and #rest.list == 1 and rest.crate == "Skyfreight")
		seen(b)
		check("and then it is seen", bp.Crates.Unseen == nil)
		-- two paid at once, the first one's save fails
		local u1 = buy(b, 3)
		local _, a2 = buy(b, 1)
		u1()
		check("still hidden while the second is saved", crates(b, "state").unseen == nil)
		a2()
		check("the second one stands", #crates(b, "state").unseen.list == 1)
		-- (25 Dec, the checker) A gives the last car a rarity lacks, B the same car as a double, A's save fails: B's line stays
		studio = true
		for _ = 1, 40 do
			local e, ep = join(1000)
			for i, one in ipairs(pools.Mythic) do if i > 1 then ep.Owned[one] = true end end
			e.attr.TestCrateRoll = "Mythic"
			local uA = buy(e, 1)
			local _, aB = buy(e, 1)
			local first, second = ep.Crates.Unseen.list[1], ep.Crates.Unseen.list[2]
			check("first new, then a double", first.new and not second.new)
			check("no cash is told before the save", crates(e, "state").cash == 1000, crates(e, "state").cash)
			check("and nothing else may tell it", Crates.saving(e) == true)
			uA()
			check("the screen isn't called before the save", e.attr.PaidCrates == nil)
			aB()
			check("and it is called once after it", e.attr.PaidCrates == 1)
			local left = ep.Crates.Unseen.list
			check("the right one was undone", #left == 1 and left[1].new == false, left[1] and left[1].new)
			check("saved: told, with its cash", not Crates.saving(e) and crates(e, "state").cash == 1000 + second.back)
			if second.id == first.id then break end
		end
		studio = false
		-- the same car got somewhere else while it waited: still not for sale
		local id = crates(b, "state").unseen.list[1].id
		seen(b)
		bp.Owned[id] = true
		b.Character = { FindFirstChild = function() return { Position = at } end }
		cpu = cpu + 60
		wake()
		check("picked up as a double, and still can't be sold", not Crates.isWaiting(bp, id) and Crates.noSell(bp, id))
	end
	-- not loaded yet: nothing, Roblox asks again
	check("not given before the save is loaded", Crates.giveSkyfreight({}, 1) == nil)
	-- (paid while it is off, or where the policy changed: still given)
	SkyRules.Enabled = false
	check("paid is given even when it was switched off meanwhile", Crates.giveSkyfreight(s, 10) ~= nil)
	SkyRules.Enabled = true
	restricted[t] = true
end

-- where paid random items are not allowed
local z = attributes({ UserId = 999, Parent = Players })
restricted[z] = true
profiles[z] = { Loaded = true, Cash = 1e7, Owned = {}, Level = 1 }
Players.PlayerAdded:Fire(z)
check("no crates where they are not allowed", z.attr.CratesOff == true and not crates(z, "open", { crate = "Basic", count = 1 }).ok)
check("nor the Robux one", crates(z, "state").sky == nil)
SkyRules.Packs[1].id = skyId
-- Roblox doesn't answer: closed, asked again, then open
policyDown = true
local y, yprof = join(1e7)
yprof.Owned = {}
check("no crates while Roblox hasn't answered", y.attr.CratesOff == true and not crates(y, "open", { crate = "Basic", count = 1 }).ok and yprof.Cash == 1e7)
policyDown = false
wake()
check("open once it has", y.attr.CratesOff == nil and crates(y, "open", { crate = "Basic", count = 1 }).ok)
-- parked at the airport: the car comes after the opening scene, not during it
y.Character = { FindFirstChild = function() return { Position = at } end }
wake()
check("no pick-up during the scene", #yprof.Crates.Pending == 1)
seen(y)
wake()
check("nor in the moment after it", #yprof.Crates.Pending == 1)
cpu = cpu + 3
wake()
check("then it is picked up", #yprof.Crates.Pending == 0)
check("3x works", crates(y, "open", { crate = "Premium", count = 3 }).ok)
cpu = cpu + 21
wake()
check("a lost scene doesn't block the pick-up", #yprof.Crates.Pending == 0)

---------------------------------------------------------------------
-- 3. the Night Market
---------------------------------------------------------------------
local pool = NightRules.carPool(cars, "toyoka_ae86", mods.CarStats.requiredLevel)
local wheels, other = NightRules.partPools(parts)
print(string.format("\nNight Market: %d cars, %d wheels, %d other parts", #pool, #wheels, #other))
check("the pools are filled", #pool >= 8 and #wheels >= 3 and #other >= 8)
for _, id in ipairs(pool) do
	check("never an Import: " .. id, byId[id].Source == "Local")
end
local seen, block = {}, NightRules.block(clock)
local base = block - block % #pool
for i = 0, #pool - 1 do seen[NightRules.pick(pool, base + i, 1, Random.new)] = true end
local n = 0
for _ in pairs(seen) do n = n + 1 end
check("no car comes back before all were there", n == #pool, n)
check("the same time gives the same stock", NightRules.pick(pool, block, 1, Random.new) == NightRules.pick(pool, block, 1, Random.new))
check("a block is 3 hours", NightRules.endsAt(block) - clock <= 10800 and NightRules.endsAt(block) > clock and NightRules.block(NightRules.endsAt(block)) == block + 1)

local Night = assert(loadfile(SRC .. "/server/NightMarket.lua"))()
Night.init(ctx)
local function night(p, what, a) return remotes.NightCall.OnServerInvoke(p, what, a) end
local a, aprof = join(1e7)
local d, dprof = join(1e7)
local function ask(st, slot) return { slot = slot, block = st.block, price = st.offers[slot].price, n = st.n } end
local sa, sd = night(a, "state"), night(d, "state")
local car = sa.offers.car
check("10% off", car.price <= car.old * 0.9 and car.price > car.old * 0.9 - 100, car.price)
check("one car left", car.left == 1)
r = night(a, "buy", ask(sa, "car"))
check("the car is bought", r.ok and aprof.Owned[car.id] and aprof.Cash == 1e7 - car.price)
r = night(a, "buy", ask(sa, "car"))
check("a second fast tap costs nothing", not r.ok and aprof.Cash == 1e7 - car.price)
r = night(d, "buy", ask(sd, "car"))
check("the other player: sold out", not r.ok and r.key == "nm.soldOut" and dprof.Cash == 1e7 and not dprof.Owned[car.id])
check("everybody is told", pushed.NightPush.left.car == 0)
-- wheels: three, one buy per tap
sd = night(d, "state")
local cash = dprof.Cash
r = night(d, "buy", ask(sd, "wheels"))
local again = night(d, "buy", ask(sd, "wheels"))
check("a double tap buys one set", r.ok and not again.ok and again.key == "nm.moment" and dprof.Cash == cash - sd.offers.wheels.price)
check("it is in My Parts", #dprof.PartBag[sd.offers.wheels.id] == 1)
for _ = 1, 2 do r = night(d, "buy", ask(r.state, "wheels")) end
check("three sets sold", r.ok and r.state.offers.wheels.left == 0)
check("the fourth: sold out", night(d, "buy", ask(r.state, "wheels")).key == "nm.soldOut")
-- the plate: two players at the same moment, the store answers late
sa, sd = night(a, "state"), night(d, "state")
storeSlow = {}
local ra, rd
local cashA, cashD = aprof.Cash, dprof.Cash
coroutine.wrap(function() ra = night(a, "buy", ask(sa, "plate")) end)()
local ra2 = night(a, "buy", ask(sa, "plate"))
coroutine.wrap(function() rd = night(d, "buy", ask(sd, "plate")) end)()
check("no money before the plate is theirs", aprof.Cash == cashA and ra == nil and not ra2.ok)
check("the second player: sold out at once", rd and rd.key == "nm.soldOut" and dprof.Cash == cashD)
local threads = storeSlow
storeSlow = nil
for _, t in ipairs(threads) do coroutine.resume(t) end
local plate = sa.offers.plate
check("the first one has it", ra and ra.ok and aprof.Plates.Bag[plate.id] == plate.price and aprof.Cash == cashA - plate.price and storeData[plate.id] == a.UserId)
-- the next stock: a plate somebody claimed elsewhere, then a player who leaves while the store answers
clock = clock + 10800
r = night(d, "buy", ask(sd, "part"))
check("an old stock is refused", not r.ok and r.key == "nm.newStock")
sd = night(d, "state")
check("a new stock is full", sd.offers.car.left == 1 and sd.offers.wheels.left == 3 and sd.offers.plate.left == 1)
storeData[sd.offers.plate.id] = 4242
cashD = dprof.Cash
r = night(d, "buy", ask(sd, "plate"))
check("a plate taken elsewhere: sold out, no money", r.key == "nm.soldOut" and dprof.Cash == cashD and r.state.offers.plate.left == 0)
clock = clock + 10800
sd = night(d, "state")
storeDown = true
r = night(d, "buy", ask(sd, "plate"))
check("the store is down: no money, still there", r.key == "nm.tryAgain" and dprof.Cash == cashD and r.state.offers.plate.left == 1)
storeDown = false
storeSlow = {}
coroutine.wrap(function() rd = night(d, "buy", ask(sd, "plate")) end)()
d.Parent = nil
profiles[d] = nil
threads = storeSlow
storeSlow = nil
for _, t in ipairs(threads) do coroutine.resume(t) end
check("left meanwhile: no money, the plate is free again", dprof.Cash == cashD and storeData[sd.offers.plate.id] == 0)
-- poor, too low a level, a full bag, a wrong price
aprof.Cash = 5
sa = night(a, "state")
check("not enough cash", night(a, "buy", ask(sa, "part")).key == "nm.noCash" and aprof.Cash == 5)
local cheap = ask(sa, "part")
cheap.price = 1
check("a wrong price is refused", night(a, "buy", cheap).key == "nm.newPrice")
aprof.Cash = 1e7
aprof.PartBag = { [sa.offers.part.id] = {} }
for i = 1, 99 do aprof.PartBag[sa.offers.part.id][i] = 1 end
check("a full bag", night(a, "buy", ask(sa, "part")).key == "nm.bagFull" and aprof.Cash == 1e7)
-- a claim that was saved although the store said "error": the same player can still buy it, and never twice
clock = clock + 10800
sa = night(a, "state")
aprof.Cash, aprof.PartBag, aprof.Plates = 1e7, {}, { Car = {}, Bag = {} }
storeData[sa.offers.plate.id] = a.UserId
r = night(a, "buy", ask(sa, "plate"))
check("his own lost claim: he gets the plate", r.ok and aprof.Plates.Bag[sa.offers.plate.id] and aprof.Cash == 1e7 - sa.offers.plate.price)
aprof.Plates = { Car = { nisun_gtr = sa.offers.plate.id }, Bag = {} }
sa = night(a, "state")
local had = aprof.Cash
check("a plate on his car is his already", sa.offers.plate.why == "ownPlate" and not night(a, "buy", ask(sa, "plate")).ok and aprof.Cash == had)
aprof.Crates = { Pending = { sa.offers.car.id } }
check("the same car waits at the airport", night(a, "buy", ask(sa, "car")).key == "nm.why.airport")

print(string.format("\n%d checks, %d failed", checks, fails))
os.exit(fails == 0 and 0 or 1)
