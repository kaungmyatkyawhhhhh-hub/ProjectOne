--[[
	WetFloor (Studio, Edit): the ground of the crate opening as a MaterialVariant, once. Wet dark concrete, our own maps
	(tools/market/container/wet_floor.py; Images of group 33151111, uploaded 24 Dec 2026). client/CrateOpening uses it by its
	name; without it the ground is plain dark plastic. Run it in the command bar or with execute_luau, then save the place.
	Prints "WetFloor: OK". Running it again updates the same one. To undo: delete MaterialService.CrateWetConcrete.
]]
local MaterialService = game:GetService("MaterialService")
local NAME = "CrateWetConcrete"
local MAPS = { ColorMap = 113907954952266, NormalMap = 129959886059421, RoughnessMap = 134437826803837 }

local v = MaterialService:FindFirstChild(NAME)
if not v then
	v = Instance.new("MaterialVariant")
	v.Name = NAME
end
v.BaseMaterial = Enum.Material.Concrete
v.StudsPerTile = 26
local good = true
for prop, id in MAPS do
	local ok, err = pcall(function()
		(v :: any)[prop] = "rbxassetid://" .. id
	end)
	if not ok then
		good = false
		warn("WetFloor:", prop, err)
	end
end
v.Parent = MaterialService
print("WetFloor: " .. (if good then "OK" else "NOT COMPLETE"))
