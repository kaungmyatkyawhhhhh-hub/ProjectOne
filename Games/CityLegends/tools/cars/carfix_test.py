"""CarFix27.luau without Studio: python tools/cars/carfix_test.py   (Lua 5.4; about a minute)
A real car file (bentz_gls) and a car with doors run through the real script on stand-in parts that stand where the game's parts
stand (build/repair/parts) and wear the offline shapes. Checked: the same face counts as carfix.py, nothing moves, nothing is there twice,
a second run changes nothing, undo gives back every value, uploads that fail, twins, CutMoves before and after, one job at a time.
Not checked: what only Roblox knows (does an upload go through, does it look right)."""
import glob, json, os, struct, subprocess, sys, tempfile
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE)); sys.path[:0] = [HERE, ROOT+"/tools/ui_pack"]
import numpy as np, luau, carfix as cf, carfix_geo as geo

tmp = tempfile.mkdtemp(); put = lambda n, t: open(tmp+"/"+n, "w", encoding="utf-8", newline="\n").write(t); q = json.dumps
def lua(o): return "{"+",".join("[%s]=%s" % (q(str(k)), lua(v)) for k, v in o.items())+"}" if isinstance(o, dict) else "{"+",".join(map(lua, o))+"}" if isinstance(o, (list, tuple)) else q(o)


def car(cid):
    """parts, and the faces of all of them as floats"""
    c = geo.load(cid); c["P"].astype("<f4").tofile(tmp+"/"+cid+".bin")
    return [dict(name=p["name"], folder=p["folder"], at=p["at"], size=p["size"], colour=p["colour"], transparency=p["transparency"], variant=p["variant"], pictures=dict((x[0], x[1:]) for x in p["pictures"].split() if len(x) > 6), texture=p["texture"], mesh=p["mesh"], first=p["first"], n=p["n"]) for p in c["parts"]], c


doors = sys.argv[1] if len(sys.argv) > 1 else "audy_r8"  # (a car with doors and a name that three parts carry)
gls, G = car("bentz_gls"); two, D = car(doors)
subprocess.run([sys.executable, HERE+"/carfix.py", "pack", "bentz_gls"], check=True, stdout=subprocess.DEVNULL); put("gls.json", open(ROOT+"/build/CarFixData.luau", encoding="utf-8").read()[11:-5])
G0 = json.load(open(tmp+"/gls.json", encoding="utf-8")); [G0["ids"].setdefault(r["png"], "5") for r in G0["cars"]["bentz_gls"].get("pictures", [])]; put("gls.json", json.dumps(G0))  # (a picture that is not uploaded yet is no fault here)
# a car with doors: rows made here. A cut with a wrong count before the right one, so the right one must still find its faces. A name that is in the body and in the doors, a loose piece of a door part
names = {}
for p in D["parts"]:
    if p["n"] and not p["name"].startswith(("SeeThrough", "LampFx", "Body_Paint")): names.setdefault(p["name"], []).append(p)
twin = next(n for n, v in names.items() if len(v) >= 3 and all(x["n"] for x in v)); door = next(p for n, v in names.items() for p in v if len(v) > 1 and n != twin and p["folder"].startswith("Door") and cf.pieces(D, p)[1].shape[0] > 3); i, lo, hi, n = cf.pieces(D, door); j = int(np.argmax(np.where(n < n.sum()/2, n, 0)))
box = [*(lo[j]-.002).tolist(), *(hi[j]+.002).tolist()]; row = dict(part=door["name"], at=door["at"], mode="split", boxes=[box+[0]], look="chrome", roof=True); row["boxes"][0][6] = cf.in_boxes(D, door, row, np.zeros(door["n"], bool))[1][0]
R = dict(id=doors, paint=[10, 20, 30], cuts=[dict(row, boxes=[box+[row["boxes"][0][6]*3+9]], key="h"), row], looks=[dict(part=twin, all=True, look="satin_black", key="a"), dict(part=door["name"], at=door["at"], tint=[128, 128, 128], roughId="77", key="b"), dict(part=twin, look="hard", key="c"), dict(part="Body_Nothing", look="hard", key="d")], pictures=[dict(part=door["name"], at=door["at"], png="x.png", kind="colour", key="e"), dict(part=door["name"], at=door["at"], png="y.png", kind="normal", key="f")]); row["key"] = "g"
R["refs"] = [[p["name"], p["at"], p["size"]] for p in sorted((p for p in geo.parts(doors)[1] if p["name"] != "Hinge" and not p["name"].startswith("LampFx")), key=lambda p: -max(p["size"]))[:24]]
put("two.json", json.dumps(dict(cars={doors: R}, ids={"y.png": "4242"})))
r34, Q = car("nisun_r34"); L = next(r for r in cf.rows("nisun_r34")["cuts"] if r["mode"] == "smooth"); lp = cf.wanted(Q, L, True)[0]; lk = cf.in_boxes(Q, lp, L, np.zeros(lp["n"], bool))[0]; ln = cf.smoothed(Q, lp, lk, L.get("angle", 40))
put("r34.json", json.dumps(dict(cars={"nisun_r34": dict(id="nisun_r34", cuts=[dict(L, key="s")], refs=[[p["name"], p["at"], p["size"]] for p in sorted((p for p in geo.parts("nisun_r34")[1] if p["name"] != "Hinge" and not p["name"].startswith("LampFx")), key=lambda p: -max(p["size"]))[:24]])}, ids={})))
want = {}; used = {}; single = {}; dropped = 0; probe = None  # (rows that throw faces away make no piece; probe = the first big piece: is it where it was?)
for k, r in enumerate(cf.rows("bentz_gls")["cuts"]): p = cf.wanted(G, r, True)[0]; want[str(k+1)] = int(sum(cf.in_boxes(G, p, r, used.setdefault(id(p), np.zeros(p["n"], bool)))[1])); single[str(k+1)] = int(bool(r.get("single")))
for k, r in enumerate(cf.rows("bentz_gls")["cuts"]):
    if r.get("mode") == "drop": dropped += want.pop(str(k+1)); continue
    if not probe and r.get("mode") == "split" and want[str(k+1)] > 500: probe = [cf.wanted(G, r, True)[0]["name"], k+1]
put("data.lua", "return "+lua(dict(dropped=dropped, probe=probe, r34=r34, lit=dict(part=L["part"], n=int(lk.sum()), want={str(i+1): [round(float(x), 4) for x in v.ravel()] for i, v in zip(np.where(lk)[0], ln)}), gls=gls, two=two, doors=doors, twin=twin, twins=len(names[twin]), door=[door["name"], door["folder"], door["at"]], doorfaces=row["boxes"][0][6], want=want, single={k: 1 for k, v in single.items() if v})))
stand = open(ROOT+"/tools/moves/test_moves.lua", encoding="utf-8").read(); stand = stand[stand.index("local bad, checks"):stand.index("local make", 0) if "local make" in stand else stand.index("------------------------------------------------ the game")]
put("test.lua", "local DIR = arg[1]\n"+stand+open(HERE+"/carfix_test.lua", encoding="utf-8").read()); put("CarFix.lua", luau.convert(open(HERE+"/CarFix27.luau", encoding="utf-8").read(), "CarFix27")[0])
exe = next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), "lua"); sys.exit(subprocess.run([exe, tmp+"/test.lua", tmp]).returncode)
