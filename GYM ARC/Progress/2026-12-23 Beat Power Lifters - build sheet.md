# Beat Power Lifters: build sheet

Owner, 23 Dec: "we need to make it like powerlifters", then **"we need to be better than them, not match the level"**.

## Blind test 1 (our painted picture against their real screenshot, one judge each, sides swapped)
| Judge plays | Picks | Sure |
|---|---|---|
| 8 year old | ours | 78 |
| 15 year old | ours | 65 |

**Theirs is better at:** one clear order, open floor, calm screen, believable room, starting small so there is a journey.
**Ours looked cheap or confusing:** Ned pressed against the camera; labels on top of each other; coach + growth box + insult + signs + arrow all at once; "Go lift that bar" (which bar?), "0/3" of what; giant arrow like a free model.
**Both want what neither has:** one lift that looks insanely heavy.

## 1. Walking screen: "Three giants" (decided by the panel, 23 Dec)
Owner: "run a simulation of like 1M of the target audiences and decide which of the 10 is the best", compare with the rivals, repeat until ours is best, "Be honest and never be biased", "mega swarm it". This replaces "build only the number he picks".
Picture: `2026-12-23 Swarm winner beside the real game.jpg` (left). Source `Art/UIKit/gui_22dec/round3/r3.py`, version 3.

| Test | Judges | Ours picked first, all | Ours first, ages 8-10 | Best rival, ages 8-10 |
|---|---|---|---|---|
| Round 2, Cartoon drawing | 8 | see `ten/round2_result.txt` | 1 of 4 | Gym League 3 of 4 (loss) |
| Round 3, Three giants drawing against 4 rivals | 60 | 55 (92%) | 89% | Power Lifters 8% (win) |
| Real screenshot v4700 against 4 rivals | 30 | 13 (43%) | 33% (6 of 18) | Gym League 39% (7 of 18, narrow loss) |

**Read it honestly:** the judges are AI playing kids, not kids. The 1M simulated kids only spread those votes over the ages. The winner is a drawing; the rivals are real screenshots. v4700 is from before the lighting fix (v4719), the look E kit and the newest bodies, so the current build has not been tested.

**Build (gui-modern), behind the switch:**
- HUD of version 3: full-colour tiles Shop, Body, Auras, Gifts, More down the left; coins; one goal pill at the top (muscle picture, place, reps); "Next growth" card; a path of light to the machine.
- Fix what the judges disliked in the winner: labels too close together (names never touch each other or the HUD), small text on phones, too much along the top. From the real shot: tiles covering the WEIGHTS sign, the red outline round the player, the UNTRAINED ring lying over the hall sign.

**Owner on the three skins in the drawing, 23 Dec: "These skins look absolutely horrifying".** The skin look is rejected; `people.py` is not a reference. The 60-judge win leaned on these figures, so it no longer counts as proof: the screen is judged again with skins the owner likes. The HUD part stays. Redo: a normal friendly face, muscles that still read, detail in a few places with calm areas between, a real material with little glow, normal gym clothes. One picture, the owner's yes first, then the displays.

**Redone skins approved, 23 Dec:** owner "Yes, use them" on `2026-12-23 Three skins redo for the owner.jpg` (person first; only arms and lower legs change). They go in with the finished new bodies, after the Christmas publish. Hands and feet become one plain matching tone in the game.

**Left buttons:** style A (dark glass, 3D icon), `2026-12-23 Walking screen buttons, now and three styles.jpg`. Coordinator's choice so work can go on, the owner has not picked yet; keep B and C easy to swap in.

**Something to chase (vfx-lead):** three display figures near the entrance wearing real skins (Inferno, Frostbite, Black Marble), each with a sign: skin name and how to get it. They are clearly displays: no made-up player names, no fake players. The figure must be the same skin the player gets.

**Not decided:** most judges playing a kid who dislikes dark places chose a brighter rival. The owner chose the 15 Dec lighting, so nobody changes it without his yes.

**Re-test before it goes on:** a real screenshot of the current build, 60 judges (`round3/kid_panel.js`, `swarm.py`). Pass: first overall and the most first picks among ages 8-10.

## 2. The insane lift (lifting): our "whoa"
On a new record or a PR attempt, about 3 seconds, can be skipped after 1:
1. **Grind:** the bar bends, plates rattle, arms shake, the camera creeps in, sound drops to breathing and creaking steel.
2. **Lockout:** a boom, floor cracks, dust ring, camera kick, the trained muscles visibly swell.
3. **People:** the nearest NPCs stop, turn and cheer; players near you see it too.
4. Big words: the weight and NEW RECORD. Nothing else on screen.
Bigger records, bigger moment. First one within the first ten minutes. Reduce Motion: no shake. Cheap version for the lowest graphics. Parts that already exist (v4667 effects, swell, floor crack, banner) come first.

## 3. Plates and machines (lifting)
Coloured plates by weight, realistic satin finish, one colour per weight. Muscle picture + percentage at the machine you stand at, only that one.

## Gate: we ship it only when it wins
Real screenshots of ours against theirs, `Art/UIKit/gui_22dec/fun/duel.py`, new judge every time, sides swapped, age 8 and age 15. **Pass: both pick ours at 75 or more, and the 15 year old says ours looks better made.** Then the owner decides.
Freeze 24 Dec 12:00: what isn't ready stays switched off.
