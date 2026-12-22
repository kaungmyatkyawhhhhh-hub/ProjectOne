# GYM ARC: rules for Claude Code

Read this before any work on GYM ARC. Also: the vault's root CLAUDE.md and `Roblox Playbook/Roblox Playbook - Rules for every game.md`.

**Handoff (4 Dec 2026):** read `Current State.md` first and rewrite it (short) at the end of every session. Log every design choice with its reason in `Decisions.md` (Decision / Reason / Where / Checked / Don't), and read it before changing something that's already there.

## Who we make it for (owner, 23 Dec 2026)
Mainly **8 to 10** year olds, who come to grind. 10 to 13 is a mix. 13 to 18 want quality more than grinding. So: easy and loud on the surface, quality underneath. An 8 year old knows what to do in 2 seconds without reading a sentence. Never corporate. Details: `Progress/2026-12-23 Too corporate - make it fun.md`.

## Studio lock (6 Dec 2026, one Studio shared by many sessions)
Before ANY Studio action (edit, Play, save) a session writes `GYM ARC/Founder lock.md`: `Holder: <session name> | Since: <UTC> | Status: WORKING | Doing: <one line>`. If another session holds it (Status WORKING, under 90 minutes old), do not touch Studio: wait or do non-Studio work. When done: Studio in Edit, Test* workspace attributes cleared, saved, then set `Status: DONE` and push. Never stop another session's Play. Only the main founder session publishes. Never hold the lock while only waiting (image processing, moderation, another session): save, set DONE ("paused, waiting for X"), and take it again later. Keep each hold short: patch, test, release. Take the lock right after a pull that shows it free, then re-read the pushed lock ~20 s later: if another session's line is on top, it holds the lock (several sessions once wrote it within 2 s of each other).

## Never open your own Studio (owner, 7 Dec 2026: "stop opening ur own roblox studio")
Never launch or open a Roblox Studio yourself (no `open_application "Roblox Studio"`, no new window, no opening a place file). Use only the GYM ARC Studio that is already open, through MCP: `list_roblox_studios`, then pick "GYM ARC (placeId 80031260599632)". If it isn't listed, stop and report it. Take screenshots with `screen_capture`. Pass this rule on to every worker you start.

## No PC control, no testing (owner, 10 Dec 2026)
Never request computer-use control of the owner's PC (it waits on an approval and stalls everything). Never live-join the published game. Since 19 Dec (owner approved): every fix gets a screenshot-only Studio Play on temporary data (no DataStore writes) before it is called done, with failing-then-passing evidence; hold the Founder lock during Play, stop Play after, never stop the owner's own Play, few 0.5-scale screenshots. "Compiles, not Play-tested" is not a fix.

## How we work (Lauren Tan's method, adopted 19 Dec 2026; source: `Research/2026-12-19 Lauren Tan - agent methods.md`)
1. **In your own words first.** Before working on an owner ask, write one line: the owner's goal and the problem behind it, in your words. If you can't, re-read the ask, then decide.
2. **Every correction becomes a check.** When the owner reports a bug, first add a GymArcDoctor check that FAILS on it (`Roblox Playbook/Tools/GymArcDoctor*.luau`, list in `GYM ARC/Doctor checks.md`), then fix until it PASSES. A rule line in a note is the last resort, for judgment calls only.
3. **Patterns buffer.** Every mistake you catch (yours or another session's) gets one line in `GYM ARC/Patterns buffer.md`. The second time a mistake class shows up, it becomes a Doctor check or a design change, not a memory line.
4. **Question the premise.** If two fixes on the same premise fail in the same place, stop: write the premise in one sentence and test it before fix #3.
5. **Verifier ≠ author.** The Doctor or another session checks your fix. Reports show artifacts (screenshots, Doctor output), and say what shipped (version) — no "productivity theater".
6. **Lessons as principles, not bug lists.** When adding to a skill or note, write the rule one level above the incident.
7. **Receipt (owner, 23 Dec: "most of the sessions arent using the Lauren Tan notes too").** Every report and every `DONE` line in the Founder lock ends with: `Goal | Check (failed before, passes now) | Verified by (not the author) | Buffer line | 3D gate`. The coordinator sends back a report without it.
8. **3D.** Any 3D shape, effects included, follows the vault copy of the 3D skill and passes `Roblox Playbook/Tools/model_gate.py`. See the root CLAUDE.md.

## Map placement (owner, 7 Nov 2026; source: [[Map placement rules (every game)]])
Every map change follows the process below: a layout table first, placed by code (PivotTo + CFrame.lookAt, pivots at bottom-centre), MapAudit (`Roblox Playbook/Tools/MapAudit.lua`, in the place as `ServerStorage.Tools.MapAudit`) until clean, then player-eye screenshots.

**Boards and signs are only ever placed with BoardPlacer** (`Roblox Playbook/Tools/BoardPlacer.lua`, in the place as `ServerStorage.Tools.BoardPlacer`). Never move or rotate a board by hand: change its angle in the layout table and call BoardPlacer again.

### The rules
**Ground and rotation**
1. Everything **rests on the ground** (gap 0, max 0.3 studs) unless it's marked `Floating` on purpose.
2. Rotation is **Y only**, snapped to **15°**. Use 0/90/180/270 unless angling toward something. X/Z tilt only with `AllowTilt` (e.g. a board leaned back 10° on purpose).

**Facing**
3. Every sign, board, screen, NPC and shop **faces where the player comes from**:
   - the spawn,
   - the path it sits beside,
   - or its island's spawn (set `FaceTarget`).
   It's never readable only from the back. Text never faces a wall or the void.

**Where things go**
4. Nothing important at **the exact centre** by default. Each zone has a written purpose:
   - interactables line the **edges of paths and plazas**, facing inward;
   - the centre stays open or holds ONE landmark.
5. No two objects **inside each other**. No two objects at the **same spot**.

**Paths**
6. Paths stay **clear**:
   - main paths at least **10 studs** wide, side paths at least **6**;
   - nothing may block the line from spawn to any interactable;
   - headroom at least **8 studs**.
7. Interactables at least **6 studs apart**, so ProximityPrompts don't fight. Max prompt distance 8-10. Each one has a free **4×4 stud standing spot** in front.

**Readability**
8. **One frame only.** If the art already has a frame (our plaque, cards, row plates), the part behind it is a plain, borderless screen, with no extra frame parts or UIStroke. Mark the ImageLabel `HasOwnFrame`.
9. **Readable size:** text height at least view distance ÷ 30 (1 stud tall at 30 studs). Image ratio = part face ratio (no stretching).
10. **Scale to the player:**
    - doors 8-10 high;
    - counters about 3.5 high;
    - boards' centre about 6-8 studs up;
    - big landmarks visible from spawn.
11. **Sight lines:** from the spawn at eye height, the player sees the next goal (a landmark, a board, a glowing path). Nothing tall stands directly in front of the spawn view.

### The process for every map change (Claude Code must follow it)
1. **Plan first:** write a layout table in the Progress note BEFORE placing:
   `zone | object | position (x, z) | ground y | facing target | size | why here`
2. **Place by code** from that table (PivotTo + lookAt), not by dragging.
3. **Run MapAudit.lua.** Fix every line, then run again until it's clean, or a line has an attribute with a written reason.
4. **Look like a player:**
   - screenshots from the spawn at eye height (camera 5 studs up, FOV 70);
   - one from each path entrance;
   - one top-down.
   Check: does everything face me, is anything floating, overlapping or blocking?
5. **Report:** the layout table, the clean audit output, the screenshots.
