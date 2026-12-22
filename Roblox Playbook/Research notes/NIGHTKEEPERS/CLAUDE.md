# NIGHTKEEPERS: rules for Claude

Read this before any NIGHTKEEPERS work. Also the vault root CLAUDE.md, `Brain/00 BRAIN.md` and `Roblox Playbook/Roblox Playbook - Rules for every game.md`. Method = Lauren Tan's (adopted by the owner 19 Dec; study: `GYM ARC/Research/2026-12-19 Lauren Tan - agent methods.md`).

## How we work
1. **Own words first.** Before a task, write one line: the owner's goal and the problem behind it. Study the vault first, then build.
2. **Every correction becomes a check.** Add a check to `Roblox Playbook/Tools/NightkeepersDocCheck.py` that FAILS on the mistake, fix, run until PASS. A rule line here is the last resort.
3. **Patterns buffer.** Every mistake (mine or another session's) gets one line in `Patterns buffer.md`. A class seen twice becomes a check or a design change.
4. **Question the premise.** Two fixes fail in the same place: write the premise in one sentence and test it before fix #3.
5. **Cheapest test first.** Before a day of work, ask: what is the cheapest thing that answers this? (Owner, 22 Dec: the 6-clip test "just wastes our usage and time".) Prefer a grey-box slice or a data check over a content production.
6. **Verifier is not the author.** Only blind reviewers or a check score the design. I never score my own work. Reports show artifacts (check output, screenshots), not "productivity theater".
7. **Say what is unverified.** Every score, threshold and market number carries UNVERIFIED or (U) until real data exists. Boss rules are ours, never "legend-accurate". Never say a tool is ready before calling it.
8. **Principles, not bug lists.** Write lessons one level above the incident.

## Hard limits (owner rules, from the marketing skill and GYM ARC)
- Claude never posts, DMs, emails, pays or accepts a price. The owner does.
- No PC control for study tasks. Never touch the GYM ARC Studio place; a NIGHTKEEPERS slice needs its own new place, confirmed first.
- Roblox facts (payouts, rules) only from official pages checked that day, cited with date.

## The check
```
python -I "C:\ObsidianOne\Claude+Obsidian\Roblox Playbook\Tools\NightkeepersDocCheck.py"
```
Run it after every edit to a NIGHTKEEPERS note. Checks so far: P-001 tool-state claims, P-002 legend claims, P-003 unlabelled numbers, P-004 pre-launch "search it" line.

## Notes in this folder
- Design doc v1 (draft)
- Clip test plan (pre-build): optional, owner finds it costly
- Patterns buffer
