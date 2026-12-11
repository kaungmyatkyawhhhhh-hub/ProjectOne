---
tags: [roblox, game-design]
status: design draft
created: 2026-12-11
---
# Robot Repair Shop — First playable

Based on [[Minimalistic Modern]]. The agreed direction is a repair shop for strange machines. The first job, controls, and progression below are proposals for review before building. The tactile workshop reference is documented in [[Build an AI - Reference study]].

## Player fantasy and loop

You're the technician who can bring a weird machine back to life. Take a work order → reproduce the symptom → run a test that narrows down the cause → replace or adjust a part → repeat the same test → return the machine and get paid. One bench, one job, one fault in the first playable. Cash rewards the finished job. Later, new test fixtures and tools can unlock jobs that ask different questions.

## Job 1 — Delivery bot that cuts out under load

| Beat | Player action | Response and recovery |
|---|---|---|
| Receive | Read the customer's note and inspect the bot docked at the bench. | “It turns on, but it shuts off when it lifts a parcel.” A small test parcel sits on the fixture. |
| Reproduce | Run the lift test. | The fork starts moving, the motor stutters, and the display goes dark. The fixture catches the parcel and resets for a retry. |
| Diagnose | Attach the bench tester to the marked port and rerun the test. | The supply reads OK at idle and drops below the marked line on lift. The display holds the result: “Battery voltage drops during lift.” The player can repeat the test. |
| Repair | Open the hinged service hatch. Release the old battery into a tray and seat the supplied replacement. | The pack follows the player's aim or touch target. A placement preview shows alignment. A latch click and visible tab confirm seating. A missed placement returns the pack to the tray. |
| Verify | Close the hatch and rerun the same lift test. | The power trace holds. The robot lifts and places the parcel, then gives a small acknowledgement. The job ticket changes to Ready to return. |
| Return | Complete the work order. | The robot leaves the bench and the player gets one payment. |

The tutorial names the next action at the relevant object. It lets the player see the failed lift before pointing to the tester. The replacement comes with the starter job, and tests and retries cost nothing. Candidate second job: a jammed wheel with a distinct clue and a mechanical fix.

## Minimalistic Modern direction

- **Physics and controls** — Keep the robot stable in a dock. Use predictable carry and socket snapping. Test an aim-and-click interaction and a tap target on mobile. Keep the tray, hatch, and tester in reach without finicky camera movement.
- **GUI** — One work order, one current prompt, and a compact bench reading. Label the status as well as coloring it. Keep the graph frozen after a failure so the player can read it at their pace.
- **Animation** — Give the same lift a distinct fail and pass ending. Include a short hatch swing, battery release and latch, and the verified parcel placement.
- **SFX and music** — Use a stutter, cutoff, battery latch click, and clean lift tone. Keep music quiet with a separate control. Every clue remains legible with audio muted.
- **Graphics and Blender** — One original bot with a readable fork silhouette and service hatch. Before modeling, make a same-scale orthographic turnaround, labeled exploded sheet, and section through the battery slot. Measure fork travel, pivot positions, hatch clearance and pack dimensions. Model handles, recesses and seams that players see close up, use custom textures for finish, and compare each moving part to its sheet. Inspect the final import in Play.
- **Simplicity and progression** — One symptom, one test, one replaceable part. Save multiple plausible faults, inventory pressure and shop expansion for after the first job feels good.

## Playtest questions

- Can a new player explain why the bot booted but failed to lift?
- Can they finish with only in-game cues on mouse and touch, including one missed placement?
- Do they recognize success from the repeated lift with audio muted?
- Which beat feels most satisfying, and which feels like following orders?

Design only. Validate the loop and the testing step before commissioning sheets, modeling assets, or editing the Studio place.
