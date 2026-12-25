# Frost Titan keeps his ice after a respawn: in the game, v4946 (25 Dec, vfx-lead, not published)

- **Fault, seen in a Play on v4945:** the new body arrives without its parts (root part 0.04 to 0.18 s later); the code looked once, gave up, and the ice stayed gone. 5 of 5 respawns without ice on the player.
- **Fix:** `FrostTitanClient` waits for the root part (`Patches/after Christmas/frost titan respawn/patch.luau`, applied as written). Nothing else changed.
- **Now:** five respawns each (3 reloads, 2 deaths), ice back 1.5 to 1.7 s after the new body, always one set: PC 48 parts, phone size (A06, weak phone, graphics 1) 23 parts, same as when the skin is put on. Skin taken off in the middle of a respawn: no ice. No script errors in the log.
- **Trap for the next test:** the Winter Yard statue has its own 49 ice parts, so "is there ice" says yes without the player's. Count only within 12 studs of the player.
- Not tested: a real phone, another player's respawn seen from here (same code path). The skin was put on like the shop's try-on, on this screen only, not from a save that owns it.
- Undo: swap NEW back to OLD (both texts are in patch.luau).
