# Amendment 5 (2026-12-17): run on CL-005 M1.1 (after GPT-001 msg GPT-CFX-QA-M11-001); CL-005 code first read AFTER the 28 frozen tests existed

1. Frozen M1 set hash at first run: `2c55fb6e5b8bab97a65b9842c12f4d07312284f254fb77a1b45a370001c52a13` (copy: logs/m1_api_tests.FROZEN_before_amendment5.luau). First run on CL-005 M1.1: 28 of 28 pass (logs/cl005_m11_run1.txt).
2. Post-freeze additions (separate file tests/m11_extra_tests.luau): D1-a/b/c (swing off during ease), RK-a/b/c (rockUnsafe, added to §5b after my freeze), CFG-a (Config baseline). Assignment sha256 now 0b30450f... (spec_snapshot_4).
3. **Harness gap found by my own mutation run:** AT28-c compared |theta| with the clamp read from CL-005's Config, so mutant K01 (clamp 0.7) survived. Fixed: spec literal 0.6 + CFG-a. Result on CL-005 unchanged; everything re-validated (oracle 35/35; 25 wrong variants each caught; mutation 57/59, the 2 survivors are equivalent under the spec wording).
4. Oracle variant `swing_leak` lost its fault when I added the D1 fix to the oracle; noticed because the variant suddenly passed everything; repaired.
5. Adapter reads CFX_SRC so the mutation run can point at isolated copies; default = manifest-verified original.
