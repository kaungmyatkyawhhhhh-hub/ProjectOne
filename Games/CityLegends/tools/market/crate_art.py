"""crate_art.py: draws the three crate containers of the crate shop (the drawing the owner approved, 24 Dec 2026) into one
sheet: tools/market/crates_sheet.png, 1024 x 1024, cells of 512 x 416, and the car of the "?" tiles (places: client/CrateArt.lua).
Usage: python tools/market/crate_art.py      (needs Chrome; the fonts come from the installed Roblox)"""
import glob, os, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
def P(*p): return ' '.join(f'{x:.1f},{y:.1f}' for x,y in p)
def L(a,b,t): return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
def crate(uid,c,stripe,label,logo,trim,txt='#fff'):
    dk,md,lt,tp=c
    A,B,C=(26,108),(228,158),(356,112)      # top edge: left, front corner, right
    A2,B2,C2=(26,226),(228,290),(356,232)   # bottom edge
    D=(154,70)
    o=[f'<svg viewBox="0 0 382 310" class="crate"><defs><linearGradient id="l{uid}" x1="0" x2="1"><stop offset="0" stop-color="{md}"/><stop offset="1" stop-color="{lt}"/></linearGradient><linearGradient id="r{uid}" x1="0" x2="1"><stop offset="0" stop-color="{md}"/><stop offset="1" stop-color="{dk}"/></linearGradient><linearGradient id="s{uid}" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".22"/><stop offset=".35" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".45"/></linearGradient><filter id="b{uid}" x="-30%" y="-80%" width="160%" height="260%"><feGaussianBlur stdDeviation="11"/></filter></defs>']
    o.append(f'<ellipse cx="205" cy="270" rx="176" ry="24" fill="#000" opacity=".75" filter="url(#b{uid})"/>')
    o.append(f'<polygon points="{P(A,B,C,D)}" fill="{tp}"/>')
    for i in range(1,14):
        t=i/14;o.append(f'<polyline points="{P(L(A,B,t),L(D,C,t))}" stroke="{md}" stroke-width="2.4" fill="none" opacity=".75"/>')
    o.append(f'<polygon points="{P(A,B,B2,A2)}" fill="url(#l{uid})"/><polygon points="{P(B,C,C2,B2)}" fill="url(#r{uid})"/>')
    n=20
    for i in range(n):
        t0,t1,t2=(i+.0)/n,(i+.42)/n,(i+.56)/n
        o.append(f'<polygon points="{P(L(L(A,B,t0),L(A2,B2,t0),.07),L(L(A,B,t1),L(A2,B2,t1),.07),L(L(A,B,t1),L(A2,B2,t1),.93),L(L(A,B,t0),L(A2,B2,t0),.93))}" fill="{dk}" opacity=".55"/>')
        o.append(f'<polyline points="{P(L(L(A,B,t2),L(A2,B2,t2),.07),L(L(A,B,t2),L(A2,B2,t2),.93))}" stroke="#fff" stroke-width="1.3" opacity=".2" fill="none"/>')
    def band(a,b,a2,b2,u,v,f,op=1): o.append(f'<polygon points="{P(L(a,a2,u),L(b,b2,u),L(b,b2,v),L(a,a2,v))}" fill="{f}" opacity="{op}"/>')
    band(A,B,A2,B2,.62,.78,stripe,.94);band(B,C,B2,C2,.62,.78,stripe,.75)
    o.append(f'<polygon points="{P(A,B,B2,A2)}" fill="url(#s{uid})"/><polygon points="{P(B,C,C2,B2)}" fill="url(#s{uid})"/>')
    for t in(.5,): o.append(f'<polyline points="{P(L(L(B,C,t),L(B2,C2,t),.05),L(L(B,C,t),L(B2,C2,t),.95))}" stroke="#000" stroke-width="2.5" opacity=".6"/>')
    for t in(.2,.4,.62,.82):
        o.append(f'<polyline points="{P(L(L(B,C,t),L(B2,C2,t),.06),L(L(B,C,t),L(B2,C2,t),.94))}" stroke="#c9ced8" stroke-width="3" opacity=".85"/><polyline points="{P(L(L(B,C,t),L(B2,C2,t),.55),L(L(B,C,t+.1),L(B2,C2,t+.1),.57))}" stroke="#e8ebf1" stroke-width="4"/>')
    for a,b in((A,B),(B,C),(A2,B2),(B2,C2)): o.append(f'<polyline points="{P(a,b)}" stroke="{trim}" stroke-width="6" stroke-linecap="round"/>')
    for a,b in((A,A2),(B,B2),(C,C2)): o.append(f'<polyline points="{P(a,b)}" stroke="{trim}" stroke-width="7" stroke-linecap="round"/>')
    for q in(A,B,C,A2,B2,C2): o.append(f'<rect x="{q[0]-6:.1f}" y="{q[1]-6:.1f}" width="12" height="12" rx="2" fill="{trim}" stroke="#000" stroke-opacity=".5"/>')
    o.append(f'<polyline points="{P(A,B,C)}" stroke="#fff" stroke-width="1.4" opacity=".5" fill="none" transform="translate(0 -2.5)"/>')
    # lettering painted on the long side
    o.append(f'<g transform="matrix(1 .2475 0 1 44 128)"><text x="0" y="26" font-family="X" font-size="{31 if len(label)<8 else 25}" fill="{txt}" letter-spacing="1">{label}</text>{logo}</g></svg>')
    return ''.join(o)
PLANE='<path transform="translate(150 59) scale(.8)" d="M22 14v-2l-8-5V1.8C14 .8 13.200 0 12.300 0s-1.700.8-1.700 1.800V7l-8 5v2l8-2.500V17l-2 1.500V20l3.700-1 3.700 1v-1.500L14 17v-5.500z" fill="#fff"/>'
STAR='<path transform="translate(150 57) scale(.86)" d="M12 1l3.200 7 7.500.8-5.600 5.100 1.600 7.500L12 17.600 5.300 21.400l1.600-7.500L1.300 8.800 8.800 8z" fill="#15171e"/>'

CAR='<svg viewBox="0 0 64 26" style="left:0;top:0;width:448px;height:182px" fill="#fff"><path d="M3 19c-1-5 1-7 9-8 6-6 10-8 20-8 8 0 12 3 18 8 8 1 11 3 11 7 0 2-1 3-3 3h-3a6 6 0 0 0-12 0H23a6 6 0 0 0-12 0H6c-2 0-3-1-3-2z"/><circle cx="17" cy="21" r="4.300"/><circle cx="49" cy="21" r="4.300"/></svg>'
CRATES = [
    ("a", ("#1d2c3a", "#35506a", "#54789a", "#6b8fb0"), "#e8edf3", "BASIC", "", "#2b4056", "#fff"),
    ("b", ("#07080b", "#15171e", "#2b2f3b", "#3a3f4d"), "#ffc24a", "PREMIUM", STAR, "#d99a26", "#ffd675"),
    ("c", ("#8a2f00", "#d9560a", "#ff8424", "#ffa055"), "#1f5fd0", "SKYFREIGHT", PLANE, "#a63c04", "#fff"),
]
fonts = sorted(glob.glob(os.path.expanduser("~/AppData/Local/Roblox/Versions/*/content/fonts/BuilderExtended-Bold.otf")))[0].replace("\\", "/")
tmp = tempfile.mkdtemp()
page = "<!doctype html><meta charset=utf-8><style>@font-face{font-family:X;font-weight:400;src:url('file:///%s')}body{margin:0;background:transparent}svg{position:absolute;width:512px;height:416px}</style>" % fonts
for i, c in enumerate(CRATES):
    page += '<div style="position:absolute;left:%dpx;top:%dpx">%s</div>' % (i % 2 * 512, i // 2 * 416, crate(*c))
page += '<div style="position:absolute;left:544px;top:448px">%s</div>' % CAR  # the car of the "?" tiles, white: tinted in the game
open(tmp + "/p.html", "w", encoding="utf-8").write(page)
subprocess.run(["C:/Program Files/Google/Chrome/Application/chrome.exe", "--headless=new", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--default-background-color=00000000", "--window-size=1024,1024", "--virtual-time-budget=1500", "--screenshot=" + HERE.replace("\\", "/") + "/crates_sheet.png", "file:///" + tmp.replace("\\", "/") + "/p.html"], capture_output=True)
print("tools/market/crates_sheet.png")
