---
tags: [gymarc, publish, owner]
created: 2026-12-24
---
# Publish sheet

Do the steps from top to bottom. Only you do these; no session touches the website. Prices were read from Roblox on 24 Dec, 03:56 PC clock.

## 1. Steps

**Before (can be done now)**
1. [ ] In your browser, sign in with the alt and open Creator Hub > GYM ARC. Can you see **Monetization** and **Configurations**, and does a product's price box let you type? Change nothing yet. If not, give the alt rights in the group first.
2. [ ] In Studio, signed in as the alt, open GYM ARC > Version History. Write down the version that is live now: ______ (we think v3560).

**PUBLISHED 26 Dec, 02:14 PC clock: v5026** is the live version. **Don't publish again without asking a session first:** the place open in Studio now has the test switch ON. Next: Restart Servers in step 3, then the phone check (4) and the friend check (4b). *Don't publish v5027: it is the same game with the test switch on again. If something needs a fix, a session writes a new READY line here.*
   *(Before: full check passed.)* **The money update is in**, so the new names and texts of the aura packs (tables B and C) are right for this version.  *(Never publish v5022, v5023, v5025 or v5027: the test switch is on in those.)*
   *(Way back: v4935, it passed an earlier full check. It still has the older faults, for example machines that sometimes do nothing.)*
   **Before you publish:** join the live game with an account that has played before (your alt is fine). Write down its Growth Spurt, coins and skins: ______
3. [ ] Studio: **File > Publish**. Write down the new version: v5026
   **Straight after publishing, before anything else:** Creator Hub > Configurations > Server management > **Restart Servers**, with "Restart only servers with outdated versions" **on**. Old servers keep running the old game, and the old game can damage a save that has already been in the new one.
4. [ ] **Phone, 5 minutes, right away:** join on a real phone. (No dark grey top and long black pants on your player? Then you're still on an old server: leave, wait a minute, join again.) Walk with the stick, jump, do one set, open the Shop, open Christmas, leave and join again. Use the same account: nothing may be lower or missing compared with what you wrote down. **Higher is fine:** the new version has 25 Growth Spurts instead of 6 and turns old boosts and cards into new ones and coins, so an old save can show a higher spurt and more coins. Put on a skin: do the clothes stay on until it shows? *(A phone can only play a published version, so this can't come before step 3.)*
4b. [ ] **With a friend, 3 minutes, in the same server.** This was never tested with two players, so you are the first.
   - Look at each other: body, clothes, aura and skin. Do both of you see the same as the player sees on their own screen?
   - Your friend leaves and joins again. Look once more, both of you.
   - **Nobody may be naked, headless or without parts.** If somebody is: take a picture and go to part 5.
   - Don't look for gifts: sending gifts is switched off in this version.
5. [ ] Something badly broken? Stop here and go to part 5.

**Creator Hub (right after the phone check, in one go)**
6. [ ] Prices: table A. Do the two that go **up** (Starter, Premium) last.
7. [ ] Names: table B.
8. [ ] Descriptions: table C.
9. [ ] Take 4 passes and 3 products off sale: table D.
10. [ ] **Configs > Create config:** key `LikeGoal_Current`, type number, value = the likes on the game page (251 now). Then **Publish now**. Type a new number when the likes move.
11. [ ] Same place, key `Xmas_Enabled`, type boolean, value **true**. It changes nothing now; it is the off switch for Christmas.
12. [ ] **Configurations > Server management > Restart Servers.** Turn **off** "Restart only servers with outdated versions", so every server restarts. Now everyone has the new version and the new prices.
13. [ ] Join once more: the Shop must show Starter Pack **79**. North Star and the coin packs keep their old prices.
14. [ ] Game page: paste the text from part 4.
15. [x] Tell a session "published". It turns the test switch back on. *(Done 26 Dec, 02:20 PC clock, saved as v5027.)*
15b. [ ] A day later, Creator Hub > Analytics > Funnels > Onboarding: look only at **04 (first rep), 06, 12 and 15 (Growth Spurt 1)**, and compare each with 01. Live before: about 4% reached Growth Spurt 1.
   - **Don't read 07 to 11:** the game never sends them, Roblox fills them in when 12 arrives, so they always look like 12.
   - **Don't read 14 as "bar full":** it is often sent together with 15.
   - **In the FirstSession funnel, 04 and 05 read too high:** "1 min played" marks them as done, also for a player with 0 reps.

**Ads (last)**
16. [ ] Not before you have looked at the new version's numbers: no new top error, and at least 45% of new players stay 5 minutes. Then the $150 test, $50 a day.
17. [ ] Don't use ads that show alters (Frost, Gold) or say 7 feet. Alters are off and the tallest is now 6'6".

## 2. Creator Hub tables

**A. Prices** (9 to change)
| Item (its name on Creator Hub now) | Now | New |
|---|---|---|
| Christmas Pass Premium | 399 | **299** |
| Gains Supplement | 25 | **19** |
| Gains Supplement x5 | 99 | **79** |
| Stamina Supplement | 25 | **19** |
| Stamina Supplement x5 | 99 | **79** |
| Elite Pre-Workout | 25 | **19** |
| Elite Pre-Workout X5 | 99 | **79** |
| Starter Pack (goes up) | 29 | **79** |
| Premium Pack (goes up) | 199 | **249** |

Not in this table on purpose (changed 25 Dec): North Star stays 799 / 799 / 1,299 and the coin packs stay 99 / 249 / 699.

**B. Names**
| Now | New |
|---|---|
| Elite Pre-Workout | Pump Supplement |
| Elite Pre-Workout X5 | Pump Supplement x5 |
| Stamina Supplement | Recovery Supplement |
| Stamina Supplement x5 | Recovery Supplement x5 |
| 3 Aura Rolls | 12 Aura Rolls |
| 10 Aura Rolls | 40 Aura Rolls |
| 50 Aura Rolls | 175 Aura Rolls |

The prices of the aura packs stay 75 / 199 / 799. Change the three names and texts on the day you publish: the game gives the new number of rolls from the moment you publish. *(Only if the READY line says the money update is in.)*

**C. Descriptions** (the text there now is not true for the new version)
| Item | Paste this |
|---|---|
| Medium Coin Pack | 15,000 coins. |
| Large Coin Pack | 45,000 coins. |
| Huge Coins | 150,000 coins. |
| Starter Pack | 10,000 coins, 3 Protein Shakes, a 30 min 2x EXP boost and the STARTER title. One time only. |
| Premium Pack | 50,000 coins, 5 trainer rolls, 3 DNA Tokens, 6 Protein Shakes, 1 hour of 2x EXP, the PREMIUM title and +100% EXP and coins for 24 hours. One time only. |
| Pump Supplement | +30% rep speed for 30 minutes, Auto Rep too. |
| Pump Supplement x5 | 5 Pump Supplements. Each: +30% rep speed for 30 minutes, Auto Rep too. |
| Recovery Supplement | Full stamina now, then every rep costs 35% less stamina for 30 minutes. |
| Recovery Supplement x5 | 5 Recovery Supplements. Each: full stamina now, then every rep costs 35% less stamina for 30 minutes. |
| 12 Aura Rolls | 12 rolls in the AURA ROLL. The odds are shown in the game. |
| 40 Aura Rolls | 40 rolls in the AURA ROLL. The odds are shown in the game. |
| 175 Aura Rolls | 175 rolls in the AURA ROLL. The odds are shown in the game. |
| VIP (a pass) | +25% coins, +10% EXP, a free trainer roll every day (where random items aren't allowed: 1 Gains Supplement every day), a gold VIP chat tag, the VIP tag and the Royal aura. |
| North Star (Limited) | +100% EXP and 2X Coins while you wear it, plus STARLIGHT: every player near you gets +10% EXP. A Christmas aura. At most 100 will ever exist, each one numbered, never sold again after 27 Dec. |
| North Star Gauntlets | Limited Christmas gauntlets: +50% Max Stamina, +35% Auto Rep Speed, Boosts +50% longer. At most 100 will ever exist, never sold again after 27 Dec. |
| North Star Pack | North Star aura + North Star Gauntlets together (1,598 R$ apart). Takes one copy of each limited. |

**D. Take off sale** (players who own one keep it)
- Passes (4): Lucky Auras · Holiday Pass · VIP 30% OFF · Aura Pack
- Products (3): Shake Bundle · Christmas Pass +1 level · Christmas Pass +5 levels
- **Stay ON sale:** Extra Trainer · Extra Trainer 2 · Auto + 2X EXP · VIP + 2X Coins. (Checked in v4930: the game sells them again.)

**Leave alone:** North Star 799 / 799 / 1,299, coin packs 99 / 249 / 699, Endless Stamina 49, 2x EXP 249, 2x Coins 149, VIP 299, Auto Rep 249, Pumped 39, Aura Rolls 75 / 199 / 799, DNA 99 / 249 / 699, Server Boost 99, 2X EXP 15 Min 15, Create Crew 99, gifts and skins. Old products no screen sells can wait.

## 3. While you change prices

- North Star keeps its prices: 799 / 799 / 1,299, and the button says "SAVE 299". It ends **27 Dec, 14:30** PC clock.
- Don't change prices before publishing: the old version sells the same products.
- A player who is already in the game may see an old price on a button until step 12. Roblox's own window always shows the real price before anyone pays. Only Starter and Premium go up, so do them last, and do steps 6 to 12 in one go.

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
| "tiny to a 7-foot giant", "from 4 feet to 7 feet" | the top is 6'6" now | "from 5 feet to 6'6"" |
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
| One item in the Shop | Configs > Create config: `Offers_Off`, type string, value = the item's key, for example `VIP, CoinsLarge` (a session gives you the key). `all` stops every sale. `Quiet` stops only the small offers. Anything already paid for is still given. Publish now |
| Gifts to other players | Configs: `Gifts_Enabled` (boolean) = **false**, Publish now |
| A product takes Robux and gives nothing | Tell a session at once. Don't wait for the ads or more reports |
| A player says a gift they paid for is stuck, or went to the wrong person | Tell a session: the player's name and what they bought. New gifts are switched off in this version, so this is only about older ones |
| Coloured plates, big lift, Christmas look of North Star | A session turns it off in Studio, you publish again |
| Anything else | A session fixes it, you publish again, then Restart Servers |

**Never go back to v3560 once players have joined.** The old version cuts every save above Growth Spurt 6 and stores that. It can't be undone.

---
**How this was checked:** prices, names, descriptions and pass sales on Roblox's public pages, 24 Dec 03:56 PC clock: nothing changed since 23 Dec. Game facts from the game's code of 23 Dec (08:26 and 11:01 PC clock); coloured plates, big lift and the North Star look from onboarding's check of v4793. Button names for Restart Servers and Configs from Roblox's guide. **Not checked:** never tested with two players (step 4b is the first time; sending gifts stays off for the same reason); the price and off-sale buttons on Creator Hub (Roblox's guide doesn't describe them), and the North Star middle row, which is read from code.

Goal: one page to publish from | Check: every price row compared with Roblox today | Verified by: not yet, another session should read it against the final version | Buffer: none | 3D gate: no 3D
