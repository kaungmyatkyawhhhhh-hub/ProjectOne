"""Some text files -> one small Studio model of ModuleScripts (imports/sync/<name>.rbxmx), for data or tools that are not in the big pack.
python tools/one_pack.py <name> <file> ...   In Studio: every file <base>_1, _2 ... holds --[========[text]========]: join Source:sub(13, -11) in order."""
import sys, os
from xml.sax.saxutils import escape
o = ['<roblox version="4"><Item class="Folder" referent="R"><Properties><string name="Name">%s</string></Properties>' % sys.argv[1]]
k = 0
for p in sys.argv[2:]:
    s = open(p, encoding='utf8').read()
    n = os.path.basename(p).split('.')[0]
    assert ']========]' not in s and '\r' not in s, p
    for i in range(0, len(s), 150000):
        k += 1
        o.append(f'<Item class="ModuleScript" referent="M{k}"><Properties><string name="Name">{n}_{i // 150000 + 1}</string><ProtectedString name="Source">--[========[{escape(s[i:i + 150000])}]========]</ProtectedString></Properties></Item>')
o.append('</Item></roblox>')
f = f'imports/sync/{sys.argv[1]}.rbxmx'
open(f, 'w', encoding='utf8').write(''.join(o))
print(k, 'scripts', os.path.getsize(f), 'bytes', os.path.abspath(f))
