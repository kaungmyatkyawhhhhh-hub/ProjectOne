# Phone-budget pass 4 (8 Dec): on-device guard. The x4 "phone = PC" factor is a guess, so the module now reads its own
# smoothed StepMs ON THE DEVICE and scales spark emission down when the dragon step costs more than BUDGET_MS.
import json, pathlib

E = [
    ("local POOL_MAX = 40",
     "local BUDGET_MS = 1.0 -- on-device CPU budget for ALL dragons; over it, spark emission scales down (to 30% min)\nlocal LOAD = 1\nlocal POOL_MAX = 40"),
    ("r.emitTail += dt * (r.surge > 0 and 40 or 16)", "r.emitTail += dt * (r.surge > 0 and 40 or 16) * LOAD"),
    ("r.emitWh += dt * (r.surge > 0 and 24 or 9)", "r.emitWh += dt * (r.surge > 0 and 24 or 9) * LOAD"),
    ("\tDragonAura.StepMs = DragonAura.StepMs * 0.95 + (os.clock() - t0) * 1000 * 0.05\n",
     "\tDragonAura.StepMs = DragonAura.StepMs * 0.95 + (os.clock() - t0) * 1000 * 0.05\n\tLOAD = math.clamp(BUDGET_MS / math.max(DragonAura.StepMs, 1e-3), 0.3, 1)\n"),
]

p = pathlib.Path(__file__).with_name("DragonAura.luau")
s = p.read_text(encoding="utf-8")
for old, new in E:
    c = s.count(old)
    assert c == 1, (c, old[:60])
    s = s.replace(old, new)
p.write_text(s, encoding="utf-8")
pathlib.Path(__file__).with_name("perf_edits3.json").write_text(
    json.dumps([{"old_string": o, "new_string": n} for o, n in E]), encoding="utf-8")
print("applied", len(E), len(s))
