-- install_clean_skins.luau (7 Dec 2026, skin-textures): puts the clean maps on every body-skin SurfaceAppearance in
-- ReplicatedStorage.SkinStages (the look and its torso "_T" copy), NO normal map, and keeps the old ids as attributes
-- (Old_ColorMap / Old_NormalMap / Old_RoughnessMap / Old_MetalnessMap) for undo. Run in EDIT. UNDO = set UNDO = true.
local UNDO = false
local SET = {
	{ "Stage1", 82467097381398, 130661637762894, nil },
	{ "Stage2", 139751040331715, 83792390105474, nil },
	{ "Stage3", 128865319659935, 82785655426523, nil },
	{ "Stage4", 95659668388399, 87996209950849, nil },
	{ "Stage5", 116101936590268, 76194251989315, nil },
	{ "Alter_Pumped", 97561788616208, 113686535529866, nil },
	{ "Alter_Shredded", 123215739682578, 108420664999777, nil },
	{ "Alter_Tanned", 72588938707723, 80005601163327, nil },
	{ "Alter_Vascular", 139746114890856, 78287369458320, nil },
	{ "Alter_Peak", 90349687167465, 121373599939952, nil },
	{ "Alter_Clay", 122373372236908, 86738304491094, nil },
	{ "Alter_Sandstone", 125432832786872, 115299511735328, nil },
	{ "Alter_Granite", 80163088046314, 113561031522469, nil },
	{ "Alter_Marble", 72928717245051, 134656963439951, nil },
	{ "Alter_Obsidian", 133797278789395, 117599516588312, nil },
	{ "Alter_Bronze", 71228651977650, 113410507210945, 115272151036578 },
	{ "Alter_Iron", 112019574668380, 120325830503005, 115272151036578 },
	{ "Alter_Steel", 97531850407761, 95405830433918, 115272151036578 },
	{ "Alter_Chrome", 106060141697522, 107478755493384, 115272151036578 },
	{ "Alter_Gold", 87866438512783, 82977390164854, 115272151036578 },
	{ "Alter_Jade", 87876448882994, 129564588634124, nil },
	{ "Alter_Ruby", 86048026697721, 136609676801535, nil },
	{ "Alter_Sapphire", 77558809050578, 104694521536378, nil },
	{ "Alter_Amethyst", 106268191919019, 73153753849891, nil },
	{ "Alter_Diamond", 132232712674773, 140249233130446, nil },
	{ "Alter_FrostSkin", 122663454550493, 123771223462890, nil },
	{ "Alter_StormSkin", 102502329693489, 134009703194372, nil },
	{ "Alter_Lava", 109731339624954, 137879072529876, nil },
	{ "Alter_ToxicSkin", 95315986702021, 98434435219670, nil },
	{ "Alter_Plasma", 111231230690571, 86167906475466, nil },
	{ "Alter_Inferno", 101117461953027, 116628865359603, nil },
	{ "Alter_Frostbite", 89437895775162, 134289662034233, nil },
	{ "Alter_Zombie", 123644635779739, 90622774534423, nil },
	{ "Alter_BlackMarble", 97063620897086, 101573078129647, nil },
	{ "Alter_Patina", 70400996066995, 131476427416832, 94733735940305 },
	{ "Alter_RoseGold", 93752653408503, 126690090018846, 115272151036578 },
	{ "Alter_Olympian", 85309397860261, 84925436583701, nil },
	{ "Alter_Gingerbread", 107753958815491, 135022255298904, nil },
	{ "Alter_FrostTitan", 94313957604839, 117333541605826, nil },
}
local folder = game:GetService("ReplicatedStorage").SkinStages
local function u(n) return if n then "rbxassetid://" .. n else "" end
local done, missing = 0, {}
local PROPS = { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" }
for _, row in ipairs(SET) do
	for _, name in ipairs({ row[1], row[1] .. "_T" }) do
		local sa = folder:FindFirstChild(name)
		if sa then
			if UNDO then
				for _, p in ipairs(PROPS) do local old = sa:GetAttribute("Old_" .. p); if old ~= nil then sa[p] = old end end
			else
				for _, p in ipairs(PROPS) do if sa:GetAttribute("Old_" .. p) == nil then sa:SetAttribute("Old_" .. p, sa[p]) end end
				sa.ColorMap = u(row[2]); sa.NormalMap = ""; sa.RoughnessMap = u(row[3]); sa.MetalnessMap = u(row[4])
			end
			done += 1
		elseif not string.find(name, "_T$") then table.insert(missing, name) end
	end
end
return ("%s %d SurfaceAppearances; missing: %s"):format(if UNDO then "undid" else "set", done, table.concat(missing, ","))
