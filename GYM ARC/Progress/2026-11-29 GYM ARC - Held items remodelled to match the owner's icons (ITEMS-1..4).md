---
tags: [gym-arc, progress, items, models, review-loop]
date: 2026-11-29
---

# Held items remodelled to match the owner's icons (review rounds ITEMS-1 to 4)

Follows [[2026-11-29 GYM ARC - Christmas Phase 3 winter look in the town gyms (WINTER-1..4)]]. Owner: "these look very bad like the titan serum character & every item models" and "i want the game to be perfect, and every details too". Last save: **v2152** (Studio, not published; pre-save steps done).

## What changed
- **All 14 held models rebuilt** as low-poly Blender meshes copying the owner's own icon pictures (`Boosts.Art`, unchanged): Creatine, Protein Powder, Supplements, Pre-Workout, Mass Gainer, Elite Pre-Workout, Whey Isolate, BCAA, Starter Boost (tubs with the icon's lid, neck ring, label band, bottom ring and raised emblem), the blue Shaker (loop + spout), Coconut Water (straw + leaf, no umbrella), and the serums as ornate flasks:
  - Titan Serum: round gold flask, dark bands with gold trim, gauge with a red needle, T shield.
  - Monster Mix: purple/green jar, metal straps with gold rivets, cyan accent ring, three glowing vent posts, claw hex plate.
  - Beast Formula: red cone flask, silver spiked base and trims, horns, glowing red diamond eye.
- Script: `GYM ARC/Art/HeldItems/build_helditems.py` (v1 kept as `build_helditems_v1.py`); per-item glbs in `per_item/`. Templates: `ServerStorage.HeldItems.Models` (GainsSupp / StaminaSupp are clones of Whey / BCAA). Backup of the old Part models: `ServerStorage.HeldItemsModels_Before29Nov`.
- `ItemService.buildHeld`: label turned 65 deg outward (`HELD_YAW = -65`; +50 pointed it inward), plus per-template grip attributes `HeldYaw` / `HeldPush` (Beast Formula: -10 deg, 0.18 studs) so wide items don't clip the fist.
- Serum glass is SmoothPlastic at 0.62 transparency, never Glass (Glass hides see-through things behind it, 2 Nov hotfix rule); each liquid has a PointLight.
- Also done this stretch: TITAN SERUM shop card is a static cut-out picture (`TitanPreview`, old module in `ServerStorage.TitanPreview_Before29Nov`); the daily streak card pauses the toast lane (`Notify.Hold`).

## Review loop (ChatGPT; Gemini hit its daily limit, resets 5:28 AM)
| Round | Icon match | Model quality | In hand |
|---|---|---|---|
| ITEMS-1 (first remodel, not matching the icons) | - | 8.0 | 7.6 |
| ITEMS-2 (copied the icons) | 9.1 | 8.5 | 8.7 |
| ITEMS-3 (serum trims, rivets, needle, brighter labels, grip +15 deg) | 9.3 | **9.0** | 8.6 |
| ITEMS-4 (Beast grip fix) | **9.3** | **9.0** | **9.3 PASS** |

Gemini scored ITEMS-1 at 7.1 / 6.3; its ITEMS-2+ score is still owed (limit). Collages: `GYM ARC/Assets/review_items/review_items_R2.png`, `R3`, `R4_hand_beast.jpg`.

**Lessons** (in the skill `roblox-3d-model-from-sheet` section 5a):
- If the picture is the owner's art, the model copies the picture, never the other way round.
- A concave n-gon emblem made Open Cloud fail with "Unknown Error"; use convex pieces and one glb per item.
- A Blender front view from +Y shows +X on the viewer's left; mirror the details to match the picture.

## Later (owner: "okay change it")
- Starter Boost (the 2x EXP Boost item: double gains for 30 min, from the Starter packs) now carries a raised gold "2X" on a dark plate under its bolt, like its icon (convex pieces, `badge2x` in the build script). Checked in Studio; not checked in hand (Play starts on fresh data with no items).

## Still open
- Gemini's score for the held items (after 5:28 AM).
- Phase 7, phone HUD sizes, the mine at night, retaking the Frost/Gingerbread card pictures.
