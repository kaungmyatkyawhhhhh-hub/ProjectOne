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

## Only the owner
Two real players (police catches a robber), one cheap real purchase, one real cheap phone. These are open since 24 Dec, and no session can do them.
