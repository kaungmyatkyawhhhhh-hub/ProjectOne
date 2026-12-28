# Wheels for the four new cars (28 Dec 2026)

Made offline with the v3 wheel maker. Nothing is in Studio, uploaded or in `src/` yet. Files: `Games/CityLegends/build/wheels4/<car>/` (this PC only, not in git).

## Which wheel and why

| Car | Wheel | Why this one |
|---|---|---|
| CLS 63 AMG C218, 2014 | 19 inch AMG, five twin spokes, titanium grey, cut faces | On the 2013 US car and both photos of the 2014 S-Model I found; others had five triple spokes or black wheels |
| CLA 45 AMG C117, 2015 | 18 inch AMG, five twin spokes, titanium grey, cut faces (A176 401 00 00) | On three photographed cars; the 19 inch multi-spoke is the option |
| G 63 AMG W463, 2015 | 20 inch AMG, five twin spokes with a second bright V round each window | Grey on one car, same shape in black on two more; the option is a black five-spoke |
| Lexus LX 570 J200, 2016 | 21 inch, ten split spokes, dark grey and cut (42611-60C90) | On 5 of 8 photographed cars, the 2016 one too; 20 inch is the smaller one |

## Measures

| Car | Front rim | Front tyre | Rear rim | Rear tyre |
|---|---|---|---|---|
| CLS 63 | 9.0J x 19 ET37 | 255/35 R19 | 10.0J x 19 ET47 | 285/30 R19 |
| CLA 45 | 8.0J x 18 ET48 | 235/40 R18 | same | same |
| G 63 | 9.5J x 20 ET50 | 275/50 R20 | same | same |
| LX 570 | 8.5J x 21 ET54 | 275/50 R21 | same | same |

Rim to tyre (diameter): CLS 0.75 front and 0.758 rear, CLA 0.733, G 0.669, LX 0.68. Tyre height: CLS 0.661 / 0.654 m, CLA 0.645, G 0.783, LX 0.808.

Brakes (pieces of the v3 kit, no letters): CLS drilled disc, red 6-piston front and 4-piston rear. CLA drilled front, plain rear, red. G drilled, red. LX plain disc, grey. **Disc sizes are set by eye from the photos, not from a data sheet.**

## Where it comes from
- CLS: [photo](https://commons.wikimedia.org/wiki/File:Front_Wheel_-_2013_Mercedes_CLS_63_AMG_(9267460745).jpg), [tyres](https://www.goodyear.com/en-us/vehicles/Mercedes~-Benz/CLS63-AMG/2014), [rim sizes, owners' forum](https://mbworld.org/forums/e-class-w212/869534-w212-e63-19-wheels-2014-e550-4matic.html)
- CLA: loose rim on or24.de (36529), [sizes](https://www.kunzmann.de/shop/en-gb/p/tires-wheels-cla-w117-amg-18-inch-alloy-wheel-set-5-twin-spoke-wheel-from-the-cla-45-titanium-gray-5875.htm)
- G: [photo](https://commons.wikimedia.org/wiki/File:Mercedes-Benz_W463_G_63_AMG_at_Legendy_2014.JPG), sizes from Kunzmann's W463 listing
- LX: [photo](https://commons.wikimedia.org/wiki/File:Lexus_LX_570_URJ201_FL2_Sport_Starlight_Black_Glass_Flake_01.jpg), [2016 car](https://commons.wikimedia.org/wiki/File:2016_Lexus_LX_570_(5.7L),_rear_7.7.19.jpg), [size and offset](https://www.hubcaphaven.com/p/23832/aly74341-lexus-lx570-wheel-charcoal-machined-4261160c90.html)

## Files and how to build
- `<Name>.glb` = the kit pieces with pictures, `<Name>_wheel.glb` = whole front and rear wheel in metres, `<Name>_sheet.jpg` = next to the real photo.
- `sh tools/swarm/slot.sh python tools/wheels/build_wheels4.py <Name>` (`--quick` to look, `--plain` also makes the file the upload step takes). Names: BentzCls63s, BentzCla45, BentzG63, LexisLx570.
- Designs: `tools/wheels/designs/`. New helpers: `pose_marks.py` (camera from the photo), `trace_view.py` (photo laid flat with a grid), `rim_points.py`, `depth_scan.py`.

## Learned
- Light and dark triangles on a cut face = the slope of a sunk groove leaks onto the flat metal. `wheel_library_v4.py` reads each triangle from its own side of the groove. The shared `wheelkit.py` still has the old way.
- A Blender script error does not stop a build by itself: `--python-exit-code 1`, or the sheet shows old pictures.

## Results
| Wheel | Face (limit 6,000) | Whole wheel without tyre and brakes (limit 10,000) |
|---|---|---|
| CLS 63 | 5,690 | 8,640 (rear 8,664) |
| CLA 45 | 4,546 | 7,496 |
| G 63 | 4,969 | 7,919 |
| LX 570 | 5,608 | 8,198 |

3D gate, all eight files: **no FAIL, but no full PASS either.** Sheet PASS everywhere. Shade is LOOK (some parts have no texture: a person must judge). Tris is LOOK (no limit was given to the gate; front and rear wheel with tyres and brakes together are 29,978 to 32,700). Views PASS, except the CLA: LOOK, because the slow PC saved the file two minutes after its front picture; both are from the same run.

Repairs after comparing: CLS hub and bolts, rim edge, paint and triangles (two rounds and more). G and LX one full round (blotches on the cut faces), LX also its spoke kink. **CLA: no repair round, the first shape already lay on the photo.**

## Weak points
- Judged by the maker only: no blind judge, not seen in the game or on a phone.
- The AMG letter plate on the rims is left out on purpose.
- The G photo is taken at a steep angle and the LX photo cuts off the top of the rim: depth there is estimated.
- G: the brake in the photo peeks out at two places, ours at one.
- Tyre words VELODROME / STRADA SPORT are the made-up ones of the kit.
