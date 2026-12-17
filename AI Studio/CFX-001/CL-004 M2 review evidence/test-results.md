# CFX automated test run (M1 + M1.1 + M2)

Run at: 2026-12-17T07:29:25.722952200+00:00  |  Runtime: Lune Lune 0.10.4+694  |  93 passed, 0 failed, 7 not run  |  16.61 s

Everything marked PASS or FAIL was executed in Lune. NOT RUN means the test belongs to a later milestone and was not executed.

| # | ID | Case | Expected | Actual | Result |
|---|---|---|---|---|---|
| 1 | unit | Crane starts at x=-14, v=0, theta=0, L=11 | initial state per API | x=-14 v=0 theta=0 L=11 | PASS |
| 2 | unit | setTarget clamps to [-14, 28] | -100 -> -14, 100 -> 28 | 28 and -14 | PASS |
| 3 | unit | trolley reaches target exactly and stops | x == target, v == 0 (snap) | arrived in 156 frames (2.600 s) | PASS |
| 4 | unit | trolley speed never exceeds 12; reaches 12 on a long move | max \|v\| == 12 | max v = 12 | PASS |
| 5 | unit | trolley acceleration is 20 (a_t record) | a_t == 20 while accelerating | a_t = 20 | PASS |
| 6 | unit | a_t is (v_new - v_old)/dt every step, snap step included | recomputed from v history on a full move | a_t matches v differences; stop step recorded | PASS |
| 7 | unit | retargeting while moving brakes and turns around without error | ends exactly on the new target | ok | PASS |
| 8 | unit | pendulum: accelerating +X swings the container back (theta < 0), braking forward | theta < 0 early in a +X move | theta after 0.5 s = -0.172 | PASS |
| 9 | unit | pendulum clamp: \|theta\| <= 0.6 always, outward thetaDot zeroed | sweep of hard moves never exceeds 0.6 | max \|theta\| seen = 0.2633 | PASS |
| 10 | unit | clamp rule on a forced state: theta=0.6 with outward thetaDot -> thetaDot 0; inward kept | inelastic stop | clamped steps had no outward velocity | PASS |
| 11 | unit | setLength carries theta and thetaDot over unchanged | theta, thetaDot identical before/after | carried | PASS |
| 12 | unit | setSwingEnabled(false): theta and thetaDot are 0 every step | 0 on all steps of a violent move | always 0 | PASS |
| 13 | unit | containerCFrame centre = (x + L sin th, 40 - L cos th, 0) | matches the formula on every step of a move | ok | PASS |
| 14 | unit | crane is deterministic: identical runs give identical state | same bits twice | identical | PASS |
| 15 | unit | ship starts level; reset clears M and roll | M=0, roll=0 | reset | PASS |
| 16 | unit | balance M = sum of column weights (-2,-1,0,+1,+2) | landings 1,2,3,4,5 -> -2,-3,-3,-2,0 | -2,-3,-3,-2,0 | PASS |
| 17 | unit | roll settles to -2.5 degrees per M | M=+4 -> -10 deg, M=-3 -> +7.5 deg | ok | PASS |
| 18 | unit | spring overshoot for a 2.5 degree step is about 25% | peak/step in 1.20..1.30 | peak 3.093 deg, ratio 1.237 | PASS |
| 19 | unit | bob is +/-0.15 at 0.25 Hz | max \|bobY\| = 0.15, first peak at 1 s (quarter of the 4 s period) | max 0.1500 at 1.00 s | PASS |
| 20 | unit | warning wobble +/-0.5 deg at 1 Hz only while \|M\| is 3..4 | no wobble at M=2 or M>=5; wobble at M=3 | wobble span 1.0 deg at M=3,4 | PASS |
| 21 | unit | shipCF follows the pose formula | shipCF equals O*pivot*Rz(roll)*pivot^-1*bob | ok | PASS |
| 22 | unit | slotCF = shipCF * (6.5(col-1), 8+4(tier-1), 0), live | level ship: col 3 tier 2 at (13, 12, 0) | ok | PASS |
| 23 | unit | ship is deterministic | same state twice | identical | PASS |
| 24 | unit | drop timing: phase 1 is 9 steps, total T = sqrt(2 s0 / 120) | done at 9 + ceil(T*60) steps | 45 steps (0.750 s) | PASS |
| 25 | unit | drop phase 1 keeps world Y constant and moves toward the slot line | Y == start Y for all 9 steps (level ship) | ok | PASS |
| 26 | unit | drop ends exactly on the live SlotCF and stays there | done=true, CF == slotCF, later steps unchanged | exact | PASS |
| 27 | unit | drop never goes below the slot and never has NaN | s >= 0 always, finite values | ok (including a start at/below the slot) | PASS |
| 28 | AT1 | same scripted input log twice -> identical drop columns (and landings) | two runs equal field by field; a different log differs | 26 drops, 41 refused, columns 13322215333435115212544422 | PASS |
| 29 | AT9/18 | targeting boundaries at M = -4 | gx -3.26/3.2499/3.25/16.5/29.25 -> off/1/2/4/off, unchanged by tilt | nil/1/2/4/nil | PASS |
| 30 | AT9/18 | targeting boundaries at M = +0 | gx -3.26/3.2499/3.25/16.5/29.25 -> off/1/2/4/off, unchanged by tilt | nil/1/2/4/nil | PASS |
| 31 | AT9/18 | targeting boundaries at M = +4 | gx -3.26/3.2499/3.25/16.5/29.25 -> off/1/2/4/off, unchanged by tilt | nil/1/2/4/nil | PASS |
| 32 | AT9/18 | targeting is exact at every column edge (-3.25 + 6.5k) | no gaps, no overlaps over 1,000 samples | edges ok | PASS |
| 33 | AT9/18 | theta 0.25 -> col 3, theta 0.35 -> col 4 over x = 13 (formula with the Crane's L) | 13 + L sin(theta) mapped through targetColumn | 3 and 4 (state not forced: the API has no theta setter) | PASS |
| 34 | AT9/18 | while the real crane swings, the container column equals the formula on every frame | targetColumn(container X) == floor((gx+3.25)/6.5)+1 | 813 frames where the container's column differed from the trolley's | PASS |
| 35 | AT9/18 | landed CFrame = live SlotCF within 0.01 (moving, tilted, bobbing hull) | distance <= 0.01 for 200 random drops | worst landing error 0.00e+00 studs | PASS |
| 36 | AT17 | M = +2: col 5 tier 1 slot is lower than col 1 | slotCF(5,1).Y < slotCF(1,1).Y | col 5 y=6.997, col 1 y=9.263 | PASS |
| 37 | AT17 | M = +5 topple: rolls clockwise to exactly -18 deg at 0.6 s and holds; M = -5 counter-clockwise to +18 | roll(0.6 s) = -sign(M) * 18 deg, low side on the +X side for M>0 | -18 deg for M=+5, +18 deg for M=-5, exact at 0.6 s and held | PASS |
| 38 | AT28 | swing period, rope loaded | 3.12 s +/- 3% (peak-to-peak and zero-crossing) | peak-to-peak 3.1039 s, zero-crossing 3.1037 s (3 peaks); free decay after a trolley move | PASS |
| 39 | AT28 | swing period, rope empty | 2.74 s +/- 3% (peak-to-peak and zero-crossing) | peak-to-peak 2.7259 s, zero-crossing 2.7256 s (3 peaks); free decay after a trolley move | PASS |
| 40 | AT29 | SwingEnabled = false: theta stays 0, shifted drops = 0, trolley timing identical | theta 0 on every frame; 0 shifted; same trolley path as swing on | off: 20 drops, 0 shifted, max \|theta\| 0, trolley path identical over 9000 frames; on: 20 drops, 8 shifted | PASS |
| 41 | AT31 | envelope sweep: carried-container clearance over the worst stack >= 2.0 | clearance >= 2.0 over \|theta\| <= 0.6, \|M\| <= 4, spring overshoot + 0.5 deg wobble + bob | real-dynamics clearance 2.0316 = lowest carried corner 26.902 (theta -0.131) - stack top 24.871 (M=-4 col 5, bob phase 11, wobble phase 0; 1088 runs); spec analytic envelope clearance 2.0248 (stack top 24.877). Margin over 2.0: 0.0316 / 0.0248 | PASS |
| 42 | AT37 | container roll leans toward the rope (theta > 0 -> up-vector X < 0) | sign(upVector.X) == -sign(theta) on every frame with \|theta\| > 0.01 | 844 frames theta>0, 850 frames theta<0, all correct | PASS |
| 43 | M1.1 | easeToRest: theta follows theta0 * (1 - t/0.2) linearly, thetaDot = -theta0/0.2 | all 12 steps on the line | theta0 -0.0793 -> linear over 12 steps | PASS |
| 44 | M1.1 | easeToRest: exactly theta = thetaDot = 0 and easing false at the end (0.2 s) | step 12 | 0, 0, false | PASS |
| 45 | M1.1 | easeToRest: theta approaches 0 monotonically | \|theta\| never increases during the ease, either sign | monotone | PASS |
| 46 | M1.1 | easeToRest: the pendulum is frozen (no physics) and the trolley keeps moving | theta ignores the trolley's acceleration; x advances | trolley x -12.83 -> -12.05 during the ease | PASS |
| 47 | M1.1 | easeToRest: after the ease the pendulum is live again from 0 | a still trolley stays at 0; a moving one swings | swing resumed | PASS |
| 48 | M1.1 | easeToRest: from theta = 0 it completes in 12 steps; calling it twice does not restart | easing true for 11 steps, false at 12 | ok | PASS |
| 49 | M1.1 | easeToRest keeps the rope-length carry and the swing switch | setLength during ease ok; swing off stays 0 | ok | PASS |
| 50 | M2/D1 | easeToRest: swing switched OFF during the ease keeps theta at 0; the ease still ends at step 12 | theta = thetaDot = 0 on every remaining step, easing true until step 12 | 0 on all remaining steps; easing ended at step 12 | PASS |
| 51 | M1.1 | topple: linear from the current roll to -sign(M)*18 deg over 0.6 s, then holds | roll(t) is a straight line; exact at 36 steps; held | from -12.500 deg to -18 deg | PASS |
| 52 | M1.1 | topple: spring, wobble and later landings do not move it; reset() frees it | roll stays -18 after addLanding; reset -> level | held, then reset frees it | PASS |
| 53 | M1.1 | topple: bob continues; M < 0 goes to +18; M = 0 target is level | bobY keeps moving; signs | ok | PASS |
| 54 | M1.1 | rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (M = 3 (wobble on)) | difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1) | peaks +3.998 / -3.998 deg; returns to the spring roll after 1.5 s | PASS |
| 55 | M1.1 | rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (M = 4 (wobble on)) | difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1) | peaks +3.998 / -3.998 deg; returns to the spring roll after 1.5 s | PASS |
| 56 | M1.1 | rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (M = 0) | difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1) | peaks +3.998 / -3.998 deg; returns to the spring roll after 1.5 s | PASS |
| 57 | M1.1 | rockUnsafe: two full rocks (zero crossings at 0.375 s steps), restart, reset cancels | sign pattern + - + - ; restart restarts; reset stops it | ok | PASS |
| 58 | M1.1 | rockUnsafe: bob and slot positions stay finite; the ship returns to level geometry | slotCF after rock == slotCF of the reference | identical after the rock | PASS |
| 59 | AT35a | formulas on a known frame list: 99 x 20 ms + 1 x 100 ms | avg 48.1 FPS, 1%-low 10.0 FPS | avg 48.08, 1%-low 10.00 | PASS |
| 60 | AT35a | 1%-low is the MEAN of the slowest ceil(1%) frames, not the slowest frame | n = 250: ceil(2.5) = 3 frames | 1%-low 10.000 (slowest-frame value would be 6.667) | PASS |
| 61 | AT35a | the same list through the live path: warm-up frames are not measured | 10 s warm-up, then 100 frames measured | 100 measured frames after the 10 s warm-up | PASS |
| 62 | AT35b | a 300 ms stall with no focus loss is counted | frame kept, in avg/1%-low/slowest bin, nothing suspended | stall counted; suspended 0 s, focus losses 0 | PASS |
| 63 | AT35 | focus loss: frames between release and regain are excluded and counted as suspended | suspended = 5 s, 1 focus loss | (the phone half, AT35c, is NOT RUN) | PASS |
| 64 | AT35 | percentiles are nearest-rank; the 8 bins hold every measured frame | p50/p95/p99 and bin counts | p50/p95/p99 = 50/95/99; bins 16 8 9 16 17 33 1 0 | PASS |
| 65 | AT35 | memory max is kept per group and ignored during warm-up | all vs play | all 300 MB, play 250 MB | PASS |
| 66 | unit | Session: segment table, modes from the setup order, clocks in whole steps | limits 120/300/300/240, graces 0/60/60/60 | ok | PASS |
| 67 | unit | Session: setOutcome is write-once; finalize gives every open record abandoned/sessionEnd | one write per record | completed kept; cutoff kept; open -> sessionEnd; 1 write each | PASS |
| 68 | AT10/unit | Machine: setup fields, START and the first ship | MOD_SETUP -> NEW_SHIP, tutorial N = 4, Swing | ok | PASS |
| 69 | unit | Machine timings: ship in 2.0 s, grab = ease 0.2 + down 0.6 + up 0.4, settle 0.15 s | exact step counts | NEW_SHIP 120 steps, GRABBING 73 steps | PASS |
| 70 | unit | Machine: hoist goes down to y 8 then up to y 29 linearly; the length is 8.7 until attach | hoistY samples | min y = 8; L 8.7 down, 11 up | PASS |
| 71 | AT4 | a full column is refused: the container stays hooked, no state change | refused, still CARRYING, M unchanged | 5th drop in a full column and a drop over the quay both refused | PASS |
| 72 | AT5 | balance M values 2, 4, 6 in column 5; \|M\| >= 5 topples to exactly -18 deg and holds | M = 2/4/6, TOPPLE, roll -18 deg | M 2, 4, 6 -> TOPPLE -> roll -18 deg held -> FAIL_PANEL | PASS |
| 73 | AT5 | M = -6 (column 1) topples the other way: +18 deg | roll +18 deg | +18 deg | PASS |
| 74 | AT5 | the topple threshold is exactly \|M\| = 5 (columns 5, 5, 4: M = 2, 4, 5) | TOPPLE at M = 5, not at M = 4 | M=2 CARRYING, M=4 CARRYING, M=5 TOPPLE | PASS |
| 75 | unit | Machine: the container is detached (L = 8.7) at DROP and attached (L = 11) at the end of the next hoist | length switch | 8.7 at DROP, 11 at the end of the hoist | PASS |
| 76 | AT6 | unsafe sail: all placed with \|M\| >= 3 -> UNSAFE (rocks twice) -> FAIL_PANEL, no outcome | M = 3 with 4 placed | UNSAFE, rocking, FAIL_PANEL after 1.5 s | PASS |
| 77 | AT6 | \|M\| = 2 with all placed sails: outcome completed is written on entry to SAIL | SAIL, completed | SAIL -> SEGMENT_END -> TRANSITION | PASS |
| 78 | AT10 | Retry: empty ship, M = 0, same N, attempt + 1, trolley at -14 with v = 0 and theta = 0; no Next-ship icon | reset state | empty ship, attempt 2, then completed | PASS |
| 79 | AT1 | the same scripted input log run twice through the Machine gives identical drop columns | identical strings, >= 6 drops | D2.1 R R D1.1 R R D2.2 R R R R R R R R D2.3 R D3.1 R R D1.1 D2.1 R D2.2 R R R D2.1 R R R D1.1 R R D1.2 R R R R D1.1 R R R R D2.1 D1.2 R R R R R D1.1 | PASS |
| 80 | AT9/18 | targeting through the Machine in rigid mode: 3.2499 -> col 1, 3.25 -> col 2, 16.5 -> col 4, -3.26 refused; landed CFrame = live SlotCF within 0.01 | columns and landing | cols 1, 2, 4 and one refusal; worst landing error 0.00e+00 studs (limit 0.01). gx 29.25 is unreachable: the trolley clamps at 28 (module level: M1) | PASS |
| 81 | AT29 | through the Machine: Swing and Rigid trolleys move identically; Rigid keeps theta = 0 and has 0 shifted drops; a swing control shows a shifted drop | identical x per step | trolley x identical over 600 steps; theta swing 0.311 / rigid 0; rigid shifted 0, swing control shifted 1 | PASS |
| 82 | AT30 | static search: none of the banned services and no Remote* in src/ | 0 hits | 8 files scanned, 0 hits (scanner self-tested on all 7 words) | PASS |
| 83 | AT33 | walker: every input in every observable state; only the §6-permitted pairs change anything | 16 states x 10 inputs | 160 (state, input) pairs: 147 rejected without any change, 14 accepted | PASS |
| 84 | AT33 | walker: invalid arguments of permitted inputs are ignored | no change | ok | PASS |
| 85 | AT34 | moderator end and app close injected in every state: exactly one outcome per ship, completed ships unchanged, no second write | 16 states x 2 injections, tutorial and condition ships | 62 injections, 120 ship records checked: one outcome and one write each | PASS |
| 86 | AT34 | cutoff injected in every play state (tutorial and condition): the open ship is abandoned/cutoff, completed ships stay completed, no second write | 11 play states | 22 cutoffs; the 5 states with the play clock stopped (TRANSITION, QUESTIONNAIRE, FINAL_QUESTION, SESSION_END, MOD_SETUP) have no cutoff and are covered by the first case | PASS |
| 87 | AT39 | the tutorial abandons at exactly 2:00 (not at 1:59.98), a condition ship at exactly 6:00 (5:00 + 1:00 grace) | step-exact cutoffs | tutorial cutoff at step 7200, condition cutoff at step 21600 | PASS |
| 88 | AT39 | no NEW_SHIP at or after the limit from any path (AWAIT_NEXT, CHOICE, door pick); one step before the limit it is allowed | guard on every path | AWAIT_NEXT, CHOICE and door pick each checked at limit - 1 and at the limit | PASS |
| 89 | AT39 | free choice: door-screen time counts toward the 4:00; cutoff at 5:00 | door seconds and cutoff | ok | PASS |
| 90 | AT39 | whole session <= 22:00: a tester who does nothing takes exactly the hard maximum | total = 1320 s | 79200 steps = 1320.0 s; 3 ships all abandoned | PASS |
| 91 | AT38 | Recorder: first-8 / last-8 boundaries, the 16-drop rule, and the tutorial staying out of the sequence | exact counts at the boundaries | 15: none; 16: 1/1; 20: 2/2 | PASS |
| 92 | AT38 | scripted full session: every summary field equals a count from an independent event log (incl. first-8 / last-8, ratings, frame statistics) | all fields equal | 68863 steps (1147.7 s); swing drops 48 (first 8 shifted 1, last 8 2); frames all 68155 / play 61972 | PASS |
| 93 | AT33 | every §7/§8 transition was reached by the tests above | all expected edges seen | 51 transitions, all reached | PASS |
| 94 | AT12/16/27/40 | Phone layouts, DROP safe area, hotspot | - | not in M1/M2 scope: M3 (Studio Device Simulator) | NOT RUN |
| 95 | AT17 (Studio) | Topple direction seen on screen | - | not in M1/M2 scope: M3 (Studio) | NOT RUN |
| 96 | AT32 | 2,000-drop collision bot (GetPartsInPart) | - | not in M1/M2 scope: M3 (Studio) | NOT RUN |
| 97 | AT35c | Backgrounding on a phone | - | not in M1/M2 scope: M4 (phone) | NOT RUN |
| 98 | AT41 | Tap lands within 0.3 studs of the column | - | not in M1/M2 scope: M3 (Device Simulator) + M4 (phone) | NOT RUN |
| 99 | AT42 | CHOICE screen meets C4 | - | not in M1/M2 scope: M4 (phone) | NOT RUN |
| 100 | C4 | Phone performance, graphics level 1 | - | not in M1/M2 scope: M4 (owner phone) | NOT RUN |
