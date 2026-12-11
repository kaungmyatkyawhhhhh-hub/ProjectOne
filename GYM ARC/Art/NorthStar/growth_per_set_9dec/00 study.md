# Growth every set: study + design (9 Dec 2026, north-star worker)

Founder job (core loop step 1, owner approved): "the body grows a little after every set". In live play at 4'0", nothing changed visibly in 9 minutes.

## What the top games do (frames in `Research/gym_games_play_2026-12-09/`)
| Game | Per rep / per set body signal | Seen in |
|---|---|---|
| Gym Star | The worked muscle **flashes white** on every rep, and muscle lines appear as it grows. The change is local to the worked muscle. | `gym_star/gs_rep1_crop.jpg` (back flashes white on reps 2-3 and 17-19 of 20 frames) |
| Winter Arc | A chip "LATS GROWING +0.69 cm" after the lift. The worked muscle is named, with a real unit, every rep. | `reps_sheet.jpg` wa_rep2 |
| Muscle Legends | "+10 Strength" pops; the body size follows Strength continuously, but the change is tiny per rep (hidden behind the popups). | `reps_sheet.jpg` ml_rep3 |
| Gym League | "+1" muscle icons per rep; the body changes at alter steps. | `reps_sheet.jpg` gl_rep1 |
| Power Lifters | "+77 Strength" floats; the body does not visibly change per set. | `reps_sheet.jpg` pl_rep1 |

Takeaway: the best signal is **local to the worked muscle** (Gym Star's flash, Winter Arc's named "+cm") and **every set**. No game rescales the whole avatar per rep. Ours goes one step further: the worked region swells, then settles a little bigger.

## Why ours showed nothing
- Every body (yours too, since 27 Oct OWN_STAGES) is drawn from **BodyStages**: 7 fixed meshes per region (g 0, 0.2, 0.4 ... 1.0, mass monster). A region only changes when its look crosses halfway to the next stage. A stage step is ~5-8% wider (torso front 2.137 → 2.252 studs, arm 0.698 → 0.737 X, 0.863 → 0.932 Z).
- `MuscleRig.SetGrowth` ignores changes under 0.015 g per muscle.
- So 9 minutes of sets could sit inside one stage, and the body did not move at all.

## Design (built in BodyStages + MuscleClient)
1. **Continuous in-between:** a region's pieces scale toward the next stage's real mesh size by how far the look is between the two stages: ratio^t on each axis, with the centre moved the same share. Halfway, both stages are the same size, so the stage swap (0.3 s cross-fade) no longer pops. These are real numbers from the stage meshes: no stretching beyond what the next mesh is.
2. **Grow at the set end:** while you're on a machine, your own body holds its look. At every set end (MachineClient's `setDone` → `UIBus.SetComplete`) and when you leave mid-set, the new look is released at once:
   - the worked region(s) swell +6% (width / depth, +2% height) over 0.15 s;
   - the region grows to its new size at the same time;
   - then it settles over 0.3 s.
3. **Tied to real progress:** the size is the real look g (the muscle EXP share of the Growth Spurt goal). Nothing is faked; only the timing is gathered into one beat per set.
4. **Cost:** only your own body animates (≈1-2 parts per region, for 0.45 s per set). Other bodies re-fit only when their MuscleG changes.
