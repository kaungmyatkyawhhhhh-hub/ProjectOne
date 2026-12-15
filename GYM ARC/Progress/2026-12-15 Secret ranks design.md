# Secret ranks (15 Dec, BUILT in v3973)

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

## Built (v3973, owner: "build the secret ranks too")
- **Config.LiftRanks:** 4 entries added at the end (ids Bloodiron, Graveborn, HollowKing, Nameless; `secret = true`; totals 138k / 180k / 230k / 290k; gains +85 / 95 / 110 / 125%, coins +70 / 80 / 90 / 100%). Also `LiftRanks.Revealed(index, mine)`: true for a normal rank, or for a secret rank once it is the next one. Saves are unchanged, because the entries are added after the old ones.
- **Wordmarks:** ChatGPT sheet D (green key), `raw/gymarc_secretranks_D.png` → `out/`:

| Rank | Asset id | Size |
|---|---|---|
| BLOODIRON | 79037479657525 | 1024x166 |
| GRAVEBORN | 72158737070256 | 1024x158 |
| HOLLOW KING | 122505110588942 | 1024x221 |
| THE NAMELESS | 97921321243866 | 1000x189 |

- **RankStyle:** fallback fonts for the 4 ranks (used until the art loads).
- **RANKS window (LiftRankClient) and inventory RANKS tab (InventoryClient):** a hidden rank shows as "SECRET", "TOTAL ???", "HIDDEN", with no emblem. The YOUR RANK panel says "SECRET RANK: <name>" once it's next. A toast reads "SECRET RANK REVEALED: <name>" 4 s after the rank-up that makes it next.
- **Goal pedestal:** its head reads "SECRET RANK REVEALED" when the next rank is secret.
- **Over the head:** no change needed; a secret rank is worn like any other rank.
- **Today:** THE UNKILLABLE is still at 8,700 until the 16 normal totals are recalibrated for the heavy bars, so the secret ranks can't be reached yet. A player at THE UNKILLABLE already sees BLOODIRON revealed, at 138,000.
- **Backups:** `ServerStorage.SecretRanks_Before15Dec`.
- Not Play-tested (owner rule). Checked in Edit: all 6 scripts compile, there are 20 ranks, and the reveal rule is correct for ranks 15 and 16.

## Part 2 (v4039): reachable thresholds + the look climbs (owner lifted the hold)
- **Real top total:** 16,009 squat + 13,435 Gem bench + 16,009 deadlift = **45,453** (heavier squat and deadlift steps don't fit the JUGGERNAUT sleeve). The earlier 56K-118K couldn't be reached.
- **Thresholds:** BLOODIRON **42,000** / GRAVEBORN **43,000** / HOLLOW KING **44,000** / THE NAMELESS **45,000**, just above THE UNKILLABLE (41,000). These are the last heavy-plate steps; THE NAMELESS needs nearly every top step. Buffs are unchanged. Each rank has `secretTier` 1-4.
- **Over the head:** a soft aura in the rank's tone behind the drawn word (the kit's SoftGlow). It is bigger and brighter at each tier, breathes from tier 2 (faster the rarer), and the word is 5% taller per tier.
- **Rank-up moment (LiftRankClient):** reaching a secret rank dims the screen, and the drawn word rises out of a glow in its tone with "SECRET RANK ◆…" (one ◆ per tier) and the buff. The dim gets deeper, the glow wider and the hold longer at each tier (3.6 s → 5.4 s). The "SECRET RANK REVEALED" toast is unchanged.
- **LOADLINE:** the inventory RANKS tab (LOADLINE look, the inventory session's) keeps the SECRET cards.
- **Backups:** `ServerStorage.SecretRanks_Before15Dec/*_part2`.
- **Checked:** compiles in Edit. Not Play-tested and not screenshotted (owner rule).
