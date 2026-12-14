# Fix a Bot: noob check + busy-screen check (14 Dec 2026, place version 65)

Methods: overstimulated-kid simulation + the "kids start blind" lesson. Trigger: owner screenshot with a goal pill, rival line, Big job line, a "Grab wheel" label and a "Fit" arrow all on screen at once.

## Noob check (first-time 8-year-old, only what's on screen)
| On screen | Kid's answer | Fix |
|---|---|---|
| "Helper bot: $802 to go" while bots wait in line | "What's a helper bot? Do I buy something?" Doesn't say what to DO | Goal now "Fix bots · Helper bot $802" (same for the rain kit and other buys) |
| "A hose popped off! Fix it" | Looks for a hose: there is none, only smoke and a red glow | "Giant bot broke down! Fix it"; screen "BROKE DOWN! SLOW"; click label "Fix the giant bot"; HUD "Big job: broke down, going slow!" |
| "NEW CUSTOMER: Pizza bot!" for 1.8 s | Can't finish reading it at 7 | Pops stay for words / 1.5 + 0.5 s (min 1.8 s) |
| "BIG JOB DONE: +$300!" next to a "+$300" pop | The same money shown twice | Pop says "BIG JOB DONE!"; the +$ pop shows the amount |

## Busy-screen model (`Fix a Bot - Calc/busysim.py`, 300 kids per age, shop phase, 10 min)
Weights: centre pop 1.5, +$ pop 1 (small 0.5), HUD line / arrow / hover label 0.5. Slots: age 7 = 3, age 10 = 3.5. These are estimates.

| Version | Overload s/10 min (7 / 10) | KEY messages missed | Hint on the Big job line |
|---|---|---|---|
| Live v64 | 43.5 / 27.5 | 82% | 279 s |
| + pops queue, read time, hint moves | 45.8 / 24.7 | 0% | 0 s |
| + small +$ pop for queue fixes | **37.0 / 19.8** | **0%** | **0 s** |

The overload that's left is a centre pop on top of the 4 always-on items (goal, rival line, arrow, hover label) for 7-year-olds. It lasts 2-3 s per pop. Next lever if needed: hide the rival line while a centre pop shows.

## What changed in Studio (RepairWorkOrder LocalScript, AimInteraction, RepairWorkshopController, BigJob)
1. Centre pops (rival pass, NEW CUSTOMER, BIG JOB DONE) queue one after another and wait for the +$ pop.
2. Payouts under $100 get a smaller (36 px), shorter (1 s) +$ pop.
3. The Big job line shows only when it's news: the first 20 s, broke down, done. The wall screen shows the countdown.
4. The key-hint line moves below whatever lines are showing (it sat on the Big job line).
5. The noob text fixes in the table above.

Checked in Play: a fix that also passes a rival and unlocks a customer shows +$40, then "You passed Bolt Bros!", then "NEW CUSTOMER: Pizza bot!", one at a time. Goal texts fit the pill. No console errors. The real check is watching a kid play.
