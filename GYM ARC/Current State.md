---
tags: [gymarc, handoff]
updated: 2026-12-04
---
# GYM ARC: current state (read first, update last)

Every session: read this first; at the end, rewrite it (short). Why things are the way they are: [[Decisions]].

## Goal right now
Christmas update launches Sat 5 Dec 15:00 UTC. The owner publishes; Claude never does.

## Changed on 4 Dec (Studio, not published)
- Applied the 3-video study ([[Roblox Playbook/Research notes/2026-12-04 YouTube - AI Roblox dev and revenue (30dev, Tap, Tizzy)/00 INDEX]]):
  - **Clippable:** a failed MAX OUT throws you off the rack (fall + plate drop + crowd "ooh"), "FAILED!" / "NEW RECORD!" over the head for everyone near, LIFT-OFF CHAMP pill.
  - **Analytics:** custom events `MaxOut` (weight; lift/fail, lift, liftoff/normal) and `LiftOff` (weight; lift, place, entrants). The intro already had its own funnel (12 Nov).
  - **Console:** B closes windows, the cursor lands on a window's first button, PUMP on Y / L2 (there was none), MAX OUT on D-pad up, a controller hint on the first machine.
- Owner's UI notes: PLAY glows (one blurred image), top-bar pills and chips have 10 px corners.
- New clay-toy icons (Gemini, matching SHOP / TRAINERS) wired: the whole boost row (VIP, 2x EXP, 2x Coins, Roblox+, coin boost, events, top rank, max boost, endless stamina, gift lift, the + slot), ITEMS / STATS / MENU, the LIFT-OFF trophy; vault `GYM ARC/Art/HudIcons/drawn/boost_4dec/` (README has the ids).

## Tests run
Play, 4 Dec: 9,000 lb MAX OUT fail (thrown off, falls, pop shows), crown + record pop via attributes, PLAY glow, pills, new icons in the side column and boost row; 0 script errors.

## Open
- Other icons still in older styles: the top-right TOP / DAILY / SETTINGS tiles, NEXT GOAL arrow, DAY gift (set_3dec, which the owner now calls AI-looking): redraw in the clay set next.
- Creator Hub shows an "Updated Agreements" popup (owner must accept or reject it).
- Not tested: a real controller, a real phone, 2 players (others seeing the fall / pop).
- Big-spender bundle (Tap): the shop tops out at 549 Robux (Titan Pack). A bigger pack needs a new developer product made in Creator Hub (owner).
- Ads (owner): put a video on the game page before any ad; test ~100 thumbnails, keep the 4-7% CTR ones.
- Duels (rework step E) not built.
