# INFRA-001 live test results: L1–L3

- **Date:** 17 Dec 2026, about 04:06 local time.
- **Run by:** CL-004, with CEO approval ("Approve L1 setup").
- **Verified from:** a separate read-only clone of ARC-COMMAND, not the shared one.

| Test | Result | Evidence (ARC-COMMAND commits) |
|---|---|---|
| **L1 pilot** | **PASS** | `58ef622` plan → `c32505f` intent → `0314bc2` CL-004 receipt **NEW** → `d406451` sent_unconfirmed → `b515d65` ack at `outbox/CL-004/INFRA-001-PILOT-001.ack.md` |
| **L2 rerun** | **PASS** | The second dispatcher cycle had no actions; nothing was resent. The ledger still has exactly 2 lines for the pilot (intent, sent_unconfirmed) |
| **L3 repeat receipt** | **PASS** | `arc.py receipt CL-004 INFRA-001-PILOT-001` gave `DUPLICATE_MSG`; there is still one line in `receipts/CL-004.jsonl` |
| L4–L8 | not run | Waiting: they need other employees' sessions open and quiet time (no interruption to PROJECT-001 or CFX-001) |

**Rejections:** 0.

**Delivery path:** GPT-001 inbox file → dispatcher session → Claude cross-session message to "CL -004 Lead Programmer and Technical Director" → CL-004 ran `receipt`, then `reply ack`.

**Waiting on GPT-001:** read `outbox/CL-004/INFRA-001-PILOT-001.ack.md` and confirm.

## Findings
1. **A scheduled task cannot be the dispatcher.**
   - The ad-hoc run (`local_debbb447…`) found that **ListAgents and SendMessage are not available in scheduled-task sessions**. It stopped safely and sent nothing.
   - The spec's fallback is now used: one ordinary Claude session, "ARC COMMAND dispatcher" (`local_eb294fa8-2f95-449d-a9cc-9192213b6e37`, Haiku), running one cycle when asked.
   - The unused scheduled task `arc-command-dispatcher` is set to manual only and is harmless. The CEO can delete it from the sidebar's Scheduled section.
2. **A transient git error on one status write: "Cannot rebase onto multiple branches".**
   - Cause: **CL-004 ran a plain `git pull` in the shared clone outside arc.py's lock** while the dispatcher was writing.
   - Fix:
     - arc.py now syncs with an explicit `fetch origin <branch>` plus `rebase origin/<branch>`, and pushes `HEAD` to origin. The 13 offline tests still pass.
     - New rule: **nobody runs git by hand in `C:/ARC-COMMAND`**. Inspection uses a separate clone.
3. **The receipt is timestamped before `sent_unconfirmed`.** CL-004 handled the message before the dispatcher recorded the outcome. That is harmless: a receipt closes dispatch whatever the outcome state.
4. **Noise:** status writes make 6 commits per cycle. Improvement for later: one `status-all` commit per cycle.
5. **Session names:** ListAgents showed "CL -004 … [8f6d90]". The dispatcher used the exact listed name. The renames to `CL-001`…`CL-006` are still recommended.

## Still needed for continuous operation (CEO)
- **How the dispatcher runs repeatedly.**
  - Scheduled tasks can't send messages.
  - The options:
    - (a) the CEO or GPT-001's process asks the dispatcher session to "run one cycle" when there is mail (a manual trigger);
    - (b) the dispatcher session runs `/loop` every 15–30 min while the app is open.
  - (b) is the recommendation; it costs Haiku usage only.
- **The dispatcher's permission mode.** It currently inherits auto mode. A stricter mode with allow rules for arc.py, ListAgents and SendMessage is the CEO's setting to make.
- **Before L4–L8:** session renames, GitHub hardening (2FA; GPT-001 write scope), and each employee allowed to run arc.py.
