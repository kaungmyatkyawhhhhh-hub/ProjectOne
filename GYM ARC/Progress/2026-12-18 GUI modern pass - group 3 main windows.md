# GUI modern pass, group 3: main windows (18 Dec 2026)

Windows: Store, Inventory, Physique, Coach Dex, Daily Workout, Settings. **Crew and HOME can't be reached in game:** Crew's drawer tile is re-hidden by the game, and HOME's top-bar pill has no `PILLS` config entry, so `TopBar.AddPill` returns a dummy. Not reworked; flag for the owner.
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
