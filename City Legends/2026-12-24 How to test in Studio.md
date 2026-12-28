# How to test Myanmar City in Studio (24 Dec 2026)

What was learned in one long day of testing. The short version for Claude is in the game's `CLAUDE.md`.

## First: the one-button check (26 Dec)
After every job and before every publish: [[2026-12-26 One-button check]]. Two calls, one table. What follows here is for looking at something closely.

## Looking at screens
The tool is `tools/ui_pack/play_kit.luau`. Its first lines are the full manual.
1. In Edit: put it into `ReplicatedStorage` as a ModuleScript `_PlayKit`. For a phone also set the workspace attribute `PreviewPhone` to true (every screen then sits in a box of 812 x 375).
2. Press Play. On the client: `_G.K = require(game.ReplicatedStorage:WaitForChild("_PlayKit"))`, then `K.start("en")` or `K.start("my")`; a second `true` starts low-end mode.
3. `K.pick("SHOP")` and Return presses a button. `K.seq` does several, `K.shut()` closes the window on top, `K.bad(gui)` lists cut or tiny words and buttons off the screen, `K.see()` says what is open and which errors came.
4. Roblox's own screens (chat, top bar) are never in our screenshots. Read them: `game:GetService("CoreGui").ExperienceChat`, `TextChatService.ChatWindowConfiguration.AbsolutePosition`. Open the chat with `StarterGui:SetCore("ChatActive", true)` and click our buttons under it. Mouse clicks sent by the tool land 58 px lower than the number given.
5. `K.real()` shows what the player really sees. A plain screenshot leaves the turned glass windows out.
5. **Before a save:** take `_PlayKit` out, `PreviewPhone`, `FlatUi`, `GlassShot`, `TestRareChance` off, false shop ids off, store name `CityLegends_v1`.

## Traps that cost time
- **`execute_luau` has its own copy of every module** (26 Dec): `require(...Driving)` there says you are in no car, `PlayerData.get` gives nil. To call the game's real functions, put a small script in before the Play that answers a BindableFunction: ready-made for guns and robberies in `tools/guns/play_test.luau`.
- **A missing message after pressing Escape in a test was Roblox's own menu taking the next key, not a bug.** Escape closes our card and also opens Roblox's menu; the next key goes there. Log the presses before blaming the screen.
- **`K.real()` sometimes answers "no picture".** Then set `workspace:SetAttribute("FlatUi", true)` on the client, open the window again and take a plain screenshot. FlatUi goes away with the Play.
- **To drive with real keys after `K.start()`:** clear the player attribute `TestDrive` on the client. While it is there the car ignores the keyboard (25 Dec: it looked like a broken engine).
- **Roads, or pictures of a place:** `tools/perf/drive_test.luau` (`_G.D.drive`, `.look`, `.done`). **End of every turn:** `tools/leave_studio.luau`.
- **To drive by script:** leave `TestDrive` on and set `TestThrottle`, `TestBrake`, `TestSteer`, `TestHandbrake` on the player (client).
- `K.start()` sets the hour back to day: set `PreviewHour` and `PreviewRain` on the client after it.
- **The crate opening test runs in 22 parts, six at a time** (`python tools/market/opening/runtest.py phone` and `pc`, about 32 s each).
- **`K.real()` is a still copy.** After any change: `K.un()`, then `K.real()` again. Twice an old picture was judged as the new one.
- Never press the key after a "not found": it presses whatever was picked before. Safe way: before each pick set `GuiService.SelectedObject = nil`, and when nothing was found bind Return to an action that does nothing (`ContextActionService:BindActionAtPriority`) until the next pick. On 25 Dec a blind Return opened Roblox's purchase box (a test id; nothing was bought).
- `workspace:SetAttribute` gives nothing back: never put it inside `tostring()`.
- Before judging a picture from a teleport, face the car along the road (`CFrame.lookAt`): a car standing askew made good headlights look broken.
- Test in low-end mode at three places, at night too, and count what should be there (lamps, poles). Two faults hid there for weeks.
- Mouse clicks through the MCP work, also on turned windows. The click's y is the picture's y minus 58.
- A test can't make a real finger. Touch buttons have the attribute `TestPress` (true = down, false = up).
- A copy of a client module loaded through the MCP is a second copy. Fire the real remote from the server instead.
- The first reward effect of a visit can be missing while its pictures load. Judge from the second one, but do test the first crate opening, because its pictures are loaded early on purpose.
- Save the place before a long Play test.
- Far views look hazy at some hours: that is the game's own haze (`DayCycle`). Set the hour (`PreviewHour`) before comparing two pictures, and take it off again.
- "No asset content representation found" in the log is mostly noise for new pictures. Wait, then look again.
- While a glass window is open, screens with a DisplayOrder under 70 are off. That is meant.

- **Upload pictures only in Edit.** During a Play the upload hangs for about 15 minutes and then fails.
- `K.phone()` moves the HUD into a frame of its own, so code that looks for the HUD by its place finds nothing (the Starter Pack card seemed to be missing). Put it back for that moment.
- The upgrade tests need their clock to run between two buys: the server refuses a second one within 0.5 s.
- **When the internet drops, Studio leaves Team Create and closes the place** (25 Dec). It keeps an AutoRecovery file, but the last save is what counts: save before long work. Claude never opens a place; the owner opens it again.

- **After Stop wait 3 to 5 s before a call to Edit** (25 Dec): "Target is not reachable" only means Studio is still leaving Play. Send it again.
- `FlatUi` and `PreviewPhone` are set on the workspace in Edit, before Play. Set later they do nothing.
- A store name longer than 50 letters saves nothing: every test looks like a new player.
- **New player's first drive:** `_G.freshOn()`, Play, `tools/first_drive_test.luau` (gas / play / wild / stop). It presses the phone's buttons; the PC layout needs real keys, a controller's B is the key `ButtonB`.
- **Slow phone:** a busy loop of 0.058 s in RenderStepped gives about 12 frames a second. Braking and spawning faults only showed there.
- A name that is used but never loaded gives no error until it is pressed: `python tools/undeclared.py <files>` before a sync.

## Testing purchases without Robux
- `ServerStorage.StoreTestReceipt:Invoke({ PlayerId, PurchaseId, ProductId })` runs the real grant. Send the same PurchaseId twice: it must give once.
- Products without an id are hidden. For a test the session set false ids in Edit and took them off again before the save.
- Use a test save, never the live store. **Switch it only with `Games/CityLegends/tools/perf/test_store.luau` (MODE = "on" / "off"), never by typing another name:** Roblox saves by itself during a test, and ten such versions (2931 to 2940, 26 Dec) had only the test name in them. With this line the live game keeps the real saves whatever happens.
- **Not possible in Studio:** a real purchase window for a product that doesn't exist, two players' gifts, a real phone's memory.

## Measures that are true
- Montserrat letters are wider than they look, and Burmese needs more height: a text size that fits in English can cut Burmese. Measure before "correcting" a size.
- `UITextSizeConstraint.MaxTextSize` counts the screen's pixels, not the drawing's: use `PackKit.fit`.
- The body of a car can come later than the car. The loading screen holds until the player's own car is whole, 15 s at most.
- A car's paint is judged in the game's own sun, next to its shop picture.

## Copying scripts into Studio
1. In Edit run `tools/repo_vs_studio.luau`: a list with every script's size and checksum.
2. `python tools/sync_auto.py "<that list>"` finds what differs, finds the version each Studio script came from, and sends only the changes. A script that was changed by hand in Studio is named and left out.
3. If Roblox's upload answers 401: `tools/lines_sync.py` sends single lines.
4. Compare checksums, not lengths. Two different texts can be equally long.
5. No script over 200,000 bytes. A Burmese letter counts as 3.

## The git accident of 24 Dec, 19:58
A normal `git merge` with uncommitted files made a hidden stash, failed halfway and put old copies over 12 files that helpers had open. Nothing was lost: a safety commit made shortly before was compared file by file. Since then:
- push only with `sh tools/safe_push.sh` (the merge is made inside git, files in use are never written);
- never a plain merge, pull or stash in this folder while others work;
- commit only your own files, by exact path;
- before taking a helper's files compare checksums.

The same evening two pictures drawn from the free icon pack were in this public vault for a short while. They were taken out and are ignored now, but they stay in the git history. **Rule: write a pack's pictures to an ignored folder from the start.**

## A weak phone (28 Dec)
Studio's Performance Simulator limits the memory for the map: steps, results and how to put it back are in [[2026-12-28 Automatic quality - 60 fps on every device]], Part 3.
