# North Star: serpent up/down jitter + stand shows YOUR avatar (10 Dec 2026)

Owner (live v3532):
1. "north star serpent doesnt move smoothly too, it sometimes goes up and down very quickly"
2. "the display character should use the player's character so client sided"

## 1. Serpent jitter: cause
`Shared.VFX.DragonAura` already runs only on the clients (RenderStepped, client-made `workspace.DragonFX`, BulkMoveTo); the server never moves it.
- The coil path (head target, history, every piece) is kept in ROOT space. `place()` put it in the world with `uprightCF(r.root)`, the root's CURRENT position and yaw, every frame.
- So the whole serpent was rigidly bolted to the HumanoidRootPart. Any quick root move threw the entire coil up and down in one frame: a rep's seat / pose snap, a jump or landing, a machine sitting the player down, another player's replicated root.
- The measured heights (floor / waist / top) were already eased; the root anchor was not.

## 1. Fix
`place()` uses a SMOOTHED anchor (`r.anchor`) instead of the raw root frame:
- **Y:** exponential follow, tau 0.25 s, so a 1-stud root drop eases over ~0.5 s instead of one frame.
- **XZ:** tau 0.05 s, so it barely trails when walking.
- **Yaw:** shortest-angle follow, tau 0.12 s.
- **Snap:** at spawn, after a teleport (> 12 studs) or after being hidden.

The drape (resting on the shoulders) stays bolted to the torso, as it should. No server change.

## 2. Stand shows the viewer's own avatar (client only)
The 9 Dec rule stays: the FixedBody stand keeps the fixed max build (height, proportions, muscles; owner: "a gauntlet on a 4 foot person looks weird").
On each client, the stand Mannequin is dressed as THAT viewer:
- **Hair / hats:** the Mannequin's own accessories are removed (locally). Clones of the viewer's accessories are added, scaled by the head ratio, with scripts stripped.
- **Face:** the viewer's face decal.
- **Skin:** the viewer's skin colour on body + muscle stages (MuscleRig style; black tee / shorts kept).

It is rebuilt when the viewer's avatar changes (CharacterAppearanceLoaded / CharacterAdded). Nothing replicates: the Mannequin is only changed locally. The shop preview clones this same Mannequin, so it shows you too.

## 2b. Waist 66% -> 60%
The stand's hips factor goes 1.528 -> 1.389 (x 0.909, `BodyShape.ApplyWidths` in Edit, joints solved, feet kept).

## Checks (owner rule: no Play tests)
Compile-check and save. The owner should check: the serpent while lifting / jumping / sitting on a machine (no fast up-down), and the stand showing their own hair / face / skin on the big body.
