---
date: 2026-12-22
tags: [kid-sim, pacing, tower-defense, nightkeepers]
status: model only. Every stay rate here is UNVERIFIED. No real kid has played.
---
# NIGHTKEEPERS: impatient kid sim (first run, night 1, solo, phone)

## Answer
- **The model says kids leave in waves 6-8, mostly wave 7. It finds no big leak in the first minute.** Nothing new arrives between wave 4 and the boss, and the longest wait for a purchase starts there.
- **Try this package:** `Config.BreakTime = 3` (was 6), `Config.CluesBeforeWave = 6` (was 4), `Config.HPGrowth = 1.36` (was 1.42).
- Still playing at 5 minutes: 41% -> 50% (UNVERIFIED). Difference +7.5 points, range +1.2 to +13.9, better in 90% of 42 parameter draws.
- **Keep the clue hunt.** Off is not better, and it makes the boss much harder.
- **A slow builder never wins.** The "lazy" bot won 0 of 100 runs in every version tested. No fix is proven for this yet.

## Clue hunt: before wave 1, before wave 4, or off
All stay numbers UNVERIFIED. Ranges are the 10th-90th percentile of 42 draws. "Good" and "average" are the bots in Bots.luau, 100 runs each.

| `CluesBeforeWave` | First Hunter (never-reads kid) | First kill | Stay 60 s / 2 min / 5 min | 5 min against live | Better in | Good / average bot wins |
|---|---|---|---|---|---|---|
| 4 (live) | 8.6 s | 13.3 s | 85 / 76 / 41% | - | - | 99 / 67% |
| 1 | **22.3 s** | **28.6 s** | 85 / 77 / 42% | -0.4 (-2.5 to +1.9) | 24% | not run in the final version |
| 0 (off) | 8.6 s | 13.3 s | 85 / 76 / 39% | -2.2 (-5.2 to 0.0) | 5% | **32 / 49%** |
| 0 with boss HP 7000 | 8.6 s | 13.3 s | 85 / 76 / 39% | -2.6 (-6.1 to -0.2) | 0% | 95 / 83% |
| **6** | 8.6 s | 13.3 s | 85 / 76 / 45% | **+3.3 (+0.1 to +6.7)** | **83%** | 99 / 68% |

- **Before wave 1 is not proven worse, but do not pick it.** It delays the first Hunter by about 14 s and breaks the contract's 10 s rule. The fit uses 5-minute data, so it is weak at judging the first minute.
- **Off needs a boss change.** Without clues the boss has no bait stop, a shorter Flare and no tree hints. If you test 0, also set boss HP to about 7000.
- The model treats the hunt as something new and fun. If real kids find it dull, the gain from moving it to wave 6 disappears.

## Where kids leave, ranked, with the smallest fix
"Leave" is the average share of all kids who get bored there in run 1, on top of the quits no design removes.

| # | Moment (never-reads kid, live) | Leave | Why | Smallest change | Stay at 5 min, before -> after (UNVERIFIED) | Better in | Counts? |
|---|---|---|---|---|---|---|---|
| 1 | Wave 7, about 245-290 s | 15.4% | Nothing new since wave 4. Longest wait for a purchase, 37 s, starts around 267 s | `CluesBeforeWave = 6`, so something new comes later | 41 -> 45%, +3.3 (+0.1 to +6.7) | 83% | **Yes** |
| 2 | All breaks, worst before waves 7 and 8 | 3.2% in those two | Six idle seconds, with coins often already spent | `BreakTime = 3` | 41 -> 46%, +2.9 (+0.7 to +6.7) | 90% | **Yes** |
| 3 | Wave 6, about 192-240 s | 4.8% | Upgrades cost 60-110 and coins come slowly | `HPGrowth = 1.36` | 41 -> 43%, +1.9 (-0.5 to +3.9) | 79% | No, just misses. Reaching the result screen: +4.3, better in 100% |
| 4 | Boss wave, from about 293 s | 4.5% | Slow kids run out of purchases, then lose | None proven. Boss HP 8000 did not help stay in an earlier round | - | - | No |
| 5 | Break before wave 1, 5-11 s | 1.6% | The green "+" needs a second tap on a card | One tap places the free Scout | 41 -> 42%, +0.2 (-2.2 to +1.9) | 38% | No. Still worth doing: the contract says one tap |
| - | **1 + 2 + 3 together** | - | - | the three values above | **41 -> 50%, +7.5 (+1.2 to +13.9)** | **90%** | **Yes** |

With the package, reaching the first result screen goes from 38% to 51% (UNVERIFIED), better in every draw. Bot wins barely move: good 99%, average 67 -> 71%. Part of that gain is simply a shorter run: about 317 s instead of 350 s for the never-reads kid. That is under the contract's 6-8 minutes.

## Tested and not worth it
| Change | 5 min against live | Better in |
|---|---|---|
| `WaveBonus = 70` | +2.1 (-0.9 to +4.1) | 76% |
| Waves 5-7 spawn gaps x0.7 | +2.3 (-1.2 to +5.6) | 74% |
| No break after the clue hunt | +0.2 (-1.7 to +1.3) | 33% |
| `PeekTime = 3` | -0.3 (-1.2 to +0.7) | 14% |
| Waves 1-3 spawn gaps x0.7 | -1.9 (-5.0 to +0.7) | 14% |
| Clue beams removed | -1.4 (-3.9 to +0.2) | 7%, so keep the beams |
| `CluesTime = 20` (earlier round) | 0.0 | 0%. Kids finish in about 16 s, so the 40 s limit rarely matters |
| Lantern 60, Boomer 90 (earlier round) | -0.3 (-1.9 to +1.6) | 23% |

## The first run, second by second (never-reads kid, live numbers)
| Time | On screen | What the kid can do |
|---|---|---|
| 0-5 s | Peek, "It is coming..." | Only SKIP. No pads |
| 5-8.6 s | One pulsing green "+", arrow, "Place your Hunter!" | Tap "+", then tap the FREE Scout card |
| 11 s | Wave 1 | Starting 60 coins buy a second Scout at about 12 s |
| 13.3 s | First kill | Watch |
| 12-27 s | Wave 1 | **Nothing affordable for 15 s.** First real wait |
| 33 s / 61 s | Waves 2 and 3 | One purchase about every 13 s. Flare gets its arrow in wave 2 |
| about 90-106 s | Clue hunt, touch controls appear | Walk to three beams, about 16 s |
| 111 s / 149 s | Waves 4 and 5 | First Chonk in wave 4. **Last new enemy before the boss** |
| 192 s / 245 s | Waves 6 and 7 | Same enemies, tougher. Up to 37 s without a purchase |
| 293 s | Boss | Flare and two tree hides |
| 350 s | Result | PLAY AGAIN |

## The five kids
| Kid | First Hunter | Longest wait between purchases | Run length | Wins | Main bored exits |
|---|---|---|---|---|---|
| Never reads (8) | 8.6 s | 37 s | 353 s | 78% | Wave 7, then the break before the boss |
| Impatient tapper (9) | 6.8 s | 33 s | 310 s | 95% | Wave 7 (the most of any kid), wave 6 |
| Toilet Tower Defense regular (10) | 6.4 s | 26 s | 287 s | 100% | Almost none. Skips the peek, the breaks and the clue hunt |
| Careful reader (11) | 8.3 s | 37 s | 336 s | 98% | Almost none |
| Watcher, few taps (8) | 21.9 s | 43 s | 423 s | **0%** | Boss wave, wave 7 |

- **The four active kids never placed a Boomer.** They spend at 50 coins, so they never hold 120. Only the watcher did, in 63% of runs. Cheaper prices did not raise stay, so treat this as a variety problem to watch in the playtest.
- The regular is modelled as a fast, sensible builder. The model cannot say whether he finds the game too easy or a copy.

## How it was calibrated
- The old model could reach "100% stay". This one has a **baseline quit rate that no design removes** (wrong genre, called away, device). It removes a median 40% of the kids who would otherwise still be there at 5 minutes.
- Each draw is fitted so the plain version (no clue hunt) lands at 33-45% at 5 minutes. Those anchors came from the coordinator: GYM ARC about 33%, our gate about 45%.
- 42 draws, 5 kid types, 50 kids of each per version. Patience, reaction time, reward strength, how fast rewards wear off, clue wandering and kid mix all vary.
- **A change counts only if it wins at 5 minutes by more than half a point in at least 80% of draws.** The two single winners and the package also passed in two earlier rounds with other draws, on slightly older game code.
- **The fight is the real one.** 120 simulated runs were replayed through the game's own Sim.luau: 116 gave the same result and hearts (within 1), and end times differed by 0.9 s on average.

## Limits
- It is a model. The kid reactions, reward sizes and patience are assumptions.
- It is fitted to one point, 5 minutes. **It cannot clear the first minute.** Watch minute one in the real playtest.
- It does not measure tension, humour, looks, sound or lag.
- It covers night 1 solo. Later nights, the Archer and co-op are not modelled.
- Numbers come from a frozen copy of Config.luau and Sim.luau (22 Dec, 04:01). Night 1 boss HP has since gone from 10000 to 10400, and code was still changing.

## Check with real kids
1. Time to first Hunter, and whether the second tap (the card) confuses anyone.
2. Whether they look away in waves 6 and 7.
3. Whether the clue hunt feels like a treat or a delay.
4. Whether a slow kid who loses still taps PLAY AGAIN.

Sim code and raw results: `Games\Nightkeepers\Calc\kidsim\`. It reads the frozen copy in `snap\`; replace those files and run `node mc.js 42 50` to repeat it.
