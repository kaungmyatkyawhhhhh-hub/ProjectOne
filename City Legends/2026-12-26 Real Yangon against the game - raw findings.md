---
tags: [city-legends, realism, list]
created: 2026-12-26
---
# Real Yangon against the game: the raw findings (26 Dec 2026)

Four readers compared the notes from the owner's own clips and photos with what the notes and the code say is in the game. **Nobody looked in Studio for this**, so yes / no comes from notes and code.

The list in plain words, with the order and what is done: [[2026-12-26 Everything that makes it real Yangon - the list]].

GENERAL = common knowledge, not seen in a clip.


# Roads and streets

Sources: "cat" = clip catalogue/re-watch notes (IMG_0797-0822 night, 0929-0936 day). "still" = I looked at the frame myself. "survey" = 2026-11-16 street detail survey (photos). "No" = not found by grep in `src` and `tools/yangon` or in the built notes. I did not check Studio.

**5**
- Kerbs at corners, islands and parking edges in dirty matte red/white blocks, about 0.5-1 m | 0932 0:36, 0930 1:45, Sule Street View 2020 (stills) | no: all 1,532 repainted plain concrete on 27 Nov after the owner called red/white "not realistic"; kept only on Pyay/Kabar Aye planted medians (merged log 597+) | owner's yes first; then corners and islands only, recolour or split kerb mesh
- Road is sun-bleached mid grey, about 125-150 | 0929, 0930, 0932 cat | no: near-black charcoal, the owner's own swatch (24 Dec Kabar Aye picture) | ask; tint only
- Wheel tracks: darker oily stripe per lane, more oil at stops; curved tyre marks over the zebra | survey 1A; 0929 107 s still | partly: side-street concrete yes, big roads "still not done" (Roads realistic surfaces) | broken transparent Beams from lane data, near camera
- Wires: 10-30 cables a span, tangled bundles, coils; 6-12 lines cross junctions | 0932 0:36 still; 0930 0:00; 0933 0:24-0:46 | partly: about 5 per span, none over signalled junctions; P1 6-14 | a few Beams at junctions
- Narrow median: white kerb blocks (about 1.2 m, small gaps), yellow line beside it, lamp poles, no plants | 0929 51 s still, 0:32 | no: smooth grey kerb with a bright lawn strip (24 Dec picture) | recolour grass to concrete on narrow medians, white block kerb

**4**
- Median fences: grey steel railing on a low white kerb (Sule Street View); pipe fence on yellow feet (0799 1:27); concrete barrier with yellow-black reflectors and white fence (0804 1:17-1:21) | stills, cat | partly: P1 0.2 km | one repeated fence mesh
- Twin-arm grey lamps down the median, 10-12 m, every 30-40 m | 0929 51 s, 107 s stills; 0804 81 s | partly: Pyay/Kabar Aye strips only, every 32 m | reuse `lamp2`
- Signals: separate red left-arrow head with its own countdown, main head with countdown, blue 4-lane arrow panel on the same arm | 0932 0:36, 0930 1:45 stills | partly: one countdown head plus panel (`YangonSignals.lua`) | second head on wide approaches
- Small signs: blue keep-left/pass-either-side disc on island noses, red STOP, blue cycle disc, yellow diamonds | 0932 0:36, 0930 1:45 stills; 0930 0:50, 0800 7.5 s | no | one pole mesh, one atlas
- Green bilingual street-name sign, arrow-shaped end, white post | 0934 0:10 still; 0929 0:56 | partly: P1 only, 54 poles/108 plates | extend P1 generator to other districts
- Yellow/black chevron board and striped nose at median starts | 0929 107 s still, 0:48 | no | one small mesh per nose
- Pavement: 2-3 m concrete slabs, joints 1.5-3 m, some grass edges; narrow and uneven on small streets | 0929, 0931, 0932 0:48; survey | partly: one fine concrete map, no joints | faint irregular joints; skip broken slabs
- Yellow hatched boxes at junctions and gores | 0804 0:13, 0:47, 1:11; 0929 1:10, 1:40 | partly: roundabout splitters and ramp noses only (`roads05_paint.py`) | paint mesh at big junctions
- Zebras worn ochre/yellow, white stop line before them | 0929 107 s, 0799 0:35 stills | yes | none; white zebras only at Junction City (0820) and Dala (0809)
- Night: road lit almost evenly, pale grey-beige, small sharp cold-white heads, some orange sodium | 0804 81 s still; 0797-0801, 0814-0818 | partly: 27 Nov frames still show black gaps; LampPools came later, result not seen by me. Owner rejected dim night light | widen/overlap LampPools

**3**
- Asphalt patches and tar-sealed cracks | 0929, 0930, 0932 | yes: in mesh (Roads realistic surfaces) | none
- Side lanes: pale concrete (180,180,175), 5-6 m, no lines, no footpath, soft grass/earth edge, cars on verge | 0934 | partly: surface yes, edges partly | grass-edge strip
- Trees in square pits; roots lifting paving | 0929 139-175 s; 0932 0:48 | partly: trees yes, pits/roots no | flat dark square mesh
- Sule: ochre concrete bench-planters round clipped trees, cars parked behind the kerb | Sule Street View still | no | one planter mesh, repeated
- Traffic police booth, striped roof, on a red-white island | 0929 2:16-2:32 | no: "Not built, on purpose" (P1 note) | one mesh at 5-10 junctions
- Bollards: red-white posts (0929 1:34), white post row (2:08), orange flexible posts in hatching (0802), red-white concrete blocks (0932) | cat | no, only at venues | one mesh, two colours
- Flyover centre line white, double | 0929 1:12-1:32; 0800 7.5 s | partly: single white in a 27 Nov frame; generator writes double yellow | keep white at next bake
- Flyover edge: cream parapet, metal top rail; yellow-black pier guards | 0799 1:57; 0800; 0807 0:13 | partly: plain parapet seen, rail and guards unknown | rail Beam, stripe texture
- Shop fronts: royal-blue lit fascias, fairy-lit columns, warm LED bars | 0797-0799 | partly: awnings and coloured fascias yes, lights unknown | night texture on fascias
- Street life: parasols, green tarps, carts, stools | 0815; 0931 24 s; 0933 | partly: P1 and Night Market | extend tidy clusters to a few corners
- Billboards: about 12 x 4 m, one post, few, open places | 0929 69 s; 0799 1:57 | yes, probably: 111 fixed places (see questions) | none
- Bus stops: shelters, pole stops, orange bins, lit ads | cat, furniture note | yes: 635 shelters, 428 poles; yellow bay kerb missing | recolour bay kerb
- Roundabouts: chevron signs, post-top mushroom lamps, low rail | 0802, 0803 | partly: hatching and Hanthawaddy monument; post-tops "not modelled" | one lamp mesh
- Pedestrian signals | 0820 0.5 s | no | small head on existing poles
- Rain: road darkens and shines, shallow kerb puddles | GENERAL, all clips dry | no: `Weather.lua` darkens only `workspace.City` slabs, not Yangon road meshes, as far as I read | tint road material when wet; few puddle decals

**2**
- Direction boards: blue overhead board near Sule | Sule Street View still | no, except the Dala gantry | a few gantries, real text only
- Yellow bands on median lamp bases | 0929 51 s still | no | texture on lamp mesh
- Lamp and power poles in twos and threes at corners | 0932 0:36 still | partly: poles yes, grouping no | extra bare pole at corners
- Meter boxes/cabinets at pole foot; orange generator cabinet by shops | 0934 0:44; 0930 0:58 | no | one box mesh
- Sule footbridge: white, two arches | 0804 81 s still | unknown (`YangonDetails` has a generic footbridge) | landmark mesh
- Slab-covered drains along kerbs, 0.5 x 1 m | survey only; clips "not clearly seen" | partly: P1, 62.6 km | strip texture on pavement edge
- Kerb foot: thin pale dusty strip, a few weeds | 0932 0:36 still | no | faint strip only; owner rejects dust everywhere

**1**
- Already matching: black-white pole feet, coils, transformers, camera gantries, guard booths, blue hoarding, dashes, turn arrows, yellow edge line, light paint wear | built notes | yes | none
- Manholes | not seen in any clip; TorqX is another game | off: owner rejected plates on the road | leave off
- Litter | survey | P1 data still lists 516 clumps (`street_1to1.py`) | remove; use a few leaves under trees

**Contradictions / open questions**
1. Kerbs: the owner called red/white unrealistic on 27 Nov, but his clips and Sule reference show it at corners and islands. "Sharp textures" says the bands stayed; the merged log and `road_clean.py` say all grey.
2. Asphalt: clips are mid grey, the owner's swatch is dark charcoal. Which wins?
3. Concrete main roads: the Audit tags 41 km as concrete and 0809 (10 s), 0935 and 0936 show joints; the game uses asphalt there and the owner rejected panels.
4. Medians: the Audit gives Waizayandar 5-6 m planted; 0929 7-47 s shows a narrow strip where "nothing grows"; the game has toddy palms. Pyay Road partly has no median gap in the map, so it needs a re-bake.
5. Billboards: the 24 Dec note says "Not in the map yet"; Small fixes and Release check mention only the retired old six. Check in Studio.

# Traffic, people, sound, weather

Evidence is repo code and notes only; nothing was looked at in Studio. All clips are dry, from 20 and 23 Nov 2026, filmed 10:52-12:58 and 18:48-20:00.

**Sources:** SUP = 11-24 clip study supplement; RW = 11-24 re-watch; WZ = Waizayandar catalogue; YBS = YBS catalogue; TP = toddy palm catalogue; ND = night drive 0797-0801; DT = 0802-0806; RB = 0810-0822; DALA = 0809; SV = 11-16 street detail survey (photos); FT = 11-16 street furniture and traffic life (photos, estimates).

**5**
- Mix is 78% cars, 15% vans/trucks/pickups, 7% buses; about 70% of cars are white/silver Toyotas of many shapes | SUP §4; WZ 0929 | partly: `TrafficMix.spawns` drops every body in `Cars.OLD_MODELS`. Left: about 45% Probox, 23% Chaser, 15% Hiace, 15% Carry, 2% bus, so one private-car shape (my sum) | 5 | 4-5 new bodies of ~5k triangles: hatch, small saloon, MPV, white crossover, box truck
- Kerb parking: 15-18 cars per 100 m per side downtown, 4-10 in townships; both kerbs full at night | SV; DT 0804 0:29; YBS 0932 0:06 | no on streets: the data holds 18 cars, all at the car meet; venue car parks have some | 5 | the pooling code exists; regenerate spots, cap ~12 on phones
- Taxi: white/cream Probox or Corolla, yellow side band, "CITY TAXI" door plate, roof sign, red plate | RW 0929 57 s, 0931 31.5 s; TP 0930 0:34 | partly: shape, sign and red plate yes; band and door plate no (`build.py`: paint only) | 5 | band and door text in the shared 512 picture
- Umbrellas in sun: red, pink, blue, beige, white | WZ 0:54; TP 0930 0:28, 0934 0:38; YBS 2:22 | no | 5 | one ~60-triangle mesh, 4 colours, 1 walker in 6 by day

**4**
- YBS bus: all yellow (108, 10), purple with white swirl (12), maroon. Rear board: red box "108", blue "YBS", red box "၁၀၈"; red plate; red/yellow corner reflectors | YBS §5; TP 0933 0:34 | partly: one-colour tint, blank board, only 12% get a red plate (`TrafficBodies`) | 4 | board text on the picture, plate always red
- Buses stop; 5-15 people wait at stops | SV | no: 1,063 stops off P1, but no waiting spots in the data and no stopping code found in `Traffic.lua` | 4 | 2-4 standers from the 20-person budget; bus dwells 6 s
- Red lasts a minute or more; straight green ~55 s; left arrow has its own phase; queues of 8-9 cars | SUP §3-4; RW 0930 | partly: countdown yes, but green is 9 s, red ~14 s, no left phase (`Config.Lights`) | 4 | green 15-20 s at big junctions only
- Food carts, betel stalls, low blue tables and stools; people sitting on the pavement by green-tarp night stalls | FT; SV; RB 0815 | partly: P1 only (74 tea spills, 129 carts), nobody sits, no sitting pose (`PedMotion`) | 4 | reuse the P1 kit elsewhere; 2-3 static sitters per shop
- Ferry pickup: canopy or steel cage, passengers in the open back, men riding on truck loads | FT 2.15; YBS 2:02; RW 0929 53 s, 0930 65 s | partly: canopy pickup yes, riders no | 4 | 2-3 still avatars, near cars only
- City sound: mostly under 150 Hz, ~10 dB louder moving than idling | SUP §5 | partly: 4 pass-by voices; the background is one built-in wind sound at volume 0.06 (`Audio.lua`) | 4 | one code-made city loop, day and night volume
- Monsoon: heavy rain, wet shining road, puddles, flat grey sky (200-225) | GENERAL; sky from SV | partly: rain, splashes, sound and mood exist, 3-5 min every 20-40 min. Wet roads only touch the old `workspace.City`, so Yangon's roads should stay dry (inferred) | 4 | swap the road MaterialVariant to a wetter one
- EV City Taxi: small black SUV, "100% ELECTRIC", cartoon stickers, red plate | RW 0929 149 s; TP 0930 1:24 | no | 4 | one body with fictional badge; about 1 taxi in 5 (my guess)
- Night road is mainly red tail lights and white headlights | RB 0821; ND 0799 | no, owner rule: no lights on traffic | 4 | see question 3

**3**
- City pace 15-25 km/h with long stops | SUP §2 | partly: 24-54 mph; 30% of buses and taxis at 62-80 mph (owner) | 3 | slower on downtown lanes only
- Main roads show 0-2 people in frame; downtown 20-60 per 100 m by day; empties after 9 pm | SUP §4; SV; FT §4 | partly: up to 20 within 200 studs, no change by hour or area found in code | 3 | scale the cap by hour and district
- Side lanes: people walk in the road, a child crouches, woman in pink dress | TP 0934 0:36-0:50 | no: walkers use main-road pavements only (11-26 note) | 3 | lane-edge paths, 2-4 people
- People cross anywhere, wait on the median | YBS §3, 1:48, 2:30 | partly: signal crossings, pavement-end crossings, 1 in 10 runs | 3 | keep
- Longyi checks, pastel blouses, htamein, flip-flops | YBS 2:30; TP 0930 0:58; FT §4 | yes (`PedClothes`) | 3 | keep
- Cyclists in the kerb lane: white clothes, bucket hat, backpack | WZ 1:12, 2:16; RW 0929 23 s | no | 3 | existing avatar on one bicycle mesh, 1-2 near the camera
- Box trucks, tippers, cage lorries; intercity coaches, red or silver, big yellow Burmese name | YBS 2:36; WZ 1:06, 0935; ND 0:43 | no | 3 | one box truck, one coach, main roads only
- Drivers with an arm out of the window or on the roof | RW 0930 15 s; ND 1:21 | no: glass picture shows seats only (`build.py`) | 3 | paint a dark driver shape into the glass picture
- Cars sit ~30 cm apart sideways in queues | RW 0930 5 s | partly: 15-stud bumper gap (owner, to cut through) | 3 | keep
- Monks' alms walk, 6-9 am, lines of 5-20, bowls | FT §4 (research, not filmed) | partly: single monks at any hour, more near pagodas | 3 | one line of 5, dawn only, never a joke or a knock-over
- Day sky pale, near-white horizon, puffy flat-bottomed clouds | 11-23 hub item 6; SV | partly: noon retuned, air thinned again 26 Dec | 3 | paler sky picture, not more haze

**2**
- Horns rare: one in ~13 min (~405 Hz, 2.6 s) | SUP §5 | yes: event-only honks (`TrafficSounds`) | 2 | keep
- Parked trishaws, 2-6 per 100 m in downtown side streets; one moving in Dala | SV; DALA 25.5 s | partly: 47 parked, P1 only | 2 | reuse at lane mouths
- Motorbikes nearly absent (3 in all city clips); side-cart vendor bike with beige parasol | SUP §4; TP 0933 0:36 | no | 2 | one parked vendor bike in side streets
- Seller walking between queued cars with yellow packets | RB 0819 | no | 2 | one walker at two big junctions
- Striped-roof police kiosk at junction corners | WZ 2:16-2:32 | no: only guard booths at compound gates (`YangonRoadside`) | 2 | empty kiosk, no officer
- Orange generator box outside a shop | SUP §6, 0930 0:58-1:02 | no | 2 | one prop with a hum within 40 studs
- Dogs asleep in shade, 0-3 per 100 m; pigeons near mosques and under flyovers | SV | no | 2 | still dog mesh; 5-bird flat flock that lifts off
- One clear bird call, no constant birdsong | SUP §5, 0927 17-20 s | no | 2 | rare random call by day; crow calls are GENERAL
- School uniform, white and green, 7-8 am and 3-4 pm | FT §4 | partly: near schools, any hour | 2 | gate by hour
- Plates have 3 lines, YGN-n on top | RW item 3 | partly: 2 lines (`Plates.draw`) | 2 | add a small bar
- Nuns in pink robes | FT §4 | no | 2 | one more outfit in the atlas
- Thanaka on cheeks | FT §4 | no, dropped with the realistic people | 2 | optional face decal
- Night sky near black (5,6,10) | 11-21 note | partly: navy at last measurement | 2 | darker night sky picture
- Temple bells near pagodas; Thingyan water, Thadingyut lights | GENERAL | no | 2 | one quiet bell loop; seasonal string lights

**1**
- Scratched windscreens, beads or red tassel on the mirror | ND 0800; DALA 31.5 s | unknown | 1 | tassel in the cockpit view

**Contradictions and open questions**
1. "Only new model cars" (19 Nov) also removed most everyday traffic shapes. Does it bind NPC cars? If yes, new light bodies are needed.
2. Buses: real 7%, up to 1 in 8 on bus routes; the owner cut them from 6 to 2 on 21 Nov.
3. Night without tail lights looks empty next to the clips. Would painted bright-red lenses with no light source be allowed?
4. Clips 0814-0818 show orange lamps. The owner said white on 27 Nov, but game CLAUDE.md and a `YangonRoadside` comment say side streets are dim yellow.
5. No footage of dawn, rush hour, rain or late night, and no note measures how dirty cars are. The owner could film those.

# Cars and effects

All paths are under `D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/src/` (C = client, S = shared). This comes from code and notes only: nothing was run, and Studio-side material values come from the notes. The "change" values are my proposals, untested.

**Source tags**
- [T] = TorqX study
- [M] = Maybach clip study. That note strongly suspects the clip was rendered outside the game.
- [Y] = Yangon clip catalogues
- [G] = general knowledge of real cars, not in our notes

## How it works now
- **Paint:** one shared MaterialVariant, `CL_PaintGloss`, on SmoothPlastic with Reflectance 0.
  - Roughness 0.03, metalness 0.7 (note 27 Nov).
  - Set in C/CarFinish.lua:167-172; traffic in C/TrafficBodies.lua:239-245.
  - Customs finishes: gloss, matte, metallic, satin (CarFinish.lua:67-72). Cars without the variant fall back to Reflectance 0.14 / 0 / 0.32 / 0.05 (C/CustomsClient.lua:177-182).
  - It reflects only the sky box, never the city.
- **Glass:** every window is black SmoothPlastic at transparency 0.9 (C/CarSkin.lua:1050-1072), plus `CL_GlassGloss` on `SeeThrough_Window*`. Traffic glass is opaque and dark.
- **Lamps:** C/CarLamps.lua.
  - Inner core, cover and a bloom picture; halogen, xenon or LED tint per model; no DRL on older cars.
  - Beams start 9 studs above the lamp, tilted -30°, brightness 1.4 (:197-198), range 60.
  - Indicators are on/off, 0.4 s each. Haze cones show only in rain or thick morning fog.
  - Tail: Neon plus halo, and a red road glow of 0.35 / 1.2 on your own car (C/Driving/init.lua:1651, 2862).
- **Wheels:** kit v2 has a tread normal map, sidewall lettering, spoke blur between 12 and 30 rad/s, and hot disc glow (C/Driving/Render.lua:70-105).
- **Body motion:** roll 3.4°/g, pitch 3.0°/g; wheel travel 0.3-0.9 studs by class.
- **Driver:** the player's avatar sits in the car; the nearest 5 other cars get one too, 2 on low-end (C/DriverBody.lua, 26 Dec).
- **Tyre smoke:** 4 emitters with Roblox's built-in puff, size 1.2 to 7, life 1.2-2.2 s, at most 100/s each. Zero when wet > 0.3 (Render.lua:404).
- **Skid marks:** flat strips, colour 18,18,20, transparency 0.35-0.72. PC 240 / 10 s, phone 120 / 8 s, low-end 60 / 6 s (init.lua:588-625).
- **Exhaust:** fire tongue, core and puff per tip, plus one light of range 12. Only supercars and listed hypercars, and only when tuned for flames (init.lua:792-912; S/ExhaustTips.lua:48).
- **Sparks:** one emitter, wall scrape above 15 mph only (init.lua:539; Step.lua:1018-1036).
- **Crash:** shake, red screen flash, sound (init.lua:3032) and scratch, dent or crack pictures, at most 14 (C/DamageFx.lua). Street props fall over (C/Knockables.lua).
- **Rain:** streaks, splashes at the camera, haze, 25% less grip. The wet-road code exists but never reaches Yangon (first gap).
- **Money and upgrade bursts:** done 24 Dec, and they respect Reduced Motion (C/RewardFx.lua). No gap found.

## Gaps
Format: `real or reference | source | ours now | matters | change | phone cost`

1. Wet road goes dark and shiny | G | Weather.lua:182-237 only collects `workspace.City` Ground, Highway, Blocks and Skyline. In Yangon that folder holds venues only (server/CityBuilder.lua:1532-1555) and the roads are in `Yangon1to1.Roads`, so nothing changes | 5 | Add `Config.mapRoot().Roads`. Swap `YgnRoadAsphalt` to a new wet variant (roughness about 0.25, colour 78 to 52) in batches, including streamed parts. Darken concrete streets through `SurfaceAppearance.Color` | Low: 1 picture, no new parts
2. At night other cars show headlights and red tails | Y (0809 at 27.5 s; 0810-0822) | Traffic has no lights and dark lamps (C/Traffic.lua:528-537) | 5 | Glowing lens faces plus the shared halo picture, no light source. Needs the owner's yes (question 1) | Low to medium: about 4 small pieces per near car
3. Every car sits in a dark patch | G, T | `ContactShadow` is only on `CarFinish.NEW` cars; parked cars cast none, and Low and Medium graphics turn shadows off, so on phones traffic floats | 5 | Same decal under traffic (`TrafficBodies.prepare`) and parked cars, at least 0.05 above the road | Low: 1 see-through quad per car, 1 shared picture
4. Paint stays bright and deep | T | Phones start in low-end, where reflections drop to 0.35 (S/Config.lua:1151). Metalness 0.7 removes most plain colour, so paint probably goes dull there (inference) | 5 | `ReflectionsLow` 0.35 to 0.8, compare on a phone | Probably none; measure
5. Lamps show in paint as thin bright lines | M 2.67 s | The night sky picture is black, so dark cars lose shape (note 27 Nov) | 4 | Night sky box: soft white lines in the lowest 8° above the horizon, hidden by buildings | None: same 6 pictures
6. Glass mirrors the sky, with darker side windows | G | 0.9 clear on all windows, so they read as holes | 4 | Side and rear 0.6, windscreen 0.8, colour 10,12,14; back to 0.9 in cockpit view. Question 2 | None
7. Tyres throw spray in rain | G | Smoke is set to 0 when wet and nothing replaces it | 4 | Reuse the 4 emitters: grey-white, life 0.4 s, size 0.6 to 3, up to 40/s from 20 mph; 2 nearest cars too | Low; halve on low-end
8. A crash throws glass, plastic and sparks | G | None; a red screen flash instead | 4 | Pool of 12 low-poly shards (4 on low-end) plus 20 sparks at the hit point; remove the red flash | Low: no physics
9. Rubber marks are streaky with soft edges | T (its hard black strips are called a weak spot) | Flat one-colour rectangles with visible joints | 4 | Feathered rubber picture on each strip, same count | Low: see-through overdraw
10. Lamps streak down a wet road | G | `LampPools` ignores rain | 4 | When wet > 0.3, stretch the existing pools towards the camera and brighten them | None: same 64 / 44 pieces
11. Doors open: cabin, sills and ground light up | M 5.6 s, 11.97 s | `CarDoors.lua` only turns the door; own cabin light is range 3.2 | 3 | Bright sill strip plus a warm ground picture per open door, own car only | Low
12. Solid, metallic and pearl paint differ | G | One gloss for all, so solid white and red are also 0.7 metal | 3 | Solid variant at metalness about 0.3; flake normal map on `CL_PaintMetal`; choose per colour | 1-2 shared pictures
13. Drops on glass and paint, wipers moving | G | None in code | 3 | Drop picture on a clear plate placed with `Windscreens.lua` (as the crack does), two low-poly wipers, own car only | Low
14. Thick white drift smoke, lit by lamps | T 20.9-21.4 s | Stock puff; `LightInfluence` 0.25 makes it glow at night | 3 | `LightInfluence` 0.7, own 4x4 smoke sheet, or 6-8 low-poly puffs | Medium: overdraw; keep the 100/s cap
15. Dust behind any car on a dirt verge | G | Dust only when tyres slip, at 0.4 strength | 3 | On loose ground above 10 mph: base rate 12 x mph/40 | Low
16. Sparks are thin streaks | G | No picture set, so Roblox's star shows; the flame code calls that star wrong (init.lua:816) | 3 | `VelocityParallel`, thin squash, bounce off the road; add when the underbody hits | None
17. Low beam has a sharp cut-off on walls | G | Beam falls from 9 studs up, so no line on walls or cars | 3 | Beam-shaped picture on the road ahead (low-end already has one) | Low
18. Other players leave marks and flames too | T | They get rear smoke and lamps only (init.lua:1855-1935) | 3 | Marks and red road glow for the 2 nearest cars | Low; off in low-end
19. Fast wheels blur on every car | T, G | Only kit v2 wheels; models with their own wheels (e.g. GC8) and traffic have no blur | 3 | Add a `Blur` disc to those wheels | Low: 4 discs per car
20. Traffic has shiny lamps, chrome and grilles | T | `TrafficLOD` copies drop lamp shells and surface maps and use plain colours | 3 | Put lamp and grille pictures back on the most common models | Medium: texture memory
21. Dirt on nose, sills, wheels and tyres | G | Sides and rear only, full after 1,200 miles (server/Care.lua:255); traffic always clean | 2 | Add the front and rims; 1,200 to 300 miles; light dirt on some traffic | Low
22. Halogen fades, LED snaps or sweeps | G | All snap | 2 | 0.12 s fade for `HALOGEN` cars; sweep on newest LED models | None
23. Cold start puff, idle vapour | G | Smoke only on pops, and deleted on all other cars | 2 | One 6-particle puff at engine start on petrol cars | None
24. Panels bend, a bumper hangs | G | Pictures only | 2 | Tilt the bumper piece like the broken mirror already does | None
25. Heads in passing cars | G | Traffic glass is opaque | 2 | Head-and-shoulder shapes painted into the glass picture | None
26. Car moves gently on its springs on show | M 3-12 s | Air suspension only sinks 0.35 when parked (Step.lua:311) | 2 | Slow 0.13-stud rise and fall, showroom and photo mode only | None
27. Leaves, litter, birds | G | None found | 2 | One pooled flock of 8 low-poly birds, 4 leaves near trees; off in low-end | Low
28. Burnout leaves a black patch | T | Standing still makes no mark (note 26 Nov) | 2 | One round rubber decal under the driven tyres | None
29. Speed blur leaves the car sharp | T | Roblox blur (4 at top speed) softens the whole screen, car too | 2 | Lower to 2; rely on wheel blur and streaks | Slight gain
30. Reduced Motion stops all kicks | our rule | Shake and head movement start at 0, but the FOV kicks stay (Render.lua:683) | 2 | Multiply `fovPunch` and `gFov` by 0 when it is on | None
31. Tyre size text, heat haze, lens flare | G | None | 1 | Skip | n/a

**Can't judge without Studio:** chrome, black trim, panel gaps, plates, cabin materials, underbody, ride height per car.

## Contradictions and open questions
1. The owner said on 2 Nov "you can remove car lights for traffic cars", but real night Yangon is full of lit cars. Does the ban cover glowing lenses that cast no light?
2. All windows at 0.9 clear was the owner's own choice (23 Oct). Realistic glass means changing it.
3. An earlier wet road (30 Oct) mirrored the black sky and turned black. Any new one must be judged at night first, together with gaps 5 and 10.
4. An old note says the Bugatti-type cars got gloss on their body parts, but `CarFinish` only paints the two SVJs from that extra list. In Customs those cars use the Reflectance fallback, a look the 27 Nov test rejected at 0.25. Check in Studio.
5. Traffic detail: the 24 Dec note says traffic cars are `Automatic`, while the `TrafficLOD` header says `Performance` (the four new vehicles are `Precise`). Also, the `Low/High/Reach` `Brightness` and `Tilt` values and `ReachUp` in `Config.Lamps` are no longer used, so editing them does nothing.

# Buildings and well-known places

Nothing was edited. States come from notes, code and file listings; I did not open the Roblox place.

**Sources**
- KR = 16 Nov Yangon building kit references
- CR = 16 Nov Critique, kit vs photos
- SV = 16 Nov Real street detail survey
- C + number = clip catalogue
- LB = 27 Nov Buildings less blocky
- LM = landmarks catalogue
- AU = 16 Nov audit
- code = `D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/tools/yangon/city/`

**Phone limit:** in low-end mode the map loads to 2,048 studs, and building detail is never built beyond 500. "Bake" below means paint it into the existing panel texture.

## A. Ordinary buildings
`real detail | source | in the game now | matters 1-5 | cheap way for phones`

**Signs and shopfronts**
- Burmese-over-English shop signs in red 192,52,45, yellow 238,186,19, blue, green and white; about 15-40 per 100 m downtown (column order is my reading) | SV, CR | no: `kit.py sign()` says "No fake text (real words come later)" | 5 | one shared sign atlas; `burmese_words.json` and `burmese_text.py` exist but the 1:1 kit doesn't use them
- Vertical pillar signs 0.7 x 2 m, telecom lightboxes, banners on 1st-2nd floor rails | SV | no evidence | 4 | same atlas, flat cards
- Night shopfronts: royal-blue lit fascias, columns wrapped in fairy lights, warm LED bars 1-1.5 m apart, glowing white roof bands | C0797, C0799 | no: only window panes light up | 5 | night texture strips, no lights
- Ground floor 40% open, 40% shutter, 20% glass, goods outside | KR | yes | 3 | -
- Tea-shop yard: grey shade net on black frame, potted palms | C0930 | no evidence | 3 | one reused prop

**Walls and balconies**
- Every flat paints its own balcony, 3-5 colours a block | KR, SV | partly: one wall colour plus small paint layers | 4 | tint per panel
- Lilac 190,185,215; mint 180,215,200; pink-cream with maroon frames; dark grey with lime frames | clips | partly: palette mostly white and grey, no lilac or pink | 3 | 3-4 palette entries on few blocks (71-82% of real walls are neutral)
- Balcony cages and grilles | SV | yes | 3 | -
- AC on 1 in 2 windows | SV (Yankin photo) | no: 1-2 per building | 4 | bake
- Laundry on 1 in 3 balconies | SV | yes, about 30%, pale | 2 | add colours
- Dishes: 3-10 per downtown facade, many blue; 1-2 in townships | KR, SV | partly: one roof dish | 3 | bake or flat discs
- Corrugated hoods in blue, green, red, grey, maroon, 0.5-0.8 m deep | SV, C0927, C0932 | partly: blue only | 3 | recolour
- Walls 15-35% darker than their paint, rain streaks | CR | yes; streaks blocky close up, townships "a bit clean" | 3 | right level for "clean but real": soften shapes, add no dirt
- Drainpipes | KR | yes | 1 | -
- Storeys: walk-ups 4-8 (downtown 6-10), colonial 3-5, townships 2-4, condos 10-25 | KR | yes | 2 | -

**Windows**
- 10-15% lit at night, warm yellow mixed with cold white | night clips | partly: 22% lit (`buildings_1to1.py`, `lit_share`) | 3 | lower to about 0.13
- Older blocks: wooden frames, green-tinted glass | KR | partly: slate blue-grey glass everywhere | 2 | second glass tint
- Colonial: arched, shuttered, recessed 0.35 m | KR | yes; corner turrets, domes, pediments unknown | 3 | one corner piece

**Roofs**
- Black or blue tanks on steel stands | KR | partly: black only | 2 | recolour
- Rust, zinc, blue and clay roofs | SV | yes | 3 | -
- Solar panels, telecom masts, roof sheds | C0932, C0930 | no evidence | 2 | 3 small props
- Rooftop letters, phone numbers, billboards on ordinary blocks | clips | no: landmarks only | 3 | atlas cards; invented names (project rule)

**Houses, condos, new buildings**
- Walls 1.8-2.4 m, lamp-topped pillars, dark green, rust or grey gates | KR, clips | yes, no grey gates | 3 | -
- Razor-wire coils, gold Burmese name on wall, guard hut with red/white boom, chain-link fence | clips | no, in the building kit | 3 | alpha strip, one hut
- Teak houses, white-column villas | KR | no | 2 | one variant each
- Modern fronts: dark glass with maroon box, terracotta slats, white perforated screen | clips | no | 3 | 2-3 panel textures
- Towers under construction: 12-25 storeys, grey frame, blue netting 120,170,210, blue hoarding, crane | clips, AU (24 sites) | no; built sites hold invented buildings | 4 | one frame, one net texture

## B. Named places, fix order
`place | state | what is wrong or missing | source | who sees it`

**Near spawn**
- Chinese temple | wrong place (likely) | game: Insein Rd, no flyover. Clip: beside a flyover at GPS 16.825, 96.1539, the Kabar Aye flyover by Myanmar Plaza | C0800 | should be near spawn, now far
- Sedona | partly | outside: wing roofs should step down to gabled ends, spire needs three tiers, walls warm off-white with a ledge per floor, green ribbon windows; about 12 floors vs 8-9 in photo; road gate, sign wall, hut not redone; sign board shape unproven. Inside: 3 lobbies built, linkway doesn't join the wings | Sedona note | ~700 studs
- The Central | partly, rebuilt 29-30 Nov | made-up shop names (real: CB BANK, ALPHA ELECTRONICS, ATOM, MUDRA); east car park is bare grass; south building site and Thinker statue missing; simple tower base; repeating night pattern | Central note, C0799 | ~2,300 studs
- Myanmar Plaza | partly | inside rebuilt 24 Dec: shop order guessed, old furniture. Front rebuilt to the 2026 satellite view, but no street photo exists, so any new sign is unknown | Plaza notes | spawn
- Myanmar Centre phase 2 site | wrong | 3.2 ha construction site filled with invented buildings | AU | spawn
- Melia | partly | lobby (24 Dec) and entrance redone; missing the large oval palm island with pond, pool-deck prow, HAGL crown logo; rest of podium old | Melia and entrance notes | spawn
- Rider Auto, Optima Werkz | partly | 497 and 223 studs from their real pins; models too big for the plots | 22 Nov note | main road
- Inya Lake Hotel | missing | lot empty | LM | near YCC
- YCC / GGFest hall | good | built as one hall; Cvent lists three | YCC note | near

**Main roads**
- Karaweik | missing | lot empty. Real: 82 x 39 m, two gold birds, red band, green-gold roofs, on Kandawgyi's east shore | LM, code | lake roads
- Dala Bridge | not live | rebuilt to the night clip but in ServerStorage; the old flat deck stands instead. Left: remove that deck, bend gaps, lanes, Dala end | 23 and 27 Nov notes | downtown west
- Novotel | partly | position fixed, 60-bay car park built; ramp enters from the wrong side; left block should be taller and darker; second totem misplaced | Novotel note | Pyay Rd
- City Hall | partly | cream with lilac tiers; photos show bright white, pale blue-green trim, white-and-gold tiers; carving missing | 21 Nov, LM | downtown
- Maha Bandula Park, Independence Monument | partly | obelisk, chinthes, neon fence built; paths, fountain, gate missing | P3 note, AU | downtown
- Sule Pagoda | partly | shops have no words or goods; roof tiers simplified | P3 note | downtown hub
- Junction City / Pan Pacific | partly | missing curved corner LED screen, rooftop letters, fairy-lit trees, lit shops, footbridge stair | clips | downtown
- Central Station | partly | no platforms or ticket hall; Circle Line tracks and stations absent on 16 Nov, no later work found | AU, P3 | downtown
- Bogyoke Market | partly | four parallel halls, not the real plan; upper floors closed | P3 | downtown
- Hledan Centre, M-Tower, Junction Square, Times City, other malls | partly to good | from dated photos; Crystal Residences not rebuilt | 30 Nov note | main roads
- Secretariat, High Court, Strand Hotel | good / partly | High Court lacks its second dome; Strand is 30 studs back | P3 | downtown
- Botataung | partly | bell too low, corners plain | P3 | river road
- Shwedagon | good | missing 5 gate arches on approach roads, 3 light masts, car access to terraces | Shwedagon note, AU | skyline
- People's Park | good | missing rides, water slides, kiosks | park note | central
- Kaba Aye Pagoda | partly | gold too orange; plaza and lamps missing; Maha Pasana Guha cave missing | LM, notes | north
- Gems Museum | outside good, inside unclear | see question 4 | Gems note | north
- CB Bank HQ, Lotte, Kantharyar, Maha Wizaya, truss bridge, Hanthawaddy monument, Holy Trinity, Immanuel | good | Lotte lacks its night LED crown | notes | main roads
- Chaukhtatgyi, Ngahtatgyi | partly | face too soft; covered stairway missing | notes | side roads

**Famous places missing altogether**
- Lots left empty, no later build found: Martyrs' Mausoleum, Diamond Inya Palace (34 floors), Golden City (7 towers), Inno City, National Museum, Zoo, Thuwunna Stadium, Kandawgyi Palace site, Kyaik Ka San | code, LM | towers show on the skyline
- No model found, probably a generic block: Custom House, Port Authority, General Post Office, Telegraph Office, Divisional Court (mint, red domes), St Mary's Cathedral, General Hospital, Sakura Tower, Sule Shangri-La, Centrepoint, Surti mosque, Sri Kaali temple, Kheng Hock Keong, synagogue, Railway HQ, National Theatre, Aung San Stadium | LM, AU | downtown roads
- No model: Convocation Hall, Judson Church, TV Tower | LM, AU | Hledan, centre
- Chinatown street life, Pansodan ferry terminal, ferries, sampans: nothing found | AU | downtown
- Airport: about 2 km north of the map edge, not built | notes | none

**What a visitor misses first (my judgement):** readable shop signs, lit shopfronts, Karaweik, construction towers, then the downtown colonial landmarks.

## Contradictions and open questions
1. **Chinese temple:** the clip's GPS and flyover contradict the game's spot. Check a map before moving it.
2. **City Hall:** the 21 Nov night clips gave cream and lilac; photos show white and blue-green. Night lighting may explain it.
3. **Melia podium:** one note calls the blue and white bands old and wrong, the next day's says the real one is cream and blue banded.
4. **Gems hall:** its own note says "not in the place yet", but a 24 Dec light test measured a gem hall in Play. It may be the old hall.
5. **Not walked:** most 28-30 Nov venue notes say the result was never seen in Play, and I found no later walk-through. The number of finished Central towers is also unverified.
