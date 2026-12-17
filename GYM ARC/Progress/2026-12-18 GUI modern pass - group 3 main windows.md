# GUI modern pass, group 3: main windows (18 Dec 2026)

Windows: Store, Inventory, Physique, Coach Dex, Daily Workout, Settings, and from r3 Crew and HOME.
Target: ChatGPT concept `Art/UIKit/gui_16dec/group3/concepts/g3_concept_chatgpt_1.png`, recipe `g3_recipe.md`.
Backups: `ServerStorage.GuiGroup3_Before18Dec` (Kit, Loadline, SettingsClient, DailyClient, PlateForgeUI, InventoryClient).
Before / after sheet: `Art/UIKit/gui_16dec/group3/g3_before_after.jpg`.

## Tab rows (Replan: "open the windows built on first open too")
Every window with a header tab row was measured, PC and 844x390 phone: Physique, Coach Dex (also with all 7 Pump Shop tabs), Daily, Crew, Store, Inventory, Arm Wrestling, Trainers. All fit (Kit.Modal fitTabs, v4338-4339). Christmas's tabs sit in its body, not the header, and fit inside the panel.

## r1 (v4343-4344), all in the kit levers
- Kit.Modal: a soft 3D clay icon (Config.UI.Icon3D) before every window title; the Store keeps its STORE logo.
- Kit.Modal: the X is the ember slab (`SetButtonStyle(close, "Go")`; LOADLINE draws "Red" as the grey secondary).
- Kit.Modal: the window frame is the HUD plate (`Loadline.HudPlate`): graphite face, one clipped corner, an ember edge. Windows and HUD read as one game.
- Loadline.SkinModal (Inventory, Arm Wrestling): keeps the kit header (icon, ember X, ember tabs). No white-pill tab row, dot rail, ID strip or ARC watermark. Trap fixed in v4344: SkinModal hid every ImageLabel on the panel, including the new plate face (the body went see-through).

## r2 (v4346)
- Settings: no "Your settings are saved." footer (both reviewers).
- Daily: the rule line is one 14 pt sentence (was an 11 pt paragraph); record 14 pt.
- Coach Dex: detail lines 14 pt, heads 12 pt.
- Inventory empty: the big 3D backpack picture above NOTHING HERE YET, line 15 pt.

## Blind scores (fresh temp chats, "a game I found", A = before, B = ours)
| Round | ChatGPT A -> B | Gemini A -> B |
|---|---|---|
| r1 | 6.9 -> 7.1 | 5.3 -> 6.3 |
| r2 | 6.9 -> 7.0 | 6.1 -> 6.6 |
Not at 8. Both prefer B every time. Run-to-run noise is about +-0.5 (ChatGPT) and +-1 (Gemini): A moved 0.8 with no change.

## What the reviewers still want (not done, needs a call)
1. Bigger windows and text everywhere (body 16, secondary 14, headers 60 px). This is a Kit type-scale change; it reaches every screen.
2. Physique: a real character preview at ~45% of the window. Both misread A's world-behind-the-window as a "live preview". Ours is the small mannequin.
3. Daily: bigger day cards (~96x124, Day 7 ~120x144, numbers 20 px).
4. **Conflicts with settled rules:** both ask for a grey X and a grey tab with an underline (orange "overused"). That contradicts the picked-tab request (ember face + white words). ChatGPT asks to drop the STORE wordmark (owner art) and to add knurl strips back. Kept as is.

## r3 (v4351-4357), Replan: kit text up, Physique preview, bigger Daily cards, Crew + HOME reachable
- **HOME:** `TopBar` PILLS had no `Home` entry, so HomeClient's pill was a dummy Frame. Added `Home` (order -1, biceps icon, ember face, steps aside into MENU before PASS on a small phone). Verified: the tile opens the HOME board.
- **Crew was never broken:** it is locked until Growth Spurt 5 by the owner's 15 Dec unlock pacing (`Guides.Locks`, legacy saves GS3), and my r1/r2 test data had 3 spurts. At GS5 the MORE drawer shows CREW and it opens. Unlock rule not changed (owner decision).
- **Crew:** the paid CREATE 99 button sat half under the window's bottom edge (height 272). Now 330: the whole button and the "joining is free" line show.
- **Kit text floor:** Kit.Modal marks its gui `KitWindow`; inside one the label floor is `Kit.WindowMinText` = 15 (was 13), and `Kit.Fit` starts at 15 too (it still shrinks to fit). Coach Dex BUY 600 went 11 -> 15.
- **Physique:** 566x290 -> 620x330, rows 31 -> 40, bars 28. The drawn figure is hidden on purpose while the camera shows your real avatar (owner, 10 Dec), which left the card's top 60% empty: now a score card (the % at 2.2x in the middle, the physique word under it). Figure faintness at 0% also fixed (0.82 -> 0.5).
- **Daily:** 620 -> 740 wide, the day row drawn 1.2x (UIScale): tiles ~90x89, Day 7 ~110x110.
- Phone 844x390 checked: Physique and Daily fit under the top tiles.
- **Trap:** Test* attributes set in Edit were written into saves v4351-4356 (an attribute change alone doesn't mark the place dirty, so clearing them said "NotNeeded"). Cleared and forced a clean save: v4357. Set Test* from the Server in Play next time.

| Round | ChatGPT A -> B | Gemini A -> B | Extra (B only) |
|---|---|---|---|
| r3 | 6.6 -> 7.1 | 5.4 -> 6.1 | Crew 6.3 / 5.0, HOME 5.9 / 4.5 |

Still ~7, not 8. Both again want: no orange on tabs/X (settled: ember picked tab + ember X), knurl strips / plate watermarks (removed on purpose in r1), and Gemini wants the HOME board flattened (owner's diegetic board, 15 Dec). The text-size ask is now done game-wide for windows. Sheet: `Art/UIKit/gui_16dec/group3/g3_before_after_r3.jpg` (before / r2 / r3), `review_B3.jpg` (all 8).

## Follow-ups seen (not done)
- HOME board: the boost chips (2.25x cash, stamina, core) draw over the board's right column; ActiveBoosts doesn't hide for `HomeMenu`.
- Tapping a MORE-drawer tile through Studio's test mouse never fires (keyboard select + Enter does); real clicks unverified.
