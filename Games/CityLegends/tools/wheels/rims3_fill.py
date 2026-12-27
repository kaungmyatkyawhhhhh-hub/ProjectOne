"""Fills the two written blocks of tools/wheels/rims3.luau (the rows stay as they are):
  python tools/wheels/rims3_fill.py
DESIGNS from imports/sync/wheels3/<Name>.json, IDS from kit2_ids.json (only the pictures v3 still uses) and kit3_ids.json
({"ao_Bnw791_face": 123, ...}, written after the upload). Says which pictures still have no id."""
import glob
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
SYNC = os.path.join(HERE, "..", "..", "imports", "sync", "wheels3")
TABLE = os.path.join(HERE, "rims3.luau")


def lua(v):
    if isinstance(v, (list, tuple)):
        return "{ %s }" % ", ".join(lua(x) for x in v)
    if isinstance(v, bool):
        return "true" if v else "false"
    return '"%s"' % v if isinstance(v, str) else ("%g" % v)


def block(src, name, body):
    a, b = "-- %s >>> (rims3_fill.py)\n" % name, "-- <<< %s" % name
    i, j = src.index(a) + len(a), src.index(b)
    return src[:i] + body + src[j:]


designs, need = [], {"cal3_col", "cal3_mtl", "cal3_rgh"} | {"disc3_" + k for k in ("col", "nrm", "rgh", "mtl", "glow")}
for f in sorted(glob.glob(os.path.join(SYNC, "*.json"))):
    d = json.load(open(f, encoding="utf8"))
    if "face" not in d:
        continue
    n = d["name"]
    keys = dict(
        cars=d["cars"], ratio=[d["tyre_front"][2], d["tyre_rear"][2]], bolts=d["bolts"], tint=d["face"]["tint"], metal=d["face"]["metal"], rough=d["face"]["rough"],
        cap=d["cap"]["rgb"], capInFace=d["cap"]["in_face_picture"], bolt=d["bolt_rgb"], barrel=d["barrel_rgb"],
    )
    designs.append("\t%s = { %s }," % (n, ", ".join("%s = %s" % (k, lua(v)) for k, v in keys.items())))
    need |= {"ao_%s_face" % n, "ao_%s_barrel" % n, "blur_%s" % n} | ({"mtl_%s_face" % n} if isinstance(d["face"]["metal"], str) else set())
need |= {"tyre3_%s_%s" % (a, b) for a in ("sport", "cup", "touring") for b in ("col", "nrm", "rgh")}

ids = {k: v for k, v in json.load(open(os.path.join(HERE, "kit2_ids.json"))).items() if re.match(r"(v\d{3}|nrm_flat|tyre_|disc_|ao_caliper)", k)}
own = os.path.join(HERE, "kit3_ids.json")
if os.path.exists(own):
    ids.update(json.load(open(own)))
src = open(TABLE, encoding="utf8").read()
src = block(src, "DESIGNS", "local DESIGNS: { [string]: any } = {\n%s\n}\n" % "\n".join(designs))
src = block(src, "IDS", "local IDS: { [string]: number } = {\n%s\n}\n" % "\n".join("\t%s = %d," % kv for kv in sorted(ids.items())))
open(TABLE, "w", encoding="utf8", newline="\n").write(src)
gone = sorted(need - set(ids))
print("%d designs, %d ids" % (len(designs), len(ids)))
print("still without an id in kit3_ids.json (%d): %s" % (len(gone), ", ".join(gone)) if gone else "every picture has its id")
