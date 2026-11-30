---
date: 2026-11-30
tags: [gymarc, design, late-game, competition, ranks, sims]
status: step 1 built, steps 2-4 designed
---
# GYM ARC: late game and competition (design, 30 Nov 2026)

Back to [[00 GYM ARC Home]]. Built so far: [[2026-11-30 GYM ARC Lifter ranks built (TOTAL, ten ranks, emblems)]].

Owner, 30 Nov, after playing Silver's Gym: "we need to change something in our game thats making these problems because rn it feels boring during the end game (even tested myself and its boring because it gets repetitive, no competition".

Methods used: Data first (the map is read from the code), Reference study (rivals played), Debate kids simulation, Kid focus group (ChatGPT).

## 1. The late game as it is (from the code)
Full map with script names and numbers: [[2026-11-30 GYM ARC - Late game map from code]].

| Stage | Time | What is new |
|---|---|---|
| 6 Growth Spurts | 27 min | a new gym, a feature and height each time |
| Alters 1 to 15 | about 7 hours | a skin and +15% EXP each; Strongman Yard at 2, Golden Era at 8 |
| Hall of Fame + Gem Mine | at Alter 15, about 8 to 9 hours in | the last new gym and the last new mechanic |
| after that | no end | skins and a bigger multiplier |

**The loop stops giving anything new at Alter 15 plus the first star.** Why it is repetitive, and why there is no competition:
1. **Nothing you do changes.** Every Gem Mine weight is already open when you walk in. After that it is the same held rep on the same machine.
2. **The weight is looked up, never tried.** It comes from your muscle level. You cannot pick a heavier one, and you cannot fail. Two players with the same level lift the same number.
3. **Your one public number resets.** The player list showed Strength (current EXP). An alter cuts it to 25% and a rebirth to 0, so a 10-star player ranked under a new one.
4. **Only three players in the whole game have a rank** (the Olympian top 3). Everyone else has nothing beside their name.
5. **Events pay early-game coins.** A posing win pays 150 to 700 and a Showdown win 1,500, against 30 to 46 coins a rep. None gives a rank, a record or a look.
6. **No contest is decided by strength**, except arm wrestling (150 coins, no rating). The Showdown counts reps. The meet has no winner. Tallest, Alters and Biggest boards all tie at a cap.
7. **No season.** Only two boards reset (reps today, fastest run this week) and neither pays.

## 2. What the rivals do
Full notes and 61 screenshots: [[2026-11-30 GYM ARC - Rivals study (Silver's Gym, Gym Star, Muscle Legends)]], `GYM ARC/Review/2026-11-30 late game rivals/`. All three were played.

**Silver's Gym**
- One number everyone understands: TOTAL = squat + bench + deadlift 1-rep max, in lb.
- Ten ranks from it, FRESH MEAT to SILVER GOD at 500,000 lb. Buffs from +5% gains to 2x everything. "Your highest rank's buff is always on."
- The rank is a drawn logo over every head and a coloured word beside every name in the list.
- You type any weight. "TOO HEAVY · MAX 20 LB" in red. Click to unrack, then spam-click a push bar.
- A timed event for the whole server (Atlas Stones every 15 minutes, a countdown always at the top). One stone pays about 100 reps' worth. A results board with your row in gold.
- Not seen there: a rank-up celebration, a PR banner.

**Gym Star Simulator:** a power number and rank name over every head; a rank-up needs all six stats; the rank changes your body skin.
**Muscle Legends:** list columns Strength, Rebirths, Kills, Brawls; a brawl countdown always on screen, about every 5 minutes; clans with a weekly rank.

**What keeps a strong player busy there:** a long ladder with growing buffs, an event nobody ignores, a number that only goes up.
**What makes two players compare:** the rank beside every name and over every head, one shared number, a results board.

## 3. The designs weighed
| | Design | Fixes repetitive? | Fixes no competition? | Weak point |
|---|---|---|---|---|
| A | RANK LADDER: one TOTAL that never drops, ten drawn ranks, a buff each, beside every name | no, the play is the same | yes, everyone has a visible place | "another number to AFK for" |
| B | LIFT-OFF: every 10 minutes the server maxes out one lift, any weight, podium | yes | yes | the biggest player wins every round |
| C | WEEKLY LEAGUES of 30 with promotion | no | yes | empty at 2 to 15 players online; "an unemployment competition" |
| D | RIVAL DUELS: head-to-head max lift | a little | yes | needs a second strong player online; weaker players decline |

### Debate kids simulation (3,000 friend groups who already played 9 hours)
Code and output: `GYM ARC/Calc/debatekids_lategame.py`, `debatekids_lategame_results.txt`. With the crowd an ad push brings (4/10):

| Version | Nobody vetoes | First pick | Median when every score moves ±1 |
|---|---|---|---|
| late game today | 34% | 20% | 18% |
| + A alone | 100% | 64% | 34% |
| + B alone | 100% | 61% | 37% |
| + C alone | 100% | 53% | 34% |
| + D alone | 60% | 36% | 34% |
| **+ A + B** | **100%** | **83%** | **58%** |
| + A + B + C | 100% | 88% | 58% |

One design alone clears the vetoes with no margin (a ±1 change brings them back). A + B is the strongest pair. Leagues add almost nothing on top. At today's crowd every version stops at 60%: "nobody plays it" is marketing, not design. The score changes per design are my estimates.

### Kid focus group (ChatGPT role-play, three rounds)
Chat: https://chatgpt.com/c/6b0d7279-098c-83ec-b07c-a732c8469cd8 . Six kids who "played 9 hours and want to quit".

Why they are bored, in their words:
- Kai (12, grinder): "I have 10 stars and some random noob is above me on the player list."
- Min (11, grinder): "Here nobody even knows how good I am."
- Zay (12, sweat): "How is this a gym game when I literally cannot fail a lift? The game chooses my weight FOR ME."
- Leo (10, sweat): "I beat someone at arm wrestling and got 150 coins. That's FIVE REPS BRO."
- Thiri (9, phone): "I just hold the button and watch YouTube."
- Aung (8, phone): "I wanna lift the giant weight. Why can't I pick it?"

| Round | What was pitched | Result |
|---|---|---|
| 1 | A, B, C, D, pick one | B 3, A 2, D 1, C 0 |
| 2 | one fused system; Lift-Off scored by % over your own best; spam tapping | full system 4 yes, 2 no. Zay: "I do a trash lift first, then beat it by 500%." Thiri: tapping 8 times a second is tiring |
| 3 | rank classes instead of %, 5 rhythm taps instead of spam, duels before Lift-Off | **full system 6 of 6 yes** |

How many stay after each step ships: today 0 of 6. **Step 1 (TOTAL + ranks): 2 of 6** (the two grinders). **Step 2 (MAX OUT): 5 of 6.** Step 3 (duels): 6 of 6. Zay on step 1 alone: "It fixes the leaderboard. Not the GAME."

It is role-play, so it finds objections; real data after the update decides.

## 4. The design chosen: one fused system
**The TOTAL is the spine, and everything else writes into it.** The ladder fixes "no competition". MAX OUT fixes "repetitive". Neither works alone: ranks without MAX OUT are a nicer leaderboard, and MAX OUT without a permanent number is a minigame.

| Step | What | State |
|---|---|---|
| 1 | **TOTAL + RANKS.** Best squat + bench + deadlift in lb, never erased. Ten ranks, TINY to GYM GOD, each a drawn emblem over your head and beside your name, each a buff that stays on. The server sees a rank-up. | **built 30 Nov** |
| 2 | **MAX OUT.** At a squat, bench or deadlift rack: pick any weight, no cap. Five taps in rhythm (a ring closes on the bar). Your muscles set what is possible; perfect timing adds up to 15%. You can fail: the character shakes, goes red, the bar pins you, others see it. A good lift goes into the TOTAL. | designed |
| 3 | **DUELS.** Tap a player, both max out the same lift, raw weight inside rank classes (your rank or one next to it). A win streak beside the emblem; bot wins never count. | designed |
| 4 | **LIFT-OFF.** Every 10 minutes, 60 seconds, the whole server, one lift, raw weight inside rank classes, bots fill a class. Podium, a crown until the next one, a countdown at the top of the screen. | designed |

Dropped: weekly leagues (0 votes, empty at our player count), scoring by % over your own best (rewards a bad record).

### Each kid's acceptance test
| Kid | Comes back at | Must be true |
|---|---|---|
| Kai | step 1 | "I rebirth and lose absolutely none of my TOTAL, rank or rank buffs." |
| Min | step 1 | "Everyone can recognise my rank logo without reading its name." |
| Zay | step 2 | perfect timing beats a similarly strong player with bad timing |
| Thiri | step 2 | all five rhythm taps land on a cheap, laggy phone |
| Aung | step 2 | a billion-pound attempt fails loudly and friends see it |
| Leo | step 3 | the public streak counts real wins, never bots |

Also asked for: no Robux can buy or skip a rank (Zay); after GYM GOD one numbered star counter, +1 per 250 lb, not a pile of stars (Kai); a big announcement at GYM GOD (Min); a satisfying sound on a good tap and a bonk on a fail (Thiri, Aung).

### The ladder (step 1, as built)
| Rank | TOTAL (lb) | Buff | Where it lands |
|---|---|---|---|
| TINY | 0 | none | everyone starts tiny |
| ROOKIE | 250 | +3% gains | the first minutes, once all three lifts are tried |
| GYM RAT | 500 | +5% gains, +3% coins | Growth Spurt 2 |
| HEAVY HITTER | 750 | +8%, +5% | Growth Spurt 6 |
| POWERHOUSE | 1,200 | +10%, +8% | the Starter Gym's top weights |
| JUGGERNAUT | 1,750 | +15%, +10% | the Pro Gym's top weights |
| MASS MONSTER | 2,300 | +20%, +15% | the Powerlifting Gym's top weights |
| GOLIATH | 2,900 | +25%, +20% | the Gem Mine's top weights (Alter 15+) |
| WORLD BREAKER | 3,450 | +35%, +25% | Silver plates on all three lifts |
| GYM GOD | 4,300 | +50%, +40% | Platinum plates on all three lifts |

The most a TOTAL can be today is 4,659 lb (Diamond plates), because weights are still a fixed ladder. MAX OUT (step 2) removes the cap; the ladder then grows upward and the star counter starts.
Names checked against Silver's ladder: none shared (our seventh rank was first BAR BENDER, which is theirs, so it became MASS MONSTER, our own word for the biggest body).

### Emblem style block (for every later emblem)
"Premium ranked-tier emblems for a Roblox gym game, like the rank badges of a top competitive mobile game: chunky stylized 3D-looking metal with thick bevelled rims, polished glossy highlights from a top-left light, deep saturated enamel colour fills, a thick dark outline around each whole emblem so it reads at 32 pixels, a bold simple silhouette, every emblem a clearly different outer shape, straight front view, no perspective tilt. Not flat vector, NOT a photo." No text in the art. Files and the cutter: `GYM ARC/Art/RankEmblems/`. Chat: https://chatgpt.com/c/6b0d75c1-2c04-83ec-ab98-50de2da11838 .

## 5. How to judge it after it ships
- Session length and D7 for players past Alter 15.
- How many players open RANKS, and how many reach each rank per day.
- After step 2: MAX OUT attempts per session, and the share that fail.
