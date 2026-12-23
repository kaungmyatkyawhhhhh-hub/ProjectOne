---
tags: [gymarc, publish-check, money]
---
# Money, saves and place health check (part 1, without Studio)

**Verdict so far: NOT READY.** 3 blockers in the game, 1 list for the owner, 1 danger in the go-back plan.

**How this was checked:** the game's code from the newest Studio autosave (22 Dec 01:26 owner time, older than v4694), Roblox's public price pages read on 23 Dec, and the game's own modules run offline on made-up saves. No Studio, no real save, no Robux prompt.
**Still to do in the Studio hold:** confirm every finding on the current version, `Place.TestFlags`, and an old save in Play.

> **Fixed in v4703 (23 Dec, not published):** 2X EXP 15 Min, Starter Pack text, North Star prices and saving, Saturday tab, Aura Pack retired. Details: Decisions.md. Still to be verified by onboarding.

## BLOCKER
1. **"2X EXP 15 Min" (15 R$) takes the money and gives nothing.** It starts Whey Isolate, which was retired on 15 Dec, so the server skips it but still tells Roblox "granted". Offline run: Gains Supplement EXP x1.00 -> x1.60; this boost x1.00 -> x1.00, no timer. It is sold on the lift panel and on the 15-minute offer card.
   - Fix: give the product a live boost item (2x EXP, 15 min) in `Config/Monetization` (`LiftBoost2x.start` and `LiftBoost.boost`). Also make `ItemService.StartBoost` return false when nothing started, so a dead boost can never be "granted" again.
2. **Starter Pack promises things it no longer gives.** The Store and the side card say "+ DNA Token", "0 trainer rolls", "+0% EXP and coins for 0 h" and "FIRST DAY ONLY". It gives 10,000 coins, 3 shakes, a 30 min 2x EXP boost and the title, with no time limit.
   - Fix the text: `StoreClient` itemText (~1057) and `StarterPackClient` (~134-141).
3. **North Star prices and savings are wrong on screen.**
   - The Store's Buy button shows the config price (499 / 399 / 699), but Roblox charges 799 / 799 / 1,299 until the owner changes it.
   - The Pack text says "1,598 R$ apart, save 299". At the new prices it is 898 apart, save 199.
   - Fix: change the text in `Config/Limiteds`, and show Roblox's live price on those buttons.
4. **Prices on Creator Hub** (owner list below). They still have the old values.

## Danger: going back to v3560 would damage saves
The plan's "restore the old version" is not safe once players have joined the new one. The old code only knows 6 Growth Spurts: a save above 6 is cut back to 6, given 10M EXP per muscle, and saved. Publishing the new version again would not give the spurts back.
- Seen in the 24 Nov autosave's code. v3560 is from 10 Dec, before the 25 spurts of 14 Dec, so it should be the same, but v3560 itself was not opened.
- Safer: fix forward, or switch the broken feature off. Go back only in the first minutes, if nothing else works.

## Owner: Creator Hub list
**Do this right when you publish, not before.** The live game sells the same products.

**A. Change the price**
| Item | Now | New |
|---|---|---|
| Medium Coin Pack | 99 | 49 |
| Large Coin Pack | 249 | 129 |
| Huge Coins | 699 | 349 |
| Starter Pack | 29 | 79 |
| Premium Pack | 199 | 249 |
| Christmas Pass Premium | 399 | 299 |
| Gains Supplement / x5 | 25 / 99 | 19 / 79 |
| Stamina Supplement / x5 | 25 / 99 | 19 / 79 |
| Elite Pre-Workout / x5 | 25 / 99 | 19 / 79 |
| North Star (Limited) | 799 | 499 |
| North Star Gauntlets | 799 | 399 |
| North Star Pack | 1,299 | 699 |

**B. Rename**
- Elite Pre-Workout -> Pump Supplement; Elite Pre-Workout X5 -> Pump Supplement x5
- Stamina Supplement -> Recovery Supplement; Stamina Supplement x5 -> Recovery Supplement x5

**C. New description (the old one is no longer true)**
| Item | New text |
|---|---|
| Medium Coin Pack | 15,000 coins. |
| Large Coin Pack | 45,000 coins. |
| Huge Coins | 150,000 coins. |
| Shake Bundle | 3 Protein Shakes. Each: full stamina, free reps and +50% EXP for 30 seconds. |
| Starter Pack | 10,000 coins, 3 Protein Shakes, a 30 min 2x EXP boost and the STARTER title. One time only. |
| Premium Pack | 50,000 coins, 5 trainer rolls, 3 DNA Tokens, 6 Protein Shakes, 1 hour of 2x EXP, the PREMIUM title and +100% EXP and coins for 24 hours. One time only. |
| Pump Supplement (and x5) | +30% rep speed for 30 minutes, Auto Rep too. (x5: 5 Pump Supplements.) |
| Recovery Supplement (and x5) | Full stamina now, then every rep costs 35% less stamina for 30 minutes. (x5: 5 of them.) |
| North Star (Limited) | Change "At most 500" to "At most 100" and "7 Jan" to "27 Dec" |
| North Star Gauntlets | Change "19 Dec" to "27 Dec" |
| North Star Pack | Change "1,598 R$ apart" to "898 R$ apart" |

**D. Take these passes off sale** (the game no longer sells them, but they are still for sale on Roblox): Lucky Auras, Holiday Pass, Extra Trainer, Extra Trainer 2, VIP 30% OFF, Auto + 2X EXP, VIP + 2X Coins, Aura Pack. People who own them keep them.

**E. Can wait:** the retired products (cane packs, Titan Serum, Deals, Endless Stamina and so on) are also still on sale on Roblox, but no screen in the new game offers them.

**No change needed:** 2x EXP 249, 2x Coins 149, VIP 299, Auto Rep 249, Pumped 39, Aura Rolls 75 / 199 / 799, Shake Bundle 49, DNA 99 / 249 / 699, Server Boost 99, 2X EXP 15 Min 15, Create Crew 99, the 5 gifts, the 6 skins. Every id exists.

## Retired items
- **Not sold in the game:** all 39 items on the Retired list lose their id on the player's side, so no button can sell them. Missed calendar days are free on the server too.
- **Old saves:** PASS offline. A save with Whey x2 plus one running, Mass Gainer, BCAA, Creatine x3, Coconut Water x2, a running Pre-Workout, Run Cards and talents became 5 Gains, 1 Recovery and 10,000 coins. The second join gave nothing more. An empty save got nothing.
- **Signs in the world:** checked in scripts only; the signs themselves come in the Studio hold.

## Test switches
- `FreshPlayer` is ON in the place. **It must be OFF in the published version.** It is Studio-only, so live players would not notice, but the Doctor's publish check fails on it.
- Every other `Test*`, `RecordingMode`, `FastEvents`, `AdventTestDay` and `ReplayTutorial` must be empty. In the autosave they were. The code reads 135 of these switches; the ones that change a save or the server only work in Studio.
- **Who:** the last session holding the lock turns `FreshPlayer` off, runs `D.TestFlags()`, saves and says READY. After the owner publishes, that session turns it back ON and saves.
- **No Play in Studio while it is off:** Play would load and save the owner's real data.

## Christmas: what a new player gets
Days change at 06:30 owner time (00:00 UTC). Read from code; the screens come in the Studio hold.

| Joins on | Calendar | Also |
|---|---|---|
| 24 Dec | All 24 days open at once: 22,200 coins, 6 DNA, 945 canes, Frost Titan skin and items | North Star on sale; codes XMASWEEK3, 4 and 5 |
| 25 Dec | The same | Code CHRISTMAS (150 canes), this day only |
| 26 Dec | The same | XMASWEEK3 and CHRISTMAS have ended |

| Ends (owner time) | What |
|---|---|
| 26 Dec 06:30 | Codes XMASWEEK3 and CHRISTMAS |
| 27 Dec 06:30 | Christmas decoration inside the gyms goes away |
| 27 Dec 14:30 | North Star aura, gauntlets and pack |
| 7 Jan 06:30 | Calendar, cane shop, Christmas Pass (reached levels can still be claimed) |

## UGLY
- **Saturday tab promises gifts that don't exist.** It shows mystery gifts for 19 Dec, 26 Dec and 2 Jan, but the only drop is Fairy Lights from 12 Dec. Fix: `Advent.SaturdayDates = { 12 }`, or add a drop for 26 Dec.

## SMALL
- About 13.8 MB of old copies are still in the place (list below).
- Aura Pack is off the shelf but not on the `Monetization.Retired` list, so its id and its gift are still live in the code. Add `AuraPack` and `Gift_AuraPack` to the list.
- XMASWEEK4 and XMASWEEK5 already work now because they have no start day.

## Old backup folders in ServerStorage (nothing deleted)
As of the 22 Dec autosave. Sizes are approximate. Total: 77 items, 37,126 parts, 13.8 MB. The rule since 17 Dec is backups in the vault, never in the place.

| Group | Items | Parts | Size | Copy in the vault |
|---|---|---|---|---|
| Old bodies: `BodyStagesR15_*` (28 folders), `BodyVar_A2`, `BodyVar_A3`, `BlockyMusclePads_v1`, `BodyR15Data_v22_backup` | 32 | 34,100 | 7.7 MB | No (only named in notes) |
| Second `Shared` folder: 196 scripts, 115 the same as live, 81 different. Removed on 17 Dec and is back | 1 | 232 | 3.3 MB | Not this one |
| Old scripts: `GuiGroup2_`, `GuiGroup3_`, `PhonePickerCentre_`, `StaminaRegen_`, `KeyPicker_`, `LiftHudCalm_`, `AdminPanel_`, `IntensityAnchor_`, `ArmPrompt_Before...`, `GymGoerService_...` x2, `GymMoodClient_pre17DecFill` | 12 | 51 | 1.8 MB | No |
| Body test pieces: `LimbsBare*`, `LimbsTpl*`, `Torso20Dec*`, `Body8` to `Body22`, `Stock15`, `Soft17`, `LTBlack`, `UTRim`, `BodyFlaps10DataImport`, `Apply8` | 30 | 2,437 | 1.0 MB | No |
| `Layout14Dec_Stored`, `Retired` | 2 | 306 | 0.1 MB | Not checked |

- Newer body backups (`BodyStagesR15_M47`, `_M49`) are named in the notes but came after this autosave.
- Keep `FutureWorlds` (5.8 MB): the game's code names it.
- The one full place file in the vault is from 17 Dec (`Backups/2026-12-17/`), before most of these.

Rerun the offline test: `Scripts/MoneyProof_23dec.luau` (Lune, on a folder of exported scripts).

Goal: say if money, saves and the place are safe to publish | Check: 15 R$ boost x1.00 -> x1.00 (FAILS, not fixed); old save converts once (PASS) | Verified by: money-system, which built part of the 15 Dec store changes, so the boost fix needs another checker | Buffer: none | 3D gate: no 3D
