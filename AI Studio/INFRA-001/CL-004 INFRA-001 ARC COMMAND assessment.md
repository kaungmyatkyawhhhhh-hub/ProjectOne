# INFRA-001: ARC COMMAND, infrastructure assessment (read-only)

- **Author:** CL-004
- **Date:** 17 Dec 2026
- **Status:** assessment only. Nothing has been installed, built, bought or changed. No session was restarted, resumed or messaged during the assessment.

**Labels:**
- **[O]** = observed on this PC today.
- **[D]** = official documentation read today (sources at the end).
- **[A]** = assumption; must be checked before building.

## Answer in one paragraph

GPT-001 (ChatGPT) runs in the cloud. Our six employees are Claude Desktop sessions on the CEO's PC, and they talk over local named pipes that nothing outside the PC can reach. The only documented, permission-safe way into an *already open* session is Claude's own cross-session messaging, sent by another Claude session.

So the smallest reliable integration has three parts:
- **the vault as the mailbox and audit log** (it is already shared and already in git);
- **a small read-only bridge** that GPT-001 can query;
- **one dispatcher Claude session** that carries GPT-001's messages into the six sessions.

GPT-001 never touches the sessions directly, and Claude Code's permission rules stay in force. Phase 1 (read access) costs nothing. Phase 2 (GPT-001 sends messages) needs a CEO decision on the ChatGPT plan and on one secured public endpoint.

## Findings (the 7 questions)

### 1. How cross-session messaging works today
- **[D][O] Transport is local only.** On Windows each session has a per-session **named pipe** (ours look like `\\.\pipe\LOCAL\cc-msg-…`). Same-machine messages "never [go] through Anthropic servers".
- **[D] How a message is handled on arrival:**
  - It arrives as a new turn, or is queued until the session's current work finishes.
  - Delivery is in the target's inbox, not confirmed as read.
  - A message **can't approve anything**: "a message from another session never counts as your consent".
- **[D][O] Permission modes:** a receiver may **hold** a message for the owner's approval when the two sessions run in different permission modes. The hold expires after 5 minutes by default, and the Desktop app can't show that approval dialog.
- **[O] Real example:** today the auto-mode safety check blocked one relayed instruction (CL-004 → CL-005 "start M1") until the CEO said yes in CL-004's own session. That is the control we must keep.
- **[D][O] No audit log is kept** beyond each session's own transcript.

### 2. How the six sessions are identified and addressed
**[O]** The app gives each session a stable id. Messages address it by its title (the `name`), or by its `local_…` id.

| Employee | App session id | Live now? (app holds the process) |
|---|---|---|
| CL-001 | local_516d108b-35ed-42b7-b9c5-827a4af64039 | no; **needs_input** |
| CL-002 | local_b60d7ab3-d653-4c90-811b-33c53762dc7d | no |
| CL-003 | local_a9fae0bd-23c6-4bfd-82dc-73c900744ca6 | no; **needs_input** |
| CL-004 | local_63000613-8cd8-4a95-9ad3-24cc062aa0e0 | yes |
| CL-005 | local_11af3edb-858d-4d92-89ea-f004931a91c2 | yes |
| CL-006 | local_0da3baba-430d-42b6-99a7-09ecc1d089f1 | yes |

**Titles are not unique-safe.** Three of them contain a stray space ("CL -004") and two still say "exam". **[O]** Sends by title failed today whenever a session wasn't live ("No agent named … is reachable").

### 3. Can messages be sent programmatically to active sessions?
- **From another Claude session: yes.** Use `SendMessage`, or the app's `send_message` tool, which reports delivered / queued / unconfirmed **[D][O]**.
- **From a non-Claude process: only through an undocumented low-level path.** It would mean writing to a session's socket with its private token **[D]**. That token sits in `~/.claude/sessions/*.key` and `~/.claude/daemon/*.key` **[O]**. **Rejected:** it means handling auth tokens and bypassing the app's controls.
- **`claude --resume <id>` from the command line: rejected.** If the session is already open, it "starts a copy" **[D]**, which is exactly the duplicate execution we must prevent.
- **Not-live sessions (CL-001/002/003 right now) can't receive anything** until the CEO reopens them. Whether the app's own `send_message` wakes a stopped session is **[A] untested**; I didn't try, so as not to interrupt work.

### 4. Can responses and task completion be retrieved programmatically?
- **[O] Yes, but only from inside Claude.** The app's `list_sessions` / `get_session` give state (idle, working, needs_input, live) and `list_events` gives the recent transcript. Raw transcripts are JSONL files under `~/.claude/projects/…` (8–13 MB each).
- **Don't expose transcripts to GPT-001.** They contain everything, including local paths and tool output. **Use deliberate replies written to the vault instead**: smaller, intentional and auditable.

### 5. How the shared vault can be accessed safely
- **[O]** `C:\ObsidianOne\Claude+Obsidian` is a git repo whose origin is the GitHub repo **ProjectOne**, using Windows Credential Manager (no token stored in the repo).
- `AI Studio/` already holds the Task registry, the Decision log and the CFX-001 and PROJECT-001 folders.
- **[O] Risks:**
  - Several sessions commit at once (CL-001's `git add "AI Studio"` swept in my files today).
  - The vault also holds unrelated GYM ARC work and personal notes.
- **Safe pattern:**
  - GPT-001 gets **read-only access to `AI Studio/` only**.
  - Writes go through one writer (the bridge or the dispatcher).
  - Every employee commits only its own paths (`git add <own files>`, never a folder sweep).
- **[A]** Whether ProjectOne is private must be checked. If it is public, Phase 1 is fine but personal notes must not live there.

### 6. Can an MCP server or local API bridge expose this?
**[D] Yes, on the ChatGPT side.** ChatGPT developer mode accepts custom **remote** MCP servers over SSE or streaming HTTP, with OAuth or no auth.
- **Write tools need a confirmation in ChatGPT** each time.
- **Plan eligibility conflicts across OpenAI's pages:**
  - the guide lists Plus, Pro, Business, Enterprise and Edu;
  - the help centre says full write support is rolling out to **Business, Enterprise and Edu**.
- **[A] Check the CEO's plan before Phase 2.**

**Local only, not reachable by ChatGPT.** A ChatGPT connector must be an HTTPS endpoint on the internet. A local bridge therefore needs a tunnel, **and** the tunnel must sit behind authentication.

**Claude-side "channels" [D]** (MCP servers that push events into a session) only attach when a session is **launched** with `--channels`, in the CLI. They don't attach to our existing Desktop sessions without a restart. **Rejected for now.**

### 7. Can the existing sessions be kept without restarting or duplicating them?
**Yes**, if:
- delivery stays with Claude's own messaging;
- nobody runs `claude --resume` on an open session;
- no channel or relaunch is required.

The only manual step that stays is the CEO reopening a session that isn't live. The bridge reports these as "not reachable: needs CEO".

## Recommended architecture (smallest reliable)

```
GPT-001 (ChatGPT, cloud)
   |  HTTPS + OAuth (Phase 2)   /   GitHub read connector (Phase 1)
   v
ARC COMMAND bridge  (tiny MCP server on the CEO's PC, 127.0.0.1 only,
   |                reached through an authenticated tunnel)
   |  reads/writes ONLY  AI Studio/  in the vault (git = audit log)
   v
Vault: AI Studio/Mailbox/{inbox,outbox,ledger}/ + Task registry + deliverables
   ^                                   |
   |  replies (employees write)        |  new inbox item
   |                                   v
Six employee sessions  <-- SendMessage --  ARC COMMAND dispatcher (one Claude session,
 (unchanged, never restarted)               Haiku, wakes on a schedule; delivers each
                                            message once; records status + receipts)
```

**The seven tools:**

| Tool | What it does | Writes? |
|---|---|---|
| `list_employees` | The six employees, their roles and session ids, from a fixed roster file in the vault | no |
| `get_employee_status` | The last status snapshot the dispatcher wrote: live, idle/working/needs_input, last activity, open tasks | no |
| `send_message` | Appends one message file to `Mailbox/inbox/<CL-00x>/` with a unique `msg_id` and optional `task_id`, then commits. It never reaches a session directly | yes (vault only) |
| `read_responses` | Lists and reads `Mailbox/outbox/` replies, by employee, `msg_id` or since a time | no |
| `list_deliverables` | Lists files under the agreed deliverable folders in `AI Studio/` | no |
| `read_deliverable` | Reads one file. The path must resolve inside `AI Studio/`; no `..`, no other folders | no |
| `get_task_registry` | Returns `Task registry.md` and `Decision log.md` | no |

**How the requirements are met:**

| Requirement | How |
|---|---|
| Keep all six sessions | Delivery only by Claude's own SendMessage. No resume, no relaunch, no channels |
| Never bypass permission controls | Relayed messages are peer requests by design and can't approve anything [D]. Gated actions still need the CEO in that session (as with M1 today). The bridge never touches session sockets or `.key` files |
| No remote shell | The bridge has 7 fixed tools: 6 read files in `AI Studio/`, 1 appends a message file. No exec, no arbitrary paths, no git push of arbitrary content |
| No credentials exposed | The bridge holds no Claude or GitHub token. The tunnel and OAuth secrets stay in the tunnel provider. Transcripts and `~/.claude` are never served |
| No public unauthenticated endpoint | The bridge binds to 127.0.0.1. The only way in is through an authenticated tunnel (identity check at the edge) **and** OAuth in the bridge. A quick anonymous tunnel is forbidden |
| No duplicate task execution | Each message has a `msg_id`, plus a `task_id` when it carries work. The dispatcher records every delivery in `Mailbox/ledger.jsonl` and never re-delivers a `msg_id`. A `task_id` that is already claimed in the registry is refused and bounced back to GPT-001 |
| Audit log | Every inbox, outbox and ledger change is a git commit with author and time. The bridge also appends one line per call (tool, caller, msg_id, result; no content) to `Mailbox/audit.jsonl` |
| Independent QA authority | CL-006 replies go to the outbox unfiltered. No tool can edit or delete another's message. CL-004 has no extra rights over CL-006's reports |
| Publishing and spending stay with the CEO | No tool publishes, spends or changes accounts. A message that asks for that is delivered marked "needs CEO approval in session", and employees keep the existing gates |

## Phased plan, cost and effort

| Phase | What | Cost | Build effort |
|---|---|---|---|
| **1. Read access (recommended now)** | Mailbox folders and a roster file in the vault; employees write replies to `outbox/`. GPT-001 reads `AI Studio/` through ChatGPT's GitHub connector (read-only) [A: available on the CEO's plan]. Sending stays manual: the CEO pastes a GPT-001 message once into the dispatcher session, which fans it out | $0 | ~0.5 day |
| **2. Dispatcher** | One Claude session ("ARC COMMAND dispatcher") on a cheap model, woken by a scheduled task every 15–30 min while the app is open. It does nothing when the inbox is empty; otherwise it delivers, records receipts and writes the status snapshot | Claude usage only; small per run [A: measure for one week] | ~0.5 day |
| **3. GPT-001 sends directly** | The MCP bridge (≈300 lines, Python or Node) with the 7 tools, plus Cloudflare Tunnel with Cloudflare Access (identity login), plus OAuth in the bridge | Tunnel and Access: free tier [A: verify]. A domain on Cloudflare: about $10–15/year [A]. ChatGPT: **possibly a Business seat** if write connectors need it [A] | ~1–1.5 days build, plus a CL-006 security test |

Total to full ARC COMMAND: **about 2–2.5 days** of Sonnet work, reviewed by CL-004 and security-tested by CL-006. Phases 1 and 2 involve no spending.

## Exact setup requirements (for the CEO to decide; nothing done yet)

1. **Decide the scope:** Phase 1 only, Phases 1–2, or all three. Phase 3 involves spending (a domain, possibly a ChatGPT plan change), so it needs **CEO authorization**.
2. **Check:**
   - (a) the ChatGPT plan, and whether developer-mode write connectors are enabled on it;
   - (b) whether GitHub repo **ProjectOne** is private;
   - (c) that the GitHub connector in ChatGPT can be limited to that repo.
3. **Rename the six sessions** to exact, unique names (`CL-001` … `CL-006`), without the stray spaces or "exam". Renaming is a sidebar action and changes nothing else.
4. **Keep the PC on with the app open** during working hours. Scheduled tasks and messages only run then [D].
5. **Reopen not-live sessions when the status shows "needs CEO".** Nobody else may resume them.
6. **Phase 3 only:**
   - a Cloudflare account and domain;
   - `cloudflared` installed as a Windows service;
   - an Access policy allowing only the CEO's identity;
   - OAuth client details entered in ChatGPT's connector settings.
   - These are account and credential steps the CEO does personally; employees never handle those secrets.
7. **Vault rule for everyone:** commit only your own files, never `git add` a whole folder.

## Not recommended (and why)
- **Writing to session pipes with tokens from `~/.claude`:** credential handling plus an undocumented interface. It breaks two requirements.
- **`claude --resume`, `--bg` or `--channels` on existing sessions:** it creates copies or needs restarts.
- **Exposing transcripts or `list_events` to GPT-001:** over-shares and isn't auditable.
- **Letting GPT-001 messages count as CEO approval:** Claude Code won't, and we shouldn't try.

## Open uncertainties
1. The ChatGPT plan's support for write tools (conflicting OpenAI pages).
2. Whether the app's `send_message` revives a stopped session (untested on purpose).
3. Dispatcher token cost per day (measure in Phase 2).
4. The visibility of the ProjectOne repo.
5. Channels are a research preview and may later allow attaching to running sessions; re-check before Phase 3.

## Sources (read 17 Dec 2026)
- Cross-session messaging: https://code.claude.com/docs/en/cross-session-messaging.md
- Channels: https://code.claude.com/docs/en/channels.md and https://code.claude.com/docs/en/channels-reference.md
- ChatGPT developer mode: https://developers.openai.com/api/docs/guides/developer-mode
- ChatGPT help, developer mode and MCP connectors: https://help.openai.com/en/articles/12584461-developer-mode-and-full-mcp-connectors-in-chatgpt
- Local observations: the app's session list, `claude --help` (Claude Code 2.1.322), the `~/.claude` layout (file names only; no key contents read), and the vault's git remote.
