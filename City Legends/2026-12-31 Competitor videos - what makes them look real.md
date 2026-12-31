# Three competitor videos, watched frame by frame (31 Dec 2026)

Every frame at 30 a second was looked at. The sound was measured (loudness, pitch pictures), **not heard**. Methods only: never their names, art or map.

| | A: car game, one take | B: "Day 1 of making a luxury heist game" | C: teaser with four friends |
|---|---|---|---|
| Link | [video](https://vt.tiktok.com/YSJkfPDETE/) | [video](https://vt.tiktok.com/YSJjJyfrSH/) | [video](https://vt.tiktok.com/YSJjJHkUV1/) |
| Posted | 27 Dec | 30 Dec | 30 Dec |
| Views / likes / saves | 17,100 / 1,301 / 349 | 132,700 / 14,000 / 6,048 | 97,300 / 6,523 / 2,128 |
| Length, cuts | 22.8 s, 0 | 25.1 s, 9 | 28.6 s, 4 |
| When | late afternoon | night, indoors | night, tunnel, petrol station |

## Why they look real
1. **You always see where the light comes from.** A: one low warm sun, blue shade. B, C: tubes, lamps, flames, police lights, and their colour lands on road, ceiling and paint.
2. **Glass is glass:** you see seats behind it.
3. **A soft dark patch under every car.**
4. **Few things, all finished.** B and C hide the world in the dark. We drive by day too and can't.

## Where they are weak (we can win)
Clean, even roads. Empty cities, no traffic. The same police car four times. Flat yellow windows. Street lamps without light on the road. Leaves burnt white. Blank plates. C's motion blur looks added in an edit, so it proves nothing about live play.

## Sound
A: quiet voice, then music from 4.5 s (13 dB louder), the drop just before the turn into the sun. B: low steady tones, the loudest second is the engine start, rain cut hard with the picture. C: music, engine rising in the tunnel, probably sirens and an electric whine; the flames are wide noise.

## Small things worth having
- Engine start in order: dials, light strips 0.3 s later, headlights on the wall ahead, then D; engine sound on the very first frame.
- Flame: one white frame, then 0.4 s orange, sparks 0.3 s longer; its light colours the road and stops with it.
- Police lights change every 3 to 5 frames, each car out of step.
- B's robbery goal: an empty case at home, "last case, nothing inside yet". The collection's worth counts up.
- Robbery words: item name, one grey line, price. "Wait" when a light sweeps past.
- TikTok: strongest thing in frame 1, a new place every 2 to 3 s, last frame = first frame.

## Not for us
The chain of "close pass" pop-ups in A (owner: annoying). Mirror floors everywhere.

## Used from video A (31 Dec, owner: "use the studies from the first tiktok video first")
Picture: `2026-12-31 golden light and camera, old and new.jpg`.
- **Late afternoon light** (`DayCycle.GOLD`, game hour 16.9 to 18.1): brightness 3.7, sun colour 255,204,112, shade 90,106,142, density .10, haze .5, glare .25; the sun stays about 17 degrees up for longer (`SUN_CLOCK` 17.6 = 16.92). The sky with lit clouds stays.
- **Camera distance counts from the car's own rear bumper** (`rearOf` in Driving/Render.lua). Before: from its middle, so the car filled 40 to 50% of the picture and its bumper was cut off, since the cars got their real size. Now 21 to 28% for five cars (theirs 26%). Immersive 8.8 back and 4 up, Low 6.2, Chase 12.
- **Flame light:** first moment white, then orange, fades slower (26 instead of 50), range 16 instead of 12. Forced on in a Play it colours the ground; a real flame was not seen in that Play. The offline flame test passes.
- **Road marks:** a few more patches and strips, a little stronger (`RoadWear`: 76 instead of 60).
- **A judge who built none of it,** light against A's frames: old 2.5, first try 5, now 6 to 6.5. Left: the sunlit road stays too dark and does not shine towards the sun (smoother wheel tracks: not built); white paint in the shade turns a little pink; shade under trees nearly black.
- Lessons: a pale sky makes golden light look like noon. A sun of 255,178,96 makes white cars pink. Brightness 6 burns out white walls. Judge light in a Play, towards the sun and with the sun behind you.
- Not used: the close-pass chain, the huge sun.
- Next: videos B and C (police light on the road, engine start order).

## Used from video B (31 Dec, on top of video A; nothing of A replaced)
Owner: "use the studies from the second video, no need to replace the studies from first video, we are just upgrading everything".

- **The garage wakes up.** Three rows of ceiling tubes come on one after the other (0.3 / 0.7 / 1.1 s, one blink, a real switch sound each). `Workshop.lua` `wake`.
- **The garage has its own light at every hour.** Before, the evening outside dyed it brown. `ROOM` and `AIR` in `Workshop.lua` are written before every picture (the clock writes the town's light 4 times a second); `townLight()` gives the air and the mirror back when the garage closes. Floor = our real concrete `StudioConcrete`, tubes white (255,246,234).
- **The paint mirrors the garage, not the street.** Car paint in Roblox only mirrors the sky picture, so the garage brings its own (`tools/garage_sky.py`, "GarageSky"). The tubes are drawn 3 times as wide as built: a sky can't be brighter than white, thin ones were lost. Walls and ceiling cast no shadow, or the room would block it. On weak phones: no own sky and no mirror.
- **Car lamps start in order:** dials at once, day strips after 0.35 s, low beam after 0.8 s (`Driving/Render.lua`). Measured in a Play: 0.9 s from sitting down to the low beam.
- **MY CARS: one number that climbs, one empty place.** COLLECTION VALUE = what your cars cost together, counts up when you own more. NEXT CAR = the dearest dealer car you can pay for, else the cheapest one you still save for, with a bar; a press opens the dealer on that car. (`CarsPage.lua`)
- **Left out on purpose:** clear traffic glass (the owner wants dark tint), a task list on the driving screen (stays calm), more lit windows, wet streaks on dry roads.
- **Testing:** the 3D glass windows are invisible for `screen_capture`; `workspace.FlatUi = true` on the client and open the window again works. Undo of all of it = version 3365.

![[2026-12-31 garage, before (top) and after.jpg]]
![[2026-12-31 my cars, collection and next car.jpg]]

A judge who built none of it (video B's garage = 10): old garage 3.5, first try 5, now 6. Its three complaints built in: steel chests instead of black blocks, a soft shadow on the floor, the next car's name and "COLLECTION VALUE". Left: lamp reflections in the paint are short spots, the floor does not mirror, the back wall is bare.

## Used from video C (31 Dec, on top of A and B; nothing replaced)
- **Police light falls on the street.** `Police.lua` "PatrolGlow": one light per patrol car without shadows, beside the car on the side of its colour, range 22; nearest 4 cars, on a weak phone 1; by day a quarter as strong; every car on its own beat, still 2.5 flashes a second (never more than 3).
- **The night sky is no longer black.** The sky picture hardly shows at night in Roblox; what colours it is `Atmosphere.Color` and `Decay` (`R_NIGHT` in `DayCycle.lua`: 158,162,196 and 112,104,112; before 34,35,40 and 18,19,23). Pure navy (145,166,235) was too blue. Sky pictures lifted too (`tools/night_sky_lift.py`; the old ids: Bk 79381037559940, Ft 100711745619111, Lf 88374489567957, Rt 138753234617932, Up 124261342912141).
- **Already there:** white first moment of the flame, light of the flame on the road, the small kick at a gear change, the soft shadow under every car.
- **Left out on purpose:** sparks (owner: "make the car exhaust flames not sparks"), neon at petrol stations (Yangon has none), the mirror floor (a flipped copy of everything: doubles the drawing), e-bikes and wheelies (Yangon has no motorbikes).
- **For the trailer later:** the strongest thing in the first picture, a new place every 5 to 9 seconds, one hidden change of scene through a window or a phone, the last picture leads back to the first.
- Judge: night street old 4, first try 5.5 ("too blue, one flat wash"). After that the sky went greyer and the light got a side; that last step was not judged again.

![[2026-12-31 police light and night sky, before (top) and after.jpg]]
