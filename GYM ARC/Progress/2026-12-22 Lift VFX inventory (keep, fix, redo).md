---
tags: [gymarc, vfx, lifting]
date: 2026-12-22
---
# Lift VFX inventory: keep, fix, redo
Read from the live source (Edit, v4606 or later) on 22 Dec. Nothing was changed and nothing was watched in Play, so the verdicts on LOOK rest on the old scores and notes. The verdicts on WIRING come from the code.

## What matters most
1. **On the Flat Bench, a set end shows nothing.** `MachineClient:4129` skips chalk and `LiftFX.Steam` when the machine is FlatBench, and Steam is what starts the North Star release. The first machine every player uses never shows the paid set-end effect (only its sting plays). Rep and critical effects do play there.
2. **Only one paid kit is live: North Star.** Six other sets sit in Config.LiftFX (FrostTitan, Frost, Inferno, Thunder, Galaxy, Gold) and no aura uses them. The owner parked those themes on 10 Dec. ABSOLUTE ZERO has sounds, but no set and no kit module.
3. **A North Star rep is split into two beats.** The gauntlets flash at the START of the drive, the floor ring comes at lockout. The gauntlets also fire their own bigger "unleash" every 2.5 s, tied to no rep.
4. **The compass and the serpent never react to a lift.** Nothing calls `NorthStarBig.FireRep` / `FireCrit` since v2 (on purpose, to calm it down). So the best-looking parts of the aura stay idle during the lift, and the lift effect is a ring on the floor. This is my best guess at why v2 reads as generic.
5. **Moments stack.** On rep 10, Rep + Finish play in one frame. If rep 10 is also a critical, Finish + Critical play two full releases on top of each other.

## Moments
| Moment | What fires now | Length | Sound | Verdict |
|---|---|---|---|---|
| Normal rep, no kit | muscle glow (LiftVibe); rep flash (not on Flat Bench). No LiftFX | 0.45 s glow | Clank | **Keep.** Calm, and the owner asked for calm |
| Heavy rep | as above + bar shake, plate knock, 2 sweat drops (60% of reps) | 0.5 s | Clank + PlateKnock | **Fix.** Weight is heard, hardly seen: add one small floor reaction |
| Critical, no kit | drive: 1 gold shell + speed lines. Lockout: ring, dark crack, hot crack, 3 shards | 0.6 s, then 0.73 s | BigRep | **Fix.** Timing is good; shell + lines are the generic part |
| Set end, no kit | 8 chalk per hand + 2 steam puffs; nothing on Flat Bench | 0.6-1.1 s | SetComplete, PlateRack at +0.22 s | **Fix** the bench gap; keep the look |
| New PR | LiftMoment.PR: sparks, + dust, halo and light by weight band; + the worn aura's Burst | 0.5-1.1 s | PersonalRecord (+ AuraBurst) | **Redo.** Default Roblox sparkle and smoke textures |
| Heavier plate unlocked / timed hit | LiftMoment.TierUp / Hit, same spark | 0.45-0.85 s | TierUnlocked / grade | **Fix** with the PR's new spark |
| PUMPED starts | 16 chalk per hand, trained parts swell, MAX PUMP! word | about 1 s | PumpFull | **Keep** the swell; swap the chalk texture |
| Aura power reaches 100% | the aura's Burst (North Star: compass unleash) | about 1 s | none of its own | **Fix.** Silent today |

## North Star (paid)
| Piece | What fires now | Verdict |
|---|---|---|
| Rep | white-gold foot flash 0.1 s, one gold floor ring 0.25 s (+0.03 s delay), body light; grows over 8 reps | **Redo, hero.** Keep the growth over the set and the length |
| Release (critical + set end) | foot flash, warm bloom, gold ring, ice sigil, 8 sparks, body light; 0.7 s | **Redo, hero.** Six things at once, over the 3-layer rule. Same effect for both moments |
| Sounds | rep ting, sting, equip; fire on the lockout frame | **Keep** |
| Compass Unleash (PR, pump 100%, equip) | flash, streak, ring, 8 shards; 0.3 s build-up | **Keep** the piece; not on the rep |
| Compass crit, serpent rep / crit | built, never called | **Decide in the hero test:** one small compass answer on a critical may beat more floor glow |
| Gauntlets: rep | flash, ring, 6 dust at drive start | **Fix.** Move to the lockout, so rep and ring are one hit |
| Gauntlets: unleash | flash, streak, ring, 10 dust every 2.5 s while lifting | **Fix.** Tie it to the set end, drop the timer |
| Gauntlets: crit | flash, streak, 2 rings, 8 red shards, 12 dust | **Fix.** Too many layers beside the aura's release |

The gauntlet meshes and mock were founder-approved: change when they fire and how many, not their look.

## Unused sets
| Set | Verdict |
|---|---|
| FrostTitan, Frost, Inferno, Thunder, Galaxy, Gold | **Leave parked.** Nobody can see them. The generic meshes under them need a redo before any goes on sale |
| ABSOLUTE ZERO | Sounds only. Needs its own kit if its aura ships |

## Rules check
| Rule | State |
|---|---|
| ReducedMotion | LiftFX and the kit: yes. LiftMoment: partly (halo growth, second wave). **GauntletFX: no check at all.** Default critical: only the (disabled) camera kick checks it |
| Graphics 1 | GauntletFX halves dust and drops wisps. LiftFX, the kit and LiftMoment have no low-graphics path. **Never tested** |
| Phone | No phone path in the lift modules. **Never tested** |
| Real gym lighting | North Star v2 was judged in Edit only. **Never tested in Play** |
| Pooling | Only GauntletFX pools. The kit builds and destroys parts on every rep |
| Other players | Capped at 4 kits within 70 studs. Their release still draws every layer (only the sparks are halved), though the kit's header says one ring |
| Flashes | Kit rep + gauntlet rep + gauntlet timer can pass 2 a second when tapping fast. The gauntlets' own cap is about 3 a second, over today's limit of 2 |

## Hero build, once the direction page is here
- **Rep:** one hit on the lockout frame: 8-point star print under the feet (white-hot core, ice edges, thin gold trim), under 0.3 s, still growing over the set. Gauntlets flash on the same frame.
- **Release:** the same star at full size + one tapered champagne ribbon + sparks. Three layers. The critical gets the compass answer; the set end does not, so the two differ.
- **Wiring:** Finish also on the Flat Bench; one release per frame at most (critical > set end > rep).
- **Shared code:** one pool, one flash cap of 2 a second for aura + gauntlets, ReducedMotion and graphics 1 paths.

## Work outside my list
`Shared.VFX.LiftMoment` (PR, tier-up, timed hit) was not in the file list, but it IS the PR effect. I take it as mine unless Replan says otherwise.
