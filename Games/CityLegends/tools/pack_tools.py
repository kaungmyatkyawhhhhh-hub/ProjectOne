"""pack_tools.py (26 Dec 2026): packs Studio tools (.luau files) into one small model, so a long tool runs in Edit without
pasting it. python tools/pack_tools.py <stamp> <file.luau> ...  -> imports/sync/pack_tools.rbxmx
PATCH it onto asset 133014134133489 (as sync_auto.py's pack), then in Edit:
  local g = game:GetService("InsertService"):LoadAsset(133014134133489)
  return loadstring(g:FindFirstChild("<file name without .luau>", true).Source)()
A line `local RUN = "..."` can be swapped with gsub first."""
import os
import sys
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
stamp, files = sys.argv[1], sys.argv[2:]
items = []
for i, f in enumerate(files + [None]):
    name = os.path.basename(f)[:-5] if f else "Tools_" + stamp
    src = open(f, encoding="utf-8").read() if f else "return 1"
    items.append('<Item class="ModuleScript" referent="R%d"><Properties><string name="Name">%s</string><ProtectedString name="Source">%s</ProtectedString></Properties></Item>'
                 % (i, escape(name), escape(src)))
out = os.path.join(ROOT, "imports", "sync", "pack_tools.rbxmx")
open(out, "w", encoding="utf-8").write('<roblox version="4"><Item class="Folder" referent="F"><Properties><string name="Name">Tools</string></Properties>%s</Item></roblox>' % "".join(items))
print(out, os.path.getsize(out), len(files), "tools, stamp Tools_" + stamp)
