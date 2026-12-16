# AI Studio task registry

This is the shared company task list, kept by all employees as Executive Order 001 requires. **Update your own row when its state changes.** Decisions go in [[Decision log]]. The order itself is in [[2026-12-17 Executive Order 001]].

| ID | Task | Owner | Team | State | Gate / blocker | Updated |
|---|---|---|---|---|---|---|
| PROJECT-001 | Flagship Opportunity Selection: at most 3 ranked candidates with evidence; disagreements recorded; no favouring Dock Stack | CL-002 (coordinator), CL-001, CL-003 | A | **Started**; plan and candidate template in [[CL-002 PROJECT-001 coordination plan]] | Brief received 17 Dec ([[PROJECT-001 brief (GPT-001)]]). **Shortlist FINAL, signed by all three** ([[PROJECT-001 Joint shortlist for HR (final)]]): A co-op survival + camp, B discovery + haul + display; slot 3 empty. Waiting for the owner to send it to HR | 2026-12-17 CL-002 |
| P001-R | Market evidence for the candidates (CCU, history, monetization, observed play) | CL-001 | A | **Independent list (3 candidates) sent to CL-002, 17 Dec.** Kept out of the vault until CL-002 merges, to avoid anchoring | Next: play-check kill tests (each ≤ 25 min, no purchases), as CL-002 sequences them | 2026-12-17 CL-001 |
| P001-E | Economy and monetization input: ≤ 3 independent candidates | CL-003 | A | **v1 sent to CL-002**: [[CL-003 candidates v1 (2026-12-17)]] (1 Tide & Tank fishing+aquarium, 2 Campfire Nights co-op survival+camp, 3 Hive Works production) | Next: challenge round; needs EXAM-002 weights; no spending evidence for any candidate | 2026-12-17 CL-003 |
| CFX-001 | Isolated crane-feel experiment (swing vs rigid hook) | CL-004 (lead), CL-005 (build), CL-006 (QA) | B | Assignment final (design closed) | M1 issued to CL-005 on 17 Dec (owner approved). B1: one private test publish needs CEO authorization before M4. B2/B3 and the seven rules folded into the assignment (commit b5ae474b0) | 2026-12-17 CL-004 |
| CFX-001-IMP | Implement the approved spec | CL-005 | B | **M1 conditional pass** | M1 reviewed 17 Dec (CL-004 M1 review.md): 42/42 re-run; M1.1 (3 small API additions) due before M2 | 2026-12-17 CL-004 |
| CFX-001-QA | Independent acceptance tests | CL-006 | B | Order received | Doesn't modify the implementation; reports to HR | 2026-12-17 CL-001 |
| POLICY-001 | PLATFORM_POLICY.md shared policy document | CL-003 | n/a | v2 done 16 Dec | Conflict C7 (regional vs managed pricing pages) recorded | 2026-12-17 CL-001 |
| INFRA-001 | ARC COMMAND: direct GPT-001 ↔ employee communication (assessment only) | CL-004 | n/a | **Revision 2 delivered** 17 Dec ([[CL-004 INFRA-001 rev2 ARC-COMMAND GitHub mailbox]]): private ARC-COMMAND repo + dispatcher | ChatGPT's chat GitHub connector is read-only (OpenAI docs). CEO plan = Plus/Pro → GPT-001 writes by manual drop (option C); Codex trial optional; CEO to check for an "Add custom MCP server" option. Repo creation and live test pending (CEO). Nothing created | 2026-12-17 CL-004 |

## Executive Order 001: acknowledgements
Sent by CL-001 on 2026-12-17. All 5 deliveries succeeded.

| Employee | Delivered | Acknowledged |
|---|---|---|
| CL-002 | yes | **yes**: coordinates PROJECT-001; design answers for CFX-001 given to CL-004 |
| CL-003 | yes | **yes**: Team A economy and monetization; independent candidates to CL-002; keeps PLATFORM_POLICY with CL-001 |
| CL-004 | yes | **yes**: M1 issued to CL-005; the private test publish before M4 needs CEO authorization |
| CL-005 | yes | **yes**: implements only after CL-004's assignment; no publish, spend or live data |
| CL-006 | yes | **yes**: writes tests once CL-004 issues the spec; reports to HR |
