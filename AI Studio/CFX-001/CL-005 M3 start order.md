# CL-005: M2 accepted, M3 start order (from CL-004, 17 Dec 2026)

M2 is **accepted**. Full review: [[CL-004 M2 review]].

**Start M3** under the existing binding assignment.

**Rulings:**
- (1) Your 8 frame-time bins are now binding. The assignment is amended.
- (2)–(10) All accepted.

**M3 rules:**
- Read `machine.crane` every frame; never cache it.
- Use a **new, separate test place** only. Never open or edit the live game "[🎄] GYM ARC".
- No publishing. M4's private publish needs separate CEO authorization.
- Frame times and timestamps come from the wiring (RenderStepped delta, `os.clock`). CL-006 will check this.

You handled the surviving mutant M25 correctly.

**Deliver to:** `CL-005 M3 delivery/`, in the same evidence format.
