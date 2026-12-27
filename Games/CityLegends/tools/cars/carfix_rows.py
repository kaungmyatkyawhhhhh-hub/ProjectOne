"""Would Studio take every repair row?   python tools/cars/carfix_rows.py [ids]     (all cars: about 6 minutes, so give a few ids per call)
Runs the real CarFix27.luau in Lua over a stand-in of each car, check only. The stand-in's shapes are stretched onto the game's boxes, exactly as Studio
does it, so this finds rows whose counts are right in carfix.py and wrong in Studio (28 Dec 2026: the borrowed wheel of the GLS). A part our copy knows no shape of
(empty) is only said, not counted. Exit 1 when a row is refused."""
import glob, json, os, subprocess, sys, tempfile
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE)); sys.path[:0] = [HERE, ROOT+"/tools/ui_pack"]
import numpy as np, luau, carfix as cf, carfix_geo as geo
tmp = tempfile.mkdtemp(); put = lambda n, t: open(tmp+"/"+n, "w", encoding="utf-8", newline="\n").write(t); q = json.dumps
def lua(o): return "{"+",".join("[%s]=%s" % (q(str(k)), lua(v)) for k, v in o.items())+"}" if isinstance(o, dict) else "{"+",".join(map(lua, o))+"}" if isinstance(o, (list, tuple)) else q(o)

ids = sys.argv[1:] or sorted({os.path.basename(f)[:-5] for f in glob.glob(cf.DATA+"**/*.json", recursive=True)}-{"ids", "sources"}); cars, note, empty = {}, [], {}
for cid in ids:
    c = geo.load(cid); R = cf.rows(cid); R.pop("left", None)
    for k in ("looks", "cuts", "pictures"):
        for n, r in enumerate(R.get(k, [])): r["key"] = k+str(n)
    gone = set(geo.source(cid).get("changed", [])); P = [p for p in geo.parts(cid)[1] if p["name"] != "Hinge" and not p["name"].startswith("LampFx")]
    R["refs"] = [[p["name"], p["at"], p["size"]] for p in sorted((p for p in P if p["name"] not in gone), key=lambda p: -max(p["size"]))[:24]]
    put(cid+".json", json.dumps(dict(cars={cid: R}, ids={r["png"]: "5" for r in R.get("pictures", [])})))
    part = lambda p: dict(name=p["name"], folder=p["folder"], at=p["at"], size=p["size"], colour=p["colour"], transparency=p["transparency"], variant=p["variant"], pictures=dict((x[0], x[1:]) for x in p["pictures"].split() if len(x) > 6), texture=p["texture"], mesh=p["mesh"], first=p["first"], n=p["n"])
    cars[cid] = []; more = [c["P"]]; empty[cid] = {p["name"]: 1 for p in c["parts"] if not p["n"]}; rows_of = {n for k in ("looks", "cuts", "pictures") for r in R.get(k, []) for n in ([r.get("part")] if isinstance(r.get("part"), str) else r.get("part") or [])}
    for p in c["parts"]:
        d = part(p)
        if p["n"] and (p["off"] or 0) >= .05:  # an incomplete copy: not stretched, Studio may count more faces than we do
            # (two hair-thin faces in the corners of the game's box keep its size)
            a = np.array(p["at"])-np.array(p["size"])/2; b = a+p["size"]; e = np.array([.0004, 0, 0]); d.update(first=sum(map(len, more)), n=p["n"]+2)
            more.append(np.concatenate([c["P"][p["first"]:p["first"]+p["n"]], [[a, a+e, a+e[::-1]], [b, b-e, b-e[::-1]]]]))
            if p["name"] in rows_of: note.append("%s %s: incomplete copy (%.2f off), its rows show their true counts only in Studio" % (cid, p["name"], p["off"]))
        cars[cid].append(d)
    np.concatenate(more).astype("<f4").tofile(tmp+"/"+cid+".bin")
put("data.lua", "return "+lua(dict(ids=ids, cars=cars, empty=empty)))
stand = open(ROOT+"/tools/moves/test_moves.lua", encoding="utf-8").read(); stand = stand[stand.index("local bad, checks"):stand.index("local make", 0) if "local make" in stand else stand.index("------------------------------------------------ the game")]
own = open(HERE+"/carfix_test.lua", encoding="utf-8").read(); own = own[:own.index("------------------------------------------------ 1. the real rows")]
put("test.lua", "local DIR = arg[1]\n"+stand+own+"""
local wrong = 0
for _, id in ipairs(D.ids) do
	local list = {}
	for _, p in ipairs(D.cars[id]) do if p.n > 0 then list[#list + 1] = p end end
	local m = build(id, id .. "@doors", list, V(0, 0, 0))
	CF.load(read(id .. ".json"))
	CF.check({ id })
	for _, l in ipairs(CF.failed) do if not D.empty[id][l:match("no part ([%w_%.]+)") or ""] then wrong = wrong + 1 end print("  ! " .. l) end
	if #CF.failed == 0 then print(CF.log[1]) end
	m:Destroy()
	for k in pairs(store) do store[k] = nil end
	io.stdout:flush()
end
print(wrong == 0 and "ALL ROWS FIT" or wrong .. " ROWS WOULD BE REFUSED")
os.exit(wrong == 0 and 0 or 1)
"""); put("CarFix.lua", luau.convert(open(HERE+"/CarFix27.luau", encoding="utf-8").read(), "CarFix27")[0])
print("\n".join(sorted(set(note))))
sys.stdout.flush()
exe = next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), "lua"); sys.exit(subprocess.run([exe, tmp+"/test.lua", tmp]).returncode)
