--[[
	NightRules (24 Dec 2026): the NIGHT MARKET's numbers and its stock pick (server/NightMarket.lua sells it,
	client/NightMarketUI.lua shows it). Drawings, approved by the owner: vault "2026-12-24 Crate shop and dealer - drawings".
	  * a new stock every 3 hours, by UTC time: the car, the wheels and the part are the same in every server (so
	    friends can talk about "tonight's car"); the number plate is each server's own, a plate is one of a kind
	  * Local cars only, never an Import (those come from crates); the free first car isn't in it either
	  * the counts (Left) belong to one server: they go down when anybody there buys, and everybody there sees it
	  * no reroll, ever: paying for a random new stock would be a paid random item
	Kept free of Roblox calls, so tools/market/run.py runs this very file under plain Lua.
]]

local NightRules = {}

NightRules.Enabled = true
NightRules.Hours = 3
NightRules.OffPercent = 10
NightRules.Slots = { "car", "plate", "wheels", "part" }
NightRules.Left = { car = 1, plate = 1, wheels = 3, part = 3 }
NightRules.SpareMax = 99 -- spares of one part a save holds (PlayerData)
NightRules.PlateMax = 1000000 -- the great numbers (9E-9999) stay at the Plate Office

local PART_RARITY = { Rare = true, Epic = true, Legendary = true } -- (the fourth card: nothing small)

-- the stock's number at a time (os.time(): UTC seconds), and when it ends
function NightRules.block(now)
	return math.floor(now / (NightRules.Hours * 3600))
end
function NightRules.endsAt(block)
	return (block + 1) * NightRules.Hours * 3600
end

-- the market's price: 10% off or a little more (rounded down to `step`)
function NightRules.cut(price, step)
	return math.floor(price * (100 - NightRules.OffPercent) / 100 / step) * step
end

-- one of `pool` for this block. The pool is shuffled and walked through, so nothing comes back before all the
-- others were there. `newRandom(seed)`: Random.new
function NightRules.pick(pool, block, salt, newRandom)
	local n = #pool
	if n == 0 then
		return nil
	end
	local rng = newRandom(salt * 100003 + math.floor(block / n))
	local order = {}
	for i = 1, n do
		order[i] = pool[i]
	end
	for i = n, 2, -1 do
		local k = rng:NextInteger(1, i)
		order[i], order[k] = order[k], order[i]
	end
	return order[block % n + 1]
end

-- the cars it can sell: Local, on sale, open at any level
function NightRules.carPool(list, starterId, needLevel)
	local out = {}
	for _, spec in ipairs(list) do
		if spec.Source == "Local" and spec.Price > 0 and spec.Id ~= starterId and needLevel(spec.Id) <= 1 then
			table.insert(out, spec.Id)
		end
	end
	table.sort(out)
	return out
end

-- wheels, and the other parts: no engine swaps, nothing that needs a turbo first
function NightRules.partPools(parts)
	local wheels, other = {}, {}
	for id, def in pairs(parts) do
		if def.list > 0 and not def.engine and not def.needs then
			if def.slot == "wheels" then
				if def.rarity ~= "Common" then
					table.insert(wheels, id)
				end
			elseif PART_RARITY[def.rarity] then
				table.insert(other, id)
			end
		end
	end
	table.sort(wheels)
	table.sort(other)
	return wheels, other
end

return NightRules
