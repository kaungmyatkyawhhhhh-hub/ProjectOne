---
name: roblox-great-event
description: Use when planning, redesigning or judging a Roblox seasonal/limited event (Christmas, Halloween, Easter, summer, launch, collab): study how top games ran theirs first, then make the event a layer ON the core loop that takes over the whole game (world change, one currency + visible meter, one showpiece chase, daily hook, server burst, community goal, two countdowns), check it with BLIND kid sims, and build the biggest-impact phase first. Use it even when the user only says "the event is boring", "make a Christmas update", "event feels like a side quest" or "what should the event be".
---

# Roblox great event (study first, then one event that takes over the game)

Owner's words (GYM ARC, 6 Dec 2026): "rn the christmas event feels boring and feels like a SIDE-SIDE quest rather than a great event. WE NEED THE GREAT EVENT! remember, always study before doing it."
What went wrong: we built pieces one at a time (an Advent calendar window, a currency earned at +1 per 60 reps, a shop in a yard behind the gym, a boss lift every 10 min in that yard, decor, a code). Each piece was a side trip away from what kids do 90% of the time, so the event never added up to one big moment.

Worked example: vault `GYM ARC/2026-12-06 GYM ARC - Great Christmas event study.md` (11 games compared + 3 video studies) and `GYM ARC/2026-12-06 GYM ARC - WINTER LIFTS great event design.md`.

## 1. Study FIRST (mandatory, before any design)
- Read the vault first (game folder Research notes, `Brain/Knowledge/K08 LiveOps, updates and analytics.md`, earlier event notes) so you don't redo a study.
- Research 6-10 top Roblox games' versions of THIS event, plus the 1-2 closest rivals in the same genre. Web research (wikis, patch notes, guide sites; Fandom and some guide sites block fetches, so mark facts from search summaries as "unconfirmed"), plus 2-3 YouTube/TikTok videos of the event (ytdlp-video-watch / watch-video skills: frame grids + transcript). Videos show what excites players; wikis show the numbers.
- One table row per game: world change | currency / meter | main chase reward | daily hook | server moment | length / staging | what players hated.
- Write the patterns that repeat and the honest "what our event is today" paragraph. Save it as `<Game>/<date> <Game> - <Event> study.md` with sources.

## 2. The patterns of a great event (from the Dec 2026 study; check every design against them)
1. **A layer ON the core loop, not next to it.** Every normal action earns event progress you can SEE (PS99 presents drop from normal play, Grow a Garden counts the crops you already grow, Blox Fruits candies from normal fights, TDS bells per wave). The weak version is the side quest (Gym League: lifting earns nothing, minigames only). Rule: every core action in every area = visible event progress.
2. **The world changes everywhere you are**, from second 1 at spawn (snow on the normal map, music, a walk-in event place). You can't miss it.
3. **One themed currency + one always-visible meter** on the main screen (bar with counts; every N points = a present / tier).
4. **One showpiece chase reward at the top of a simple ladder** of smaller ones (Adopt Me 3,500 -> 150,000; a titanic pet; a boat). Show it off big ("only this season"); a teased mystery top prize works.
5. **A daily hook** (advent 19-25 days ending in the big gift; FREE catch-up for missed days; paid catch-up is hated).
6. **A short server burst every ~10 min where players already are** (snow weather turns normal crops into event crops, a train, a raffle, a boss) that changes the normal loop for a few minutes (everyone earns more).
7. **A server or global goal everyone pushes together** with milestones that unlock things for everyone; pays only those who helped.
8. **Two countdowns on screen:** short (next burst) and long (event ends).
9. **Waves on a fixed day** (weekly parts with a new chase item each) and a surprise on the big day (Christmas Day).
10. **Avoid what kids hate:** AFK-like waiting, tiny odds, Robux skips and paid catch-up, promised things missing, mega grind numbers, low-level players' actions not counting.

## 3. Design (one page)
- One sentence: "Every <core action> in every <area> fills the <meter>; the <burst> every 10 min doubles it; the ladder ends in <showpiece>; ends in N days."
- Fold the existing pieces INTO the one event (the calendar = the daily hook, the boss/yard = the server moment, the shop = the ladder), never as separate trips.
- One explainer screen the first time (kit style, one tap). Every event word (currency, burst, item) must teach itself in the GAME: icon + word, the goal shown next to the counter, a one-time card when first earned.
- Kid-safe: no FOMO/guilt words, no Robux pressure, paid random items show odds, the free path finishes the main chase.
- Write the design note with phases: phase 1 = the core-loop layer + meter + world change (biggest impact), later phases = burst, community goal, waves.

## 4. Check with BLIND kid sims (kid-focus-group, impatient-kid-sim, overstimulated-kid-sim)
- Owner, 7 Dec: "they already know what canes are and an average new noob player wouldnt even know what canes are". The kids must start blind: pitch only what the player SEES on screen, in order, with exact on-screen text. Include a first-time noob (8-9). For each new thing ask "what is this, what is it for, what do you do next?". Every "don't know" is fixed in the game, not the pitch.
- Overstimulation: the event adds HUD pieces; they must join the existing "one prompt at a time" gate, not stack.

## 5. Build phase 1, then check
- Build in Studio following the game's rules (Studio lock, UI kit, map rules, models via roblox-3d-model-from-sheet). Test in Play at phone size (844x390) as a brand-new player AND as an existing high-level player: the meter moves from the first rep, the world change is visible from spawn, the explainer shows once, 0 errors.
- Log every decision (Decisions note), and the analytics events to judge it (event meter reached, chase claimed, D1 during the event).

## Lessons
- (6 Dec 2026, GYM ARC) An event built as separate pieces reads as a side quest. Study top games first; make the event a layer on the core loop.
- (7 Dec 2026, GYM ARC) Kid sims must be blind: new players don't know the event's words.
