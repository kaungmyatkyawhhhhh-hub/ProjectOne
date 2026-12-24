"""lines_sync.py: script sync without an upload (when Open Cloud answers 401): prints Luau for execute_luau (Edit) that holds
only the changed LINES. The base is found by itself from the length each script has in Studio, as in sync_by_size.py; a
hash of the whole text is checked before and after, nothing is written when it differs.
  python tools/lines_sync.py <max characters per piece> <out prefix> src/client/UI.lua=171003 ...   -> <out prefix>1.luau, 2 ..."""
import difflib, subprocess, sys
sys.argv, args = [sys.argv[0], 'HEAD', 'src/client/UI.lua'], sys.argv[1:]
import contextlib, io
with contextlib.redirect_stdout(io.StringIO()):
    from studio_sync_pairs import inst_of, lit


def git(*a):
    return subprocess.run(['git', *a], capture_output=True).stdout


def h(b):
    v = 7
    for c in b:
        v = (v * 31 + c) % 2147483648
    return v


HEAD = '''local function H(s) local v=7 for i=1,#s do v=(v*31+string.byte(s,i))%2147483648 end return v end
local R={} local function S(o,h0,h1,ops) local s=string.gsub(o.Source,"\\r","") if H(s)~=h0 then table.insert(R,o.Name.." OTHER BASE") return end
local L=string.split(s,"\\n") for _,p in ops do local t={table.unpack(L,1,p[1])} if p[3] then for _,x in string.split(p[3],"\\n") do table.insert(t,x) end end table.move(L,p[2]+1,#L,#t+1,t) L=t end
s=table.concat(L,"\\n") if H(s)~=h1 then table.insert(R,o.Name.." BAD RESULT") return end o.Source=s table.insert(R,o.Name.." ok") end
'''
pieces = []
for a in args[2:]:
    f, n = a.split('=')
    new = open(f, 'rb').read().replace(b'\r', b'')
    for c in git('log', '-40', '--format=%h', '--', f).decode().split():
        old = git('show', f'{c}:./{f}').replace(b'\r', b'')
        if len(old) == int(n):
            break
    else:
        sys.exit(f'no commit of {f} is {n} bytes long')
    if old == new:
        print(f, 'same')
        continue
    ol, nl = old.decode().split('\n'), new.decode().split('\n')
    ops = [o for o in difflib.SequenceMatcher(None, ol, nl, autojunk=False).get_opcodes() if o[0] != 'equal']
    body = ','.join('{%d,%d%s}' % (i1, i2, ',' + lit('\n'.join(nl[j1:j2])) if j2 > j1 else '') for _, i1, i2, j1, j2 in reversed(ops))
    pieces.append((f, 'S(%s,%d,%d,{%s})\n' % (inst_of(f), h(old), h(new), body)))
k, cur = 1, ''
for f, p in pieces + [(None, None)]:
    if cur and (p is None or len(cur) + len(p) > int(args[0])):
        open(f'{args[1]}{k}.luau', 'w', encoding='ascii').write(HEAD + cur + 'return table.concat(R,"\\n")')
        print(f'{args[1]}{k}.luau', len(cur))
        k, cur = k + 1, ''
    if p:
        print(f, len(p))
        cur += p
