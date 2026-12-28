--[[
	GrimeApply (Studio, Edit; 28 Dec 2026): the walls and small streets that a blind judge called "blurry, pale, clean, cloned".
	Pictures: grime_maps.py. The two wall materials keep their names (KD.VARIANT uses them), only their pictures change.
	Small streets lose their stretched 64-stud picture (one SurfaceAppearance a mesh) for one shared material at 26 studs.
	return M.apply() / M.undo()
]]
local MS = game:GetService("MaterialService")
local rgb = Color3.fromRGB
local M = {}

local WALL = {
	YgnRenderWeathered = { new = { "112262142262452", "89015075814949", "121623522985421", 28 }, old = { "89183000986470", "131863541673613", "92080306755964", 36 } },
	YgnRenderWeatheredSide = { new = { "114167241714593", "84396571793242", "104760099482450", 28 }, old = { "82472838975172", "84481170184972", "85828876974202", 48 } },
}
local LANE = { "135180145496766", "114772951342659", "129204088908185", 26 }
-- mesh name = { material, variant, colour } new, then old
local ROAD = {
	RMeshRC = { new = { "Concrete", "YgnLaneConcrete", rgb(158, 155, 149) }, old = { "Concrete", "", rgb(228, 224, 214) } },
	RMeshP = { new = { "Concrete", "YgnLaneConcrete", rgb(176, 171, 161) }, old = { "Sandstone", "YgnPavementFine", rgb(128, 124, 116) } },
	RMeshK = { new = { "Concrete", "YgnKerb", rgb(118, 115, 107) }, old = { "Concrete", "YgnKerb", rgb(148, 145, 138) } },
}

local function id(n: string): string
	return "rbxassetid://" .. n
end

local function pictures(v: MaterialVariant, t: { any })
	v.ColorMap, v.NormalMap, v.RoughnessMap, v.StudsPerTile = id(t[1]), id(t[2]), id(t[3]), t[4]
end

local function go(which: string): string
	for name, t in WALL do
		pictures(MS:FindFirstChild(name, true) :: MaterialVariant, (t :: any)[which])
	end
	if which == "new" then
		local v = MS:FindFirstChild("YgnLaneConcrete") or Instance.new("MaterialVariant")
		v.Name, v.BaseMaterial, v.MaterialPattern = "YgnLaneConcrete", Enum.Material.Concrete, Enum.MaterialPattern.Organic
		pictures(v, LANE)
		v.Parent = MS
	end
	local n = 0
	for _, q in workspace.Yangon1to1.Roads.Meshes:GetDescendants() do
		local r = q:IsA("MeshPart") and ROAD[string.match(q.Name, "^(RMesh%u+)") or ""]
		if r then
			local t = (r :: any)[which]
			q.Material, q.MaterialVariant, q.Color = (Enum.Material :: any)[t[1]], t[2], t[3]
			if string.match(q.Name, "^RMeshRC") then
				local sa = q:FindFirstChildOfClass("SurfaceAppearance")
				if which == "new" and sa then
					sa:Destroy()
				elseif which == "old" and not sa then
					sa = Instance.new("SurfaceAppearance")
					sa.ColorMap, sa.NormalMap, sa.RoughnessMap = id("140378176617994"), id("131246815654167"), id("111691553348338")
					sa.Color = Color3.new(0.68, 0.66, 0.62)
					sa.Parent = q
				end
			end
			n += 1
		end
	end
	return which .. ": " .. n .. " street meshes"
end

function M.apply()
	return go("new")
end
function M.undo()
	return go("old")
end
return M
