# GYM ARC: everything left from the 9 Dec live play + comparison
Status: FIXED = saved, not published · DOING = a session is on it · ROUTED = founder has it, not started · NEW = not sent to anyone before this note.

## Order (owner, 9 Dec): one step at a time; the owner says when to continue
Step 0 publish + verify · Step 1 first 5 min (bench cam, no auto-seat, PLAY move, number curve, body grows per set) · Step 2 middle game (Benny, PR moment, Growth Spurt prize) · Step 3 session length (auto-train, server event/Gift Lift, long goal, muscle glow) · Step 4 money + likes (Plate Shop test, store clean-up, like prompt, invite) · Step 5 ads after D1 ≥ 10% and 5-min ≥ 45% · Step 6 genes + big event. **Step 0 started 9 Dec.**

## A. Release + verify
- [ ] Publish the saved fixes (founder only). The live build is still v3291.
- [ ] Replay live after publish and tick every bug below (me, when the founder pings).
- [ ] Data read 10-11 Dec: D1 of the 7-9 Dec cohorts, 5-min stay, funnels for new players only.
- [ ] Ads: read the $20 run (plays, cost per play, CTR 4.6%, session, D1). Only $6 of $20 delivered → check bid/targeting. No more spend until D1 ≥ 10% and 5-min stay ≥ 45%.
- [ ] Thumbnail home test: read after ~7 days.

## B. Bugs (wave 1)
- FIXED v3412: B1 crunch cam in the wall · B3 cam through the roof · B5 squat behind the rack posts · B9 stuck after exit · B10 title cam at the wall
- FIXED v3417: B2 skin TRY ON over the price
- DOING dup-systems: B4 walking auto-seats you + 5-s auto-pick · B6 Gift Lift approach panel · B7 name tags over the spawn banner · B8 plate picker on BW machines
- DOING machines session: the flat bench top-down camera → side 3/4
- ROUTED: Gift Lift ProximityPrompt at 8-10 studs · the Winter Yard too dark at night

## C. Small details (NEW unless marked)
Spawn / world
- [ ] PLAY cuts straight to a busy HUD: no 1-2 s camera move into spawn (ROUTED earlier as part of B10, check)
- [ ] A floating black diamond-plate slab in the air near the crunch/pull-up corner (`ga_floating_slab`)
- [ ] A pink ornament and pendant lights clip into the camera near walls
- [ ] The pull-up bar is seen through a window/wall; the player is tiny there
- [ ] Other players' name tags float inside the squat rack, over the bar ("rongshop TINY")
- [ ] At the bench, another player lay on/next to the same bench, overlapping (two players, one station?)
Guidance
- [ ] "GO TO SQUAT RACK" button stays while you're standing at the squat rack
- [ ] The "Get back on the X and finish your reps!" banner sits on top the whole time you walk away; it nags
- [ ] GYM MENU holds just one item (MUSCLES), an extra tap for nothing
HUD / numbers
- [ ] The first-rep card says "+100 coins" while the pops show +3.5K/+3.7K: mismatched numbers
- [ ] The top pill "172K EXP · 4'0"": height never moved over 9 min
- [ ] Physique 38% vs Growth Spurt 37%: two different percentages for one goal
- [ ] STATS view: tiny labels around the body that overlap world objects (e.g. "Back 1,120" sits on a 45 plate)
- [ ] Plate picker: the 3rd plate (yellow, "x1") is cut off at the bottom of the panel
- [ ] Free gift timer hits 0:00 and pays a few coins silently: no popup, no sound (ROUTED as wave 2, ui-polish)
Store
- [ ] Every tab shows the same item twice (left detail panel + big centre card)
- [ ] Code-drawn pills: "1ST BUY +2 ROLLS", "0/6 SET", "DAILY DEAL · 16h 27m" (banned look). 9 Dec r7: 1ST BUY and DEAL are Kit.SlantTag kit art since slot 16e (v3499 checked); 0/6 SET still open (on hold)
- [ ] "Separately 347/498" with no strikethrough or saving shown
- [ ] A green arrow under VIP points at nothing
- [ ] Skins show a texture in a thin-ring circle, not a body wearing it (banned look)
- [ ] The store opens on BOOSTS, not PASSES
Physique / rebirth
- [ ] Physique shows grey mannequins, not your own avatar
- [ ] The Growth Spurt panel shows no prize (height gain, Beach Gym, what you keep)
- [ ] The Growth Spurt panel rows use a plain red text tag ("CORE")

## D. Design (ROUTED; founder orders them)
- [ ] Number curve backwards: small units per rep (+1 STR / +cm), soften diminish, visible multipliers → post-hof
- [ ] Core loop 1: the body grows a little every set (first)
- [ ] Core loop 2: PR moment + set summary
- [ ] Core loop 3: the Growth Spurt shows the prize
- [ ] Core loop 4: per-rep glow on the worked muscle
- [ ] Mega Gift Lift HUD meter/timer + a short event intro (Power Lifters Sled Push style)

## E. Growth levers (NOT routed yet, need the founder's call)
- [ ] The first 5 minutes: 5-min stay 37.5% → 45%; worst steps: 03 walk to the bench (9%), 09 2nd muscle (10.4%), 12 (9%)
- [ ] Benny wall: 65% never beat Benny after GS1. Check the logging first, then fix
- [ ] GS2 → GS3: 71% lost (likely the number curve, D)
- [ ] Session length (7 min): an idle/auto-train option, a server event every 10-15 min, an always-visible long goal (Power Lifters title + belt pedestal)
- [ ] Like ratio 68% (theirs 83-97%): a like prompt after a PR / Growth Spurt, never at the start
- [ ] Store conversion: 91 opens → 1 buy tap per week; the Plate Shop 72 buy taps → 1 plate (bug or price wall: test a buy by hand)
- [ ] Invite card 0.9% taps
- [ ] Later: genes as a rolled prestige layer (GENES tab locked), a server event with JOIN for everyone
- [x] Store COINS tab showed only HUGE COINS, twice; BOOSTS showed almost nothing (owner, v3491). Fixed in v3499 (store-pass-hero r7): policy re-list + retry, every pack once, details panel, last row centred, honest BEST VALUE. Owner call open: HUGE gives 12x less per Robux than Large mid-game.
