# Gift Lift hotfix after live v3465 (great-xmas-event, 9 Dec)

Replay shots: `GYM ARC/Research/gym_games_play_2026-12-09/replay_v3465/14-16`.

## Causes found
1. **LIFT! under GO TO BENNY + hotbar.** The LIFT! button sits bottom-centre (MegaLift gui, DisplayOrder 12). The tutorial's GO TO button (Tutorial.Root.GoTo) draws on top of it, and so does the Hotbar.
2. **Taps count nothing (0/90).** Only the LIFT! button, Space, R2 and X counted a lift. The button was covered, so a tap on the screen did nothing.
3. **No result, payout or sound.** The server's `pay()` only messages players who tapped at least once (the `lifts` table). With 0 lifts the player got no "Paid" message. The client also had no fail sound (the burst only plays on success). Note: the payout is Candy Canes, not coins.
4. **No path seen.** v3455's gate (no automatic path while ANY tutorial step is left) also blocked chapter-1 players (GO TO BENNY). Now only the core tutorial (UIBus.InTutorial) blocks it. The path still never takes over the tutorial's or a guide's own path.
5. **No JOIN prompt seen.** The tester arrived through GO (a teleport onto the pad). The prompt sits 22 studs out on the path and is hidden while you're on the pad, so this is by design.
6. **No beam seen.** The camera was close to the rig and the beam goes up out of frame.
7. **Fly-over intro:** not built yet. It is the separate MASTER item "Gift Lift full event" (line 161), not part of this hotfix.

## Fix
- MegaLiftClient:
  - Sets the player attribute `MegaLifting` while you're on the pad during the lift and the result.
  - While it's set, the GO TO buttons (Tutorial, Guide, CoralTrainers) are held hidden by a Visible-changed hook, so there's no flicker. Each one goes back to what its owner last asked for.
  - Any screen tap or click that isn't on a button counts as a LIFT while you're on the pad.
  - The line under the button reads "N LIFTS · TAP ANYWHERE!".
  - Failed rounds play CrowdOoh.
  - A 0-lift round gets a "TIME'S UP!" result.
- HotbarClient: hidden while `MegaLifting`.
- MegaLiftService: everyone standing on the pad at the end gets a "Paid" result, 0 lifts included.
