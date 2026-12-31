# GYM ARC: how the code is built

Up: [[00 GYM ARC Home]] | Work log: [[2026-12-31 Code clean-up]]

**Before you write a helper, look in Lib. After you change scripts, run ArchCheck** (Edit mode, 2 s, no Play):
`local c = game.ServerStorage.Tools.ArchCheck:Clone() c.Parent = game.ServerStorage.Tools print(require(c).Go()) c:Destroy()`

## Layers (each may only use the ones above it)
1. `Shared.Config`: numbers and lists.
2. `Shared.Lib`: small helpers that know nothing about gyms.
3. `Shared.*` (UI, VFX, body): parts used by several scripts.
4. `ServerScriptService.Server`: services. `Main` starts them, in the order of its one `SERVICES` list, through `Server.Lib.ServiceLoader`. A new service = a module with `Start()` + one name in that list.
5. `StarterPlayerScripts`: client scripts. Client and server meet only through Remotes and attributes.

## Lib
| Module | Use it for |
|---|---|
| `Lib.Tween.Play(thing, props, time, style?, direction?)` | start a tween |
| `Lib.Ease.Smooth(x)` | slow start and end, 0 to 1 |
| `Lib.CharState` `.Pose / .Posing / .NpcFree` | is he posing, lifting, wrestling. Never compare `Pose` with nil: it is `""` after a pose |
| `Lib.Prefs.ReducedMotion()` | the player's calm setting |
| `Lib.BodyRay` `.Box / .MachineModels` | rays against boxes, all machines |
| `Lib.FitText` `.Height / .Fit` | text that fits its box |
| `Lib.New(class, props, children)` | make an instance |
| `Lib.Friends.Is(userId)` | client: is this my friend |
| `Server.Lib.PlayerEvents.Send(player, kind, info)` | tell one player something |
| `Server.Lib.CoinBoost(player)` | the player's coin boost |

## What ArchCheck stops
Second copies called `Round2`, modules nobody uses, copied helpers, client code reaching into the server, broken require paths, `Pose` compared with nil. Two numbers may only go DOWN: scripts with a loop every frame (195) and scripts over 1,500 lines (14). When you lower one, lower its limit in `ArchCheck.LIMITS`.

## Still weak (not touched on 31 Dec), in the order to fix
1. `MachineClient` (5,760 lines, at Luau's limit of 200 locals): split into camera, bar, reps, machine families. One family per update, each with `reps` + `machines`.
2. `UIBus`: 38 scripts write to one shared table. Give each value one owner.
3. Services that need each other both ways: Offer, Monetization and Limited with PassSocial; Action with Cosmetic; Analytics with PlayerData; GymGoer with Machine. Fix: the lower one fires a signal, the upper one listens.
4. `StoreClient` (4,378): one module per shop page.
5. `PlayerData` (2,581): money and saves. Last, alone, with the old-save check.
Do one when you already work in that area. No big rewrite: players see none of it.
