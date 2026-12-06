---
tags: [gymarc, study, runway, posing]
created: 2026-12-07
---
# Posing runway study (7 Dec 2026)

> **Not built (owner, 7 Dec):** "nvm the one rn is good, just make it so that the camera is at the player when it hasnt start (while its in the 30 seconds cooldown)". Kept as a study only; the show, pacing and show camera stay as they are. Only the cooldown camera changed (Decisions 7 Dec).

Owner played the beach GYM ARC RUNWAY: "the camera dont change too. its just like normal camera not in a position. and also the pacing feels slow and i feel like people will leave of boredom".
Method: Owner eye (study first) + Impatient kid simulation. Scripts read: `PosingCompService` (runRunway, lines ~555-1075), `RunwayClient`, `Config.PosingComp.Runway`.

## Our show before (v2874-ish), second by second (1 real player + 3 NPC fillers)
Runway: RunwayStart z 236.6 -> RunwayEnd z 191.8 = **45 studs**, walk speed 11 = 4.1 s each way.

| Time | What happens | What the kid does |
|---|---|---|
| -30 .. 0 | Taps I'M IN: teleported to a wait spot at the back, frozen (no walk, no jump) | **nothing, up to 30 s** (avg ~15 s) |
| 0 - 4 | "THE SHOW BEGINS!" banner | nothing |
| 4 - 15 | Model 1 walks out 4 s, 2 poses x 2.5 s, judges' cards, walks back | votes 1-5 stars once (1 tap) |
| 15 - 26 | Model 2 the same | 1 tap |
| 26 - 37 | Model 3 the same | 1 tap |
| 37 - 48 | **My walk**: 4 s walk, POSE button (3 taps), judges | 3 taps |
| 48 - 57 | Podium, winner poses x3 | result card |
| **total** | **57 s show + ~15 s frozen wait = ~72 s** | **~6 taps in 72 s** |

Camera: since 6 Dec (Decision 5, owner then: "let them move the camera") the normal Custom camera on an invisible focus that follows the walker. So it looks exactly like the normal game camera: no shot, no cut, no hero angle. That's the owner's complaint now. The 6 Dec free camera is replaced by staged shots (the show is now short enough that a held camera is not annoying).

## How top games stage it (from guides + play memory; no exact timers published)
- **Dress To Impress / Fashion Famous** (sources below): theme -> dress -> runway. Each model walks alone, in join order; **everyone sees the same runway camera** (a fixed shot down the runway, not the free camera), the walker has **pose buttons** during the walk, the others rate **1-5 stars** at the bottom while watching. Then a top-3 **podium** with stars. Their runway is the payoff of 5-6 min of dressing, so a long runway is tolerated there. Ours is a side activity between lifts: it must be much shorter.
- Gym League: posing comps are judged, power-ups improve the pose; no public timing detail found.
- What all of them share: (1) a **staged camera**, the same for every viewer; (2) the walker always has **something to press**; (3) watchers **vote** so they're busy; (4) the result is **fast and loud** (podium, stars, confetti).

## Where kids get bored (impatient kid sim, 3 kids, phone)
- **Kid A (8, impatient):** taps I'M IN, is frozen at the back for 20 s looking at a wall -> leaves on second 12. Fix: no frozen wait; you keep training and get pulled in at the start.
- **Kid B (10):** watches 3 NPC models walk 45 studs slowly, 4 s out + 4 s back each, normal camera -> "it's just people walking". Bored by model 2 (s ~20). Fix: faster walks, no walk-back on screen, a new shot every 2-3 s.
- **Kid C (12, competitive):** his own walk is 11 s with 3 taps, then he waits 9 s on the podium with the normal camera. Wants "did I win?" fast. Fix: podium shot straight away, result in ~6 s.
- Dead seconds (nothing new on screen for 3+ s): ~45 of 72.

## The new show (target 30-45 s)
Per model **~7.4 s**: walk out 2.5 s (speed 18) -> 3 pose beats of 1.1 s (pose hit + flash + sound + FOV punch) -> judges hold up cards one by one (0.35 s apart, crowd reaction) -> the model is back at the wait spot during the judges' cut (no walk back on screen) -> next model.

| Time | Shot | What happens |
|---|---|---|
| 0 - 2.5 | crane: high wide over the front, sweeping down to the runway | THE RUNWAY title, models lined up |
| 2.5 - 5 | tracking: in front of the walker, backing away, low | model 1 walks out |
| 5 - 8.3 | hero low angles at the end circle, a cut per beat (left, right, centre push) | 3 pose hits |
| 8.3 - 9.9 | judges' reaction: over the walker's shoulder onto the judges' table | 3 cards up one by one + crowd |
| ... | x 4 models | |
| 32 - 38 | podium: low front, slow push in | winner poses, result card |
| **total** | **~38 s** with 4 models (was ~72 s) | the kid acts on 3 beats of his walk + votes on each other walk |

Player action: on your walk, a ring closes on each pose beat; tap POSE when it closes = PERFECT (counts 1), near = GOOD (0.5), max 3 counts as before. Watchers (other models) vote stars as before.
Rewards and coins: unchanged (same places, same 4 models). The POSE bonus is still max 3 x 0.07; only GOOD taps now count half.
Bleacher watchers: their camera is untouched (owner 7 Nov: no show UI for non-models); they see the pose flashes and judge cards in the world... the cards stay model-only (owner 7 Nov).

## Sources
- [Dress To Impress beginners guide (rblxguide)](https://rblxguide.com/games/dress-to-impress/updates/beginners-guide)
- [How to play Dress to Impress & nail the runway (SteelSeries)](https://steelseries.com/en-ie/blog/how-to-play-dress-to-impress)
- [Fashion Famous guide (earnaldo, treat with caution)](https://earnaldo.com/blog/fashion-famous)
- [Gym League competitions (Pro Game Guides)](https://progameguides.com/roblox/how-to-win-every-competition-in-gym-league/)
