import json
ids=json.load(open("ids.json"))
art={"pumped":"Pumped","shredded":"Shredded","tanned":"Tanned","vascular":"Vascular","peak":"Peak","clay":"Clay","sandstone":"Sandstone","granite":"Granite","marble":"Marble","obsidian":"Obsidian","bronze":"Bronze","iron":"Iron","steel":"Steel","chrome":"Chrome","gold":"Gold","jade":"Jade","ruby":"Ruby","sapphire":"Sapphire","amethyst":"Amethyst","diamond":"Diamond","frost":"FrostSkin","storm":"StormSkin","lava":"Lava","toxic":"ToxicSkin","plasma":"Plasma","inferno":"Inferno","frostbite":"Frostbite","zombie":"Zombie","blackmarble":"BlackMarble","patina":"Patina","rosegold":"RoseGold","olympian":"Olympian","gingerbread":"Gingerbread","frosttitan":"FrostTitan"}
L=['-- (7 Dec 2026, owner: "those type of muscle skin textures are always ugly") CLEAN skins: one clean colour with big',
'-- soft tone patches, a roughness that says the material, metalness on metals, NO normal map (the muscle shape is the',
'-- mesh). vault GYM ARC/Art/SkinTextures (make_skin_maps.py, ids.json), study Research/2026-12-07 Muscle skin textures',
'-- study. 512 px, L = T (no pattern, so the torso needs no 2x2 copy). The old painted maps: ArtIds.SkinsOld.',
'local function clean(c, r, m) return { color = u(c), roughness = u(r), metalness = if m then u(m) else nil } end',
'ArtIds.Skins = {']
for k,look in art.items():
    e=ids[look]; m=e.get("metalness")
    mm="clean(%s, %s%s)"%(e["color"],e["roughness"],(", "+m) if m else "")
    L.append("\t%s = { L = %s, T = %s },"%(k,mm,mm))
L.append("}")
artblock=chr(10).join(L)
old={1:("83803342214797","89315694776928","134466873691028"),2:("129087999336968","88372123587276","80908038384782"),3:("99034682229244","108344881956062","92300179527826"),4:("103256232724080","84601434323217","123191204417503"),5:("79562723801012","102234023304609","74288770484806")}
desc={1:"level 0",2:"about half way",3:"the full aesthetic look",4:"early mass monster",5:"full mass monster"}
rough={1:0.72,2:0.62,3:0.52,4:0.55,5:0.6}
b=['-- (7 Dec 2026, owner: "those type of muscle skin textures are always ugly") CLEAN skin: each stage is one near-white',
'-- colour (the skin tint does the colour) + a roughness, NO normal map: the drawn pores, grain, striation and "rock" read',
'-- as painted-on muscle texture. The body shape alone shows the muscles. vault GYM ARC/Art/SkinTextures. Old maps in comments.',
"SkinStages.List = {"]
for i in range(1,6):
    e=ids["Stage%d"%i]; oc,on,orr=old[i]
    b+=["\t{",'\t\tname = "Stage%d", -- %s: roughness %.2f'%(i,desc[i],rough[i]),
        '\t\tcolor = "rbxassetid://%s", -- (3 Nov: color %s, normal %s, roughness %s)'%(e["color"],oc,on,orr),
        '\t\troughness = "rbxassetid://%s",'%e["roughness"],"\t},"]
b.append("}")
stageblock=chr(10).join(b)
lua=r'''-- patch_configs.luau (7 Dec 2026, skin-textures): points the configs at the clean skin maps. Run in EDIT, once.
-- ArtIds.Skins -> new clean table (old kept as ArtIds.SkinsOld); Config.SkinStages.List -> clean stages (old ids in
-- comments); Config.Alters: Gingerbread / Frost Titan use their own art entry, Frost Titan mean / plain = its new ice.
local SES = game:GetService("ScriptEditorService")
local RS = game:GetService("ReplicatedStorage")
local ARTBLOCK = [==[%s]==]
local STAGEBLOCK = [==[%s]==]
local function edit(mod, fn)
	local src = SES:GetEditorSource(mod)
	local new = fn(src)
	assert(new ~= src, "no change in " .. mod:GetFullName())
	SES:UpdateSourceAsync(mod, function() return new end)
end
local function swapBlock(src, head, block, keepOldAs)
	local a = assert(string.find(src, head, 1, true), "no " .. head)
	local b = assert(string.find(src, "\n}\n", a, true), "no end of " .. head)
	local old = string.sub(src, a, b + 2) -- through the closing brace
	local keep = if keepOldAs then (keepOldAs .. string.sub(old, #head)) .. "\n" else ""
	return string.sub(src, 1, a - 1) .. keep .. block .. "\n" .. string.sub(src, b + 3)
end
local out = {}
edit(RS.Shared.Config.ArtIds, function(src)
	assert(not string.find(src, "ArtIds.SkinsOld", 1, true), "ArtIds already patched")
	return swapBlock(src, "ArtIds.Skins = {", ARTBLOCK, "ArtIds.SkinsOld = ")
end)
table.insert(out, "ArtIds ok")
edit(RS.Shared.Config.SkinStages, function(src)
	assert(not string.find(src, "CLEAN skin", 1, true), "SkinStages already patched")
	return swapBlock(src, "SkinStages.List = {", STAGEBLOCK, nil)
end)
table.insert(out, "SkinStages ok")
edit(RS.Shared.Config.Alters, function(src)
	local s, n1 = string.gsub(src, 'name = "Gingerbread", art = "clay",', 'name = "Gingerbread", art = "gingerbread",', 1)
	local n2
	s, n2 = string.gsub(s, 'name = "Frost Titan", art = "frost", glyph = "sparkles", mean = { 52, 112, 186 }, plain = "#3A72B8"',
		'name = "Frost Titan", art = "frosttitan", glyph = "sparkles", mean = { 127, 180, 236 }, plain = "#72A2D4"', 1)
	assert(n1 == 1 and n2 == 1, "Alters lines not found")
	return s
end)
table.insert(out, "Alters ok")
return table.concat(out, "; ")
''' % (artblock, stageblock)
open("patch_configs.luau","w",encoding="utf-8").write(lua)
