"""Would Studio take every repair row?   python tools/cars/carfix_rows.py [ids]     (all cars: about 6 minutes, so give a few ids per call)
Runs the real CarFix27.luau in Lua over a stand-in of each car, check only. The stand-in's shapes are stretched onto the game's boxes, exactly as Studio
does it, so this finds rows whose counts are right in carfix.py and wrong in Studio (28 Dec 2026: the borrowed wheel of the GLS). Exit 1 when a row is refused."""
import glob, json, os, subprocess, sys, tempfile
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE)); sys.path[:0] = [HERE, ROOT+"/tools/ui_pack"]
import luau, carfix as cf, carfix_geo as geo
tmp = tempfile.mkdtemp(); put = lambda n, t: open(tmp+"/"+n, "w", encoding="utf-8", newline="\n").write(t); q = json.dumps
def lua(o): return "{"+",".join("[%s]=%s" % (q(str(k)), lua(v)) for k, v in o.items())+"}" if isinstance(o, dict) else "{"+",".join(map(lua, o))+"}" if isinstance(o, (list, tuple)) else q(o)

ids = sys.argv[1:] or sorted({os.path.basename(f)[:-5] for f in glob.glob(cf.DATA+"**/*.json", recursive=True)}-{"ids", "sources"}); cars, note = {}, []
for cid in ids:
    c = geo.load(cid); c["P"].astype("<f4").tofile(tmp+"/"+cid+".bin"); R = cf.rows(cid); R.pop("left", None)
    for k in ("looks", "cuts", "pictures"):
        for n, r in enumerate(R.get(k, [])): r["key"] = k+str(n)
    gone = set(geo.source(cid).get("changed", [])); P = [p for p in geo.parts(cid)[1] if p["name"] != "Hinge" and not p["name"].startswith("LampFx")]
    R["refs"] = [[p["name"], p["at"], p["size"]] for p in sorted((p for p in P if p["name"] not in gone), key=lambda p: -max(p["size"]))[:24]]
    put(cid+".json", json.dumps(dict(cars={cid: R}, ids={r["png"]: "5" for r in R.get("pictures", [])})))
    part = lambda p: dict(name=p["name"], folder=p["folder"], at=p["at"], size=p["size"], colour=p["colour"], transparency=p["transparency"], variant=p["variant"], pictures=dict((x[0], x[1:]) for x in p["pictures"].split() if len(x) > 6), texture=p["texture"], mesh=p["mesh"], first=p["first"], n=p["n"])
    cars[cid] = [part(p) for p in c["parts"]]
put("data.lua", "return "+lua(dict(ids=ids, cars=cars)))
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
	for _, l in ipairs(CF.failed) do if not l:find("no part ", 1, true) then wrong = wrong + 1 end print("  ! " .. l) end
	if #CF.failed == 0 then print(CF.log[1]) end
	m:Destroy()
	for k in pairs(store) do store[k] = nil end
	io.stdout:flush()
end
print(wrong == 0 and "ALL ROWS FIT" or wrong .. " ROWS WOULD BE REFUSED")
os.exit(wrong == 0 and 0 or 1)
"""); put("CarFix.lua", luau.convert(open(HERE+"/CarFix27.luau", encoding="utf-8").read(), "CarFix27")[0])
exe = next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), "lua"); sys.exit(subprocess.run([exe, tmp+"/test.lua", tmp]).returncode)
