---
tags: [gymarc, research, plates, barbell]
date: 2026-12-06
---
# Real weight plates and barbells: what they look like (study before the rebuild)

Owner, 6 Dec: "study about weight plates and bar first because u dont know what to do rn" / "ALWAYS STUDY ABOUT IT BEFORE DOING IT".

## Olympic barbell (men's)
- 2.2 m long, 20 kg. Shaft 28 mm thick, sleeves 50 mm (plates have a 50.4 mm hole). Women's bar 2.01 m, 25 mm shaft.
- Parts, outside in: **end cap** (a flat disc, often with the brand) -> **sleeve** (~415 mm, where the plates go, smooth or grooved) -> **collar** (a wider ring that stops plates sliding in; also where the sleeve spins) -> **shaft** with **knurling** (rough crosshatch grip zones) and two **knurl marks** (smooth rings 32" apart on Olympic bars; men's Olympic bars have no centre knurl).
- Finishes: shaft black (cerakote, black oxide, e-coat) or bare/satin steel; sleeves **bright zinc / bright chrome** (silver, near-mirror) or **hard chrome** (satin, subtle). Polished sleeves are the "premium" look; never white plastic.
- Sources: [garagegymreviews barbell anatomy](https://www.garagegymreviews.com/barbell-anatomy), [Rogue barbell components](https://www.roguefitness.com/weightlifting-bars-plates/barbells/barbell-components), [REP barbell finishes](https://repfitness.com/blogs/guides/what-are-the-different-barbell-finishes), [Torokhtiy bar dimensions](https://torokhtiy.com/blogs/guides/olympic-barbell-dimensions).

## Plates
- **Bumper plates** (rubber/urethane): every plate 10 kg and up is the SAME 450 mm diameter; heavier = THICKER (Rogue Echo 10/15/20/25 kg = 34/47/58/70 mm). A steel hub insert (a bright ring, sometimes bolted). Flat faces, square edges with a small chamfer, a slightly raised lip near the rim on many. Colours: 25 red, 20 blue, 15 yellow, 10 green, 5 white (kg); 45 blue / 35 yellow / 25 green / 10 white (lb, many brands). Printed: brand top and bottom, the weight left and right of the hub.
- **Iron / change plates**: diameter grows with weight (Rogue machined: 45 lb 448 mm, 35 lb 360, 25 lb 300, 10 lb 228, 5 lb 195, 2.5 lb 162). So a 5 lb plate is under half the size of a 45.
- **Grip (tri-grip) plates**: 3 handle cut-outs round the hub, raised rim.
- Sources: [Atletica bumpers](https://atletica.de/en/products/bumper-plates), [Rogue Echo](https://www.roguefitness.com/eu/rogue-echo-bumper-plates-with-white-text-eu), [Rogue KG Training 2.0](https://www.roguefitness.com/ca/rogue-kg-training-2-0-plates), [Rogue machined plates](https://www.roguefitness.com/ca/rogue-machined-olympic-plates), [Wikipedia: weight plate](https://en.wikipedia.org/wiki/Weight_plate).

## UTG (Untitled Gym Game) plates, why they look right
From [[Research/Untitled Gym Game play 2026-12-04/00 Untitled Gym Game - plate system, looks, buying (played)]]: flat discs with straight edges; the brand "UGG" top and bottom; the weight + KG left and right of the hub; a thin light hub ring; a worn rubber texture; heavier plate bands have their own SHAPE (grip plates). In the rack column each plate is a picture of the real plate seen face-on.

## Roblox: how "premium shine" is done
- Real gloss comes from **SurfaceAppearance** (RoughnessMap ~0.1 for glossy lacquer, MetalnessMap white for chrome) under Future lighting, with `Lighting.EnvironmentSpecularScale` high enough to see environment reflections (ours: 0.35). The old **Reflectance** property is not meant for this; it shows as flat dark-light-dark bands (the "ugly shiny" the owner saw). Sources: [Roblox docs: surface appearance](https://create.roblox.com/docs/art/modeling/surface-appearance), [material reference](https://create.roblox.com/docs/art/modeling/material-reference), [DevForum: indoor reflections](https://devforum.roblox.com/t/better-indoor-reflections-live-for-future-lighting/1365721?page=5).
- `SurfaceAppearance.AlphaMode = Overlay`: where the colour map is see-through, the part's own Color shows. So ONE texture (white print + steel hub on a clear body) serves every plate colour.

## Ours before (6 Dec)
![[2026-12-06 ours_bench_bar_before.jpg]]
- Shaft: black, no knurling. Sleeve past the plate: a white plastic-looking tube, no end cap. Collar: a dark ring.
- Plate: a plain blue disc, rounded edge, no print, no hub insert; every plate the same size; shine from Reflectance.

## Build plan
1. One plate mesh (Blender, UV'd): flat faces, square edge + small chamfer, raised lip ring, recessed steel insert. SurfaceAppearance (Overlay): "GYM-ARC" top and bottom, steel hub; roughness 0.12 lacquer, metal hub.
2. Sizes by weight like iron plates (45 biggest, 5 about 45% of it); grip plates keep their cut-outs.
3. Bar: satin steel shaft with knurl texture + knurl marks, a collar ring, bright metal sleeves with an end cap, both ends always visible.
4. UI plate pictures = renders of the SAME plate mesh, face-on, so UI and 3D match.

## Owner's "tuff" plate references (6 Dec, later)
Owner sent 6 photos (Torque on a plate tree, Rogue fleck 45 LB, Fringe Sport swirl, Vulcan camo 45, a black/teal speckle "FITNESS" 40 LB, Ritfit camo set): "these weight plates look tuff". What they all share:
- **Brand huge, arched round the top AND repeated upside-down round the bottom** (letters ~13% of the diameter, each arc ~120 degrees, in the outer band).
- **Weight left and right of the hole, stacked**: big number, "LB" under it; the right copy is the left one turned 180 degrees.
- **A thin ring at about half the radius** (the recessed centre / moulding line).
- **Plain chrome insert**, no bolts.
- **Pattern on the rubber**: black camo blobs on a colour (Rogue, Vulcan, Ritfit), small coloured flecks on black (FITNESS), swirl (Fringe). Torque: solid colour with yellow text.
- Square edge, flat face, the text in one contrasting ink (white, or yellow / teal).
Built to this in `Art/Plates/plate_tex.py` v3 (camo on the coloured bumpers, flecks on the black 65 / 100 LB plates).

## Moulded detail (6 Dec, owner: "im pretty sure that 5-45 lb plate is not just a flat plate and it have some designs and details in the model")
Our v6 bumper was a flat disc with the ring, brand and weight only PAINTED. Real moulded plates (Rogue training / HG, Titan, Sunny, Tru Grit; the owner's 6 "tuff" photos; Olympic iron plates) carry the detail in the RUBBER. Sizes as a share of the diameter D (45 LB: D 450 mm):
| detail | real | share of D | in our mesh |
|---|---|---|---|
| square outer edge, small chamfer | ~3 mm chamfer | 0.6% | 0.5% chamfer, edge stays square (owner: "they dont need rounded edges") |
| **rim lip** on each face (raised band at the edge, "for easy handling") | ~25-30 mm wide, ~2-3 mm proud | 6% wide, 0.5% proud | r 0.465-0.5, proud ~1/8 of the thickness |
| **outer band** (the lettering field) | flat | r 0.24-0.465 | flat, brand + weight sit on it |
| **stepped / recessed centre** (the "ring at half the radius" = the step edge, the reinforcing inner disc) | ~2-4 mm down | step at r ~0.24 | recessed ~1/8 of the thickness, a 45 deg step wall |
| **raised lettering** (Rogue training plates: raised; Rogue LB 2.0: debossed) | ~1-1.5 mm proud | 0.3% | brand + weight raised ~1/10 of the thickness (exaggerated so it reads at game distance), print ink only on the tops |
| **groove ring** round the hub | ~3 mm groove | r 0.14 | one V groove just outside the insert |
| **steel insert** (hub), proud of the rubber, bevelled lip, no bolts on the owner's refs | 50.4 mm bore, ~110 mm insert | bore r 0.056, insert r 0.125 | proud ~1/6 thickness, bevelled lip |
- Top Roblox gym game (Power Lifters, `Gym games study 2026-12-04/09_powerlifters_plate_closeup.png`): a coloured raised **rim band** (yellow on the green 10 KG), a recessed face, a proud grey hub, the brand arched in the band and the weight left and right. The rim band is what makes it read as a real plate at a glance; text there is only painted.
- Iron change plates (5, 10 lb) have the deepest moulding (a raised outer rim and raised letters in a deep recess); we keep one bumper style across 5-100 so the set matches, scaled to each plate's real size.
- Sources: [Titan 45 lb crumb bumper (raised lip)](https://titan.fitness/products/45-lb-single-crumb-rubber-bumper-plate), [Rogue LB Training 2.0 guide (recessed letters)](https://support.roguefitness.com/hc/en-us/articles/47269376266388-Product-Guide-Rogue-LB-Training-2-0-Plates), [Rogue black training plates (raised letters, rim stripe)](https://www.roguefitness.com/ca/rogue-black-training-lb-color-stripe-plates), [Bells of Steel 45 lb bumpers](https://www.garagegymreviews.com/?p=155667), [Wikipedia: weight plate](https://en.wikipedia.org/wiki/Weight_plate).
- Built in `Art/Plates/plate_mesh_v2.py` (one mesh per weight; the letters are traced from the print map so the ink lands on them).
