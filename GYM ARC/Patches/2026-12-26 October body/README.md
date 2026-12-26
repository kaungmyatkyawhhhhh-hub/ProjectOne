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
- **Open, small:** the LIGHT torsos of sizes 21 to 25 (other people, weak phones) have a blunt corner under a raised arm, 124 to 135 degrees, inside the arm's width; full 12 to 15 turn a little there too. `pitcheck.py` allows it. A repair = new uploads, so a new yes first. Not seen: light bodies in real play, belts, skins.
