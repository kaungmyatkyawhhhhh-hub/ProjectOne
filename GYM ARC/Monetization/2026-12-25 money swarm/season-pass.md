# Season and event passes (25 Dec 2026)

Strength labels: official / measured / dev-claim / opinion / our-data. Read-only research.

## Short answer
- A pass is worth keeping, but it is a **retention tool that earns on the side**, not the road to 1M Robux a month on 1.5-3K daily players.
- No trustworthy published number exists for how many Roblox players buy a pass. Measure ours.
- Most urgent: the live Christmas Pass has about **13 days left** (ends 7 Jan 00:00 UTC). A new buyer today may not finish it.

## Urgent: the current Christmas Pass (our-data, from the 23 Dec code copy, not tested live)
- 40 levels, level cost `33 + 3.3 x (level - 1)`, about 3,730 points in all. The design sim assumed about 170 points a day for a daily 20-minute player (finish on day 22).
- 13 days x 170 = 2,210 points = **about level 29**. The Christmas Crown is at 40. The 11 missing levels cost 199 + 199 + 49 = **447 Robux on top of 299**.
- Fix options: say this on the buy card before the prompt, and/or give **double points from now to the end** (Roblox itself suggests final-week double XP). Never sell the fix.
- **Check for policy:** both rows give DNA tokens, which buy random gene rolls. Roblox counts indirect paid random items (Robux > tokens > random roll). Premium and skips reach those tokens. I found no restriction check in the pass patch files. Confirm that restricted players (`ArePaidRandomItemsRestricted`) get something else, and that odds show before the premium or skip purchase. I have not proven it is broken. [Roblox rule](https://create.roblox.com/docs/production/monetization/paid-random-items) (official)
- The +20% EXP forever capstone can be reached with paid skips. Confirm it cannot decide arm wrestling or other PvP (owner limit).

## Prices seen
| Game / source | Pass | Skips | Length | Strength |
|---|---|---|---|---|
| Six top games, [bloxfa.st](https://bloxfa.st/guides/roblox-gamepass-prices), Nov 2026 | 249 Bubble Gum Sim Infinity, 299 Plants vs Brainrots, 399 Arm Wrestle Sim, 499 Tower Defense Sim, 699 Anime Last Stand, 749 Grow a Garden | not given | not given | measured (small hand-picked sample) |
| Grow a Garden, [Beebom](https://beebom.com/grow-a-garden-season-pass-guide) | 749, 50 tiers, daily quests | amount not given | not given | dev-claim / press |
| Grow a Garden, other guides (search summary only, not opened) | 749 | 49 a tier, 1,699 all | about 5 weeks | weak, sources conflict |
| Anime Vanguards, vault note 7 Dec | 799 | 10 levels 999 | not checked | press; page blocked today |
| Winter Arc (our closest rival), vault 9 Dec | 299 premium | 1 for 49, 5 for 199 | about 54 days left when seen | our-data (screens) |
| Clash of Clans / Clash Royale, [GameRefinery](https://www.gamerefinery.com/battle-pass-trend-mobile-games/) | $4.99 | late-season skips | 1 month | measured, old (about 2019) |

Ours (299, +1 for 49, +5 for 199) sits inside the range, same as the rival. These big games have far deeper content than a small one.

## Conversion: what is and is not known
- Blogs repeat "12-18% of mobile players buy a pass" ([example](https://blog.nextappinc.com/mobile-game-monetization-statistics/)). No method, no primary source. **Do not plan with it.**
- Roblox's [season pass guide](https://create.roblox.com/docs/production/game-design/season-pass-design) gives no price or conversion figure (official).
- Passes do not always add money. Deconstructor of Fun says Clash Royale's pass [was not revenue accretive](https://www.deconstructoroffun.com/blog/supercell-battle-pass-clash-of-clans-vs-clash-royale) (shallow collection, pass undercut the shop); Clash of Clans' pass helped ([analysis](https://www.deconstructoroffun.com/blog/2022/6/4/battle-passes-analysis)). No percentages in the text (opinion, expert).
- Our payer rate was 0.21-0.24% early Dec, so pass buyers will be a fraction of a percent at first. The 9 Dec vault sim guessed +17% today / +9% at ad peak for a 299 pass (a model, not a result).

### Plain arithmetic (not a forecast), per 10,000 different players in one season, at 299
| Buy rate | Buyers | Gross | After 30% fee |
|---|---|---|---|
| 0.2% | 20 | 5,980 | 4,186 |
| 1% | 100 | 29,900 | 20,930 |
| 3% | 300 | 89,700 | 62,790 |

1M after fee from premium alone needs about 4,800 buyers every month. So the pass needs far more players, or it stays one part of the mix.

## What makes one worth it for a small game
1. **Cheap to remake.** Re-use the same quest and level code; change theme, one capstone, a few skins. If each season needs a week of art, it may not pay.
2. **4-5 weeks, then at least 1 week off.** Roblox suggests a month to start and a gap (official). GameRefinery says a first pass can be a [7-day event](https://www.gamerefinery.com/7-tips-to-create-and-improve-battle-pass/) to test reaction (opinion).
3. **Sell from day one.** Value falls as the end nears ([DoF](https://www.deconstructoroffun.com/blog/2022/6/4/battle-passes-analysis), opinion). Do not launch a new one mid-event.
4. **Fit our sessions.** First session 6-8 min, D1 5-9%: most players never reach level 5-10. Make early levels fast, one real premium reward by level 3-5 that a free player can see, and no pass prompt in the opening minutes.
5. **Catch-up.** Release weekly quests in batches that stay open, so late joiners can still finish (DoF). Today our quests roll, and the daily challenge is once a day.
6. **Premium upgrade mid-season grants all earned premium rewards at once** (official). Auto-grant unclaimed rewards at season end (official).
7. **Free row worth having, premium visibly several times richer** (GameRefinery, Roblox).
8. **One capstone shown in 3D**, season-exclusive (official). Put it on a character or plinth in the gym so others see it.
9. **Skips are a small extra.** DoF calls them a minor money sink; GameRefinery says late-season skips add spend. Keep 49 and 199. No skip-all needed yet.
10. **No random rewards in paid rows** (avoids the whole paid-random rule).
11. Content value: DoF says rewards are typically worth 10-20x the pass price in shop terms. Only claim a number we can compute from real shop prices.

## Proposed next season (only if the numbers below pass)
| Item | Choice |
|---|---|
| Start | mid-January at the earliest, after a week off |
| Length | 4 weeks |
| Levels | 30 (easier than 40 for our short sessions; Roblox suggests starting at 10, big games use 50) |
| Price | 299; test 199 one season later, one change at a time |
| Skips | 49 / 199 |
| Pace | a 10-min-a-day player finishes free row on about day 21 |

The 30 levels and pace are my judgement, not sourced.

**Funnel to log for the Christmas Pass now** (decides whether to repeat): saw pass button > opened pass > reached level 3, 10, 20, 30 > opened buy card > bought premium > bought skip. Also record D1/D7 of players who opened it against those who did not (self-selected, so only a hint). Repeat if premium plus skips earns clearly more than the hours it takes, and buyers of other items did not drop.

## Do not use (manipulative)
- Fake or resetting countdowns, "last chance!!" wording (real end date only).
- Selling a pass the buyer cannot finish without saying so.
- Paid quest skips or swaps, paid "season restart".
- Deleting earned, unclaimed rewards at season end.
- A bonus bank that fills for free players and can only be opened by paying (Clash style) - pressure by loss.
- Pricing so the capstone is only realistic with skips.

## Not found
- Any published Roblox pass conversion rate, or a small game's own pass sales.
- Reliable skip-attach rate, or completion rate.
- A current, first-hand price check inside the games (no logins; wiki and some press pages were blocked).
- Our own Christmas Pass sales so far.
