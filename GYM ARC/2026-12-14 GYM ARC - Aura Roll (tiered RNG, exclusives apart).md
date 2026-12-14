---
tags: [gymarc, auras, rng, economy, decision]
created: 2026-12-14
session: aura-roll
---
# Aura Roll: tiered RNG, exclusives apart (14 Dec 2026)

Owner, 14 Dec: "our lifting vfx and aura vfx look like an abomination ... reduce auras because rn theres soo sooo much auras in the game or should we make auras like an rng system except for exclusive auras?"
Answer built: **yes**. 26 auras became **10 rolled auras in 5 tiers**, **11 exclusives** kept out of the roll, and **4 legacy** auras that nobody new can get. The look of each aura is the lifting-visuals session's job (it got the tier list); this note is the system and the economy.

## 1. Audit: every aura before the change (`Config.Auras`, 26 player auras)
| Aura (id) | Was | How it was obtained | Now |
|---|---|---|---|
| Ember | Common | 10M lifetime EXP | **ROLL Common** |
| Frost | Uncommon | 50M EXP | **ROLL Common** |
| Storm | Rare | 300M EXP | **ROLL Rare** |
| Toxic | Rare | 250,000 coins | **ROLL Rare** |
| Shadow | Epic | 750,000 coins | **ROLL Epic** |
| Golden | Legendary | 1B EXP | **ROLL Epic** |
| Forged (AlterMetal) | Legendary | Alter 15 | **ROLL Legendary** |
| Gemstone (AlterGem) | Mythic | Alter 20 | **ROLL Legendary** |
| Elemental (AlterElements) | Mythic | Alter 25 | **ROLL Mythic** |
| Living Legend (AlterLegend) | Mythic | Alter 30 | **ROLL Mythic** |
| Peak Human (AlterHuman) | Epic | Alter 5 | LEGACY |
| Stone Skin (AlterStone) | Epic | Alter 10 | LEGACY |
| Silver Star (StarSilver) | Epic | 2 Hall of Fame stars | LEGACY |
| Gold Star (StarGold) | Mythic | 5 Hall of Fame stars | LEGACY |
| Titan | Legendary | every Coach quest | EXCLUSIVE (earned) |
| Diamond Star (StarDiamond) | Mythic | 10 Hall of Fame stars | EXCLUSIVE (earned, top) |
| Inferno, Blood Moon, Void, Neon, Galaxy | Epic | Aura Pack pass (199 R$) | EXCLUSIVE (pass) |
| Royal | Legendary | VIP pass | EXCLUSIVE (pass) |
| North Star | Exclusive | numbered limited, 799 R$ | EXCLUSIVE (limited) |
| Blizzard | Legendary | WINTER LIFTS Climb, 1,500 canes | EXCLUSIVE (event) |
| Candy Cane | Epic | Christmas Pass premium 25 | EXCLUSIVE (event) |
| Fairy Lights | Epic | Saturday drop, 800 canes | EXCLUSIVE (event) |

Not player auras (left alone): trainer auras (`Config.Trainers` look `aura = duke/volta/shadow/atlas`, `Shared.VFX.TrainerAura`), the lift auras (`LiftFX`, `TitanMode`), the North Star serpent (`DragonAura`). Those are part of the "too much aura" look and belong to the lifting-visuals session.
Where auras were granted: `AuraService` (exp / alter / stars / achievements / coins / pass / xmas / limited unlock types), `AdventService` (xmas unlocks), `LimitedService` (North Star), `Alters.TierRewards` (names an aura; AuraService grants it by the alter unlock type), the Progression Road listed the alter auras.

## 2. The roll
| Tier | Chance | Auras (each) | Perk (rarer = stronger) | Prestige look tier |
|---|---|---|---|---|
| Common | 60% | Ember, Frost (30% each) | +5% EXP / +5% Coins | 1 |
| Rare | 26% | Storm, Toxic (1 in 8) | +10% | 2 |
| Epic | 11% | Shadow, Golden (1 in 18) | +15% | 3 |
| Legendary | 2.5% | Forged, Gemstone (1 in 80) | +25% | 4 |
| Mythic | 0.5% | Elemental, Living Legend (1 in 400) | +40% | 5 |

- **Price:** 1,000 coins a roll (~5 min of coins at Growth Spurt 3), ROLL x5 = 5,000. Free rolls are spent first.
- **Free rolls:** 3 welcome rolls once; +1 for every Growth Spurt (25 in the game). Players from before the roll also get 1 per spurt they already had, up to 10 (so a veteran opens with up to 13).
- **Pity** (the trainers' rule: pity = 1.5-2x the average, none over 3%): **Legendary+ within 50 rolls**, **Mythic within 300**. Both bars are shown in the window.
- **Duplicates** pay coins back: Common 200, Rare 400, Epic 1,000, Legendary 3,000, Mythic 10,000.
- **Auto-wear:** a NEW aura of a higher tier than the one you wear is put on at once (the reveal says "NEW! WEARING IT"). Never over an exclusive aura.
- **Announce:** a Legendary+ roll puts one chat line on everyone else's screen ("✦ Name rolled LEGENDARY Forged! (1 in 80)"). No popup.
- **Odds always shown**, Roblox paid-random rules: Robux rolls and the luck pass are in `Monetization.PaidRandom`, so players where paid random items are restricted never see them (the coin roll stays: coins already count as paid random in this game, like trainer rolls).

### Robux (robux-revenue-sim on `Calc/revenue/replan_base.json`, script `Calc/revenue/aura_roll_sim.py`, output `aura_roll_sim.txt`)
| Offer | Price | Note |
|---|---|---|
| +3 Aura Rolls | 49 R$ | dev product `AuraRolls3` |
| +10 Aura Rolls | 149 R$ | dev product `AuraRolls10` |
| LUCKY AURAS pass | 199 R$ | x2 Legendary and Mythic chances, forever (`LuckyAuras`) |
- Sim: 30-day USD p50 **228 -> 256** (p10-p90 203-333 vs 174-292), payer rate 0.54% -> 0.58%. Price sweeps were flat (within noise) from 50 to 600 R$, so the prices are kid-friendly anchors; confirm with a Roblox price test. Not guaranteed income.
- **Founder to do:** make the 2 dev products + 1 pass in Creator Hub and paste the ids into `Config.Monetization` (`AuraRolls3`, `AuraRolls10`, `LuckyAuras`). Until then the Robux row is hidden.

## 3. Pacing (impatient + overstimulated kid sims: `Calc/aura_roll_kidsim.py`, results `aura_roll_kidsim_results.txt`)
13 free rolls, 3,000 kids per version, patience 7 / 11 / 16 s:

| Version | finish all free rolls (11 s kid) |
|---|---|
| A naive (2.4-5.5 s reveals, "New aura!" toast + equip popup on top) | 2% (and 100% of rolls had 3+ screen layers) |
| B no toast / popup (the reveal is the moment) | 2% (0% layered) |
| C commons 1.4 s | 16% |
| D + tap lands the roller, half length after 3 rolls | 54% |
| **E + ROLL x5 (one roller, 5 cards)** | **99%** (94% for the 7 s kid) |

Built = E.

## 4. The reveal (roblox-vfx-reveal tier ladder, one new axis per tier)
Roller of random aura names (no near-miss tease) -> lands with a pop and a tier sound -> card (portrait, rarity tag, NAME, "1 in N", perk, NEW! / +coins).
- Common: colour only (GeneticsPop). Rare: + soft burst. Epic: + bigger burst + card shake. Legendary: + drum roll, white wash, gold burst. Mythic: + a dark beat with one serif line ("Something rare is waking up...") first, then two bursts.
- Roller 0.55 s (Common) to 1.4 s (Mythic); a tap lands it; after 3 rolls it runs at half length and small results close themselves after 1.6 s. Reduced Motion: no shakes, soft washes.
- Screen: own ScreenGui at DisplayOrder 84 (above the HUD), Sibling z-order (scrim 1, bursts 2, cards 5, wash 30).

## 5. Old players
- Everything already owned stays owned and wearable (legacy too). Nobody loses an aura or a perk they paid for (Aura Pack, VIP, North Star, Christmas unchanged).
- The 4 legacy auras stay in the owner's ITEMS > AURAS; players without them never see them.
- The EXP / alter / coin unlocks are gone, so nobody gets a toast for an old goal again; instead everyone gets 3 welcome rolls (+ up to 10 for spurts already reached).
- Perks changed on the rolled auras (all equal or higher, now one EXP and one Coins per tier): Frost stamina -> coins, Storm auto-rep -> EXP, Toxic boost time -> coins, Shadow offline -> EXP.

## Where it lives
- `ReplicatedStorage.Shared.Config.Auras`: `RollTiers`, `Roll`, `Legacy`, `RollOdds`, `RollPick`, flags `exclusive` / `legacy` / `rollTier` / `chance` on each aura.
- `ServerScriptService.Server.AuraService`: `AuraRoll` action, `AddRolls`, free rolls in `checkEarned`, attributes `AuraFreeRolls` / `AuraPityL` / `AuraPityM`, save `data.auras.roll`.
- `ServerScriptService.Server.MonetizationService`: products with `auraRolls`.
- `ReplicatedStorage.Shared.Config.Monetization`: `AuraRolls3`, `AuraRolls10`, pass `LuckyAuras`, PaidRandom.
- `StarterPlayerScripts.AuraRollClient` (window + reveal), `Shared.UI.UIBus.OpenAuraRoll`, `TitlesClient` (ITEMS > AURAS: ROLL button and tiles say ROLL, legacy hidden unless owned).

## Status (14 Dec)
- **Saved v3863** (TeamCreate save, NOT published). Every changed script compiles in Edit. The new modules load and RollPick works.
- **Not Play-tested** (vault rule: no Play-tests here). The roll math was checked over 200k rolls in a server copy: 59.7 / 25.5 / 10.9 / 3.26 / 0.64%. With pity, Legendary+ comes about 3.3% of rolls and Mythic about 0.64%. Pity always hits by roll 50 (Legendary+) and roll 300 (Mythic).
- **Looks:** lift-visuals' AuraVFX v7 reads `aura.tier` through `Auras.ByLook`. Every rolled aura's tier is now its roll tier (Common 1 ... Mythic 5); exclusives keep their own tiers. So the visual ladder (glow -> shell -> smoke -> ribbons + rim -> 3 ribbons + glints) follows the roll.

### Owner: please test
1. ITEMS > AURAS: legacy auras you don't own are gone. The top-right button says **Free roll x3** (or more if you have spurts).
2. Press it. The window shows the 5 odds rows, the two pity bars, ROLL and ROLL x5.
3. ROLL: names spin, land, then a card shows NEW! or +coins. A tap skips the spin. After 3 rolls the spin is half as long.
4. ROLL x5: 5 cards, with the best one big in the middle. A Legendary or Mythic gets the wash and bursts; Mythic also gets the dark "Something rare is waking up..." beat first.
5. A new, better aura is put on by itself. Then check the aura on your body.
6. Grow a spurt: you get +1 free roll.
7. With no coins: the window line says "Not enough coins".

### Robux items (created 14 Dec, saved v3869)
- Dev product **3 Aura Rolls**, id 3745792405; dev product **10 Aura Rolls**, id 3745792646; game pass **Lucky Auras**, 199 R$, id 2120725740. All are on sale with managed (regional) pricing OFF: turning it on makes Roblox ask the owner to confirm the game blocks trading and gifting exploits, and that answer is the owner's to give.
- 15 Dec: added dev product **50 Aura Rolls**, id 3745926567, after the owner pointed out Powerlifters sells a 50-roll pack. It has a gold "+50 rolls BEST" button in the roll window; the Robux row now wraps onto 2 lines.
- **Prices (owner, 15 Dec): 3 rolls 75 R$, 10 rolls 199 R$, 50 rolls 799 R$.** The sim's 49/149/499 were too low for the owner ("500 is too low for 50"). Roblox has these prices; `Config.Monetization` shows the same.
- The ids are in `Config.Monetization`. The roll window's Robux row now shows wherever paid random items are allowed.
- To do: there are no custom icons yet (the products use the default icon). Lucky Auras still has the default pass art.

### Follow-ups (not done)
- There is no AURAS roll entry in the Store yet (the roll opens from ITEMS > AURAS).
- Free-roll notifications are muted (calm pass). Only the button text tells players about free rolls.
