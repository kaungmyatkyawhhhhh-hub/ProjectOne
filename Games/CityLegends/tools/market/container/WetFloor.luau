--[[
	WetFloor (Studio, Edit): two grounds as MaterialVariants, from our own maps (tools/market/container/wet_floor.py; Images
	of group 33151111, 24 Dec 2026):
	  CrateWetConcrete  wet dark concrete, the crate opening (client/CrateOpening)
	  StudioConcrete    dry polished concrete, the dealer's studio (client/CarStudio)
	Their pictures are light and the part's Color makes them dark: before a picture has loaded the ground is dark as well.
	Run it in the command bar or with execute_luau, then save the place. Running it again updates the same two.
]]
local MaterialService = game:GetService("MaterialService")
local FLOORS = {
	CrateWetConcrete = { ColorMap = 92615548356752, NormalMap = 120778737391537, RoughnessMap = 134437826803837 },
	StudioConcrete = { ColorMap = 87207890701756, NormalMap = 98781322418784, RoughnessMap = 136897691859886 },
}
local good = true
for name, maps in FLOORS do
	local v = MaterialService:FindFirstChild(name)
	if not v then
		v = Instance.new("MaterialVariant")
		v.Name = name
	end
	v.BaseMaterial = Enum.Material.Concrete
	v.StudsPerTile = 26
	for prop, id in maps do
		local ok, err = pcall(function()
			(v :: any)[prop] = "rbxassetid://" .. id
		end)
		if not ok then
			good = false
			warn("WetFloor:", name, prop, err)
		end
	end
	v.Parent = MaterialService
end
print("WetFloor: " .. (if good then "OK" else "NOT COMPLETE"))
