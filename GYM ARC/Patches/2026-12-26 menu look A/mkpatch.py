# python mkpatch.py <old modules> <new modules> <out.luau>: the difference as exact find-and-replace pieces, so it also fits when another job changed other lines of the same script
import difflib,glob,os,sys
A,B,OUT=sys.argv[1:4]
def long(s):
    n=1
    while ']'+'='*n+']' in s or s.endswith(']'+'='*n): n+=1
    return '['+'='*n+'[\n'+s+']'+'='*n+']'
out=[];new=[]
for b in sorted(glob.glob(B+'/**/*.luau',recursive=True)):
    r=os.path.relpath(b,B).replace('\\','/');a=A+'/'+r;t=open(b,encoding='utf8').read()
    where={'IconArt.luau':'S.Config.IconArt','IconMenus.luau':'S.UI.IconMenus'}.get(r) or 'S.UI.IconMenus.'+os.path.basename(r)[:-5]
    if not os.path.exists(a): new.append((where,t));continue
    o=open(a,encoding='utf8').read()
    if o==t: continue
    x,y=o.splitlines(True),t.splitlines(True);ops=[q for q in difflib.SequenceMatcher(None,x,y,autojunk=False).get_opcodes() if q[0]!='equal'];H=[]
    for _,i1,i2,j1,j2 in ops:
        # grow by whole lines until the old text stands once in the file
        u=d=0
        if i1==i2: u=1 if i1>0 else 0; d=0 if i1>0 else 1
        while o.count(''.join(x[i1-u:i2+d]))!=1:
            if u<=d and i1-u>0:u+=1
            elif i2+d<len(x):d+=1
            else:u+=1
        H.append([i1-u,i2+d,i1,i2,j1,j2])
    M=[]
    for h in H:   # pieces that share lines become one
        if M and h[0]<M[-1][1]:
            m=M[-1];m[5].append(tuple(h[2:]));m[1]=max(m[1],h[1])
        else:M.append([h[0],h[1],0,0,0,[tuple(h[2:])]])
    for m in M:
        s='';p=m[0]
        for i1,i2,j1,j2 in m[5]:s+=''.join(x[p:i1])+''.join(y[j1:j2]);p=i2
        s+=''.join(x[p:m[1]]);old=''.join(x[m[0]:m[1]]);assert o.count(old)==1
        out.append((where,old,s))
    z=o
    for w,q,s in out:
        if w==where:z=z.replace(q,s,1)
    assert z==t,r
L='-- LOOK A (owner 26 Dec 2026, "Use A"). Run in Studio (Edit) through MCP execute_luau. Made by mkpatch.py: exact pieces, each must stand once in the live script, else NOTHING is written.\n'
L+='-- The switch GlowUI.Switch.IconLookA is written OFF: off = exactly the look before. Safe to run twice (it stops and says so).\n'
L+='local S = game:GetService("ReplicatedStorage").Shared\nlocal SES = game:GetService("ScriptEditorService")\nlocal PIECES = {\n'
extra=eval(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'extra.txt'),encoding='utf8').read())
for w,q,s in out+extra:L+='\t{ function() return %s end, %s, %s },\n'%(w,long(q),long(s))
L+='}\nlocal NEW = {\n'+''.join('\t{ "%s", %s },\n'%(w.split('.')[-1],long(t)) for w,t in new)+'}\n'
L+='''local src, bad = {}, {}
if S.UI.IconMenus:FindFirstChild("LookA") then return "look A is already in: nothing written" end
for i, p in ipairs(PIECES) do
	local ok, at = pcall(p[1])
	if not ok then table.insert(bad, i .. ": script not found") continue end
	local text = src[at] or at.Source
	local a, b = string.find(text, p[2], 1, true)
	if not a then table.insert(bad, i .. " " .. at.Name .. ": piece not found: " .. string.sub(p[2], 1, 70))
	elseif string.find(text, p[2], b + 1, true) then table.insert(bad, i .. " " .. at.Name .. ": piece found twice")
	else src[at] = string.sub(text, 1, a - 1) .. p[3] .. string.sub(text, b + 1) end
end
if #bad > 0 then return "NOTHING WRITTEN\\n" .. table.concat(bad, "\\n") end
for at, text in pairs(src) do
	local f, e = loadstring(text)
	if not f and e then return "NOTHING WRITTEN: " .. at.Name .. " would not compile: " .. tostring(e) end
end
for _, n in ipairs(NEW) do
	local m = Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = n[1], n[2], S.UI.IconMenus
end
local names = {}
for at, text in pairs(src) do SES:UpdateSourceAsync(at, function() return text end) table.insert(names, at.Name) end
return "written: " .. #PIECES .. " pieces in " .. table.concat(names, ", ") .. ", " .. #NEW .. " new"
'''
open(OUT,'w',encoding='utf8',newline='\n').write(L);print(len(out)+len(extra),'pieces,',len(new),'new,',len(L)//1024,'KB')
