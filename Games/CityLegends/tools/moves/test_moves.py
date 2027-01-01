"""test_moves.py (27 Dec 2026): the moving car parts and the lamp behaviour without Studio.
  table: every row of tools/cars/cut_moves.json and src/client/CarMovesData.lua: the car exists, the boxes lie inside it, the parts
         it is cut from are really in Studio (build/moves/parts_in_studio.txt), the hinges are at the car
  rules and pictures: test_moves.lua drives all cars on a fake clock (wing, air brake, wipers, pedals, paddles, pop-up lamps, unlock
         show, bulbs and LEDs) with the hooks of build/moves/moves_hooks.py in CarLamps
It can't see whether a cut looks right: CutMoves.check in Studio counts, your eyes do the rest.
  python tools/moves/test_moves.py          (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, glob, json, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(ROOT, "tools", "ui_pack"), os.path.join(ROOT, "build", "moves")]
import luau
import moves_hooks
def read(p): return open(os.path.join(ROOT, p), encoding="utf-8").read().replace("\r\n", "\n")
bad = 0
def check(ok, what):
    global bad
    if not ok: bad += 1; print("FAIL  " + what)
cut = json.loads(read("tools/cars/cut_moves.json"))
parts, cur = {}, None
for l in read("build/moves/parts_in_studio.txt").splitlines():
    if l.startswith("#"): cur = parts.setdefault(l[1:].strip().replace("@doors", ""), {})
    elif l:
        n, c, s = l.split("|"); c, s = [float(x) for x in c.split()], [float(x) for x in s.split()]
        cur.setdefault(n, []).append([c[i] - s[i] / 2 for i in range(3)] + [c[i] + s[i] / 2 for i in range(3)])
cars, gone = read("src/shared/Cars.lua"), []
for id, d in cut.items():
    check(id in parts and re.search(r"\b%s\b" % id, cars), id + " is no car")
    P = parts.get(id, {}); every = [b for l in P.values() for b in l]
    lo, hi = [min(b[i] for b in every) for i in range(3)], [max(b[i + 3] for b in every) for i in range(3)]
    check(len(d["refs"]) >= 3, id + " has too few parts to find its place by")
    for r in d["refs"]: check(r[0] in P, "%s: its place is found by %s, which is not in Studio" % (id, r[0]))
    for r in d["rows"]:
        t = "%s %s" % (id, r["what"] or r.get("name"))
        check(all(lo[i] - .6 <= r["piv"][i] <= hi[i] + .6 for i in range(3)), t + ": the hinge is not at the car")
        check(not re.search("badge|logo|emblem|lettering", r.get("name", ""), re.I), t + ": CarSkin removes that name")
        for n in r.get("parts", []): check(n in P, "%s: %s is not in Studio" % (t, n))
        for b in r.get("boxes", []):
            check(all(b[i] <= b[i + 3] for i in range(3)) and all(b[i] >= lo[i] - .12 and b[i + 3] <= hi[i] + .12 for i in range(3)), t + ": a box outside the car")
            if len(b) > 7 and b[7] and not any(re.sub(r"(_p\d+)?(\.\d+)?$", "", n) == re.sub(r"(_p\d+)?(\.\d+)?$", "", b[7]) for n in P): gone.append("%s %s" % (t, b[7]))
    for r in d["rows"]: # (CutMoves looks in the parts whose own box holds the row's box)
        L = [b for b in r.get("boxes", []) if b[6] > 0]
        held = sum(b[6] for b in L if any(all(q[i] <= b[i] + .03 and q[i + 3] >= b[i + 3] - .03 for i in range(3)) for q in every))
        check(held >= .75 * sum(b[6] for b in L), "%s %s: no part in Studio holds it" % (id, r["what"] or r.get("name")))
if gone: print("parts with another name in Studio now (CutMoves then goes by the box and the number of faces): %d\n  %s" % (len(gone), "\n  ".join(sorted(set(gone))[:12])))
print("table: %d cars, %d rows, %d boxes" % (len(cut), sum(len(d["rows"]) for d in cut.values()), sum(len(r.get("boxes", [])) for d in cut.values() for r in d["rows"])))
tmp = tempfile.mkdtemp(); atexit.register(shutil.rmtree, tmp, True)
def put(name, text): open(os.path.join(tmp, name + ".lua"), "w", encoding="utf-8").write(text)
lamps = read("src/client/CarLamps.lua")
for f, old, new in moves_hooks.HOOKS:
    if f.endswith("CarLamps.lua") and new not in lamps and "LampLife.popBeam(c, if c.day" not in new.replace("LampLife.popBeam(c, CarLamps.shown(c.id, beam))", "LampLife.popBeam(c, if c.day" if "LampLife.popBeam(c, if c.day" in lamps else "x"): # (the pop-up hook is in, with day lamps)
        check(lamps.count(old) == 1, "hook does not fit CarLamps any more: " + old.strip().splitlines()[0]); lamps = lamps.replace(old, new)
put("CarLamps", luau.convert(lamps, "CarLamps")[0])
for n in ("MoveState", "CarMoves", "CarMovesData", "LampLife"): put(n, luau.convert(read("src/client/%s.lua" % n), n)[0])
put("CutMoves", luau.convert(read("tools/cars/CutMoves.luau"), "CutMoves")[0])
def lua(o):
    if isinstance(o, dict): return "{" + ",".join("%s=%s" % (k, lua(v)) for k, v in o.items()) + "}"
    if isinstance(o, list): return "{" + ",".join(lua(x) for x in o) + "}"
    return json.dumps(o)
# the new insides (28 Dec): their pieces come with CabinPlace27, hinges measured by tools/cabins/moves.py; in studs here
sys.path.insert(0, os.path.join(ROOT, "tools", "cabins")); import moves
for id, h in moves.hinges(write=False).items():
    if not re.search(r"^\t%s = \{" % id, read("src/client/CarMovesData.lua"), re.M) and id != "nisun_gtr_nismo": print("not in the game yet:", id); continue
    if id in cut: gone_ = {w for w, _ in h["hinge"].values()}; cut[id]["rows"] = [r for r in cut[id]["rows"] if r["what"] not in gone_] # (the old inside's pieces are gone)
    size = {q["file"]: (q["centre"], q["size"]) for q in json.loads(read("imports/sync/cabins27/%s.json" % id))["parts"]}
    for f, (what, piv) in h["hinge"].items():
        c, z = size[f]; box = [3 * (c[i] - z[i] / 2) for i in range(3)] + [3 * (c[i] + z[i] / 2) for i in range(3)]
        cut.setdefault(id, {"refs": [], "rows": []})["rows"].append({"what": what, "piv": [3 * x for x in piv], "boxes": [box + [0, f]], "fresh": True})
        check(what in h["rows"], "%s %s has no row" % (id, what))
put("cut", "return " + lua(cut))
exe = os.environ.get("LUA") or shutil.which("lua") or shutil.which("lua5.4") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
assert exe, "no lua 5.4"
bad += subprocess.run([exe, os.path.join(HERE, "test_moves.lua"), tmp, os.path.join(HERE, "test_cut.lua")]).returncode != 0
print("ALL PASS" if not bad else "FAILED: %d" % bad)
sys.exit(bad != 0)
