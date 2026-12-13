---
tags: [gymarc, study, body, design]
date: 2026-12-14
---
# Silver's Gym body study, smooth Blocky growth (v8), and one focus

## The owner's words, 14 Dec
- "start working on the bodys in blender"
- "the starter character is the roblox blocky avatar ... the r15 blocky avatar"
- "watch everything in silvers gym clip frame by frame. u see how i start off with my blocky roblox character right? and then i showed some other npcs that are huge"
- "silvers gym is a underground gym as u see, but our game is so mixed and so random, we need to focus in like one thing and i already removed so many systems and changed so many things but the game is still not perfect"
- "the silver gym muscles has flaws too, it grows in blobs and not like smoothly. and also in silvers gym i played like 30 mins before already so i have some progress"
- (Studio screenshot of the default R15 Blocky rig) "this is how model looks like in studio"

## What I watched
`C:\Users\kaung\Videos\Captures\Roblox 2026-12-14 00-09-36.mp4` (3:28): every second as a contact sheet, plus full-size frames of the body moments. Key frames: [[Art/BodyMid/silvers_frames/silvers_bodies_key_frames.jpg]].

| Time | What happens |
|---|---|
| 0:00-0:17 | Roblox home → search "gym" → [UPDATE 2.5] Silver Gym (880 active, 92%) → chrome SILVER GYM logo loading screen |
| 0:18-0:41 | Intro walk down a lit concrete staircase ("IRON", "grind", "SG" graffiti) into ONE dark underground gym; logo over the gym, then Play |
| 0:42-0:52 | The owner's character (about 30 min of progress): the **Blocky R15 body is kept**; the muscles are lumps stuck onto the block faces (pec and ab bumps on the torso box, round biceps / forearm bumps on the arm boxes). Daily rewards. Other players' tags. |
| 0:53-1:19 | Pull-ups: "SELECT AN EXERCISE", PUSH bar, "PULL-UPS UP! LEVEL 1", "PUMPED · LATS · BICEPS · FOREARMS", out of stamina |
| 1:20-1:43 | Phone MENU → Flexfeed (an in-game Instagram), selfie camera with poses and filters, post your physique |
| 1:44-2:11 | Stats, settings, emotes, store (Starter Pack R$349, passes) |
| 2:12-2:47 | Squat: **the muscles being trained glow green on the body** (quads) every rep; "SQUAT UP! LEVEL 2 · NEW 1RM 93 LB"; "PUMPED · QUADS · GLUTES · HAMSTRINGS · LOWER BACK" |
| 2:48-3:25 | Playtime gifts, then **the giants**: named NPC bodybuilders standing in the gym, each with a weight total and a lock: Rookie Rico 850 lb, Barbell Beck 5,000, Iron Pup 25,000, Mammoth 100,000 ("100,000 pounds. Then we talk."), Silver 500,000 ("It's my name on the door. Total 500,000 and I'll give you a shot."). "LOCKED · 499,732 LB TO GO", a Lift-off prompt. |

### What it means for our bodies
- **Start = the default R15 Blocky avatar, exactly.** The giants are the end: fully rounded, huge, 3-4x the player's width.
- **Their flaw (owner): growth comes in blobs.** Lumps appear on the boxes instead of the body growing. This is what we beat.
- **Our answer, v8 (built today):** every part is the exact Blocky box (sizes read from Studio's default R15 Blocky), on a coarse faceted grid. Muscles are wide, overlapping smooth fields that push the box's own surface out, scaled by growth `g`: `g = 0` is the plain Blocky avatar, and it swells continuously from there. Joint ends stay flat (clean elbows, knees, wrists). It is the same `base + g × displacement` model the game's MuscleRig already runs, so it can grow every set instead of in steps.
  - Script: [[Art/BodyMid/build_body_morph.py]]. Renders: `Art/BodyMid/morph_front.png`, `morph_three4.png` (growth 1.7 / 1.0 / 0.5 / 0 from left to right in the 3/4 view).
  - Exports `body_blocky_g000/050/100/170.glb`, R15 part names, **3,532 triangles** at every growth (handoff budget 2,500-4,000).
  - Not yet in Studio (needs the Founder lock, separate asset IDs, and the MuscleRig hook-up).
- Earlier tries the same day, kept for the record: v1-v5 organic loft (`build_body_mid_v5_organic.py`, matched to Gemini's turnaround `sheet_gemini_turnaround.png`) lost the Blocky identity; v6-v7 box + stuck-on hulls = Silver's blob flaw. Both rejected by the owner's direction.
- Hands: the Blocky slab hand stays as the starter hand (the owner said the stage-sheet paddle hands "look super weird").

## One focus (owner: "we need to focus in like one thing")
Silver's Gym is one sentence: **one underground gym, you lift, your body grows, you beat the next named giant.** Everything on screen (the staircase intro, the dark gym, the green muscle glow, the PUMPED line, the giants' locks, even Flexfeed for showing off your body) serves that sentence.

**Proposed GYM ARC sentence:** *Lift → your Blocky avatar visibly grows (smoothly, every set) → beat the next giant.*

The filter for every system: **keep it only if it makes you lift, makes you grow, or gets you to the next giant.** Applied:
- **Keep and make central:**
  - lifting, plates and bars;
  - smooth body growth (v8), plus a green "this muscle is growing" glow on the lifting muscles;
  - one ladder of named giants standing IN the gym. We already have bosses and lift-offs; make them the ladder with a lock line, "X LB TO GO".
- **Keep as support:** Store, daily or playtime gifts, auras (they decorate the body).
- **Park or fold in (proposal, the owner decides):** anything whose own loop isn't lifting, growing or giants:
  - the Gem Mine as a separate activity;
  - town wandering between far-apart gyms;
  - the Christmas side-objects outside the gyms;
  - parallel progress tracks (Alter skins are already being retired).

  One place, one mood: the Pro gym as the home, giants inside it.
- The body is the reward the player sees every second, so the body work above is the first piece of the focus, not a side task.

## Later the same day: smooth shading + full anatomy detail (v9)
Owner: "silver gym muscles look smooth and actually good but in our one, its like low poly" and "their muscles has tons of details ... even the tiniest muscles in human anatomy showing and almost every muscle fibre".
- v8 is now **smooth-shaded** (crisp only at joint-end rims). The grid is a bit denser and the shorts hem is a clean cut: **4,228 tris**. Faceted low-poly stays a props-only rule.
- **v9 detail = a baked normal map**, because detail at that level would need roughly 40K tris on the mesh (like the current torso). [[Art/BodyMid/build_body_detail.py]]:
  - a dense copy of each part gets every small muscle: three delt heads, biceps long/short, triceps long/lateral plus the tendon flat, brachialis, brachioradialis, forearm extensor/flexor strips, pec clavicular/sternal, serratus fingers, obliques, abs, sternum and linea alba grooves, traps, rhomboids, infraspinatus, teres, lats, erector columns, the four quad parts with the teardrop, adductors, two hamstrings, two calf heads, soleus, tibialis;
  - the grooves between them, plus fibre striations along each muscle;
  - all of it is baked to a 512 px tangent normal map per part (`normal_<Part>.png`).
  - Renders: `Art/BodyMid/detail_v9_pair.png`. In Roblox it goes on SurfaceAppearance.NormalMap; this is a smooth mesh, so the props PBR lesson doesn't apply. Judge it in Play.
- To do: stronger pec/delt/lat mass at Mid, a growth-scaled map (bake per stage, or blend two maps), skin colour/cavity, then Studio (lock, new asset IDs).

## 14 Dec (late): 25-spurt ladder test, triangle audit, why Silver's Gym muscles look better

**The in-game triangle counts today (read from Studio, MuscleData.Index + BodyStages/LimbStages):**
- **Your own character** (live EditableMesh morphs): UpperTorso 39,900. Each UpperArm 13,728. Each LowerArm 8,256. Each LowerLeg 8,256. Each UpperLeg about 11,200 (quads, hamstrings, glutes, plus the shorts copies). That is about **122,700 tris**.
- **Every other player** (static stage meshes): torso front+back 9,972, arms 6,864, legs 6,700, forearms+calves 7,264, waist 158. That is about **31,000 tris**.
- Every stage (g000…g100, monster) has the same count, because they are morphs of one mesh.
- Owner's decision (14 Dec): **the new body may use 10-15k tris**, not 4k.

**Ladder test** (`Art/BodyMid/lineup_25.py`):
- What it does: the v9 detail body. Muscle definition saturates at about 1.8, then the cross-section is scaled per spurt (width + depth, V-taper on the torso).
- Results: `lineup25_{front,three4,back}_grid.png` (GS 0, 2, 5 … 25).
- **Verdict: rejected by me.**
  - GS0–GS8 read fine.
  - From GS11 on, the parts turn into wide flat stacked slabs ("pancakes"). There is no taper, no round masses, and it reads nothing like a giant.
  - Scaling a displaced box cannot make the late stages.

**Why Silver's Gym muscles look better with far fewer tris** (from the key frames of the 00-09-36 clip):
1. **Each muscle is its own full round volume** (ellipsoid / clay lump) that overlaps its neighbours. Where two volumes meet there is a **deep crease with an undercut**, and the light and the shadows make the separation. Our muscles are a displaced grid (a heightfield on a box). A heightfield can never undercut, so every separation is a shallow slope, however many tris it has. **That is the whole difference: form, not tri count.**
2. **Smooth normals, matte, moody light.** Dark gym, top lights, high roughness. Round forms get a big soft highlight plus a dark core shadow. No fine fibres: the forms are big and readable.
3. **The giants are sculpted bodies made of a few huge rounded masses** (delts, traps, pecs, lats, arms, quads), overhanging each other and exaggerated. They are not boxes scaled up.
4. Their flaw (owner): the player's lumps are stuck-on blobs that pop in. We keep our smooth growth and take their volume method.

**Next build (per the roblox-3d-model-from-sheet skill, design first):**
- Gemini turnaround sheets for 6 key stages (GS0, 5, 10, 15, 20, 25) of the Blocky avatar growing into a giant, then measure them.
- Build each muscle as an overlapping smooth volume (union, voxel remesh, decimate to 10-15k), keeping the Blocky head, hands, feet and the R15 joints.
- Growth = scaling and moving the volumes between the key stages (smooth, never pop-in).
- The baked normal map keeps the small anatomy.

## 14 Dec: body ladder design sheets (ChatGPT, owner's choice)

- Location: `Art/BodyMid/sheets/`.
- Chat: "Create Roblox Bodybuilder Sheet" (ChatGPT, owner's account).
- References attached:
  - `ref_blocky_gs0.png`: our exact R15 Blocky render;
  - `ref_giants.jpg`: Silver's Gym giants.
- Sheets:
  - `gymarc_body_front_v1.png`: 6 stages. Blocky → lean → fit → big → huge → giant (about 4× as wide, about 2× as tall). The head, square hands, square feet and grey shorts stay the same. Smooth overlapping clay volumes. **Good.**
  - `gymarc_body_back_v1.png`: same sizes and spacing. Traps, lats V-taper, erectors, glutes, hamstrings, calves. **Good.**
  - `gymarc_body_side_v1.png`: depth reference only. The arms hang in front of the torso and the read is muddled. Use it for chest/back and leg depth, not for the arms.
- Stage map: sheet figures 1–6 = GS0, 5, 10, 15, 20, 25. The meshes in between morph between neighbouring key stages.
- Measuring: `sheets/measure_sheet.py` (widths per 5% height band, in head widths). Figures 5 and 6 touch on the front sheet, so split them at the gap column before measuring.
