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

## v3 (owner rejected v3365: "this is so bad. we should put stop button at left side and check other game designs")
![[Art/UIPolish/machine_column_9dec/13_v3_mock_with_study.jpg]]

**Study, on-machine screens** (sheet: `Art/UIPolish/machine_column_9dec/10_study_sheet_on_machine.jpg`; new frames from YouTube gameplay)

| Game | Stop / leave | Weight + plates | Tap | Size | Hidden while lifting |
|---|---|---|---|---|---|
| Gym League (now) | Auto Train small under the plate column; older version: Stop Training at the bottom CENTRE | slim plate column against the right edge, ~10% w; weight + Auto Load float beside it | anywhere (hand hint) | 10-11% w | nothing; left menu stays slim, stamina bar bottom centre |
| Silver's Gym | STOP WORKOUT inside the right panel | right WORKOUT panel, − weight + | CLICK!! meter | 18% w × 56% h | AUTO WEIGHT offer sits bottom-LEFT |
| Power Lifters | not shown | plate column on the right edge | anywhere | 12.5% w × 51% h | left menu stays |
| Gym Star | not shown | ONE ROW of 8 chips along the bottom | anywhere | 60% w × 7% h | menus stay on both sides |
| Gym Monster | Stop Workout small, right-middle | ONE ROW of 6 chips at the bottom centre | anywhere | 45% w × 12% h | stat bar top |
| Muscle Legends / Lifting Simulator | walk away | none (click anywhere) | anywhere | 0 | HUD unchanged, thin side tabs |
| Winter Arc | no on-machine shot found | the owner's shots 1/4/12 are walking views; the video search returned Gym League | - | - | - |

**Pattern:**
- Nobody puts stop next to the tap spot.
- Plates are either a slim edge column (≤ 12% w) or one bottom row of small chips.
- Nobody has a tall panel in the middle of the view.
- Pieces keep ~2% from the edges.
- Offers (auto lift) go bottom-left (Silver's).

**v3 design (mock, waiting for the founder):**
- STOP top-left.
- REP bottom-right thumb, with PUMP, the weight card and RECORD LIFT stacked above it, at today's sizes.
- Plates in one short glass strip at the bottom, left of REP, with REMOVE at its left end. The chips are compact: today's plate art + kit labels.
- AUTO REP + 2X EXP bottom-left.
- Everything sits ≥ 16 px from the edges (inside the phone safe area).
- The centre stays clear. Stamina shows only under 30%, at the bottom centre.

Files: `11_v3_mock_pc_1343x791.jpg`, `12_v3_mock_phone_844x390.jpg`, `13_v3_mock_with_study.jpg`. The mock background is the bench shot with the old HUD painted out, so there's a smear on the left.

### v3 build decisions (founder, 9 Dec, after gym-games-study's real-play sheet `Research/gym_games_play_2026-12-09/on_machine_sheet.jpg`)
- STOP: the Quiet (dark) kit button top-left, still reading "STOP" (the owner's word); Space / ButtonB also leave while seated, with the same Leave request as the button. No loud red button.
- The weight card stays as it is; a big "REPS · KG" readout is out of scope.
- **Later job (approved idea, not built):** the 2-3 worked muscles as kit icons with % right under the player, with a "+" lifting off the icon on each rep (Power Lifters / Gym League).
- No set-summary popup on leaving (another popup; the owner hates stacked popups).
