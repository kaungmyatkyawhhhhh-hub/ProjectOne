-- Skin perks (7 Dec 2026, payer-conversion). Run in Studio Edit (execute_luau). Stops if already applied.
local SES = game:GetService("ScriptEditorService")
local function patch(script_, find, new)
	local s = script_.Source
	local a, b = string.find(s, find, 1, true)
	assert(a, script_.Name .. " not found: " .. find:sub(1, 50))
	assert(not string.find(s, find, b + 1, true), script_.Name .. " not unique: " .. find:sub(1, 50))
	s = s:sub(1, a - 1) .. new .. s:sub(b + 1)
	local f, err = loadstring(s)
	assert(f, script_.Name .. ": " .. tostring(err))
	return s
end
local altersM = game.ReplicatedStorage.Shared.Config.Alters
assert(not altersM.Source:find("SkinPerks", 1, true), "already applied")
local tail = "\nreturn Alters"
local src = altersM.Source
local cut = src:match("^(.*)\nreturn Alters%s*$")
assert(cut, "Alters: no final return")
local aS = cut .. [[

-- (7 Dec, owner: "for the skins too, we should make some have PERKS" / "players wont buy if its look only") SKIN PERKS: each
-- Robux skin gives a real perk, ONLY while it is the skin you wear (one at a time, like an aura's; BodyService.PublishData ->
-- BoostService "Skin"). A pricier / rarer skin = a bigger perk, and the stats differ so a second skin has a reason. Small
-- next to the passes (2X EXP = +100%, PUMPED = +15% always on), one worn skin counts, the top perk is +15%; free
-- progress is never blocked. Keys: exp (training EXP), coins (coins from reps), autoRep (Auto Rep speed). text = the perk line.
Alters.SkinPerks = {
	Inferno = { exp = 0.10, text = "+10% EXP" },                                         -- 149, Rare
	Frostbite = { coins = 0.10, text = "+10% Coins" },                                   -- 149, Rare
	Patina = { coins = 0.15, text = "+15% Coins" },                                      -- 199, Epic
	Zombie = { exp = 0.15, text = "+15% EXP" },                                          -- 199, Epic (Halloween only)
	BlackMarble = { exp = 0.15, autoRep = 0.10, text = "+15% EXP, +10% Auto Rep" }, -- 249, Epic
	RoseGold = { exp = 0.12, coins = 0.12, autoRep = 0.12, text = "+12% EXP, Coins, Auto Rep" }, -- 299, Legendary
}
for id, perk in pairs(Alters.SkinPerks) do
	local variant = Alters.VariantById and Alters.VariantById[id]
	if variant then
		variant.perk = perk
		variant.bonus = perk.text
	end
end
-- a skin's perk for one key (0 for none)
function Alters.VariantPerk(variantId: string?, key: string): number
	local perk = variantId and Alters.SkinPerks[variantId]
	return perk and perk[key] or 0
end
]] .. tail .. "\n"
assert(loadstring(aS))
local body = game.ServerScriptService.Server.BodyService
local bS = patch(body, [[	if target:GetAttribute("AlterNumber") ~= (state.highest or 0) then target:SetAttribute("AlterNumber", state.highest or 0) end]],
[[	if target:GetAttribute("AlterNumber") ~= (state.highest or 0) then target:SetAttribute("AlterNumber", state.highest or 0) end
	-- (7 Dec, owner: skins with PERKS) the worn Robux skin's perk (Config/Alters.SkinPerks), only while it's worn: a BoostService
	-- source "Skin"; "SkinPerk" (the skin id) tells the client which perk is on
	if target:IsA("Player") then
		local perkId = if variant and Alters.SkinPerks and Alters.SkinPerks[variant.id] then variant.id else nil
		if target:GetAttribute("SkinPerk") ~= perkId then
			target:SetAttribute("SkinPerk", perkId)
			local BoostService = require(script.Parent.BoostService)
			if perkId then
				BoostService.SetPlayer(target, "Skin", { gains = 1 + Alters.VariantPerk(perkId, "exp"), coins = 1 + Alters.VariantPerk(perkId, "coins"),
					repSpeed = 1 + Alters.VariantPerk(perkId, "autoRep") })
			else
				BoostService.SetPlayer(target, "Skin", nil)
			end
		end
	end]])
SES:UpdateSourceAsync(altersM, function() return aS end)
SES:UpdateSourceAsync(body, function() return bS end)
return "ok"
