---
tags: [gymarc, plan]
---
# STEP 1 "Start of the game": plan (dup-systems, 9 Dec)
MASTER list STEP 1, items 2 and 3. This is a plan only, sent to the founder before any build.

## What we already have (checked in the scripts)
- **"Why" intro: mostly built already.**
  - FutureYouIntro (built today): you at the max build, a crowd, TAP TO LIFT, "THIS IS YOU... IN A FEW HOURS".
  - It snap-cuts to Benny's short intro (IntroCutscene.PlayShort): the skinny you at the Starter Gym, Benny's taunt "Go home, twig!".
  - Both play once per save and PLAY skips both.
- **Coach:** Coach Dex's box (CoachDialog, top centre, portrait + line + "+750 AT THE END") plus the band line and the SKIP pill.
- **Floor guide:** GuidePath already draws glowing **gold** chevrons on the floor to the target, with the gold marker and the GO button. At the start the camera goes high to show them.
- **Step bar for reps:** the REP CARD ("3 / 5 REPS") on a machine.
- **Missing:**
  - a sense of "how far through the first workout am I" (the whole-tutorial step bar Power Lifters has);
  - the bully -> gym "why" at the moment the player gets control (Benny's taunt ends, then a busy HUD);
  - the arrows don't read as "walk here" at step 03, where 9% are lost.

## Plan
### A. The "why", no new cutscene (small)
1. Keep FutureYouIntro -> Benny's taunt as they are.
2. Add **one closing line** to Benny's short scene: after "Go home, twig!", the player's own caption "I'll show him. I'll get BIG." (kit caption style, 1.5 s, inside the scene, so it's still skipped by PLAY).
3. Coach Dex's first line picks this up: "Want to beat Benny? Lift to GROW TALLER!" (Onboarding GoBench text/coach), so the story and the tutorial are one thread.
- Not doing: a Gym League-style home / rain / pizza film. We already have two intro scenes, and a third costs the first minute.

### B. Coach step bar (inside Dex's box, not a second tutorial)
1. A thin **step bar under Dex's line**, kit Bar style (Kit.Bar, as in the REP CARD): "FIRST WORKOUT · 2 / 6". It covers the first-session milestones only:
   1. Bench
   2. Pick + muscle 2
   3. Muscle 3
   4. Muscle 4
   5. Shake / Growth Spurt bar
   6. GROWTH SPURT 1
   - Each milestone covers several Onboarding steps, so the number moves every 1-2 minutes, not every rep.
2. It shows in two places:
   - in Dex's box (CoachDialog);
   - on the band line while his box is hidden. Off a machine it's on the band; on a machine the REP CARD already does the job, so the bar hides.
3. When a milestone fills: a short gold fill + tick sound (Kit.Bar fill), with no popup. The overstimulated-kid rule holds: nothing stacks on the rep juice.
4. The SKIP pill stays; skip hides the bar with the tutorial.

### C. Floor chevrons for the first steps (GuidePath, no new system)
1. The chevrons stay **gold** (our colour; green would clash with the green EXP numbers). For steps 01-03 only, they become bigger and brighter and run toward the target (a chase animation along the path), so they read as "walk here". This fixes the step 03 drop.
2. The GO button stays (it moves you only on a tap, per B4).
3. The chevrons hide once you're within 6 studs of the target, so they never lie under the machine prompt.

### D. Dex in the world (optional, only if A-C test well)
Dex stands at his shop desk now. For steps 01-03, an **arrow-sign bubble** above the real Dex NPC ("This way, champ!") faces the bench path. That's no walking NPC and no second guide: it's the same voice as the box.

## Build order (Studio, ~1 short hold, 6th in the step-1 chain)
1. B (step bar).
2. C (chevrons for steps 01-03).
3. A (one caption + Dex line).
4. D only if asked.

Tests:
- FreshPlayer: phone and PC shots of the box with the bar at steps 1, 3 and 6.
- Walk the path with the chevrons; the console stays clean.
- SKIP still skips everything.

## Questions for the founder
1. Is A's single caption enough for the "why", or do you want a separate story scene? I recommend the caption.
2. Is it OK to keep gold chevrons instead of green (the brand colour)?

## Founder answers (9 Dec)
- A-D are approved; D is included.
- The caption + Dex's line is enough for the why. Benny's scene stays skippable as it is.
- Gold chevrons are OK (gold is our guide colour).
- The step bar must use kit art only (no code-drawn bar) and hide after GS1.
- Tick the two "Start of the game" items in the MASTER list when built. Build in the step-1 lock turn.
- **Step bar art (prep):** 6 segments, each an ImageLabel of kit `bar5_body` (77405234312948, 9-slice 300,127,724,129). Done segments are tinted gold, todo segments dark ink. The current segment is gold with `bar5v2_bands` (114997840255635) over it. A "FIRST WORKOUT 2/6" kit Text sits beside it. No Frame+UIGradient bar (Kit.Bar is code-drawn, so it's not used here).
