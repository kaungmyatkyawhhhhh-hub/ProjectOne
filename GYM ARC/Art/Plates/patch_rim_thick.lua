-- 8 Dec 2026 (worker plates): owner "on plates like these, there is the texture on the sides too and its also thick ...
-- every plate, the thickness should increase by 1.05x".
-- Run in Studio EDIT after the 17 meshes (rim_ids.json) are inserted as ServerStorage._Rim_<key>.
-- 1) GymAssets.PlateMeshes.<key>: ApplyMesh of the new mesh (rim UVs sample the pattern ring; built x1.05 thick), the old
--    MeshId kept as attribute PrevMesh
-- 2) PlateLook.Thick 2.4 -> 2.52 (every plate x1.05; PlateLook.Fits / Lay / the rack / the server trim follow it)
local RS = game:GetService("ReplicatedStorage")
local SES = game:GetService("ScriptEditorService")
local meshes = RS.GymAssets.PlateMeshes
local out = {}
for _, src in ipairs(game.ServerStorage:GetChildren()) do
	local key = string.match(src.Name, "^_Rim_(.+)$")
	if key then
		local mp = src:FindFirstChildWhichIsA("MeshPart", true) or (src:IsA("MeshPart") and src)
		local dst = meshes:FindFirstChild(key)
		assert(mp and dst, "missing " .. key)
		local size = dst.Size
		dst:SetAttribute("PrevMesh", dst.MeshId)
		dst:ApplyMesh(mp)
		dst.Size = size
		dst:SetAttribute("RimPattern", true)
		src:Destroy()
		table.insert(out, key)
	end
end

-- 3) (owner: "these design colors are always black and another color") the forged prints: black base + the tier colour
local maps = { [100] = "130669351876040", [120] = "137217028740100", [140] = "140218048290441", [160] = "75404541913391",
	[180] = "108403854614575", [200] = "112072985915382", [220] = "80399557539436", [240] = "127044909681178" }
for lb, id in pairs(maps) do
	local sa = RS.GymAssets.PlatePrints["forged_" .. lb]
	sa:SetAttribute("PrevColorMap", sa.ColorMap)
	sa.ColorMap = "rbxassetid://" .. id
	sa.MetalnessMap = "rbxassetid://140401492779111"
	sa.RoughnessMap = "rbxassetid://74479653212928"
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
	{ "PlateLook.Thick = 2.4\n", [[PlateLook.Thick = 2.52 -- (8 Dec, owner: "every plate, the thickness should increase by 1.05x": 2.4 x 1.05; the meshes
-- were rebuilt at the same aspect, and their RIM now wears the plate's pattern (fleck / swirl / speckle / camo run round
-- the side like a real moulded plate; vault Art/Plates/plate_mesh_v2.py, rim_ids.json). PlateLook.Fits / Lay / the rack /
-- the server trim all read Thickness, so a sleeve simply holds what fits)
]] },
})
table.sort(out)
return #out .. " meshes: " .. table.concat(out, ",")
