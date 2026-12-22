---
date: 2026-10-21
tags: [gymarc, progress]
status: done
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# 2026-10-21 GYM ARC Trainer outfits and gear

Prompts: prompt 34 (trainer outfits and gear meshes, merged here), [[2026-10-21 GYM ARC Prompt - Trainer clothes look ripped]], [[2026-10-21 GYM ARC Prompt - Trainer portrait export]]. Feature: [[GYM ARC - Personal Trainers]]. Later changes to shoes: [[GYM ARC - Sneakers]] (all shoes removed 23 Oct).

## Why
The trainers' clothes and gear looked bad (flat square box shorts, blocky belts and harnesses, shirts that looked ripped). Kids' game: clothing fully covers; nothing that looks like underwear or a harness.
**Cause of the ripped look:** the stage meshes' sideways texture mapping jumps at every corner of the classic template (1 triangle in 5). Details: [[GYM ARC - Muscles and Bodies]].

## What exists
- **Outfits:** one solid color per outfit on the muscle pieces (no classic Shirt / Pants), sleeves to the elbow / wrist, shorts to the knee (the shorts piece alone looked like underwear), no seams, gaps or white lines at any size. Coaches 1-4 had shoes then. The muscle meshes only take solid colors cleanly, so no trims (stripes, zips, collars); the detail is in the gear.
- **Gear meshes** (the planner's .glb files, imported by the owner, in `ReplicatedStorage.GearMeshes`; sources `C:\Users\kaung\Downloads\gym_arc_gear_meshes\`): belts, wraps, knee sleeves, straps, whistles, fitted to the muscles on each client, welded so they follow animations, CanCollide/CanTouch/CanQuery and CastShadow off.
- Trainers: whistles for coaches 1-4, Rex and Duke belt + wraps, Volta belt + knee sleeves (harness removed), Atlas gold cuffs + gold waistband.
- Players' shop gear uses the same meshes; gear level colours: Basic black, Pro red, Elite silver, Champion gold.
- **Followers:** a trainer clone made before his template had fully arrived missed a leg, hair and gear; the client now waits for it.
- Portraits for the planner: 16 PNGs in `Downloads\gym_arc_trainer_portraits\` (shot with the new outfits).
- Tests: all suites pass (the trainers suite checks outfits and whistles).

## Open (needs the owner, as of 21 Oct)
- Players' own avatar shirts still tear on other screens (same stage meshes). Fix = re-export the stage meshes with clean texture seams for the owner to import. Wanted?
- No trims on clothes (see above). OK?
- The mass monster gear test used a trainer body (the player's live body didn't grow from the test setting in that run).

## Screenshots
![[GYM ARC/Screenshots/trainer_outfits/01_sam_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/01_sam_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/02_nia_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/02_nia_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/03_lou_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/03_lou_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/04_rex_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/04_rex_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/05_duke_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/05_duke_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/06_volta_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/06_volta_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/07_shadow_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/07_shadow_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/08_atlas_front.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/08_atlas_side.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/player_gear_g000.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/gear_gmon.jpg]]
![[GYM ARC/Screenshots/trainer_outfits/portraits_sheet.png]]
