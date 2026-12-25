---
tags: [gymarc, onboarding, design]
status: owner said yes on 26 Dec ("Yes, build it"); parts are built offline, nothing in the game. How they fit: Patches/2026-12-26 first minute (onboarding)/README.md
---
# Your first minute: play first, read nothing

Owner: "interactive and fun instead of relying on boring instructions ... Teach players through actual gameplay." Goal in my words: a child who can't read English lifts at once, feels strong within seconds, and has grown and beaten someone within a minute. Not in the Christmas version. Picture (10 phone frames): `first_minute/first_minute.jpg` in the shared notes folder (bodies in it, so not in this vault).

## What is wrong today
1. **The bench can never fill the first bar.** Growth Spurt 1 needs chest AND legs, so the bench stops at 50% and the child must leave, find the squat rack and lift there. In the live game the message for that never shows: 995 players got to 50%, 75 to 75%, 54 grew. That is the 4%. The Christmas version shows the message, so it should do better already.
2. **Too much at once.** After PLAY: 3 menu buttons, coins, EXP, a line of text, TRAIN twice. On the bench: weight, counter, stamina, Auto, fire %, STOP, CHANGE.
3. **A lesson before the fun.** After 5 reps: "Heavier plates ready. Tap CHANGE weight", then "Tap 10 LB", then LIFT, then STOP.
4. **"Ready" is whispered.** On the machine nothing says the bar is full; off it, a small card.
5. **The growth is tiny.** 5'0" becomes 5'0.7", with three lines of small text under it.
6. **Then two walks:** to the shop, then to Ned.

## Second by second
Now = my own run (v4912, phone, I knew the way, so a child is slower). New = target, not measured.

| Now | s | New | s | Verdict on today's step |
|---|---|---|---|---|
| Stand in the gym, read, tap TRAIN | 0-10 | You lie at the loaded bar, one big LIFT | 0-3 | gone |
| First reps | from 10 | First rep, the big moment | 4 | keep, make it huge |
| Read, CHANGE, 10 LB, LIFT, STOP | 26-55 | Plates slam on by themselves at rep 4 and 7 | 8, 13 | later (after the shop) |
| Go to the squat rack, 10 reps | 55-98 | 10th rep: the bar is full | 20 | later (Growth Spurt 2) |
| Find the small card, tap it, grow | 98 on | You grow on the spot, before and now side by side | 20-30 | keep, much bigger |
| Walk to the shop, buy | after | Ned laughs, you out-lift him from your bench | 30-50 | swap: Ned first, shop second |
| Walk to Ned, beat him | after | Coins fly in, the SHOP button pops up, buy one thing | 50-75 | keep |
| BODY, MORE, boosts, stamina, Auto, EXP | from second 1 | each when first needed | later | later |

## The first rep (the moment to remember)
Tap: the body answers in the same instant. The bar sinks, shakes halfway, a short held breath, then shoots up: clank, deep hit, small camera push, coins jump off the bar, a big 1, and the lifter next to you shouts "ONE!". About 1.2 s, can't fail. Every next rep is a bit faster (down to about 0.6 s), a tone higher and louder. From rep 3 the button glows green at the best moment: tap then = bigger hit. Never explained, never punished.

## The first bar
**10 reps fill it, on any machine.** Count reps, not EXP: always 10, whatever weight, boost or genes. A child who walks off and uses the pull-up bar still grows. Only Growth Spurt 1 changes; the goals of 2 to 25 stay. To check in the server code first: that chest and legs start at zero after a growth, so number 2 doesn't get longer.

## What must be true first
- **A growth you can see.** Frame 6 is a sketch. Size 1 has to look clearly bigger than size 0, or a 30 s "pumped" look on top. Bodies decides, with the owner's eye.
- **No fake prize.** Coins are only shown when they are yours. New players already own 1,000; the counter first appears at Ned's win and counts up to the real number.
- **Honest price:** the POWER BAR costs 600 coins, never Robux. No Robux offer in the first minute.

## When each button comes
SHOP after Ned. CHANGE weight on the first bench after the shop (new bar, new plates). BODY and the grow bar at the second muscle. ITEMS with the first item. MORE after Growth Spurt 2. Each pops up big, moves to its place and is used at once. It builds on the calm screen menus is making now.

## Words
On screen only LIFT!, numbers and pictures; YOU WIN! as decoration. "ONE!" and Ned's laugh are heard, not read.
A fresh Claude looked at the ten frames without the plan, as a child who can't read (stills, not a test with children). Clear: the button, the coins, the growth. Lost: Ned, the fight bar, the shop. So:
- **Ned acts it out:** he points at your thin arms and laughs, lifts on the bench beside you, and slumps when he loses.
- **Faces, not names,** on the fight bar, his side green like his shirt.
- **LIFT never moves** and stays while you lift. When a scene changes, taps are ignored for a moment.
- **Coins fly into the counter,** then an arrow to one thing with its picture and price.

## If something goes wrong
| Case | What happens |
|---|---|
| Walks away | Always free to go. An arrow and LIFT lead back, reps are kept, any machine counts |
| Leaves the game | Comes back at the same rep, or at Ned if already grown |
| Dies, respawns | Back at the bench, reps kept |
| Slow phone | PLAY waits until bench, bar and body are there (5 s at most). The rep answers on the phone at once, the server checks it behind |
| Taps very fast | One tap is kept for the next rep, so the bar never waits; no scene gets skipped by accident |
| Bench taken | The next free bench; if none is free, an NPC gets up |
| PC | Click, E or Space lifts. Today Space gets off the machine, a child would lose the bench |
| Reduce motion | No shake, no camera push |
| Old save that never grew | 10 reps already done: GROW is ready at once. All others never see any of this |
| Daily gift, Favorite window, offers | Wait until after the shop |

One switch, with a share: 0, 50 or 100% of new players.

## Who builds what
| Session | Part |
|---|---|
| lifting | rep feel, speed-up, plates by themselves, tap answer, camera, Ned's lift-off from the next bench |
| auras | burst and coins of the first rep, the growth effect |
| bodies | a first growth you can see, pumped arms |
| menus | LIFT, GROW and button pops, from the existing kit |
| money | 10-rep bar on the server, coin counter, funnel |
| onboarding (me) | order of the steps, saves, edge cases, switch |

Order: 10-rep bar and visible growth, then the first rep, then Ned at the bench, then the buttons. Each one helps on its own.

## How we know it works
- First the Christmas version runs a few days. **Compare with that, not with today's 4%**: that number is mostly the missing message, and in early December 42 to 64% reached Growth Spurt 1.
- Then half of the new players get the new start and half the old one, in the same days. Compared: first rep, 10 reps, Growth Spurt 1, Ned, shop, still playing after 5 minutes.
- Needed before: the funnel must count right (steps 7 to 11 don't exist any more, and "bar full" came only together with the growth).
