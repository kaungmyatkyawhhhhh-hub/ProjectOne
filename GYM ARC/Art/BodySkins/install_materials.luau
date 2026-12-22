-- run in EDIT on my turn, after the 13 maps are uploaded (ids below). Makes the three materials; nothing uses them until Body.GlowSkins.
local IDS = {} -- { Inferno = { color=, glow=, normal=, rough= }, Frostbite = {...}, BlackMarble = {..., metal= } }
local GLOW = { Inferno = 2.6, Frostbite = 1.4, BlackMarble = 0.8 }
local MS = game:GetService("MaterialService")
for name, m in pairs(IDS) do
	local v = MS:FindFirstChild("GA_" .. name) or Instance.new("MaterialVariant")
	v.Name = "GA_" .. name
	v.BaseMaterial = Enum.Material.SmoothPlastic
	v.StudsPerTile = 2.4
	local function u(id) return Content.fromUri("rbxassetid://" .. id) end
	v.ColorMapContent, v.NormalMapContent, v.RoughnessMapContent = u(m.color), u(m.normal), u(m.rough)
	if m.metal then v.MetalnessMapContent = u(m.metal) end
	v.EmissiveMaskContent, v.EmissiveStrength = u(m.glow), GLOW[name]
	v.Parent = MS
end
