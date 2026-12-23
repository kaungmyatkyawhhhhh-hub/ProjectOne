-- v5 Christmas fists (from the sheet picture, baked surface). Run in Edit in a Studio turn, after mesh/NSGauntletR_v5.glb and
-- NSGauntletL_v5.glb came in with Studio's 3D Importer as workspace.NSGauntletR_v5 / NSGauntletL_v5 (it makes the
-- SurfaceAppearance from the baked maps). Replaces install_templates_v4.lua. Gear.luau needs no change: it finds the pieces by name.
-- Undo: the old templates wait in ServerStorage.GearBackup as NSGauntlet<side>_v2.
local folder, SS = game.ReplicatedStorage.GearMeshes, game:GetService("ServerStorage")
local NEED = { "NSG_Shell", "NSG_Cuff", "NSG_Ruby", "NSG_Ref" }
local out, ready = {}, {}
for _, side in { "R", "L" } do -- nothing moves unless both sides are complete
	local src, old = workspace:FindFirstChild("NSGauntlet" .. side .. "_v5"), folder:FindFirstChild("NSGauntlet" .. side)
	assert(src and old, side .. ": import or old template missing")
	for _, n in NEED do assert(src:FindFirstChild(n, true), side .. ": no " .. n) end
	for _, n in { "NSG_Shell", "NSG_Cuff" } do
		local sa = src:FindFirstChild(n, true):FindFirstChildOfClass("SurfaceAppearance")
		assert(sa and sa.ColorMap ~= "" and sa.NormalMap ~= "", side .. " " .. n .. ": no baked surface")
	end
	ready[side] = { src, old }
end
local backup = SS:FindFirstChild("GearBackup") or Instance.new("Folder")
backup.Name = "GearBackup"
backup.Parent = SS
for side, pair in ready do
	local src, old = pair[1], pair[2]
	for _, p in src:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material, p.Reflectance, p.Color = Enum.Material.SmoothPlastic, 0, Color3.new(1, 1, 1)
			if p.Name == "NSG_Ruby" then p.Material, p.Color = Enum.Material.Neon, Color3.fromHex("#8FD6FF") end
			if p.Name == "NSG_Ref" then p.Transparency = 1 end
		end
	end
	for k, v in old:GetAttributes() do src:SetAttribute(k, v) end
	old.Name = "NSGauntlet" .. side .. "_v2"
	old.Parent = backup
	src.Name = "NSGauntlet" .. side
	src.Parent = folder
	table.insert(out, side .. ": ok")
end
return table.concat(out, " | ")
