---
tags: [roblox, game-design, marketing, research]
created: 2026-12-11
---
# Robot Repair Shop — Psychology, design and marketing study

Companion to [[Robot Repair Shop - Game design]] and [[Minimalistic Modern]]. Applies findings to the existing scope. The proposals below are hypotheses to test with players.

## 1. Psychology and game design

Research on game motivation associates perceived competence and autonomy with enjoyment. For the first repair, show the failed lift, let the player run the diagnostic, and hold the idle and load readings side by side until dismissed. Offer the first hint only on request or when stuck. The hint points to the difference before naming the part. Let an early correct repair proceed and verify it on the same lift. For the second repair, use a drift that appears under load and compare left/right wheel response, so the player learns a different way to diagnose. Source: [Ryan, Rigby and Przybylski](https://selfdeterminationtheory.org/SDT/documents/2006_RyanRigbyPrzybylski_MandE.pdf), [Roblox onboarding techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques).

Give players two plausible dispatch choices after the wheel repair. Local deliveries use the fleet they already own. Wet-route specialization makes a new capability visible, with the cost and lost income during calibration shown in advance. Put the next claim and ready equipment together on the return screen. Seeing another player's working fleet from the shared street can give players a goal without requiring a social system.

Adjacent public listings show why diagnosis alone needs a sharper pitch. [Repair It!](https://www.roblox.com/games/93430010633886/Repair-It) already pitches diagnosing and fixing varied faults; [Mechanic Legends](https://www.roblox.com/games/9265443535/Car-Mechanic-Simulator) pitches detailed disassembly and customization. Those observations come from public game pages. Their live funnels, conversion, and revenue were not audited. Our differentiator to test is that the machine you fix visibly goes to work, and changing its build changes the job it can do.

## 2. Visual design and GUI

Use one visual language across the shop sign, work orders, tester, route cards, and store. Warm workshop lighting, a muted equipment palette, a clean sans-serif, and functional status accents. Use simple line icons for controls and consistently lit Blender renders for part and cosmetic icons. Check the phone layout first. One contextual action, one current objective, compact earnings, and diagnostics at the tester. Keep price next to the offer, use a real disabled reason, pair color with a label and icon, allow larger text, and adapt the hint to touch or controller input. References: [[Brain/Skills/roblox-ui-pro/SKILL|Roblox UI Pro]], [Roblox accessibility](https://create.roblox.com/docs/production/publishing/accessibility), [Roblox input](https://create.roblox.com/docs/input).

Prototype surface order: work order → tester → route result → return claim → cosmetic shelf. Reuse the same control styles. Keep the shop out of the active repair path.

## 3. VFX, animation and audio

| Event | Proposed treatment |
|---|---|
| Pickup and seat | Below roughly 0.3 seconds for the final snap as an initial timing target. Component slides along guide rails, latch seats, and one tight sound confirms contact. |
| Failed lift | Fork strains, pauses and drops back into a safe rest. Motor pitch falls and the tester holds the reading. |
| Successful lift | Match the failed lift framing and trajectory. Let the motor continue and finish with a stable parcel placement and a labeled pass. |
| First deployment | Optional brief shot of the bot crossing the garage threshold, delivering, and showing the result. Skip or reduce motion with the same outcome. |
| Routine delivery | Small in-world acknowledgement and one status update. Keep the camera still. |

Keep cues local to the object. Key tool and latch sounds to animation contact and budget VFX for multiple plots. Validate reduced motion, audio muted, and mobile graphics. Timings are initial art targets. Sources: [[Brain/Skills/roblox-vfx-reveal/SKILL|Roblox VFX and reveals]], [Roblox animation events](https://create.roblox.com/docs/animation/events), [Roblox performance guidance](https://create.roblox.com/docs/performance-optimization/improve).

## 4. Marketing tests

Working pitch: Fix broken robots. Put them to work. Grow your workshop into a fleet depot.

1. **Storefront A, diagnosis:** Recognizable bot struggling with a parcel, a readable fork, and a strong silhouette. Ask viewers what the game is about from the thumbnail at phone size.
2. **Storefront B, progression:** Same bot leaving a starter workshop with the active depot in the distance. Use real gameplay or accurate staged captures for both concepts.
3. **Short clip:** Failed lift immediately, latch and tester as the middle, successful lift and delivery as the payoff. Make a second clip around the workshop-to-depot transformation. Start with 12–18 seconds as an experiment. Avoid promising features absent from the build.
4. **Measure:** Qualified play-through and first-repair funnel matter alongside raw clicks and clip views. Compare variant playtime and first payout completion, then D1 by cohort when mature. Use attribution links or codes for small creator tests where supported, with a clear paid disclosure if sponsored and owner approval before outreach or spend. Keep a small test ahead of paid scaling. References: [[Brain/Skills/roblox-organic-marketing/SKILL|Organic marketing]], [Roblox thumbnail analytics](https://create.roblox.com/docs/production/publishing/thumbnails), [Roblox discovery](https://create.roblox.com/docs/discovery).

## 5. Monetization psychology

Use identity and visible ownership. Offer a previewable workshop theme, a compatible bot shell, and a clearly itemized matching bundle. Have at least one earned livery alongside the paid options so personalization is part of play. Show what carries across properties, the complete price, and the owned state. Keep prices and limited claims honest. No paid interruption on failed repairs or on the free offline claim.

Defer random parts crates and doubled offline claims. The warehouse simulation found no completion-time gain for doubling claims, while balances grew. A 1.5x cash candidate with 2x calibration matched the 2x cash route's timing in that simulation and left less surplus. Evaluate any progression pass after the free loop is measured. Roblox distinguishes one-time passes from repeatable developer products and requires outcome/odds disclosure and per-user eligibility handling for paid random items. Sources: [[Brain/Methods/Monetization psychology (study of top games)|Monetization psychology method]], [Roblox monetization](https://create.roblox.com/docs/production/monetization), [Paid random items guidance](https://create.roblox.com/docs/production/monetization/paid-random-items).

## 6. Test order

1. Validate the failed lift, readable clue, battery seat, proof lift, and visible payout. Watch where the player hesitates.
2. Test whether they choose the wheel ticket before seeing its payout, then whether they can explain why each bot should take a different route.
3. Capture one real clip and two accurate thumbnail concepts from the working slice. Compare whether they attract players who complete the first repair.
4. Test cosmetic previews and purchase clarity after the free path demonstrates value. Compare new and returning cohorts against the 50% D1 and 80-minute goals when enough observations exist.

No new gameplay feature is required for the research pass. No price, acquisition spend, benchmark or conversion forecast is assumed.

## 7. Research-informed simulation

Scripted presentation and economy walk-through, not human play. Existing economy and contract assumptions held fixed except in an isolated early calibration test. The new craft and marketing hypotheses have no measured impact on retention.

1. **Diagnosis creative.** The first failure, idle/load comparison, physical latch, identical proof lift, and first route are in the first ten modeled minutes. Check that the symptom appears soon after spawn and that the first hint points to the reading. In a muted touch walkthrough, the player needs a visible seat state and a recovery tray. Marketing should show this real sequence.
2. **Progression creative.** The first upgrade exists at minute 24 and wheel proof at 42. A thumbnail showing the big depot alone risks promising a first-session scene the player cannot reach. Use the working garage as the main frame and show the depot as the goal. Track first payout and second ticket open by variant as well as clicks. No thumbnails were tested.
3. **Early fleet seam.** The paid eight-minute rescue job ends at 56, while 12-minute calibration finishes at 60. Tested eight-minute first calibration so both end at 56. Free rain proof moved from minute 66 to 62, warehouse purchase from 160 to 156, warehouse proof from 206 to 202, and finish cash from 4,824 to 4,752. Both versions clear every purchase on the base path. Reserve longer calibrations for later if useful parallel work is available.
4. **Return.** On the same offline schedule, free rain player leaves at 56 with 654 and returns to 540 claimable and Ready to Deploy. Claim makes 1,194; proof at cumulative online minute 62 yields 1,482. Put Deploy next to the free claim. Keep the paid storefront outside the return flow.
5. **Passes.** On the unchanged two-break schedule, free rain finishes at 164 online minutes and 5,068 cash; 1.5x online cash plus 2x calibration finishes at 154 and 7,317; 2x both finishes at 154 and 10,186. Avoid using these outcome estimates as pricing evidence. Keep all offline claims at the baseline rate. Weak routes/high prices still pass the warehouse at 222 online minutes with two commissioning jobs, and the zero-route local stress version at 236 with vouchers. These cases remain implementation tests.

Suggested prototype changes: first calibration fits the rescue job, one clue at a time, confirm placement in world and on the tester, and offer a clear paid-vs-earned cosmetic preview after the player sees the shop work. Optional placement of that preview must not delay the starter sequence. Verify with new players who arrive with each storefront expectation, especially touch players, then track whether they open the second job voluntarily.

## 8. Creator filming test

Build shareable story beats into the existing game, with an immediate visual problem, a player decision, and a visible result. No creator-only progression is needed.

| Format | Honest clip prompt | Existing setup |
|---|---|---|
| Quick diagnosis | Why does the robot shut off only when it lifts this parcel? | Fork fails, tester comparison, latch, same parcel delivered. |
| Challenge | Can two bots finish Rush Dispatch with one charger? | A visible missed parcel and a queue on the first attempt, then a different departure plan and the result. |
| Progression story | Can the first bot still help on the final shift? | Show the original bot leaving the garage, then the same bot working alongside a fleet. |
| Community spotlight | How did this player build a recognizable fleet? | Tour an actual plot and show its earned livery, theme and role assignments, with permission if featuring another player's footage. |

Before outreach, give an unscripted new player the controls and watch whether they explain their decision and voluntarily attempt the next contract or a second dispatch. Check whether a muted capture communicates the conflict and result. If a creator can only film a purchase, timer, or menu, improve the on-screen decision or consequence rather than adding systems. A simple creator kit can contain public game link, accurate short gameplay capture, one-line pitch, challenge suggestions, and an explicit sponsorship disclosure reminder if paid. Start with creators whose recent audience watched hands-on sims or challenge runs. Track referred players, first repair completion and next-day return where attribution is available, with views as context. No creator contact or spend is authorized by this design. Sources: [Roblox creator strategy](https://create.roblox.com/docs/get-started/strategies), [FTC disclosure guidance](https://www.ftc.gov/business-guidance/resources/disclosures-101-social-media-influencers).
