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


### Calibration and deployment

**Owner observation from Build an AI:** Start training, then the process runs in the background. It can complete offline. When it finishes, the player chooses Publish Model and a cutscene plays.

**Repair shop proposal:** Start Calibration → work elsewhere, rest, or leave → Ready to Deploy → choose Deploy Bot. Deployment runs a short demonstration of the capability and activates the new contract once its proof test passes. For a range upgrade, show the bot taking the hill and completing the route without its old charging stop. Leave the ready result available until the player acts. Use a short skippable scene for first deployments and major certifications. Routine repeat dispatches use a quick in-world cue. Skipping the scene changes presentation only. The starter lift repair teaches proof testing immediately, and the second bot is where longer background calibration becomes a meaningful parallel activity.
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

## System fit and attention budget

**Owner direction:** More systems do not automatically improve the game. Choose mechanics that fit the workshop fantasy and keep play calm and easy to follow. This rule takes precedence over earlier brainstorms and simulated features.

**Current first playable:** One bench, one battery diagnosis and fix, the proof lift, one visible paid delivery, and a quiet preview of the wheel fault. Keep prompts contextual and use a single focal point for each beat. The game should let the player pause after the first delivery with no urgency or demand to open the next ticket. Keep the rival board, sprint and stamina, electrician, boosts, offline claim screens, and calibration cutscenes out of this slice.

**Fit test for later systems:** What visible player problem does this solve, what new decision does it create, and can it live at an existing station or screen? Add a second dock when the player has two useful bots. Try background calibration when running one bot while improving another becomes meaningful. If fleet charging creates confusion or a real bottleneck, test scheduling at the panel before adding an electrician and service upgrade. Treat rival standings and stamina as optional. Prefer a simple personal result or ordinary traversal if either already delivers the intended experience.

Use one prompt at a time, combine related status in the place where it matters, keep milestone feedback brief, and leave shop offers out of work orders. After a player understands the core loop, introduce at most one new decision at a milestone and watch whether it improves play. Remove or combine systems if they compete for the same attention or duplicate a purpose.

## Spending and build decision

Build only after this design is approved. First test one bench, the lift failure and fix, one automatic paying route, and a preview of a different ticket. Use a simple greybox and quick cues for the interaction test. Commission measured sheets and polished assets after the interaction passes. Keep the first art batch to the starter bot, workbench, tester, and parcel. Skip full property models, music production, monetization, and large content batches until the first loop earns further investment.

Run a small human playtest. Proposed minimum: four of five newcomers complete the repair without moderator coaching, three explain the battery clue, four understand that the bot earns while they take a break, and three choose to inspect the next ticket before seeing its payout. These are decision thresholds for a small test, not forecasts. If completion fails, improve the interaction or hint. If completion succeeds but curiosity fails, improve the diagnosis or second-job hook before expanding.

Next milestone after passing: add the second distinct fault, a capability upgrade, and the first property move. Validate the two-to-three-loop cadence before building the yard or warehouse.

## Full progression simulation

Scripted economy and experience dry run. All currency, timers and payouts are illustrative. This is a test of dependencies and variety, not a human playtest or balance forecast.

| Stage | Scenario | Example balance |
|---|---|---:|
| Starter workshop | Prove battery sag under lift, fix it, verify the lift, and see the first paying delivery. Buy the range pack. | 25 |
| First return | The sole bot was assigned to calibration. Work completed offline, route earnings were zero. Verify the upgrade and complete two deliveries. | 80 |
| First move | Complete a second bot's wheel diagnosis and qualify it for service. The second dock opens with the small shop. Pay 150. | 5 |
| Second return | Bot A delivered while B calibrated. At 10 per 10 minutes with a two-hour test cap, an eight-hour absence yields 120 offline cash. Claim once and proof-test B. | 125 before proof |
| Service yard | Qualify B for the wet route and run two routes without overlapping dock use. Buy the yard for 140. | 60 |
| Warehouse move | Prove a wider gripper on bulky parcels and dispatch bots with different load and range roles. Buy the warehouse for 205. | 35 |
| Warehouse payoff | A charging queue slows dispatch. Stagger routes first, then add a bay when volume warrants it. Compare throughput before and after. | 110 after illustrative payouts and costs |

Findings before build:

1. Do not require an overnight wait or unpaid downtime on the first bot. Teach the basic repair and first route with a short proof test. Introduce meaningful offline calibration when two bots let players earn with one while the other is away from service. During assignment, show the lost route income and next availability. At return show cash and calibration separately, with current status and the exact claimable amount.
2. Change what the player reasons about at each phase. First compare idle and load readings, then compare left and right wheel behavior, then test grip under load, then solve dispatch and charging congestion. Avoid repeating symptom → highlighted part swap as the only repair. Give at least one fix that adjusts a setting or routing without buying a part.
3. Give bots lasting roles. A gripper variant can earn more on bulky routes. A lighter or longer-range configuration stays useful elsewhere. Keep older profitable routes and show throughput and expected payouts so a new tier creates a choice.
4. Moving almost emptied the sample wallet. Include the basic new dock in the move and keep existing routes earning. Provide a first paid dispatch using the new capability. Test a no-overnight-claim run before settling prices. The sample cannot establish pacing or balance.
5. Give the warehouse a payoff beyond floor area. The first warehouse objective is to meet a multi-route dispatch target while coordinating shared charging. End that milestone with visible outbound activity and a measured change in completed deliveries.

Prototype approval should cover the first repair, the first distinct follow-up case, the route-versus-calibration choice, and the warehouse objective as paper designs. The first Studio build should still be one bench, one fault, one paid route, and a preview of the distinct second case.

## Map and property layout

**Proposed setting:** A compact repair district around a short service road. The player's plot opens toward a parcel depot across the road. An uphill delivery spur previews longer contracts. Larger plots introduce an adjoining test yard and a warehouse loading loop. Keep the routes readable from the shop doorway and automate completed deliveries.

**Starter floor plan:** Spawn at the entrance facing the docked robot. Put the bench and tester together, a parts tray within reach, and the work order by the test controls. The roller door leads to a dispatch pad with a clear view of the first handoff. Keep walkways clear of bot traffic and give the departing bot a dedicated lane. Review from the player's camera on mouse and touch.

| Property | Spatial change | Gameplay payoff |
|---|---|---|
| Home workshop | One garage-sized room opening onto the service road. | Teach repair, proof testing, and route income within sight of the bench. |
| Small shop | Keep the familiar bench near the entrance. Add an adjacent service dock and dispatch lane. | One bot works the route while another is being serviced. |
| Service yard | Open a marked outdoor test lane with a slope and a bulky load station. | Diagnose traction and grip where those capabilities matter. |
| Warehouse | Add numbered outgoing bays, a short return loop, and a clearly visible charging bank. | Watch and solve dispatch and charger congestion. |

The default proposal is to expand or replace the building on the same plot so the street, camera orientation, and handoff point stay familiar. Stage the art changes to make each property feel visibly larger. Evaluate sprint at yard scale and keep travel brief for frequently repeated bench tasks. Build the smallest slice first: one room, one dispatch pad, one short visible route, and one handoff. Future neighborhood dressing, plot visits, and city roads remain optional.

### Player plots

Use a shared street with one personal plot per player. Assign an available lot on join and load the player's saved property tier, theme, tools and bots into it. In the current session the same lot expands from workshop to warehouse. The physical slot may change on rejoin. Reserve room for each plot's warehouse footprint to keep upgrades within its boundary and clear of the shared road.

Give each lot an owner sign, clear entrance and separated bot lane. Visitors can see each other's workshops and bots in motion. Only the owner can change their repairs, assignments, and earnings by default. Each player's deliveries and offline earnings settle independently. Prototype with one lot and one shared-style delivery destination, then test neighboring plots before scaling the street.

### Server size

Start with a target of six players and six plots, three on each side of the street, with a shared depot at one end. The street and depot should still work with one player. Validate a neighboring pair first, then test six warehouse-tier plots with active bots and a low-end phone. Use four at launch if the full street is crowded or misses performance targets. Six is a design target to test, not a measured capacity.

### Progression time targets

Define completion as opening the warehouse and meeting its first multi-route dispatch target. Central pacing estimate: small shop at 60 minutes standard / 48 boosted, service yard at 180 / 128, working warehouse at 360 / 240. Use four to six short sessions as a possible scheduling pattern, with offline work able to cover some wait time.

Illustrative model after allowing for concurrent work: 120 minutes of hands-on tasks, 170 minutes of remaining cash-related delay, and 70 minutes of remaining calibration delay. Boosted example assumes both 2× cash on qualifying earnings and 2× automated calibration speed. It halves the modeled delays and leaves the hands-on time intact. Cosmetics do not affect progression. Sprint stamina savings are excluded as minor and unmeasured. Prices, boost effects, and offline cap are proposals. These are targets before a playtest, not measured times or a promise of real calendar time.

## Warehouse endgame

**Warehouse visual reference:** The [Build an AI walkthrough](https://www.youtube.com/watch?v=zXQOIaiLmcA&t=405s) shows the larger warehouse and rack-style equipment around 6:45–7:47. Study the step up from one garage bench to repeated equipment and visible capacity. Our equivalent is a row of active charging docks and numbered loading bays with bots coming and going. Reveal that operation from the entrance and use actual dispatch activity so the scale is readable in play.

The warehouse unlocks fleet contracts. Pick a job, read its constraints, choose and refit bots, use a short trial dispatch, and improve the plan using a visible result. Regular routes and offline income continue with the bots assigned to them. Contract challenges start when the player is ready, with free retries and a clear scoring breakdown.

**First challenge: Rush dispatch.** Deliver one bulky crate and several small parcels with two bots and one charging bay. A heavy bot handles the crate but uses more charge. A light bot can clear small parcels quickly. Choose route assignments and stagger departures to avoid a charger queue. The first run shows when parcels arrived and where bots lost time. A better plan can improve the score with the same fleet.

**More contract types:** Rough-road pickup rewards traction and range; limited-power jobs reward efficient routes and charger scheduling; delicate freight rewards a steady grip and a smoother route. Unlock earned sidegrades that give bots different strengths, such as grippers, battery packs, and wheel sets. Use the existing yard and fixtures. Add only constraints the player can see, understand, and respond to.

**Reasons to return:** Permanent contracts with personal bests, optional rotating variants with the constraints shown up front, and a fleet collection with earned liveries, signs, and display pieces. Use one first-clear reward per contract and improvement goals. Keep old bots viable through specialization. Avoid mandatory upkeep, longer repair timers, and stat inflation. Keep any paid economy boost out of scored trial rules.

Validate rush dispatch first with two bot roles, one charger, and readable parcel deadlines. Ask whether players voluntarily retry with a different plan after seeing their first result. Add variants once this challenge supports multiple plausible solutions.

## Rival standings

**Owner observation from Build an AI:** The leaderboard includes fictional competitors, looks the same across servers, and gives the player's trained model other models to beat. How the reference handles the client and server is unverified.

**Repair shop proposal:** Give each fleet contract a standings board of clearly labeled fictional rival shops. Each board uses the same rival roster, test conditions, and benchmark scores across servers. Show the player's personal best and the next rival above it. A first deployment posts the verified result. Replays let the player improve on the same conditions. Start with a small fixed roster. Add rotating contract variants later if they offer genuinely different constraints while remaining consistent across servers.

For the starter route compare successful completion and route time. For warehouse Rush Dispatch compare on-time parcels and charging delay under a shared fleet budget. Let the player see which result cost them the rank. Keep the display personal, but validate earned ranks and rewards on the server. Rival scores are fictional benchmarks. A real player leaderboard is a separate later option.

## Polish checks

**Owner observation:** Build an AI felt polished throughout the observed experience. UI and systems felt coherent, and the owner did not encounter obvious bugs.

Before adding content, finish one complete route from spawn through repair, proof, deployment and the first payment. Every action gets immediate feedback and a readable result. A failed action explains how to recover. Context prompts show only valid actions. Check the whole flow on mouse and touch, with audio off, and at gameplay camera distance.

- Miss a battery placement, interact rapidly twice, and walk away mid-action. Verify the player can recover and the physical state agrees with the UI.
- Leave and rejoin during calibration and after a reward. Verify the saved state, ready status, route assignment and exact balance. Repeated claims or inputs must not pay twice.
- Skip the deployment scene. Verify the same contract and route result as watching it.
- On adjacent plots, verify ownership and independent earnings. Inspect on a low-end phone before calling a large content slice ready.
- Before expanding, fix blockers, misleading prompts, unreadable controls, lost progress, duplicate payouts, and broken recovery in the tested path. Record remaining issues and do not claim untested cases are clean.

## Lighting direction

**Lighting reference approved by owner:** [[Build an AI - Reference study|Build an AI]]. Compare our early lighting pass to the garage bench around 0:15 and 4:50 in the walkthrough. Study the visible overhead fixture, warm wood, concrete shadows, and readable parts. Take matched views from bench height, inside the battery bay, and from the doorway. Use the footage to judge warmth and contrast by eye. Exact exposure and Roblox Lighting settings are unverified.

Use [[Brain/Skills/roblox-game-lighting/SKILL|Roblox Game Lighting]] when applying and testing. Proposed look: fixed soft late-afternoon daylight, with a warm key and cool shadow fill. Keep the shared street bright and use a warmer interior so the workshop feels inviting. Save distinct colors for diagnostics, supported by icons and labels.

- **Starter workshop:** Daylight through the roller door provides soft fill. A warm overhead work light makes the bench the focal point. Use a neutral task light at the tester and service hatch so port labels, battery orientation, and finish colors are readable. Keep side walls quieter.
- **Street and yard:** Make the door, bot lane, hill, and parcel drop readable from the bench. Light the test area evenly so wheel contact and climbing behavior remain visible. Use the same daylight for every plot.
- **Warehouse:** Soft light from above and warm pools over dispatch bays. The floor lanes, charging queue, and bay numbers stay visible from the entrance. Use status lights on busy hardware and reserve subtle bloom for actual emitters.
- **Deployment:** Show the bot crossing from the workshop into daylight on its first successful run. Keep any cinematic lighting local to the presentation and preserve clear gameplay exposure after it ends or is skipped.

Verify in Play at spawn, looking into the open battery bay, from inside toward the bright street, and facing the busiest warehouse bays. Compare lower mobile graphics and desktop and check full graphics for glare and bloom. First pass: one bench light and soft door fill. Set exact values after reviewing the actual materials and camera.

### Warehouse power and electrician

**Owner observation from Build an AI:** The small warehouse starts with four accessible ports and four unavailable ports. Hire an electrician to increase watt capacity first. Each additional port requires enough upgraded watt capacity, takes roughly three minutes to install, and has visible electrician animations. The expansion tops out at eight ports. These numbers describe the reference.

**Repair shop proposal:** The warehouse has two limits. Powered dock connections determine how many chargers or test stations can be plugged in. Electrical service capacity determines how much equipment can draw power at the same time. Show connected stations, live draw versus capacity, and the minimum service capacity needed to unlock the next dock. Hire the electrician to upgrade service, then commission the next dock. Keep existing routes running during the work and show the affected bay, estimated finish, and a visible progress state. The electrician checks the panel, routes cable, fits the connector, and tests the line. The station status changes visibly when work completes.

Give the player an immediate low-cost option such as staggering departures or slowing charging, and a permanent option through service and dock upgrades. If the draw would exceed capacity, queue the new charge and explain why. Place this system after players encounter a real charging bottleneck. Port counts, service ratings and durations for our version remain tuning decisions. Prototype one locked dock and the prerequisite at warehouse scale before committing to a full upgrade ladder.

## Simple actions, detailed feedback

**Owner observation:** Build an AI looks simple and still feels detailed. Apply this as the project's Minimalistic Modern rule: make the next action obvious and concentrate craft on the object, motion and consequence the player is about to see. Reveal deeper rules when a visible problem makes them relevant.

- **Battery:** One obvious placement action. The object supplies the guide rails, keyed connector, latch movement, click and clear status. The repeat lift proves that the detail had a purpose.
- **Electrician:** One hire action. The panel shows the prerequisite, then the character inspects, installs, and tests at the affected dock. Live status communicates the result during and after the work.
- **Warehouse:** A clear route and a small number of readable bays near the entrance. Interest comes from bots moving, queued charging and parcels leaving. Keep detail on the hardware players inspect. Expose a concise dispatch view as needed.
- **Interface and onboarding:** Show the immediate action and current outcome. Reveal diagnostics at the tester and load information at the panel. Retain plain language, readable labels and accessible feedback.

## Revised full-loop simulation

Latest dry run supersedes the earlier sample economy. Scripted and illustrative. Simulated an active-only player and a player who leaves for eight hours after assigning one bot to deliveries and another to calibration. No human retention, visual-quality, mobile-performance or multiplayer tests have been run.

- **Garage:** Spawn facing the warmly lit bench. Diagnose the battery using held idle and lift readings. Allow an early correct swap, recover a placement miss, and confirm on the same lift. See the bot make the first delivery across the street. A short range proof posts the first fictional rival result. Two progression milestones afford the small shop with five cash left in the sample.
- **Small shop:** The second dock is included. Fix the second bot by comparing wheel response instead of repeating a power test. Put A on a route and B on calibration. Returning after eight hours gives 120 in the example at 10 per ten minutes with a two-hour cap. The illustrative repeat claim gives zero. B is Ready to Deploy and begins its new route only after the player starts the proof demonstration. Active-only run is 15 short of the service yard and can make it up with two online deliveries. No overnight gate.
- **Service yard:** Test grip on heavier freight and assign bots by payload and range. A parcel can be late because of the wrong assignment. Let the rival result identify that cause. Sprint is useful between bays, and walking recovery leaves repair and income available.
- **Warehouse:** Open onto visible charging rows and outbound bays. Run Rush Dispatch with limited charger capacity. Staggering departures is an immediate fix. In the sample an additional 400 W dock would bring draw from 1,000 W to 1,400 W against 1,200 W service. The 1,600 W service upgrade permits it. Hire the electrician, show inspection, installation and testing, and let existing routes run during the job. A repeat dispatch shows the changed throughput. Both sample paths could afford the warehouse and the later electrical purchase.
- **Presentation and social:** Use one action and legible feedback at each point. Keep warmth and contrast on the bench, model visible hardware detail, and test muted, touch, and low graphics. A six-plot street is the multiplayer target. Rival benchmarks stay consistent across servers and shop state stays owner-specific. These are design checks, not validated performance.
- **Monetization:** Both sample paths progressed without a purchase. Show cosmetics outside repair steps. Treat boosts and the reference 99 Robux double claim as separate tuning ideas; no boost changes common scored trial conditions.

Main risks: too many milestone screens, reuse of the same highlighted part swap, and wait stacking across calibration and electrician jobs. Consolidate return into one view with free claim and readiness, show rivals on deployment results, and allow independent work to overlap while routes pay. For electrician timing, measure whether players have something useful to do during installation; the three-minute reference is not our target. Keep hands-on diagnosis, route planning, and electrical capacity as three distinct decisions. Prototype one polished repair, one visible paid delivery, and one substantially different next ticket before building later systems. Rival benchmarks are optional later.

## Commercial launch standard

**Owner goal:** Ship a complete, polished commercial game with sustainable monetization and the ambition to earn millions of Robux per day. Treat this as an ambition. No audience or revenue forecast has been validated. The first playable is an internal validation milestone on the path to a complete game.

| Area | Evidence before wider rollout |
|---|---|
| Economy and progression | Model and playtest free active-only, free returning, and paid paths separately. Track where income comes from, what each upgrade costs, rolling balances, time between meaningful choices, and property affordability. Stress-test missed claims, idle accumulation, fast progress, and boost combinations. Preserve a reasonable free route to the warehouse. |
| Retention and depth | Observe first repair completion and understanding, second-ticket curiosity, first return behavior, progress between properties, and voluntary warehouse replays. Interview players where behavior alone cannot explain why they leave. |
| Player-facing quality | Check all core inputs, accessibility cues, tutorial recovery, deployment skip, lighting and audio, mobile performance, and full-load neighboring plots. Validate prompts, saved progress, and payouts through complete sessions. |
| Monetization | Validate purchase descriptions and delivery, theme persistence, and the free experience before tuning progression boosts. Keep scored challenges comparable. Review applicable platform requirements when the offer is defined. |
| Reliability and operations | Exercise save failures, reconnects, repeated requests and purchases, offline settlement, and server restarts. Instrument key events and economy changes. Prepare ways to disable a broken offer or system, pause rollout, and restore a known working configuration. |
| Release and feedback | Use a small human test, then a limited release. Expand after the free loop, economy, purchases and persistence behave as intended and feedback is reviewed. Record what was tested, what failed, and how it was fixed. |

Sequence: prove the repair and first payout, verify the unboosted economy through the warehouse, test offline and monetization against that baseline, and validate the complete game under realistic device and server load. Keep the attention budget from the core design. Define numeric launch targets from actual cohort evidence as it becomes available.

## Numeric economy simulation

Deterministic design test in in-game cash, not measured player behavior. Finish means open the warehouse and complete the first proof contract. Each row buys at entry, queues any calibration, earns assigned-route cash during play, pays the one-time reward at completion, then switches the route rate. A shortage waits for route income, rounded up to a minute. No repeat job rewards or optional income are assumed.

| Step | Cost | One-time payout | Hands-on min | Calibration min | Cash/min after |
|---|---:|---:|---:|---:|---:|
| Starter battery repair | 0 | 420 | 12 | 0 | 12 |
| Range upgrade | 320 | 240 | 12 | 0 | 18 |
| Small shop with dock | 550 | 0 | 6 | 0 | 18 |
| Second bot wheel repair | 180 | 320 | 18 | 0 | 28 |
| Wet-route certification | 570 | 180 | 15 | 28 | 40 |
| Service yard | 1,320 | 0 | 8 | 0 | 40 |
| Bulky freight | 800 | 440 | 18 | 38 | 61 |
| Parallel dispatch | 300 | 620 | 20 | 0 | 77 |
| Warehouse | 2,520 | 0 | 10 | 0 | 77 |
| Warehouse proof contract | 460 | 850 | 16 | 20 | 90 |

During the three calibrations, the affected route accounts for 8, 12, and 15 cash/min respectively and stays paused during the modeled absence until deployment. In the offline scenario, take a four-hour break at each calibration, with up to one hour of baseline eligible route income per break. Test 2× online route cash, 2× calibration speed, zero direct progression effect for stamina and skins, and an optional separately purchased 2× claim. Fixed job payouts do not multiply. No stacking online cash with the offline multiplier. Online time includes repairs, online calibration, and cash waits. Calendar duration adds the twelve absent hours in the offline scenarios.

| Revised path | Online min to warehouse proof | Cash-only wait min | Total offline cash | Final cash |
|---|---:|---:|---:|---:|
| Free online | 243 | 22 | 0 | 4,876 |
| Free with three breaks | 143 | 8 | 6,600 | 8,052 |
| All passes online | 178 | 0 | 0 | 9,430 |
| All passes with three breaks | 135 | 0 | 6,600 | 13,166 |
| All passes with double claims on three breaks | 135 | 0 | 13,200 | 19,766 |
| Free online, income -30% and costs +20% | 319 | 98 | 0 | 2,622 |

The initial draft with a 120 range payout and 1,040 bulky freight cost forced 35 minutes of cash waits in free online play, including 11 before the shop and 18 before freight. Increasing the range payout to 240 and reducing the freight cost to 800 removed 13 minutes of cash waiting, but the revised path still waits 12 minutes before freight. An extreme failure test with route income disabled and prices 50% higher blocks the range pack outright, because the starter payout is 420 and the pack costs 480. Supply the first essential part or use a guaranteed recoverable fallback. A 90-minute cap with both offline multipliers stacked created 50,240 offline cash in the initial stress run. Even with an isolated one-hour claim, the double claim adds 6,600 cash and saves no online time in the tested paid path. Keep the paid claim out of launch scope until it offers value without flooding the economy.

Next tuning decisions: remove forced waiting immediately after a move or make earnings available through engaging optional work; keep room for a next action in the post-purchase wallet; validate the price and yield sensitivity with real time-on-task. The revised central result is 4h03 online free and 2h58 online with passes, faster than the earlier 6h/4h design target. Let the measured content set duration. Expand distinct work only if players want more of it.

### Cash-flow fixes and rerun

This revised dry run supersedes the previous numerical prices where specified. The small shop now costs 450 (was 550) and includes the second dock and the first wheel repair kit (was a separate 180). The service yard costs 1,200 (was 1,320). If short of the 800 bulky freight part, offer a one-time eight-minute load test using the existing bot, for 260 fixed cash plus concurrent normal route earnings. The free online player reaches the yard with 496 after the move and its opening tasks, earns 320 from existing routes during the test, and receives the 260 reward, entering the upgrade with 1,076. A starter range pack fallback is tested when route income fails and the player cannot afford the pack. Other inputs are unchanged. All passes are 2x online route cash and 2x calibration speed. Cosmetics and stamina have no modeled progression effect.

| Path | Online time to warehouse proof | Cash-only idle | Offline cash | Finish balance |
|---|---:|---:|---:|---:|
| Free online | 229 min | 0 | 0 | 5,152 |
| Free with three four-hour breaks | 135 min | 0 | 6,600 | 8,308 |
| All passes online | 178 min | 0 | 0 | 9,830 |
| All passes with three four-hour breaks | 135 min | 0 | 6,600 | 13,566 |
| All passes and three double claims | 135 min | 0 | 13,200 | 20,166 |
| Free, income -30% and costs +20% | 280 min | 51 min | 0 | 2,619 |

Base free path purchases the small shop at minute 24 with 34 cash left and opens the wheel job immediately. Yard load test replaces the previous passive wait with a distinct optional diagnostic. Both baseline free and paid paths clear all cash gates. The downside run still has 13 minutes to the small shop, 20 to the yard, 9 after its paid test, and 9 across the other gates. At zero route income and 50% higher prices, the range pack fallback works and the small shop is the next hard block. Before shipping, verify route settlement and test a repeatable earnings recovery path or guarantee essential milestone funding if routes fail. The paid double claim adds 6,600 cash with no modeled time benefit. Keep it out of the launch baseline. The all-passes offline path adds 5,258 finishing cash versus free offline at the same time, so test its effect on the later fleet economy before finalizing pass scope.

### Reference completion and retention

**Owner observation:** The owner reported roughly one calendar week of Build an AI progress including offline time, playing around two hours per day, and later clarified that they had not reached the fourth base. The full-game completion time is unknown. The owner also reported an 80+ minute average session and estimated 60%+ retention. The source, cohort, period, and day or definition of that retention metric are unverified. Treat the session and retention figures as hypotheses, not comparable targets.

Our free dry run reaches the first warehouse dispatch goal in 3h49m online or 2h15m online across three four-hour absences. That measures the first working warehouse, while the reference's fourth base and full endpoint remain unmeasured. Keep the warehouse as a major unlock and plan a distinct fleet mastery arc beyond it. Test whether players voluntarily return for a different contract before extending the total duration. Track calendar time to milestones, hands-on versus online idle time, the session duration distribution, and clearly defined D1/D7 return by cohort. Longer progress should come from new diagnoses, bot roles and dispatch decisions rather than extended idle waits.

**Base timing clarification:** Owner recalls approximately 30 minutes of active play plus offline progress for the first base change, one hour plus offline progress for the second, and three hours plus offline progress for the third. Fourth change not yet reached. Keep these as reported estimates. Whether the active times were cumulative or per tier and the duration of each offline interval are unresolved. Use the clear early benchmark to test a first meaningful property move around 30 active minutes, with an online-only path and offline progress helping. Compare later tiers after the timing basis is clear.

### Base move timing rerun

Used the revised economy and measured the purchase instant, before move/setup. Kept the owner's 30/60/180 minute active estimates as reference points. Their cumulative versus per-move interpretation and offline durations are unknown. The model below shows cumulative online minutes with cumulative hands-on in parentheses. An offline path takes a four-hour break before the first purchase and during each of two later calibrations. That gives 4/8/12 cumulative hours away at the three moves. The final warehouse proof is online. No route rates or prices changed.

| Path | Small shop | Service yard | Warehouse | Offline cash through move three |
|---|---:|---:|---:|---:|
| Free online | 24 (24) | 91 (63) | 183 (117) | 0 |
| Free + offline, 60 min eligible per break | 24 (24) | 63 (63) | 109 (109) | 3,960 |
| All passes online | 24 (24) | 77 (63) | 142 (109) | 0 |
| All passes + offline, 60 min eligible | 24 (24) | 63 (63) | 109 (109) | 3,960 |
| All passes + offline + double claims | 24 (24) | 63 (63) | 109 (109) | 7,920 |
| Free + offline, 30 min eligible per break | 24 (24) | 63 (63) | 109 (109) | 1,980 |
| Free + only first break, 30 min eligible | 24 (24) | 91 (63) | 175 (109) | 540 |

Free offline hands-on time between moves is 24, 39 and 46 minutes. Against a cumulative interpretation, the first two moves are close to the reference and the third is 71 hands-on minutes earlier. A per-move interpretation would make both later reference milestones much longer. Do not add idle timers to close either gap. Keep the first move as a test target around 25–30 hands-on minutes. If the warehouse arrives too soon in human play, add one distinct dispatch or specialization milestone between the yard and warehouse. Compare time since the previous move separately from cumulative time.

With identical breaks, both passes paths get each property at the same online time as free. The passes-online path still saves 41 online minutes on the warehouse move. The 30-minute offline cap test cut credited cash in half with unchanged move timing, and the paid double claim added currency without speeding up any move. Test the smaller cap and keep the paid double claim outside launch baseline. A single early break produces a result closer to the free continuous path, so the three-break example is not a prediction of a typical player.

## D1 and session-length targets

Owner targets: 50% or higher retention, interpreted here as Roblox D1 for new-player cohorts, and 80 minutes average session time. These are ambitious goals to validate. A simulation cannot establish either. Track Roblox session mean alongside median, first-session survival, real hands-on activity, cash stalls, and new versus returning session lengths so idle time or a small group of long sessions do not drive design decisions. Roblox definitions: [Retention](https://create.roblox.com/docs/production/analytics/retention) and [Engagement](https://create.roblox.com/docs/production/analytics/engagement).

Proposed early experience plan to test:

- By roughly 10 minutes: reproduce the fault, fix it, prove it and watch the first payout. The last economy simulation budgeted 12 minutes for starter work; shortening onboarding means reducing steps and retesting the pace.
- Around 25–30 active minutes: buy the small shop and immediately use its included dock and wheel kit. Preserve the continuous free path. Give a slow route a paid bench recovery task instead of a cash-only stop.
- Around 30–55: wheel diagnosis and choosing two bot assignments. Give players their first meaningful setup choice, such as light freight versus range. It should change what the bot does.
- Around 55–80: prepare a distinct yard contract or try a fleet challenge. The player can advance or park a pending calibration and leave with an obvious next job. Do not block immediate job access behind calibration. Avoid adding systems solely to fill these minutes.
- Return: one screen for free cash claim and ready equipment, then one click into the queued proof test or next job. Test a reason to return beyond claiming, using the existing bot and a different challenge.

Instrument first fault test, repair passed, first paid delivery, move purchase, second job opened/completed, cash blocked, calibration queued, offline claim, and post-return proof started. Compare by device and acquisition cohort. Test one change at a time. Prioritize first repair and payout drop-off, then the small-shop drop and next-session opt-in. Do not tune prices or paid offers to cover a weak free experience.

## First 80 minutes and next-day return

Scripted free-player dry run with the current cash inputs. This does not estimate player retention or session length. The proposed first payout occurs by minute 10 inside the existing starter segment; remaining starter handling and the range upgrade keep the small-shop milestone at minute 24. At minute 24 the player buys the shop with 34 cash left. Setup takes six minutes. The second repair runs from 30 to 48: reproduce the drift, compare left and right wheel response, replace the drive unit with the included kit, then verify on the same marked lane. Cash at 48 is 786. Four minutes to compare dispatch choices leaves 898 at 52.

| Path | Outcome |
|---|---|
| Keep both bots on local routes at 28 cash/min | 1,682 cash at minute 80. No new capability is ready. If the player can only watch, minutes 52–80 are empty. Give the same dispatch station a short live route-planning trial and show a meaningful difference in parcel outcomes. |
| Spend 570 on wet-route preparation at minute 52 | While one bot calibrates, the other earns 20 cash/min. The 28-minute calibration ends at 80 with 888 cash. With the currently modeled 15-minute proof, the player sees the upgraded route only around 95. Put a playable comparison early in the session and test a shorter first proof rather than front-loading this wait. |
| Queue wet calibration, leave at minute 60, return next day | Leave with 488 cash. Calibration completes 20 minutes into the absence. A 30-minute cap credits 600 from the running route. Free claim brings balance to 1,088. Ready to Deploy is the main action. Completing the current 15-minute proof and earning the 180 fixed reward brings cash to 1,568, enough for the 1,200 yard. Check repeat claim and skip behavior in implementation. |
| Leaves after first repair or first delivery | No calibration is pending. On return show the earned route cash and a different work order at the bench. A second repair preview should already be visible in the first session. |

Likely exit moments: before the first payoff if the tutorial dictates too many steps; at the first move if setup is admin rather than instantly usable; during an 18-minute wheel job if it repeats the battery sequence without a readable new clue; at the fleet screen if both choices are presented simply as higher/lower rates; after queueing calibration if there is no optional activity; immediately after offline cash if the return screen cannot take the player straight to the next job or proof.

Recommended pre-build changes: hands-on wheel test starts immediately at the new shop. Prototype a short left/right comparison and an early visible straight-line proof rather than targeting 18 minutes just because the economy model budgets it. Make local dispatch and specialization two legible goals, with a quick route-planning trial using existing tools. Let players take a break after assigning calibration. On return, combine claim and readiness in one view and put the proof at the bench in one action. Measure time to first payout, voluntary second ticket opens, actions after calibration queues, and starts and completions of the first post-return task. Rerun the economy against measured timings before treating any duration as a target.

## Redesigned first session

This numbered first-session proposal supersedes the earlier wheel, wet calibration and yard inputs in the first-session dry runs. The full warehouse economy has not been rerun against these changes. Times and cash are design inputs and simulation results, not human data.

1. **0–24 min, garage.** First repair gives 420 fixed cash and starts a 12/min route at minute 10. Range pack costs 320 and proof rewards 240 and increases route income to 18/min. Small shop costs 450. It includes the second dock and wheel kit.
2. **24–42 min, setup and wheel repair.** Six minutes to settle into the shop, then a 12-minute second repair budget. The bot steers straight empty but drifts left with a parcel. The player clicks two roller tests and compares their speeds before fitting the included drive module. The same marked path proves the fix. Pay 300, and the second bot raises combined local earnings to 28/min.
3. **42–48 min, immediate fleet trial.** Use the same dispatch station and two bots to try a short local split and a sample of the wet slope. Show small parcels per route and what happens to traction on the slope. Both assignments must be understandable from the visible deliveries. Trials require no purchase and have no stakes.
4. **48–66 min, local choice.** Use both bots to clear two pickup windows, watch a queue form if they arrive together, and stagger one departure. Two phases take 10 and 8 minutes and award 140 and 100 fixed cash. Retain the 28/min route pair. Qualify the yard through successful parallel dispatch.
5. **48–76 min, wet choice.** Rain kit costs 480. Calibration takes 12 minutes while the untouched local route earns 18/min. Offer an eight-minute depot rescue job using that bot for 140, then allow reassigning or a route trial during the last four minutes. The six-minute wet proof pays 180 and increases combined route income to 40/min. A ten-minute two-route contract rewards 120 and qualifies the yard. Allow pausing after the rescue and keep the ready bot available on return.
6. **Yard costs 1,450.** Both dispatch paths qualify it. If cash is short, offer an optional paid six-minute job for 220 plus ordinary assigned-route income. Model this as a fallback at both property gates. Do not build repetitive recovery jobs as the normal path. Paid boosts apply to online route income or calibration only. Fixed payouts, offline settlement and scored trials keep the same rules for free and paid players.

| Simulated path | Online minutes to yard | Cash just after purchase |
|---|---:|---:|
| Free local | 66 | 144 |
| Free wet, continuous | 76 | 84 |
| Free wet, leave at 56 and return next day | 72 | 552 |
| 2x online cash and 2x calibration, wet continuous | 72 | 1,324 |
| Both boosts, wet next-day return | 72 | 1,864 |
| Free local, income -30% and prices +20% | 84 | 321 |
| Free wet, income -30% and prices +20% | 94 | 200 |
| Free wet, same stress with a next-day return | 84 | 140 |

In the free next-day example the player leaves with 654 cash at minute 56. Calibration completes four minutes into the break. A 30-minute cap settles 540 offline cash on the ongoing 18/min route, and the claim opens at 1,194. The player can immediately run the six-minute proof, then take a ten-minute two-route job. Ten or sixteen minutes of return play should be tested as content, not required wait.

Failure cases: the stress runs need one optional parcel test before the small shop, and one or two paid recovery jobs before the yard. At zero recurring income the rain kit becomes unaffordable. The local path still reaches the yard in 96 minutes but repeats four recovery jobs. Before launch, surface a visible route retry and test a durable recovery loop. The normal online wet path still has a four-minute seam after the rescue job, so verify that real players find useful action there or adjust the calibration to fit the job. The two hands-on choices can reach the yard at different times while remaining valid. Test whether players see why the rain kit is useful later instead of treating local dispatch as the sole best option.

## Full economy rerun after first-session redesign

This dry run extends the redesigned 66-minute local or 76-minute rain path to warehouse proof. All times, prices, earnings, and fallback values are design inputs or computed outputs. Maintained the earlier warehouse price of 2,520 and final proof setup of 460. Both offline paths use one overnight return during early rain calibration and one later break during freight calibration. Each cap credits at most 30 minutes of the unpaused route, without online boost. At baseline this credits 540 + 840. Stamina and cosmetics have zero modeled impact. Double claims are a comparison only.

1. **Fix free-player freight blockage.** At yard setup completion the free local player has 368 and the free rain player has 404. A separate 800 starter freight fixture stops both paths. Include basic freight tooling in the 1,450 yard purchase, then progress to a paid freight proof. Preserve a separate expansion choice for optional specialized fixtures later.
2. **Fix property shortfalls.** Before an unaffordable required purchase, use an eight-minute paid commissioning job at an existing station, for 480 plus regular eligible route cash. Do not require the job for a funded player. The modeled 30 percent yield drop and 20 percent cost inflation adds one before the small shop and one before the yard on the continuous rain path. Distinguish the jobs by existing mechanics instead of repeating identical filler.
3. **Preserve progression on verified route failure.** Surface a route retry. In the zero-income stress test, a one-time paid existing-facility task covers a required milestone's exact remaining amount with a purchase-only voucher tied to that milestone. The model uses eight minutes for small gates and twelve for large ones. It adds no spendable cash and cannot repeat for the same gate. Validate stopped routes and the funding rule separately in implementation. A user choosing to park a healthy route is separate from the outage test.
4. **Defer paid double claims.** In this run the paid double adds 1,380 cash and does not accelerate the warehouse purchase or proof. Test a 1.5x online cash proposal separately from 2x calibration. At the tested gates it reaches the same milestones as 2x cash but finishes with less cash. These are different product choices and no offer or price is committed.

| Path | Yard minute | Warehouse purchase minute | Warehouse proof minute | Cash at proof |
|---|---:|---:|---:|---:|
| Free local online | 66 | 150 | 196 | 4,116 |
| Free rain online | 76 | 160 | 206 | 4,824 |
| Free rain with two offline breaks | 72 | 118 | 164 | 5,068 |
| Both 2x passes online, rain | 72 | 137 | 173 | 9,870 |
| Both 2x passes + two offline breaks, rain | 72 | 118 | 154 | 10,186 |
| Both 2x passes + breaks + double claim | 72 | 118 | 154 | 11,566 |
| Free rain, 30% lower yield and 20% higher prices | 92 | 176 | 222 | 2,664 |
| Free local with zero route income and targeted outage vouchers | 86 | 182 | 236 | 850 |

All table times are cumulative online. Offline calendar time depends on when the player returns and is additional. The outage rain path also completes in the model at 254 with five gated commissioning tasks, including the optional rain path; prefer recommending local when the route is down. With 1.5x cash and 2x calibration, paid online proof stays at 173 and finishing cash is 6,735 rather than 9,870. Paid offline proof stays at 154 and finishes at 7,317 rather than 10,186. Benchmark warehouse power separately because the first proof defines this run's finish. Before pricing passes, measure hands-on durations, verify settlement and recovery behavior, and test whether surplus skips subsequent fleet purchases.

### Reference warehouse prices

**Owner observation from Build an AI:** The small warehouse cost 750,000 in-game cash and the big warehouse was approximately 35,000,000. This is about a 46.7x price jump. The income rates and intermediate economic milestones are unverified. Raw prices alone cannot establish affordability or time to buy.

Our working warehouse currently costs 2,520 in the sample model. Treat that as the first warehouse tier. If we add a larger depot later, first test whether additional bots, stronger contracts, and power/dispatch improvements provide meaningful throughput gains. Compare the free-player cash gap after reserves to sustainable route income and the number of distinct milestones available while saving. A literal 46.7x multiple would cost 117,600, equivalent to about 21h47m to earn from zero at the sample post-proof rate of 90/min before any new revenue. That illustrates why the ratio needs a separate endgame economy model. No big-depot price is set.

See [[Robot Repair Shop - Psychology, design and marketing study]] for motivation research, presentation rules, acquisition tests, and monetization.

## Campaign goal and finale

Proposed destination for the campaign: restore enough capability to run the district's biggest delivery shift. A recognizable dispatch board at the shared depot previews this goal during the first paid delivery. It shows the working starter route and three pending delivery capabilities, such as tight-street deliveries, bulky freight, and wet-slope deliveries. Each is demonstrated by a real contract along the property path. Buying a warehouse opens the final shift; completing the shift ends the campaign.

**Final shift proposal:** One freight delivery, one wet-slope delivery, and a set of small depot parcels share a charger and a dispatch window. The player selects their own bots and handles assignments and departure order. The starter bot can still run the small parcels. On failure, show the specific late parcel or queue and allow an immediate retry. Reuse existing mechanics and add no final-only puzzle, mandatory wait, purchase, or paid score advantage.

**Payoff:** One brief skippable scene shows the player's fleet crossing its routes and the last delivery reaching the district depot. The board changes to District Certified and grants a permanent shop sign and livery. Keep the restored fleet, shop, and routes. Continue with optional fleet contracts and rival benchmarks, so finishing the story resolves the first goal and opens a place to use the fleet.

**Motivation test:** Can a player who has finished the first delivery explain what they are working toward and name the next capability that helps? Near the warehouse, do they attempt the final shift before seeing its reward? Use this as a proposed campaign endpoint. Studio was inspected and remains unedited at the time of this note.

### Show the rivals in the world

Keep the existing fictional rival standings and present them at the shared depot. One physical board shows the next rival, the player's personal best, and the gap. Give recurring fictional shops distinct silhouettes and liveries that reflect their strengths. An optional floor-level rival replay shows a verified benchmark on the same lane or charging bay, using a subtle outline and name label. Reuse the dispatch scene and board. Use a local replay or split-time markers so rival traffic does not interfere. Do not present computer benchmarks as real users.

Example: Switchback Works runs the hill in 41 seconds versus the player's 48. The board attributes six seconds to waiting at the charger. Let the player watch the rival launch staggered from the depot or see its split times reduced-motion. Replaying the benchmark is optional. The final shift is won by meeting the published district requirements; beating the top fictional shop is a distinct optional mastery result. If real-player competition is later requested, a separate weekly standard-fleet board can compare the same loadout and contract, if it adds value. Keep the first playable focused on the battery repair and one optional visual target rather than building the full board.

## Badges and achievements

Proposed initial set. Badges mark moments the player can explain, and use events that exist in the core design.

| Badge | Trigger |
|---|---|
| Back in Service | The starter bot completes its first paid delivery after the repair and proof lift. |
| Open for Business | The player makes the first property move and launches a route from the new shop. |
| District Certified | The player's fleet completes the final district shift. Grant the existing campaign sign and livery at the same milestone. |
| Beat the Benchmark | Optional mastery badge for beating the top named rival in the standard final contract after that feature is validated. Common rules and no paid scoring advantage. |

Launch with the three campaign badges. Add the optional mastery badge if the rival board ships. Keep the depot's existing contract board and shop sign as the visible record in the world. No separate achievement currency, required checklist, permanent badge HUD, or daily badge streak. Use a single low-key confirmation at each milestone and combine it with existing presentation. During the first playable, verify the first paid delivery feels complete before adding the badge UI.

## Gifting

Proposed after direct purchases are verified. Add a single Gift action to eligible store items. Start with one cosmetic theme and a bot shell. Choose a recipient, show item and price, and confirm. Use a developer-product purchase to credit one item-specific gift to the buyer from the verified receipt, keyed by purchase ID. Then deliver the gift through the game's saved inbox with retryable, once-only fulfillment. If the person leaves or becomes ineligible, keep the paid gift safe for later delivery or another eligible recipient. Check owned or already-pending gifts before purchase and again on delivery. Test buyer disconnect, recipient offline, duplicate receipts, save failure, and concurrent gifting.

Normal game passes use Roblox ownership. The documented pass purchase prompt takes the purchaser and pass ID and does not expose a separate gifting recipient. A later gift version can unlock the same in-game perk through a separate game-owned grant. Label it accordingly and display it beside live platform pass ownership. Keep random crates and cash boosts outside the first gift catalog pending balance. Use the shop and one inbox notice, without a permanent gift HUD.

Sources: [Roblox MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [Roblox developer products](https://create.roblox.com/docs/production/monetization/developer-products), [Roblox passes](https://create.roblox.com/docs/production/monetization/passes).

## Community, favorites, and ratings

1. **Community.** Give the group a continuing purpose: patch notes, previews, and announcements for optional fleet challenges. Put a Join Workshop Community action on the depot board, available after the first paid delivery. Use the Roblox group join prompt only when the player selects it. Keep all core rewards and progress available without membership.
2. **Favorites.** Put one quiet optional reminder after a real milestone or in the game description, where bookmarking has a purpose. Connect it to a concrete return plan such as a ready bot or an upcoming challenge. Avoid repeated prompts and vote or favorite reward gates.
3. **Votes.** Treat 95% positive as an aspiration. Deliver the first repair shown in promotional material, prioritize first-payout completion and mobile usability, and offer a simple issue-report entry with neutral wording. Read vote count with positive share and context from complaints, errors, and funnel drop-off. Use a broad sample and avoid buying, rewarding, or filtering votes.
4. **Ads and organic discovery.** Budget small ad tests after the initial path is solid. Monitor sponsored and first-acquired organic Home Recommendations separately. Roblox says ads can accelerate consideration, but users first acquired through ads do not contribute to Home Recommended for You ranking signals. Favorites can help users rediscover the game; public documentation does not establish favorites or positive votes as a direct recipe for sustaining recommendations. Track first-play bounce at the under-60 and 61–180 second segments, qualified plays, play days, and D1/D7 by source. Increase spending only when the paid test has a clear objective and review the organic series separately after it ends.

Sources: [GroupService](https://create.roblox.com/docs/reference/engine/classes/GroupService#PromptJoinAsync), [Roblox Discovery](https://create.roblox.com/docs/discovery), [Discovery FAQ](https://create.roblox.com/docs/discovery-faq), [Acquisition analytics](https://create.roblox.com/docs/production/analytics/acquisition).

## Cosmetic catalog and collections

1. **Evergreen catalog:** Sell one signature bot shell and its matching shop theme separately and in a clearly itemized bundle. An example is Road Crew: safety-orange shell with visible striping, numbered bay plates and a matching shop sign. Add a small paint/decal kit as the entry option. Preserve shop theme style across property tiers and show the actual corresponding preview. Display the true purchase price from Roblox for managed-price offers.
2. **Collecting:** Use one optional collection shelf with preview, Equipped, Owned and a plain acquisition label. Use the same visual grammar for earned, shop and seasonal. Give district-earned liveries and a restored original bot's serial plate meaning through their associated contracts. Keep paid cosmetic rarity independent of combat, route speed, earning rate and proof score. Bundle or collect only objects that are visibly useful as display or equipped cosmetics.
3. **Seasonal releases before hard-capped stock:** A seasonal variant can have a clearly announced real sale window and accurate return language. Evergreen alternatives remain purchasable. A true numbered limited run is a later experiment for a distinct cosmetic, with reliable global stock, once-only fulfillment, visible rules and no misleading countdowns or surprise restocks. Defer resale/trading. No limited stock for required parts, or paid rolls in the starting catalog.
4. **Measure:** Place one voluntary storefront after players see a bot earning. Test preview, purchase and equip separately, and measure whether buyers still use an item after a week. Compare the shop's free-player progression and satisfaction before and after release. Keep gamepass multipliers as a separate economy experiment. No catalog price or demand estimate is committed.

Sources: [Roblox monetization](https://create.roblox.com/docs/production/monetization), [Monetization foundations](https://create.roblox.com/docs/production/game-design/monetization-foundations), [Regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing), [Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items).

## First Studio build and working title

Recommended working title for testing: **Fix a Bot**. It communicates the first action in three words and reads quickly on a small tile. **Bots Back in Service** describes the payoff but is longer and slower to parse as a title. **Robot Repair Shop** is a plain descriptive benchmark for a blind title test. Compare player guesses about what they will do before showing a thumbnail. Pair the working title with an accurate description that mentions running deliveries and building a fleet. A focused indexed search found no exact Roblox experience match for Fix a Bot. Nearby results included robot-building and repair games, plus the unrelated Fix-A-Bot teaching activity. This is a limited collision check, not name clearance. Reference: [Roblox metadata best practices](https://create.roblox.com/docs/production/publishing/publish-games-and-places).

Built the greybox in Place1: work order, failed lift with 24 V idle and 13 V under load, carry and tray return, battery seat, successful proof lift, dispatch and a one-time 420 cash payout. Ran the server action handlers with a Play avatar, tested out-of-order dispatch and duplicate payout, and verified the client work order displayed the cleared delivery and balance. Studio returned to Edit. The new place requires a first save dialog. An installer was preserved in the chat outputs. This slice uses temporary Studio geometry and session-only cash. The measured Blender art, audio, mobile interaction test and publication remain future work.

**Owner confirmed title: Fix a Bot.** Reconnected after the Studio restart and verified the saved RepairWorkshop model in the cloud-backed place 81447796850021 (universe 10784644174).

Loader 01 Gemini reference sheets and verified greybox measurements → [[Fix a Bot - Loader 01 measurement check]]. Use the written check for the wheel count, axis dimensions, and proposed battery pocket before Blender.

## Second repair playable

After the first 420-cash depot delivery, the work order previews a bot that pulls left with a parcel. Accept at the workshop to reveal the second Loader and its service lane. The same lane control runs an empty pass and a loaded pass. Empty travel is straight while the unrepaired loaded path moves 1.35 studs left. Two bench controls let the player read the loaded rollers in either order. Left reads 42 RPM and right reads 120 RPM. Pick up the supplied drive assembly and snap it into the left bay using the existing mouse or two-tap fit preview. Repeat the lane test. The loaded path now stays straight and the repair pays 300 once.

Studio validation: desktop mouse played both jobs, tested right first and verified actual movement during the fault and proof. Galaxy A06 touch emulation played both jobs, tested left first, verified preview before the snap and zero loaded lateral drift after the fix. Repeated input after proof left the balance at 720. The touch spare pickup needed one retry after automated repositioning. Phone layout fit in the tested landscape viewport. Save recovery snapshot is ServerStorage.RepairBeforeWheelJob.
