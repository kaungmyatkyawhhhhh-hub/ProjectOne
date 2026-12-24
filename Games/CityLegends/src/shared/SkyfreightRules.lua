--[[
	SkyfreightRules (24 Dec 2026): the Robux crate, prepared and SWITCHED OFF. Numbers: vault "2026-11-17 Car economy and
	Skyfreight crate design" (owner, 17 Nov).
	Nothing here can be bought: there is no product. While Enabled is false (or ProductId is missing) the server never
	tells a client about it, so its card is not there at all.
	To switch it on (only with the owner's own yes): make the product, put its id here, give the crate in
	server/Store.lua's ProcessReceipt (the only one), then Enabled = true. Where paid random items are not allowed it
	stays hidden by itself (server/Crates.lua asks PolicyService).
]]

return {
	Enabled = false,
	ProductId = nil,
	Robux = 399, -- the plan's price; the shop shows the product's real one
	odds = { Epic = 58, Legendary = 32, Mythic = 7, Hypercar = 3 },
	pity = { Legendary = 10, Hypercar = 100 },
}
