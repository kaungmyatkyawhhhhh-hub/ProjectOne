---
tags: [gymarc, publish, owner]
created: 2026-12-24
---
# Publish sheet

> **WAIT, 24 Dec, about 14:50 PC clock: do not press Publish now.** The owner wants the new menus and the 3D tilt in this update ("get it in the game, i dont want one at a time"). They are going into Studio now, so the open place is no longer v4828. Publish only when a new READY line with a new version number stands here. v4828 stays in the version history as the way back.
>
> **Checked 25 Dec, 00:10 PC clock: v4881 is NOT ready.** The Christmas Pass and the dark cards are fixed. New: the card on the right turns into an empty panel down to the bottom of the screen after one press on its ">". Being fixed. Still wait.

Do the steps from top to bottom. Only you do these; no session touches the website. Prices were read from Roblox on 24 Dec, 03:56 PC clock.

## 1. Steps

**Before (can be done now)**
1. [ ] In your browser, sign in with the alt and open Creator Hub > GYM ARC. Can you see **Monetization** and **Configurations**, and does a product's price box let you type? Change nothing yet. If not, give the alt rights in the group first.
2. [ ] In Studio, signed in as the alt, open GYM ARC > Version History. Write down the version that is live now: ______ (we think v3560).

**Publish: WAIT for a new READY line here.** (v4828 was READY on 24 Dec 13:13; the open place is newer now.)
   **Before you publish:** join the live game with an account that has played before (your alt is fine). Write down its Growth Spurt, coins and skins: ______
3. [ ] Studio: **File > Publish**. Write down the new version: ______
   **Straight after publishing, before anything else:** Creator Hub > Configurations > Server management > **Restart Servers**, with "Restart only servers with outdated versions" **on**. Old servers keep running the old game, and the old game can damage a save that has already been in the new one.
4. [ ] **Phone, 5 minutes, right away:** join on a real phone. (No dark grey top and long black pants on your player? Then you're still on an old server: leave, wait a minute, join again.) Walk with the stick, jump, do one set, open the Shop, open Christmas, leave and join again. Use the same account: nothing may be lower or missing compared with what you wrote down. **Higher is fine:** the new version has 25 Growth Spurts instead of 6 and turns old boosts and cards into new ones and coins, so an old save can show a higher spurt and more coins. With a friend or a second account: do you both see each other, with clothes on? Put on a skin: do the clothes stay on until it shows? *(A phone can only play a published version, so this can't come before step 3.)*
5. [ ] Something badly broken? Stop here and go to part 5.

**Creator Hub (right after the phone check, in one go)**
6. [ ] Prices: table A. Do the two that go **up** (Starter, Premium) last.
7. [ ] Names: table B.
8. [ ] Descriptions: table C.
9. [ ] Take 8 passes off sale: table D.
10. [ ] **Configs > Create config:** key `LikeGoal_Current`, type number, value = the likes on the game page (251 now). Then **Publish now**. Type a new number when the likes move.
11. [ ] Same place, key `Xmas_Enabled`, type boolean, value **true**. It changes nothing now; it is the off switch for Christmas.
12. [ ] **Configurations > Server management > Restart Servers.** Turn **off** "Restart only servers with outdated versions", so every server restarts. Now everyone has the new version and the new prices.
13. [ ] Join once more: the Shop must show North Star **499** and Starter Pack **79**.
14. [ ] Game page: paste the text from part 4.
15. [ ] Tell a session "published". It turns the test switch back on. **Until then nobody presses Play in Studio.**
15b. [ ] A day later, Creator Hub > Analytics > Funnels > Onboarding: compare step 13 with 14 and 15. Live before: about 4% reach 14.

**Ads (last)**
16. [ ] Not before you have looked at the new version's numbers: no new top error, and at least 45% of new players stay 5 minutes. Then the $150 test, $50 a day.
17. [ ] Don't use ads that show alters (Frost, Gold) or say 7 feet. Alters are off and the tallest is now 6'6".

## 2. Creator Hub tables

**A. Prices** (15 to change)
| Item (its name on Creator Hub now) | Now | New |
|---|---|---|
| North Star (Limited) | 799 | **499** |
| North Star Gauntlets | 799 | **399** |
| North Star Pack | 1,299 | **699** |
| Medium Coin Pack | 99 | **49** |
| Large Coin Pack | 249 | **129** |
| Huge Coins | 699 | **349** |
| Christmas Pass Premium | 399 | **299** |
| Gains Supplement | 25 | **19** |
| Gains Supplement x5 | 99 | **79** |
| Stamina Supplement | 25 | **19** |
| Stamina Supplement x5 | 99 | **79** |
| Elite Pre-Workout | 25 | **19** |
| Elite Pre-Workout X5 | 99 | **79** |
| Starter Pack (goes up) | 29 | **79** |
| Premium Pack (goes up) | 199 | **249** |

**B. Names**
| Now | New |
|---|---|
| Elite Pre-Workout | Pump Supplement |
| Elite Pre-Workout X5 | Pump Supplement x5 |
| Stamina Supplement | Recovery Supplement |
| Stamina Supplement x5 | Recovery Supplement x5 |

**C. Descriptions** (the text there now is not true for the new version)
| Item | Paste this |
|---|---|
| Medium Coin Pack | 15,000 coins. |
| Large Coin Pack | 45,000 coins. |
| Huge Coins | 150,000 coins. |
| Shake Bundle | 3 Protein Shakes. Each: full stamina, free reps and +50% EXP for 30 seconds. |
| Starter Pack | 10,000 coins, 3 Protein Shakes, a 30 min 2x EXP boost and the STARTER title. One time only. |
| Premium Pack | 50,000 coins, 5 trainer rolls, 3 DNA Tokens, 6 Protein Shakes, 1 hour of 2x EXP, the PREMIUM title and +100% EXP and coins for 24 hours. One time only. |
| Pump Supplement | +30% rep speed for 30 minutes, Auto Rep too. |
| Pump Supplement x5 | 5 Pump Supplements. Each: +30% rep speed for 30 minutes, Auto Rep too. |
| Recovery Supplement | Full stamina now, then every rep costs 35% less stamina for 30 minutes. |
| Recovery Supplement x5 | 5 Recovery Supplements. Each: full stamina now, then every rep costs 35% less stamina for 30 minutes. |
| North Star (Limited) | +100% EXP and 2X Coins while you wear it, plus STARLIGHT: every player near you gets +10% EXP. A Christmas aura. At most 100 will ever exist, each one numbered, never sold again after 27 Dec. |
| North Star Gauntlets | Limited Christmas gauntlets: +50% Max Stamina, +35% Auto Rep Speed, Boosts +50% longer. At most 100 will ever exist, never sold again after 27 Dec. |
| North Star Pack | North Star aura + North Star Gauntlets together (898 R$ apart). Takes one copy of each limited. |

**D. Passes to take off sale** (all 8 are still on sale; owners keep them)
Lucky Auras · Holiday Pass · Extra Trainer · Extra Trainer 2 · VIP 30% OFF · Auto + 2X EXP · VIP + 2X Coins · Aura Pack

**Leave alone:** 2x EXP 249, 2x Coins 149, VIP 299, Auto Rep 249, Pumped 39, Aura Rolls 75 / 199 / 799, Shake Bundle 49, DNA 99 / 249 / 699, Server Boost 99, 2X EXP 15 Min 15, Create Crew 99, gifts and skins. Old products no screen sells can wait.

## 3. What players see for North Star

| When | Button in the game | Roblox's buy window |
|---|---|---|
| After publishing, before you change the price | 799 / 799 / 1,299, "SAVE 299" | the same |
| You changed the price; the player joined **before** that | may still say 799 | 499 |
| You changed the price; the player joined **after** that | 499 / 399 / 699, "SAVE 199" | the same |

- The new version reads the price from Roblox, so the button follows you by itself.
- The middle row is the only gap. It can't be fully avoided while people play; **step 12 ends it**. Do steps 6 to 12 in one go.
- During the gap nobody pays more than the button says for North Star. Only Starter and Premium go up, so do them last. Roblox's own window always shows the real price before anyone pays.
- Don't change prices before publishing: the old version sells the same products.

North Star ends **27 Dec, 14:30** PC clock.

## 4. Game page text

**What's new**
```
🎄 CHRISTMAS UPDATE
- Christmas Calendar: 24 presents to open, with the Frost Titan skin
- Christmas Pass: 40 levels, with free rewards
- Winter Yard: lift the Mega Gift together every 10 minutes
- North Star: a limited Christmas aura and gauntlets, only 100 of each
- Coloured plates, and a big moment when you lift a new record
- 6 bosses walk around the gym: beat them at arm wrestling
```

**Lines on the page today that are no longer true. Please change them:**
| On the page | Problem | Use |
|---|---|---|
| "tiny to a 7-foot giant", "from 4 feet to 7 feet" | the top is 6'6" now | "from 4 feet to 6'6"" |
| "unlock new gyms" | the other gyms are stored away | "Grow taller with 25 Growth Spurts" |
| "Transform with 15 Body Alters" | alters are off | take it out |
| "Reach 7'0" and enter the HALL OF FAME" | wrong height; it opens at the last Growth Spurt | "Finish all 25 Growth Spurts to enter the HALL OF FAME" |
| "the Strongman Showdown" | its yard is stored away | take it out |

The four codes on the page still work. You can add XMASWEEK4 (until 1 Jan) and XMASWEEK5 (until 7 Jan).

I left two things out on purpose: the bosses' names, because one is a real bodybuilder's name (Jay Cutter) and one is a letter away from another's; and "new trainers", because I can't show that any trainer is new since the live version.

## 5. If something breaks

| What | Do |
|---|---|
| Something in Christmas | Configs: `Xmas_Enabled` = **false**, Publish now. All of Christmas is hidden in about a minute. |
| A boss blocks or breaks the game | Configs: `Story_Enabled` (boolean) = **false**, Publish now |
| Hall of Fame | Configs: `HallOfFame_Enabled` (boolean) = **false**, Publish now |
| A pass | Take that pass off sale |
| A product takes Robux and gives nothing | Tell a session at once. Don't wait for the ads or more reports |
| Coloured plates, big lift, Christmas look of North Star | A session turns it off in Studio, you publish again |
| Anything else | A session fixes it, you publish again, then Restart Servers |

**Never go back to v3560 once players have joined.** The old version cuts every save above Growth Spurt 6 and stores that. It can't be undone.

---
**How this was checked:** prices, names, descriptions and pass sales on Roblox's public pages, 24 Dec 03:56 PC clock: nothing changed since 23 Dec. Game facts from the game's code of 23 Dec (08:26 and 11:01 PC clock); coloured plates, big lift and the North Star look from onboarding's check of v4793. Button names for Restart Servers and Configs from Roblox's guide. **Not checked:** the price and off-sale buttons on Creator Hub (Roblox's guide doesn't describe them), and the North Star middle row, which is read from code.

Goal: one page to publish from | Check: every price row compared with Roblox today | Verified by: not yet, another session should read it against the final version | Buffer: none | 3D gate: no 3D
