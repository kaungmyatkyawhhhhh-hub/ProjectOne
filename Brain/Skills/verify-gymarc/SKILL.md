---
name: verify-gymarc
description: Use to verify any GYM ARC fix or version in a Studio Play before calling it done - the owner's 19 Dec rule (screenshot-only Play on temp data, fail-then-pass evidence, Founder lock held). Runs GymArcDoctor (server + client + bosses add-on), drives each feature through MCP (first 10 min, machines, weight picker, arm wrestle, bosses, growth spurt, shop, trainers roll, Winter Yard, lighting) and reports one PASS/FAIL table per version. Use it even when the user only says "test it", "prove it", "is it fixed", "run the Doctor" or "check the queue of fixes".
---

# verify-gymarc

The verifier is never the author: run this on another session's fix, or let someone else run it on yours. Report artifacts (Doctor lines, screenshots, version numbers), never "should work".

## 1. Launch
1. `git pull`, read `GYM ARC/Founder lock.md`. Another line WORKING with a heartbeat < 20 min old → wait. Never stop another session's Play.
2. Take the lock with git plumbing (build from `origin/master`, sed your line, `hash-object -w`, temp index `read-tree` + `update-index --cacheinfo`, `commit-tree -p origin/master`, push, `update-ref`, sed the working file). Never `git checkout` the lock file. Re-read the pushed lock ~20 s later. Heartbeat every ~15 min.
3. `list_roblox_studios` → "GYM ARC" (placeId 80031260599632). Never open a Studio yourself.
4. Edit: workspace `FreshPlayer = true` (temp data; Studio Play otherwise writes the real DataStore). Only `_lemonadeUniqueId, FreshPlayer` may stay on workspace.
5. Make sure the place's `ServerStorage.Tools.GymArcDoctor`, `ReplicatedStorage.Tools.GymArcDoctorClient` and `ReplicatedStorage.Tools.GymArcDoctorBosses` match the vault (`Roblox Playbook/Tools/`). Studio cannot HttpGet localhost: paste with `multi_edit` (ModuleScript, empty old_string). Compile check: `loadstring(src)` in Edit.
6. Save (Edit), `start_stop_play` start. The menu shows PLAY: click `LoadingScreen.Center.Play` by instance_path.

## 2. Doctor
- Server: `require(game.ServerStorage.Tools.GymArcDoctor).Run({})` (INSTANCES, BACKUP, PROMPTSRV, ROAM). Helpers: `.SetSpurts(n)`, `.Roam`, `.SetMuscle`.
- First thing in every Play, on the server: `GymArcDoctor.Watch()`. From then on any server script error is a FAIL in both halves.
- Reps.Pay on 3 machines: `R = require(game.ReplicatedStorage.Tools.GymArcDoctorReps)`; on the machine `R.Start()`, 12 real clicks (1.3 s apart, 2.7 s on heavy leg lifts), `R.Finish({ reps = 10 })`. Test it on a tutorial player and on an old save.
- Before a publish, in Edit: `GymArcDoctor.TestFlags()` must PASS (FreshPlayer off), then turn FreshPlayer back on after the publish.
- Client: `require(game.ReplicatedStorage.Tools.GymArcDoctorClient).Run({ only = { "bodies", "headless", "clothes", "prompts", "ui", "guide", "bosses", "lighting", "reveal", "preview", "offline", "preplay" } })`. Filter: print only non-PASS lines plus a count.
- To patch the Doctor mid-Play: clone the module in the Client into `ReplicatedStorage.Doc2`, change its Source, require the clone. Copy the same change into the Edit copy and the vault afterwards.
- **Calibrate before you hand out FAILs.** A FAIL first gets the question "is the measurement wrong?" (hidden part, wrong axis, layout vs real size, tutorial hold). Fix the check only when the measurement is wrong, then prove it still FAILs on a planted fault (sunk head: disable the ClassicHead WeldConstraint, move the head down 1 stud in torso space, re-enable, run, restore).

## 3. Drive (feature map, all by MCP)
| Feature | How to reach it in Play |
|---|---|
| First 10 min / onboarding | Fresh player at GS0. PREPLAY before PLAY; after PLAY the guide path points to FlatBench (`guide`). Prompts are held by the tutorial (SKIP, by design). |
| A machine | Teleport the character next to it, `E` key (OnMachine = true). `Space` gets off. Real clicks at (610, 600) count reps when spaced out (22 Dec: 12 of 12); a tap that counts nothing is a finding, look why. Reps go through `Remotes.MachineAction:FireServer("Lift", seq, ring, auto, lockAt)` (MachineClient). |
| Weight picker | On a machine, click `MachineHud.Root.Group.PlatesOpen` by instance_path (a coordinate click becomes a rep). Run `ui` at PC and phone. |
| Phone layout | Server: workspace `TestPhoneSize = Vector2.new(844, 390)`; it changes the layout only, geometry stays the real viewport. Clear it after. |
| Growth spurt / unlocks | Server `GymArcDoctor.SetSpurts(n)`. GS1 = prompts/LOCKLABEL; GS2 = trainers. The cutscene can leave the camera Scriptable: set it back to Custom before judging tags (OwnTagClient hides boss tags while Scriptable). |
| Arm wrestle | GS1: arm tables in `Gym.Facility.ArmRoom` show "Occupy"; `prompts` checks it. |
| Bosses | `bosses` group (with the add-on). Beaten: server workspace `TestStoryBeat = "Benny"`, wait ~15 s, run again → BOSSHI "Say hi". |
| Lighting | Stand inside a gym zone (Starter: pivot to about (-20, floor + 3.5, -70)). Lighting attribute `GymInside` must be set; then `lighting`. |
| Trainers roll | GS2, server `TestRollTrainer = "GESunny"`. Client: `D.RevealBase()`, `Remotes.Trainers:FireServer("Roll", 1, false, nil)`, wait for `TrainerRoll` enabled, `reveal`; close with `TrainerRoll.BarRoot.Bar.Close` (two taps), `reveal` again. |
| Shop / limited preview | `preview` with the Limited shop open (`LimitedShop.Open("NorthStar")`), else it judges the stand Mannequin. |
| NPC look | Camera via `screen_capture` camera_position/look_at, or pivot the player 14 studs in front and set Camera.CFrame. |
| Winter Yard | Teleport to the yard and run `bodies`, `clothes`, `lighting` there (gym zones only for lighting). |

## 4. Evidence
- One table: version / owner | what | PASS/FAIL. One row per version under test. Few screenshots (one per visual claim).
- Each FAIL goes to its owning session with: the Doctor line, the repro, the re-check command. Don't fix it yourself.

## 5. Cleanup
1. Stop Play (yours only). Clear every `Test*` attribute (workspace, Lighting, ReplicatedStorage).
2. Edit copies hold every Doctor patch → compile check → save.
3. Copy the final Doctor sources to the vault; update `GYM ARC/Doctor checks.md` statuses; write `GYM ARC/Progress/<date> ... .md`; a Decisions entry if something was decided; one line in `Patterns buffer.md` per mistake.
4. Commit only your own files (another session's uncommitted hunk in a shared note: commit a blob of HEAD + your lines with `update-index --cacheinfo`). Release the lock (`Status: DONE (lock free, go)` + version).

## Lessons
- 19 Dec, first run: 27 of the raw FAILs were the Doctor's own mistakes (hidden R15 head, world-up axis on a lying body, centre pairing of guide chevrons, phone-size maths, tutorial-held prompts). A check must measure what the player sees, in the object's own frame.
- A long `execute_luau` wait during a cutscene leaves the camera Scriptable, and things tied to the camera (boss name tags) read as broken. Reset the camera, then judge.
- 22 Dec: a body check that reads size and transparency passes on a body whose mesh has not downloaded (a trainer had no legs on screen, 0 FAIL). Take a screenshot about 2 s and 4 s after PLAY, and treat a run-1 FAIL as real until you have looked at that body.
- 22 Dec: hands on the bar: list the bar parts by name with GetDescendants (the moving bar ignores spatial queries), then sample the fist centre's distance to the nearest one on every frame of a rep. Skip accessories (hair is also called Handle).
- 22 Dec: to plant a server fault in Play only, make a Script in the Server datamodel's ServerScriptService that requires the game's module and changes it (it shares the game's require cache; `execute_luau` does not). Nothing touches Edit, so nothing can be saved.
- 22 Dec: for a spurt walk 0 to 25 set the muscles to 0 first (`SetMuscle("all", 0)`), else a grown save wears a bigger body at the low spurts.
