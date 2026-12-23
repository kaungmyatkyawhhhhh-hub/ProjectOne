# GUI patches of 23 Dec: 0, 1, 2 (v4738), 3 and 4 (v4752) are IN THE PLACE. Do not run them again
Kept as a record and for the offline tests. `check_pictures.luau` can be run in Edit any time (must PASS). Upload nothing.
3. `3_top_lifters_store_title_unlock_box.luau` (in v4752): Top Lifters over windows and off the phone edge, Store title under the tabs, empty unlock box. `lune run test_windows.luau` passes. In Play run `check_windows.luau` before (FAIL) and after (PASS).
6. `6_offer_and_workout_card.luau`: **NOT in the place yet**, run once in Edit. GYM BUDDY and two other uninvited cards step away while a window is open. TODAY'S WORKOUT: the words stop before the minus and arrow buttons (title now "WORKOUT 0/8"). Offline: `test_offer_and_workout_card.luau`. In Play: `TestInviteCard` = true before Play, card after 20 s, then open the dumbbell window; the workout card after the tutorial, PC and phone.
5. `5_clear_view_walls.luau`: **NOT in the place yet**, run once in Edit on v4752 (about 5 min with a Play). By the big Christmas tree HOME's camera could sit against your body. Offline: 7 of 9 tries failed before, 9 of 9 pass after; the full test still passes. In Play: open HOME and Genetics at the edge of `Xmas/LandmarkTree` (x 33, z -153) and at the pit wall (39.5, -5.5, -52).
4. `4_prompts_phone_home.luau` (in v4752): Dex and the E keys, arm tables and machines on a phone, Core line, HOME and Genetics views (`ClearShot`). Offline: `test_prompts_phone_home.luau <place folder> <this folder> 0`. In Play: `check_prompts_phone_home.luau`.
1. `1_GrowthFX_trainer_blocker.luau` goes in FIRST, saved on its own. The `ghosts` list is now made before `faded` hides anything, so both keep the true look (normal end and watchdog end).
   - Offline: `lune run test_growth.luau`, the game's own lines on pretend parts: 5 of 6 cases FAIL before, 6 of 6 PASS after.
   - In Play (onboarding checks): fresh player, trainer and Benny within 14 studs, grow, wait 5 s, do NOT touch a machine. Client Doctor `Run({only={"trainer","bodies","bosses"}})` FAILS on v4733, must PASS.
   - Not covered: a trainer another script had already hidden when the growth starts is put back hidden. Try growing right after leaving a machine.
2. `0_no_body_pictures.luau`: takes every risky picture out, new look on or off. First run `check_pictures.luau` (must FAIL), then the patch, then the check again (must PASS).
   - New look muscles and Body button: barbell, dumbbell, plate in the muscle's colour. Also gone from the list `Preload` reads.
   - Trainers GEApollo, HFTitan, HFHeracles, SolarCoach: Roblox's own catalog picture of the hat they wear, for the small icon AND the big full-body picture (same figure, more thigh, was not on the list). No ViewportFrame: the owner banned them on 6 Dec.
   - Poses window (side chest, abs and thigh), Stats > Lifts (chest, legs): barbell, dumbbell, plate. Coach Dex's photo: the coach whistle.
   - Tap hand: with no REP button (hidden since 10 Dec) it aimed at the middle of the screen, on the player's hips. Now the free spot on the right, under STOP.
   - `HIDE_MURALS = true` also hides the two wall murals (97934327887666, 74635361837918). Off until the coordinator decides.
   - Offline: `lune run test_no_body.luau <place folder> <this folder>` runs all of it on the 1,152 scripts and every picture of Studio's recovery copy (23 Dec 06:12): 34 hits before, 0 after.
   - To look at in Play, new look off AND on: Trainers window, roll card, odds board, daily day 7, Poses, Stats > Lifts, Dex's message, the bench in the tutorial (PC and phone).
3. `2_left_buttons_style_A.luau`, after number 0: the five left buttons, with icons already in the game. `GlowUI.TileStyle` = A, B or C.
0 and 2 were dry-run on saved copies of the scripts: every edit applies and compiles. How they look was not checked.
