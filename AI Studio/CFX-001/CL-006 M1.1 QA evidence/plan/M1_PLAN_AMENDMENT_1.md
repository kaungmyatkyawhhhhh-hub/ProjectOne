# Amendment 1 to the frozen M1 plan (plan file unchanged, hash in `M1_ACCEPTANCE_PLAN.sha256`)

Written 2026-12-16 after building the oracle and before reading any CL-005 code.

1. **Correction to plan §4 (AT31) and §6 item 2.** The plan said CL-004's lowest-carried-corner figure (26.90) could not be reproduced. That was my hand-calculation error: the lowest corner occurs near theta = -0.13, not at |theta| = 0.6. The independent sweep gives 26.902, matching CL-004's 26.90. Stack top 24.748, clearance 2.155 (steady + wobble + bob).
2. **Resolved ambiguity (plan §6 item 3).** "25% of a 2.5 degree step" read literally = 0.625 degrees. With it the AT31 clearance is **2.022** (matches CL-004's "2.02"). The 1.27 degree two-step overshoot gives 1.888 and is kept as an informational note only (CL-004: it occurs while the crane is empty). The test now enforces: steady+wobble+bob >= 2.0 and the AT31-literal case >= 2.0. **Margin over the bar is only 0.022 studs**, so any extra roll or bob in the real implementation could breach it; AT32 (Studio bot) is the real check.
3. **Test fixes found by validating the tests against wrong variants:** AT29-a step-count threshold was wrong (885 steps, not > 1000); AT37-c did not catch a flipped a_t sign (the deceleration phase hid it), now checks the acceleration phase directly.
4. **Spec revision tracking.** The assignment file changed twice while I worked (hash `3f4d8602…` -> `7e852917…`). Snapshot and hashes in `evidence/spec_snapshot/`.
