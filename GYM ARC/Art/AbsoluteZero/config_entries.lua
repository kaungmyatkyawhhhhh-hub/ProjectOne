-- ABSOLUTE ZERO drop 2 (worker absolute-zero, 8 Dec). Plan: GYM ARC/Research/2026-12-08 ABSOLUTE ZERO drop plan.md
-- Paste targets: Config/Limiteds.List (after the North Star rows), Config/Auras.List + Perks + TIERS/LOOKS.
-- Window: Sat 19 Dec 00:00 UTC (1797638400) -> Sat 2 Jan 00:00 UTC (1798848000). ids = 0 until create-products makes them.

-- === Config/Limiteds.List ===
LIMITEDS = [[
	-- (8 Dec, absolute-zero) DROP 2: ABSOLUTE ZERO, the ice drop (progress + stamina; North Star is the EXP + coins drop).
	{ key = "AbsoluteZero", product = "Limited_AbsoluteZero", id = 3741461967, price = 799, stock = 100,
		aura = "AbsoluteZero", drop = "AbsoluteZero", art = "rbxassetid://125380789655331", name = "Absolute Zero", kind = "Aura",
		text = "An ice aura with its own FROST lift effect: +80% EXP, +30% Spurt Progress, +60% Max Stamina, +25% Auto Rep Speed, Boosts +40% longer. At most 100 will ever exist, and it is never sold again after 2 Jan.",
		stand = { hero = 125380789655331, neon = "#6FD3F7", stats = "AbsoluteZero", pack = "AbsoluteZeroPack", aura = "AbsoluteZero" }, -- north-star per-drop stand (lift = <id> after the publish; falls back to hero)
		startsAt = 1797638400, endsAt = 1798848000 },
	{ key = "AbsoluteZeroHalo", product = "Limited_AbsoluteZeroHalo", id = 3741462219, price = 799, stock = 100,
		gear = { "AbsoluteZeroHalo" }, hides = {}, drop = "AbsoluteZero", art = "rbxassetid://99723066074983", name = "Absolute Zero Halo", kind = "Halo",
		text = "A floating ice halo: +60% Coins, +100% Offline Coins, +60% Show Prizes, +10% Spurt Progress, always on. At most 100 will ever exist, and it is never sold again after 2 Jan.",
		startsAt = 1797638400, endsAt = 1798848000 },
	{ key = "AbsoluteZeroPack", product = "Limited_AbsoluteZeroPack", id = 3741462388, price = 1299, pack = { "AbsoluteZero", "AbsoluteZeroHalo" }, includes = { "AbsoluteZero", "AbsoluteZeroHalo" },
		drop = "AbsoluteZero", art = "rbxassetid://133442531825823",
		name = "Absolute Zero Pack", kind = "Pack", save = 299,
		text = "The Absolute Zero aura + the Absolute Zero Halo together (1,598 R$ apart). Takes one numbered copy of each.",
		startsAt = 1797638400, endsAt = 1798848000 },
	{ key = "Whiteout", product = "Limited_Whiteout", id = 3741462512, price = 299, stock = 100,
		aura = "Whiteout", drop = "AbsoluteZero", art = "rbxassetid://134907645592909", name = "Whiteout", kind = "Aura",
		text = "A white-silver ice aura: +25% EXP, +20% Max Stamina. At most 100 will ever exist, and it is never sold again after 2 Jan.",
		startsAt = 1797638400, endsAt = 1798848000 },
]]

-- LimitedShop (store-design): `drop` groups the 4 tiles in one screen; `includes` = the pack's items (ns-gauntlets uses `pack`);
-- add KIND_WORD.Halo = "HALO" and RegisterPreview("Halo", ...) for the live booth.

-- === Config/Limiteds.Perks[key] (ns-gauntlets generic fields, 8 Dec: summed over owned limiteds, read with Limiteds.Perk(player, key); exp/coins/autoRep -> BoostService source "LimitedGear") ===
GEARPERKS = [[
	AbsoluteZeroHalo = { coins = 0.60, offline = 1.0, showPrize = 0.60, progress = 0.10,
		text = "+60% Coins, +100% Offline + 2 perks",
		lines = { { "Coins", "+60%" }, { "Offline Coins", "+100%" }, { "Show Prizes", "+60%" }, { "Spurt Progress", "+10%" } } },
]]

-- === Config/Auras.List ===
AURAS = [[
	-- (8 Dec, absolute-zero) DROP 2 LIMITED auras (Config/Limiteds "AbsoluteZero" 799 / "Whiteout" 299, 19 Dec - 2 Jan).
	{ id = "AbsoluteZero", vfx = "absolute_zero", liftfx = "AbsoluteZero", name = "Absolute Zero", rarity = "Legendary", style = "frost",
		colors = { c("#6FD3F7"), c("#FFFFFF") },
		unlock = { type = "limited", key = "AbsoluteZero" }, how = "LIMITED: max 100, 19 Dec - 2 Jan only", short = "Limited", Icon = "" },
	{ id = "Whiteout", vfx = "whiteout", name = "Whiteout", rarity = "Epic", style = "frost", colors = { c("#E8F4FF"), c("#B8C4D6") },
		unlock = { type = "limited", key = "Whiteout" }, how = "LIMITED: max 100, 19 Dec - 2 Jan only", short = "Limited", Icon = "" },
]]
-- TIERS: AbsoluteZero = 4, Whiteout = 3

-- === Config/Auras.Perks ===
PERKS = [[
	-- (8 Dec, absolute-zero) drop 2: the progress + stamina aura (sim Calc/revenue/az_boost_sim.txt: AZ pack 3.55x auto new
	-- player vs NS pack 3.62x; 2.34x vs 2.17x at 6'0"). EXP ADDS like every boost.
	AbsoluteZero = { exp = 0.80, progress = 0.30, maxStamina = 0.60, autoRep = 0.25, boostTime = 0.40,
		text = "+80% EXP, +30% Spurt + 4 perks",
		lines = { { "Muscle EXP", "+80%" }, { "Spurt Progress", "+30%" }, { "Max Stamina", "+60%" }, { "Auto Rep Speed", "+25%" },
			{ "Boost Duration", "+40%" }, { "Lift VFX", "Frost" } } },
	Whiteout = { exp = 0.25, maxStamina = 0.20, text = "+25% EXP, +20% Max Stamina",
		lines = { { "Muscle EXP", "+25%" }, { "Max Stamina", "+20%" } } },
]]
