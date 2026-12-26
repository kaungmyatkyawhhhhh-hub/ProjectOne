# Myanmar City: work faster (26 Dec 2026)

Owner, 26 Dec: "I don't think it's efficient yet." Written from the GitHub history by the GYM ARC coordinator, who can't see that PC's conversations or Studio. If something here doesn't match what you see, say so and keep what works.

**Seen from outside:** good results (v2837 live, first drive as tutorial, own icons). But UI, tutorial, crates, road wear, shop signs and several landmarks all went on within 36 hours, and `UI.lua` was changed in 40 separate saves. In GYM ARC the same pattern cost most in three places: very long conversations (every step reads all of it again), testing by single clicks, and one Play per small fix.

## From now on
1. **One job, one fresh session.** A job = one line from [[2026-12-24 Release check]] or the realism list. Brief under a page. At the end: dated note, `safe_push.sh`, report, finished. The next session works from the note, not from the old chat.
2. **At most three at once:** one in Studio, one preparing offline (Blender, scripts, texts), one checking.
3. **Collect, then test.** Put all fixes of a job in, then one Play. Never one Play per fix.
4. **One-button check** ([[2026-12-26 One-button check]]): SHORT after every job, FULL before a publish.
5. **Cheapest test first:** `luau-lsp analyze`, `tools/undeclared.py`, `strings_check.py`, the tests in `tools/`, and only then Studio.
6. **Landmarks: one at a time, with a limit.** Photos, build, one comparison picture to the owner, at most two rounds of repair, next. Order by where players drive, not by how famous the place is.
7. **Players before polish.** The game is live, so look at the real funnel once a day. The step where most players leave comes before the next building.

## First job: the one-button check (done 26 Dec: [[2026-12-26 One-button check]])
Join the tests that exist (`play_kit.luau`, `first_drive_test.luau`, `tools/market/opening/runtest.py`, `repo_vs_studio.luau`) into one script.
- SHORT, at most 3 minutes: errors in the log, all main screens open and close, nothing cut or off the screen (`K.bad`), first drive to the first delivery, one buy with a test id, a save that comes back after a rejoin, store name and test leftovers.
- FULL, at most 12 minutes, before a publish: also low-end mode, Burmese, robbery and police with a stand-in, crates, every script equal to the repo.
- At most 3 tool calls, one table of PASS / FAIL, under 40 lines.
- Proof: plant six faults on purpose; every one must be caught, and a clean run must be all PASS.
- A good example is being finished for GYM ARC: `Roblox Playbook/Tools/GymArcCheck.luau`.

## What was still slow, and what is fixed (26 Dec, evening)
Owner: "Try to make our workflow Quick & useful & efficient too", "Rework all the bad things".

| What cost time | Now |
|---|---|
| Two sessions in one Studio: two lag tests were cut off in the middle within 20 minutes, and I looked again and again if the other session was finished | `sh tools/studio_turn.sh take <name> <minutes> "<what for>"` waits in line and wakes the session when it's its turn. A forgotten turn ends by itself. Tested with six at once: never two inside |
| The lag test was a long script pasted by hand, one place at a time | It is in the check kit: two short calls, four places, phone mode too. How: top of `tools/perf/what_if.luau` |
| Moving scripts into Studio went by uploads and waiting | `python tools/patch_studio.py out.luau src/...` makes one text to run; it refuses if Studio has other text than git |
| Very long chats: every step reads all of it again | One job, one new session. The next job is a card with its whole brief on it |
| Building first, asking "is it fun?" last | A small street version first, five minutes of play by the owner, then finish it or throw it away ([[2026-12-26 Why it feels boring - and the first fix]]) |

## Efficient, quick and ultra high quality (26 Dec, night)
Owner: "Try to make everything efficient, including our workflow & every details of it", "We need to be efficient, quick & ultra high quality."

**Measured, not guessed:** the weekly limit is not what slows us (38% used, a day before it starts again). Studio is: one for everybody, 19 of the PC's 32 GB of memory, 10 minutes for a FULL check. And drive C had 2 GB left.

| What cost time or quality today | Now |
|---|---|
| About 15 things to look at by hand before every save. The live game was once an unfinished save, ten saves had the test store in them | `tools/leave_studio.luau`: one call at the end of every turn. Puts right what it can, says CLEAN or what is wrong. Its first look found three test leftovers |
| A drive over new roads and pictures took me 12 calls, and the first round drove across the roads | `tools/perf/drive_test.luau`: spots in, one line per spot out (bump, tilt, fall, what it hit); `look` for pictures, and it says when the camera is under the ground |
| The check said FAIL because another session's files were half finished | `tools/one_check/unfinished.txt`, one line per script: `2026-12-26 guns-robberies client/HandGames`. Counts for that day only, so a forgotten line fails again |
| The road job left 7 million entries in Studio's memory | `leave_studio` clears them and the undo list. Over 16 GB it says: close and open Studio once |
| One chat for the whole month: 3.8 GB on drive C, every step read 316,000 tokens | It ends with the road job. Every next job has its own session |
| Figma, Descript and Gemini trading (99 tools) are loaded in every session and never used for the game | The owner's switch, asked 26 Dec |

**Quick and high quality are the same rule: say before you start how you will know it is good.** Every brief has five lines: the owner's words, what is there now (with numbers), what "done" looks like (something to measure or a real photo to compare), which files are yours, what you must not touch. At the end somebody who did not build it looks at it: the check, a test script or a fresh helper with only the photo and the picture.

**Order of work with one Studio:** at most three sessions. One has Studio, for 30 minutes at most. The others read, model and write until it is their turn, so that a turn is only: put in, look, check, `leave_studio`, save.

## Only the owner
Two real players (police catches a robber), one cheap real purchase, one real cheap phone. These are open since 24 Dec, and no session can do them.
