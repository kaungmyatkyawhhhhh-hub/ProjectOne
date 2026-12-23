-- v4 Christmas fists. Run in Edit in a Studio turn, after the glbs are imported as workspace.NSGauntletR_v4 / NSGauntletL_v4.
-- Old templates go to ServerStorage.GearBackup as NSGauntlet<side>_v2 (undo = swap back). Check the turn against v2 before saving.
local folder, SS = game.ReplicatedStorage.GearMeshes, game:GetService("ServerStorage")
local C = Color3.fromHex
local RED, GOLD, FUR, FIR, GLOW, BERRY = C("#B3121F"), C("#F0B43A"), C("#F4F7FB"), C("#0F5A36"), C("#8FD6FF"), C("#D41920")
local GOLDS = { NSG_Star = true, NSG_BackPlate = true, NSG_PalmStrap = true, NSG_ThumbRing = true, NSG_WristRing = true, NSG_CuffNeck = true, NSG_CuffBand = true, NSG_CuffBand2 = true }
local function style(p: BasePart)
	local n = p.Name
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Reflectance, p.Color = Enum.Material.SmoothPlastic, 0, RED
	if n == "NSG_Ref" then p.Transparency = 1
	elseif n == "NSG_Ruby" then p.Color, p.Material = GLOW, Enum.Material.Neon
	elseif n == "NSG_Cuff" or n == "NSG_CuffRim" then p.Color = FUR
	elseif n == "NSG_BackInlay" or string.find(n, "^NSG_CuffMount") then p.Color = FIR
	elseif string.find(n, "^NSG_CuffGem") then p.Color = BERRY
	elseif GOLDS[n] or string.find(n, "^NSG_Knuckle") or string.find(n, "^NSG_FingerRing") or string.find(n, "^NSG_TipRing") or string.find(n, "Rv$") then p.Color, p.Reflectance = GOLD, 0.12 end
end
local backup = SS:FindFirstChild("GearBackup") or Instance.new("Folder")
backup.Name = "GearBackup"; backup.Parent = SS
local out = {}
for _, side in { "R", "L" } do
	local src, old = workspace:FindFirstChild("NSGauntlet" .. side .. "_v4"), folder:FindFirstChild("NSGauntlet" .. side)
	if not (src and old) then table.insert(out, side .. ": missing") continue end
	for _, d in src:GetDescendants() do if d:IsA("BasePart") then style(d) end end
	for k, v in old:GetAttributes() do src:SetAttribute(k, v) end
	old.Name = "NSGauntlet" .. side .. "_v2"; old.Parent = backup
	src.Name = "NSGauntlet" .. side; src.Parent = folder
	table.insert(out, side .. ": ok")
end
return table.concat(out, " | ")
