# Phone-budget pass 2 (8 Dec): CPU fixes for DragonAura after the 6-rig bench read 0.54 ms (x4 phone = 2.2 ms > 1.5).
# Applies [old, new] pairs to DragonAura.luau and writes perf_edits.json for the Studio multi_edit.
import json, pathlib

E = [
    # 1) sample(): pieces go head -> tail with growing arc, so carry the search index instead of rescanning the path
    ("local function sample(r: Rig, back: number): (Vector3, Vector3)\n\tlocal n = #r.hist\n\tlocal want = r.dist[n] - back\n\tfor i = n, 2, -1 do",
     "local function sample(r: Rig, back: number, j: number?): (Vector3, Vector3, number)\n\tlocal n = #r.hist\n\tlocal want = r.dist[n] - back\n\tfor i = math.min(j or n, n), 2, -1 do"),
    ("\t\t\treturn a:Lerp(b, f), (b - a).Unit\n",
     "\t\t\treturn a:Lerp(b, f), (b - a).Unit, i\n"),
    ("\treturn a - dir * (r.dist[1] - want), dir\nend",
     "\treturn a - dir * (r.dist[1] - want), dir, 2\nend"),
    ("\t\tlocal pos, dir = sample(r, r.arcs[i] * r.scale)\n",
     "\t\tif i > 1 and r.arcs[i] < r.arcs[i - 1] then j = #r.hist end -- (arcs grow head -> tail; reset if not)\n\t\tlocal pos, dir\n\t\tpos, dir, j = sample(r, r.arcs[i] * r.scale, j)\n"),
    ("\tlocal parts = table.create(n + #r.followers) :: { BasePart }\n",
     "\tlocal parts = table.create(n + #r.followers) :: { BasePart }\n\tlocal j = #r.hist\n"),
    # 2) path points at least 0.08 studs apart (was 0.02): 4x shorter history, same look (pieces lerp between points)
    ("if n > 0 and (p - r.hist[n]).Magnitude < 0.02 then return end",
     "if n > 0 and (p - r.hist[n]).Magnitude < 0.08 then return end"),
    # 3) quality(): pcall + string parse once a second, not every frame
    ("\tlocal q = quality()\n\tfor ch, r in rigs do",
     "\tif t0 - qAt > 1 then qAt, qVal = t0, quality() end\n\tlocal q = qVal\n\tfor ch, r in rigs do"),
    ("local function step(dt: number)\n",
     "local qAt, qVal = -1, 10\nlocal function step(dt: number)\n"),
    # 4) measure(): yours every 2 s, others every 5 s; corner table made once, not per part
    ("if os.clock() - r.measuredAt > 2 then measure(r) end",
     "if os.clock() - r.measuredAt > (r.isLocal and 2 or 5) then measure(r) end"),
    ("\t\t\tfor _, s in { Vector3.new(1, 1, 1), Vector3.new(-1, 1, 1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1),\n\t\t\t\tVector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, -1, -1) } do",
     "\t\t\tfor _, s in CORNERS do"),
    ("local function measure(r: Rig)\n",
     "local CORNERS = { Vector3.new(1, 1, 1), Vector3.new(-1, 1, 1), Vector3.new(1, -1, 1), Vector3.new(1, 1, -1),\n\tVector3.new(-1, -1, 1), Vector3.new(-1, 1, -1), Vector3.new(1, -1, -1), Vector3.new(-1, -1, -1) }\nlocal function measure(r: Rig)\n"),
]

p = pathlib.Path(__file__).with_name("DragonAura.luau")
s = p.read_text(encoding="utf-8")
for old, new in E:
    c = s.count(old)
    assert c == 1, (c, old[:60])
    s = s.replace(old, new)
p.write_text(s, encoding="utf-8")
pathlib.Path(__file__).with_name("perf_edits.json").write_text(
    json.dumps([{"old_string": o, "new_string": n} for o, n in E], indent=1), encoding="utf-8")
print("applied", len(E))
