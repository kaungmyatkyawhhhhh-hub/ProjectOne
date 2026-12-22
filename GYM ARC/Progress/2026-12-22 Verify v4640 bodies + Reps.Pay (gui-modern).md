# Verify: Reps.Pay, v4637 rep fix, v4640 bodies, test flags (gui-modern, 22 Dec 2026)

Two Plays on temp data, on the place at v4648 (bodies v4640, lifting v4644, VFX v4648). Saved v4650 (Doctor modules only), not published. Pictures: `GYM ARC/Progress/2026-12-22 v4640 verify/`.

| Check | Result | Evidence |
|---|---|---|
| Reps.Pay with HoldStaminaRegen removed (running server only, never saved) | FAIL, as it must | Screen counted 12, server paid 0, EXP 1217.87 -> 1217.87, 12 errors at `MachineService:983` |
| Reps.Pay, lifting's v4637 fix: Flat Bench | PASS | 12 counted, 12 paid, EXP and Mid Chest up, 0 errors |
| Same: Biceps Curl | PASS | 11 / 11, 0 errors |
| Same: Leg Press (old save) | PASS | 11 / 11, 0 errors |
| **Reps freeze during the tutorial (Leg Press)** | **FAIL, new bug** | After 3-4 reps no tap counts until you leave the machine. Seen twice |
| Server script error during a Doctor run | FAIL line works | Planted error is a FAIL in the server and client halves; 0 errors otherwise |
| Place.TestFlags in Edit | Works | FreshPlayer on = FAIL, cleared = PASS, planted TestDragon = FAIL |
| Bodies / clothes / npcstage | PASS once steady | Fresh 134 PASS, old save 145 PASS twice, spurt 25: 105 PASS; 0 FAIL |
| Old save (4 spurts, all muscles, save version 0) | PASS | Migrated to 6 spurts, whole body 2 s and 4 s after PLAY |
| Growth spurts 0 to 25 | PASS | No freeze: worst frame 131 ms (88 ms in the first walk). Each spurt wears its own body, on after 0.6-3.5 s (GS12 took more than 5 s once, 0.6 s on the repeat) |
| **Trainer after PLAY, fresh** | **FAIL, still there** | MoneyCoach is the plain stock body for about 11-12 s after PLAY (31.9 s to 43-44 s); on the old save about 1.4 s |
| Trainer without legs, old save | Not seen again | Mesh downloads watched for 14 parts per body |
| Leg press hands (lifting, v4644) | PASS | Gap 0.00 at GS6 and GS25 (was 1.43 and 2.07) |

## The reps freeze
- While the tutorial is running (`UIBus.TutorialRunning()`), the server adds 25% PUMP per rep and `MachineClient:4092` adds another 25% on the client at lockout. `:3561` corrects the client only when the server's number changes by more than 0.2.
- So the client reaches 100% when the server has 0.75 or 0.99. `tryPump()` (`:3550`) then swallows every tap, the server refuses the Pump request, and nothing resets the client's meter.
- Seen with Growth Spurts 6 set by the test tool and tutorial step 29. During the first-growth lesson the pump is off, so the first bench is safe. Whether a real new player trains on a machine at such a step was not walked through.

## FreshPlayer
- `PlayerData:287` reads it as `IS_STUDIO and (...)`: no effect on live servers. The other places that read it are Studio-only too. The publish gate is in the launch plan.
- After a publish it must go back on, or the next Studio Play writes the real save.

## Seen on the way
- 15 `*_Before*` backup folders are in the place (BACKUP FAIL), one of them `StaminaRegen_Before18Dec`: the old PlayerData copy the lost function matched. 150,100 instances (warn over 120,000).
- Not tested: phone, FPS on a phone, a natural walk through the tutorial.
