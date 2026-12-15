# Money system audit (15 Dec)
Owner, 15 Dec: "we need to fix our money system too". Compared against Powerlifters (refs 39, 52, 58 in `refs_2026-12-15_powerlifters/`) and Silver's look rules.
Read from Studio v3943 (Edit) and 40 real saves (read-only: the top 40 of the Strongest board, `GymArcDataStoreV1`).

## Every currency and soft resource we have
| What | Saved as | Earned from | Spent on | Shown where |
|---|---|---|---|---|
| **Coins** (main) | `coins` | every rep (`tier.coins` 2-52 a rep x boosts up to x4 x run cards x golden hour), login calendar (100..5,000, grows with total EXP up to 25,000), daily quests (300 each, 1,000 all), Coach Dex quests (10-900), arm wrestling (40 + 15 x rung, x5 first win), bosses (900..60,000 once), playtime gifts, advent, come-back gift (3,000), guides, legends, re-racking, spotting, codes, group gift, refunds, coin packs (Robux) | plates (100K..1.14M), bars (3.6K..320K), supplements (250..1,200), gear Basic/Pro (750 / 4,000), DNA token (8,000), aura roll (1,000), trainer rolls (pool 2,500..15,000), meals, style, skins, crew (cost) | top-bar coin pill (opens Store > Coins); seated card bottom-left with a green + |
| DNA tokens | `dnaTokens` | +1 a Growth Spurt, 5 at GS1, login days 4 + 7, advent, Robux (99 / 249 / 699) | genetics rerolls (or 8,000 coins a roll) | Genetics window |
| Candy canes (event) | `xmas.canes` | 1 per 15 reps, golden canes, advent, Christmas Pass, Robux (49 / 149 / 399) | Candy Cane Shop, Blizzard Climb (400..5,000), Frost Present | XMAS tile + Christmas window |
| Aura rolls | free rolls count | 3 at start, +1 a spurt, Robux (75 / 199 / 799) | aura roll (or 1,000 coins) | Auras window |
| Trainer rolls | `trainers.rolls` | playtime gifts, come-back gift, milestones | trainer roll (or coins) | Trainers window |
| Shakes / supplements | `items` | quests, advent, packs | boosts | hotbar |
| EXP | muscles | reps | gates plates (TotalGate 140K..6.4M) | top-bar EXP pill |

## What's wrong
1. **Coin packs inflate themselves (bug).** Pack size = minutes x the saved `coinRate`, and `coinRate` counts every `AddCoins` without a reason: admin gifts, codes, trainer/aura/shop refunds, story, quests. Real saves read 3.9 **billion** coins a minute; their Huge pack would pay trillions. 10 of the 40 have over 100M coins; two have ~100 BILLION.
2. **The top has nothing to buy.** 29 of the 40 top saves own all 4 bars, 18 own all 8 plates. Gear Elite / Champion are off sale. So coins pile up into the millions with no use, and earning feels pointless (a daily quest pays 300 on a 3M balance).
3. **Rewards don't grow with the game.** Since 30 Oct every reward is one fixed number. With the 14 Dec ladder (25 spurts, ~28 h) rep income grows ~20x from GS0 to GS25, so quests/daily rewards go from "nice" to nothing. Powerlifters: a daily quest pays $2,000-6,000 on a ~$23K balance (10-25% of a gear upgrade). Ours: 300 on a plate that costs 100K-1.14M (0.03-0.3%).
4. **Stale rate table.** `PumpShop.Rate` still stops at Growth Spurt 6 (old 6-spurt ladder): Gym Meal price, offline coins and `Economy.Minutes` never grow past GS6.
5. **Too many roll currencies.** DNA tokens, aura rolls, trainer rolls and candy canes all next to coins. Each also has a coin price, so coins is already the real main currency; the others are free-roll tickets plus one event currency.
6. **Quest rewards tiny.** Coach Dex chain quests pay 175-900 coins, repeats 700, at every stage (a GS20 player earns that in under a minute).

## Not a problem
- One main currency already exists (coins) with one pill and the Powerlifters-style seated card (stamina + coins + green "+"). Renaming to "$" would touch hundreds of texts and the kit coin art for no clarity gain.
- Canes end with the event (27 Dec); the Christmas Pass + Climb are their sink.

## The fix, v2 (built, v3958; replaces v1 after the owner's redirect)
Owner: lifting pays no cash; money comes from chores, daily quests, arm wins and events, like Powerlifters.
1. **Lifting pays no cash** (`Economy.RepCoins = false`, MachineService). Offline coins off. Balances untouched.
2. **Chores** (`ServerScriptService.Server.ChoreService`, props `ServerStorage.ChoreProps`, Blender `Art/Chores/chores_v1.glb`, asset 101586184249045): trash 40, puddle 70, loose plate 55 coins (x coin boost), hold prompt, spawn beside machines on clear floor, cap 4 + players (max 14), 2.5 s cooldown, 120 an hour. Old re-rack loop off.
3. **4 daily quests**, one per slot (Lift 2,000 + Pre-Workout / Chores 3,000 / Strength 5,000 + Creatine / Compete 4,000 + Protein), all-done bonus 3,000 + DNA token, 2 free rerolls. Flat, same at every level. 
4. **Arm wins** pay 110-200 (arm-ladder session, v3954).
5. **Flat prices** (1 h/day player finishes the chain in ~35-39 days, longest wait 7-9 days, `Calc/money_v2_pacing.py`): gear 1.5K / 6K / 20K / 50K (all 4 on sale); bars 2.5K / 12K / 35K / 90K; plates 10K..150K; gene roll 10K, max 10 a week; Gym Meal 400; login max 5,000.
6. **One cash shop** = Coach Dex (tabs Plates / Gear / Supplements / Genes / Skins); Robux stays in the Store.
7. **Coin packs** are fixed amounts (3K / 15K / 45K / 150K; Starter 10K, Premium 50K). The `coinRate` inflation bug is gone with them. Revenue sim p50 $54 -> $60 (noise), `Calc/money_rev_results.txt`.
8. Saves: nothing taken away. Rich old saves keep their coins (they already own most things).

Part 2 (v3984): clean pose + pop, Riley the quest giver at (-8, -8) facing the spawn, MOST WINS daily prizes (fair wins only), PrRewards.OnPR (500 first PR, 250 after, 10/day; lifting session calls it, then sets DailyQuests.PrLive), heavy plates 210K-780K, first bar 600 (onboarding session).

Riley layout: zone front hall | Riley (quest NPC, clone of Kira's look) | (-8, -8) | floor 0.15 | faces the spawn (0, -14), Y -45 | 5.9 tall | open floor left of the spawn, off the spawn-to-Coach-Dex line, 28 studs from the nearest prompt. MapAudit: clean.

## Old v1 fix (dropped)
See Decisions "15 Dec MONEY SYSTEM". Short:
1. `coinRate` counts **rep coins only**, capped at 30,000 a minute; every saved rate is clamped on load. Packs become honest again.
2. **Rewards grow with your stage**: `Economy.StageCoins(spurts, base)` = base x 1.15^spurts (x1 at GS0, x2.3 at GS6, x4 at GS10, x16 at GS20, x33 at GS25; follows the free base rep income, so a reward stays ~the same minutes of income). Client and server use the same number. Daily quests (600 base, all done 2,500), Coach Dex chain + repeat quests (their base x stage).
3. **Late sinks**: gear ELITE (400K) and CHAMPION (1.6M) back on sale at Coach Dex, in order after Pro. Owners keep theirs.
4. Arm wrestling numbers: left to the arm-ladder session (it is rebuilding the ladder to 50 rungs right now); it gets the same `Economy.StageCoins` for first wins.
5. Saves: nobody loses anything. Balances, tokens, canes, gear untouched; only the hidden `coinRate` is clamped.
