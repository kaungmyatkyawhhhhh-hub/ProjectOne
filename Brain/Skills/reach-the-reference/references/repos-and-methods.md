# Repos and methods worth copying (toolsmith, 27 Dec 2026)

Take ideas, install nothing. Stars and last commit read from the GitHub API on 27 Dec. "Read" = README and/or a core file read; nothing was cloned or run.

## Kept (12)
| Repo (stars, last commit, licence) | What it does (read) | Take | Risk |
|---|---|---|---|
| [claude-cookbooks, evaluator_optimizer](https://github.com/anthropics/claude-cookbooks/blob/main/patterns/agents/evaluator_optimizer.ipynb) (56.8k, 15 Dec, MIT) | One model makes, one judges, loop until PASS; earlier attempts go back in | The maker sees **all** earlier tries and why they failed | Its loop has no cap |
| [superpowers](https://github.com/obra/superpowers/tree/main/skills/subagent-driven-development) (344k, 12 Dec, MIT) | Fresh maker and reviewer per task | [Fix loop](https://github.com/obra/superpowers/blob/main/skills/subagent-driven-development/references/fix-loop.md): max 5 rounds, rounds 4-5 a fresh stronger maker; re-check only the open findings; minor ones are parked | Heavy and code-only: copy the rules, not the plugin |
| [claude-quickstarts, autonomous-coding](https://github.com/anthropics/claude-quickstarts/tree/main/autonomous-coding) (22.8k, 17 Dec, MIT) | List of checks in JSON, fresh session each round | The maker may flip only `passes`, never edit a check; re-run 1-2 old passes before new work | Demo; 200 checks is far too many for us |
| [vfxskill](https://github.com/adnvli/vfxskill) (77, 19 Oct, MIT) | Roblox VFX skill; [capture.lua](https://github.com/adnvli/vfxskill/blob/main/templates/vfx/capture.lua) freezes an effect at chosen times for screenshots | Same moments, same two cameras, before and after | Its texture/mesh route uploads and draws its own: only the capture idea and budgets |
| [one-shot-ui](https://github.com/TN0123/one-shot-ui) (6, 18 Jul, MIT) | Screenshot against reference, ranked measured fixes, a "converged" verdict | Findings as numbers, ranked; a metric that can't be won by hiding things | Tiny, web CSS only. We have `pixel-check` |
| [gamedev-skills, art direction](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/main/skills/disciplines/create-game-assets/references/art-direction.md) (18.3k, 20 Dec, Apache-2.0) | Writes style as axes (shape, value, colour, light, detail, motion) | The reference card; judge at game size, close, and in the scene; one change per pass | General advice; star count not a proof of quality |
| [EL4CTEO/roblox-skills](https://github.com/EL4CTEO/roblox-skills) (297, 22 Dec, MIT) | 23 current Roblox skills | Look-up for [audio](https://github.com/EL4CTEO/roblox-skills/blob/HEAD/skills/roblox-audio/SKILL.md) (acoustic simulation, Sound still supported) and testing | AI-written; confirm with Roblox docs |
| [roblox-studio-agent-plugin](https://github.com/Roblox/roblox-studio-agent-plugin) (146, 10 Nov, MIT) | Roblox's plugin, with [evals](https://github.com/Roblox/roblox-studio-agent-plugin/tree/main/evals): mocked Studio plus graders such as "no delete call was made" | Test our own skills offline the same way, without Studio | Evals cost usage: only for skills that failed twice |
| [rbx-headless](https://github.com/Intelfy-Co/rbx-headless) (109, 25 Dec, MIT) | Runs Luau tests on a saved place without Studio | The idea: logic checks must not need the Studio lock | Needs a Rust build; its physics, meshes and pictures differ from Roblox. Try later, offline, if the owner agrees |
| [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) (601, 25 Dec, MIT) | Luau type and syntax analysis outside Studio | Offline check before taking the lock | Needs a copy of the sources as files; we don't keep one |
| [robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp) (460, 19 Dec, MIT) | MCP with [MicroProfiler analysis](https://github.com/Chrrxs/robloxstudio-mcp/blob/HEAD/packages/core/src/micro-profiler/analysis.ts) | Report the slowest frames and what ran in them; spot the unfocused-Studio 15 fps throttle before believing a number | Second Studio server with wide powers (monetisation too): don't install |
| [CutsceneService](https://github.com/bstummer/CutsceneService) (12, 26 Apr, MIT) | Camera along Bezier points, bound to render step | For the trailer: numbered camera parts, one duration, state restored afterwards | Small, one author; our own 50 lines may do |

Dropped: RbxCameraShaker (last commit 2019), brockmartin/roblox-game-skill (no licence, stale), wshobson/agents (huge, no Roblox), ralph-loop (same prompt again and again, costly), [webMUSHRA](https://github.com/audiolabs/webMUSHRA) (custom licence; only its method is used below).

## Professional techniques
- [Anthropic, harness design](https://www.anthropic.com/engineering/harness-design-long-running-apps): a separate judge; "done" agreed **before** building; the judge needs calibrating with the owner's own past verdicts, or it talks itself into passing; remove harness parts that no longer help. The full harness cost 20 times a single run: use the loop only where one try fails.
- Visual target before production ([Cammarano](https://gamedeveloper.com/game-platforms/microsoft-s-cammarano-games-need-visual-targets-not-just-concept-art)).
- Listening tests ([MUSHRA](https://en.wikipedia.org/wiki/MUSHRA), ITU-R BS.1534): hidden reference, random order, several clips side by side.
- AI judges favour a position ([study, text only](https://arxiv.org/abs/2406.07791)): ask twice with A and B swapped; disagreement = tie.
- [Roblox sound design](https://create.roblox.com/docs/resources/beyond-the-dark/sound-design): loops of different lengths repeat late; 3D spot sounds on objects; ducking by priority.
- [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler): frame time on the real phone; Studio's device simulator does not simulate phone CPU or GPU.
- Playtest without tutorial: no source found worth citing. Our own rule below is judgement.

## What we already do as well or better
Compared with `Best workflow, sound included`, `Tools/` and `GYM ARC/CLAUDE.md`:
- **Better:** every correction becomes a check that fails first; `GymArcCheck` (one Play, one sheet, plant a fault); `GymArcDoctorSpeed` (triangle and draw-call limits per spot); `GymArcLint` self-test; `UIAudit`, `MapAudit`, `model_gate.py`; patterns buffer; owner's eye above raters.
- **As good:** one finished piece first; one-page brief; verifier is not author; fresh session per job; blind reviews in a fresh chat; sound levels measured.
- **Missing:** a reference card written before building; a fixed shortfall form; a round cap (we only have "corrected twice"); saved camera spots so pictures compare like for like; swapped-order and hidden-control judging; a real-phone frame-time number (our PC numbers only stop things getting heavier, as the Doctor's own header says).

## The combined workflow: make an output reach a reference
Use for one piece (a window, a lift, one sound set, one spot of the map). Only the owner's yes starts the set.

| Step | Who | What | Measured |
|---|---|---|---|
| 1. Card | Lead | Reference file (screenshot, clip, real recording) + 3 to 6 checkable lines: shape, value, colour, light, motion, sound. Plus what must **not** change (handpicked sounds, the look of 15 Dec) | The owner's words are on the card |
| 2. Baseline | Maker | Capture ours in the same slot: same camera CFrame, size, graphics level, moments; sound at the same loudness. Run each check: it must fail | Triangles, draw calls, script time |
| 3. Make | Maker, offline, then one Studio hold | Change the largest gap first, at most 3 changes per round | Own check passes before hand-over |
| 4. Machine gate | Script | SHORT / Doctor / UIAudit / SoundCheck | PASS, and speed not above baseline. A fail never reaches a judge |
| 5. Blind judge | Fresh cheap checker, not the maker | Old, new and reference unlabelled, asked twice with order swapped; one hidden identical pair as control. Pictures only: **an AI cannot hear, so for sound it only measures level and length** | Per card line: new better / same / worse. Control not "same" = judge discarded |
| 6. Shortfall | Judge writes, maker reads | One row each in the job's README (below) | |
| 7. Owner | Owner | One side-by-side picture, or an A/B switch for sound with the key kept in a file. His word ends it | Yes / no |
| 8. Keep | Lead | Winner stays, loser is restored; lesson goes into the check or the skill | One line in Patterns buffer |

**Shortfall row:** `round | card line | reference shows | ours shows (number or picture) | guessed cause | the one change to try | result`. The guess is marked as a guess; a row that failed is never retried unchanged.

**Stop when:** the owner says yes; or all card lines are "same or better" and it goes to him; or 3 rounds. After 2 rounds without progress on a line: write the premise in one sentence and test it, or give it to a fresh maker. After round 3: show the owner the best one with what is still short. Speed limit broken = stop at once.

**Invisible tutorial test:** three fresh agents get only spawn pictures from player height and answer "where do you go, and what told you", without seeing each other. Agreement on the wrong place counts as fail. AI agreement is a screen, not proof; a real child or the owner decides.

**Usage:** one maker, one checker, no extra agents; two judge calls per round; 0.5-size pictures.

**Test run:** GYM ARC, one reference, one piece. Suggested: the plate clank (sound route) or one spot of the hall against its 15 Dec (v4024) picture.
