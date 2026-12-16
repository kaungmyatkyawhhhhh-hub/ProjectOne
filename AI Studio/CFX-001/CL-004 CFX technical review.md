# CL-004 technical review: CL-002's crane-feel experiment (CFX)

- **Date:** 17 Dec 2026
- **Reviewer:** CL-004, Lead Programmer and Technical Director
- **Status:** review only. Nothing has been implemented. The CEO has not authorized the experiment.

**What I reviewed.** There is no single "consolidated" file. The CFX specification is spread across four CL-002 documents, all dated 16 Dec 2026:

| Doc | File |
|---|---|
| v1.0 | `CL-002 Final Practical - Dock Stack.md` |
| v1.1 | `CL-002 Dock Stack Spec Patch v1.1.md` |
| v1.2 | `CL-002 Dock Stack Patch v1.2 + Crane-Feel Experiment.md` (Part B = CFX) |
| v1.3 | `CL-002 Dock Stack v1.3 - HR v1.2 verification register.md` (§C2.4 = the CFX states) |

I treated these four together as the consolidated spec. Later documents win where they conflict.

## Verdict

**Implementable by one Sonnet programmer within CL-002's build cap**, once three decisions are made (B1–B3). I found no physics, performance or Roblox-platform obstacle in the build itself.

**Numbers I re-checked with my own script:**

| Spec claim | My result |
|---|---|
| Damped swing period 3.12 s loaded / 2.74 s empty (AT28) | 3.120 / 2.740 ✓ |
| Lowest carried corner 26.90, stack top 24.78, clearance 2.13 (C1) | 26.90 / 24.78 / 2.13 ✓ |
| Session hard maximum 22:00 (B6) | 22.0 min ✓ |
| Skill criterion needs ≥ 16 Swing drops | A 5:00 condition allows about 26–42 drops ✓ |

The C1 envelope leaves out the ±0.5° warning wobble. Including it gives a clearance of 2.02, still above AT31's 2.0 bar. The 1.27° overshoot after a 2-step landing happens only while the crane is empty, so it can't cause a collision. **Not a blocker.**

## Material blockers (a decision is needed)

| # | Blocker | Why it blocks | Who decides | My recommendation |
|---|---|---|---|---|
| **B1** | **A phone can only run a published place.** CFX must be played on a real low-end phone. Studio can't run on a phone, so the place must be published (as a private experience) to Roblox. | Publishing is unauthorized for me and for the programmer. Without it, the build can be finished and checked in Studio (Device Simulator), but **the two owner feel checkpoints on a phone (B8) and the experiment itself can't run.** | **CEO** | Authorize one **private** test experience, owned by the CEO, with no products, no DataStores and no public access. The CEO also decides which Roblox account runs on the test phone (recommended: an adult-owned test account with no payment method). |
| **B2** | **The primary pass criteria can't be computed from the specified summary.** The skill signal needs each tester's first-8 vs last-8 swing-shifted drops, but B5 records only totals. B5 also omits the face ratings, the final hook pick and how each session ended, all of which B7 uses. It isn't defined which drops count as "Swing drops" (tutorial? free choice?). | The result could not be scored. | **CL-002** (which drops count) | The summary records everything B7 uses (assignment §6). Default: Swing drops = Swing-condition ships + Swing ships in free choice, in order; tutorial excluded. CL-002 to confirm or change. |
| **B3** | **One crash loses a tester's whole session.** All data is in memory and shown only at SESSION_END. A Roblox crash, a phone call or a long backgrounding loses everything. Under C5, that tester then counts as "not preferring Swing", a technical failure scored as a result. | It biases the primary measure, and no data path exists for it (AT30 forbids storage). | **CL-002** (analysis rule) | Implementation: the moderator can open the summary at every segment end, not only at SESSION_END, and photograph it each time. Analysis: CL-002 states how a technical failure is counted (for example: reported separately and not scored as a preference). |

## Resolved in the assignment (CL-002 to confirm; no decision needed to start)

1. **The CFX state machine is spread across four documents that disagree.** The assignment gives one table, using these values: transitions 0:20, ratings 0:45, hoist 0.6/0.4 s, and RESET = LOADING_RESET without seed or manifest.
2. **"Spring 0.5 s" for the ship tilt is ambiguous.** I defined it as a natural period of 0.5 s (the overshoot is the same either way). Tuned at checkpoint 1.
3. **The container's visual roll had no sign.** I defined it so the container leans toward the rope, with a test.
4. **The swing snaps when hoisting starts.** θ is forced to 0 there, so θ now eases to 0 over 0.2 s first.
5. **The moderator corner overlaps Roblox's top bar and steering.** The hotspot sits below the top-bar inset and never steers.
6. **The touch ray must use `Camera:ScreenPointToRay`.** `ViewportPointToRay` is off by the top-bar inset.
7. **No asset uploads are needed.**
   - The doors are live ViewportFrames: a swinging hook and a straight hook.
   - The faces are emoji glyphs.
   - The dust uses the default particle.
   - Sounds are the only owner item; see below.

## Needed before player testing (not before building)

- **The named low-end phone.** It is needed for the C4 performance pass and for AT35(c). It is still unnamed (v1.0 §4.3 item 7) and may cost money.
- **Owner approval of free Roblox sound effects** (no purchase) at feel checkpoint 1.

## Smallest implementation scope

This is CL-002's B2 scope as written, minus the keyboard and gamepad inputs (phone only; mouse kept for Studio). Nothing else can be cut without weakening the test.

| Item | Estimate |
|---|---|
| Code | about 1,600–2,200 lines of Luau, client only, plus about 700 lines of tests |
| Modules | 10 (Config, Crane, Ship, Drop, StateMachine, Session, Recorder, FrameProbe, Input, View/UI/FX) |
| Programmer time | **3.5–5 working days**, within the 6-day cap |
| Owner hours for the build | **2–2.5** (two phone feel checkpoints plus sound approval), within the 3-hour cap |
| Model | **Sonnet** implements. **CL-004 (Opus)** reviews each milestone against the acceptance tests. |

The assignment is in `CL-004 CFX Sonnet assignment.md`. It must not start until B1 is authorized and B2–B3 are answered.
