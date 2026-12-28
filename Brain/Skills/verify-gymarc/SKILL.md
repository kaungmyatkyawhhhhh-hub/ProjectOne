---
name: verify-gymarc
description: Use to verify any GYM ARC fix or version in a Studio Play before calling it done. One runner, GymArcCheck, drives the game itself and prints one PASS/FAIL sheet of at most 40 lines - SHORT (about 1 minute) once per save round, FULL (about 4 minutes) before a publish. Use it even when the user only says "test it", "prove it", "is it fixed", "run the Doctor", "is it ready to publish" or "check the queue of fixes".
---

**Test budget (owner, 29 Dec 2026, beats anything below):** 1 Play, 6 pictures, 15 Studio commands per job. No Play for words, sizes, colours, places on screen, prices or sound ids. SHORT once per save round, not after every fix. FULL once, right before a publish. Budget used up: save, say what is not checked, stop.

# verify-gymarc

The author runs SHORT before handing over; the checker, never the author, runs it once more. Report the sheet and the version number, never "should work".

## The three calls
Take the lock first (`GYM ARC/CLAUDE.md`, "Studio lock"). `FreshPlayer` must be ON: the runner refuses a real save.
1. `start_stop_play` is_start = true
2. `execute_luau`, Server, timeout 900: `return require(game.ReplicatedStorage.Tools.GymArcCheck).Go("SHORT")` (or `"FULL"`). It waits and returns the sheet.
3. `start_stop_play` is_start = false

- **Not in the place yet** ("GymArcCheck is not a valid member"): the next session that saves the place anyway adds `Roblox Playbook/Tools/GymArcCheck.luau` as a ModuleScript in `ReplicatedStorage.Tools` with `multi_edit`, and refreshes the Doctor modules there. Before that: make the module in the Play's Server datamodel, in two pastes.
- One block again, same Play: `Go("SHORT", { only = { "hud" } })`. Changed the module in that Play? `require(module:Clone())`.
- **The new first minute:** block `newstart`. In Edit `workspace.TestStart = "new"`, then a new Play and `Go("SHORT", { only = { "newstart" } })`: bench, 10 reps, growth, Ned, coins, POWER BAR; looks for Robux, a second thing to tap, people in the picture, a far camera. Without it the block checks that nothing of it is there. `TestFirst = "10,0,0,0"` (reps, growths, Ned, bar; `,old` = an old save) comes back mid-way. All Test* back to nil before a save.
- SHORT: start, heights, newstart, firstmin, machines, people, prompts, hud, windows, skins, skate, bag, icons, speech, place, errors. FULL adds christmas, shop, growth, reps, bosses, armwrestle, lighting, oldsave, apart, phonefloor.
- `firstmin` needs a new Play. After `oldsave`, `bosses` does too. They say SKIP, and the total says NOT COMPLETE.
- Under the total: LOOK (pictures, at most 8) and CLICK (real clicks only). Take only the ones your change touches.
- Before a publish also, in Edit with FreshPlayer off: `GymArcDoctor.TestFlags()` must PASS.

## When it says FAIL
1. **Is the measurement wrong?** Read the measured value, look at that spot once. Wrong measurement: fix the check or add a `Check.Known` line with the reason, in the vault file. Never change the game to please a check.
2. Then prove the check still FAILs on a planted fault. Plant in Play only: on the server a Script in ServerScriptService, on the client a Script with RunContext = Client in ReplicatedStorage. Both share the game's modules; `execute_luau` does not.
3. A real FAIL goes to the owner of that code: the sheet line, how to repeat, the `only` call. The checker doesn't fix it.
4. A new owner complaint becomes a Doctor check that FAILs first; the runner picks up Doctor groups by name.

## What it cannot see
Beauty, animation feel, sound, Dex's tips (switched off after the tutorial), bodies far from you (counted in the `people` line), late pictures, a real phone, two players, a real purchase, whether a press on an X works (it only checks the X is there and takes presses), the bar shop and Ned inside the tutorial (the server gives both), and what lies on the lift screen in the phone layout (look at picture 7). 844x390 and 568x320 are layouts inside your Studio window, not those screens. A sheet full of PASS is no owner's yes.

## Lessons
- **Wait for the title first:** on the Client until `player:GetAttribute("AutoPlay") ~= nil`, then `Go(...)`. A late title let the runner train behind it: three false FAILs (27 Dec).
- `wear` (North Star set and belt on the body, shirt from above, sizes 0, 12, 25) and `offer` (what stays after its end) run in FULL, or named: `only = { "wear", "offer" }`.
- After a size change the aura is built again up to 8 s later, and closed windows keep their old cards: wait for the thing, and count only what is visible all the way up.
- **Play runs the EDITOR's text of a script that is open in Studio.** After a `.Source =` write also `ScriptEditorService:UpdateSourceAsync` for open documents, and compare `GetEditorSource` with `Source`. A whole "switched off" run was worthless because two scripts still ran their old text.
- All PASS, and the first look still found 9 weak moments (far camera, Ned outside the picture, bald faces). After a new scene: look first, then write each thing you saw as a check that FAILs, then repair.
- **`screen_capture` leaves out everything drawn AlwaysOnTop** (tilted windows = PlayerGui.MenuPlate, NPC keys, EXP). A blurred empty picture is no dead screen: read the gui and click it. Raw x/y clicks count y from under Roblox's top bar (picture y, unscaled, minus 58).
- **Turning FreshPlayer off is no change for Studio:** `save_place` says NotNeeded and the saved version still has it ON. Edit one comment too, save, take the new number.
- Tap like a child (one tap per 0.9 s), not 3 a second: hammering hid a LIFT that was dead for 3.6 s.
- A scene that ends is not the end: look at the 15 seconds after it too. "What does the child do now?"
- **Phone pictures: Studio's Device Simulator** (owner, 29 Dec 2026): `StudioDeviceSimulatorService:SetDeviceAsync("samsung_galaxy_a06")`, `StopSimulationAsync()` afterwards, plus our TestMobile / TestLowEnd where the code asks for them. It shows screen shape and touch, not a real phone's speed or light.
- The Studio window can be much wider than a phone. Judge the picture by the middle 16:9.
- The runner must not "reset" (get the player off a machine) while a scripted start runs.
- An empty screen passes every overlap check: first prove that the thing you measure is there. A silent SKIP is not a PASS. A sheet says what it measured, not what sounds good ("pay" was only EXP). The author caught 9 of 9 of his own planted faults; a second checker's first 5 all got through. So let somebody else plant the faults.
- Never hide a game screen by force: blur and hidden HUD stay behind. Keep it from coming, or close it the game's own way.
- A line counts only when three looks, 2.5 s apart, all show it (a key, a hand, a swinging arm pass by). "2nd look needed" twice on the same thing = a real fault to report.
- Which script runs? The game has old and new halves behind `Config/GlowUI`; ask the switch before you read code. 28 Dec: skipped this, repaired `TutorialClient.Round2` (switched off) and only the check showed it; `TutorialClient` itself is live. Before a repair, search the place for a second copy of the same lines and repair both.
- Tags and bosses read as broken while the camera is Scriptable. Never run a Client `execute_luau` across a camera change.
- Size and transparency pass on a body whose mesh has not downloaded: pictures 2 s and 4 s after PLAY.
- **Different lines FAIL each run? Look at the PC first** (26 Dec: 100 % CPU from other sessions, 15 fps, bodies dressed late, `skate` 24 s instead of 7). Repeat when it is quiet.
- Picture of a menu: `MenuPlate.AlwaysOnTop = false` and blur off, then `screen_capture`; back to true before a real click, else the click goes nowhere.
- An anchored part keeps the speed of its last step (`AssemblyLinearVelocity`): "is he standing?" = Anchored OR slow. A block that passes alone and fails in FULL is a real fault until you know why.
- Spurt walk 0 to 25: muscles to 0 first, else a grown save wears a bigger body.
- **Walkers:** `roam` (FULL) watches every NPC for 100 s with a player stepping in his way: walking legs on the spot, gliding, no headway, ways through machines. More detail: `Check.Watch(player, seconds, places, true)` + `Check.WatchText` in a server Script.
- A safeguard can be there and do nothing: the machine boxes for NPC ways stood in the place for 9 days without any effect. Measure WITH and WITHOUT it; the same number twice = it doesn't work.
- Light and floor: look at graphics levels 1, 7, 10 and 21 in the phone look, not only 1. v5187 was right on level 1 and white from level 5 up (28 Dec).
- Bodies have AnimationConstraints and RigAttachments, no Motor6D. Measure heights from joint to joint (`Check.Inches`); a lying body or a pose spoils a measurement by position.
- One green Play proves little when Roblox's path finder is involved: the same script gave a clean floor strip in one Play and one through a bench in the next (28 Dec). Run such a check in at least two fresh Plays.
- **Items window (28 Dec):** on PC it hangs in `PlayerGui.MenuPlate.IconItems`, on phones in `PlayerGui.Inventory`: search the whole PlayerGui. For a picture on PC switch `GlowUI.Switch.Tilt3D` off in a client script. Cards number their own ZIndex (about 17000): a fixed low ZIndex hides the piece behind its card. Trying on and Go to Shop need real clicks: the runner can't press them.
