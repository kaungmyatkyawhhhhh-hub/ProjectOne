# Verify v4667, and the first view after PLAY (gui-modern, 23 Dec 2026)

Temporary data, screenshot Plays. Camera fix: see [[Decisions]] (v4674).

## v4667 (lifting): PASS, with 2 things to fix
| What | Result |
|---|---|
| Grips, stage 0 | PASS: leg curl 0.20, calf raise 0.14, flat bench 0.00 (limit 0.3) |
| Grips, big body | PASS: leg press 0.03, squat rack 0.03 |
| Critical by a real rep | PASS on an empty bar (stage 0) and a 455 LB leg press: ember, white-hot, sparks |
| Lamps on an earned top-band record | PASS: 1055 LB Pro Deadlift and Pro Squat Rack, three lamps, blue rims |
| Reduce Motion | PASS by calling the effect code with it on: no whip or sparks, rims fade. The real setting was not switched |
| Other players' view | PASS by calling the effect code as another player: whip and rims, no sparks. No second player was in the game |

**For lifting:**
1. A record made while a card or story line holds the top shows nothing at all, and still starts the 20 s wait, so the next record can be lost too. Seen on a 715 LB squat while Coach Dex talked. `MachineClient.showPersonalRecord`: `lastRecordBanner` is set before the `SpurtReady` and `TopBusy` returns. The bar effect could play even without the banner.
2. The other way round: a story line (Zazz) drew over the record banner on the leg press.

**Flat Bench that looked empty:** only the entry sent 0.2 s after a test teleport failed (1 of 6). Probably the server had not seen the new position yet, so a test artefact. Not proven.

## GUI
IRON HOUSE was rejected before it was built, so nothing of it is in the place. The layout with the 16 fixes is ready for the look the owner picks (A, B or C). It has never run in Play. Steps to rebuild it: `Art/UIKit/gui_22dec/build/stage_patches.luau`.
