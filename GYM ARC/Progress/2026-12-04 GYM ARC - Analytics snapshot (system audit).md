---
date: 2026-12-04
tags: [gymarc, data, analytics, audit]
---
# GYM ARC: analytics snapshot for the system audit (4 Dec 2026)

Goal: find where players are unhappy, before changing any system. Source: Creator Hub in the owner's Chrome, read 4 Dec 2026.

## Result: analytics were locked
The Chrome session is signed in as **Bloxvin_YT**, in the creator context **Myanmar Builders Club** (the group that owns GYM ARC). RoPro showed "Account switch detected" when the first page loaded. Every analytics chart for GYM ARC said **"No access. Contact the owner to grant you permission or switch accounts"** or **"User does not have permissions on this resource."**

| Page (create.roblox.com/dashboard/creations/experiences/10769199336/...) | What it showed |
|---|---|
| analytics/engagement (last 28 days) | No access: DAU, new vs returning, average playtime, total playtime, session time, first-session retention, sessions, MAU |
| analytics/retention (last 56 days) | No access: D1, D7, D30, stickiness; cohort table "User does not have permissions" |
| analytics/funnels | "Request failed" (no funnel list loaded) |
| analytics/monetization (last 28 days) | No access: hourly / daily Robux spent, Robux sources |
| analytics/audience (Demographics) | No access: country, gender, age, language |
| analytics/custom-events, analytics/overview | 404 Page Not Found (these URLs don't exist any more) |
| dashboard/analytics?tab=Experience | Lists no experiences for Myanmar Builders Club ("Publish an experience") |

The experience sidebar also has no Analytics group for this account. So this account has lost (or never had) analytics permission in the group.

## The only numbers readable (public, Experience Overview, 4 Dec 2026)
- Like ratio: **68%** (it was 74% before 10 Nov and 69% on 10 Nov: [[2026-11-10 GYM ARC - Why the like ratio fell (74 to 69) + fix prompt]]).
- Playing now: **11** (CCU at the time of reading).
- Visits: **181,819**.
- Last update: 4 Dec 2026, 5:38 AM.

Not available today: DAU, session length, playtime, D1/D7/D30 and benchmarks, new vs returning, funnels (Onboarding, FirstMinutes, Intro, FirstGrowthSpurt, Progression), custom events (MaxOut, LiftOff, Offer_Shown_*, Shop_Opened, BodyAlter, FirstGrowthSpurt), payer conversion, ARPPU, top products/passes, economy sources/sinks, device split, age.

## What the data says players dislike
Today's data can't answer it (no access). Last known signals, from earlier notes (not today's numbers):
- 16 Nov, 28 days ([[2026-11-16 GYM ARC - Why the CCU fell (ads stopped, rec boost faded)]]): **14.9% leave in under 60 s and 22.3% in 61-180 s** (about 37% gone within 3 minutes); D1 retention **7.19%** (7 days, below the genre band); playtime 14.2 min; co-play 0.016 days; play days D2-7 0.28.
- 12 Nov ([[2026-11-12 GYM ARC - Does the intro make players leave (funnel)]]): the onboarding funnel loses players around the intro; the funnel page already said "Request failed" then too.
- Like ratio still falling: 74% → 69% (10 Nov) → **68%** (4 Dec).
- CCU 11 now vs 20 on 16 Nov and 50-100 during ads.

## To get the numbers
Either sign Chrome into the owner's own Roblox account (the group owner), or in the group give Bloxvin_YT's role the **analytics** permission (Group > Configure > Roles). Then re-run this pull.
