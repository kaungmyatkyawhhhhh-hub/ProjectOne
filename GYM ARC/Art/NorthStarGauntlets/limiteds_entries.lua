	-- (8 Dec, owner: "combine it with a gauntlet like gym league. and gauntlet alone will be 799 robux too and we can combine
	-- both for a discount") NORTH STAR GAUNTLETS: a LIMITED hand item of its own (its own stock 100, same end date). Its perks
	-- are Limiteds.GearPerks below (on whenever owned: hands are no slot, nothing to swap). Look: Shared/Gear kinds
	-- NSGauntletHand + NSGauntletCuff (vault GYM ARC/Art/NorthStarGauntlets), worn by CosmeticService.
	{ key = "NorthStarGauntlets", product = "Limited_NorthStarGauntlets", id = 0, price = 799, stock = 100,
		gauntlets = "NorthStar", name = "North Star Gauntlets", kind = "Gauntlets",
		text = "Christmas gauntlets: +50% Max Stamina, +35% Auto Rep Speed, Boosts +50% longer. At most 100 will ever exist, and they are never sold again after 19 Dec.",
		startsAt = 0, endsAt = 1797638400 },
	-- NORTH STAR PACK: both items for 1,299 (1,598 apart: a real 299 off). No stock of its own: it takes ONE unit from each
	-- item's real stock (LimitedService reserves both or neither). Off when either is sold out / ended; never offered to a
	-- player who owns either one (they see "complete the set" for the other at 799).
	{ key = "NorthStarPack", product = "Limited_NorthStarPack", id = 0, price = 1299, pack = { "NorthStar", "NorthStarGauntlets" },
		name = "North Star Pack", kind = "Pack",
		text = "The North Star aura + the North Star Gauntlets together (1,598 R$ apart). Takes one numbered copy of each.",
		startsAt = 0, endsAt = 1797638400 },
