# Pretend wallet test (1 Jan 2027)

Owner: "create and send a bunch of agents with a set amount of robux in a pretend wallet ... repeat until they spend more."
9 fresh agents per round, ages 8 to 16, wallets 40 to 1,700 (4,520 in all). They got real screenshots, no facts about the game. 8 rounds, 72 agents.

| Round | Player | Shop | Spent |
|---|---|---|---|
| 1 | new | old | 232 (5%) |
| 2 | new | new words | 232 (5%) |
| 3 | new | + Auto Rep 1 hour for 49 (idea) | 281 (6%) |
| 4 | new | + Auto Rep free for 3 min (idea) | 203 (4%) |
| 5 | new | + Auto Rep forever at 149 (idea) | 501 (11%) |
| 6 + 8 | day 4 | new words | 769 + 979 (19%) |
| 7 + 8 | day 4 | old | 271 + 620 (10%) |

## What it says
- New players buy the Starter Pack (29) or nothing, in every version. "249 is a lot for a game I just found."
- Day 4 players: bigger buys (over 100) 5 of 18 in the new shop, 1 of 18 in the old one.
- Auto Rep is wanted most in every round. A timed version is not: "if I pay for it I want it forever".
- Old words that cost sales: "auto reps earn half the set pay" (EXP is full, only set coins are half), "Show Prizes", "APART: 498", skin as a flat square.
- Still unclear to them: what DNA and traits do, aura rolls, what the VIP gym gives, where shakes and 2x EXP go (ITEMS).

## Limits
AI agents, not kids. Small groups, a few buyers make the whole difference. Pictures did not change after a buy; ITEMS could not be opened. The day 4 players were TOLD they like the game. Real proof = payer rate per version in Creator Hub.

## Changed in the game (v5569, no price changed)
Auto Rep first in BEST; number + word on the VIP card; tab SKINS, Inferno big and worn by your own character, arms always fit its page; "Save N" from live prices; plain words for DNA, Trainer, Christmas Pass; one kind of letters on item pages; Starter Pack message names ITEMS. Buffer: ServerStorage.ShopWords_Before1Jan.

## Found
The paid VIP gym gives no extra EXP (Members.VipGains 1.0 since 15 Dec), the free Members gym gives +10%. Owner decides.

Run again: `GYM ARC/Tools/Pretend wallet test/` (play.py needs a folder of 20 screenshots per version).
