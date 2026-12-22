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

## 1. Walking screen: the approved look E, more fun (shown to the owner, waiting for a yes)
Tried and rejected on 23 Dec: a Power Lifters layout ("exact copy of powerlifters"); a barbell menu with a height ruler and a big leaning coach ("its so much worse", "our target audiences wont like that"). **Lesson: start from what the owner already approved and change little.**
Picture: `2026-12-23 Approved look, more fun.jpg`, source `Art/UIKit/gui_22dec/fun/scene_e2.py`.
- **Owner: "Way better but i want like 10 versions and i will choose".** Ten versions: `2026-12-23 Ten versions of the walking screen.jpg`, source `Art/UIKit/gui_22dec/ten/ten.py`. Build only the number he picks.
- Everything stays where look E has it. Only: tiles in full colour; boosts behind a tap; "Next growth"; one goal pill at the top (muscle picture, place, reps); a path of light to a spotlight on the machine; coloured plates.
- One goal at a time, no overlapping labels, boss bubbles within 10 studs only.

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
