-- Config.LiftFX (7 Dec 2026, worker lift-fx). LIFT EFFECT KITS for LIMITED auras.
-- Owner correction 7 Dec: lift effects are NOT sold on their own. Every LIMITED-stock aura comes with its own custom
-- Blender lift effects (rep pop, heavy-lift aura, CRITICAL ground shockwave + spikes + debris, set-done burst) that play
-- while that aura is WORN. The perk stays on the aura itself; nothing here changes EXP, coins or the CRITICAL chance.
-- Which kit plays: Player attribute "Aura" (the worn aura id, AuraService) -> Config.Auras.ById[id].liftfx, else ByAura[id].
-- Meshes: ReplicatedStorage.GymAssets.LiftFXSets, 30 MeshParts "<Set>_<Piece>" (vault Art/LiftFX, v4 from the sheets).
-- A kit may borrow pieces from other sets (pieces = { Ring = "Galaxy_Ring" }) and tint single pieces (tint = { Bit = c }).
-- Ready kits for the next limited auras: Frost, Inferno, Thunder, Galaxy, Gold (themes only; wire one by adding
-- liftfx = "<kit>" to that aura in Config.Auras).
local LiftFX = {}

LiftFX.OthersMaxActive = 4 -- others' kit effects playing at once on one client; more = the default effect (no spam)
LiftFX.OthersMaxDistance = 70 -- others further away get the default effect

-- c1 = hot core (Neon), c2 = outer body (ForceField / Glass), c3 = deep / floor groove
LiftFX.Sets = {
	-- (7 Dec, with worker north-star) North Star: binary star, ice-blue + gold. Star-crest shockwave (Galaxy ring with
	-- 4 star crests, ice), gold spiral floor glow, ice crystal spikes, gold star sparks, ice flame shell, gold star burst.
	NorthStar = {
		name = "NORTH STAR", line = "star-crest shockwave + gold starfall sparks",
		c1 = Color3.fromHex("A8E2FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("2F5F8F"),
		pieces = { Ring = "Galaxy_Ring", Floor = "Galaxy_Floor", Spike = "Frost_Spike", Bit = "Galaxy_Bit", Aura = "Frost_Aura", Emblem = "Galaxy_Emblem" },
		tint = { RingCore = Color3.fromHex("FFC94D"), Floor = Color3.fromHex("FFB627"), Bit = Color3.fromHex("FFC94D"),
			AuraInner = Color3.fromHex("FFC94D"), Emblem = Color3.fromHex("FFC94D") },
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Neon,
	},
	Frost = {
		name = "FROST SHATTER", line = "Ice spikes burst from the floor on every CRITICAL",
		c1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("7FC6F0"), c3 = Color3.fromHex("3E86C8"),
		spikes = 5, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Glass,
	},
	Inferno = {
		name = "INFERNO STOMP", line = "Flames erupt and lava cracks the floor",
		c1 = Color3.fromHex("FFD27A"), c2 = Color3.fromHex("FF6A1A"), c3 = Color3.fromHex("B3201A"),
		spikes = 6, spikeMode = "rise", bits = 6, bitMaterial = Enum.Material.Basalt,
	},
	Thunder = {
		name = "THUNDER SLAM", line = "Lightning strikes down on your lift",
		c1 = Color3.fromHex("F4FCFF"), c2 = Color3.fromHex("7FE6FF"), c3 = Color3.fromHex("6A5CFF"),
		spikes = 3, spikeMode = "strike", bits = 8, bitMaterial = Enum.Material.Neon,
	},
	Galaxy = {
		name = "GALAXY RIFT", line = "A star rift opens under your feet",
		c1 = Color3.fromHex("FFE9FF"), c2 = Color3.fromHex("A77BFF"), c3 = Color3.fromHex("3B1E7A"),
		spikes = 5, spikeMode = "rise", bits = 7, bitMaterial = Enum.Material.Neon,
	},
	Gold = {
		name = "GOLD TITAN", line = "Gold pillars and a crown for the strongest lifts",
		c1 = Color3.fromHex("FFF3C4"), c2 = Color3.fromHex("FFC94D"), c3 = Color3.fromHex("8A5A12"),
		spikes = 6, spikeMode = "rise", bits = 8, bitMaterial = Enum.Material.Metal,
	},
}

-- fallback map (aura id -> kit) for auras whose Config.Auras entry has no `liftfx` field yet
LiftFX.ByAura = { NorthStar = "NorthStar" }

function LiftFX.ForAura(auraId: string?): string?
	if not auraId or auraId == "" then return nil end
	local kit
	pcall(function()
		local Auras = require(script.Parent.Auras)
		local a = Auras.ById and Auras.ById[auraId]
		kit = a and (a.liftfx or a.LiftFX)
	end)
	kit = kit or LiftFX.ByAura[auraId]
	return kit and LiftFX.Sets[kit] and kit or nil
end

-- a kit's mesh name for a piece (its own "<Kit>_<Piece>" or a borrowed one) and a piece's colour
function LiftFX.Piece(set, key: string, piece: string): string
	return (set.pieces and set.pieces[piece]) or (key .. "_" .. piece)
end

function LiftFX.Tint(set, piece: string, default: Color3): Color3
	return (set.tint and set.tint[piece]) or default
end

return LiftFX
