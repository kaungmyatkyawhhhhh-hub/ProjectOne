# Inside of pleiad_gc8 (the wide two-door rally coupe of 1998)

Built 28 Dec 2026, driver on the RIGHT, 5-speed manual. Design: `Games/CityLegends/tools/cabins/designs/pleiad_gc8.py`. Pictures of the real car stay in `build/`, not here.

## Ten things a fan knows it by
1. **White dial faces with black leaning numbers** on a dark brushed-metal plate (the task said white on black: the photos say otherwise). From the left: fuel, temperature, the LOCK ladder, revs 0 to 9 in the middle, 0 to 180 km/h with the little display, reset stick, orange needles.
2. Three-spoke leather wheel **without an airbag** (the task said airbag), T-shaped pad, round carbon horn button with a silver ring, red crossed seam. Ours has no letters.
3. Deep round hood over the dials.
4. Passenger's airbag lid with the small square hollow, half-moon outlets for the side windows.
5. Two middle vents in one frame, a narrow strip with the red hazard key below.
6. Three round climate knobs, storage slot, lighter, tray with a small blue plate (ours without words).
7. Black teardrop gear knob with a red crossed seam, 1-3-5 over 2-4-R.
8. Leather hand brake on the driver's side, mirror switch beside it, padded box behind.
9. One-piece seats with a crescent opening: blue suede in two fields on the back and one on the cushion, red thread.
10. Long blue teardrop on the doors, blue panels on the bench and beside it. Pillars and roof are dark.

## How it was made
- The old inside already had the real shapes. Dash, door cards, pillars, floor and seat bodies were taken over piece by piece (`Old`); new are dials, wheel, vents, knobs, lever, brake, suede, thread, bench, belts, pedals.
- `field()` measures an old surface, `lay()` puts a soft-edged cloth panel on it. The lift grows on steep places, or the panel flickers there.
- `thin()` from `ct9a.py` took away about 5,000 triangles nobody misses.
- The parts named `src/` in `car.npz` have the wrong size for this car (its lamp glass has "glass" in its name too): `Old` fits them to the left door first.

## Left out or not sure
- Drilled metal pedals in one photo are an extra; ours are the plain rubber ones.
- The floor, rear trim and window edges that only exist in Studio were not in the checks. Look at them in the game.
- Words and maker's marks on wheel, seats, dials and plate are left out on purpose.

## Photos
- https://japanesenostalgiccar.com/subaru-impreza-22b-sti-sells-for-312555/
- https://www.carscoops.com/2023/03/youd-be-foolish-not-to-want-this-1998-subaru-impreza-sti-22b-but-boy-will-it-cost-you/
- https://gc8doc.com.au/cdn/shop/collections/22b_interiors.jpg (the extra gauges are not original)
- https://www.razaoautomovel.com/wp-content/uploads/2023/07/Subaru-Impreza-22B-Prototype-Colin-McRae-08.webp
- https://www.carfarm.com.hk/en/product/subaru-impreza-wrx-sti-type-r-version-5-gc8-2/ (same two-door body: doors, bench, console; other dials and seats)
