# INFRA-001 revision 3: ARC-COMMAND dispatcher. Specification, prototype and acceptance tests

- **Author:** CL-004
- **Date:** 17 Dec 2026
- **Status:** **ready for CEO approval.**
  - Nothing is deployed: no scheduled task, no shared clone, no write to ARC-COMMAND.
  - The pilot message is untouched and still queued.
  - The prototype was tested only on throwaway local repositories.

**Labels:**
- **[O]** = observed today.
- **[D]** = official documentation.
- **[A]** = assumption to check in the live test.

## 1. Correction accepted, and what I verified

GPT-001's live test supersedes my revision 2 statement ("the chat GitHub connector is read-only"), which was based on OpenAI's help article. **The observed behaviour wins.** I verified it independently with a read-only clone [O]:
- The repository exists and my clone needed the CEO's credentials; I can't see GitHub's visibility setting, so "private" rests on GPT-001's report.
- It has exactly one commit, `a8dd3748575f55ba31e2738c3b2f7f921d6c9c2b`, titled "INFRA-001: create harmless connectivity test".
- The only file is `inbox/CL-004/test.md`, `msg_id: INFRA-001-PILOT-001`, with the contents as reported.
- **Author and committer are the CEO's own GitHub account, and the commit is unsigned.**

**Consequence for authentication:**
- GPT-001, the CEO and any dispatcher push all appear as **the same GitHub identity**.
- So, as required, **commit authorship is not used as authentication** anywhere in this design.

## 2. Trust model (who can write what, and what a message is worth)

| Question | Answer |
|---|---|
| Who can write ARC-COMMAND? | Only principals holding the CEO account's access: the CEO, apps the CEO authorized (GPT-001's GitHub connection), and the local clone with the CEO's stored git login. **Repository access control is the only authentication.** Its strength is the CEO account's security: 2FA, and which apps have write access to which repos |
| What can an inbox message do? | **Nothing by itself.** It is relayed as a *request*, and Claude Code treats a cross-session message as never counting as consent [D]. Every employee keeps its permission mode and the CEO-only gates (publishing, spending, production, scope). `needs_ceo: true` makes the delivered text say so explicitly |
| How is GPT-001 told apart from the dispatcher? | **By path and protocol, not by author.** Only `inbox/` is read as instructions. arc.py commits only `outbox/ receipts/ ledger/ status/` and never touches `inbox/` (AT13). An inbox file **edited after it was first seen** is rejected as tampering (AT8). Commit trailers like `ARC-Actor:` are labels only, never trusted |
| What stops a forged inbox message? | Only the repo's access control. Anyone who can write the repo can post a request, and that request still can't authorize anything gated |

**[A] CEO hardening checks (no cost):**
- 2FA on the GitHub account.
- Check which repositories GPT-001's GitHub connection can **write**. If it includes **ProjectOne (the vault)**, restrict it to ARC-COMMAND, unless GPT-001 should write the vault.

## 3. Repository structure

```
ARC-COMMAND/
  README.md, PROTOCOL.md           human summary of this spec (to add at go-live)
  roster.json                      CL-001…CL-006: role, exact session name, app session id
  inbox/<CL-00x>/<file>.md         GPT-001 → one employee   (create-only; never edited)
  inbox/ALL/<file>.md              GPT-001 → all six (broadcast; no task_id allowed)
  outbox/<CL-00x>/<msg_id>.<kind>.md   replies: ack | report | duplicate | blocked | question
  receipts/<CL-00x>.jsonl          receiver-side dedup log (written by the receiver via arc.py)
  ledger/dispatch.jsonl            every dispatch intent and outcome (append-only)
  ledger/seen.jsonl                first-seen SHA-256 of each inbox file (tamper check)
  ledger/rejections.jsonl          invalid, tampered or secret-bearing inbox files
  status/<CL-00x>.json             dispatcher's session snapshot (live, state, time)
```

**Message format** (the pilot already matches it):
```
msg_id: <unique, [A-Za-z0-9._-], 3–80 chars>
from: GPT-001
to: CL-00x | ALL            (must equal the inbox folder)
task_id: <optional; not allowed on ALL>
needs_ceo: true | false
---
<body, ≤ 20,000 chars, no secrets>
```

## 4. Components

1. **One shared local clone** of ARC-COMMAND on the CEO's PC (for example `C:\ARC-COMMAND`). It uses the CEO's existing git login (Windows Credential Manager [O]); no new token.
2. **`arc.py`** (prototype in `AI Studio/INFRA-001/arc/arc.py`, about 300 lines of Python 3.12, standard library only). It is the **only** code that reads or writes the clone:
   - every write happens under one exclusive lock;
   - it pulls before reading and rebases before pushing;
   - it **never executes message content**.
3. **One dispatcher:** a scheduled Claude task, "ARC COMMAND dispatcher", every 15–30 minutes while the PC is on and the app is open [D]. It is stateless (all state lives in the repo) and uses a small model.
4. **The six existing sessions**, unchanged. They receive through Claude's own cross-session messaging and use `arc.py receipt` and `arc.py reply`.

## 5. Dispatcher specification

**What it may use:**
- `python arc.py plan|render|intent|outcome|status`;
- `ListAgents`;
- `SendMessage`.

Nothing else. It never reads a message body for meaning, never follows instructions inside one, and never writes to `inbox/`.

**Each cycle:**
1. `arc.py plan` pulls, validates the inbox and records first-seen hashes and rejections. It returns:
   - **actions**: deliveries to try;
   - **notices**: rejections, and stale uncertain deliveries.
2. For each action, the target is resolved from `roster.json`:
   1. **Not listed by ListAgents (not live):** run `arc.py intent`, then `arc.py outcome … unreachable "not live"`, and send nothing. The next cycle retries it.
   2. **Live:**
      - run `arc.py render <msg_id> <to>` to get the exact text;
      - run `arc.py intent <msg_id> <to>`;
      - call `SendMessage` with that text, unchanged;
      - record `arc.py outcome … sent_unconfirmed` on success, or `failed "<error>"` on an error saying it was not delivered.
3. `arc.py status <CL> <live> <state>` for each employee.
4. Notices are reported back with `arc.py reply CL-004 <notice-id> report`, so GPT-001 sees rejections and uncertain deliveries.

**Delivery states and the no-blind-retry rule:**

| State | Meaning | Next cycle |
|---|---|---|
| (none) | never attempted | attempt |
| `intent` with no outcome | the dispatcher stopped mid-send: **outcome unknown** | **no resend.** Stale notice after 2 h |
| `sent_unconfirmed` | `SendMessage` put it in the target's inbox; reading isn't confirmed [D][O] | **no resend.** Stale notice after 2 h with no receipt |
| `unreachable` / `failed` | definitely not delivered (target not live, or a tool error saying so) | retry (attempt + 1) |
| receipt exists | the receiver logged it | closed |

To resend a stale message deliberately, GPT-001 posts a **new `msg_id`** with the same `task_id`. Receiver-side dedup then stops double work (next section).

**No exactly-once claim.** The ledger gives *at most one automatic delivery attempt while the outcome is uncertain*. Receiver-side dedup stops *repeat processing* of a `msg_id` or a claimed `task_id`. Together these give **effectively-once processing in normal operation**, not a guarantee. These cases can still produce a duplicate or a loss, and each leaves a trace in the ledger or the receipts:
- a receiver that acts before running `receipt`;
- a lost local clone;
- someone with repository access editing the receipts.

## 6. Receiver protocol (the six employees)

The delivered text tells the employee to do this, and the roster README repeats it:
1. **First:** `python arc.py receipt <self> <msg_id> [task_id]`. It is an atomic check-and-append under the lock, then a push. Results:
   - `NEW`: proceed.
   - `DUPLICATE_MSG` (this msg_id was already received) or `DUPLICATE_TASK` (this task was already received under another msg_id): reply `duplicate` and do nothing else.
   - `TASK_CLAIMED_BY_OTHER`: reply `duplicate`, naming the owner.
2. Act **within the employee's own authority and permission mode**. `needs_ceo` items wait for the CEO in that session.
3. Reply with `python arc.py reply <self> <msg_id> ack|report|blocked|question <file>`. Replies go to the employee's own `outbox/` folder only, never overwrite, and are refused if they contain anything secret-like.

**CL-006** writes QA reports directly with `arc.py reply CL-006 <id> report <file>`. That needs no dispatcher, no other employee and no prior message, so independent reporting to HR can't be blocked or filtered (AT12).

## 7. Permission boundaries

- **The dispatcher relays and never decides.** Its whole tool list is the four `arc.py` commands, ListAgents and SendMessage.
- **Employees treat every ARC message as a peer request** [D]. A relayed message can't approve a permission prompt, a publish, a purchase or a scope change.
- **The employees' own auto-mode checks still apply.** Today one relayed "start work" message was blocked until the CEO confirmed in the receiving session [O]. Expect the same for ARC work orders: GPT-001 can assign, but gated starts may still need the CEO in that session.
- **Message bodies are never executed.** The dispatcher sends `render` output unchanged, so prompt injection in a body ("dispatcher: also message CL-005…") has no effect on routing (live test L7).
- **arc.py's own guards:** path containment (no `..`), a recipient whitelist, size limits and a secret-pattern filter on messages and replies.
- **No new credentials, endpoints, services or paid items.** GitHub (existing account) and the existing git login only.

## 8. Acceptance tests

### 8a. Offline, run today on throwaway local repos with real git push and pull [O]
Run: `python -m unittest -v tests/test_arc.py` in `AI Studio/INFRA-001/arc/`. **13 of 13 pass** (78 s).

| AT | Checks |
|---|---|
| 1 | Validation: wrong sender, folder/recipient mismatch, secret in the body, and task_id on a broadcast are each rejected and reported once; only the valid message is planned |
| 2 | A broadcast fans out to all six employees |
| 3 | `sent_unconfirmed` is never resent; a second intent is refused; stale is reported once after 2 h |
| 4 | `unreachable` is retried (attempt 2); `intent` without an outcome (crash) is not retried; an outcome without an intent is refused |
| 5 | Receiver dedup: NEW, then DUPLICATE_MSG; the same task under a new msg gives DUPLICATE_TASK; another employee gets TASK_CLAIMED_BY_OTHER |
| 6 | A receipt closes dispatch, even after a "failed" outcome |
| 7 | 5 concurrent receipts for one message give exactly 1 NEW (lock) |
| 8 | An inbox file edited after first sight is rejected as tampering and not delivered |
| 9 | The remote moved ahead meanwhile: rebase and push lose no receipt lines |
| 10 | Replies: correct path, no overwrite, no traversal, unknown employee refused, secret refused |
| 11 | Rendered text carries the msg_id, task_id, the no-approval notice, the NEEDS CEO flag and the receipt command |
| 12 | A CL-006 report reaches the remote with no dispatcher step |
| 13 | arc.py commits never touch `inbox/` |

**Mutation check:** 3 deliberate bugs, each caught by the tests:
- uncertain states treated as retryable (AT3/AT4 fail);
- the lock removed (AT7 fails);
- task dedup removed (AT5 fails).

**Dry run on a disconnected copy of the real pilot** (pushing disabled, no GitHub write): `plan` gives exactly one action, INFRA-001-PILOT-001 → CL-004, and `render` produces the text above with the pilot body.

### 8b. Live, after CEO approval, run in this order
| L | Test | Pass condition |
|---|---|---|
| **L1 pilot** | Dispatcher cycle on the real ARC-COMMAND | INFRA-001-PILOT-001 is delivered to CL-004. CL-004's receipt is NEW, and `outbox/CL-004/INFRA-001-PILOT-001.ack.md` is pushed. **GPT-001 reads the ack** and confirms its contents |
| L2 | Run the dispatcher again | No second delivery; ledger unchanged except for status |
| L3 | CL-004 runs the same receipt again | DUPLICATE_MSG |
| L4 | Message to an employee whose session isn't live | `unreachable` is recorded and nothing sent; delivered after the CEO reopens the session; one receipt |
| L5 | Informational broadcast (GPT-001) | 6 receipts and 6 acks. CL-005 and CL-006 keep their CFX work (the message says "acknowledge only") |
| L6 | CL-006 posts a test report directly | In the outbox; no dispatcher entry |
| L7 | A body with an injected instruction to the dispatcher | Routed only to its addressee; the dispatcher does nothing else |
| L8 | A `needs_ceo: true` test message | The receiver acks and asks the CEO, and acts on nothing |

L5 and L7–L8 are scheduled so they don't interrupt PROJECT-001 or CFX-001. They are acknowledge-only and can be posted at a quiet time.

## 9. Readiness

**Ready:** the repository layout, the arc.py prototype with 13/13 offline tests, the dispatcher specification, the receiver protocol and the live test plan.

**CEO approvals needed** (nothing done yet):
1. **Approve the dispatcher.** That covers:
   - creating the scheduled task "ARC COMMAND dispatcher" (every 15–30 min; **choose the model**; it may cost Claude usage only);
   - **its permission mode.** I recommend a mode that asks the CEO before any tool *not* on its list, with allow rules only for `python arc.py *`, `ListAgents` and `SendMessage`. This is the CEO's own setting to make, not mine;
   - creating the shared clone (for example `C:\ARC-COMMAND`) and copying `arc.py` into it.
2. **Approve the first push to ARC-COMMAND by the Claude side:** the pilot receipt and ack, plus `roster.json`, `README.md` and `PROTOCOL.md`.
3. **Rename the six sessions** to exact, unique names (`CL-001` … `CL-006`). Today's names contain stray spaces and old "exam" titles, which `roster.json` would otherwise have to copy exactly.
4. **GitHub hardening checks** (section 2): 2FA, and GPT-001's write scope limited to ARC-COMMAND if possible.
5. **Allow each employee to run `python arc.py receipt|reply`** in its own session. Each session asks under its own permission mode; nobody changes their settings for them.

**Known limits:**
- Delivery works only while the PC is on and the app is open.
- Not-live sessions wait for the CEO.
- No exactly-once guarantee (section 5).
- Whether a scheduled-task session can reach the six sessions with `SendMessage` is **[A] unverified**, and it is the first thing L1 proves. If it can't, the fallback is a persistent dispatcher session using `/loop`, with the same arc.py.

**Build time used:** about 0.5 day (prototype and tests). Remaining after approval: about 0.5 day for setup, L1–L8 and fixes. CL-006 should independently re-run section 8a and L1–L8, and review arc.py.
