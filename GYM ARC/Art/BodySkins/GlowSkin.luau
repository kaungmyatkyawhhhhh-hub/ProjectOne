-- GlowSkin (23 Dec, vfx-lead): Inferno, Frostbite, Black Marble as ONE seamless glowing material on every body part
-- (MaterialService GA_<skin>, 2.4 studs a tile). A material, not a SurfaceAppearance: classic Shirt / Pants stay on top of it, so the
-- body keeps its clothes, and it needs no UVs (the limb UVs are stretched strips). Looks only: perks and prices untouched.
-- Switch: Config.Body.GlowSkins (false = the old skins, unchanged). Studio Play can preview with workspace "TestGlowSkins" = true.
local MaterialService = game:GetService("MaterialService")
local RunService = game:GetService("RunService")
local Body = require(script.Parent.Parent.Config.Body)

local GlowSkin = {}
GlowSkin.Variant = { Alter_Inferno = "GA_Inferno", Alter_Frostbite = "GA_Frostbite", Alter_BlackMarble = "GA_BlackMarble" }
local PARTS = { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand",
	"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }
local WHITE = Color3.new(1, 1, 1)

-- the material name for a worn skin ("Alter_<id>"), nil = not one of these / switched off / material missing
function GlowSkin.For(worn: any): string?
	if Body.GlowSkins ~= true and not (RunService:IsStudio() and workspace:GetAttribute("TestGlowSkins") == true) then return nil end
	local name = type(worn) == "string" and GlowSkin.Variant[worn] or nil
	return if name and MaterialService:FindFirstChild(name, true) then name else nil
end

-- puts the skin on. Parts under the flat shorts (their "ShortsFlat" surface) keep their shorts colour.
function GlowSkin.Dress(character: Model, name: string)
	for _, partName in ipairs(PARTS) do
		local part = character:FindFirstChild(partName)
		if not (part and part:IsA("BasePart")) or part:FindFirstChild("ShortsFlat") then continue end
		for _, child in ipairs(part:GetChildren()) do if child:IsA("SurfaceAppearance") then child:Destroy() end end
		if part:GetAttribute("GlowOwn") == nil then part:SetAttribute("GlowOwn", part.Color) end
		part.Color = WHITE -- (the material's own colours, not tinted by the skin tone)
		part.Material = Enum.Material.SmoothPlastic
		part.MaterialVariant = name
	end
end

-- takes it off: every part gets its own colour and the matte skin back
function GlowSkin.Undress(character: Model)
	for _, partName in ipairs(PARTS) do
		local part = character:FindFirstChild(partName)
		local own = part and part:GetAttribute("GlowOwn")
		if typeof(own) == "Color3" and part:IsA("BasePart") then
			part.Color = own
			part.MaterialVariant = "GA_SkinMatte"
			part:SetAttribute("GlowOwn", nil)
		end
	end
end

return GlowSkin
