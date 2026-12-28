"""Repairs of cars as data: tools/cars/carfix/<car id>.json (format, examples and traps: tools/cars/carfix/README.md).
  python tools/cars/carfix.py parts <id> [word]            the car's parts: name, middle, size, colour, faces offline
  python tools/cars/carfix.py find  <id> <part> [x,y,z]    the loose pieces of a part as ready boxes for "cuts" (nearest to a point first)
  python tools/cars/carfix.py fill  <id>                   writes the face counts of boxes that end in 0
  python tools/cars/carfix.py check [id ...]               every row against the car; exit 1 when something is wrong
  python tools/cars/carfix.py shot  <id> <view | x,y,z,tx,ty,tz,fov> [photo] [--before] [--fine] [--out file]    game now | before | after | real photo
  python tools/cars/carfix.py pick  <id> <view> <px,py ...>   what is seen at a dot of that view (1344 x 800): part, colour, point, loose piece
  python tools/cars/carfix.py pack  [id ...]               all good cars -> build/CarFixData.luau (the lead puts it into Studio)
Numbers are car studs (right, up, back; middle of the whole model = 0; 3 studs = 1 metre). Nothing here touches Studio."""
import json, math, os, re, sys, zlib
for k in ("NUMBA_NUM_THREADS", "OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS"): os.environ.setdefault(k, "2")
import numpy as np
import carfix_geo as geo

ROOT = geo.ROOT; DATA = ROOT+"tools/cars/carfix/"; PNG = ROOT+"imports/sync/carfix/"; CABIN = ROOT+"imports/sync/cabin/"
# look -> (variant, picture set for the preview, metres per tile, metal, usual colour)
CLOTH = dict(suede=("CL_CabinSuede", "suede", .4, 0, (32, 32, 33)), leather=("CL_CabinLeather", "leather", .3, 0, (49, 50, 52)), hard=("CL_CabinHard", "hard", .2, 0, (25, 25, 27)), carpet=("CL_CabinCarpet", "carpet", .2, 0, (32, 32, 33)), metal=("CL_CabinMetal", "metal", .2, .9, (101, 102, 104)), carbon=("CL_CabinCarbon", "carbon", .128, 0, (38, 38, 40)), piano=("CL_CabinPiano", "piano", .2, 0, (9, 9, 10)), rubber=("CL_CabinHard", "hard", .2, 0, (20, 20, 22)))
# look -> (roughness, metal, usual colour) of the smooth ones
SMOOTH = dict(gloss=(.06, 0, None), gloss_black=(.06, 0, (12, 12, 13)), satin_black=(.45, 0, (26, 26, 28)), chrome=(.05, 1, (200, 202, 205)), alu=(.55, 1, (150, 152, 156)), paint=(.12, 0, None), lens_clear=(.05, 0, (14, 16, 20)), lens_red=(.05, 0, (150, 12, 14)), lens_orange=(.05, 0, (226, 110, 18)), glass=(.04, 0, (6, 8, 9)))  # (the last four: see-through, client/CarFinish)
LOOKS = [*CLOTH, *SMOOTH, "keep"]; ROUGH = dict(soft=.9, mid=.78, hard=.62)
PAINT = re.compile(r"^(Body_Paint|Body_A_CAR_PAINT|Body_MAIN_PAINT)"); GLASS = re.compile("^SeeThrough"); BAD = re.compile("badge|logo|emblem|lettering", re.I)
KEYS = dict(looks={"part", "at", "all", "look", "colour", "tint", "rough", "hide", "transparency", "paint", "glass", "why"}, cuts={"part", "at", "boxes", "single", "mode", "look", "colour", "rough", "move", "about", "angle", "paint", "glass", "why"}, pictures={"part", "at", "all", "png", "kind", "paint", "glass", "why"})


def files(cid):
    """the car's file and the files of the same name in the folders beside it (roofs/ ...)"""
    return [f for f in [DATA+cid+".json"]+[DATA+d+"/"+cid+".json" for d in sorted(os.listdir(DATA)) if os.path.isdir(DATA+d)] if os.path.exists(f)]


TABLE = json.load(open(ROOT+"tools/cars/paints.json", encoding="utf-8"))


def rows(cid):
    R = {}
    for f in files(cid):
        J = json.load(open(f, encoding="utf-8")); R.setdefault("id", J.get("id"))
        if J.get("id") != cid: R["id"] = J.get("id")
        for k, v in J.items():
            if k in ("looks", "cuts", "pictures", "left"): R[k] = R.get(k, [])+v
            elif k != "id" and k in R: R["paint twice"] = True
            elif k != "id": R[k] = v
    if cid in TABLE and not cid.startswith("bugotti_chiron"): R["paint"] = TABLE[cid]; R.setdefault("paint_why", "tools/cars/paints.json")  # (one table for every car's colour: paints.json = Cars.lua; 28 Dec, eight cars' new colour was in no list)
    return R


def tri(c, q): return c["P"][q["first"]:q["first"]+q["n"]].astype(float)


def pieces(c, q):
    """-> number per face, low and high corner and face count per loose piece"""
    if "_isl" not in q:
        p = tri(c, q); i = geo.islands(p); n = i.max()+1; lo, hi = np.full((n, 3), 9e9), np.full((n, 3), -9e9); np.minimum.at(lo, i, p.min(1)); np.maximum.at(hi, i, p.max(1)); q["_isl"] = (i, lo, hi, np.bincount(i))
    return q["_isl"]


def wanted(c, row, one):
    """the parts a row means, or a text that says what is wrong"""
    names = row["part"] if isinstance(row.get("part"), list) else [row.get("part")]; out = []
    for n in names:
        m = [q for q in c["parts"] if q["name"] == n]
        if not m: return "no part %s in the game's model" % n
        if row.get("at"):
            m = [q for q in m if max(abs(a-b) for a, b in zip(q["at"], row["at"])) < .06]
            if len(m) != 1: return "%d parts %s have their middle at %s" % (len(m), n, row["at"])
        elif len(m) > 1 and not (row.get("all") and not one): return "%d parts are called %s: give \"at\"%s; middles: %s" % (len(m), n, "" if one else " or \"all\": true", "  ".join("%s %s" % (q["folder"].replace("@doors", ""), q["at"]) for q in m[:9]))
        out += m
    return out


def in_boxes(c, q, row, used):
    """-> face mask of the row's boxes in this part, count per box. A face goes to the first box that has it: `used` = faces of earlier rows (this row's are added)"""
    p = tri(c, q); m = np.zeros(len(p), bool); n = []; used = used.copy() if row.get("mode") == "smooth" else used  # (new shading takes no faces away from later rows)
    if not len(p): return m, [0]*len(row["boxes"])
    for b in row["boxes"]:
        lo, hi = np.array(b[:3])-.012, np.array(b[3:6])+.012
        if row.get("single"): k = ((p > lo) & (p < hi)).all((1, 2))
        else: i, a, z, _ = pieces(c, q); k = ((a > lo) & (z < hi)).all(1)[i]
        k = k & ~used; n.append(int(k.sum())); m |= k; used |= k
    return m, n


def smoothed(c, q, k, angle):
    """new shading for the faces k of a part: each corner gets the mean direction of the faces that meet there and stand less than `angle` degrees off its own (CarFix27.luau does the same)"""
    p = tri(c, q); f = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); f /= np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-12)
    e = np.roll(p, -1, 1)-p; e /= np.maximum(np.linalg.norm(e, axis=2, keepdims=True), 1e-12); w = np.arccos(np.clip(-(e*np.roll(e, 1, 1)).sum(2), -1, 1)); v = np.unique(np.round(p.reshape(-1, 3)*1500).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1, 3)
    o = np.argsort(v.ravel(), kind="stable"); start = np.searchsorted(v.ravel()[o], np.arange(v.max()+2)); out = np.zeros((k.sum(), 3, 3)); lim = math.cos(math.radians(angle))
    for a, i in enumerate(np.where(k)[0]):
        for j in range(3): z = o[start[v[i, j]]:start[v[i, j]+1]]; g = z//3; ok = f[g]@f[i] > lim; n = (f[g[ok]]*w.ravel()[z[ok], None]).sum(0); out[a, j] = n/max(np.linalg.norm(n), 1e-12) if ok.any() else f[i]
    return out


def check_car(cid, c=None):
    """-> list of what is wrong, list of remarks"""
    R = rows(cid); bad, note = [], []; c = c or geo.load(cid); ids = json.load(open(DATA+"ids.json")) if os.path.exists(DATA+"ids.json") else {}; seen, used = {}, {}
    if not R: return ["no file tools/cars/carfix/%s.json" % cid], []
    if R.get("id") != cid: bad.append('"id" must be "%s"' % cid)
    for k in set(R)-{"id", "paint", "paint_why", "looks", "cuts", "pictures", "left"}: bad.append("unknown list \"%s\"" % k)
    rgb = lambda v: isinstance(v, list) and len(v) == 3 and all(isinstance(x, (int, float)) and 0 <= x <= 255 for x in v)
    if "paint" in R and not (rgb(R["paint"]) and R.get("paint_why")): bad.append("paint: [r, g, b] and \"paint_why\"")
    if "paint" in R and not any(PAINT.match(q["name"]) for q in c["parts"]): bad.append("paint: this car has no paint parts, colour its body parts with looks")
    for kind in ("looks", "cuts", "pictures"):
        for i, r in enumerate(R.get(kind, [])):
            at = "%s %d (%s)" % (kind, i+1, r.get("part")); say = lambda t: bad.append(at+": "+t)
            for k in set(r)-KEYS[kind]: say("unknown word \"%s\"" % k)
            if not r.get("why"): say("no \"why\"")
            m = wanted(c, r, kind == "cuts")
            if isinstance(m, str): say(m); continue
            for q in m:
                if q["name"].startswith("LampFx") or q["name"] == "Hinge": say("%s belongs to the game's lamps and doors, leave it" % q["name"])
                if PAINT.match(q["name"]) and not r.get("paint"): say("%s is body paint: \"paint\" recolours it; if you mean it, add \"paint\": true" % q["name"])
                if GLASS.match(q["name"]) and not r.get("glass"): say("%s is glass: if you mean it, add \"glass\": true" % q["name"])
                if "SeeThrough_Lens" in q["name"] and kind == "looks" and r.get("look", "keep") == "keep" and not r.get("hide"): say("%s: the game gives lamp lenses their colour itself, so a colour here is not seen: use a full look" % q["name"])
                if q["name"] in geo.source(cid).get("changed", []): note.append(at+": %s got another mesh after the list was made (a wing, wiper or lever cut out, or a new cabin): Studio may count other faces or not have it" % q["name"])
                if kind == "looks":
                    if id(q) in seen: say("%s already has a look in row %d" % (q["name"], seen[id(q)]))
                    seen[id(q)] = i+1
            if "look" in r and r["look"] not in LOOKS: say("look must be one of "+" ".join(LOOKS))
            for k in ("colour", "tint"):
                if k in r and not rgb(r[k]): say(k+" must be [r, g, b]")
            if r.get("look") == "gloss" and "colour" not in r: say("gloss needs a colour")
            if "rough" in r and not (r["rough"] in ROUGH or isinstance(r["rough"], (int, float)) and 0 <= r["rough"] <= 1): say("rough: soft, mid, hard or 0 to 1")
            if kind == "looks":
                if r.get("look", "keep") != "keep" and ("tint" in r or "rough" in r): say("tint and rough only go with look keep (a full look takes the picture away)")
                if not set(r) & {"look", "colour", "tint", "rough", "hide", "transparency"}: say("changes nothing")
                if "colour" in r and r.get("look", "keep") == "keep" and any(q["pictures"].strip() for q in m): say("the part wears a picture that hides its colour: give a look, or tint")
                if "tint" in r and any(not q["pictures"].strip() and not q["texture"].strip() for q in m): say("no picture to tint: use colour")
            if kind == "cuts":
                if r.get("mode") not in ("drop", "split", "smooth"): say("mode must be drop, split or smooth")
                if r.get("mode") != "split" and set(r) & {"look", "colour", "move", "rough"}: say("look, colour, rough and move only go with split")
                if "angle" in r and not (r.get("mode") == "smooth" and isinstance(r["angle"], (int, float)) and 5 <= r["angle"] <= 90): say("angle (5 to 90 degrees) only goes with smooth")
                if "rough" in r and r.get("look", "keep") != "keep": say("rough only goes with look keep (a full look takes the picture away)")
                if r.get("mode") == "split" and not set(r) & {"look", "colour", "move"}: say("a split piece needs a look, colour or move")
                if not r.get("boxes") or any(len(b) != 7 for b in r["boxes"]): say("boxes: [x0, y0, z0, x1, y1, z1, faces]"); continue
                q = m[0]
                if not q["n"]: note.append(at+": no shape offline, only Studio can count this one"); continue
                was = used.setdefault(id(q), np.zeros(q["n"], bool)); mask, n = in_boxes(c, q, r, was); exact = q["src"].endswith(".fbx") or q["off"] < .012
                for b, k in zip(r["boxes"], n):
                    tol = max(2, .05*b[6]) if not r.get("about") else .3*b[6]+2
                    if k == 0: say("box %s catches nothing" % b[:6])
                    elif abs(k-b[6]) > tol: say("box %s catches %d faces, not %d" % (b[:6], k, b[6]))
                if was.all(): say("nothing of the part is left: use looks instead")
                if not exact and not r.get("about"): note.append(at+": the offline shape may differ from the game's (thinned at import): Studio may count other numbers; \"about\": true allows 30%")
            if kind == "pictures":
                if r.get("kind") not in ("colour", "normal", "roughness", "metalness"): say("kind must be colour, normal, roughness or metalness")
                f = str(r.get("png"))
                if BAD.search(f): say("a file name must not say badge, logo, emblem or lettering")
                if not os.path.exists(PNG+f): say("no picture imports/sync/carfix/"+f)
                elif f not in ids: note.append(at+": %s has no id yet (the lead uploads it and writes tools/cars/carfix/ids.json)" % f)
    if not isinstance(R.get("left", []), list): bad.append("left must be a list of texts")
    return bad, note


# ------------------------------------------------------------------ the preview
def _known():
    J = json.load(open(ROOT+"tools/lambo/pbr_ids.json")); r = {v: float(k) for k, v in J["rough"].items()}; m = {v: float(k) for k, v in J["metal"].items()}; r[J["white"]] = 1.; m[J["white"]] = 1.
    r.update({"124520579962048": .9, "85527799959709": .78, "86510053406253": .62, "80957038981509": .05, "94790098698658": .17, "86359437843421": .56}); return r, m


def scene(cid, c, after):
    """-> [(faces, colour, kind for peek, move)] of the car today or with its rows"""
    R = rows(cid) if after else {}; kr, km = _known(); f = ROOT+"build/repair/pic_colours.txt"; seen = {l.split()[0]: [int(x) for x in l.split()[1].split(",")] for l in open(f)} if os.path.exists(f) else {}; f = ROOT+"tools/logo_paint/%s.colours.json" % cid; own = json.load(open(f))["colours"] if os.path.exists(f) else {}; lay = []
    def base(q):
        n = q["name"]; ids = dict((x[0], x[1:]) for x in q["pictures"].split() if len(x) > 6); rough, metal = kr.get(ids.get("r"), .5), km.get(ids.get("m"), 0)
        if PAINT.match(n) and not ids: return dict(col=R.get("paint") or q["colour"], r=.12, m=0, pic=None)
        if n.startswith("SeeThrough_Lens"): return dict(col=(150, 14, 16) if "Red" in n else (214, 112, 22) if "Orange" in n else (205, 208, 212), r=.05, m=0, pic=None)
        if GLASS.match(n): return dict(col=(16, 18, 20), r=.04, m=0, pic=None, glass=True)
        if q["variant"]: v = next((k for k, v in CLOTH.items() if v[0] == q["variant"]), None); return dict(col=q["colour"], r=.1 if "Gloss" in q["variant"] else .5, m=0, pic=None, cloth=v)
        if not ids and not q["texture"]: return dict(col=q["colour"], r=.5, m=0, pic=None)
        got = seen.get(ids.get("c") or q["texture"]); flat = [round(x*255) for x in q["flat"]]; k = re.sub(r"[._]\d{3}$", "", q["mat"].lower())
        if k in own: flat = [round(255*(1.055*(x/255)**(1/2.4)-.055)) for x in own[k]]
        if q["pic"] and got:
            from PIL import Image
            a = np.asarray(Image.open(ROOT+q["pic"]).convert("RGB").resize((32, 32))).reshape(-1, 3).mean(0); flat = [min(255, 255*x/max(y, 8)) for x, y in zip(got, a)]
        return dict(col=(255, 255, 255) if q["pic"] and not got else flat if q["pic"] or not got else got, r=rough, m=metal, pic=q["pic"] and ROOT+q["pic"])
    def wear(s, r):
        s = dict(s); l = r.get("look", "keep")
        if l in CLOTH: s = dict(col=r.get("colour") or CLOTH[l][4], cloth=l, r=.5, m=0, pic=None)
        elif l in SMOOTH: s = dict(glass=l == "glass", col=r.get("colour") or (SMOOTH[l][2] if l != "paint" else R.get("paint") or next((q["colour"] for q in c["parts"] if PAINT.match(q["name"])), (200, 200, 200))), r=SMOOTH[l][0], m=SMOOTH[l][1], pic=None)
        elif "colour" in r: s["col"] = r["colour"]
        if "tint" in r: s["col"] = [a*b/255 for a, b in zip(s["col"], r["tint"])]
        if "rough" in r: s["r"] = ROUGH.get(r["rough"], r["rough"])
        if l == "lens_clear" or r.get("hide") or r.get("transparency", 0) >= .95: s["hide"] = True
        return s
    look = {id(q): base(q) for q in c["parts"]}; mask = {id(q): np.ones(q["n"], bool) for q in c["parts"]}; extra = []
    for r in R.get("cuts", []):
        m = wanted(c, r, True)
        if isinstance(m, str): continue
        q = m[0]; gone = ~mask[id(q)]; k = in_boxes(c, q, r, gone)[0]
        if r["mode"] == "smooth":
            if q["n"] and k.any(): c["N"] = c["N"].copy(); c["N"][np.where(k)[0]+q["first"]] = smoothed(c, q, k, r.get("angle", 40))
            continue
        mask[id(q)] = ~gone
        if r["mode"] == "split" and k.any(): extra.append((q, k, r))
    for r in R.get("pictures", []):
        m = wanted(c, r, False)
        if r.get("kind") == "colour" and not isinstance(m, str) and os.path.exists(PNG+r["png"]):
            for q in m: look[id(q)] = dict(look[id(q)], pic=PNG+r["png"], col=(255, 255, 255))
    splits = [(q, k, wear(look[id(q)], r), r) for q, k, r in extra]
    for r in R.get("looks", []):
        m = wanted(c, r, False)
        if not isinstance(m, str):
            for q in m: look[id(q)] = wear(look[id(q)], r)
    for q in c["parts"]:
        if q["n"] and not look[id(q)].get("hide") and q["transparency"] < .9: lay.append((q, np.where(mask[id(q)])[0]+q["first"], look[id(q)], None))
    for q, k, s, r in splits: lay.append((q, np.where(k)[0]+q["first"], s, r.get("move")))
    return [l for l in lay if len(l[1])]


def tracer():
    """tools/cabins/peek.py with a tree that is built in half a second instead of twenty"""
    if ROOT+"tools/cabins" not in sys.path: sys.path.insert(0, ROOT+"tools/cabins")
    os.environ.setdefault("AZ", "205"); os.environ.setdefault("EL", "48")
    import peek, carfix_tree
    from numba import set_num_threads
    set_num_threads(2); peek.Tree = carfix_tree.Tree; return peek


def render(c, lay, view, W, H, ss=1):
    peek = tracer(); inside = view["inside"]; S = peek.Scene.__new__(peek.Scene); P, N, U, C, I, S.names, S.kinds = [], [], [], [], [], [], []; eye = np.array(view["eye"])
    boxuv = lambda p, tile: (lambda k: np.stack([p[np.arange(len(p))[:, None], np.arange(3), np.where(k == 0, 2, 0)[:, None]], p[np.arange(len(p))[:, None], np.arange(3), np.where(k == 1, 2, 1)[:, None]]], -1)/tile)(abs(np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0])).argmax(1))
    for q, ix, s, move in lay:
        if s.get("glass") and inside: continue
        p = c["P"][ix].astype(float)
        if move: p = p+move
        if inside: k = (np.abs(p-eye).min(1) < 9).all(1); p, ix = p[k], ix[k]
        if not len(p): continue
        p = p/3; uv = c["U"][ix].astype(float); f = "%s|r=%s|m=%s" % ("pic" if s["pic"] else "flat", round(s["r"], 3), s["m"])
        if s["pic"]: f += "|c="+s["pic"]
        elif s.get("cloth"): _, t, tile, me, _ = CLOTH[s["cloth"]]; uv = boxuv(p, tile); f = "var|c=%s_c.png|r=%s_r.png|m=%s" % (CABIN+t, CABIN+t, me)+("|n=%s_n.png" % (CABIN+t) if os.path.exists(CABIN+t+"_n.png") else "")
        P.append(p); N.append(c["N"][ix].astype(float)); U.append(uv); C.append(np.broadcast_to(np.array(s["col"], float)/255, p.shape)); I.append(np.full(len(p), len(S.names))); S.names.append(q["name"]); S.kinds.append(f)
    S.P, S.N, S.U, S.C, S.I = map(np.concatenate, (P, N, U, C, I)); e = np.linalg.norm(np.cross(S.P[:, 1]-S.P[:, 0], S.P[:, 2]-S.P[:, 0]), axis=1); a, b = S.U[:, 1]-S.U[:, 0], S.U[:, 2]-S.U[:, 0]; S.den = np.sqrt(np.abs(a[:, 0]*b[:, 1]-a[:, 1]*b[:, 0])/np.maximum(e, 1e-12)); S.trees = {}
    return S.view(dict(eye=(eye/3).tolist(), at=(np.array(view["at"])/3).tolist(), fov=view["fov"]), W, H, ss)


def view_of(cid, c, v):
    """a name or eleven numbers -> eye, at, fov; the names seat, front, rear, side stand exactly like the game's own tour pictures (build/tour/pics)"""
    if "," in v: n = [float(x) for x in v.split(",")]; return dict(eye=n[:3], at=n[3:6], fov=n[6] if len(n) > 6 else 45, inside=all(abs(a) < b for a, b in zip(n[:3], (2.4, 2, 5))), game=None)
    w = [q for q in c["parts"] if q["name"].startswith("SteeringWheel")]; lo = np.min([np.array(q["at"])-np.array(q["size"])/2 for q in w], 0); hi = np.max([np.array(q["at"])+np.array(q["size"])/2 for q in w], 0); st = (lo+hi)/2; E = json.load(open(ROOT+"tools/moves/screens_measured.json"))["E"][cid]; e = st+np.array(E)*3; s = -1 if e[0] < 0 else 1; d = math.radians(12)
    L = max(abs(np.array(q["at"])[2])+q["size"][2]/2 for q in c["parts"] if not q["name"].startswith("LampFx"))*2; k = L/13.5; g = ROOT+"build/tour/pics/%s__%s.jpg" % (cid, v)
    V = dict(seat=(e, e+[0, -math.sin(d), -math.cos(d)], 60), dash=([0, e[1]+.1, e[2]+1.6], [0, st[1]-.2, st[2]-1.2], 60), wheel=(e, st, 34), door=([-e[0]*.6, e[1], e[2]+.3], [s*2.3, st[1]-.3, st[2]+1.6], 65), other=(e*[-1, 1, 1], [-s*2.3, st[1]-.4, st[2]+1], 70), back=([0, e[1]+.2, e[2]-.6], [0, st[1]-.6, e[2]+4], 70),
        front=([-9.5*k, 1.5, -13.5*k], [0, -.3, 0], 38), rear=([-9.5*k, 1.9, 13.5*k], [0, -.3, 0], 38), side=([-19*k, .6, 0], [0, -.2, 0], 40), nose=([0, .8, -L/2-7], [0, -.2, -L/2], 45), tail=([0, 1.2, L/2+7], [0, 0, L/2], 45), lampF=([-4, .8, -L/2-3.5], [-1.9, 0, -L/2+.8], 32), lampR=([-4, 1.2, L/2+3.5], [-1.9, .4, L/2-.8], 32))
    if v not in V: sys.exit("views: "+" ".join(V))
    e, a, f = V[v]; return dict(eye=[float(x) for x in e], at=[float(x) for x in a], fov=f, inside=v in ("seat", "dash", "wheel", "door", "other", "back"), game=g if os.path.exists(g) else None)


def shot(cid, v, photo=None, before=False, out=None):
    from PIL import Image, ImageDraw, ImageFont
    c = geo.load(cid); q = view_of(cid, c, v); W, H = 1008, 600; T = []; draw = lambda after: render(c, scene(cid, c, after), q, 1344, 800, 2 if "--fine" in sys.argv else 1)
    if q["game"]: g = Image.open(q["game"]).convert("RGB"); a, b = round(g.width*.16), round(g.height*.03); g.paste(g.crop((0, g.height-2*b, a, g.height-b)), (0, g.height-b)); T.append(("in the game today", g))  # (the tour's own black and white strip in the corner goes)
    T.append(("before (preview)", draw(False)))
    if not before: T.append(("after (preview)", draw(True)))
    if photo: T.append(("real car", Image.open(photo).convert("RGB")))
    n = 2 if len(T) > 1 else 1; F = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 22); I = []
    for t, i in T:
        z = max(W/i.width, H/i.height); i = i.resize((round(i.width*z), round(i.height*z)), Image.LANCZOS); x, y = (i.width-W)//2, (i.height-H)//2; i = i.crop((x, y, x+W, y+H)); ImageDraw.Draw(i).text((10, 6), t, fill=(255, 255, 255), font=F, stroke_width=2, stroke_fill=(0, 0, 0)); I.append(i)
    S = Image.new("RGB", (n*W, (len(I)+n-1)//n*H), (30, 30, 32)); [S.paste(i, (k % n*W, k//n*H)) for k, i in enumerate(I)]
    out = out or ROOT+"build/repair/shots/%s_%s%s.jpg" % (cid, re.sub(r"[^\w]+", "_", v), "_before" if before else ""); os.makedirs(os.path.dirname(out), exist_ok=True); S.save(out, quality=90); print(out)


def pick(cid, v, dots):
    c = geo.load(cid); q = view_of(cid, c, v); peek = tracer(); L = [l for l in scene(cid, c, False) if not (l[2].get("glass") and q["inside"])]; ix = np.concatenate([l[1] for l in L]); own = np.repeat(np.arange(len(L)), [len(l[1]) for l in L]); t = peek.Tree(c["P"][ix].astype(float)); e = np.array(q["eye"], float); z = peek.unit(np.array(q["at"])-e); x = peek.unit(np.cross(z, [0, 1, 0])); y = np.cross(x, z); tn = math.tan(math.radians(q["fov"])/2)
    for d in dots:
        px, py = (float(a) for a in d.split(",")); r = peek.unit(((px+.5)/1344*2-1)*tn*1344/800*x+(1-(py+.5)/800*2)*tn*y+z)[None]; T, h, _ = peek._cast(e[None].copy(), r, 999., t.B, t.K, t.S, np.zeros(len(ix), bool), True)
        if h[0] < 0: print(d, "nothing"); continue
        k = t.i[h[0]]; p, f, s, _ = L[own[k]]; i, lo, hi, n = pieces(c, p); j = i[ix[k]-p["first"]]; print(d, p["name"], "in", p["folder"], "at", p["at"], "| colour", [round(float(a)) for a in s["col"]], "picture" if s["pic"] else "", p["mat"], "| point", (e+r[0]*T[0]).round(2).tolist(), "| piece", [*(lo[j]-.005).round(2).tolist(), *(hi[j]+.005).round(2).tolist(), int(n[j])], "of", len(n))


def find(cid, name, at=None):
    c = geo.load(cid)
    for q in c["parts"]:
        if q["name"] != name or not q["n"]: continue
        i, lo, hi, n = pieces(c, q); o = np.argsort(np.linalg.norm(np.maximum(0, np.maximum(lo-at, at-hi)), axis=1)) if at is not None else np.argsort(-n); print(name, "in", q["folder"], "at", q["at"], "|", len(n), "loose pieces,", q["n"], "faces, shape from", q["src"])
        for j in o[:15]: print("   ", json.dumps([*(lo[j]-.005).round(2).tolist(), *(hi[j]+.005).round(2).tolist(), int(n[j])]))


def fill(cid):
    """the counts of boxes that end in 0, written into the car's files (order of the rows = order in Studio)"""
    c = geo.load(cid); used = {}; num = r"\s*-?[\d.]+\s*"
    for f in files(cid):
        t = open(f, encoding="utf-8").read(); n = []
        for r in json.loads(t).get("cuts", []):
            m = wanted(c, r, True)
            for b in r["boxes"]: n.append(0 if isinstance(m, str) else in_boxes(c, m[0], dict(r, boxes=[b]), used.setdefault(id(m[0]), np.zeros(m[0]["n"], bool)))[1][0])
        n = iter(n); new = re.sub(r"\[(%s)\]" % ",".join([num]*7), lambda m: (lambda k: m[0] if float(m[1].split(",")[6]) else "[%s, %d]" % (",".join(m[1].split(",")[:6]), k))(next(n)), t)
        if new != t: open(f, "w", encoding="utf-8", newline="\n").write(new); print("written:", f)


def main():
    a = [x for x in sys.argv[1:] if not x.startswith("--")]; out = None
    if "--out" in sys.argv: out = sys.argv[sys.argv.index("--out")+1]; a.remove(out)
    if not a: sys.exit(__doc__)
    what, a = a[0], a[1:]; every = sorted({f[:-5] for d in [DATA]+[DATA+d for d in os.listdir(DATA) if os.path.isdir(DATA+d)] for f in os.listdir(d) if f.endswith(".json") and f not in ("ids.json", "sources.json")})
    if what == "parts":
        for q in geo.load(a[0])["parts"]:
            if len(a) < 2 or a[1].lower() in q["name"].lower(): print("%-26s %-9s at %-22s size %-20s %-13s %-14s faces %6d  %s%s" % (q["name"], q["folder"].split("@")[0][:9], q["at"], q["size"], q["colour"], q["variant"] or ("picture" if q["pictures"].strip() or q["texture"].strip() else "plain"), q["n"], q["mat"], "" if q["n"] else "(no shape offline)"))
    elif what == "find": find(a[0], a[1], np.array([float(x) for x in a[2].split(",")]) if len(a) > 2 else None)
    elif what == "fill": fill(a[0])
    elif what == "pick": pick(a[0], a[1], a[2:])
    elif what == "shot": shot(a[0], a[1], a[2] if len(a) > 2 else None, "--before" in sys.argv, out)
    elif what in ("check", "pack"):
        good, wrong = {}, 0
        for cid in a or every:
            bad, note = check_car(cid); R = rows(cid); print("%-26s %s  %d looks, %d cuts, %d pictures, %d left" % (cid, "WRONG" if bad else "good ", *(len(R.get(k, [])) for k in ("looks", "cuts", "pictures", "left")))); [print("   !!", t) for t in bad]; [print("     ", t) for t in note]; wrong += bool(bad)
            if not bad: good[cid] = R
        if what == "pack":
            ids = json.load(open(DATA+"ids.json")) if os.path.exists(DATA+"ids.json") else {}
            rough = json.load(open(ROOT+"tools/lambo/pbr_ids.json"))["rough"]
            for k, r in [(k, r) for R in good.values() for k in ("looks", "cuts", "pictures") for r in R.get(k, [])]:
                if r.pop("why").startswith("ROOF") and k == "cuts": r["roof"] = True  # (the paint shop's second colour)
                r["key"] = "%08x" % zlib.crc32(json.dumps(r, sort_keys=True).encode())
                if "rough" in r: r["roughId"] = {"soft": "124520579962048", "mid": "85527799959709", "hard": "86510053406253"}.get(r["rough"]) or str(rough[min(rough, key=lambda k: abs(float(k)-r["rough"]))])
            for cid, R in good.items(): R.pop("left", None); R["refs"] = [[q["name"], q["at"], q["size"]] for q in sorted((q for q in geo.parts(cid)[1] if q["name"] != "Hinge" and not q["name"].startswith("LampFx") and q["name"] not in geo.source(cid).get("changed", [])), key=lambda q: -max(q["size"]))[:24]]
            t = json.dumps(dict(cars=good, ids={k: str(v) for k, v in ids.items()}), separators=(",", ":"), ensure_ascii=True); assert "]==]" not in t; open(ROOT+"build/CarFixData%s.luau" % os.environ.get("CF_PART", ""), "w", newline="\n").write("return [==["+t+"]==]\n"); print("build/CarFixData.luau", len(t), "characters,", len(good), "cars", "(a script holds 200,000: pack fewer cars at a time)" if len(t) > 190000 else "")
        sys.exit(1 if wrong else 0)
    else: sys.exit(__doc__)


if __name__ == "__main__": main()
