# Inside of lexis_lfa (the V10 two-seater of 2011)

Built offline 28 Dec 2026, driver on the LEFT. Not in Studio yet. Design: `Games/CityLegends/tools/cabins/designs/lexis_lfa.py` (build with `--side left`). Pictures of the real car stay in `build/`, not here.

**Side:** the game's car has the wheel on the left. Of the real cars 238 were left-hand and 198 right-hand drive (without the track package), so left is right.

## Ten things a fan knows it by
1. **One round dial**, about 107 mm, in a real metal ring. Blue ring, 0 below, 6 on top, 30 degrees for each 1000, red from 9, red needle.
2. The ring slides about 5 cm to the right when the driver opens the menu.
3. Thin arcs beside it: water and fuel left, oil temperature and pressure right. Speed and gear are digits in the middle.
4. Wheel with a flat bottom, carbon above and below, red leather grips, silver frame, ENGINE START button on the right spoke.
5. Long silver paddles behind the wheel.
6. Two silver rails run from the dash down beside the high console.
7. One wide, thin air vent across the passenger's side, round turning knobs at its end.
8. Sloping tower: small screen on top, big round knob in the middle, rows of flat keys.
9. Two high red seats with belts through a silver loop; red carpet, black dash.
10. Doors: carbon strip on top, slanted red pull, silver tusk below, round speaker.

## How it was made
- The old inside already had the real shapes. It was taken over piece by piece in new materials. New: the dial picture, ring, needle, side scales, sharp button signs, stitches, inside mirror, a living middle screen.
- **Why today's inside has white cracks:** the middle third of the model (`Body_Cabin_p3`) sits up to 10 mm too far back, the rear third (`p4`) is 1 % too wide. Corrected in `Old`, then the open edges are joined.
- The steering wheel that turns today is 3 % too flat. The second copy in the old cabin has the true size and is used now.
- Wheel, paddles, stalks, pedals, ring, dial face and needle are parts of their own.
- **Lesson:** white dashes on a surface are real slits. The kit moves corners apart on a grid, so corners that differ by a hair (0.4 mm between the thirds) tear open. `Old.weld()` gives them the very same numbers first.
- **Lesson:** the rubber seal and the bare-body check think every car has a rear bench. In a two-seater their rear heads sit in the back window: about 1,100 "bare body" hits there mean nothing.

## Repair round (28 Dec)
- **Carbon you can see:** the shared carbon material is too soft to read. The weave now sits in this inside's own picture: 2 x 2 twill, true size (bundles of 3 mm), light bundles against nearly black ones, and a very smooth roughness picture for the clear lacquer. On the wheel it runs along the rim.
- **Metal:** satin, brushed one way, streaks in the roughness picture too.
- **Wheel frame:** the dents came from thinning it out. It is no longer thinned.
- **Gas pedal:** stands 11 mm higher and 44 mm further back, clear of the carpet, also when pressed 10 of the wanted 13 degrees.
- **Middle screen:** a dark frame with a pane of sleeping glass (both in part `Body_Cabin_Detail`). Its middle is 0.029 m above and 0.41 m in front of the car's root, 177 x 78.5 mm, leaning back 13 degrees. The game's picture lands on it: row `main` under `living` in the build's json.

## When it goes into the game
- Rim, wheel frame, paddles and ring now wear the inside's picture (kind `Detail`), like everything that stands still.
- Old parts out: see `old` in the build's json. Two carbon door panels and two dash strips also stay in `Body_Carbon`: drop them there, the new inside has its own. Boxes (studs from the car's root, faces): `[-2.33, 0.1, -1.04, -2.05, 0.7, 0.77, 458]`, `[2.05, 0.1, -1.04, 2.33, 0.7, 0.77, 458]`, `[-2.27, 0.05, -1.63, -0.45, 0.63, -0.73, 469]`, `[0.45, 0.07, -1.66, 2.27, 0.63, -0.73, 476]`. The `split` row for the same faces in `tools/cars/carfix/lexis_lfa.json` then goes.
- Speed and gear digits need a `texts` line in `OwnDialsArt.lua` on this car's row. The line is in the design file, `dial()`, `c.info['texts']`.
- The models, pictures and numbers wait in `Games/CityLegends/build/cabins27/lexis_lfa/export/` (and `lexis_lfa_circuit/export/`), not yet in `imports/sync/cabins27/`.
- Ring slide: move `DialRing`, `DialFace`, `Needle_rpm` together by +0.050 m to the right.

## Not checked
Nothing was seen in Studio: the light, the moving needle, the ring slide, the living screens, the open doors. The car's own roof paint shows a few thin slits where the shell was cut in two (`Body_Paint_p1` / `p2`): that is in the car, not in this inside.

## Photos
- hotcars.com: "Lexus LFA: Costs, Facts, And Figures"
- clublexus.com: "The Lexus LFA: No Longer a Paper Tiger"
- World Automotive Collection (blogspot): "2012 Lexus LFA Show" (doors)
- carscoops.com, November 2023; supercarnostalgia.com/blog/lexus-lfa (seats, numbers built)
- broadarrowauctions.com am24_r106; edmunds.com 2012 LFA
- The owner's own dial photo: `City Legends/LFA cluster - photo and redraw.jpg`

## In the game (28 Dec)
Placed and seen from the driver's seat. Metal in the colour picture darkened (223 to 134): it burned out to white in the sun. Digits on the dial doubled (Roblox stops text at 100 px, so the canvas is 535, not 1070).
