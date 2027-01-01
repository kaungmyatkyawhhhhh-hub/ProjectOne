"""preview.py: pictures of our screens without Studio: the real client modules run under plain Lua 5.4 (luau.py turns them
into it, roblox.lua stands in for Roblox), view.js lays the result out like Roblox and headless Chrome photographs it.
Usage: python tools/ui_pack/preview.py outfolder [screen name part] [phone|small|pc] [en|my]
It is a drawing of what the code builds, not the game: fonts, strokes and slices are Roblox's own only in Studio."""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob
import json
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import luau

sys.stdout.reconfigure(encoding="utf-8")

SRC = os.environ.get("SRC") or os.path.join(HERE, "..", "..", "src")  # (SRC=folder: an older copy, for a before picture)
ART = os.path.join(HERE, "..", "..", "imports", "ui_pack")
VAULT = os.path.join(HERE, "..", "..", "..", "..", "City Legends")
CHROME = "C:/Program Files/Google/Chrome/Application/chrome.exe"
out = os.path.abspath(sys.argv[1])
only = sys.argv[2] if len(sys.argv) > 2 else ""
sizes = {"phone": (812, 375, 58, 1), "small": (667, 375, 58, 1), "wide": (844, 390, 58, 1), "pc": (1600, 900, 58, 0), "hd": (1280, 720, 58, 0)}
if len(sys.argv) > 3 and sys.argv[3]:
    sizes = {k: v for k, v in sizes.items() if k in sys.argv[3].split(",")}
langs = sys.argv[4].split(",") if len(sys.argv) > 4 else ["en", "my"]
os.makedirs(out, exist_ok=True)
for f in glob.glob(out + "/*.json") + glob.glob(out + "/*.html"):
    os.remove(f)

mods = own_tmp()
for d in ("shared", "client", "client/Driving"):
    for f in glob.glob(os.path.join(SRC, d, "*.lua")):
        n = os.path.basename(f)[:-4]
        if os.path.getsize(f) > 260000 or "." in n:
            continue
        try:
            open(os.path.join(mods, n + ".lua"), "w", encoding="utf-8").write(luau.convert(open(f, encoding="utf-8").read(), n)[0])
        except luau.Err as e:
            print("SYNTAX", e)
            sys.exit(1)

jobs = []
for tag, (w, h, inset, phone) in sizes.items():
    for lang in langs:
        env = dict(os.environ, W=str(w), H=str(h), INSET=str(inset), PHONE=str(phone), TAG=tag, GAMELANG=lang)
        jobs.append(subprocess.Popen(["lua", os.path.join(HERE, "preview.lua"), mods, out, only], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT))
bad = 0
for p in jobs:
    t = p.communicate()[0].decode("utf-8", "replace")
    print(t[-2500:])
    bad |= p.returncode
fonts = next(iter(glob.glob(os.path.expanduser("~/AppData/Local/Roblox/Versions/*/content/fonts"))), "").replace("\\", "/")
face = "".join("@font-face{font-family:B;font-weight:%d;src:url('file:///%s/BuilderSans-%s.otf')}" % (w, fonts, n) for w, n in ((500, "Medium"), (700, "Bold"), (800, "ExtraBold")))
face += "".join("@font-face{font-family:M;font-weight:%d;src:url('file:///%s/Montserrat-%s.ttf')}" % (w, fonts, n) for w, n in ((500, "Medium"), (700, "Bold"), (800, "Black")))
face += "@font-face{font-family:X;src:url('file:///%s/BuilderExtended-Bold.otf')}@font-face{font-family:My;src:url('file:///%s/NotoSansMyanmarUI-Regular.ttf')}" % (fonts, fonts)
url = lambda p: "file:///" + os.path.abspath(p).replace("\\", "/")
pics = {os.path.basename(p)[:-4]: url(p) for p in glob.glob(ART + "/*.png")}
logo = VAULT + "/Pack tricks GUI 24 Dec/Logo/"
pics["rbxassetid://99124446834448"] = url(logo + "Myanmar City logo - words only.png")
pics["rbxassetid://101645256596285"] = url(logo + "Myanmar City logo.png")
# the car pictures of the shop and the first-car page
for k, f in {"rbxassetid://122970420444125": "shop_starter", "rbxassetid://126958290276708": "shop_cash2x", "rbxassetid://114753085106198": "shop_doublepay",
             "rbxassetid://85966217791168": "shop_garage", "rbxassetid://95516420518313": "starter_z33", "rbxassetid://104768746987587": "starter_g20"}.items():
    pics[k] = url(os.path.dirname(os.path.abspath(__file__)) + "/../../imports/ui_pack/" + f + ".png")
for f in glob.glob(ART + "/shopphotos/*.png") + glob.glob(ART + "/jobphotos/*.png") + glob.glob(ART + "/menuphotos/*.png"):
    pics["shop:" + os.path.basename(f)[:-4]] = url(f)
# the car, part, shop and jewel photos by id (photo_ids.json), and two sheets
kinds = {"car": "carphotos", "part": "partphotos", "shop": "shopphotos", "jewel": "jewelphotos", "job": "jobphotos", "cover": "partphotos/covers", "menu": "menuphotos"}
for name, v in json.load(open(HERE + "/photo_ids.json")).items():
    kind, f = name.split(".", 1)
    p = os.path.join(ART, kinds.get(kind, kind), f)
    if os.path.exists(p):
        pics[v[1]] = url(p)
for k, f in {"rbxassetid://70548021556826": "ui_pack/cars/starter.png", "rbxassetid://74059688495978": "market/crates_sheet.png", "rbxassetid://83825952241880": "sync/night_lights/lamp_glow.png", "rbxassetid://126634726856594": "gun_kit/hands_sheet.png"}.items():
    pics[k] = url(ART + "/../" + f)
for n, f in (("car_starter", "ae_c"), ("car_cash2x", "svj2_c"), ("car_doublepay", "taxi_c"), ("car_garage", "r34_c")):  # (the shop with cars in it: the drawing's own, only here)
    if os.path.exists(VAULT + "/Pack tricks GUI 24 Dec/cars/" + f + ".png"):
        pics[n] = url(VAULT + "/Pack tricks GUI 24 Dec/cars/" + f + ".png")
for k, f in {"78884807702938": "kit/icon_kite", "123842473570725": "ladder/icon_Shotgun", "109096734623568": "ladder/icon_Smg", "136958424906988": "ladder/icon_Rifle", "126386783759778": "ladder/icon_Handcuffs", "131519528269366": "ladder/icon_StunGun"}.items():  # (GunData.Icons)
    pics["rbxassetid://" + k] = url(HERE + "/../guns/" + f + ".png")
for k, f in {"79615918582344": "kite", "99610315466436": "monsoon", "95040903749103": "cicada", "92558602007521": "padauk", "131311020153002": "stungun", "116539580650692": "cuffs"}.items():  # (28 Dec, GunData.Icons)
    pics["rbxassetid://" + k] = url(ART + "/../sync/guns28/icon_" + f + ".png")
for p in glob.glob(HERE + "/../jobs/work_kit/cut/*.png"):  # (1 Jan 2027, the things of the hands-on jobs)
    pics["kit:" + os.path.basename(p)[:-4]] = url(p)
import re
for kind, part in zip("do", open(os.path.join(SRC, "client", "YangonMapArt.lua"), encoding="utf-8").read().split("overview = {")):  # (1 Jan 2027: the map's own tiles)
    for c, r, i in re.findall(r'col = (\d+), row = (\d+), image = "(rbxassetid://\d+)"', part):
        p = ART + "/../sync/minimap_1to1/%s_%s_%s.png" % (kind, c, r)
        if os.path.exists(p):
            pics[i] = url(p)
pics["rbxassetid://116063914182490"] = url(ART + "/../sync/map_signs.png")
pics["rbxassetid://102645247545400"] = url(ART + "/../sync/map_icons.png")
SHARP = "1" if only.startswith("map") else "2"  # (Chrome paints nothing past 4096 px of a big sheet: the map at 2x lost its east)
back = url(VAULT + "/2026-11-18 rebuild P3 - Strand Road - after.jpg")


def shoot(f):
    name = os.path.basename(f)[:-5]
    w, h, inset, phone = sizes[name.split("_")[0]]
    html = out + "/" + name + ".html"
    open(html, "w", encoding="utf-8").write("<!doctype html><meta charset=utf-8><style>%s body{margin:0;width:%dpx;height:%dpx;overflow:hidden;background:#567 url('%s') center/cover}</style><body><script>SW=%d;SH=%d;INSET=%d;PHONE=%d;PICS=%s;TREE=%s</script><script src='%s'></script>" % (face, w, h, back, w, h, inset, phone, json.dumps(pics), open(f, encoding="utf-8").read(), url(HERE + "/view.js")))
    args = [CHROME, "--headless=new", "--user-data-dir=" + own_tmp(), "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--window-size=%d,%d" % (w, h + 150), "--force-device-scale-factor=" + (SHARP if phone else "1"), "--virtual-time-budget=4000"]
    dom = subprocess.run(args + ["--dump-dom", "--screenshot=" + out + "/" + name + ".png", url(html)], capture_output=True, timeout=100).stdout.decode("utf-8", "replace")
    a = dom.find('id="checks"')
    from PIL import Image
    p = out + "/" + name + ".png"
    im = Image.open(p).convert("RGB")
    s = int(SHARP) if phone else 1
    im.crop((0, 0, w * s, h * s)).save(p)
    return name, dom[dom.find(">", a) + 1:dom.find("</pre>", a)].strip() if a > 0 else "PAGE FAILED"


with ThreadPoolExecutor(9) as pool:
    for name, c in pool.map(shoot, sorted(glob.glob(out + "/*.json"))):
        print("==", name)
        if c:
            print("  " + c.replace("\n", "\n  "))
sys.exit(1 if bad else 0)
