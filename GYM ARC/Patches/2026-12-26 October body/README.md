# October body into the game (26 Dec 2026, session gym-arc-october-body)
Owner: "Yes, this body" (look), then "no test the body, just put in the game". then **"Yes, upload them"**. **Uploaded (25 of 25 approved) and in the place, saved as v5088, not published.**

- 25 files, one per size: ten full shapes (27,958 triangles together) and ten light ones (8,118, names end in `_L`), clothed in plain cloth pictures. Not in this public vault: `C:/ObsidianOne/_upload october body`, source in the private side-session notes (`october_body/source/game`).
- `build.luau`: makes the set under the name the scripts know (`BodyStagesV19`), body v19 waits in ServerStorage. `edits.luau`: one change in StageBodyClient, other people and weak phones wear the light shapes. `remove.luau` + `edits.luau` with BACK: the way back.
- Today's three skins keep their pictures (the new arms use the same print layout): no skin uploads.
- Growth is per body part (trunk, upper arms, forearms, thighs, shins), as body v19 has it, not per single muscle.

Checked offline: places, boxes, limits, closed shapes at all 25 sizes; joints meet and soles stand at 0 (`test_build.luau`).
Checked in one Play on temporary data (v5088): GymArcCheck SHORT 13 pass, 0 fail, no script errors; own body full, everybody else light; sizes 3, 12 and 25; squat and bench at 25; Inferno; respawn; weak phone (`TestLowEnd`) wears the light shapes. Not checked: a real phone, two real players, belts and gauntlets, Frostbite and Black Marble.

- **Way back:** `remove.luau`, then `edits.luau` with BACK. Body v19 waits in `ServerStorage.BodyStagesV19_before_October`.
- **IDs:** `uploaded.json`. "Unknown Error" on three uploads was a hiccup, no warning: the same file went through the second time.
- **Found on the way, not from this body:** `VFX/PumpGlow` stays attached after a lift, switched off; Roblox then leaves that body part out of the player's white outline until a respawn.
- **Second person's check (one Play, v5088):** SHORT 13 pass, 0 fail; standing, feet, joints, sizes 0.33 to 0.95 and the pull-up fine. **Open, medium:** with both arms straight up (overhead press) the torso ends in a hard point under the arm. Small: the tank's edge is a little ragged over the upper arm at small sizes. A fix = new torso shapes and new uploads, so a new yes from the owner first.

## v5089 (27 Dec): round under the raised arm, and the North Star figure
- **Owner:** "Yes, fix and upload" (25 new body files) and "change the north star pack display character guy too".
- **Cause:** just under the shoulder the trunk was up to 1.0 wider than the arm and crumpled there; hanging arms hid it.
- **Fix:** only the torso, all 25 sizes, full and light: the hidden part under the arm is laid again as one smooth sheet that never goes further out than a planned outline. Same triangles, same print layout. The other 18 parts of every file are byte for byte the same.
- **Check (failed before, passes now):** `pitcheck.py` on the packed files, how far the trunk sticks out beside a raised arm and how sharp it turns: old files 25 of 50 pass, new files 50 of 50, limits unchanged.
- **In the place:** the 50 torsos were swapped in the set that was there (joints and attachments kept at their points); `build.luau` holds the new ids and table and makes the same set from nothing. `uploaded_v5088.json` = the ids before.
- **North Star:** `../2026-12-26 three fixes/stand.luau` was run: the stand's Mannequin wears size 24. The shop page shows the player's own body and has the new one by itself.
- **Second person's check (one Play, v5089):** SHORT 13 pass, 0 fail. Trunk beside a raised arm: old up to 0.36 out, new at most 0.05. Other parts unchanged, no new gap with arms down, stand right (joints, soles, face, clothes).
- **Open, small:** the LIGHT torsos of sizes 21 to 25 (other people, weak phones) have a blunt corner under a raised arm, 124 to 135 degrees, inside the arm's width; full 12 to 15 turn a little there too. `pitcheck.py` allows it. **Owner, 27 Dec: "Leave it".** Not seen: light bodies in real play, belts, skins.

## 28 Dec: October's back put back (body-limbs; 25 files uploaded and approved, torsos swapped; saved as v5277)
- **Owner:** "Yes, this back" (look, locked) and "Yes, upload them" (these 25 files only). Nothing in Studio before the coordinator writes "Studio is yours".
- **Files:** `C:/ObsidianOne/_upload october body/back 28 Dec/`. Only the two torsos of each size differ from the files of v5089; clothed in plain grey, no person or skin pictures in them. The 25 old ids: `uploaded_v5089.json`.
- **`swap_back.luau`** (instead of a full rebuild with `build_back.luau`): swaps the 50 torsos in the set that is in the place, with the new places, sizes and `ShoulderSize`, joints stay where they were. `test_swap.luau`: same 26 bodies as a full rebuild, 666 parts; two planted faults are caught.

**On the go:**
1. Lock line. Write down the version saved before (the way back; never v5089, it lacks all later work). Upload folder still allowed (`get_permissions`)? Uploads by the account that is signed in, creator = the group, as the last 50 files.
2. Size 1: `POST /assets/v1/assets`, Model, "Avatar shape D 01", then read the operation. Accepted: the other 24, once each. A rejection, warning or 403: stop all, no second try, no other account, tell the coordinator. "Unknown Error" without any such text: look first whether the file arrived after all, then one second try; again, or a third file with it: stop and tell. Start only after the light weight plate is accepted, checked and saved.
3. Ids into `uploaded.json` and `swap_back.luau`; run with TRY = true, then false; `../2026-12-26 three fixes/stand.luau`; `script_grep ShoulderSize` (only Y and Z were used on 26 Dec; X is up to .77 less now).
4. FreshPlayer on, a separate checker: `GymArcCheck` SHORT; bench and squat at 20 and 25, hip thrust and leg press at 25, belts at 25, the 9 skins from behind, light bodies, North Star figure. Pictures from behind at 12, 20, 25, normal camera, this PC only.
5. Test settings and FreshPlayer off, one save, version number.

**Done, 28 Dec 08:30 to 08:35 UTC:** 25 uploads, all Approved, no 403 and no warning. Two technical errors: size 1 timed out, size 18 "Unknown Error"; neither had arrived (searched the group's files by name), one second try each, both fine. New ids: `uploaded.json`; the ids of v5089: `uploaded_v5089.json`. Swap: 50 torsos, all joints meet, 1,913 things in the set, nothing but the torsos changed. North Star figure (`stand.luau`): only its `UpperTorso` changed (0.10 deeper, soles, arms and head where they were). `ShoulderSize`: today's scripts use only Y and Z (MachineClient, GymArcDoctorClient), the smaller X does nothing. Way back: v5274.
- **Saved as v5277** (09:14 UTC, FreshPlayer off, no test flags). NOT published. v5275 and v5276 are automatic Team Create saves from the two tests, with FreshPlayer ON: never publish or restore them.
- **Checked by a separate checker, two Plays:** `GymArcCheck` SHORT 16 pass, 0 fail; own body at 1, 5, 12, 20, 24, 25, light bodies, weak phone, growth 24 to 25, respawn, the 9 skins, belts (`wear`), North Star figure, squat, overhead press, row: right mesh, joints closed, clothed.
- **Corrected after the first Play:** `ShoulderSize` Z of sizes 16 to 25 (squat bar was .04 to .06 further off the back; now as before: .297 at 20, .276 at 25). In the place, `swap_back.luau` and `build_back.luau`.
- **Old faults, hardly touched by this change, not repaired:**
  - Bench at 20 / 25: body .5 / .9 out under the pad (new share .003 / .014). `MachineService` `bodyCFrame` "Lie" lifts only by `WidZBase`, but the server's torso is the plain one. Hip thrust and leg press: the same kind of fault (`upper.Size.Z / 2`).
  - Belt: its top corners go under the lats from about size 5 up (hidden share of its back 11 to 13 % before, 13 to 16 % now). Its top edge is at y 3.65, the lats start at y 3.3: `Gear.fitTarget` "waist", `hi.Y - h * 0.22`.
  - Back bag at 20 / 25: back through 9 / 24 % of it (before 0 / 49 %), `CosmeticService` near line 100.
  - Squat bar: about .3 off the back at every size (`on.Z * 0.65` in MachineClient, "Back").
- An upload that times out: `search_asset`, scope group + groupId, `"exact name"` finds a new file after 1 to 2 minutes; it has not arrived when a file sent later is already found.
- `script_grep` takes Lua patterns: write `bars%.shoulder%(`. A loop with `string.gmatch` over every script of the game hangs Studio for 5 minutes.
