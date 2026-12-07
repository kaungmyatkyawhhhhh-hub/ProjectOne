-- 7 Dec 2026 (worker plates): the forged plates 100-240 in the approved 5-45 moulded style.
-- Run in Studio EDIT after the 8 forged meshes are inserted as ServerStorage._Forged<lb> (Model assets, see forged_ids.json).
-- 1) GymAssets.PlateMeshes.forged_<lb>: clone of bumper_45 with ApplyMesh of the new mesh
-- 2) GymAssets.PlatePrints.forged_<lb>: clone of the bumper_45 SA, new ColorMap + forged metal / rough maps
-- 3) PlateLook: forged plates use "Mesh:forged_<lb>" + print "forged_<lb>", new V6Color
-- 4) PlateTiers: thickness 0.080 + 0.003 a tier (heavier = thicker)
local RS = game:GetService("ReplicatedStorage")
local SES = game:GetService("ScriptEditorService")
local ids = { colormaps = { [100] = "73160738851948", [120] = "72312017734547", [140] = "99415329190252", [160] = "88127813464087",
	[180] = "99791033875554", [200] = "97878730769092", [220] = "82691544057342", [240] = "75858015622631" },
	metal = "77439726442411", rough = "127745391621553",
	assets = { [100] = "79449392143236", [120] = "116571056672332", [140] = "128952785568732", [160] = "93754688733320",
	[180] = "77043246440599", [200] = "103048582506383", [220] = "122571503772379", [240] = "110477412029805" } }
local GA = RS.GymAssets
local meshes, prints = GA.PlateMeshes, GA.PlatePrints
local out = {}
for lb, cmap in pairs(ids.colormaps) do
	local src = game.ServerStorage:FindFirstChild("_Forged" .. lb)
	local mp = src and src:FindFirstChildWhichIsA("MeshPart", true)
	assert(mp, "no imported mesh for " .. lb)
	local old = meshes:FindFirstChild("forged_" .. lb)
	if old then old:Destroy() end
	local m = meshes.bumper_45:Clone()
	for _, c in ipairs(m:GetChildren()) do c:Destroy() end
	m:ApplyMesh(mp)
	m.Name = "forged_" .. lb
	m:SetAttribute("HasInsert", true)
	m:SetAttribute("Moulded", true)
	m:SetAttribute("MeshAsset", ids.assets[lb])
	m.Parent = meshes
	src:Destroy()
	local oldp = prints:FindFirstChild("forged_" .. lb)
	if oldp then oldp:Destroy() end
	local sa = prints.bumper_45:Clone()
	sa.Name = "forged_" .. lb
	sa.ColorMap = "rbxassetid://" .. cmap
	sa.MetalnessMap = "rbxassetid://" .. ids.metal
	sa.RoughnessMap = "rbxassetid://" .. ids.rough
	for k in pairs(sa:GetAttributes()) do sa:SetAttribute(k, nil) end
	sa.Parent = prints
	table.insert(out, lb .. " " .. m.MeshId)
end

local function patch(script, edits)
	local s = script.Source
	for _, e in ipairs(edits) do
		local a, b = string.find(s, e[1], 1, true)
		assert(a, script.Name .. ": not found: " .. string.sub(e[1], 1, 60))
		assert(not string.find(s, e[1], b + 1, true), script.Name .. ": found twice: " .. string.sub(e[1], 1, 60))
		s = string.sub(s, 1, a - 1) .. e[2] .. string.sub(s, b + 1)
	end
	assert(loadstring(s), script.Name .. ": does not compile")
	SES:UpdateSourceAsync(script, function() return s end)
end

patch(RS.Shared.PlateLook, {
	{ [[PlateLook.V6Color = { "#A9581A", "#CDD5E0", "#E8A814", "#93A6D2", "#17181C", "#17181C", "#17181C", "#4B5A2F" }]],
	[[-- (7 Dec, owner: "the plate models of plate 5-45 is good and then starting from 100, it becomes ugly") the forged plates are
-- the 5-45 moulded family now (GymAssets.PlateMeshes.forged_<lb>, prints PlatePrints.forged_<lb>; vault Art/Plates
-- plate_mesh_v2.py "f<lb>"): rich reflective colours with the owner's weight-band designs (100 fleck, 120-160 swirl, 180-220 speckle,
-- 240 camo), gold raised letters, metal-flake finish, thicker each tier
PlateLook.V6Color = { "#B4562A", "#C9D0DA", "#E3A81B", "#4F72C2", "#B3122B", "#1A9FD0", "#6B3FD0", "#4F6130" }]] },
	{ [[		local bumperKey = if tierIndex == 0 then]],
	[[		local forgedKey = if tierIndex > 0 then "forged_" .. tostring(PlateTiers.List[tierIndex].plate or 100) else nil
		if forgedKey and not PlateLook.BumperMesh(forgedKey) then forgedKey = nil end
		local bumperKey = if tierIndex == 0 then]] },
	{ [[shape = if tierIndex > 0 and PlateLook.GripTemplate() then "Grip"]],
	[[shape = if forgedKey then "Mesh:" .. forgedKey elseif tierIndex > 0 and PlateLook.GripTemplate() then "Grip"]] },
	{ [[			print = if tierIndex > 0 then "grip_"]], [[			print = if forgedKey then forgedKey elseif tierIndex > 0 then "grip_"]] },
})

local pt = RS.Shared.Config.PlateTiers
local edits = {}
for k, lb in ipairs({ 100, 120, 140, 160, 180, 200, 220, 240 }) do
	local name = ({ "Bronze", "Silver", "Gold", "Platinum", "Ruby", "Diamond", "Onyx", "Titan" })[k]
	local d = string.format("%.2f", 2.5 + 0.08 * (k - 1)):gsub("0$", ""):gsub("%.$", "")
	table.insert(edits, { "diameter = " .. d .. ", thickness = 0.075 }", "diameter = " .. d .. ", thickness = " .. string.format("%.3f", 0.080 + 0.003 * (k - 1)) .. " }" })
end
patch(pt, edits)
patch(RS.Shared.UI.PlateArt, {
	{ [[	lb5 = "rbxassetid://76413108872720", lb10 = "rbxassetid://77397020685391", lb25 = "rbxassetid://130840287179880",
	lb45 = "rbxassetid://96434118547870", lb75 = "rbxassetid://118913247955397",]],
	[[	-- (7 Dec, owner "blurry") every plate picture rendered 2x and shrunk (old: 76413108872720, 77397020685391, 130840287179880,
	-- 96434118547870, 118913247955397)
	lb5 = "rbxassetid://136243675635544", lb10 = "rbxassetid://88148098769907", lb25 = "rbxassetid://120649109017253",
	lb45 = "rbxassetid://105374857780069", lb75 = "rbxassetid://88134217508437",]] },
	{ [[	tier1 = "rbxassetid://129522089180149", tier2 = "rbxassetid://117821891873098", tier3 = "rbxassetid://98414496691826",
	tier4 = "rbxassetid://121879731326863", tier5 = "rbxassetid://113442032310725", tier6 = "rbxassetid://119052390976223",
	tier7 = "rbxassetid://114554169981026", tier8 = "rbxassetid://92154686824992",]],
	[[	-- (7 Dec) the forged plates re-rendered in the moulded 5-45 style (old: 129522089180149, 117821891873098, 98414496691826,
	-- 121879731326863, 113442032310725, 119052390976223, 114554169981026, 92154686824992)
	tier1 = "rbxassetid://121244425590944", tier2 = "rbxassetid://135383589102617", tier3 = "rbxassetid://92289458985630",
	tier4 = "rbxassetid://82160098470273", tier5 = "rbxassetid://135288796343666", tier6 = "rbxassetid://123430060345836",
	tier7 = "rbxassetid://134005894705711", tier8 = "rbxassetid://73480154822558",]] },
})
return table.concat(out, " | ")
