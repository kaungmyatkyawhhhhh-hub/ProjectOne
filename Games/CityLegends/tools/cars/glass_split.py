"""Splits the glass mesh of seven cars into windows and lamp covers (31 Dec 2026; the windows are near black from outside now, client/CarFinish darkGlass).
  sh tools/swarm/slot.sh python tools/cars/glass_split.py [id ...] [--look]
-> imports/sync/glass31/<id>.glb and <id>_doors.glb (parts Window and LampCover, markers KitRef / KitRefX as tools/cabins), the numbers in
   tools/cars/GlassSplit31.luau (between its two marks), build/glass31/check.txt; --look: build/glass31/<model>.jpg (front, rear, side, nose, tail).
A loose piece is a window when it reaches above 1.08 car studs and is wide enough; lamps, side markers, dial and screen glass are the rest: every piece was looked at.
The Veyrons: CarModels.<id> has the whole mesh, <id>@doors the same without the pieces that went into the doors (offline copy build/repair/cars has
that part wrong: it doubled or missed faces, so the file the game's mesh came from is read here). Points, normals and uv are the source's."""
import json, os, re, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE]
import carfix as fix, carfix_geo as geo
ROOT = geo.ROOT; OUT = ROOT+"build/glass31/"; SYNC = ROOT+"imports/sync/glass31/"
VEYRONS = ROOT+"build/scratch_25dec/carphotos/bugatti_veyrons.fbx"
# id -> part, its faces, the part's box (metres) in CarModels.<id>; for the Veyrons also its name in the file and the box in <id>@doors
CARS = dict(
    bentz_s680=("SeeThrough_Window", 2870, None), bentz_gls=("SeeThrough_Window", 1271, None),
    bugotti_chiron_pursport=("SeeThrough_Bugatti_ChironRMS_2020Wi", 1818, None), bugotti_chiron_supersport=("SeeThrough_csBugatti_ChironSuperSpo", 1682, None),
    bugotti_veyron=("SeeThrough_GLASS", 6497, "SeeThrough_GLASS"), bugotti_veyron_sport=("SeeThrough_Bugatti_VeyronSuperSport", 1855, "SeeThrough_Bugatti_VeyronSuperSport"),
    bugotti_veyron_top=("SeeThrough_Bugatti_VeyronGrandSport", 2723, "SeeThrough_Bugatti_VeyronGrandSport.001"))
SHIFT = dict(bugotti_veyron=(12002.6494140625-12002.7119140625)*3)  # (the whole mesh reaches out to one mirror only: its middle is not the car's)


def in_door(cid, lo, hi):
    """pieces that are glass of the door in <id>@doors (sizes of the door parts there: exact.json)"""
    x = min(abs(lo[0]), abs(hi[0]))
    if lo[0]*hi[0] < 0 or lo[2] < -3 or hi[2] > 3: return False
    if cid == "bugotti_veyron_top": return x > 2.05  # mirror lens and small front pane; the big pane stays on the body there
    return x > 1.8


def load(cid):
    """-> car (for pictures), triangles p n u of the whole glass mesh in car studs, box of the old part"""
    c = geo.load(cid, lambda *a: 0); name, faces, src = CARS[cid]
    q = max((q for q in c["parts"] if q["name"] == name and "Door" not in q["folder"] and q["n"] and q["n"] != 11276), key=lambda q: q["n"]); r = slice(q["first"], q["first"]+q["n"])
    if not src: P, N, U = (c[k][r].astype(float) for k in "PNU"); at, size = np.array(q["at"], float), np.array(q["size"], float)
    else:
        m = next(m for m in geo.fbx(VEYRONS, lambda ch: ch[0] == src and ch[-1] == cid)); turn = np.array([-1, 1, -1.])
        P, N, U = m["p"]*3*turn, m["n"]*turn, m["uv"]; at = np.array(q["at"], float)+[SHIFT.get(cid, 0), 0, 0]; P = P-(P.min((0, 1))+P.max((0, 1)))/2+at; size = np.ptp(P.reshape(-1, 3), axis=0)
    assert len(P) == faces, (cid, len(P)); return c, q, P, N, U, at, size


def models(cid):
    c, q, P, N, U, at, size = load(cid); i = geo.islands(P.astype("f4")); k = i.max()+1; lo = np.array([P[i == j].min((0, 1)) for j in range(k)]); hi = np.array([P[i == j].max((0, 1)) for j in range(k)]); d = np.sort(hi-lo, 1)
    win = (hi[:, 1] > 1.08) & (d[:, 1] > .2); door = np.array([in_door(cid, a, b) for a, b in zip(lo, hi)]) & bool(CARS[cid][2])
    out = [(cid, at, size, np.ones(len(P), bool), win[i])]
    if CARS[cid][2]: out.append((cid+"@doors", np.array(q["at"], float), np.array(q["size"], float), ~door[i], win[i]))
    return c, q, P, N, U, i, out


def box(p): return p.min((0, 1)), p.max((0, 1))


def look(name, c, q, P, N, U, use, win):
    from PIL import Image, ImageDraw
    n0 = len(c["P"]); c = dict(c, P=np.concatenate([c["P"], P.astype("f4")]), N=np.concatenate([c["N"], N.astype("f4")]), U=np.concatenate([c["U"], U.astype("f4")])); lay = [l for l in fix.scene(name.split("@")[0], c, False) if not (l[0]["name"] == q["name"] and l[0]["n"] not in (11276, 744))]
    for k, col in ((use & win, (0, 230, 90)), (use & ~win, (255, 0, 230)), (~use, (255, 225, 0))):
        if k.any(): lay.append((q, np.where(k)[0]+n0, dict(pic=None, col=col, r=.6, m=0), None))
    I = []
    for v in ("front", "rear", "side", "nose", "tail"): I.append(fix.render(c, lay, fix.view_of(name.split("@")[0], c, v), 1200, 714))
    V = Image.new("RGB", (2400, 714*3), (30, 30, 32))
    for k, im in enumerate(I): V.paste(im if isinstance(im, Image.Image) else Image.fromarray(np.asarray(im).astype("u1")), (k % 2*1200, k//2*714))
    ImageDraw.Draw(V).text((1220, 1450), name+"\ngreen = Window   pink = LampCover   yellow = stays in the doors", fill=(255, 255, 255), font_size=34); V.save(OUT+name.replace("@", "_")+".jpg", quality=88)


def main():
    ids = [a for a in sys.argv[1:] if not a.startswith("--")] or list(CARS); rows, text = {}, []
    sys.path.insert(0, ROOT+"tools/cabins"); from build import write_glb
    for cid in ids:
        c, q, P, N, U, i, M = models(cid)
        for name, at, size, use, win in M:
            parts, row = [], []; lo, hi = box(P[use]); mid = (lo+hi)/2
            off = np.abs(np.r_[lo-(at-size/2), hi-(at+size/2)]).max()
            for kind, k in (("Window", use & win), ("LampCover", use & ~win)):
                parts.append((kind, dict(p=P[k]/3, n=N[k], c=np.ones_like(P[k]), uv=U[k]))); a, b = box(P[k]); row.append((kind, ((a+b)/2-at)/3, (b-a)/3, int(k.sum())))
                assert k.sum() <= 18000
            info = write_glb(SYNC+name.replace("@", "_")+".glb", parts); assert all(info[r[0]]["triangles"] == r[3] for r in row) and sum(r[3] for r in row) == use.sum()
            # the file read again: the same corners, normals and uv, nothing lost
            back = {m["name"]: m for m in geo.glb(SYNC+name.replace("@", "_")+".glb", OUT+"pics")}; worst = [max(np.abs(back[k]["p"]/30-d["p"]).max() for k, d in parts), max(np.abs(back[k]["n"]-d["n"]/np.linalg.norm(d["n"], axis=2, keepdims=True)).max() for k, d in parts), max(np.abs(back[k]["uv"]-d["uv"]).max() for k, d in parts)]
            text.append("%-30s before %5d = Window %5d + LampCover %5d%s | pieces %d | box off the game's by %.4f studs | read again: point %.6f m, normal %.5f, uv %.6f" % (name, use.sum(), row[0][3], row[1][3], "  (+ %d stay in the doors)" % (~use).sum() if (~use).any() else "", len(set(i[use])), off, *worst)); print(text[-1], flush=True)
            rows[name] = dict(part=q["name"], mid=at/3, size=size/3, faces=int(use.sum()), new=row)
            if "--look" in sys.argv: look(name, c, q, P, N, U, use, win)
    if len(ids) == len(CARS):
        open(OUT+"check.txt", "w").write("\n".join(text)+"\n"); v = lambda a: "V(%.6f, %.6f, %.6f)" % tuple(a)
        L = ["local CARS = {"]
        for n, r in rows.items(): L += ['\t["%s"] = { part = "%s", mid = %s, size = %s, faces = %d, new = {' % (n, r["part"], v(r["mid"]), v(r["size"]), r["faces"])]+['\t\t{ "%s", at = %s, size = %s, faces = %d },' % (k, v(a), v(s), f) for k, a, s, f in r["new"]]+["\t} },"]
        f = HERE+"/GlassSplit31.luau"
        if os.path.exists(f): t = open(f, encoding="utf-8").read(); t = re.sub(r"(-- NUMBERS[^\n]*\n).*?(-- END NUMBERS)", lambda m: m[1]+"\n".join(L+["}"])+"\n"+m[2], t, flags=re.S); open(f, "w", encoding="utf-8", newline="\n").write(t)


if __name__ == "__main__": main()
