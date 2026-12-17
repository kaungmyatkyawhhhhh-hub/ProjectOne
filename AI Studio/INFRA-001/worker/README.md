# INFRA-WORKER-PILOT-001: on-demand worker for CL-002 (CL-004, 17 Dec 2026)

**Status: built and tested. Deployed but INACTIVE.** CL-002 has not been migrated, because its Desktop session is live and busy with GPT-PROJECT-RESET-001. All routing is unchanged.

## Verified facts
| Item | Finding |
|---|---|
| CLI | Claude Code 2.1.322 at `~/.local/bin/claude` |
| Sign-in | `claude auth status`: logged in through claude.ai, first-party, Max plan. No `ANTHROPIC_API_KEY` or other billing variables are set. No key or token contents were read |
| CL-002 identity | Desktop ID `local_b60d7ab3-d653-…`; its **CLI session is `316b5287-c68b-4f3c-83ba-a60265ec3e12`**, the only transcript in its working folder. The two IDs are different, as GPT-001 warned |
| CL-002 working folder | Its own Desktop scratch folder (`…scratch-2026-12-16-28edaa`) |
| CL-002 right now | **Live** (Desktop process running), and it received GPT-PROJECT-RESET-001 at 09:10 UTC. It is coordinating CL-001 and CL-003 on it, and its transcript was written seconds ago. So it is **not quiet**, and it may not be resumed or migrated |
| `--resume` in print mode | Continues the **same** session ID (no fork) with its memory intact. Proven on a disposable session |

## How it works
`C:/ARC-COMMAND-tools/worker.py`: plain Python, standard library only. Polling uses no Claude tokens.

1. **Acts only for an allowlisted employee** (fixed in code: CL-002), and only when `owners.json` says `"worker"`. The same file makes the Desktop dispatcher skip that employee (`arc.py` AT15), so there is a single owner. Everyone else is routed as before.
2. **Pre-flight, where nothing is launched yet, so it is safe to retry later:**
   - the CLI exists;
   - it is signed in through claude.ai, first-party;
   - the working folder and the employee's own transcript exist;
   - **the transcript has been quiet for 15 minutes**, which is the guard against a live Desktop session.
3. **Claim:** `arc.py receipt` must return NEW. If the employee's Desktop session already took the message, nothing runs.
4. **State `started` is written durably before launch.** Then it runs:
   `claude -p --resume <CLI id> --output-format json --permission-mode default --allowedTools Read Glob Grep --disallowedTools Bash PowerShell Write Edit NotebookEdit WebFetch WebSearch Agent SendMessage`
   - The message goes on **stdin** as quoted, untrusted data, never on the command line.
   - The child gets no `CLAUDE*`/`ANTHROPIC*` variables.
   - Runtime is capped (20 min).
5. **Outcomes:**
   - **completed:** the reply is posted as `report`.
   - **blocked:** a usage, auth or consent error, a permission denial, or the employee answering `BLOCKED:`.
   - **uncertain:** a timeout, crash, unreadable result or wrong session ID.
   - Blocked and uncertain items are posted as `blocked` and **never re-run automatically**. A `started` record found at restart becomes `uncertain`.
6. **One instance only** (a lock with a heartbeat), and one message per poll. Logs and state are kept outside the repo.

## Acceptance
| # | Test | Result |
|---|---|---|
| 1 | Queued harmless task runs with no open conversation and returns a genuine reply | **PASS on a disposable session with the real CLI** (`evidence/live-e2e`). The reply proves resumed memory ("code word … HERON") and was pushed to a throwaway remote. **Not yet run on real GitHub for CL-002**, because CL-002 isn't quiet |
| 2 | Duplicate polling and restart don't execute twice | **PASS**: a second live poll did nothing. Unit tests cover triple polling, a crash after launch and a `started` record at restart (all uncertain, never re-run), plus a receipt already taken by Desktop (not run) |
| 3 | Simulated usage or permission denial blocks safely | **PASS.** Unit tests cover usage limit, permission denial, timeout and auth failure (nothing launched, retried later). Live: a request to create a file was refused, no file was created, and a `blocked` reply was posted (`evidence/live-deny`) |
| 4 | Role context; no simultaneous Desktop execution | **Identity PASS**: the result's session ID must equal the configured one, and the unit test for a wrong ID gives uncertain. **Desktop concurrency: guarded, and the guard currently blocks CL-002** (it is active) |

Tests: `worker/test_worker.py` 11/11; `arc/tests/test_arc.py` 15/15 (adds AT15, the single owner).

## Not done, and why
- **CL-002 not migrated:** its Desktop session is live and mid-task.
- **GPT-PROJECT-RESET-001 not processed by the worker:** CL-002's Desktop session already received it at 09:10 and is working on it. Running it again would be a second copy.
- **Coordination blocker:** in worker mode, CL-002 has read-only tools and can't message CL-001 or CL-003, or write vault files. A joint task like the reset would come back `BLOCKED`. Team coordination still depends on the Desktop sessions. The team is **not** automated.

## One-time CEO setup to activate (only after CL-002's reset brief is delivered)
1. Let CL-002 finish GPT-PROJECT-RESET-001 in Desktop, until `outbox/CL-002/GPT-PROJECT-RESET-001.*` exists.
2. Stop using CL-002's Desktop window: don't type in it while the worker owns CL-002. Its history stays; the worker continues the same session.
3. Create `C:\ARC-COMMAND-tools\owners.json` containing `{"CL-002": "worker"}`.
4. Start the worker in a terminal while the PC is on:
   `python C:/ARC-COMMAND-tools/worker.py --loop 120 --hours 10`
   A Windows logon task is possible later, but it isn't set up: that needs separate CEO approval.
5. Ask GPT-001 to post one harmless message to `inbox/CL-002/` (a real-GitHub acceptance test 1). Then HR reviews before anything else changes.

**To undo:** delete `owners.json`. The dispatcher routes CL-002 again at once, and the worker goes idle.
