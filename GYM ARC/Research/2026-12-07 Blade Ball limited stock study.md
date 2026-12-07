---
tags: [gymarc, research, monetization, limited]
---
# Blade Ball limited stock study (7 Dec 2026)

Owner, 7 Dec: "check blade ball shop, they do limited stocks every 2 weeks and it all gets sold out. their monetization is really good".
This is a study only; nothing was built (publish freeze). Screens are in `Research/bladeball_limited_2026-12-07/`.

## 1. How Blade Ball does it

**Sources:**
- Blade Ball's own update showcases on YouTube (@Blade-Ball, 168K subs). Frames taken from two of them:
  - "INSANE NEW Limiteds!" (nNwgnBChDEw, ~4 months ago);
  - "NEW Winter Update & Battlepass" (DBxNaQiNxFA, 1 day ago).
- Sportskeeda update write-ups (Festivities update, Nov 2024; Battle Royale update).
- Search snippets of the fan wiki (Fandom and Namu). The Fandom pages block bots, so these are not confirmed page by page.
- RoWatcher / Rotrends for player counts.

### The Bundles shop (the paid limited tab)
| Item | Type | Price | Stock left / total (seen ~22 h after release) | Sold in ~1 day |
|---|---|---|---|---|
| Masked Horror Pack | sword + scythe + pack | **1,040 R$**, "GONE IN 6d 02h" | – | – |
| Astral Seraph Blade | sword | (bundle) | **3,785 / 7,500** | 50% |
| JACKPOT! | explosion (kill effect) | (bundle) | **2,469 / 5,000** | 51% |
| Proyection Sorcery Katana | sword | (bundle) | **3,218 / 5,000** | 36% |
| Starlit Halo Wings | wings / explosion | (bundle) | **379 / 1,500** | **75%** |

Screens: `bundles_stock_counter_astral_3785of7500.jpg`, `bundles_jackpot_2469of5000.jpg`, `bundles_starlit_wings_379of1500.jpg`, `bundle_pack_buy_1040_gone_in_6d.jpg`.

**Other prices and stocks** (news and wiki snippets):
- Starlight Pack: 1,499 R$ (4 weapons) or 2,399 R$ (5).
- Chroma Blade: 3,500 R$, 10,000 stock, one week (May 2024).
- King / Queen Blade: 4,999 R$, 5,000 each.
- Dual Dark Lotus Blade: 1,299 R$. Gothic Bunny Blade: 399 R$.
- Frostbane: "can only be claimed by 5,000 players" (from a 2/40 R$ spin).
- Celestial Whisper: "2.5k existing" (Clan reward).

**How it works:**
- **What a limited is:** cosmetic only (sword skin, explosion / kill effect, emote, wings). Abilities, the gameplay part, are not limited-stock. Every item has a **TRY** button and a big 3D preview on a lit pedestal.
- **Cadence:**
  - Bundles rotate every week. Every tile in the strip showed the same **"6d 02h"** timer, so the whole strip is one window.
  - New content comes almost every Saturday.
  - Events and battle passes run about **2 weeks** ("ENDS IN 13d 20h").
  - So the owner's "every 2 weeks" fits the event rhythm; the paid strip itself turns over weekly.
- **How stock is shown:**
  - a **"LIMITED QUANTITY"** red tag;
  - a **live "left / total"** number on every tile and as "STOCK 2469/5000" over the preview;
  - the same number in every server (global);
  - a **"GONE IN 6d 02h"** countdown.
  - A **Gift** button sits next to Buy.
- **Event-currency limited:**
  - "LIMITED STOCK! Regal Radianceblade … Out of Stock!", with "Resets in 3h" and "Restocks in 10h 58m".
  - Paid with event currency, so a free path that restocks on a timer.
  - Screen: `event_shop_limited_stock_out_of_stock_restocks.jpg`.
- **Lobby showcase:**
  - the newest item stands on a podium in the lobby with a floating name, a red **NEW!** tag and a big green **BUY** button;
  - a "MEGA WINNERS … obtained X" feed shows other players' rare pulls.
  - Screens: `lobby_new_item_podium_buy.jpg`, `sheet_winter_update.jpg`.
- **After sell-out:**
  - the item is never sold again;
  - **trading** keeps it alive: every item shows a RAP value, and a Trade Plaza and Trade Tokens exist;
  - resellers list sold-out sets.
  - **Trading is the main reason kids buy on day 1**: a limited bought for 1,000 R$ keeps or grows its trade value.

### Why it sells out
1. **Scale.**
   - Blade Ball has ~10-25K CCU now (RoWatcher: 7-day average ~16K; Rotrends: 14-day average ~24.6K).
   - Its stocks of 1,500-7,500 are about **0.1-0.4 copies per concurrent player**, sized so they really go in days.
   - GYM ARC has ~11-20 CCU, about **1,000x smaller**.
2. **Real, visible scarcity:** the counter moves while you watch, at 75% gone in a day.
3. **Value after purchase:** trade value, flexing in the lobby, kill effects everyone sees in every round.
4. **One window for the whole strip,** plus TRY and Gift: a parent can buy it for a friend.

## 2. Our North Star vs Blade Ball
| | Blade Ball limited | GYM ARC North Star (saved, NOT published) |
|---|---|---|
| Stock | 1,500-7,500 at ~16K CCU | **500** at ~15 CCU (= ~33 copies per CCU, about 100x more per player than Blade Ball) |
| Window | ~7 days per strip | 30 days (Christmas) |
| Price | 399-4,999 R$ (bundles ~1,000-2,400) | 799 R$ |
| What it gives | cosmetic + trade value | aura + its own lift FX kit + **real boost** (+100% EXP, 2X coins, Starlight) |
| Counter | live global left / total | live global left / total (MemoryStore) |
| After sell-out | never again, tradable | never again, no trading |
| Showcase | lobby podium + BUY, TRY, Gift | entrance-hall stand with the player's own avatar wearing it, Store feature card |

**The problem:**
- At today's traffic (1,470 DAU, 0.24% payers) the sim sells **~13 North Stars in 30 days** (p10-p90 7-19).
- With the ads (2x new players): ~24.
- The board would end at **"487 / 500 LEFT"**. That is honest, but it reads like nobody wants it: the opposite of Blade Ball's moving counter.
- Our stock must be sized to **our** traffic, not to theirs.

## 3. The GYM ARC "LIMITED DROP" plan

### The 5 key numbers
1. **Cadence: a new paid drop every 14 days, on Saturdays.** These are the Saturdays between the free candy-cane Saturday drops; both share one "drop day" habit. Each drop is on sale for **14 days or until sold out**.
2. **Stock: 10 per main drop at today's traffic. With the ads running and DAU doubling: 15-20.**
   - Set from the last 14 days' real traffic **before** the drop opens. Never changed after it opens.
   - Sim: with ads, 10 sells out on **day 9-11** in 21-34 of 40 runs.
3. **Price ladder:**
   - **799 R$ main** (aura + its own Blender lift FX kit + a real boost);
   - **299 R$ mini** (the same drop's aura in a second colour, smaller boost, no lift kit), **15 stock**;
   - **1,199 R$** only for a once-a-season showpiece.
4. **Sell-out target: day 7-11 of 14.** If a drop sells out before day 3, the next one gets +50% stock. If one ends under 50% sold, the next one gets -30%.
5. **Revenue (sim, 42 days):**
   - today's North Star alone (500 stock): **+24%** vs no limited;
   - 3 drops of 799 x 10: **+31%**;
   - **799 x 10 + 299 x 15 per drop: +51%** (p10-p90 +34..+73%), about **double what North Star alone adds**.
   - Payer conversion barely moves (0.25 → 0.26%): limited buyers are mostly kids who already pay. The drop raises spend per payer and gives payers a reason to come back on drop day. It does not create new payers; the Starter / first-buy work does that.

### What each drop is
- One new **LIMITED aura**: its own anime card art, Christmas or New Year colours.
- Its own **Blender lift FX kit**. Config.LiftFX already has ready kits: Frost, Inferno, Thunder, Galaxy, Gold.
- A **real boost** (premium rule), kept under North Star so the showpiece stays the best:
  - main **+25% EXP + 25% coins**;
  - mini **+10% EXP**.
  - Only one aura is worn at a time, so boosts never stack.
- A **serial number**: "YOURS: #7 OF 10". It is already in the Store code (the `serial` line).

### Where it shows (most of it exists already)
- **Store AURAS tab:**
  - the drop is the FEATURE card: anime art, LIMITED badge, live **"7 / 10 LEFT"** bar, real **"ENDS IN 6D 4H"**;
  - the AURA BOOSTS panel lists its boost.
- **Entrance-hall stand:** the player's own avatar wearing it; the board shows the same live count; the prompt opens the Store.
- **Drop day:**
  - one HUD tag on SHOP ("NEW DROP"), shown once per session, never a pop-up over play;
  - a one-line server message when someone buys: "<name> got FROST KING #3 of 10". This is the flex; Blade Ball's MEGA WINNERS feed does the same.
- **Before a drop:** the stand and the Store show **"NEXT DROP IN 2D 5H"** (a real date from Config).
- **Owner:** Roblox group shout + Discord post on drop day.

### Sold-out state
- The card stays for 48 h with a **SOLD OUT** stamp and "10 / 10 OWNERS", then moves to a **PAST DROPS** shelf (the Collection shelf) with the owners' count.
- Owners keep it forever with their serial; it is **never sold again**.
- We have no trading, so "never again" is the whole promise. Keep it.
- The stand flips to the next drop's countdown.

### Honesty rules (kid-safe)
- Stock is one real global number (MemoryStore, the North Star system).
- Never a fake "only 3 left": the counter shows the real number, even when it barely moves.
- Timers only count to a real end date in Config. No "restock" of a paid limited, ever.
- A real boost (premium rule), but nothing that blocks free progress. The free path stays the candy-cane Saturday auras.
- No pop-ups, no "buy now" interruptions, no crossed-out prices.
- Gift stays allowed: the Store already has GIFT.

### The first 3 drops (Christmas → New Year)
| # | Opens (Sat) | Closes (or sold out) | Main 799 R$ (aura + lift kit) | Mini 299 R$ | Stock (main / mini) |
|---|---|---|---|---|---|
| 1 | at publish (this week) | Sat 19 Dec | **North Star** (the Christmas showpiece, already built, +100% EXP / 2X coins / Starlight / LIFT FX) | – | **15** (was 500) |
| 2 | Sat 19 Dec | Sat 2 Jan | **Frost King**: ice aura + the ready **Frost** lift kit, +25% EXP +25% coins | **Snow Angel** (white/silver variant), +10% EXP | 10 / 15 |
| 3 | Sat 2 Jan | Sat 16 Jan | **Gold Rush 2027**: New Year gold + fireworks aura + the ready **Gold** lift kit, +25% EXP +25% coins | **Confetti** variant, +10% EXP | 10 / 15 |

Set the stock on each drop's opening day from the last 14 days' DAU. If the ads have doubled DAU, use 15-20 / 20.

**North Star decision for the founder:** it is not published yet, so its stock can still change honestly before launch. Recommended: **15 stock, sale to Sat 19 Dec.**
- The sim sells about 7-13 in that time at today's traffic and sells out with the ads.
- 500 would leave "490 / 500" on the board through Christmas.
- If "Christmas 2026 only, 30 days" must stay, then **20 stock to 6 Jan**, and drop 2 opens beside it as a second card.

## 4. Sim
`Calc/revenue/drops_sim.py` → `drops_sim.txt`.
- Calibration: high-ARPPU, payer_potential 0.0045, wtp_median 700, 1,150 new players/day ≈ 1,470 DAU.
- 42 days, 40 runs; global first-come stock; a kid who already bought a drop values the next one x0.8.

| Case (42 days) | + earned vs no limited, p50 (p10..p90) | Limiteds sold | Sell-outs |
|---|---|---|---|
| A today: North Star 799 x 500, 30 d | +24% (+4..+46) | 13 | never |
| B North Star 799 x 500, 42 d | +28% | 18 | never |
| C 3 drops / 14 d, 799 x 25 | +33% | 19 | never |
| D ladder 799 / 499 / 1199 x 25 | +37% | 19 | never |
| E 3 drops / 14 d, 799 x 10 | +31% (+11..+55) | 18 | some (day 11-13) |
| F 6 drops / 7 d, 799 x 5 | +30% | 17 | some (day 4-5) |
| **G 799 x 10 + 299 x 15 per 14 d** | **+51% (+34..+73)** | 42 | some (day 11-13) |
| ads: A | +144% | 24 | never |
| ads: E (799 x 10) | +151% | 29 | **most runs, day 9-11** |
| ads: E' (799 x 20) | +168% | 38 | rare |

**What the sim says:**
- At our size, **more drops + a cheap mini beats one big stock**. The extra comes from more things worth buying, not from scarcity.
- Weekly drops (F) are no better than every 2 weeks: too few buyers per week to fill even 5.
- So keep **14 days**, and size stock so it really sells out once the ads bring traffic.

**Limits (honest):**
- Appeal and scarcity lift are guesses.
- No cannibalisation and no drop-day return visits are modelled.
- The "+144%" ads rows are mostly the ads' extra players, not the drops.
- Read the gaps between cases at the same traffic.

## 5. What NOT to copy from Blade Ball
- Trade value as the reason to buy: we have no trading, and a trade economy is a big scam and support risk for kids.
- 1,000-5,000 R$ prices: our payers spend ~500-600 R$ in total. 799 is our ceiling for now.
- Stock in the thousands.
- Gambling-style spins for a limited (their 2 R$ / 40 R$ spins). Ours is a plain buy, a fixed price and a known item.

## Sources
- [Blade Ball YouTube channel (update showcases)](https://www.youtube.com/@Blade-Ball/videos): videos nNwgnBChDEw "INSANE NEW Limiteds!" and DBxNaQiNxFA "NEW Winter Update & Battlepass"; frames in `Research/bladeball_limited_2026-12-07/`.
- [Sportskeeda: Blade Ball Festivities! update](https://www.sportskeeda.com/roblox-news/blade-ball-festivities-update-northstar-reaper-celestial-whisper)
- [Sportskeeda: Blade Ball Battle Royale update](https://www.sportskeeda.com/roblox-news/blade-ball-battle-royale-update-spooky-showdown-haunted-merchant)
- [Blade Ball Fandom: Sword Skins/Limited](https://bladeball.fandom.com/wiki/Sword_Skins/Limited) and [The Merchant](https://bladeball.fandom.com/wiki/The_Merchant) (search snippets only, bot wall)
- [NamuWiki: Blade Ball swords & explosions](https://en.namu.wiki/w/Blade%20Ball/%EA%B2%80%20%EB%B0%8F%20%ED%8F%AD%EB%B0%9C) (snippet: 5,000-piece caps at 4,999 R$)
- [RoWatcher: Blade Ball](https://rowatcher.com/games/4777817887/blade-ball), [Rotrends: Blade Ball](https://rotrends.com/game/4777817887/Blade-Ball)
- [GameBoost: Blade Ball items](https://gameboost.com/blade-ball/items) (reseller; claims limiteds move only through trading)
