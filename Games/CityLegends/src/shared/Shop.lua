--[[
	Shop (shared): what is sold for Robux besides the passes in Config.Menu.Store (owner, 24 Dec 2026: "do microtransactions
	actually work? if it does, try to implement it in our game ... you can decide on these after studying about them"; the
	study and why each price: vault "City Legends/2026-12-24 Money plan - passes, products, prices.md").

	  * id = 0: the product is not made on Roblox yet. The shop hides it, nothing else to do. Paste the id and it is on sale.
	  * No price is written here: the shop reads each one from Roblox. The numbers in the comments are what they were made at.
	  * server/Store.lua grants all of them (one `grants[id]` each). No prize by chance in here, and nothing that makes a car faster.
]]

local Shop = {}

export type Pack = { key: string, id: number, cash: number }

-- cash packs, small to big. More cash for each Robux the bigger it is: 6%, 15%, 22%, 29% (the shop works it out from the live prices)
Shop.Cash = {
	{ key = "cash1", id = 3751844335, cash = 40000 }, -- 49
	{ key = "cash2", id = 3751844371, cash = 130000 }, -- 149
	{ key = "cash3", id = 3751844390, cash = 375000 }, -- 399
	{ key = "cash4", id = 3751844412, cash = 800000 }, -- 799
	{ key = "cash5", id = 3751844427, cash = 1800000 }, -- 1,699
} :: { Pack }

-- how many spins the Spin product gives (25; it was 1, worth about 4 Robux of cash)
Shop.Spins = 5

-- double cash for an hour of play (25). The clock only runs in the game. Adds one more time the pay, like 2x Cash: with Double Pay
-- a job pays x3, never x4. Never in races, duels or robberies (Store.earnMult is not asked there)
Shop.Boost = { key = "boost", id = 3751844443, seconds = 3600, max = 24 * 3600 }

-- the three passes in one (699 against 847 one by one). For a player who owns none of them. `cash`: he owned them all already
Shop.Bundle = { key = "passes3", id = 3751844458, passes = { "Cash2x", "DoublePay", "Vip" }, cash = 690000 }

-- the Launch Edition (399): one car in its own paint with a numbered plate, never sold again after `ends`.
-- `cash`: the player owns the car already, he gets the look, the number and this
Shop.Launch = {
	key = "launch",
	id = 3751844475,
	car = "nisun_r34",
	paint = { 78, 34, 150 }, -- (measured in the game's sun against the shop's photo; 58, 30, 92 came out nearly black)
	finish = "metallic",
	cash = 375000,
	ends = os.time({ year = 2027, month = 2, day = 1, hour = 0, min = 0, sec = 0 }), -- (UTC: the last day is 31 January)
}

-- a pass for somebody else: the same price as the pass, as a product
Shop.Gifts = { Cash2x = 3751844493, DoublePay = 3751844513, Vip = 3751844530 } :: { [string]: number }

-- (1 Jan 2027, owner: "there should be monetization for the robberies like in jailbreak too") passes round the robberies. Everybody can do
-- and win every robbery without them. Planned prices (build/swarm34/crime/OFFERS.md): Bigger Bag 299, Most Wanted 149
Shop.BagMore = 0.2 -- the Bigger Bag holds this much more; the limit of an hour (RobData.Hour) is the same
Shop.Robber = {
	{ key = "bigbag", id = 0, pass = "BigBag", name = "Bigger Bag" },
	{ key = "mostwanted", id = 0, pass = "MostWanted", name = "Most Wanted" }, -- looks only: his price in gold, read from further away
}

-- the cash truck comes at once, for the whole server (planned: 49). A call that is paid for waits in the save until a truck can start
Shop.Truck = { key = "calltruck", id = 0, name = "Call the cash truck" }

function Shop.launchOpen(now: number): boolean
	return Shop.Launch.id ~= 0 and now < Shop.Launch.ends
end

-- the plate of a Launch Edition car
function Shop.launchPlate(n: number): string
	return "LAUNCH " .. n
end

-- the smallest pack that covers what is missing (nil: none does, or none is on sale)
function Shop.packFor(missing: number): Pack?
	for _, p in Shop.Cash do
		if p.id ~= 0 and p.cash >= missing then
			return p
		end
	end
	return nil
end

return Shop
