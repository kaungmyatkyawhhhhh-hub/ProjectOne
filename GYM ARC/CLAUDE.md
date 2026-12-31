# GYM ARC: rules for Claude

**Read before you start, nothing more:** the vault's `CLAUDE.md`, this file, the top lines of `Current State.md`, and the note your task names. **Search** the rest when you need it (`grep` in `Decisions.md`, `Doctor checks.md`, `Progress/`); never read those from top to bottom.

## One job, one fresh session (owner, 26 Dec: "Yes, do both")
Every step re-reads the whole conversation, so long sessions cost the most. A session does **one job** from a short brief, saves its work, reports and is finished. A new job gets a new session, not an old one that happens to be free; a small fix to its own work goes back to the old one.
- **Hand over in files, not in chat:** the job's `README.md` (what it does, how to put it in, how to check it, what is open). The next session must be able to work from that alone.
- **At most three at once:** one in Studio, one preparing offline, one checking. Simple work (reading logs, sorting pictures) goes to a cheaper model.
- What is open now, and for whom: `Open now.md`. The coordinator keeps it to one page.

## Who we make it for (owner, 23 Dec)
Mainly **8 to 10** year olds, who come to grind. 10 to 13 is a mix. 13 to 18 want quality more than grinding. Easy and loud on the surface, quality underneath: an 8 year old knows what to do in 2 seconds without reading a sentence. Never corporate. Details: `Progress/2026-12-23 Too corporate - make it fun.md`.

## Saving notes: one command, once per task
`bash "Roblox Playbook/Tools/vault.sh"` with `put "message" files…`, `line "note.md" "one line"`, `get files…`, `show "note.md"`. It saves online and on this PC and handles others saving at the same time. Don't write your own git commands for this.
- Save **once, when the task is done**, with all its files together. Not after every step.
- One task = one dated note in `Progress/`, one page. One line in `Current State.md` only when the game itself changed. A design choice with its reason goes in `Decisions.md`; search there before you change something that already exists.
- Pictures for checking stay in your scratch folder. Only the final pictures of a finished job go in the vault.

## Studio lock (one Studio, many sessions)
Studio is the slowest part of our work: come with everything ready, do it in one hold, and leave.
- Before any Studio action: `vault.sh line "GYM ARC/Founder lock.md" "Holder: <session> | Since: <UTC> | Heartbeat: <UTC> | Status: WORKING | Doing: <one line>"`. Then `show` it: if another session's WORKING line is on top, that session holds the lock. **Only the top line counts.**
- Held by another session and under 90 minutes old: don't touch Studio, do offline work.
- Prepare offline first (code, tests on copies, what to check). Then patch everything, one Play for all checks, save, `Status: DONE`. Never hold the lock while you wait.
- Few, big calls: one script does many things (12 sessions waited 15 hours on 2,576 calls in 36 hours).
- Leave Studio in Edit, saved, without Test* attributes. Never stop another session's or the owner's Play. Only the owner publishes.

## Studio and PC (owner)
- Never open a Studio yourself (7 Dec). Use the open one: `list_roblox_studios`, "GYM ARC (placeId 80031260599632)". Not listed: stop and say so.
- Never take control of the owner's PC (10 Dec). Never join the published game.
- Every fix gets a screenshot-only Play on temporary data before it's called done (19 Dec), with few 0.5-size screenshots. "Compiles" is not a fix.

## How we work (Lauren Tan's method, 19 Dec; source: `Research/2026-12-19 Lauren Tan - agent methods.md`)
1. **Own words first.** One line: the owner's goal and the problem behind it.
2. **Every correction becomes a check.** First a GymArcDoctor check that FAILS on it (`Roblox Playbook/Tools/GymArcDoctor*.luau`, list in `Doctor checks.md`), then fix until it PASSES. A rule in a note is the last resort.
3. **Patterns buffer.** Every mistake caught gets one line: `vault.sh line "GYM ARC/Patterns buffer.md" "- date | session | what went wrong | class"`. A class seen twice becomes a check or a design change.
4. **Question the premise.** Two fixes fail in the same place: write the premise in one sentence and test it before fix 3.
5. **Verifier is not the author.** The author runs the one-button check (`GymArcCheck`, SHORT, skill `verify-gymarc`) once per save. A separate checker and FULL come once, right before a publish, over everything new since the live version. Show screenshots or Doctor output and the version number. Changed scripts: also run ArchCheck; look in `Architecture.md` before writing a helper.
6. **Lessons as principles,** one level above the incident.
7. **Receipt** at the end of every report: `Goal | Check (failed before, passes now) | Verified by (not the author) | Buffer | 3D gate`.
8. **Sound is part of done** (owner, 27 Dec: "sound is a crucial part of games"): rules in the vault's `CLAUDE.md`; list in `Shared.Config.Sounds`, played through `Shared.Audio`; check with `Roblox Playbook/Tools/SoundCheck.luau`.
9. **3D shapes,** effects included: the vault's 3D skill and `Roblox Playbook/Tools/model_gate.py`.
10. **Lean** (owner, 29 Dec: "its taking like 99% of the time"):
   - **Test budget per job** (owner, 29 Dec: tests waste usage): 1 Play, 6 pictures, 15 Studio commands. Used up = save, report what isn't checked, stop. More only if saved data or money could break.
   - **No Play** for words, sizes, colours, places on screen, prices or sound ids: one picture is enough. SHORT once per save round, not per fix; FULL once before a publish.
   - A look: one picture next to the reference before building it. "Like game X" = measure X's sizes and places first.
   - Small wishes go together into one save. Measure only what players notice; studies wait until after a publish.
   - Briefs and reports short: what changed, version, what isn't checked.
   - Never cut: player data, money, plates and EXP counted right, test switches off.

## Map changes
Read `Roblox Playbook/Map placement rules (every game).md` first: layout table, place by code, MapAudit until clean, screenshots from the player's eyes. Boards and signs only with BoardPlacer.
