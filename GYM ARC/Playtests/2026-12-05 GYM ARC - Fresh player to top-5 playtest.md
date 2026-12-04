---
tags: [gymarc, playtest]
date: 2026-12-05
---
# GYM ARC: playtest from a fresh player to a top-5 player (5 Dec, Studio)

Owner: "test the game from a fresh player to a maxed out top 5 leaderboard player. change/remove/add things that are needed", then "test everything in detail too, because even the smallest details are the things players might see or not like".

How: Studio Play with test attributes. FreshPlayer for the start. Then TestExisting + TestHallOfFame + TestStars 12 + admin `best` / `alter 25` for the top player (201M EXP, alter 15, ★12). Every fix was re-run in Play; 0 script errors at the end. All test attributes are cleared.

## Fresh player (earlier the same day; details in [[Decisions]])
Fixed:
- the tutorial uses the plate rack;
- the loose re-rack plates and the intro barbell use the new plates;
- machine signs hide in cutscenes;
- the crunch-bench plate no longer sinks into the floor;
- the starter card no longer shows next to READY TO GROW;
- a trainer reveal no longer stamps over GROW;
- Benny's prompt no longer fires through GROW;
- Benny's camera works at a big body size;
- the roll's landing shot no longer goes through Dex's desk;
- smaller toasts, glossy plates, one intro subtitle.

## Top player: what was wrong, what changed
| Seen | Fix |
|---|---|
| A hard dark rounded box behind every window (the shade faded only left-right) ![[2026-12-05 fresh to top-5/01_before_hard_shade_box.jpg]] | The Kit shade is a CanvasGroup that fades on all 4 sides ![[2026-12-05 fresh to top-5/02_after_soft_shade.jpg]] |
| STARTER PACK card beside the CHRISTMAS window; beside the RUNWAY invite; DAILY claim + STARTER PACK + Coach Dex all at once ![[2026-12-05 fresh to top-5/03_before_three_cards_at_once.jpg]] | An open Kit window counts as a moment (`UIBus.MomentOn`); the starter card also waits for any top card (`TopBusy`) and for Dex talking |
| The off-screen goal arrow floated beside an open window | Hidden during any moment (`GuidePath`) |
| SKATE button beside open windows | Hidden during any moment (`SkateClient`) |
| The HALL OF FAME AGENCY window opened under Dex's tour line ![[2026-12-05 fresh to top-5/05_before_dex_box_over_window.jpg]] | Dex talking in a tour is a moment: automatic popups wait for the tap |
| **Bug:** blurred, dimmed screen with no window (the window was a 0.01-scale dot) ![[2026-12-05 fresh to top-5/06_bug_blur_no_window.jpg]] | The loading-screen prewarm shrank each window's own UIScale to 0.01 and checked `== 0.01` to restore it. A UIScale is a float, so the check never matched. Now: `< 0.05`, one prewarm pass at a time, and every window resets a shrunk root when it opens |
| "Strongest lifters" muscle wall behind Coach Dex: #1 and #2 showed "0 exp" above #3 with 2.7B; tiny text; the COACH DEX sign and a lamp covered it ![[2026-12-05 fresh to top-5/04_stale_muscle_wall_behind_dex.jpg]] | Retired to `ServerStorage.Retired`: its spurts*10000 + level score broke once groups counted EXP. The server no longer writes 6 store keys per player for it |
| Weight card said "Tier 2/12" | "WEIGHT 2/12" |
| LIFT-OFF card + call right after the tutorial | No LIFT-OFF card or calls in the tutorial or Chapter 1 |
| Crunch-bench plate (re-check) | On the floor ![[2026-12-05 fresh to top-5/07_crunch_plate_on_floor.jpg]] |

## Checked and fine
- TOP LIFTERS panel.
- Most Reps and Arm Wrestling boards (live names).
- Hall of Fame board (#1 276T EXP · ALTER 25 ★208).
- Trainer roll card.
- The window shade after the fix.

## Left as they are
- **"TINY" on a 201M-EXP test player:** the lift rank is best squat + bench + deadlift, and the admin-made player never lifted. Real top players have a high rank.
- **The see-through golden figure near the camera:** your own follower trainer, faded because it is close to the camera (on purpose).
- **"MEMBERS GYM" faint text on the loading screen:** a world sign seen through the see-through loading screen.
- **Popups chaining at join for a high player** (NEW: ALTERS 16-20, then AGENCY): they queue one at a time. Worth thinning after launch.

## Not checked
- A real phone.
- Two players.
- The posing court, Star Track and arm wrestling at the top level in this run (arm wrestling was won earlier the same day).
