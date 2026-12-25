# New first minute: the money part (server, coins, funnel, split)

Offline only. Goes in after the owner has published the Christmas version. Nothing here is in the game yet.
Plan: `first_minute.md` (onboarding). Switch: `FirstMinute_Share` (Creator Hub > Configs, number) = **0** (default, today's start), **50** or **100**.

## What it does
| Point | How |
|---|---|
| Growth Spurt 1 = 10 reps | any machine, treadmill too. Counts `stats.totalReps`, which only the server raises, once per accepted rep. Weight, boosts, genes, EXP don't matter. 2 to 25 untouched |
| Does number 2 get longer? | No: every muscle, chest and legs too, is set to 0 at each growth, in both starts |
| Old save that never grew, 10+ reps | ready at once when it is in the new start. It is not grown quietly at join |
| Fast clicker | the server takes at most 3 at once, then 2.1 a second: 10 reps need 3.3 s at the very least |
| Coins | brand-new players: counter away until Ned is beaten, then it appears at 0, coins fly, it counts to the real number. Ned pays 1,000 on top of what the child already earned |
| POWER BAR | 600 coins, as before |
| Robux offers | the pop-up offers already wait (`UIBus.CalmOffers`: first visit, first 10 minutes). The "Auto Rep" button on the machine did not: it opens a Robux prompt. For brand-new players of the new start it is now hidden just as long |
| Funnel | the one onboarding funnel, 7 steps, both starts, group in field 1 |
| Split | fixed per player by user id, saved in `onboarding.start` |

**The 1,000 coins:** today a new player starts with **0**. The 1,000 we saw at the start is the group gift, only for members of our Roblox group. So Ned pays 1,000, and it is the same money as today in one piece: Ned 250 + bar rewards 400 + the 100 for filling the bar + 250 of the finish bonus (750 becomes 500). The 3 free trainer rolls of the bar come at the end of the tutorial. Two small real rewards still come before Ned (first 10 reps 50, a full set 60), then the first growth pays its own. They are added at once and shown at Ned's win, so the counter shows more than 1,000. A group member has 1,000 more.

## The funnel
`01 Joined > 02 First rep > 03 10 reps > 04 Growth bar full > 05 Growth Spurt 1 > 06 Ned or the POWER BAR > 07 Ned and the POWER BAR`
- Each step is a fact in the save and is sent only when all before it are true. First rep at once, not at the next 5 s look.
- 06 / 07 are worded like that because the old start does the shop first and the new one Ned first. In the new start 06 is Ned.
- **"Still here after 5 minutes" is an event, not a step.** Roblox marks all earlier steps as done when a later one arrives, so a child standing still would count as grown. Event `FirstSession`, fields: moment ("5 min played", "Beat Ned", "First rep", ...) and group.
- Groups: `new`, `old`, `off` (joined while the share was 0), `mixed` (a save from before this update, began before the split, or moved by the switch), `none` (grew before), `unknown` (Configs didn't load). Compare only new and old.
- Only saves that start after this update are counted. Set the dashboard's date range from the day it goes in.

## For the other sessions
| Who | Use |
|---|---|
| all | `require(Config.FirstMinute).Is(data)` = new start, not grown yet. `.Fresh(data)` = brand-new player of the new start. Player attribute `StartGroup` is for analytics only |
| onboarding | The step order is yours: in the new start `Onboarding.NextStep` must give Ned before the shop. The daily gift and Favorite window too. **And set `Onboarding.NedFirst = true` when that is in: until then the share counts as 0**, because at the shop the child couldn't pay yet |
| menus | Bars: `GrowthSpurts.Share(progress, groups)` = reps / 10; `progress.reps`, `progress.needReps`. Refresh on `stats.totalReps` too (done in ProgressClient, not in IconMenus). Don't name a muscle ("Train legs") while `progress.reps` is there. Keep the counter hidden while `HideCoins(data)` |
| lifting | The set reward text (+60) can show on the machine while the counter is away. A rep counts when `MachineService` reaches `TitleService.OnRep`. Ned's lift-off from the bench must end in BossGateServer's `liftOff` (it pays and marks the win) |
| auras | Ready = `progress.ready`; the 25/50/75/90% rewards don't fire in a brand-new player's first bar (`Fresh`); an old save that never grew still gets them |

## Hooks (26 Dec, for onboarding's flow; if their README disagrees, theirs counts)
| Side | Call | What |
|---|---|---|
| server | `data.onboarding.start` == `"new"` / `"old"` (server: `PlayerData.Get(player)`) | **The one saved group**, set before `PlayerData.Loaded` |
| server | player attribute `FirstReps` | set at the join and after every accepted rep, goes on after 10; nil in the old start and from Growth Spurt 2 |
| server | `require(Server.FirstNed).Start(player)` | right before the client's `FirstRace.Start`, player on the bench. true = 8 accepted reps win, as long as the player stays on that machine (getting off ends it, `Start` again); false = no race possible (not on a machine, not grown, Ned beaten already) |
| server | `FirstNed.Stop(player)` | when the client's `FirstRace.Start` said false, or the player got off |
| server | `FirstNed.Won:Connect(function(player, coins) end)` | Ned is beaten for the first time, in the race **or with F**; coins = what was really paid (1,000, or 250 for an old save) |
| server | player attribute `NedReps` | the server's count, 0 to 7, nil = no race (also after the win) |
| client | `Remotes.BossBanner`, kind `"NedRace"`, `{ coins, total }` | the same win on the phone, for `FX.NedLoses({ coins = info.coins, ... })`. The old line and card don't come |
| client | `UIBus.CoinPill`, `UIBus.CoinCount` | `FX.NedLoses(character, ned, { coins = info.coins, counter = UIBus.CoinPill, onCoin = UIBus.CoinCount })`. The counter appears at 0 by itself when Ned is beaten (it doesn't ask `First.Allowed`); start the coins about 0.2 s later. If no coin lands in 4 s it shows the number by itself |
| server | `PlayerData.SetFlag(player, "firstOver", true)` | the first minute ended (also without Ned): the counter comes |
| server | `Analytics.FirstStep(player, "Race")` | your step names as event `FirstMinute` with the group, once per save. The funnel stays the one below: it is the same in both starts, so new and old can be compared |

- The client may count its 8th rep before the server does (a rep the server refused). Go on only at `NedRace`; until then the next rep wins.
- **No free bench beside:** `FirstNed.Stop(player)`; the arrow leads to the real Ned, F wins as today (the old line and card with the coins; `FirstNed.Won` fires, the phone gets no `NedRace`).

## Putting it in
1. `python test/build.py`, run `build/patch.luau` in Edit: a dry run. All 44 places must be found once. **26 Dec: the whole first minute goes in with `2026-12-26 first minute (onboarding)/all_in_one.luau`, not part by part**: TutorialClient and ProgressClient hand over to a child `Round2`, and this patch alone only changes the parent.
2. `shared.First("apply")`; `shared.First("undo")` takes it out again, but only straight after: it puts whole scripts back, also over later work by others. The real off switch is share 0.
3. Studio Play: Workspace attribute `TestStart` = "new" or "old" with FreshPlayer. `TestFirst` = "reps,growths,ned,bar" (such as "10,1,1,0") starts in the middle, for coming back in each step; ",old" at the end = a save from before. Studio only; take both off before saving.
4. Creator Hub > Configs: make the number `FirstMinute_Share`. It is read when a player joins; players already in stay as they are. With 0 the game plays as before; two things differ: the funnel is the new one, and a player who never grew can wait up to 5 s at join when the server has just started and Configs are slow.

## Checked
`lune run test/run <copies>` runs the real PlayerData, Milestones, SetPay, TitleService, SpurtMilestoneService, BossGateServer, FirstNed, ActionService and Analytics on a fake server, and the real TopBarClient with a stand-in screen (`bash test/all.sh <copies> <out>`). Results: `test/result_with_patch.txt`, `test/result_without_patch.txt`.
A separate reviewer went through the patch three times. Every finding is fixed; the fixes of round 3 (race ends when you get off, `Won` also with F, the counter only waits for Ned) were only checked by the tests.
`test/with_order.luau` puts onboarding's `order_edits.luau` on top: new start Ned > shop > done (+500), old start shop > Ned > done (+750), both from the real scripts (`test/result_with_order.txt`).
**Not checked:** the coin counter on screen, any Play, a phone, two players. My copies of the scripts are from v4940 to v4960 and older; the game is at about v5021, so the dry run comes first.
