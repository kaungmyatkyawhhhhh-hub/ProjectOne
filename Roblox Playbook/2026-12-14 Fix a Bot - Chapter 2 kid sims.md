# Fix a Bot: chapter 2 (Big Garage) kid sims, 14 Dec 2026

Code: `Fix a Bot - Calc/chapter2sim.py` (`python chapter2sim.py`). Built on the live v78 numbers (ShopComputer, Ladder, RepairQueue, ArmJob, BigJob, FleetTrial). This is a model with guessed weights and reading speeds. The real check is watching a kid play.

## A) Pacing (impatient kid): does something new keep happening?
Each "new thing" is a buy, a rival passed, a giant job done, or the first stuck arm.

| Kid | Buys in 120 min | Big Garage at | Longest gap after min 25 | Gaps over 10 min |
|---|---|---|---|---|
| Active (plays all the time) | 16 / 16 | 23.7 min | 15.3 min (robot washer → giant job 9) | 1 |
| Casual (55% at the line) | 16 / 16 | 32.5 min | 10.5 min | 1 |

- Before the washer, something new happens every 5 to 8 minutes. The buy list runs out around minute 93 to 108.
- The one long gap is after the last buy. Only the Factory can fill it, so it is the next update's job, not a fix now.
- No change.

## B) Busy screen (overstimulated kid), minutes 40 to 50 of a late save
**Problem found:** the HUD showed a "+$" pop for every cash jump of $40 or more. After the drone boost, the drones and the drone line pay every ~7 s, so pops kept overlapping. On top of that, the test card already shows the pay for a line fix and the arm job has its own "+$" billboard, so the same money showed up twice.

| Version | Age 7: overload s/10 min | Age 7: KEY missed | Age 10: overload s/10 min | Overlapping "+$" pops |
|---|---|---|---|---|
| v0 live | 78.5 | 14.2% | 16.1 | 18 |
| v1: passive pay doesn't pop | 70.2 | 9.3% | 2.0 | 0 |
| **v2: + no HUD pop when the world already shows the $** | **3.6** | **0.8%** | **0.5** | **0** |

## Built (v79, saved, not published)
- New player attribute `QuietCash`: the server adds to it before adding pay that shouldn't pop.
  - It covers helper drone fixes, the drone line, Bot A / Bot B routes, line fixes (the test card shows the pay) and arm jobs (the billboard shows it).
- The HUD (RepairWorkOrder LocalScript) takes that amount off before deciding to pop. The cash number still ticks up.
- Still pop: giant jobs, offline claim and other big rewards.
- Play test: 10 passive pay-outs in 40 s with 0 pops; a $635 reward still popped; no errors.
