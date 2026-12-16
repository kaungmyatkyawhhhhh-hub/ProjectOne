# Loading screen like Silver's Gym (16 Dec, v4217)

Owner: "We need to make our loading screen like silver's gym".

## Silver's Gym (from our study)
A plain black screen, a grey 3D figure bench-pressing on a loop, "LOADING..." with dots, a thin progress bar. Nothing else.

## Ours (ReplicatedFirst.LoadingScreen, v4217)
- **Screen:** plain black. The old gradient is gone, and the big wordmark and tagline are hidden. It stays black until PLAY shows; before, it faded to the live map as soon as the flyover was ready.
- **Middle:** a graphite figure in a tee and shorts bench-pressing on a loop.
  - It's a rendered flipbook: 16 frames, 10 fps, on 4 sheets of 2x2 frames at 512 px each.
  - Why not a ViewportFrame: the owner's rule bans them ("laggy and theres no good lighting").
- **Under the figure:** "LOADING" in Montserrat Bold with animated dots (. .. ...), then a thin 4 px ember bar (#E66742 to #FF9C7B on #232327) driven by the same steps as before.
- **Bottom:** a small GYM ARC wordmark.
- **When ready:** PLAY takes the bar's place under the figure. Pressing it fades the screen out in 0.5 s, as before.
- **Unchanged:** the whole flow. Steps, preloads, music, SKIP after 2 s (owner rule, 28 Oct), the PLAY handoff (MenuReady, PlayPressed, MenuPlayed, HudUnderCover, LoadingDone), the GuiGuard cover and the safe-area scaling. Onboarding confirmed its tutorial change doesn't touch any of it.
- **Backup:** `ServerStorage.LoadingSilver_Before16Dec`.

## Art
- Render script: `Art/LoadingBench_16dec/render_bench.py` (background Blender 5.2, Eevee, black world).
- Sheets, all Approved in group 33151111:
  - bench_sheet_0 = 97536851194635
  - bench_sheet_1 = 125426925660910
  - bench_sheet_2 = 90898363098457
  - bench_sheet_3 = 114390161655186

## Checked
- Compiled.
- An Edit preview copy of the layout at a phone canvas (844x390) and a PC canvas (1920x1080), both clean: `Art/LoadingBench_16dec/preview_phone_pc.jpg`.
- Not play-tested.

## Owner should test
- A join on phone and on PC: the figure loops, the dots move, the bar fills, then PLAY, then the fade into the game.
