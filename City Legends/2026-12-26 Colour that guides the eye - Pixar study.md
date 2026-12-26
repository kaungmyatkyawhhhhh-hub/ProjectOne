---
tags: [city-legends, look, research]
created: 2026-12-26
---
# Colour that guides the eye (26 Dec 2026)

**In short:** Pixar gives each picture one thing to find and keeps the rest calm. In our 16 pictures the thing to find is in the first three places only 4 times, and never when it stands out on the road. The way to go has five colours today. One green light fixes most of it.

Status: plan only, nothing built. Exact values: `Games/CityLegends/build/swarm27/colour.json`. Tool: `Games/CityLegends/tools/look/eye.py` (picture in, first three places out).

## What Pixar and games do

| Where | What the eye does | Rule | Measure |
|---|---|---|---|
| WALL-E, small light in his eyes [1] | finds the one light | light the thing that matters | goal in the brightest tenth |
| Inside Out, dinner [2] | stays on faces, room behind falls darker | darken behind, don't only brighten | light step round the goal over 1.5 |
| A Bug's Life, grasshoppers on grey Ant Island [2] | jumps to the strong colour | one strong colour in a calm picture | goal in the most colourful tenth |
| Up, pink is Ellie [3] | feels her when pink returns | one colour, one meaning | count the colours for "go here": 1 |
| Incredibles 2, home against action [4] | rests, then wakes up | save contrast for the big moment | calm screen before, loud after |
| Finding Nemo, turtles in clearer water [1] | can follow the path | keep the way clear | road end brighter than road start |
| Inside Out, real world pale, mind world bright [5] | knows where it is | one mood per place | main colour per moment |
| Left 4 Dead [6] | players tend to walk to light | light at the end of the path | goal is place 1 or 2 |
| Mirror's Edge, red on white [7] | reads the route at speed | route colour used nowhere else | nothing else in that colour |
| Journey, the mountain [8] | always knows the far goal | one far landmark | seen from the start |

A **colour script** is a row of small pictures that plans the colours of the whole film [9]. Ours is at the end.

## Our pictures, measured
"Pull" is 0 to 1. Place = where the goal comes. Own car left out while driving.

| Picture | Eye goes first to | Should see | Place / pull | Fix |
|---|---|---|---|---|
| Language page | green buttons | same | 1 / 1.00 | none |
| GAS lights up | car, GAS | GAS | 2 / 0.98 | none |
| Drop at 160 m | red lamps of a car | drop | none / 0.51 | 1 |
| STEER, drop at 150 m | GAS | drop | none / 0.55 | 1 |
| BRAKE, drop at 30 m | own brake lights | drop | none / 0.75 | 1 |
| DELIVERED | GAS | the word | none / 0.68 | 4 |
| Next parcel | GAS | arrow | none / 0.39 | 1, 2 |
| Daylight drive | yellow kerb line, GAS | road ahead | none / 0.27 | 2 |
| Night, plaza junction | lit mall and tree | road ahead | none / 0.42 | 1 |
| Night, main road | lit flats | road, shops | none / 0.29 | 3 |
| Night, side street | house wall, flats | open shops | none / 0.47 | 3, 6 |
| Night, Sedona | one window, white wall | road ahead | none / 0.71 | 1 |
| Night Market | three equal green BUY | one offer | none / 0.42 | 5 |
| Crates | two equal green 1x | the crate | 3 / 0.89 | 5 |
| Hypercar out of the crate | the car | same | 1 / 1.00 | none |
| Shop, first page | three green prices | one product | none / 0.57 | 5 |

Already good: main roads get brighter with distance (39 to 66, junction 30 to 80). Leave them alone.

## The 8 changes, best first
**Map**
1. **One goal light.** Green (61,255,143), 160 studs high, 0.04 x the distance wide (6 to 60), strong at the foot, gone at the top, light on the ground. For delivery, race, waypoint and robbery drop-off; the arrow too. New `GoalLight.lua`, plus `Activities`, `Minimap`*, `Bank`*, `BankClient`*. Cost: 2 beams, 2 draw calls. Painted into 15 pictures: 0 in the first two today, **14 after** (5 of the 6 not used for tuning).
3. **Shops brighter than flats.** Flats shine 2.4 times as strong as shops today. Flats x 0.5, shops x 1.8. `kit_night.py` 262 and 297, one new picture to upload. Cost: 0. Shops pull 0.47 to 0.81.
6. **Side streets lead forward.** Lane light 57 at the car, 49 at the end: the wrong way round. `LampPools.lua`: SIDE 0.1 to 0.16, faded near the car like main roads. Still dim and yellow. Cost: 0.
7. **Gold glow behind the great stupas** at night: Shwedagon, Kaba Aye, Sule. (255,196,110), 72% see-through, no words. `WorldFx.lua`. Cost: 3 draw calls at most. Kaba Aye lies 9,300 studs ahead of the first drive, 4 degrees left.

**Screens**

2. **Quiet pedals.** Glow of GAS and BRAKE 60% fainter while you drive, never in the first drive. `UI.lua` 463 to 521. Cost: 0. GAS leaves the first three places.
5. **One green button on a page.** Green only on the card you tapped; before that the first one payable with game cash, never a Robux one. `CrateShopUI.lua` 346, `NightMarketUI.lua` 93, `MenuShop.lua`. Cost: 0.

**Effects**

4. **DELIVERED in goal green.** `UI.lua` 2898. Cost: 0. From no place to place 1.
8. **In a chase red means police.** Red numbers on the tiles wait until it is over. `UI.lua` 236 and 2250. Cost: 0.

\* open in another session: the lead passes it on.

Check for each: a phone-size picture, then `eye.py --goal`. Pass = place 1 or 2.

Why green: it already means "press this" and "money". Blue sinks into the sky (5 of 9), white is lost (0 of 9), gold is our legendary colour. Red-green blind players: green 4 of 9, blue 6, gold 8. For them the shape and the arrow must do it.

The calmer Sedona wall, the missing lamp and the lit goal house are in [[2026-12-26 Invisible tutorial - test]].

## Colour script for a first visit

| Moment | Main colour | One accent | The eye finds |
|---|---|---|---|
| Join | dark glass, evening sky | green | language button |
| First car | dark room, one light | the car's paint | the car, then DRIVE |
| First street | pink and grey dusk | goal green | light at the end of the road |
| First delivery | same dusk, lamps come on | goal green | DELIVERED and the sum |
| First robbery | cold white room | gold | the money |
| Chase | night, white lamps | red | stars, then the way out |
| Escape | dim warm side street | goal green | the drop-off |
| Garage | dark studio | your paint | your car |
| Shop | dark glass | one green button | one product |

## Not checked
- Nothing was seen in Studio or on a phone. "After" numbers come from changes painted into screenshots. Costs are counted, not measured.
- `eye.py` passes its 6 made-up tests, but was never compared with real eyes. It doesn't know faces, words or movement.
- Changes 6, 7 and 8 have no "after" number. If trees or houses hide the stupas is unknown.
- No picture of a robbery, a chase or today's main menu exists from 24 to 26 December.
- Sharon Calahan's course text and Pixar in a Box could not be opened. The TED talk was read as a copy.

## Sources
1. Danielle Feinberg, TED: [transcript copy](https://singjupost.com/the-magic-ingredient-that-brings-pixar-movies-to-life-danielle-feinberg-transcript/)
2. Kim White: [fxguide](https://www.fxguide.com/?p=183623)
3. Jean-Claude Kalache and others: [The Ringer](https://www.theringer.com/movies/2022/6/14/23166006/up-first-10-minutes-making-of)
4. Erik Smitt: [Pixar RenderMan](https://renderman.pixar.com/stories/incredible-cinematography)
5. Ralph Eggleston and others: [CGW](https://www.cgw.com/Publications/CGW/2015/Volume-38-Issue-3-May-Jun-2015-/A-Frame-of-Mind.aspx)
6. Jason Mitchell, Valve: [slides 2008](https://cdn.fastly.steamstatic.com/apps/valve/2008/MIGS08_ConnectingVisualsToGameplay.pdf)
7. DICE: [slides 2010](https://www.slideshare.net/slideshow/style-and-gameplay-in-the-mirrors-edge/127661765)
8. Journey: [CGW](https://www.cgw.com/Publications/CGW/2012/Volume-35-Issue-4-June-July-2012/Mysterious-Journey.aspx)
9. Lou Romano: [interview](https://www.thunderchunky.co.uk/articles/pixar-colour-and-tent-poles-with-lou-romano/)

Also: Dice Tsutsumi, [Monsters University](https://www.slashfilm.com/525993/nerding-out-how-pixar-monsterized-the-world-of-monsters-university/); Robert Yang, [how to light a level](https://www.blog.radiator.debacle.us/2018/03/gdc-2018-how-to-light-level-slides-and.html).
