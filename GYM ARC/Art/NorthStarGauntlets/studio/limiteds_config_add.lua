	-- (8 Dec, owner: "we can combine it with a gauntlet like gym league. and gauntlet alone will be 799 robux too and we can
	-- combine both for a discount") NORTH STAR GAUNTLETS: numbered Christmas gauntlets (Shared/Gear NSGauntletR/L, worn by
	-- CosmeticService while owned; FX Shared/VFX/GauntletFX; vault GYM ARC/Art/NorthStarGauntlets). Perks: Limiteds.Perks.
	{ key = "NorthStarGauntlets", product = "Limited_NorthStarGauntlets", id = 3741250128, -- (8 Dec, Creator Hub: managed pricing OFF)
		price = 799, stock = 100, gear = { "NSGauntletR", "NSGauntletL" }, hides = { "Wrists" }, name = "North Star Gauntlets", kind = "Gauntlets", drop = "NorthStar",
		art = "rbxassetid://107814008314385", Icon = "rbxassetid://107814008314385", -- (Decal 139250695130984; vault Art/NorthStarGauntlets/icons)
		lines = { { "Max Stamina", "+50%" }, { "Auto Rep Speed", "+35%" }, { "Boost Duration", "+50%" }, { "Rep Glow + Lift FX", "Custom" } },
		text = "Christmas gauntlets: +50% Max Stamina, +35% Auto Rep Speed, Boosts +50% longer. At most 100 will ever exist, and they are never sold again after 19 Dec.",
		startsAt = 0, endsAt = 1797638400 },
	-- NORTH STAR PACK: both for 1,299 (1,598 apart: SAVE 299). No stock of its own: one pack takes one numbered copy of EACH
	-- (LimitedService), shows the smaller "left", is "on" only while both are, and is only for a player who owns neither
	-- (an owner of one is offered the other at 799: "complete the set"). Never sets a Limited_NorthStarPack player attribute.
	{ key = "NorthStarPack", product = "Limited_NorthStarPack", id = 3741251473, -- (8 Dec, Creator Hub: managed pricing OFF)
		price = 1299, includes = { "NorthStar", "NorthStarGauntlets" }, drop = "NorthStar",
		art = "rbxassetid://86403344265046", Icon = "rbxassetid://86403344265046", -- (Decal 94172924910158)
		name = "North Star Pack", kind = "Pack",
		text = "The North Star aura + the North Star Gauntlets together (1,598 R$ apart, save 299). Takes one numbered copy of each.",
		startsAt = 0, endsAt = 1797638400 },
