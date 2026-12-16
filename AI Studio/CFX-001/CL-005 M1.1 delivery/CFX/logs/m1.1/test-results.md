# CFX M1 automated test run

Run at: 2026-12-16T20:37:01.854178700+00:00  |  Runtime: Lune Lune 0.10.4+694  |  57 passed, 0 failed, 15 not run  |  16.62 s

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
| 50 | M1.1 | topple: linear from the current roll to -sign(M)*18 deg over 0.6 s, then holds | roll(t) is a straight line; exact at 36 steps; held | from -12.500 deg to -18 deg | PASS |
| 51 | M1.1 | topple: spring, wobble and later landings do not move it; reset() frees it | roll stays -18 after addLanding; reset -> level | held, then reset frees it | PASS |
| 52 | M1.1 | topple: bob continues; M < 0 goes to +18; M = 0 target is level | bobY keeps moving; signs | ok | PASS |
| 53 | M1.1 | rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (M = 3 (wobble on)) | difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1) | peaks +3.998 / -3.998 deg; returns to the spring roll after 1.5 s | PASS |
| 54 | M1.1 | rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (M = 4 (wobble on)) | difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1) | peaks +3.998 / -3.998 deg; returns to the spring roll after 1.5 s | PASS |
| 55 | M1.1 | rockUnsafe: adds 4 deg * sin(2 pi t/0.75) for 1.5 s, then 0 (M = 0) | difference to the unrocked ship = rock term; peaks +4/-4 (+/-0.1) | peaks +3.998 / -3.998 deg; returns to the spring roll after 1.5 s | PASS |
| 56 | M1.1 | rockUnsafe: two full rocks (zero crossings at 0.375 s steps), restart, reset cancels | sign pattern + - + - ; restart restarts; reset stops it | ok | PASS |
| 57 | M1.1 | rockUnsafe: bob and slot positions stay finite; the ship returns to level geometry | slotCF after rock == slotCF of the reference | identical after the rock | PASS |
| 58 | AT4/5/6 | Full column refused; balance M and topple; unsafe sail | - | not in M1 scope: M2 (needs Machine) | NOT RUN |
| 59 | AT10 | Retry resets the ship | - | not in M1 scope: M2 (Lune) + M3 (Studio) | NOT RUN |
| 60 | AT12/16/27/40 | Phone layouts, DROP safe area, hotspot | - | not in M1 scope: M3 (Studio Device Simulator) | NOT RUN |
| 61 | AT17 (Studio) | Topple direction seen on screen | - | not in M1 scope: M3 (Studio) | NOT RUN |
| 62 | AT30 | No banned services / Remotes (static search) | - | not in M1 scope: M2 | NOT RUN |
| 63 | AT32 | 2,000-drop collision bot (GetPartsInPart) | - | not in M1 scope: M3 (Studio) | NOT RUN |
| 64 | AT33 | Input walker over every state | - | not in M1 scope: M2 (needs Machine) | NOT RUN |
| 65 | AT34 | Cutoff / moderator end / app close in every state | - | not in M1 scope: M2 (needs Session) | NOT RUN |
| 66 | AT35a-b | FrameStats formulas, 300 ms stall | - | not in M1 scope: M2 (needs FrameStats) | NOT RUN |
| 67 | AT35c | Backgrounding on a phone | - | not in M1 scope: M4 (phone) | NOT RUN |
| 68 | AT38 | Summary equals independent event log | - | not in M1 scope: M2 (needs Recorder) | NOT RUN |
| 69 | AT39 | Session clocks and 22:00 maximum | - | not in M1 scope: M2 (needs Session) | NOT RUN |
| 70 | AT41 | Tap lands within 0.3 studs of the column | - | not in M1 scope: M3 (Device Simulator) + M4 (phone) | NOT RUN |
| 71 | AT42 | CHOICE screen meets C4 | - | not in M1 scope: M4 (phone) | NOT RUN |
| 72 | C4 | Phone performance, graphics level 1 | - | not in M1 scope: M4 (owner phone) | NOT RUN |
