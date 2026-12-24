"""strip.py: runs the crate opening (src/client/CrateOpening.lua) under plain Lua with a stand-in for Roblox (roblox.lua, a copy of tools/ui_pack with
the 3D stage added). runtest.py = the checks (strip_test.lua), mutate.py = copies broken on purpose, each must fail."""
import glob,json,os,subprocess,sys,tempfile
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE); sys.path.insert(0,HERE+'/../../ui_pack')
import luau

G="D:/ObsidianOne/Claude+Obsidian/Games/CityLegends"
CH="C:/Program Files/Google/Chrome/Application/chrome.exe"
SZ={'phone':(812,375,58,1),'pc':(1600,900,58,0)}
url=lambda p:"file:///"+os.path.abspath(p).replace("\\","/")
def mods():
    d=tempfile.mkdtemp()
    for sub in ("shared","client","client/Driving"):
        for f in glob.glob(f"{G}/src/{sub}/*.lua"):
            n=os.path.basename(f)[:-4]
            if os.path.getsize(f)>260000 or "." in n: continue
            open(d+"/"+n+".lua","w",encoding="utf-8").write(luau.convert(open(f,encoding="utf-8").read(),n)[0])
    return d
def lua(d,size,**env):
    w,h,i,p=SZ[size]
    e=dict(os.environ,W=str(w),H=str(h),INSET=str(i),PHONE=str(p),TAG=size,**{'GAMELANG':'en',**env})
    r=subprocess.run(["lua",HERE+"/preview.lua",d,HERE],env=e,capture_output=True)
    print((r.stdout+r.stderr).decode("utf-8","replace")[-3500:]); return r.returncode
