"""art.py: draws our own pictures for the Myanmar City screens (approved drawings: vault "City Legends/Pack tricks GUI 24
Dec"). Nothing here comes from the bought packs. Shapes are our own SVG / CSS, photographed by headless Chrome.
Usage: python tools/ui_pack/art.py      writes imports/ui_pack/*.png and src/client/PackArt.lua's piece table to the screen
Sheets: ui_pack.png (stretchable pieces), ui_icons.png, ui_icons2.png and ui_icons3.png (icons), ui_window.png, ui_dial_face / _gold / _red.png, ui_dots.png (tiled)."""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import math
import os
import subprocess
import tempfile

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "imports", "ui_pack")
CHROME = "C:/Program Files/Google/Chrome/Application/chrome.exe"
INK = "#07080c"
DARK = "#3a4054,#1c202c 55%,#0f1118"
# (24 Dec, evening: one solid colour per window) white pieces: the game gives them their colour with ImageColor3
WHITES = "#ffffff,#f0f0f0 50%,#e0e0e0"


def shoot(name, w, h, body, white=False):
    d = own_tmp()
    page = os.path.join(d, "p.html")
    open(page, "w", encoding="utf-8").write("<!doctype html><meta charset=utf-8><style>*{box-sizing:border-box;margin:0}body{width:%dpx;height:%dpx;overflow:hidden;position:relative}.a{position:absolute}</style>%s" % (w, h, body))
    out = os.path.join(OUT, name)
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-color-profile=srgb", "--default-background-color=00000000", "--user-data-dir=" + d, "--window-size=%d,%d" % (w, h + 200), "--screenshot=" + out, "file:///" + page.replace("\\", "/")], capture_output=True, timeout=60)
    a = np.array(Image.open(out).convert("RGBA").crop((0, 0, w, h)))
    if white:
        a[..., :3] = 255  # (a white shape with soft edges: no dark fringe when it is scaled)
    else:
        a[a[..., 3] == 0, :3] = (7, 8, 12)
    Image.fromarray(a).save(out, optimize=True)
    return a


# ---------------------------------------------------------------- the stretchable pieces
# k = the outline. In the sheet k is K px; the game sets SliceScale = wanted outline / K
K = 8
SHEET = []
PIECES = {}


def add(name, x, y, w, h, slice_, html):
    PIECES[name] = (x, y, w, h, slice_)
    SHEET.append('<div class=a style="left:%dpx;top:%dpx;width:%dpx;height:%dpx">%s</div>' % (x, y, w, h, html))


def box(grad, shadow):
    return '<div class=a style="inset:0;border:%dpx solid %s;background:linear-gradient(180deg,%s) padding-box;box-shadow:%s"></div>' % (K, INK, grad, shadow)


ring = "inset 0 0 0 %.1fpx #ffffff2b" % (K * .55)
lip = lambda top, low: "inset 0 %.1fpx 0 %s,inset 0 -%.1fpx 0 %s" % (K * .6, top, K * 1.1, low)
x = 440
for name, grad, sh in (
    ("tile", DARK, ring),
    ("red", "#ff5a62,#dc2f3c 50%,#c92431", lip("#ffffff55", "#00000055")),
    ("green", "#3fd77f,#27b863 50%,#1fa557", lip("#ffffff55", "#00000050")),
    ("paint", WHITES, lip("#ffffff", "#00000050")),
    ("dark", "#323848,#232836 50%,#1b1f2a", lip("#ffffff30", "#00000070")),
):
    add(name, x, 2, 48, 128, (20, 20, 28, 108), box(grad, sh))
    x += 52


def slant(name, y, grad, streak, left):
    """a band: 128 high, right end leaning in, two light streaks at a fixed place from the right end (so they never stretch)"""
    W, H, k = 420, 128, 7.5
    lean, li = 52, left
    poly = "0,0 %d,0 %d,%d %d,%d" % (W, W - lean, H, li, H)
    # the inside, k from every edge (the leaning right edge keeps the same thickness)
    dx = k * math.hypot(1, lean / H)
    r0, r1 = W - dx - lean * k / H, W - dx - lean * (H - k) / H
    l0, l1 = k * math.hypot(1, li / H) + li * k / H, k * math.hypot(1, li / H) + li * (H - k) / H
    inner = "%.1f,%.1f %.1f,%.1f %.1f,%.1f %.1f,%.1f" % (l0, k, r0, k, r1, H - k, l1, H - k)
    t = math.tan(math.radians(15)) * H
    st = "".join('<polygon points="%.1f,0 %.1f,0 %.1f,%d %.1f,%d" fill="%s" clip-path="url(#c%s)"/>' % (a, b, b - t, H, a - t, H, streak, name) for a, b in ((W - 250, W - 216), (W - 199, W - 188)))
    stops = "".join('<stop offset="%s" stop-color="%s"/>' % s for s in grad)
    svg = '<svg width=%d height=%d style="display:block"><defs><linearGradient id="g%s" x2=0 y2=1>%s</linearGradient><clipPath id="c%s"><polygon points="%s"/></clipPath></defs><polygon points="%s" fill="%s"/><polygon points="%s" fill="url(#g%s)"/>%s</svg>' % (W, H, name, stops, name, inner, poly, INK, inner, name, st)
    add(name, 2, y, W, H, (70, 0, 100, H), svg)


G3 = (("0", "#ffffff"), (".52", "#eeeeee"), ("1", "#d6d6d6"))
D3 = (("0", "#3a4054"), (".55", "#1c202c"), ("1", "#0f1118"))
slant("slant_paint", 2, G3, "#ffffffaa", 0)
slant("slant_dark", 134, D3, "#ffffff12", 0)
slant("slant_band", 266, G3, "#ffffffaa", 19)
# the red number, the red X, a card's edge, the window
add("badge", 440, 136, 48, 48, (18, 18, 30, 30), '<div class=a style="inset:0;border:%dpx solid %s;background:linear-gradient(180deg,#ff6b6b,#e02a35 55%%,#b81824)"></div>' % (K, INK))
add("x", 492, 136, 112, 112, None, '<svg width=112 height=112 viewBox="0 0 112 112"><defs><linearGradient id=xg x2=0 y2=1><stop stop-color="#ff6b6b"/><stop offset=.55 stop-color="#e02a35"/><stop offset=1 stop-color="#a81420"/></linearGradient></defs><g transform="rotate(4 56 56)"><rect x=9 y=9 width=94 height=94 fill="url(#xg)" stroke="%s" stroke-width=7 /><path d="M37 37L75 75M75 37L37 75" stroke="#fff" stroke-width=12 /></g></svg>' % INK)
add("edge", 608, 136, 48, 48, (18, 18, 30, 30), '<div class=a style="inset:0;border:%dpx solid %s;box-shadow:%s"></div>' % (K, INK, ring))
# a window's title bar (as wide as the window, two light streaks near its right end) and a panel with straight sides
add("bar", 2, 398, 420, 112, (30, 20, 60, 92), '''<svg width=420 height=112 style="display:block"><defs><linearGradient id=bg x2=0 y2=1><stop stop-color="#f6f6f6"/><stop offset=.5 stop-color="#e6e6e6"/><stop offset=1 stop-color="#d2d2d2"/></linearGradient><clipPath id=bc><rect x=8 y=8 width=404 height=96 /></clipPath></defs><rect width=420 height=112 fill="%s"/><rect x=8 y=8 width=404 height=96 fill="url(#bg)"/><g clip-path="url(#bc)"><polygon points="250,0 300,0 270,112 220,112" fill="#ffffffb0"/><polygon points="318,0 332,0 302,112 288,112" fill="#ffffffb0"/><rect x=8 y=8 width=404 height=4 fill="#ffffff"/><rect x=8 y=95 width=404 height=9 fill="#00000038"/></g></svg>''' % INK)
add("panel", 440, 390, 112, 118, (30, 30, 82, 88), '<div class=a style="inset:0;border:%dpx solid %s;background:linear-gradient(180deg,#232837,#171a24) padding-box;box-shadow:inset 0 0 0 3px #ffffff14"></div>' % (K, INK))
W, H = 128, 128
add("window", 440, 256, W, H, (44, 24, 84, 104), '''<svg width=128 height=128><defs><linearGradient id=wg x2=0 y2=1><stop stop-color="#262b3a"/><stop offset=.55 stop-color="#161922"/><stop offset=1 stop-color="#0e1017"/></linearGradient></defs>
<polygon points="0,0 128,0 117,128 11,128" fill="%s"/><polygon points="8.7,8 119.3,8 109.6,120 18.4,120" fill="url(#wg)"/></svg>''' % INK)
add("vip", 572, 256, 176, 128, None, '<div class=a style="inset:4px;background:linear-gradient(180deg,#24262c,#0c0d10);border:9px solid #f3f3ef;outline:4px solid %s;border-radius:18px"></div>' % INK)
add("rim", 758, 2, 256, 256, None, '<div class=a style="inset:0;border-radius:50%%;border:13px solid %s;box-shadow:inset 0 0 0 7px #ffffff55"></div>' % INK)

# ---------------------------------------------------------------- icons (24 x 24 drawings, 128 px cells)
I = {
    "cars": "M5 11l2-5.200A2.800 2.800 0 0 1 9.600 4h4.800A2.800 2.800 0 0 1 17 5.800L19 11a2.500 2.500 0 0 1 2 2.500V20h-4v-2H7v2H3v-6.500A2.500 2.500 0 0 1 5 11zm2.300 0h9.400l-1.500-4.200a.9.9 0 0 0-.8-.6H9.600a.9.9 0 0 0-.8.600zM5.500 13.500v2h3v-2zm10 0v2h3v-2z",
    "jobs": "M8 6V4.500A1.500 1.500 0 0 1 9.500 3h5A1.500 1.500 0 0 1 16 4.500V6h4a1 1 0 0 1 1 1v5.500l-7 1.500v-1h-4v1l-7-1.500V7a1 1 0 0 1 1-1zm2 0h4V5h-4zM3 14.500l7 1.500v1h4v-1l7-1.500V20a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z",
    "shop": "M2 3h3.500l.8 3H22l-2.500 9H8l-3-10H2zM9 17.500a2 2 0 1 1 0 4 2 2 0 0 1 0-4zm9 0a2 2 0 1 1 0 4 2 2 0 0 1 0-4z",
    "menu": "M3 5h18v3.200H3zm0 5.400h18v3.200H3zM3 15.800h18V19H3z",
    "gift": "M3 8h3.600A3.100 3.100 0 0 1 12 4.700 3.100 3.100 0 0 1 17.400 8H21v4H3zM4 13.500h6.800V21H5.500A1.500 1.500 0 0 1 4 19.500zm9.200 0H20v6a1.500 1.500 0 0 1-1.500 1.500h-5.300zM9.400 5.400a1.200 1.200 0 0 0 0 2.400h1.500c0-1.300-.6-2.400-1.500-2.400zm5.200 0c-.9 0-1.500 1.100-1.500 2.400h1.500a1.200 1.200 0 0 0 0-2.400z",
    "camera": "M8 5.500L9.600 3h4.800L16 5.500h4a2 2 0 0 1 2 2V18a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7.500a2 2 0 0 1 2-2zM12 8a4.700 4.700 0 1 0 0 9.400A4.700 4.700 0 0 0 12 8zm0 2.500a2.200 2.200 0 1 1 0 4.400 2.200 2.200 0 0 1 0-4.400z",
    "light": "M11.500 5C17 5 21.500 8 21.500 12s-4.500 7-10 7c-1.700 0-2.300-3-2.300-7s.6-7 2.300-7zM2 6l5.500 1v2.200L2 8.200zM2 10.900h5.500v2.200H2zM2 15.800l5.500-1V17L2 18z",
    "radio": "M7.200 2.200L18 7h1a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2h7.600L6.300 4.200zM8.500 10a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM14.500 11v2.200H19V11zm0 4v2.200H19V15z",
    "dots": "M4.500 9.300a2.700 2.700 0 1 1 0 5.400 2.700 2.700 0 0 1 0-5.400zm7.500 0a2.700 2.700 0 1 1 0 5.400 2.700 2.700 0 0 1 0-5.400zm7.500 0a2.700 2.700 0 1 1 0 5.400 2.700 2.700 0 0 1 0-5.400z",
    "left": "M16.500 3.500v17L5.500 12z",
    "right": "M7.500 3.500v17l11-8.500z",
    "up": "M3.500 16.500h17L12 5.500z",
    "down": "M3.500 7.500h17L12 18.500z",
    "nitro": "M12 2c.8 3.300 5.500 5.500 5.500 11.500a5.500 5.500 0 0 1-11 0c0-2.400 1-3.900 2.100-5.200.3 1.500 1 2.300 1.800 2.600C10 7.500 10.500 4.500 12 2zm.2 11c-1.700 1.400-2.400 2.300-2.400 3.500a2.300 2.300 0 0 0 4.600 0c0-1.400-1-2.200-2.200-3.500z",
    "fuel": "M4 4a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v7.500h.8A2.200 2.200 0 0 1 17 13.700v3.800a.9.9 0 0 0 1.800 0V9.300L16 6.500l1.500-1.500 3.500 3.500v9a3.100 3.100 0 0 1-6.200 0v-3.700H14V22H4zM6.500 4.500v4.200h5V4.500z",
    "bolt": "M14 1.800L4.800 13.600h5.700L9 22.200l10.200-12.800h-6.100z",
    "out": "M3 3h10v3H6.300v12H13v3H3zM14 6.500l7.500 5.500-7.500 5.500V14H9v-4h5z",
    "key": "M8 6.500a5.500 5.500 0 1 0 5.200 7.200H15l1.500 1.500 1.700-1.700 1.700 1.700 2.600-3-1.700-2H13.200A5.500 5.500 0 0 0 8 6.500zm-1.300 4a1.500 1.500 0 1 1 0 3 1.500 1.500 0 0 1 0-3z",
}
I["coin"] = "M12 2.200a9.800 9.800 0 1 0 0 19.600 9.800 9.800 0 0 0 0-19.600zM10.900 5.200h2.200v1.500c1.900.3 3.100 1.400 3.300 3.100h-2.500c-.2-.7-.8-1.100-1.800-1.100-1.100 0-1.700.4-1.700 1.100 0 .7.5 1 2.200 1.300 2.700.5 4.100 1.300 4.100 3.300 0 1.700-1.300 2.900-3.600 3.200v1.600h-2.200v-1.600c-2.200-.3-3.500-1.500-3.600-3.400h2.600c.1.900.8 1.300 2.100 1.300 1.300 0 2-.4 2-1.100 0-.8-.6-1-2.500-1.400-2.500-.5-3.800-1.300-3.800-3.200 0-1.600 1.200-2.800 3.200-3.100z"
I["check"] = "M9.300 20.200L2 12.900l3.300-3.300 4 4L18.800 4 22 7.300z"
I["clock"] = "M12 2.200a9.800 9.800 0 1 0 0 19.600 9.800 9.800 0 0 0 0-19.600zM10.600 6h2.800v5.400l3.700 2.200-1.400 2.400-5.100-3z"
GOLDEN = ("coin",)


def ring_of(n, r0, r1, cx=12, cy=12, flat=0.0, turn=-90):
    """n teeth / points: a star (flat 0) or a gear (flat = how much of a step the top of a tooth takes)"""
    pts = []
    for i in range(n):
        a = turn + i * 360 / n
        if flat:
            w, f = 360 / n * flat, 360 / n * 0.09
            for r, d in ((r1, -w - f), (r0, -w), (r0, w), (r1, w + f)):
                pts.append((r, a + d))
        else:
            pts += [(r0, a), (r1, a + 180 / n)]
    return "M" + "L".join("%.2f %.2f" % (cx + r * math.cos(math.radians(d)), cy + r * math.sin(math.radians(d))) for r, d in pts) + "z"


# the second sheet (the menu's screens): ui_icons2.png, 16 cells
I2 = {
    "house": "M12 2.500L22.500 11.500H20V21.500h-6v-6.500h-4v6.500H4V11.500H1.500z",
    "gear": ring_of(8, 10.8, 7.8, flat=.21) + "M12 8.300a3.700 3.700 0 1 0 0 7.400 3.700 3.700 0 0 0 0-7.400z",
    "trophy": "M6.500 2.500h11v2H22V8a5 5 0 0 1-5 5 5.500 5.500 0 0 1-3.500 2.700V18H17v3.500H7V18h3.500v-2.300A5.500 5.500 0 0 1 7 13 5 5 0 0 1 2 8V4.500h4.500zM4.500 7v1A2.500 2.500 0 0 0 6.500 10.450V7zm13 0v3.450A2.500 2.500 0 0 0 19.500 8V7z",
    "phone": "M7.500 1.500h9a2 2 0 0 1 2 2v17a2 2 0 0 1-2 2h-9a2 2 0 0 1-2-2v-17a2 2 0 0 1 2-2zM8 4.500v11.500h8V4.500zM10.500 18v2h3v-2z",
    "garage": "M12 2L22.500 7.500V21.500H19V10.500H5v11H1.500V7.500zM7 12.500h10v2.300H7zm0 3.900h10v2.300H7zm0 3.800h10v1.300H7z",
    "parcel": "M5.500 3H11v5H2.500zM13 3h5.500l3 5H13zM2.500 10H9.500v5l2.500-1.500 2.500 1.500v-5h7v11.500h-19z",
    "bus": "M5 2.500h14a2 2 0 0 1 2 2v14h-1.500V21H16v-2.500H8V21H4.500v-2.500H3v-14a2 2 0 0 1 2-2zM5.500 5.500v6h13v-6zM5.500 14v2.200h3V14zm10 0v2.200h3V14z",
    "star": ring_of(5, 11, 4.7, cy=12.8),
    "cup": "M2.500 9H17v2h1.800a3.200 3.200 0 0 1 0 6.400h-2.300A5.500 5.500 0 0 1 12 20H7.500a5 5 0 0 1-5-5zM17 13.200v2h1.600a1 1 0 0 0 0-2zM5.400 6.800c-1.500-1.900.9-2.900-.3-5.300h2.600c1.300 2.400-1 3.500.3 5.300zM11 6.800c-1.500-1.900.9-2.900-.3-5.300h2.600c1.300 2.400-1 3.500.3 5.300z",
    "bag": "M7 7V6.500a5 5 0 0 1 10 0V7h3.500l1 14.500h-19L3.500 7zm2.500 0h5v-.5a2.500 2.500 0 0 0-5 0z",
    "pin": "M12 1.500a8 8 0 0 1 8 8C20 15 12 22.500 12 22.500S4 15 4 9.500a8 8 0 0 1 8-8zM12 6.300a3.200 3.200 0 1 0 0 6.400 3.200 3.200 0 0 0 0-6.400z",
    "plan": "M2.500 2.500h19v19h-19zM5.500 5.500v5.500h6V5.500zM14 5.500v8H5.500v5H12V16h2.500v2.500h4V13.500h-2V11h2V5.500z",
    "plate": "M3 6h18a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM3.500 8.500v7H6v-7zM7.500 8.500V11H11V8.500zM7.500 13v2.500H11V13zM13 8.500v7h2.500v-7zM17 8.500V11h3.500V8.500zM17 13v2.500h3.500V13z",
    "day": "M6.500 1.500H9.500V3.500h5v-2h3v2H21.500v18h-19v-18h4zM5.500 9v9.500h13V9zM8 13.300l1.700-1.700 1.600 1.600 3.300-3.300 1.700 1.700-5 5z",
    "crate": "M2 3.500h20v17H2zM5 6.500v2L9.800 12 5 15.500v2h2.500L12 14.200l4.500 3.300H19v-2L14.200 12 19 8.500v-2h-2.500L12 9.800 7.500 6.500z",
    "flag": "M4 2h2.800v1.500H21l-3.500 5 3.500 5H6.800V22H4z",
}


# the third sheet (the upgrade screen): ui_icons3.png, 16 cells
CIRC = lambda x, y, r: "M%.2f %.2fa%.2f %.2f 0 1 0 0 %.2f %.2f %.2f 0 0 0 0-%.2fz" % (x, y - r, r, r, 2 * r, r, r, 2 * r)
I3 = {
    "engine": "M7.500 3H16.500V6H13.500V7.500H16L18 10V11.500H19.500V9H22.500V20H19.500V17.500H18V21H9.500L6.500 17.500H4.500V20.500H1.500V9.500H4.500V12.500H6V9.500L8 7.500H10.500V6H7.500zM8.500 11V15.500H10V11zM11.500 11V15.500H13V11zM14.500 11V15.500H16V11z",
    "turbo": "M11 4.500H22.500V10.500H19.100A8.500 8.500 0 1 1 11 4.500z" + CIRC(11, 13, 5) + ring_of(6, 4.0, 1.7, 11, 13),
    "exhaust": "M1.500 9.500H5V6H16.500V7.500H22.500V11H16.500V13H22.500V16.500H16.500V18H5V14.500H1.500zM7.800 8.700V15.300H9.300V8.700zM12 8.700V15.300H13.500V8.700z",
    "gearbox": CIRC(12, 12, 10.8) + "M6 6.300H8.200V10.900H10.900V6.300H13.100V10.900H15.800V6.300H18V13.100H13.100V17.700H10.900V13.100H8.200V17.700H6z",
    "tyre": CIRC(12, 12, 10.8) + CIRC(12, 12, 7.2) + CIRC(12, 12, 5.9) + "".join(CIRC(12 + 3.6 * math.sin(k * math.pi * .4), 12 - 3.6 * math.cos(k * math.pi * .4), 1.25) for k in range(5)),
    "coil": "M5.500 1.500H18.500V4.300H5.500zM6 8.600L18 5.800V8.700L6 11.500zM6 12.900L18 10.100V13L6 15.800zM6 17.200L18 14.400V17.300L6 20.100zM9 19.800H15V22.800H9z",
    "feather": "M21.500 2.300C13 2.300 5.500 7 5 15.500L2.200 21.200L4.500 22.500L7.200 18.600C15 18.600 19.700 14.500 19.500 11.200H16L20.600 8.500C21.200 6.500 21.500 4.500 21.500 2.300zM16.300 6.700L7.700 15.600L8.800 16.400L17.400 7.700z",
    "swap": "M2 4.500H13.500V1.300L22 6.500L13.500 11.700V8.500H2zM22 15.500H10.500V12.300L2 17.500L10.500 22.700V19.500H22z",
    "flame": "M12.500 1.500C13.500 5.500 19.800 8.500 19.800 15A7.800 7.800 0 0 1 4.200 15C4.200 11.500 6.300 9.500 7.300 7.500C8.500 8.500 9 9.500 9.300 10.500C11.500 8.500 12.500 5 12.500 1.500zM12 12.500C11.500 14.500 9 15.500 9 18A3 3 0 0 0 15 18C15 15.500 12.800 14.500 12 12.500z",
    "wing": "M1.500 4H22.500V10.500H20V8.500H17.500L18.300 14.500H21.500V18.500H2.500V14.500H5.700L6.500 8.500H4V10.500H1.500zM9.300 8.500L8.600 14.500H15.400L14.700 8.500z",
    "steer": CIRC(12, 12, 10.8) + CIRC(12, 12, 7.9) + "M4.300 9.800H19.700L19.900 13H15L13.800 19.700H10.200L9 13H4.100z",
    "gauge": "M12 3.500A10.500 10.500 0 0 1 22.500 14V19.500H1.500V14A10.500 10.500 0 0 1 12 3.500zM12 6.800A7.200 7.200 0 0 0 4.800 14V16.200H19.200V14A7.200 7.200 0 0 0 12 6.800zM10.300 14.800L16 8.300L13.700 15.500z",
    "gem": "M6 3H18L22.800 9.500L12 21.800L1.200 9.500zM7.300 5.200L4.500 9H8.500L10.500 5.200zM13.500 5.200L15.500 9H19.500L16.700 5.200zM5 11L10.200 17L8.400 11zM19 11H15.600L13.800 17z",
    "crown": "M1.800 6.500L7 11L12 3L17 11L22.200 6.500L20.300 17H3.700zM3.700 18.600H20.300V21.500H3.700z",
    "lock": "M7 10V7.500a5 5 0 0 1 10 0V10H19.500V21.500H4.500V10zM9.800 10H14.200V7.500a2.200 2.200 0 0 0-4.400 0zM10.800 13V18.500H13.200V13z",
    "sliders": "M2 5H8.500V2.800H13V5H22V8H13V10.200H8.500V8H2zM2 16H12V13.800H16.500V16H22V19H16.500V21.200H12V19H2z",
}


def icons(I=I):
    s = '<svg class=a width=0 height=0><defs><linearGradient id=ig x2=0 y2=1><stop stop-color="#fff"/><stop offset=1 stop-color="#ffc12e"/></linearGradient></defs></svg>'
    cells = {}
    for n, (name, d) in enumerate(I.items()):
        cx, cy = n % 8 * 128, n // 8 * 128
        cells[name] = (cx, cy)
        # (a 27.4-unit box round the 24-unit drawing: the outline is never cut)
        s += '<svg class=a style="left:%dpx;top:%dpx" width=128 height=128 viewBox="-1.7 -1.7 27.4 27.4"><path d="%s" fill="%s" stroke="%s" stroke-width=2.600 stroke-linejoin=round /><path fill-rule=evenodd fill="%s" d="%s"/></svg>' % (cx, cy, d, INK, INK, "url(#ig)" if name in GOLDEN else "#fff", d)
    return s, cells


# ---------------------------------------------------------------- the dial (the drawing's gauge, 208 units)
def dial():
    pt = lambda a, r: (100 + r * math.cos(math.radians(a)), 100 + r * math.sin(math.radians(a)))
    arc = lambda a, b, c, w: '<path d="M%.2f %.2fA82 82 0 %d 1 %.2f %.2f" fill=none stroke="%s" stroke-width=%s />' % (*pt(a, 82), int(b - a > 180), *pt(b, 82), c, w)
    head = '<svg width=512 height=512 viewBox="-4 -4 208 208" style="display:block"><defs><linearGradient id=d x2=0 y2=1><stop stop-color="#33363c"/><stop offset=.55 stop-color="#1c1e22"/><stop offset=1 stop-color="#101113"/></linearGradient><linearGradient id=y x2=0 y2=1><stop stop-color="#f6f8fa"/><stop offset=1 stop-color="#a9b1b9"/></linearGradient></defs>'
    shoot("ui_dial_face.png", 512, 512, head + '<circle cx=100 cy=100 r=99 fill="url(#d)" stroke="%s" stroke-width=5 />' % INK + arc(138, 402, INK, 17) + arc(140, 400, "#43474e", 11) + "</svg>")
    # (the coloured arcs are cut by the game: transparent everywhere else, same colour to the edge)
    for name, col, rgb in (("gold", "url(#y)", None), ("red", "#c42633", (196, 38, 51))):
        shoot("ui_dial_%s.png" % name, 512, 512, head + arc(140, 400, col, 11) + "</svg>")


# ---------------------------------------------------------------- the window (a picture of its own: 9-slice 44, 24, 84, 104)
def window():
    # the drawing's sides lean in 1.4% over the whole height: the stretched middle carries the lean, so the side is one straight line
    xs = ((0, 0), (.75, 24), (32.75, 104), (33.5, 128))
    left = lambda inset: [(x + inset, min(max(y, inset), 128 - inset)) for x, y in xs]
    poly = lambda inset: " ".join("%.2f,%.2f" % p for p in left(inset) + [(128 - x, y) for x, y in reversed(left(inset))])
    shoot("ui_window.png", 128, 128, '<svg width=128 height=128 style="display:block"><defs><linearGradient id=wg x2=0 y2=1><stop stop-color="#262b3a"/><stop offset=.55 stop-color="#161922"/><stop offset=1 stop-color="#0e1017"/></linearGradient></defs><polygon points="%s" fill="%s"/><polygon points="%s" fill="url(#wg)"/></svg>' % (poly(0), INK, poly(K)))


# 14 white rays, fading outward (the card tints them with ImageColor3 / ImageTransparency). Drawn 6x and made smaller:
# Chrome's conic gradient has hard stair-step edges, and a card shows this picture about 3x its size
def rays(sheet, k=6):
    x, y, w, h, _ = PIECES["rays"]
    yy, xx = (np.mgrid[0:h * k, 0:w * k] + 0.5) / k
    turn = np.degrees(np.arctan2(xx - w * 0.5, h * 0.46 - yy)) % 25.714
    fade = np.clip((0.96 - np.hypot(xx - w / 2, yy - h / 2) / (w / 2)) / 0.76, 0, 1)
    al = ((turn < 12.857) * fade * 255).astype(np.uint8)
    al = Image.fromarray(al).filter(ImageFilter.GaussianBlur(0.7 * k)).resize((w, h), Image.BOX)
    sheet[y:y + h, x:x + w, :3] = 255
    sheet[y:y + h, x:x + w, 3] = np.asarray(al)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    PIECES["rays"] = (758, 262, 248, 248, None)
    a = shoot("ui_pack.png", 1024, 512, "".join(SHEET))
    rays(a)
    Image.fromarray(a).save(os.path.join(OUT, "ui_pack.png"), optimize=True)
    s, cells = icons()
    shoot("ui_icons.png", 1024, 384, s)
    s2, cells2 = icons(I2)
    shoot("ui_icons2.png", 1024, 256, s2)
    s3, cells3 = icons(I3)
    shoot("ui_icons3.png", 1024, 256, s3)
    window()
    dial()
    shoot("ui_dots.png", 32, 32, '<div class=a style="inset:0;background:radial-gradient(circle at 50% 50%,#fff 0 28%,transparent 31%)"></div>', white=True)
    for n, p in PIECES.items():
        print("\t%s = { %d, %d, %d, %d%s }," % (n, *p[:4], ", Rect.new(%d, %d, %d, %d)" % p[4] if p[4] else ""))
    print("\t" + ", ".join('%s = { %d, %d }' % (n, *c) for n, c in cells.items()))
    print("\t" + ", ".join('%s = { %d, %d, 2 }' % (n, *c) for n, c in cells2.items()))
    print("\t" + ", ".join('%s = { %d, %d, 3 }' % (n, *c) for n, c in cells3.items()))
    for f in sorted(os.listdir(OUT)):
        print(f, os.path.getsize(os.path.join(OUT, f)))
