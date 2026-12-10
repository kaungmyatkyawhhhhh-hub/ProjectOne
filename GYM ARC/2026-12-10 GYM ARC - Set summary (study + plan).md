---
date: 2026-12-10
type: study + plan
game: GYM ARC
status: patch ready offline (lock chain #2, after loading-screen)
---
# SET SUMMARY: study + the smallest version

Owner-approved (via the founder): a small card after each finished set with the reps, the gains, and a NEW PR line only if there was one.
- Kit only, at most 3 lines, about 2 s then a fade.
- Through the moment gate: never on a PR attempt, flex, Growth Spurt or popup.
- Off in the tutorial. Under Auto Train, a tiny version.

## 1. Study: how other gym games show the end of a set
These come from our own play sessions (`Research/2026-12-09 Gym games played - HUD, reps, bodies, store, rebirth.md`, `2026-11-30 GYM ARC - Rivals study`).

| Game | End of set | What to take |
|---|---|---|
| Power Lifters | a set summary **when you leave the machine**: "+2.0 Strength · 4 reps · Biceps +2.0"; the PR has its own "NEW PR REACHED! Incline Bench · 20KG" toast | gains first, reps second, the PR apart from it |
| Silver's Gym | red "OUT OF STAMINA · 2 REPS", then a green "PUMPED · TRICEPS · CHEST · SHOULDERS"; the worked muscles flash on the body | one short line, the body shows the rest |
| Winter Arc | "LATS GROWING +0.69 cm" per rep, the PR attempt with a mash bar | real units (cm) read as growth |
| Gym Star / Gym League | nothing at set end: the numbers live on the HUD | a summary is optional juice, not a must |
| **GYM ARC (live)** | every 10 reps: the line "+12 CHEST · +1 CM TALLER" beside REP, rising and fading in 1.5 s, + a sting (80%), chalk + steam puff, sometimes the trainer's "Great set!" | already the right content, but too quick to read |

**Takeaway:** no game puts a big card in the middle at the end of a set. They use one short line or a small corner summary, with gains first. So we keep our spot and upgrade the line we already have, rather than adding a new piece.

## 2. The kid sim on the set flow (`Calc/setsummary_kidsim.py`, 20,000 set ends)
It models everything that can fire at a set end:
- the set line, the sting, steam and chalk, the trainer's cheer;
- the PR banner and the NEW PR word, a perfect-rep pop;
- a PR attempt, a grow or roll card.

| Version | Overload s per 100 set ends | Kids who read the gains | PR shown twice per 100 sets | Piece on top of a moment per 100 sets |
|---|---|---|---|---|
| V0 live line (1.5 s) | 4.3 | **14%** | 0 | 8 |
| V1 naive card: "SET DONE · 10 REPS" first, 3 lines, 2 s, always | **12.3** | 0% | **12.8** | 8 |
| **V2 smallest** (below) | **3.6** | **89%** | 0.4 | **0** |

**Why V1 fails:**
- A title line read first eats the 2 s.
- The PR line repeats the PR banner's value.
- It stacks on moments.

**Why V2 works:**
- The gains line comes first, big, and is 2 words.
- It shows 2.4 s plus a fade.
- It appears only when the gate is free, and it holds the gate while it shows.

The PR line shows on only 29% of PR sets: the banner already said it the other times.

## 3. What's built (patch `Research/daily_quests_2026-12-10/patch_setsummary_v1.lua`, MachineClient only)
- **Same spot as the old line:** left of REP, never on a button.
- **The card:** the kit's `hud_box` panel (Theme.Panel, like the daily streak card), 176 px wide.
  - "+12 CHEST": Chunky 18.
  - "10 REPS · +1 CM TALLER": Strong 11, muted.
  - "NEW PR! 135 LB": gold kit text, only when this set had a PR and the PR banner is NOT on screen.
  - No pills, no code-drawn plates.
- **Timing:**
  - it shows 0.35 s after the set's last rep, so the last rep's PR answer from the server can arrive;
  - it holds 2.4 s, then fades in 0.7 s;
  - a new set's card replaces the old one.
- **The gate:**
  - it shows only if `UIBus.MomentFree("SetSummary", true)`, then holds the gate with `UIBus.TakeMoment("SetSummary")`;
  - otherwise nothing is added: the moment that blocks it is the bigger news.
- **Tutorial and Auto Train (AutoLiftOn or the trial):** the old one line, unchanged.
- **No new top-level local:** MachineClient is at 199 of 200. It uses `POPUP.SetSummary`, `current.setPR`, and a reset in the new-set block.

Not Play-tested (owner rule). **Owner should test:**
- finish a set of 10 on a bench: the small card with "+N CHEST" and "10 REPS" for about 2 s, beside REP;
- a PR set while the PR banner is up: no PR line on the card;
- Auto Train: still the one line.
