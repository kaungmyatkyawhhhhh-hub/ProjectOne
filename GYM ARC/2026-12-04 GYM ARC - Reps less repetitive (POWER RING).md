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
