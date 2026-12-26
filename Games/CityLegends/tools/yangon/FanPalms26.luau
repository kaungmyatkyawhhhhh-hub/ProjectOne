--[[
	FanPalms26 (Studio, Edit; 26 Dec 2026, owner: "less lag", "same look"): the 54 short fan palms by the lake at the start road
	(Parks.KabarAyeLakeside) and the 2 big ones on Parks.MPJunctionIsland had a trunk of 18 see-through bark pieces each, the 81
	flower shrubs had 6 separate flowers. Now one solid trunk mesh and one flower mesh each (tools/trees/fan_trunk.py): 1,357 pieces fewer.

	local F = loadstring(source)()
	F.go(trunkPack, flowerPack)     the two inserted models
	F.undo()                        this Studio session only
	Roblox: fan_trunk 84508890202919, colour 77624747123290, normal 140606165986134; shrub_flowers: see FLOWERS below
]]
local F = { old = {}, new = {} }
F.TRUNK, F.FLOWERS = 84508890202919, 139903571699481
F.COLOR, F.NORMAL, F.ROUGH = "rbxassetid://77624747123290", "rbxassetid://140606165986134", "rbxassetid://129339459957618"
-- fan_trunk.json: middle of each mesh over its foot, measured at palm scale 0.409 and shrub scale 1
F.TRUNK_MID, F.TRUNK_SIZE = Vector3.new(0.024, 7.09, 0.018), Vector3.new(2.88, 14.18, 2.68)
F.FLOWER_MID, F.FLOWER_SIZE = Vector3.new(0.132, 2.31, 0.2), Vector3.new(5.85, 1.61, 5.57)
local PALM = 0.4089641571

local function plain(p: MeshPart)
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.Material = Enum.Material.Plastic
	p.CollisionFidelity = Enum.CollisionFidelity.Box
end

function F.go(trunkPack: Instance, flowerPack: Instance)
	local t0, f0 = trunkPack:FindFirstChildWhichIsA("MeshPart", true), flowerPack:FindFirstChildWhichIsA("MeshPart", true)
	local trunk, flower = t0:Clone(), f0:Clone()
	trunk:ClearAllChildren()
	flower:ClearAllChildren()
	plain(trunk)
	plain(flower)
	trunk.Name, flower.Name = "Trunk", "Flowers"
	trunk.TextureID, trunk.Color = "", Color3.new(1, 1, 1)
	flower.Color = Color3.new(1, 1, 1)
	flower.CastShadow = false
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMap, sa.NormalMap, sa.RoughnessMap = F.COLOR, F.NORMAL, F.ROUGH
	sa.AlphaMode = Enum.AlphaMode.Overlay
	sa.Parent = trunk
	local n, out = { 0, 0 }, 0
	local P = workspace.Yangon1to1.Parks
	for _, par in { P.KabarAyeLakeside, P.MPJunctionIsland } do
		for _, m in par:GetChildren() do
			local pv = m:GetPivot()
			if m.Name == "FanPalm" and not m:GetAttribute("Trunk26") then
				local k = m:GetScale() / PALM
				local bark = {}
				for _, x in m:GetDescendants() do
					if x:IsA("MeshPart") and x.MeshId:find("14107422361") then table.insert(bark, x) end
				end
				if #bark > 5 then
					-- a crown leaf may sit in the same inner model: it stays, right under the palm
					for _, x in bark do table.insert(F.old, { x, x.Parent }) x.Parent = nil out += 1 end
					local t = trunk:Clone()
					t.Size = F.TRUNK_SIZE * k
					t.CFrame = pv * CFrame.new((F.TRUNK_MID + Vector3.new(0.15, -0.4, 0.06)) * k)
					t.Parent = m
					m:SetAttribute("Trunk26", true)
					table.insert(F.new, { t, m })
					n[1] += 1
				end
			elseif m.Name == "FloweringShrub" and not m:GetAttribute("Flowers26") then
				local k = m:GetScale()
				local old = {}
				for _, x in m:GetChildren() do if x.Name == "MeshPart" then table.insert(old, x) end end
				if #old == 6 then
					for _, x in old do table.insert(F.old, { x, m }) x.Parent = nil out += 1 end
					local f = flower:Clone()
					f.Size = F.FLOWER_SIZE * k
					f.CFrame = pv * CFrame.new(F.FLOWER_MID * k)
					f.Parent = m
					m:SetAttribute("Flowers26", true)
					table.insert(F.new, { f, m })
					n[2] += 1
				end
			end
		end
		task.wait()
	end
	return string.format("palms %d, shrubs %d, old pieces out %d, new in %d", n[1], n[2], out, #F.new)
end

function F.undo()
	for _, x in F.new do x[1]:Destroy() x[2]:SetAttribute("Trunk26", nil) x[2]:SetAttribute("Flowers26", nil) end
	for _, x in F.old do x[1].Parent = x[2] end
	F.old, F.new = {}, {}
end

return F
