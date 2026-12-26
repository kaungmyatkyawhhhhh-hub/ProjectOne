# python put_ids.py ids.json -> ids.luau : after the upload, writes the picture ids into Config/IconArt (Real). ids.json = { "coin": "123...", ... }
import json,sys
d=json.load(open(sys.argv[1],encoding='utf8'));assert len(set(d.values()))==len(d),'one id twice'
L='-- made by put_ids.py. Run in Studio (Edit) after patch.luau\nlocal at = game:GetService("ReplicatedStorage").Shared.Config.IconArt\nlocal src, miss = at.Source, {}\nfor name, id in pairs({ '+', '.join(f'["{k}"] = "{int(v)}"' for k,v in sorted(d.items()))+' }) do\n'
L+='\tlocal n\n\tsrc, n = string.gsub(src, "([%s{]" .. name .. \') = "",\', function(a) return a .. \' = "rbxassetid://\' .. id .. \'",\' end, 1)\n\tif n ~= 1 then table.insert(miss, name) end\nend\n'
L+='if #miss > 0 then return "NOTHING WRITTEN, no empty row for " .. table.concat(miss, ", ") end\ngame:GetService("ScriptEditorService"):UpdateSourceAsync(at, function() return src end)\nreturn "ids written"\n'
open('ids.luau','w',encoding='utf8',newline='\n').write(L)
