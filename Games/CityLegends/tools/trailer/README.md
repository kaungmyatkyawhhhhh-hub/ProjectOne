# Filming the 30 second trailer

Plan: `trailer.json` (copy of `build/swarm27/trailer.json`) and the note `City Legends/2026-12-26 Trailer - storyboard 30 seconds.md`. What the plan leaves open (lamps, drivers, engine, doors, traffic): `film.json`.

| File | What |
|---|---|
| `make_trailer.py` | the two json files + `*.src.luau` -> `stage_server.luau`, `film_client.luau` (`--copy` takes the newest plan first) |
| `test_trailer.py` | the test without Studio, draws `top_view.png` and `poses.png` |

Change a `.src.luau` or a json, never the two made files. Then run `test_trailer.py`: it must say ALL GOOD.

## In Studio
1. `sh tools/studio_turn.sh take <name> 30 "trailer"` in the background. Pick the Studio by placeId 121430381830562.
2. Edit: `tools/perf/test_store.luau` with MODE = "on". Then Play.
3. Press DRIVE, then get out of the car: the film needs you **on foot**, with no menu open. Low-end mode and Reduced Motion off, graphics at 10.
4. Server: paste `stage_server.luau`. It answers with the pieces of three cars.
5. Client: paste `film_client.luau`. It answers "film player ready".
6. Client: stills first, each answers when it can be photographed:
   `return _G.FILM.still(5, 10.5)`, then `still(9, 17.6)`, `still(12, 23.6)`, then `still(1, 0.9)`, `still(7, 13.3)`, `still(7, 13.9)`, `still(11, 22)`.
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
| 1, 3, 4, 5, 8, 9, 10, 11, 13, 14 | any version (before 2987 nobody is seen in the cars) |
| 2, 12 | 2987 or later (driver, new roads) |
| 6, 7 | 3001 or later (the 3D hand game at the ATM). Without it shot 6 films the ATM with a spare camera, without hands |
| 3 | a friend: second player in the test, or `_G.FILM.friend = <UserId>` of somebody who said yes. Else a plain figure |
| 8, 9 | the patrol car's driver: the same with `_G.FILM.police` |
| 7, 11 | your own avatar. The dark jacket of the plan is whatever you wear |
| 4 | the real crate scene. The first time the car may still be loading: play it twice |

## Not as in the plan, on purpose
- Shot 9: the bus starts to move over at 18.32, not 17.81, and the patrol car brakes harder. As planned the bus hit the hero's tail and the patrol car ended in the bus. Its horn stays at 17.813.
- Shot 7: he changes into the game's seated driver at 14.29, when he is in the seat, not at 14.15.
- Bus, saloon and truck are made on the client from the traffic's own models: the game's traffic only exists there.
- Traffic cars have no lamps (owner, 2 Nov). The "river of lights" of shot 12 is street lamps, windows and our own car.
- Engine sounds are the cars' own, driven from outside. The mix is made afterwards.
