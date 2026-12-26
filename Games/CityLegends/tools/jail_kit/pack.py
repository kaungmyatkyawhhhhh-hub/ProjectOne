"""pack.py <out.rbxmx> name=file ...: puts long texts into one small model file, to send them to Studio in one go (they are too
long to type into execute_luau). Upload it (open_cloud_invoke; ids.json "Tools"), then in Edit:
loadstring(game:GetService("InsertService"):LoadAsset(ID):FindFirstChild(name, true).Source)()"""
import sys
from xml.sax.saxutils import escape
out = ['<roblox version="4"><Item class="Folder" referent="R0"><Properties><string name="Name">JailTools</string></Properties>']
for i, a in enumerate(sys.argv[2:]):
    n, f = a.split('=', 1); t = open(f, encoding='utf-8').read().replace('\r\n', '\n')
    out.append('<Item class="ModuleScript" referent="R%d"><Properties><string name="Name">%s</string><string name="Source">%s</string></Properties></Item>' % (i + 1, n, escape(t)))
open(sys.argv[1], 'w', encoding='utf-8', newline='\n').write(''.join(out) + '</Item></roblox>'); print(sys.argv[1])
