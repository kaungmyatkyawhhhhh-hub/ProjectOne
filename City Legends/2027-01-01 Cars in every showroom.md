# Cars in every showroom (1 Jan 2027)

**The owner:** "put cars in the dealerships and show rooms too, also u can buy cars from any showrooms".

## What a player gets
- 22 showrooms and yards have real cars of the game inside (90 cars, 26 kinds), plus Rider Auto Premium Exclusive with its own four and a turning one. Walk in, stand at a car, press E (TAP on a phone): the dealer opens at that car. Buy it and drive out in front of that same showroom.
- Selling, trailers and test drives work at all of them too. Each has a sign on the map and a gold sign on the small map.
- Only cars you can buy with cash stand there. Import cars still come only from crates.
- Not in Optima Werkz and the three workshops: they repair, they don't sell. Nothing stands on the forecourts (owner, 31 Oct).

## How
- List of rooms: `src/shared/Showrooms.lua` (place, size, door, cars, where a bought car comes out). A new room = one line there; test `python tools/market/test_showrooms.py`.
- Cars: `src/client/ShowroomCars.lua`, only on the player's own device, only the nearest room, gone 420 studs away. Phones on Low build 3.
- Halls: `tools/yangon/ShowroomDoors.luau`: `M.go()` door openings and the old parked cars out, `M.inside()` walls, floor, ceiling, lamps and name wall, `M.check()`.
- Cost at one hall on a PC: 163 draw calls, 0.55 million triangles for six cars.

## Found on the way
- **Lit windows without a house.** The night windows are baked in big sheets, like the old shop signs. 1,899 pieces of glass hung where new places stand; now 0. After every new KeepOut box: `tools/yangon/NightCut33.luau`, `N.go()`.
- Washing and awnings stayed in the air when their house went: the kit streamer now takes them within 5 studs of a box.
- Round pillars of eight halls were lying down: only short stubs hung in the glass.
- White cars burned out in the dealer screen: `CarStudio.paint` makes the lamps softer for light paint.

## New places
- **Central Fire Station** (Sule Pagoda Road) and **Waziya cinema** (Bogyoke Road), from real photos: `FireStation33.luau`, `Waziya33.luau`, ids in `Swarm31_ids.luau`.
- **Bank fronts on 15 spots are drawn but NOT in the game**: no photo of any of these 15 branches was found, and a place without a photo is not built. `BankFronts33.luau` waits.

## Honest
- The insides are plain: no photos of the real insides were used.
- Not tested: two players at one showroom, a real phone, every one of the 22 rooms by eye (seen: Prestige, Nissan hall, TTAS, Silverline, Green Auto, Rider main).
