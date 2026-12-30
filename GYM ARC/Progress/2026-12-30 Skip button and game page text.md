---
tags: [gymarc, tutorial, game-page]
created: 2026-12-30
---
# Skip button and game page text (30 Dec)
Owner: "Yes, add the skip button". This replaces "dont let players skip tutorial" (prompt 69). Why: [[2026-12-30 What players play for]].

## v5457 (saved, not published)
- SKIP shows only once the first bench set is done. Two taps. Pays no coins and no rolls.
- After it: the green GO button names the next muscle and takes you there, and the Growth Spurt card is on. `ProgressClient`: GO used to need Growth Spurt 2.
- Server decides: `PlayerData.SkipTutorial` (step 4 or later); saves `onboarding.tutorialSkipped` = the step.
- Counting: event `Tutorial_Skipped` (step id); `Session_End` third field ends in " skipped". Compare minutes of skippers with the rest after a few days; if they leave faster, take it out.

## Checked in one Play (new player, temporary data)
Hidden before the set, there after 8 reps, two taps skip, coins stay 1,150, GO TRAIN LEGS leads to the squat rack, no new errors.
Changed after that Play and not seen again: SKIP moved to the empty top right corner (it sat on the message bar on a phone), "Tap again to skip" dark instead of green, the extra "(press GO TRAIN LEGS)" line off for skippers. Not checked: rejoining after a skip, FULL, a real phone.

## Game page text, draft (NOT live, needs the owner's yes)
Wrong today: 7-foot giant, 4 feet, Winter Yard, Mega Gift, new gyms, Hall of Fame statue, 15 Body Alters.
```
Start small. Lift. Become the BIGGEST in the gym!

Every rep makes your muscles grow. Train your chest and your chest gets bigger. Train your legs and your legs get bigger.

- Real gym machines: bench, squat rack, deadlift, treadmill and more
- Grow taller with Growth Spurts, from 5'0" up to 6'6"
- Be the weekly champion and get your own statue in the gym
- Beat the bosses at arm wrestling
- Roll trainers to get stronger faster
- Climb the leaderboards

🎄 Christmas season pass is here!

Codes: RELEASE, GYMARC, STRONGMAN (CODES in the menu)
```
