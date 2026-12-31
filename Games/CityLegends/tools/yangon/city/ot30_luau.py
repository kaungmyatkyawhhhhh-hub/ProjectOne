"""ot30_luau.py: writes tools/yangon/<Place>30.luau from place.json. python ot30_luau.py station|secretariat|strand"""
import json, os, sys
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + "/../../..") + "/"
P = dict(
    station=dict(name="Station30", pre="ST30", old=["central_station"], words="Yangon Central Railway Station, front to the north (tools/yangon/city/station30.py)", tex=dict(WALA="wal", WALB="wal", ARTA="art", ARTB="art", ROF="rof", YRD="yrd")),
    secretariat=dict(name="Secretariat30", pre="SE30", old=["secretariat"], words="The Secretariat, 1902 (tools/yangon/city/secretariat30.py)", tex={}),
    strand=dict(name="Strand30", pre="SH30", old=["strand_hotel"], words="The Strand hotel (tools/yangon/city/strand30.py)", tex={}))
T = open(os.path.dirname(os.path.abspath(__file__)) + "/ot30_place.luau", encoding="utf-8").read()


def main(k):
    p = P[k]; d = json.load(open(f"{R}build/famous30/{k}/place.json")); n = lambda *v: ", ".join(("%.3f" % q).rstrip("0").rstrip(".") for q in v); tex = d.get("tex") or p["tex"]; row = lambda L, f: "".join("\t" + f(q) + "\n" for q in L)
    ids = sorted(set(tex.values()) | {"cut", "lit", "litE"}); f = d["floor"]; assert {q["k"] for q in d["new"]} == set(tex) | {"CUT", "LIT"}, "mesh without a picture"
    v = dict(NAME=p["name"], PRE=p["pre"], WORDS=p["words"], IDS=", ".join(i + "=" for i in ids), IDL=", ".join('"%s"' % i for i in ids), OLD=", ".join('"%s"' % o for o in p["old"]), OX=n(d["origin"][0]), OZ=n(d["origin"][-1]), YAW=n(-d["yaw_deg"]), FLOOR=n(f),
             NEW=row(d["new"], lambda q: "%s = { %s }," % (q["k"], n(*q["c"], *q["s"]))), TEX="{ " + ", ".join('%s = "%s"' % t for t in sorted(tex.items())) + " }", BOX=row(d["boxes"], lambda q: '{ "%s", %s },' % (q[0], n(*q[1:]))),
             LAMPS=row(d.get("lamps", []), lambda q: "{ %s }," % n(*q)), TRIS=row([sum(d.get("tris", [])[i:i + 4], []) for i in range(0, len(d.get("tris", [])), 4)], lambda q: n(*q) + ","), CLEAR=row(d["clear"], lambda q: "{ %s }," % n(*q)), CUT=row(d.get("cut", []), lambda q: "{ %s }," % n(*q)), KEEP=row(d["keep"], lambda q: "{ %s }," % n(*q)), KEPT=", ".join('"%s"' % q for q in d.get("kept", [])))
    t = T
    for a, b in v.items(): t = t.replace("@" + a + "@", b)
    open(f"{R}tools/yangon/{p['name']}.luau", "w", encoding="utf-8", newline="\n").write(t); print(p["name"], len(t), "signs; pictures", ids)


if __name__ == "__main__": main(sys.argv[1])
