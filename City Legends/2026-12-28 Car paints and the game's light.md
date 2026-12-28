# Car paints and the game's light (28 Dec 2026)

**Rule: never type a photo's colour in as a car's paint.** The game's light turns it. `python tools/cars/paint_light.py <r g b of the photo>` says what players would see and which number to type.

How it was found: two judges compared 58 repaired cars with real photos and both saw "red is pink, yellow is lemon", but they disagreed about orange and blue. So it was measured: pictures of 31 coloured cars in the game (13:00, front, side, rear) against their paint in `Cars.lua`.

| Paint | What players see |
|---|---|
| red | 8 to 10 degrees towards pink |
| dark orange (hue 14 to 20) | 6 to 8 towards red |
| light orange (24 to 30) | 1 to 6 towards yellow |
| yellow (39 to 43) | 7 towards lemon |
| green | almost right |
| mid blue (214 to 219) | 4 to 7 towards cyan |
| dark blue (222 to 229) | 4 to 5 towards violet |
| light silver | almost white |
| strong orange and yellow | a quarter paler |

- The curve guesses a car it has not seen to 1 degree in the middle, 6 at worst (blues near 219, where the turn changes sides).
- 25 cars got a new number from it: `tools/cars/paints.json`. It wins over the field `paint` in `tools/cars/carfix/<car>.json`, and `shared/Cars.lua` already has it.
- Calculated, not seen: put one red, one yellow and one blue car in Studio first, look, then the rest.
- A new sky or light setting means measuring again.

**One table (28 Dec, later):** `tools/cars/paints.json` is the only place for a car's repaired colour. `carfix.py` puts it into every repair list by itself (eight cars had their new colour in no list, so it would never have reached the game). A new colour = change `paints.json` and `Cars.lua`, nothing else. New in it: `bnw_m3_e92` 240,97,8 (was too red beside photos). The three Chirons get their factory colour from their body picture, not from this table: look at them in Studio.
