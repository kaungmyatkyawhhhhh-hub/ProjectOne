# 2026-11-30 GYM ARC overhaul, day 1: audit beside TDS, HUD rebuilt, 3D toy icons

Saved as place v2287 (not published). Earlier saves: v2246, v2252, v2259, v2262, v2267, v2270, v2285. Plan and rules: `GYM ARC/Overhaul/00 Overhaul bible - why it looks bad and the one direction.md`. Reviewer answers: `GYM ARC/Overhaul/01 Reviewer critiques 30 Nov ...md`. Images: `GYM ARC/Review/2026-11-30 overhaul audit/`.

## Why
Owner, 30 Nov: the whole game looks bad and is boring, and piece-by-piece polish hasn't changed that. He wants a TDS-style overhaul: "u can change any thing in the game, it just needs to be perfect", "never have placeholders too", cover what he doesn't mention, and 10/10 from both reviewers on everything.

## The finding
Our HUD and store beside real TDS frames, blunt critique with no scores, from ChatGPT and Gemini. Both: **the game looks like separately designed UI parts on a map, not one game.** The earlier 10/10 reviews graded our work against itself. Reviews now always put ours beside a real top-game frame and ask "what looks amateur" before any score.

## HUD scores (ours against TDS's lobby HUD)
| Round | What | ChatGPT | Gemini |
|---|---|---|---|
| r1 | This morning's HUD | 5.8 | no score asked |
| r2 | New tiles, navy, 3D icons | 7.6 | 5.5 |
| r3 | Quieter tiles, one card, height bar | 8.6 | 6.5 |
| r4 | Objective card, height bar v2, 2 x 2 drawer, invite card | 9.1 | 7 |
| r5 | Boost tiles, bigger green button, HEIGHT / NEXT labels | 9.3 | 7.5 |
| r6 | Real boss portraits, phone layout, event as the objective card | 9.7 | 8 |

Not 10/10 from both yet. At r6 ChatGPT says "Freeze the HUD. Do not spend another round inventing cosmetic improvements" and puts the last 0.3 on validation: a real phone, maximum active boosts, and animation and card-switch timing in motion. Its three small visual asks went in after the review (see Round 6 below) and have not been re-scored. Gemini (8, "nothing got worse") still asks for:
- one badge rule on the left rail;
- a more expressive progress track;
- tighter button proportions on the card.

## Round 6 (saved as v2285, then the final save)
- **Boss portraits:** all nine story bosses. Each is a copy of the boss's in-game body, shot in Play on a flat key wall (magenta; green for Ruby and Onyx), cut out onto a navy tile with a navy outline. Script and sources: `GYM ARC/Art/BossPortraits/portraits.py`, `raw/`, `out/`. Ids: `Config/UI.BossPortraits`. The objective card shows the portrait for a boss goal.
- **The event chip is gone.** While the MEGA GIFT LIFT is gathering or on, it is the objective card: gift icon, "Starts in 0:36", one green "GO TO LIFT". `MegaLiftClient` sets the player attribute `MegaLiftCard`; `NextGoalClient` reads it. The boss goal comes back when the event ends.
- **Phone layout checked at 844 x 390** (Studio's `TestPhoneSize`): five tiles at 47 px, the top bar complete, the card and the drawer fit. The height bar switches to one slim row with its HEIGHT / NEXT labels on screens under 460 units tall, so it no longer covers the player.
- **Height bar:** 264 wide, bigger values, a brighter fill, a wider and taller track.
- **Boost tiles:** 16% bigger.
- **Fonts settled:** Montserrat for display (`Display`, `Section`, `Number`), Builder Sans for small words and sentences (`Label`, `Chunky`, `Text`). The bible's Type section says so.
- **Top bar:** the POSING SHOW pill uses its short "SHOW 0:27" label below 1400 px wide, so the settings gear stays on screen.

### How the portraits are shot (for the next boss)
1. In Play, clone the boss model into a folder outside `Workspace.NPCs`, strip scripts and billboards, anchor its root, and move it high above the map.
2. Reset every `AnimationConstraint.Transform`; turn the shoulders out 16 degrees.
3. Force the full-detail look: base limbs, torso and head transparent; every `MuscleMeshes` part visible except the lower-leg joint fills.
4. If the boss's gym is locked for the test account, first park a Scriptable camera 14 studs in front of him until his muscle meshes show. The game's detail check uses the camera position, not the player's.
5. A matte key wall 16 studs behind, one soft point light in front, FOV 24, camera far enough that the game doesn't fade him.
6. `screen_capture` with `camera_position` and `look_at_position`, then `portraits.py`.

## Open (HUD and first 30 seconds)
- A real phone, 667 x 375, and the row with eight boosts running.
- Motion: the drawer pop, the card take-turns timing, the height bar's fill on a rep.
- Onyx's headgear reads as a black bar across his face with a neon arrow on top (seen in his portrait).
- The trainer follower overlaps the player (see-through at some camera angles).
- Benny's intro shot crops the CHRISTMAS STRONGMAN banner, and his name tag floats over it.
- A toast's second line is cut with "...".
- The settings gear leaves the screen when the POSING SHOW pill is up.
- The spawn point is a dark alcove behind a doorway: the first view of the game should be the gym.
- The new scripts (`GrowthBarClient`, the objective card in `NextGoalClient`) live only in the place; copy them to `GYM ARC/Scripts` when they settle.

## Open (rest of the overhaul, by the bible's order)
- Store rebuild: product renders fill the cards, no duplicate AUTO REP.
- Lighting pass, rooms, world texts and the fun loop are with the revamp session.
- Still open from the Christmas list: phone FPS and the 2-player MEGA GIFT LIFT.
