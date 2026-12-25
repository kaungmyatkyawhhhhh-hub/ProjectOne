--[[
	SkyfreightRules (24 Dec 2026): the Robux crate. Numbers: vault "2026-11-17 Car economy and Skyfreight crate design" (owner,
	17 Nov). On sale since 25 Dec (owner: "Yes i allow crate for robux"). Every price is the product's own, on Roblox.
	  * Packs: 1x, 3x and 10x, a product each (owner, 25 Dec: "open crates 1x , 3x , 10x"). id 0: not on sale
	  * NoDoubles: inside a rarity only cars the player doesn't have (shared/CrateLogic.fresh). Its cars can't be sold
	    (server/Crates.noSell)
	  * where paid random items are not allowed it stays hidden by itself (server/Crates asks PolicyService)
	  * Enabled = false takes it off the screen; a crate that is paid already is still given
]]

return {
	Enabled = true,
	Packs = {
		{ key = "skyfreight", count = 1, id = 3751847933 },
		{ key = "skyfreight3", count = 3, id = 3751855264 },
		{ key = "skyfreight10", count = 10, id = 3751855280 },
	},
	NoDoubles = true,
	odds = { Epic = 58, Legendary = 32, Mythic = 7, Hypercar = 3 },
	pity = { Legendary = 10, Hypercar = 100 },
}
