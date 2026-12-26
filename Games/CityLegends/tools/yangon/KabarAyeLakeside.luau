--[[
	KabarAyeLakeside (Studio, Edit; 30 Nov 2026, owner: "Myanmar Plaza area" made like real life): the lawn strip between
	Kabar Aye Pagoda Rd's west pavement and Inya Lake, from opposite Sedona past Myanmar Plaza (z 26900 - 27700).
	Real look (a visitor's 360 photo at the Lan Ni Lay bus stop, on Google Maps): a mown lawn planted with short fan palms
	(about 5 m) in rows roughly 10 m apart, pink-flowering shrubs, white planters; no round shade trees. The client kit's
	trees and props are kept off the lawn with KeepOut boxes `kabaraye_lake_<z>` (the pavement, its lamps and the bus stop
	stay); the palms are ServerStorage.StreetPropKit.FanPalm (Creator Store 14107526927, the shortest of its 4 palms,
	scaled 0.34 - 0.44 = 15 - 20 studs; since 26 Dec 2026 its trunk is 18 pieces, not 48).

	local K = require(ServerStorage.ClaudeTools.KabarAyeLakeside:Clone())
	K.build() -> report      K.undo()
]]
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local K = {}

function K.undo(): string
	local parks = workspace.Yangon1to1:FindFirstChild("Parks")
	local old = parks and parks:FindFirstChild("KabarAyeLakeside")
	if old then
		old:Destroy()
	end
	local n = 0
	for _, b in ReplicatedStorage.YgnKit.KeepOut:GetChildren() do
		if string.sub(b.Name, 1, 13) == "kabaraye_lake" then
			b:Destroy()
			n += 1
		end
	end
	return n .. " keep-out boxes removed"
end

function K.build(): string
	K.undo()
	local Y = workspace.Yangon1to1
	local kp = ServerStorage.StreetPropKit:FindFirstChild("FanPalm") :: Model
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	rp.IgnoreWater = false
	local rr = RaycastParams.new()
	rr.FilterType = Enum.RaycastFilterType.Include
	local rf = {}
	for _, c in Y.Roads:GetChildren() do
		if c.Name == "Collide" or string.sub(c.Name, 1, 10) == "CollideFix" then
			table.insert(rf, c)
		end
	end
	rr.FilterDescendantsInstances = rf
	local f = Instance.new("Folder")
	f.Name = "KabarAyeLakeside"
	local ko = ReplicatedStorage.YgnKit.KeepOut
	local rng = Random.new(301)
	local palms, shrubs, boxes = 0, 0, 0
	for z = 26900, 27700, 30 do
		-- the pavement's west edge (last road / pavement box going west) and the first water after it
		local lastRoad, water
		for x = 34800, 33600, -3 do
			local r = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -400, 0), rr)
			if r then
				lastRoad = x
			end
			if lastRoad and not r then
				local t = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -400, 0), rp)
				if t and t.Material == Enum.Material.Water then
					water = x
					break
				end
			end
		end
		if lastRoad and water and lastRoad - water > 24 then
			local x0, x1 = water + 6, lastRoad - 5
			local b = Instance.new("Part")
			b.Name = "kabaraye_lake_" .. z
			b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
			b.Transparency = 1
			b.Size = Vector3.new(x1 - x0, 400, 30)
			b.Position = Vector3.new((x0 + x1) / 2, 200, z)
			b.Parent = ko
			boxes += 1
			for k, fx in { 12, 32 } do
				local x = x1 - fx
				local zz = z + (if k == 2 then 15 else 0)
				if x > x0 + 4 then
					local t = workspace:Raycast(Vector3.new(x, 300, zz), Vector3.new(0, -400, 0), rp)
					if t and t.Material ~= Enum.Material.Water then
						local p = kp:Clone()
						p:ScaleTo(rng:NextNumber(0.34, 0.44))
						p:PivotTo(CFrame.new(x, t.Position.Y - 0.3, zz) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
						p.Parent = f
						palms += 1
					end
				end
			end
			local sx = x1 - 22
			local t = workspace:Raycast(Vector3.new(sx, 300, z + 7), Vector3.new(0, -400, 0), rp)
			if t and t.Material ~= Enum.Material.Water then
				-- (7 Dec: pink bougainvillea bushes = StreetPropKit.FloweringShrub, the cleaned Toolbox flower bush
				-- recoloured; plain Ball parts are only the fallback: they read as placeholders)
				local bushKit = ServerStorage:FindFirstChild("StreetPropKit")
				local bush = bushKit and bushKit:FindFirstChild("FloweringShrub") :: Model?
				for j = 0, 2 do
					local at = Vector3.new(sx + j * 3.4, t.Position.Y - 0.2, z + 7 + (j % 2) * 2)
					if bush then
						local b = bush:Clone()
						b:ScaleTo(rng:NextNumber(0.8, 1.1))
						b:PivotTo(CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
						b.Parent = f
					else
						local s = Instance.new("Part")
						s.Name = "FloweringShrub"
						s.Shape = Enum.PartType.Ball
						s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch = true, false, false, false
						s.Size = Vector3.new(4.2, 3.4, 4.2)
						s.Material = Enum.Material.Grass
						s.Color = if j == 1 then Color3.fromRGB(204, 60, 120) else Color3.fromRGB(60, 104, 50)
						s.Position = at + Vector3.new(0, 1.4, 0)
						s.Parent = f
					end
					shrubs += 1
				end
			end
		end
		task.wait()
	end
	f.Parent = Y.Parks
	return string.format("palms %d, shrubs %d, keep-out boxes %d", palms, shrubs, boxes)
end

return K
