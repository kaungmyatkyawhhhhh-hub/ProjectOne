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

## Second round of changes (v5573, no price changed)
- VIP gym: +25% EXP on every rep (Members +10%). Owner: "u should do 25%, robux is important". Was 1.0 = nothing extra. Written on the VIP card, its page, the pack and the offer.
- Starter Pack opens the first page until you own it (8 of 9 agents bought it, it was hidden in the last tab). PUMPED sits under BOOSTS meanwhile, and comes back to BEST after.
- Auto Rep pays full set coins (was half). The daily limit (25,000 at full pay, then half) still stops farming.
- Auto Rep's page shows the real saving with 2x EXP (from live prices).
- Not done: Auto Rep at 149. Only 2 pretend buyers, and the live game has too few buyers for a real price test now. Look again when there are more players.
Buffers: ServerStorage.VipGym_Before1Jan, BestShop_Before1Jan.

Run again: `GYM ARC/Tools/Pretend wallet test/` (play.py needs a folder of 20 screenshots per version).
