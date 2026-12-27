# Filming the 30 second trailer

Plan: `trailer.json` (27 Dec: shots 3 and 12 are new, the breakout; `build/swarm27/trailer.json` is the old plan, never copy it over) and the note `City Legends/2026-12-26 Trailer - storyboard 30 seconds.md`. What the plan leaves open (lamps, drivers, engine, doors, traffic): `film.json`.

| File | What |
|---|---|
| `make_trailer.py` | the two json files + `*.src.luau` -> `stage_server.luau`, `film_client.luau` |
| `test_trailer.py` | the test without Studio, draws `top_view.png` and `poses.png`. Shots 3 and 12 are measured against the prison's own walls (`tools/prison_kit/plan_*.json`) and `PrisonData.cableAt` |

Change a `.src.luau` or a json, never the two made files. Then run `test_trailer.py`: it must say ALL GOOD.

## In Studio
1. `sh tools/studio_turn.sh take <name> 30 "trailer"` in the background. Pick the Studio by placeId 121430381830562.
2. Edit: `tools/perf/test_store.luau` with MODE = "on". Then Play.
3. Start page: JUST DRIVE (not BREAK OUT), then get out of the car: the film needs you **on foot**, with no menu open. Low-end mode and Reduced Motion off, graphics at 10.
4. Server: paste `stage_server.luau`. It answers with the pieces of two cars.
5. Client: paste `film_client.luau`. It answers "film player ready".
6. Client: stills first, each answers when it can be photographed:
   `return _G.FILM.still(5, 10.5)`, then `still(9, 17.6)`, the prison (below), then `still(1, 0.9)`, `still(7, 13.3)`, `still(7, 13.9)`, `still(11, 22)`.
   Read the answer: it names what is missing, how far the road is from the plan and what stands in the picture.
7. One shot: `_G.FILM.shot(5, 3)` (3 seconds of black, the shot, black). All: `_G.FILM.all(3)`. What it says: `return _G.FILM.log()`.
   Between shots with another place or hour the clock stands still behind black: cut the black out. No break: 1-2, 6-7, 8-9, 13-14.
   Slow filming: `_G.FILM.speed = 0.25` (not for shot 4).

## Recording at 1920x1080
Test > Device emulator > a 1920x1080 screen at 100 %, or the view in a window of its own. Record the view with OBS at 60 pictures a second. Studio's own frame round the picture is cut off afterwards. If the PC is too slow, film at speed 0.5 and play it twice as fast.

## Putting everything back
`_G.FILM.stop()`: camera, figure, hour, rain, HUD, chat, names, traffic, parked cars. `_G.FILM.done()`: the same, and the stage goes too. Then stop Play, `test_store.luau` MODE = "off", `tools/leave_studio.luau` must say CLEAN, free the turn.

## What each shot needs
| Shot | Needs |
|---|---|
| 1, 4, 5, 8, 9, 10, 11, 13, 14 | any version (before 2987 nobody is seen in the cars) |
| 2 | 2987 or later (driver, new roads) |
| 3, 12 | a version with the big prison (map part `Prison`, `ReplicatedStorage.PrisonKit`, `Config.BigPrison`). Without it the pictures are empty and it says so |
| 6, 7 | 3001 or later (the 3D hand game at the ATM). Without it shot 6 films the ATM with a spare camera, without hands |
| 8, 9 | the patrol car's driver: second player in the test, or `_G.FILM.police = <UserId>` of somebody who said yes. Else a plain figure |
| 3, 7, 11, 12 | your own avatar. The dark jacket of the plan is whatever you wear |
| 4 | the real crate scene. The first time the car may still be loading: play it twice |

## The two shots in the prison: what must be seen
| Still | Must be seen |
|---|---|
| `still(3, 3.9)` | his face between the bars, both hands on the bars beside it, his door shut |
| `still(3, 4.5)` | the door half open, his hands off it, only ONE door at cell 4 |
| `still(3, 5.2)` | he runs at us, number 4 and the open cell behind him, galleries on both sides, the hall's lamps on |
| `still(12, 22.6)` | he hangs left of the pole, both hands on the red grips, the tower's search lamp shines behind him, only ONE beam from that tower |
| `still(12, 23.44)` | over the wall, legs pulled up, wire under his feet |
| `still(12, 25.2)` | car with its lights on at the right, he comes down at the left, wall and tower behind. No tree or house in front |

- The answer must not say STILL LOADING or NOT THERE: the cell house is in the scene only near the camera and its lamps go on last. Then ask for the same still again.
- Too dark or too bright: `lamp` (`bright`) of shot 3 or 12 in `film.json`. Another camera: `trailer.json`, in the prison's own plan (`PrisonData.Frame`), then `test_trailer.py`.
- His door, the handle and the search lamp are the film's own copies: the game's go by the server's clock and are unseen meanwhile. `stop()` gives them back.
- No red beacons in shot 12: in the game they only turn in the blackout, and then the search lamps are out.
- Sounds with their ids: `sound` of shots 3 and 12 in `trailer.json`.

## From the shots to the film (27 Dec)
- Picture pass: Studio's own recorder (`video_capture`, keeps the last 30 s, about 22 pictures a second), the shot at speed 0.4, player on foot. Shots 4 and 6: start the recorder before `_G.ready`.
- Sound pass: the same shots at speed 1, the clip holds the game's own sound: `build/trailer/snd/`.
- `cut.py`: 14 clips + `build/trailer/cuts.json` -> `film.mp4` (30.000 s, 1280 x 720, 60 a second, silent). `mix.py`: film + game sound + song -> `trailer_draft.mp4`.
- Still to do: shots with the hero car again (new wheels, plate, glass), a mix without music, eyes that did not make it. The Suno draft may not be published from a free account.

## Not as in the plan, on purpose
- Shot 9: the bus starts to move over at 18.32, not 17.81, and the patrol car brakes harder. As planned the bus hit the hero's tail and the patrol car ended in the bus. Its horn stays at 17.813.
- Shot 7: he changes into the game's seated driver at 14.29, when he is in the seat, not at 14.15.
- Bus, saloon and truck are made on the client from the traffic's own models: the game's traffic only exists there.
- Traffic cars have no lamps (owner, 2 Nov). 
- Engine sounds are the cars' own, driven from outside. The mix is made afterwards.
