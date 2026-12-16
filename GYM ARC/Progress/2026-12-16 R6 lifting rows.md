---
tags: [gymarc, r6, progress]
---
# R6 switch, lifting rows (16 Dec 2026), saved v4196, not published

- New `ReplicatedStorage.Shared.RigCompat` (vault copy `GYM ARC/Code/R6/RigCompat.luau`): Part / Grip / HandCFrame / FootCFrame / HeightScale, ApplyR6 (R15 pose record -> RootJoint, Neck, shoulders, hips; T6 = rot(C0)^-1 * R * rot(C1); arm = shoulder * half elbow; leg = waist^-1 * hip * half knee), ApplyR6Upper, AimLimb (straight-limb IK, iterates about the joint; tested alignment 1.000).
- Every script picks its path by the body's own Humanoid.RigType, so R15 runs exactly as before until StarterPlayer flips.
- MachineClient: setJoint mirrors to R6 motors, bars.frames / armIK / legIK R6 branches, 52 R15 part lookups via bars.rig.Part, height scale from R6 part sizes.
- HeldItemAnimClient (shoulders + neck on R6), LiftVibeClient, RepFeel (smear at arm end), LiftFX (leg bottom), Gear (belt low on Torso, knee sleeve mid-leg, wraps on arm), ItemService (tub size from arm), MealService (shaker at arm end), MachineService (sit / support / hang / lie heights from R6 motors).
- Backup: ServerStorage.LiftR6_Before16Dec. Not play-tested on an R6 body yet (the body session flips and checks).
