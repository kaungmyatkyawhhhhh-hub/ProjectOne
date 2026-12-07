# Small edits (north-star-pack, 8 Dec)

## PassSocialService (canReceiveProduct)
OLD: `	if product.limited and target:GetAttribute("Limited_" .. product.limited) then return false, "owned" end`
NEW: `	-- (8 Dec) a pack: owned if they have ANY of its items
	if product.limited and require(ReplicatedStorage.Shared.Config.Limiteds).OwnsAny(target, product.limited) then return false, "owned" end`

## PlayerData.RefreshMaxStamina
OLD: `	local auraBonus = require(ReplicatedStorage.Shared.Config.Auras).Perk(player:GetAttribute("Aura"), "maxStamina")`
NEW: + `	-- (8 Dec) an owned limited's max stamina (the North Star Gauntlets: Config/Limiteds.Perks) adds to it
	auraBonus += require(ReplicatedStorage.Shared.Config.Limiteds).Perk(player, "maxStamina")`

## BoostService.AddShake
OLD: `	local longer = 1 + require(ReplicatedStorage.Shared.Config.Auras).Perk(player:GetAttribute("Aura"), "boostTime")`
NEW: `	local longer = 1 + require(ReplicatedStorage.Shared.Config.Auras).Perk(player:GetAttribute("Aura"), "boostTime")
		+ require(ReplicatedStorage.Shared.Config.Limiteds).Perk(player, "boostTime") -- (8 Dec: the gauntlets' Boost Duration)`

## ItemService
OLD: `	local extra = (item.seconds or 0) * require(game:GetService("ReplicatedStorage").Shared.Config.Auras).Perk(player:GetAttribute("Aura"), "boostTime")`
NEW: `	local extra = (item.seconds or 0) * (require(game:GetService("ReplicatedStorage").Shared.Config.Auras).Perk(player:GetAttribute("Aura"), "boostTime")
		+ require(game:GetService("ReplicatedStorage").Shared.Config.Limiteds).Perk(player, "boostTime")) -- (8 Dec: + the gauntlets')`

## ActiveBoostsClient
OLD: `			local longer = if okAuras then 1 + AurasCfg.Perk(player:GetAttribute("Aura"), "boostTime") else 1`
NEW: + `			local okLim, LimCfg = pcall(require, ReplicatedStorage.Shared.Config.Limiteds)
			if okLim then longer += LimCfg.Perk(player, "boostTime") end -- (8 Dec: the gauntlets' Boost Duration)`

## CosmeticService.build: every owned WEARABLE limited (Config/Limiteds `gear`), generic by key
After `local hidden = { ... }` line:
```
	-- (8 Dec) WEARABLE LIMITEDS (Config/Limiteds `gear` = Gear kinds, `hides` = cosmetic slots under it; the North Star
	-- Gauntlets, drop 2's halo): worn while owned (settings.show<key> = "Off" hides one; its perks still count)
	local okLim, Limiteds = pcall(require, ReplicatedStorage.Shared.Config.Limiteds)
	local wornGear = {}
	for _, lim in ipairs(okLim and Limiteds.List or {}) do
		if lim.gear and player:GetAttribute("Limited_" .. lim.key) ~= nil and settings["show" .. lim.key] ~= "Off" then
			table.insert(wornGear, lim)
			for _, slot in ipairs(lim.hides or {}) do hidden[slot] = true end
		end
	end
```
Olympian cuffs: only `if not hidden.Wrists` at that point is wrong (Olympian sets it) -> compute `local wristsTaken = hidden.Wrists` right after the loop above and build the Cuffs only `if not wristsTaken`.
Before the try-on line (`if trying and BUILD[...]`):
```
	for _, lim in ipairs(wornGear) do
		for _, kind in ipairs(lim.gear) do pcall(Gear.Build, character, kind, nil, folder) end
	end
```
In hook(player): for every Limiteds.List item with `gear`: `player:GetAttributeChangedSignal("Limited_" .. lim.key):Connect(function() scheduleBuild(player) end)`

## RetentionService (offline)
after line 47: `offlineCoins = math.floor(offlineCoins * (1 + require(ReplicatedStorage.Shared.Config.Limiteds).Perk(data, "offline")) + 0.5)` (data = the save there)
## PosingCompService 314 + 1037 (showPrize): `... Perk(aura, "showPrize") + Limiteds.Perk(c.player, "showPrize")`
## GrowthSpurts.ProgressBoost: `return trainers + Auras.Perk(worn, "progress") + require(script.Parent.Limiteds).Perk(data, "progress")`

## MachineClient rep hook (driveStart block)
After the LiftFX Drive if/elseif:
```
					-- (8 Dec) the North Star Gauntlets' rep glow (Shared.VFX.GauntletFX) on every rep's drive
					if driveStart then require(Shared.VFX.GauntletFX).Rep(character) end
```

## GearClient (preview for the LIMITED window)
```
-- (8 Dec) the NORTH STAR LIMITED window's preview of the gauntlets (Shared.UI.LimitedShop.RegisterPreview)
task.spawn(function()
	local ok, LimitedShop = pcall(require, ReplicatedStorage.Shared.UI.LimitedShop)
	if not (ok and LimitedShop and LimitedShop.RegisterPreview) then return end
	LimitedShop.RegisterPreview("Gauntlets", function(body, item)
		local built = {}
		for _, kind in ipairs({ "NSGauntletR", "NSGauntletL" }) do
			for _, g in ipairs(Gear.Build(body, kind, nil, body)) do table.insert(built, g) end
		end
		Gear.Fit(body)
		return function() for _, g in ipairs(built) do g:Destroy() end end
	end)
end)
```
