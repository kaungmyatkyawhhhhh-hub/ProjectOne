---
tags: [gymarc, progress, vfx]
date: 2026-12-16
---
# GYM ARC: Growth Spurt moment feel (v4237)

Owner brief (via the replan session): polish the core loop's feel, no new features. TAP TO GROW should be a moment you feel.

## The moment (GrowthFX, ~4 s, skippable after 1 s)
| Beat | What happens | Sound |
|---|---|---|
| Build-up (~0.85 s) | camera pushes in on you, gold sparks pull in, a thin gold bar under the height fills (eases in) | heartbeat + swell + a low Riser climbing |
| Impact (frame 0 of the action) | impact frame (gold; the last spurt adds a white one 0.2 s later), gold shockwave ring(s) race out on the floor, FOV kick + short shake | FlashPunch + ImpactSub bass hit (+ FinaleBoom on the last one) |
| Grow | the gold figure (a clone of your body now) grows in 3 pushes, feet planted, the height ticks up inch by inch | ImpactPunch per push, Chime per inch |
| Card | "GROWTH SPURT n" slams in (Display font, gold, UIScale 1.6 -> 1), with one line under it: `4'4" -> 4'7" · GAINS x1.60 · NEW: BODY ALTERS` | TitleHit, FlashBoom, Sparkle, Cheer |

## Escalation by spurt
| Spurts | Impact | Rings | Shake | FOV kick | Extra |
|---|---|---|---|---|---|
| 1-5 | soft gold wash | 1 | none | +5 | |
| 6-12 | gold impact frame | 1 | 0.35 | +7 | |
| 13-24 | gold impact frame | 2 | 0.55 | +9 | louder riser and bass |
| 25 (last) | gold, then white | 3 | 0.8 | +11 | FinaleBoom, "FINAL GROWTH SPURT", "MAX HEIGHT", card held +0.6 s |

## Bodies
The figure is a clone of whatever body the player has, and the shot frames from the head, feet and accessories. It works the same with the coming body meshes, so the bodies session needs no change.

## Throttles
- **Reduced Motion:** no shake, no FOV punch, and the impact frame is a 0.1 s soft wash. The camera push-in was already off.
- **No stacked popups:** every ScreenGui and world billboard stays hidden while it plays, and prompts are held. The unlock no longer has its own second card.
- **Phone:** the card line wraps to 2 lines, 12-22 px. The holder is up to 600 x 136 px.

## Checked (Edit only)
- 764 scripts compile, and a fresh require of GrowthFX works. Kit.Bar was called for real.
- Two half-size screenshots of a static mock-up of the card and rings by the start bench, at desktop and phone width. The mock-up was removed afterwards.
- No leftover ColorCorrection, Test* attributes 0. Saved as v4237, not published.

## Only a Play run can confirm (the owner decides)
- The whole timing feels like ~4 s, and the impact lands on the body turning gold.
- The camera punch doesn't fight the scripted grow camera on a phone.
- The impact frame on spurts 6+ isn't too harsh (Saturation -1 for 0.07 s).
- The last spurt (25) is the biggest.
