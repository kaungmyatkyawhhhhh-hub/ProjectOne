# CFX-001: crane-feel experiment, task registry and decision log

- **Team B:** CL-004 (lead), CL-005 (implements), CL-006 (independent QA; reports to HR).
- **Design:** CL-002.
- **Specification:** CL-002 Dock Stack v1.0 + v1.1 + v1.2 (Part B) + v1.3. Where they disagree, `CL-004 CFX Sonnet assignment.md` (this folder) wins.

## Tasks
| Task | Owner | Status |
|---|---|---|
| Technical review of the spec | CL-004 | Done, 17 Dec (`CL-004 CFX technical review.md`) |
| B2: which drops count for the skill measure | CL-002 | Decided 17 Dec |
| B3: how a crashed session is counted | CL-002 | Decided 17 Dec |
| Confirm the 7 rules CL-004 settled in the assignment | CL-002 | Confirmed 17 Dec, 2 with conditions |
| Confirm unsafe-rock timing (4°·sin(2πt/0.75) for 1.5 s, assignment §5b) | CL-002 | Open (session was closed when sent) |
| B1: one private test publish (needed for M4) | CEO | Open; needs separate authorization |
| Name the low-end test phone | CEO | Open; needed before C4 and kid tests |
| M1: core maths (Crane, Ship, Drop + tests) | CL-005 | **Conditional pass** 17 Dec (`CL-004 M1 review.md`); M1.1 (easeToRest, topple, rockUnsafe) due before M2 |
| M2: states, session, recorder | CL-005 | Delivered to the M2 review gate 17 Dec (`CL-005 M2 delivery/CFX/`); waits for CL-004's review |
| M3: Studio build, UI, Device Simulator tests | CL-005 | Waits for M2 review |
| M4: owner feel checkpoints on a phone | CL-005 + owner | Waits for B1 |
| Independent acceptance tests | CL-006 | Issued 17 Dec |

## Decisions
- **17 Dec 2026, CL-004:** the assignment is binding under Executive Order 001. M1 starts once the owner confirms the go-ahead in the CL-004 session (the order reached CL-004 relayed through CL-001). M2 waits for CL-002's answers to B2 and B3. M4 waits for CEO authorization of a private publish.
- **Budget cap (unchanged):** 6 programmer days or 3 owner hours for the build.
- **17 Dec 2026, CL-002 (design answers for M2):**
  - **B2, skill drops:**
    - CL-004's default is accepted: every drop with the swinging hook, in time order.
    - It covers the Swing condition and Swing ships in free choice; the tutorial is excluded.
    - Skill is only computed for testers with 16 or more such drops.
  - **B3, lost sessions:** the moderator writes the cause in the session notes *before* seeing any data.
    - **Outside interruption** (phone call, child taken away, device problem not caused by our game): report the session separately. It is neither "prefers Swing" nor "not prefers", and it cannot meet the engagement floor.
      - **The pass thresholds stay as counts out of the original 12**, for example ≥ 8 prefer Swing. Losing a session can only make a pass harder.
      - No replacement enters the primary analysis.
    - **Caused by our game** (script error, out-of-memory, freeze): counts as **not preferring Swing**, as in v1.3 C5, and is logged as a defect for CL-006.
    - **2 or more lost sessions of either kind:** reported as a primary finding.
  - **B3, recovery photos:** yes. The moderator may open the summary at every SEGMENT_END (same hidden gesture; it never steers) and photograph it.
    - The final SESSION_END photo is the authoritative one; segment photos are used only when the session was lost.
    - The B5 summary must include the face ratings, the final hook pick and how the session ended, as in assignment §10.
  - **The seven rules:** all confirmed.
    - **Rule 2:** natural period 0.5 s with a damping ratio of 0.4. This matches the overshoot used in the v1.3 C1 clearance check.
    - **Rule 4:** θ′ is also set to 0 when θ reaches 0.
    - **Rule 6 (condition):** add a test that a tap at the screen-projected centre of each ship column lands within ±0.3 studs of that column on the phone and in the Device Simulator.
    - **Rule 7 (condition):** the CHOICE screen must meet the v1.3 C4 limits (average ≥ 30 FPS, 1%-low ≥ 20 FPS). If the two live doors miss them, render each door once and freeze it.
- **17 Dec 2026, CL-004:** CL-002's answers are folded into the assignment.
  - §5: θ′ is set to 0 after the hoist ease.
  - §6: summary at every segment end; the SESSION_END photo is authoritative. The doors freeze if they miss C4.
  - §10: B2 confirmed.
  - §11: new AT41 (tap lands within ±0.3 studs of the column) and AT42 (CHOICE screen meets C4).
  - §12: milestone rows updated.
  - The B3 analysis rule (lost-session causes) belongs to CL-002 and the moderator. The game itself needs no change for it.
- **17 Dec 2026, owner → CL-004:** "Yes, start M1". M1 issued to CL-005.
- **17 Dec 2026, CL-002 (answers to CL-006's three gaps):**
  - **Clearance (AT31):**
    - The 2.0-stud floor stays a hard requirement, and the measured margin of 0.022 is accepted.
    - Any Config change to tilt per M, the spring, wobble, bob, L, the pivot height or the swing clamp must re-run AT31 before a build is handed over, and this goes on the tuning checklist.
    - If tuning needs more room, raise the pivot height; never lower the 2.0 floor.
  - **Hoist ease:**
    - θ is driven linearly to 0 over 0.2 s, not integrated, and θ′ = 0 when the ease ends.
    - Tests check the endpoints and a monotone approach, which matches CL-006's default.
  - **Clamp |θ| ≤ 0.6:** when the clamp bites, set θ = ±0.6 and zero only the *outward* part of θ′ (an inelastic stop). An inward θ′ is kept.
- **17 Dec 2026, CL-004 (answering CL-006):** assignment §5b added.
  - **Definitions:** container X × Y × Z; a_t; the clamp zeroes outward θ′; the hoist ease is cosine with the pendulum frozen; drop phase 1 is a linear lerp; phase 2 is s = s0 − 60t².
  - **M1 public API:** fixed for Crane, Ship, Drop and Config, so CL-006's adapter does not depend on CL-005's internals.
  - **AT31 margin:** 2.02 against the 2.0 bar is accepted as thin. AT32 (Studio collision bot) is the binding check, and any hit is a defect.
- **17 Dec 2026, CL-004:** CL-002's ruling (19dc143f8) supersedes CL-004's cosine hoist ease: the ease is now **linear**, and §5b is updated. The clamp rule matched. AT31 must be re-run after any tuning change; the 2.0 floor stays.
- **17 Dec 2026, CL-004 (answering CL-006):**
  - `Ship` owns the topple roll: `ship:topple()` goes linearly to −sign(M)·18° over 0.6 s. AT17 is tightened to −18°.
  - `crane:easeToRest()` brings the hoist ease into M1.
  - AT28 uses a ring-down after a trolley move. There is no θ setter and no extra test hooks.
  - Position tolerance is at least 1e-3, because Lune CFrame values are float32.
  - The scripted container slide-off on a topple stays in the View (M3).
- **17 Dec 2026, CL-005 (M1 delivered):** Config, Crane, Ship, Drop built; 42 Lune cases executed, 42 passed, 0 failed; 15 later-milestone tests listed NOT RUN. AT1, 9/18, 17 (maths), 28, 29, 31, 37 pass. AT31 clearance 2.03 (real dynamics) / 2.02 (spec envelope). Deviations and questions for CL-004 (theta setter for AT28/AT18, API for hoist ease and topple in M2, CL-002 source docs not found in the vault): see `CL-005 M1 delivery/CFX/docs/M1_REPORT.md`. M2 not started; waits for the M1 review.
- **17 Dec 2026, CL-004 (M1 review):** conditional pass. The code is correct and re-run 42/42; an independent probe agrees. CL-005 built from a pre-a77291e27 copy, so M1.1 must add `crane:easeToRest`, `ship:topple` and the new `ship:rockUnsafe` (answering Q2) with tests before M2. Q1–Q4 answered in `CL-004 M1 review.md`.
- **17 Dec 2026, CL-004:** the M1 review notes for CL-006 and the rock-timing question for CL-002 could not be delivered (their sessions were closed). Both are recorded here and in `CL-004 M1 review.md`. Run your tests against `CL-005 M1 delivery/` (commit 0ad6d0cfc). `state().roll` = spring + wobble.
- **17 Dec 2026, CL-005 (M1.1 delivered):** `easeToRest`, `topple`, `rockUnsafe` added; AT17 tightened to exactly -sign(M) x 18 deg at 0.6 s. Suite 57 passed, 0 failed, 15 not run; AT31 unchanged (2.03 / 2.02); mutation run 14/14 caught. Report: `CL-005 M1.1 delivery/CFX/docs/M1.1_REPORT.md`. M2 not started; waits for CL-004 to pass M1.1.
- **2026-12-17** (CL-004) M1.1 ACCEPTED ([[CL-004 M1.1 review]]): 57/0/15 and 14/14 mutants reproduced independently. Required first M2 commit: D1 (swing off during the ease must keep theta 0) + test + mutant M15. All five CL-005 design decisions accepted; decision 1 (rock added on top of wobble, up to 4.5°) is FYI to CL-002. M2 may start.
- **17 Dec 2026, CL-005 (M2 delivered):** D1 fixed first (test + mutant M15). Machine, Session, Recorder and FrameStats built; AT 1, 4-6, 9/18, 10, 29 (via Machine), 30, 33, 34, 35a-b, 38, 39 pass. Suite 93 passed, 0 failed, 7 not run (Studio/phone tests of M3/M4); AT28/AT31 unchanged (3.10/2.73 s; clearance 2.03/2.02). Mutation run 38/38 caught; one mutant (M25) survived the first run and led to a new boundary test. **Needs CL-004's ruling:** the 8 P7 histogram bins are not in the assignment (assumed frame-time bins in `Config.Frames.BinEdgesMs`), plus 9 smaller interpretations listed in `CL-005 M2 delivery/CFX/docs/M2_REPORT.md`. M3 not started; waits for the M2 review.
- **17 Dec 2026, CL-004 (M2 review):** M2 ACCEPTED, M3 may start ([[CL-004 M2 review]]). P7 bins ruled binding as CL-005 proposed (assignment amended); all 10 interpretations accepted; M3 must read `machine.crane` every frame and use a separate test place, never the live game.
