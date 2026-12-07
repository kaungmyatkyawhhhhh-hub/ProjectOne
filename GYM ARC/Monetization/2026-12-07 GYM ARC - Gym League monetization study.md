---
tags: [gymarc, monetization, research, competitor]
created: 2026-12-07
---
# Gym League: how its monetization works, and what we take (7 Dec 2026)

Owner: "how is the monetization of gym league so good and so tempting and their gamepass icons look so complex too and i think it uses so many psychological and marketing tricks. we need to study those". The owner spent about 4k Robux in Gym League.

**Sources**
- Roblox public APIs, pulled on 7 Dec: all 25 passes and 225 developer products with prices and descriptions. Raw list: `GYM ARC/Research/gym_league_2026-12-07/catalogue_products_raw.txt`.
- Pass and product icons downloaded into the same folder: `pass_icons/`, `product_icons/`, and the sheets.
- 3 YouTube videos, with frame sheets every 12 s:
  - "I Bought BEST ASTRAL Pack" (Mm9HF1p50-g);
  - "I Spent All My Robux On LIMITED WHEEL" (kGVjt3BULD0);
  - "I Bought INSANE Voltstorm Pack" (QG2-Q-nYLb8).
- The owner's shop screenshot: `GYM ARC/Research/offer_design_2026-12-07/gym_league_shop_owner.png`.

**Not done:** I did not play it with play-roblox, so pop-up timing after joining is not logged. YouTube blocked one video ("I Bought Every GAMEPASS") with its bot check. Nothing was bought.

**The game:** Gym League by 1v2 Studios (verified group). Universe 5972059550, 837M visits, 3.9M favourites, made May 2024, updated 4 Dec 2026 (Update 10).

## 1. The catalogue in numbers
- **25 game passes:** 30 to 1,499 R$.
- **225 developer products:** 7 to 5,999 R$.
- Every pass also has a **(Gift)** copy at the same price.

That is about 10x more things to buy than we have.

### Passes (price ladder)
| R$ | Pass | What it gives (their own words) |
|---|---|---|
| **30** | Pumped | +20% muscle gain, "Pumped" title (**the entry item: a PERMANENT pass for 30**) |
| 150 | Instant Spin | skip roll animations, "Impatient" title |
| 187 | Galaxy Weight | a weight 2x heavier than the world's heaviest |
| 200 | Triple Open | open 3 auras / gears / poses at once |
| 262 | VIP | +50% muscle, VIP aura (x1.5 cash), golden body alter, chat tag, title |
| 262 | Hyper Pump | +100% pump, title |
| 299 | Potion Master | potions last 50% longer |
| 300 | Muscle Man / +1 Upgrade Slot / Extra Gear Slot | +100% muscle, **bigger muscles on your character**; or slots |
| 399 | 2X Quest Cash | |
| 450 | Auto Train (Auto Loads) | trains and loads weights for you |
| 487 | Extra Cash / Intelligent Trainer | +50% cash, "Filthy Rich" title / +50% speed and pump |
| 499 | Gigachad Trainer, 2X Hero Tokens, 2X Temple Marks | |
| 525 | Lucky | lucky rerolls, title |
| 549 | Cosmetics | |
| 562 | Stamina Master | |
| 599 | Hero / Temple Training Contract | +25% gains, only inside that gym |
| 750 | Mutated Genes | +200% muscle, **huge muscles on your character**, title |
| 799 | 2X Competition Cash | |
| **1,499** | Cosmic Weights | "The most powerful weights to exist" (**the anchor**) |

### Products (the patterns, not all 225)
**Tiny entry items (7-37):**
- timed "Shiny" boosts: 7 / 15 / 22 / 37 / 60 / 75 / 97 ... up to 600 for 48 h;
- potions 30;
- +1 Spin 30;
- "[-50%] +1 Spin" 27.

**Level skips:** "+1 Level" 30 up to "+35 Level" 1,024 (a flat ~29.3 R$ a level). "Skip All" 750. "Restart Season" 75.

**Area pack pairs:** each gym sells a full-price pack AND a "[DISCOUNT]" pack:

| Gym | Discount | Full price |
|---|---|---|
| Beach | 199 | 600 |
| Underground | 299 | 499 |
| Legendary | 399 | 599 |
| Golden | 499 | 799 |
| Tech | 599 | 899 |
| Gravity | 799 | 999 |
| Pirate | 999 | 1,499 |
| Hidden | 1,499 | 1,999 |
| Prison | 1,999 | 2,450 |

So the crossed-out price is the price of a real product that also exists.

**Pack ladder for each new area** (Hero Gym and Temple, both added 23-26 Sept 2026):

| Pack | R$ | Limit per account | Contents |
|---|---|---|---|
| Launch Offer | 99 | 1, launch window only | |
| Boost | 79 | 3 | |
| Starter | 199 | 1-2 | |
| Grinder | 399 | 2-5 | |
| Ascension | 799 | 1-3 | |
| Collector | 1,499 | 1 | **exclusive cape / halo, aura and a "Collector" title** |

**Currency ladder** (Hero Tokens / Temple Marks): 300 / 1,000 / 3,000 / 7,000 for 49 / 149 / 399 / 799. That is 6.1, 6.7, 7.5 and 8.8 per Robux, a quiet bulk bonus. The descriptions say "purchased tokens are not doubled" (honest fine print).

**Money packs with joke names:**
- A little money 37
- Some Money 150
- Enough Money 412
- Filthy Rich 600
- A lot of Money 750
- Insane Money 1,875

**Limited global packs** (two items joined by "+"):

| Pack | R$ | Contents | Global stock |
|---|---|---|---|
| Astral Dominion | 2,199 | aura 2.76x muscle / 3.36x cash + gauntlets | "limited to 3,500 packs" |
| Voltstorm | 1,350 in game | aura + gauntlets | "limited to 2,500 packs globally; one per account" |

The owner's "2,100/3,500" is the **real global sold-count**, written into the product description.

**Limited Time Spinner:**
- **Prices:** 799 for 1 spin / 5,999 for 10 in the API. The wheel shows 640 / 4,800, a live discount (each of the 10 costs 480).
- **Odds:** an "ODDS" button.
- **Honest rules on the wheel:** "View every reward and your current odds ... before purchasing". "Owned auras & full gear stacks excluded", so there are no duplicates. "Odds are rounded".
- Gift versions exist.

**Battle pass ("GYM Pass"):**
- premium 263 / 499;
- BP currency 180-3,600;
- free and premium rows;
- a HUD countdown "20:11:25:57";
- premium rows hold crates with visible odds, e.g. "Helsing Aura 0.1%" next to four "+2,500$" tiles.

**Bundle offers in the shop:**
- **What the card shows:** a rotating card with a 24 h countdown, e.g. "Auto Farmer Pack" 337 = Auto Train (450) + Pumped (30). The real sum is 480, so it is about 30% off.
- **Crossed-out price:** the crossed number in the owner's screenshot is not readable; check that it equals the real sum.
- **More bundles:** All In One Pack 750, Premium Pack 787, Monster Pack 862, Spin Pack 937, x5 sets 899, and event packs (Halloween 1,749, New Years 1,999, Olympus / Cosmic / Flaming 2,500).

**Store Credit:** free credits (events / codes) that you can "USE 1 CREDIT" on a pack instead of "BUY WITH ROBUX · 1350".

### Where you see the offers (from the video frames)
- **In the world:**
  - a 3D **pack stand at spawn** with the two item pictures, the pack name in huge neon, the live counter "105/2500", the price, a glowing BUY pad and a STATS board;
  - an aura preview spinning in glass cases.
  - See `voltstorm_world_stand.jpg`.
- **HUD:**
  - left column: AURA, CLANS, CUSTOM, **SHOP**, GYM, STATS, TRADE, POWER-UP;
  - a **SPINNER** wheel button on the right edge;
  - a "GYM Pass" countdown;
  - an event countdown;
  - **a bottom row of your OWNED pass icons** (Muscle Man, Pumped, Extra Cash, VIP, Mutated, Hyper Pump, Stamina Master ...), like a trophy shelf.
- **Nameplates:** the title over your head ("OMNI KING", "UNRIVALED") plus your muscle number. Bought passes change your **body size**, which everyone sees.
- **Leaderboards in the world:** Lifetime "Top 100 Time Played", "Top 100 Money", and more.
- **Competitions every few minutes** ("School Competition starts in 0 sec", "Shiny Competition"), with Auto-Join. You are compared with others all the time, which sells muscle passes and 2X Competition Cash.
- **Locked gyms** ("LOCKED: Gravity GYM, Unlock Plasma Body Alter, 800K$"): a gate that muscle and cash passes speed up.

## 2. How the design works (Gym League)
1. **The entry item is a real permanent pass for 30.** "Pumped" is cheaper than a potion pack and you keep it forever (+20%, a title). The first purchase barely hurts, and it shows up in your owned-pass row right away.
2. **Stacking multiplier passes = a commitment ladder.** Pumped +20% → VIP +50% → Muscle Man +100% → Mutated +200%. Each one is a "bigger version" of the last, and they all stack. Once you own one, the next is the obvious step.
3. **Anchor and decoys.**
   - Cosmic Weights 1,499 and the 2,199 / 2,450 packs make 262-499 feel normal.
   - The [DISCOUNT] / full-price twins make the discount feel huge, and the full price is a real product.
   - Odd prices (262, 337, 487, 562) look exact and calculated.
4. **Bundles of 2 joined by "+".** Each bundle pairs a power item with a cosmetic/status item (aura + gauntlets, Auto Train + Pumped). The "+" makes it read as "two things for one price".
5. **Need moments.**
   - a new gym launches → a Launch Offer 99 (once, real window) plus a 5-step pack ladder for that gym's currency;
   - a locked gym → muscle and cash passes;
   - competitions → muscle passes and 2X Competition Cash;
   - an empty spinner → spins.
6. **Rotation and real limits.**
   - a 24 h rotating bundle card;
   - per-account limits (1 / 2 / 3 / 5);
   - **global** stock on the showpiece packs with a live counter;
   - event packs that leave.
7. **Visibility = social proof + status.**
   - bigger bodies, titles, auras (with a "Show Others Aura" setting);
   - nameplate ranks;
   - Top 100 boards;
   - the global counter ("2,100 people already bought this");
   - the pack stand at spawn, where everyone walks past it.
8. **Collection completion.** The owned-pass row on the HUD shows your set. A Collector pack gives a "Collector" title.
9. **Gifting everywhere.** Every pass and spin has a Gift copy, so friends, and parents through friends, can pay.
10. **Variable rewards with odds.** The spinner and crates show odds, a 0.1% chase aura and lots of filler tiles. Every spin is a near-miss.

## 3. The psychology and marketing tricks (where each appears)
| # | Trick | Where in Gym League |
|---|---|---|
| 1 | **Foot-in-the-door / low entry price** | Pumped pass 30, potions 30, shiny 7 |
| 2 | **Anchoring** | Cosmic Weights 1,499 at the top of the pass list; 2,199 Astral; 5,999 spins |
| 3 | **Decoy / twin pricing** | "[DISCOUNT] Pack - Golden" 499 next to "Pack - Golden" 799 |
| 4 | **Bundling / perceived value** | "A + B" packs; Auto Farmer 337 vs 480 separately |
| 5 | **Scarcity (real global stock)** | "2,100/3,500", "105/2500", "one per account" |
| 6 | **Urgency / FOMO** | 24 h rotating card; launch-window offers; event and GYM Pass countdowns |
| 7 | **Social proof** | live sold counter; other players' auras and bodies; Top 100 boards |
| 8 | **Status display** | titles ("Filthy Rich", "Mutated", "OMNI KING"), huge muscles, golden body, VIP tag |
| 9 | **Commitment ladder** | stacking muscle passes; Boost → Starter → Grinder → Ascension → Collector |
| 10 | **Endowed progress / collection** | owned-pass row on the HUD; battle pass tiers; Collector title |
| 11 | **Variable rewards + near-miss** | spinner and crates: 0.1% aura beside four "+2,500$" tiles |
| 12 | **Sunk cost** | battle pass "level up to redeem tiers"; season restart 75 |
| 13 | **Loss aversion** | "Owned auras excluded" (no wasted spins = feels safe); limited packs leave |
| 14 | **Price framing** | per-level pricing (29 R$ a "level" feels small); bulk ladder per R$; spinner 10x = 480 each |
| 15 | **Humour / identity framing** | joke money names; "Impatient" title for Instant Spin; Gigachad Trainer |
| 16 | **Free sample → upgrade** | Store Credit lets you get a pack once for free and see the Robux price next to it |
| 17 | **Physical placement** | the pack stand at spawn = a shop window in the world, not hidden in a menu |
| 18 | **Gifting / third-party pay** | (Gift) copies of every pass and spin |

## 4. Pass icon art: why it looks "complex" and premium
See `pass_icons_closeup.jpg` and `pass_icons_60px_test.png`.

**The layers, back to front:**
1. **Frame:**
   - a **hexagon badge** with a thick coloured bevel (tier colour);
   - a thin dark inner rim;
   - a black/dark-navy field;
   - the frame shape never changes, so 25 icons read as one set.
2. **Back glow:** an energy texture in the tier colour (red lightning for Hyper Pump, gold for Stamina Master, cyan for Intelligent Trainer, a galaxy swirl for Galaxy Weight). It fills the field and is brightest behind the subject.
3. **Subject:**
   - **a Roblox body render** (blocky head, huge muscles), lit from below/behind;
   - **a strong rim light in the tier colour**;
   - glowing eyes (white/yellow/cyan);
   - the face is often a dark silhouette, so the shape and the glow do the work;
   - the body is cropped by the frame at the waist, and the shoulders touch or break the hex edge, so it feels too big for its box.
4. **Wordmark** (on about half of them):
   - huge, 2 lines ("AUTO / TRAIN", "GIGA / TRAINER");
   - each line in a different colour (white over a cyan gradient);
   - a heavy black outline plus a drop shadow;
   - a slight bevel/shine on the top half;
   - the word fills 80-90% of the width;
   - on icons with a character, the word sits over the subject (LUCKY at the bottom, GIGA TRAINER over the face).
5. **Number icons:** "+1", "2X", "3" are huge, gradient-filled and outlined, with a small label under them ("SHINY Slot", "Gear Slot").

**Colour coding:** the bevel colour = the pass family:

| Bevel colour | Pass family |
|---|---|
| red | Auto / Hyper Pump |
| orange-gold | VIP |
| green | cash / luck |
| silver | basic muscle |
| black-gold | top tier |
| blue | utility |

**At 60 px (shop size):**
- the hex silhouette, the tier colour and the glow still read on dark and light backgrounds;
- the wordmarks are still readable;
- character-only icons turn into a coloured glow blob, which is fine because the colour is the message.

**Weak spots** (don't copy them):
- Potion Master and 2X Quest Cash show a broken grey ticket (missing art);
- all Hero / Temple products share 2 icons;
- the store relies on the card to explain the item.

**Why it feels "complex":**
- 4 stacked layers (frame + energy + lit body + outlined wordmark), every one high-contrast;
- the frame is the only calm part.
- It is not more detail: it is **more light** (rim + glow + glowing eyes) on a **dark field**.

### Our icon recipe (GYM ARC pass icons)
Quality bar: the FROST GIFT icon (one material idea, strong silhouette, thick dark navy outline, glossy, reads on dark and light).

1. **One frame for all passes:**
   - our own kit badge shape (not Gym League's hexagon: pick ours, e.g. a rounded shield or a rounded-square plate with a lip);
   - a thick bevel in the **tier colour**;
   - a dark navy inner field;
   - a thick dark navy outer outline (the FROST GIFT outline).
   - Build it once as a kit piece; only the inside changes.
2. **Tier colours (fixed):**
   - gold = VIP / status;
   - red = AUTO REP / automation;
   - cyan = 2X EXP / gains;
   - green = 2X COINS / money;
   - purple = auras / limited;
   - ice blue = holiday / winter.
3. **Back glow:** a radial burst plus one energy texture in the tier colour, brightest behind the subject's shoulders.
4. **Subject = OUR GYM ARC character** (a Roblox avatar with our muscle style), lit with a **tier-coloured rim light**:
   - glowing eyes on the strongest passes;
   - shoulders breaking the frame's top edge (subject bigger than the frame);
   - one clear action (flexing, lifting with a glowing bar).
   - Or a single hero object (crown, coin pile, aura orb) for passes without a body idea.
   - One material idea per icon (FROST GIFT rule).
5. **Wordmark or number:**
   - only where it adds meaning ("2X", "+1", "AUTO", "VIP");
   - 1-2 words, heavy font, white top line over a tier-gradient second line;
   - a thick dark navy outline plus a 2-4 px drop shadow, and a shine on the top half;
   - fills 80% of the width;
   - added in code over the art (crisp text, never ChatGPT-baked), so we can localise it.
6. **Checks:**
   - 512 px transparent;
   - a contact sheet at 512 / 120 / 60 px on dark and light;
   - each icon must still be identifiable at 60 px by colour + silhouette alone;
   - no two passes share art (fix Holiday = Aura, Extra Trainer = 4th Trainer).
7. **Pipeline:** roblox-chatgpt-art-pipeline.
   - The ChatGPT prompt gives the subject, the rim colour and the glow only. No frame and no text.
   - The frame and the word are composited in Python with the kit SVG pieces.
   - That gives the same frame, outline and type on all 8 passes.

## 5. Ethics filter (our kid-safe rules)
Our rules: [[2026-12-04 GYM ARC - Monetization deep dive (100+ ideas, ranked)]]. In short:
- no fake timers, no "only N left" unless real, no never-real crossed prices;
- no public spending boards;
- paid random only with odds + PolicyService;
- never block free play;
- no paid power in competitions;
- calm words; no pop-ups in the tutorial; one prompt at a time.

**USE (honest as they are)**
- A cheap permanent entry pass (25-49 R$) with a title.
- Real bundles of 2 items joined by "+", with the price lower than the real sum.
- Bulk ladders with a growing bonus per Robux.
- Per-account purchase limits.
- Status cosmetics others see: titles, auras, body glow.
- An owned-pass shelf (collection).
- Gift versions of passes.
- Tier-coloured pass families.
- An in-world shop window at spawn.
- Need-moment offers: a new gym unlocked → a gym pack.
- Real event end dates.
- Joke names for coin packs.
- Honest fine print.

**USE CAREFULLY (our honest version)**
- **Rotating card with a countdown:** only if the rotation is real (the server swaps the bundle at the shown time, the same for everyone) and the item comes back later. The timer says "new deal in 12 h", not "LAST CHANCE".
- **Limited global stock counter:** only a real server-side global counter (sold / total), set once and never reset. Cosmetic or pass-sized value only, never needed for progress. Calm wording: "1,204 of 2,000 claimed". No red flashing.
- **Crossed-out price:** only the **real live sum** of the items inside ("Separately: 498"). Never a `WasPrice`, never a twin product made only to be the anchor.
- **Anchor item:** a real top pass that people actually buy, not a fake 9,999.
- **Launch-window offer:** a real window with the end date written on it ("until 14 Dec").
- **Free sample (Store Credit):** a free earned credit for one pack. OK, but only for earned or given items, never as bait that then pushes a paid repeat.
- **Battle pass:** fine with a free row that is worth having. Never "restart season" for money.

**NEVER**
- Fake or resetting timers; fake stock; "only 3 left" that is not true; fake old prices; anchor-only twin products.
- Paid random (spinner) without odds, or at all where PolicyService restricts it. Robux luck for trainer rolls was already rejected (29 Oct).
- Level skips / "Skip All" sold as the way forward; paid power inside LIFT-OFF / competitions (Gym League's 2X Competition Cash and its muscle passes in competitions break our rule).
- Public spending leaderboards; "Filthy Rich"-style titles bought with money that shame non-payers. Our titles say what you did, not what you paid.
- Pop-ups in the tutorial, more than one prompt at a time, stacked offers.

## 6. Apply to GYM ARC: ranked changes
Effort: S = under 1 hour of config/UI, M = a day, L = a few days.

| # | Item | Change | Trick | Expected effect | Effort | Owner |
|---|---|---|---|---|---|---|
| 1 | **New pass "PUMPED" 29-39 R$** (permanent) | +15% EXP forever + "PUMPED" nameplate title. First card in the Store; also shown at the first Growth Spurt. Keep the Starter Pack 29 as the once-only pack | foot-in-the-door, status | the biggest lever on first-buy %: a permanent pass under 40 that everyone can afford. Expect payer % up clearly (Gym League, PS99, Gym Star all have a sub-50 permanent entry) | S (new pass id + Config + icon) | payer-conversion |
| 2 | **Pass icons redo** (8 passes) | Use the icon recipe above: one kit frame, tier colour, our character with a rim light, code wordmark. Own art for Holiday Pass and 4th Trainer | perceived value, set/collection | Store looks premium, so more card taps. Fixes the "not tempting" complaint at its root | M | offer-design |
| 3 | **"A + B" bundle card** in the Store | e.g. AUTO REP + 2X EXP: real sum 498, bundle 349, line "Separately 498". One more: VIP + 2X COINS. Big art for both items with a "+" between them | bundling, anchor = real sum | lifts the average purchase and sells the weaker pass with a strong one | S-M | both |
| 4 | **Owned-pass shelf** on the HUD (or Store top) | a row of small pass badges: owned = lit, not owned = dark silhouette | endowed progress, collection | each owned pass makes the next one feel "missing"; repeat buys | M | offer-design (kit) + payer-conversion |
| 5 | **Nameplate titles from passes** | VIP → "VIP" gold tag; AUTO REP → small gear icon; PUMPED → "PUMPED" (A13 in the deep dive) | status display, social proof | other kids learn the passes exist. The owner noted kids only learn about Auto from the shop | S-M | payer-conversion |
| 6 | **Gym pack ladder at each new gym unlock** | When a gym unlocks: "WELCOME TO <GYM>" pack 99 (once, that gym's art + coins + shakes), then a bigger one 299 (limit 2). Shown once on the unlock screen, never again as a pop-up | need moment, commitment ladder | a first purchase at the natural high point | M | payer-conversion |
| 7 | **Limited showpiece pack** with a real global counter | e.g. "FROSTBITE PACK" = winter aura + glowing gloves, 2,000 worldwide, 1 per account, ~799. Card + a 3D stand at spawn with a "1,204 / 2,000 claimed" board. Cosmetic + small boost, no competition power | real scarcity, social proof, physical placement | whales and mid-payers. Owner's own 4k spend came from this kind of offer | L (global counter in MemoryStore/DataStore + stand) | both |
| 8 | **Gift button on every pass** | a dev-product copy per pass, gift to a player in the server | gifting | friends and siblings pay; a new payer source | M | payer-conversion |
| 9 | **Coin pack names + bulk bonus** | "A Few Coins / A Bag / A Chest / A Mountain" with "+10% / +25% / +50% bonus" pills (fixed numbers, as the owner's rule says) | humour framing, bulk ladder | coin packs leave "not in top 4" | S | both |
| 10 | **Real daily rotating deal card** | one Store slot swaps a 2-item bundle every 24 h at 00:00 UTC for everyone, ~30% under the real sum; "new deal in 7 h" in calm grey; deals repeat on a cycle | honest urgency, variety | a reason to open the Store daily | M | payer-conversion |
| 11 | **Store window at spawn** | a lit 3D stand near spawn showing the current hero offer (bundle or limited) with a "VIEW" prompt that opens the Store card. No buy-from-world prompt | physical placement | every player sees one offer without opening a menu | M (world build + BoardPlacer) | offer-design |
| 12 | **Tier-colour families in the Store** | pass cards use the same tier colour as their icon bevel | consistency = premium | the Store reads as a set | S | offer-design |

### What payer-conversion decided (7 Dec)
- **#1 PUMPED:** 39 R$, +15% EXP forever, **no title**. Titles were removed from the game on 7 Dec, so #5 (name tags from passes) is off too. Status display has to come from visible effects such as the aura or body glow.
- **#3 bundle:** AUTO REP + 2X EXP for 349, card says "Separately 498".
- **#7 limited:** North Star aura, 25 numbered copies at 799, look only. The server-side global stock is built (v2912).
- **Simulations:** `GYM ARC/Calc/revenue/` (bundle_sim, limited_sim, ads_sim).
- **Parked until the first sales numbers come in:** #6 gym-unlock pack, #8 gift buttons, #10 daily rotating deal.

**Not taking:** Robux spinners, level skips, Skip All, 2X competition cash, money titles ("Filthy Rich"), twin anchor products, "Restart Season".

## Images (in `GYM ARC/Research/gym_league_2026-12-07/`)
- `pass_icons_sheet.jpg`: all 25 passes with prices.
- `pass_icons_closeup.jpg`: 8 icons at 420 px.
- `pass_icons_60px_test.png`: shop size, on dark and on light.
- `product_icons_sheet.jpg`: the Hero/Temple products (2 shared icons), and Astral / Voltstorm art.
- `voltstorm_world_stand.jpg`, `voltstorm_store_credit.jpg`: the 3D pack stand with "105/2500", and Store Credit.
- `limited_spinner.jpg`, `spinner_you_got.jpg`: the wheel with odds, 640 / 4,800.
- `crates_odds.jpg`: battle pass crates, 0.1% chase vs filler.
- `leaderboards.jpg`, `omni_king_title.jpg`, `shop_window.jpg`, `powerup_inventory_potion_stacks.jpg`.
- `video_sheet_*.jpg`: frame sheets every 12 s from 3 videos.

Method used: [[Brain/Methods/Monetization psychology (study of top games)]].
