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

## v55 run (14 Dec, after first job + phone + helper/turbo)
Sim fix: the computer versions never started the rain-kit charge timer. Fixed, and v52 re-run with the fix.

Share still playing (3,000 kids each):

| Patience | Version | 60 s | 3 min | 10 min |
|---|---|---|---|---|
| 11 s | v52 | 57% | 29% | 29% |
| 11 s | v55 (first job + phone) | 59% | 39% | 39% |
| 11 s | v55 + helper/turbo + rivals | 60% | 39% | 39% |
| 7 s | v52 → v55 | 30% → 31% | 11% → 15% | 11% → 15% |
| 16 s | v52 → v55 | 78% → 81% | 52% → 66% | 52% → 66% |

Where kids quit now (11 s): open wheel job 5.7%, pick battery 5.3%, fit wheel 4.4%, watch builder 4.4%, trim 3.6%, test lift 3.5%, walk to computer 3.4%, send 3.1%.

**Tired-kid test** (rewards wear off 4x faster, a repeat fix is only a small step): nobody is left at 10 min in any version. Helper ($900) and turbo ($1,800) come too rarely to matter. Sweep of "something new every $X earned": $600 = no change, $300 = small, $150 = 7% at 10 min, **$100 (about every 3 fixes) = 20%** (16 s kids: 44%).

**Blind noob walk-through (on-screen text only):**
1. Phone rings, "Dispatch is calling…", green Answer: clear. Medicine/TV pictures with one line each: clear.
2. "Fix bots: $700 to go": a noob doesn't know what the $700 is for. Fixed to "Helper bot: $700 to go".
3. "Gearhead Garage is $3000 ahead": reads like a fact, not a goal. Fixed to "Beat Gearhead Garage: $3000 more".
4. BotMart "Helper bot · Fixes bots while you're busy": clear. "Turbo routes · Bot A and Bot B pay double": a noob may not know Bot A/B by name (they saw "LOCAL" and "RAIN" signs). Left for the art pass.

**What it says:** the first job and phone fixes are worth +10 points at 10 min. The next gain is not one more big item but many small new things: a new unlock about every 3 fixes (new part type, a new bot look, a new tool, a cosmetic for the shop).

## v57 run (14 Dec): a new customer every 3 fixes
Built: 12 customer kinds (Pizza, Ice cream, Police, Mail, Farm, Taxi, Party, Chef, Fire, Music, Rocket, King bot). Every 3 fixes, one unlocks, a "NEW CUSTOMER: Pizza bot!" pop shows, and that bot joins the line next.

| Kids | Patience | v55 at 5 / 10 min | v57 at 5 / 10 min |
|---|---|---|---|
| Normal | 11 s | 39% / 39% | 39% / 39% (no change) |
| Tired | 11 s | 17% / 0% | 22% / 1% |
| Tired | 16 s | 40% / 4% | 45% / 7% |

Size and spacing check (tired kids, 16 s, at 10 min):
- Pop every 3 fixes: 7%.
- Pop every 2 fixes: 10%.
- A big moment every 3 fixes: 15%.
- A big moment every 2 fixes: 26%.

**What it says:** the unlocks help kids who get bored of repeats (+5 points at 5 min) but don't change the normal case. Normal kids who reach the queue already stay. The earlier "$100 = 20%" sweep counted each unlock as a big moment, and a pop alone is smaller. The biggest lever is still the first 3 minutes: the wheel job, picking the battery, fitting the wheel.

## v58 run (14 Dec): the early quit spots
Changes:
1. The wheel job opens by itself 1.5 s after the first payout (no ticket click).
2. The goal reads "Dead battery! Grab the new one" (was "Swap it").
3. The builder takes 3.7 s instead of 7.5 s.
4. Dock: the goal says "Move the dot onto the target", and the arrow points only at the button that helps.
5. The wheel slot outline was already in v55; the sim had it wrong.

| Patience | v57 at 60 s / 3 min / 10 min | v58 |
|---|---|---|
| 7 s | 32% / 15% / 15% | 44% / 18% / 18% |
| 11 s | 60% / 41% / 41% | 66% / 45% / 45% |
| 16 s | 82% / 66% / 66% | 86% / 71% / 71% |

Quit spots now (11 s): walk to the computer 5.1%, test lift 3.9%, delivery wait 3.8%, wet trial 3.4%, pick battery 3.4%.

## v59 run (14 Dec): computer moved closer
The desk moved from the far left wall to the front-right corner, by the fleet signs.

Walks:
- Wheel job → computer: 27 → 14 studs.
- Wet slope → computer: 24 → 5 studs.
- Repair line → computer: 41 → 21 studs.
- Computer → delivery pad: 9 → 20 studs. The pad was not moved because it is also the old walk-on "SMALL SHOP $450" pad; next to the computer, kids would step on it and skip the builder.

Sim: almost no change (11 s: 66% → 68% at 60 s, 45% at 10 min). Each walk saves about 1 s. Kids quit at "walk to computer" because of where it falls in the run (patience runs out around then) and not knowing what the computer is, not because of the distance.

**Note (owner, 14 Dec): Build an AI averages 90 min sessions.** This sim can't explain that. It only has kids who quit when bored, and kids who leave the game running don't exist in it. Build an AI's training keeps going while you're away, the room monitor counts down, and every run ends in a test, a grade and a rank. So kids leave it running and come back, and all of that counts as session time. Fix a Bot has no long timer worth leaving the game open for.
