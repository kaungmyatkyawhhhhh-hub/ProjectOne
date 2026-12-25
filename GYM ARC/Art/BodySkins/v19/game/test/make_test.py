# python make_test.py : builds run_v19.luau = bodies' stand-in game (their file, up to the start) + my edits + my scenes. Then: lune run run_v19.luau new bodies fix [plain]   (plain = without my edits: must fail)
import re
P='../../../../../Patches/2026-12-24 skin clothes/test/';s=open(P+'test_skin.luau',encoding='utf-8').read()
k='grow(12) RS:SetAttribute("DarkOutfit", true) server() W.started = true';assert s.count(k)==1;s=s[:s.index(k)]
s=re.sub(r'"(\.\./[^"]*)"',lambda m:'"'+P+m[1]+'"',s)
for f in('StageBodyClient_v4806.luau','SkinReady_v4825.luau'):s=s.replace('"'+f,'"'+P+f)
a='	return src\nend\nlocal Outfit =';assert s.count(a)==1
s=s.replace(a,'	if process.args[4] ~= "plain" then EDITS = require("../edits") src = patched(path, src) EDITS = require("'+P+'../edits") end\n'+a)
b='local Outfit = req(';s=s.replace(b,'''local vfx = new("Folder", shared, "VFX")
local BodySkin = req(module(vfx, "BodySkin", (fs.readFile("../BodySkin.luau"):gsub("\\r\\n", "\\n"))))
local kit = new("Folder", RS, "BodySkinKit") local kitSkins, stock = new("Folder", kit, "Skins"), new("Folder", kit, "StockBare")
for i, p in { "UpperArm", "LowerArm", "Hand", "LowerLeg", "Foot" } do for _, side in { "Left", "Right" } do new("MeshPart", stock, side .. p, { MeshId = "rbxassetid://" .. (770000 + i), Size = V3.new(1, 1, 1) }) end end
for i, n in { "Inferno", "Frostbite" } do
	local f = new("Folder", kitSkins, "Alter_" .. n) f:SetAttribute("On", true) skin("Alter_" .. n, 1)
	for j, sheet in { "UpperArm", "LowerArm", "Stock" } do
		local id = tostring(8888500 + i * 10 + j) PIC[id] = 2 PIC[tostring(tonumber(id) + 1000)] = 2
		new("SurfaceAppearance", f, sheet, { ColorMap = "rbxassetid://" .. id, Color = roblox.Color3.new(1, 1, 1) }):SetAttribute("Pictures", id .. "," .. tonumber(id) + 1000 .. ",,,")
	end
end
'''+b,1)
s+=k+'\n'+open('scenes_v19.luau',encoding='utf-8').read()
open('run_v19.luau','w',encoding='utf-8',newline='\n').write(s)
