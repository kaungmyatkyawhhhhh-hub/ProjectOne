"""Rebuild src/ from what was sent to Studio (--LTDPUT whole files, --LTDSYNC edits), in order. Usage: python ltd_sync.py <transcript.jsonl>"""
import json,os,re,sys
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),"src"); F={}; seen=set()
for l in open(sys.argv[1],encoding="utf-8"):
    if "--LTD" not in l: continue
    m=json.loads(l).get("message") or {}
    c=m.get("content") if isinstance(m,dict) else None
    for x in c if isinstance(c,list) else []:
        if x.get("id") and x["id"] in seen: continue  # the transcript repeats messages after a summary
        seen.add(x.get("id"))
        t=str(x.get("input",{}).get("code","")) if x.get("type")=="tool_use" else ""
        if t.startswith("--LTDPUT"):
            for n,p,k,s in re.findall(r'^\{"(\w+)", "([^"]+)", "(\w+)", \[==\[\n?(.*?)\]==\]\}',t,re.S|re.M): F[n]=s
        elif t.startswith("--LTDMAP"): F["map_"+t[2:9].strip()]=t
        elif t.startswith("--LTDSYNC"):
            # {"Name", [==[old]==], [==[new]==]} or {"Name", CUT, [==[from here]==], [==[up to here]==], [==[new]==]}
            for n,cut,a,b in re.findall(r'\{"(\w+)", (?:CUT, \[==\[\n?(.*?)\]==\], )?\[==\[\n?(.*?)\]==\], (?:\[==\[\n?(.*?)\]==\]|"")\}',t,re.S):
                if cut: i=F[n].index(cut); F[n]=F[n][:i]+b+F[n][F[n].index(a,i):]; continue
                if not b and a not in F[n]: continue
                assert F[n].count(a)==1,(n,a[:50]); F[n]=F[n].replace(a,b)
for n,s in F.items(): open(os.path.join(S,n+".luau"),"w",encoding="utf-8",newline="\n").write(s)
print({n:len(s.encode()) for n,s in F.items()})
