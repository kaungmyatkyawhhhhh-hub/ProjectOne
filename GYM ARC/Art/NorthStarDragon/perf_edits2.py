# Phone-budget pass 3 (8 Dec): split bench showed YOUR dragon = 0.33 of 0.44 ms, i.e. the sparks
# (~25/s, each Clone + Parent + Destroy). Pool the spark parts per rig: a dead spark goes Transparency 1 and back
# into its rig's pool. Applies to DragonAura.luau and writes perf_edits2.json for the Studio multi_edit.
import json, pathlib

E = [
    ("type Spark = { part: BasePart, pos: Vector3, vel: Vector3, rot: CFrame, spin: Vector3, age: number, life: number, base: Vector3, grow: boolean }",
     "type Spark = { part: BasePart, pos: Vector3, vel: Vector3, rot: CFrame, spin: Vector3, age: number, life: number, base: Vector3, grow: boolean, pool: { BasePart } }\nlocal POOL_MAX = 40 -- dead spark parts kept per dragon for reuse (Clone + Destroy per spark was most of the CPU)"),
    ("\tlocal p = tpl:Clone()\n\tp.Color = color\n",
     "\tr.pool = r.pool or {}\n\tlocal p = table.remove(r.pool) or tpl:Clone()\n\tp.Color = color\n"),
    ("\tp.Parent = r.model\n\ttable.insert(sparks, {\n\t\tpart = p, pos = pos, vel = vel, age = 0, life = life, base = base, grow = grow == true,",
     "\tif p.Parent ~= r.model then p.Parent = r.model end\n\ttable.insert(sparks, {\n\t\tpart = p, pos = pos, vel = vel, age = 0, life = life, base = base, grow = grow == true, pool = r.pool,"),
    ("\t\tif s.age >= s.life or not s.part.Parent then\n\t\t\ts.part:Destroy()\n",
     "\t\tif s.age >= s.life or not s.part.Parent then\n\t\t\tif s.part.Parent and #s.pool < POOL_MAX then\n\t\t\t\ts.part.Transparency = 1\n\t\t\t\ttable.insert(s.pool, s.part)\n\t\t\telse\n\t\t\t\ts.part:Destroy()\n\t\t\tend\n"),
]

p = pathlib.Path(__file__).with_name("DragonAura.luau")
s = p.read_text(encoding="utf-8")
for old, new in E:
    c = s.count(old)
    assert c == 1, (c, old[:60])
    s = s.replace(old, new)
p.write_text(s, encoding="utf-8")
pathlib.Path(__file__).with_name("perf_edits2.json").write_text(
    json.dumps([{"old_string": o, "new_string": n} for o, n in E]), encoding="utf-8")
print("applied", len(E), len(s))
