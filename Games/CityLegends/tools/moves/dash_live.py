"""The dashboards' second pictures (27 Dec 2026): for every dashboard in tools/lambo/cluster_live.py ONE extra picture with
clean patches over the needles and bars that were painted still, and the live needles, bars and marker lines that take their
place. The pictures already in Roblox stay as they are.

    python tools/moves/dash_live.py <cache folder> build [name,name]   draws both passes (slow), keeps them in the cache
    python tools/moves/dash_live.py <cache folder> pack                pictures in imports/sync/moves, DashGauges/LiveArt.lua
    python tools/moves/dash_live.py <cache folder> look <name>         a picture of the dash as the game shows it, cold and hot
"""
import json
import math
import os
import pickle
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
sys.path.insert(0, os.path.join(ROOT, "tools", "lambo"))
OUT = os.path.join(ROOT, "imports", "sync", "moves")
SKIP = {"gtrte"}  # (drawn, in no car)
WHOLE = {"evox", "brz", "evo6b", "evo6c", "gc8"}  # a new whole picture too (new dashboards, faces in the real car's colours)
NEW = {"evox", "brz"}  # nothing of theirs is in Roblox yet: LiveArt.lua holds their whole table


def build(cache, names):
    import cluster_live as CL
    import live_dials as LD

    todo = {**CL.BUILDERS, **CL.LATE}
    for name in names or [n for n in todo if n not in SKIP]:
        got = {}
        for on in (True,) if name in NEW else (False, True):
            LD.on = on
            sp = todo[name]()
            sp.build_fonts()
            sp.name = "evo6" if name == "evo6b" else name  # (its hood opening is the shared drawing's)
            CL.masked(sp)
            sp.name = name
            got[on] = sp
        if name in NEW:  # (one pass; its bars and lines still go in the second picture)
            got[False] = got[True]
        LD.on = False
        with open(os.path.join(cache, name + ".pkl"), "wb") as f:
            pickle.dump(got, f)
        a, b = got[False], got[True]
        print(name, "bars", len(getattr(b, "bars", [])), "slides", len(getattr(b, "slides", [])), "needles", len(a.needles), "->", len(b.needles), flush=True)


def key(im):
    return (im.size, im.tobytes())


def diff(a, b):
    """what the live pass left out (places in the old lists) and what it added"""
    drop, add = {}, {}
    for what in ("blocks", "fills", "fuels", "shows", "needles"):
        old, new = getattr(a, what), getattr(b, what)
        kn = [(key(e["im"]), e.get("bind")) for e in new]
        ko = [(key(e["im"]), e.get("bind")) for e in old]
        gone = [i + 1 for i, k in enumerate(ko) if k not in kn]
        if gone:
            drop[what] = gone
        add[what] = [e for e, k in zip(new, kn) if k not in ko]
    add["readouts"] = [r for r in b.readouts if r["font"] not in a.fonts]
    add["fonts"] = {k: f for k, f in b.fonts.items() if k not in a.fonts}
    return drop, add


def patches(a, b):
    """pieces of the clean picture where the two passes differ: boxes in picture pixels"""
    x = np.asarray(a.bg.convert("RGB")).astype(int)
    y = np.asarray(b.bg.convert("RGB")).astype(int)
    m = np.abs(x - y).max(axis=2) > 5
    if not m.any():
        return []
    g = Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.MaxFilter(9))
    soft = np.asarray(g.filter(ImageFilter.GaussianBlur(1.2))).astype(float)
    g = np.asarray(g) > 0
    # pieces that touch become one box
    lab = np.zeros(g.shape, int)
    boxes = []
    ys, xs = np.nonzero(g)
    seen = np.zeros(g.shape, bool)
    small = 4  # look for the pieces on a coarse grid: quick
    G = np.asarray(Image.fromarray((g * 255).astype("uint8")).resize((g.shape[1] // small + 1, g.shape[0] // small + 1), Image.BOX)) > 0
    seen = np.zeros(G.shape, bool)
    for j, i in zip(*np.nonzero(G)):
        if seen[j, i]:
            continue
        st, bx = [(j, i)], [i, j, i, j]
        seen[j, i] = True
        while st:
            q, p = st.pop()
            bx = [min(bx[0], p), min(bx[1], q), max(bx[2], p), max(bx[3], q)]
            for dq in (-1, 0, 1):
                for dp in (-1, 0, 1):
                    u, v = q + dq, p + dp
                    if 0 <= u < G.shape[0] and 0 <= v < G.shape[1] and G[u, v] and not seen[u, v]:
                        seen[u, v] = True
                        st.append((u, v))
        boxes.append([max(0, bx[0] * small - 2), max(0, bx[1] * small - 2), min(g.shape[1], (bx[2] + 1) * small + 2), min(g.shape[0], (bx[3] + 1) * small + 2)])
    out = []
    rgb = np.asarray(b.bg.convert("RGB"))
    mask = np.asarray(b.bg.getchannel("A")).astype(float) / 255 if b.bg.mode == "RGBA" else np.ones(g.shape)
    for x0, y0, x1, y1 in boxes:
        al = soft[y0:y1, x0:x1] * mask[y0:y1, x0:x1]
        out.append((Image.fromarray(np.dstack([rgb[y0:y1, x0:x1], al.clip(0, 255).astype("uint8")]), "RGBA"), x0, y0))
    return out


def outline(sp, w=512):
    """the dash's own lines, thin and white: a digital dash draws them first when it wakes up"""
    im = sp.bg.convert("RGB").convert("L")
    h = max(1, round(im.height * w / im.width))
    a = np.asarray(im.resize((w * 2, h * 2), Image.LANCZOS)).astype(float)
    b = np.asarray(Image.fromarray(a.astype("uint8")).filter(ImageFilter.GaussianBlur(5))).astype(float)
    e = np.clip((a - b) * 3.2 - 14, 0, 255)
    if sp.bg.mode == "RGBA":
        e = e * np.asarray(sp.bg.getchannel("A").resize((w * 2, h * 2))).astype(float) / 255
    e = Image.fromarray(e.astype("uint8")).resize((w, h), Image.LANCZOS)
    out = Image.new("RGBA", (w, h), (255, 255, 255, 0))
    out.putalpha(e)
    return out


class Pack:
    """shelf packing, the tall ones first; the picture grows from 256 x 128 to 1024 x 1024"""

    def __init__(self, ims):
        order = sorted(range(len(ims)), key=lambda i: -ims[i].height)
        for W, H in ((256, 128), (256, 256), (512, 256), (512, 512), (1024, 512), (1024, 1024)):
            at, x, y, row = {}, 0, 0, 0
            for i in order:
                w, h = ims[i].size
                if w > W:
                    break
                if x + w > W:
                    x, y, row = 0, y + row + 2, 0
                if y + h > H:
                    break
                at[i] = (x, y, w, h)
                x += w + 2
                row = max(row, h)
            if len(at) == len(ims):
                self.sheet = Image.new("RGBA", (W, H), (0, 0, 0, 0))
                for i, (x, y, w, h) in at.items():
                    self.sheet.paste(ims[i], (x, y))
                self.at = [at[i] for i in range(len(ims))]
                return
        raise SystemExit("too big for one picture")


def bleed(im):
    """the colour of the see-through pixels = their neighbours', so no dark edge shows when the game makes it small"""
    a = np.asarray(im).astype(float)
    al = a[..., 3:4] / 255
    acc, w = a[..., :3] * al, al.copy()
    for r in (1, 2, 4):
        f = lambda z: np.asarray(Image.fromarray(np.clip(z, 0, 255).astype("uint8")).filter(ImageFilter.BoxBlur(r))).astype(float)  # noqa: E731
        c = f(a[..., :3] * al)
        k = f(np.repeat(al * 255, 3, axis=2)) / 255
        fill = np.where(k > 0.004, c / np.maximum(k, 0.004), 0)
        a[..., :3] = np.where(w > 0, a[..., :3], fill)
        w = np.where(w > 0, w, (k[..., :1] > 0.004) * 1.0)
    return Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA")


def n_(v):
    s = ("%.3f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def row(vals):
    return "{ " + ", ".join(v if isinstance(v, str) else n_(v) for v in vals) + " }"


def flat(pts):
    return row([x for p in pts for x in p])


SCREENS = ("sv", "lp700", "huracan", "revuelto", "urus", "lfa", "maybach", "g20", "dbx", "r8g2")


def extras(got, name):
    """(picture, table lines) of one dashboard, or None when nothing in it stood still"""
    a, b = got[False], got[True]
    drop, add = diff(a, b)
    ims, rows = [], []

    def put(im):
        ims.append(im)
        return len(ims) - 1

    k = b.bg.width / b.W
    pt = [] if name in WHOLE else [(put(im), x / k, y / k, im.width / k, im.height / k) for im, x, y in patches(a, b)]
    bars = [(put(e["im"]), e) for e in getattr(b, "bars", [])]
    slides = [(put(e["im"]), e) for e in getattr(b, "slides", [])]
    needles = [(put(e["im"]), e) for e in add["needles"]]
    shows = [(put(e["im"]), e) for e in add["shows"]]
    fonts = {f: {ch: (put(g[0]), g) for ch, g in d["g"].items()} for f, d in add["fonts"].items()}
    line = put(outline(b)) if name in SCREENS else None
    if not ims:
        return None
    pk = Pack(ims)
    at = pk.at
    w = rows.append
    if drop:
        w("\t\tdrop = { " + ", ".join("%s = %s" % (d, row(v)) for d, v in drop.items()) + " },")
    if pt:
        w("\t\tpatches = {")
        for i, x, y, ww, hh in pt:
            w("\t\t\t" + row([*at[i], x, y, ww, hh]) + ",")
        w("\t\t},")
    if bars:
        w("\t\tbars = {")
        for i, e in bars:
            w("\t\t\t" + row([*at[i], e["left"], e["top"], '"%s"' % e["bind"], '"%s"' % e["grow"], e["steps"], flat(e["pts"])]) + ",")
        w("\t\t},")
    if slides:
        w("\t\tslides = {")
        for i, e in slides:
            w("\t\t\t" + row([*at[i], '"%s"' % e["bind"], flat(e["pts"])]) + ",")
        w("\t\t},")
    if needles:
        w("\t\tneedles = {")
        for i, e in needles:
            w("\t\t\t" + row([*at[i], e["x"], e["y"], '"%s"' % e["bind"], flat(e["pts"])]) + ",")
        w("\t\t},")
    if shows:
        w("\t\tshows = {")
        for i, e in shows:
            w("\t\t\t" + row([*at[i], e["left"], e["top"], '"%s"' % (e["when"] or "always")]) + ",")
        w("\t\t},")
    if fonts:
        w("\t\tfonts = {")
        for f, g in fonts.items():
            w("\t\t\t%s = { %s }," % (f, ", ".join('["%s"] = %s' % (ch, row([*at[i], q[1], q[2], q[3]])) for ch, (i, q) in g.items())))
        w("\t\t},")
        w("\t\treadouts = {")
        for r in add["readouts"]:
            w('\t\t\t{ font = "%s", x = %s, y = %s, align = "%s", len = %d, bind = "%s", color = { %d, %d, %d } },' % (r["font"], n_(r["x"]), n_(r["y"]), r["align"], r["len"], r["bind"], *r["tint"][:3]))
        w("\t\t},")
    if line is not None:
        w("\t\toutline = %s," % row([*at[line]]))
    return bleed(pk.sheet), rows


SVJ_BARS = [("oilC", [(50, 0), (130, 0.5), (170, 1)]), ("oilBar", [(0, 0), (4, 0.5), (10, 1)]), ("volt", [(8, 0), (12, 0.5), (16, 1)]),
            ("waterC", [(50, 0), (90, 0.5), (130, 1)]), ("fuel", [(0, 0), (1, 1)])]


def svj():
    """the Aventador SVJ's screen has its own drawing (tools/svj_cluster_art.py) with every ladder lit: its second picture holds
    the same ladders unlit, laid over the lit ones from the top down as far as the reading is missing"""
    import cluster_art

    sys.path.insert(0, os.path.join(ROOT, "tools"))
    src = open(os.path.join(ROOT, "tools", "svj_cluster_art.py"), encoding="utf-8").read()
    import re

    src = re.sub(r'FONTS = ".*?"', lambda _: 'FONTS = %r' % cluster_art.FONTDIR, src)
    mod = {"__name__": "svj_art", "__file__": os.path.join(ROOT, "tools", "svj_cluster_art.py")}
    exec(compile(src, "svj_cluster_art.py", "exec"), mod)
    lit = mod["Canvas"]()
    mod["static"](lit)
    dark = mod["Canvas"]()
    keep = mod["ladder"]

    def dim(c, x, y, h, n, red_top, lean=0.22):
        for i in range(n):
            yy, xx = y + h - i * h / n, x - (h - i * h / n) * lean
            c.rect(xx, yy - h / n * 0.62, xx + 22, yy, fill=(52, 16, 20, 255) if i >= n - red_top else (34, 40, 52, 255))

    mod["ladder"] = dim
    mod["static"](dark)
    mod["ladder"] = keep
    A, S = mod["A"], mod["S"]
    a = np.asarray(lit.im.convert("RGB")).astype(int)
    b = np.asarray(dark.im.convert("RGBA")).copy()
    ims, spec = [], []
    for k, (bind, pts) in enumerate(SVJ_BARS):
        x = [52, 104, 156, 1003, 1055][k]
        x0, x1, y0, y1 = x - 34, x + 23, 227, 379
        m = Image.new("L", (mod["W"] * S, mod["H"] * S), 0)
        ImageDraw.Draw(m).polygon([(p * S, q * S) for p, q in ((x - 1.5, y0), (x + 23.5, y0), (x + 23.5 - 33.4, y1), (x - 34.5, y1))], fill=255)
        c = b.copy()
        c[..., 3] = np.asarray(m)
        im = Image.fromarray(c, "RGBA").crop((x0 * S, y0 * S, x1 * S, y1 * S))
        ims.append(im.resize((round((x1 - x0) * A), round((y1 - y0) * A)), Image.LANCZOS))
        spec.append((x0, y0, bind, [(v, 1 - f) for v, f in pts][::1]))

    class Sp:
        pass

    sp = Sp()
    sp.bg = dark.im.convert("RGBA")
    ims.append(outline(sp))
    pk = Pack(ims)
    rows = ["\t\tbars = {"]
    for i, (x0, y0, bind, pts) in enumerate(spec):
        rows.append("\t\t\t" + row([*pk.at[i], x0, y0, '"%s"' % bind, '"down"', 14, flat(pts)]) + ",")
    rows += ["\t\t},", "\t\toutline = %s," % row([*pk.at[-1]])]
    return bleed(pk.sheet), rows, lit, dark


def pack(cache):
    os.makedirs(OUT, exist_ok=True)
    lua, names = [], []
    for f in sorted(os.listdir(cache)):
        if not f.endswith(".pkl"):
            continue
        name = f[:-4]
        got = pickle.load(open(os.path.join(cache, f), "rb"))
        r = extras(got, name) or ((None, ["\t\tonly = true,"]) if name in NEW else None)  # (only = no second picture)
        if not r:
            print(name, "nothing stood still")
            continue
        im, rows = r
        sp = got[True]
        if name in WHOLE:
            half = sp.bg.width // 2
            for i, bx in enumerate(((0, 0, half, sp.bg.height), (half, 0, sp.bg.width, sp.bg.height))):
                q = sp.bg.crop(bx).resize((1024 if half > 600 else 512, 512), Image.LANCZOS)  # (power of two; the label stretches it back)
                q.save(os.path.join(OUT, "dash_%s_bg_%d.png" % (name, i + 1)), optimize=True)
        if name in NEW:
            from cluster_live import spec_lua

            t, sheets = spec_lua(sp, {})
            for i, q in enumerate(sheets):
                q.save(os.path.join(OUT, "dash_%s_sheet_%d.png" % (name, i + 1)), optimize=True)
            rows = rows + ["\t\tart = {"] + ["\t" + l for l in t[1:-1]] + ["\t\t},"]
        if im:
            im.save(os.path.join(OUT, "dash_%s.png" % name), optimize=True)
        names.append(name)
        lua += ["\t%s = {" % name] + rows + ["\t},"]
        print(name, im and im.size)
    im, rows, _, _ = svj()
    im.save(os.path.join(OUT, "dash_svj.png"), optimize=True)
    names.append("svj")
    lua += ["\tsvj = {"] + rows + ["\t},"]
    p = os.path.join(ROOT, "src", "client", "DashGauges", "LiveArt.lua")
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write("-- made by tools/moves/dash_live.py (do not edit by hand): what the second picture of each dashboard holds\n")
        f.write("-- (DashGauges/Live.lua, IDS.<name>): patches over still needles, bars, marker lines, needles. Rects first (sheet\n")
        f.write("-- pixels: x, y, w, h), then places in the dashboard's own pixels.\n")
        f.write("return {\n" + "\n".join(lua) + "\n} :: { [string]: any }\n")
    print("wrote", p, os.path.getsize(p), "names", len(names))


def pointon(pts, v):
    if v <= pts[0][0]:
        return pts[0][1:]
    for a, b in zip(pts, pts[1:]):
        if v <= b[0]:
            f = (v - a[0]) / max(b[0] - a[0], 1e-9)
            return tuple(x + (y - x) * f for x, y in zip(a[1:], b[1:]))
    return pts[-1][1:]


STATES = {"cold": dict(waterC=34, oilC=34, oilBar=4.6, boostBar=-0.6, volt=13.9, waterCH=0.05, fuel=0.3, charge=0.4),
          "hot": dict(waterC=92, oilC=104, oilBar=5.2, boostBar=0.9, volt=14.2, waterCH=0.5, fuel=0.82, charge=0.7)}


def look(cache, name, out=None, w=1300):
    """the dash as the game draws it with the extra picture on top, cold and hot, under each other"""
    got = pickle.load(open(os.path.join(cache, name + ".pkl"), "rb"))
    a, b = got[False], got[True]
    drop, add = diff(a, b)
    ims = []
    for st in STATES.values():
        k = a.bg.width / a.W
        im = Image.new("RGBA", a.bg.size, (60, 60, 64, 255))
        im.alpha_composite((b if name in WHOLE else a).bg.convert("RGBA"))
        for p, x, y in [] if name in WHOLE else patches(a, b):
            im.alpha_composite(p, (x, y))

        def paste(p, left, top, c=None):
            s = p.resize((max(1, round(p.width / a.A * k)), max(1, round(p.height / a.A * k))), Image.LANCZOS) if c is None else c
            lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
            lay.paste(s, (round(left * k), round(top * k)))
            im.alpha_composite(lay)

        for e in getattr(b, "bars", []):
            f = pointon(e["pts"], st[e["bind"]])[0]
            f = min(1, max(0, f))
            if e["steps"]:
                f = round(f * e["steps"]) / e["steps"]
            p = e["im"]
            W, H = p.size
            bx = {"up": (0, H - round(H * f), W, H), "down": (0, 0, W, round(H * f)), "right": (0, 0, round(W * f), H), "left": (W - round(W * f), 0, W, H)}[e["grow"]]
            if bx[2] > bx[0] and bx[3] > bx[1]:
                paste(p.crop(bx), e["left"] + bx[0] / a.A, e["top"] + bx[1] / a.A)

        def turn(p, x, y, r):
            q = p.resize((max(1, round(p.width / a.A * k)), max(1, round(p.height / a.A * k))), Image.LANCZOS).rotate(-r, resample=Image.BICUBIC, expand=True)
            lay = Image.new("RGBA", im.size, (0, 0, 0, 0))
            lay.paste(q, (round(x * k - q.width / 2), round(y * k - q.height / 2)))
            im.alpha_composite(lay)

        for e in getattr(b, "slides", []):
            x, y, r = pointon(e["pts"], st[e["bind"]])
            turn(e["im"], x, y, r)
        for e in b.needles:
            if e["bind"] in st or e["bind"] in ("rpm", "kmh", "mph"):
                st = {**st, "rpm": 0.9 if st["fuel"] < 0.5 else 5.2, "kmh": 0 if st["fuel"] < 0.5 else 112, "mph": 0 if st["fuel"] < 0.5 else 70}
                turn(e["im"], e["x"], e["y"], pointon(e["pts"], st[e["bind"]])[0])
        ims.append(im.convert("RGB").resize((w, round(im.height * w / im.width)), Image.LANCZOS))
    o = Image.new("RGB", (w, sum(i.height for i in ims) + 6), (90, 90, 90))
    y = 0
    for i in ims:
        o.paste(i, (0, y))
        y += i.height + 6
    p = out or os.path.join(cache, name + "_look.jpg")
    o.save(p, quality=90)
    return p


LAMP_ORDER = ["left", "right", "high", "low", "hand", "brake", "tc", "tcoff", "fuel", "engine", "battery", "oil", "abs", "airbag", "belt", "temp", "cruise"]
LAMP_COL = {k: (56, 226, 88) for k in ("left", "right", "low", "cruise")} | {"high": (64, 128, 255)} | {k: (255, 48, 36) for k in ("hand", "brake", "battery", "oil", "airbag", "belt", "temp")}


def lamp_table():
    """Live.LAMPS out of DashGauges/Live.lua: {dash: {lamp: (x, y, size)}} in thousandths"""
    import re

    src = open(os.path.join(ROOT, "src", "client", "DashGauges", "Live.lua"), encoding="utf-8").read()
    body = src[src.index("Live.LAMPS = {"):]
    body = body[: body.index("\n}")]
    return {m.group(1): {k: tuple(float(v) for v in q.split(",")) for k, q in re.findall(r"(\w+) = \{ ([^}]*) \}", m.group(2))} for m in re.finditer(r"^\t(\w+) = \{ (.*) \},?$", body, re.M)}


SCENE = {"speed": "112", "alt": "70", "rpm": "5200", "unit": "km/h", "altUnit": "mph", "distUnit": "km", "mode": "SPORT", "driveMode": "NORMAL", "gearLeft": "RN12", "gearRight": "4567A",
         "gearLeft4": "RN12", "gearRight4": "4567", "gearPrev": "2", "gearNext": "4", "gAccel": "0.2", "gBrake": "0.0", "oilC": "104", "temp": "31.5", "tempUnit": "\u00b0C", "odo": "012480",
         "odoTrim": "12480", "trip": "18.6", "clock": "21:47", "range": "410", "date": "27.12.2026", "bandFM": "FM", "station": "Radio Riviera", "stationShort": "Radio Riviera"}


def scene(cache, name, lamps=(), on=("always", "moving", "sport", "kmh", "gearD", "lights"), v=5.2, kmh=112, w=1300):
    """one moment as the game shows it, numbers and warning lamps too: for placing the lamps and for a last look"""
    got = pickle.load(open(os.path.join(cache, name + ".pkl"), "rb"))
    a, b = got[False], got[True]
    drop, _ = diff(a, b)
    st = {**STATES["hot"], "rpm": v, "kmh": kmh, "mph": kmh / 1.609, "water": 0.5, "dial": kmh}
    k = a.bg.width / a.W
    im = Image.new("RGBA", a.bg.size, (60, 60, 64, 255))
    im.alpha_composite((b if name in WHOLE else a).bg.convert("RGBA"))
    for p, x, y in [] if name in WHOLE else patches(a, b):
        im.alpha_composite(p, (x, y))

    def paste(p, left, top, rot=0, mid=False):
        q = p.resize((max(1, round(p.width / a.A * k)), max(1, round(p.height / a.A * k))), Image.LANCZOS)
        if rot:
            q = q.rotate(-rot, resample=Image.BICUBIC, expand=True)
        x, y = (left * k - q.width / 2, top * k - q.height / 2) if mid else (left * k, top * k)
        x, y = round(x), round(y)
        c = q.crop((max(0, -x), max(0, -y), min(q.width, im.width - x), min(q.height, im.height - y)))
        if c.width > 0 and c.height > 0:
            im.alpha_composite(c, (max(0, x), max(0, y)))

    keep = lambda what: [e for i, e in enumerate(getattr(a, what)) if i + 1 not in drop.get(what, ())]  # noqa: E731
    for e in keep("blocks"):
        if e["v"] < (kmh / 1.609 if e.get("bind") == "mph" else v):
            paste(e["im"], e["left"], e["top"])
    for e in keep("fills"):
        f = min(1, max(0, pointon(e["pts"], v + e.get("lead", 0))[0]))
        if f > 0:
            paste(e["im"].crop((0, 0, max(1, round(e["im"].width * f)), e["im"].height)), e["left"], e["top"])
    for e in keep("fuels"):
        paste(e["im"].crop((0, 0, round(e["im"].width * st["fuel"]), e["im"].height)), e["left"], e["top"])
    for e in getattr(b, "bars", []):
        f = min(1, max(0, pointon(e["pts"], st[e["bind"]])[0]))
        f = round(f * e["steps"]) / e["steps"] if e["steps"] else f
        W, H = e["im"].size
        bx = {"up": (0, H - round(H * f), W, H), "down": (0, 0, W, round(H * f)), "right": (0, 0, round(W * f), H), "left": (W - round(W * f), 0, W, H)}[e["grow"]]
        if bx[2] > bx[0] and bx[3] > bx[1]:
            paste(e["im"].crop(bx), e["left"] + bx[0] / a.A, e["top"] + bx[1] / a.A)
    for e in b.shows:
        if (e["when"] or "always") in on:
            paste(e["im"], e["left"], e["top"])
    for e in getattr(b, "slides", []):
        x, y, r = pointon(e["pts"], st[e["bind"]])
        paste(e["im"], x, y, r, True)
    for e in b.needles:
        paste(e["im"], e["x"], e["y"], pointon(e["pts"], st[e["bind"]])[0], True)
    if a.marker:
        q = pointon([(p[0],) + tuple(p[1:]) for p in a.marker["pts"]], v)
        ImageDraw.Draw(im).line([q[0] * k, q[1] * k, q[2] * k, q[3] * k], fill=tuple(a.marker["color"][:3]), width=max(1, round(a.marker["w"] * k)))
    if "3" in b.gear["sprites"]:
        paste(b.gear["sprites"]["3"]["im"], b.gear["x"], b.gear["y"], 0, True)
    for r in b.readouts:
        if r["when"] and r["when"] not in on:
            continue
        g = b.fonts[r["font"]]["g"]
        t = [c for c in SCENE.get(r["bind"], "0")[: r["len"]] if c in g]
        wide = sum(g[c][3] for c in t)
        x = r["x"] - (wide if r["align"] == "r" else wide / 2 if r["align"] == "m" else 0)
        for c in t:
            q, ox, oy, adv = g[c]
            if q.width > 0 and q.height > 0 and c != " ":
                tint = Image.new("RGBA", q.size, tuple(r["tint"][:3]) + (255,))
                m = np.asarray(q).astype(float)
                m[..., :3] *= np.asarray(r["tint"][:3], float) / 255
                paste(Image.fromarray(m.astype("uint8"), "RGBA"), x + ox, r["y"] + oy)
            x += adv
    im = im.convert("RGB").resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    sheet = Image.open(os.path.join(OUT, "dash_lamps.png")).getchannel("A")
    for key, (x, y, s) in lamp_table().get(name, {}).items():
        if key in lamps or "all" in lamps:
            i, q = LAMP_ORDER.index(key), max(4, round(s / 1000 * im.height))
            m = sheet.crop((i % 8 * 64, i // 8 * 64, i % 8 * 64 + 64, i // 8 * 64 + 64)).resize((q, q), Image.LANCZOS)
            im.paste(Image.new("RGB", (q, q), LAMP_COL.get(key, (255, 164, 30))), (round(x / 1000 * im.width - q / 2), round(y / 1000 * im.height - q / 2)), m)
    return im


if __name__ == "__main__":
    cache, what = sys.argv[1], sys.argv[2]
    os.makedirs(cache, exist_ok=True)
    if what == "build":
        build(cache, sys.argv[3].split(",") if len(sys.argv) > 3 else None)
    elif what == "pack":
        pack(cache)
    elif what == "look":
        for n in sys.argv[3].split(","):
            print(look(cache, n))
