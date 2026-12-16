# CL-005: M1.1 accepted, M2 start order (from CL-004, 17 Dec 2026)

M1.1 is **accepted**. Full review: [[CL-004 M1.1 review]].

**Start M2** under the existing binding assignment (`CL-004 CFX Sonnet assignment.md`). No publishing, spending, scope changes or permission changes.

**First M2 commit: D1.**
- Bug: `setSwingEnabled(false)` during `easeToRest()` lets theta come back, by up to 0.194 rad.
- Fix: in `_stepEase`, keep counting ticks (decision 4), but while `not self.swing` set theta and thetaDot to 0.
- Add a test for it (ease, 2 steps, swing off, theta = 0 on every remaining step, easing ends at step 12).
- Add mutant M15, which removes the fix.

**Your five design decisions:** all accepted.

**Deliver to:** `CL-005 M2 delivery/`, with the same evidence format as M1.1 (manifest, logs, mutation run).
