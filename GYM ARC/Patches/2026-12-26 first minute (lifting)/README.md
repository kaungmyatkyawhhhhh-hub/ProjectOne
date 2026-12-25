---
tags: [gymarc, lifting, onboarding]
status: built offline, not in the game, never played
---
# First minute, lifting part (26 Dec 2026)

Owner: "Yes, build it". For the first update AFTER the publish. Everything here was made and tested outside Studio.
Only a player with the attribute `FirstMinute` = true gets it. For all others the lifting code was compared before and after, frame by frame: equal.

| File | What |
|---|---|
| `FirstLift.luau` | New module: rep, sound, plates, green moment, keys |
| `FirstRace.luau` | New module: Ned on the bench beside you |
| `patch.luau` | Run in Edit: `MODE` = dry, apply or undo. Puts both modules in and makes 10 small edits in MachineClient, 8 in MachineService, 2 in LiftSoul |
| `gen_patch.py` | Makes `patch.luau`; change edits there |
| `test.luau`, `run_tests.sh` | Old code fails, new code passes |

The edits were cut against MachineClient v5002 and an older MachineService and LiftSoul (24 Dec). `dry` says at once if the live text is different.

## The five points
1. **Rep:** the body moves on the first frame. 1.2 s, then 1.05, 0.93, 0.84 ... 0.6 from rep 10. The shake halfway is long in rep 1 and gone by rep 4. A bell note climbs one step per rep, louder each time. Stamina, "too heavy" and the PUMP bar can't stop it. One tap is kept.
2. **Plates:** a pair of 10s flies in at rep 4, a pair of 25s at rep 7, on top of what is on the bar. A look only, the weight number stays the server's.
3. **Green moment:** opens in the last third of a rep, closes 0.35 s after it. First one is before rep 3. A tap in it = deep hit, sparks, gold number. Any other tap = a plain rep.
4. **Keys:** Space, E, A, click and a finger (on touch, not on release) lift. Space and A no longer take you off; STOP (and B) still do.
5. **Ned:** a copy only you see, on the nearest free flat bench within 30 studs. 8 reps win. He is never more than one rep ahead and never gets past 6, so a slow child wins too.
6. **Calm screen:** on the bench only Stop stays, top right as today, on PC too (LiftSoul's own Stop has no touch-only rule; MachineHud's old one is hidden under it). Weight, stamina, fire %, Auto, plates picture, CHANGE, the timing bar and the old rep number are gone while the switch is on. The number is menus' `First.Count`.
7. **One press = one rep:** a press that arrives twice within 0.05 s (LIFT and finger-anywhere) counts once.

## Voices (no upload, no real person)
Two of our own computer-made trainer voices, already uploaded and approved (`Assets/GYM ARC - Trainer cutscene voices.md`):
- **"ONE!"** on the first rep = the end of Marcus' "Number one!" (100872413525355, from 0.4 s), with the crowd sound we already use at poses. A speech program hears "one" in it; nobody has listened to it yet.
- **Ned's laugh** = Gus' "Ha ha!" (117900411257967), a quarter higher. Onboarding plays it in the scene: `FirstLift.Say("Laugh")`.
Neither one is needed: if it doesn't load, the rest goes on. Roblox's own library only has real men laughing and no counting voice; the packs' notes list no sounds.

## Hooks for the others (onboarding decides)
| Who | What |
|---|---|
| onboarding, server | `player:SetAttribute("FirstMinute", true)`, and nil when the first minute is over. This is the only switch I read |
| onboarding, server | `MachineService.Seat(player, bench)`: on that bench, off the old one first. Answers `true`, or `false` and why: `"taken"` (a player is on it; a gym-goer steps off by himself), `"not ready"` (no living body or save yet, ask again), `"no machine"`, `"refused"` (locked). When it is taken the player keeps the machine they are on |
| onboarding, server | `MachineService.LeavePlayer(player)`: off again, exists already. `MachineService.IsFree(bench)` too |
| onboarding, client | `player:SetAttribute("FirstMinutePause", true)` while a scene changes: taps do nothing |
| onboarding, client | `FirstRace.Start(benchModel)` while the player is on that bench -> false when none is free beside it, `FirstRace.Finished.Event`. Ned leaves by himself when the player gets off or dies before the win, when the switch goes off, or 12 s after the win (until then he stands there for the coins); `FirstRace.Stop()` for sooner |
| onboarding | Keep `FirstMinute` on until the race is over. PUMP can't be used while it is on, so no step may wait for a PUMP |
| onboarding | Ned pointing and laughing before the race is a scene, not in here |
| money, server | `player:SetAttribute("FirstReps", n)` after each counted rep, and once when a player comes back. Without it the count starts at 0 again after a rejoin |
| money, server | Ned's prize: count `FirstRace.Goal` (8) reps yourself, never trust the client's event |
| auras, client | `FirstLift.Landed.Event` (n, big, bar part) at every lockout; n = 1 is the coins and burst |
| menus, client | LIFT's press calls `FirstLift.Lift()`; the green light follows the attribute `FirstMinuteGlow`. `FirstLift.BindButton` is not used |
| onboarding or menus, client | The fight bar, one line: `FirstRace.Watch(First.Race)`. It calls `First.Race(yours, his, goal)` now and after every rep, `First.Race(nil)` = away. `FirstRace.Progress` is gone |
| money, client | "+coins" per rep beside the stamina is hidden too, your coin counter replaces it |

`UIBus.TutorialRep` still fires, so the tap hint works, but the old "+EXP" and "x5!" pops come with it. Onboarding should mute them while `FirstMinute` is on.

## Checked
`run_tests.sh`: old code 17 FAILED, new code ALL OK. A second agent tried to break it and found 7 real faults (Ned moving a real player's bar, keys dead when the switch came late, Ned left behind, a heavy set that could still fail, a counter fed by our own plates, random BIG REPs, plates added twice): fixed, each with a check except the server ones, which are only checked as text. A third, fresh agent read those fixes: five held, three gaps were left (Ned's last moment on a bench that got taken, Ned after the win, a BIG REP rolled before the switch). Closed, with checks 5j to 5l; the BIG one is only checked as text. Nobody else has seen these last changes, `Seat`, or the double-press guard. 10 planted faults are caught, and so is taking the double-press guard out.

## To look at in the first Play (nothing here has been seen on a screen)
- The new plates flying in and the bar's ends after it, in graphics 1 too.
- Ned lying right on his bench, his failed last rep, and the slump.
- Listen: does "ONE!" sound clean, does the laugh fit Ned?
- Space on a real PC and the jump button on a phone.
- The rep at rep 1 and rep 10 by eye, also on squat and pull-up.
