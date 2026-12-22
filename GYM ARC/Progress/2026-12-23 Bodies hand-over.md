---
tags: [gymarc, bodies, handover]
---
# Bodies hand-over (23 Dec 2026)
From body-ai-stages (the checker). From now on limbs (`local_01487460-2bd5-4d29-80c3-45867d5c7ae7`) builds and the coordinator (`local_8a77ca2e-88c8-4488-a221-ca3ac3b8e9a3`) checks.
Brief: [[2026-12-22 Body brief - lihfolk method in full detail]]. Times: [[2026-12-23 Christmas publish plan]] (freeze 24 Dec, 12:00, PC clock).

## Where it stands
- **In the place:** stage 0 = the exact stock Robloxian 2.0 body; stages 1-25 = M49, the look the owner called "so ugly". The step from stage 0 to 1 is a big jump. If the new bodies miss the freeze, this is what gets published.
- **New bodies:** only stages 8 and 25 exist (`Art/BodyAI/r54_sculpt3`, scripts in `out/stock_grow_20dec/r54`). Not in the place.
- **Not approved by the owner.** Nothing goes on stages 1-25 before a yes to the normal-camera picture.
- The Founder lock says limbs took a Play picture on 22 Dec at about 20:04 UTC. I have not seen or checked it. It may show the meshes from before the open fixes below.

## Passed my check (stages 8 and 25, from limbs' pictures)
Outline and widths, legs together, hips, neck and shoulder slope, chest, belly rows, back, biceps, calf outer curve, matte shorts, and the wrist, ankle and neck joins with the real stock hands, feet and head (seen in Studio).

## Still open
Must be fixed before the owner's picture (visible at normal distance):
1. **Dark knees in the squat, stage 8:** a brown patch with a hard lower edge. Probably the baked shadow under the shorts hem; the cause is not confirmed. Check 25, and the elbow in the curl.
2. **Tank corner in the squat, from behind, stage 25:** a jagged corner beside the band on both sides. Check 8.

Fix if quick, otherwise list them with the picture:
3. **Forearms, both stages:** in game light a smooth mitt (25) and a box (8). Two masses, outer over inner, one seam from the elbow that fades before the wrist. Same width, no dark line.
4. **Upper arm edges, 25:** the delt's lower edge zig-zags, the forearm's top edge is scalloped. One smooth curve each.
5. **Small marks:** crease on the outer calf and a straight edge under the calf heads (25), a little rectangle on the outer thigh (8).

To judge in the picture: chest and belly at stage 8 almost disappear on the cream tank. Maybe only the test light.

Never done yet: `model_gate.py` on the new bodies (I found no .glb beside the pictures), heights 5'0" to 6'6", low graphics, a real phone, the smooth step from stage 0 to 1, and every stage except 8 and 25.

## After the owner's yes, before the freeze
Play check of every stage on temp data: lifts (bench, overhead, squat, curl, lean), growth spurts in order, NPCs, three skin tones, graphics 1. Not all checked by the freeze = the bodies in the place stay.

## Widths to keep (share of sole-to-neck height, muscles included; row D in brackets)
| Stage | chest | band | upper arm | forearm | one thigh | one calf | shoulders |
|---|---|---|---|---|---|---|---|
| 25 | .637 (.640) | .528 (.519) | .348 (.335) | .318 (.328) | .324 (.333) | .282 (.290) | 1.200 (1.194) |
| 8 | .536 (.541) | .405 (.396) | .216 (.209) | .201 (.209) | .243 (.237) | .214 (.212) | .881 (.898) |

These are version 3 as limbs measured them. After the fixes limbs reports the forearm at .326 for 25 and all widths within about 4% of row D. My older targets (legs 1.0-1.2x the chest, shoulders 2.0x) are dead: the owner's words replaced them.
Limits: 12,000 triangles a body, thin dark lines under 5%, shorts opening wider than the leg inside.

## How I measure and judge
1. **Look before reading.** Open the pictures at full size, then read the builder's text.
2. **Black outline first** (front, side, back). If it isn't chunky and clean there, detail won't save it. Name the row and the part for every width: I once read the waist as the chest.
3. **Plain grey next.** Each muscle must show as its own mass lying over the next one: a height step with a soft shadow on one side that fades at both ends. An even dark line round a muscle is the "black outline" the owner hates.
4. **Joins and poses.** Squat and curl show what standing hides: torn hems, dark patches, holes.
5. **Studio light, then Play at the normal game camera.** Soft forms that look fine in grey can vanish there. This view decides.
6. Compare chest, arms and waist with Mammoth and Iron Vik (`Art/BodyMid/silvers_ref_live/owner_session_20fps`), never their legs: those frames are mid-walk.
7. Send one numbered list: part, view, what is wrong, what it should look like. No scores: bodies rated 7.0 blind and the owner called them ugly.
8. The builder never passes its own work. Send back a report without the receipt line.

## The owner's own words
- 23 Dec: "i think the problem is the proportions, the gap between the legs" and "also the proportions".
- 22 Dec, picking row D: "but we should keep the robloxian 2.0's hand and feet because its gonna be our style".
- 22 Dec, on row D's muscles: "the definition looks fake and it looks just like a black outline around each muscle and it just looks bad".
- 22 Dec, on the bodies in the place: "it looks so ugly".
- 22 Dec, on Silver's: "their one is blocky and chunky and detailed and looks good while our one looks skinny and thin".
- 22 Dec, on the Mammoth and Iron Vik frames: "the legs look weird here because its angled in a specific way for its walking animation in silvers gym".
- Earlier: "The starter (Robloxian 2.0) Character looks good but the stages characters that we did custom are so bad."
- Earlier: "The proportions are messed up, compare it to robloxian 2.0 . Especially the forearms".
- Standing: young bodies grow in bumps, not balls. Every person in a picture wears a tank and shorts, and the owner picks the clothing.

## Loose end
The vault clean-up session (`local_42062340-2023-40e4-8064-7418fdbe9aa8`) has my keep / not-needed list for the body folders. Limbs must confirm the `stock_grow_20dec` part before anything is deleted: `BodyAI/out` is not in git.
