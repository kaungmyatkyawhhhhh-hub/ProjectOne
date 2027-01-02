# Trailer: storyboard, 30 seconds

> **2 January 2027, the owner gave the go:** "For 30 second cinematic trailer, have it build custom character animations, scripted camera movements and cinematic shots, showcasing my game's best features and open my browser and use suno ai to generate a custom soundtrack for my roblox trailer. Upgrade the entire rendering pipeline to AAA standards. Implement HDRI-based image lighting, physically based materials with normal and roughness maps, realistic contact shadows, atmospheric depth, physically accurate reflections, cinematic tone mapping, subtle bloom, temporal anti-aliasing, velocity-based motion blur, and any other relevant post processing techniques. Apply these consistently across every object in the scene. Preserve gameplay and optimise for real-time performance."
> This lifts his "dont do trailer yet" of 28 December. New story and film code: `Games/CityLegends/build/swarm37/trailer/`. Rendering: `build/swarm37/render/`. New Suno song: "Night chase draft" (still his free Suno account: a draft for cutting, may not go public). Below is the plan of December.

Plan only. Exact points, animations and prompts: `Games/CityLegends/build/swarm27/trailer.json`.

**Story:** taxi driver, crate, hypercar, robbery, chase, calm, city, logo.

## 27 Dec: two shots changed
The game starts in the big prison now, so the film shows it. Same length, same places in the music. The rows 3 and 12 in the table below are the old ones.

| # | Time | New | Instead of |
|---|---|---|---|
| 3 | 3.75-5.63 | **Breakout.** He holds the bars of cell 4. Beat 4.219: the door slides open. 4.65: he runs out into the hall, at us, galleries on both sides. Sounds: PrisonDoor, PrisonSiren far away | the taxi |
| 12 | 22.50-25.31 | **Over the wall.** Second drop: he rides the power cable off the roof, the tower's search lamp behind him. Beat 23.438: over the wall, legs pulled up. End: his car waits outside with its lights on. Sounds: CableGrab in the silence before the drop, CableZip, PrisonBreakout | the flight into downtown |

- **Why 12 and not 9:** in 12 nobody was in the picture and nothing happened, every driving game has that shot. 9 is the end of the chase, it belongs to the new story. 12 also starts on the second drop.
- **Story now:** drive, breakout, crate, hypercar, robbery, chase, calm, over the wall, logo.
- **No red beacons in 12:** in the game they only turn in the blackout, and then the search lamps are out. We show only what is really there.
- **Game page video B:** film a real breakout and a real cable ride in play, not these two acted shots.
- Needs a version with the big prison. Stills and what must be seen: `Games/CityLegends/tools/trailer/README.md`. Not seen in Studio yet.

## Two videos from the same shots
- **A, the trailer (30 s)** for TikTok, YouTube and Discord. All 14 shots.
- **B, the game page.** Roblox staff say: real play, no cinematic trailers or acted scenes ([31 Aug 2026](https://devforum.roblox.com/t/gameplay-videos-on-home-help-your-games-get-discovered/4842601)). Use the shots marked B, filmed in real play (22 s), and fill up with a taxi job and a delivery.

## Beat
128 BPM: a beat is 0.469 s, 16 bars are exactly 30.000 s. Every cut is on a beat. Drops at **7.500** and **22.500**, silence just before both, break from 18.750, last hit at **28.125**.

## Shots
Hero car: Enfurecido LB834 ZV (`lambrini_lp750`) in its own yellow. "Eye" = height over the road in studs, FOV in degrees.

| # | Seconds | What happens, what it shows | Place, hour | Camera | Sound |
|---|---|---|---|---|---|
| 1 B | 0-1.88 | Hypercar comes at the lens between a bus and a white car and passes it. Fast driving | Kabar Aye Rd (34716, 26690), 21:00 | Rides ahead, eye 2, passed at 1.41; FOV 45 to 60 | Engine at once, one gong |
| 2 B | 1.88-3.75 | Two hands turn the wheel. You drive | Same road, in the car | Beside the driver, slow push, FOV 52 to 46 | Tyre hiss |
| 3 | 3.75-5.63 | A friend waves, our yellow taxi stops. Jobs, friends | Myanmar Plaza (34629, 27532), 17:24 | Eye 3, from the kerb, FOV 50 to 47 | Horn, brakes |
| 4 B | 5.63-8.91 | Crate goes dark, doors swing, **flash on 7.500**. Rare cars | The game's own scene | Unchanged | Silence from 6.8, drop |
| 5 B | 8.91-11.25 | Big left turn, the towers open up. A real avenue | No.1 Industrial Rd into Kabar Aye, 17:48 | Crane 44 up, FOV 54 to 62 | Short squeal |
| 6 B | 11.25-12.66 | Hands catch flying notes. Robbery with taps | ATM 1 (34614, 27661), 20:24 | The hand game's own | A catch on each beat |
| 7 | 12.66-15.00 | Runs with the bag, looks back, slides in, door shuts on 15.000 | Same kerb | Eye 2.6, in front of the car, FOV 50 to 45 | Steps, door, engine |
| 8 B | 15.00-16.88 | Patrol car closes in behind. Players are the police | Kabar Aye from (34607, 27560), 21:00 | Rides backwards 17 ahead, FOV 44 | Siren |
| 9 | 16.88-18.75 | From above: through the gap, the bus closes it. You can escape | Same road | 64 up, slower than the car, FOV 50 | Bus horn, siren fades |
| 10 B | 18.75-20.63 | Shwedagon far away, nothing else. Respect | People's Park (32300, 38250), 19:24 | Slow drift, FOV 55 | Harp, wind |
| 11 | 20.63-22.50 | Leans with crossed arms, scissor doors rise. Your avatar, your car | Inya Lake (34594, 27290), 19:36 | Eye 2.6, push in, FOV 42 | Doors, drum roll, silence |
| 12 B | 22.50-25.31 | Low flight over the car into downtown. Big city | Sule Pagoda Rd from (36042, 44300), away from Sule, 21:00 | 34 down to 14, 215 studs/s, FOV 62 | Second drop |
| 13 B | 25.31-28.13 | Headlights fill the picture, black. Your turn | Kabar Aye (34733, 26560), 21:00 | Backs away, car catches it, FOV 40 | Limiter, cut dead |
| 14 B | 28.13-30.00 | The drawn logo, nothing else | Black | None | One hit |

The end cuts back to shot 1 as a loop.

## Is it in the game?
- **Now:** traffic, taxi, crates, scissor doors, Shwedagon view, police as players.
- **Version 2987 or later:** rebuilt roads, visible driver (2, 5, 12).
- **After 2987:** 3D hand games (6, 7).
- Put the trailer out only when that version is live. Film without a filter: nothing may look better than the game.
- **Acted:** the wave, the run, the leaning, the stand-in police driver. The crate car is a Legendary: 6% in the Premium crate, at least one in 8. The video claims nothing.
- Left out: guns, bank. Spares: showroom, photo mode.

## Animations (key poses in the file)
Players on foot are R15, drivers R6.
1. `wave_down_taxi` 1.88 s
2. `run_bag_look_back` 0.94 s
3. `slide_into_seat` 0.70 s
4. `lean_crossed_arms` 1.88 s
5. `hand_on_wheel` 1.88 s: only the car's `Steer` value moves, the game already turns the arms.

## Cost
Players: nothing, the script stays in Studio. Builder: one camera script, one pose player, stand-in cars.

## Music for Suno
Turn on Instrumental. Make a long song, stretch it to exactly 128 BPM, cut 16 bars.
**Chosen, 27 Dec: Night drive** (by Claude, the owner had put autopilot on; a word from the owner changes it). Reason: the trailer is a night drive, cut on the beat, and it still has the drum circle and gongs of Yangon in it. Golden harp stays as the second choice.

**Night drive**
> Instrumental only, no vocals, no choir, no chanting. 128 BPM, 4/4, D minor. Cinematic electronic music for a night city driving game trailer. Tight punchy club drums, deep sub bass, dark analog synth pulse. Accents from a Burmese hsaing waing: rolls on the tuned drum circle and short bright hits on the brass gong circle. Low sparse intro, rising build, one beat of full silence, big drop, short calm break with solo gong circle, second bigger drop, one final hit with a long ring. Modern, confident, clean mix.

**Golden harp**
> Instrumental only, no vocals, no choir, no chanting. 128 BPM with a half-time feel, A minor. Hybrid trap and film score for a city car game trailer. Huge low drums, 808 bass, crisp hi-hats, wide warm strings. Lead melody on a Burmese saung gauk arched harp, plucked, simple and easy to remember, five-note scale. Harp alone at the start, drums join, sudden stop, heavy drop, quiet harp break, second drop with full strings, one last drum hit that rings out. Proud, warm, cinematic.

**Suno's rule (read 26 Dec):** A song from a free account belongs to Suno and is only for private, non-commercial use, so it can't go in an advert for a game that earns Robux ([ownership](https://help.suno.com/en/articles/2746945), [terms](https://suno.com/terms)). A song made and downloaded on a paid plan is yours for commercial use, but paying later doesn't free older songs ([help](https://help.suno.com/en/articles/2425729)).

**Price:** Pro is $8 a month paid yearly, about $10 by the month, plus tax ([pricing](https://suno.com/pricing)). Buying is the owner's step.
**Without paying:** TikTok's own commercial music library on TikTok, a CC0 track elsewhere.
**Video B:** music from Roblox's catalogue, not Suno. Five tracks of our own playlist are in the file.

## Roblox's rules for the page video
[Official page, 18 Dec 2026](https://create.roblox.com/docs/production/publishing/thumbnails): free, 3 uploads a month (rejected ones count), each one reviewed. No lyrics, no voice-over, no sale text, nothing that isn't in the game. The logo is allowed.

## What good trailers do (measured)
- [Midnight Racing: Tokyo](https://www.youtube.com/watch?v=K81K3oyukIc): about 20 cuts in 28.5 s, a car first, logo last. Too dark on a small screen.
- [Jailbreak](https://www.youtube.com/watch?v=FtXON4WbUCM): at least 16 cuts, logo in the last 2 s.
- More cuts are not better ([Derek Lieu](https://derek-lieu-yrd2.squarespace.com/blog/2023/4/23/more-trailer-editing-is-not-better-trailer-editing)). Ours: 14 shots, 2.1 s on average.

## Not checked
- No camera line, car path or pose was run in Studio. Lamps, trees, wires or footbridges may be in the way (5, 9, 12 most). The poses were only drawn on a plain block body.
- The car shapes, also the one in `UI.LOGO`, look like real cars. Safer for shot 14: `UI.LOGO_WORDS`.
- Page video length, file size and picture size: not on Roblox's official pages.
- No song or sound was heard. May Roblox's catalogue sounds be used outside Roblox? Not looked up.
