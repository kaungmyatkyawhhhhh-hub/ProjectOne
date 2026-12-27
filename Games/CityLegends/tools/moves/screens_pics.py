"""Draws the pages of CarScreens with Chrome (called by screens_test.py pics <folder> [cars] [night]): one sheet per car with
every page of every panel, and the panels laid on the car's seat picture (build/tour/pics/<id>__seat.jpg)."""
import glob, html, json, math, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + "/../..")
CHROME = "C:/Program Files/Google/Chrome/Application/chrome.exe"
def url(p): return "file:///" + os.path.abspath(p).replace("\\", "/").replace(" ", "%20")
FD = sorted(glob.glob(os.path.expanduser("~/AppData/Local/Roblox/Versions/*/content/fonts")), key=os.path.getmtime)[-1]
FILES = {"BuilderSans": ("BuilderSans-Regular.otf", "BuilderSans-Bold.otf"), "TitilliumWeb": ("TitilliumWeb-Regular.ttf", "TitilliumWeb-Bold.ttf"), "Arimo": ("Arimo-Regular.ttf", "Arimo-Bold.ttf"), "RobotoCondensed": ("RobotoCondensed-Regular.ttf",) * 2,
 "RobotoMono": ("RobotoMono-Regular.ttf",) * 2, "Sarpanch": ("Sarpanch-Regular.ttf", "Sarpanch-Bold.ttf"), "Montserrat": ("Montserrat-Regular.ttf", "Montserrat-Bold.ttf"), "SourceSansPro": ("SourceSansPro-Regular.ttf", "SourceSansPro-Bold.ttf"),
 "Ubuntu": ("Ubuntu-Regular.ttf",) * 2, "Jura": ("Jura-Regular.ttf",) * 2, "Michroma": ("Michroma-Regular.ttf",) * 2}
from fontTools.ttLib import TTFont
RATIO, CSS = {}, ""
for f, (a, b) in FILES.items():
    if not os.path.exists(f"{FD}/{a}"): a = b
    if not os.path.exists(f"{FD}/{b}"): b = a
    t = TTFont(f"{FD}/{a}"); h = t["hhea"]; RATIO[f] = t["head"].unitsPerEm / (h.ascent - h.descent + h.lineGap)
    CSS += "@font-face{font-family:'%s';font-weight:100 550;src:url('%s')}@font-face{font-family:'%s';font-weight:551 900;src:url('%s')}" % (f, url(FD + "/" + a), f, url(FD + "/" + b))
SY = ROOT + "/imports/sync/"
WT = {"Light": 300, "Regular": 400, "Medium": 500, "SemiBold": 600, "Bold": 700}
SIZE = {}
def picture(i, pics):
    p = pics.get(i)
    if p and p not in SIZE:
        from PIL import Image
        SIZE[p] = Image.open(p).size
    return p
def rgb(c, a=1): return "rgba(%d,%d,%d,%.3f)" % (*c, max(0, min(1, a)))
def lerp(k, t):
    for (a, x), (b, y) in zip(k, k[1:]):
        if a <= t <= b:
            q = 0 if b == a else (t - a) / (b - a)
            return [u + (v - u) * q for u, v in zip(x, y)] if isinstance(x, list) else x + (y - x) * q
    return k[-1][1]
def grad(g, base, bt):
    col, tr = g.get("Color") or [[0, [255, 255, 255]], [1, [255, 255, 255]]], g.get("Transparency") or [[0, 0], [1, 0]]
    if not isinstance(tr, list): tr = [[0, 0], [1, 0]]
    ts = sorted({k[0] for k in col} | {k[0] for k in tr})
    st = []
    for t in ts:
        c = lerp(col, t); st.append("%s %.1f%%" % (rgb([base[i] * c[i] / 255 for i in range(3)], (1 - bt) * (1 - lerp(tr, t))), t * 100))
    return "linear-gradient(%gdeg,%s)" % (g.get("Rotation", 0) + 90, ",".join(st))
def node(n, pics, pw, ph, order=0):
    if n["c"] in ("UIGradient", "UICorner", "UIStroke"): return ""
    if n.get("Visible") is False: return ""
    P, Z, A = n.get("Position", [0, 0, 0, 0]), n.get("Size", [0, 0, 0, 0]), n.get("AnchorPoint", [0, 0])
    w, h = Z[0] * pw + Z[1], Z[2] * ph + Z[3]
    x, y = P[0] * pw + P[1] - A[0] * w, P[2] * ph + P[3] - A[1] * h
    kid = {k["c"]: k for k in n["kids"] if k["c"].startswith("UI")}
    st = "left:%.2fpx;top:%.2fpx;width:%.2fpx;height:%.2fpx;z-index:%d;" % (x, y, w, h, n.get("ZIndex", 1))
    if n.get("Rotation"): st += "transform:rotate(%gdeg);" % n["Rotation"]
    bt = n.get("BackgroundTransparency", 0); bc = n.get("BackgroundColor3", [255, 255, 255])
    bg, inner = "", ""
    if bt < 1:
        bg = "background:%s;" % (grad(kid["UIGradient"], bc, bt) if "UIGradient" in kid and n["c"] != "ImageLabel" else rgb(bc, bt and 1 - bt or 1))
        if "UICorner" in kid:
            r = kid["UICorner"].get("CornerRadius", [0, 8]); bg += "border-radius:%.1fpx;" % min(r[0] * min(w, h) + r[1], min(w, h) / 2)
    if "UIStroke" in kid:
        s = kid["UIStroke"]; bg += "box-shadow:0 0 0 %gpx %s;" % (s.get("Thickness", 1), rgb(s.get("Color", [0, 0, 0]), 1 - s.get("Transparency", 0)))
    if n["c"] == "ImageLabel" and n.get("ImageTransparency", 0) < 1:
        p = picture(n.get("Image", ""), pics)
        if p:
            sw, sh = SIZE[p]; o, z = n.get("ImageRectOffset", [0, 0]), n.get("ImageRectSize", [0, 0])
            if z == [0, 0]: z = [sw, sh]
            iw, ih, ix, iy = w, h, 0, 0
            if n.get("ScaleType") == "Fit":
                k = min(w / abs(z[0]), h / abs(z[1])); iw, ih = abs(z[0]) * k, abs(z[1]) * k; ix, iy = (w - iw) / 2, (h - ih) / 2
            ox = o[0] + z[0] if z[0] < 0 else o[0]; kx, ky = iw / abs(z[0]), ih / abs(z[1])
            pos = "%.2fpx %.2fpx" % (-ox * kx, -o[1] * ky); size = "%.2fpx %.2fpx" % (sw * kx, sh * ky)
            g = [grad(kid["UIGradient"], [255, 255, 255], 0)] if "UIGradient" in kid else []
            if g and z[0] < 0: g = [g[0].replace("linear-gradient(%gdeg" % (kid["UIGradient"].get("Rotation", 0) + 90), "linear-gradient(%gdeg" % (270 - kid["UIGradient"].get("Rotation", 0)))]
            inner = "<i style=\"left:%.2fpx;top:%.2fpx;width:%.2fpx;height:%.2fpx;opacity:%.3f;%sbackground:%surl('%s') %s/%s no-repeat,%s;background-blend-mode:multiply;-webkit-mask:url('%s') %s/%s no-repeat\"></i>" % (
                ix, iy, iw, ih, 1 - n.get("ImageTransparency", 0), "transform:scaleX(-1);" if z[0] < 0 else "", "".join(q + "," for q in g), url(p), pos, size, rgb(n.get("ImageColor3", [255, 255, 255])), url(p), pos, size)
            if p.endswith(".jpg"): inner = inner[:inner.index("-webkit-mask")] + '"></i>'
    if n["c"] == "TextLabel" and n.get("Text"):
        f = n.get("FontFace", ["x/Arimo.json", "Regular"]); fam = f[0].split("/")[-1][:-5]; s = n.get("TextSize", 8)
        al = {"Left": "flex-start", "Right": "flex-end"}.get(n.get("TextXAlignment"), "center")
        inner += "<b data-w='%.1f' style=\"justify-content:%s;font:%d %.2fpx/1 '%s';color:%s;opacity:%.2f\"><u>%s</u></b>" % (w, al, WT.get(f[1], 400), s * RATIO[fam], fam, rgb(n.get("TextColor3", [0, 0, 0])), 1 - n.get("TextTransparency", 0), html.escape(n["Text"]))
    clip = "clip-path:inset(0);" if n.get("ClipsDescendants") else ""
    return "<div style=\"%s%s%s\">%s%s</div>" % (st, bg, clip, inner, "".join(node(k, pics, w, h) for k in n["kids"]))
HEAD = "<!doctype html><meta charset=utf-8><style>" + CSS + """*{margin:0;padding:0;box-sizing:content-box}body{background:#5a5f66;font:12px Arial;color:#fff}div,i,b{position:absolute}b{inset:0;display:flex;align-items:center;white-space:pre}u{text-decoration:none}
p{position:absolute;font:13px Arial;color:#ff0}</style>"""
JS = "<pre id=checks></pre><script>document.fonts.ready.then(()=>{let o='';for(const b of document.querySelectorAll('b')){const u=b.firstChild,w=u.getBoundingClientRect().width;if(w>+b.dataset.w+1.5)o+=b.closest('section').id+' | '+u.textContent+' | '+w.toFixed(0)+' > '+b.dataset.w+'\\n'}document.getElementById('checks').textContent=o})</script>"
def shoot(name, body, w, h, scale=1):
    f = name + ".html"; open(f, "w", encoding="utf-8").write(HEAD + "<body style='width:%dpx;height:%dpx;position:relative;overflow:hidden'>" % (w, h) + body + JS)
    a = [CHROME, "--headless=new", "--user-data-dir=" + name + "_prof", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--window-size=%d,%d" % (w, h + 150), "--force-device-scale-factor=%g" % scale, "--virtual-time-budget=4000", "--dump-dom", "--screenshot=" + name + ".png", url(f)]
    dom = subprocess.run(a, capture_output=True, timeout=120).stdout.decode("utf-8", "replace")
    import shutil; shutil.rmtree(name + "_prof", ignore_errors=True)
    i = dom.find("id=\"checks\">")
    from PIL import Image
    im = Image.open(name + ".png").convert("RGB").crop((0, 0, int(w * scale), int(h * scale))); im.save(name + ".png")
    return html.unescape(dom[i + 12:dom.find("</pre>", i)]).strip() if i > 0 else "PAGE FAILED"
SCENE = """
local out = {}
for _, id in { %s } do
	local m = car(id)
	local s = state(m)
	W.hour, W.night, W.station = %s, %s, "LO-FI CITY"
	local engine = { water = 91, oil = 104, oilp = 4.2, boost = 0.8, volt = 14.1, fuel = 0.62, load = 0.5 }
	R.mod_engine(engine)
	local music = Instance.new("Sound") music.Name = "Music" music.p.IsPlaying = true music.p.PlaybackLoudness = 330 music.Parent = R.services.SoundService
	go(s, 1.1)
	local cur = now()
	local function snap(name)
		for i, S in cur.panels do
			if S.kind == "screen" or name == "home" then table.insert(out, ('{"car":"%%s","i":%%d,"kind":"%%s","page":"%%s","W":%%d,"H":%%d,"tree":%%s}'):format(id, i, S.kind, name, S.W, S.H, R.json(S.root))) end
		end
	end
	snap("boot")
	go(s, 3) s.throttle, s.rpm, s.vel, s.gear = 0.55, 0.5, Vector3.new(0, 0, -60), "3"
	go(s, 1, 41) snap("home")
	for _, name in { "map", "list", "gauges", "park" } do
		for _, S in cur.panels do
			if S.kind == "screen" and (name ~= "gauges" or S.look.gauge) then
				if name == "park" then C.near[1], C.near[2], C.near[3] = 2.2, 1.4, 0.7 C.steer = 0.5 end
				CS.test.turn(S, name) CS.test.run(S.pages[name].b) CS.test.run(S.pages[name].fast)
				S.veil.Visible = false
			else S.nopage = true end
		end
		for i, S in cur.panels do if S.kind == "screen" and (name ~= "gauges" or S.look.gauge) then table.insert(out, ('{"car":"%%s","i":%%d,"kind":"screen","page":"%%s","W":%%d,"H":%%d,"tree":%%s}'):format(id, i, name, S.W, S.H, R.json(S.root))) end end
	end
	W.near = { { pos = m.PrimaryPart.CFrame * Vector3.new(1, 0, 36), fwd = m.PrimaryPart.CFrame.LookVector }, { pos = m.PrimaryPart.CFrame * Vector3.new(-9, 0, 70), fwd = m.PrimaryPart.CFrame.LookVector } }
	go(s, 0.3, 41)
	for _, M in cur.mirrors do table.insert(out, ('{"car":"%%s","i":0,"kind":"mirror","page":"%%s","W":%%d,"H":%%d,"tree":%%s}'):format(id, M.side, M.W, M.H, R.json({ p = { ClassName = "Frame", BackgroundTransparency = 1, Size = UDim2.fromOffset(M.W, M.H), _kids = M.gui:GetChildren() } }))) end
	R.run(2)
	m:Destroy()
end
print("[" .. table.concat(out, ",\\n") .. "]")
"""
def main(run, PRE, folder, cars):
    os.makedirs(folder, exist_ok=True); night = "night" in sys.argv
    code, out, err = run(PRE.replace('local function now()', 'function R.mod_engine(e) R.engine.now = e end\nlocal function now()') + SCENE % (",".join('"%s"' % c for c in cars), "21.6" if night else "16.2", "1" if night else "0"))
    if code or "[" not in out: print(out[-3000:], err[-3000:]); return
    warn = [l for l in out.splitlines() if "WARN" in l]
    if warn: print("\n".join(warn))
    J = json.loads(out[out.index('[{"car"'):], strict=False)
    json.dump(J, open(folder + "/trees.json", "w"))
    pics = {"icons": SY + "moves/screens_icons.png", "dials": SY + "moves/screens_dials.png", "cars": SY + "moves/screens_cars.png"}
    for i, n in (("128016283553022", "day"), ("88147812289212", "evening"), ("126257679177826", "night")):
        pics["rbxassetid://" + i] = f"{SY}cabin/mirror_{n}.png"
    import re
    art = open(ROOT + "/src/client/YangonMapArt.lua", encoding="utf-8").read()
    for c, r, i in re.findall(r"col = (\d+), row = (\d+), image = \"([^\"]+)\"", art): pics[i] = SY + "minimap_1to1/d_%s_%s.png" % (c, r)
    pics = {k: v for k, v in pics.items() if os.path.exists(v)}
    def sheet(cid):
        rows = [j for j in J if j["car"] == cid]; where = []; x = y = 8; line = 0; body = ""; wide = 1500
        for j in rows:
            w, h = j["W"], j["H"]
            if x + w > wide: x, y, line = 8, y + line + 26, 0
            body += "<section id='%s:%s'><div style='left:%dpx;top:%dpx;width:%dpx;height:%dpx'>%s</div><p style='left:%dpx;top:%dpx'>%s %s %s</p></section>" % (cid, j["page"], x, y, w, h, node(j["tree"], pics, w, h), x, y + h + 3, cid if x == 8 else "", j["kind"] if j["kind"] != "screen" else "", j["page"])
            where.append([j["kind"], j["page"], j["i"], x, y, w, h]); x += w + 14; line = max(line, h)
        json.dump(where, open(f"{folder}/{cid}.json", "w"))
        return cid, shoot(f"{folder}/{cid}", body, wide, y + line + 24)
    with ThreadPoolExecutor(6) as ex:
        for cid, c in ex.map(sheet, cars):
            print("==", cid)
            if c: print("   " + c.replace("\n", "\n   "))
