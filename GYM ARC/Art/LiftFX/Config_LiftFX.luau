-- Config.LiftFX (7 Dec 2026, worker lift-fx). Exclusive LIFT FX sets: Blender-modelled lifting VFX that replace the
-- default lift effects (heavy drive aura, CRITICAL ring + floor + debris, set-done burst, rep pop) while EQUIPPED.
-- Owner rules: a paid item gives a REAL boost (never look only), only while equipped, one set at a time, perks scale with
-- price, no fake timers / stock / old prices, free progress never blocked (everyone keeps the default effect + 8% crit).
-- Perk = CRITICAL rep chance (Gains.BigRep: base 1/12 = 8%, a CRITICAL = x3 EXP). Avg EXP gain = (1 + 2p) / (1 + 2/12).
-- Meshes: ReplicatedStorage.GymAssets.LiftFXSets (vault Art/LiftFX/build_liftfx_sets.py). Ownership: a normal game pass in
-- Config.Monetization.Passes, key = Sets[key].product ("LiftFX_<key>"); id nil = not on the Creator Hub yet (hidden).
-- MonetizationService sets Player attribute "Pass_LiftFX_<key>" when owned. Prices = Roblox's live price (price here is
-- only the planned price). Cards sell the LOOK first; the perk is shown as a big "+N% EXP" (founder 7 Dec: plain words;
-- the exact average). payer-conversion 7 Dec: crit is its own axis, nothing else touches it, hard ceiling MaxCrit.
-- Equipped set: Player attribute "LiftFX" (key or ""), set by the server (LiftFXService) only if owned.
local LiftFX = {}

LiftFX.BaseCrit = 1 / 12
LiftFX.MaxCrit = 0.20 -- hard ceiling: the crit chance is ONE number from the equipped set, never added to anything
LiftFX.Order = { "Frost", "Inferno", "Thunder", "Galaxy", "Gold" }
LiftFX.OthersMaxActive = 4 -- others' set effects playing at once on one client; more = the default effect (no spam)
LiftFX.OthersMaxDistance = 70 -- others further away get the default effect

-- c1 = hot core (Neon), c2 = outer body (ForceField / SmoothPlastic), c3 = deep / floor groove
LiftFX.Sets = {
	Frost = {
		name = "FROST SHATTER", tier = "Rare", price = 149, product = "LiftFX_Frost", icon = "rbxassetid://105017764927256", gain = 0.05,
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("3E86C8"),
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
		line = "Ice spikes burst from the floor on every CRITICAL",
	},
	Inferno = {
		name = "INFERNO STOMP", tier = "Epic", price = 299, product = "LiftFX_Inferno", icon = "rbxassetid://140424037618139", gain = 0.09,
		c1 = Color3.fromHex("FFD27A"), c2 = Color3.fromHex("FF6A1A"), c3 = Color3.fromHex("B3201A"),
		spikes = 6, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Basalt,
		line = "Flames erupt and lava cracks the floor",
	},
	Thunder = {
		name = "THUNDER SLAM", tier = "Epic", price = 449, product = "LiftFX_Thunder", icon = "rbxassetid://100465572043984", gain = 0.13,
		c1 = Color3.fromHex("F4FCFF"), c2 = Color3.fromHex("7FE6FF"), c3 = Color3.fromHex("6A5CFF"),
		spikes = 3, spikeMode = "strike", bits = 8, bitMaterial = Enum.Material.Neon,
		line = "Lightning strikes down on your lift",
	},
	Galaxy = {
		name = "GALAXY RIFT", tier = "Legendary", price = 699, product = "LiftFX_Galaxy", icon = "rbxassetid://79377018072685", gain = 0.16,
		c1 = Color3.fromHex("FFE9FF"), c2 = Color3.fromHex("A77BFF"), c3 = Color3.fromHex("3B1E7A"),
		spikes = 5, spikeMode = "rise", bits = 7, bitMaterial = Enum.Material.Neon,
		line = "A star rift opens under your feet",
	},
	Gold = {
		name = "GOLD TITAN", tier = "Mythic", price = 999, product = "LiftFX_Gold", icon = "rbxassetid://115100895514240", gain = 0.2,
		c1 = Color3.fromHex("FFF3C4"), c2 = Color3.fromHex("FFC94D"), c3 = Color3.fromHex("8A5A12"),
		spikes = 6, spikeMode = "rise", bits = 8, bitMaterial = Enum.Material.Metal,
		line = "Gold pillars and a crown for the strongest lifts",
	},
}

-- (founder 7 Dec) each set is priced by its AVERAGE EXP gain (gain: +5 / +9 / +13 / +16 / +20%, shown on the card as
-- "+N% EXP"); its CRITICAL chance is worked out from that, so the card's number is exactly true on average:
-- avg = (1 + 2p) / (1 + 2 * BaseCrit)  ->  p = ((1 + gain) * (1 + 2 * BaseCrit) - 1) / 2
for _, set in pairs(LiftFX.Sets) do
	set.crit = math.min(((1 + set.gain) * (1 + 2 * LiftFX.BaseCrit) - 1) / 2, LiftFX.MaxCrit)
end

function LiftFX.CritFor(key: string?): number
	local set = key and LiftFX.Sets[key]
	return math.min(set and set.crit or LiftFX.BaseCrit, LiftFX.MaxCrit)
end

return LiftFX
