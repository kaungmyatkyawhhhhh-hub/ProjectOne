-- Run in Edit, in a Studio turn, AFTER PolarisLeviathan.glb is imported as workspace.PolarisLeviathan (18 k tris, MeshParts named as in build_info.json).
-- Keeps the old serpent in ServerStorage.GearBackup.NorthStarDragon_v5 (undo = swap the two back + DragonAura from Art/NorthStarDragon).
-- INFO = build_info.json pasted as a table { pieces = { {name=, arc=}, ... }, diam = }.
return function(INFO)
	local GA, SS = game.ReplicatedStorage.GymAssets, game.ServerStorage
	local src, old = workspace:FindFirstChild("PolarisLeviathan"), GA:FindFirstChild("NorthStarDragon")
	if not (src and old) then return "missing import or old model" end
	local arc = { Head = 0 }
	for _, p in INFO.pieces do arc[p.name] = p.arc end
	local m = Instance.new("Model"); m.Name = "NorthStarDragon"
	m:SetAttribute("Diam", INFO.diam); m:SetAttribute("HeadLen", 4.15); m:SetAttribute("NeckUp", true)
	local head = src:FindFirstChild("Head", true)
	local bulb = { [0] = Color3.fromRGB(150, 220, 255), Color3.fromRGB(255, 50, 45), Color3.fromRGB(255, 196, 80) }
	local n = 0
	for _, d in src:GetDescendants() do
		if d:IsA("MeshPart") then
			local owner = string.match(d.Name, "^(.+)_Glow$")
			local c = d:Clone(); c.Parent = m; n += 1
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
			if owner then
				c:SetAttribute("Owner", owner); c.Material = Enum.Material.Neon
				local k = tonumber(string.match(owner, "%d+"))
				c.Color = if owner == "Head" then Color3.fromRGB(140, 215, 255) elseif owner == "Tail" then Color3.fromRGB(255, 226, 150) else bulb[k % 3]
				if k then c:SetAttribute("Bulb", true) end
			else
				c:SetAttribute("Arc", arc[d.Name])
			end
		end
	end
	-- Joint = spine point relative to the piece's own centre. Centres come from joints.json (file space, nose +Y, back +Z); in the imported piece
	-- nose = +Z and back = +Y, so file (x, y, z) -> piece (-x, z, y). CHECK on one piece: Size must match the file box in that order.
	for name, c in INFO.centres do
		local p = m:FindFirstChild(name)
		if p and arc[name] then p:SetAttribute("Joint", Vector3.new(c[1], -c[3], -arc[name] - c[2])) end
	end
	local spark = old:FindFirstChild("Tail_Glow")
	if spark then local s = spark:Clone(); s.Name = "Spark_Star"; s:SetAttribute("Owner", nil); s.Transparency = 0; s.Parent = m end
	return m, n
end
