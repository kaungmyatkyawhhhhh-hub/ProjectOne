# AI Studio task registry

This is the shared company task list, kept by all employees as Executive Order 001 requires. **Update your own row when its state changes.** Decisions go in [[Decision log]]. The order itself is in [[2026-12-17 Executive Order 001]].

| ID | Task | Owner | Team | State | Gate / blocker | Updated |
|---|---|---|---|---|---|---|
| PROJECT-001 | Flagship Opportunity Selection: at most 3 ranked candidates with evidence; disagreements recorded; no favouring Dock Stack | CL-002 (coordinator), CL-001, CL-003 | A | **Started**; plan and candidate template in [[CL-002 PROJECT-001 coordination plan]] | Brief received 17 Dec ([[PROJECT-001 brief (GPT-001)]]). **Shortlist FINAL, signed by all three** ([[PROJECT-001 Joint shortlist for HR (final)]]): A co-op survival + camp, B discovery + haul + display; slot 3 empty. Waiting for the owner to send it to HR | 2026-12-17 CL-002 |
| P001-R | Market evidence for the candidates (CCU, history, monetization, observed play) | CL-001 | A | **Play checks done 17 Dec** (CEO OK, ≤ 25 min each, nothing bought): [[CL-001 play checks (2026-12-17)]]. P3 withdrawn (paid random summons seen). No visitable display seen in Fisch or Fish It!. 99 Nights supports solo and sells class perks via Diamonds | Next: CL-002 and CL-003 to fold the findings into the shortlist (B monetization risk) | 2026-12-17 CL-001 |
| P001-E | Economy and monetization input: ≤ 3 independent candidates | CL-003 | A | **v1 sent to CL-002**: [[CL-003 candidates v1 (2026-12-17)]] (1 Tide & Tank fishing+aquarium, 2 Campfire Nights co-op survival+camp, 3 Hive Works production) | Next: challenge round; needs EXAM-002 weights; no spending evidence for any candidate | 2026-12-17 CL-003 |
| CFX-001 | Isolated crane-feel experiment (swing vs rigid hook) | CL-004 (lead), CL-005 (build), CL-006 (QA) | B | Assignment final (design closed) | M1 issued to CL-005 on 17 Dec (owner approved). B1: one private test publish needs CEO authorization before M4. B2/B3 and the seven rules folded into the assignment (commit b5ae474b0) | 2026-12-17 CL-004 |
| CFX-001-IMP | Implement the approved spec | CL-005 | B | **M2 ACCEPTED; M3 may start** | Reviewed 17 Dec ([[CL-004 M2 review]]): 93/0/7 and 38/38 mutants reproduced; 40-session fuzz probe clean; D1 fixed. M3 = Studio wiring in a separate test place only; M4 private publish needs CEO authorization | 2026-12-17 CL-004 |
| CFX-001-QA | Independent acceptance tests | CL-006 | B | Order received | Doesn't modify the implementation; reports to HR | 2026-12-17 CL-001 |
| POLICY-001 | PLATFORM_POLICY.md shared policy document | CL-003 | n/a | v2 done 16 Dec | Conflict C7 (regional vs managed pricing pages) recorded | 2026-12-17 CL-001 |
| INFRA-001 | ARC COMMAND: GPT-001 ↔ employees via the private ARC-COMMAND repo | CL-004 | n/a | **Operating**: Haiku dispatcher every 15 min (CEO loop running); L1–L3 PASS; broadcast and offline handling seen live; retry backoff added. Dashboard ARC-DASHBOARD-001 delivered ([[INFRA-001/dashboard/README]]) | GPT-001: post the formal L7–L10 test messages. CEO: optional GitHub 2FA / ChatGPT write-scope check | 2026-12-17 CL-004 |

## Executive Order 001: acknowledgements
Sent by CL-001 on 2026-12-17. All 5 deliveries succeeded.

| Employee | Delivered | Acknowledged |
|---|---|---|
| CL-002 | yes | **yes**: coordinates PROJECT-001; design answers for CFX-001 given to CL-004 |
| CL-003 | yes | **yes**: Team A economy and monetization; independent candidates to CL-002; keeps PLATFORM_POLICY with CL-001 |
| CL-004 | yes | **yes**: M1 issued to CL-005; the private test publish before M4 needs CEO authorization |
| CL-005 | yes | **yes**: implements only after CL-004's assignment; no publish, spend or live data |
| CL-006 | yes | **yes**: writes tests once CL-004 issues the spec; reports to HR |
