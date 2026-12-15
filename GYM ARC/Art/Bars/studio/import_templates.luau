-- One-time (Edit): turn the 6 inserted bar models (ReplicatedStorage.GymAssets._BarImport.T1..T6, from insert_asset) into
-- clean templates ReplicatedStorage.GymAssets.BarMeshes.T1..T6: MeshParts only, pivot = bar centre, attribute Out,
-- colours + SurfaceAppearance from colors.json (Art/Bars/mesh/colors.json -> studio/colors.luau).
local RS = game:GetService("ReplicatedStorage")
local COLORS = __COLORS__
local IMG = {
	knurl_n = "rbxassetid://83554492976248", knurl_r = "rbxassetid://115159608775375", groove_n = "rbxassetid://136745317026781",
	hammer_n = "rbxassetid://110058957803281", brushed_r = "rbxassetid://113840682352962", white = "rbxassetid://117005521889845",
}
local assets = RS.GymAssets
local src = assets:FindFirstChild("_BarImport")
local dst = assets:FindFirstChild("BarMeshes") or Instance.new("Folder")
dst.Name = "BarMeshes"
dst.Parent = assets
local report = {}
for t = 1, 6 do
	local imp = src:FindFirstChild("T" .. t)
	local old = dst:FindFirstChild("T" .. t)
	if old then old:Destroy() end
	local m = Instance.new("Model")
	m.Name = "T" .. t
	local shaftPos, sleeveX, rotOk, n = nil, nil, true, 0
	local shaftPart
	for _, d in ipairs(imp:GetDescendants()) do if d:IsA("MeshPart") and d.Name:match("_Shaft$") then shaftPart = d end end
	local base = shaftPart.CFrame
	for _, d in ipairs(imp:GetDescendants()) do
		if d:IsA("MeshPart") then
			local piece = d.Name:match("^T%d_(.+)$") or d.Name
			local c = d:Clone()
			for _, ch in ipairs(c:GetChildren()) do ch:Destroy() end
			c.Name = piece
			c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery, c.CastShadow, c.Massless = true, false, false, false, false, true
			local spec = COLORS["T" .. t][piece]
			if spec then
				local col = Color3.fromHex(spec[1])
				c.Color = col
				if spec[2] > 0.5 then
					c.Material = Enum.Material.SmoothPlastic
					local sa = Instance.new("SurfaceAppearance")
					sa.ColorMap = IMG.white
					sa.MetalnessMap = IMG.white
					sa.RoughnessMap = if piece == "ShaftKnurl" then IMG.knurl_r else IMG.brushed_r
					if piece == "ShaftKnurl" then sa.NormalMap = IMG.knurl_n
					elseif piece == "Sleeve" then sa.NormalMap = IMG.groove_n
					elseif piece == "Collar" and t == 3 then sa.NormalMap = IMG.hammer_n end
					sa.Color = col
					sa.Parent = c
				else
					c.Material = Enum.Material.SmoothPlastic
					c.Reflectance = 0
				end
			end
			c.CFrame = base:ToObjectSpace(d.CFrame)
			local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = c.CFrame:GetComponents()
			if math.abs(r00 - 1) > 1e-3 or math.abs(r11 - 1) > 1e-3 or math.abs(r22 - 1) > 1e-3 then rotOk = false end
			if piece == "Shaft" then shaftPos = c.Position end
			if piece == "Sleeve" then sleeveX = c.Position end
			c.Parent = m
			n += 1
		end
	end
	m.WorldPivot = CFrame.new(shaftPos)
	local out = if (sleeveX - shaftPos).X >= 0 then 1 else -1
	m:SetAttribute("Out", out)
	local function along(name) local p = m:FindFirstChild(name) return out * (p.Position.X - shaftPos.X), p.Size.X end
	local cx, cw = along("Collar")
	local sx, sw = along("Sleeve")
	local kx = along("Clip")
	m:SetAttribute("CollarIn", cx - cw / 2)
	m:SetAttribute("SleeveX0", sx - sw / 2)
	m:SetAttribute("SleeveX1", sx + sw / 2)
	m:SetAttribute("ClipX", kx)
	m.Parent = dst
	table.insert(report, string.format("T%d: %d pieces, out %d, rot %s, collarIn %.3f sleeve %.3f-%.3f clip %.3f, shaft size %s, sleeve dy %.3f dz %.3f", t, n, out, tostring(rotOk),
		cx - cw / 2, sx - sw / 2, sx + sw / 2, kx, tostring(m.Shaft.Size), (sleeveX - shaftPos).Y, (sleeveX - shaftPos).Z))
end
return table.concat(report, "\n")
