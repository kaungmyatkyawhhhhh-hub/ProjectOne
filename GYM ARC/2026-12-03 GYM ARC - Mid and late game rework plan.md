---
date: 2026-12-03
tags: [gymarc, plan, midgame, lategame]
status: A-D built 3 Dec (Studio, not published), E designed
---
# GYM ARC: mid and late game rework (plan, 3 Dec 2026)

Back to [[00 GYM ARC Home]]. Owner, 3 Dec: "the start of game feel reworked but the early-mid game and mid game and late game doesnt feel reworked and still feel bad like old version." Autopilot: build without asking.

Built on: [[2026-11-30 GYM ARC - Late game and competition - design (TOTAL, ranks, MAX OUT, duels, lift-off)]] (step 1 TOTAL + ranks built 30 Nov), [[2026-11-30 GYM ARC - Late game map from code]], [[2026-11-26 GYM ARC - Long sessions even for impatient kids (minutes 10-60)]], [[2026-10-29 GYM ARC Why players stop grinding - research]], [[2026-10-29 GYM ARC Every decision - the whole game]].

## What is wrong after minute 10 (from the notes and the code)
| # | Problem | Phase | Source |
|---|---|---|---|
| 1 | Every step is the same rep loop: you can't pick a weight, can't fail; the Gem Mine's weights are all open on entry | mid + late | late game map |
| 2 | Growth Spurt 6 -> Alter 1 cliff: ~129 min after 5-min spurts, no bridge chosen | early-mid | Early Growth Spurts note (5 Nov) |
| 3 | Alters 2-15 = a skin + 15% EXP; only Alter 2 (Strongman), 8 (Golden Era), 15 (Hall of Fame) add something new | mid | Master plan ("13-alter desert") |
| 4 | No competition; the public number reset (fixed 30 Nov by the TOTAL); MAX OUT / duels / lift-off not built | late | late game design |
| 5 | Event rewards don't scale (a posing win = a few reps of coins) | mid + late | late game map |
| 6 | Minutes 10-60 helpers thin (Protein Drop / AFK chair cut 27 Nov) | early-mid | Phase 2f note |
| 7 | Mid-game coin hole, evolutions at 81 copies | mid | Systems review |
| 8 | Strength is never USED or seen | all | Why players stop grinding |

## The plan (build order)
| Step | What | Fixes | State |
|---|---|---|---|
| A | **MAX OUT** at every squat / bench / deadlift rack: pick ANY weight, 5 taps in rhythm (a ring closes), your muscles set what's possible, perfect timing adds up to 15%, you can FAIL (red, shake, everyone near sees it). A good lift is a record that goes straight into the TOTAL and the rank. | 1, 4, 8 | **built 3 Dec** |
| B | **Alter 1 bridge:** Alter 1's goal cut so it lands ~20-25 min after Growth Spurt 6, not ~129 | 2 | **built 3 Dec** |
| C | **Something new every alter (2-15):** each alter raises your MAX OUT power and names a new MAX OUT target ("ALTER 5: try 700 lb on SQUAT") on the alter card; a rank-up is the reward you chase between alters | 3, 5 | **built 3 Dec** (as MAX OUT power, see below) |
| D | **LIFT-OFF** every 10 min, 60 s, the whole server, one lift: everyone near a rack does a MAX OUT, podium by raw weight inside rank classes, a crown until the next one, a countdown chip | 4, 5 | **built 3 Dec** (one podium, no bots / classes yet) |
| E | **DUELS** (tap a player, both max out the same lift) | 4 | after D |

Kept from the design: no Robux can buy or skip a rank; after GYM GOD a numbered star counter; a sound on a good tap and a bonk on a fail.

## How it's judged
- MAX OUT attempts per session and the fail share (analytics).
- Session length past minute 20 and D1 after publishing.

## Built 3 Dec (Studio, not published)
**A. MAX OUT**
- `Config/MaxOut` (rules + self-check), `Server/MaxOutService` (RemoteFunction `Remotes.MaxOut`: Start / Finish; in Main's OPTIONAL_SERVICES), `StarterPlayerScripts/MaxOutClient`.
- On any squat / bench / deadlift rack (after the tutorial): a red MAX OUT kit button on top of the weight panel -> the MAX OUT window: the lift, your record, MAX OUT power, the weight (-100 / -10 / +10 / +100, RECORD +5 / +10 / +25%), a hint SAFE / RISKY / PERFECT TIMING ONLY / TOO HEAVY, LIFT!.
- LIFT!: 5 gold rings close on a target (0.85 s apart, first at 1.3 s); PERFECT +-0.09 s, GOOD +-0.22 s. What you can lift = the lift's best machine ladder at your main muscle's level (walking on past the top), x MAX OUT power, +15% at all-PERFECT.
- Success: `data.maxOut[lift]` (never lower) -> `LiftRanks.Bests` counts it -> TOTAL / rank (LiftRankService.Refresh: the rank-up moment plays). Fail: red flash, camera shake, bonk. Players within 90 studs get a toast either way.
- Test: squat 925 lb lifted (record 881 -> TOTAL 2,579 -> 2,623); a 5,000 lb attempt failed with perfect timing (capacity 1,105).
- shortcut: tap times come from the client (a cheat only reaches the +15% timing bonus).

**B. Alter 1 bridge:** `Alters.Goals[1]` 218 -> 100 (Growth Spurt 6 -> Alter 1 ~30 min instead of ~129; Alter 2 ~2 min longer).

**C. Something new every alter:** MAX OUT power +2% per alter reached, +5% per Hall of Fame star (`MaxOut.Power`); the alter popup says "x.. GAINS · +2% MAX OUT"; the MAX OUT window shows the total power.

**D. LIFT-OFF:** every 10 min (first 150 s after a server starts), 45 s warning + 60 s live, the lifts take turns (squat, bench, deadlift). Right-column card `LiftOffTracker` (added to `RightColumn.Allowed`) with the countdown; a call when it starts; podium toast at the end; top 3 get 5,000 / 2,500 / 1,000 coins, the winner the `LiftOffCrown` attribute until the next round. Studio: Workspace attribute `FastLiftOff` = every 90 s. Test: won with 900 lb, +5,000 coins, crown set.
- shortcut: one podium for the server, no bots and no rank classes yet; the crown is an attribute only (no overhead crown drawn yet).

Not done: E (duels); an overhead crown for the LIFT-OFF winner; a phone-size check of the MAX OUT window; a 2-player test (others' toasts).

## Next phase (proposal, 4 Dec): what A-D did not fix yet
Owner, 4 Dec: "ok now how do we revamp mid gameplay, late gameplay". Problems still open from the table above: #3 (alters 2-15 = a skin), #5 (event rewards don't scale), #6 (minutes 10-60 helpers thin), #7 (mid coin hole, evolutions at 81 copies), plus E (duels).

| # | What | Phase | Fixes | Size |
|---|---|---|---|---|
| M1 | **Gym leaders:** each gym (Starter, Pro, Powerlifting, Strongman, Gem Mine, Golden Era) has a leader NPC with a MAX OUT number to beat; beating them is the gym's "boss", a title, a coin pile, and the next gym's key (with the spurt count). Uses MAX OUT + the story NPCs | mid | 1, 3, 8 | medium |
| M2 | **Rewards scale with you:** posing / arm wrestling / LIFT-OFF / quests pay in "minutes of your own coin rate", not flat numbers | mid + late | 5 | small |
| M3 | **Coin sink fix:** evolution copies 81 -> ~27, and one mid-game coin goal on the Progression Road | mid | 7 | small |
| L1 | **Duels** (step E, designed) | late | 4 | medium |
| L2 | **Every alter unlocks a new lift:** Alter 2 atlas stone, 4 log press, 6 yoke, 8 deadlift from blocks, 10 tire flip ... each with its own MAX OUT record and rank line | late | 3, 8 | medium |
| L3 | **Weekly records:** a weekly board per lift + a weekly champion crown; resets Monday | late | 4 | small |

Order proposed: after the Christmas launch (5 Dec), one per week: M2 + M3 (small, safe) -> L1 duels -> M1 gym leaders -> L2 alter lifts -> L3 weekly. Check each with the kid focus group / debate kids method before building (Brain).

### Simplified (owner, 4 Dec: "simple is better than complex btw")
Keep only the simple pieces; the bigger systems wait until data says they're needed.
1. **Rewards grow with you** (M2): every event pays minutes of your own coin rate. No new UI.
2. **Cheaper evolutions** (M3): 81 copies -> 27. One number.
3. **Weekly record board** (L3): one board per lift, a crown for the week's best, resets Monday. Reuses MAX OUT + the wall boards.
4. **Duels** (L1), only if 1-3 don't move session length.
Dropped for now: gym leaders (M1) and a new lift every alter (L2): too many new rules and screens.
