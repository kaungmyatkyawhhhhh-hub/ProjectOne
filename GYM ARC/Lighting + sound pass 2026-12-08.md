---
tags: [gymarc, lighting, sound]
date: 2026-12-08
---
# Lighting + sound pass (8 Dec 2026)
Owner: "fix the game lighting, and some things dont have sfx and some things have sfx but too quiet or too loud". Saved v3226, not published.

## Lighting
- **Cause:** the back hall (North Star stand, dumbbell windows, showroom) was outside GymMoodClient's Starter Gym box, so it had the town's look: exposure -0.25 instead of +0.30, full outdoor haze (milky windows).
- **Fix (one script, no Lighting values):** the box now covers the back hall; indoors the haze is thinned, +0.06 contrast and saturation, a slightly brighter cool fill. Exposure unchanged.
- **Zones checked:** spawn hall, Coach Dex, North Star stand, back hall dumbbells = changed (pairs below). Winter Yard + Cane Shop, Strongman yard, street, Pro Gym, Powerlifting = already fine, untouched (`same_*.jpg`).
![[Screenshots/lighting_2026-12-08/pair_02_northstar.jpg]]
![[Screenshots/lighting_2026-12-08/pair_03_backhall_dumbbells.jpg]]
![[Screenshots/lighting_2026-12-08/pair_01_spawn_hall.jpg]]
![[Screenshots/lighting_2026-12-08/pair_06_coachdex.jpg]]
- Phone grade check: `after_02_northstar_phonegrade.jpg`.
- Gym League vs ours: their stand sits in a bright neutral space with a light floor, so its purple light pops; ours sat in a dim warm room. Now the room is lifted and the stand stays the brightest, most saturated thing in it.

## Sound
- Full table (every sound, measured, verdict, fix): [[Audio/sound_table_2026-12-08]].
- 28 outliers re-levelled; treadmill sounds added (our own synth); Ambience SoundGroup added; one mix table in Shared.Audio.
- Features with no own sound but covered by shared ones: Coach Dex shop (Pump Shop window: Click/Whoosh/ShopBuy), North Star window (Click; purchase = Store's TitleUnlocked), Strongman (AirHorn, RecordCheer, StoneThud/TruckCreak), Runway (Posing* sounds).

## Still owed
- Treadmill clips: all 4 Approved (8 Dec); their in-game level next to the per-rep sounds is not yet heard in Play (made at -20 / -18 LUFS, Volume 0.35 / 0.3).
- Real phone speaker + max-graphics check by the owner (Studio captures run at lower quality).
- No sound yet for the North Star lift kit's rep pop (LiftFX.Rep) and no ambience loop at the North Star stand (optional).
