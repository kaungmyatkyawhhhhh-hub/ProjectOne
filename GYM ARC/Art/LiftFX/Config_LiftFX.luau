-- Config.LiftFX (7 Dec 2026, worker lift-fx). Exclusive LIFT FX sets: Blender-modelled lifting VFX that replace the
-- default lift effects (heavy drive aura, CRITICAL ring + floor + debris, set-done burst, rep pop) while EQUIPPED.
-- Owner rules: a paid item gives a REAL boost (never look only), only while equipped, one set at a time, perks scale with
-- price, no fake timers / stock / old prices, free progress never blocked (everyone keeps the default effect + 8% crit).
-- Perk = CRITICAL rep chance (Gains.BigRep: base 1/12 = 8%, a CRITICAL = x3 EXP). Avg EXP gain = (1 + 2p) / (1 + 2/12).
-- Meshes: ReplicatedStorage.GymAssets.LiftFXSets (vault Art/LiftFX/build_liftfx_sets.py). Ownership: game pass ids
-- (0 = not on the Creator Hub yet: the set can't be bought and the Store hides its buy button).
-- Equipped set: Player attribute "LiftFX" (key or ""), set by the server (LiftFXService) only if owned.
local LiftFX = {}

LiftFX.BaseCrit = 1 / 12
LiftFX.Order = { "Frost", "Inferno", "Thunder", "Galaxy", "Gold" }
LiftFX.OthersMaxActive = 4 -- others' set effects playing at once on one client; more = the default effect (no spam)
LiftFX.OthersMaxDistance = 70 -- others further away get the default effect

-- c1 = hot core (Neon), c2 = outer body (ForceField / SmoothPlastic), c3 = deep / floor groove
LiftFX.Sets = {
	Frost = {
		name = "FROST SHATTER", tier = "Rare", price = 149, passId = 0, crit = 0.10, gain = "+3%",
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("3E86C8"),
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
		line = "Ice spikes burst from the floor on every CRITICAL",
	},
	Inferno = {
		name = "INFERNO STOMP", tier = "Epic", price = 299, passId = 0, crit = 0.125, gain = "+7%",
		c1 = Color3.fromHex("FFD27A"), c2 = Color3.fromHex("FF6A1A"), c3 = Color3.fromHex("B3201A"),
		spikes = 6, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Basalt,
		line = "Flames erupt and lava cracks the floor",
	},
	Thunder = {
		name = "THUNDER SLAM", tier = "Epic", price = 449, passId = 0, crit = 0.14, gain = "+10%",
		c1 = Color3.fromHex("F4FCFF"), c2 = Color3.fromHex("7FE6FF"), c3 = Color3.fromHex("6A5CFF"),
		spikes = 3, spikeMode = "strike", bits = 8, bitMaterial = Enum.Material.Neon,
		line = "Lightning strikes down on your lift",
	},
	Galaxy = {
		name = "GALAXY RIFT", tier = "Legendary", price = 699, passId = 0, crit = 0.17, gain = "+14%",
		c1 = Color3.fromHex("FFE9FF"), c2 = Color3.fromHex("A77BFF"), c3 = Color3.fromHex("3B1E7A"),
		spikes = 5, spikeMode = "rise", bits = 7, bitMaterial = Enum.Material.Neon,
		line = "A star rift opens under your feet",
	},
	Gold = {
		name = "GOLD TITAN", tier = "Mythic", price = 999, passId = 0, crit = 0.20, gain = "+20%",
		c1 = Color3.fromHex("FFF3C4"), c2 = Color3.fromHex("FFC94D"), c3 = Color3.fromHex("8A5A12"),
		spikes = 6, spikeMode = "rise", bits = 8, bitMaterial = Enum.Material.Metal,
		line = "Gold pillars and a crown for the strongest lifts",
	},
}

function LiftFX.CritFor(key: string?): number
	local set = key and LiftFX.Sets[key]
	return set and set.crit or LiftFX.BaseCrit
end

return LiftFX
