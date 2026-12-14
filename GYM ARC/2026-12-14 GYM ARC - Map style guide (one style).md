---
tags: [gymarc, map, style, overhaul]
created: 2026-12-14
---
# GYM ARC: map style guide (one style for every gym)

Owner, 14 Dec: "we gotta work on changing our map to one style too so that it actually fits our game".
Benchmark: Silver's Gym. Its underground gym (white wall panels, black ceiling and columns, red neon lines, white strip lights) and its Genes screen use one palette, so the map and the UI read as one world ([[2026-12-14 GYM ARC - Silver's Gym body study (YouTube)]], Genes screen section).
Our UI is now the calm charcoal kit ([[2026-12-14 GYM ARC - GUI calm pass (every window)]]): charcoal `#1C1F22` / `#24282B`, warm-white text, red close, gold active/CTA, green GO. The map takes the same base and ONE neon accent.

## The style in one line
**A lit arena gym: light panel walls, black ceiling and steel, dark rubber floor, ONE red neon line, white strip lights. Red marks where you train.**

## Palette (used by `ServerStorage.Tools.MapStyle14Dec`)
| Job | Colour | Material | Where |
|---|---|---|---|
| Walls (big panels) | `#C3C6CB` light grey | Concrete | every gym's inner walls (was grey concrete, navy-grey, red brick, cream plaster) |
| Structure (steel walls, columns, beams) | `#24282B` charcoal = UI card | Metal | dark wall cladding, columns |
| Ceiling | `#17191C` near-black | keeps Concrete/Metal | every gym ceiling (wood ceilings -> Concrete) |
| Floor | `#2F3338` dark charcoal | Rubber (or Concrete if it was) | every gym floor (was grey rubber, wood planks, pavement) |
| Small trims, window frames | `#1C1F22` = UI surface | Metal / SmoothPlastic | mullions, skirting, frames |
| **Accent (the one neon)** | `#E8283C` = UI red | Neon | wall lines, window-base lines, floor strips (was white, cyan, violet, gold) |
| **Station outlines** | `#C42332` matte red | SmoothPlastic | floor outlines round every machine (was gold, yellow, white) |
| Light | white (unchanged) | Neon strips + lights | ceiling strips and lamps stay WHITE (energy, not cozy) |

Kept on purpose (they are content, not map): machines and their colours, plates, Christmas decor, crystals (the gems), North Star stand, posters/boards, NPCs, red carpets (already the accent), gold pendant lamps in the Golden Era (premium touch, few).

## Lighting
- **One grade for every gym:** `Config/GymLighting.Look` = tint `#F8F9FC`, brightness 0.02, contrast 0.10, saturation 0.08 (Starter, Pro, Powerlifting, Members, VIP, Golden Era, Gem Mine, Hall of Fame). The old per-gym looks (Members warm, VIP cool, Golden Era sepia, Gem Mine crystal) are gone.
- `GymMoodClient` moods keep only each gym's **brightness** (exposure, indoor fill, haze); their colour is neutral now.
- Outdoors (town, beach) keeps the daylight look and the base `GymGrade`.
- Owner rules kept: grinding rooms are bright arena light, never dark or cozy (30 Nov); no bloom/exposure raise (6 Dec).

## Rules for anything new on the map
1. New room / gym: run `require(ServerStorage.Tools.MapStyle14Dec).All()` after adding its shell to `M.Roots()` and `M.GymModels()`; add its floor height to `M.FLOOR_Y` if its walls reach below the floor.
2. One neon colour on the map: red `#E8283C`. White neon only for light fixtures. No cyan / violet / gold neon lines.
3. **Never recolour white light strips to warm white:** neon lights the room, and warm-white ceiling strips turned the whole Pro Gym brown (tested 14 Dec, shot `Screenshots/map_style_2026-12-14/pro_brown_mistake.jpg`).
4. Stations are marked with red floor outlines; nothing else on the floor is red except carpets.
5. New props: faceted low-poly Blender mesh (roblox-3d-model-from-sheet), coloured from this palette: charcoal/black body, light grey panels, red as the only accent.
6. Undo: `MapStyle14Dec.UndoAll()` puts back every part's old colour + material (stored in attributes `MS_Color` / `MS_Mat`).

## Before / after (Edit mode, no runtime grade)
`Screenshots/map_style_2026-12-14/`: starter, pro, power, golden, gem `_before` / `_after`, plus members_after, vip_after.

## Not done yet (next passes)
- Zone signs and boards that are navy + gold plates (Pro "LEGS" signs, "+20% GAINS" boards): restyle to charcoal + red edge with the UI kit art.
- Machine accent colours (yellow foot plates in Pro, light-blue VIP frames, red Members frames): unify to black + red trims, through the machine builders.
- Town exteriors (gym fronts, Pump Shop, street): a red line + charcoal sign band on every gym entrance.
- Beach Gym (outdoor wood) and Gem Mine rock stay themed; only their accents follow the guide.
