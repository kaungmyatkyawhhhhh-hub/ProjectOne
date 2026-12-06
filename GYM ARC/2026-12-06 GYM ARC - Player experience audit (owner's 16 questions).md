---
tags: [gymarc, audit, retention]
---
# Player experience audit (6 Dec 2026)

Owner asked: what needs rework / changes / removing / adding / polish / improving; what makes players leave, get confused, get overstimulated, keep playing, come back, keep lifting, get bored or not; what players like and want.

**Data gap:** the only real analytics are the 4 Dec snapshot of the old build (V2376, 28 days to about 2 Dec). There are no numbers yet on the Christmas build (live since 5 Dec). The first read is on 8 Dec (scheduled task `gym-arc-8dec-numbers`).

**Baseline (4 Dec):**
- D1 7.06%, D7 1.36%, D30 0.24%
- session 7.4 min; 5-min stay 39.1%
- 15.7% leave in under 60 s, 21.0% at 61-180 s
- payer 0.29%; like ratio 68%; CCU about 11

## Rework / improve
- **GS2 → GS4 wall:** 59.5% of GS2 players never reach GS3, and 61.1% of GS3 players never reach GS4. Only 32% finish the GS3 bar. [DATA] The fixes (beach reps 70→40, gifts every 2 min) aren't measured yet.
- **First spurt bar:** loses about 30% after the 25% mark. The first spurt comes about 28 h after first join on average. [DATA]
- **Offers:** StarterPackLimited and the AutoRep card get 0.2% taps. Cards at the right moment get 6-15% (SuppPR 14.8%). [DATA]
- **Coins:** spending removes only 46% of the coins earned. [DATA]
- **Alters 2-15:** each one is just a skin + 15% EXP. [GUESS]

## Remove
- **Repeated tutorials / Dex lines:** the only written player comment is "You always give me tutorials". [DATA n=1]
- **Early "come back tomorrow" line at about 3 min:** reads as a cue to quit. [GUESS]
- **The two 0.2% offer cards.** [DATA]

## Add
- **A visible come-back present:** a HUD chip with a countdown, 3 rolls + 3,000 coins + x2 EXP. About +1.0 D1 in the sim. [SIM]
- **`notify_key` secret (owner):** about +0.25 D1. [SIM]
- **Play together / player-vs-player:** the main debate-kid vetoes. [SIM]

## Polish
- **Real-phone check:** 86% of players are on phone or tablet. Check the joystick after STOP, plate FPS, touch scrolling and the GO TO DANTE camera. [TEST]
- **Join roll card:** the picture shows about 8 s late on a cold join. [TEST]

## Leave / bored
- **First 3 minutes:** 37% leave. Onboarding steps 09 and 12 lose 13.2% and 12.6%. [DATA]
- **Reps feel repetitive:** owner, 4 Dec. [TEST]
- **Ad players:** D7 0.23% vs 1.97% from Home. [DATA]

## Confused
- **Locked menu tiles tapped every day:** Trainers 232, Crew 121, Emotes 82. [DATA]
- **Old weight card / MAX OUT:** unclear (rebuilt as RECORD LIFT). [TEST]

## Overstimulated
- **v1914 sim:** 370 s of overload per 10 min. [SIM]
- **Still seen on 6 Dec:** 6 toasts in 19 s after the first GROW; 3 prompts at about 6.5 min (fixed in code only).
- **A high-level join (6 Dec test):** trainer reveal → roll card → BODY ALTER popup → Dex box, back to back before you can sit on a machine. [TEST]

## Keep playing / keep lifting
- **Trainer rolls:** 10,626 a day. Playtime gifts: 4,786 a day. [DATA]
- **Record lifts:** SuppPR has the best offer tap rate. [DATA]
- **Past the wall:** 57-69% of GS5-6 players convert. [DATA]

## Come back next day
- **D7/D1 = 0.19** (median 0.16): returners stay; day 1 is the problem. [DATA]
- **The old come-back gift:** claimed by 17%, worth about 2 min of play. [DATA]
- **The favourite prompt:** only at GS2, which 69% never reach. [DATA]

## Like / want
- **Top sellers:** VIP, Auto Rep and 2x EXP. Players pay for less tapping and faster progress. [DATA]
- **Votes:** 62.7% up (rivals 86-92%). [DATA]

## Top 5 actions
1. Read the 8 Dec data and re-rank everything by it.
2. Fix the first 3 minutes: fast first GROW, one thing on screen at a time, on a real phone.
3. Build the visible come-back present and set `notify_key` (about +1.25 D1 in the sim).
4. GS2→GS4 wall, if GS3 completion is still under 40%.
5. Cut repeated Dex lines and tours in the first 10 minutes.
