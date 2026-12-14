---
tags: [fix-a-bot, plan]
created: 2026-12-14
---
# Fix a Bot: the Factory update (chapter 3)

Plan only; nothing is built yet. The Factory teaser (closed building, "Coming in the next update") is live since v78.
- **Methods:** pacing model on the live v80 numbers (impatient kid: K03, a goal more than 10 min away means quitting) and busy-screen rules from the start.
- **Code:** `Fix a Bot - Calc/factorysim.py` (`pace`, `tune`).

## The problem
After the robot washer (the last Big Garage buy, about minute 92 for an active kid and 106 for a casual one), there is nothing left to buy. The only new things are giant jobs, every ~15 min. That's the gap the Factory has to fill.

## Owner decision (14 Dec): the Factory replaces the whole garage
Owner: "shouldnt we replace the entire garage with a factory that is bigger than the garage".
Built in v84 like this:
- When the Factory is bought, the old roofs, front beams, signs and inside walls go.
- One tall factory building goes up over all of it: the main shop, the small shop, the Big Garage and the new belt hall.
- Everything kids bought stays where it is, inside, and keeps working. Nobody loses anything.
- The big sign says "FIX A BOT FACTORY", or "<NAME>'S FACTORY" with the neon sign.

## The plan: the Factory = the third place + one new job + one more buy list
Same loop the kids already know: earn → hire the builder on the computer → the wall comes down → a new room with a new job.

**1. The Factory ($40,000, Builders page, like the Big Garage)**
- The builder knocks open the teaser's shutter. Inside: a big hall with a conveyor belt.
- +50% on everything (line fixes, giant jobs).
- The price drops from the teaser's $60,000 to $40,000. In the model, $40-50k all give the same gaps, and $40k reaches the new room 6-10 min sooner.

**2. New job: the assembly belt** (hands-on, no reading)
- Bots ride the belt slowly. Each one has ONE missing part, and its empty slot glows red with smoke: an arm, a wheel or a head.
- Three bins beside the belt; the bin with the matching part glows green, and the arrow points at it.
- The kid grabs the part and fits it. The bot lights up and rolls off with a "+$" billboard.
- A missed bot just goes round the belt again: nothing is lost, no timer to read.
- Pays about 3 line fixes. Each bot takes ~20 s.

**3. Factory buy list** (12 items, on the computer after the Factory; each one shows up in the hall)

| # | Item | Price | Does | You see |
|---|---|---|---|---|
| 1 | Belt speed | $30,000 | belt pays +20% | belt arrows glow, belt runs faster |
| 2 | Part sorter | $33,500 | fixes +12% | a sorter machine dropping parts into the bins |
| 3 | Welding arm | $37,500 | belt +20% | a robot arm with sparks over the belt |
| 4 | Big conveyor | $42,000 | fixes +12% | a second belt loop overhead |
| 5 | Paint robot | $47,000 | fixes +12% | belt bots come out painted |
| 6 | Mega crane | $53,000 | giant jobs +30% | a crane over the hall |
| 7 | Second belt | $59,000 | belt +20% | a second belt next to the first |
| 8 | Spare-part shop | $66,500 | fixes +12% | shelves full of parts |
| 9 | Robot boss office | $74,500 | everything +8% | a glass office with your name |
| 10 | Rocket test pad | $83,000 | fixes +12% | a rocket bot on a pad (smoke now and then) |
| 11 | Factory lights | $93,000 | fixes +12% | big coloured lights across the roof |
| 12 | Golden factory | $104,500 | everything +12% | gold trim on the whole factory |

**4. New rivals** after Omega Works: Mech Empire $180k, Gigabolt $260k, Steel Giants $360k, Bot Lord $500k (lifetime earned).

## Model result (prices above)
| Kid | Factory at | Last buy at | Longest gap with nothing new (min 25 to last buy) |
|---|---|---|---|
| Active | min 104 | min 187 | **9.5 min** |
| Casual (55% at the line) | min 119 | min 208 | **9.9 min** |

- Steeper steps fail. Starting the list at $30k with x1.15 steps gives 13 min gaps; x1.18 gives 15 min.
- The ladder has to stay flat (x1.12 a step), with lots of small items.
- After the golden factory (~3 to 3.5 h of play), only giant jobs are left. That's the edge for chapter 4 later.

## Busy screen, planned from the start
- Belt pay is shown by the "+$" billboard in the world, so it is quiet pay (`QuietCash`): no HUD pop.
- The Factory "first belt bot" cue is an arrow + glow, not a pop-up.

## Build order (one version each)
1. The Factory building + builder ($40k) + the +50% boost; the teaser price becomes $40k. Reuse the Big Garage builder code.
2. The assembly belt job: belt, 3 bins, red smoke slots, green bin, arrow, a bot that loops.
3. The Factory buy list + props in the hall + the 4 new rivals.
4. Re-run the impatient-kid and busy-screen sims on the Factory.

Art stays placeholder until the art pass, as usual. Not published until the owner does it.

## My picks (change any of them)
- The Factory at $40k (not $60k).
- The belt job as the Factory's new hands-on job (colour-match parts). Other ideas were whole-bot rebuilds and a "bulk order" truck; the belt is the simplest that needs no reading.
