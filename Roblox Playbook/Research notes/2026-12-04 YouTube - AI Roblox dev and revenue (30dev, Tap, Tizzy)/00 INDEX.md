---
date: 2026-12-04
tags: [research, youtube, claude-code, revenue, retention, ads]
---
# Three YouTube videos, watched in full (4 Dec 2026)

Owner asked: watch all 3, no skipping, with audio and transcript. Each video: every contact sheet (1 frame per second), every sound picture, the full Whisper transcript (`transcripts/`), and sharp close-ups (`refs/<id>/t<seconds>s.jpg`).

| Video | Length | Notes |
|---|---|---|
| 30dev, "Stop Making AI SLOP in Roblox (Claude Code Tutorial)", youtu.be/erYImfnGv-0 | 21:25 | [[30dev - Stop making AI slop with Claude Code (erYImfnGv-0)]] |
| Tap, "How My 100 Player AI Roblox Game Made 2,000,000 Robux", youtu.be/KoGT6LokHBE | 24:06 | [[Tap - 100 player AI game 2M Robux (KoGT6LokHBE)]] |
| Tizzy RBLX, "My Roblox Game Makes $119,300/mo (38K CCU)", youtu.be/LZOohZHsJus | 23:03 | [[Tizzy - 38K CCU game 119K a month (LZOohZHsJus)]] |

## The numbers worth keeping (read from their dashboards)
| | Tizzy: Build a Base and Steal (hit) | Tap: Incremental Piece (2D anime incremental) |
|---|---|---|
| Playtime | 41.2 min (95th pct; genre median 13.3) | 12.1 min |
| D1 | 20.11% (98th; median 8.82%) | 2.40% (21st) |
| D7 | 2.75% (91st; median 0.86%) | 0.34% |
| Payer conversion | 0.99% (79th; median 0.39%) | 0.23% |
| Spend per payer | 144.7 Robux (69th) | 339.4 Robux (79th; genre median 62) |
| Money | 3.41M Robux spent in ~72 h (64% dev products, 25% passes, 11% private servers) | 1.95M Robux lifetime, almost all in ~8 weeks; now ~93K / 28 days |

Their $ figures are inflated: both convert Robux *spent* at the DevEx rate (the creator gets less).

## What GYM ARC takes from them
1. **Ads never go to a game page without a video** (Tap 19:48: best-CTR ad, ~1,190 clicks, 25 plays; the page with a video turned about half its clicks into plays). Before any GYM ARC ad: a game-page video.
2. **Test many thumbnails, run the best**: Tap makes ~100 per game and runs ads on the top 10; good CTR = 4-7%. Each one shows the fantasy in one glance.
3. **Test on console and phone before every release** (Tizzy 13-14 min: 30% of their players are on console; fixing console onboarding raised D1).
4. **Measure the intro**: a cutscene in Hack a Business cut bounce from ~22% to 15-16%; their tutorial is on version ~9. Check our bounce / D1 before and after each onboarding change.
5. **Make it clippable**: a funny readable moment YouTubers record for free (their: hit a stealer, ragdoll into the void). Ours: a failed MAX OUT (red flash, shake, everyone near sees it), the LIFT-OFF podium.
6. **Easy enough for a 9-year-old, deep enough to replay; a reason to come back tomorrow; a flex.**
7. **Money from big spenders**: "must-have" auto-train and 2x passes plus big stacking dev-product bundles (Tap's spend per payer was in the 79th percentile even with bad retention). Dev products were 64% of Tizzy's money.
8. **Claude Code workflow (30dev)**, worth adding to ours:
   - a **Decisions** log (Decision / Reason / Implementation / Verification / Future restriction), so a later session doesn't undo a choice without knowing why;
   - a short **Current State** handoff note updated at the end of every session (goal, changes, tests run, open issues, next step);
   - a **HANDOFF** section "things the owner complained about before, don't repeat them" (our Lessons do this already).
   - The public skill `MSayib/roblox-dev-skill` (Luau reference, Studio MCP safety): read its files before installing anything.

## What not to copy
- Tap's "target 16+, kids don't spend" (his own retention is in the bottom quartile; check our own Demographics tab first).
- Several Claude accounts at once (may break the terms).
- 30dev's "ask me lots of questions" rule (against the owner's autopilot rule).
- Templates and unpolished AI trend games (Tizzy's four flops: $4,000 on Upwork, a $600 template, a $12K team, an AI trend game).

## Not sure / not checked
- Tap: the "100 CCU" peak is said, never shown; the DevEx figure is cut off ($7,215 visible); his ad tables disagree on CTR and clicks; ad spend is in Ad Credit.
- Tizzy: names come from the auto-transcript (Gage = @PhysiGames); D7 partly hidden by the webcam; no prices or ad spend shown; no figure for the D1 rise after the console fix. His sheets for 9:36 to the end were rebuilt at 1 frame / 2 s (static whiteboard).
- 30dev: Whisper writes "Claude" as "Codd"; the Studio MCP connect command and the "Graphify" part of his prompt are cut off on screen.
