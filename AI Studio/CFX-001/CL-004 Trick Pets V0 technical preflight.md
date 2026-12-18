# Trick Pets V0: technical preflight (CL-004, 18 Dec 2026)

**Verdict: GO for the smallest separate greybox, conditional on four items below.** This is a technical verdict only. GO/REVISE/NO-GO on the game idea rests on the kill tests (a)-(d) in the RESET-001 brief.

## Sources and gaps
- Read: RESET-001 Joint decision brief (Trick Pets section, kill tests), CFX-001 M2/M3 files (to reuse the harness approach).
- **Not found:** `GPT-TRICK-PETS-DESIGN-001`. Not in the vault under AI Studio. The three tricks below are my assumption until CL-002 confirms.
- Not checked: current Roblox best practices (worker has no Studio/MCP tools). Check before wiring input and animation.

## Scope (smallest greybox)
1 pet, 3 touch tricks (assumed: sit = swipe down, jump = swipe up, spin = circle), one stage, emoji reactions, in-memory only. No persistence, no store, no publishing. New separate test place; never "[GYM ARC]", never the Dock Stack/CFX place.

## Module and folder ownership (in the new place)
| Where | Contents | Owner |
|---|---|---|
| ReplicatedStorage/TrickPets/Shared | Config, TrickRecognizer (points + timestamps -> trick id, pure), LearnState (progress per trick, pure) | CL-005 writes; CL-004 reviews |
| ServerScriptService/TrickPets | Session (server-issued challenge id + time window, one attempt per challenge), Validation (sample count/size caps, rate limit, re-classify on server), ReactionService (emoji allowlist, no free text, rate limit) | CL-005 writes; CL-004 reviews |
| StarterPlayerScripts/TrickPets | Input (swipe capture; must not fight camera/thumbstick), PetView (procedural pose tweens), ReactionUI (pooled, max ~20 active), Metrics (frame times from RenderStepped delta + os.clock, reusing the CFX bins) | CL-005 writes (Studio steps: CEO) |
| Evidence | Test logs, mutation run, frame histograms | CL-006 verifies independently |

Server never trusts the client's trick id: the client sends raw samples (capped), the server classifies with the same pure module and checks the challenge window with latency tolerance.

## Asset workflow
V0 pet = primitive parts with pose tables (no rig, no Blender, no meshes). Original only. A Blender concept/rig comes after a GO, for about 4 body types, and is a CEO-supervised import. No generated-mesh or other paid-service use.

## What CL-005 can do through its guard (pure Luau, Lune, no Studio)
TrickRecognizer, LearnState, Validation and rate-limit logic, reaction allowlist, event-log hooks, plus tests on synthetic swipe traces (noise, diagonal, too slow, too short, replay, flood) and a mutation run like M2's 38/38.

## Needs CEO-supervised Studio
Create the test place, insert scripts, play-test, phone run on a named low-end phone, frame-time capture, screenshots. Until then: BLOCKED to CEO with exact steps (same as CFX M3).

## Test hooks (for the kill tests)
Timestamped events: trick taught (so "3rd trick taught voluntarily" = (a)), teach-fun rating 1-5 (b), egg-vs-choose preference card (c), "name another player's tricks" quiz (d). Frame-time histogram, remote call counts, reaction count.

## Resource constraints
Per pet at most ~30 parts, client-side tweens only; stage of at most 8 players; reactions pooled; target at least 30 FPS (33.4 ms) on the named phone, the same bins as CFX. Memory on this PC is at 87-92%, so keep test runs sequential.

## Staged estimate
| Stage | Work | Who | Time |
|---|---|---|---|
| S0 | Pure logic + tests + mutation | CL-005, review CL-004, verify CL-006 | about 1 day |
| S1 | Studio wiring in new place | CEO-supervised | about 0.5-1 day |
| S2 | Phone run + tester sessions | CEO, testers | about 0.5-1 day |
Fits the 1-2 day envelope only if Studio and the phone are available when S0 ends.

## Conditions / blockers
1. CEO-supervised Studio access for S1/S2.
2. A named low-end phone (requested in RESET-001, not yet answered).
3. **Authorization conflict:** the kill tests need pet-game testers, but this brief says no player contact. Needs an explicit CEO decision on who may test.
4. CL-002 confirms the three tricks and the design doc location.

## Risks
Swipe vs camera/thumbstick conflict on phone (main technical risk); recognizer false rejects frustrate the "teaching is fun" test, so tune thresholds on traces first. Worker recovery: status ok after restart; the `live` branch push/commit errors in the log are being retried and are not blocking.

No new infrastructure, no permission changes, no implementation started.
