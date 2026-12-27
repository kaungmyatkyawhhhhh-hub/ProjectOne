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
