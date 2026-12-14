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

## Downtime and shop income

**Owner feedback:** Players can tire of consecutive hands-on repairs. Give them a way to rest and earn.

**Proposed loop:** Take a repair job when ready → diagnose and restore the machine → collect the job payout → optionally let the restored machine run a service route for smaller recurring payments while the player is in the shop. The player chooses when to accept the next repair. Resting is optional and the bench remains available.

**First job change:** Make the first delivery bot a shop-owned machine. Restoring it pays a one-time recommissioning reward. After the proof lift, switch it to a visible local delivery route. Its first parcel delivery demonstrates the recurring payout. One compact status line shows the next delivery or earnings rate. Future customer repairs can still end in a handoff and a job payment.

**First playable:** One route, one recurring payment, and no upkeep or required collection. Let the player watch the bot, browse work orders, or step away from the bench while it earns. Prototype the pay rate after measuring actual job duration. Active repair should give a larger immediate reward, while downtime should still produce visible progress. Offline earnings, fleets and automation upgrades are later design questions.

**Playtest:** After the first repair, can players tell how the shop keeps earning and choose when to take another job? Do they want to repair something else after a break? Check whether active work feels fairly paid and whether the recurring payout is noticeable.

## Progression through harder delivery contracts

**Owner observation from Build an AI:** A model upgrade makes the next training run take longer. Upgrading a PC brings the duration back down. Eventually the player builds another PC, then moves to servers and upgrades those. Each tier introduces a new bottleneck, earlier investments keep working, and the way the player expands changes over time. See [[Build an AI - Reference study]].

**Repair shop proposal:** Restore a bot → put it on a route → earn while it works → unlock a contract with a new bottleneck → improve one bot or add another → run the new contract. The old route remains available and keeps paying while the player decides whether to return to the bench.

| Stage | Contract pressure | Player response |
|---|---|---|
| First bot | A small parcel needs a working lift. | Diagnose the failing battery, restore the bot, and start a short recurring route. |
| Longer route | The current battery needs a charging stop to finish, reducing deliveries per hour. | Keep the old route or fit a higher-capacity pack and prove the upgrade on a test route. |
| Parallel routes | One bot can serve either customer, and both routes pay. | Restore a second bot and assign one per route. The first bot stays useful. |
| Fleet | Several bots queue at the same charger and lose working time. | Expand the dock with a second charging bay, then add capacity as route volume grows. |

Show each bottleneck before spending. For the second route, forecast deliveries per hour with and without the extra charge stop. Keep the first playable to one repair and one earning route, then preview the longer contract to test whether players understand what they could work toward next.

### Passive income and certification

**Owner observation:** In Build an AI, passive earnings depend on the player's training and the AI model they've reached. Training builds earning power. Hardware helps the player reach the next model.

**Repair shop proposal:** The lift test certifies the first bot for paid light-parcel deliveries. Completed deliveries pay automatically. Better certifications open better-paying contracts, while each bot's actual delivery rate determines how often it earns. Preview expected income as payout per delivery × deliveries per hour. Keep the current certified bot working while the player rests or works on a different bot. When a bot needs bench time, show whether its route will pause before it is recalled. First playable: demonstrate one automatic payout and preview the next certification. Offline earnings remain an open design choice.

### Shop expansion

**Owner observation:** Build an AI also scales the player's property. It starts with a tiny house with one garage-sized room and grows to a warehouse as the operation expands.

| Proposed property | What the new space makes possible |
|---|---|
| Tiny home workshop | One repair bench, one test dock, and one bot earning on a short delivery route. |
| Small repair shop | A second charging dock lets one bot earn on its route while another is on the bench. |
| Service yard | A kitted-out test lane and multiple dispatch points let bots take different routes in parallel. |
| Warehouse depot | Loading bays and a charging bank handle larger parcels and outbound fleet traffic. |

**Owner pacing observation:** In the reference, a property upgrade comes about every 2–3 core progression loops. For the repair shop, use that as a playtest target. Count a loop when a completed repair or capability upgrade puts a bot on a paying route or unlocks a better contract. Individual delivery payouts continue between loops. Preview the next property at the first paying route and make it attainable around the second or third progression milestone. Passive income helps fund the move, so players can spread those milestones across sessions.

Show the next property's practical benefit before purchase. Keep existing bots, tools, and route assignments through the move so income resumes automatically. The first playable needs only the tiny workshop and a preview of the second dock.

## Monetization ideas

**Owner observation from Build an AI:** Base skins, a Robux crate for rolling parts, 2× cash, 2× training speed, 2× stamina, and additional products.

| Reference offer | Repair shop proposal |
|---|---|
| Base skins | Sell selectable workshop themes for walls, floors, signs, benches, and bay finishes. Keep a purchased theme usable after moving to a larger property. |
| Robux parts crate | Candidate for later review. Compare random cosmetic part variants with direct-purchase packs that show exactly what the player gets. Keep functional repair parts available through play. Review current platform rules if paid random rewards enter scope. |
| 2× cash | Possible boost once the unboosted economy is tested. Show which earnings it multiplies, how long it lasts, and its effect on route payouts before purchase. |
| 2× training speed | Closest equivalent would be faster automated calibration once calibration becomes a real mechanic. Leave the first hands-on diagnosis and verification intact. |
| 2× stamina | Hold this idea until there is a clear gameplay reason for stamina. Rest is already supported by passive route income. |
| Additional products | Consider direct-purchase delivery-bot shells, shop signs, or themed workbench sets. |

The first playable remains focused on the free repair-to-income loop. Validate the pace of the first repair, recurring earnings, and next property goal before deciding prices or boost values.

## Sprint and stamina

**Owner observation:** Build an AI lets players sprint and has stamina. This gives the previously recorded 2× stamina offer a traversal mechanic to modify. Drain rate, recovery behavior, and input bindings remain unverified.

**Repair shop proposal:** Let players sprint between the bench, pickup area, and loading bays. Spend stamina only while sprinting and recover it automatically when walking or standing. At zero stamina, fall back to walking. Repairs, tool use, and passive route income remain available. Show the meter while sprinting or recovering, and include a touch control if sprint is enabled on mobile. Tune it at service-yard scale, where travel can matter. Keep the first repair focused on the bench and evaluate 2× stamina only after normal traversal feels good.

## First-job tabletop simulation

Design exercise with six fictional approaches. These are scripted scenarios, not human playtest results or probability estimates. Compared immediate battery instructions with clue-first guidance.

| Player approach | Clue-first scenario | Change to test |
|---|---|---|
| Curious | Compares idle and lift readings and identifies the battery. | Allow the player to open the hatch after seeing the clue. |
| Goal-focused | Tries swapping the battery early. | Accept a correct early swap and still require a proof lift. |
| New to diagnostics | Guesses the fork is jammed. | On request or when stuck, first point out that power drops only on lift. Give the battery answer as a second hint. |
| Touch | Taps a neighboring target. | Separate hit areas and keep a missed placement recoverable. |
| Returning | Recognizes the battery pattern immediately. | Preview a second job with a different symptom and test, such as a bot drifting under load that needs a left/right wheel test. |
| Taking a break | Completes the lift and steps away. | Start the route visibly and credit the first delivery automatically. |

First design to prototype: let the player trigger both tests, show a persistent IDLE / LIFT comparison with a labeled power threshold, and offer graduated hints. Repeat the same lift after repair and show the reversal. Let the first delivery land before the next job is pushed. Human playtest: ask what failed, which clue helped, and whether they would open the next ticket before seeing its payout.

Consolidated brief for review → [[Robot Repair Shop - Game design]].

## Fleet choice playtest

After the second repair proof, two world buttons unlock at the garage door. Try Local sends two bots with one parcel each and marks both drops delivered. Try Wet Slope shows stock tires slip and a loaner rain kit climb the same slope. Both tests are free. Players can choose local for free or make a separate purchase for $480 in repair cash after seeing the wet result. The route choice and kit ownership last for the play session. The wet comparison uses scripted motion, and the runs award no route income.

Verified with virtual mouse clicks and Galaxy A06 landscape touch in Roblox Studio. The first two repairs leave $720. Both fleet trials preserve $720. Buying the kit leaves $240, and switching routes and reselecting the kit leaves $240. The roller monitor can block the spare drive from a straight-on camera angle, so the mobile playtest approached it from the side.

## Live fleet routes and first-person repair

The fleet trial now leads to live routes. Local delivers every 30 seconds for $9. Trying the wet slope is free. A separate $480 rain kit purchase starts 12 minutes of calibration and starts the local bot if it is idle. Local keeps paying during calibration. Rain automatically begins paying $11 per 30-second delivery when ready, bringing both routes to $40 per minute. Route state and cash are session-only in this prototype.

The player is locked in first person. One click lifts the battery or spare drive into a floating carry pose. Mouse aim moves it without holding the mouse button. Click clear workshop floor to set it down and pick it up again when needed. Click a compatible slot to seat it. On touch, tap to pick up or drop, drag the view to aim, then tap the slot to preview and again to snap.

Verified cursor motion, floor drop, re-pickup, fit and paid delivery on desktop. Verified the touch repair and both recurring routes on a Galaxy A06 simulator. With accelerated test timing, both input modes showed a local payout during calibration and a rain payout after it, with no duplicate kit charge. Playtest timing overrides were temporary.

## Saved progress and offline claim

The player record persists repair checkpoints, cash, trials, assignments, kit ownership, route deadlines, and pending claims. In-progress bench actions resume at a stable checkpoint. The prototype still has one workshop per server, so another player waits for the workshop while their own saved progress remains separate.

Each absence credits up to 30 minutes of deliveries. Local starts at its next scheduled delivery. Rain starts at its first scheduled delivery after calibration, and the calibration clock keeps running through the absence. One free return screen shows the route breakdown and calibration result. The original route cadence resumes, and a collected claim stays collected on the next rejoin.

Verified the limit and calibration boundaries using fixed timestamps. Exercised the exit-save and rejoin flow in desktop Studio and Galaxy A06 landscape using isolated serialized records because Studio API access for this place is disabled. Both input modes collected the claim once and restored fleet progress. Live cloud writes were unavailable in this Studio test.

## Show the next interaction

Mark the active object in the room with an outline and a short action label, such as Test lift, Fit battery, or Open wheel job. Show both markers only when both actions are valid, such as unread wheel rollers or the two fleet trials. Remove each marker as its action completes. The desktop aim dot changes color over an in-range action. Touch uses the same object markers and labels the first slot tap as a preview before offering a second tap to fit.

With a part floating, a click away from the slot only sets the part down on a valid clear floor spot. Clicking unrelated fixtures leaves it floating. Keep the world cue and the input handler driven by the same phase so the game never points to an inactive control.

## Smooth carry and floor preview

The first-person carry and put-down outline observed in the Build an AI walkthrough informed this treatment. Fix a Bot preserves click-to-carry and gives the battery and spare drive a damped follow motion. The part eases toward the aim every frame and tucks in near surfaces. A separate preview shows the resting orientation and footprint on reachable, clear workshop floor. The client uses the same placement checks as the server, and the server settles the real part onto the validated pose.

On desktop, aim at a floor preview and click to place. On touch, tap floor to stage the exact spot, then tap that preview to place. Slot fitting still has its own preview, with no competing floor ghost when fitting the part.

## Floating part rotation

While floating the battery or spare drive, press R on desktop or tap Rotate on mobile to turn it 90 degrees around the vertical axis. The floating part eases into the turn, and the floor preview shows the resulting footprint. A staged touch placement keeps its selected spot if the rotated part fits. The server checks clearance at the requested angle and preserves that angle on placement.

## Fitting previews and insertion

Use the actual carried mesh for the translucent seated preview. At an actionable slot, align the floating part to the entrance and show two thin guides along its travel axis. The client preview and server insertion derive from the same seat transform. The original battery rail and left drive axle stay as the approach axes, with a smooth ease in and out on placement. Desktop aim shows the preview before the click. Mobile uses a preview tap followed by a confirmation tap.

Keep the spare drive visible throughout the insertion. Its edit-time part is hidden until the wheel job, so use its authored service transparency while sliding it. Swap to the identical installed wheel mesh only at the seated position.

## First move to the small shop

The property board by the garage door shows the battery repair, wheel repair, and $450 cash requirement. The current playable pays $420 and $300 for those two repairs, so an unspent balance leaves $270 after the move. This is the unlock for the current playable, which has the wheel job in the garage.

Buying once moves the player and the existing workshop to the small shop plot, opens a covered service dock, and leaves the old garage exterior behind. Existing bots are moved with the workshop. Route assignments, next delivery times, and ongoing rain calibration keep their state and use the relocated routes. The player record saves the purchased property tier with the rest of the workshop progress.

Resolve the replacement battery across both locations when initializing the interaction client. On a restored repair it is a child of the loader, while on a new job it starts in the workshop. Waiting for one parent blocks the entire interaction script on return.

## Small-shop sensor job

The new service dock unlocks a parcel sensor repair after the move. Run a parcel through the test lane to show the miss. Adjust the beam onto the center mark and rerun the same parcel. The successful test pays $180 once. The current diagnosis, alignment, and completion save with the workshop. Both delivery routes keep their normal payout schedules during the job.

## 2D shop terminal

After the wheel proof, open the terminal with T on PC or the Terminal button on touch. Bot A has the local lane and Bot B has the rain lane. Each route can be assigned or paused independently. The panel shows cash and delivery earnings for the visit. Try the wet slope first, then pay $480 and start background calibration in the terminal. The rain route dispatches automatically after calibration. Pausing local does not stop rain calibration or delivery. The existing profile saves assignments and calibration timestamps for offline settlement.

## Rain kit cash wait adjustment

The current sensor job pays $210. After earning $720 across both garage repairs and spending $450 on the small shop, the sensor proof brings $270 to exactly $480 even with routes idle. The terminal directs players to the sensor job if they are short. Latest charge and job-state tests were run on PC. See the [[Fix a Bot - Claude handoff]] for the full build state and the next pacing decision.
