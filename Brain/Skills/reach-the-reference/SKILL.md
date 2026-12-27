---
name: reach-the-reference
description: Use when something we make must look, sound or feel as good as a reference (a game screen, map spot, lift, effect, sound set, icon, thumbnail, trailer shot, web page, product picture) and one try isn't enough. One loop for every project - a reference card, a baseline that fails, a maker who fixes the biggest gap first, a blind checker, a written shortfall row each time it falls short, the owner decides, and the lesson stays. Also holds our rules for layered real sounds, colour that guides the eye, places that feel alive, and the test without a tutorial.
---
# Reach the reference

Made 27 Dec 2026 at the owner's wish: "one project and one reference to test that workflow and good feedback everytime a output falls short ... a reuseable workflow that improves the quality of every future project."

Use it for ONE piece at a time. Only the owner's yes starts the rest of the set. If one careful try is good enough, skip the loop: it costs usage.

## The loop
| Step | Who | What |
|---|---|---|
| 1. Card | lead | The reference (picture, clip, real recording), the owner's words, 3 to 6 lines that can be checked (shape, light and dark, colour, light, movement, sound), and what must NOT change (handpicked things, approved looks). The lines are facts you can count or measure ("6 lit signs", "road 124, wall 23"), never "nice light". Start from `sheet.md`. |
| 2. Baseline | maker | Capture ours in the same way: same camera, size, quality level and moment; sound at the same loudness. Every card line must fail now, or it isn't a useful line. Note the speed. |
| 3. Make | maker | Prepare offline. Biggest gap first, at most 3 changes a round. Reads all earlier shortfall rows first. Round 1: two cheap versions that differ in the idea, not in a number, outside the game where that shows enough (Blender, a drawing). |
| 4. Machine check | script | Works, and not slower than the baseline. A fail never reaches a judge. Pictures: brightness, contrast, colour of light and shadow inside the middle 80% of 5 or more real photos of that kind of place and hour. (Similarity scores like SSIM fail for photo against game: tested.) The maker may never change the check. |
| 5. Blind judge | fresh agent, not the maker | Old, new and reference without labels, asked twice with the order swapped, plus one pair that is secretly the same. If it "sees" a difference there, throw the verdict away. Pictures: `python "Roblox Playbook/Tools/pair_judge.py" make <folder> <old> <new> --ref <photo> --zoom x,y,w,h`, one page each for two fresh judges, only the printed question, never marks out of ten. Sound: ChatGPT (owner's Chrome) hears whether a sound fits its moment, Gemini is the second opinion; only with a spoken label before each sound, always in both orders; neither hears bad quality, so that is measured. Tool: `Games/CityLegends/tools/sound/blind.py`. |
| 6. Shortfall row | judge writes | `round / card line / reference shows / ours shows / guessed cause / the one change to try / result`. Causes: the maker didn't know it, the tool, the brief, the judge, or not possible in Roblox. Mark guesses as guesses. Never try the same failed thing again unchanged. |
| 7. Owner | owner | One side-by-side picture, a clip, or an A/B switch for sound. Their word ends it and beats every score. Show the finished winner once. Choices on the way (version A or B, which rough idea) are the loop's job: decide and go on. |
| 8. Keep | lead | The winner stays, the loser can be restored. The best round wins, not the last. Only "the maker didn't know it" gives a lesson: a check if a script can see it (it must fail on the old version), else a line below, **on trial** until it has helped with a second, different reference. No help: out. At most five per kind of work. |

**Test the judge first,** once per kind of work: 4 to 6 pairs the owner has already decided, one of them a trap where the brighter or newer one is wrong. Below 5 of 6: another judge or a smaller picture. The owner's word becomes a new test pair. (Night streets, 26 Dec: two judges, 6 of 6 each.)

**Stop** at the owner's yes, when every line is the same or better (then it goes to the owner), or after 3 rounds: show the best one and say what is still short. Two rounds without progress on one line: write down the idea behind it in one sentence and test that idea, or give it to a fresh maker. Slower than the speed limit: stop at once.

**Team:** one lead, one maker, one checker. More specialists (interface, gameplay, code, checking) only for pieces that don't need each other's result, never two on the same files.

## Rounds of ten (logos, icons, thumbnails, key art)
Owner, 24 and 27 Dec: "do the tiktok one too, like the comparison one loop thing". Here the 3-round cap doesn't count.
1. Make 10 really different cheap versions (idea, pose, camera, light), not ten shades of one.
2. Three fresh judges, unlabelled, at real size between the rivals. The last winner stays in every round.
3. Finish only the best one or two, then make 10 new ones from the winner, with the written reasons why the others lost.
4. Stop when a whole round brings nothing better and the winner beats every rival. After 4 rounds still behind a rival: say to which one and why.
For things that cost a lot to make (3D models, maps, sounds in the game) use the normal loop instead.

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

## Icons and thumbnails
Owner, 27 Dec 2026: "U can use those for the making of thumbnails and icons too." Reference = the strongest icon or thumbnail next to which ours will stand. Card lines: what is seen first, the story in one second, brightness against the background, few colours, readable very small (icon 50 px, thumbnail 300 px), clearly not a copy. Judge it between its rivals, not alone. The attention check shows the order in which the eye moves: the first two spots must tell the story (example: the giant's fists, then the kid's face). Three rough ideas, the loop picks one, finish it, then show the owner the finished one with the losers small underneath. Nothing in the picture that isn't in the product.

**Finish (owner, 27 Dec):** a still picture may render for minutes, so here the full film look is possible, unlike in Roblox: Blender Cycles with an HDRI (Blender brings some), one set of materials with roughness and normal maps for everything in the picture, real shadows and reflections, haze behind the people, AgX tone mapping, small bloom, motion blur only on what flies. Many samples instead of temporal anti-aliasing. It must still look like Roblox and read at phone size. Tried blind on 27 Dec (GYM ARC, one idea, 3 judges): the render alone came last of 12, the render plus one ChatGPT pass 6th, ChatGPT from the rough 3rd to 4th. So the render is the guide for pose and hands, not the finish.

## The test without a tutorial (games, shops, any first screen)
Hide every popup, arrow, hint and instruction for a moment. Show the same few pictures to three fresh Sonnet agents, separately, with no hint: what is this, where would you go or press first, what draws your eye, what confuses you, how sure are you? All three must name the intended place on their own; agreeing on a wrong place is a fail. Then change light, paths, landmarks, size and order, and ask three new ones. It's a filter, not proof: real people decide. Put the tutorial back afterwards.

## Top rendering in Roblox (checked 27 Dec 2026, look again before quoting)
Possible: materials with normal and roughness maps, depth in the air, subtle bloom. Partly: light from sky pictures, painted contact shadows, reflections without mirrors, Roblox's own tone mapping. Not possible: temporal anti-aliasing and real motion blur. Shadows can cost several times the picture itself: small and glass parts cast none.

## Lessons
- 28 Dec 2026, Creature TD, whole living map for weak phones (owner: "they want to play on 60 fps"): give the living things a fixed budget (so many may move at once) instead of a share of the map, and let what is at rest cost nothing. The whole map then cost less than the first spot had.
- Same run: measure before you believe the obvious cause. The songs looked like 65 MB of memory; loading them alone added nothing (long sounds are streamed). The 92 short unit sounds were the 27 MB.
- Same run: a rescue that starts at 28 fps doesn't help a goal of 60. Start it just under the goal, and prove it by slowing the game down on purpose.
- 28 Dec 2026, Creature TD, first living spot (lagoon on the Plains): tie a reaction to something that always happens in view. "When the boss comes close" would never have been seen, he dies earlier; his whistle always happens.
- Same run: film it from the player's own camera. Three birds 0.17 s apart were one red blob; about a second apart, wings always moving and little tilt, they read as birds. Measure it: the gap in wing spans as the camera sees it.
- Same run: whatever is stored for "next time" (a whistle, a timer) must be cleared when the thing is switched off.
- 28 Dec 2026, Creature TD, layered sounds for all eight units: the owner chose the new Llanero ("New is better"). Keep what already fits as the main layer and add to it; replace only what is wrong (a cucumber that sounded like water).
- Same run: a limit that is fine alone can silence a full server. Simulate the fullest match and count what nobody hears.
- Same run: a measuring tool can cut its data without an error (8192 values a call). Check the length of what you got.
- 28 Dec 2026, Creature TD, first layered sound (Llanero): measure the real waveform, not the title. Cut only at quiet spots, give all versions the same energy, and make old and new equally loud before anyone compares: the louder one always wins.
- Same run: a signature sound needs a reason (ricochet only off a shield), else it nags at two shots a second. Count that no sound is cut off by its own next use.
- Same run: a fresh checker found an old fault and two checks that could not fail. Take the thing out once and see the check fail.
- 27 Dec 2026, Creature TD, first run of the test without a tutorial: write the right answers down before asking. Besides "where next?", ask how to reach the next goal ("your fighter should get stronger, what do you do?"): the agents found every button in front of them, and only that question showed what was missing.
- Same run: "how sure are you" finds weak spots that a right answer hides (all three right, but 4 of 10 sure).
- Same run: hide hints on the player's screen only, every frame (the game sets them back), wait until everything has loaded, and keep the test tool's own cursor out of the pictures.
- Same run: read the error log of the run too. A live fault was found there, not by the agents.
- 27 Dec, rounds of ten (GYM ARC, icon and thumbnail, 4 rounds each, 3 judges): action (something flies, breaks, smashes) beats a big calm face, and one joke beats two. From 12th to about 3rd of 13, from 9th to 2nd of 10. Compute every place from the judges' lists by program; I counted wrong by eye.
- 27 Dec, a winner can tell the wrong story: a flying fist led narrowly, but a judge read it as a fighting game. Ask what the game is; in a close vote take the picture of something really in the game.
- 27 Dec, many look-alikes of ours on one judge sheet blur together and lose places. Last vote: three of ours at most.
- 27 Dec, owner: "This is the best one by far", about a rough slingshot icon. We made it the new icon and rewrote the notes; the owner: "no i just meant the quality of it , i liked that icons quality". Praise for one picture can mean the idea, the look or the finish: say in one line which one you understood before changing a decision. The finish becomes a card line: compare every final with that picture for quality.
- 27 Dec, rounds of ten, tried once (Creature Tower Defense, icon): 3 judges are only a filter. Four times a "winner" with 3 judges (4.3 to 5.7) fell back to a tie with 5 to 7 more. Call nobody a winner under 10 judges, and give the OLD one the same number on the same day.
- 27 Dec, first ask WHY the ones above you win (one line of reason from each judge). Here it was famous characters we may not use: measure against the rivals you can beat too, next to the full place, never instead of it. When the page test can't separate your own best, show only those side by side in a new order each time.
- 27 Dec, cheap rounds: four rough pictures on one 2x2 sheet, three sheets at once in three chats, one sheet with all characters and names attached. 45 ideas cost 13 images. Finish only the winner, with the faults in the judges' own words.
- 27 Dec, sound judge (tested on six known pairs): pairs given by their times in one long file 3 of 6 right (a dull thud was "a car horn"); ten files at once, it mixed them up; a voice that says "Pair 1. Sound A." in the file: Gemini 4 of 6 (it missed the two identical ones), ChatGPT 5 of 6; both missed the badly recorded copy. Test the judge before trusting it.
- 27 Dec, when several judges name the same fault, believe them and measure better. Four judges called a wall "too blue, too bright"; I had measured one box in its middle (equal) and told the maker the judge was wrong. Measured from top to bottom, the photo fades from 37 to 80, ours was even at 48 to 54. Measure a surface at top, middle and foot, and left and right.
- 27 Dec, a colour is judged by what stands beside it. After the repair the wall had the photo's colour (44,46,75 against 41,46,78) and two judges still said "navy blue": the stand-in tower behind it was warm black, in the photo it is bluish. Give stand-ins the reference's colours too, and hold the last comparison in the real place.
- 27 Dec, thumbnails (GYM ARC, on trial): two judges on 11 mixed pairs (6 the owner had decided, 1 identical) cost about 1 minute and got 6 of 6 and 5 of 6. Keep judge pictures free of our logo, and forbid scripts: one judge compared pixels instead of looking. In arm wrestling both use the RIGHT hand: seen from the side one uses the near arm, the other the far arm; say so in the prompt. A picture tool does not re-pose two locked arms: render the final pose first, then finish it.
- 27 Dec, owner: "If it uses the new workflow, why is it still asksing me?" We asked for A or B although the loop had an answer. Ask only for what is the owner's alone: money, publishing, uploads, a new look for a whole set.
- 26 Dec, sound (measured, both games): a library's name says nothing about loudness. A cricket file was 23 dB quieter than the city file next to it; nobody would have heard it. Measure every file before choosing a volume: `Games/CityLegends/tools/sound/README.md`.
- 26 Dec, tools: a check must be seen failing. A "0 found" had looked at nothing because parts were not loaded: always print how many things were looked at.

## Runs
| Day | Game, piece | Reference | Result |
|---|---|---|---|
| 27 Dec | Creature Tower Defense, icon, four rounds of ten | the 11 icons next to it on the store page | 7.0 live to 5.2 of 12, first or second among games with own characters; four famous-character games stay above; three heroes stay; the owner likes the finish of the round-one slingshot picture best, so finals must reach it |
| 27 Dec | GYM ARC, first run (spawn, sounds) | | waits for Studio |
| 27 Dec | GYM ARC, icon and thumbnail, four rounds each | gym games next to it on the store page | thumbnail 2nd of 10 ("Transform", weak to strong, stays ahead); icon 4, 2, 2 of 13; nothing uploaded, owner decides |
| 26 Dec | Myanmar City, The Central's shop corner at night | owner's photo of 20 Nov | round 1: real depth beat the painted wall, both judges; round 2: a tie (closer in the numbers, but the posters went pale); round 3: colours right, a tie again because of the stand-in tower; kept, last comparison in the game |

Sources and the longer studies: `references/`; where each step of the loop comes from, with the measured evidence: `Roblox Playbook/Research notes/2026-12-26 Research - make, judge, repair, learn.md`.
