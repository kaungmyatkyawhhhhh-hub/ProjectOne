# GYM ARC: owner bug list fixed (3 Dec 2026, Studio, not published)

Owner, 3 Dec: the session that worked 29-30 Nov ran out of usage mid-work; it left no vault notes (its Studio work: FPS shadow pass `NoShadowFps30Nov`, lighting `Before30Nov_*`, Gem room, Titan sign, Flint gear, Christmas menu shots, custom TOP leaderboard `LeaderboardClient`, Mega Gift Lift card).

## Fixed
| Owner said | Cause | Fix | Where |
|---|---|---|---|
| "ARM FULL go train BACK, 1 rep, BACK FULL go train ARM, loops" | FillSpurt2 always picked the furthest-behind group; 2 close groups swapped after 1 rep | the picked group stays the target until it's really full | TutorialClient `neededGroup` (stickyGroup) |
| "keeps saying BEACH GYM when I'm at the beach gym" | the card looked for Beach machine ids; Beach machines are starter copies | Beach counts after the tutorial, any gym counts while you stand in it | NextGoalClient `usedGym` |
| top-right card and leaderboard overlap | both at the top right | the right column folds while TOP is open | RightColumn `SetBoardOpen`, LeaderboardClient |
| tutorial lines intersect / said twice | coach box + band + GO TRAIN + win card all said it; band re-showed after every cover | coach lines removed on GoSquat/GoCrunch/GoPullUp/GrowthSpurt1/GoBeach; GoAgency/Trainers/Genetics/Inventory lines blank; same band line max once a minute | Config/Onboarding, Notify.SetBand |
| popups over Dex and the Benny scenes | rank, Plus perks, new title rewards and loose hints ignored the tutorial rule | added to the tutorial-quiet list; hints wait out story / chapter 1 | Notify, TitlesClient (key `newtitle`) |
| (found) READY TO GROW · Growth Spurt 1 came back 20 s after growing | a scene restored the hidden card | only showReady may turn the card on | ProgressClient `readyAllowed` |
| (found) Benny caption sat on the tug bar and timer | captions top-centre | under the match's top row during a match | StoryClient `caption` |
| "the ui in the middle is annoying" | HEIGHT → NEXT bar always on | peeks 5 s on a 10% step or growth, stays only when ready, never on a GO button | GrowthBarClient |
| "- + x so small, almost invisible" | 16 px in 34 px buttons, x at 48% | 26 px; x at 66% | MachineHud `stepButton`, Kit close |
| (found) a snow patch at y -1,000,000 | stray copy | deleted | Xmas.LandmarkTree.SnowPatches |

## Tested (Studio Play)
- 0 script errors with Christmas on and off.
- Leaderboard open: NEXT GOAL card folds; closed: back.
- Middle bar: hidden after its 5 s peek.
- New player to the 2nd pick: Dex box no longer repeats the pick.
- Marks: minus 34 px of 44, close x 44 of 67.

## Not done yet
- Full new-player run to Growth Spurt 2 after the fixes (the first part checked), phone size.
- Seen, not fixed: your 6 trainers crowd round you at spawn and block the camera; Coach Dex stood inside the player on the pull-up bar; big ornaments hang in front of the camera at the pull-up bar; the GROWTH SPURT card blinks behind the muscle picker; menu shots look at a snow bank.
- HUD button icons redo (art pipeline) and the early-mid / mid / late game rework: next.

## HUD icons (owner: "the hud button icons look bad")
- Compared beside the TDS left column (`Art/HudIcons/drawn/tds_style_left_column.jpg`): TDS icons have a thick dark outline. The 30 Nov cut (`cut_blocky.py`) left it out believing TDS had none, so ours melted into their own-colour tiles (orange whistle on orange, teal bag on teal).
- Fix: `SideMenu.makeTile` draws a dark ink outline round every tile picture (the picture as a #14121A silhouette, 8 ways, 4.5% of the icon size), for the side tiles and the top-right tiles. Picture is now named `Picture` (ZIndex 5), the copies `Outline`. Image: `Screenshots/2026-12-03/hud_icons_before_after_outline.png`.
- Next: redraw STATS (white bars) and MENU (white blocks) in Gemini with the current set as the style reference (thick dark outline, chunky matte, magenta background), cut with `cut_blocky.py` (+ outline). Blocked: Claude in Chrome was not connected.
