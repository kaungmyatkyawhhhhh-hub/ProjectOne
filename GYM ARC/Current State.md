# GYM ARC: current state

**Live since 26 Dec 2026, about 15:00 PC clock: v5059** (the owner: "It's published"): the Christmas update + the big first growth + the new first minute, off until `FirstMinute_Share` is above 0. Before that v5026 (same day, 02:14). Never go back to v3560: new saves would break.

- **Test mode:** `FreshPlayer` is OFF in the live version and must be ON in the open place before anybody presses Play. **Never publish a version with it ON.**
- **Switches in the place:** new bodies = attribute `NewBodies` on `ReplicatedStorage.BodyStagesR15`; menu look `IconSkin`, calm phone screen `IconCalm`, lifting screen `Config/GlowUI` Switch.Lift; sending gifts is OFF until two players have tested it.
- **Next:** the owner's steps 4 to 11 of [[2026-12-26 Publish sheet, first minute]] (restart, number, phone test, share 50), then the numbers after a day, then ads. Lists: [[After Christmas list]], [[2026-12-24 Publish sheet for the owner]].
- **Limits:** players 5'0" to 6'6"; map, bodies, prices and looks: search `Decisions.md`.

## Newest changes (8 newest, `vault.sh line` keeps it short; older: [[Current State to 26 Dec 2026]])
<!-- log -->
- **28 Dec, back approved:** the owner said "Yes, this back" to the restored October back (waist, front, arms as in the game). Final files are being made offline. Not in the game; uploading needs the owner's own yes and uploads are stopped for now.
- **28 Dec, skins (owner):** only Robux, limited and exclusive skins: Inferno, Frostbite, Black Marble, Patina, Rose Gold, Zombie, Gingerbread, Frost Titan, Olympian. The 25 old Body Alter looks are hidden and can't be worn; saved data stays. gym-arc-older-look does it before the save of the Items window.
- **28 Dec, owner: "fix everything fps related because most people play on 1-2gb phones":** go for the whole speed list (gym-arc-speed, next in Studio after the Items window). Unseen savings without asking; visible ones only with one before/after picture and a yes. Main device: 3 GB Android with about 1 GB free; 2 GB phones must not crash.
- **28 Dec, live numbers (v5060, Creator Hub > Performance, split by Memory group):** phone and tablet crashes went from 1-4 % (21-25 Dec) to about 19 % (26 Dec) and 28 % (27 Dec, day not complete), in v5060 AND older versions, cause unknown, few players. Phones under 2 GB crash in 33-81 % of visits all week. Slowest tenth: 44 fps. Order now: crashes, memory, fps. The owner wants the game to report fps without names (Roblox analytics only).
- **28 Dec, back of the October body:** the owner wants the old October back again (middle and lower traps, V of the lats). Only the upper traps stay small, only the lower back inside the V gets repaired. A picture is being made; no body change or upload before the owner's yes.
- **28 Dec, v5210 = READY, not published:** first camera looks down at the first bench, dark phone floor on every graphics level (owner: "Yes, build both"), no NPC or trainer over 6'6", first floor arrow leads to the bench and round other machines. Separate checker: SHORT 16 of 16. Patches: 2026-12-28 first bench and phone floor, 2026-12-28 npc height cap and first arrow.
- **28 Dec, with the 60 fps rule:** the owner: keep the highest quality that doesn't bother players, at 60+ fps. Cut what nobody sees first, then far things; near things only with a before and after picture and the owner's yes. Strong devices keep full quality.
- **28 Dec, new main device:** the owner: most players have cheap phones with about 1 GB of free memory and want 60 fps. Every feature is built for that first and measured in phone mode, memory too. First aim: at most 300 thousand triangles / 200 draw calls anywhere on the lowest tier. Never write 60 fps without a real phone's card. (gym-arc-speed is on it)
