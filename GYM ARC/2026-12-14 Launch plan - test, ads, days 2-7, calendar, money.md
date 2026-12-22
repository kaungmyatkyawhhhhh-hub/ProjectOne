---
tags: [gymarc, launch, ads, retention, monetization, plan]
created: 2026-12-14
status: owner said yes (autopilot)
---
# Launch plan: test, ads, days 2-7, update calendar, money (14 Dec 2026)

Owner said yes to 5 more plans on top of [[2026-12-14 Progression replan]] (one gym, 6 roaming bosses, 25 Growth Spurts to 7'0"). This is a plan: nothing was changed in Studio. Facts were read live from Studio (v3809) and the vault.

**The dates in one line:** owner test pass Thu 17 - Sat 19 Dec -> publish the replan build **Tue 22 Dec** -> ads **Wed 23 Dec - Sun 3 Jan** (school holidays) -> a small update every week in January, then every 1-2 weeks -> **World 2 Fri 19 Mar 2027**.

---

## 1. Test, then publish (one pass, one publish, a named rollback)
About 250 saves (v3551 -> v3809+) have never been Play-tested: one big gym, the calm GUI, stage bodies on players/NPCs/trainers, tutorial fixes, the plate and bar work. **Claude doesn't Play-test (owner rule, 10 Dec)**: Claude compile-checks, saves, and writes the list below; the owner plays it on a **phone and a PC**.

**Must work (a "no" on any line = no publish):**
| # | Check | Phone | PC |
|---|---|---|---|
| 1 | Fresh save: loading -> PLAY -> intro -> tutorial bench -> end of tutorial, no stuck step, the goal card shows | | |
| 2 | First Growth Spurt in about 2 min: height + body stage GS0 -> GS1 change, no body vanish on the machine | | |
| 3 | Benny at GS1: walk up -> ARM WRESTLE -> walk to the stage -> win -> x1.10 shown, NEXT BOSS = Coral GS5 | | |
| 4 | A boss you can't fight yet says "Come back at Growth Spurt N" | | |
| 5 | The main gym: walk end to end, every machine opens, no "PRO GYM" text or banner, no lighting jump, aisles clear | | |
| 6 | Members gym (group member) and VIP gym (pass): get in, x1.10 / x1.20 shows on the rep numbers | | |
| 7 | Store: buy PUMPED / VIP / 2x EXP (Studio test purchase) -> perk works at once and after a rejoin | | |
| 8 | Saves: an old high save (TestExisting, an alter save) -> new GS, height <= 7'0", bosses beaten kept, skins kept, stars kept | | |
| 9 | Plates: Plate Shop buy, LOAD BEST, TOO HEAVY, bars | | |
| 10 | FPS with 10 stage bodies on screen (players + 6 bosses + trainers): phone >= 30, PC >= 60; memory not climbing | | |
| 11 | Output: 0 errors (client + server) over 15 min of play; Error report after publish: no new top error | | |
| 12 | Christmas: Advent calendar, Holiday Pass, canes, North Star stand still work | | |

**Test flags, last step before the publish (22 Dec, Doctor `Place.TestFlags`):**
1. In Edit, clear `FreshPlayer` and every `Test*` attribute on Workspace.
2. In Edit, run `return require(game.ServerStorage.Tools.GymArcDoctor).TestFlags()`. Any FAIL = no publish.
3. Publish.
4. Set `FreshPlayer` back to true and save. Without it the next Studio Play loads and writes the real save.

Why: every saved version since the test passes carries `FreshPlayer = true`. PlayerData reads it only in Studio (`IS_STUDIO and ...`), so it can't give a live player an empty profile today. The gate is there so that never depends on one check.

**Publish:** one publish from the main founder session after all 12 pass. **Rollback = the version live right before the publish** (last known live: v3532; read the real number in Version History and write it in [[Current State]] before publishing). If the Error report shows a new top error or the 5-min stay drops more than 5 points in the first 24 h: revert to that version and fix.

## 2. The ads ($1,000; like ratio 68% -> 90%+)
**The build the ads point to:** the 22 Dec publish (the replan: one big gym, roaming bosses, smooth bodies, 25 spurts). Never ads on an untested build.

**Gate before any spend** (from [[Data - 11 Dec]]; not met so far): 5-min stay >= 45%, D1 >= 10%, 0 new top errors. Read the 22 Dec cohort's 5-min stay on 23 Dec morning. If it misses: spend only the $150 creative test and fix the funnel first.

**The first 5 minutes an ad player sees** (must match the ad):
| Time | What they see |
|---|---|
| 0:00-0:20 | spawn in the big gym, big players and a roaming boss in view (Benny trains on the bench row near spawn) |
| 0:20-2:00 | tutorial on the bench, every rep grows a number, the GS0 -> GS1 body jump |
| ~2:00 | Benny's call-out, arm wrestle at the stage, win -> x1.10 |
| 2:00-5:00 | free trainer, goal card "GROWTH SPURT 2", Coral seen across the gym (GS5, glowing lock) |
No paid offer before minute 3 (rule kept).

**Creatives:** the 10 from [[2026-12-07 Ads - 10 creatives for the 300 USD test]], **minus the 2 alter ones** (#7 Frost alter, #8 Gold alter: alters are gone, and an ad must show real content), **plus 2 new ones:** "6 bosses walking the gym, kid arm-wrestles the giant" and "GS0 -> GS25 body line-up (tiny Blocky -> giant)". 7'0" creatives stay right (7'0" is the top now).

**Spend:**
| Days | Spend | Why |
|---|---|---|
| Wed 23 - Fri 25 Dec | $150 (10 creatives, $50/day) | learn which creative wins; judge after 3 days, not day 1 |
| Sat 26 Dec - Sun 3 Jan | $850 (~$95/day) on the best 3-4 | the holiday week is the most kid play time of the year |
| after 3 Jan | $0, re-read | the last ad peak died in 3 weeks with no updates, so weekly updates must already be lined up (section 4) |

**Numbers to read every day** (Creator Dashboard + Ads Manager, ~09:00 UTC):
| Number | Good | Stop / move the spend |
|---|---|---|
| Like ratio | rising toward 75%+ in week 1 (90% is the season goal) | **falls 3+ points in 2 days: pause**, read the comments, fix |
| CTR per creative | >= 4% | < 3% after 3 days: turn it off, make a variant of the winner |
| Cost per play | <= $0.10 | > $0.30 for 2 days: change creatives / audience |
| 5-min stay (ad cohort) | >= 45% | < 35%: pause, fix the first 5 minutes |
| D1 (ad cohort) | >= 10% | < 5%: pause after the test budget |
| Minutes per DAU | >= 15 | falling 3 days in a row: check the 6 bosses / spurt pace |
| New top error | none | any: hotfix first, ads wait |
| Payer rate | >= 0.3% | not a stop rule; read after day 7 |

## 3. Days 2-7: reasons to come back
Already live: 3 daily quests, the 7-day login streak (day 7 = a new trainer). Added by the replan: a spurt about every session in GS7-GS12, and the next boss always in sight.
| Hook | What the kid sees | Build |
|---|---|---|
| Daily quests (live) | 3 new quests a day | keep; one quest is always "beat / try the next boss" or "train with a boss nearby" |
| Login streak (live) | "DAY 3 of 7 · day 7 = new trainer" card on join | keep |
| The meet as the daily highlight | "THE BIG MEET · every day 18:00 UTC" (the 10-min meets keep going; the 18:00 one pays x2 and a meet medal) | S |
| Weekly boss rematch | every Monday the bosses "come back stronger": beat your beaten bosses again for coins + a weekly crown on your tag | S |
| Weekly board reset | "Strongest this week" board (the all-time board stays) | S |

**Checked with a return model** (`Calc/retention/day2to7_kidsim.py`, calibrated to live D1 ~7% / D7 ~1.4%; the pull values are guesses, so read the direction, not the totals):
| Version | D1 | D3 | D7 |
|---|---|---|---|
| A live | 6.7% | 3.3% | 1.3% |
| B 25 spurts (a spurt ~every session early) | 10.8% | 6.6% | 3.6% |
| C + next roaming boss in reach | 13.1% | 8.5% | 4.6% |
| D + daily meet highlight | 14.2% | 9.7% | 5.6% |
| E + weekly boss rematch / board reset | 14.2% | 9.7% | 6.7% |
| E without the streak | 12.2% | 7.8% | 4.7% |
**Biggest levers:** short spurts after GS6 (no 75-minute wall) and a visible next boss. The weekly items only help from day 5 on. Real check: D1/D7 of the 22 Dec cohort. (This is a return model in the spirit of the impatient-kid sim; the first-5-minutes kid sim should be re-run on the built 22 Dec version.)

## 4. Update calendar to World 2 (weekly while ads run, then every 1-2 weeks)
| Date | Update | Game-page hook | Size |
|---|---|---|---|
| Tue 22 Dec | Replan build: one big gym, 6 roaming bosses, 25 Growth Spurts, smooth bodies | "ONE GIANT GYM · 6 BOSSES WALK AMONG YOU" | L |
| Thu 31 Dec | New Year meet: countdown meet at 00:00 UTC, firework plates, x2 EXP for 24 h | "NEW YEAR LIFT-OFF · x2 EXP" | S |
| Fri 8 Jan | New, bigger Members gym + VIP gym (glass fronts) | "THE VIP GYM IS HUGE NOW" | M |
| Fri 15 Jan | Weekly boss rematch + weekly board (if not in 22 Dec) | "BOSSES COME BACK STRONGER EVERY MONDAY" | S |
| Fri 22 Jan | Boss skins wave 1 (Benny, Coral) | "BENNY GOT JACKED" | S |
| Fri 29 Jan | 3 new body skins (rarer = better-looking) | "NEW SKINS" | M |
| Fri 5 Feb | Boss skins wave 2 (Dante, Hank) | "HANK'S NEW LOOK" | S |
| Fri 12 Feb | Valentine's "Gym Buddies": train side by side with a friend for x1.5, duo flex | "BRING A BUDDY · x1.5" | M |
| Fri 26 Feb | Boss skins wave 3 (Magnus, Onyx) + World 2 teaser (golden door at the gym's back, locked) | "SOMETHING IS BEHIND THE DOOR..." | S |
| Fri 5 Mar | GS25 champions get a "World 2 key" title + statue spot | "REACH GS25 FOR THE KEY" | S |
| Fri 12 Mar | Hall of Fame season 1 ends: season crowns | "SEASON 1 CROWNS" | S |
| **Fri 19 Mar** | **WORLD 2** (one main gym, Members + VIP, own bosses) | "WORLD 2 IS OPEN" | L |

## 5. Money after the change
**Read live (Studio):** VIP 299 (+25% coins, +10% EXP, the VIP gym x1.2), 2x EXP 249, 2x Coins 149, Auto Rep 249, PUMPED 39, Auto + 2X EXP 349, VIP + 2X Coins 329, Extra Trainer 99 / 149. **Members is not a pass:** it's the group (free, `Members.GroupId`), so it's a group-join funnel, not money.

**What the change does to each:** the passes multiply your EXP or coins, and the boss ladder and 25 spurts only change the curve under them, so 2x EXP / 2x Coins / Auto Rep / PUMPED keep their value. **VIP is the one at risk:** its text sells "the VIP GYM (+20% more than your best gym)", and "best gym" won't exist. Rewrite: "+25% coins, +10% EXP, and the VIP GYM in every world (x1.2 on your strength)".

**Sim** (robux-revenue-sim on `Calc/revenue/gymarc_real_calibrated.json` + PUMPED + the 2 bundles; files `Calc/revenue/replan_*.json`, `replan_sim.txt`; 120 runs, 30 days; ranges are wide):
| Case | USD p50 (p10-p90) | Payer rate p50 |
|---|---|---|
| Base (today's catalogue) | 228 (174-292) | 0.54% |
| VIP gym visible from the main gym, VIP in every world (VIP value 1.5 -> 1.8, impulse +25%) | **247 (184-315), +8%** | 0.58% |
Price sweeps (sim): VIP best at 448-897, 2x EXP at 374-498, 2x Coins at 186-224. The sim's buyers are price-tolerant and it can't see dislikes, so **no price changes during the ads** (the like ratio is the guard rail).

**Decisions:**
1. Keep every price through the ads (to 3 Jan).
2. VIP: new text (above), the glass-front VIP gym in every world, VIP's own posing spot. That's the +8% in the sim.
3. After the ads, Roblox price tests (Managed Pricing), one at a time, 7 days each: VIP 299 vs 399, then 2x EXP 249 vs 349, then 2x Coins 149 vs 199. Keep a price only if revenue AND the like ratio hold.
4. Never sell a boss skip or a Growth Spurt skip: bosses stay earned (kid-friendly, like ratio).
5. The alter skins sold as products (`Variant*`: Black Marble, Frostbite, Inferno, Patina, Rose Gold, Zombie) stay as skins, with their perks.

## Small items (added to the replan's order of work)
- Story / guide texts still say "Pro Gym": replan step 1.
- The 6 roaming bosses get their own sounds (footsteps by size, their lift's clank, a grunt), lines (from `Story.Bullies` taunts / defeat / early + the recorded voices), and an entrance VFX when they arrive at the stage (layered, roblox-vfx-reveal skill): part of replan step 5c.
