---
tags: [gymarc, progress, vfx]
---
# Record banner leftovers (v4694, saved, not published)
From [[2026-12-23 Verify v4678 record banner (gui-modern)]].

| Case | Before | v4694 |
|---|---|---|
| 750 LB, then 760 LB during one story line | banner showed 750 | shows 760 |
| Record while a spurt is ready, next one 7 s later, after the spurt | second one got nothing | plates and banner |
| Doctor `record` with no story line | passed | SKIPs that line |
| Doctor started just after a banner | could fail falsely | reads when the banner last showed (code only, not tested) |

Records and the story line were sent from the server, not lifted. Doctor: 10 PASS, 0 errors. `MachineClient` is at Luau's limit of 200 local variables: put new values in an existing table.

**Verified by gui-modern, 23 Dec:** all cases pass on temporary data, 0 errors. North Star's rep, critical and rep 10 effects draw with LiftFXSets gone (aura set on the client).
