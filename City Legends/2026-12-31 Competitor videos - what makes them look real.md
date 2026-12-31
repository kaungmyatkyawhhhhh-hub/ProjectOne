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
