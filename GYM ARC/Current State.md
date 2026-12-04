---
tags: [gymarc, handoff]
updated: 2026-12-05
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
- Owner's UI notes: PLAY has a subtle deep-red glow (one blurred image); top-bar pills are round like Roblox's menu pill; one nameplate overhead (name + stars, then rank · alter · crew), titles off the head (`NameplateClient`).
- Icons v3 (blocky Roblox objects lit like TDS's menu icons; ITEMS = gym bag, STATS = Roblox arm + tape, MENU = locker; side-menu in-game outline ~1 px) wired: the whole boost row (VIP, 2x EXP, 2x Coins, Roblox+, coin boost, events, top rank, max boost, endless stamina, gift lift, the + slot), ITEMS / STATS / MENU, TOP / DAILY / SETTINGS, the NEXT GOAL arrow, the gift (Config/UI Icon3D), the LIFT-OFF trophy; vault `GYM ARC/Art/HudIcons/drawn/boost_4dec/` (README has the ids).

## Changed later on 4 Dec (Studio, not saved / published)
- Trainers: a body type each (Config/Trainers.Builds); animation + behaviour rework built (walk at your pace, stand still, smooth turns, emotes on spurt / MAX OUT / level up / equip, own flex pose, one safe fade). [[2026-12-04 GYM ARC - Trainer animations + behaviour rework plan]]
- Wordmarks: 23 drawn letterings (ranks, rarities, stages) via `Shared/UI/Wordmark`; not on the roll card's rarity pill (TrainerClient register limit).
- Early game + tutorial TOP 15 built, fresh-player run 0 errors. [[2026-12-04 GYM ARC - Early game + tutorial rework plan]]
- FPS pass 3 (same look): 6 small script fixes, ~5-8 ms/s script time saved. [[Progress/2026-12-04 GYM ARC - Optimization pass (same look)]]
- Posing comp warning fixed. TestChristmas / AdventTestDay cleared (nil).
- Night 4 Dec: POWER RING (last rep of each set + SECOND WIND), plate rack + no-cap zones, gym gains x1.25/x1.5/x2/x2.5, chrome bars, jump button hidden on machines, NEXT card one outline, 145 flicker spots fixed, Frost Titan loading picture re-rendered with muscles, SFX levels measured and fixed. See [[Decisions]] (4 Dec night).
- POWER RING tested with real clicks (PERFECT / GOOD / MISS + SECOND WIND reach the server); fix: a tapped miss shows EARLY / LATE, SECOND WIND waits 0.6 s after a miss.
- Not tested: the ring on a real phone, the jump button on a real phone, zone bonus after the cut (x1.05 / x1.15).
- 5 Dec (early): ONE weight picker = the plate rack (- / + gone on plate machines, PLATES in +'s spot), plates v6 (smooth, thick, max 8 a side, real bumper colours, chrome hub), trainer feeding removed (snacks refunded in coins). The bar now shows exactly the rack's plates (PlateLook.Split; forged steps = the tier's plate). Forged tiers are named by weight: 100 / 120 / 140 / 160 / 180 / 200 LB (owner, like Untitled Gym Game); the free big plate is a teal 75 LB. Rival study: [[Research/Gym games study 2026-12-04 (weights + plates)/00 Gym games study - weights + plates]]. Not tested: v6 FPS on a phone, the snack refund on a real save.
- 5 Dec: PLATE SHOP at Coach Dex's desk (F), buy plates with EXP + coins (server-checked), shop window = plate grid by weight with silhouettes (like Untitled Gym Game). Then: forged plates are grip plates (handle cut-outs), the rack = plate pictures (tap adds, REMOVE takes the last), 100 LB free. Not done: more plate steps (after launch). Test the F prompt by hand.
- 5 Dec night: the rack loads plates freely (what you tap stays on the bar, REMOVE takes the last one, the card shows the real total), the locked AUTO REP (PASS) button shows from the start, phone layout fixed (rack, STOP, TALENT). See [[Decisions]].
- **Owner: save + publish the place** (all of the above lives only in the open Studio until then).

## Tests run
Play, 4 Dec: 9,000 lb MAX OUT fail (thrown off, falls, pop shows), crown + record pop via attributes, PLAY glow, pills, new icons in the side column and boost row; 0 script errors.

## Open
- 4 Dec deep rework (5 workstreams) built: see [[Progress/2026-12-04 GYM ARC - Deep rework built (5 workstreams)]]. Plans in the GYM ARC folder (Christmas review + launch checklist, retention, systems, everything else) and Monetization/ (148 ideas).
- Owner: Creator Hub products for Christmas (Holiday Pass 399, cane packs, restore-a-present) and the config keys incl. Xmas_CaneMult; notify_key secret.
- REAL data read 4 Dec (28d): D1 7.1%, D7 1.4%, payer 0.29%, R$48K, phone+tablet 86%, console ~0%. Biggest quit point = Growth Spurt 2-4 (fixed in the unpublished Christmas build). Re-read the funnels + payer % 1 week after publishing. Analytics account in Chrome: HEINHEIN1922.
- Offers: Starter Pack 1x a session; Auto Rep card at 150 reps; 2x EXP card after each spurt.
- HUD look settled (owner picked it from a screenshot): the ORIGINAL 30 Nov glass card with its rim, on the top bar, NEXT GOAL, item bar and boost row; item bar + boost row = the same card piece; boost row smaller and level with the item bar; drawer rows stable.
- Not tested: a real controller, a real phone, 2 players (others seeing the fall / pop).
- Big-spender bundle (Tap): the shop tops out at 549 Robux (Titan Pack). A bigger pack needs a new developer product made in Creator Hub (owner).
- Ads (owner): put a video on the game page before any ad; test ~100 thumbnails, keep the 4-7% CTR ones.
- Duels (rework step E): owner "good idea, but do later" (4 Dec). After the Christmas launch.
