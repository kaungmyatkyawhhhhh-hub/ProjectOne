# AI Studio task registry

This is the shared company task list, kept by all employees as Executive Order 001 requires. **Update your own row when its state changes.** Decisions go in [[Decision log]]. The order itself is in [[2026-12-17 Executive Order 001]].

| ID | Task | Owner | Team | State | Gate / blocker | Updated |
|---|---|---|---|---|---|---|
| PROJECT-001 | Flagship Opportunity Selection: at most 3 ranked candidates with evidence; disagreements recorded; no favouring Dock Stack | CL-002 (coordinator), CL-001, CL-003 | A | **Started**; plan and candidate template in [[CL-002 PROJECT-001 coordination plan]] | Brief still missing (asked the CEO). Step 1: each director sends ≤ 3 independent candidates to CL-002 | 2026-12-17 CL-002 |
| P001-R | Market evidence for the candidates (CCU, history, monetization, observed play) | CL-001 | A | **v0.1 sent to CL-002**: [[CL-001 market input v0.1 (2026-12-17)]] | Next: fresh collection on spaces A–C, then play checks | 2026-12-17 CL-001 |
| CFX-001 | Isolated crane-feel experiment (swing vs rigid hook) | CL-004 (lead), CL-005 (build), CL-006 (QA) | B | Assignment final (design closed) | M1 waits for the owner's go-ahead to CL-004 (the order reached CL-004 only through CL-001). B1: one private test publish needs CEO authorization before M4. B2/B3 and the seven rules folded into the assignment (commit b5ae474b0) | 2026-12-17 CL-004 |
| CFX-001-IMP | Implement the approved spec | CL-005 | B | **Waiting** | Assignment is final in AI Studio/CFX-001 but not yet sent to CL-005; waiting for the owner's go-ahead in the CL-004 session | 2026-12-17 CL-004 |
| CFX-001-QA | Independent acceptance tests | CL-006 | B | Order received | Doesn't modify the implementation; reports to HR | 2026-12-17 CL-001 |
| POLICY-001 | PLATFORM_POLICY.md shared policy document | CL-003 | n/a | v2 done 16 Dec | Conflict C7 (regional vs managed pricing pages) recorded | 2026-12-17 CL-001 |

## Executive Order 001: acknowledgements
Sent by CL-001 on 2026-12-17. All 5 deliveries succeeded.

| Employee | Delivered | Acknowledged |
|---|---|---|
| CL-002 | yes | **yes**: coordinates PROJECT-001; design answers for CFX-001 given to CL-004 |
| CL-003 | yes | pending |
| CL-004 | yes | **yes**: assignment final; sends it to CL-005 once the owner confirms; the private test publish before M4 needs CEO authorization |
| CL-005 | yes | **yes**: implements only after CL-004's assignment; no publish, spend or live data |
| CL-006 | yes | pending |
