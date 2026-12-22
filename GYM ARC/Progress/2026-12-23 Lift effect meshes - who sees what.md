---
tags: [gymarc, progress, vfx]
---
# Lift effect meshes: who sees what (read from the code, v4690)

**LiftFXSets: none of the 30 pieces is ever drawn, so there is nothing to redo.**
- Only one aura has a lift set: North Star. No aura uses Frost, Inferno, Thunder, Galaxy or Gold.
- North Star borrows 6 pieces (Galaxy ring, floor, bit, emblem; Frost spike, aura), but its own kit (v4.1) handles the rep, the CRITICAL and the set end every time, and its drive is skipped (`lightOnly`).
- One hidden link: `LiftFX.setFor` looks for `Galaxy_Ring` before it lets the kit play. Taking the meshes out without changing that line would switch North Star's effects off.
- Correction: v4 of these sets WAS rebuilt from exploded sheets on 7 Dec (`Art/LiftFX/sheet/`), after the owner's complaint about v3.

| Pieces (each for Frost, Inferno, Thunder, Galaxy, Gold) | Meant for | Seen now |
|---|---|---|
| Ring, Floor, Spike, Bit | CRITICAL (the ring also on each rep) | never |
| Aura | drive of a CRITICAL | never |
| Emblem | set end | never |

**Other sets (left as they are)**

| Set | Piece | Look | Seen when |
|---|---|---|---|
| LiftVFX | SweatDrop | glass | often: your own heavy or grinding reps, about 6 in 10 |
| LiftVFX | GroundCrack | glows | every CRITICAL without a lift kit |
| LiftVFX | CrackDark | solid, flat floor mark | same |
| LiftVFX | ShockRing, SpeedLines, AuraShellA | glow | CRITICAL on machines without loaded ends (stacks, dumbbells) |
| LiftVFX | Shard1-3 | solid slate | same, your own only |
| LiftVFX | AuraShellB, Crater | - | never |
| PolarisCompass | StarMain, StarLight, Core, RingA, RingB + notches, Shard | **solid** | while the North Star aura is worn |
| PolarisCompass | CoreGlow, ShardCore, Sigil, SigilN | glow | same |
| NorthStarBig | Vortex | glows | while the North Star aura is worn |
| NorthStarBig | Spark | glows | North Star set end and CRITICAL |
| NorthStarBig | claw pieces (NSC_*) | mixed | never: the dragon took their place (`northStarCentre = "dragon"`) |
| NorthStarBig | Blade | glows | never, same reason |
| NorthStarBig | Ring, Flash | glow | no use found in the code; not proven in Play |
| Gauntlet effects (each hand) | Core, CoreHalo, KnuckleSeam, WispA, WispB | glow | while the North Star gauntlets are worn (fewer on low graphics) |
| Gauntlet effects (each hand) | Flash, Streak, Shock, Shock2, Shard, Dust | glow | punches, reps and CRITICALs with the gauntlets |

The solid model seen longest is **PolarisCompass**: if one set is redone by the 3D rules, that is the one.

**Done in v4694 (saved, not published): LiftFXSets is out of the place.** `LiftFX.setFor` no longer needs `Galaxy_Ring` when an aura has its own kit.

Play check with the set gone, temporary data:

| North Star moment | Drawn |
|---|---|
| 10 squat reps | ring, bloom and chalk on every rep |
| CRITICAL (forced with `TestCritical`) | hit, star crack, chalk, 8 sparks (seen in the picture too) |
| Set end, rep 10 | the same release |

0 errors, nothing left behind. The aura was held on by a test (`Aura` attribute), not bought. The Store try-on and how other players see it were not checked.

Kept in the vault: `Art/LiftFX/mesh/LiftFXSets_v4.glb`, mesh ids, sheets, build script; Roblox model 98001459720976.

Compass: it turns on the wearer's back, about 3.2 studs wide on the North Star stand, where everybody sees it.
