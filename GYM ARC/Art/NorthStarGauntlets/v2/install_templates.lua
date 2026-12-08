-- v2 install (run in Edit, in the hold): the imported v2 models (3D Importer, or insert_asset of the Open Cloud fallback
-- R 108974314319602 / L 131602705341899 (5.5k build)) sit in workspace as NSGauntletR_v2 / NSGauntletL_v2. Colour them by name, make
-- them the GearMeshes templates (old v1 templates kept in ServerStorage.GearBackup), no baked turn.
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local ENAMEL, GOLD, GLOW = Color3.fromHex("#F6EFE2"), Color3.fromHex("#E6B53C"), Color3.fromHex("#FFD36A")
local RUBY, EMERALD = Color3.fromHex("#D41920"), Color3.fromHex("#18A84A")
local CONE_TEX = "rbxassetid://100135965371477"
local function style(p: BasePart)
	local n = p.Name
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Reflectance = Enum.Material.SmoothPlastic, 0
	if n == "NSG_Ref" then p.Transparency = 1; p.Color = ENAMEL
	elseif n == "NSG_Seams" then p.Color, p.Material = GLOW, Enum.Material.Neon
	elseif n == "NSG_Ruby" then p.Color = RUBY
	elseif string.find(n, "^NSG_CuffGem") then p.Color = EMERALD
	elseif n == "NSG_Cuff" then p.Color = Color3.new(1, 1, 1); if p:IsA("MeshPart") and p.TextureID == "" then p.TextureID = CONE_TEX end -- 3D Importer keeps the glb's own stripe texture
	elseif n == "NSG_Star" or n == "NSG_PalmStrap" or n == "NSG_ThumbRing" or n == "NSG_WristRing" or string.find(n, "^NSG_Knuckle")
		or string.find(n, "^NSG_FingerRing") or string.find(n, "^NSG_TipRing") or n == "NSG_CuffNeck" or n == "NSG_CuffBand"
		or n == "NSG_CuffRim" or string.find(n, "^NSG_CuffMount") then
		p.Color, p.Reflectance = GOLD, 0.12
	else p.Color = ENAMEL end
end
local folder = RS:FindFirstChild("GearMeshes")
local backup = SS:FindFirstChild("GearBackup") or Instance.new("Folder")
backup.Name = "GearBackup"; backup.Parent = SS
local out = {}
for _, side in ipairs({ "R", "L" }) do
	local src = workspace:FindFirstChild("NSGauntlet" .. side .. "_v2")
	if not src then table.insert(out, side .. ": missing import") continue end
	local count = 0
	for _, d in ipairs(src:GetDescendants()) do
		if d:IsA("BasePart") then style(d); count += 1 end
	end
	local old = folder:FindFirstChild("NSGauntlet" .. side)
	if old then old.Name = "NSGauntlet" .. side .. "_v1"; old.Parent = backup end
	src.Name = "NSGauntlet" .. side
	src.Parent = folder
	table.insert(out, side .. ": " .. count .. " parts")
end
return table.concat(out, " | ")
