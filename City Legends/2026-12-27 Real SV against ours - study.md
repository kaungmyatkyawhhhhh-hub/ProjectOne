# Real SV against ours: study (27 Dec 2026)

Owner, 27 Dec: "See in the real life lamborghinis? its so glossy and the colourings and stuff and everything looks good, but in our game, our lamborghini doesnt have those so it looks fake", "u have to study them, i dont always have to send a picture", "it must look identical to where the point if i posted on social media, they wont know its a game and they think its real life".

**The bar:** a judge who sees our picture between real photos says "real". Method: find real photos, stand our camera on the same spot with the same lens, list the differences by how much they show, repair from the top, look again.

## The photos
- Best, same angle as our bench: https://commons.wikimedia.org/wiki/File:2015-03-03_Geneva_Motor_Show_4145.JPG
- https://commons.wikimedia.org/wiki/File:Lamborghini_Aventador_LP750-4_SV_IMG_9103_(cropped).jpg
- Rear three-quarter: https://commons.wikimedia.org/wiki/File:Lamborghini_Aventador_Roadster_SV_Monaco_IMG_1226.jpg
- Side: https://commons.wikimedia.org/wiki/File:Yellow_Lamborghini_-_Montecarlo_03.jpg
- Yangon workshop with the same car: https://optimawerkzyangon.com/lamborghini-aventador/

## What was different, biggest first
| Real car | Ours before | Now |
|---|---|---|
| Dark glass, headlight covers, red tail lenses | **No glass at all.** The window and lens meshes carry corner colours with alpha 0; Roblox multiplies that into every see-through part, so they were never drawn | Alpha set to 1 (`tools/cars/GlassBack.luau`). **Same fault on 63 pieces of 22 models**: Chiron, both Veyrons, LFA, LFA Circuit, Revuelto, STO, Performante, SVJ 63, Urus P, DBX, GLS, M5 F90. All repaired |
| Yellow, hue 45 to 52 degrees (measured) | Too orange, one flat colour | 230,166,0, shade in the folds (`PaintShade`), more gloss (metal 0.45, roughness 0.03) |
| Lamps almost black when off, satin black lower trim | Grey lamps, light grey trim | `CarFinish.LOOK` |
| Clean doors, one mark behind the door | A second mark on the door; the old script still under our ZV on the left, a ghost of it on the right; our letters floated 17 mm off the paint | Old letters out, ZV lies 3 mm on the paint |
| Black net wheel (ten forked spokes, centre lock), black rim | Seven double spokes, wide silver ring | New design "Rete10" |
| Pressed number plate where the bumper has room for it | Flat paper, floating | Real 3D plate, see the plates note |

## What Roblox can't do
A true mirror picture of the street in paint and glass (only the sky is mirrored). A still or a short clip from a good angle can pass for a photo, live play from any angle can't fully.

## The lens that makes it look like a photo
About 12 m away, 1 m high, long lens (field of view 24 to 30), background out of focus, the car's front in focus. In a wide lens close to the car every Roblox car looks like a game.

## How to look for the glass fault on a new import
`GB.scan()` in Edit, then `GB.say()`: every new car model must say "without glass 0".

## Real or game: the test, four rounds (all failed)
Judges who did not build it get real photos and our pictures mixed and say real or game. The project's rules load into every judge and mention a car game, so they are not fully blind.

| Round | Result | What gave it away |
|---|---|---|
| 1 | all of ours spotted (90 to 99% sure) | no glass, flat light, plain wheels |
| 2 | 6 of 6 | brown-pink evening, grey shadows, plastic inside |
| 3 | 6 of 6 | soft paint without a horizon, repeated background, plain hands and dash |
| 4 | 6 of 6 (88 to 99% sure); all real photos called real | road made of one even, too big pebble pattern, windows like solid black, plain black tyres, whitish palm leaves, no daylight falling into the cabin. "The car's shape alone nearly passes" |

## Changed after the rounds
- **Skies:** own pictures for noon, evening and night with a street under the horizon, because our paint mirrors only the sky picture. Tool `tools/sky/sky_real.py`. The evening's brown came from the air settings (haze, glare, decay colour), not from the sun.
- **Road:** stones 5 studs a tile instead of 16, worn lanes, patches and cracks (`RoadWear.lua`). Light films on the road lie lower and move with the camera's angle, so tyres keep dark feet at night.
- **Shadow under the car:** two flat unlit beams (`CarFinish.footShadow`).
- **Photo mode (key O):** real lens blur 0.24, empty car, time steps, best picture on every device.
- **Inside:** eye like a real head camera (12 degrees down, view 60), seven cabin materials, roughness pictures so nothing mirrors the sky, windscreen glass with a thin daylight veil (0.86), smooth steering hub, mirrors that show our own street, dash no brighter than 0.7. Block hands stay: the owner's choice.
- **Wheels:** drawn from photos, with real tyre letters, tread, discs and calipers (`tools/wheels/README_v3.md`).
- **Start point:** eight blob bushes replaced, palm leaves without the normal picture that made them flash white, road signs with grey backs.

## Best photo spots and angles
Start corner by the Sedona, car's nose along the road. Outside: noon front 28 degrees, 17 m, view 34; noon side -62; evening front -35. Inside: 16:00, car turned 65 degrees from the sun, exposure +0.9. Never against a plain dark wall.

## Still open
A last round after the new wheel, plate and road wear. Seen: ragged dark line at the door's foot, flat facets close up on the nose, windscreen film visible from outside behind the glass.
