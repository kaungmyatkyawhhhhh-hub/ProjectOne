---
tags: [gymarc, backup, auras]
---
# Auras before the 16 Dec cut (place v4221)

This is the aura state before the owner's cut ("5-10 auras and 5 more auras as exclusive"). The live result is v4228, with 10 rolled auras and 5 exclusives (see Decisions.md, 16 Dec). The in-place backup folder `ServerStorage.AurasTo8_Before16Dec` is gone.

To restore, put each OLD line back in place of its NOW line. Every OLD line below is copied exactly from the source as it was replaced.

## ReplicatedStorage.Shared.Config.Auras
- Roll tiers: unchanged. 10 auras, 2 per tier (Ember/Frost, Storm/Toxic, Shadow/Golden, AlterMetal/AlterGem, AlterElements/AlterLegend), odds 0.60 / 0.26 / 0.11 / 0.025 / 0.005, pity Legendary 50, Mythic 300.
- Legacy set:
  - OLD: `Auras.Legacy = { AlterHuman = true, AlterStone = true, StarSilver = true, StarGold = true }`
  - NOW: the same 4, plus Titan, Inferno, BloodMoon, Void, Neon, Galaxy and Royal.
- Legacy branch of the setup loop:
  - OLD: `aura.unlock = { type = "legacy" }` (always).
  - NOW: a pass or xmas unlock is kept.
- Tiers:
  - OLD: `AlterGem = 5, AlterElements = 5,`
  - NOW: AlterGem = 4.
- Static perks (OLD):
  - `Frost = { maxStamina = 0.10, text = "+10% Max Stamina" },`
  - `Toxic = { boostTime = 0.10, text = "Boosts +10% Longer" },`
  - `Shadow = { coins = 0.15, text = "+15% Coins" },`

  The roll loop overwrites all three with the roll perks: Frost +5% Coins, Toxic +10% Coins, Shadow +15% EXP.
- More static perks (OLD):
  - `BlizzardAura = { exp = 0.10, text = "+10% EXP" },` (NOW: +25% EXP & Coins)
  - `CandyCaneAura = { exp = 0.05, text = "+5% EXP" },` (NOW: +15% EXP & Coins)
  - `FairyLightsAura = { exp = 0.05, text = "+5% EXP" },` (NOW: +15% EXP & Coins)
- These perks did not exist before the cut and were added for legacy auras: AlterHuman +10% EXP, AlterStone +15% EXP, AlterMetal +25% EXP, AlterElements +40% EXP.
- Unchanged:
  - StarSilver: +20% EXP & Coins.
  - StarGold: +30% EXP & Coins.
  - StarDiamond: +50% EXP & Coins, +20% Spurts (offline perks were removed earlier, in v4221).
  - NorthStar.
  - Titan: +15% EXP.
  - Royal: +20% Show Prizes.
  - Inferno, BloodMoon, Void, Neon, Galaxy.

## ServerScriptService.Server.AuraService
- NEW (added): just before `if grantFreeRolls(player, auras, data) then changed = true end` in checkEarned, a block that pays 10 free aura rolls once (`auras.questRolls`) to non-Titan owners who finish every Coach Quest.
- OLD: no such block. Titan was earned through `unlock = { type = "achievements" }`.

## ReplicatedStorage.Shared.Config.Advent
- Blizzard Aura climb item: the line is the same apart from its text.
  - OLD text: `line = "An ice storm around you · +10% EXP"`
  - NOW text: `+25% EXP & Coins`
- Fairy Lights Saturday item:
  - OLD: `line = "Christmas lights orbit you · +5% EXP"`
  - NOW: `+15% EXP & Coins`

## ReplicatedStorage.Shared.Config.XmasPass
- Level 25 is unchanged after the round trip: `both(25, { dna = 1 }, { unlock = "CandyCaneAura" })`.

## ReplicatedStorage.Shared.Config.Monetization
- AuraPack:
  - OLD: `{ key = "AuraPack", id = 2033954299, name = "Aura Pack", ...` with no `store` field, so it was sold in game.
  - NOW: `store = false`.
- Ladder:
  - OLD: `Monetization.Ladder = { "Pumped", "DoubleCoins", "DoubleGains", "AutoLift", "VIP", "AuraPack" }`
- Popular passes:
  - OLD: `Monetization.PopularPasses = { "AutoLift", "DoubleGains", "VIP", "DoubleCoins", "AuraPack", "ExtraTrainer" }`
- VIP text:
  - OLD: `... a gold VIP chat tag, the VIP tag, the Royal aura and the VIP gold barbell with a rep glint.`
  - NOW: `the VIP tag and the VIP gold barbell`

## StarterPlayer.StarterPlayerScripts.OfferClient
- VIP offer:
  - OLD: `"VIP: +25% coins, +10% EXP, the lounge gym, a gold chat tag and the Royal aura."`
- After-new-aura offer:
  - OLD:
    ```
    if kind == "AuraUnlocked" then
        task.delay(12, function() passCard("TableAuraPack", "AuraPack", "Like your new aura?", "AURA PACK: Inferno, Blood Moon, Void, Neon and Galaxy, yours to keep.") end)
    end
    ```
  - NOW: disabled (`if false and kind == "AuraUnlocked" then return end`).

## StoreClient / HomeClient
- The "10 auras in 5 tiers" texts were changed and then changed back. They are the same as before.
