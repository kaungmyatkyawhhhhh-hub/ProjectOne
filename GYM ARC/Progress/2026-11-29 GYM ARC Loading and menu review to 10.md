---
date: 2026-11-29
tags: [gymarc, ui, loading, menu, review, progress]
status: saved to Roblox (v2182), not published
---
# GYM ARC - Loading screen + main menu to 10/10 (29 Nov)

Owner: "u need to ask gemini, chatgpt for the loading screen and main menu too. because their 10/10 matters the most", then "u can use references from like pet sim 99, gym league, +1 venom evolution".

## Scores (6 rounds; sheets in `Assets/review_menu/R1..R6_loading_menu.jpg`)
| Round | ChatGPT loading / menu | Gemini loading / menu |
|---|---|---|
| R1 | 7.6 / 8.1 | 6.0 / 6.5 |
| R2 | 8.7 / 8.8 | 7.5 / 7.8 |
| R3 | 9.2 / 9.1 | 8.6 / 8.8 |
| R4 (benchmark Pet Sim 99, Gym League, +1 Venom Evolution) | 9.5 / 9.4 | 9.2 / 9.1 |
| R5 | 9.8 / 9.8 | **10 / 10** |
| R6 | **10 / 10** | - |

## What changed
- **Gameplay hook first:** the Frost Titan (Legendary Alter) is the first loading slide (`xmas_art/loading_xmas_titan_v2.jpg`, 128651046334642, a real Play frame, GUI off, Titan facing camera) and the first menu shot (`MenuCameraPath.Shot0_FrostTitan`). A `TitanFill` SpotLight on the pedestal lights its face; the pedestal ring `TP_Glow` toned 00E1FF -> 2AB0E0.
- **Statue orbit bug:** MenuFlyover added a summer statue orbit every 3rd shot; `MenuCameraPath.StatueOrbit = false` now turns it off.
- Shots: Titan, tree (pitched down, no sun disc), arch, wide yard. Menu bloom 0.55 -> 0.3, rays 0.12 -> 0.05.
- Loading: ruler ticks inside the bar, the gauge fill (cream highlight, bronze lip, inner edge, sheen) as a CanvasGroup, 4'0" turns gold at 100%, navy 7'0" pill with its point on the bar end, outlines 1.6 -> 1.1, tips rewritten to 4-7 words (`Config.UI.LoadingTips`).
- Menu: CHRISTMAS UPDATE pill (#14532D, gold edge), PLAY rim a third thinner, SETTINGS/NEWS (and the phone squares) winter navy with white icons, profile card EXP white + height gold, avatar 44, left shade 10 points darker, tagline "Lift. Grow. Become a Titan.".
- Checked on PC and the phone layout (844x390). No new console errors.

## Not done / next
- Study Gym League and +1 Venom Evolution in the player (play-roblox) for the HUD pass.
- Held-item Blender textures, Blender flipbook VFX, HUD/auras/alters review (plan).
