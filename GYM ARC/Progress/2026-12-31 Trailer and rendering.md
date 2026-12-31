# Trailer (30 s) and rendering, 31 Dec 2026

## Trailer
- File: Downloads/GYM ARC trailer/GYM ARC trailer 30s.mp4 (1920x1080, 30 fps, 30.0 s, -13.6 LUFS). 16 shots, own animations (walk, deadlift, squat, curl, press, bench with a spotter, arm wrestling, flexes), scripted camera, cuts on the beat (137 bpm).
- Music: Seismic by Shane Ivers (CC BY 4.0). The credit line must go in the description. Suno's free plan does not allow use for a game that earns money, so it was not used.
- Not for the Roblox game page (that needs plain gameplay): TikTok, YouTube, social.
- Kit: private notes, big_upgrade/trailer/scripts_31dec/final (8 scripts + cut.py). It is NOT in the game.

## Rendering, in the game
| Asked | What Roblox has | Done |
|---|---|---|
| HDRI light | sky pictures + environment light | already on, kept |
| Normal / roughness | material variants | 224 plain metal parts now brushed or painted steel, 22 white bars now chrome |
| Contact shadows | no setting | 74 soft painted shadows under machines; softer (0.78) in low graphics, they turned near black there |
| Depth, tone mapping, bloom | Atmosphere, built in, Bloom | already right, kept |
| Reflections | room and sky mirror only | kept |
| TAA, velocity motion blur | do not exist | film only: slow filming + blended frames |
| Shadow edge | ShadowSoftness | 0.65 -> 0.5 |

## Lessons
- Never park parts thousands of studs away: every room lamp goes dark (the film was black until parked at y = -60).
- Shadows on 6 hall point lamps cost about 5 ms a frame: film only.
- Painted shadows must be looked at in low graphics too.
- video_capture stops at 30 s: film in pieces.
- GymArcCheck FULL takes longer than one tool call: start it row by row in the background and read the results.

## Check (v5521)
All FULL rows pass, run in parts, except: newstart and firstmin not run (the tutorial was checked on v5510 and not touched since). Order traps: run reps and shop before skins, never cut off roam (it needs 102 s). A real phone was not tested.
