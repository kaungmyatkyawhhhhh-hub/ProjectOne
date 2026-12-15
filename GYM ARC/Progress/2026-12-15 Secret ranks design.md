# Secret ranks: design (15 Dec, ON HOLD, not built)

Owner, 15 Dec:
- "hold the secret ranks for now"
- "the secret ranks are just ranks with hidden lbs requirement and not like quests"
- "secret ranks are just normal ranks but higher strength requirements than all the normal ranks. Its just hidden like SECRET and then will be revealed later when ur still progressing the rank behind the secret rank"

This replaces both earlier drafts (the playstyle quests, then the hidden ranks between main ranks).

## Rules
- **Above the top:** secret ranks are normal lift-total ranks, all above THE UNKILLABLE (8,700 today; 100,000 in the ladder review). They never sit between main ranks.
- **Locked:** in the RANKS list each shows as a dark "SECRET" row, with no name, wordmark, total or buff.
- **Revealed:** a secret rank's name, wordmark and total appear once it is the player's next rank. For example, after reaching THE UNKILLABLE the first secret rank is revealed. Only the next one ever shows; the ones after stay SECRET. The reveal gets a short moment (the wordmark fades in, "SECRET RANK REVEALED").
- **Ground like any rank:** after the reveal, the goal pedestal screen and the progress bar treat it as the normal next rank. Reaching it is a normal rank-up with a server shout.
- **Buffs:** they keep climbing past THE UNKILLABLE (+75% gains, +60% coins).
- **Saves:** appended to the end of `Config.LiftRanks`, so saved indexes don't move and no `SeenVersion` bump is needed.
- **Look:** ChatGPT wordmarks (same pipeline as `Art/RankWordmarks`) in dark colours no main rank uses (blood-black, bone, deep violet), so they read as different.

## The 4 secret ranks (totals from ChatGPT's ladder review, not yet approved by the owner)
Source: `Progress/2026-12-15 Rank ladder review (ChatGPT).md`. The 16 normal ranks get new totals for the coming heavy bars and plates (THE UNKILLABLE at 100,000 lb, about 180 h). Nothing is applied to `Config.LiftRanks` until the owner approves.

| # | Name | Total | Step | ~Time |
|---|---|---|---|---|
| 17 | BLOODIRON | 138,000 | +38,000 | 240 h |
| 18 | GRAVEBORN | 180,000 | +42,000 | 305 h |
| 19 | HOLLOW KING | 230,000 | +50,000 | 380 h |
| 20 | THE NAMELESS | 290,000 | +60,000 | 470 h (about 16 months at 1 h a day) |

The time between ranks grows gently (+60, 65, 75, 90 h) instead of following the 1.5x curve, which would put THE NAMELESS at about 911 h. Buffs keep climbing past THE UNKILLABLE's; the exact numbers get set together with the approved totals.

These totals depend on the new bars and plates: with today's content the lift total tops out near the old 8,700 ladder. Calibrate against real gain rates before release.

## When it's built
- `Config.LiftRanks`: 4 entries appended, with `secret = true`.
- Inventory RANKS tab: the SECRET row, revealed when the rank is next.
- GoalBoardsClient: shows the revealed next rank as normal.
- Reveal moment: the wordmark fades in with "SECRET RANK REVEALED".
- RankStyle and Wordmark entries for each.
- NameplateClient needs nothing new.
