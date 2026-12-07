
-- (8 Dec) a key's items: a pack's items (`includes`), else the item itself
function Limiteds.PartsOf(item): { any }
	if not item then return {} end
	if not item.includes then return { item } end
	local out = {}
	for _, key in ipairs(item.includes) do
		local part = Limiteds.ByKey[key]
		if part then table.insert(out, part) end
	end
	return out
end
-- does the player own this item (a pack: ANY of its items)? (the serial attributes replicate: same answer on the client)
function Limiteds.OwnsAny(player: Player, key: string): boolean
	for _, part in ipairs(Limiteds.PartsOf(Limiteds.ByKey[key])) do
		if player:GetAttribute("Limited_" .. part.key) then return true end
	end
	return false
end

-- (8 Dec) an OWNED limited's own perks, ON WHENEVER OWNED (the aura's are Config/Auras.Perks, only while worn), keyed by
-- the item's key and summed over every owned limited (generic: drop 2's ABSOLUTE ZERO HALO only adds a row). Real on the server:
--   exp, coins, autoRep  BoostService source "LimitedGear" { gains, coins, repSpeed } (LimitedService.ApplyPerks; ADD like the aura's)
--   maxStamina           PlayerData.RefreshMaxStamina
--   boostTime            BoostService.AddShake, ItemService (a use lasts longer), ActiveBoostsClient (the dose shown)
--   offline              RetentionService   showPrize  PosingCompService   progress  GrowthSpurts.ProgressBoost
-- lines / text: the Store window + stand rows. A WEARABLE limited also has `gear = { Gear kinds }` (CosmeticService builds
-- them while owned; settings.show<key> = "Off" hides them, perks still count) and `hides = { cosmetic slots }` under it.
-- Sim (vault Calc/revenue/northstar_boost_sim.py): gauntlets alone 1.14-1.65x progress speed, the pack 1.6-3.6x.
Limiteds.Perks = {
	NorthStarGauntlets = { maxStamina = 0.50, autoRep = 0.35, boostTime = 0.50,
		text = "+50% Max Stamina, +35% Auto Reps, Boosts +50% Longer",
		lines = { { "Max Stamina", "+50%" }, { "Auto Rep Speed", "+35%" }, { "Boost Duration", "+50%" }, { "Rep Glow + Lift FX", "Custom" } } },
}
-- the sum of one perk key over the owned limiteds. `who` = a Player (the serial attributes: server and client) or a save
-- table (its `limiteds`, for code that only has the data: GrowthSpurts, RetentionService before the attributes are set)
function Limiteds.Perk(who: any, key: string): number
	local n = 0
	local mine = type(who) == "table" and type(who.limiteds) == "table" and who.limiteds or nil
	for itemKey, perk in pairs(Limiteds.Perks) do
		local owned = if typeof(who) == "Instance" then who:GetAttribute("Limited_" .. itemKey) ~= nil else (mine ~= nil and mine[itemKey] ~= nil)
		if owned and type(perk[key]) == "number" then n += perk[key] end
	end
	return n
end
