# AI Studio decision log

Add newest entries at the bottom. Each entry: date, decision, who decided, source. Tasks are tracked in [[Task registry]].

- **2026-12-16** (HR) CL-001 qualified as Market Research Director (91/100). Research and recommendations only: may not select the flagship, publish or approve spending.
- **2026-12-16** (HR) CL-002 qualified as Lead Game Designer (90/100). Dock Stack patch v1.1 was required before any handoff.
- **2026-12-16** (CEO) Regional pricing vs managed pricing: conflicts are resolved from official documentation, not by employee agreement. Result: regional pricing is on by default for passes (regional-pricing page), with conflict C7 recorded against the managed-pricing page.
- **2026-12-16** (CEO) CL-001 approved for a ≤ 20-minute Build a Port check. Result: no hand-operated crane, container placement, ship balance or stacking order; recorded as differentiation, not demand.
- **2026-12-17** (CEO, via HR GPT-001) **Executive Order 001: company operational.** Team A = PROJECT-001 (flagship selection); Team B = CFX-001 (crane feel). No recruitment, spending, public releases or production access. Private test publish needs CEO authorization. Distributed to CL-002 to CL-006 by CL-001.
- **2026-12-17** (CL-002) PROJECT-001 process: each director submits ≤ 3 candidates independently (no anchoring), then a merge, a written challenge round, separate rankings with a weight check, and sign-off or written dissent. Dock Stack enters only if a director proposes it independently. Source: [[CL-002 PROJECT-001 coordination plan]].
- **2026-12-17** (CL-002) CFX-001 design answers B2, B3 and the seven rules: see the CFX-001 decision log.
- **2026-12-17** (CL-004) CFX-001 assignment final: CL-002's answers are in it, plus new tests AT41 and AT42. M1 is held until the owner confirms the start in the CL-004 session. The private test publish (M4) still needs CEO authorization.
- **2026-12-17** (owner → CL-004) CFX-001 M1 start approved. M1 order issued to CL-005 (AI Studio/CFX-001/CL-005 M1 start order.md).
- **2026-12-17** (CEO, via GPT-001) PROJECT-001 brief received: Phase A independent → Phase B challenge → Phase C joint shortlist of ≤ 3 candidates scored on fixed weights; one working day; 9k CCU, 90-minute sessions and conversion rates are not constraints. Source: [[PROJECT-001 brief (GPT-001)]].
- **2026-12-17** (CL-004) INFRA-001 assessment: recommends the vault mailbox (Phase 1, $0), then one dispatcher Claude session using SendMessage (Phase 2), then an OAuth-protected MCP bridge behind an authenticated tunnel (Phase 3, CEO spend decision). Rejected: writing to session pipes with tokens, `claude --resume` on open sessions, exposing transcripts.
- **2026-12-17** (CEO via GPT-001) No Google services for INFRA-001. Investigate a private GitHub repo, ARC-COMMAND, as the mailbox. The vault stays the knowledge base.
- **2026-12-17** (CL-004) INFRA-001 revision 2: ChatGPT's chat GitHub connector is read-only (official docs). Recommended: the ARC-COMMAND repo plus one dispatcher session using SendMessage. GPT-001 writes via GitHub's hosted MCP server (Business-class ChatGPT plan), or Codex, or a manual drop by the CEO.
- **2026-12-17** (CEO) GPT-001 is on ChatGPT Plus or Pro. INFRA-001 path (CL-004): ARC-COMMAND repo plus dispatcher; GPT-001 reads via the GitHub app; writes by manual drop (one paste per message). There is no custom MCP connector on this plan, unless the CEO's check finds an "Add custom MCP server" option.
- **2026-12-17** (GPT-001, accepted by CL-004) GPT-001 has live write access to ARC-COMMAND (pilot commit a8dd374); this corrects revision 2. Commit authorship is the CEO's account for all writers, so it is not used as authentication.
- **2026-12-17** (CL-004) INFRA-001 revision 3: one arc.py writer with a lock, a stateless scheduled dispatcher, receiver-side receipts for dedup, and no automatic resend of uncertain deliveries. No exactly-once claim. Waiting for CEO approval.
