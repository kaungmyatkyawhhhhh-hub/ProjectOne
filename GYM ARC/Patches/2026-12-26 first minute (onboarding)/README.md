---
tags: [gymarc, onboarding]
status: offline, nothing in the game, never seen in Play
---
# First minute: how the parts fit together (onboarding leads)

Owner, 26 Dec: "Yes, build it". Plan: `Progress/2026-12-25 New first minute (design).md`. **v5026 is published. The place stays equal to it, nothing of this goes in, until the owner has done the phone check and the friend check and the coordinator says go.**
If this page and a part's own README disagree, this page counts.

| File | What |
|---|---|
| `FirstMinuteFlow.luau` | The order of the steps and where a player comes back. No screen, no saving |
| `FirstMinuteCore.luau` | The server's rules, one tick 5 times a second. The client only says "my scene is over"; growing, reps, winning and buying are read from the save |
| `FirstMinuteServer.server.luau` | Wires the rules to the game: seat, money's `FirstNed` race, POWER BAR, `FirstButtons`, saving, `Analytics.FirstStep` |
| `FirstMinuteClient.client.luau` | Shows each step with the modules of lifting, menus and auras. Ned's laughing scene is in here |
| `order_edits.luau` | 18 small edits: the old goal pill and old GROW buttons away in the first minute; Ned before the shop, `Onboarding.NedFirst = true`, the old tutorial, "+EXP", "x5!", daily gift and Favorite window quiet in the first minute; Growth Spurt 1 can't be tapped away in its first 4 s, for everybody while bodies' switch `FirstGrowth` is on; no "You grew! Muscle tier" while the body stays the same |
| `all_in_one.luau`, `gen_all.py` | **The way it goes in (26 Dec): all six parts in one go.** `python gen_all.py <folder>` makes the pieces to paste; `shared.FMrun("dry" / "apply" / "undo")`, all or nothing. Also changes the child `Round2` where a script has one |
| `install.luau` (made by `gen_install.py`) | `dry`, `apply`, `undo`, all or nothing. Goes in LAST. The first 10 edits fit v5027's live text (dry run, 26 Dec); the last two only fit copies (`test_fit.luau`) |
| `test.luau`, `test_server.luau`, `test_client.luau` | 62, 51 and 29 checks (`lune run`): the order, the server's rules, and the client script in a fake game (taps alive? a button or arrow there?). Planted faults are caught |

## The steps
| Step | The child | Starts it | Goes on when |
|---|---|---|---|
| Bench | lies at the loaded bar, 10 reps | server puts the player on the bench | server counts rep 10 |
| Ready | GROW! | `First.Grow` | tap |
| Grow | stands up, grows | off the machine, then `GrowthFX.Play({ first = true })` | server says size 1 |
| Ned | points and laughs | on the bench again, `First.Hold(1)` | scene over (6 s at most) |
| Race | 8 reps | `FirstNed.Start` (server), then `FirstRace.Start(bench)` | money's server counted 8 reps |
| Walk (only when no bench beside is free) | arrow to the real Ned, F = he loses | as today, with the old win card | the win |
| Coins | coins fly in | `FX.NedLoses` into the real counter (`UIBus.CoinPill`), with the coins money really paid | counted (7 s at most) |
| Shop | one card: the POWER BAR | `First.Card` | bought, two reps, or 30 s |

Walks off: the step stays. Leaves the game: comes back at the same step. **Never the shop before Ned's coins:** a new player owns 0 coins (the 1,000 we saw is the group gift), so without Ned's 1,000 the POWER BAR can't be paid.
**An old save never gets the new start**, also one that never grew but has lifted (26 Dec, the coordinator's rule: for old saves only the body size changes). Before, it would have gotten the 10-rep bar.

## Decided
1. **Switch names.** Server sets `FirstMinute` (true / nil) and saves `FirstButtons`; client sets `FirstMinutePause`. Nobody else writes them.
2. **One owner for taps: lifting.** It has the keys (Space, E, A), the finger, the click and the one kept tap. Menus' LIFT only calls `FirstLift.Lift()`. `First.Busy` is not used, or two taps would be kept. Menus' own keys stay only for GROW.
3. **One green glow: menus.** `First.Good` follows lifting's attribute `FirstMinuteGlow`. `FirstLift.BindButton` is not used.
4. **On the machine only STOP stays** (small, top right as today): a child must always be able to get off. Weight, stamina, Auto, fire % and CHANGE are hidden by lifting, their screen.
4b. **The STOP** is one small button on every device, PC too (coordinator, 26 Dec; lifting has built it).
5. **Coins and the race are money's** (`Server.FirstNed`, `FirstReps`, `UIBus.CoinPill`): drawn only with what the server really paid, first at Ned. Rep 1 shows no coins.
6. **Voice:** "ONE!" and Ned's laugh are computer voices of ours that are already uploaded (lifting found them). Nobody has listened to them yet.
7. **First growth = idea 1** (owner, 26 Dec): size 6 at once, 5'4", for good, one moment. The new body comes on at the growth, BEFORE is size 0, no height in any text. Bodies builds it, for all players, so the 50/50 test compares only the new minute. **The first minute waits for it.**
8. **Who gets it: money's `Config.FirstMinute`** (`Fresh`, `Is`) and one number on Creator Hub, `FirstMinute_Share`. My own split is taken out, two splits would have disagreed.
9. **Ned's face in the fight bar** is allowed as one picture, head and collar only (owner, 26 Dec). Menus decides after the first Play.
10. **Shop = one card, not the Store window.** The Store sells for Robux, and the first minute shows no Robux offer. The card buys the POWER BAR for coins on the spot. Nobody must buy: it goes after 30 s or after two reps, and the tutorial's arrow to Coach Dex stays.
11. **Got off = free.** The server puts a child on the bench at the start, after the growth and after a respawn, never after they got off themselves.
12. **The first minute ends by itself** when it isn't one any more: grown twice, the bar bought elsewhere, 60 reps or 10 minutes in one visit, or a phone whose script never came. In it reps cost no stamina, so it must not last.
14. **Joining (26 Dec, fresh review):** the child is put on a bench whose neighbour is free, or Ned has no place; the growth may take 22 s (was 14, close to the scene's length on a slow phone); the start spot doesn't pull anybody off a bench.
15. **Accepted:** at share 0 a never-grown player who joins in a server's first 5 s may wait up to 5 s for Configs. Going back to v5026: a child who stopped between Ned and the shop has a step number v5026 doesn't know; the calm tutorial screen stays for them. Share 0 is the better way back.
13. **A scene waits for the bar:** the server counts a rep when it begins, so GROW and YOU WIN! come when the bar is up (0.8 s at most).

## Checked
A fresh reader found 10 faults in the first version, the worst: off the bench while Ned is coming, taps dead and no arrow. All fixed, most with a check; the fixes were not read again by anyone else. Nothing has been played.

## Look at in Play
Seat after PLAY (0.6 s, the old start spot must not pull the child off again); Ned standing, pointing and laughing in the lift camera; the card while lying on the bench; steps with a slow connection; a rejoin in every step; tap wildly after GROW!: the new body must be there when the gold goes.

## Still open
| What | Who |
|---|---|
| The new first growth is written (`Patches/after Christmas/first growth`), a checker is on it. Switch `FirstGrowth` = for everybody. The gold glow must stay at least 1.9 s before the figure goes | bodies |
| SHOP, BODY, ITEMS, MORE one by one: now they all come when the minute is over (menus' `First.Pop` is ready) | onboarding, after the first Play |

## Order after the publish
One session at a time in Studio, each with its own switch off: 1. money (10-rep bar), 2. bodies (size 1), 3. lifting, 4. auras, 5. menus, 6. onboarding ties it together at a share of 0 and plays it on a phone and a PC. Before the first patch: run every patch's `dry` on the live text, the fits were made on copies of 24 Dec.
