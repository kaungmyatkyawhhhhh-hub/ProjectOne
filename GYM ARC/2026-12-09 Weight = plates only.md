---
tags: [gymarc, weights, plates]
---
# Weight = plates only (9 Dec 2026)

Owner (9 Dec): "the old system of the weight is still there, i can still go to 101,102,103,104 lbs. i told u to remove it completely".

## Where 101 / 102 / 103 come from
Every machine has one ladder of steps (`machine.tiers`, Config.Machines). The base steps are real weights (45, 95, 135 ... / dumbbells 10 ... 100). After the base comes **8 plate tiers x 13 steps** (Config.Machines ~line 800, "4 Nov FIX PASS: no step over 3% of the top"):
- **Barbells:** bar + 2 x side, e.g. squat 455 → 459, 463, 467 ... (never a plate load you can build).
- **Dumbbells and one-stack machines:** +1.25% a step from the top weight, whole lb. Starter dumbbells (DBCurl etc.) 100 → **101, 102, 103, 104** ... 204. The bodyweight stations (PullUpBar, Dips, PushUps, CrunchBench, HangingLegRaise, MuscleUp, PlanchePushUp) do the same: +100 → +101 ... Cable stacks: 120 → 121, 122 ... Calf raise: 317, 320, 322 ... Strongman: 544, 548, 552 ...
- The Pro / Gem / Powerlifting dumbbells already used 5 lb steps (100, 105, 110), so only their forged steps are odd (151, 152 ...).

## Every way a weight gets set (before the fix)
| # | Path | Where | What it did |
|---|---|---|---|
| 1 | **- / + buttons** | MachineClient `stepTier` (~4426) | walked ANY step up to OverTier + 1 and fired `SelectTier`. **The 101-104 path.** |
| 2 | **SelectTier remote** | MachineService `selectTier` (~932) | took any index up to LoadTier (= whole ladder on Bar/Stack machines). A direct fire could pick 101. |
| 3 | PlateRack cards / pins | PlateRack → MachineClient `select` (~4461) → SelectTier | bars: plate loads; stacks: index from the pin, any step. |
| 4 | Loadout remote (bar plates) | MachineService `Loadout` (~1021) | the plate total, then the heaviest step ≤ total (could be a 463 step under a 465 load). |
| 5 | LOAD BEST / MAX | MachineClient Max + `loadBest` → `PlateRack.ApplyBest` (bars) or `MaxWeight` | bars: best owned plate combo; others: `Machines.UsableTier` = any step. |
| 6 | Server MaxWeight | MachineService `maxWeight` (~971) | `UsableTier`: any step (103 if your level is there). |
| 7 | Auto-up after a rep | MachineService lift (~844-860) | moved you to the new `UsableTier` (any step) + "NEW WEIGHT UNLOCKED 103 lb". |
| 8 | First time on a machine | MachineService enter (~624) | starts on `UsableTier` (any step). |
| 9 | Saved pick on enter | MachineService enter (~591, 632) | `LiftTier` / TOO HEAVY drop to `UsableTier` (any step). Old saves keep odd picks and odd records. |
| 10 | Tutorial | MachineService lift `plateBeat` (~856) + TutorialClient | the Flat Bench is plates-only (LOAD BEST after 6 s). |
| 11 | OverTier / TOO HEAVY "Max N" | Config.Machines `OverTier` (~240) | any step under 130% of the max. |
| 12 | Goal line "Train X to lift N" | MachineClient (~3037, 3096) | next step = `best + 1` (101). Racks already used plate totals. |
| 13 | Dumbbell picker | DumbbellPicker → `Dumbbell` action → enter | picks the exercise; the weight comes from #8 / #9. |
| 14 | MAX OUT / RECORD LIFT | Config.MaxOut (~108) | uses `UsableTier` for "YOUR MAX". |
| 15 | Signs, Progress, Plate Forge screens | MachineSignsClient, ProgressClient, PlateForgeUI | read `UsableTier` for "can lift heavier" / previews. |

## The fix (one rule, at the source) — DONE v3359, tested in Play
`Machines.IsReal(machine, index)` in Config.Machines:
- **Barbells / sleds** (plates on sleeves): bar + pairs of plates, so (weight − bar) is a multiple of 10. The weight shown is always the plate total (PlateRack).
- **Dumbbells:** real dumbbell sizes on a rack, multiples of 5 (100, 105, 110 ...).
- **Stacks, cables, bodyweight + belt, strongman:** multiples of 5 (stack pins / belt plates).
- **Treadmill:** every speed (mph, not weight).

`Machines.RealTier(machine, index)` = the heaviest real step at or under `index`. `UsableTier`, `OverTier` and `LiftTier` return only real steps, so paths 5-11 and 14-15 can only land on real weights. The server `selectTier` rejects any step that isn't real (2, 3), and `Loadout` snaps to the heaviest real step under the plate total (4). Old saves snap down to the nearest real weight on enter, and odd records snap down too (9). Muscle EXP and plates are untouched, so nobody loses progress.
- **- / + on barbells:** gone. The plate rack (plate cards + REMOVE + LOAD BEST) is the only way to change a bar. On other machines - / + step only between real weights.
- **Goal line:** the next real weight.

## Pacing note
A working max between real weights (e.g. level for 103) now lifts the real weight under it (100) until the next real one (105). That's at most 4 small steps a gap, so gains are a little lower between real weights. The EXP numbers themselves are unchanged (gym-arc-make-the-plates owns them).
