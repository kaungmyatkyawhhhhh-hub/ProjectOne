# Lauren Tan ("poteto") — full study, and what GYM ARC takes from it

Owner asks (19 Dec): "study from SpaceX AI Engineer, Lauren Tan", then "Swarm 15 Haiku 5.5 agents… do not lack any information or details."
Done with 15 Haiku agents, one slice each. They read about 150 pages: her talk summaries, the whole pstack plugin (README, poteto-mode, worker.md, 22 playbooks, 24 principles, the skills), the noodle scheduler source, her blog, her GitHub repos, interviews and news.
Labels: **[V]** her own words or her own repo/site · **[S]** secondhand write-up · **[U]** unverified rumor.

---

## 1. Who she is
- **[V] Role:** Principal Engineer on Grok Bot at SpaceX Super Intelligence (written SpaceXAI / SpaceXSI / xAI), Aug 2026 to now. Also on the React Compiler core team. GitHub @poteto, site poteto.fyi.
- **[S] Career:**
  - Cursor, Member of Technical Staff, Mar–Aug 2026.
  - Meta 2020–26: React Compiler, React Server Components prototyping, Relay, one year as engineering manager.
  - Netflix 2016–20: lead, then manager.
  - Earlier: DockYard, startups. Grew up in Singapore, finance degree, self-taught web design.
- **[V] Public work:**
  - pstack: a Cursor plugin of about 60 skills, 22 playbooks and 24 principles; Claude Code supported.
  - noodle: a Go agent scheduler.
  - how: a skill that explains architecture.
  - brainmaxxing: a markdown/Obsidian memory for Claude Code.
  - verification-skill-example.
  - hiring-without-whiteboards: 54k stars.
- **Talks:**
  - "All Code Is Slop (Except Mine)", AI Engineer CODE, Nov 2026: https://www.youtube.com/watch?v=O_zcc6Xl12g
  - "Forget About Memo", React Conf 2024.
  - Maven lesson "How Cursor turned AI agents into better engineers", Aug 2026.
  - Latent Space interview, 4 Dec 2026.

## 2. Her output numbers (all self-reported; none audited)
- **Personal PRs:** about 1,000 a month (mid-2026) → 2,000 (Aug, LinkedIn) → 2,500 (Sep) → about 3,000 (Nov talk). She says "PR count was never a goal."
- **Grok Bot team (Nov talk):** about 11,000 PRs in a month, under 20% of them new features. Revert rate about 0.5%. About 227 contributors in October. A stable release about once a day. Startup, typing and chat switching got faster.
- **Ramp-up:** about 6 months of setting up the environment before that pace.
- **Review load:** she reviewed about 3 PRs at a time in 2024; about 300 in 2026. "I almost never look at code anymore" [S].
- **Tokens:** most of her token use goes to verification, not code generation.
- **[U] Rumors:** "37 agents built a game in 6 days, $1.6M deal" and "$2.7M bonus" come from one X post only, with no corroboration. Treat as false. The real xQc story: on 11 Dec she posted a clip of xQc prompting agents for his Roblox prototype "Rot Run", calling him a "generational prompter" (10–12M views). On 13 Dec she joined his stream by voice with an OpenAI engineer and coached him.

## 3. The core idea: where trust comes from
**[V] Thesis:** the engineer's job is to keep or raise code quality while greatly increasing output. Trust in agents comes from investing in their environment, not from blind trust.

**[V/S] The inverse trust pyramid** (put the most effort at the top of this list):
1. Codebase design and architecture: make the wrong thing impossible to write.
2. Deterministic checks: lint rules, types, compiler, tests, CI.
3. Verification: runtime (drive the real app) and formal (TLA+, Lean, property tests).
4. Prose rules: AGENTS.md, rules, skills. Only for judgment calls.
5. Human review: the tip, for finding what's missing. Each finding then moves into the higher layers.

**[V] Rules she lives by:**
- "Whenever you're correcting your agent, think about how you can make that a deterministic check."
- "Turn a repeated correction into a check the agent can run." A review comment repeated twice becomes a lint rule, a CI failure or a removed pattern.
- **Agents copy the examples a codebase sets,** workarounds and tech debt included; the codebase is a garden, and bad patterns spread like weeds. So after a new lint rule, clean up the old examples too.
- "Unstructured text in your codebase is a liability." She banned about 99% of code comments in Grok Bot: they rot, nobody reads them, and agents use them to justify shortcuts. Lint errors with helpful messages point the agent to the root cause instead.
- "If the inner coding loop is producing slop, automating it only produces more slop." Order: (1) fix the codebase and add lints, (2) make verification strong, (3) only then automate and scale.
- "The single most important skill that should be in your toolkit is verification." "For scale, you cannot be tasting every single dish that comes out of your kitchen."
- "Make the easy thing the right thing."

**[V/S] Case studies:**
- **Dune:** Grok Bot's Electron framework. Main-process and renderer code live in separate top-level folders, and a dependency check rejects imports across them. Each feature sits in one folder. useEffect is banned in product code ("anything that requires nuance to use well often leads to slop"). Frame budget 16 ms.
- **Cursor timers:** agents patched a VS Code/React mismatch with setTimeout and requestAnimationFrame, plus comments justifying each one. Others copied the pattern, which caused GC lag and jank. The fix was lint rules.
- **Flame graphs:** agents misread flame graphs from screenshots until they were given real profiling tools.
- **Benny bot:** a bug report boots a cloud desktop, reproduces the bug with control skills, and checks whether main already fixed it.
- **Release fuzzing:** on each release a project fuzzes the app like a user, opens fix PRs and auto-merges them.

**[V] Her trust ladder:**
- L1: verification for one agent, with no AGENTS.md and no plugin pile.
- L2: intent before code (the agent restates the goal).
- L3: every correction goes into the environment.
- L4: parallel cloud agents and overnight loops.
- L5: outer-loop bots (Slack, feedback, issues). She started by watching 1–5 chats, and warns that hundreds of agents before trust only makes "a pile of garbage pull requests".

## 4. pstack: her method as files
- **Entry:** `/poteto-mode` matches the task to one of 22 playbooks, copies its steps into the todo list and routes to skills. Subagents first read `worker.md`.
- **Non-negotiables:**
  - The first message restates the goal and "the smallest change that meets it".
  - Name the data shape first.
  - Prototype a fork instead of asking.
  - Every measured number goes through benchmark-checklist.
  - "Never hand the human a check you could run."
  - Each reply names the principles that changed a decision.
- **Autonomy:**
  - Just do reversible work.
  - Always pause for force-push, deploys, deleting data, and messages to outsiders.
  - "Going to bed / run until done" means keep going.
  - "No is an acceptable answer."
- **worker.md:**
  - The kickoff's bar is the whole bar; add no extra gates.
  - Block only on a failing run or a bug a user would hit.
  - Never ask a person a question; choose, then say what was chosen and why.
- **Subagents:**
  - Fresh subagents for retries.
  - Hand over file pointers, not pasted context.
  - "You own every subagent's work": read the diff and write your own summary.
  - Opus 5.5 xhigh for code and judgment; review panels mix three model families.

### Playbooks (22)
- **Bug fix:** reproduce it yourself on the real surface → binary-search the cause with runtime evidence ("don't guess") → fix the root cause, "every shipped line traces to runtime evidence"; "belt-and-suspenders that 'might help' is a hypothesis, not a fix" → verify on the same surface; "'inconclusive' or wrong-surface is not a pass"; "unit tests show branch behavior, not bug absence" → the failing repro lands before the fix → paste the failing-then-passing output.
- **Feature:** trace → architect (sketch 2 shapes) → a throughput checkpoint (blocking steps, independent workstreams, shared state, the smallest safe split) → delegate with a named data shape → verify on the real surface → small commits.
- **Refactoring:** pin the behaviour first ("type check and lint are not a pin") → subtract before you add → small steps keeping the pin green → prove it's equivalent → revert if the reader load didn't drop.
- **Investigation:** read-only, with a cited answer: Overview / Key concepts / How it works / Where things live / Gotchas.
- **Perf:** a baseline trace, then try the 7 mantras cheapest-first:
  1. Don't do it.
  2. Don't do it again.
  3. Do less.
  4. Do it later.
  5. Do it when nobody's looking.
  6. Do it concurrently.
  7. Do it cheaper.
- **Hillclimb:** one change, one measurement, keep or revert, with a decision.tsv and "never relax the predicate."
- **Runtime forensics / trace forensics:** instrument the live process, don't theorise from source; turn the capture into a queryable form (sqlite) before reading it.
- **Prototype:** a throwaway, alternatives behind one switcher, a screenshot of each.
- **Visual parity:** "No baseline, no parity claim"; never touch the baseline; a nonzero diff is a fail.
- **Eval:** blinded (no "test/eval/judge" words visible to the candidate), a control arm, ≥2 trials, deterministic grading first, then a judge from another vendor that sees only sanitized labels, with A/B order swapped.
- **Autonomous run:**
  - State the exit condition as a checkable predicate.
  - A /loop heartbeat.
  - Make the smallest justified change, verify it, commit it, discard anything that didn't help.
  - Checkpoint every iteration; "a plateau is not a stop."
- **Autopilot-full:**
  - One owner agent per PR, run in parallel.
  - A separate swarm that never wrote the code verifies it live.
  - "Green CI alone never authorizes a merge."
  - A /loop 1h audit probes every agent by its side effects ("status text can hide a stuck child") and replaces stuck agents at once.
  - "Assume the VM dies": push each finished unit and keep a decision trail.
- **Shipping and babysit:**
  - Only a verdict from an agent that didn't write the code counts.
  - Land bottom-up.
  - Babysit never merges or rebases.
- **Session pickup:** "the prior trail is authoritative", so don't redo work, but "a passing prior self-report is not the proof."
- **Pause safely:** stop at a safe boundary, make a wip commit, write a resume note.
- **Multi-phase plan:** the plan file has PR ids, dependencies and verification boxes; "tests alone are not sufficient verification."

### The 24 principles (one line each)
- **Core:**
  - laziness (delete first, smallest diff);
  - foundational thinking (data shape before logic);
  - redesign from first principles;
  - attack the premise (after 2 failed fixes, test the shared assumption);
  - subtract before you add;
  - minimize reader load (answer "where does X come from?" in 30 s);
  - outcome-oriented execution;
  - experience-first ("3 polished features beat 10 rough");
  - exhaust the design space (2–3 prototypes);
  - build the lever (make the script or tool that does and proves the work; "if no script is in the diff you didn't apply it").
- **Architecture:**
  - model the domain (a state machine, not scattered booleans);
  - boundary discipline;
  - type-system discipline;
  - idempotent operations (leftovers recognisable as stale);
  - migrate callers then delete the legacy API;
  - separate before serializing shared state ("instructions are not concurrency control").
- **Verification:**
  - prove it works (the real artifact; proxies like "it compiles" or a self-report don't count; script the check);
  - fix root causes (guards, retries and clamps hide bugs; fix every instance of the pattern);
  - sequence verifiable units;
  - test behavior, not implementation;
  - explain the number ("why not double?").
- **Delegation:**
  - guard the context window;
  - never block on the human.
- **Meta:**
  - encode lessons in structure (the second time you write an instruction, make it a lint or check; "the instruction is the symptom").

### Key skills
- **swarm:**
  - Frame first: the done predicate, and slices or a race.
  - Spawn all workers in one message.
  - Each worker reports PASS / ISSUES / BLOCKED with evidence.
  - Drop and respawn any result missing its method.
  - "A gap does not count as a pass."
- **arena:** N candidates on the same prompt, a hidden rubric of 3–6 criteria, a judge from another vendor, pick a base, graft the best parts by hand.
- **interrogate:** adversaries try to break the change; only findings proven by a run survive.
- **create-verification-skill:**
  - **Launch:** "ready = usable".
  - **Doctor:** one read-only health check.
  - **Drive:** stable handles.
  - **Evidence:** the real user path; verify the side effect.
  - **Cleanup:** "never kill by process name; kill what you started"; evidence survives cleanup.
  - **Feature map:** one file per feature, with 4 parts: Sub-features / How to get to it (user POV) / Driving it / Gotchas.
  - "Never weaken the journey to make it pass." An unrun skill is "a draft".
- **maintain-verification-skill:** a read-only source wave per feature, then a live pass of every feature. Drift goes in the map; product bugs are reported, never papered over.
- **show-me-your-work:**
  - A decision.tsv (ts, phase, decision, why, evidence, result), append-only.
  - Audit it against the transcript.
  - Then a reviewer from another model family flags weak evidence.
- **benchmark-checklist:** 7 questions:
  1. Why not double?
  2. Was it tuned?
  3. Did it break limits?
  4. Did it error?
  5. Does it reproduce (5+ alternating runs)?
  6. Does it matter end to end?
  7. Did the work even happen?
- **no-comments / Comment Sicko:** every comment dies unless it's one of 5 keep cases. Constraint comments become a type, test or lint, or are deleted and reported.
- **unslop:** a writing rulebook. No "crucial/delve/leverage", no em dashes, one name per thing, active voice, numbers instead of adverbs.
- **correct:** mines history for repeated mistakes and fixes each at the highest level that can enforce it: architecture, then types/lint/CI, then tests, with docs last. A mistake counts as a class after it happens twice.

## 5. noodle (her scheduler, from source)
- **Kitchen brigade:**
  - A head chef (scheduler agent) reads `mise.json` (backlog, active agents, history, skills) and writes `orders-next.json`.
  - A loop promotes the orders and spawns agents, each in its own git worktree.
  - Finished work merges back through a serialized merge queue with a lock file, stale-PID cleanup and a 300 s timeout.
- **Rules:**
  - Default max_concurrency is 4.
  - One stage per order at a time.
  - The primary checkout is forbidden for agent work.
  - A merge conflict parks for review.
  - A failure goes back to the scheduler for a fix order.
  - An item that failed twice gets split or dropped.
- **Modes:**
  - auto;
  - supervised (changed work waits for approval);
  - manual.
- **Control commands:** pause, drain, kill, steer, merge, reject, requeue, set-max-concurrency.
- **Caution:** agents run with permissions bypassed.

## 6. Her older writing (blog no.lol, 2014–2020)
- Reversible ("Type 2") decisions: decide fast; irreversible ones: slow down.
- Commit to a date and follow up quickly.
- "Listen first, understand second, speak last."
- Software is never finished, it just gets released; write code that's easy to delete.
- Don't treat "best practice" as dogma.
- Welcome fear: "if you're not afraid, you're too comfortable."
- Hiring: real work instead of CS trivia.

---

## 7. What GYM ARC takes from it (our gaps, 17–19 Dec)
**The mirror:** most owner bug reports this week were things a check would have caught before the owner saw them:
- sunk heads, missing feet, the waist gap, the elbow spike;
- NPCs unclothed while loading;
- a prompt nobody could trigger (range 0 / Enabled off), and a lock label that never updated;
- HUD blocks overlapping, and arrows pointing away from their target.

Many fixes were saved "compiles, not Play-tested": v4368, v4376, v4379, v4380, v4387, v4410 and v4424. Several came straight back as owner bugs: Ned's F prompt, the arm-table prompt, the stale "Locked". By her rule those were drafts, not fixes; the owner has been our verifier.

### Actions (in her order: environment → verification → then scale)
1. **`GymArcDoctor`:** one Luau audit (build-the-lever) run in Play on temporary data after every save. Every owner correction becomes a new check (encode-lessons-in-structure). A failing check blocks "done". First checks:
   - **Bodies:** head bottom vs torso top; feet past the shin; waist seam at full hip hinge; no stray mesh outside the body envelope; tier neighbours within one step; Shirt+Pants loaded before visible.
   - **Prompts:** every Machine/NPC/desk prompt is Enabled with range > 0 and the right key (E machine, F NPC); the label matches the server's unlock check.
   - **UI:** no two visible HUD frames overlap at 844x390 and 1920x1080; nothing covers the middle 50% while lifting.
   - **Guide:** the last arrow points into the target.
   - **Place health:** instance count; no backup folders inside the place.
2. **`verify-gymarc` skill** (her create-verification template): Launch / Doctor / Drive / Evidence / Cleanup, plus a feature map of the first 10 minutes, lifting, the weight picker, arm wrestle, bosses, growth spurt, shop, trainers, Winter Yard. Run once end to end, or it's a draft.
3. **Bug reports follow her bug-fix playbook:** reproduce first, root cause with evidence, failing-then-passing proof in the report. No "might help" extras.
4. **Verifier ≠ author:** a session doesn't verify its own fix; the doctor or a different session does.
5. **Founder lock = noodle's merge lock:** add a heartbeat time to every WORKING line, and treat a line with no heartbeat for 20 min as stale (the 18 Dec stall). Each session keeps a decision.tsv for long runs.
6. **Cut prose that restates code:** the vault's long rule notes become checks where possible.

### Needs the owner
Her whole method rests on agents verifying their own work in the running app. Today our rule bans Play tests except for screenshot passes the owner allows. To follow her, every fix needs a **screenshot-only Play on temporary data** before it's called done.

## 8. Gap study: every video, read from its own captions (19 Dec, later)
The owner asked whether anything was missing. Answer: yes. All the talks and interviews were only known secondhand. We downloaded their captions, dropped 7 duplicate uploads, and had Haiku agents read every remaining one in full. Per-video notes are in `Lauren Tan raw/`.

**Numbers, settled from her own words:**
| When | Her PRs | Source |
|---|---|---|
| Aug 2026 (5 months in at Cursor) | ~1,000 last month, ~800 by the 12th | Cursor Q&A |
| Sep | ~2,000 (post title said 2,500) | 2,000 PRs talk |
| Nov 11 | 3,000 last month | AIE keynote (captions) |
| Dec | 4,000+ (Roman's figure, not hers) | YC Lightcone |

- **Team:** 11,000 PRs a month, under 20% new features, ~0.5% reverts, 227 contributors in Oct, a stable release about daily.
- **Grok Bot:** first line to launch in 7 weeks; the refactor into Dune took 600+ PRs; PR size runs 50 to 1,000 lines, with atomic PRs encouraged.
- **Names:** the test library is Bombadil (not "Duckbill"); the colleague is "Cindy" (now ~70% of her tokens go to verification).

**New methods, not in sections 1-7:**
- **"Don't automate a bad loop."** "A factory is a trigger in a loop." Add triggers only once agents one-shot tasks and merge their own PRs. Before product-market fit a factory is "fake work"; watch for "productivity theater" (tokens spent on setup that ships nothing — "what did you ship?").
- **Point the factory at maintenance** (perf, bugs, polish), not features. Small user-reported bugs get auto-fixed, merged and shipped around 3 AM.
- **Sampling, not blocking.** She doesn't taste all PRs: she reviews the commit history each morning and reverts or adds a lint rule. If several agents make the same mistake, change the environment, not the agent.
- **Buffer doc:** a routine logs React footguns to one document, and she reads it every few days to see patterns.
- **"Where am I the bottleneck?"** "You are the verifier, right?" (the meat proxy). Her first Cursor skill was verification (CDP + a feature map), then create/maintain-verification skills.
- **Evals:** neutral directory names so agents don't know they are tested; 3-6 criteria given only to the grader; blind grading; a judge from a different model company (models favour their own family); /loop until 10/10. Only for skills used all the time.
- **Skills:** do the task 5-6 times by hand first; keep the body short; set disable-model-invocation on 58 of 59 so they are opt-in. A list of past bugs is overfitting: write the principle one level up ("attack the premise": two failed fixes on one premise means you test the premise). Skills will shrink and get deleted as models improve. Mine your old transcripts for interventions ("a treasure trove").
- **Favourite skill: "in your own words"**, one line: restate the goal and the problem. Intent is now the bottleneck. Learn the field's vocabulary by asking the agent for it.
- **Determinism for mechanical parts:** custom CLIs and codemods (AST) for migrations; an agent only for judgment calls.
- **Review:** she stepped back from adversarial review because it overfits (agents lack product judgment). A reviewer's repeated PR comment is a code smell: make it a lint rule.
- **Outer loop (bots):** connectors + Slack/X routines feed inner-loop cloud agents. Prefer webhooks to timed routines, since each wake-up costs tokens. One main bot is enough (she has ~12). A coordinator splits work and supervises, never doing the work itself ("Matcha"). Dr. Eggbot reads all bots' transcripts and proposes fixes. Cappy reads her transcripts to learn when she steps in.
- **Product:** experiments go behind feature flags with the whole team opted in; ship only on internal product-market fit; "unshipping things all the time"; the UI barely grew since launch; product work is now distribution and storytelling.
- **Writing is thinking:** bots fetch information, she writes.
- **Game tips (xQc call):**
  - make the fun part first;
  - the gauntlet loop (reference images first, compare, loop);
  - learn the art vocabulary;
  - persistent mode until it matches the reference;
  - parallel small prototypes;
  - an F5 debug menu for constants;
  - record play and point at what's wrong;
  - "every time I correct you, save it as a skill";
  - "Is it fun?"
- **Personal:** born in Singapore; studied accounting/finance at Monash; got into code through Excel VBA; burnt out early 2026; career advice "build cool stuff and tell people about it".

### Put to use in GYM ARC (19 Dec, owner: "use those findings")
1. **`GYM ARC/CLAUDE.md` → "How we work":** in your own words first; every correction becomes a failing Doctor check before the fix; patterns buffer; question the premise after two failed fixes; verifier ≠ author with artifacts and a version; principles, not bug lists.
2. **`GYM ARC/Doctor checks.md`:** one row per owner report (13 written, 6 to add).
3. **`GYM ARC/Patterns buffer.md`:** the buffer doc. A class seen twice becomes a check.
4. **The Doctor is the shared verifier:** one Play run gives the proof for every queued fix (ranks, lighting, onboarding, menus, money) instead of one lock hold per session. That is "where am I the bottleneck" applied to the Founder-lock queue.
5. **`verify-gymarc` skill + feature map:** assigned to the menus session after the Doctor.
6. **Maintenance over features until publish:** the like-ratio goal is a polish problem, which matches her "factory on maintenance".
7. **Still open:** trim our always-loaded memory lines into principles, and test the "in your own words" step on the next owner ask.

## Sources
**Videos read in full from captions (19 Dec):**
- O_zcc6Xl12g: AIE keynote
- kGXnNfmvhv4: Cursor Q&A + Pocock interview
- MN9dGgmLyso: Pocock
- 7_kbBlaCQ9k: Palmer, factories
- doLKqG8TefU: Palmer, Grok Bot Q&A
- wyM8cSv85hk: Latent Space
- xZ5TEaleUdg: Peter Yang
- y1-9yeYLJUo: YC Lightcone
- 7jeWwLvx0F0: a duplicate of the Cursor Q&A
- A63sedG-p5Q: MTS
- 9Ua34HrWjXc, C3nuKQN_JUE, a-r0b7G6d6I: the xQc stream
- n64AkTqQLkA: an explainer
- Syntax podcast, React Conf 2024, the 2,000 PRs talk, the Binnie interview, a pop-up stream

**Primary:**
- https://ai.engineer/speakers/lauren-tan
- https://poteto.fyi/en/
- https://github.com/cursor/plugins/tree/main/pstack (README, poteto-mode, worker.md, all 22 playbooks, 24 principles, the skills, docs/guide 01–10, docs/harness/claude-code.md)
- https://github.com/poteto/noodle (INSTALL, skills, loop/, dispatcher/, worktree/ source)
- https://github.com/poteto/how
- https://github.com/poteto/brainmaxxing
- https://github.com/poteto/verification-skill-example
- https://www.no.lol/
- react.dev compiler posts (2024-10-21, 2025-10-07)
- the LinkedIn post

**Secondhand:**
- paulkuo.tw/en/articles/agent-mistakes-into-checks/
- sozai.app (talk and part-1 transcripts)
- ainotes.us summary
- redreamality.com/blog/lauren-tan-poteto-trust-before-parallel/
- xiaohu.ai/en/article/cursor-agent-team-24x7/
- flaviocopes.com/pstack
- thedroidguy.ph, mindstudio.ai, studytech.ai, netinfluencer.com (xQc)
- cosign.co/poteto
- etarget.com

**Not obtained:** the paywalled besthub/Maven pages. All public videos were read (section 8).
