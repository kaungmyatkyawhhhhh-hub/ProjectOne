# Inside of nisun_gtr_nismo: what the real car looks like

28 Dec 2026. Real car: the track version of the 2015 model year, sold in Japan, so the driver sits on the right.
Why that year: in the game this car shares the body of `nisun_gtr` (the 2012/13 outside), so it gets the earlier dash, not the 2017 one with the 8-inch screen. If it ever gets a 2017 body, the dash has to be made again.
Our design: `Games/CityLegends/tools/cabins/designs/nisun_gtr_nismo.py`. It uses the sister's file `nisun_gtr.py` for dash, doors, console and rear places: a repair there reaches this car at the next build. No pictures of others here, only links.

## Ten things you recognise it by
1. Steering wheel in dark grey suede all round, a red mark at the top (about 2 cm wide), red thread along the inside, a dark bronze frame round the leather middle.
2. Rev counter with a broad **red band** behind white numbers 0 to 8, dark blue display at its lower right.
3. Speed dial (0 to 340) with a carbon face. Red needles, not orange.
4. The hood over the dials is suede with two red seams at its front edge. **Only the hood**: the rest of the dash top is black leather.
5. One-piece high seats: black leather sides, **red suede in the middle** (the 2012 car is the other way round: black middle, red stripes).
6. Two real openings below the head part, in black frames: you see through them.
7. A black leather tongue in the red seat cushion, from the front edge.
8. The backs of the front seats are bare carbon with a broad slanting weave.
9. Red thread everywhere: double on the dash, doors and seat edges, single along the gear plate.
10. Gear lever with two padded red cheeks and a dark metal spine; below the radio a carbon panel with a disc slot and a small metal plate (ours is blank: no names).

Also: red leather door grips, a red lamp glass low in the door, dark steel rings round the vents, dark paddles, black roof.

## Where I looked
- https://toprankglobal.jp/stockdetail/108229/2015%20Nissan%20GT-R (a 2015 car, right-hand drive: wheel, dials, hood, seats, seat back, doors, lever, rear)
- https://car.watch.impress.co.jp/docs/news/624305.html (the show in Japan, November 2013: seat from the door)
- https://www.carbodydesign.com/gallery/2013/11/nissan-gt-r-nismo/9/ (dials, small picture only)

## Lesson
From memory I had the seats the wrong way round (red sides, black middle) and the whole dash top in suede. The photos took ten minutes.

## Into the game (28 Dec, written, not in Studio yet)
- The Zenith borrows the R35's body, so it always showed the R35's inside. Now a trim may have its own copy: `CarModels.<trim>@doors`. `CarSkin.insideOf` picks it; lamps, needles, screens and plates stay under the body's name (their places are the same in both cars, compared).
- `CabinPlace27.luau` (table `BODY`) makes that copy from `nisun_gtr@doors` by itself. `rhd_hooks.py` and `screens.py` are not needed for it.
- Undo: `_G.run("CabinPlace27","nisun_gtr_nismo","undo")`, then delete `CarModels.nisun_gtr_nismo@doors`.

## In the game (28 Dec, version 3184)
Seen in a Play. Its screen and mirrors were dead: the screens looked for rows under the trim's own id. CarScreens now takes the rows of the body it sits on (Cars.modelOf), so the Zenith shows the R35's six gauges.
Not checked: doors open, night, a phone, a judge who did not build it.
