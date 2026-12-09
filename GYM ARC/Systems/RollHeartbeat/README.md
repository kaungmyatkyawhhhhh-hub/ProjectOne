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
