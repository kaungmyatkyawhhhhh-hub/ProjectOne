---
date: 2026-11-05
tags: [gymarc, progress, monetization, supplements, alters]
---
# GYM ARC - 5 Nov shop work: shop bugs, Supplements GAINS + STAMINA, alter tints removed

Back to [[00 GYM ARC Home|GYM ARC Home]] · Shops: [[GYM ARC - Pump Shop]] · Why: [[2026-11-05 GYM ARC Supplements - why 0 sales and how to sell more]]

In Studio only, **not published** (5 Nov). No receipts or ProcessReceipt code changed.

## Before publishing (open)
- **Products created (5 Nov, Creator Hub, owner OK):** Gains Supplement 3728450584 (25), Gains Supplement x5 3728450635 (99), Stamina Supplement 3728450686 (25), Stamina Supplement x5 3728450731 (99); Whey / BCAA tub icons, managed pricing on like the other products (so some regions pay less: the owner's account sees 23 / 90, the x5 tag follows the player's real prices). Ids are in `Config/Monetization`.
- **Private server test can't come before the publish** (a private server runs the published version). Plan: publish, join a private server right away, check Coach Dex (PC + phone), DNA Lab, supplements buy + apply, tint refund on the owner's save; roll back in version history if anything fails (safe: no save version bump).
- The owner's note "tints are back for owners" in the test list clashes with point 1 (removed for good). Built as point 1.

- 2-player check (Studio > Test > Clients and Servers > 2 players, both talk to Dex); after publishing, check that the Error report line stops.
- A real phone tap on the Dex prompt (ClickablePrompt is on).

## Owner decisions (5 Nov)
1. Alter tints: remove for good (Pump Shop, Inventory chips, body tint). Owners get what they paid (coins) or a similar skin; Robux buyers also a popup. Count owners first.
2. Supplements: build GAINS + STAMINA. Robux stays stronger / longer than coin, but not game-breaking (~1.6x cap, like a Legendary run card +60%). Coach Dex coin supplements stay exactly as they are. **No Luck for Robux** (paid random-item modifier: live odds + PolicyService). Luck stays coin-only, later.
3. Publish today after a private-server test (Coach Dex PC + phone, DNA Lab, tints, supplements). GEM parts stay switched off.

## Supplements GAINS + STAMINA (built)
| | Coach Dex (coins, unchanged) | NEW Pump Shop (Robux) |
|---|---|---|
| EXP | Creatine / Protein Powder +25% 10 min, Supplements +10% 15 min (one at a time) | **GAINS +60% EXP, 30 min**, stacks on top of a Coach Dex boost |
| Stamina | Coconut Water: half now + 50% faster 2 min; Shake: full + 50% EXP 30 s | **STAMINA: full now + refills 60% faster, 30 min** |
| Price | 250-1,200 coins | x1 25 R$, x5 99 R$ (shown from Roblox's real price; tag "SAVE n R$" = 5 x x1 - x5) |
- Both count on every rep, **Auto Rep too**. Using one again adds 30 min (max 60).
- Mass Gainer, Elite Pre-Workout, Whey Isolate, BCAA are **off the shelf**. Owned ones still work exactly as before; their 8 products stay in Config so an old / pending receipt still gives exactly what was bought.
- Config: `Config/Boosts` GainsSupp / StaminaSupp (art: Whey and BCAA tubs for now), `Config/Monetization` `Supp_GainsSupp_1/_5`, `Supp_StaminaSupp_1/_5` (product ids above), `Config/PumpShop` (Pump shelf + a "Boosts" shop opened from anywhere).
- **HUD boost slot:** a gold "+" BOOST tile at the end of the bottom-left boost row while neither runs (shop open for you, products exist). Tap = the same shop window (Pump Shop kit) with GAINS + STAMINA.
- **Moments of need ("See boost", max once per 5 min over all, never in the tutorial, never while that one runs or the shop is open):**
  - stamina runs out: the existing "Out of stamina!" card gets a 3rd button SEE BOOST (STAMINA);
  - NEW PERSONAL RECORD (3.5 s after the banner): "New record! Keep it going" card (GAINS).
  - No card after a fail / loss.
- **Analytics per placement:** `Offer_Shown_<p>`, `Offer_Tapped_<p>`, `Offer_Bought_<p>` for p = HudSlot, SuppStamina, SuppPR, PumpShop (+ the existing `Product_Bought_Supp_...`).

### Tests
- GAINS used with Creatine: EXP boost +25% +60% (2.22 -> 3.07). STAMINA: 83 -> 108 / 108 at once, regen x1.6, 30:00 each, a 2nd use -> 59:45.
- Prices / layout checked by borrowing the old Whey / BCAA product ids on the test client only (Roblox prices them 23 / 90 R$, so the tag read SAVE 25 R$). Config ids are back to nil (at test time).
- Coach Dex opens with the coin supplements unchanged. No script errors.
- Found + fixed: a "See boost" card could show under the open shop window (the shop isn't in `UIBus.CoverGuis`); now checked.

![[GYM ARC/Screenshots/2026-11-05_supplements/01_hud_boost_slot.jpg]]
![[GYM ARC/Screenshots/2026-11-05_supplements/02_supplements_window_gains.jpg]]
![[GYM ARC/Screenshots/2026-11-05_supplements/04_stamina_out_see_boost.jpg]]
![[GYM ARC/Screenshots/2026-11-05_supplements/05_see_boost_opens_stamina.jpg]]
![[GYM ARC/Screenshots/2026-11-05_supplements/06_pump_shop_counter.jpg]]
![[GYM ARC/Screenshots/2026-11-05_supplements/07_coach_dex_unchanged.jpg]]
(03 = the card-under-window bug, before the fix.)

## Alter tints removed for good
**Who owned one:** - Read-only scan of the live saves (`GymArcDataStoreV1`) of every player who ever reached an alter: `LB2_Alters` + `LB2_HallOfFame` (796) + the old `LB1_Alters` and both Tallest boards from 7'0" (89 more) = **885 saves**.
- **1 owner: the owner's own account** (848360565, `Alter_Pumped_Crimson`, 40,000 coins). No real player owned a tint.
- Tints were only ever sold for **coins** (40,000 / 80,000, prompt 61, on sale for part of 23 Oct). Never a developer product: nothing in ProcessReceipt, no Robux popup needed.

**Removal (built):**
- `DataMigrations.TintRefund` (every load, not a version step, so the place can still be rolled back): each `Alter_<alter>_<tint>` in `data.style.owned` -> its coins back (`Style.AlterTintPrice`: 1st tint 40,000, 2nd 80,000), the ids and the worn tints (`data.style.alter`) removed, a record in `data.style.tintRefund`. Runs once (after that nothing is left). Tested: 3 tints -> +200,000; run twice -> no double pay; a save with none -> unchanged.
- Code gone: `Style.Items` alter entries, `Style.Parse` "Alter", `StyleService` wear "Alter", `BodyService` tint, `MuscleRig` skin tint + `AlterTintPreview`, Inventory tint chips (`AltersPanel`). The price list stays in `Config/Style` only for the refund.
- The owner's save gets +40,000 coins on the next join after publishing. Skins (alter variants) are untouched.

Before this: tints were off sale since 23 Oct ([[2026-10-23 GYM ARC Auras tab, colour swatches, STYLE 15, STOP above boosts]]) and `StyleService.Buy` only sells the 15 name/title colours; the Pump Shop STYLE tab still listed owned ones under YOURS (`PumpShopClient.styleEntries`, fixed). The open question had been whether owners "can still use it": since 27 Oct a worn tint had no visible effect ([[GYM ARC - Body Alters]]).
![[GYM ARC/Screenshots/2026-11-05_shop_bugs/pump_style_no_alter_tint.jpg]]

## Bug fixed: DNA LAB empty and Coach Dex shop not opening (one cause)
- **What they were meant to do (notes):** DNA LAB = the coin DNA token next to the Robux x1 / x3 ([[2026-10-23 GYM ARC Gear, shop items, monetization and economy]], prompt 60). Coach Dex = SUPPLEMENTS (coin boosts + Shake Bundle, DNA token, DNA x3 for Robux), GEAR (Basic/Pro), SKINS.
- **Cause:** in `PumpShopClient` the line `local ROBUX_COLORS = {...}` (the colours of the Robux tiles) was lost when the PLATES tab code was added on 4 Nov (plates commit). Every Robux tile then crashed the shop's refresh: `PumpShopClient:240: attempt to index nil with 'ShakePack'`.
  - Coach Dex's SUPPLEMENTS tab has Robux tiles, so the refresh crashed BEFORE the window opened: nothing happened when you talked to him.
  - The Pump Shop's DNA LAB has the Robux x1 / x3, so it crashed after clearing the tiles: empty tab.
  - The Pump Shop's SUPPLEMENTS tab has no such tiles, so it kept working (that's why only supplements sold).
- **Live proof (Creator Hub > Error report, last day):** since version V1717 (4 Nov, 5:01 PM): 1,484 x `...with 'ShakePack'` (Coach Dex) + ~227 x `...with 'DnaToken'` (DNA LAB). ![[GYM ARC/Screenshots/2026-11-05_shop_bugs/live_error_report.jpg]]
- **Fix:** the line put back (same colours as the code backup). Nothing else changed in the shop.
- Checked all 620 scripts for other missing names of this kind: none found.

## Bug fixed: skateboarding inside the Gem Mine
- **Cause:** the no-skate box `Town.GemMineGym` covered only the middle of the cave (X 122..188, Z 94..143); the hall (`GemMineGym.Zone`) is X 68..214, Z 94..168. West, east and south parts counted as "outdoors".
- **Fix:** `Town.GemMineHall`: inside the cave's area AND below street level (Y < -1) = inside. A flat box that big would have blocked skating on the streets above. Both the SKATE button (client) and the server's 0.5 s check use it, so riding in from outside takes the board away too.
- Checked: cave west / east / south / middle / descent ramp = no skating; streets above the cave and the plaza = skating.

## Shop bug tests
- Studio, solo: fresh player (FreshPlayer, temp data) and the owner's max save (7'4"), PC and phone layout (TestInput Touch).
  - Coach Dex opens from his Talk prompt (walk up + E), all tiles incl. Shake Bundle / DNA / DNA x3. ![[GYM ARC/Screenshots/2026-11-05_shop_bugs/coach_dex_max_player_phone_prompt.jpg]] ![[GYM ARC/Screenshots/2026-11-05_shop_bugs/coach_dex_fresh_player.jpg]]
  - DNA LAB: coin token 25,000 + Robux x1 (90) + x3 (225), prices from Roblox. ![[GYM ARC/Screenshots/2026-11-05_shop_bugs/dna_lab_fixed.jpg]]
  - STYLE: no alter tint. ![[GYM ARC/Screenshots/2026-11-05_shop_bugs/pump_style_no_alter_tint.jpg]]
  - No console errors.


## Coin vs Robux supplements before the change
| Kind | Coach Dex (coins) | Pump Shop (Robux, x1 25 / x5 99) |
|---|---|---|
| EXP | Creatine +25% 10 min (1,200) · Protein Powder +25% 10 min (1,200) · Supplements +10% 15 min (900); one at a time | Whey Isolate +100% 15 min · Mass Gainer +150% 10 min; stack on top |
| Rep speed | Pre-Workout +25% 5 min (900) | Elite Pre-Workout +50% 10 min |
| Stamina | Protein Shake: full stamina + 50% EXP 30 s (250) | BCAA Recovery 2x regen 15 min |
| Robux at Dex | Shake Bundle, DNA Token, DNA x3 | — |
- Overlap: same 3 kinds; the Robux ones are already 2-6x stronger and stack (since 1 Nov). Nothing moved, hidden or repriced. The fix doesn't add any link from the Pump Shop to Dex (the Dex shop window already had a "Go to Pump Shop" link; Dex's line says "The PUMP SHOP in town has the strong stuff").
- Expect: with Dex's coin shop back, some players will buy coin boosts again (that was the situation before the bug).

## Numbers report that led to the build
Facts first:
- The 3-kind merge (Gains / Stamina / Luck, prompt 97) was never built: today there are 4 Robux supplements (above). There is **no Luck boost**, and Robux luck clashes with the owner rule of 29 Oct ("rolls are coins-only, no Robux luck") and the Playbook. Need a decision.
- Boosts already work during Auto Rep (they apply to every rep; nothing pauses them).
- Mass Gainer (x2.5) and Whey (x2) are the same kind of boost (EXP = Growth Spurt progress); Creatine and Protein Powder are both x1.25.
- Check needed before building: the overall EXP cap (x5, +1 per alter tier). A high player with trainers + passes may already sit at the cap, so a Whey/Mass Gainer would add little for them.

Proposal (coin boosts unchanged):
| Robux item | Now | Proposed |
|---|---|---|
| Whey Isolate (EXP) | +100% 15 min | +100% **30 min** |
| Mass Gainer (progress) | +150% 10 min | +150% **20 min** |
| Elite Pre-Workout (speed) | +50% 10 min | +50% **20 min** |
| BCAA Recovery (stamina) | 2x regen 15 min | 2x regen **30 min + full stamina on use** |
| Price | x1 25 · x5 99 | same; x5 card says "Save 26 R$" (5 x 25 = 125, real) |
Then (after OK): HUD boost slot with "+", "See boost" cards at stamina 0 / after a Growth Spurt or NEW PR (max 1 per 5 min, never after a fail or lost arm wrestle, close button), analytics per placement (stamina-0, HUD slot, PR, Pump Shop).
(Outcome: the owner chose two new supplements, GAINS + STAMINA, instead of this proposal; no Robux luck.)
