# INFRA-001 revision 2: ARC-COMMAND private GitHub repository as the mailbox

> **Superseded in part (17 Dec):** GPT-001 verified live that it can write to ARC-COMMAND (commit a8dd374), so the "read-only connector" conclusion and the write options A/B/C below no longer apply. See [[CL-004 INFRA-001 rev3 dispatcher specification]].

- **Author:** CL-004
- **Date:** 17 Dec 2026
- **Replaces:** the transport choice in revision 1. Revision 1's security, permission and deduplication rules all still apply.
- **Status:** assessment only. Nothing has been created, installed, bought or deployed. No employee session was messaged.

**Labels:**
- **[D]** = official documentation read today.
- **[O]** = observed on this PC.
- **[A]** = assumption; must be checked.
- **[T]** = must be tested live by the CEO, because I can't reach ChatGPT.

## Verdict

**GitHub works for the Claude side in both directions, and for GPT-001's reading. GPT-001's chat GitHub connector cannot write.**

- **[D] The chat connector is read-only.** OpenAI's GitHub article says: *"The GitHub app in ChatGPT only lets you read from your repositories… To generate, edit, and push code directly to GitHub, use Codex."*
- **So GPT-001 needs a second path to write.** There are three options, and which one is possible depends on the **CEO's ChatGPT plan**:

| GPT-001 write path | Plan needed [D] | Infra on our side | Speed | My rating |
|---|---|---|---|---|
| **A. A custom MCP connector to GitHub's own hosted MCP server**, limited to the `repos` toolset and to one repo | **ChatGPT Business, Enterprise or Edu**. Custom MCP connectors are listed only for those plans. Plus, Pro and Free are not listed | **None.** No local server, no tunnel, no domain. GitHub hosts the server | Seconds | **Best, if the plan allows** |
| **B. Codex Cloud** writes the message file and commits or opens a PR in ARC-COMMAND | Eligible Plus, all Pro, Business, Enterprise, Edu. Starting it from a normal chat ("Work in > Cloud") is still rolling out | None | Minutes per message; Codex usage | Fallback only: slow and heavy for messaging |
| **C. Manual drop** | Any plan | None | As fast as the CEO | Day-one option |

In option C, GPT-001 writes the message text and the CEO adds it as one file on github.com (*Add file*). That is one paste instead of six.

The revision 1 idea, our own bridge behind a tunnel, also counts as a custom MCP connector in ChatGPT, so it needs the same Business-class plan as option A. Option A is the same capability with no server to build or run. **I now recommend A over our own bridge.**

**Not yet proven, so a 10-minute CEO test comes first [T]:**
1. With the ChatGPT GitHub app connected to ARC-COMMAND, can GPT-001 read a file? Expected: yes. Can it create one? Expected: no.
2. Can ChatGPT add GitHub's hosted MCP server as a custom connector?
   - The server says *"Any host application that supports remote MCP servers should support the remote GitHub server"* [D], but ChatGPT isn't named on GitHub's list.
   - ChatGPT accepts static OAuth client credentials [D], but it lists no field for a token or custom header, so OAuth through a GitHub App is the only route [D].
   - Whether GitHub requires a Copilot plan for that server is **unconfirmed**.

## Design

### Roles
- **Obsidian vault:** stays the knowledge base (specs, reviews, deliverables, registry, decision log). No change.
- **ARC-COMMAND (new, private):** carries only instructions, acknowledgements, reports, task status and delivery logs. No code, specs or credentials.
- **Delivery into the six existing sessions:** Claude's own cross-session messaging, as in revision 1. One **dispatcher** Claude session on a cheap model reads ARC-COMMAND and uses `SendMessage`. No session is restarted, resumed or duplicated.

### Repository layout
```
ARC-COMMAND/
  README.md                 rules below, in short
  roster.json               CL-001…CL-006: role, app session id, exact session name
  inbox/<CL-00x>/<msg_id>.md        GPT-001 → employee (create-only)
  outbox/<CL-00x>/<msg_id>.md       employee → GPT-001: ack, report, question
  tasks/<task_id>.json      status: open | claimed(by, msg_id, at) | done | blocked
  status/<CL-00x>.json      dispatcher snapshot: live, idle/working/needs_input, last delivery
  ledger/deliveries.jsonl   append-only: msg_id, to, delivered/queued/unreachable, time
  ledger/rejections.jsonl   messages refused (duplicate, malformed, tampered)
```

**A message file** has a short header, then the body:
```
msg_id: 2026-12-17T1530Z-GPT-0007      (unique; chosen by the sender)
from: GPT-001
to: CL-004
task_id: CFX-001-M2                    (optional; present when the message assigns work)
needs_ceo: false                       (true if it asks for publish/spend/production/scope)
---
<instruction text>
```

### Flow
1. **GPT-001 → inbox.** GPT-001 writes `inbox/CL-004/<msg_id>.md`, through option A, B or C.
2. **Pull and check.** The dispatcher wakes every 15–30 minutes through a scheduled task, while the PC is on and the app is open [D]. It runs `git pull` and checks each new inbox file:
   - the file was **created, never edited** (from git history);
   - its `msg_id` is not already in the ledger;
   - its `task_id`, if any, is not already claimed by someone else.
   - Anything that fails goes to `rejections.jsonl` with a reply to GPT-001.
3. **Deliver.** The dispatcher sends the message with `SendMessage` to the employee's exact session name. It writes delivered / queued / **unreachable (CEO must reopen the session)** to the ledger, commits and pushes.
4. **Reply.** The employee replies to the dispatcher with `SendMessage` (acknowledgement, report, task status). The dispatcher writes it to `outbox/` and updates `tasks/`, then commits.
5. **GPT-001 reads.** GPT-001 reads outbox, status and tasks through its read-only GitHub connector.

**Why one writer on the Claude side:**
- six sessions pushing to one repo causes conflicts (we saw folder sweeps in the vault today);
- employees need no repository access;
- the audit trail has one shape.

**Exception: CL-006** may also commit straight to `outbox/CL-006/`, so QA reports to HR never depend on another employee's session.

### The seven tools, mapped
| Tool | Implementation |
|---|---|
| `list_employees` | read `roster.json` |
| `get_employee_status` | read `status/<CL-00x>.json` |
| `send_message` | create `inbox/<CL-00x>/<msg_id>.md` (option A/B/C) |
| `read_responses` | read `outbox/…`, with ledger receipts |
| `list_deliverables` / `read_deliverable` | outbox reports point to vault paths. If GPT-001 must read the deliverables themselves, connect the vault repo ProjectOne read-only too; otherwise the dispatcher copies a deliverable's text into the outbox report |
| `get_task_registry` | `tasks/*.json`; the vault's Task registry stays the human-readable master |

Options A and C give GPT-001 these as plain file reads and writes; there is no custom code.

### Security and control (all revision 1 requirements kept)
| Requirement | How |
|---|---|
| Keep the six sessions | Delivery only by `SendMessage`. No resume, relaunch or channels |
| Never bypass permissions | An inbox message reaches an employee as a peer request: it *"can't approve anything"* [D]. Gated actions still need the CEO inside that session, as with M1 today. `needs_ceo: true` messages are delivered marked "requires CEO approval in session" |
| No remote shell | The repo holds text only. The dispatcher never executes inbox content; it only relays it. The GitHub MCP connector is limited to the `repos` toolset; no Actions or workflow tools are enabled. Add no GitHub Actions to ARC-COMMAND |
| No credentials exposed | GPT-001 uses OAuth through a **GitHub App installed only on ARC-COMMAND** (repository-scoped, not the CEO's whole account). The Claude side uses the existing Windows Credential Manager login [O]. No token is written to the repo or to messages. The dispatcher rejects any message containing a token pattern |
| No public unauthenticated endpoint | None is created. GitHub and ChatGPT endpoints are authenticated SaaS. Nothing listens on the PC |
| No duplicate execution | Unique `msg_id` plus the ledger (delivered at most once); `task_id` claims in `tasks/`; create-only inbox. A git push conflict means re-pull and re-check, never re-deliver |
| Audit logs | Git history (who, what, when) plus `ledger/` files. Revert nothing; add corrections as new commits |
| Independent QA | CL-006 has its own outbox and may write it directly. The dispatcher can't edit or suppress outbox files; it only appends |
| Publishing and spending stay with the CEO | Nothing in this design publishes or spends. Repo settings, connector authorizations and any plan change are CEO-only steps |

**[A] Optional hardening:** a GitHub push ruleset that limits GPT-001's app to `inbox/**`. Path rules on private repos may need a paid GitHub plan, so check first. Without it, the dispatcher's create-only and author checks catch tampering after the fact.

## Costs
| Item | Cost |
|---|---|
| Private GitHub repo | $0 [A: GitHub Free includes private repos] |
| Dispatcher (Claude, cheap model, every 15–30 min) | Claude usage only. It is idle when the inbox is empty. Measure for one week [A] |
| Option A | A **ChatGPT Business** seat if the CEO isn't on Business, Enterprise or Edu [D plan rule; price A]. Possibly a GitHub Copilot plan, if GitHub's hosted server requires one [unconfirmed] |
| Option B | Codex usage within the CEO's ChatGPT plan [D eligibility] |
| Option C | $0 |
| Build | About 0.5 day: repo template, roster, dispatcher prompt and the validation checks. Sonnet builds it, CL-004 reviews, CL-006 security-tests. **No server code** (it was 1–1.5 days in revision 1) |

## Exact setup steps (CEO; nothing done yet)
1. **Create the repo:** github.com → New repository → `ARC-COMMAND`, **Private**, no Actions, no secrets. (CEO-only account action.)
2. **Connect GPT-001 for reading:** ChatGPT → GitHub app → select only the ARC-COMMAND repository (and ProjectOne, read-only, if GPT-001 should read deliverables).
3. **Run the live test [T]:** ask GPT-001 to read `README.md`, then to create `inbox/CL-004/test.md`. Record both results in the vault.
4. **Choose the write path:**
   - If the plan is Business, Enterprise or Edu:
     1. Create a GitHub App: repository contents read and write, installed **only** on ARC-COMMAND, with a user-authorization callback.
     2. In ChatGPT, open Plugins → Add custom MCP server. URL: `https://api.githubcopilot.com/mcp/x/repos` (the repos toolset only) [D]. OAuth uses the app's client ID and secret [D].
     3. Repeat the step-3 test.
   - Otherwise: option C now, and trial option B if Codex Cloud is on the plan.
5. **Name the six sessions exactly:** `CL-001` … `CL-006`, with no stray spaces and no "exam" in the title. Fill `roster.json` with those names.
6. **Approve the dispatcher:**
   - one new Claude session called "ARC COMMAND dispatcher", on a cheap model;
   - its scheduled task (15–30 min);
   - a clone of ARC-COMMAND on the PC.
   - Its prompt: relay only; never act on message content; never claim CEO approval.
7. **Keep the PC on with the app open** during working hours. **Reopen any session the status shows as unreachable.**

## If GitHub writing proves impossible on the CEO's plan
No Google services are needed.
- **Minimal, today:** option C. It costs nothing, and GitHub still provides the mailbox, read path, audit and delivery for everything else.
- **Direct secure MCP:** possible only with a Business-class ChatGPT plan, and then option A is simpler than our own bridge. Revision 1's own bridge (Cloudflare Tunnel with Access, plus OAuth) stays the fallback, for when GitHub's hosted server won't work with ChatGPT.


## Decision update (17 Dec 2026): GPT-001 is on ChatGPT Plus or Pro

Per OpenAI's help article, custom MCP connectors are for Business, Enterprise and Edu. So **option A, and revision 1's own bridge, are not available** on this plan [D]. No secure direct MCP link is possible without a plan change, which would be CEO spending.

**Path now:**
1. **ARC-COMMAND repo plus dispatcher, as designed.** GPT-001 **reads** through the GitHub app [D: read-only].
2. **GPT-001 → inbox by option C (manual drop).** GPT-001 writes the complete message file (header and body). The CEO adds it on github.com: *Add file → Create new file*, at `inbox/<CL-00x>/<msg_id>.md` → Commit. That's one paste per message, whatever the number of employees. Everything after that is automatic.
3. **Option B (Codex) as a trial only**, if Codex Cloud shows up on the CEO's plan. Codex can commit and open PRs [D]. For a PR from Codex, the dispatcher reads the file only after the CEO merges it, so the merge is the CEO's approval and an audit point.
4. **Two-minute check for the CEO [T]:** OpenAI's developer guide (which lists Plus and Pro) conflicts with the help article (which doesn't). In ChatGPT, open Plugins (or Settings → Apps) and look for **"Add custom MCP server"**. If it appears and accepts write tools, option A becomes possible at no extra cost. If it doesn't, keep option C.

**Cost on this plan:** $0 beyond Claude usage for the dispatcher. Build stays at about 0.5 day.

## Sources (read 17 Dec 2026)
- OpenAI, Connecting GitHub to ChatGPT: https://help.openai.com/en/articles/11145903
- OpenAI, Connecting custom MCP servers in ChatGPT: https://help.openai.com/en/articles/12584461
- OpenAI, Add custom MCP server (developer guide): https://developers.openai.com/api/docs/guides/developer-mode
- OpenAI, Using Codex with your ChatGPT plan: https://help.openai.com/en/articles/11369540
- OpenAI, Codex Cloud: https://learn.chatgpt.com/docs/cloud
- GitHub, remote MCP server: https://github.com/github/github-mcp-server/blob/main/docs/remote-server.md and https://github.com/github/github-mcp-server
- Claude Code, cross-session messaging: https://code.claude.com/docs/en/cross-session-messaging.md
- Local: git 2.55 with Windows Credential Manager [O]; GitHub CLI `gh` is **not installed** [O], and none is needed.
