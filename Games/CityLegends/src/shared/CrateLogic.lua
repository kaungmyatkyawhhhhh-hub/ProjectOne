--[[
	CrateLogic (24 Dec 2026): how a crate is rolled. The numbers are CrateRules' (prices, odds, pity, the 30%), never
	written here. server/Crates.lua rolls with it, the ODDS page reads the same pools, and tools/market/run.py opens
	1,000,000 crates with this very file (so no Roblox calls in here).
	  * the pool of a rarity = every car on sale of that rarity, Local and Import (as the 19 Nov prices were worked
	    out; there is no Common Import), each with the same chance
	  * pity: the counter of a tier counts the crates since the last car of that tier or better. When the next crate is
	    the last one allowed, a lower roll becomes that tier (a better roll stays)
]]

local CrateLogic = {}

CrateLogic.ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Hypercar" }
CrateLogic.RANK = {}
for i, name in ipairs(CrateLogic.ORDER) do
	CrateLogic.RANK[name] = i
end
local ORDER, RANK = CrateLogic.ORDER, CrateLogic.RANK

-- rarity -> the ids of its cars on sale (not the dealership-only ones: NoCrate, 28 Dec). `list`: Cars.List
function CrateLogic.pools(list)
	local pools = {}
	for _, name in ipairs(ORDER) do
		pools[name] = {}
	end
	for _, spec in ipairs(list) do
		if spec.Rarity and pools[spec.Rarity] and not spec.NoCrate then
			table.insert(pools[spec.Rarity], spec.Id)
		end
	end
	return pools
end

-- a crate can only be sold when each of its rarities has a car
function CrateLogic.canSell(rule, pools)
	for name, chance in pairs(rule.odds) do
		if chance > 0 and not (pools[name] and #pools[name] > 0) then
			return false
		end
	end
	return true
end

-- the pity counters after a crate that gave `got`
function CrateLogic.count(rule, pity, got)
	local after = {}
	for tier in pairs(rule.pity or {}) do
		if RANK[got] >= RANK[tier] then
			after[tier] = 0
		else
			after[tier] = (pity[tier] or 0) + 1
		end
	end
	return after
end

-- one roll: u in 0..1 -> the rarity, and the pity counters after it
function CrateLogic.roll(rule, pity, u)
	local total = 0
	for _, name in ipairs(ORDER) do
		total = total + (rule.odds[name] or 0)
	end
	local at = u * total
	local got = nil
	for _, name in ipairs(ORDER) do
		local chance = rule.odds[name] or 0
		if chance > 0 then
			got = name
			if at < chance then
				break
			end
			at = at - chance
		end
	end
	local limits = rule.pity or {}
	for i = #ORDER, 1, -1 do
		local tier = ORDER[i]
		if limits[tier] and (pity[tier] or 0) + 1 >= limits[tier] and RANK[got] < i then
			got = tier
		end
	end
	return got, CrateLogic.count(rule, pity, got)
end

-- the chances of the next crate: a tier that is sure takes the chance of all below it (as `roll` does)
function CrateLogic.now(rule, pity)
	local sure = 0
	for tier, limit in pairs(rule.pity or {}) do
		if (pity[tier] or 0) + 1 >= limit then
			sure = math.max(sure, RANK[tier])
		end
	end
	local odds = {}
	for i, name in ipairs(ORDER) do
		local at = ORDER[math.max(i, sure)]
		odds[at] = (odds[at] or 0) + (rule.odds[name] or 0)
	end
	return odds
end

-- a crate with no doubles (rule.NoDoubles): the cars of a rarity the player doesn't have. All of them there already: the whole
-- pool, and full = true (then it pays back as a double)
function CrateLogic.fresh(pool, have)
	local left = {}
	for _, id in ipairs(pool) do
		if not have(id) then
			table.insert(left, id)
		end
	end
	if #left == 0 then
		return pool, true
	end
	return left, false
end

-- how many crates until this tier (or better) is sure, the last one counted: 1 = the next one
function CrateLogic.left(rule, pity, tier)
	return math.max(1, rule.pity[tier] - (pity[tier] or 0))
end

--[[ opens `count` crates. o = {
	rule, pity, count, pools,
	have(id) -> is it the player's already (owned, or waiting at the airport),
	value(id) -> its price, refund = CrateRules.DupRefund,
	rnd() -> 0..1 (1 not included), force = a rarity (Studio tests only) }
-> { results = { { id, r = rarity, new, back } }, cars = { new ids }, back = cash for the duplicates, pity } ]]
function CrateLogic.open(o)
	local out = { results = {}, cars = {}, back = 0, pity = {} }
	for tier in pairs(o.rule.pity or {}) do
		out.pity[tier] = o.pity[tier] or 0
	end
	local got = {}
	for _ = 1, o.count do
		local rarity, after = CrateLogic.roll(o.rule, out.pity, o.rnd())
		if o.force and (o.rule.odds[o.force] or 0) > 0 then
			rarity = o.force
			after = CrateLogic.count(o.rule, out.pity, rarity)
		end
		out.pity = after
		local pool = o.pools[rarity]
		if o.rule.NoDoubles then
			pool = CrateLogic.fresh(pool, function(id)
				return got[id] == true or o.have(id) == true
			end)
		end
		local id = pool[math.min(#pool, math.floor(o.rnd() * #pool) + 1)]
		local again = got[id] == true or o.have(id) == true
		local back = 0
		if again then
			back = math.floor(o.value(id) * o.refund + 0.5)
			out.back = out.back + back
		else
			got[id] = true
			table.insert(out.cars, id)
		end
		table.insert(out.results, { id = id, r = rarity, new = not again, back = back })
	end
	return out
end

return CrateLogic
