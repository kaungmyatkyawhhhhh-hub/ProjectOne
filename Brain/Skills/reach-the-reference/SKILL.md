---
name: reach-the-reference
description: Use when something we make must look, sound or feel as good as a reference (a game screen, map spot, lift, effect, sound set, trailer shot, web page, product picture) and one try isn't enough. One loop for every project - a reference card, a baseline that fails, a maker who fixes the biggest gap first, a blind checker, a written shortfall row each time it falls short, the owner decides, and the lesson stays. Also holds our rules for layered real sounds, colour that guides the eye, places that feel alive, and the test without a tutorial.
---
# Reach the reference

Made 27 Dec 2026 at the owner's wish: "one project and one reference to test that workflow and good feedback everytime a output falls short ... a reuseable workflow that improves the quality of every future project."

Use it for ONE piece at a time. Only the owner's yes starts the rest of the set. If one careful try is good enough, skip the loop: it costs usage.

## The loop
| Step | Who | What |
|---|---|---|
| 1. Card | lead | The reference (picture, clip, real recording), the owner's words, 3 to 6 lines that can be checked (shape, light and dark, colour, light, movement, sound), and what must NOT change (handpicked things, approved looks). |
| 2. Baseline | maker | Capture ours in the same way: same camera, size, quality level and moment; sound at the same loudness. Every card line must fail now, or it isn't a useful line. Note the speed. |
| 3. Make | maker | Prepare offline. Biggest gap first, at most 3 changes a round. Reads all earlier shortfall rows first. |
| 4. Machine check | script | Works, and not slower than the baseline. A fail never reaches a judge. The maker may never change the check. |
| 5. Blind judge | fresh agent, not the maker | Old, new and reference without labels, asked twice with the order swapped, plus one pair that is secretly the same. If it "sees" a difference there, throw the verdict away. An AI can't hear: for sound it only compares measurements. |
| 6. Shortfall row | judge writes | `round / card line / reference shows / ours shows / guessed cause / the one change to try / result`. Mark guesses as guesses. Never try the same failed thing again unchanged. |
| 7. Owner | owner | One side-by-side picture, a clip, or an A/B switch for sound. Their word ends it and beats every score. |
| 8. Keep | lead | The winner stays, the loser can be restored. The lesson becomes a check, or a dated line below. |

**Stop** at the owner's yes, when every line is the same or better (then it goes to the owner), or after 3 rounds: show the best one and say what is still short. Two rounds without progress on one line: write down the idea behind it in one sentence and test that idea, or give it to a fresh maker. Slower than the speed limit: stop at once.

**Team:** one lead, one maker, one checker. More specialists (interface, gameplay, code, checking) only for pieces that don't need each other's result, never two on the same files.

## Sound: seven layers of real recordings
- **Start of the action (3):** a sharp snap, a body that fits the theme, a low thump.
- **The hit (4):** a big impact, a texture, a spray, and one signature sound of the theme (fire crackles, ice crunches, slime splats, iron rings).
- What repeats fast is short and gets 2 or 3 light layers; all 7 are for heavy moments. Cap how many play at once.
- Every hit, footstep and pickup: random speed 0.92 to 1.08, 3 to 5 clips, never the same one twice in a row. Voices, music and signature jingles stay fixed.
- A real thing gets its real recording. Never made by code or AI. Never replace a sound the owner picked.
- Roblox: Pro Sound Effects by ID, only IDs a search returned. More: skill `roblox-game-sounds`.

## Colour that guides the eye
Studied from Pixar's colour scripts and game sources; the numbers are our own.
1. One thing to see first on every screen, and it's what the person should do next.
2. It differs clearly from what's around it in brightness or in strength of colour.
3. While walking or browsing, strong colour covers at most about a tenth of the screen.
4. One colour, one meaning; never colour alone (shape or text changes too).
5. For a big moment, quiet the rest, then let the colour burst.
6. Light shows the way: the goal is the brightest middle-sized patch ahead.
7. One pulsing thing and one marker at a time.
8. Text contrast 4.5:1, icons and big text 3:1.

Check: `python scripts/attention_check.py shot.png --box x0,y0,x1,y1` (Pillow, numpy). It is a warning, not a judge: right on 5 of 7 pictures, too strict with small buttons and text.

## Places that feel alive (games)
List what already moves first. Do the spots where players stand most. At least half of the details answer the player. Sound only when someone really does something. Walkways stay clear, one reaction at a time with a pause between. On the player's own screen only, one shared loop, only nearby, off on weak phones. Measure before and after, then a real phone.

## The test without a tutorial (games, shops, any first screen)
Hide every popup, arrow, hint and instruction for a moment. Show the same few pictures to three fresh Sonnet agents, separately, with no hint: what is this, where would you go or press first, what draws your eye, what confuses you, how sure are you? All three must name the intended place on their own; agreeing on a wrong place is a fail. Then change light, paths, landmarks, size and order, and ask three new ones. It's a filter, not proof: real people decide. Put the tutorial back afterwards.

## Top rendering in Roblox (checked 27 Dec 2026, look again before quoting)
Possible: materials with normal and roughness maps, depth in the air, subtle bloom. Partly: light from sky pictures, painted contact shadows, reflections without mirrors, Roblox's own tone mapping. Not possible: temporal anti-aliasing and real motion blur. Shadows can cost several times the picture itself: small and glass parts cast none.

## Lessons
- (none yet: the first test run is GYM ARC, 27 Dec 2026)

Sources and the longer studies: `references/`.
