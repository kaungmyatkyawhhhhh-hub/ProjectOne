---
tags: [gymarc, art, icon, thumbnail]
date: 2026-12-26
status: REJECTED by the owner ("It looks bad", 26 Dec), never uploaded; the live pictures stay
---
# GYM ARC: new icon and 3 thumbnails (26 Dec 2026)
Back to [[00 GYM ARC Home]]. Skill: roblox-icon-thumbnail. The sheet with the rivals is only in the session notes, not in this public vault.

| File | What | Words |
|---|---|---|
| `icon_1024.png`, `icon_512.png` | the same boy before and after: tiny dumbbell, then a big bar | 5'0", 6'6", +500, logo |
| `thumb_1_growth.png` | grown too big for the door, three kids stare | TOO BIG! |
| `thumb_2_boss.png` | the small kid beats a huge made-up boss at arm wrestling | TOO EASY! |
| `thumb_3_lift.png` | the slam throws three kids into the air | 1000 LB |
| `icon_runner_up_big_plate.png` | second best icon, big plate in front | 1000 LB |

Honest: 5'0" to 6'6" are the real player heights; every rep pops an EXP number; weights go past 1000 LB. The boss is nobody from the game or real life (our story bosses are parodies of real people). No Santa hats or snow, so it also works in January.

## How it was made
1. `tools/gfx.py` + `shots.py`: our approved body v19 (size 24), stock body kid, real plates, posed in Blender. `r.sh <shot>`.
2. ChatGPT finished the picture from that render, one chat for the whole set ("same look"). Gemini made the rough ideas.
3. `tools/txt.py`, `logo.py`, `finals.py`, `r12.py`: words, numbers and the brushed steel + red logo by code.
4. `tools/jd.py`: blind judges. `flt.py`: a fresh viewer looks for faults. `sheet.py`: the sheet. Rivals' pictures are not saved here.

## Prompts that made the finals (ChatGPT)
- **Icon:** Attached: 1 the layout, 2 the look, 3 the exact characters (blocky toy game characters). Make image 1 again as a clean soft 3D toy render in the look of image 2. Keep image 1's layout and sizes: one white lightning line splits the square; on the left on bright sky blue the small nervous kid with a big head; on the right on hot red-orange the same boy grown enormous, leaning over the line, his grinning head very large near the top. Change: the kid holds up one tiny blue dumbbell; the giant holds one end of a barbell in his front fist, its big round red plate low on the right edge. It must read as the same boy before and after training, not as a fight. Clean dark grey sleeveless gym top, long plain black pants. The bar is one straight line through the closed fist. Upper left corner empty. No text, no letters, no logo.
- **Icon, fix:** Same picture, change only three things: 1) both gym tops get a HIGH round neckline at the base of the neck, wide shoulders, so no chest shows at all. 2) Remove all the small brown stone chips. 3) Make the giant's grin more friendly and proud, eyes on the viewer. Everything else stays exactly the same.
- **Boss:** New picture, wide 16:9, in exactly the same 3D toy look, same small kid. The small kid arm wrestles an enormous bald made-up gym boss across a wooden table and is winning easily: calm little smile; the boss has a red face, clenched teeth, sweat drops flying. High-neck red sleeveless top, long black pants, about twice as big as the kid. Bright blue background with light rays. Upper left corner empty. No text. FIX: the two locked hands must be clearly TWO hands, each with its own wrist and forearm; both elbows on the table, forearms go up in an upside-down V; the red of his face fades into neck and arms.
- **Growth:** Wide 16:9, same look. The grown giant boy has grown too big for the door: squeezed in a doorway that is far too small, red barbell across his shoulders, frame splinters, wall cracks. He grins. In front, looking up with open mouths: the small shocked kid, a girl in a pink T-shirt pointing, a boy in a blue T-shirt. Bright sunny yellow wall, sky blue behind the door. Upper left corner empty. No text. FIX: loose gym pants; the broken half of the door is wedged in front of his hips and thighs so his lower body is hidden; same plates on both sides; splinters of different sizes fly outward.
- **Heavy lift:** Wide 16:9, same look. The attached render is the exact scene: same giant, same pose, same camera. He slams an enormous loaded barbell on the gym floor. The floor cracks, a ring of dust and light bursts out, and the hit throws three small kids into the air, laughing and screaming, in T-shirts and long pants, completely inside the picture. Plates red, red, blue, yellow from inside to outside. The bar is one straight line through both closed fists. Bright orange background with light rays. Upper left corner calm. No text.
- **Big plate icon (runner-up):** The big boy heaves up an enormous loaded barbell, seen from the front and a little from the side. The near end of the bar comes at the viewer: its giant round red plate fills the lower left quarter, flat face turned to us, empty so I can add a number. Large head upper middle right, fierce happy grin. Golden rim light, a few yellow sparks. Lower right, small: the small kid looks up amazed. Bright sky blue with white rays. Upper left corner empty. No text.

## Blind test (average place of 12, lower is better)
| | quick model: new / live | stronger model: new / live |
|---|---|---|
| Icon (confirmed on new pages, 16 judges) | 2.0 / 4.3 | 2.8 / 2.6 (tie) |
| Growth | 2.7 / 7.3 | 2.3 / 4.2 |
| Boss | 4.0 / 7.3 | 4.2 / 4.2 (tie) |
| Heavy lift | 4.2 / 7.3 | 2.6 / 4.2 |

Weak proof: AI judges, not children. About 40 icon versions were tried in 12 rounds. Roblox's own test decides; keep the live thumbnail running as the control.
