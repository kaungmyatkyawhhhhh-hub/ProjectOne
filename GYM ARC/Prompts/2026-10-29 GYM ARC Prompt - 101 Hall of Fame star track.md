---
date: 2026-10-29
tags: [gymarc, prompt, hall-of-fame]
status: 95 DONE 29 Oct (not published); 101 part built 3 Nov (window, tiers, titles, auras, fastest-run board)
---
# 95 + 101 Hall of Fame: fixes before launch, then the star track

Back to [[00 GYM ARC Home|GYM ARC Home]] · Design: [[2026-10-29 GYM ARC Hall of Fame - good or bad]] (section "The 2nd, 3rd... Hall of Fame") · Built: [[2026-10-29 GYM ARC Prompt 95 done - Hall of Fame fixes]], [[2026-11-03 GYM ARC Star Track built]] · Feature: [[GYM ARC - Hall of Fame]]

Goal: the Hall of Fame feels like a REWARD, not a punishment (95), and every star (2, 3, 4...) feels new, not a repeat (101).

## Rules for both
Follow CLAUDE.md and the Playbook. Never undo the owner's manual Studio changes; existing stars and rewards stay. Keep opt-in, ARE YOU SURE, ceremony, statues; cutscenes stay unskippable. Every number in `Config/HallOfFame` AND a Roblox Experience Config override.

## 95: fixes before launch (done 29 Oct by Claude in Studio; why: [[Playbook notes - Costly mistakes of big games]], [[2026-10-29 GYM ARC Every decision - the whole game]])
- **Run 2 is fast:** star 1 = x2 EXP and start at Growth Spurt 3; targets run 2 ~3 h, run 3 ~2.5 h, run 4 ~2 h, ~1.5 h by star 6, ~1 h floor by star 10; never slower than the run before (check with `tests/pacing`).
- **Peak height as status:** tag and profile "PEAK 7'0" ★1" (`data.fame.peak`); statue = peak body; star players can toggle "Legend Form" (peak height, look only) in the Hall and on the posing stage.
- Enter screen: one big line "Run 2 is 3x faster" (real number), YOU KEEP / START OVER, "Your peak height stays on your name and statue". Next star's reward listed as a preview.
- **No cheaters as statues:** before the top-10 board / statue / `LB2_HallOfFame` accept a player, the server checks the save is possible (stars vs alters vs time played, no impossible EXP jumps); suspicious = left off and logged in the Admin console.
- Analytics: `HallOfFame_Entered`, `HallOfFame_Declined`, `SecondRun_Done` (minutes), a daily event for star players (7-day playtime vs Alter-15 players who didn't enter).
- Fairness: players who had a free 3rd trainer slot before the 28 Oct change keep it; Starter Pack 49 R$ everywhere; coin packs FIXED: Small 25 R$ = 2,000, Medium 99 = 9,000, Large 249 = 25,000 with BEST VALUE (no more scaling by stage; [[2026-10-29 GYM ARC Prices - every coin and Robux item]]).
- Test hooks: `TestLaunchIn`, `TestHallOfFame`.

## 101: star track (part built 3 Nov; see the built note for what is left)
1. Run times per star as in the design table (run 2 ~3 h -> ~1 h floor by star 10).
2. Star track screen: stars 1-15 with visible reward and perk, next highlighted, reached ticked.
3. Visible rewards: ★ tag colours (bronze/silver/gold/diamond), statue pedestals (same ladder), star auras, Legend Form colours, titles, permanent LEGENDS wall at star 10. UI kit and VFX budget.
4. **Legacy cards** (replace "Star Perks", decided 29 Oct): Run Cards (prompt 105) reset at each Hall of Fame; at every star keep 1 current card as a permanent LEGACY card (BODY part of GAINS with soft stacking, never competition power). Auto-claim Growth Spurts, quick transform, start with feats become fixed star rewards. The skill tree was cancelled.
5. Star-only content (plan and ask the owner before big builds): Hall of Fame trainer agency at star 3, star-only gear at star 4, star-only champion ladder from star 6.
6. Weekly fastest-run board (server-checked), resets Monday 00:00 UTC.
7. Entering stays a choice at Alter 15+; with Gem alters (16+), entering from a higher alter keeps 1 extra Legacy card.
8. Analytics: `SecondRun_Done` / `RunDone_<star>` (minutes), `LegacyCard_Kept_<id>`, days played per star.
- Test: star 1, 2, 5, 10 (`TestStars`), legacy card saved, rewards visible to others, board refuses impossible times, phone screenshots.
