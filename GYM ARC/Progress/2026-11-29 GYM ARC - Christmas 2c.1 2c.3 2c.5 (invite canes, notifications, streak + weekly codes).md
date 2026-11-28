---
tags: [gym-arc, progress, christmas, retention, review-loop]
date: 2026-11-29
---

# Christmas open list part 2: 2c.1 invite present, 2c.3 notifications, 2c.5 streak + weekly codes

Follows [[2026-11-29 GYM ARC - Christmas 2f.2 2f.3 + Gem Mine ceiling R12-14]]. Last save: **v2124** (Studio, not published; pre-save steps done).

## 2c.1 Friend invite = a present for BOTH
- `Config/Advent.InviteCanes = 25`.
- FriendService `giveInviteCanes`: while `Advent.Active`, the inviter gets 25 Candy Canes per friend counted (the existing invite record: once per friend per UTC day), and the brand-new friend gets 25 with the welcome boost. The canes fly into the counter (AdventClient "Canes", source "Invite").
- CALENDAR tab: a gold **INVITE: BOTH GET 25 [cane]** button (236x42, dark people icon) opens Roblox's invite screen (`UIBus.InviteFriends`, FriendClient: launch data `invite:<UserId>`).
- Not live-tested: needs two real accounts and an invite join.

## 2c.3 Experience notifications
- AdventClient: Roblox's "turn on notifications?" prompt about 6 s after a calendar claim, once a session, only when `CanPromptOptInAsync` says yes (the daily claim already did the same).
- NotifyService sends the Christmas message while the event is on: `Config/Notifications.XmasMessageId` / `XmasCategory "Christmas present"`.
- **Owner:** make the "Today's present is ready" message in Creator Hub > Engagement > Notifications and paste its id into `Notifications.XmasMessageId`. Until then the daily message is sent, as before.
- "Gift Rush in 10 min" is not needed: Gift Rush was cut in the redo.

## 2c.5 7-day streak in the calendar + one code per week
- Calendar footer: "0/24 OPENED · N-DAY STREAK" (orange, `data.daily.streak`; the daily streak already pays its own ladder in DailyService).
- Codes can now give Candy Canes (`reward.canes`, max 500; CodeService pay / describe / the admin `code add` accept it).
- Weekly codes in `Config/Codes.Default`, each ends 23:59:59 UTC on the last day of its week:

| Code | Reward | Ends |
|---|---|---|
| XMASWEEK1 | 30 canes + 1,800 coins | 11 Dec |
| XMASWEEK2 | 30 canes + 1 roll | 18 Dec |
| XMASWEEK3 | 40 canes + 2 shakes | 25 Dec |
| XMASWEEK4 | 40 canes + 2,700 coins | 1 Jan |
| XMASWEEK5 | 50 canes + 1 roll | 7 Jan |

- **Owner:** post one code a week in the Discord and the group. Every code works as soon as the update is live, so keep them secret until their week.

## Calendar review loop (ChatGPT + Gemini)
| Round | ChatGPT | Gemini |
|---|---|---|
| CAL1 (streak + INVITE +25 squeezed in the footer) | 8.8 | 8.6 |
| CAL2 (window +24 px, one calm footer line, "INVITE: BOTH GET 25", dark icon, "39 DAYS LEFT" 16 px, OPEN! pills 3 px lower, brighter locked gifts) | **9.2 PASS** | **9.2**, nothing blocks |

Gemini optional: hide the daily "DAY N STREAK" toast while the CHRISTMAS window is open (it overlapped the title in the shot).
The window is 24 px taller on the REWARDS tab too (not re-shot).
Shots: session folder `review_r12` (CAL1_invite, CAL2_invite).

## Still open
Phase 3 winter look in the other gyms (Gem Mine, Golden Era, Beach, Members, VIP); Phase 7 (phone FPS and timing, 2-player MEGA GIFT LIFT, launch end to end with TestLaunchIn); phone/tablet HUD sizes; the mine at night.
