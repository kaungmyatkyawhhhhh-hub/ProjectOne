---
tags: [gymarc, plan, core-loop]
date: 2026-12-04
status: building
---
# Reps less repetitive: the POWER RING

Owner (4 Dec): "the reps get repetitive and thats the reason i dont play my own game of boredom."

## What a rep is today (read from the live code)
- Reps run on their own slowly; tapping anywhere makes them faster and fills the PUMP bar (full + tap = PUMPED, x2 for 8 s).
- 1 in 12 reps is a random BIG REP (CRITICAL, x3).
- Every 10 reps a "Set done" line (client only, `FEEL.SetSize = 10`).
- From Growth Spurt 2, a set or two empties stamina, then **10 s of nothing** (RECOVERING) every ~20-25 reps.
- So the only input is mashing, the only surprise is random, and there is a dead wait every minute. Nothing the player does well is ever rewarded.

## The fix: one small skill moment, used in two places
Reference: Silver's Gym's out-of-stamina ring ("CLICK WHEN THE RING IS ON THE CIRCLE'S EDGE", vault: Rivals study 30 Nov). Simple, readable on a phone, no text to read.

**The ring:** a ring shrinks onto the REP button's circle (about 1.1 s). Tap (anywhere, Space, gamepad A) when it touches the edge.
- PERFECT (tight window) = gold flash, "PERFECT!", crowd "ooh", chalk puff.
- GOOD (wider window) = white "GOOD".
- Miss / no tap = nothing lost. Nobody is ever punished (same rule as the PUMP bar).

**1. LAST REP of every set (every 10th rep):** the ring shows on the set's last rep.
- PERFECT = that rep counts x3 (like a BIG REP), GOOD = x1.5.
- PERFECT sets in a row build a chain: "PERFECT x2", "x3"... with a rising pitch; the chain is only a show, no extra multiplier (keeps the economy safe).
- Average gain change if a player hits every PERFECT: about +20% (1 rep in 10 at x3). Typical players hit about half: ~+10%. Coins are untouched.

**2. SECOND WIND while recovering (out of stamina):** instead of a 10 s wait, up to 3 rings in a row.
- Each PERFECT refills 35% stamina, GOOD 20%. Three PERFECTs = back lifting in ~4 s.
- Not tapping = the normal 10 s refill, as today.

## Rules
- Server decides the reward: it counts reps per session (10th rep = the set's last rep) and recovery state; a ring result is accepted at most once per set / 3 times per recovery, and only within the ring's time window. Client-claimed PERFECT is the only trust point and its worst case equals a BIG REP every 10 reps.
- Off in the tutorial (the tutorial already has its own pacing) and on the treadmill and Strongman stations.
- Auto Rep / AUTO TRAIN: no ring (auto lifting stays hands-free; the ring is for people tapping).
- One prompt at a time: the ring lives on the REP button, it never adds a popup.
- Built as a new helper module (MachineClient is at the 200-local limit).

## After launch, if the ring works (check `PowerRing` analytics: hit rate, sets per session)
- Set types that rotate (SPEED SET / HEAVY SET) as the next layer. Not now: simple first.

## Owner's two observations from other gym games (4 Dec, same day)
> "in other games ... they have a plate system where u can add plates and its flexible like irl. and in another game, they have a system like ours but they dont have limit and the better gym, the more gains"

### 1. Better gym = more gains: DONE (4 Dec, Studio)
The old steps were too small to feel (Pro +10%, Powerlifting +20%). Now one clear number per gym, every rep:

| Gym | Opens | Was | Now |
|---|---|---|---|
| Starter / Beach | start / Spurt 1 | x1 | x1 |
| Pro | Growth Spurt 3 | x1.1 | **x1.25** |
| Powerlifting | Growth Spurt 5 | x1.2 | **x1.5** |
| Golden Era | Alter 8 | x1.44 | **x2** |
| Gem Mine | Alter 15 | x1.56 | **x2.5** |

Members (+10%) and VIP (+25%) stay on top as before. Where: Config/Machines.GymGains, Config/GoldenEra.Gains, Config/GemMine.Gains; texts in GoldenEraClient, GemMineClient, Config/Guides. Backups: ServerStorage.GymGains_Before4Dec.
Why these and not bigger: the Pro step lands right on the Growth Spurt 2-4 quit point; the late gyms roughly x1.4-1.6 faster than before, not x2+, so alters don't fly by.
Next small step (not done): show the gym's "x1.5 GAINS" on the machine HUD and at each gym door, so players feel it.

### 2. Load your own plates (flexible, like real life): AFTER the Christmas launch
Today a machine has a fixed ladder of ~100 weights; + / - steps through it and each step needs a muscle level (and the forged plate tiers).
The idea: the weight picker becomes a plate rack. Tap 45 / 25 / 10 / 5 to add a pair, tap a plate on the bar to take it off. **No hard limit:** your muscle level sets your WORKING MAX.
- Up to the working max: normal reps, more weight = more gains (as now).
- Above it: reps grind slower; past ~120% it fails, which is MAX OUT's job.
- The forged plate tiers (Bronze ... Diamond) become the plates you can put on the rack.
Why later: it rewrites the weight ladder that saves, plate tiers, MAX OUT, lift ranks and quests all read. That's 1-2 days of work plus a save migration, too risky the day before launch. First build after the launch week, with a kid-sim pass on the picker.

## DECISION (owner, 4 Dec evening): build it NOW, before the launch
Owner: "we have to change now because im spending 200 usd on ads". Owner asked for an opinion; Claude picked "plate racking + gym boosts, no hard cap", building it in two steps, and the owner chose to build it now instead of after the launch.
Built on top of the existing weight ladder, so **no save migration** (`progress.selected` stays a tier index).

### A. No hard cap: the working max and the zones
- **Working max** = today's `Machines.UsableTier` (muscle level + owned plate tiers). Nothing about how levels grow changes.
- A player may select heavier tiers, up to the last tier whose weight is ≤ 130% of the working max's weight (and still only plate tiers they own).

| Zone | Weight vs working max | Reps | Gains per rep | Fail |
|---|---|---|---|---|
| GREEN "GOOD WEIGHT" | ≤ 100% | normal | that tier's | never |
| ORANGE "HEAVY" | ≤ 115% | x1.3 slower (a grind) | that tier's (more) | never |
| RED "TOO HEAVY?" | ≤ 130% | x1.6 slower | that tier's | 1 in 3 reps fails: 30% of the gains, a struggle + bar dip, no stamina back |
| locked | > 130% | - | - | "MAX OUT it first" |

- Net effect per second: ORANGE about +10%, RED about break-even. The best spot is just over your max. That's the skill.
- Server decides everything (clamps `selected`, rolls the fail, applies the slowdown); the client only shows it.

### B. The plate rack (the weight card)
- The weight card gets a row of plate buttons, 45 / 25 / 10 / 5 (a pair each tap), plus "−" to take the last pair off and a "LOAD BEST" button (= the working max).
- A tap moves the target weight; the selection snaps to the heaviest ladder tier ≤ the target. The bar's plates already draw from the tier (existing code).
- The card shows the zone colour and word (GOOD WEIGHT / HEAVY / TOO HEAVY?) and the working max ("YOUR MAX 627 LB").
- Only existing kit components (Theme.Button, card / pill styles). Phone size checked.

### C. Gym boosts: already done (table above)

### Plate rack references (owner pointed to them, 4 Dec)
- `Research/Popular games study 2026-11-29/01 Gym League/training.png`: plate card grid (plate picture, weight, − count +), the total weight big, a Recommended box, green Auto Load, red Remove Weights. **The main model.**
- `.../04 Gym Monster/plates_unlocked.png`, `squats.png`: one row of plate cards, locked plates dark with a padlock, the total + Recommended above.
- `.../05 Silvers Gym/workout_start.png`: "5 LB = ABOUT 3 REPS", "RECOMMENDED 0 LB · 8-12 REPS".
Ours: the same layout in our kit. LOAD BEST = Auto Load, CLEAR = Remove Weights; forged plate tiers locked until forged (tap = Plate Forge).

## Real-tap test (4 Dec, Studio, real mouse clicks on REP)
| What | Result |
|---|---|
| Set ring, tap at 1.10 s | PERFECT!, server got "PERFECT" for rep 200 |
| Taps at 1.22-1.26 s | GOOD (x3), server got "GOOD" |
| Taps at 0.43-0.92 s, or none | MISS, server got "MISS" (no bonus) |
| Taps in the first 0.2 s | ignored (Grace), as designed |
| SECOND WIND (stamina empty) | "SECOND WIND" + 3 rings, 3 results reached the server |

**Found:** a player who keeps tapping (most kids) hits the ring at 0.4-0.8 s: an early MISS that showed nothing, so nobody learns to wait. SECOND WIND lost all 3 rings in ~2 s that way.
**Fixed:** a tapped miss says **EARLY** / **LATE** in quiet grey beside REP (picture: `Art/powerring_4dec/13_early_word_on_miss.jpg`); after a SECOND WIND miss the next ring waits 0.6 s more (`WindMissPause`). Re-tested with real taps: EARLY shows, the wind rings are ~1.5 s apart, 0 errors.
**Notes:** UNBREAKABLE talent owners never get SECOND WIND (their reps go on at 0 stamina: correct). On PC, Space gets you off the machine (by design), so the ring is tapped with the mouse; the header line "Space taps" above is wrong for PC.
**Still untested:** a real phone (touch), a controller.
