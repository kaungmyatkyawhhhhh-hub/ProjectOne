--[[ GYM ARC real materials, every gym (7 Dec 2026). Run in Studio EDIT (command bar / MCP).
Study: `GYM ARC/2026-12-07 GYM ARC - Real materials study (every gym).md`. Maps: material_textures.py, ids.json.
Makes 6 MaterialVariants (GA_PaintedSteel, GA_BrushedMetal, GA_CastConcrete, GA_Vinyl, GA_EggshellPlaster, GA_Canvas)
and gives them (plus the existing GA_RubberCrumb / GA_PlatformOak) to the gyms' main surfaces by rule.
Each changed part keeps MP7_OldVariant / MP7_OldColor / MP7_OldMaterial / MP7_OldRefl for undo: MP7.undo().
Never touches: parts that already have a MaterialVariant, Brick, the Starter floor/mats (ground worker), plates,
characters, Xmas decor, Transparency >= 0.9. Colour: old colour / map mean (same average brightness); metals get no
colour map (flat paint / bare metal: the gloss and grain come from roughness + normal maps), so their colour stays. ]]

local MS = game:GetService("MaterialService")
local A = "rbxassetid://"
local MP7 = {}

local SETS = {
	PaintedSteel = { name = "GA_PaintedSteel", base = Enum.Material.Metal, spt = 4,
		r = 83359187574476, m = 95186364482620 }, -- GA_Lacquer's gloss maps (own hammered maps rejected 7 Dec)
	BrushedMetal = { name = "GA_BrushedMetal", base = Enum.Material.Metal, spt = 1, -- no normal: it read hairy on wide brass posts
		r = 136335274658189, m = 74727328601529 },
	CastConcrete = { name = "GA_CastConcrete", base = Enum.Material.Concrete, spt = 16, mean = {0.7397, 0.736, 0.7286},
		c = 72693000612710, n = 84330194491417, r = 93704187417997 },
	Vinyl = { name = "GA_Vinyl", base = Enum.Material.Leather, spt = 2, mean = {0.7998, 0.7998, 0.7998},
		c = 93895117052655, n = 86870731401164, r = 98464894151295 },
	Plaster = { name = "GA_EggshellPlaster", base = Enum.Material.Plaster, spt = 16, mean = {0.86, 0.86, 0.86},
		c = 102368814083444, n = 87377261540124, r = 73395595477595 },
	Canvas = { name = "GA_Canvas", base = Enum.Material.Fabric, spt = 4, mean = {0.8275, 0.8192, 0.8027},
		c = 109556165915240, n = 135922119122939, r = 138058090954419 },
	-- existing (ground worker), reused
	RubberCrumb = { name = "GA_RubberCrumb", base = Enum.Material.Rubber, existing = true, mean = {0.218, 0.218, 0.220} },
	PlatformOak = { name = "GA_PlatformOak", base = Enum.Material.WoodPlanks, existing = true, mean = {0.694, 0.673, 0.648} },
}

function MP7.variants()
	for _, s in pairs(SETS) do
		if not s.existing then
			local v = MS:FindFirstChild(s.name) or Instance.new("MaterialVariant")
			v.Name = s.name
			v.BaseMaterial = s.base
			v.StudsPerTile = s.spt
			v.ColorMap = s.c and (A .. s.c) or ""
			v.NormalMap = s.n and (A .. s.n) or ""
			v.RoughnessMap = A .. s.r
			v.MetalnessMap = s.m and (A .. s.m) or ""
			v.Parent = MS
		end
	end
end

local function roots()
	local T = workspace.Town
	return {
		Starter = workspace.Gym.StarterGym, Entrance = workspace.Gym.Entrance, Machines = workspace.Gym.Machines,
		Pro = workspace.ProGym, Powerlifting = workspace.PowerliftingGym, Court = T.SportsCourt, Beach = T.BeachGym,
		GoldenEra = T.GoldenEraGym, GemMine = T.GemMineGym, VIP = T.VipGym, Members = T.MembersGym,
		PumpShop = T.PumpShop, GymFront = T.GymFront, GymRoofs = T.GymRoofs,
	}
end

local function skipped(p)
	local a = p
	while a and a ~= workspace do
		local n = a.Name
		if n == "Xmas" or n:find("Plate") or a:FindFirstChildOfClass("Humanoid") then return true end
		a = a.Parent
	end
	return false
end

local function has(name, list)
	for _, w in ipairs(list) do
		if name:find(w) then return true end
	end
	return false
end

local BRIGHT_METAL = { "Inlay", "Sill", "Kick", "Solar", "Skylight", "DoormatEdge", "Rim" }
local PAVING = { "Paving", "Walk", "Forecourt", "Sidewalk", "Passage", "EntryPad", "Court" }
local CANVAS = { "Sail", "Canvas", "Awning", "Banner", "Canopy", "Valance" }
local BEACH_MATS = { Mat = true, CaliMat = true, FreeWeightMat = true }
local OAK_FLOORS = { Floor = true, Tread = true, LandingTop = true }

local FLOORISH = { "Floor", "Deck", "Platform", "Ground", "Tread", "Walk" }

local function steel(p)
	local c = p.Color
	if has(p.Name, BRIGHT_METAL) or math.max(c.R, c.G, c.B) > 0.5 then return "BrushedMetal" end
	return "PaintedSteel"
end

-- returns set key and optional new material for part p in gym g
local function pick(p, g)
	local m, n = p.Material, p.Name
	-- 5 Dec MaterialPass turned Metal into SmoothPlastic + Reflectance (MP_Mat = "Metal"); Reflectance shows as
	-- black-white-black stripes (owner, 6 Dec). Put them back on Metal with PBR gloss. Floors stay (SkateClient sounds).
	if m == Enum.Material.SmoothPlastic and p:GetAttribute("MP_Mat") == "Metal" then
		if has(n, FLOORISH) then return nil end
		return steel(p), Enum.Material.Metal
	end
	if m == Enum.Material.Metal then
		return steel(p)
	elseif m == Enum.Material.Concrete then
		if has(n, PAVING) then return nil end
		return "CastConcrete"
	elseif m == Enum.Material.Leather then
		return "Vinyl"
	elseif m == Enum.Material.Plaster then
		return "Plaster"
	elseif m == Enum.Material.Fabric then
		if has(n, CANVAS) then return "Canvas" end
	elseif m == Enum.Material.Rubber then
		if g ~= "Starter" and g ~= "Machines" and n:find("Mat") then return "RubberCrumb" end
	elseif m == Enum.Material.Asphalt then
		if (g == "Beach" and BEACH_MATS[n]) or (g == "Powerlifting" and n == "Floor") then
			return "RubberCrumb", Enum.Material.Rubber
		end
	elseif m == Enum.Material.WoodPlanks then
		if g == "GoldenEra" and OAK_FLOORS[n] then return "PlatformOak" end
	end
	return nil
end

local function divided(c, mean)
	local r, g, b = c.R / mean[1], c.G / mean[2], c.B / mean[3]
	local k = math.max(r, g, b, 1)
	return Color3.new(r / k, g / k, b / k)
end

function MP7.apply(dry, only)
	local count, perSet, perGym = 0, {}, {}
	for gname, root in pairs(roots()) do
		if not only or only[gname] then
			for i, p in ipairs(root:GetDescendants()) do
				if p:IsA("BasePart") and p.MaterialVariant == "" and p.Transparency < 0.9 and not skipped(p) then
					local key, newMat = pick(p, gname)
					if key then
						local s = SETS[key]
						count += 1
						perSet[key] = (perSet[key] or 0) + 1
						perGym[gname] = (perGym[gname] or 0) + 1
						if not dry then
							if p:GetAttribute("MP7_OldMaterial") == nil then
								p:SetAttribute("MP7_OldVariant", p.MaterialVariant)
								p:SetAttribute("MP7_OldColor", p.Color)
								p:SetAttribute("MP7_OldMaterial", p.Material.Name)
								p:SetAttribute("MP7_OldRefl", p.Reflectance)
							end
							if newMat then p.Material = newMat end
							if s.mean then p.Color = divided(p:GetAttribute("MP7_OldColor"), s.mean) end
							p.Reflectance = 0
							p.MaterialVariant = s.name
							p:SetAttribute("MP7_Set", s.name)
						end
					end
				end
				if i % 2000 == 0 then task.wait() end
			end
		end
	end
	return count, perSet, perGym
end

function MP7.undo()
	local n = 0
	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("BasePart") and p:GetAttribute("MP7_OldMaterial") ~= nil then
			p.Material = Enum.Material[p:GetAttribute("MP7_OldMaterial")]
			p.MaterialVariant = p:GetAttribute("MP7_OldVariant") or ""
			p.Color = p:GetAttribute("MP7_OldColor")
			p.Reflectance = p:GetAttribute("MP7_OldRefl") or 0
			for _, a in ipairs({ "MP7_OldVariant", "MP7_OldColor", "MP7_OldMaterial", "MP7_OldRefl", "MP7_Set" }) do
				p:SetAttribute(a, nil)
			end
			n += 1
		end
	end
	return n
end

return MP7
