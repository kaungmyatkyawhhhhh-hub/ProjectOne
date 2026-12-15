# Secret ranks: design (15 Dec, ON HOLD, not built)

Owner, 15 Dec: "hold the secret ranks for now, also i think in powerlifters, the secret ranks are just ranks with hidden lbs requirement and not like quests". This replaces the first draft (playstyle quests with riddles), which is dropped.

## The idea
Secret ranks are normal lift-total ranks whose required total is hidden. Nothing else is special: no riddles, no quests, no extra unlock rules.

## Rules
- **They sit in the ladder by lift total**, like any rank: three in gaps between main ranks, one above THE UNKILLABLE.
- **In the RANKS list:** a dark row reading "???", with no total, no buff and no progress bar, until the player reaches it.
- **Reaching it:** a big reveal moment (the wordmark burns in, a sting, a server shout), then the row shows normally.
- **Goal pedestal screen:** the "next rank" skips locked secret ranks and aims at the next visible rank, so the bar never gives the hidden total away. Passing a secret rank on the way is the surprise.
- **Buffs:** like any rank, between its neighbours, so the ladder still goes up evenly.
- **Saves:** the ranks are new entries in `Config.LiftRanks`. `SeenOf` already maps the old index → id → new index. Bump `SeenVersion` to 3 so saved indexes move to the new order. Existing ranks never drop.
- **Look:** each gets a ChatGPT wordmark (same pipeline as `Art/RankWordmarks`) in a dark off-ladder colour (blood-black, bone, deep violet), so it reads as different from the main ranks.

## The 4 secret ranks

| Name | Hidden total | Sits between | ~Time | Gains | Coins |
|---|---|---|---|---|---|
| BLOODIRON | 2,600 | POWERHOUSE (2,345) and JUGGERNAUT (2,905) | ~9.5 h | +12% | +9% |
| GRAVEBORN | 4,500 | BAR BENDER (4,370) and GOLIATH (4,659) | ~26 h | +22% | +17% |
| HOLLOW KING | 7,100 | GYM GOD (6,600) and GODSLAYER (7,600) | ~130 h | +55% | +45% |
| THE NAMELESS | 10,000 | above THE UNKILLABLE (8,700) | months | +90% | +75% |

Check before building: can a total of 10,000 be reached at all with today's plates, MAX OUT and Hall of Fame stars? If 8,700 is the real ceiling, THE NAMELESS waits for new content (a new world or heavier plates), or its total drops to what is reachable.

## When it's built
`Config.LiftRanks` (4 entries with `secret = true`, SeenVersion 3), the inventory RANKS tab (the "???" row), GoalBoardsClient (skip locked secret ranks), and the reveal VFX. NameplateClient needs nothing new, because a secret rank is worn like any rank.
