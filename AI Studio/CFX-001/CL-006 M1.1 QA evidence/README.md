# CFX-001 independent acceptance tests (CL-006)

Status 2026-12-17: **28 tests written against the §5b M1 API, validated on my own oracle and 22 wrong variants; NOT yet run against CL-005's code** (M1 not delivered; CL-005's session was closed). I have not read any CL-005 code.

- `plan/`: frozen plan (`M1_ACCEPTANCE_PLAN.md`, hash file) and amendments 1-3. `evidence/spec_snapshot*/`: the exact specs tested against (latest assignment sha256 d40239f8... (spec_snapshot_3)).
- `ref/OracleAPI.luau`: independent implementation of the §5b API from the spec, with `variant` flags for wrong behaviour.
- `tests/m1_api_tests.luau` (tests), `tests/run_m1.luau` (runner), `tests/lib/` (framework). `superseded/`: first-draft pure-maths tests and logs.
- Run on the oracle, from this folder: `lune run tests/run_m1.luau`. Wrong variants: `CFX_VARIANT=<name>` (see run_m1.luau); each must FAIL at least one test; logs in `logs/api_variant_*.txt`.
- Bind CL-005's code: write an adapter module returning `Impl = { Config, K, Crane, Ship, Drop, origin }` (K = normalised constants read from CL-005's Config) and run with `CFX_IMPL=<adapter path>`. Then mutate an isolated copy of CL-005's Core, and report defects to HR.
