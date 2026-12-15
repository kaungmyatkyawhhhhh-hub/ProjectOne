# Secret ranks: design (15 Dec, not built yet)

Owner asked for "secret ranks with buffs", like Powerlifters' "?? SECRET ??" rows. The main ladder (16 ranks) is only about lift total. Secret ranks reward the **other** ways to play: arm wrestling, posing, spotting, cardio, the story bosses, loyalty and genes. Each one is a flex that says *how* you play, not only how much.

## Rules for every secret rank
- **Hidden in the RANKS list** as a dark row: "?? SECRET ??" and a one-line riddle (below). There's no number and no progress bar until the player is 50% of the way; then a thin bar shows, so the chase starts.
- **Earned by playing, never bought.** No gamepass, dev product or code can grant one. Server-checked from saved stats only.
- **Never lost.** Once owned, it's kept forever, like the main ranks.
- **Back-dated:** players who already qualify get it the next time they join.
- **Unlock moment:** a full reveal (the rank's wordmark burns in, short sting, server shout like the top main ranks). This is the one place a loud moment is OK, because it's rare.
- **Wear one:** in the RANKS window, a player can pick ONE owned secret rank to wear. It then replaces the main rank wordmark over the head (the main rank still shows in the RANKS window, the player list and the goal screen). Default: wear the main rank.
- **Buffs:** each secret rank's buff is **always on once owned** (worn or not) and fits its path. Small (5-15%), so it's a perk, not a must-have. The buffs stack with the main rank buff, not with each other in a multiplying way (add the %s).
- **Look:** each gets a ChatGPT wordmark in the same premium style as HEAVY HITTER and up, but in a colour no main rank uses (secret = off-ladder): dark bronze-green, blood-black, bone, deep violet.

## The 7 secret ranks
Target time = hours of focused play on that path for a normal player. The stat numbers must be checked against live rates before the build (the money session's pacing numbers).

| # | Name | Path | Unlock rule (saved stat) | Target time | Riddle shown while locked | Buff (always on) |
|---|---|---|---|---|---|---|
| 1 | THE VISE | Arm wrestling | `stats.armBestStreak` ≥ 25 **and** `gymLadder` = 50 (top rung) | ~15 h | "Fifty hands. None held." | +10% arm-wrestle strength |
| 2 | THE STATUE | Posing | `stats.posingTrophies` ≥ 10 | ~12 h | "Stand still long enough and they carve you." | +10% posing score |
| 3 | BROTHERHOOD | Spotting / co-op | `stats.spotReps` ≥ 5,000 **and** `stats.togetherReps` ≥ 2,000 | ~20 h | "No one lifts alone forever." | +10% gains while spotting or lifting together |
| 4 | IRON LUNG | Cardio | `stats.cardioMeters` ≥ 1,000 km (set from the live rate) | ~15 h | "Run until the floor gives up." | +10% stamina regen |
| 5 | KINGSLAYER | Story bosses | `beatBenny`, `beatCoral`, `beatDante` ≥ 1 each **and** every legend in `legends.met` | ~10 h | "Three crowns. Take them." | +5% coins |
| 6 | OLD BLOOD | Loyalty | `stats.loginWeeks` ≥ 12 **and** `meta.sessions` ≥ 100 | 3 months | "Some were here before the walls." | +5% offline / welcome-back coins and +5% gains |
| 7 | THE NAMELESS | Capstone | Owns all 6 above **and** main rank THE UNKILLABLE | months | "It has no name. It had all of them." | +5% gains and +5% coins on top; its wordmark is the only animated one (slow ember drift) |

Optional 8th, only if the owner wants genes to matter here: **ABERRATION**, a Mythic gene **and** main rank GOLIATH. Riddle: "Born wrong. Built right." Buff: +10% growth-spurt chance. It's left out of the core 7 because it depends on roll luck, and the rest are all earned by effort.

## Anti-cheese
- **Spot / together reps:** they count only when both players are actually repping. At most 300 per partner per day, so alt accounts can't farm BROTHERHOOD.
- **Arm streak:** counts only against real players or ladder opponents of the player's tier or above.
- **Posing trophies:** only from contests with at least 4 entrants.
- **Cardio:** meters count only while moving on a cardio machine (the existing check).

## Build notes (for the build session)
- `Config.SecretRanks`: id, name, color, rule (a function of the profile), buff, riddle.
- Save `data.secretRanks = { owned = {}, worn = nil }`. A new field, so old saves get an empty table.
- `LiftRankService` checks the rules at join and when a relevant stat changes (debounced), sets the `SecretRank` attribute (worn id).
- NameplateClient and RankStyle: if `SecretRank` is set, draw that wordmark instead of the main rank's. Wordmark art goes into `Wordmark.Art.rank` under its name, using the same loaded-first rule.
- RANKS window (inventory RANKS tab, the simplify-inventory session's): a "SECRET" section under the 16 ranks, with the locked rows and a WEAR button on owned ones.
- Art: one ChatGPT sheet of 7 wordmarks (8 if ABERRATION), same pipeline as `Art/RankWordmarks`.

## Open for the owner
1. Should the 8th rank (ABERRATION, gene luck) be in?
2. Should the worn secret rank replace the main rank over the head (as designed), or sit under it as a second, smaller line?
