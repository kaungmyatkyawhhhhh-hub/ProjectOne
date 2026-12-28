---
tags: [city-legends, research, living-map]
created: 2026-12-28
---
# Living map: second round (28 Dec 2026)

Owner: "Research how the best Roblox games make their maps feel alive, study environmental animations, ambient sounds, particle effects and small details that react to players then apply those same techniques to my games without hurting the performance."

First round: [[2026-12-26 Living map - study and build list]]. **Five new reactions are built as files and pass the offline test. Nobody has seen or heard them in Studio yet.**

## What was built of the first list (read in the code)

| # | Item | State | What is there, what is not |
|---|---|---|---|
| 1 | Night sound of the place | half | `LivingNight`: city loops louder between houses, crickets by trees, gusts, far caws. No sound of its own for a lake or a pagoda |
| 2 | Crows | built | `LivingCrows`: go up for cars, bangs, running feet |
| 3 | Leaves behind a car | built | `LivingLeaves` |
| 4 | Wind you can see | built | `LivingWind`: 12 trees, 8 wires. Whether a moved tree costs a draw call is not written in the code |
| 5 | Loud car rattles a shutter | built | `LivingRattle` |
| 6 | Puddles | built | `LivingPuddles`: 8, splash, gone after 8 minutes |
| 7 | Tea-shop corner, moths | missing | No bulbs or cloth in the code. **The moths come now, at the street lamps** |
| 8 | Street dog | missing | Needs a new mesh, and no real bark was found in the library |
| - | Your own horn | missing | Still the owner's question from the first study |

## What the new research says

| Source | What we take from it |
|---|---|
| [Smithsonian entomologist, The Conversation](https://theconversation.com/why-dont-female-crickets-chirp-224822) | Crickets stop when a person comes near: they feel the steps |
| [Car alarm, Wikipedia](https://en.wikipedia.org/wiki/Car_alarm) | A loud exhaust or somebody bumping the car can set it off; horn and lights |
| [Carjacking, GTA Wiki](https://gta.wiki/w/Carjacking) | In GTA, hitting a parked car sets off its alarm |
| [Terminix](https://www.terminix.com/termites/flying-termites-after-rain/), [Rentokil](https://www.rentokil.com/th/en/pest-tips/blog/why-termites-swarm-around-light) | Winged termites come out after rain and fly to lights |
| [Grass simulation paper, 2010](https://kchenkan.github.io/img/Grass_VR2010_s.pdf) | Grass bends with the way the car goes and comes back |
| [Interactive grass plugin, Roblox forum](https://devforum.roblox.com/t/optimized-interactive-grass-plugin/3054094) | Only plants near something that moves react, looked at 10 times a second; elastic swing back |
| [Duvall Drive, Roblox](https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/develop-a-moving-world) | One client script moves everything of a kind; skinned meshes sparingly |
| [Roblox performance page](https://create.roblox.com/docs/performance-optimization/improve) | Particles do not share draw calls well: few emitters |

The termite and grass-paper lines come from search summaries, the other pages were opened (GTA Wiki: summary too). **Not found:** a source about termites in Yangon itself (only the region), and developers of the big Roblox driving games explaining their street life. Trees that drip after rain are our own idea, without a source.

## The five new items

| Item | What happens | Most at once | Low quality |
|---|---|---|---|
| **Plants bow** (`LivingWake`) | The plants on the middle strip of Pyay Road and Kabar Aye Pagoda Road lean in a fast car's wind (35 mph up) and swing back in 2 s. Traffic does it too | 12 parts, 30 moves a second | 4 parts, your car only |
| **Car alarm** (`LivingAlarm`) | Your pop or crash within 45 studs of a parked car, or standing on its roof: horn blasts, corners blink for 5 s. After a bang, 1.5 to 3 minutes of rest | 1 car, 4 emitters | 5 blasts, not 9 |
| **Lamp insects** (`LivingMoths`) | At night round the 2 nearest lamps, three times as many after rain. A fast car, a gust or a bang: gone for 4 s | 2 emitters, about 15 specks a second after rain | 1 lamp, 2 to 3 a second |
| **Crickets hush** (`LivingNight`) | You walk or make a bang: they stop. Stand still 5 s: they begin again | nothing new | the same |
| **Wet trees** (`LivingDrops`) | Up to 8 minutes after rain a gust, a fast car or you under the tree shakes a shower out of it | 1 emitter, 16 drops | 6 drops |

No uploads, nothing on the road, none at holy places. The old shared limits did not change.

## Cost, offline test

`python tools/living/test_living.py`: 4 kinds of phone, about 6 minutes of play each, 4 different seeds, all pass (12 to 40 s).

| All ten items together, most at once | Good phone | Limit | Weak phone | Limit |
|---|---|---|---|---|
| Parts moved in a frame | 59 | 60 | 20 | 20 |
| Sounds: loops + short ones | 3 + 4 | 3 + 4 | 2 + 2 | 2 + 2 |
| Particles a second | 40 | 50 | 14 | 20 |

- New: 4 parts without a picture and 7 emitters, silent until something happens.
- **Work: only compared, not measured in Roblox.** On this PC, in slow plain Lua, the plants cost about as much as the crows and leaves (10 to 13 ms a second against 3 to 10 and 18 to 24); the lamp insects, alarm and drops together under 0.4. The limit of 6 ms a second (weak: 2.5) stays: over it everything slows down evenly.
- At the limit some moves are left out for a frame (weak phones reach 20 of 20).
- The test found two mistakes, repaired: insects sent to the parking place when a lamp was chosen again, and drops in a holy circle.

## See it in Studio (Play)

`workspace:SetAttribute("LivingOnly", "wake")` runs one item alone (`moths`, `alarm`, `drops`, `nightsound`). `workspace:GetAttribute("LivingStats")` shows its ms, parts and counts.

1. **Plants:** Pyay Road or Kabar Aye Pagoda Road by Myanmar Plaza, inner lane, over 60 mph; then stand on the pavement and watch the traffic.
2. **Alarm:** any street with parked cars: jump on a roof. Then an exhaust pop beside one.
3. **Insects:** 20:00, stand 30 studs from a lamp, look up. Once dry, once after rain.
4. **Crickets:** 21:00 under street trees: stand still 10 s, walk, stand still.
5. **Wet trees:** stop the rain after a minute, walk under a street tree.

## Only Studio can show

- Do the plants stand on their foot? How many meshes has each? Over 4 they are left out (`plants 0` in LivingStats).
- Do insects already in the air speed up when scared (`TimeScale`)? Roblox's page does not say.
- Size of the specks on a phone, place of the blinking corners, real ms and draw calls.
- Real Luau compile: here the files only went through our converter to Lua and ran.
- **Nobody has listened** to the three new sounds. The alarm is a car horn; the car jobs' alarm is a bell, so they should not be mixed up.

Files: `src/client/LivingWake`, `LivingMoths`, `LivingAlarm`, `LivingDrops` (new), `LivingMap`, `LivingNight`, `tools/living/test_living.*`. The three recordings are in LivingMap's own table and play without a SoundBank row; `build/living28/sound_rows.lua` has the same ones for the bank.

## In the game (28 Dec)
All ten items together: 2.3 to 3 ms of script per second of play in Studio, no errors. Insects seen at one lamp on Low (sparse on purpose). Not yet seen: a plant bowing, a car alarm, a wet tree.
