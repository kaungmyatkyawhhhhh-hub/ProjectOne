# Gift Lift: findable pad (step 0 batch 2), offline patch, 9 Dec

Founder (live replay): "nobody can find the Gift Lift pad: the tester looked ~3 min, saw neither the pad nor the JOIN billboard".
Only MegaLiftClient changes (client side). Server untouched (JoinSpot + JoinPrompt from dup-systems v3429 stay).

## 1. Light beam on the pad (seen from the yard entrance and over the gym roof)
Client-only anchored part `LiftBeam` at the pad: two FaceCamera Beams (wide faint 10 -> 4 studs + narrow bright
3.5 -> 1.2), 52 studs tall, gold, LightEmission 1, fading out at the top, plus a gold PointLight (1.4, range 22) on the
pad. Idle (between rounds): dim. GIFT LIFT IN <= 3:00, join, lift: full, slow breathe (off with reduced motion).
Only while the event runs (this script only runs then).

## 2. The card counts down earlier: "GIFT LIFT IN m:ss" from 3:00 before the start
MegaLiftCard is also set while idle and the start (LiftEnds + Join) is <= 180 s away: "Starts in m:ss".
NextGoalClient already shows it as the objective card (MEGA GIFT LIFT / Starts in m:ss / GO TO LIFT), and its tap
fires "Go" (server moves you in front of the rig). After the move: the gold path + marker (3).

## 3. Gold guide path + marker
- Tapping the card (or the GO), or the round being in join/lift while you are 45-300 studs from the pad: GuidePath.Show(the
  JoinSpot's floor spot, "MegaLift") + GuidePath.Mark(rig, nil, "MEGA GIFT LIFT").
- Never takes the path from another owner (tutorial, guides): only when GuidePath.Target() is nil or ours.
- Hidden when you're within 12 studs of the JoinSpot / on the pad, or the round is done.

## Test (Play, FastEvents = true for a round every 70 s; TestChristmas = true)
- From the yard entrance and from the starter gym door at night and day: the beam is visible (PC + phone).
- Idle <= 3:00: the card shows "Starts in m:ss" + GO TO LIFT; tap -> moved in front, path + marker.
- Walk away 60 studs during join: path + marker show; walk up: JOIN prompt at 9 studs (KitPrompt) + the bar panel.
- No path while the tutorial owns it.

## Applied 9 Dec (v3455)
Applied as planned, plus: beam dim level 0.78/0.48 (was 0.86/0.62, too faint in daylight), and the automatic path waits for `UIBus.TutorialRunning()` to be false (a card tap still shows it).
