# Secret ranks: design (15 Dec, ON HOLD, not built)

Owner, 15 Dec:
- "hold the secret ranks for now"
- "the secret ranks are just ranks with hidden lbs requirement and not like quests"
- "secret ranks are just normal ranks but higher strength requirements than all the normal ranks. Its just hidden like SECRET and then will be revealed later when ur still progressing the rank behind the secret rank"

This replaces both earlier drafts (the playstyle quests, then the hidden ranks between main ranks).

## Rules
- **Above the top:** secret ranks are normal lift-total ranks, all above THE UNKILLABLE (8,700). They never sit between main ranks.
- **Locked:** in the RANKS list each shows as a dark "SECRET" row, with no name, wordmark, total or buff.
- **Revealed:** a secret rank's name, wordmark and total appear once it is the player's next rank. For example, after reaching THE UNKILLABLE the first secret rank is revealed. Only the next one ever shows; the ones after stay SECRET. The reveal gets a short moment (the wordmark fades in, "SECRET RANK REVEALED").
- **Ground like any rank:** after the reveal, the goal pedestal screen and the progress bar treat it as the normal next rank. Reaching it is a normal rank-up with a server shout.
- **Buffs:** they keep climbing past THE UNKILLABLE (+75% gains, +60% coins).
- **Saves:** appended to the end of `Config.LiftRanks`, so saved indexes don't move and no `SeenVersion` bump is needed.
- **Look:** ChatGPT wordmarks (same pipeline as `Art/RankWordmarks`) in dark colours no main rank uses (blood-black, bone, deep violet), so they read as different.

## The 4 secret ranks (totals are placeholders)
The final totals come from ChatGPT's ladder review, which the replan session is running.

| # | Name | Total (placeholder) | Gains | Coins |
|---|---|---|---|---|
| 17 | BLOODIRON | 9,800 | +85% | +70% |
| 18 | GRAVEBORN | 11,000 | +95% | +80% |
| 19 | HOLLOW KING | 12,400 | +110% | +90% |
| 20 | THE NAMELESS | 14,000 | +125% | +100% |

Check before building: can a total above 8,700 be reached with today's plates, MAX OUT and Hall of Fame stars? THE UNKILLABLE already needs about 10 stars and a perfect MAX OUT. If 8,700 is the real ceiling, the secret ranks need a source of more lift total first (heavier plates or a new world).

## When it's built
- `Config.LiftRanks`: 4 entries appended, with `secret = true`.
- Inventory RANKS tab: the SECRET row, revealed when the rank is next.
- GoalBoardsClient: shows the revealed next rank as normal.
- Reveal moment: the wordmark fades in with "SECRET RANK REVEALED".
- RankStyle and Wordmark entries for each.
- NameplateClient needs nothing new.
