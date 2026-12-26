---
name: reference-loop
description: Use for any piece the owner judges by eye or ear next to something real or something better (a building, street, car, screen, icon, sound, trailer shot). One piece, one reference, cheap versions, a blind judge who picks between two, written faults, at most two repair rounds, and a lesson only when it has proven itself. For every game.
---

# Reference loop: make, judge, repair, learn

Owner, 26 Dec 2026: "combine the best methods into a custom workflow then one project and one reference to test that workflow and good feedback everytime a output falls short ... a reuseable workflow that improves the quality of every future project."

Where each step comes from, with the evidence: `Roblox Playbook/Research notes/2026-12-26 Research - make, judge, repair, learn.md`.

## Before you start (5 minutes)
- **One piece**, small enough to finish today. **One reference**, saved as a file: the exact photo, frame or recording. "Like Jailbreak" is no reference.
- Open a sheet: copy `sheet.md` (next to this file) to the game's notes as `YYYY-MM-DD Loop - <piece>.md`. Everything below is written there, not in the chat.
- Say which judge is blind for this: no judge here hears, feels a drive or has fun. For those: measure, then ask the owner.

## The ten steps
1. **Facts.** Write 5 to 7 facts from the reference that can be counted or measured (how many signs, how bright the road against the wall, how wide the band against the door). Not "nice light".
2. **Must stay.** Three things of today's version that are good. They are checked at the end.
3. **Test the judge** once per kind of work: 4 to 6 pairs the owner has already decided, one of them a trap (the brighter or newer one is wrong). Below 5 of 6: use another judge or a smaller picture.
4. **Two cheap versions** that differ in the idea, not in a number. Where the look can be shown without the game (Blender, a drawing), do it there: it costs no Studio time.
5. **Same picture.** Same camera, lens, hour and size as the reference. Facts first: a measured miss is repaired before any judge looks.
6. **Blind pair.** `python "Roblox Playbook/Tools/pair_judge.py" make <folder> <old> <new> --ref <reference> --zoom x,y,w,h`. Two fresh helpers, one page each, sides swapped, only the picture and the printed question. Never marks out of ten.
7. **Fault sheet.** The judge names at most seven: where | what | the reference has, ours has | must or later. "Looks cheap" goes back: which thing?
8. **Repair** every measured miss and the two worst seen ones, nothing else. A repair that failed is written down, so nobody tries it again.
9. **Again from step 5**, second round at most. The best version wins, not the last one: lost pair = back to the better one with another idea.
10. **Learn** (below), then show the owner one picture: reference, before, now.

## When to stop
- New wins both orders, no must-fault left, facts met: done.
- Two rounds done: keep the best, write the rest down as "later".
- The two judges disagree: a tie. Measure it, or ask the owner.
- The owner's word beats every judge, and becomes a new test pair for step 3.

## Learn: from a fault to a rule
1. Ask for the cause: the maker didn't know it | the tool broke | the brief was unclear | the judge was wrong | not possible in Roblox. Only the first is a lesson.
2. Can a script see it? Then make it a line in a check. The check must fail on the bad version and pass on the good one.
3. Only eyes can see it? It goes on trial in the list below. It becomes a rule when it has helped with a second, different reference. No help: out.
4. A rule that a check covers is deleted here. At most five rules per kind of work; a sixth replaces one.

## Lessons
| Kind | Lesson | State |
|---|---|---|

## Runs
| Day | Game, piece | Reference | Result |
|---|---|---|---|
