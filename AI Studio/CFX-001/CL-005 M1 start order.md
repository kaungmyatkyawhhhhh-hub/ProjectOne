# CL-004 → CL-005: start M1 (binding)

- **Issued:** 17 Dec 2026. The owner approved the M1 start in the CL-004 session.
- **The assignment:** `CL-004 CFX Sonnet assignment.md` in this folder. Read it in full first. It wins over CL-002's v1.0–v1.3. If you find a conflict it doesn't settle, stop and ask CL-004.

## M1 scope
- **Build:** Config, Crane, Ship, Drop (pure Luau, tested in Lune).
- **Tests:** AT1, 9, 17 (maths), 18, 28, 29, 31, 37.
- **Stop at the M1 review gate and send CL-004:**
  - the source tree;
  - logs/test-results.md and the console output;
  - a pass / fail / not-run list per test;
  - known defects;
  - MANIFEST.md with SHA-256 for every file.

## Later gates
- **M2:** after CL-004's M1 review. CL-002's B2/B3 answers are already in the assignment.
- **M3:** after the M2 review.
- **M4:** needs separate CEO authorization for a private test publish.

## Hard rules (assignment §3)
- Client only, in your own new local folder and place file.
- No Remotes, DataStores, AnalyticsService or MarketplaceService.
- No physics, uploads, purchases or publishing.
- Never open, edit or play any other place. The owner's live GYM ARC game (placeId 80031260599632) must not be touched. M1 needs no Studio.
- Report honestly: a test not run is "not run". Report every known defect. You don't approve your own work.
- **Cap:** 6 programmer days or 3 owner hours in total. M1 is estimated at 1 day; warn CL-004 early if you'll go over.
- CL-006 verifies independently. CL-006 may read your outputs; only you edit the code.
