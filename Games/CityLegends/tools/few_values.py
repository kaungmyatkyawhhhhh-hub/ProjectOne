# few_values.py (26 Dec 2026): calls that give a function fewer values than it needs (a typed parameter without "?").
# Made after `ctx.startSpawn()` lost its player: nobody got a car after jail. Part of the one-button check (row "names").
#   python tools/few_values.py        from Games/CityLegends, about 3 seconds
import re,glob,sys,os
sys.stdout.reconfigure(encoding='utf-8')
from collections import Counter
seen=Counter()
src={f:re.sub(r'--\[\[.*?\]\]',lambda m:'\n'*m.group().count('\n'),open(f,encoding='utf-8').read(),flags=re.S) for f in glob.glob('src/**/*.lua',recursive=True)}
src={f:re.sub(r'(?m)^((?:[^"\n]|"(?:\\.|[^"\\\n])*")*?)--[^\n]*',r'\1',s) for f,s in src.items()} # (not dashes inside a text)
def split(a):
    o,d,c,q=[],0,'',None
    for i,ch in enumerate(a):
        if q:
            c+=ch
            if ch==q and a[i-1]!='\\': q=None
            continue
        if ch in '"\'`': q=ch
        if ch in '([{': d+=1
        if ch in ')]}': d-=1
        if ch==',' and d==0: o.append(c); c=''
        else: c+=ch
    if c.strip(): o.append(c)
    return [x.strip() for x in o]
def args(s,i):
    d,j,q=0,i,None
    while j<len(s):
        ch=s[j]
        if q:
            if ch==q and s[j-1]!='\\': q=None
        elif ch in '"\'`': q=ch
        elif ch in '([{': d+=1
        elif ch in ')]}':
            d-=1
            if d==0: return s[i+1:j]
        j+=1
    return ''
side=lambda f: 'client' if 'client' in f.split(os.sep)[1] else 'server' if 'server' in f.split(os.sep)[1] else 'shared'
need={} # (side, name) -> (file, least number): a server and a client script may have the same name
local={}
for f,s in src.items():
    mod=re.sub(r'.*[\\/]|(\.server)?\.lua','',f)
    for m in re.finditer(r'(local )?function ([\w.:]+)\s*\(',s):
        ps=split(args(s,m.end()-1)); n=0
        for k,p in enumerate(ps,1):
            if p.startswith('...'): break
            t=p.split(':',1)
            if len(t)>1 and not t[1].strip().endswith('?') and t[1].strip()!='any' : n=k
        name=m.group(2)
        seen[(f,name)]+=1
        if m.group(1): local[(f,name)]=n
        elif '.' in name: need[(side(f),name)]=need[(f,name)]=(f,n) # (two scripts may both call their table J: its own file goes first)
for f,s in src.items():
    for m in re.finditer(r'(\w+) = (\w+),',s):
        if (f,m.group(2)) in local and 'ctx' in s: need.setdefault((side(f),'ctx.'+m.group(1)),(f,local[(f,m.group(2))]))
    for m in re.finditer(r'ctx\.(\w+) = (\w+)\b(?!\.|\()',s):
        if (f,m.group(2)) in local: need.setdefault((side(f),'ctx.'+m.group(1)),(f,local[(f,m.group(2))]))
byfile={(side(f),os.path.basename(f)[:-4]):f for f in src}
bad=0
for f,s in src.items():
    mine={a:byfile.get((side(f),m)) or byfile.get(('shared',m)) for a,m in re.findall(r'local (\w+)[^=\n]*= require\([^\n]*?["\'.](\w+)["\')]',s)} # (31 Dec: two data files both call their table D)
    for m in re.finditer(r'(?<![\w.:])(\w+(?:\.\w+)?)\(',s):
        name=m.group(1)
        pre=s[max(0,m.start()-9):m.start()]
        if pre.endswith('function '): continue
        n=(need.get((f,name)) or need.get((mine.get(name.split('.')[0]),name)) or need.get((side(f),name)) or need.get(('shared',name)) or (0,None))[1] if '.' in name else local.get((f,name))
        if not n or ('.' not in name and seen[(f,name)]!=1): continue
        if '.' not in name and re.search(r'\b'+name+r'\s*:\s*\(',s): continue # (also the name of a parameter that is a function)
        a=split(args(s,m.end()-1))
        if a and (a[-1].endswith('...') or a[-1].endswith(')')): continue
        if len(a)<n: print(f"{f}:{s.count(chr(10),0,m.start())+1}: {name}({', '.join(a)[:60]}) gives {len(a)}, needs {n}"); bad+=1
print(len(need),'shared functions,',len(local),'local ones')
print('calls with too few values:',bad)
