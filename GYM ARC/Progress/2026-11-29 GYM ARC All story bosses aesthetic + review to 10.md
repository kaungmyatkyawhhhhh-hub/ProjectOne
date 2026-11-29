# 2026-11-29 GYM ARC: all story bosses on the aesthetic build, reviewed to 10/10

Saved as place v2196 (not published). Follows `2026-11-29 GYM ARC Held-item PBR test, Benny aesthetic, toon DrinkFX.md`.

Owner: "Yes, all bosses", then "are u sure gemini and chatgpt said 10/10 to those?" (they hadn't been reviewed). Both items now pass with both reviewers.

## Scores (ChatGPT / Gemini)
| Round | Bosses | Drink burst |
|---|---|---|
| r1 | 6.8 / 5.5 | 7.2 / 5.0 |
| r2 | 8.2 / 6.8 | 8.4 / 6.5 |
| r3 | 9.1 / 8.2 | 9.3 / 8.5 |
| r4 | 9.6 / 9.2 | 9.5 / 9.5 |
| r5 | 10 / 9.6 | **10 / 10** |
| r6 | 10 / 9.8 | — |
| r7 | **10 / 10** | — |

Images: `Review/2026-11-29 bosses/bosses_r1..r7.jpg`, `drinkfx_r1..r5.jpg`.

## Bosses (`ServerScriptService.Server.GymGoerService`, `AESTHETIC_GIANTS`)
Every giant is drawn at the aesthetic look (g100 meshes, V-taper). Each gets a tank top in its own colour, black shorts, and signature gear from `Shared.Gear`. Later bosses wear more gear:

| Boss | Tank | Hair (from TrainerModels) | Gear |
|---|---|---|---|
| Benny | `#1FD655` | own | green wraps + green belt, white stitch |
| Coral | `#00D8F0` | own | wraps, waistband, dark knee sleeves |
| Dante | `#F2F2F2` | own | black/gold belt + wraps (main rival) |
| Hank | `#FF2442` | Hair-Male-001-Blonde, tinted `#E6D1A1` | red belt + wraps |
| Magnus | `#4F7BB0` | Brown LongHair | straps, sleeves, waistband |
| Vince | `#FFD000` | BrownCharmerHair | gold cuffs + waistband |
| Flint | `#FF6A00` | Hair-Male-007-Black | sleeves, wraps, waistband |
| Ruby | `#FF2E93` | LavanderHair | wraps, pink belt with gold |
| Onyx | `#8B3DFF` | Hair-Male-003-Black | violet belt, glowing violet cuffs, sleeves (final boss) |

- Name plate: Montserrat Heavy Italic, white with a dark stroke, 4.6 studs over the head. Hank and Onyx have `tagLift = 0.55` because of their taller hair and headgear.
- `GearClient` also fits gear on the story copies (`StoryLocal`) and on `IntroBenny`.
- Dante's BodyColors were destroyed because they overrode his torso colour.

## Lessons
- **Boss hair only from `TrainerModels`.** Hank's first buzzcut existed only on a Hall of Fame statue, which is a real player's avatar, so it changes per server. It also loaded after the 30 s poll ran out. `bossHair` no longer searches HallStatues.
- `SurfaceAppearance.Color` tints a hair mesh, through the new `hairTint` option.
- **Never insert a `--` comment in the middle of a line before a closing `},` or `end`.** It comments the closer out. This broke DrinkFX in round 4 and nearly broke the boss table in round 6.
- The first `screen_capture` after building a test scene sometimes shows the HUD or a wider shot. Retake it.

## Drink burst
See the earlier note and `Scripts/DrinkFX.luau` for the round-by-round changes:
- puff `103857845686175`, ring `126172575414182`;
- cel bands with an ink outline;
- the item's own hue;
- a blush third ring on the top tier;
- sparkles spread wide.
