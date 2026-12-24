"""tool_pack.py: Studio tools (ModuleScripts) into one rbxmx for the sync asset.
    python tools/tool_pack.py tools/cars/CarNormals.luau [...]   -> imports/sync/pack_sync.rbxmx + the loader line
Then PATCH asset 133014134133489 with it and run the loader in Edit (retry until the stamp matches)."""
import sys, time, os
from xml.sax.saxutils import escape
stamp = str(int(time.time()))
out = ['<roblox version="4"><Item class="Folder" referent="R0"><Properties><string name="Name">ToolPack</string></Properties>',
       f'<Item class="StringValue" referent="RS"><Properties><string name="Name">Stamp</string><string name="Value">{stamp}</string></Properties></Item>']
for i, f in enumerate(sys.argv[1:]):
    s = open(f, encoding="utf-8").read().replace("\r", "")
    n = os.path.basename(f).split(".")[0]
    out.append(f'<Item class="ModuleScript" referent="M{i}"><Properties><string name="Name">{escape(n)}</string><ProtectedString name="Source">{escape(s)}</ProtectedString></Properties></Item>')
out.append("</Item></roblox>")
open("imports/sync/pack_sync.rbxmx", "w", encoding="utf-8", newline="\n").write("".join(out))
print('local IS=game:GetService("InsertService") local m for t=1,14 do local ok,r=pcall(function() return IS:LoadAsset(133014134133489) end) if ok then local f=r:FindFirstChild("ToolPack",true) if f and f.Stamp.Value=="%s" then m=f break end r:Destroy() end task.wait(3) end if not m then return "old version" end local T=game.ServerStorage:FindFirstChild("ClaudeTools") or Instance.new("Folder",game.ServerStorage) T.Name="ClaudeTools" local n={} for _,c in m:GetChildren() do if c:IsA("ModuleScript") then local o=T:FindFirstChild(c.Name) if o then o:Destroy() end c.Parent=T table.insert(n,c.Name.." "..#c.Source) end end m.Parent:Destroy() return "LOADED "..table.concat(n,", ")' % stamp)
