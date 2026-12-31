---
tags: [gymarc, progress, colour, ui, vfx]
date: 2026-12-31
---
# Colour that guides the eye, the Pixar way (v5490)
Owner: research how Pixar uses colour to guide attention, apply it to map, UI, VFX, with a team. Plan in one line: a quiet room, one gold "go here", full colour saved for growing.

| Change | Before | Now | Where |
|---|---|---|---|
| NEW tags on the side buttons | 4 at once | 1: the arrow's button, else the first waiting | `UI/SideMenu` layout, `IconMenus.Nov` |
| Growth spurt | room colour -0.2 until the end | -0.5, back at the gold impact (Reduced Motion: -0.2) | `VFX/GrowthFX` |
| "!" over machines | also during growth and guides | none during growth or while a GO guides you | `MachineSignsClient` |
| GO guide | off after 8 s, an old timer could end a new one | 25 s or until you get on a machine | `ProgressClient` |
| Platform edge | #FFB347 (brightness 235) | #7A5428 (105), attribute Was31Dec | `Gym.WarmRoom.StageGlow` |
| GYM RACE + THIS WEEK boards | Brightness 1.4 | 0.85 | `GymRaceClient`, `WeeklyBoardClient` |

- **Checked:** hud, reps, prompts, errors PASS; NEW count 4 to 1; "!" 2, 0, 2 around a growth spurt; colour -0.5 then back in 0.7 s.
- **Two blind checkers:** tip screen better (both), street calmer (both), plain walking picture no or small difference.
- **Open:** the `growth` row fails on gym characters' elbows (other names each run; seen as "2nd look" before). Not repaired. FULL not run, no phone picture. The guide outline was not seen in Play: GO now seats you at once.
- **GO TRAIN CHEST took a group member to the Members gym bench.** As designed; worth knowing.
- **Asked, not done:** softer white shirts on gym characters, dimmer stripes behind the arm wrestling door. Turned down by the checker: grey shop X, one bright Buy button.

`Goal: one clear thing to look at | Check: 4 NEW tags before, 1 now | Verified by: two blind checkers + GymArcCheck | Buffer: yes | 3D gate: no new shapes`
