# Assignment: build the Dock Stack crane-feel experiment (CFX)

- **For:** one Sonnet programmer.
- **Reviewer:** CL-004 (Lead Programmer).
- **Spec owner:** CL-002 (Lead Game Designer).

> **ISSUED 17 Dec 2026 under Executive Order 001** (the CEO-authorized CFX-001). This assignment is binding. Assignee: **CL-005**. Independent verification: **CL-006**.
>
> **Start gates:**
> - **M1:** start now.
> - **M2:** CL-002 answered B2 and B3 on 17 Dec (decision log), and they are folded into §5, §6, §10 and §11. M2 starts after the M1 review passes.
> - **M3:** after the M2 review passes.
> - **M4 (phone feel checkpoints):** needs **separate CEO authorization for one private test publish** (review B1). Nothing may be published before that, privately or publicly.
>
> Each milestone ends at a CL-004 review gate.

## 1. Goal

Build a tiny single-player Roblox place that tests one thing: **is steering a swinging crane fun on a phone, compared with a rigid hook?**

The same game runs with `SwingEnabled = true` and `false`. Everything else is identical.

**Out of scope (do not build):**
- ports and colors;
- route bar, manifest strip, voyage report and restows;
- generator and solver;
- automation (Variants B and C);
- saving, analytics, purchases and networking;
- backdrop, water texture, splash particles;
- keyboard and gamepad controls.

## 2. Sources and precedence

The design comes from CL-002's documents: v1.0, then patches v1.1, v1.2 (Part B = CFX) and v1.3 (§C1–C5).

- **This assignment wins over all of them.** After that, a later document wins over an earlier one.
- If you find a conflict this assignment doesn't settle, **stop and ask CL-004**. Do not guess.

## 3. Hard rules

1. Client only: LocalScripts and ModuleScripts. No RemoteEvents or RemoteFunctions. No DataStoreService, AnalyticsService, MarketplaceService, HttpService, TeleportService or MessagingService (AT30).
2. No physics. Every part is Anchored, with `CanCollide = false`. Motion comes only from CFrame updates. No constraints, no Humanoids. `Players.CharacterAutoLoads = false`.
3. No asset uploads and no purchases. Sounds come only from the owner-approved list of free Roblox sound effects. Leave a `Config.Sounds` table of IDs, empty until the owner fills it in.
4. Never publish. Never open, edit or play any other place. Work only in the local place file your build script makes.
5. Every number lives in `Config`. Code never hard-codes a tunable value.
6. Report honestly: a test you did not run is "not run", never "pass". Report every defect you know about. You do not approve your own work.

## 4. Files

```
CFX/
  build/build_place.luau      Lune script: compiles every source, writes build/CFX.rbxl (never published)
  src/shared/Config.luau
  src/client/Core/            pure logic; no Instances; runs in Lune with injected clock/input
    Crane.luau     trolley + pendulum, fixed step
    Ship.luau      M, tilt spring, bob, ShipCF, SlotCF, targeting
    Drop.luau      two-phase drop path
    Machine.luau   ship-loop states (§7)
    Session.luau   segments, clocks, cutoff, outcomes (§8)
    Recorder.luau  everything the summary shows (§10)
    FrameStats.luau C4 maths
  src/client/Main.client.luau   wiring: RenderStepped -> fixed steps -> view
  src/client/View/   World, CameraRig, InputRouter, Hud, Fx
  tests/             Lune tests (run.luau runs all, writes logs/test-results.md)
```

Use Lune 0.10.x. `@lune/roblox` provides CFrame and Vector3, so Ship and Drop can be tested outside Studio.

## 5. Constants (`Config`)

**Axes (v1.1 P1)**
- World +X = screen right. +Y = up. The camera is at +Z, looking toward −Z.
- The player-facing side of every object is `NormalId.Back`.
- Units are studs and seconds.

| Group | Values |
|---|---|
| Container | 6 × 4 × 5 studs, color #2E86DE, no decals. Ships: tutorial N = 4, then N = 8 |
| Grid | 5 columns × 4 tiers. Ship-local column x = 0, 6.5, 13, 19.5, 26. Tier y = 8 + 4(k−1). Column weights d = −2, −1, 0, +1, +2 |
| Hull | 37 × 9 × 7. Local X −5.5 … 31.5, Y −3 … 6. Tilt pivot at local (13, 3, 0). Ship origin O = (0, 0, 0) |
| Quay | 16 × 9 × 12. X −24 … −8, Y −3 … 6. Pickup = container center at (−14, 8, 0) |
| Gantry (C1) | Rail Y = 41, X −22 … 38. Legs at X −22 and X 38. Trolley 4 × 2 × 6, pivot Y = 40, travel clamped to X ∈ [−14, 28] |
| Rope | Spreader 6.4 × 0.6 × 5.2. Two Beams. L = 11 loaded (pivot → container center), 8.7 empty (pivot → spreader center) |
| Water | Part 400 × 1 × 400 at Y = 0, transparency 0.15, color #2A6F97, no texture. Default sky. No Atmosphere |
| Camera (C1) | Scriptable, vertical FOV 40°. `CFrame.lookAt((5, 21.5, D), (5, 18.5, 0))`, D = max(50, 31 / (tan 20° × aspect)), recomputed when the viewport changes |
| Landing shake | Y offset 0.12·sin(2π·25t) for 0.12 s |
| Trolley | Fixed step 1/60 s with an accumulator (at most 0.25 s of backlog). v_max = 12, a = 20. Decelerate when the remaining distance ≤ v²/(2a) + 0.01. Snap when the distance < 0.05 and \|v\| < 0.5. Record a_t each step |
| Pendulum | θ″ = −(g/L)·sin θ − (a_t/L)·cos θ − c·θ′, with g = 50, c = 1.4. Semi-implicit Euler. Clamp \|θ\| ≤ 0.6. Container center = (x + L·sin θ, 40 − L·cos θ, 0) |
| Container roll | **`CFrame.Angles(0, 0, θ/2)`**, so the container leans toward the rope (CCW on screen for θ > 0). Test AT37 |
| Swing switch | `SwingEnabled = false`: θ = θ′ = 0 every step. Trolley motion is identical |
| Length switch | L = 8.7 at detach, 11 at attach. Carry θ and θ′ over unchanged |
| Hoist | Before a hoist, ease θ → 0 over 0.2 s (curve in §5b). Then down 0.6 s and up 0.4 s (container center 29 ↔ 8) |
| Targeting (P3) | gx = containerWorldX − O.X. col = floor((gx + 3.25) / 6.5) + 1. Valid only for 1–5 (tilt-independent) |
| Slot | `SlotCF(col, tier) = ShipCF * CFrame.new(6.5(col−1), 8 + 4(tier−1), 0)`, read live every frame |
| Ship pose (P2) | `ShipCF = CFrame.new(O) * CFrame.new(13,3,0) * CFrame.Angles(0,0,roll) * CFrame.new(-13,-3,0) * CFrame.new(0,bobY,0)` |
| Tilt | Target roll = −rad(2.5·M). Spring with **natural period 0.5 s**, damping ratio 0.4. Bob ±0.15 at 0.25 Hz. Warning wobble ±0.5° at 1 Hz when \|M\| is 3–4 |
| Balance | M = Σ d(col), recomputed on landing. \|M\| ≥ 5 → topple. All placed and \|M\| ≥ 3 → unsafe |
| Topple | Roll to −sign(M)·18° over 0.6 s. Tier-3/4 containers on the low side slide off (scripted tween). Fail panel after 1.5 s |
| Unsafe | Two short horns, ship rocks ±4° twice, then the fail panel |
| Sail / new ship | Ship moves +X out over 2.0 s, the camera follows +20 (Quad Out). The new ship slides in from +60 over 2.0 s; the camera returns over 0.8 s |

**Drop (v1.3 C1). Lock `col` and `tier = height[col] + 1` at DROP.**
1. **Phase 1 (0.15 s, constant world Y):** move to `SlotCF * CFrame.new(0, s0, 0)`, where s0 = (containerY − SlotCF.Y) / cos(roll), and rotate to the slot orientation.
2. **Phase 2:** move to `SlotCF * CFrame.new(0, s, 0)`, with s going from s0 to 0 over T = √(2·s0 / 120), re-reading SlotCF every frame.
3. **Landing:** at the end, snap exactly to the live SlotCF and parent the container to the ship model (WorldPivot = O). From then on the ship moves only via `PivotTo`.
4. **Refused drop:** a drop off the grid, or into a full column, is refused. Play the buzz, flash the ghost red twice, and the container stays hooked.
5. **Ghost:** a 0.7-transparency box at the live SlotCF of the target column. White when the drop is allowed, red when the column is full, hidden when not over the grid.

## 5b. Exact definitions and M1 module API (CL-004, 17 Dec, answering CL-006)

**Definitions (binding):**
- **Container size** 6 × 4 × 5 is X × Y × Z (4 studs tall).
- **a_t** = (v_new − v_old) / dt of the trolley's world-X velocity, each fixed step (dt = 1/60), the snap step included.
- **Pendulum clamp:** if |θ| > 0.6 after a step, set θ = sign(θ)·0.6. If θ′ points outward (θ·θ′ > 0), set θ′ = 0 (an inelastic stop; CL-002 agrees).
- **Hoist ease (0.2 s, CL-002 design ruling):** the pendulum is frozen.
  - θ(t) = θ0 · (1 − t/0.2), linear.
  - θ′ = −θ0/0.2 during the ease.
  - At the end, θ = θ′ = 0 exactly.
- **Drop phase 1 (0.15 s):** `CF = startCF:Lerp(target, t/0.15)` (linear), where target = `SlotCF * CFrame.new(0, s0, 0)`, sampled live.
- **Drop phase 2:** s(t) = s0 − 60t², i.e. s0·(1 − (t/T)²), clamped to ≥ 0, with T = √(2·s0/120). SlotCF is re-read every frame.

**M1 public API (implement exactly these; anything else stays private).** All of it is pure Luau: no Instances, no wait(). Steps are fixed 1/60 s.

```
Config                                   -- plain table, every §5 value

Crane.new(config) -> crane               -- trolley at x = -14, v = 0, theta = thetaDot = 0, L = config.L_loaded
crane:setTarget(x: number)               -- clamped to [-14, 28]
crane:setLength(L: number)               -- carries theta/thetaDot over unchanged
crane:setSwingEnabled(on: boolean)
crane:step()                             -- one fixed step
crane:state() -> { x, v, a_t, theta, thetaDot, L }
crane:containerCFrame() -> CFrame        -- centre (x + L sin th, 40 - L cos th, 0), roll th/2
crane:easeToRest()                       -- starts the 0.2 s linear hoist ease; step() advances it; state().easing is true until theta = thetaDot = 0

Ship.new(config, origin: Vector3) -> ship
ship:addLanding(col: number) -> M        -- recomputes M, sets a new roll target
ship:reset()                             -- M = 0, roll = 0
ship:topple()                            -- roll goes linearly from its current value to -sign(M)*18 deg over 0.6 s, then holds; spring off until reset()
ship:rockUnsafe()                        -- adds 4 deg * sin(2 pi t / 0.75) to the spring roll for 1.5 s (two rocks), then 0; state().rocking true meanwhile
ship:step()                              -- spring + bob + wobble, one fixed step
ship:state() -> { M, roll, rollVel, bobY, t }
ship:shipCF() -> CFrame
ship:slotCF(col, tier) -> CFrame
Ship.targetColumn(gx: number) -> number? -- nil when off the grid

Drop.new(startCF: CFrame, col, tier, ship) -> drop
drop:step() -> (CFrame, done: boolean)   -- reads ship:slotCF live
```

Tests may set the time and phase fields through `config` (for example the bob phase). Expose no other test hooks.

**Tolerances:** Lune CFrame positions are float32. Position assertions use a tolerance of at least 1e-3 studs (AT18 uses 0.01).

## 6. Screen and input

**Layout:** landscape (`ScreenOrientation = LandscapeSensor`). All GUI uses `ScreenInsets = CoreUISafeInsets`. Disable chat and the player list.

| Element | Spec |
|---|---|
| DROP | Bottom-right square, side = 22% of screen height, inset by 3% of width. 40% opacity outside CARRYING |
| Containers left | A row of N small squares above the ship. Filled = still to place |
| Fail panel | One Retry icon |
| Next ship | One icon after SAIL |
| Doors (CHOICE) | Two ViewportFrames showing the real crane model looping: one swinging, one rigid. The Swing door's side comes from MOD_SETUP. **If CHOICE misses the C4 limits (AT42), render each door once and freeze it** |
| Faces | 5 emoji faces 😞🙁😐🙂😀 per question. The question is shown as an icon (fun = 😀, crane easy = crane icon, want more = ↻). 0:45 for all three questions; an unanswered question is recorded as *missing* |
| Final question | The two doors again, "which hook?". 0:30; unanswered = missing |
| Moderator setup | Tester code T01–T12 (− / + buttons), order (Swing first / Rigid first), Swing door side (left / right), START |

**Input rules (v1.3 C2.1, CFX subset).** Input outside its listed state is ignored.

| Input | Allowed only in |
|---|---|
| Steer, DROP | CARRYING |
| Retry | FAIL_PANEL |
| Next ship | AWAIT_NEXT |
| Door pick | CHOICE |
| Faces / final pick | QUESTIONNAIRE / FINAL_QUESTION |
| Setup fields, START | MOD_SETUP |
| **Moderator end-session:** two fingers held 3 s inside the hotspot | every state |
| **Moderator summary:** three fingers held 2 s anywhere | TRANSITION, QUESTIONNAIRE, FINAL_QUESTION, SESSION_END. The SESSION_END photo is authoritative; segment-end photos are used only for lost sessions (CL-002, B3) |

**Steering**
- A touch that starts on an interactive button doesn't steer. Display-only GUI has `Active = false` and `Interactable = false`, so a touch starting on it does steer (AT27).
- While the steer touch is held, the target = the world X where `Camera:ScreenPointToRay(touch.Position)` meets the plane Z = 0, clamped to [−14, 28]. **Do not use ViewportPointToRay**: it is off by the top-bar inset.
- The target stays where it was when the touch is released.
- The mouse steers in Studio.

**Hotspot:** the top-left 12% × 20% of the screen, **below** the top-bar inset. Touches there never steer (AT40).

## 7. Ship-loop states

One ship = one challenge record `{mode, n, outcome = nil, reason, attempts, drops…}`.

| State | Entry actions | Exit → |
|---|---|---|
| NEW_SHIP | **Guard:** segment clock < limit, otherwise → SEGMENT_END. Create the record, M = 0, attempt = 1. Ship slides in | GRABBING |
| GRABBING | Trolley to −14 (crane model, empty L), ease θ to 0, hoist down, attach, hoist up | CARRYING |
| CARRYING | DROP enabled; ghost shown | DROPPING (valid DROP) · stays (refused DROP) |
| DROPPING | §5 drop | SETTLE |
| SETTLE (0.15 s) | Clang + clunk + shake + dust; update M; record the drop | TOPPLE (\|M\| ≥ 5) · DEPART_CHECK (placed = N) · GRABBING |
| DEPART_CHECK | — | UNSAFE (\|M\| ≥ 3) · SAIL |
| TOPPLE / UNSAFE | Fail animation; count the fail | FAIL_PANEL |
| FAIL_PANEL | Retry icon | RESET (Retry) |
| RESET | Destroy placed containers; M = 0; roll = 0; placed = 0; trolley at −14 with v = 0, θ = θ′ = 0; attempt + 1 | GRABBING |
| SAIL (2 s) | **`setOutcome(completed)` on entry**, then the animation | AWAIT_NEXT |
| AWAIT_NEXT | Next-ship icon | NEW_SHIP (tutorial, conditions) · CHOICE (free choice) |

## 8. Session (segments, clocks, outcomes)

| # | Segment | Mode | Play limit | Grace | Then |
|---|---|---|---|---|---|
| 0 | Tutorial, 1 ship, N = 4 | Swing | 2:00 | none | TRANSITION |
| 1 | Condition 1, N = 8 | from the setup order | 5:00 | 1:00 | QUESTIONNAIRE (0:45) → TRANSITION |
| 2 | Condition 2, N = 8 | the other mode | 5:00 | 1:00 | QUESTIONNAIRE (0:45) → TRANSITION |
| 3 | Free choice, N = 8; CHOICE before every ship | door pick | 4:00 (door time counts) | 1:00 | FINAL_QUESTION (0:30) → SESSION_END |

**Clocks and transitions**
- Each TRANSITION is a 0:20 "get ready" screen. There are 3 of them, after segments 0, 1 and 2.
- The play clock runs from SEGMENT_START until SEGMENT_END, fail panels included, and pauses for no other reason.
- The **hard maximum is 22:00** (AT39).
- CHOICE has a guard: if the clock is at or past the limit → SEGMENT_END.

**Cutoff**
- Cutoff happens when the clock reaches limit + grace, or reaches the limit in the tutorial.
- On cutoff, any running animation stops, `setOutcome(abandoned, "cutoff")` is applied, and the session goes to SEGMENT_END.
- A ship that is already completed stays completed: `setOutcome` is write-once (v1.3 C3).

**Moderator end-session** works from any state. It applies `setOutcome(abandoned, "moderatorEnd")` to the current ship if it has no outcome, then goes to SESSION_END.

**At SESSION_END:** every record without an outcome gets `abandoned / sessionEnd`. Every record must have exactly one outcome.

## 9. Feel FX (no uploads)

Sounds, each with an ID in `Config.Sounds`:
- crane motor loop, pitch 0.8 + 0.4·|v|/v_max;
- rope creak when |θ| > 8°;
- landing clang;
- lock clunk;
- refusal buzz;
- hull creak at warning;
- horn.

Visual FX:
- an amber waterline glow on the low side at warning;
- a dust puff of 4 particles using the default ParticleEmitter texture;
- the landing shake.

## 10. Recorder and summary (in memory only, nothing leaves the device)

The summary is one scrolling panel the moderator photographs. It shows:

- **Session:** tester code, order, Swing door side, end reason (completed / moderatorEnd), last segment reached, total time, focus-loss count and total suspended seconds.
- **Per mode (Swing / Rigid), plus the tutorial separately:**
  - ships completed and ships abandoned;
  - drops, refused drops and swing-shifted drops (landing column ≠ column under the trolley at DROP);
  - topples, unsafe fails and seconds played.
- **Swing drop sequence:**
  - one character per Swing-mode drop, in order, excluding the tutorial: `x` = shifted, `.` = not shifted;
  - then the "first 8 shifted" and "last 8 shifted" counts, shown only when there are ≥ 16 drops.
  - *Confirmed by CL-002 (B2), 17 Dec.*
- **Free choice:** door picks per mode, seconds per mode, and door-screen seconds.
- **Ratings:**
  - Q after condition 1 and after condition 2, each tagged with its mode: fun, crane easy, want more (1–5 or "–");
  - the final pick (Swing / Rigid / "–").
- **Performance (C4), for all measured frames and for the *play* group:**
  - frames, average FPS, 1%-low FPS, memory (max);
  - the 8 P7 histogram bins with p50, p95 and p99. **Bins (amended 17 Dec, CL-004 M2 review):** frame time in ms < 16.7, < 25, < 33.4, < 50, < 66.7, < 100, < 200, ≥ 200 (`Config.Frames.BinEdgesMs`); percentiles by nearest rank.
  - Measured frames start 10 s after load.
  - Frames between `WindowFocusReleased` and `WindowFocused` are excluded and counted as suspended.
  - **Average FPS** = frames ÷ the sum of frame times.
  - **1%-low FPS** = 1000 ÷ the mean of the slowest ceil(0.01·n) frame times in ms. This is **not** the slowest frame.

## 11. Acceptance tests

| AT | What | Where |
|---|---|---|
| 1 | Same scripted input log twice → identical drop columns | Lune |
| 4, 5, 6 | Full column refused; balance M values and topple; unsafe sail | Lune |
| 9, 18 | Targeting at gx −3.26 / 3.2499 / 3.25 / 16.5 / 29.25 → off / 1 / 2 / 4 / off for M ∈ {−4, 0, +4}. θ 0.25 → col 3, θ 0.35 → col 4 over x = 13. Landed CFrame = live SlotCF within 0.01 | Lune |
| 10 | Retry: empty ship, M = 0, same N; no "New ship" icon | Lune + Studio |
| 17 | M = +2 → col 5 tier 1 slot is lower than col 1. A topple at M = +5 reaches roll = −18° (clockwise on screen) at 0.6 s and holds | Lune + Studio |
| 28 | Excite the swing with a short trolley move (no θ setter), then with the trolley still measure the free ring-down: peak-to-peak period 3.12 s loaded, 2.74 s empty (±3%) | Lune |
| 29 | SwingEnabled = false: θ stays 0 and shifted drops = 0; trolley timings match within 1 frame | Lune |
| 30 | Code search finds none of the services banned in rule 1, and no Remote* | Lune (static) |
| 31 | (Re-run after any tuning change. If tuning needs more room, raise the pivot; the 2.0 floor stays.) Envelope sweep: \|θ\| ≤ 0.6, \|M\| ≤ 4, overshoot 25% of a 2.5° step **plus the 0.5° wobble**, bob ±0.15 → clearance ≥ 2.0 | Lune |
| 32 | Bot, 2,000 drops: random columns, timings and swing phases, \|M\| = 4 forced. `GetPartsInPart` (box shrunk 0.05) on the carried container never hits a placed container or the hull | Studio |
| 33 | Walker: every input in every state. Only §6-permitted pairs change state; every §7/§8 transition is reached | Lune |
| 34 | Cutoff, moderator end and app close injected in every state → exactly one outcome per ship; completed ships unchanged; no second write | Lune |
| 35 | (a) formulas on known frame lists (99 × 20 ms + 1 × 100 ms → avg 48.1, 1%-low 10.0); (b) a 300 ms stall with no focus loss is counted; (c) **phone**: backgrounding for 5 s produces focus events and is excluded | Lune / phone |
| 12, 16, 27, 40 | Phone layouts 896×414, 1334×750, 1920×1080, 2048×1536: DROP inside the safe area; grid and pickup visible; +X on the right; display-only GUI steers, DROP doesn't; hotspot never steers | Studio Device Simulator |
| 37 | Container roll leans toward the rope (θ > 0 → container up-vector X < 0) | Lune |
| 41 | A tap at the screen-projected centre of each ship column sets a trolley target within ±0.3 studs of that column's centre X, at all four AT12 resolutions | Device Simulator (M3) + phone (M4) |
| 42 | The CHOICE screen (live doors) meets C4: average ≥ 30 FPS, 1%-low ≥ 20 FPS. If not, freeze the doors and re-test | phone (M4) |
| 38 | Scripted full session → every summary field equals a count from an independent event log, including first-8 / last-8 | Lune |
| 39 | Mocked clock: no NEW_SHIP at or after a limit from any path; free choice including doors ≤ 4:00 before grace; whole session ≤ 22:00; tutorial abandons at exactly 2:00 | Lune |
| C4 | On the named phone, graphics level 1, ≥ 10 min: avg ≥ 30, 1%-low ≥ 20, memory ≤ 600 MB (all frames and the play group) | phone (owner) |

## 12. Milestones (each ends at a CL-004 review gate; don't start the next until it passes)

| M | Content | Est. |
|---|---|---|
| 1 | Config, Crane, Ship, Drop + AT 1, 9, 17 (maths), 18, 28, 29, 31, 37 | 1 day |
| 2 | Machine, Session, Recorder, FrameStats + AT 4–6, 10, 30, 33, 34, 35a–b, 38, 39 | 1 day |
| 3 | Build script, world, camera, input, HUD, FX; Studio + Device Simulator AT 12, 16, 17, 27, 32, 40, 41, with screenshots | 1.5–2 days |
| 4 | Owner feel checkpoint 1 (crane and swing) and checkpoint 2 (full loop) on the phone, *after the B1 publish*; tuning changes Config only. Phone checks: AT35c, AT41, AT42 | 0.5–1 day |

**Total: 3.5–5 working days.**

**Stop rule:** if the build reaches 6 days of programmer time or 3 owner hours (CL-002 B8 cap), stop and report.

## 13. What to hand in at each gate

- The source tree.
- `logs/test-results.md` and the console output.
- Studio screenshots as files.
- A short report: each AT as pass / fail / not run (with the reason), plus known defects.
- `MANIFEST.md` with SHA-256 for every file.

Do not edit earlier logs; add new ones.
