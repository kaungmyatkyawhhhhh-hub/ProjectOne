---
tags: [gymarc, monetization, limited]
updated: 2026-12-07
---
# GYM ARC: LIMITED items (study, design, sim): 7 Dec 2026

**Owner input:** Gym League (they spent 4k Robux there) shows limiteds with a stock, like "1932/2000". The owner's screenshot also had "2,100/3,500" on the ASTRAL DOMINION PACK.

**Founder line (kid-safe):**
- real global scarcity only;
- sold out = gone;
- cosmetic only;
- no fake numbers, no resetting stock;
- real end dates.

Research: [[2026-12-07 Limited items - Gym League + top games + rules]]. Reference screenshot: `GYM ARC/Research/offer_design_2026-12-07/gym_league_shop_owner.png`.

## 1. How Gym League does it (what we copy, what we don't)
- **Their limited packs are POWER**, not looks. The aura gives cash multipliers (2.5x), the gear gives growth or strength (3.5x), and the price is 1,749-2,249 R$. **We don't copy this:** ours are look-only.
- **Stock:** 5,000 is the only verified size (Halloween Pack). The counter most likely shows "left / total", like Roblox's own limiteds (unverified for Gym League). Their DAU is many times ours.
- **How the store works:** one or two limiteds at a time, tied to a big update. The next update removes the old ones. No known restock.
- **What we copy:**
  - one numbered limited at a time, tied to the event;
  - a premium price;
  - a live counter;
  - a themed card.

## 2. Roblox rules that apply (creator docs, Monetization)
- Never claim "almost out of stock" or "only for a short time" unless it's true.
- No timer that isn't accurate or that restarts.
- With minors: no pushy or urgent words ("View Item", not "GET IT NOW").
- What was paid for must keep working (a limited stays owned forever).

## 3. What the sim says (Calc/revenue/limited_sim.py → limited_sim.txt)
High-ARPPU calibration (1,469 DAU, payer conversion 0.25%, payers spend ~500-700). Event = 30 days. Every unit counted.

| case | sold in 30 days (p10-p50-p90) | sells out? | revenue vs base, p50 (p10..p90) |
|---|---|---|---|
| 799 R$ x 2,000 | 7-13-19 | never | +40% (+13..+60) |
| 799 R$ x 25 | 7-13-19 | no (runs down to ~12 left) | +40% (+13..+60) |
| 799 R$ x 10 | 7-10-10 | yes, ~day 23 in 27/40 runs | +29% |
| 499 R$ x 25 | 10-15-20 | no | +30% |
| 1199 R$ x 25 | 6-9-12 | no | +43% |
| 799, low appeal | 6-9-12 | no | +28% |
| 799, high appeal | 10-15-20 | no | +46% |
| 799, shown only in shops (low reach) | 3-7-10 | no | +17% |

**How to read it:**
- At our traffic about **7-19 copies sell in a month**.
- A **2,000 stock would sit at "1,987 / 2,000"** for months. That's true, but it says "not scarce", and the owner's Gym League feeling comes from a counter that MOVES.
- So the honest version for us is a **small, numbered stock: 25 copies** (#1-#25). It runs down visibly and can sell out if traffic grows (Christmas, a new thumbnail).
- **799 R$** gives most of the money with more owners than 1199 (more owners = more kids seeing it in servers).
- **The revenue numbers are optimistic.** The sim doesn't take budget away from other purchases. In real games a whale who buys the limited buys a bit less of something else. Expect more like **+10 to +25%** a month while it's on sale. The counter can't move if nobody sees it: a low-reach card halves the result.

## 4. The design (built, saved v2912; stock changed to 500 by the owner in v2918, NOT published)
**Owner, 7 Dec: stock 500** ("not below 500": room for the ad push; at the old 5k R$/day peak the sim sells ~40-57 in 30 days). Card text: "At most 500 will ever exist", never "only 500 exist". Read 25 below as 500.

**North Star:**
- a Christmas aura, **look only (no perk)**;
- **25 numbered copies**, **799 R$**;
- one per player;
- on sale until the event ends (**7 Jan 2027 00:00 UTC**, = Advent.EndsAt) or it sells out, whichever comes first;
- after that it's never sold again, and no reruns under any name.

**How a sale works (`ServerScriptService.Server.LimitedService`, rules in `Config.Limiteds`):**
1. BUY → PlayerAction `LimitedBuy` → the server **reserves** one unit in the global record (DataStore `Limiteds_v1`, UpdateAsync, so only one server writes at a time). Then the server opens Roblox's purchase prompt itself.
2. ProcessReceipt → `LimitedService.Grant` turns the reservation into a sale with a **serial number**. The player gets the aura (worn), `data.limiteds[key] = { serial }`, and the player attribute `Limited_NorthStar` = serial.
3. A cancelled prompt frees the unit at once. Reservations expire after 10 min.
4. The live count is copied to MemoryStore HashMap `Limiteds_v1` and read by every server every 5 s. The DataStore is re-read every 60 s.
5. Clients read these attributes on ReplicatedStorage:
   - `Limited_NorthStar_Left`;
   - `Limited_NorthStar_Stock`;
   - `Limited_NorthStar_State` = on / soldout / ended / off.
6. **The stock is written into the record the first time it goes on sale and is never raised.** A bigger Config stock is ignored with a warning, which is the no-restock guard.
7. Edge cases (Roblox can't refund a dev product):
   - the same purchase retried → given once;
   - a second purchase by an owner, or a receipt with no stock and no reservation (only an exploit can open that prompt) → **fallback items** (3 Titan Serum + 10 GAINS + 10 STAMINA, ~730 R$ of items, not random) and a message;
   - a late receipt that has a reservation → still honoured (logged as `over`).
8. Heal: a buyer whose save missed the grant (crash) gets it back on join or resync from the global record.
9. Analytics events:
   - `Limited_Reserve_<result>`;
   - `Limited_Sold_<key>` (value = serial);
   - `Limited_Fallback_<key>`;
   - plus the usual `FirstPurchase` / `ProductBought`.

Allowed for players where paid random items are restricted (it isn't random).

**Checked in Studio Play (Studio-only store `Limiteds_v1_Studio`, the real stock untouched):**
- reserve → receipt → serial #1, aura worn, 25 → 24 left;
- the same receipt 3x → one copy;
- an owner's 2nd purchase → fallback;
- sold-out record → reserve refused ("soldout"), receipt → fallback, sold stays 1;
- a raised Config stock → ignored with the warning.

## 5. Still to do (not mine)
- **Founder (Creator Hub):** create the developer product "North Star (Limited)" at **799 R$** and put its id in `Config.Limiteds` (`id = 0` now, so nothing shows or sells). **Turn OFF managed / dynamic pricing for this product:** the price must not change under a numbered item. After the event or sell-out, set the product to not-for-sale.
- **offer-design:**
  - the card and its place (Christmas window + Store);
  - the counter "**12 / 25 left**", the serial "**#7 of 25**" on the owner's tile, "Ends 7 Jan";
  - kid-safe words ("View" / "Buy", no "hurry");
  - the SOLD OUT / ENDED states;
  - wire BUY to `PlayerAction:FireServer("LimitedBuy", "NorthStar")` and listen for `LimitedBought` / `LimitedBuyFailed` / `LimitedFallback`.
- **VFX:** North Star's own aura look and orb icon. It uses the royal preset and icon as placeholders. Its look is what kids pay for: it must be better than what you can earn early, but never better than the endgame auras' tier.
- **Later limiteds:** one at a time, each with its own new key and name, only at events. Read `Limited_Sold_*` first.
