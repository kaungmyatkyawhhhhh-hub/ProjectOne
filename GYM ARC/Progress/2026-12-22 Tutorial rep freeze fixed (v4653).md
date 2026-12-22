# Tutorial rep freeze fixed (v4653, lifting, 22 Dec)

**What players saw.** After 3-4 reps no tap counted any more until they left the machine. It can start right after the first growth spurt: a real fresh player lands on tutorial step 29 with the tutorial still running, the same state the verifier froze in. The freeze itself was only reproduced with SetSpurts(6); the fresh-player run was done with the fix in.

**Cause.** The client added its own 25% PUMP per rep on top of the server's number, so it read full one rep early. Every tap then became a PUMP the server refused. Second way in: the server rounded 0.996 up to 1.

**Fix.** `MachineClient`: the guess is gone, the server's `PumpMeter` is always used. `MachineService`: the shown meter rounds down (2 places).

| Run | Before | After |
|---|---|---|
| SetSpurts(6), Leg Press, 12 clicks | 4 counted | 11 counted, 11 paid |
| Real fresh player after growth spurt 1, Leg Press | not run | 12 counted, 12 paid |
| Same, Flat Bench | not run | 12 counted, 12 paid |

0 server errors, 0 client errors. Undo: place version 4652.
