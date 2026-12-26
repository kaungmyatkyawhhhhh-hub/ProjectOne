# Blind home page test, one picture of ours per page, same rivals, same spot on each page of a round. python jd.py icon|thumb N name=pic ...   env JMODEL, SPOT
import sys,os,json,re,subprocess,random,statistics as st; from concurrent.futures import ThreadPoolExecutor as Pool; from PIL import Image,ImageDraw,ImageFont
D=os.path.dirname(os.path.abspath(__file__));kind,N=sys.argv[1],int(sys.argv[2]);os.makedirs(D+"/pg",exist_ok=True)
RI="gymstar legends powerlift monster armwrestle strongman walls transform winterarc league training".split();RT="gymstar_0 legends_1 powerlift_0 monster_0 armwrestle_1 strongman_1 walls_1 transform_0 winterarc_0 league_0 petsim99_0".split()
SAY='''Use the Read tool on the picture %s. It shows a phone home page with 12 Roblox games, each numbered below it. You are 9 years old, with 2 seconds to look. Rank ALL 12 numbers from "tap first" to "never tap". Be honest, not nice. Answer in exactly this form, under 130 words:
RANK: n,n,n,n,n,n,n,n,n,n,n,n
FIRST THOUGHT %d: what you think in the first second when you see number %d
ABOUT %d: what you think you do in the game number %d
WHY %d: why you ranked number %d there'''
def fit(p,w,h):
    i=Image.open(p).convert("RGB");k=max(w/i.width,h/i.height);i=i.resize((max(w,round(i.width*k)),max(h,round(i.height*k))),Image.LANCZOS);x,y=(i.width-w)//2,(i.height-h)//2;return i.crop((x,y,x+w,y+h))
F=ImageFont.truetype("arialbd.ttf",15)
def page(pics,f):
    c,w,h=(4,150,150) if kind=="icon" else (3,256,144);g=14;b=26;R=-(-len(pics)//c);S=Image.new("RGB",(c*(w+g)+g,R*(h+b+g)+g),(25,26,31));d=ImageDraw.Draw(S)
    for k,p in enumerate(pics):
        x,y=g+k%c*(w+g),g+k//c*(h+b+g);m=Image.new("L",(w,h));ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,h-1),12,fill=255);S.paste(fit(p,w,h),(x,y),m);d.text((x+w/2,y+h+13),str(k+1),font=F,fill=(200,202,210),anchor="mm")
    S.save(f)
def ask(j):
    n,f,s=j
    for _ in range(3):
        try:
            r=subprocess.run("claude -p --model "+os.environ.get("JMODEL","haiku")+' --system-prompt "You look at one picture and answer." --tools Read --allowedTools Read --setting-sources "" --strict-mcp-config --disable-slash-commands --no-session-persistence --output-format json',input=SAY%(f,*[s]*6),capture_output=True,text=True,encoding="utf-8",timeout=100,cwd=D,shell=True);t=json.loads(r.stdout)["result"];q=[int(v) for v in re.findall(r"\d+",re.search(r"RANK:\W*([\d,\s]+)",t)[1])]
            if sorted(q)==list(range(1,13)):return n,q.index(s)+1,t,s
        except Exception as e:pass
    return n,None,"none",s
if __name__=="__main__":
    J=[];spots=[2,5,7,10];rr=random.Random(int(os.environ.get("SEED","3")))
    for a in sys.argv[3:]:
        n,p=a.split("=",1);r2=random.Random(5)
        for i in range(N):   # the shuffles are the same for every picture of ours
            s=spots[i%4];riv=[D+f"/riv/{kind}/{x}.png" for x in (RI if kind=="icon" else RT)];r2.shuffle(riv);f=f"pg/{rr.randrange(10**8)}.png";page(riv[:s-1]+[p]+riv[s-1:],D+"/"+f);J.append((n,f,s))
    rr.shuffle(J);O={}
    with Pool(4) as P:
        for n,k,t,s in P.map(ask,J):O.setdefault(n,[]).append((k,t,s))
    g=lambda t,k,s:(re.search(k+r" %d:?\**:?\s*(.+)"%s,t) or [0,"?"])[1].strip()[:150]
    for n,v in sorted(O.items(),key=lambda x:st.mean([k for k,*_ in x[1] if k] or [99])):
        q=sorted(k for k,*_ in v if k);print("%-14s mean %.1f %s"%(n,st.mean(q) if q else 99,q))
        for k,t,s in v[:int(os.environ.get("SHOW","1"))]:print("    %s | %s | DO: %s"%(k,g(t,"FIRST THOUGHT",s),g(t,"ABOUT",s)))
    json.dump(O,open(D+"/last_%s.json"%kind,"w"))
