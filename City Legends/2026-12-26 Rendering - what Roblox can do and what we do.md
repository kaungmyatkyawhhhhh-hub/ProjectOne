# Rendering: what Roblox can do and what we do

26 Dec 2026. The owner asked: "Upgrade the entire rendering pipeline to AAA standards", with a list. Roblox draws the picture itself. We can turn its knobs and give it good materials. We can't add a new kind of rendering. This is every word of the list, checked in Roblox's own pages.

| Asked | Possible? | What we do |
|---|---|---|
| HDRI image lighting | In part. The sky picture lights the world and is mirrored in paint ([Lighting](https://create.roblox.com/docs/reference/engine/classes/Lighting)). It takes six ordinary pictures, no HDR file ([skybox](https://create.roblox.com/docs/environment/skybox)) | On already. Next: cut our sunset and day sky from a real HDR sky |
| Physically based materials, normal and roughness maps | Yes ([SurfaceAppearance](https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance)) | 155 own materials. 8,217 plain parts on famous places still to do |
| Contact shadows | In part. No setting. Soft corner shading seems to run only at high quality on PC | A soft dark patch: cars have it, people get it now |
| Atmospheric depth | Yes. New: clear air near the camera ([Atmosphere](https://create.roblox.com/docs/reference/engine/classes/Atmosphere)) | Near street clear, far city fades. Not fog |
| Accurate reflections | In part. Smooth things mirror the sky picture outside and a blurred room inside ([Roblox post](https://devforum.roblox.com/t/better-indoor-reflections-live-for-future-lighting/1365721)). Cars and lamps are not mirrored | Phones get the full sky mirror. Wet road: our lamp streaks stay |
| Cinematic tone mapping | In part. Two choices only, Default and Retro ([effects](https://create.roblox.com/docs/environment/post-processing-effects)) | Default stays. Exposure and colour already change by the hour |
| Subtle bloom | Yes | Tighter glow round lamps |
| Temporal anti-aliasing | No. No setting for any kind of smoothing | Nothing. We will not claim it |
| Velocity motion blur | No. Only a blur over the whole picture | Our speed streaks and dark edges stay |
| Every object in the scene | Yes for light and air, not for materials yet | The famous places are next |
| Real-time performance | Yes, if we stay careful | No new light, no new full-screen effect |

## What changes now
In one new script, `client/Look27`, that can be switched off whole (`Look27.undo()`):
1. **Clear near air.** Haze starts 180 studs away by day, 120 at night, 50 in rain (was 0). There is never more haze than before.
2. **Tighter glow.** Bloom size 28 becomes 24 by day, 20 at night, 22 in rain.
3. **Ground light.** The light from below was night blue all day. Now a little warm by day, neutral at night.
4. **Patch under people.** Walkers and players on foot get a soft dark patch, at most 16, on cheap phones 10. Phones draw no shadows, so people seemed to float.

Outside the script: phone reflections from 0.8 to 1 (one number in Config).

Cost on an iPhone 9 or A51: three numbers, and at most 10 flat patches of two triangles each. In low-end mode the haze starts sooner (x 0.6) and bloom stays off.

Inside rooms nothing changes: DayCycle has its own light there.

The full list with today's value, new value and undo: `Games/CityLegends/build/swarm27/look_needs.md`.

## Our skies
None comes from a known real HDR sky. Day and Night are our own drawings, made from numbers (`tools/sky/sky_faces.py`). Sunset and Dusk are Creator Store pictures, and nobody wrote down where they came from.

Free real ones, licence CC0 ([Poly Haven](https://polyhaven.com/license)), not downloaded:
- Sunset: [Belfast Sunset, sky only](https://polyhaven.com/a/belfast_sunset_puresky), 4K, 17.4 MB
- Day: [Qwantani Noon, sky only](https://polyhaven.com/a/qwantani_noon_puresky), 4K, 17.9 MB

Night stays ours: it was drawn for how dark Roblox shows a night sky.

## Announced, not usable yet
- Film colour table and a strength for the soft corner shading: [pending](https://create.roblox.com/docs/updates/pending).
- Blur on parts of the screen, good for the edges at speed: [test version, can't be published](https://devforum.roblox.com/t/studio-beta-uiblur/5025072).
- A lacquer layer for car paint: [early access, not on phones](https://devforum.roblox.com/t/early-access-build-richer-more-believable-materials-coat-occlusion-and-new-surface-controls/5027583).

## What the owner already refused
Fog, grain (soft shadow edges, distance blur), blurry textures, neon glow, dark spots, dim yellow main roads. Nothing here brings one back.

## Not checked
- Nobody has seen these numbers in the game yet. They are first guesses to judge by eye.
- No frame time measured, and no real phone.
- Look27 compiles and passes a small test outside Roblox (on, off, low-end, jump, car seat, undo). It has not run in Roblox.
- If the clear air shows the edge of the map: lower the day number first.
- That smoothing and corner shading depend on the quality level is what players report on the forum. Roblox does not say it.
- Roblox's release notes 727 to 748 were not read one by one.
- People who are not street walkers (staff in venues) get no patch.

## Learned on 27 Dec
- Our car paint (metal 0.45, roughness 0.03) mirrors sharply, but only the sky picture, never the street. So the sky picture needs a street under its horizon.
- The colour of the air (haze, glare, decay) is mirrored by every surface: that was the brown evening.
- A SurfaceAppearance ignores corner colours, a MaterialVariant shows them. A see-through part multiplies the corner alpha in: alpha 0 = never drawn.
- Far from the map's middle a mesh corner snaps to steps of 1/256 stud: fine shapes belong in pictures.
- A shadow patch must be unlit (a flat Beam), a Decal turns grey in the shade.
