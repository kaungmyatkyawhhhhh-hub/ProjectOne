-- patch_configs.luau (7 Dec 2026, skin-textures): points the configs at the clean skin maps. Run in EDIT, once.
-- ArtIds.Skins -> new clean table (old kept as ArtIds.SkinsOld); Config.SkinStages.List -> clean stages (old ids in
-- comments); Config.Alters: Gingerbread / Frost Titan use their own art entry, Frost Titan mean / plain = its new ice.
local SES = game:GetService("ScriptEditorService")
local RS = game:GetService("ReplicatedStorage")
local ARTBLOCK = [==[-- (7 Dec 2026, owner: "those type of muscle skin textures are always ugly") CLEAN skins: one clean colour with big
-- soft tone patches, a roughness that says the material, metalness on metals, NO normal map (the muscle shape is the
-- mesh). vault GYM ARC/Art/SkinTextures (make_skin_maps.py, ids.json), study Research/2026-12-07 Muscle skin textures
-- study. 512 px, L = T (no pattern, so the torso needs no 2x2 copy). The old painted maps: ArtIds.SkinsOld.
local function clean(c, r, m) return { color = u(c), roughness = u(r), metalness = if m then u(m) else nil } end
ArtIds.Skins = {
	pumped = { L = clean(97561788616208, 113686535529866), T = clean(97561788616208, 113686535529866) },
	shredded = { L = clean(123215739682578, 108420664999777), T = clean(123215739682578, 108420664999777) },
	tanned = { L = clean(72588938707723, 80005601163327), T = clean(72588938707723, 80005601163327) },
	vascular = { L = clean(139746114890856, 78287369458320), T = clean(139746114890856, 78287369458320) },
	peak = { L = clean(90349687167465, 121373599939952), T = clean(90349687167465, 121373599939952) },
	clay = { L = clean(122373372236908, 86738304491094), T = clean(122373372236908, 86738304491094) },
	sandstone = { L = clean(125432832786872, 115299511735328), T = clean(125432832786872, 115299511735328) },
	granite = { L = clean(80163088046314, 113561031522469), T = clean(80163088046314, 113561031522469) },
	marble = { L = clean(72928717245051, 134656963439951), T = clean(72928717245051, 134656963439951) },
	obsidian = { L = clean(133797278789395, 117599516588312), T = clean(133797278789395, 117599516588312) },
	bronze = { L = clean(71228651977650, 113410507210945, 115272151036578), T = clean(71228651977650, 113410507210945, 115272151036578) },
	iron = { L = clean(112019574668380, 120325830503005, 115272151036578), T = clean(112019574668380, 120325830503005, 115272151036578) },
	steel = { L = clean(97531850407761, 95405830433918, 115272151036578), T = clean(97531850407761, 95405830433918, 115272151036578) },
	chrome = { L = clean(106060141697522, 107478755493384, 115272151036578), T = clean(106060141697522, 107478755493384, 115272151036578) },
	gold = { L = clean(87866438512783, 82977390164854, 115272151036578), T = clean(87866438512783, 82977390164854, 115272151036578) },
	jade = { L = clean(87876448882994, 129564588634124), T = clean(87876448882994, 129564588634124) },
	ruby = { L = clean(86048026697721, 136609676801535), T = clean(86048026697721, 136609676801535) },
	sapphire = { L = clean(77558809050578, 104694521536378), T = clean(77558809050578, 104694521536378) },
	amethyst = { L = clean(106268191919019, 73153753849891), T = clean(106268191919019, 73153753849891) },
	diamond = { L = clean(132232712674773, 140249233130446), T = clean(132232712674773, 140249233130446) },
	frost = { L = clean(122663454550493, 123771223462890), T = clean(122663454550493, 123771223462890) },
	storm = { L = clean(102502329693489, 134009703194372), T = clean(102502329693489, 134009703194372) },
	lava = { L = clean(109731339624954, 137879072529876), T = clean(109731339624954, 137879072529876) },
	toxic = { L = clean(95315986702021, 98434435219670), T = clean(95315986702021, 98434435219670) },
	plasma = { L = clean(111231230690571, 86167906475466), T = clean(111231230690571, 86167906475466) },
	inferno = { L = clean(101117461953027, 116628865359603), T = clean(101117461953027, 116628865359603) },
	frostbite = { L = clean(89437895775162, 134289662034233), T = clean(89437895775162, 134289662034233) },
	zombie = { L = clean(123644635779739, 90622774534423), T = clean(123644635779739, 90622774534423) },
	blackmarble = { L = clean(97063620897086, 101573078129647), T = clean(97063620897086, 101573078129647) },
	patina = { L = clean(70400996066995, 131476427416832, 94733735940305), T = clean(70400996066995, 131476427416832, 94733735940305) },
	rosegold = { L = clean(93752653408503, 126690090018846, 115272151036578), T = clean(93752653408503, 126690090018846, 115272151036578) },
	olympian = { L = clean(85309397860261, 84925436583701), T = clean(85309397860261, 84925436583701) },
	gingerbread = { L = clean(107753958815491, 135022255298904), T = clean(107753958815491, 135022255298904) },
	frosttitan = { L = clean(94313957604839, 117333541605826), T = clean(94313957604839, 117333541605826) },
}]==]
local STAGEBLOCK = [==[-- (7 Dec 2026, owner: "those type of muscle skin textures are always ugly") CLEAN skin: each stage is one near-white
-- colour (the skin tint does the colour) + a roughness, NO normal map: the drawn pores, grain, striation and "rock" read
-- as painted-on muscle texture. The body shape alone shows the muscles. vault GYM ARC/Art/SkinTextures. Old maps in comments.
SkinStages.List = {
	{
		name = "Stage1", -- level 0: roughness 0.72
		color = "rbxassetid://82467097381398", -- (3 Nov: color 83803342214797, normal 89315694776928, roughness 134466873691028)
		roughness = "rbxassetid://130661637762894",
	},
	{
		name = "Stage2", -- about half way: roughness 0.62
		color = "rbxassetid://139751040331715", -- (3 Nov: color 129087999336968, normal 88372123587276, roughness 80908038384782)
		roughness = "rbxassetid://83792390105474",
	},
	{
		name = "Stage3", -- the full aesthetic look: roughness 0.52
		color = "rbxassetid://128865319659935", -- (3 Nov: color 99034682229244, normal 108344881956062, roughness 92300179527826)
		roughness = "rbxassetid://82785655426523",
	},
	{
		name = "Stage4", -- early mass monster: roughness 0.55
		color = "rbxassetid://95659668388399", -- (3 Nov: color 103256232724080, normal 84601434323217, roughness 123191204417503)
		roughness = "rbxassetid://87996209950849",
	},
	{
		name = "Stage5", -- full mass monster: roughness 0.60
		color = "rbxassetid://116101936590268", -- (3 Nov: color 79562723801012, normal 102234023304609, roughness 74288770484806)
		roughness = "rbxassetid://76194251989315",
	},
}]==]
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
