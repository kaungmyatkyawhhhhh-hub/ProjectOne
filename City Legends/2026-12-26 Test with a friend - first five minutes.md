---
tags: [city-legends, testing, owner]
created: 2026-12-26
---
# Test with a friend: the first five minutes (26 Dec 2026)

Job 2 of [[2026-12-26 Next five jobs]]. **State: not played yet. Waiting for the publish, then for the owner and a friend, all ten lines.**

## Before you play
1. **Don't publish yet.** Live is still version **2837** (checked on Roblox, 26 Dec): after jail nobody gets a car. The fix is in save 2894. But another job is working in the open Studio with the test save store on, and Publish sends what is open there. Wait until that job says "ready to publish" with a version number. Then: File > Publish > Publish.
2. **The friend:** 16 or older with Roblox's age check done, or your Trusted Friend. Their own account is fine if it has **never opened Myanmar City**. Roblox refuses a freshly made account without the age check.
3. **The phone:** a cheap one (Samsung A51, iPhone 9 or similar).
4. **Robux:** 25 for line 9, 199 for line 10.

## The test: answer yes or no
**The friend, alone on the cheap phone. Don't help.**
1. Did the language page come in under one minute, without the game closing?
2. Did the friend pick a car and drive off without asking you?
3. Did DELIVERED come, and did the cash go up?
4. Did the phone stay smooth, with GAS, BRAKE and steering easy to reach?

**Now you join the friend's server.** The friend first delivers the second parcel (it starts by itself). Then both: Menu > Map > Myanmar Plaza > FAST TRAVEL.

5. Do you see each other's car?
6. Friend: Jobs > City Police > TAKE JOB. Is the friend in a police car?
7. You: get out at the ATM (just ahead on the right pavement), hold "Break it open". The friend stops right beside you and stays. Does BUSTED come, and then jail?
8. You: press PAY BAIL within one minute. Are you back on the road in your car?

**You, with Robux**

9. Menu > More > Rewards > SPIN. Look at SPINS LEFT. Tap "5 SPINS" (it shows the chances), tap again, pay 25. Are there 5 more?
10. Shop > Double Pay > the small gift button > your friend, pay 199. Did the friend get it?

**How to answer:** "1 yes, 2 yes, 3 no ...", and the name of the phone. For a no: a few words or a screenshot. Couldn't try a line? Say "not tried".

## Good to know
- Line 2 and 3 work only once per account: the first drive never comes back.
- Same server: on Roblox tap the friend, then Join. Fast travel says no while a delivery is running: finish it first.
- On the big map tap a sign to see its name. ATMs are green coins on the small round map only.
- Line 7: you must not be on the City Police job yourself (Jobs > QUIT), or the ATM refuses.
- Line 7: no BUSTED? The friend must stand right next to you (within 22 studs) for 4 seconds. The star runs out after 60 seconds. The same ATM opens again after 4 minutes; another one stands by the mall, a little behind you.
- Line 9: "Free spins only" instead of the button = Roblox doesn't allow buying random prizes for this account. Answer "no" and say so.
- Line 10: 199 is the cheapest gift there is. Too much? "Not tried" is fine, then it stays open.
- In Burmese, City Police is မြို့တော်ရဲ and TAKE JOB is အလုပ်ဝင်မည်.

## Answers
**26 Dec, 08:31 UTC, the owner: "All ten yes". Not confirmed, so the table stays empty.** It doesn't fit what Roblox shows at that time:
- Live was still 2837. Its `server/Crime.lua` calls `ctx.startSpawn()` without the player and breaks off before the car (fixed at 23:09 UTC on 25 Dec, 2837 is from 19:02). So line 8 can't be a yes there.
- 201 visits before and after, nobody online, nobody new in the funnel, no First pay. The numbers can come late.
- The list was only a few minutes old.

Asked about line 8 (bail, then the car), the owner said: "Haven't tried it". So no line counts as tested; all ten are played on the fixed version.

| Line | Yes / no | What was seen | Repaired |
|---|---|---|---|
| 1 Loads | | | |
| 2 Drives off alone | | | |
| 3 First pay | | | |
| 4 Smooth, thumbs | | | |
| 5 See each other | | | |
| 6 Police car | | | |
| 7 Busted, jail | | | |
| 8 Bail, car back | | | |
| 9 5 spins | | | |
| 10 Gift | | | |

Phone: . Played on: . Live version: .

## For Claude, after the answers
- **Numbers before the test** (read 26 Dec, days 27 Nov to 25 Dec): Joined 1, Loaded 1, Car picked 1, On the road 1, Drove 1, First job started 0, First pay 0, Second pay 0. One new friend who gets paid adds 1 to each step up to First pay.
- **The question that works:** `open_cloud_invoke` POST `/analytics-query-api/v1/universes/10769952933/metrics`, scope `universe.analytics:read`, body `{"metric":"FunnelUserTotalCount","granularity":"None","startTime":"...","endTime":"...","breakdown":["FunnelStep"],"filter":[{"dimension":"FunnelName","operation":"In","values":["FUNNEL_TYPE_ONBOARDING"]}]}`. It answers with a `path`: GET `/analytics-query-api/` + that path.
- **Which version is live:** GET `/assets/v1/assets/121430381830562/versions?maxPageSize=50`, scope `asset:read`: the newest one with `"published": true`. The game page's "updated" time only shows the last save.
- Versions 2895 and 2896 (26 Dec, 08:19 and 08:24 UTC) saved themselves while the night-street job tested: don't publish them.
- **Live errors** (tried, works): the same metrics call with metric `ErrorCount`, breakdown `MessageHash`, no filter; then GET `/universe-performance-raqi/v1/events/logging/universe/10769952933/log-details?messageHashIds=<hash>&messageHashIds=<hash>&placeId=121430381830562`. Same scope.
- **Errors before the test** (20 to 26 Dec, 11 kinds, so a new one stands out):
  - 137 times "Failed to load object. PBR textures may not be visible" (PC: `CentralPaving`, `CL_GlassGloss`, `CrateWetConcrete`, `YgnBark` and some cars), 16 times no memory for an EditableMesh (PC), once a font error in the old chat (iPhone, old version 2808).
  - **Look at this with line 1:** five times "Script has run for over 22 to 37 seconds and may timeout" when a server started (`Main`, `Cortion`, `MallMovers`; first seen in versions 2637 and 2808). Nobody is online, so every new player starts a new server and could wait for this. It may also come from our own checks in the cloud on 25 Dec: not decided. None seen from 2837 yet.
