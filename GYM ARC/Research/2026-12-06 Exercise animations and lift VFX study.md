---
tags: [gymarc, research, animation, vfx]
created: 2026-12-06
---
# Exercise animations + lift VFX study (6 Dec)

Owner, 6 Dec: "for animations i meant exercise animations like idle animation in that exercise, lifting animation, repping animation, critical animation, and put some vfx by modelling the vfx in blender with vfx animation. i didnt mean like standing idle / jumping / walking / running animation that overrides the player's avatar animations."

## How a real lift moves (what kids recognise)
- **Setup:** you don't just start. Bench: hands find the grip, a big breath, unrack, settle over the chest. Squat: brace, small walk-out dip, chest up. Deadlift: bend down, grip, pull the slack out, then stand. Curl / raise: shake out, hands settle.
- **Between reps:** never frozen. A breath (chest up/down), a small grip re-set every few reps, eyes on the weight.
- **Tempo:** controlled down (2-3x slower than up), explosive up, and on a hard rep a **sticking point** near the top where it slows and shakes before lockout. Curls / raises: a squeeze at the top before lowering.
- **A max-effort rep (our CRITICAL):** deeper coil, everything drives at once, head back, a hold + shake at the top, then the lockout "pop".

## How top gym games show lift + crit feedback (vault studies)
- Gym Star / Gym Monster / Power Lifters (`Research/Gym games study 2026-12-04`): reps are canned avatar animations, the feedback is numbers + a pop sound; crits are a coloured number. None model a crit effect, so a modelled shockwave is a clear step above them.
- Anime-style "power up" clips (K06 trend note): an aura around the body + a ground crack + a shockwave ring is the look kids read as "strong" ("Claude + Blender makes you tuff aura" trend).
- Our rules (K06, Lessons, roblox-vfx-reveal): one grammar = anticipation, white-hot impact, short fade; size matched to importance; frequent effects <= 0.3 s, no flash; never a spiky sunburst; a sound on frame 0; pool frequent effects; Reduced Motion = no shake.

## Plan (moment | feel | length | who | how often)
| Moment | Feel | Length | Who sees | How often |
|---|---|---|---|---|
| Sit on a machine (setup) | "getting ready", brace | ~1.1 s | everyone near | each time you sit |
| Idle on the machine | alive, breathing, grip re-set | loop | everyone near | between reps |
| Normal rep | fast up, slow down, a short strain near the top | 0.5-1 s | everyone near | every rep |
| Heavy / low-stamina rep | sweat drops flick off + a faint power aura on the drive | <= 0.3 s | self (others: aura only) | heavy tiers |
| CRITICAL rep | explosion of power | ~0.9 s | self full; others ring + crack | ~1 in 10 |
| Set done | exhale steam | 0.6 s | self | every 10 reps |

## VFX assets (Blender, `Art/VFX/lift_vfx.py`)
Shock ring (crested torus), ground crack (radial jagged mesh, glow core), 3 debris shards, power aura (2 flame shells), speed lines (ring of tapered blades), sweat drop. White meshes tinted in Roblox; the timing is keyframed in Blender and exported as curves the game plays (`Art/VFX/lift_vfx_curves.json` -> `Shared.VFX.LiftFX`).
