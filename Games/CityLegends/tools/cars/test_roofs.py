"""test_roofs.py (27 Dec 2026): can the player change the colour of every car's roof? Without Studio.
  table: every car of build/repair/parts has a roof answer in build/repair/roofs.json and its parts are really in the game's model
  paint: the real paintCar of src/client/CustomsClient.lua on all cars, built from build/repair/parts (test_roofs.lua): paint, second
         colour, finish and back to STOCK reach the roof; it keeps its own look until the player picks a colour, and STOCK brings every part back
  rows:  tools/cars/carfix/roofs/<car>.json fit the car (carfix.check_car)
It can't see whether a colour looks right, or whether the ids in the game changed since the parts files were written.
  python tools/cars/test_roofs.py [another CustomsClient.lua]          (needs lua 5.4 on the PATH, or LUA=path)"""
import atexit, glob, json, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(ROOT, "tools", "ui_pack"), HERE]
import luau
def read(p): return open(os.path.join(ROOT, p), encoding="utf-8").read().replace("\r\n", "\n")
bad = 0
def check(ok, what):
    global bad
    if not ok: bad += 1; print("FAIL  " + what)
num = lambda s: [float(x) for x in s.split(",")]
cars = {}
for f in sorted(glob.glob(os.path.join(ROOT, "build/repair/parts/*.txt"))):
    P = cars[os.path.basename(f)[:-4]] = []
    for l in open(f, encoding="utf-8").read().splitlines()[2:]:
        p = l.split("|")
        if len(p) > 10: P.append(dict(name=p[0], door=p[1].startswith("Door_"), colour=num(p[4]), material=p[6], variant=p[7], sa=p[8].startswith("SA"), texture=p[9].strip(), mesh=p[10].strip()))
roofs = json.loads(read("build/repair/roofs.json"))
check(len(cars) >= 58, "only %d parts files" % len(cars))
for id in sorted(set(cars) ^ set(roofs)): check(False, id + (" has no roof answer" if id in cars else " is no car"))
for id, r in roofs.items():
    check(r.get("roof") and r.get("real") and r.get("factory"), id + ": roof, real or factory is missing")
    check(r["parts"] or r["roof"] == "open" or r.get("note"), id + ": no roof part and no reason")
    for p in r["parts"]: check(any(q["name"] == p["part"] and q["mesh"] == p["mesh"] for q in cars.get(id, [])), "%s: %s %s is not in the game's model" % (id, p["part"], p["mesh"]))
import carfix
for f in sorted(glob.glob(os.path.join(HERE, "carfix", "roofs", "*.json"))):
    id = os.path.basename(f)[:-5]
    for t in carfix.check_car(id)[0]: check(False, "row %s: %s" % (id, t))
tmp = tempfile.mkdtemp(); atexit.register(shutil.rmtree, tmp, True)
def put(name, text): open(os.path.join(tmp, name + ".lua"), "w", encoding="utf-8").write(text)
src = open(sys.argv[1], encoding="utf-8").read().replace("\r\n", "\n") if len(sys.argv) > 1 else read("src/client/CustomsClient.lua")
put("CustomsClient", luau.convert(src, "CustomsClient")[0])
for d, n in (("shared", "Config"), ("shared", "Cars"), ("shared", "CarMeta"), ("client", "CarFinish")): put(n, luau.convert(read("src/%s/%s.lua" % (d, n)), n)[0])
def lua(o):
    if isinstance(o, dict): return "{" + ",".join("[%s]=%s" % (json.dumps(k), lua(v)) for k, v in o.items()) + "}"
    if isinstance(o, list): return "{" + ",".join(lua(x) for x in o) + "}"
    return json.dumps(o)
put("list", "return " + lua({id: dict(parts=P, roof=roofs.get(id, dict(parts=[]))) for id, P in cars.items()}))
exe = os.environ.get("LUA") or shutil.which("lua") or shutil.which("lua5.4") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
assert exe, "no lua 5.4"
bad += subprocess.run([exe, os.path.join(HERE, "test_roofs.lua"), tmp]).returncode != 0
print("ALL PASS" if not bad else "FAILED: %d" % bad)
sys.exit(bad != 0)
