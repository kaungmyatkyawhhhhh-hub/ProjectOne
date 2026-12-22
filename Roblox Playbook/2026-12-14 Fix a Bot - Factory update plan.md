---
tags: [fix-a-bot, plan]
created: 2026-12-14
---
# Fix a Bot: the Big Garage and Factory chapters

**Status (14 Dec):** both chapters are built (Big Garage v72-v78, Factory v82-v86); saved, **not published**. Build details: [[Fix a Bot - Claude handoff]]. All new props are placeholders until the art pass.
**Open:** Factory step 4, re-run the impatient-kid and busy-screen sims on the Factory chapter. Code `Fix a Bot - Calc/factorysim.py` (`pace`, `tune`); chapter 2 used `pace.py`. Method: pacing model on live numbers (K03: a goal more than 10 min away means quitting).

## Factory (chapter 3)
### Why
After the robot washer (the last Big Garage buy, about minute 92 for an active kid, 106 casual) there was nothing left to buy; only giant jobs every ~15 min.

### Owner decision (14 Dec): the Factory replaces the whole garage
Owner: "shouldnt we replace the entire garage with a factory that is bigger than the garage". Built in v84: old roofs, front beams, signs and inside walls go; one tall building goes up over the main shop, small shop, Big Garage and the new belt hall; everything kids bought stays, inside and working. Sign "FIX A BOT FACTORY" or "<NAME>'S FACTORY" with the neon sign.

### How it works
- **Factory $40,000** (Builders page, after the Big Garage, `Ladder.FACTORY_PRICE`): +50% on line fixes and giant jobs (`FACTORY_BOOST` 1.5). The teaser price was $60,000; in the model $40-50k give the same gaps and $40k reaches the new room 6-10 min sooner.
- **Assembly belt job** (no reading): bots ride slowly, each missing ONE part (arm, wheel or head; empty slot red + smoke); the matching bin glows green; grab, fit, the bot lights up and rolls off with "+$". A missed bot loops (nothing lost, no timer). Pays 3 line fixes, ~20 s per bot. Picked over whole-bot rebuilds and a bulk-order truck as the simplest that needs no reading.
- **Buy list** (`Ladder.FACTORY_ITEMS`, unlocks with the Factory):

| # | Item | Price | Does | You see |
|---|---|---|---|---|
| 1 | Belt speed | $30,000 | belt pays +20% | belt runs faster (1.7 studs/s), arrows glow |
| 2 | Part sorter | $33,500 | fixes +12% | sorter with a chute to the bins |
| 3 | Welding arm | $37,500 | belt +20% | sparks over the belt |
| 4 | Big conveyor | $42,000 | fixes +12% | sky conveyor with crates |
| 5 | Paint robot | $47,000 | fixes +12% | pink arch, fixed bots leave coloured |
| 6 | Mega crane | $53,000 | giant jobs +30% | gantry crane over the giant lift |
| 7 | Second belt | $59,000 | belt +20% | decorative second belt with 3 bots |
| 8 | Spare-part shop | $66,500 | fixes +12% | part shelves |
| 9 | Robot boss office | $74,500 | everything +8% | glass office "BOSS: NAME" |
| 10 | Rocket test pad | $83,000 | fixes +12% | rocket pad, smoke |
| 11 | Factory lights | $93,000 | fixes +12% | party lights across the roof |
| 12 | Golden factory | $104,500 | everything +12% | gold trim and sign |

- **Rivals** after Omega Works: Mech Empire $180k, Gigabolt $260k, Steel Giants $360k, Bot Lord $500k (lifetime earned).
- **Busy screen:** belt pay is the world "+$" billboard only (`QuietCash`, no HUD pop); first-belt-bot cue is arrow + glow, no pop-up.

### Model (prices above)
| Kid | Factory at | Last buy at | Longest gap (min 25 to last buy) |
|---|---|---|---|
| Active | min 104 | min 187 | **9.5 min** |
| Casual (55% at the line) | min 119 | min 208 | **9.9 min** |
Steeper steps fail ($30k start with x1.15 = 13 min gaps, x1.18 = 15 min): keep the ladder flat (x1.12 a step), lots of small items. After the golden factory (~3 to 3.5 h) only giant jobs are left: the edge for chapter 4.

## Big Garage (chapter 2)
Owner: "after rain kit we still need to continue game". Problem (v70): after the rain kit only toolkit $300, helper $900, turbo $1,800; all bought by **minute 8**, longest gap with nothing new **56 min**. Fix: one ladder on the computer plus a third place, the same loop kids know (earn -> order -> box lands -> fit it -> earn more), every item something you can SEE.
- **Before the garage:** fast lift $1,200 (line +20%), turbo $1,800 (routes x2), paint booth $2,600 (+25%), second helper $3,600 (+20%).
- **Big Garage $5,500** (builder): 2nd repair line (drone line, pays half a fix) and the **stuck arms** job (pull the arm down, swap the gear; 15-25 s; pays 2 line fixes).
- **After:** gear press $5k (+15%), bigger lift $6.5k (giant jobs x1.4), charging wall $8k (routes +60%), arm bench $9.5k (+15%), pro paint $11.5k (+15%), drone boost $14k (+15%, planned as "third helper"), crane $17k (giant jobs x1.4), neon sign $20k (+8%), night shift $24k (offline x2), robot washer $28k (+15%), then the Factory teaser.
- **Rivals:** Cog City $25k, Titan Tech $45k, Robo Kings $75k, Omega Works $120k.
- **Model (active kid, 90 min):** big moments 7 -> 21, longest gap 56 -> **9.7 min**, Big Garage at min 30, income at 90 min $459 -> $1,715/min. A first steeper ladder gave 14 min gaps; flatter prices and smaller buys fixed it. In the built game: a buy, rival or giant job every 5-8 min until the last buy (~min 93-108).
- Not done: the ChatGPT kid focus group was blocked by the permission check; run it if wanted.
