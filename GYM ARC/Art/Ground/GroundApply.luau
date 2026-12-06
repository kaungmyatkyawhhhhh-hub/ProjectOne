--[[ GYM ARC starter gym ground (6 Dec 2026). Run in Studio EDIT (command bar / MCP).
Makes 6 MaterialVariants in MaterialService from our own maps (ground_textures.py, ids.json) and gives them to the
starter gym's ground parts. Each changed part keeps attributes OldVariant / OldColor for undo:
    GroundApply.undo() -> put every part back, variants stay (harmless).
Part.Color = old colour / map mean (per channel, scaled down so no channel passes 255): same average brightness. ]]

local MS = game:GetService("MaterialService")
local A = "rbxassetid://"

local SETS = {
	-- v3 (7 Dec): 4x4 dark tiles of 4 studs, seams, faint fleck (v1 "white dust" retired)
	rubber_tile  = { name = "GA_GymRubberTile", base = Enum.Material.Rubber,     spt = 16, mean = {0.233, 0.233, 0.235},
		ids = {134751028489703, 78658154597687, 125255713176567} }, -- v3b: owner "white dust should be darker"
	-- 7 Dec owner reference ("this floor would be nice for starter gym"): charcoal 4-stud tiles, mottled, satin, no fleck.
	-- Spare ids (same files) if Studio 502s: colour 76429575457319, normal 104630182473204, roughness 97682801759752
	floor_tile   = { name = "GA_GymFloorTile",  base = Enum.Material.Rubber,     spt = 32, mean = {0.505, 0.505, 0.512},
		ids = {77820734606075, 121875528142703, 130113418703945}, color = Color3.fromRGB(100, 100, 106) },
	-- 7 Dec: the green stretching mat = turf; fixed colour (renders about 62,120,58), not old colour / mean
	turf         = { name = "GA_StretchTurf",   base = Enum.Material.Rubber,     spt = 4,  mean = {0.674, 0.674, 0.674},
		ids = {126302275428323, 122650167295784, 82520676802552}, color = Color3.fromRGB(64, 122, 58) }, -- colour id re-upload (first 87710864213431 502d)
	rubber_crumb = { name = "GA_RubberCrumb",   base = Enum.Material.Rubber,     spt = 8,  mean = {0.218, 0.218, 0.220},
		ids = {134487799296172, 91219846118848, 126271438667576} },
	oak_platform = { name = "GA_PlatformOak",   base = Enum.Material.WoodPlanks, spt = 6,  mean = {0.694, 0.673, 0.648},
		ids = {110178140972726, 84542457258142, 130371557750969} },
	pavers       = { name = "GA_FrontPavers",   base = Enum.Material.Pavement,   spt = 16, mean = {0.732, 0.733, 0.734},
		ids = {87583959911198, 90883242822710, 97716443340035} },
	sidewalk     = { name = "GA_Sidewalk",      base = Enum.Material.Concrete,   spt = 12, mean = {0.806, 0.799, 0.791},
		ids = {93360123082440, 117295419483118, 92172382608921} },
	asphalt      = { name = "GA_StreetAsphalt", base = Enum.Material.Asphalt,    spt = 16, mean = {0.351, 0.351, 0.354},
		ids = {92976894390503, 128949905350492, 101792821654954} },
}

local function variant(s)
	local v = MS:FindFirstChild(s.name)
	if not v then
		v = Instance.new("MaterialVariant")
		v.Name = s.name
	end
	v.BaseMaterial = s.base
	v.StudsPerTile = s.spt
	v.ColorMap = A .. s.ids[1]
	v.NormalMap = A .. s.ids[2]
	v.RoughnessMap = A .. s.ids[3]
	v.Parent = MS
	return v
end

local function give(p, s)
	if not p:IsA("BasePart") or p.Material ~= s.base then return 0 end
	if p:GetAttribute("OldVariant") == nil then
		p:SetAttribute("OldVariant", p.MaterialVariant)
		p:SetAttribute("OldColor", p.Color)
	end
	if s.color then
		p.Color = s.color
		p.MaterialVariant = s.name
		p:SetAttribute("GroundSet", s.name)
		return 1
	end
	local c = p:GetAttribute("OldColor")
	local r, g, b = c.R / s.mean[1], c.G / s.mean[2], c.B / s.mean[3]
	local k = math.min(1, 1 / math.max(r, g, b))
	p.Color = Color3.new(r * k, g * k, b * k)
	p.MaterialVariant = s.name
	p:SetAttribute("GroundSet", s.name)
	return 1
end

-- which parts get which set: {container path, part name, set}
local RULES = {
	{ "Gym.StarterGym.Shell", "Floor", "floor_tile" },
	{ "Gym.Entrance", "Floor", "floor_tile" },
	{ "Gym.Machines", "Base", "rubber_crumb", "Platform" }, -- lifting platform rubber sides
	{ "Gym.Machines", "Platform", "rubber_crumb" },      -- pull-up bar platform
	{ "Gym.StarterGym.Props.FloorMat", "Mat", "rubber_crumb" },
	{ "Gym.StarterGym.Props.FloorMat", "Edge", "rubber_crumb" },
	{ "Gym.StarterGym.Props.StretchingArea", "Mat", "turf", "StretchingArea" },
	{ "Gym.StarterGym.Props.StretchingArea", "Mat", "rubber_crumb", "YogaMat" },
	{ "Gym.StarterGym.Props.StretchingArea", "MatEdge", "rubber_crumb" },
	{ "Gym.Machines", "Wood", "oak_platform", "Platform" }, -- lifting platform oak centre
	{ "Town.GymFront", "Paving", "pavers" },
	{ "Town.GymFront", "EntryPad", "sidewalk" },
	{ "Town.Street", "Sidewalk", "sidewalk" },
	{ "Town.Street", "Curb", "sidewalk" },
	{ "Town.Street", "Asphalt", "asphalt" },
}

local function find(path)
	local o = workspace
	for part in string.gmatch(path, "[^%.]+") do
		o = o and o:FindFirstChild(part)
	end
	return o
end

local M = {}

function M.apply()
	local made = {}
	for key, s in pairs(SETS) do made[key] = variant(s) end
	local count = {}
	for _, r in ipairs(RULES) do
		local root = find(r[1])
		local n = 0
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if d.Name == r[2] and (r[4] == nil or (d.Parent and d.Parent.Name == r[4])) then n += give(d, SETS[r[3]]) end
			end
		end
		count[#count + 1] = r[1] .. "/" .. r[2] .. " -> " .. SETS[r[3]].name .. ": " .. n
	end
	return table.concat(count, "\n")
end

function M.undo()
	local n = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("GroundSet") then
			d.MaterialVariant = d:GetAttribute("OldVariant") or ""
			d.Color = d:GetAttribute("OldColor") or d.Color
			d:SetAttribute("GroundSet", nil)
			d:SetAttribute("OldVariant", nil)
			d:SetAttribute("OldColor", nil)
			n += 1
		end
	end
	return n
end

return M
