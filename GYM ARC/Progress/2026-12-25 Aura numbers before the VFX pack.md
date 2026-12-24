---
tags: [gymarc, check]
---
# 25 Dec 2026: aura numbers before the VFX pack (tutorial-audit)
Read in Edit on v4884 (v4881 + icons and the card fix, no aura change named in its note). Names, odds, pity, prices and perks must be the same after the effects go in. `Portraits` and looks may change; the rest may not. Used in the last check before READY.

**Roll:** 1,000 coins, batch 5, pity Legendary 50 / Mythic 300, luck x2, 3 welcome rolls, 1 per Growth Spurt, veteran cap 10. Coins back for a double: Common 0.2, Rare 0.4, Epic 1, Legendary 3, Mythic 10 (x price). Tiers: 60 / 26 / 11 / 2.5 / 0.5 %.
**Robux (look only):** Aura Rolls 3 / 10 / 50 = 75 / 199 / 799. Lucky Auras 199. Aura Pack 149. Colour variants: 25,000 / 50,000 coins.

| Id | Name | Rarity | Tier | Chance | Perk | From |
|---|---|---|---|---|---|---|
| Ember | Ember | Common | 1 | 0.3 | +5% EXP | roll |
| Frost | Frost | Common | 1 | 0.3 | +5% Coins | roll |
| Storm | Storm | Rare | 2 | 0.13 | +10% EXP | roll |
| Toxic | Toxic | Rare | 2 | 0.13 | +10% Coins | roll |
| Shadow | Shadow | Epic | 3 | 0.055 | +15% EXP | roll |
| Golden | Golden | Epic | 3 | 0.055 | +15% Coins | roll |
| AlterMetal | Forged | Legendary | 4 | 0.0125 | +25% EXP | roll |
| AlterGem | Gemstone | Legendary | 4 | 0.0125 | +25% Coins | roll |
| AlterElements | Elemental | Mythic | 5 | 0.0025 | +40% EXP | roll |
| AlterLegend | Living Legend | Mythic | 5 | 0.0025 | +40% Coins | roll |
| BlizzardAura | Blizzard | Legendary | 4 | - | +25% EXP & Coins | Christmas |
| CandyCaneAura | Candy Cane | Epic | 3 | - | +15% EXP & Coins | Christmas |
| FairyLightsAura | Fairy Lights | Epic | 3 | - | +15% EXP & Coins | Christmas |
| NorthStar | North Star | Exclusive | 4 | - | +100% EXP, x2 Coins + 4 perks | limited |
| StarDiamond | Diamond Star | Mythic | 5 | - | +50% EXP & Coins, +20% Spurts | 10 stars |
| AlterHuman | Peak Human | Epic | 3 | - | +10% EXP | legacy |
| AlterStone | Stone Skin | Epic | 4 | - | +15% EXP | legacy |
| StarSilver | Silver Star | Epic | 4 | - | +20% EXP & Coins | legacy |
| StarGold | Gold Star | Mythic | 5 | - | +30% EXP & Coins | legacy |
| Titan | Titan | Legendary | 4 | - | +15% EXP | legacy |
| Inferno | Inferno | Epic | 3 | - | +10% EXP | legacy (Aura Pack) |
| BloodMoon | Blood Moon | Epic | 3 | - | +10% Spurt Progress | legacy (Aura Pack) |
| Void | Void | Epic | 3 | - | +10% Everything | legacy (Aura Pack) |
| Neon | Neon | Epic | 3 | - | +10% Coins | legacy (Aura Pack) |
| Galaxy | Galaxy | Epic | 3 | - | +5% Everything | legacy (Aura Pack) |
| Royal | Royal | Legendary | 3 | - | +20% Show Prizes | legacy (VIP) |

Source marks (h = n*33 + byte, start 5381, mod 2^32): `AuraService` 1346486111 (16,803 long), `Config.Auras` 2671884770. Same mark = same script, nothing more to compare.

**Still to measure before the effects go in:** frame time on the smallest phone with several auras in view. Best on the menus version, which still has the old auras.
**Seen in passing:** `Config.Advent` line 135 says "+5% EXP" for the Candy Cane aura, its perk is +15% EXP & Coins. Not checked whether players see that line.
