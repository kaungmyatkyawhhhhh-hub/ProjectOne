# python mk.py <old ids.json> <new ids.json> : writes patch.luau (new picture ids + the small fixes after v5124). All pieces must fit, else nothing is written.
import json,sys
sys.path.insert(0,'.')
from fixes import R
o,n=[json.load(open(p,encoding='utf8')) for p in sys.argv[1:3]];assert set(n)<=set(o),set(n)-set(o)
ch={k:(o[k],n[k]) for k in sorted(n) if n[k]!=o[k]};assert len({v[1] for v in ch.values()})==len(ch),'one id twice'
def q(s):
    e='='
    while ']'+e+']' in s:e+='='
    return f'[{e}[\n{s}]{e}]'
L=['-- made by mk.py. Edit mode only, place v5124 or later. Put(false) looks only; Put(true) writes. Off (Config.GlowUI IconLookA = false) stays exactly as it was, except that no picture there is touched either.',
'local SES = game:GetService("ScriptEditorService")','local Shared = game:GetService("ReplicatedStorage").Shared','local new, miss = {}, {}',
'local function at(path) local o = Shared for _, p in ipairs(string.split(path, "/")) do o = o and o:FindFirstChild(p) end return o end',
'local function swap(path, old, now)','\tlocal s = at(path)','\tif not s then table.insert(miss, path .. " is not there") return end','\tlocal src = new[s] or s.Source',
'\tlocal a, b = string.find(src, old, 1, true)','\tif not a or string.find(src, old, b + 1, true) then table.insert(miss, path .. ": " .. string.sub(old, 1, 70)) return end','\tnew[s] = string.sub(src, 1, a - 1) .. now .. string.sub(src, b + 1)','end']
for k,(a,b) in ch.items():L.append(f'swap("Config/IconArt", "{k} = \\"rbxassetid://{a}\\"", "{k} = \\"rbxassetid://{b}\\"")')
for f,l in R.items():
    for a,b in l:L.append(f'swap("UI/{f[:-5]}", {q(a)}, {q(b)})')
L+=['if #miss > 0 then return "NOTHING WRITTEN: " .. table.concat(miss, " | ") end','if not WRITE then return "all pieces fit" end','for s, src in pairs(new) do SES:UpdateSourceAsync(s, function() return src end) end',
'return "written: " .. tostring(#game:GetService("HttpService"):JSONEncode({})) .. " ok"']
t='\n'.join(L).replace('Put(false) looks only; Put(true) writes.','First run it as it is (looks only), then with `local WRITE = true` on top.').replace('\nreturn "written: " .. tostring(#game:GetService("HttpService"):JSONEncode({})) .. " ok"','\nreturn "written"')
t='local WRITE = false\n'+t;open('patch.luau','w',encoding='utf8',newline='\n').write(t+'\n');print(len(ch),'ids,',sum(map(len,R.values())),'pieces,',len(t),'bytes')
