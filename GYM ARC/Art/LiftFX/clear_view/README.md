# Onboarding's four lifting faults (publish check on v4733), offline work 23 Dec, lifting
Nothing here is in the place. Studio is on hold; needs a Studio turn and a Play test.

| Fault | Cause | Answer |
|---|---|---|
| 1. squat rack: the plate covers the player | the lift camera is off on purpose (owner, 10 Dec: "dizzy"), so nothing keeps the view clear | `ClearViewClient.luau`: the covering part goes see-through on your own screen, the camera is never moved |
| 2. curl machine after getting off: the weight stack covers the player | same | same script (works for any machine within 16 studs) |
| 3. starter benches: neighbours' plates cut through the bar | benches stand too close for loaded bars | not started: needs the bar and bench distances measured in Studio |
| 4. squat rack 45 -> 255 lb in 10 reps | meant: MachineService moves you to the new heaviest weight when it unlocks, if you were on your heaviest | nothing changed; whether the first steps are too fast is a pacing question for onboarding |

**Install:** new LocalScript `ClearViewClient` in StarterPlayer.StarterPlayerScripts. Off switch: ReplicatedStorage attribute `ClearView = false`.
**Test in Play:** Doctor-style check first (squat rack, 10 LB plate, side camera: how many of 4 body points are hidden, before and after); curl machine then Space; the plate is solid again when you turn the camera and after you leave; heavy lift moment with it on; frame time in a full gym.
Checked so far: compiles; the box test is right on four made-up lines. Sources read from an offline copy (23 Dec 02:34), not the live place.
