---
tags: [city-legends, research, living-map]
created: 2026-12-26
---
# Living map: study and build list (26 Dec 2026)

Owner: "Research how the best Roblox games make their maps feel alive, study environmental animations, ambient sounds, particle effects and small details that react to players then apply those same techniques to my games without hurting the performance."

**Short answer:** the best maps keep nearly everything still, move a few things close to you, and let those react to one shared wind and to the player. We have reacting people. We have no animals, no wind, no leaves, and one background sound for the whole city. Eight small things fix that. Nothing is built yet. Numbers for builders: `Games/CityLegends/build/swarm27/alive.json`.

## What others do

| Game | What happens | How it stays cheap |
|---|---|---|
| GTA 3 ([its technical director](https://80.lv/articles/gta-3-developer-explained-litter-disappearance-in-san-andreas/)) | Paper and leaves hop after a fast car | One flat piece each, 4 pictures; only the strip behind the car is checked, every few frames. It stayed out of San Andreas: slow to draw, and the team disagreed about it |
| Ghost of Tsushima ([lead effects artist](https://blog.playstation.com/2021/01/12/how-stunning-visual-effects-bring-ghost-of-tsushima-to-life/)) | One wind moves nearly every effect; leaves part when you run; birds, frogs and crabs flee | One effect system follows the camera and picks by area, instead of hundreds of placed effects |
| Mystery of Duvall Drive ([Roblox](https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/design-dark-soundscapes)) | Never silent; rain sounds different on each surface | Sound groups that push quiet sounds down |
| Beyond the Dark ([Roblox](https://create.roblox.com/docs/resources/beyond-the-dark/sound-design)) | One wide sound bed and 50 small sounds in their places | Loops of different length hardly repeat |
| Roblox City and Park templates ([tutorial](https://devforum.roblox.com/t/ambientsorcery%E2%80%99s-tutorial-1-creating-compelling-environmental-audio/3507022)) | City: 2 loops. Park: a bed with 27 bird calls, 6 rustles, 6 gusts at random times | Short sounds, random gaps |
| WindShake, open source ([code](https://github.com/boatbomber/WindShake)) | Leaves sway | Only what is in view, slower when far, all moved in one call |
| Storm Test ([its update notes](https://devforum.roblox.com/t/storm-test-updates/1172773)) | Puddles grow, wildlife flies | Not explained |

Roblox's own limits: a phone shows about [100 particles a second](https://create.roblox.com/docs/effects/particle-emitters) from one emitter; [the same mesh with the same picture is drawn once](https://create.roblox.com/docs/performance-optimization/improve); [one wind setting](https://create.roblox.com/docs/environment/global-wind) moves clouds and particles.

Yangon's own bird is the [house crow](https://en.wikipedia.org/wiki/House_crow). It sleeps in groups in trees beside bright, busy streets, so crows over our lit roads at night are real.

**Could not find:** Rockstar on GTA V birds or litter; the makers of Drive World, Driving Empire, Midnight Racing, Emergency Hamburg, Greenville or Jailbreak explaining their street life (Drive World won Most Immersive Environment in 2023); Spider-Man's pigeons; how many sounds Roblox plays at once. For Prototype and Forza Horizon 5 only search summaries opened, so they are not in the table.

## What we already have (do not build again)

- **People** step aside, look, freeze and run: `YangonStreetLife` (`carThreat`, `startFlee`, `startBump`, `scare`), `PedMotion`, `PedHits`. Umbrellas in rain: `giveBrolly`.
- **Their sounds:** `PedSounds`, steps of the nearest person only. **Cars passing, rare honks:** `TrafficSounds` (`passBy`, `honks`).
- **Rain, wet road, wet lamp streaks:** `Weather`, `LampPools.streaks`. **Tyre spray, smoke, crash sparks:** `RoadFx`, `Driving/Render`.
- **Lamps, neon, billboards, gold sparkle on Shwedagon:** `WorldFx` (`setNightGold`), `LampPools`. **Lamps and signs that fall:** `Knockables`.
- **Still, never move:** trees, palms, wires (`YangonRoadside`), laundry and shutters (baked into the walls).
- **Background sound:** `Audio.init`, one built-in wind sound, very quiet, the same everywhere.
- **Not in the code at all:** birds, leaves, dogs, moths, wind, puddles.

Birds and leaves were on the list of 26 Dec ([[2026-12-26 Everything that makes it real Yangon - the list]], Effects and Roads, "next") and left for later. I found no other reason written down.

## Our gaps, alone at night

1. In the car: nothing on the road notices me, only people do.
2. On foot: stop walking and the street is a photo.
3. A lake, a pagoda and downtown sound the same.
4. When the rain stops, it is dry within seconds.
5. My loud car changes nothing but the people.

## The build list, best first

1. **Night sound that belongs to the place.** City hum downtown, crickets near trees and lakes, a far sound now and then; softer in a fast car and in rain. Cost: 3 loops, nothing drawn.
2. **Crows that lift off in front of your car.** On the kerb by day, on lamp arms and wires at night. They go up one by one, circle, land further on. Also at an exhaust pop, a crash, running feet. Cost: 1 flock of 8, 24 small parts moved for 5 seconds, 2 draw calls.
3. **Leaves that jump behind a fast car.** From 35 mph, under street trees only. Clean: leaves, no paper or plastic. Cost: 24 leaves, 12 in the air, 2 draw calls.
4. **Wind you can see.** Gusts lean the 12 nearest trees and palms under one degree and swing 8 wires; more in rain. Cost: 12 parts moved. **Measure first.**
5. **A loud car wakes the street.** Pop, crash or 66 mph close to closed shops: that shutter rattles from where it is, dust falls. Cost: 1 sound, 6 specks.
6. **Puddles that stay after rain and splash.** At the kerb under lamps, gone after 8 minutes. Wheels throw water by speed. Cost: 8 flat pieces, 40 drops a second.
7. **The tea-shop corner moves.** A string of bulbs and a cloth swing in the gust and when a car passes; moths round the bulbs. Cost: 2 corners, 5 draw calls.
8. **The street dog that looks up.** Sleeps at a lane mouth, follows you with its eyes, trots off long before a car arrives. Never hit. Cost: 1 dog.

Weak phones get half or less of each. All eight together may use 6 ms of script per second of play (today 98.5) and 20 draw calls (today about 1,600). These are limits I set, not measurements.

**Build order:** 1, 5, 3, 2, then measure 4, then 6, 7, 8. Number 5 comes early because it is the cheapest.

**Every test:** the same street with the item on and off, alone, 22:00, phone-size picture, low-end mode too; somebody who did not build it says what changed.

## For the owner

Your car has no horn. Birds and the dog would react to one. PC could use the H key; no new button on the phone. Yes or no?

## Not checked

- No sound was listened to. The city hums are not from Yangon: check for sirens and voices.
- No real recording found of a dog bark, a roller shutter or small temple bells in the Pro Sound Effects library.
- Black crows at night may be hard to see: try one flock first.
- Unknown: whether a moving tree costs an extra draw call. No real phone was used.
