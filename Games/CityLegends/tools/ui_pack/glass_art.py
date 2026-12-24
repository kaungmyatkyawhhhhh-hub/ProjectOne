"""glass_art.py: the pictures of the smoked-glass look (owner, 24 Dec 2026: "the colorful gui's dont fit a realistic game").
Drawn after the bought MERCHANT GUI and CRATES GUI (dark glass, hairline edge, diagonal light, one thin line of light), all
in ONE sheet so phones draw every button in one batch. The icons are our plain white drawings (art.py + I4 here).
Usage: python tools/ui_pack/glass_art.py   -> imports/ui_pack/ui_glass.png, ui_glyphs1..4.png, tables for client/PackKit.lua"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art  # (its Chrome camera, its icon drawings)

OUT, CIRC, ring_of = art.OUT, art.CIRC, art.ring_of
art.SHEET.clear()
art.PIECES.clear()
add = art.add
C = lambda *s: ",".join("rgb%s %s%%" % (str(c).replace(" ", ""), p) for c, p in zip(s, (0, 50, 100)))
BUTTONS = {
    # (owner, 24 Dec: "the studgui pack colors are good, its just that its colorful everywhere": its strong colours, only on what you press)
    "green": C((104, 214, 96), (54, 176, 62), (28, 130, 42)),  # the one to press, money
    "red": C((240, 86, 74), (208, 44, 42), (150, 22, 24)),
    "gold": C((252, 206, 96), (234, 168, 42), (180, 116, 20)),
    "blue": C((92, 172, 250), (42, 124, 220), (24, 80, 160)),
    "orange": C((252, 156, 74), (230, 112, 32), (172, 74, 16)),
    "purple": C((176, 116, 248), (130, 66, 214), (86, 38, 154)),
    "cyan": C((92, 214, 232), (36, 166, 190), (20, 112, 134)),
    "grey": C((156, 164, 173), (126, 134, 144), (103, 110, 120)),  # the picked tab: light steel
    "pink": C((248, 118, 190), (216, 62, 146), (152, 34, 100)),
    "tab": C((62, 67, 74), (49, 53, 59), (40, 43, 48)),  # not picked, the second choice
    "off": C((45, 48, 53), (37, 40, 44), (31, 33, 37)),
    "tile": C((44, 47, 52), (37, 40, 44), (31, 33, 37)),
}


def box(fade, top, line, radius=7, edge=.62):
    """a thin dark edge, a hairline of light inside it (brighter along the top), the fade"""
    return ('<div class=a style="inset:0;border:3px solid rgba(0,0,0,%.2f);border-radius:%dpx;background:linear-gradient(180deg,%s);background-clip:border-box;'
            'box-shadow:inset 0 0 0 2.5px rgba(255,255,255,%.2f)"></div><div class=a style="left:6px;right:6px;top:3px;height:3px;background:rgba(255,255,255,%.2f)"></div>') % (edge, radius, fade, line, top)


x = 2
for name, fade in BUTTONS.items():
    top, line = {"off": (.06, .05), "tile": (.10, .07), "tab": (.20, .10), "grey": (.6, .22)}.get(name, (.42, .14))
    add("b_" + name, x, 2, 48, 128, (20, 20, 28, 98), box(fade, top, line))
    x += 52
x = 2
for name in ("orange", "blue", "cyan", "green", "purple", "grey", "pink", "red"):
    # the title bar: a shade lighter than the window, one line of light under it
    lit = "226,74,66" if name == "red" else "224,231,238"
    add("h_" + name, x, 134, 48, 112, (20, 20, 28, 92),
        '<div class=a style="inset:0;border:3px solid rgba(0,0,0,.62);border-bottom:0;border-radius:9px 9px 0 0;background:linear-gradient(180deg,rgb(50,54,60),rgb(36,39,44));box-shadow:inset 0 2.5px 0 0 rgba(255,255,255,.26),inset 2.5px 0 0 0 rgba(255,255,255,.10),inset -2.5px 0 0 0 rgba(255,255,255,.10)"></div>'
        '<div class=a style="left:3px;right:3px;bottom:0;height:16px;background:linear-gradient(0deg,rgba(%s,.20),rgba(%s,0))"></div><div class=a style="left:0;right:0;bottom:0;height:4px;background:rgba(%s,.85)"></div>' % (lit, lit, lit))
    x += 52
add("panel", 422, 134, 112, 112, (30, 30, 82, 82), box("rgba(33,36,40,.965),rgba(25,27,31,.965) 50%,rgba(19,20,23,.965)", .22, .12, 9))
add("badge", 538, 134, 48, 48, (18, 18, 30, 30), box(BUTTONS["red"], .4, .14))
add("edge", 590, 134, 48, 48, (18, 18, 30, 30), '<div class=a style="inset:0;border:3px solid rgba(0,0,0,.62);border-radius:7px;box-shadow:inset 0 0 0 2.5px rgba(255,255,255,.13)"></div><div class=a style="left:6px;right:6px;top:3px;height:2.5px;background:rgba(255,255,255,.16)"></div>')
add("bands", 538, 190, 100, 56, None, '<svg width=100 height=56 style="display:block"><g fill="#fff"><polygon points="24,0 70,0 52,56 6,56" /><polygon points="80,0 98,0 80,56 62,56" /></g></svg>')
add("vip", 2, 250, 176, 128, (40, 40, 136, 88), '<div class=a style="inset:4px;background:linear-gradient(180deg,#24262c,#0c0d10);border:7px solid #e9ebee;outline:4px solid rgba(0,0,0,.7);border-radius:16px"></div>')
add("x", 182, 250, 112, 112, None, box(BUTTONS["red"], .42, .16, 9) + '<svg class=a style="inset:0" width=112 height=112 viewBox="0 0 112 112"><path d="M37 37L75 75M75 37L37 75" stroke="#fff" stroke-width=10 /></svg>')
SVG = '<svg width=%d height=%d viewBox="0 0 %d %d" style="display:block">%s</svg>'
add("spark", 298, 250, 64, 64, None, SVG % (64, 64, 64, 64, '<path fill="#fff" d="M32 0C34.500 21 43 29.500 64 32C43 34.500 34.500 43 32 64C29.500 43 21 34.500 0 32C21 29.500 29.500 21 32 0z"/>'))
add("rim", 758, 2, 256, 256, None, '<div class=a style="inset:0;border-radius:50%;border:5px solid rgba(0,0,0,.7);box-shadow:inset 0 0 0 5px rgba(228,233,238,.8)"></div>')
# the light in the glass (stretched over a window or a card): a pane from the lower left, one from the right, a glow on top
add("sheen", 758, 262, 248, 248, None, SVG % (248, 248, 248, 248, '<defs><linearGradient id=a x1=0 y1=1 x2=.75 y2=.35><stop stop-color="#fff" stop-opacity=".30"/><stop offset=1 stop-color="#fff" stop-opacity="0"/></linearGradient><linearGradient id=b x1=1 y1=.2 x2=.35 y2=1><stop stop-color="#fff" stop-opacity=".13"/><stop offset=1 stop-color="#fff" stop-opacity=".015"/></linearGradient><radialGradient id=c><stop stop-color="#fff" stop-opacity=".16"/><stop offset=1 stop-color="#fff" stop-opacity="0"/></radialGradient></defs><polygon points="0,78 66,164 24,248 0,248" fill="url(#a)"/><polygon points="248,44 248,248 142,248" fill="url(#b)"/><ellipse cx=126 cy=0 rx=70 ry=78 fill="url(#c)"/>'))
art.PIECES["shadow"] = (640, 262, 114, 114, (50, 50, 64, 64))

Q = "M8.200 9.200C8.200 6.800 9.800 5.500 12.100 5.500S16 6.800 16 8.800C16 11.400 13.300 11.600 13.300 13.700H10.700C10.700 10.700 13.200 10.400 13.200 8.900C13.200 8.200 12.800 7.800 12.100 7.800C11.300 7.800 10.900 8.300 10.900 9.200zM10.600 15.300H13.400V18H10.600z"
WEDGE = "".join("M12 12L%.2f %.2fA8 8 0 0 1 %.2f %.2fz" % (12 + 8 * np.sin(a), 12 - 8 * np.cos(a), 12 + 8 * np.sin(a + np.pi / 3), 12 - 8 * np.cos(a + np.pi / 3)) for a in (0, 2 * np.pi / 3, 4 * np.pi / 3))
I4 = {
    "vip": "M1.500 4.500H22.500V19.500H1.500z" + ring_of(5, 5.4, 2.3, cy=12.4),
    "wheel": CIRC(12, 12, 10.8) + CIRC(12, 12, 9) + WEDGE,
    "stats": "M2.500 13H7.500V21.500H2.500zM9.500 8H14.500V21.500H9.500zM16.500 2.500H21.500V21.500H16.500z",
    "medal": CIRC(12, 9, 7.5) + ring_of(5, 4.6, 2, cy=9.3) + "M6.500 16.300L4.500 23L8.500 21.500L11 23V18zM17.500 16.300L19.500 23L15.500 21.500L13 23V18z",
    "info": CIRC(12, 12, 10.8) + "M10.500 10.300H13.500V18H10.500zM10.500 5.800H13.500V8.600H10.500z",
    "warn": "M12 1.800L23.300 21.800H.7zM10.500 8.500H13.500L13 15H11zM10.600 16.500H13.400V19.200H10.600z",
    "mystery": "M2.500 2.500H21.500V21.500H2.500z" + Q,
    "ticket": "M1.500 5.500H22.500V9.800A2.200 2.200 0 0 0 22.500 14.200V18.500H1.500V14.200A2.200 2.200 0 0 0 1.500 9.800zM15 7.500V9.700H16.800V7.500zM15 10.900V13.100H16.800V10.900zM15 14.300V16.500H16.800V14.300z",
    "shield": "M12 1.300L21.500 4.800V12C21.500 17.500 17.500 21 12 22.800C6.500 21 2.500 17.500 2.500 12V4.800zM12 4.700V19.200C15.700 17.700 18.300 15.400 18.300 12V7z",
    "scroll": "M3.500 2H20.500V22H3.500zM6.800 6V8.200H17.200V6zM6.800 10.900V13.100H17.200V10.900zM6.800 15.800V18H13.500V15.800z",
    "upgrade": "M12 1.800L21.800 11.500H16.300V16H7.700V11.500H2.200zM7.700 18H16.300V22H7.700z",
    "sound": "M1.500 8.500H6.500L12.500 3.500V20.500L6.500 15.500H1.500zM14.800 8.400A5.200 5.200 0 0 1 14.800 15.600L16.400 17.200A7.500 7.500 0 0 0 16.400 6.800zM18 5.200A9.700 9.700 0 0 1 18 18.800L19.600 20.400A12 12 0 0 0 19.600 3.600z",
    "music": "M8 4.500L21 1.800V16A3.600 3.100 0 1 1 18 13V6.800L11 8.300V18.700A3.600 3.100 0 1 1 8 15.700z",
    "chat": "M1.800 3H22.200V16.500H12L6.500 22V16.500H1.800zM6 8.300V11H8.700V8.300zM10.700 8.300V11H13.400V8.300zM15.400 8.300V11H18.100V8.300z",
    "player": CIRC(12, 7, 5.3) + "M2 22C2 16.500 6 14 12 14S22 16.500 22 22z",
    "hammer": "M22.200 6.800A6.300 6.300 0 0 1 13.600 12.600L6.600 21.200A2.700 2.700 0 0 1 2.700 17.400L11.300 10.300A6.300 6.300 0 0 1 17.400 1.500L14 5L14.700 9.200L18.900 9.900L22.200 6.500z",
    "find": CIRC(10, 10, 8.3) + CIRC(10, 10, 5.2) + "M15.200 17.600L17.600 15.200L22.900 20.500L20.500 22.900z",
    "rocket": "M12 1C16 3.800 17.500 7.500 17.200 12.300L20.800 16V21.500L16 18.500H8L3.200 21.500V16L6.800 12.300C6.500 7.500 8 3.800 12 1zM12 6.800A2.500 2.500 0 1 0 12 11.800A2.500 2.500 0 0 0 12 6.800zM9.800 20H14.200L12 23.300z",
    "ask": CIRC(12, 12, 10.8) + Q,
    "skip": "M2 4L11.800 12L2 20zM12 4L21.800 12L12 20z",
    "news": "M1.800 3.500H22.200V20.500H1.800zM5 6.800V11.500H11.200V6.800zM13.200 6.800V8.700H19V6.800zM13.200 9.900V11.800H19V9.900zM5 13.500V15.300H19V13.500zM5 16.300V18H15V16.300z",
    "cash": "M1.200 5.500H22.800V18.500H1.200zM5.500 7.500A2.500 2.500 0 0 1 3.200 9.800V14.200A2.500 2.500 0 0 1 5.500 16.500H18.500A2.500 2.500 0 0 1 20.800 14.200V9.800A2.500 2.500 0 0 1 18.500 7.500z" + CIRC(12, 12, 3.3),
}


def glyphs(table):
    s = ""
    for n, d in enumerate(table.values()):
        cx, cy = n % 8 * 128, n // 8 * 128
        # (the same 27.4-unit box as before; a soft thin dark line instead of the thick black one)
        s += '<svg class=a style="left:%dpx;top:%dpx" width=128 height=128 viewBox="-1.7 -1.7 27.4 27.4"><path d="%s" fill="#000" fill-rule=evenodd stroke="#000" stroke-opacity=".5" fill-opacity=".5" stroke-width=1.500 stroke-linejoin=round /><path fill-rule=evenodd fill="#fff" d="%s"/></svg>' % (cx, cy, d, d)
    return s


if __name__ == "__main__":
    a = art.shoot("ui_glass.png", 1024, 512, "".join(art.SHEET))
    x, y, w, h, _ = art.PIECES["shadow"]
    s = np.zeros((h, w), np.uint8)
    s[27:h - 27, 27:w - 27] = 255
    a[y:y + h, x:x + w, :3] = 255
    a[y:y + h, x:x + w, 3] = np.asarray(Image.fromarray(s).filter(ImageFilter.GaussianBlur(11)))
    for n in ("bands", "spark", "sheen"):  # (white shapes: no dark fringe when they are scaled)
        x, y, w, h, _ = art.PIECES[n]
        a[y:y + h, x:x + w, :3] = 255
    Image.fromarray(a).save(os.path.join(OUT, "ui_glass.png"), optimize=True)
    for k, (t, rows) in enumerate(((art.I, 3), (art.I2, 2), (art.I3, 2), (I4, 3)), 1):
        art.shoot("ui_glyphs%d.png" % k, 1024, rows * 128, glyphs(t))
    for n, p in art.PIECES.items():
        print("\t%s = { %d, %d, %d, %d%s }," % (n, *p[:4], ", Rect.new(%d, %d, %d, %d)" % p[4] if p[4] else ""))
    print("\t" + "\n\t".join("%s = { %d, %d, 4 }," % (n, k % 8 * 128, k // 8 * 128) for k, n in enumerate(I4)))
