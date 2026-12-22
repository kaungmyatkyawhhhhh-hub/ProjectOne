# 2026-11-13 MEGA BITE - Kid simulations on World v2 (rounds 5 and 6)

**Newer runs:** [[2026-11-13 MEGA BITE - Kid simulations round 7 (debate, quality nerd, impatient)]] and [[2026-11-13 MEGA BITE - Kid simulations round 8 (late game, 10 evolutions)]]. This note is rounds 5 and 6; round 6 ran after World v2, Combat v1 and the late-game pass (work order item 16). Models, not real players: the real check is a playtest, player-eye phone screenshots and likes.
Code in `MEGA BITE\Calc\`: `r6.py` (needs `mb_kidsim.py`, `r4.py`), `round6_out.json`; `nerd_live.lua` (round 5 live map) and `nerd_live_v2.lua` (run in Studio, Edit). Method: `Brain\Methods\Quality-nerd kid simulation.md`.

## What to do next (as of round 6)
The kit dressing was done later on 13 Nov ([[2026-11-13 MEGA BITE - Giants in the game, chest opening, kit dressing, 4K textures]], section 2). Round 7 adds a rule: no tall kind (over 40 studs) is more than a fifth of the tall things in a region.
1. **Dress the sea with mixed patches** (`MB_WorldDress`), after the uploads: every patch mixes at least 5 kinds (old + new, no kind above about 20% of a patch); single-kind fields only as a few planned set pieces (a kelp forest, a sea-whip field). Then run `nerd_live_v2.lua` again. Goal: under 3 tells per 10 minutes per zone.
2. The mid-game repeat quests in the Open Sea are still where kids quit. Next idea to test in the model: a quest that sends the Reef Shark to ring 2 for its first King Mackerel.

## Impatient kid (first 5 minutes, 3,000 kids per row)
Change for the first 5 minutes (live GameConfig): Open Sea schools live around each player (16 within 260 studs, ~58 studs apart; 55 before); ring 1 has Sardine, Mackerel, Squid and a few Puffers. Reef and quest chain unchanged.
| Patience (median) | Version | 30 s | 60 s | 2 min | 3 min | 5 min | reach Barracuda |
|---|---|---|---|---|---|---|---|
| 7 s | round 5 (before World v2) | 74% | 60% | 48% | 36% | 19% | 57% |
| 7 s | round 6 | 74% | 59% | 46% | 35% | 17% | 55% |
| 11 s | round 5 | 93% | 85% | 78% | 69% | 48% | 83% |
| 11 s | round 6 | 93% | 85% | 77% | 68% | 47% | 82% |
| 16 s | round 5 | 99% | 96% | 93% | 89% | 75% | 94% |
| 16 s | round 6 | 99% | 96% | 92% | 88% | 74% | 94% |
World v2 did not change the first 5 minutes (inside the noise). Top quit place, same as round 5: the repeat "eat" quests in the Open Sea as a Reef Shark (11% of kids at median patience). The King Mackerel (ring 2, 3 bites for a Reef Shark) is new in exactly that stretch but outside this model's 5 minutes.

## Quality-nerd kid (live map)
How: a kid swims ~16 studs/s 14 studs above the floor, looks every 2 s; in view = meshes within 70 + 2.5 x size studs in a ~125 deg cone, notices about a third. Tells: same mesh 9+ times in the last 40 noticed props, 6 s+ empty view; WOW = a set piece (40+ studs) coming into view after 8 s+ without one.

### World v2 (round 6, mean of 5 swims per zone)
| Zone | props per view | "same prop again" tells | empty-view tells | set-piece wows |
|---|---|---|---|---|
| Reef, 2 min | 35.1 | 7.2 | 0 | 2.8 |
| Open Sea + Wilds (r 300-720), 3 min | 25.1 | 16.6 | 0 | 1.2 |
| Deep Sea + Far Deep (r 720-1150), 3 min | 20.1 | 19.6 | 0.4 | 1.6 |
| Red Trench (r 1250-1690), 2 min | 10.7 | 11.8 | 1.0 | 2.0 |
- Better than before (old Open Sea: 15.6 props per view, 38 same-prop tells and 1 wow per 5 min = 22.8 and 0.6 per 3 min): more in view, fewer repeats, twice the set pieces per minute.
- Still top tell "same prop again": 35 unique meshes, but the sea rings are made of 11 (Kelp 815, SeaFan 562, BubbleCoral 381, BrainCoral 352, Starfish 352, TableCoral 340, BranchCoral 309, rocks 526).

Forecast with the 8 new kit props + 3 landmarks (waiting for upload at the time):
| Version | r 300-720: tells / wows | r 720-1150: tells / wows |
|---|---|---|
| live | 16.6 / 1.2 | 19.6 / 1.6 |
| 30% of sea flora swapped to the 8 kit props + 3 landmarks | 16.8 / 1.6 | 20.0 / 1.6 |
| 50% swapped + 3 landmarks | 14.8 / 1.0 | 20.6 / 1.6 |
Swapping one for one does NOT remove the tell: props stand in single-kind patches. The three landmarks add little to the count (the random route rarely passes them): they are goals on the map.

### Round 5 (old map, one 10-minute swim)
| Stretch | props / view | same-prop tells | empty-view tells | set-piece wows |
|---|---|---|---|---|
| Reef, 2 min | 37.8 | 8 | 0 | 4 |
| Open Sea, 5 min | 15.6 | 38 | 0 | 1 |
| Outer ring, 3 min | 10.2 | 19 | 0 | 1 |
- Map then: 11 unique meshes (Boulder_Round, Spire, Boulder_Flat, Starfish, Kelp, BubbleCoral, TableCoral, BranchCoral, SeaPalm, SeaFan, BrainCoral), 65-77 mesh + colour variants, 3,064 visible mesh parts, streaming on, `MB_Cull` hides small far pieces. Open Sea + trench ring (r 300-1100): 2,550 parts, mostly SeaFan 565, Kelp 508, BranchCoral 359, BrainCoral 330, BubbleCoral 323 (1,666 TrenchFlora); TableCoral 25, SeaPalm 20, Starfish 29.
- Ambient life: fleeing fish schools, manta, kelp sway, bubble streams, marine snow, current rings. Fine: no empty views, no pop-in measured, natural borders (spires, boulders), no invisible walls seen, zones distinct.
- Re-mixing the same 11 meshes was not enough (swapping 30% / 50% of SeaFan, Kelp, BranchCoral: 35.7 -> 30.0 -> 22.7 per 5 min). It called for new Open Sea kit pieces (sponge towers, anemone fields, giant clams, sea-whip forests, rock arches) and 4-6 original landmarks visible from 200+ studs and persistent (sunken ship, whale skeleton, rock arch, glowing anemone garden, sunken statue head). New models need a ChatGPT design sheet and the owner's approval first (HIGH QUALITY rule).

Limits: the nerd model judges meshes, not textures or lighting; the route is random.
