# 2026-11-30 GYM ARC overhaul, day 1: audit beside TDS, HUD rebuilt, 3D toy icons

Saved as place v2270 (not published). Earlier saves today: v2246, v2252, v2259, v2262, v2267. Plan and rules: `GYM ARC/Overhaul/00 Overhaul bible - why it looks bad and the one direction.md`. Reviewer answers: `GYM ARC/Overhaul/01 Reviewer critiques 30 Nov ...md`. Images: `GYM ARC/Review/2026-11-30 overhaul audit/`.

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

Not 10/10 yet. At r5 ChatGPT says "Pass. Freeze the HUD layout and system now" and lists four things for 10/10:
1. A real Benny portrait on the objective card (the arm icon reads as a template).
2. One more polish pass on the boost row: tiles 6 to 8 px taller, icon 10% bigger, and a +N tile when many boosts run.
3. A tiny finish pass on the height bar: values 2 px bigger, a brighter fill, more contrast on the bottom line.
4. Phone and animation checks.

Gemini at r5 ("nothing got worse") asks for:
- a wider progress track with the percent readable on it;
- one badge rule for the left rail: 18 px circles at the top-right, and a compact DEAL pill;
- crisper tile labels;
- 16 px margins on the boost chip.

Round 4 and 5 changes (saved as v2267 and v2270):
- **Objective card** (`NextGoalClient`): a 3D icon, a small label, the objective in big upright words, one line under it and one green button ("GO TO BENNY"). It replaces the "NEXT BOSS / TAP: GO TO BENNY" tracker.
- **New button style `Go`** in `Theme`: a real green for the one go-there button of a card. `Green` still draws gold on older screens (owner's 26 Oct choice).
- **Height bar v2:** HEIGHT and NEXT labels, a taller track, the green up-arrow, and a line that says what it is ("0% to Growth Spurt 4").
- **MENU drawer:** a 2 x 2 grid titled GYM MENU. MENU shows the red dot while a roll is ready. A card taking the top of the screen closes the drawer (`UIBus.TopCardShown`).
- **Runway invite:** upright white title, green "I'M IN", quiet "NOT NOW", smaller card.
- **Hint band** hides while a top card or a moment is on (`UIBus.TopBusy`).
- **Toasts:** plain toasts are upright; reward toasts keep the italic.
- **Boost tiles** (bottom left): the nav tiles' navy face and border, upright white words.
- "Free 1,000" in the drawer now reads "Free 1,000 coins".

ChatGPT rates TDS's own HUD 9.0, so that is the practical ceiling to beat.

ChatGPT's verdict at r3: core direction, navy panels, Blender icon style, five-button navigation and HUD positions are all "PASS, FREEZE". What is left is six unfinished components:
1. The boss objective card.
2. A more distinctive height bar.
3. A 2 x 2 menu drawer.
4. The invite card's styling.
5. The boost chip and small icon polish.
6. Phone readability and animation.

Gemini's r3 list matched and added two things: close the drawer when an invite shows, and restyle the x2.0 BOOST chip.

## What changed
### One thing at a time
- `UIBus.MomentOn()`: the menu, a reveal or a cutscene owns the screen. Toasts, the gift-lift chip and a boss's first words wait for it.
- `UIBus.TopClaim(name, priority)`: one top card at a time. The runway invite, the streak chip and the gift-lift chip take turns.
- The starter pack card shows 12 s a session, then only the DEAL tag on SHOP remains.
- The right column's "< 1/3 >" pager and both fold arrows are gone. The right column's tab still shows on a machine.

### Left menu (`Shared.UI.SideMenu`, rewritten)
- One column of up to five tiles: SHOP, TRAINERS, ITEMS, STATS, MENU. It was ten small charcoal tiles with line icons.
- MENU opens a drawer with the other tiles (Muscles, Genetics, Poses, Crew, Pump Shop, Wardrobe) and the footer rows (ROLL READY, INVITE, FREE, PLUS, CODES).
- A NEW tile, or one a guide points at, stays in the column.
- Tile: face `#223653`, one border `#3C5474`, depth `#0C1424`, 52 px, 5 px gaps, icon 74% of the tile and breaking out of the top, upright Montserrat Bold label.
- Old module: `ServerStorage.SideMenu_Before30Nov`. Source: `GYM ARC/Scripts/SideMenu.luau`.

### 3D toy icons (our own art)
- 27 chunky low-poly icons modelled by script and rendered headless in Blender: `GYM ARC/Art/HudIcons/hud_icons.py`, then `post.py` adds the navy outline and exports 256 px.
- `Config/UI.Icon3D`: `Pieces.Icon` now shows this art for every object icon in the game (coin, trophy, gift, bell, star, users, dumbbell, flame, zap, sparkles, medal, timer, heart, settings and more). Control glyphs (check, x, chevron, lock, plus) stay line icons.
- The top bar pills use the same art and the kit's navy.

### Colour
- `Theme.Colors` neutrals and the three sheen gradients: charcoal to navy. Red, gold, green and blue moved to the bible's values. Old module: `ServerStorage.Theme_Before30Nov`.
- A mechanical pass turned 155 hard-coded charcoal values in 43 UI scripts into navy at the same brightness.

### New: the height bar (`GrowthBarClient`)
- Bottom centre: height now, percent to the next Growth Spurt (or Body Alter), the next height in yellow, one blue bar.
- Ready to grow: yellow bar, "GROW!", a gentle breathe. A tap opens "what to train".
- Hidden on a machine, while the stamina bar shows, in a window, on the menu, in the tutorial and at the top height.

### Smaller fixes
- Frost Titan statue: the turn is drawn on each client every frame (the server's 15 Hz `PivotTo` juddered).
- Streak card: a compact chip (204 x 34), "DAY 1: +890 CLAIM".
- Runway invite sits under the top pills.
- DEAL tag hangs off the SHOP tile's corner; `StarterPackClient.shopTile()` finds the tile in the column or the drawer.
- `UIFonts` gained upright roles `Section` and `Label`.

## Lessons
- **A score without a side-by-side is worthless.** The sign revamp had 10/10 from ChatGPT and the owner called it ugly.
- **One lever beats forty patches.** The palette table and the icon function each changed the whole game in one edit.
- **Two sessions, one Studio:** the other session's Play stop looks like a crash. Use the lock file, and clear `Test*` attributes before leaving Edit idle.
- `execute_luau` restores `CameraType` to what it was when the call began. A long wait across a cutscene leaves the camera Scriptable. That was the "camera stuck after launch" report, not a game bug.
- A Luau long string `[=[` drops its first newline by itself: don't `sub(2)` it.
- Roblox needs a moment to load a fresh upload; a blank icon in the first second is not a wrong id.

## Open (HUD and first 30 seconds)
- **Boss portraits:** capture each story boss in Play on a magenta wall, key it out, add the navy outline, upload, and show it on the objective card. Add a `portrait` field in `Config/Story`.
- Boost row and height bar finish passes (lists above), then round 6 with both reviewers.
- Phone-size pass (844 x 390 and 667 x 375) of the whole HUD: tap targets, the drawer, the objective card, the height bar over the hotbar.
- Motion: the drawer pop, the card take-turns timing, the height bar's fill on a rep.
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
