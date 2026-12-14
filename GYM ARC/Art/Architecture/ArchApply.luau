-- GYM ARC architecture textures (15 Dec 2026). Run in Edit. MODE = "APPLY" or "UNDO".
-- Creates the 7 MaterialVariants from ids.json, then assigns them to the facility's architecture parts.
-- Each changed part stores OldVariant / OldColor / OldMaterial for undo. Colour = target / map mean (keeps brightness).
local MODE = "APPLY"
assert(game.PlaceId == 80031260599632)
local MS = game:GetService("MaterialService")
local SETS = {
	GA_ArchConcrete  = {Enum.Material.Concrete, 12,  0.746, 94898874814211, 81998804094767, 106931580560918},
	GA_StandingSeam  = {Enum.Material.Metal,    8,   0.782, 112661465848902, 139332418682887, 106786208459016, 127880240774355},
	GA_CharcoalStone = {Enum.Material.Slate,    8,   0.717, 88085255848689, 128509769746124, 128057432315316},
	GA_RoofMembrane  = {Enum.Material.Slate,    12,  0.751, 114683511933049, 118870948832586, 111035241189093},
	GA_DarkBrick     = {Enum.Material.Brick,    7.2, 0.622, 106759012264386, 113782236196642, 132433600146294},
	GA_AcousticPerf  = {Enum.Material.Metal,    1.2, 0.732, 116366598971282, 118133558135243, 108104770974458, 132601151831548},
	GA_Walnut        = {Enum.Material.Wood,     4,   0.576, 90419132229529, 99243610255238, 137586790969806},
}
local function id(n) return "rbxassetid://" .. n end
for name, s in pairs(SETS) do
	local v = MS:FindFirstChild(name) or Instance.new("MaterialVariant")
	v.Name = name; v.BaseMaterial = s[1]; v.StudsPerTile = s[2]
	v.ColorMap = id(s[4]); v.NormalMap = id(s[5]); v.RoughnessMap = id(s[6])
	if s[7] then v.MetalnessMap = id(s[7]) end
	v.Parent = MS
end

local F = workspace.Gym.Facility
local rules = {} -- {root, predicate(part) -> variant name or nil}
local function nameIs(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
local CONCRETE = nameIs("Pilaster", "Parapet", "ParapetStep", "Wainscot", "GraphicBand", "Pad")
local SEAM = nameIs("Cladding", "WestCladding", "RearCladding", "RearCentreCladding", "SetbackCladding", "RightRearCladding", "EastCladding", "EastFrontCladding", "Fascia", "AbovePortal", "UpperBand")
local STONE = nameIs("Pier", "PierBase", "JambW", "JambE", "Lintel", "Plinth", "Base", "PilasterBase", "WestPlinth", "RearPlinth", "RightRearPlinth", "EastFrontPlinth", "StoneCladding", "PortalInfill")
local function pick(p)
	local n = p.Name
	if n == "Membrane" then return "GA_RoofMembrane" end
	if n == "AcousticPanel" or n == "UpperAcoustic" then return "GA_AcousticPerf" end
	if SEAM[n] then return "GA_StandingSeam" end
	if STONE[n] then return "GA_CharcoalStone" end
	if CONCRETE[n] then return "GA_ArchConcrete" end
	return nil
end
local targets = {}
for _, p in ipairs(workspace.Town.VipGym.Shell:GetDescendants()) do
	if p:IsA("BasePart") and p.Name == "StoneCladding" then targets[p] = "GA_CharcoalStone" end
end
for _, root in ipairs({F.Facade, F.Roof, F.Exterior, F.PublicWalls}) do
	for _, p in ipairs(root:GetDescendants()) do
		if p:IsA("BasePart") then local v = pick(p) if v then targets[p] = v end end
	end
end
for _, n in ipairs({"LeftWall", "BackLeftWall", "RightReturn"}) do local p = F.ExteriorWalls:FindFirstChild(n) if p then targets[p] = "GA_ArchConcrete" end end
for _, p in ipairs(workspace.Gym.StarterGym.BackHall.Walls:GetChildren()) do
	if p:IsA("BasePart") and p.Material == Enum.Material.Brick then targets[p] = "GA_DarkBrick" end
end
targets[workspace.Town.MembersGym.Shell.RearWall.Brick] = "GA_DarkBrick"
for _, p in ipairs(workspace.Town.VipGym.Shell:GetDescendants()) do
	if p:IsA("BasePart") and p.Material == Enum.Material.Wood then targets[p] = "GA_Walnut" end
end

local n = 0
if MODE == "APPLY" then
	for p, v in pairs(targets) do
		-- keep the oldest undo values (parts from the 15 Dec v3908 pass already carry OldVariant)
		if p:GetAttribute("OldVariant") == nil then
			p:SetAttribute("OldVariant", p.MaterialVariant); p:SetAttribute("OldColor", p.Color); p:SetAttribute("OldMaterial", p.Material.Name)
		end
		if not SETS[p.MaterialVariant] then
			local c = p.Color; local m = SETS[v][3]
			p.Material = SETS[v][1]; p.MaterialVariant = v
			p.Color = Color3.new(math.min(c.R / m, 1), math.min(c.G / m, 1), math.min(c.B / m, 1))
			n += 1
		end
	end
else
	for _, p in ipairs(workspace:GetDescendants()) do
		if p:IsA("BasePart") and p:GetAttribute("OldVariant") ~= nil and SETS[p.MaterialVariant] then
			p.MaterialVariant = p:GetAttribute("OldVariant"); p.Color = p:GetAttribute("OldColor"); if p:GetAttribute("OldMaterial") then p.Material = Enum.Material[p:GetAttribute("OldMaterial")] end
			p:SetAttribute("OldVariant", nil); p:SetAttribute("OldColor", nil); p:SetAttribute("OldMaterial", nil)
			n += 1
		end
	end
end
return MODE .. " " .. n
