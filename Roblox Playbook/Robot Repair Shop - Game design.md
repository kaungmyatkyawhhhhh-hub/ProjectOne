---
tags: [roblox, game-design]
status: proposed baseline
created: 2026-12-11
---
# Robot Repair Shop — Game design

Working title. Uses [[Minimalistic Modern]]. See [[Robot Repair Shop - First playable]] for the discussion, reference observations, and tabletop simulation. The owner approved the repair-shop direction and called out passive income, property pacing, sprint/stamina, monetization references, and creativity. This brief proposes a cohesive implementation of those ideas.

## Pitch

Run a workshop for small industrial robots. Reproduce a machine's fault, use clues to fix it, and prove the repair on the same test. Recommission shop-owned bots to earn from deliveries. Refitting the same bot changes what it can physically do and which contracts it can take. Grow from a garage-sized room into a working fleet depot.

## The two loops

- **At the bench:** Work order → reproduce symptom → run a diagnostic → fit or adjust a part → repeat the original test → collect the job reward.
- **Between jobs:** Assign restored bots to routes → earn automatically on deliveries → preview a tougher contract → upgrade or restore a bot → expand the shop when the space becomes the bottleneck.

Customer jobs pay once and return the machine. Shop-owned restorations and upgrades earn a milestone reward and create or improve recurring income. Route income is payout per delivery × completed deliveries per period. Contract cards show the required capability, expected delivery rate, payout, and current bottleneck. One bot can run one route at a time. Keep assigned bots earning while the player browses, rests, or repairs another machine. An active bot must return before it can be refitted. Existing bots and routes carry over when moving. Assigned routes also progress offline in the full design.

## Offline progress and return

**Owner observation from Build an AI:** Assigned work earns offline, AI training continues offline, and the return screen offers a normal claim or double offline earnings for 99 Robux. That price is a reference observation.

**Repair shop design:** Assigned bots keep earning offline. A bot queued for automated calibration makes progress while the player is away. A bot occupies one assignment at a time. Manual repairs, diagnostics, and proof tests resume at the bench. When calibration completes, the result waits for the player to review and verify. On return, show earnings by route and calibration status with one free Claim button. Store the last settled time and make each offline payout collectable once. Set any offline earnings cap after testing the economy. A paid double claim is a later monetization candidate, with price and value undecided. Offline progress belongs in the complete design and follows validation of the first live delivery loop.

## First session

1. **Restore the starter bot.** Its fork starts lifting a parcel, the motor stutters, and power cuts out. The bench tester holds an idle-versus-lift reading. Let players infer the battery fault, then offer two hints if needed. Open the hatch, place the old pack on a tray, and latch the supplied replacement. The same lift succeeds. Correct early swaps still qualify through the proof test. Tests and retries are free.
2. **See the shop earn.** Send the bot out, see its first paid delivery, and preview the longer route and small shop. The next work order shows a second bot drifting toward one side without advertising its payout first.
3. **Choose what to do next.** The longer route works with the starter pack but needs a charge stop. A higher-capacity pack improves the rate. The other bot's different test compares left and right wheel response under load. Repairing it creates a second route opportunity. These are the second and third progression milestones for the first property move.

## Progression and content

| Property | New capability | Example work |
|---|---|---|
| Tiny home workshop | One bench, one dock, short deliveries | Battery sag diagnosis, range upgrade |
| Small repair shop | Second dock and parallel routes | Pulling to one side, left/right wheel test, replace worn drive unit |
| Service yard | Route and load test lane, multiple dispatch points | A gripper slips under load. Test parcel fit and fit wider jaws for bulky loads. |
| Warehouse depot | Fleet charging, loading bays, higher-volume contracts | Resolve charging queues and specialize bots for range, payload, or turnaround. |

Target one property upgrade every 2–3 meaningful progression loops. Count a milestone when a restored or upgraded bot starts a paying route or qualifies for a better contract. Automatic delivery payouts help fund the move. Each property changes what the player can operate. The warehouse goal is a fleet supporting distinct contracts with visible assignments and results.

A repair is worth adding when it has an observable symptom, a test that narrows the cause, a physical action, and a proof test with a visible payoff. New parts should change what bots can do. Reuse motor, power, and load fixtures across jobs with different clues. For the initial economy, use one currency. Spend it on functional parts, test fixtures, and properties. Set no prices or timers until the pace can be measured.

## Minimalistic Modern direction

- **Physics and controls:** Aim/click or tap, useful target sizes, stable repair dock, predictable carry and snap, tray recovery after misses. Sprint for shop traversal with stamina spent only while sprinting. Test it in the yard where distance matters. Bench work and income continue at zero stamina.
- **GUI and tutorial:** One work order, one contextual prompt, and one diagnostic readout. Keep the cash and route status compact. Show the symptom before the hint. Hold the reading and use labels as well as color.
- **Animation:** Service hatch, battery latch, fork strain/cutoff, sustained proof lift, and a complete delivery cycle. Give every interaction a clear end state.
- **SFX and music:** Original motor start, stutter, cutoff, latch and delivery cues. Quiet music with independent control. Every clue and outcome readable while muted.
- **Graphics and modeling:** Warm, uncluttered workshop with a strong bot silhouette. Before Blender, create an aligned orthographic turnaround, exploded part sheet, and cutaway, then verify dimensions and pivots. Model the parts players handle with visible thickness and fit. Author sharp custom materials. Compare render to sheet and inspect the final import in Studio Play. Use one bot shell and reuse it for the second fault during validation.

## Monetization and scope

Start with optional workshop skins, cosmetic bot shells, and direct-purchase bench packs after the free loop is proven. Themes carry across properties. Functional parts are earnable through play. The reference's Robux crates, 2× cash, 2× training speed, and 2× stamina are recorded as reference offers. Paid random rewards and boosts remain outside the current design baseline. Consider boosts only after the base economy and traversal feel good.

## Spending and build decision

Build only after this design is approved. First test one bench, the lift failure and fix, one automatic paying route, and a preview of a different ticket. Use a simple greybox and quick cues for the interaction test. Commission measured sheets and polished assets after the interaction passes. Keep the first art batch to the starter bot, workbench, tester, and parcel. Skip full property models, music production, monetization, and large content batches until the first loop earns further investment.

Run a small human playtest. Proposed minimum: four of five newcomers complete the repair without moderator coaching, three explain the battery clue, four understand that the bot earns while they take a break, and three choose to inspect the next ticket before seeing its payout. These are decision thresholds for a small test, not forecasts. If completion fails, improve the interaction or hint. If completion succeeds but curiosity fails, improve the diagnosis or second-job hook before expanding.

Next milestone after passing: add the second distinct fault, a capability upgrade, and the first property move. Validate the two-to-three-loop cadence before building the yard or warehouse.
