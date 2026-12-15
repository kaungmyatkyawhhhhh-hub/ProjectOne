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

## Part 3: ChatGPT wordmark images for the mid and top ranks
Owner: "in both silver gym and powerlifters, they use chatgpt for their rank fonts". UNTRAINED, BEGINNER, REGULAR, GYM RAT and LIFTER stay as font text (RankStyle). HEAVY HITTER and up are drawn wordmarks made in ChatGPT: a transparent PNG with a solid dark outline in a premium palette (steel, bronze, ice, deep red, gold, bone white). No people in the images.
Files: `GYM ARC/Art/RankWordmarks/` (`raw/` = the ChatGPT sheets, `cut.py` = key + cut, `out/` = final PNGs, all 1024 wide).

| Rank | Asset id | Size (px) | Aspect |
|---|---|---|---|
| HEAVY HITTER | 136226813685161 | 1024x143 | 7.16 |
| POWERHOUSE | 127857037448899 | 1024x166 | 6.17 |
| JUGGERNAUT | 97256606506111 | 1024x139 | 7.37 |
| IRON BEAST | 94063238309332 | 1024x140 | 7.31 |
| BAR BENDER | 75192849297487 | 1024x187 | 5.48 |
| GOLIATH | 87112224750209 | 1024x172 | 5.95 |
| WORLD BREAKER | 95363740525358 | 1024x159 | 6.44 |
| LEVIATHAN | 98115953398381 | 1024x172 | 5.95 |
| GYM GOD | 98391379373283 | 1024x220 | 4.65 |
| GODSLAYER | 118758156118990 | 1024x196 | 5.22 |
| THE UNKILLABLE | 86720977876343 | 1024x314 | 3.26 |

Used in: `Shared.UI.Wordmark` (rank art; the old 4 Dec candy rank art was removed), over the head (NameplateClient), the RANKS window (LiftRankClient) and the goal pedestal screen (GoalBoardsClient). A rank without an image falls back to its RankStyle font. **v3955:** a picture only replaces the letters once it has loaded on that client (`Wordmark.Ready` / `Wordmark.OnReady`), so an upload still in review or a failed fetch shows the font, never a blank rank. On 15 Dec the thumbnails still said Pending. Over the head the picture is 1.3x the font's height (up to 1.5x more for squarer art such as THE UNKILLABLE), with a soft drop shadow and no crest, glow or shine (the art has its own). Backups: `ServerStorage.RankWordmark_Before15Dec/*_part3`.

## Not done
- **Secret ranks with buffs** (Powerlifters' "?? SECRET ??"): they need unlock rules (what earns each one). Left for a design decision.
- Not Play-tested (owner rule). The check was done in Edit: the real NameplateClient code ran on 5 cloned NPCs per batch, covering all 16 ranks and genes of every rarity, at 7, 14 and 30 studs on PC. The phone size wasn't emulated.

## Owner test
Join on a phone and look at a few players. The rank should be the biggest line, then the gene line, then the name. Open MENU > Ranks to see the 16-rank ladder. An old high-rank account should keep its rank.

## Backups
ServerStorage.RankWordmark_Before15Dec: NameplateClient, OverheadTitleClient, LiftRanks, LiftRankService, HallOfFame, LiftRankClient, LeaderboardClient (LeaderboardClient was not changed in the end). New: ReplicatedStorage.Shared.UI.RankStyle.
