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

## Physique ladder (owner, 3 Dec)
Owner: "75% of the goal = my body now, 100% = the aesthetic physique, 200% = between aesthetic and mass monster, 400% = the mass monster", and "at high alters the 100% becomes mass monster and it needs to be 400%".
- `Config/Muscles`: one ladder for Growth Spurt AND alter goals. r = muscle EXP / goal EXP. 0..1x: straight up to the aesthetic look (g = r; the owner's save averaged r 0.73 / g 0.76 = "my body now"). 1x..4x: `t = log2(r) / 2` toward the mass monster (2x = halfway, 4x = full), then it stays. The alter share cap (Muscles.AlterShare: Alter 15 = full monster at 1x) is gone.
- `Look.AestheticAt 1, MonsterAt 4`; `AlterLook.AestheticAt 1, LabelAt 2 (the "Mass Monster" physique word), MonsterAt 4`. Self-check: 0.75 -> 0.75, 1 -> 1.000, 2 -> 1.542 (= halfway for biceps 2.083), 4 -> 2.083, 8 -> 2.083.
- Strength, posing scores and the BIGGEST board read the same look, so they follow the ladder. Leg cap (80%) unchanged.

## Leaderboards (owner: "every leaderboard is broken")
- Cause: on 30 Nov the TOP player list was written into `LeaderboardClient`, the script that drew the wall / plaza / Hall of Fame boards. Nothing read `ReplicatedStorage.LeaderboardData` any more, so all 32 boards showed empty rows.
- New `StarterPlayerScripts.WorldBoardsClient`: fills each tagged `LeaderboardPanel` (Row1..N Rank / Name / Value, the "You" line) from LeaderboardData with `Leaderboards.Format`. shortcut: the 10 built rows only (the old 25-row scroll list is not rebuilt).
- Names: most rows read "Lifter 400646473" (failed lookups cached for good). `LeaderboardService` now looks names up in one `UserService:GetUserInfosByUserIdsAsync` batch per refresh (display names) and never caches a failure; `ShowOffService` the same. Test: 177 named rows, 0 "Lifter".

## Loading screen / menu
- The menu's 29 Nov shots were all Christmas shots; before the launch the Christmas yard's props are put away, so the camera showed bare snow (owner: "where am i in the loading screen?" + the snow picture).
- `MenuCameraPath` now: `Shot0_You` (attribute Player: a slow push-in on YOUR character at the spawn, worked out live in `MenuFlyover.playerPose`), Christmas shots tree / Frost Titan / yard wide (attribute Xmas: skipped while the Xmas folder is not in the world), `Shot5_GymInside`, `Shot6_GymFront` (the street). Backup: `ServerStorage.MenuCameraPath_before3Dec`. The arch shot was dropped: the arch sign is a blank red board (to fix).
- `MenuClient` no longer hides your character when a Player shot exists (both hide calls; the head and hats stayed hidden after the muscle rig rebuilt the body).
- PLAY (owner: "this look outdated"): the loading screen's hand-drawn pill is now the kit's hero plate (`Theme.SetButtonStyle(play, "Red")` + `Theme.SetChrome`, Hero attribute), the same as the menu's PLAY.

## Snow blocking paths
- A snow bank (terrain, 6-8 studs) filled the alley between the Starter Gym and the Powerlifting Gym up to the Strongman Yard gate, and snow from the Winter Yard expansion lay inside the Strongman Yard along its east side (over the bleachers). Cleared every snow voxel above the floor there (alley x -64..-40 z -108..-80 incl. the layer just under the floor; Strongman Yard x -176..-44 z -164..-96). Backups in `ServerStorage.RemodelBackup`: `Terrain_WestPassageSnow_before3Dec`, `Terrain_StrongmanYardSnow_before3Dec`, `Terrain_AlleySnowBelow_before3Dec`. Path alley -> Strongman Yard: Success.
- Winter Yard: every spot reachable; no drift on a stone path.

## Still open
- HUD icons: STATS / MENU redraw, and the owner's "some icons/logos look outdated while some are modern" (a full icon audit). Gemini image generation errored twice (3 Dec).
- Early-mid / mid / late game rework: plan not written yet.
- Seen: the yard's EntranceArch sign is a blank red board; a pine's trunk stands in the Strongman Yard gateway (no collision).

## Icons, part 2 (owner: "some icons / logos look outdated while some are modern")
- Audit of every visible HUD picture: STATS (white bars), MENU (white blocks), the NEXT GOAL arrow and the DAY gift were the older soft set; the boost-row and hotbar pictures are the owner's own product art (kept).
- New sheet in ChatGPT (chat "Create Six Game Icons"), the current set + the TDS side menu attached as style: chunky matte toy objects, thick dark outline, magenta key. Files: `Art/HudIcons/drawn/set_3dec/` (sheet_raw.png, cut.py, out/). Cut with cut_blocky.py's keying.

| Icon | Asset id | Replaces |
|---|---|---|
| STATS clipboard + chart | 103705972811852 | 87969010496848 |
| MENU 4 coloured tiles | 139233645835259 | 122436370223094 |
| NEXT GOAL arrow (`Icon3D["arrow-big-up"]`) | 125710111390046 | 94064149596928 |
| Gift (`Icon3D.gift`, `IconArt.gift`) | 80390022886117 | 88552362640312, 104023620046034 |
Spare (not used): measuring tape, gym locker (out/stats_tape.png, out/menu_locker.png). Uploaded with Studio's upload_image (from a local server); all load in Play.

## Arch sign
- The Winter Yard arch's two sign faces sat on the board's surfaces (the text was buried). Both now float 0.06 in front of each side of `Arch_Board`, text scaled to fit: "WINTER YARD" toward the gym, "BACK TO GYM" toward the yard.

## Spawn view (owner screenshots: a wall and the trainers filling the screen)
- `SpawnLocation` moved 8 studs into the Starter Gym (z -18 -> -26; attribute PosBefore3Dec): the camera behind you no longer stands in the front wall.
- `TrainerCameraFade`: also fades your trainers whose box is within 7 studs of the camera; the fade is re-applied when something reset it (the menu showed them again at PLAY, so they never faded); faded = 0.9 and their aura Highlight is off while faded.
