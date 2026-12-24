"""Copy changed src files into Studio through one uploaded Model (24 Dec 2026): for syncs too big to paste.
  python tools/studio_pack_sync.py <base commit> <src files...>     (a file the base doesn't have = a new script; file@commit = its own base)
1. Writes imports/sync/pack_sync.rbxmx: PATCH it onto Model asset 133014134133489 (open_cloud_invoke, content type model/x-rbxm).
2. Run in Edit (it prints this too; <stamp> proves the new version was loaded, not a cached or another job's one):
   local g = game:GetService("InsertService"):LoadAsset(133014134133489) local k = g:FindFirstChild("Load_<stamp>", true)
   return k and loadstring(k.Source)(g) or "old version"
It checks every checksum, checks that each Studio script still equals the base commit's file (or is already the new
text), compiles each new text, and only when all are fine writes them."""
import subprocess, sys, time, xml.dom.minidom

def ck(b):
    h = 0
    for x in b:
        h = (h * 31 + x) % 2147483647
    return h

base, files = sys.argv[1], sys.argv[2:]
items, rows = [], []
main_base = base
for n, f in enumerate(files, 1):
    f, _, own = f.partition('@') # (file@commit: this file's own base)
    base = own or main_base
    new = open(f, 'rb').read().replace(b'\r\n', b'\n')
    r = subprocess.run(['git', 'show', '%s:./%s' % (base, f)], capture_output=True)
    old = r.stdout.replace(b'\r\n', b'\n') if r.returncode == 0 else None
    side, rest = f.split('/')[1], f.split('/')[2:]
    cls = 'Script' if rest[-1].endswith('.server.lua') else 'LocalScript' if rest[-1].endswith('.client.lua') else 'ModuleScript'
    rest[-1] = rest[-1].replace('.server.lua', '').replace('.client.lua', '').replace('.lua', '')
    if rest[-1] == 'init':
        rest.pop()
    text = new.decode('utf-8')
    assert ']]>' not in text and len(new) < 199000, (f, len(new))
    items.append('<Item class="ModuleScript" referent="R%d"><Properties><string name="Name">F%d</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>' % (n + 1, n, text))
    rows.append('{"F%d","%s","%s","%s",%d,%d}' % (n, side, '/'.join(rest), cls, ck(new), ck(old) if old is not None else -1))
loader = '''local rows = {%s}
local roots = { client = game.StarterPlayer.StarterPlayerScripts.Client, server = game.ServerScriptService.Server, shared = game.ReplicatedStorage.Shared }
local function ck(s) local h = 0 for i = 1, #s do h = (h * 31 + string.byte(s, i)) %% 2147483647 end return h end
local got = ...
local pack = got:FindFirstChild("PackSync", true)
local out, plan, bad = {}, {}, false
for _, r in rows do
	local src = string.gsub(pack[r[1]].Source, "\\r\\n", "\\n")
	local parent, inst, name = roots[r[2]], nil, nil
	local parts = string.split(r[3], "/")
	for i, p in parts do name = p if i < #parts then parent = parent[p] end end
	inst = parent:FindFirstChild(name)
	local say = "ok"
	if ck(src) ~= r[5] then say = "PACK DIFFERS" bad = true
	else
		local now = inst and ck((string.gsub(inst.Source, "\\r\\n", "\\n")))
		if now == r[5] then say = "same already"
		elseif now and now ~= r[6] then say = "STUDIO DIFFERS FROM BASE" bad = true
		elseif not now and r[6] ~= -1 then say = "MISSING IN STUDIO" bad = true
		else
			local f, err = loadstring(src, name)
			if not f then say = "COMPILE: " .. tostring(err) bad = true end
		end
	end
	table.insert(plan, { r, parent, name, inst, src })
	if say ~= "ok" then table.insert(out, r[3] .. ": " .. say) end
	task.wait()
end
if not bad then
	for _, p in plan do
		local inst = p[4]
		if not inst then inst = Instance.new(p[1][4]) inst.Name = p[3] inst.Source = p[5] inst.Parent = p[2]
		elseif string.gsub(inst.Source, "\\r\\n", "\\n") ~= p[5] then inst.Source = p[5] end
	end
end
got:Destroy()
return (if bad then "NOTHING WRITTEN; " else "WRITTEN " .. #plan .. "; ") .. table.concat(out, " | ")
''' % ','.join(rows)
stamp = time.strftime('%H%M%S')
items.append('<Item class="ModuleScript" referent="R%d"><Properties><string name="Name">Load_%s</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>' % (len(rows) + 2, stamp, loader))
x = '<roblox version="4"><Item class="Folder" referent="R1"><Properties><string name="Name">PackSync</string></Properties>%s</Item></roblox>' % ''.join(items)
xml.dom.minidom.parseString(x.encode('utf-8'))
open('imports/sync/pack_sync.rbxmx', 'w', encoding='utf-8', newline='\n').write(x)
print(len(x), 'bytes,', len(rows), 'files')
print('local g = game:GetService("InsertService"):LoadAsset(133014134133489) local k = g:FindFirstChild("Load_%s", true) return k and loadstring(k.Source)(g) or "old version"' % stamp)
