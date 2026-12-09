---
tags: [gymarc, study, ui]
---
# On-machine HUD: right column study (9 Dec 2026, ui-polish)

Owner: "on other games, when u go on a machine, the machine UI is all on right side only". Also covers cut list #8: up to 7 bars on a phone lift view.

## Theirs (sizes as % of the screen)
| Game | Where the lift UI sits | Size | Notes |
|---|---|---|---|
| Gym League (`Popular games study 2026-11-29/01 Gym League/training.png`) | right panel: a 2x3 plate grid with − / + for each, and a column just left of it: weight, Recommended, Auto Load, Auto Train, Remove | grid 17% w × 51% h; with the column 28% w | the world blacks out, the left menu grid stays, one stamina bar bottom centre (47% w) + Stop Training under it |
| Silver's Gym (`05 Silvers Gym/lifting.png`) | right WORKOUT panel: exercise, − weight +, stamina, recommended, STOP | 18% w × 56% h; PUSH meter beside it, 6% w | pump bar bottom centre; currency / menu stay top right, above the panel |
| Power Lifters (`Gym games study 2026-12-04/07_powerlifters_plate_column.png`) | right plate column (2.5 to 25 KG) + Save Weight / reps / KG just left | 12.5% w × 51% h | the left menu stays |
| Winter Arc (note `2026-12-09 Competitor - Winter Arc`) | a side panel: +1 to +200 kg plates with minus, Reset to 10 kg, a training zone label (Endurance / Strength / Hypertrophy), bar choice + Mega Pump 9 R$ | no on-machine shot | the boost buy is ON the lift panel |
| Gym Star / Gym Monster (`02_gymstar_rep`, `04 Gym Monster/squats`) | counter-example: a plate row along the bottom | 60% w | busy, covers the body |

**Pattern:** one right-side block holds the weight, plates, stats and the stop button, at 12-18% of the width and about half the height. The centre and left stay for the body. One bar at most sits bottom centre. None of these are phone shots (all PC); on phone we have to check the right thumb ourselves.

## Ours today (on a machine)
| Piece | Where | Script |
|---|---|---|
| Plate rack (5/10/25/45 + REMOVE) | left column, 15% w × 60% h | PlateClient |
| STOP | left, bottom | MachineHud / MachineClient |
| BOOSTS row | bottom left | ActiveBoostsClient |
| NEXT: PEAK % card / GROWTH SPURT tile | top left | ProgressClient |
| Top Lifters board (when TOP is on) | top right | LeaderboardClient |
| Top tiles TOP / XMAS / PASS / DAILY / SETTINGS | top right | TopBar |
| Coins / EXP | top centre | TopBarClient |
| RECORD LIFT | right, over the card | MaxOutClient |
| Weight card (name, muscle, LB, next, LOAD BEST) | right, 40% height | MachineHud |
| AUTO REP / 2X EXP lift-boost slab | right, under the card | MachineClient |
| TALENT bar | left of PUMP (being removed by dup-systems) | ProgressClient |
| PUMP | right, over REP | MachineHud |
| REP | bottom right (thumb) | MachineHud |
| STAMINA | bottom centre | HudBottom |
| GrowthBar / BodyMap | bottom centre / side | ProgressClient |
| GO TRAIN goal button | bottom centre (off on a machine) | NextGoalClient |
| TOO HEAVY | centre, when it happens | MachineClient |

Phone 667x375: 7 bars or meters at once (growth, stamina, pump, talent, the weight card's next bar, boosts and the board).

## Design (mock, waiting for the founder's OK)
![[Art/UIPolish/machine_column_9dec/00_before_after_mock.jpg]]
- **One right column, our kit pieces only**, from top to bottom:
  - small STOP;
  - the weight card;
  - one row of 4 plates (replaces the left rack + REMOVE: tap to add, long-press or − to remove);
  - the ONE progress bar (NEXT: PEAK; the Growth Spurt tile and TALENT fold into it);
  - STAMINA (moved in from the bottom centre);
  - PUMP;
  - the lift boost / AUTO REP slab;
  - RECORD LIFT.
- **REP stays at the right thumb** (the bottom-right corner). On phone the boost slab sits left of REP, and RECORD LIFT shows only when a record is possible.
- **Left and centre are empty, so the body is the star.**
  - BOOSTS row, top tiles, Top Lifters board, GROWTH SPURT tile and NEXT card step aside (Kit.HudAside). Coins / EXP stay.
  - BodyMap is hidden on phones.
- Width: 18% of the screen on phone (153 px of 844), 18% on PC.
- Phone 844x390: the column ends at y 320, and REP sits at 326-380.

Mock files: `Art/UIPolish/machine_column_9dec/`. They are cut from real kit screenshots; the mock pieces carry some background at their edges, which the build won't have.

## v2 (owner: "so many things became compact and it look so bad"): NOTHING SHRINKS
![[Art/UIPolish/machine_column_9dec/01_v2_before_after_same_size.jpg]]
- Pieces by importance on a machine:
  1. REP;
  2. weight card;
  3. PUMP;
  4. STOP;
  5. plates (behind one tap);
  6. AUTO REP;
  7. RECORD LIFT (only when a record is possible).
- Leave the lift screen: NEXT: PEAK card, STAMINA bar, Growth Spurt tile, TALENT, boosts row, Top Lifters, top tiles, BodyMap (phone).
- Right stack at today's exact size, top to bottom: RECORD LIFT, weight card, AUTO REP, PUMP, REP (bottom-right thumb).
- STOP + PLATES (a kit Blue button, STOP's size) sit left of REP, on REP's line.
- PLATES opens today's rack (same size, same cards, REMOVE kept) left of the stack; tap again to close.
- Fits: PC column top y 328 of 801. Phone 844x390 column top y 89 (limit 40), so everything fits at full size.
