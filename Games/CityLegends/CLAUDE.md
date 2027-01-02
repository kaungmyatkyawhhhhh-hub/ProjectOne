# Myanmar City (old name: City Legends): rules for Claude

A Roblox driving game in a 1:1 night Yangon: drive, pass traffic closely, deliver, race, rob or be police, buy cars. Follow the vault's root `CLAUDE.md` too.

**At most 1,500 words: `safe_push.sh` refuses to push more.** Replace an old line instead of adding one. Only rules that every session needs. How something was built goes in a dated note in the vault folder `City Legends/`, never here. **Start every job with `python tools/start.py <what it is about>`: what is live, who has Studio, the scripts, notes and the owner's own words that belong to it** (`City Legends.md` is huge: search it, never read it whole). The long version of this file (38,000 words: tool recipes, car imports, road building, old Monaco map) is in git: `git show f83c3ae03:Games/CityLegends/CLAUDE.md`. Search it with grep when a tool or an old decision is unclear.

## The owner
- Not a programmer, often on a phone: short, plain steps.
- Never ask for or accept their Roblox logins or cookies.
- Save every decision, lesson and reference picture in the vault folder `City Legends/` at once. The vault is public: no keys, no private details, no bought pack files.

## Names
- Players only see "Myanmar City", always as the drawn logo (`UI.LOGO`, `UI.LOGO_WORDS`), never typed.
- Go by placeId 121430381830562. **Never rename the save store `CityLegends_v1`** (it would wipe every save), folders, ids or asset names.
- Cars and car makers: made-up names only, no real badges or logos (`Cars.Makes`). Venues carry the real place's name as plain text. Real brand signs only for CB Bank, Meliá and Sedona.
- **Our iconic car (owner, 2 Jan): the yellow SVJ (`lambrini_svj`) of the logo.** It is the car in the icon, thumbnails and trailer.

## What the owner wants
- **Most players are on cheap phones** (iPhone 9, Samsung A51). Every change: more real, and what does it cost in triangles, draw calls, memory and network? Find a cheaper way first, but **never simplify the cars**.
- **Fun with ONE player** (owner, 26 Dec). Danger, choice and a goal must be there alone; other players only add to it. Test every feature alone first.
- Our own Yangon game: never another game's names, characters, art or map.
- Simple beats clever. One map screen, no two pages that sell the same thing.
- Only real roads (OpenStreetMap). Venues 1:1 from recent photos of that exact place; no photo = say so, never a generic filler. Insides only where real photos exist.
- No flat-colour walls: a wall gets one of our 155 real materials (colour, bumps, shine), no plain plastic. No box props, no flickering or overlapping parts (gaps of at least 0.05 studs).
- People are Roblox characters, never realistic humans. No computer police, ever: only players are police.
- **Guns (26 Dec):** made up, never for Robux. Only a police player and a wanted player can hit each other; nobody falls, limps or bleeds (it keeps the age label Mild). None near holy places. Rules and numbers: `City Legends/2026-12-26 Guns and robberies - the design.md`, `RobData`, `GunData`; off switches `Config.Guns`, `Config.Robberies`.
- The engine starts by itself when you sit down. Street lamps on main roads are bright white, side streets dim yellow. The map must never be foggy or too dark to see.
- New imported cars use their own steering wheel, never the old one.
- Teach through playing, not text. A new player always has a next thing to do.

## Screens
- Read `City Legends/2026-12-24 The look - smoked glass, carbon weave, photos.md` first. Build with `client/PackKit`; the bought packs beat our own drawings. Dark smoked glass; strong colours only on what you press or must notice. No studs, no cartoon icons.
- Driving screen: 4 buttons only (Cars, Jobs, Shop, Menu). New things go on Menu > More.
- Words in `shared/Strings.lua` and `StringsMore.lua`: English and Myanmar Unicode, never Zawgyi; common English words (Taxi, VIP, GPS) stay English. Phone version of a text = key `.touch` (TAP, never PRESS). Check with `python tools/strings_check.py`.
- Speeds only through `UI.speedText` / `UI.sprintText`. Never compare `label.Text`, it gets translated.

## Sound
As important as the look (owner, 26 Dec: "sound is a crucial part of games too"). Every moment a player can win, lose or be in danger has its own sound, built with the first version and made through `Audio`. Three levels: Key (big moments, short, pushes the rest down), Feedback (presses, hits; varies a little), Bed (engine, city, music; stays under both). Nothing important by sound only. **Real things get real recordings, never code- or AI-made sound: first the Pro Sound Effects library on Roblox, by ID. The handpicked car sounds are never replaced** (owner). Hits, footsteps and pickups change pitch each time, 0.92 to 1.08. Plan: `City Legends/2026-12-26 Sound - the plan.md`; test: `python tools/sound/sound_list.py`.

## Money
- Read `City Legends/2026-12-24 Money plan - passes, products, prices.md` before any price or offer.
- `server/Store.lua` is the only `ProcessReceipt`: save the grant first, then `PurchaseGranted`; undo it if the save fails. Tags must be true: no countdowns, no invented old prices. Never cut job, race or robbery pay to sell cash.
- Crates and the wheel show every prize with its real chance before the buy. New prizes go on the odds pages too. A car waiting at the airport is never given twice (`Crates.isWaiting`). Crate cars sell for 30%, Robux crate cars can't be sold.
- Every way to earn cash has a limit, or cash gets worthless (test: `python tools/market/money_holes/run.py`). Judge prices from the running Config.
- Funnels: only `server/Track.lua`. Never rename or reorder a step after release.

## Code
- Luau with Rojo layout: `src/shared` (numbers in `Config`), `src/server`, `src/client`, tools and tests in `tools/`.
- Saves only through `PlayerData` (session lock), never write the store directly.
- `Config.mapRoot()`, `Config.mapAt(pos)` and `Config.activeMap()`, never `workspace.Yangon`.
- Parts stream in: every `WaitForChild` on the map has a timeout.
- Studio refuses a script over 200,000 characters: split earlier. Never start a line with `(` after another statement.
- Outside parts of cars, leaf cards and palms: `RenderFidelity` Precise.
- **Before every picture upload:** `python tools/upload_check.py <files>` (FAIL = never upload), then look at it at full size. Roblox takes QR-like squares down, even fake ones.
- Heavy jobs (Blender, big Python): `sh tools/swarm/slot.sh <command>`, two at a time.
- Free models: keep only parts, meshes, pictures, welds and lights. They often hide scripts.
- Ordinary buildings come from the reused kit, never a unique mesh each. The place is at Roblox's size limit: no backups or data left in it, car model parts get `CollisionFidelity` Box.

## Working in Studio
- **Take your turn first:** there is one Studio. Run `sh tools/studio_turn.sh take <name> <minutes> "<what for>"` as a BACKGROUND command (it waits in line and wakes you), and `free <name>` when done. Needed for start_stop_play, screen_capture, tests in a Play and save_place; never for files or reading in Edit.
- The master is the place saved on Roblox. **Never `rojo build` over it**: it would drop the map. Change the map only when asked.
- How to test: `City Legends/2026-12-24 How to test in Studio.md`. Use the test store for the run. **Before every save, and after any crash: run `tools/leave_studio.luau` (Edit). It puts the live store back, takes test parts out and must say CLEAN.** Then check that Studio really says it saved. Roads and bridges: `tools/perf/drive_test.luau`. Scripts you have not finished: list them in `tools/one_check/unfinished.txt`.
- Before a publish, Studio's scripts must equal `src/`: `tools/repo_vs_studio.luau`, then `python tools/sync_auto.py`. Compare by checksum. Then `python tools/cloud_check.py <version>` looks inside the saved version: only a version in `tools/releases.txt` may go live. The three top lines of the `Release check` note say LIVE, READY, HOW.
- **One-button check** after every job (SHORT, 3 minutes) and before every publish (FULL): the two calls are in `City Legends/2026-12-26 One-button check.md`. All PASS, or say what fails.
- **Push only with `sh tools/safe_push.sh`.** Never a plain merge, pull or stash: other sessions' work sits in this folder.
- Publish only with the owner's yes.

## Way of working
One job, one fresh session; one session in Studio, others prepare files; one example first, then the rest; script changes go in with `python tools/patch_studio.py`; all fixes in, then one Play; somebody who did not build it judges it; what the owner finds himself becomes a line in a check. The step where real players leave comes before the next building. Details: `City Legends/2026-12-26 Work faster.md`.

## Where things stand
Top of `City Legends/2026-12-24 Release check.md` and the newest dated notes.
