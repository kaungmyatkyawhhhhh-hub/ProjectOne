---
tags: [gymarc, research, auras, vfx]
---
# Aura look study (7 Dec 2026): real energy, not stickers

Back to [[00 GYM ARC Home|GYM ARC Home]] · Earlier: [[2026-10-29 GYM ARC Auras rework]], [[2026-11-06 GYM ARC - Aura VFX fix (black boxes + too much)]]

## Why
The owner looked at the new Candy Cane aura and said "this looks so bad". Then "same with the snowflakes one too", and then "blood moon too, and every thing that look like those".

What he saw was a row of flat peppermint, snowflake and crescent discs floating behind the shoulders.

## What was wrong (AuraVFX v5)
- **Every aura's main layer was the same thing.** The set's icon (snowflake, crescent, peppermint, star) was drawn as a billboard, spawned on the SURFACE of a box round the body, 0.4 to 0.9 studs across. From the front that reads as a band of stickers, not energy.
- **Only free Legendary and Mythic got real energy** (wisp + flame loop). **The paid Aura Pack auras (Inferno, Blood Moon, Void, Neon, Galaxy) are Epic, so they got stickers only.** The 199 R$ pack looked poorer than a free Golden. This is backwards.
- We judged the auras from still portrait renders, never moving in Play next to each other.

## How the good ones do it
- **Gym League and the anime "power-up" look:** the energy hugs the body OUTLINE. It is a flickering flame or shell that rises from the feet, and it shows round the silhouette, never as icons in front. Players read the colour first, the motion second, and the theme last.
- **Top Roblox simulator auras (the paid ones):** stacked layers.
  - a soft coloured light on the body;
  - rising streaks or sparks;
  - 1 to 3 ribbons spiralling up round the body (Trails on orbiting attachments);
  - a few small themed bits at different depths, some in front and some behind;
  - on the top ones, small 3D objects orbiting.

  The theme icon is a seasoning, never the main course.
- **Seasonal auras** (Christmas candy, ice): the same energy base in the event colours (red + white, ice blue + white). The theme comes from the ribbon colours and a few small 3D or tiny motes, never from big flat icons.
- **Rule from both:** an aura makes the character look stronger and must never hide it. The face stays clear, and the body shape reads from the front, back and side.

## Our rules for v6 (one shared builder, every aura)
| Level | Who | Layers |
|---|---|---|
| L1 | Common, Uncommon, Rare (free) | body glow (PointLight in the torso, aura colour) + rising spark streaks (varied depth, volume) + a few tiny theme motes at varied depths |
| L2 | Epic, Legendary (free) | L1 + **energy shell**: the flame-loop flipbook on limb attachments, behind the body, outlining the silhouette |
| L3 | **paid** (Aura Pack, VIP), **limited**, **event** (xmas) and Mythic | L2 + **2-3 spiral ribbons** (Trails on attachments orbiting the body in a helix) + wisps; Mythic keeps its rim and glints |

- **Theme icons:** small (0.15-0.35 studs), sparse, emitted through the VOLUME (in front of and behind the body), never as a surface band.
- **Paid must look clearly richer than free:** ribbons are the visible "paid" layer.
- **Cost:**
  - ribbon motion runs every frame only for your own aura and the nearest at LOD 0;
  - others get half the rates;
  - phones get half again;
  - Reduced Motion: glow only.
- **Judging:** in Play, moving, front + back + 3/4 at the player camera, next to Inferno, plus one contact sheet of every aura (before | after).
