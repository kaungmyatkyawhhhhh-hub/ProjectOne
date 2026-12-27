# Myanmar City: how we work (26 Dec 2026)

Owner, 26 Dec: "We need to be efficient, quick & ultra high quality." "Study on everything on how to make our workflow the best. Then implement those into ours." "Also remember that sound is a crucial part of games too."

This page was rewritten after a study (13 helpers read how top Roblox teams, small teams, Roblox's new tools and our own month went; three critics threw out most of the ideas). The older text, with what was slow before: `git show 1e3958474:"City Legends/2026-12-26 Work faster.md"`.

## A job, from start to end
1. **Start:** `python tools/start.py <what the job is about>`. It says what is live, who has Studio, which scripts and notes belong to the subject and what the owner said about it before. Then read only those.
2. **Brief, six lines:** the owner's words | what is there now, with numbers | what done looks like (something to measure, or a photo to compare) | **what the player hears** | your files | what you must not touch.
3. **One example first.** One mini-game, one screen, one house. Look at it next to the photo or the best finished one, let somebody who did not build it say which is plainer and why. Only then make the others. (The robberies were all drawn flat before the owner saw one: "i dont think all robberies should be in 2d".)
4. **Offline tests while you wait** for Studio: `python tools/one_check/city_check.py offline`.
5. **Studio turn, 30 minutes at most:** put everything in with `patch_studio.py`, look, one Play, the one-button check, `leave_studio`, save. Never one Play per small fix.
6. **End:** dated note, `safe_push.sh`, report, finished. The next job is a new session.

## Quality
- Decide before you start how you will know it is good. "Looks fine to me" from the builder does not count: a check, a test, or a fresh helper with only the photo and the picture.
- At most two rounds of repair. Then write down what is left and go on.
- **What the owner finds himself may never come back:** after each correction, put one line in a check (`leave_studio`, `world_check.py`, the one-button check), not only in a note.
- A FAIL is repaired or the check is repaired. A FAIL that is "explained" every time hides the real one.
- **Fun first.** A small street version, five minutes of play, then finish it or throw it out. Test alone, without a second player.
- **Sound with the first version, never after it.** Start, good, miss, win, lose, danger: each its own sound. Plan and tools: [[2026-12-26 Sound - the plan]].

## One Studio, at most three sessions
One session is in Studio. The others read, model and write until it is their turn. Inside one session, use many helpers for parts with their own files; Studio, shared files and git stay with the main session.

## The tools
| When | Command |
|---|---|
| Start of a job | `python tools/start.py <words>`, `python tools/owner_said.py <words>` |
| Waiting for Studio | `sh tools/studio_turn.sh take <name> <minutes> "<what for>"`, in the background |
| Text, prices, names, sounds, without Studio | `python tools/one_check/city_check.py offline` |
| Scripts into Studio | `python tools/patch_studio.py out.luau src/...` finds the version Studio has by itself |
| After every job, before every publish | [[2026-12-26 One-button check]]: SHORT, FULL |
| After a road or map job | `python tools/world_check.py` |
| Test drive with pictures | `tools/perf/drive_test.luau` |
| End of a turn | `tools/leave_studio.luau`, timeout 300: must say CLEAN |
| Is this saved version good? | `python tools/cloud_check.py <version>`, without Studio |
| It must match a photo | skill `reach-the-reference`, pages for the judges: `Roblox Playbook/Tools/pair_judge.py` |
| Heavy job (Blender, big Python) | `sh tools/swarm/slot.sh <command>`: four at a time, first come, first served; `… slot.sh show` says who waits |
| Before any picture goes to Roblox | `python tools/upload_check.py <files>`, then look at it at full size |
| A photo's colour as car paint | `python tools/cars/paint_light.py <r g b>` ([[2026-12-28 Car paints and the game's light]]) |
| Save the work | `sh tools/safe_push.sh` |

## What costs the most time, measured on 26 Dec
- **Starting and stopping a Play: about 1 minute each time**, 44 times that day. So: collect, then test.
- **One Studio for everybody.** Three sessions waited while one kept it clean for the Publish button. So the owner publishes inside a turn, right after the save.
- **Half-finished work going live.** The Publish button sends what is in Studio at that moment. So only a version in `tools/releases.txt` may go live.
- Long chats: every step reads all of it again. One job, one session.
- **A Studio that has been open all day** (27 Dec): 30 GB of memory after 14 hours, 17 GB after a restart, and one Play needed 143 s to start with 0.5 GB free. Ask the owner for a restart at a handover, when everything is saved and the cloud check says GOOD. Close other big programs, not Studio, when less than 3 GB is free.

## Many helpers at once, learned on 28 Dec
- **The builder never judges.** 58 cars came back as "better"; two fresh judges found 13 good, 42 to do again, and at least seven where a part had become worse. A second round is part of the plan from the start.
- **A judge writes the exact change, not only a score.** Then the second round needs no new study.
- **Two judges disagree? Measure.** Both had a different idea about the wrong colours; one small measurement over 31 cars gave the true curve.
- **One wrong shared part is wrong everywhere.** The steering wheel arms in the cabin kit were inside out in every inside made from it. So a fault in one car goes into the kit's own check first, then the cars are built again.
- **A check can pass for the wrong reason.** The 3D gate accepted another model's pictures and old pictures. Try every check once with something that must fail.
- **More helpers than places make nothing faster.** Four places, more than ten waiting: then start work that needs no computer time (lists, scripts, notes), not another build.
- One file, one owner: two helpers never write the same list. What crosses over goes through the lead.
- **28 Dec, ask the saved place instead of Studio:** `python Games/CityLegends/tools/rbxl_read.py <file.rbxl> <Class> <Property> [text in the path]` reads names, sizes, places, mesh ids and settings of all 130,700 meshes in about ten seconds. First use: are all car paints drawn from both sides (yes), do our part lists still match the game (yes, but for 24 parts on six cars that are known). Checks on our own copies can show faults the game doesn't have: before calling something broken, look at the game's own picture or at the saved place.

## Studied and not done
A second place for building, live switches and Roblox's test servers in the cloud: good, but not before there are players. More checkers, scores and lists: they add steps and catch little.

## Only the owner
Two real players (police catches a robber), one cheap real purchase, one real cheap phone. Open since 24 Dec, no session can do them.
