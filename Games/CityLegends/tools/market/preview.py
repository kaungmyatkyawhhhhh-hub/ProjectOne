"""preview.py: pictures of the Night Market and crate screens without Studio: the real client and server modules under
plain Lua (preview.lua), each screen as a page, photographed with headless Chrome.
Usage: python tools/market/preview.py outfolder [name part]     (needs lua 5.4 and Chrome; 3D cars and part pictures are blank)"""
import atexit, shutil, tempfile
def own_tmp(**k): # (27 Dec: the tests' folders had filled drive C with 30 GB) gone when the script ends
    d = tempfile.mkdtemp(**k); atexit.register(shutil.rmtree, d, True); return d
import glob, os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import run

out = os.path.abspath(sys.argv[1])
only = sys.argv[2] if len(sys.argv) > 2 else ""
os.makedirs(out, exist_ok=True)
strings = run.read("Strings")
row = re.compile(r'^\s*\["([^"]+)"\]\s*=\s*\{\s*("(?:[^"\\]|\\.)*"),\s*("(?:[^"\\]|\\.)*")', re.M)
words = os.path.join(own_tmp(), "strings.lua")
open(words, "w", encoding="utf-8").write("return {\n" + "\n".join('["%s"] = { %s, %s },' % r for r in row.findall(strings)) + "\n}")
r = subprocess.run([run.lua, os.path.join(run.HERE, "preview.lua"), run.SRC, run.data(), words, out], capture_output=True, text=True, encoding="utf-8")
print(r.stdout, r.stderr)
if r.returncode:
    sys.exit(1)
sheet = os.path.join(run.HERE, "crates_sheet.png")
if os.path.exists(sheet):
    shutil.copy(sheet, out)
    shutil.copy(sheet, os.path.join(out, "sheet.png"))
fonts = next(iter(glob.glob(os.path.expanduser("~/AppData/Local/Roblox/Versions/*/content/fonts"))), "")
face = "".join("@font-face{font-family:B;font-weight:%d;src:url('file:///%s/BuilderSans-%s.otf')}" % (w, fonts.replace("\\", "/"), n) for w, n in ((500, "Medium"), (700, "Bold"), (800, "ExtraBold")))
HEAD = """<!doctype html><meta charset=utf-8><style>%s
body{margin:0;background:#4a6272;overflow:hidden}.b{position:absolute;box-sizing:border-box;isolation:isolate}
.t{position:absolute;inset:0;display:flex;align-items:center;font-family:B,'Myanmar Text';line-height:1.2}.t span{white-space:inherit}
.t>span{width:100%%}.vp{position:absolute;inset:0;display:grid;place-items:center;font:700 14px B;color:#fff8;border:1px dashed #fff4}
</style>""" % face
TAIL = """<script>document.fonts.ready.then(()=>{for(const t of document.querySelectorAll('.t')){const p=t.parentElement,s=t.firstChild;
let n=+t.dataset.max;const set=()=>t.style.fontSize=(n*.83)+'px';set();if(!t.classList.contains('fit')){t.style.whiteSpace='nowrap';continue}
while(n>7&&(s.getBoundingClientRect().height/k(t)>p.offsetHeight+1||s.scrollWidth>p.offsetWidth+1||wide(s,p,t))){n-=.5;set()}
if(n<=7)t.style.background='#f0f8'}
function k(e){let r=1;for(;e;e=e.parentElement){const m=getComputedStyle(e).transform.match(/matrix\\(([^,]+)/);if(m)r*=+m[1]}return r}
function wide(s,p,t){return false}})</script>"""
chrome = "C:/Program Files/Google/Chrome/Application/chrome.exe"


def shoot(f):
    name = os.path.basename(f)[:-5]
    body = open(f, encoding="utf-8").read()
    open(f, "w", encoding="utf-8").write(HEAD + body + TAIL)
    size = {"phone": "812,354", "small": "667,375", "pc": "1600,900"}[name.split("_")[0]]
    subprocess.run([chrome, "--headless=new", "--user-data-dir=" + own_tmp(), "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars", "--window-size=" + size, "--force-device-scale-factor=" + ("1" if name[0] == "p" and name[1] == "c" else "2"), "--virtual-time-budget=1500", "--screenshot=" + out + "/" + name + ".png", "file:///" + f.replace("\\", "/")], capture_output=True)


with ThreadPoolExecutor(6) as pool:
    list(pool.map(shoot, [f for f in sorted(glob.glob(out + "/*.html")) if only in os.path.basename(f)]))
print("done")
