# Roll heartbeat (study fix #2), prepared 10 Dec by worker dex-shop

Source: `GYM ARC/2026-12-10 Boredom + 1k CCU study.md`, fix #2. Founder chose price (a): a spot roll costs 150 like the agency roll (owner's fixed-price rule).

**Apply:** hold the lock, Studio in Edit, run `apply_rollheartbeat.luau` through execute_luau. It is idempotent. Set `_G.ROLLHB_DRY = true` first to check anchors and compile without changing anything (dry run passed 10 Dec, live build v3532+). Backups are made in `ServerStorage.ScriptBackups.RollHeartbeat_10Dec`.

**What changes:**
1. `Config.GrowthSpurts.MilestoneRolls = { [25]=1, [50]=1, [75]=1 }`: a free roll at every quarter of the bar (was 50% only).
2. `Server.SpurtMilestoneService` pays MilestoneRolls.
3. `RollNowClient`:
   - a FREE card shows at every quarter (letting a card go now only stops COIN cards);
   - the card text says "N / 23 trainers collected";
   - ROLL NOW opens the agency roll card, which sells more rolls at 150 right there.
4. `PumpShopClient`: Coach Dex's window shows "N / 23 TRAINERS COLLECTED" in gold kit text next to the title (Coach shop only, no pill).

**Owner should test:**
- Fill a stage bar past 25 / 50 / 75%: a FREE ROLL card each time, and the roll card opens.
- After the free roll, a coin roll costs 150 on the same card.
- Open Coach Dex: the collected count shows next to the title and fits beside the coins pill on a phone.

## Update 10 Dec: best-pool rolls (owner: "trainers roll are useless rn cuz no one is using starter gym trainers as a hall of fame trainer unlocked")
**How it works today:**
- There are 4 agency pools: Starter (9 trainers, 150 a roll, the only place free rolls work), Powerlifting (5 trainers, 2,500, opens with its gym at GS5), Golden Era (5, 6,000, Alter 8), Hall of Fame (4, 15,000, HoF star 3). Each pool has its own pity.
- A duplicate is kept and counts toward evolving that trainer: 3 copies at the same stage make the next stage (5 stages). Trainer levels (1-20) come from reps, not from duplicates.
- Auto-deleted / quick-sold duplicates pay 10% of the roll price (15 coins at Starter).

**The patch adds heartbeat rolls.** A heartbeat roll is every free roll (bar quarters, gifts, packs, codes, later the Lift-Off) plus the card's "+1 Roll 150" spot roll (one is banked per bar quarter, at most 3, this session only).
- Heartbeat rolls draw from the player's best open agency, with a 5% chance of the agency above (`Trainers.HeartbeatUpChance`).
- A heartbeat duplicate still counts toward evolution. If it is auto-deleted, it pays 5 min of the player's CoinRate (at least 150, `Trainers.HeartbeatDupeMinutes`), and the reveal shows "DUPLICATE: +X COINS" with the server's number.
- Desk rolls are unchanged.
- New player attributes: `SpotRolls`, `RollPool`. Remote: `Trainers:FireServer("Roll", 1, false, "Starter", "spot")`.

The dry run passed on all 7 scripts (10 Dec).

**Owner should also test:**
- A HoF player's free roll gives a HoF trainer.
- "+1 Roll 150" shows after a bar quarter, costs 150 and rolls from the best pool.
- A duplicate set to auto-delete shows the 5-min coins.

## Update 10 Dec (founder, approved): spot price = desk price
- The "+1 Roll" spot roll costs the fixed desk price of the player's best pool: Starter 150, Powerlifting 2,500, Golden Era 6,000, Hall of Fame 15,000 (`Trainers.AgencyPrice`). The card's button shows that price. Free rolls stay free from the best pool.
- At the Starter desk, when a free roll is waiting, the pity line reads "FREE ROLLS DRAW FROM YOUR BEST AGENCY".
- Dry run: anchors found and compile OK.
- Status: approved, waiting for the batch-2 lock order.
