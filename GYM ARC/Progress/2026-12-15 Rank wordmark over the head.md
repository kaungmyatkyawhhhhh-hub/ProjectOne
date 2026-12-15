# Rank wordmark over the head + the new rank ladder (15 Dec, v3940)
Owner, 15 Dec: "make our ranks show on the players head like that", "and the fonts too", "and the genes under the rank too", "in powerlifters, the ranks are grindy too", "their ranks at start sound normal and then ... the random big guy ranks name are so tough and i wanna have their rank", "silver's gym is the actual premium feeling game".

## Over every head (NameplateClient, rewritten)
From top to bottom:
1. **A crest** of small stars and dashes (GOLIATH and up only).
2. **The rank wordmark, the biggest line.** Each rank has its own font and finish (`Shared/UI/RankStyle`), and the word gets taller with each rank (0.65 studs at UNTRAINED up to 1.33 at THE UNKILLABLE).
3. **A thin gold hairline** that fades at both ends.
4. **The gene line**, e.g. "TITAN FRAME GENE", in its rarity tone. Legendary and Mythic genes get a gradient and a soft glow. There is no line for Baseline.
5. **The player's name**, smaller, in white.

Premium, not cashgrab:
- muted metal tones, a thin ink edge and a soft drop shadow (no chunky outline);
- glow only from WORLD BREAKER up, and a slow shine only on GYM GOD, GODSLAYER and THE UNKILLABLE (off with Reduced Motion);
- no plate, pill or badge behind the text (owner rule), and text only (fonts, UIGradient, UIStroke), no images.

**Hiding is the same as before.** The plate is hidden behind walls and machines (AlwaysOnTop off), close to the camera, while on a machine, in menus, in front of big boards, and past 80 studs. Your own plate is 80% size and faded.

**No clutter.** TitanTag, RankTag (the top-3 line), LiftRankTag and AlterBadge stay hidden. The Hall of Fame top-3 crown now floats above the plate: **OverheadTitleClient** puts StackTop above the Nameplate.

## The ladder (Config.LiftRanks): 16 ranks
The old ids are kept, and 6 new ones sit between them.

| # | id | name | total | ~time (normal play, est.) | font / finish |
|---|---|---|---|---|---|
| 1 | Tiny | UNTRAINED | 0 | start | Builder Sans Bold Italic |
| 2 | Rookie | BEGINNER | 250 | ~4 min | Builder Sans ExtraBold Italic |
| 3 | Regular (new) | REGULAR | 505 | ~10 min (GS2) | Montserrat Bold Italic |
| 4 | GymRat | GYM RAT | 755 | ~27 min (GS6) | Montserrat ExtraBold Italic |
| 5 | Lifter (new) | LIFTER | 1,225 | ~1 h (Starter top) | Montserrat Heavy Italic |
| 6 | HeavyHitter | HEAVY HITTER | 1,785 | ~3.5 h (Pro top) | Roboto Condensed Heavy Italic |
| 7 | Powerhouse | POWERHOUSE | 2,345 | ~8 h (Powerlifting top) | Oswald Bold |
| 8 | Juggernaut | JUGGERNAUT | 2,905 | ~11 h (Gem Mine top) | DenkOne |
| 9 | IronBeast (new) | IRON BEAST | 3,490 | ~16 h (Silver plates) | Sarpanch Heavy |
| 10 | BarBender | BAR BENDER | 4,370 | ~24 h (Platinum plates) | Titillium Web Heavy |
| 11 | Goliath | GOLIATH | 4,659 | ~28 h (Diamond, about GS25) | Merriweather Heavy, crest |
| 12 | WorldBreaker | WORLD BREAKER | 5,200 | ~40 h (MAX OUT records) | Sarpanch Heavy Italic, ice, glow |
| 13 | Leviathan (new) | LEVIATHAN | 5,800 | ~60 h | Fondamento, ice, glow |
| 14 | GymGod | GYM GOD | 6,600 | ~100 h (weeks) | Garamond, gold, glow + shine |
| 15 | Godslayer (new) | GODSLAYER | 7,600 | ~160 h (a month+) | Grenze Gotisch, fire, glow + shine |
| 16 | Unkillable (new) | THE UNKILLABLE | 8,700 | ~250 h (months) | Bodoni, bone white, glow + shine |

- **Times are estimates** from the gym tops, plate tiers and GrowthSpurts.Targets (GS25 ≈ 28 h). Past 4,659 lb (today's heaviest plates) only MAX OUT records (+25% for timing) and Hall of Fame stars (+5% each, 10 at most) raise a total, so ranks 12–16 take weeks to months. **Not run through tests/pacing:** re-check the hours there.
- **Saves:** `data.liftRank.seen` was an index into the old 10-rank ladder. LiftRankService now converts it once by rank id (`LiftRanks.SeenOf`, saved with `v = 2`), so everyone keeps the rank they had: an old GYM GOD stays GYM GOD, even though it now needs 6,600. There is no false RANK UP on join.
- `HallOfFame.LegendRankFloor` = 4, which is now GYM RAT (the 755 lb rank, as before).
- Buffs stay in order (+0 to +75% gains, +0 to +60% coins). Colours are muted metal tones everywhere (RANKS window, player list).
- **New ranks borrow the emblem of the rank below** in the RANKS window and player list (no new art yet; uploads are allowed again).
- **The RANKS window** (LiftRankClient) uses the same fonts and finishes; the old drawn wordmark images aren't used for ranks any more.

## v3943: goal pedestal screen
- GoalBoardsClient (the map session's NEXT RANK screen) now counts from the rank the player wears (`LiftRank`, which keeps a rank already reached), so an old GYM GOD isn't told the next rank is GOLIATH. The rank word uses its RankStyle font and finish. Backup in the same ServerStorage folder.

## Not done
- **Secret ranks with buffs** (Powerlifters' "?? SECRET ??"): they need unlock rules (what earns each one). Left for a design decision.
- Not Play-tested (owner rule). The check was done in Edit: the real NameplateClient code ran on 5 cloned NPCs per batch, covering all 16 ranks and genes of every rarity, at 7, 14 and 30 studs on PC. The phone size wasn't emulated.

## Owner test
Join on a phone and look at a few players. The rank should be the biggest line, then the gene line, then the name. Open MENU > Ranks to see the 16-rank ladder. An old high-rank account should keep its rank.

## Backups
ServerStorage.RankWordmark_Before15Dec: NameplateClient, OverheadTitleClient, LiftRanks, LiftRankService, HallOfFame, LiftRankClient, LeaderboardClient (LeaderboardClient was not changed in the end). New: ReplicatedStorage.Shared.UI.RankStyle.
