---
tags: [fix-a-bot, kid-sim, onboarding]
created: 2026-12-14
---
# Fix a Bot - Impatient kid simulation (14 Dec 2026)

Code: `Roblox Playbook/Fix a Bot - Calc/kidsim.py`. It's a model: the real check is a blind playtest and, after launch, the onboarding funnel.

## How the kid works
- Step times measured in Studio Play on version 42 (walk distance + how long the game makes you wait).
- The kid starts blind: they see only the arrow, the 2-4 word goal and what moves. Each step has a chance the kid doesn't get it (lost 3-10 s).
- Boredom grows only when nothing is happening: lost (x1.4), idle (x1.4), long watching over 4 s (x0.7). Walking to the arrow and short animations don't bore.
- Rewards take boredom off (step 4, new thing 8, cash 4 + 3·log10($), new area 16) and wear off slowly.
- Patience is lognormal, median 11 s; also tested 7 s and 16 s. 3,000 kids per version.

## Live game, step by step (fast kid)
Test lift → battery → fit → retest → send (7.3 s drive-off, +$420) → wheel ticket → test drive → wheel → fit → test drive (+$300) → walk 62 studs to the shop pad → dock test → trim → retest (+$210) → local trial → wet trial (5.8 s) → rain kit pad → Storm Dispatch (text card, 2 × 12 s shuttle) → **nothing left**. Everything ends around 2 minutes, then a 12-minute charge with only +$9 pops every 30 s.

## Results (stay %)
| Version | 30 s | 60 s | 2 min | 3 min | 10 min |
|---|---|---|---|---|---|
| A live (v42) | 72 | 58 | 29 | **0** | 0 |
| B delivery wait 7.3 → 3 s | 75 | 61 | 28 | 0 | 0 |
| C + shop pad closer (62 → 20 studs) | 75 | 59 | 23 | 0 | 0 |
| D + Storm on the phone | 74 | 58 | 23 | 0 | 0 |
| E + repeat jobs, new bot every 25 s | 74 | 58 | 29 | 5 | 0 |
| F + rain charge 12 → 3 min | 74 | 58 | 28 | 5 | 0 |
| G repeat jobs as a queue (next bot already waiting) | 74 | 58 | 35 | 33 | 33 |
| H + clearer cues on fit battery, wheel ticket, fit wheel, trim | 81 | 68 | 37 | 35 | 35 |
| **I + Storm shuttle 12 → 6 s** | **83** | **69** | **49** | **49** | **49** |

Patience 7 s / 16 s for I: 23% / 71% at 10 min (live: 0% / 0%).

## What it says
1. **The game runs out at about 2 minutes.** In the live game, nobody is left at 3 minutes. After the rain kit there's nothing to do. This is the biggest problem.
2. **A repeat job only works as a queue.** If a new bot arrives every 25 s, kids still leave during the gap. If the next broken bot is already waiting, a third of kids stay for 10 minutes.
3. **Early confusion costs about 10%.** Fitting the battery and the wheel, the wheel ticket and the trim are the steps where kids stand there not knowing what to do. A ghost outline where the part goes, and a ticket that's obviously a job, fix this.
4. **Long watching hurts.** The two 12 s Storm shuttles are the top quit place once the content gap is fixed. The 7.3 s drive-off and the long shop walk matter less.
5. Fixes that changed little: the closer shop pad and Storm on the phone (it helps reading, not time). A shorter charge does nothing without something to do meanwhile.

## Next build (in order)
1. A repair queue: broken bots line up at the door with a different broken part each time, so the next one is always waiting. This is the core loop that was missing.
2. Something to save for while repairing: the shop computer (parts website, hire a builder) from the owner's idea.
3. Ghost-outline cues on the 4 confusing steps.
4. Storm shuttle 12 → 6 s.
