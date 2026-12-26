# Make, judge, repair, learn: what to take from GitHub (26 Dec 2026)

Repository files read directly, papers and the Anthropic post through a summarising tool. Stars from today, dates = last commit on the main branch. Nothing installed or tried.

**Main finding:** nobody has proven the whole loop for game maps, sounds or trailers. Single parts were tested, mostly on text, code and web pages. The weakest part is the lesson: untested rules an agent writes for itself bring nothing, or do harm.

## Worth taking

**1. [microsoft/SkillOpt](https://github.com/microsoft/SkillOpt)**: 20,322 stars, 26 Dec 2026, MIT
- Take: a new lesson is kept only if results are strictly better with it; a tie is a no (`skillopt/evaluation/gate.py`).
- Evidence: in the authors' stress test (weak model, one run), learning without this gate fell from 55% to 3%. With it, nothing was lost (`docs/sleep/RESULTS.md`). [Paper](https://arxiv.org/html/2605.23904): good rule files stayed short, after 1 to 4 accepted changes.
- Leave: the training machine, it needs many scored tasks.

**2. [gepa-ai/gepa](https://github.com/gepa-ai/gepa)**: 8,009 stars, 9 Dec 2026, MIT
- Take: ask first whether a failure can teach anything. Broken tools, impossible tasks and wobbly judges teach nothing. Then put a good result next to the bad one (`docs/docs/blog/posts/2026-12-08-gepa-curator/index.md`).
- Evidence (the authors' own): 82.8% rose to 88.6% with both parts. Naming faults from a fixed list added 2.3 to 9.7 points (`2026-10-06-named-failure-modes/index.md`).
- Leave: the optimiser, it needs hundreds of runs.

**3. [EveryInc/compound-engineering-plugin](https://github.com/EveryInc/compound-engineering-plugin)**: 26,564 stars, 26 Dec 2026, MIT
- Take: store a lesson in the cheapest form that stops the repeat: a check, else a rule, else a note. If it comes back, the note failed, so move it up one form. Widen an old rule instead of adding one (`skills/ce-compound/references/form.md`). Delete notes a check covers (`refresh/worth-audit.md`).
- Evidence: I saw no published results. Leave its many modes.

**4. [ruihanglix/genarena](https://github.com/ruihanglix/genarena)**: 20 stars, 16 Feb 2026, Apache-2.0
- Take: judge two pictures twice with the order swapped; different answers count as a tie (`genarena/battle.py`).
- Evidence: [paper](https://arxiv.org/html/2602.06013): the ranking matched people at 0.86 with pairs and 0.36 with marks (7 models). Offered "tie", judges used it too often, so force a choice.

**5. [zengwei-code/GameUIAgent](https://github.com/zengwei-code/GameUIAgent)**: 7 stars, 15 Mar 2026, MIT. About game screens.
- Take: repair the two weakest points, always return the best round, not the last (`backend/reflection.py`).
- Evidence: [paper](https://arxiv.org/html/2603.14724v1): 93 cases, none ended worse. Weak starts gained 0.96 points, good starts 0.07. No people judged it.
- Leave: its marks. Different judge models hardly agreed (0.02).

**6. [Fugtemypt123/VIGA](https://github.com/Fugtemypt123/VIGA)**: 1,365 stars, 25 Feb 2026, MIT. Rebuilds a photo in Blender.
- Take: the checker looks from several cameras and returns two things, the difference and the next edit (`agents/verifier.py`, `prompts/blenderbench/verifier.py`).
- Evidence: [paper](https://arxiv.org/html/2601.11109v2): 27% better than one try, an older method without memory 12%. No test of each part alone. Maker and checker are one agent: don't copy that.

**7. [obra/superpowers](https://github.com/obra/superpowers)**: 344,068 stars, 12 Dec 2026, MIT
- Take: the second check looks only at the listed faults and at what the repair broke (`skills/subagent-driven-development/re-review-prompt.md`). Before writing a rule, watch a fresh agent fail without it (`skills/writing-skills/SKILL.md`).
- Evidence: small own tests. One report says the expected failure never appeared in 25 tries.

**8. [KkelebekK/claude-whittle](https://github.com/KkelebekK/claude-whittle)**: 0 stars, 8 Dec 2026, MIT; and **[ItsssssJack/design-loop](https://github.com/ItsssssJack/design-loop)**: 38 stars, 18 Nov 2026, no licence, so ideas only
- Take: whittle goes back to the best version after a loss, and the owner's concrete wish beats the judges (`skills/whittle/SKILL.md`). Design-loop turns the reference into 5 to 7 checkable facts, and says which judge is blind before work starts (`SKILL.md`).
- Evidence: none. Leave design-loop's "no fixed round count".

**Published only:**
- [RubSE](https://arxiv.org/html/2608.24138): one chosen fault per round, with a list of handled ones, beat fixing everything at once.
- [SkillsBench](https://arxiv.org/html/2602.12670v1): rules written by people +16 points, rules an agent invents before trying −1. Very long ones hurt.
- [DiffSpot](https://arxiv.org/html/2605.29615): the best model saw only 41% of real screen changes. So measure what you can.
- [Zoom study](https://arxiv.org/abs/2611.26904): many missed details were only too small, so enlarge them (not tested on Claude).
- [Anthropic](https://www.anthropic.com/engineering/harness-design-long-running-apps): separate judge, results flatten, a middle round can be best, and Claude can't hear.

## Popular, not proven for us
- [github/spec-kit](https://github.com/github/spec-kit) (157,063): planning paperwork, like our six-line brief. I read one file.
- [anthropics/skills](https://github.com/anthropics/skills) (212,500): `skill-creator` has a good blind comparer (`agents/comparator.md`), no results seen.
- [karpathy/autoresearch](https://github.com/karpathy/autoresearch) (102,985, no licence): keep or discard by one number, never stop. Looks have none.
- [oh-my-claudecode](https://github.com/Yeachan-Heo/oh-my-claudecode) (41,439): its picture judge gives marks, which the evidence above speaks against.
- [ACE](https://github.com/ace-agent/ace) (1,524): counts how often each lesson helped or harmed. But its code only adds; delete and merge are "TODO" (`playbook_utils.py`), removing doubles is off by default. So the pile grows.
- [Reflexion](https://github.com/noahshinn/reflexion) (3,474, Jan 2025): lessons only for the next try at the same task. [Self-Refine](https://github.com/madaan/self-refine) (859, Oct 2024): the maker judges itself.
- [promptfoo](https://github.com/promptfoo/promptfoo) (28,900): keeps test cases well, but "select best" asks once, no swap (`src/matchers/comparison.ts`).
- Playwright, BackstopJS, pixelmatch: find changes since yesterday, not likeness. Not read further.

## What we already have
- In use: six-line brief, one example first, fresh helper, two rounds, planted faults, `owner_said.py`; swapped pages for icons.
- Proposed tonight, not built: swapped pairs for maps and screens (2.1), complaint becomes a check (2.2), a checker that can't edit (2.4), two tries first (2.5).
- **New here:** testing the judge, a keep-list, remembering failed repairs, sorting the cause, proving a lesson.

## The 8 mechanisms, and why
1. **Freeze the reference, take it apart.** Otherwise the judge invents its own.
2. **Test the judge first.** We plant faults for our checks, not yet for our picture judges.
3. **Blind pair, both orders.** Marks drift.
4. **Fixed fault names.** Then we can count what keeps coming back.
5. **Few repairs per round, failed ones written down.** Fixing everything can break what was good.
6. **Best version wins, not the last.**
7. **Sort the cause before learning.** Not every failure is a missing rule.
8. **Prove the lesson, store it in the cheapest form.** Keeps notes short.

## The workflow
1. Save the exact reference frames. Write down what no judge can check (sound, movement, fun).
2. Write 5 to 7 facts from it that can be counted or measured.
3. Give the judge pairs with a known answer, best from the owner's old verdicts. Wrong answers: don't use that judge.
4. Make two clearly different cheap versions. The maker gets the brief, the facts and at most five lessons.
5. Take our pictures from the same camera and size as the reference, plus enlarged details. Measure the facts first.
6. A fresh judge picks blind, both orders, and fills in the fault sheet.
7. Repair all measured faults and at most two seen ones.
8. Check only those faults and what the repair broke. If the new version loses, go back to the best.
9. Sort each fault that is left, or that the owner finds, by cause.
10. Prove the lesson, store it, save the case.

For work with a reference this replaces step 3 of "Work faster", it is no extra layer. The numbers 5, 7 and 3 are my choice.

## Fault sheet
Top: piece, round, reference frame, our frame, winner in both orders.

One line per fault, seven at most: **where** | **fault name** from the fixed list | **reference has, ours has** | **measured or only seen** | **must or later** | **likely cause** | **direction of the repair** | **how we check again**.

Invented example: "Frame 3, shop | bare wall | photo 6 signs, ours 1 | measured | must | sign kit skipped this street | add the sign row | count is 5 or more."

Bottom: three things that must stay; repairs that failed; what the judge couldn't see. "Looks cheap" without a cause goes back.

## When a lesson becomes a rule
1. **Cause:** maker didn't know, tool broke, brief unclear, judge wrong, or not possible. Only the first can become a lesson.
2. **If a script can see it:** the check must fail on the bad version and pass on the good one. Proven.
3. **If only eyes can see it:** three fresh makers with the lesson and three without make a small piece from a *different* reference. Blind pairs. It must win 3 of 3. Luck does that 1 time in 8, so it stays "on trial" until it helps in the next real project.
4. No win: note it as rejected.
5. Five eye lessons per kind of work at most. A sixth replaces or widens one.

So one project and one reference test the workflow, not the lesson. That needs a second, small reference.

A saved case = our bad and good version, the sheet, a link. Other people's pictures stay out of the public vault.

## When to stop
- **Done:** beats the old version in both orders, no must-fix left, facts measured.
- **Two repair rounds:** keep the best, write down the rest.
- **New version loses, or the same fault returns:** go back, change the idea.
- **Judge changes its mind when swapped:** a tie. Measure, or ask the owner.
- **The owner's word beats every judge.** It also becomes a new test pair for step 3.
- Beating the real photo is not the goal.
