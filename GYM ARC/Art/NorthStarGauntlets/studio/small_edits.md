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

## CosmeticService.build: worn while owned, wraps/cuffs hide under them
After `local hidden = { ... }` line:
```
	-- (8 Dec) NORTH STAR GAUNTLETS (Config/Limiteds): worn while owned (settings.showGauntlets = "Off" hides them; the perks
	-- still count); the wraps / Olympian cuffs would sit under them, so they hide
	local gauntlets = player:GetAttribute("Limited_NorthStarGauntlets") ~= nil and settings.showGauntlets ~= "Off"
	if gauntlets then hidden.Wrists = true end
```
Olympian: `pcall(Gear.Build, character, "Cuffs", ...)` only `if not gauntlets`.
Before the try-on line (`if trying and BUILD[...]`):
```
	if gauntlets then
		pcall(Gear.Build, character, "NSGauntletR", nil, folder)
		pcall(Gear.Build, character, "NSGauntletL", nil, folder)
	end
```
In hook(player): `player:GetAttributeChangedSignal("Limited_NorthStarGauntlets"):Connect(function() scheduleBuild(player) end)`
(scheduleBuild is defined above hook: yes, line 157.)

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
