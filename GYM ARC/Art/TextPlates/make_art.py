"""GYM ARC text plates (30 Nov 2026): SVG -> PNG with headless Chrome (transparent), for 9-slice plates behind text.
Usage: python make_art.py   -> *.png + preview.jpg next to this file."""
import os, subprocess
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"

SVG = {}

# a neutral grey face (tinted with ImageColor3): top-lit gradient, inner shadow, bottom depth lip, top gloss band
SVG["plate_fill"] = (512, 256, """
<defs>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#D2D2D2"/><stop offset=".2" stop-color="#BABABA"/><stop offset=".6" stop-color="#8A8A8A"/><stop offset="1" stop-color="#5C5C5C"/></linearGradient>
<linearGradient id="gl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".55"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<clipPath id="c"><rect x="4" y="4" width="504" height="248" rx="40"/></clipPath>
<filter id="b" x="-10%" y="-10%" width="120%" height="120%"><feGaussianBlur stdDeviation="9"/></filter>
</defs>
<g clip-path="url(#c)">
<rect x="4" y="4" width="504" height="248" fill="url(#g)"/>
<rect x="-10" y="-10" width="532" height="276" rx="52" fill="none" stroke="#000" stroke-opacity=".5" stroke-width="30" filter="url(#b)"/>
<rect x="4" y="234" width="504" height="18" fill="#000" fill-opacity=".3"/>
<rect x="22" y="18" width="468" height="44" rx="22" fill="url(#gl)"/>
</g>""")

# a neutral bevelled rim (tinted): light top, dark bottom, dark outer and inner lines
SVG["plate_rim"] = (512, 256, """
<defs>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset=".5" stop-color="#C4C4C4"/><stop offset="1" stop-color="#7A7A7A"/></linearGradient>
<mask id="m"><rect width="512" height="256" fill="#000"/><rect x="2" y="2" width="508" height="252" rx="42" fill="#fff"/><rect x="16" y="16" width="480" height="224" rx="28" fill="#000"/></mask>
</defs>
<rect width="512" height="256" fill="url(#g)" mask="url(#m)"/>
<rect x="3.5" y="3.5" width="505" height="249" rx="40.5" fill="none" stroke="#000" stroke-opacity=".7" stroke-width="3"/>
<rect x="15" y="15" width="482" height="226" rx="29" fill="none" stroke="#000" stroke-opacity=".55" stroke-width="2.5"/>
<path d="M 46 9 H 466" stroke="#fff" stroke-opacity=".8" stroke-width="2.5" stroke-linecap="round"/>""")

# the price pill: dark well, gold bevelled rim, inner shadow, bottom depth
SVG["price_pill"] = (384, 128, """
<defs>
<linearGradient id="f" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2E3A4D"/><stop offset=".2" stop-color="#232C3B"/><stop offset=".6" stop-color="#151D29"/><stop offset="1" stop-color="#0E141D"/></linearGradient>
<linearGradient id="r" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFE9A8"/><stop offset=".35" stop-color="#E9B94A"/><stop offset=".7" stop-color="#B68A38"/><stop offset="1" stop-color="#6E4D18"/></linearGradient>
<linearGradient id="gl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".22"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<clipPath id="c"><rect x="10" y="8" width="364" height="106" rx="53"/></clipPath>
<filter id="b" x="-10%" y="-20%" width="120%" height="140%"><feGaussianBlur stdDeviation="6"/></filter>
</defs>
<rect x="2" y="6" width="380" height="120" rx="60" fill="#05070B" fill-opacity=".9"/>
<rect x="2" y="2" width="380" height="118" rx="59" fill="url(#r)"/>
<rect x="2.75" y="2.75" width="378.5" height="116.5" rx="58" fill="none" stroke="#3A2708" stroke-width="1.5"/>
<g clip-path="url(#c)">
<rect x="10" y="8" width="364" height="106" fill="url(#f)"/>
<rect x="0" y="-6" width="384" height="134" rx="66" fill="none" stroke="#000" stroke-opacity=".7" stroke-width="22" filter="url(#b)"/>
<rect x="26" y="14" width="332" height="26" rx="13" fill="url(#gl)"/>
</g>
<rect x="10" y="8" width="364" height="106" rx="53" fill="none" stroke="#2A1C05" stroke-width="2"/>""")

# the gold rarity ribbon: a bevelled band with darker swallowtail ends folded behind
SVG["ribbon"] = (512, 120, """
<defs>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF4B8"/><stop offset=".2" stop-color="#FFDF6E"/><stop offset=".6" stop-color="#EDB236"/><stop offset="1" stop-color="#BE801A"/></linearGradient>
<linearGradient id="d" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#C58A1E"/><stop offset="1" stop-color="#8A5A10"/></linearGradient>
</defs>
<path d="M 4 26 H 70 V 112 H 4 L 30 69 Z" fill="url(#d)" stroke="#4A2F08" stroke-width="4" stroke-linejoin="round"/>
<path d="M 508 26 H 442 V 112 H 508 L 482 69 Z" fill="url(#d)" stroke="#4A2F08" stroke-width="4" stroke-linejoin="round"/>
<path d="M 44 96 L 70 112 V 96 Z" fill="#5E3D0B"/><path d="M 468 96 L 442 112 V 96 Z" fill="#5E3D0B"/>
<rect x="44" y="6" width="424" height="90" rx="12" fill="url(#g)" stroke="#4A2F08" stroke-width="4"/>
<rect x="46" y="82" width="420" height="12" fill="#7A4E0E" fill-opacity=".45"/>
<path d="M 60 15 H 452" stroke="#FFFBE0" stroke-opacity=".95" stroke-width="4" stroke-linecap="round"/>
<rect x="46" y="8" width="420" height="86" rx="10" fill="none" stroke="#FFF1B0" stroke-opacity=".35" stroke-width="2"/>""")

# the Frost Titan face: an ice panel in the frame's cut-corner octagon (604 x 252 sheet px -> viewBox 1208 x 504)
SVG["ice_panel"] = (1024, 428, """
<defs>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3A6FB4"/><stop offset=".22" stop-color="#27508F"/><stop offset=".62" stop-color="#162F63"/><stop offset="1" stop-color="#0C1A3D"/></linearGradient>
<radialGradient id="v" cx=".5" cy=".42" r=".75"><stop offset=".45" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#020617" stop-opacity=".62"/></radialGradient>
<radialGradient id="glow" cx=".5" cy=".3" r=".6"><stop offset="0" stop-color="#8FE3FF" stop-opacity=".30"/><stop offset="1" stop-color="#8FE3FF" stop-opacity="0"/></radialGradient>
<linearGradient id="gl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".30"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<clipPath id="c"><path id="oct" d="M 54 0 H 1154 L 1208 54 V 450 L 1154 504 H 54 L 0 450 V 54 Z"/></clipPath>
<filter id="b" x="-10%" y="-10%" width="120%" height="120%"><feGaussianBlur stdDeviation="16"/></filter>
</defs>
<g clip-path="url(#c)">
<rect width="1208" height="504" fill="url(#g)"/>
<g fill="#BFEFFF">
<path d="M -20 380 L 250 90 L 330 200 L 60 520 Z" fill-opacity=".07"/>
<path d="M 250 90 L 420 -20 L 520 60 L 330 200 Z" fill-opacity=".10"/>
<path d="M 760 520 L 980 250 L 1090 330 L 930 540 Z" fill-opacity=".06"/>
<path d="M 980 250 L 1230 40 L 1240 210 L 1090 330 Z" fill-opacity=".09"/>
<path d="M 520 60 L 700 -30 L 820 -30 L 610 150 Z" fill-opacity=".05"/>
<path d="M 60 -10 L 180 -10 L 40 150 L -10 110 Z" fill-opacity=".10"/>
<path d="M 1010 -10 L 1120 -10 L 1220 90 L 1220 150 Z" fill-opacity=".07"/>
</g>
<g stroke="#D8F6FF" stroke-opacity=".16" stroke-width="2" fill="none">
<path d="M 250 90 L 330 200 L 60 520"/><path d="M 330 200 L 520 60"/><path d="M 980 250 L 1090 330 L 930 540"/><path d="M 1090 330 L 1240 210"/>
</g>
<rect width="1208" height="504" fill="url(#glow)"/>
<rect width="1208" height="504" fill="url(#v)"/>
<use href="#oct" fill="none" stroke="#020617" stroke-opacity=".75" stroke-width="44" filter="url(#b)"/>
<rect x="0" y="474" width="1208" height="30" fill="#020617" fill-opacity=".38"/>
<path d="M 70 14 H 1138 L 1176 52 H 32 Z" fill="url(#gl)"/>
<g fill="#fff">
<path d="M 118 96 l 5 13 l 13 5 l -13 5 l -5 13 l -5 -13 l -13 -5 l 13 -5 Z" fill-opacity=".85"/>
<path d="M 1094 118 l 4 10 l 10 4 l -10 4 l -4 10 l -4 -10 l -10 -4 l 10 -4 Z" fill-opacity=".8"/>
<path d="M 1030 420 l 3 8 l 8 3 l -8 3 l -3 8 l -3 -8 l -8 -3 l 8 -3 Z" fill-opacity=".6"/>
<path d="M 180 410 l 3 8 l 8 3 l -8 3 l -3 8 l -3 -8 l -8 -3 l 8 -3 Z" fill-opacity=".55"/>
<circle cx="230" cy="60" r="3" fill-opacity=".7"/><circle cx="960" cy="70" r="2.5" fill-opacity=".6"/><circle cx="90" cy="250" r="2.5" fill-opacity=".5"/><circle cx="1130" cy="280" r="3" fill-opacity=".5"/>
</g>
</g>
<path d="M 56 5 H 1152 L 1203 56 V 448 L 1152 499 H 56 L 5 448 V 56 Z" fill="none" stroke="#8FD8FF" stroke-opacity=".55" stroke-width="4"/>""")

VIEWBOX = {"ice_panel": "0 0 1208 504"}

def render(name):
    w, h, body = SVG[name]
    vb = VIEWBOX.get(name, f"0 0 {w} {h}")
    svg = os.path.join(HERE, name + ".svg")
    open(svg, "w", encoding="utf8").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{vb}">{body}\n</svg>\n')
    out = os.path.join(HERE, name + ".png")
    subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000",
                    "--virtual-time-budget=3000", f"--window-size={w},{h}", f"--screenshot={out}",
                    "file:///" + svg.replace("\\", "/")], capture_output=True)
    im = Image.open(out).convert("RGBA")
    assert im.size == (w, h), (name, im.size)
    assert im.getchannel("A").getextrema()[0] == 0, name + ": background not transparent"
    return im

if __name__ == "__main__":
    ims = {n: render(n) for n in SVG}
    W = 1060; H = sum(i.size[1] for i in ims.values()) + 20 * len(ims) + 20
    sheet = Image.new("RGBA", (W, H), (90, 110, 140, 255)); y = 10
    for n, i in ims.items():
        sheet.alpha_composite(i, (10, y)); y += i.size[1] + 20; print(n, i.size)
    sheet.convert("RGB").save(os.path.join(HERE, "preview.jpg"), quality=90)
