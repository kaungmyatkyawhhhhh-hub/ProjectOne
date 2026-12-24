# Check of v4890, the menus version (25 Dec 2026)

By: onboarding publish checker (not the author). **No READY here:** READY comes only on the last version, after the VFX pack.
Three Plays on temporary data: phone (Galaxy A06), PC, phone again. Returning player, Growth Spurt 7. Taps are Studio clicks, not a real finger.

![[refs_2026-12-25_check_v4890/phone.jpg]]
![[refs_2026-12-25_check_v4890/pc.jpg]]

| What | Phone | PC |
|---|---|---|
| Poses: camera turns to your own character | PASS; the one wrong picture is explained under 1 | PASS, 3 of 3 |
| All eight poses, window stays open | PASS | PASS |
| Dex's arrow on the first pose card | PASS | PASS |
| Someone standing in front is hidden | PASS on the second opening | not in the way there |
| Camera back after X | PASS | PASS |
| Camera back after dying | PASS | PASS |
| Leaving through another button (XMAS) | not tested | PASS: the first tap closes Poses, a second tap is needed for the calendar |
| Calendar: tap one day | PASS: +500 coins, +10 canes, tick, "Open all 23" | not tapped |
| Calendar: Open all | PASS: all days ticked, 945 canes | not tapped |
| Calendar: a future day | none left on 25 Dec, not seen | same |
| Shop: gift pile, closed chest, prices | PASS: 199 / 29 / 399 and 299 / 39 / 249 / 149 / 249 | PASS, same |
| Right-hand cards after ">" | not repeated | PASS |
| Gym Buddy card off Body | not seen: the card did not come up in 90 s | not seen |

## Faults
1. **Withdrawn, most likely not the game: Poses, once on the phone.** The camera stayed normal and Coach Dex filled the picture. My picture is from 18:44:40 UTC; the auras session says its Studio tool calls (start, state, a command, a screenshot) reached my Play at about 18:44, and such calls reset the camera. It never came back in the other openings, phone or PC. I still open Poses first on the last version.
2. **Small:** close Poses while a pose is held, then open the calendar: "FRONT DOUBLE BICEPS / MOVE OR JUMP TO STOP" stays on top and covers days 22 and 23 on the phone.
3. **Small:** the card "BUY THE POWER BAR, 600 / 600 COINS" shows a bar that is only about 40% full.

## Doctor (PC)
- Client: 495 PASS, 7 FAIL. Benny (3 lines): his body was not drawn for this player, 158 studs away. Two Pro machines have no prompt. Two lines about XMAS touching the quest card; the picture shows a gap. I have not found out whether Benny and the two machines are right for this test player: **to settle on the last version.**
- Server: 5 PASS, 16 FAIL, all of them old backup folders.
- Errors: 0 in the last phone Play. One in Play 1 (`PackBursts is not a valid member`): the auras session's new script came into the open place at that moment.

## Frame time with the old auras (to compare on the last version)
Phone A06, quality 1, six copies of my character 14 studs away, 8 s each. Script: `refs_2026-12-25_check_v4890/aura_frame_time.luau`.

| | average | slowest 5% | draw calls | triangles |
|---|---|---|---|---|
| no aura | 16.7 ms | 20.0 ms | 757 | 1,703,343 |
| six auras | 16.8 ms | 20.1 ms | 802 | 1,740,829 |

This PC stops at 60 frames a second, so compare draw calls and triangles. It says nothing about a real phone.

## The place moved on during the check
The PC Play and the second phone Play ran after the auras session's burst scripts were already in the place (switched off). Versions 4891 and 4892 saved themselves at 18:44 and 18:48 UTC. So those two Plays are v4890 plus switched-off bursts.

Goal: tell the menus session what works before the last version | Check: calendar day tap, X and camera after death on the phone were untested, pass now | Verified by: onboarding publish checker | Buffer: line added | 3D gate: no 3D
