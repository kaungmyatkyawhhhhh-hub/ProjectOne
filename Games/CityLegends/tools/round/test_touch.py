"""test_touch.py: the phone's buttons on foot without Studio (vault "City Legends/2026-12-27 Phone controls - like PUBG.md").
  python tools/round/test_touch.py                 plays the stick, the run lock and every button (test_touch.lua) on 4 phones and a keyboard,
                                                   then measures every state: overlaps, 44 px, the safe area, the main button's place. About 15 s
  python tools/round/test_touch.py --prove         plants faults in a copy of the code: each one has to be caught
  python tools/round/test_touch.py --pics folder [small,notch,...] [en,my]    a picture of every state
(needs lua 5.4 on the PATH, or LUA=path, and Chrome)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, json, os, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..")).replace("\\", "/")
KIT = ROOT + "/tools/ui_pack"
sys.dont_write_bytecode = True
sys.path[:0] = [KIT]
sys.stdout.reconfigure(encoding="utf-8")
import luau

CHROME = "C:/Program Files/Google/Chrome/Application/chrome.exe"
lua = os.environ.get("LUA") or shutil.which("lua") or next(iter(glob.glob(os.path.expanduser("~/OneDrive/Documents/lua-5.4*/lua.exe"))), None)
TOP = 58
# width, height, the notch left and right, the home bar
SIZES = {"small": (667, 375, 0, 0, 0), "notch": (844, 390, 47, 47, 21), "iphone11": (896, 414, 48, 48, 21), "a51": (915, 412, 32, 0, 0)}
MINE = ["client/UI", "client/Sprint", "client/Punch", "client/GunBar", "client/GunsClient"]
CONTROLS = {"PunchButton", "FireButton", "JumpButton", "ReloadButton", "GetIn", "Slot1", "Slot2", "Slot3", "Slot4", "RunLock"}
# what has to be there in a state (the rest of CONTROLS must not)
STATES = {
    "foot": {"PunchButton", "JumpButton"},
    "car": {"PunchButton", "JumpButton", "GetIn"},
    "ride": {"JumpButton", "GetIn"},
    "gun1away": {"PunchButton", "JumpButton", "Slot1"},
    "gun1": {"FireButton", "JumpButton", "Slot1"},
    "four": {"PunchButton", "JumpButton", "Slot1", "Slot2", "Slot3", "Slot4"},
    "zap": {"FireButton", "JumpButton", "Slot1", "Slot2", "Slot3", "Slot4"},
    "cuffs": {"FireButton", "JumpButton", "Slot1", "Slot2", "Slot3", "Slot4"},
    "full": {"FireButton", "JumpButton", "ReloadButton", "GetIn", "Slot1", "Slot2", "Slot3", "Slot4"},
    "prison": {"PunchButton", "JumpButton"},
    "lockcard": {"JumpButton"},
    "run": {"PunchButton", "JumpButton", "RunLock"},
    "runhigh": {"PunchButton", "JumpButton", "RunLock"},
    "locked": {"PunchButton", "JumpButton", "RunLock"},
}
FAULTS = [  # name, file, old, new, a word of the complaint it has to cause
    ("GET IN stands on the main button", "client/UI", 'spot("GetInSpot", 196, 112, 62)', 'spot("GetInSpot", 172, 100, 62)', "lies on"),
    ("the weapon slots are too low for a finger", "client/GunBar", "q(66, 47)", "q(66, 44)", "too small"),
    ("JUMP hangs over the safe area", "client/UI", "JUMP = { x = 41,", "JUMP = { x = 26,", "outside the safe area"),
    ("the run lock doesn't let go for the stun gun", "client/Sprint", "not ok or slow ~= nil or", "not ok or", "the lock lets go: stun gun"),
    ("the run lock doesn't let go for the stick", "client/Sprint", "\tunlock()\n\tstick, from", "\tstick, from", "the stick touched again"),
    ("FIRE is not where PUNCH is", "client/GunsClient", "-UI.MAIN.y * k)", "-UI.MAIN.y * k - 12)", "the main button moved"),
]

VIEW = """<!doctype html><meta charset=utf-8><style>%s body{margin:0;width:%dpx;height:%dpx;overflow:hidden;background:#567 url('%s') center/cover} canvas{border-radius:inherit}</style><body>
<script>SW=%d;SH=%d;INSET=0;PHONE=0;PICS=%s;TREE={kids:[]}</script><script src='%s'></script><script>
const PAGES=%s, TOP=%d;
function region(g,s){const [W,H,L,R,B]=s;if(g.ScreenInsets==='None')return[0,0,W,H];const core=!g.IgnoreGuiInset,t=core?TOP:0;return[L,t,W-L-R,H-B-t]}
function guis(t){return t.kids.filter(g=>g.c==='ScreenGui'&&g.Enabled!==false).sort((a,b)=>(a.DisplayOrder||0)-(b.DisplayOrder||0))}
function measure(t,s){const out=[];const walk=(n,X,Y,w,h,K,path)=>{for(const q of layout(n,w,h)){const k=K*q.s,x=X+q.x*K,y=Y+q.y*K,m=q.n,p=path+'/'+m.Name;
 const text=m.c.startsWith('Text')&&(m.Text||'').trim()&&(m.TextTransparency||0)<1;let r=[x,y,q.w*k,q.h*k];
 if(text&&!m.TextWrapped&&!m.TextScaled){const tw=Math.min(q.w,textW(m,m.TextSize||8))*k,a=m.TextXAlignment||'Center';r=[a==='Left'?x:a==='Right'?x+q.w*k-tw:x+(q.w*k-tw)/2,y,tw,q.h*k]}
 out.push({p,n:m.Name,r,see:!!((m.Image&&(m.ImageTransparency||0)<1)||text||(m.BackgroundTransparency??0)<1),b:m.c.endsWith('Button')||m.Active===true});
 walk(m,x,y,q.w,q.h,k,p)}};
 for(const g of guis(t)){const [x,y,w,h]=region(g,s);walk(g,x,y,w,h,1,g.Name)}return out}
function paint(t,s){guis(t).forEach((g,i)=>{const [x,y,w,h]=region(g,s),el=document.createElement('div');el.style.cssText=`position:absolute;left:${x}px;top:${y}px;width:${w}px;height:${h}px;z-index:${i};isolation:isolate`;document.body.append(el);layout(g,w,h).forEach((c,j)=>draw(c,el,1,j,g.Name))});
 const [W,H,L,R,B]=s,add=c=>document.body.insertAdjacentHTML('beforeend','<div style="position:absolute;z-index:99;'+c+'"></div>');
 for(const x of [12,62])add(`left:${L+x}px;top:7px;width:44px;height:44px;border-radius:22px;background:#0009`);
 const pad=PAGES[0].state!=='lockcard';if(pad){add(`left:${L+21}px;top:${H-B-101}px;width:90px;height:90px;border-radius:45px;background:#fff3`);add(`left:${L+46}px;top:${H-B-76}px;width:40px;height:40px;border-radius:20px;background:#fff8`)} // (Roblox's stick)
 if(L)add(`left:0;top:${H*.28}px;width:${L*.62}px;height:${H*.44}px;border-radius:0 18px 18px 0;background:#000`);if(B)add(`left:${W*.33}px;bottom:7px;width:${W*.34}px;height:4px;border-radius:2px;background:#000`)}
(async()=>{while(!document.getElementById('checks'))await new Promise(r=>setTimeout(r,20));
 if(%d){paint(PAGES[0].tree,PAGES[0].size)}else{const pre=document.createElement('pre');pre.id='rects';pre.style.display='none';pre.textContent=JSON.stringify(PAGES.map(p=>measure(p.tree,p.size)));document.body.append(pre)}
 document.title='done'})();</script>"""


def url(p):
    return "file:///" + os.path.abspath(p).replace("\\", "/")


fonts = next(iter(glob.glob(os.path.expanduser("~/AppData/Local/Roblox/Versions/*/content/fonts"))), "").replace("\\", "/")
FACE = "".join("@font-face{font-family:%s;font-weight:%d;src:url('file:///%s/%s')}" % (f, w, fonts, n) for f, w, n in (
    ("B", 500, "BuilderSans-Medium.otf"), ("B", 700, "BuilderSans-Bold.otf"), ("B", 800, "BuilderSans-ExtraBold.otf"), ("M", 500, "Montserrat-Medium.ttf"), ("M", 700, "Montserrat-Bold.ttf"),
    ("M", 800, "Montserrat-Black.ttf"), ("X", 700, "BuilderExtended-Bold.otf"), ("My", 400, "NotoSansMyanmarUI-Regular.ttf")))
ART = ROOT + "/imports/"
PICS = {os.path.basename(p)[:-4]: url(p) for p in glob.glob(ART + "ui_pack/ui_*.png")}
PICS.update({"rbxassetid://" + k: url(ART + f) for k, f in {"89511358643510": "sync/ui27/fist.png", "83825952241880": "sync/night_lights/lamp_glow.png"}.items()})
PICS.update({"rbxassetid://" + k: url(ROOT + "/tools/guns/" + f + ".png") for k, f in {"78884807702938": "kit/icon_kite", "123842473570725": "ladder/icon_Shotgun", "109096734623568": "ladder/icon_Smg", "136958424906988": "ladder/icon_Rifle", "126386783759778": "ladder/icon_Handcuffs", "131519528269366": "ladder/icon_StunGun"}.items()})
BACK = url(ROOT + "/../../City Legends/2026-11-18 rebuild P3 - Strand Road - after.jpg")


def chrome(folder, name, pages, size, shot):
    w, h = size[:2]
    html = f"{folder}/{name}.html"
    pics = PICS if shot else {}
    open(html, "w", encoding="utf-8").write(VIEW % (FACE, w, h, BACK, w, h, json.dumps(pics), url(KIT + "/view.js"), json.dumps(pages), TOP, 1 if shot else 0))
    args = [CHROME, "--headless=new", "--user-data-dir=" + own_tmp(dir=folder), "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--virtual-time-budget=6000"]
    if shot:
        args += ["--window-size=%d,%d" % (w, h + 150), "--force-device-scale-factor=2", "--screenshot=" + shot]
    dom = subprocess.run(args + ["--dump-dom", url(html)], capture_output=True, timeout=90).stdout.decode("utf-8", "replace")
    if shot:
        from PIL import Image
        Image.open(shot).convert("RGB").crop((0, 0, w * 2, h * 2)).save(shot)
        return None
    a = dom.index('id="rects"')
    import html as text
    return json.loads(text.unescape(dom[dom.index(">", a) + 1:dom.index("</pre>", a)]))


def convert(folder, fault=None):
    os.makedirs(folder, exist_ok=True)
    for d in ("shared", "client", "client/Driving"):
        for f in glob.glob(f"{ROOT}/src/{d}/*.lua"):
            n = os.path.basename(f)[:-4]
            if "." in n or os.path.getsize(f) > 260000:
                continue
            t = open(f, encoding="utf-8").read()
            if fault and f"{d}/{n}" == fault[1]:
                assert t.count(fault[2]) == 1, f"the fault doesn't fit any more: {fault[0]}"
                t = t.replace(fault[2], fault[3])
            try:
                open(f"{folder}/{n}.lua", "w", encoding="utf-8").write(luau.convert(t, n)[0])
            except luau.Err as e:  # (somebody is in the middle of editing it: only a problem if the test needs it)
                print("skipped", e)


def play(mods, out, sizes, lang="en"):
    """the player's side at every size at the same time; returns the complaints"""
    os.makedirs(out, exist_ok=True)
    jobs = []
    for tag, (w, h, l, r, b) in sizes.items():
        env = dict(os.environ, TAG=tag, W=str(w), H=str(h), L=str(l), RI=str(r), B=str(b), GAMELANG=lang, PHONE="0" if tag == "pc" else "1")
        jobs.append((tag, subprocess.Popen([lua, HERE + "/test_touch.lua", mods, KIT + "/roblox.lua", out], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)))
    said, wrong = [], []
    for tag, p in jobs:
        t = p.communicate()[0].decode("utf-8", "replace").strip().splitlines()
        said += [x for x in t if " checks, " in x]
        wrong += [x for x in t if x.startswith("FAIL")]
        if p.returncode and not any(x.startswith("FAIL") for x in t):
            wrong.append("FAIL  %s stopped: %s" % (tag, " | ".join(t[:4])))
    return said, wrong


def over(a, b):
    return min(a[0] + a[2], b[0] + b[2]) - max(a[0], b[0]), min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1])


def judge(out, sizes, lang="en"):
    """every state's screen, measured"""
    pages, names = [], []
    for tag, size in sizes.items():
        for state in STATES:
            f = f"{out}/{tag}_{lang}_{state}.json"
            if os.path.exists(f):
                pages.append({"size": size, "tree": json.load(open(f, encoding="utf-8"))})
                names.append((tag, state))
    if not pages:
        return 0, ["FAIL  no screens"], {}
    all_rects = chrome(out, "measure_" + lang, pages, (800, 600), None)
    wrong, n, main, table = [], 0, {}, {}

    def ok(good, what):
        nonlocal n
        n += 1
        if not good:
            wrong.append("FAIL  " + what)

    for (tag, state), rects in zip(names, all_rects):
        W, H, L, R, B = sizes[tag]
        k = max(0.85, min(1.7, H / 390))
        at = f"{tag} {state}: "
        ctl = {q["n"]: q for q in rects if q["n"] in CONTROLS}
        ok(set(ctl) == STATES[state], at + f"there: {sorted(ctl)}, wanted: {sorted(STATES[state])}")
        table[(tag, state)] = {m: [round(v, 1) for v in q["r"]] for m, q in ctl.items()}
        rest = [q for q in rects if q["see"] and q["r"][2] * q["r"][3] < 0.3 * W * H and not any(q["p"] == c["p"] or q["p"].startswith(c["p"] + "/") or c["p"].startswith(q["p"] + "/") for c in ctl.values()) and "SpeedLines" not in q["p"]]
        rest = [(q["p"].split("/", 1)[1], q["r"]) for q in rest]
        rest += [("Roblox's top buttons", [L + 12, 7, 94, 44]), ("the stick", [L + 66 - 45, H - B - 56 - 45, 90, 90])]
        for m, q in ctl.items():
            x, y, w, h = q["r"]
            if m != "RunLock":
                ok(min(w, h) >= 44, at + f"{m} is too small for a finger: {w:.1f} x {h:.1f}")
            else:
                ok(min(w, h) >= 40, at + f"the lock is too small: {w:.1f}")
            ok(x >= L - 0.1 and y >= 0 and x + w <= W - R + 0.1 and y + h <= H - B + 0.1, at + f"{m} is outside the safe area: {x:.0f},{y:.0f} {w:.0f}x{h:.0f}")
            for name, r in rest + [(o, c["r"]) for o, c in ctl.items() if o > m]:
                dx, dy = over(q["r"], r)
                if not (m == "RunLock" and name == "the stick"):
                    ok(dx <= 0.6 or dy <= 0.6, at + f"{m} lies on {name} ({dx:.0f} x {dy:.0f} px)")
        big = ctl.get("PunchButton") or ctl.get("FireButton")
        if big:
            c = [big["r"][0] + big["r"][2] / 2, big["r"][1] + big["r"][3] / 2, big["r"][2]]
            first = main.setdefault(tag, c)
            ok(max(abs(a - b) for a, b in zip(c, first)) < 0.6, at + f"the main button moved: {c} / {first}")
            ok(big["r"][2] >= max(q["r"][2] for q in ctl.values()) - 0.1, at + "the main button is not the biggest")
            j = ctl.get("JumpButton")
            if j:
                far = ((j["r"][0] + j["r"][2] / 2 - c[0]) ** 2 + (j["r"][1] + j["r"][3] / 2 - c[1]) ** 2) ** 0.5
                ok(far <= 95 * k and j["r"][2] >= 55, at + f"JUMP is {far:.0f} px from the thumb, {j['r'][2]:.0f} px wide")
        # a drag on the free right half has to reach the camera: nothing big that takes the finger
        for q in rects:
            if q["b"]:
                dx, dy = over(q["r"], [W / 2, TOP, W / 2, H - TOP])
                ok(dx <= 0 or dy <= 0 or dx * dy < 0.12 * W * H, at + f"{q['p']} takes the finger from the camera ({dx:.0f} x {dy:.0f} px)")
    return n, wrong, table


if not lua:
    sys.exit("no lua 5.4 found: set LUA=path")
t0 = time.time()
tmp = own_tmp().replace("\\", "/")
bad = 0
if "--prove" in sys.argv:
    def prove(i):
        f = FAULTS[i]
        convert(f"{tmp}/m{i}", f)
        size = {"small": SIZES["small"], "notch": SIZES["notch"]}
        wrong = play(f"{tmp}/m{i}", f"{tmp}/o{i}", size)[1] + judge(f"{tmp}/o{i}", size)[1]
        return f, [x for x in wrong if f[4] in x], len(wrong)
    with ThreadPoolExecutor(6) as pool:
        for f, hit, n in pool.map(prove, range(len(FAULTS))):
            print(("caught  " if hit else "MISSED  ") + f[0] + (f"  ({n} complaints, e.g. {hit[0][6:]})" if hit else f"  ({n} other complaints)"))
            bad += not hit
elif "--pics" in sys.argv:
    i = sys.argv.index("--pics")
    folder = os.path.abspath(sys.argv[i + 1]).replace("\\", "/")
    want = sys.argv[i + 2].split(",") if len(sys.argv) > i + 2 else list(SIZES)
    langs = sys.argv[i + 3].split(",") if len(sys.argv) > i + 3 else ["en"]
    os.makedirs(folder, exist_ok=True)
    convert(tmp + "/m")
    todo = []
    for lang in langs:
        bad += len(play(tmp + "/m", tmp + "/o", {k: SIZES[k] for k in want}, lang)[1])
        todo += [(tag, lang, s) for tag in want for s in STATES if os.path.exists(f"{tmp}/o/{tag}_{lang}_{s}.json")]
    with ThreadPoolExecutor(8) as pool:
        list(pool.map(lambda j: chrome(tmp + "/o", "_".join(j), [{"size": SIZES[j[0]], "state": j[2], "tree": json.load(open(f"{tmp}/o/{'_'.join(j)}.json", encoding="utf-8"))}], SIZES[j[0]], f"{folder}/{'_'.join(j)}.png"), todo))
    print(len(todo), "pictures in", folder)
else:
    for name in MINE:
        t = open(f"{ROOT}/src/{name}.lua", encoding="utf-8").read()
        p = luau.convert(t, name)[1]
        # (client/UI has such lines, each right after a "then": fine)
        good = not p.warns and not p.unknown and p.main < 200 and (name == "client/UI" or not re.search(r"^\s*\(", re.sub(r"--\[\[.*?\]\]", "", t, flags=re.S), re.M))
        bad += not good
        print(("ok    " if good else "FAIL  ") + name + " compiles", "" if good else (p.warns, p.unknown, p.main))
    convert(tmp + "/m")
    said, wrong = play(tmp + "/m", tmp + "/o", dict(SIZES, pc=(1366, 768, 0, 0, 0)))
    n, off, table = judge(tmp + "/o", SIZES)
    print("\n".join(said + wrong + off))
    bad += len(wrong) + len(off)
    print(f"{len(SIZES)} phones x {len(STATES)} states: {n} measurements, {len(off)} wrong")
    if "--table" in sys.argv:
        for tag in SIZES:
            for s in ("full", "run"):
                print(tag, s, table.get((tag, s)))
shutil.rmtree(tmp, ignore_errors=True)
print(("ALL PASS" if not bad else f"{bad} THINGS ARE WRONG") + f" ({time.time() - t0:.0f} s)")
sys.exit(1 if bad else 0)
