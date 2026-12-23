"""Rebuild src/ from what was sent to Studio (--LTDPUT whole files, --LTDSYNC edits), in order. Usage: python ltd_sync.py <transcript.jsonl>"""
import json,os,re,sys
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),"src"); F={}; seen=set()
bad=set()  # calls that failed in Studio changed nothing there
for l in open(sys.argv[1],encoding="utf-8"):
    if "not found " in l or "twice " in l or ": [string" in l:
        c=(json.loads(l).get("message") or {}).get("content")
        for x in c if isinstance(c,list) else []:
            if x.get("type")=="tool_result" and x.get("is_error") and re.search(r"(not found|twice) \d|: \w+: \[string",json.dumps(x.get("content"))): bad.add(x["tool_use_id"])
for l in open(sys.argv[1],encoding="utf-8"):
    if "--LTD" not in l: continue
    m=json.loads(l).get("message") or {}
    c=m.get("content") if isinstance(m,dict) else None
    for x in c if isinstance(c,list) else []:
        if x.get("id") and (x["id"] in seen or x["id"] in bad): continue  # the transcript repeats messages after a summary
        seen.add(x.get("id"))
        t=str(x.get("input",{}).get("code","")) if x.get("type")=="tool_use" else ""
        if t.startswith("--LTDPUT"):
            for n,p,k,s in re.findall(r'^\{"(\w+)", "([^"]+)", "(\w+)", \[==\[\n?(.*?)\]==\]\}',t,re.S|re.M): F[n]=s
        elif t.startswith("--LTDMAP"): F["map_"+t[2:9].strip()]=t
        elif t.startswith("--LTDSYNC"):
            # {"Name", [==[old]==], [==[new]==]} or {"Name", CUT, [==[from here]==], [==[up to here]==], [==[new]==]}
            for n,cut,a,b in re.findall(r'\{"(\w+)", (?:CUT, \[==\[\n?(.*?)\]==\], )?\[==\[\n?(.*?)\]==\], (?:\[==\[\n?(.*?)\]==\]|"")\}',t,re.S):
                if n.endswith("_check"):  # tests are kept as files
                    if n in F and a in F[n]: F[n]=F[n].replace(a,b); continue  # a test put in this session
                    if n in F and b in F[n]: continue
                    q=os.path.join(S,"..","tests",n+".luau"); T=open(q,encoding="utf-8").read()  # not there = changed again later: compare the sizes with Studio
                    if b not in T and a in T: assert T.count(a)==1,(n,a[:50]); open(q,"w",encoding="utf-8",newline="\n").write(T.replace(a,b))
                    continue
                if cut: i=F[n].index(cut); F[n]=F[n][:i]+b+F[n][F[n].index(a,i):]; continue
                if not b and a not in F[n]: continue
                assert F[n].count(a)==1,(n,a[:50]); F[n]=F[n].replace(a,b)
for n,s in F.items(): open(os.path.join(S,*(["..","tests"] if n.endswith("_check") else []),n+".luau"),"w",encoding="utf-8",newline="\n").write(s)
print({n:len(s.encode()) for n,s in F.items()})
