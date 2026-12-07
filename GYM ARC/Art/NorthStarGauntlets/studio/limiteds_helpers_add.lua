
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

-- (8 Dec) an OWNED limited's own perks (the aura's are Config/Auras.Perks, only while worn). Real on the server:
--   maxStamina  PlayerData.RefreshMaxStamina (adds, like the aura's)
--   autoRep     BoostService source "Gauntlets" { repSpeed } (LimitedService.ApplyPerks)
--   boostTime   BoostService.AddShake, ItemService (a use lasts longer), ActiveBoostsClient (the dose shown)
-- Sim (vault Calc/revenue/northstar_boost_sim.py): gauntlets alone 1.14-1.65x progress speed, the pack 1.6-3.6x.
Limiteds.Perks = {
	NorthStarGauntlets = { maxStamina = 0.50, autoRep = 0.35, boostTime = 0.50,
		text = "+50% Max Stamina, +35% Auto Reps, Boosts +50% Longer",
		lines = { { "Max Stamina", "+50%" }, { "Auto Rep Speed", "+35%" }, { "Boost Duration", "+50%" }, { "Rep Glow + Lift FX", "Custom" } } },
}
function Limiteds.Perk(player: Player, key: string): number
	local n = 0
	for itemKey, perk in pairs(Limiteds.Perks) do
		if perk[key] and player:GetAttribute("Limited_" .. itemKey) then n += perk[key] end
	end
	return n
end
