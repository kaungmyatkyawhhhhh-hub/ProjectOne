-- GauntletFX v3 install (run in Edit, in the hold, after the 2 glbs are imported/inserted into workspace as models named
-- NSGauntletFX_R / NSGauntletFX_L: Open Cloud Model upload of mesh/NSGauntletFX_<side>.glb, group 33151111, then
-- insert_asset). Flattens the import (pieces arrive as <Name>_Node.<Name>), styles every piece by name, and makes them the
-- templates ReplicatedStorage.GymAssets.NSGauntletFX_R / _L (old ones kept in ServerStorage.Backups).
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
-- palette = north-star's Polaris compass (vfx_v2/sheet/build_spec.json): gold main, ice, white Neon cores, candy red
local GOLD, ICE, WHITE, RED = Color3.fromHex("#FFC94D"), Color3.fromHex("#CFEFFF"), Color3.fromHex("#FFFFFF"), Color3.fromHex("#E0263A")
local COLOR = { NSGV_Core = WHITE, NSGV_CoreHalo = GOLD, NSGV_KnuckleSeam = WHITE, NSGV_WispA = ICE, NSGV_WispB = GOLD,
	NSGV_Flash = WHITE, NSGV_Streak = WHITE, NSGV_Shock = ICE, NSGV_Shock2 = GOLD, NSGV_Shard = RED, NSGV_Dust = GOLD }
local SHARD_OFFSET = 1.225 -- gate/pieces_R.json shard_offset (base 0.55 + length 1.35 / 2), template studs
local assets = RS:FindFirstChild("GymAssets")
local backups = SS:FindFirstChild("Backups") or Instance.new("Folder")
backups.Name = "Backups"; backups.Parent = SS
local out = {}
for _, side in ipairs({ "R", "L" }) do
	local src = workspace:FindFirstChild("NSGauntletFX_" .. side)
	if not src then table.insert(out, side .. ": missing import") continue end
	local model = Instance.new("Model")
	model.Name = "NSGauntletFX_" .. side
	local n = 0
	for _, d in ipairs(src:GetDescendants()) do
		if not d:IsA("BasePart") then continue end
		local name = string.gsub(d.Name, "_Node$", "")
		name = string.gsub(name, "%.%d+$", "")
		if not (string.sub(name, 1, 4) == "NSG_" or COLOR[name]) then continue end
		local p = d:Clone()
		p:ClearAllChildren()
		if name == "NSG_ShellBox" then name = "NSG_Shell" elseif name == "NSG_CuffBox" then name = "NSG_Cuff" end -- (box anchors)
		p.Name = name
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
		if string.sub(name, 1, 4) == "NSG_" then
			p.Transparency = 1 -- anchors: NSG_Ref / NSG_Shell / NSG_Cuff (box with the real piece's Size + centre)
		else
			p.Material, p.Color, p.Transparency = Enum.Material.Neon, COLOR[name], 0
			if name == "NSGV_Shard" then p:SetAttribute("Offset", SHARD_OFFSET) end
		end
		p.Parent = model
		n += 1
	end
	model:SetAttribute("Version", "v3 Blade Ball style (10 Dec)")
	local old = assets:FindFirstChild(model.Name)
	if old then old.Name = model.Name .. "_old"; old.Parent = backups end
	model.Parent = assets
	src:Destroy()
	table.insert(out, side .. ": " .. n .. " parts")
end
return table.concat(out, " | ")
