--[[
	DealerBoxes34 (1 Jan 2027): the walls, roofs, floors, shutters and pylons of 11 car showrooms were CYLINDERS (Dealers.luau shared one
	table of settings between its parts, and the round columns wrote Shape into it). Nobody could stand on the floor, walls were a thin
	pipe. They become boxes again, with our real materials instead of flat plastic. go() again changes nothing more.
	M.count() = how many are wrong (0 = good; a line for the checks)   M.go()   M.undo()
]]
local M = {}
local MS = game:GetService("MaterialService")
local LOOK = {
	Side = "YgnPaintClean", Back = "YgnPaintClean", Pylon = "YgnPaintClean", Roof = "YgnCorrugatedZinc", ServiceShed = "YgnCorrugatedZinc",
	RollDoor = "YgnRollerShutter", Post = "YgnSteelPainted", Pier = "YgnPaintClean", Floor = "YgnTerrazzoGrey",
}
local function root(): Instance
	return workspace.Yangon1to1.Landmarks.Dealers
end
local function wrong(d: Instance): boolean
	if d.ClassName ~= "Part" or (d :: Part).Shape ~= Enum.PartType.Cylinder then
		return false
	end
	local s = (d :: Part).Size
	return math.max(s.Y, s.Z) / math.min(s.Y, s.Z) > 1.5
end
function M.count(): number
	local n = 0
	for _, d in root():GetDescendants() do
		n += if wrong(d) then 1 else 0
	end
	return n
end
function M.go(): string
	local n, no = 0, {}
	for _, d in root():GetDescendants() do
		if wrong(d) then
			local p = d :: Part
			p:SetAttribute("Was34", p.Material.Name .. "/" .. p.MaterialVariant)
			p.Shape = Enum.PartType.Block
			local v = LOOK[p.Name] and MS:FindFirstChild(LOOK[p.Name], true)
			if v and v:IsA("MaterialVariant") then
				p.Material, p.MaterialVariant = v.BaseMaterial, v.Name
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t.Transparency = 1
					end
				end
			else
				no[p.Name] = true
			end
			n += 1
		end
	end
	local list = {}
	for k in no do
		table.insert(list, k)
	end
	return n .. " parts are boxes again; no material for: " .. table.concat(list, ",")
end
function M.undo(): string
	local n = 0
	for _, d in root():GetDescendants() do
		local was = d:GetAttribute("Was34")
		if was and d:IsA("Part") then
			local mat, var = string.match(was, "^(.-)/(.*)$")
			d.Material, d.MaterialVariant, d.Shape = (Enum.Material :: any)[mat], var, Enum.PartType.Cylinder
			for _, t in d:GetChildren() do
				if t:IsA("Texture") then
					t.Transparency = 0
				end
			end
			d:SetAttribute("Was34", nil)
			n += 1
		end
	end
	return n .. " as before"
end
return M
