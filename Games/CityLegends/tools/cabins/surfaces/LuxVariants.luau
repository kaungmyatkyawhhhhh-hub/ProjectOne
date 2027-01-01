--[[ The cabin library (1 Jan 2027): seven materials shared by every car. Edit mode, execute_luau. Pictures: imports/sync/cabins33/lux_*.png.
Put the uploaded ids in IDS first (c colour, n normal, r roughness, m metalness; 0 = not uploaded: that material is left out and named).
MODE = "make" or "undo" (takes only its own away). Run it BEFORE tools/cabins/CabinPlace27.luau.
The base is SmoothPlastic for all: CabinPlace27 gives its parts that material, and a variant only shows on its own base. ]]
local MODE = "make"
local IDS = {
	nappa = { c = 134985692625541, n = 134936773726824, r = 76888989398194 }, holes = { c = 115519906126895, n = 120210943504552, r = 138614925826513 },
	lining = { c = 129135391188783, n = 127369821717078, r = 123515125708663 }, pile = { c = 130368345567956, n = 113778720766305, r = 139217328741824 },
	satin = { c = 137757027309539, n = 84902813718245, r = 73944067745188, m = 72687317236202 }, twill = { c = 94201339978844, n = 84330747817291, r = 124078025519788 },
	oak = { c = 94922144211530, n = 89389427286243, r = 109965815911724 }, -- the same wood lying down (GLS dash and doors)
	pore = { c = 126275021352795, n = 78714962672492, r = 104118973520889 },
}
local CM = { nappa = 20, holes = 12, lining = 20, pile = 16, satin = 20, twill = 12.8, pore = 24, oak = 24 } -- the width of one tile
local MS, out = game:GetService("MaterialService"), {}
for name, id in IDS do
	local key = "CL_Lux" .. name:sub(1, 1):upper() .. name:sub(2)
	local old = MS:FindFirstChild(key)
	if MODE == "undo" then
		if old and old:GetAttribute("Lux33") then old:Destroy() table.insert(out, key .. " gone") end
		continue
	end
	local miss = {}
	for k, v in id do if v == 0 then table.insert(miss, k) end end
	if #miss > 0 then table.insert(out, key .. " LEFT OUT, no id for " .. table.concat(miss, ",")) continue end
	local v = old or Instance.new("MaterialVariant")
	v.Name, v.BaseMaterial, v.StudsPerTile = key, Enum.Material.SmoothPlastic, CM[name] * 0.03
	v.ColorMap, v.NormalMap, v.RoughnessMap = "rbxassetid://" .. id.c, "rbxassetid://" .. id.n, "rbxassetid://" .. id.r
	if id.m then v.MetalnessMap = "rbxassetid://" .. id.m end
	v:SetAttribute("Lux33", true)
	v.Parent = MS
	table.insert(out, key .. " ok")
end
return table.concat(out, "; ")
