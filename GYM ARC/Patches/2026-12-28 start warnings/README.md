# Warnings at the start (28 Dec 2026, gym-arc-three-fixes) = prepared, NOT in the place
Found by reading only, no Play. The change: `patches.luau` (three small text edits).

| Warning | Cause | What a player misses |
|---|---|---|
| `[Main] EventService failed to start: EventService is not a valid member of Folder "ServerScriptService.Server"` | The timed mini-events (Boulder Drag, Farmer's Walk, Tire Flip, Atlas Stones) were removed on 16 Dec at the owner's wish (v4229). The name stayed in `Main`'s start list. | Nothing. Nothing else in the code uses it. Christmas, Advent, the Pass, boosts and live updates are other services, and each one starts by itself. |
| 17424992678, 91812183024408 `Asset type does not match` | Catalogue numbers of the tank top and the shorts, loaded in `StageBodyClient` as if they were pictures. | Nothing. The real pictures (17424992648, 97403092995181) are loaded right beside them. |
| 1176996 `not approved for the requester` | **Not found.** In no script, picture, sound, attribute, value or saved avatar in the place, so it arrives while playing. A guess: something worn by a real player's avatar that the game loads. | Unknown. |

- **Live too:** seen in v4778 (23 Dec) and v5210; the live v5059 lies between them. Inferred, the live server's own log was not read.
- **"up to 7'8"":** stood only in the text shown BEFORE the Elements update of 14 Nov opened, so nobody sees it today. Alters add no height any more, so the height is left out.
- **Archive gone:** `ServerStorage.Archive_Events16Dec` is no longer in the place. The old scripts are only in Version History, before v4229.

## Members Club
A new player who isn't in the group can't get in: the door is shut and the server puts anyone else outside within about a second. Somebody already in the group can walk in on the first visit. The door is open only on a member's own screen, so the path finder should find it there. The checker's straight line through the glass came from a player who was not a member, moved in by teleport.

## To do in one Play
1. Before: note the warnings. After the patch: none of the first two.
2. `workspace.TestGroupGift = true` (member), stand at (-100,-90): the strip must leave through the door at (-74,-68). Only if it doesn't, change `GuidePath`.
3. 1176996: list every picture, mesh and sound in the running game with that number, server and client, after the first rep.
