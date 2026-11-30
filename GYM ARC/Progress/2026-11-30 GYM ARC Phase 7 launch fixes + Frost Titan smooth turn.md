# 2026-11-30 GYM ARC: Phase 7 launch fixes and a smooth Frost Titan turntable

Saved as place v2246 (not published). This save also includes any unsaved edits by the revamp session that shares the same Studio. Follows `2026-11-29 GYM ARC All story bosses aesthetic + review to 10.md`.

## Frost Titan turntable
Owner: "the frost titan rotating is not smooth and laggy".
- **Cause:** `AdventService` turned the statue on the server with `PivotTo` 15 times a second, and every step replicated to clients as a judder.
- **Fix:**
  - The server loop is gone.
  - `MegaLiftClient` turns the statue on each client every frame (RenderStepped): one full turn per 24 s.
  - The angle comes from `GetServerTimeNow`, so every screen shows the same angle.
- **Checked in Play:** 59 frames, no frame without movement, and the largest step was about the size of the average step.

## Launch flow (Phase 7) detail fixes from 29 Nov, now saved
| Area | Fix |
|---|---|
| `LiveEventClient` countdown | The countdown is hidden while a cover card (such as a trainer roll) is open. The card uses `cardName` ("CHRISTMAS") so the name isn't cut off. The stroke pulses. |
| `LiveEventClient` launch | While the camera or a cover is busy, it waits up to 60 s, then opens the NEW window instead of skipping. |
| `LaunchCinematic` | Title height per cutscene (`title.y`). |
| `LaunchCutscenes.Christmas` | Wider shots, so the star and the lamps are no longer cropped. The title sits in the lower third (y 0.74). |
| `UI.Updates` | The "Christmas Strongman · 5 Dec" entry comes first. |
| `DailyClient` streak toast | 300 px wide; the title no longer cuts off. |
| `RunwayClient` | The card sits at x 160 under the top bar (owner's 31 Oct rule: on the side, not in the centre). |

Checked in Play: the countdown, the cutscene title frame (lower third, star clear) and the reward boost.

## Still open
- A Play session left the camera in cutscene mode after the launch, but that session had been idle for about a day. A fresh run is needed to rule out a real bug, possibly the story intro.
- A phone-size pass of the launch flow.
- ChatGPT and Gemini reviews of the launch shots to 10/10.
- Phone FPS.
- The 2-player MEGA GIFT LIFT.

## Owner feedback passed to the revamp session (local_907c95e8)
- Restyle every text in the game: fonts, plates and details, not only the words. The Frost Titan sign is the example.
- The whole game is boring to play, not only the endgame. The quality-of-life update revamps all of it.
- The ChatGPT and Gemini reviews apply to everything, and 10/10 is the bar (9 fails). Saved in memory and in the roblox-ui-pro skill.
