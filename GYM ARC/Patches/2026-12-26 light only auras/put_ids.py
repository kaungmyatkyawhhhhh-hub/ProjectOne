# python put_ids.py ids.json -> ids.luau: after the upload, the light pictures' ids. {"star_sky": "1..", ..., "portrait:NorthStar": "2..", ...}
import json,sys
d=json.load(open(sys.argv[1],encoding='utf8'));assert len(set(d.values()))==len(d),'one id twice'
a={k:int(v) for k,v in d.items() if not k.startswith('portrait:')};b={k[9:]:int(v) for k,v in d.items() if k.startswith('portrait:')}
t=lambda m:'{ '+', '.join(f'["{k}"] = {v}' for k,v in sorted(m.items()))+' }'
open('ids.luau','w',encoding='utf8',newline='\n').write('''-- made by put_ids.py. Run in Studio (Edit) after patch.luau
local S = game:GetService("ReplicatedStorage").Shared
local out = {}
for _, job in ipairs({ { S.VFX.LightAura, %s, ' = ""', ' = "rbxassetid://%%d"' }, { S.Config.Auras, %s, " = 0", " = %%d" } }) do
	local src = job[1].Source
	for name, id in pairs(job[2]) do
		local n
		src, n = string.gsub(src, "([%%s{]" .. name .. ")" .. job[3], function(a) return a .. string.format(job[4], id) end, 1)
		if n ~= 1 then return "NOTHING WRITTEN, no empty row for " .. name end
	end
	out[job[1]] = src
end
for at, src in pairs(out) do game:GetService("ScriptEditorService"):UpdateSourceAsync(at, function() return src end) end
return "ids written"
'''%(t(a),t(b)))
