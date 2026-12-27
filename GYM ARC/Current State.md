# GYM ARC: current state

**Live since 26 Dec 2026, about 15:00 PC clock: v5059** (the owner: "It's published"): the Christmas update + the big first growth + the new first minute, off until `FirstMinute_Share` is above 0. Before that v5026 (same day, 02:14). Never go back to v3560: new saves would break.

- **Test mode:** `FreshPlayer` is OFF in the live version and must be ON in the open place before anybody presses Play. **Never publish a version with it ON.**
- **Switches in the place:** new bodies = attribute `NewBodies` on `ReplicatedStorage.BodyStagesR15`; menu look `IconSkin`, calm phone screen `IconCalm`, lifting screen `Config/GlowUI` Switch.Lift; sending gifts is OFF until two players have tested it.
- **Next:** the owner's steps 4 to 11 of [[2026-12-26 Publish sheet, first minute]] (restart, number, phone test, share 50), then the numbers after a day, then ads. Lists: [[After Christmas list]], [[2026-12-24 Publish sheet for the owner]].
- **Limits:** players 5'0" to 6'6"; map, bodies, prices and looks: search `Decisions.md`.

## Newest changes (8 newest, `vault.sh line` keeps it short; older: [[Current State to 26 Dec 2026]])
<!-- log -->
- **28 Dec, back of the October body:** the owner wants the old October back again (middle and lower traps, V of the lats). Only the upper traps stay small, only the lower back inside the V gets repaired. A picture is being made; no body change or upload before the owner's yes.
- **28 Dec, v5210 = READY, not published:** first camera looks down at the first bench, dark phone floor on every graphics level (owner: "Yes, build both"), no NPC or trainer over 6'6", first floor arrow leads to the bench and round other machines. Separate checker: SHORT 16 of 16. Patches: 2026-12-28 first bench and phone floor, 2026-12-28 npc height cap and first arrow.
- **28 Dec, with the 60 fps rule:** the owner: keep the highest quality that doesn't bother players, at 60+ fps. Cut what nobody sees first, then far things; near things only with a before and after picture and the owner's yes. Strong devices keep full quality.
- **28 Dec, new main device:** the owner: most players have cheap phones with about 1 GB of free memory and want 60 fps. Every feature is built for that first and measured in phone mode, memory too. First aim: at most 300 thousand triangles / 200 draw calls anywhere on the lowest tier. Never write 60 fps without a real phone's card. (gym-arc-speed is on it)
- **27 Dec, v5168 = READY, not published** = v5156 + NORTH STAR, ABSOLUTE ZERO and WHITEOUT as light only (owner: "Yes, build them"), nothing solid, no floor light, also in the lift effects. The ABSOLUTE ZERO offer is built but OFF; how to start it, tests and what the owner decides: [[Patches/2026-12-27 calm auras/README]]. `FreshPlayer` OFF.
- **27 Dec, v5156 = READY, not published** = v5135 + the North Star page closes at its end + the real skateboard on SKATE + new pictures on the Pump Shop signs and every candy cane + check block `icons` (no old icon gets forgotten again). The new speech box is ON for every character (owner: "Yes, use it"), checked by block `speech`: [[Patches/2026-12-27 skate icon, old icons, speech box/README]]
- **27 Dec, v5135 = READY, not published** = v5133 + name tags never disappear, players move with their own avatar animations, trainers keep their spot, cloth on the shoulders of everyone in the white tank. Full test 23 of 25, no script errors: [[Patches/2026-12-27 trainers, tags, own animations/README]]
- **27 Dec, v5133 = READY, not published** = v5127 + the owner's enhanced icons (107) + Settings in gold line icons + candy cane inside its tile + no GO TRAIN button over windows. Hud, windows and christmas pass; open: [[Patches/2026-12-27 menu icons enhanced/README]].
