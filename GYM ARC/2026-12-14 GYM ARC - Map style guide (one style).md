---
tags: [gymarc, map, style, overhaul]
created: 2026-12-14
---
# GYM ARC: map style guide (one style for every gym)

> **Superseded in part (14 Dec, owner):** the map look is now the "late-night premium gym": charcoal concrete, dark oak, matte black steel and chrome, ONE warm amber/brass accent, red only on the logo; no white walls, yellow floor lines, green zones or red carpet; warm 3000K pools of light; real counters, not cartoon stalls; Christmas = one tree plus one warm light wall, gone 27 Dec. The red neon accent line and the white walls below no longer apply. Spec: "The look of World 1" in [[2026-12-14 Progression replan]]. The ONE BIG GYM layout (v3796) stays; only its finish changes.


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
| Floor | `#6E737A` mid grey (part 2; `#2F3338` went black at graphics 1) | Rubber (or Concrete if it was) | every gym floor (was grey rubber, wood planks, pavement) |
| Zone mats | `#4E545B` plain Rubber (no rubber-crumb variant: it renders black at graphics 1) | Rubber | big station/zone mats |
| Sign plates | `#1C1F22` panel, red `#E8283C` outline, charcoal metal frame | SurfaceGui | zone signs, perk boards, desks, wall TVs (were navy + gold) |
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

## Graphics level 1 (most players) — checked 14 Dec, part 2
Edit quality Level01 + the LowGraphicsLights light cut (point x0.15, spot/surface x0.4) + each gym's runtime exposure/fill. Findings and fixes:
- The `#2F3338` floor went near-black and black machines vanished into it -> floor `#6E737A`.
- Zone mats with `GA_RubberCrumb` rendered black whatever their colour -> plain Rubber `#4E545B` (22 mats; old variant in attribute `MS_MV`).
- Rule: **judge every map colour at graphics 1 with the low-graphics light cut.** Black props need a mid-grey floor under them; textured MaterialVariants darken a lot at low graphics.
Shots: `Screenshots/map_style_2026-12-14/g1_*`.

## Part 2 done (v3786)
- Powerlifting front facade brick -> dark charcoal brick `#3E4247` (was red brick inside the new white-panel room).
- 96 navy sign/desk/screen panels -> charcoal with red outline; 7 gold sign frames -> charcoal metal.
- VIP machines: pale-blue frames -> white `#E6E8EB`, navy platforms/pads -> charcoal (plates and bars untouched).
- Tool: `MapStyle14Dec.All2()` re-runs everything; `UndoAll()` + `UndoSigns()` revert.

## Part 3 (v3787): every wall one tone
Owner: "do u not see the wall color differences". Wall pieces OUTSIDE the gym shells had kept old tones: Pro glass-wall headers/piers + the ProPanelTop band (blue-grey #68727B), Starter/VIP glass-wall headers + piers and the Starter window units inside `Xmas.Windows` (old grey #908C82 / #68727B), Members entrance walls, the street front `Town.GymFront` (terracotta parapet, cream fronts, gold trims), plus mixed MaterialVariants on walls. Now all `#C3C6CB` Concrete with no variant; Golden Era corner stones/dentils/lintels charcoal; street-front sign plates charcoal + red edge.
- Rule: find walls by **what the player sees** (raycasts from inside every room at several heights), never by folder names: decor folders (Xmas, Windows, GlassWall) hold walls too.
- Tool: `MapStyle14Dec.WallSweep()` (in `All3()`).
- Owner, 14 Dec: "we can change entire map too, im reworking the entire game": the whole map (town included) may be restyled to this guide.

## Part 4 (v3788): the town is one city
Owner said yes to restyling the town. The town was a pastel cartoon town (yellow, coral, mint, sky-blue facades, beige pavers, blue backdrop towers) next to charcoal/red gyms. Now one city set:
| Job | Colour |
|---|---|
| Light facades (was cream, yellow, coral, pastel) | `#C3C6CB` (= gym wall) |
| Mid facades (was mint/green, pale blue) | `#8A8F96` |
| Dark facades / backdrop towers (was blue) | `#4A4F56` slate, `#3E4247` charcoal |
| Brick (every red/orange brick or coral plaster) | `#6B2A2E` oxblood (red family = the accent) |
| Paving (was beige/sand pavers) | `#A3A8AE` light, `#7E838A` dark (keeps the pattern) |
| Small props (bins, carts, signpost tips, doors, court) | `#24282B` charcoal; awnings red `#C42332`; court `#3E4247` |
| Coloured neon | red `#E8283C` |
Kept on purpose: Hall of Fame (white + gold landmark, gold = UI CTA, rarer looks better), Beach + Beach Gym (themed: sand, wood, blue canopies), Gem Mine, wood (benches, runway, sauna), trees and grass, white vertex-coloured meshes (lamps), textured umbrellas, Xmas decor, Pump Shop's own sign/DNA lab.
- Tool: `MapStyle14Dec.Town()` (in `All4()`), old colours in `MS_Color`. 1,478 + 169 parts.
- Checked at graphics 1 (`g1_town_after.jpg`): reads clean, nothing goes black.
- Shots: `town_*_before/after.jpg`.

## Part 5 (v3789): beach + Gem Mine
Owner: "the beach and gem mine too".
- Beach Gym floors: pale blue / peach rubber-crumb (crumb goes black at graphics 1) -> plain Rubber `#6E737A` floor and `#4E545B` mats. Peach canvas shades -> red `#C42332`, cream canvas -> `#E6E8EB`.
- Beach props: coral umbrellas/chairs/surfboards -> red, blue -> charcoal, yellow -> light.
- Gem Mine: brown dirt tones in the rock dressing -> slate greys (`#2F3135`, `#3E4247`, `#4A4F56`), so the cave is one grey rock with red mat lines and the crystals as the only colour.
- Kept: sand, water, palms, wood decks/fences/timber, crystals, machines, Xmas.
- Tool: `MapStyle14Dec.BeachGem()` (in `All5()`). Shots `beach_*`, `gem_inside_after`, `g1_beach_after`.

## Not done (judged not needed now)
- Pro yellow foot plates and Members red frames: kept (yellow = the UI's gold action colour, red = the accent).
