---
tags: [gymarc, research, animation, lifting]
created: 2026-12-06
---
# Realistic exercise form study (6 Dec)

Owner, 6 Dec: "make the exercise animations look realistic cuz rn it dont look realistic".

## How real lifts move (what makes them look right)
| Lift | Bar path | Joints | Notes |
|---|---|---|---|
| **Back squat** (bar on the upper back) | straight up and down **over the mid-foot** | hips and knees break together; hips go **back and down** to parallel or a bit below (hip at or under knee height); the shins lean ~30-35° (knees over the toes); the trunk leans as much as it takes to keep the bar over the mid-foot (high-bar ~30-40°) | feet flat, heels down the whole rep; the trunk and shin stay roughly parallel on the way down (NASM) |
| **Deadlift** (conventional) | straight up **over the mid-foot**, touching the shins | at the floor: shoulders a little in front of the bar, arms straight and vertical, hips above the knees, back ~50-60° from vertical; off the floor the **back angle holds while the knees straighten**; past the knees the hips drive through to stand tall | the bar never swings out in front (Starting Strength: "a straight vertical line over the middle of the foot") |
| **Bench press** | a slight **J**: from over the shoulders down at a diagonal to the **lower chest** (nipple line), back up and toward the face | elbows tucked **45-60° from the torso**, forearms vertical at the bottom | feet planted on the floor, wide |
| **Overhead press** | straight over the mid-foot; the head moves back so the bar passes the chin, then "through the window" to lock out over the ears | trunk leans back a few degrees at the bottom | elbows a little in front of the bar at the start |
| **Barbell row** | the bar hangs over the mid-foot, pulled to the lower ribs | bent ~45°, soft knees, elbows go back past the body | a small chest lift at the top |

**Every lift:**
- **Tempo:** lowering 2-3x slower than the push.
- **Brace:** a breath in and the chest up before the rep.
- **Sticking point:** the bar slows **just out of the bottom**:
  - bench: a hand off the chest;
  - squat: just above parallel;
  - deadlift: at the knees.

  On a hard rep it nearly stops there, then speeds up to the lockout.
- **Eyes:** on a fixed spot (squat and deadlift slightly down and forward; bench on the ceiling over the bar).

## How Roblox gym games do it
From the vault studies of Gym League, Gym Star, Gym Monster and Power Lifters (`Research/Gym games study 2026-12-04`):
- Their reps are canned avatar clips with no real bar path. The bar is often welded to the hands at a fixed spot.
- They get no tempo change and no sticking point.

Matching the bar path and the planted feet is a clear step above them.

## What ours did (measured 6 Dec in Edit, R15 rig, joint math run without Play)
- **Squat:**
  - the hips stayed straight over the heels;
  - the shins leaned **62°**, and the thighs only reached 62°, above parallel;
  - the trunk leaned 25°;
  - the **feet sank 0.4 studs** into the floor.
- **Deadlift:** the bar hung **1.65 studs in front of the feet** at the floor, and the hips moved forward, not back.
- **Row:** the bar hung 1.2-1.5 studs in front of the feet.
- **Rep curve:** the slow "strain" part sat right under the lockout, not at the real sticking point.

## What we built (MachineClient real-form solver + LiftMotion)
Each lift is solved from where the BAR has to be:
- the feet are planted (leg IK to the standing ankle, with the ankle turned so the foot stays flat);
- the hips move to balance the bar;
- the hands follow the bar (arm IK).

Measured after (Edit):

| Lift | Bottom position | Bar | Feet |
|---|---|---|---|
| Squat | thighs 92° (just under parallel), shins 32°, trunk 34° | upper back within 0.1 stud of the mid-foot | 0.00 slide, flat |
| Deadlift | back 58°, hips 0.9 back; back angle held to the knees, then hips through | vertical, ±0.00 drift | 0.00 slide |
| Row | trunk 42-48° | 2.24 -> 1.59 straight over the mid-foot | 0.00 slide |
| Bench | touch 0.73 toward the feet (lower chest), elbows 48-54°, forearms 4-13° from vertical | J back over the shoulders | (floor IK, unchanged) |
| Overhead press | 7° lean back at the bottom | rack in front of the chin -> over the head | 0.01 |

Rep curve (LiftMotion):
- a 14% brace at the start (chest up, breath in), then a controlled descent;
- the drive: explosive out of the hole to 36% of the way up;
- the sticking point slows it (strain shake, head back), longer on a grind;
- then it speeds up to the lockout.
- The biggest change in any 5 ms step is 0.042 depth (no pops).

Sources:
- [NASM: biomechanics of the squat](https://blog.nasm.org/biomechanics-of-the-squat)
- [High-bar vs low-bar back squat review](https://pubmed.ncbi.nlm.nih.gov/28570490/)
- [Stronger By Science: bench bar path](https://www.strongerbyscience.com/bench-press-bar-path/)
- [Powerlifting Technique: best bench bar path](https://powerliftingtechnique.com/best-bench-press-bar-path/)
- [Starting Strength: the deadlift](https://startingstrength.com/training/the-deadlift-pushing-the-floor)
- [Bret Contreras: keys to stronger deadlifts](https://bretcontreras.com/the-keys-to-stronger-deadlifts/)
- [BarBend: deadlift shin angle](https://barbend.com/deadlift-shin-angle/)

## Checked in Play (6 Dec, phone 705x338, temporary data)
- Pro Flat Bench: bar 2.23 -> 1.08 over the torso, touching 0.9 studs toward the feet from the lockout (the J), elbows 43° at the bottom, feet on the floor (0.000 slide).
- Gym Squat Rack (7'0" lifter): thighs 88°, trunk 36°, back bar 0.05 from the mid-foot at the bottom, feet 0.001 slide.
- Deadlift, row and OHP: Edit only so far.
