--!nocheck
--[[ FireCars36: the two fire cars as the game wants them (ReplicatedStorage.CarModels.<id> and <id>@doors). Written by make.py from
importer_template.luau and the models' own part lists. NEVER RUN IN STUDIO YET.
Upload pumper.glb and rescue.glb as Models and the 12 pictures of tex/, fill GLB and IDS. In Studio (Edit), M = loadstring(<this file>)():
	print(M.look())    -- what misses
	print(M.build())   -- builds the cars whose model and pictures are there
	print(M.check())   -- must say FINE
	print(M.show())    -- both cars at 0, 500, 0, doors shut and doors open, to look at; M.hide() takes them away
	print(M.undo())    -- all out again (the job gives the red van as before)
	print(M.done())    -- when the look is right ]]
local M = {}
local GLB = { fire_pumper = 107837278446842, fire_rescue = 103712673816603 } -- pumper.glb, rescue.glb
local IDS = { -- tex/<set>_<picture>.png
	pumper = { color = 124547867689162, normal = 77489167903693, rough = 139396119562779, metal = 131138503554447 },
	rescue = { color = 135015478721902, normal = 100848694276668, rough = 112349156706109, metal = 107047566695185 },
	kit = { color = 72550122208709, normal = 102464804882851, rough = 97808777443847, metal = 83302910148761 }, -- (both cars)
}
M.GLB, M.IDS = GLB, IDS
-- Roblox may turn a glb half round when it makes the model. build() measures that on the model itself; M.turn = 0 or 180 says it by hand
M.turn = nil
local V, C = Vector3.new, Color3.fromRGB
local OPEN = 62 -- degrees a door opens
-- name, folder, picture set, middle, size. Metres, nose to -Z, ground at 0, between the axles; Hinge places per door
local CARS = {
	fire_pumper = {
		parts = {
			{ "Body_Cab", "", "pumper", { 0, 1.2482, -1.5243 }, { 1.8452, 1.8365, 2.7087 } },
			{ "Body_Box", "", "pumper", { 0, 1.385, 1.66 }, { 2.024, 1.93, 3.48 } },
			{ "Body_Gear", "", "kit", { 0, 1.4776, 0.3816 }, { 2.034, 2.7152, 6.3809 } },
			{ "Interior_Cabin", "", "kit", { 0, 1.435, -1.4111 }, { 1.64, 1.32, 2.4222 } },
			{ "SteeringWheel_t42", "", "kit", { -0.42, 1.36, -1.9 }, { 0.439, 0.3336, 0.3033 } },
			{ "Glass_Front", "", "glass", { 0, 1.715, -2.4424 }, { 1.652, 0.59, 0.4189 } },
			{ "Ladder_Roof", "", "kit", { -0.58, 2.42, 1.43 }, { 0.4273, 0.063, 2.89 } },
			{ "HoseReel", "", "kit", { 0.28, 1.1597, 3.13 }, { 0.57, 0.5106, 0.45 } },
			{ "Beacon_BarL", "", "kit", { -0.4092, 2.27, -1.93 }, { 0.4154, 0.11, 0.24 } },
			{ "Beacon_BarR", "", "kit", { 0.4092, 2.27, -1.93 }, { 0.4154, 0.11, 0.24 } },
			{ "Beacon_RearL", "", "kit", { -0.9, 2.405, 3.28 }, { 0.11, 0.11, 0.11 } },
			{ "Beacon_RearR", "", "kit", { 0.84, 2.365, 2.86 }, { 0.11, 0.11, 0.11 } },
			{ "LampFx_HeadGlassL", "", "lamp", { -0.668, 0.79, -2.6947 }, { 0.4071, 0.26, 0.1381 } },
			{ "LampFx_HeadGlassR", "", "lamp", { 0.668, 0.79, -2.6947 }, { 0.4071, 0.26, 0.1381 } },
			{ "LampFx_HeadCoreL", "", "lamp", { -0.6012, 0.79, -2.6951 }, { 0.2174, 0.1072, 0.0263 } },
			{ "LampFx_TurnFL", "", "amber", { -0.7814, 0.79, -2.6512 }, { 0.0788, 0.24, 0.0566 } },
			{ "LampFx_TailL", "", "lensr", { -0.866, 0.665, 3.471 }, { 0.128, 0.09, 0 } },
			{ "LampFx_TurnRL", "", "amber", { -0.7535, 0.665, 3.471 }, { 0.081, 0.09, 0 } },
			{ "LampFx_RevL", "", "lamp", { -0.669, 0.665, 3.471 }, { 0.078, 0.09, 0 } },
			{ "LampFx_HeadCoreR", "", "lamp", { 0.6012, 0.79, -2.6951 }, { 0.2174, 0.1072, 0.0263 } },
			{ "LampFx_TurnFR", "", "amber", { 0.7814, 0.79, -2.6512 }, { 0.0788, 0.24, 0.0566 } },
			{ "LampFx_TailR", "", "lensr", { 0.866, 0.665, 3.471 }, { 0.128, 0.09, 0 } },
			{ "LampFx_TurnRR", "", "amber", { 0.7535, 0.665, 3.471 }, { 0.081, 0.09, 0 } },
			{ "LampFx_RevR", "", "lamp", { 0.669, 0.665, 3.471 }, { 0.078, 0.09, 0 } },
			{ "FL", "Wheels", "kit", { -0.72, 0.37, -1.68 }, { 0.195, 0.7359, 0.74 } },
			{ "FR", "Wheels", "kit", { 0.72, 0.37, -1.68 }, { 0.195, 0.7359, 0.74 } },
			{ "RL", "Wheels", "kit", { -0.6875, 0.37, 1.68 }, { 0.42, 0.7359, 0.74 } },
			{ "RR", "Wheels", "kit", { 0.6875, 0.37, 1.68 }, { 0.42, 0.7359, 0.74 } },
			{ "DoorL_Body", "Door_L", "pumper", { -0.9524, 1.33, -1.9115 }, { 0.3905, 1.34, 1.2629 } },
			{ "Glass_DoorL", "Door_L", "glass", { -0.8347, 1.5961, -1.8623 }, { 0.0847, 0.6878, 0.9645 } },
			{ "DoorR_Body", "Door_R", "pumper", { 0.9524, 1.33, -1.9115 }, { 0.3905, 1.34, 1.2629 } },
			{ "Glass_DoorR", "Door_R", "glass", { 0.8347, 1.5961, -1.8623 }, { 0.0847, 0.6878, 0.9645 } },
			{ "DoorL2_Body", "Door_L2", "pumper", { -0.8361, 1.33, -0.7525 }, { 0.1578, 1.34, 0.985 } },
			{ "Glass_DoorL2", "Door_L2", "glass", { -0.8314, 1.67, -0.76 }, { 0.078, 0.54, 0.78 } },
			{ "DoorR2_Body", "Door_R2", "pumper", { 0.8361, 1.33, -0.7525 }, { 0.1578, 1.34, 0.985 } },
			{ "Glass_DoorR2", "Door_R2", "glass", { 0.8314, 1.67, -0.76 }, { 0.078, 0.54, 0.78 } },
		},
		hinges = { Door_L = { -0.89, 1.33, -2.435 }, Door_R = { 0.89, 1.33, -2.435 }, Door_L2 = { -0.89, 1.33, -1.245 }, Door_R2 = { 0.89, 1.33, -1.245 } },
	},
	fire_rescue = {
		parts = {
			{ "Body_Cab", "", "rescue", { 0, 1.084, -0.725 }, { 1.882, 1.408, 3.49 } },
			{ "Body_Bed", "", "rescue", { 0, 1.0735, 1.9052 }, { 1.882, 1.227, 1.7405 } },
			{ "Body_Gear", "", "kit", { 0, 1.2156, 0.242 }, { 2.03, 2.0711, 5.414 } },
			{ "Interior_Cabin", "", "kit", { 0, 1.1015, -0.16 }, { 1.68, 1.253, 2.22 } },
			{ "SteeringWheel_t25", "", "kit", { -0.38, 1.02, -0.739 }, { 0.409, 0.3716, 0.2258 } },
			{ "Glass_Front", "", "glass", { 0, 1.438, -1.0011 }, { 1.6082, 0.534, 0.7019 } },
			{ "Glass_Rear", "", "glass", { 0, 1.4414, 0.9081 }, { 1.4017, 0.4732, 0.1598 } },
			{ "Ladder_Roof", "", "kit", { 0.3, 1.89, 1.35 }, { 0.4273, 0.154, 2.7721 } },
			{ "HoseReel", "", "kit", { 0.42, 0.9372, 2.2915 }, { 0.5136, 0.4956, 0.423 } },
			{ "Beacon_BarL", "", "kit", { -0.3828, 1.92, -0.28 }, { 0.3886, 0.11, 0.24 } },
			{ "Beacon_BarR", "", "kit", { 0.3828, 1.92, -0.28 }, { 0.3886, 0.11, 0.24 } },
			{ "Beacon_RearL", "", "kit", { -0.66, 1.742, 1.82 }, { 0.1, 0.1, 0.1 } },
			{ "Beacon_RearR", "", "kit", { 0.66, 1.742, 1.82 }, { 0.1, 0.1, 0.1 } },
			{ "LampFx_HeadGlassL", "", "lamp", { -0.6923, 0.845, -2.2759 }, { 0.4301, 0.21, 0.3139 } },
			{ "LampFx_HeadGlassR", "", "lamp", { 0.6923, 0.845, -2.2759 }, { 0.4301, 0.21, 0.3139 } },
			{ "LampFx_HeadCoreL", "", "lamp", { -0.6326, 0.845, -2.3274 }, { 0.2267, 0.1072, 0.0958 } },
			{ "LampFx_TurnFL", "", "amber", { -0.8217, 0.845, -2.1916 }, { 0.0791, 0.19, 0.1279 } },
			{ "LampFx_TailL", "", "lensr", { -0.855, 1.05, 2.818 }, { 0.1, 0.084, 0 } },
			{ "LampFx_TurnRL", "", "amber", { -0.855, 0.95, 2.818 }, { 0.1, 0.084, 0 } },
			{ "LampFx_RevL", "", "lamp", { -0.855, 0.85, 2.818 }, { 0.1, 0.084, 0 } },
			{ "LampFx_HeadCoreR", "", "lamp", { 0.6326, 0.845, -2.3274 }, { 0.2267, 0.1072, 0.0958 } },
			{ "LampFx_TurnFR", "", "amber", { 0.8217, 0.845, -2.1916 }, { 0.0791, 0.19, 0.1279 } },
			{ "LampFx_TailR", "", "lensr", { 0.855, 1.05, 2.818 }, { 0.1, 0.084, 0 } },
			{ "LampFx_TurnRR", "", "amber", { 0.855, 0.95, 2.818 }, { 0.1, 0.084, 0 } },
			{ "LampFx_RevR", "", "lamp", { 0.855, 0.85, 2.818 }, { 0.1, 0.084, 0 } },
			{ "FL", "Wheels", "kit", { -0.785, 0.38, -1.55 }, { 0.25, 0.7558, 0.76 } },
			{ "FR", "Wheels", "kit", { 0.785, 0.38, -1.55 }, { 0.25, 0.7558, 0.76 } },
			{ "RL", "Wheels", "kit", { -0.785, 0.38, 1.55 }, { 0.25, 0.7558, 0.76 } },
			{ "RR", "Wheels", "kit", { 0.785, 0.38, 1.55 }, { 0.25, 0.7558, 0.76 } },
			{ "DoorL_Body", "Door_L", "rescue", { -0.9198, 1.0775, -0.5761 }, { 0.4899, 1.155, 0.8921 } },
			{ "Glass_DoorL", "Door_L", "glass", { -0.7956, 1.3925, -0.555 }, { 0.1593, 0.435, 0.75 } },
			{ "DoorR_Body", "Door_R", "rescue", { 0.9198, 1.0775, -0.5761 }, { 0.4899, 1.155, 0.8921 } },
			{ "Glass_DoorR", "Door_R", "glass", { 0.7956, 1.3925, -0.555 }, { 0.1593, 0.435, 0.75 } },
			{ "DoorL2_Body", "Door_L2", "rescue", { -0.8155, 1.0775, 0.38 }, { 0.2813, 1.155, 0.96 } },
			{ "Glass_DoorL2", "Door_L2", "glass", { -0.7956, 1.3925, 0.3665 }, { 0.1593, 0.435, 0.833 } },
			{ "DoorR2_Body", "Door_R2", "rescue", { 0.8155, 1.0775, 0.38 }, { 0.2813, 1.155, 0.96 } },
			{ "Glass_DoorR2", "Door_R2", "glass", { 0.7956, 1.3925, 0.3665 }, { 0.1593, 0.435, 0.833 } },
		},
		hinges = { Door_L = { -0.925, 1, -1.02 }, Door_R = { 0.925, 1, -1.02 }, Door_L2 = { -0.925, 1, -0.1 }, Door_R2 = { 0.925, 1, -0.1 } },
	},
}
local LAMP = { lamp = C(255, 255, 255), amber = C(255, 150, 40), lensr = C(255, 30, 24) }
M.CARS = CARS

local function folder() return game:GetService("ReplicatedStorage"):FindFirstChild("CarModels") end
local function missing(id)
	local out, sets = {}, {}
	if GLB[id] == 0 then table.insert(out, "glb " .. id) end
	for _, r in CARS[id].parts do sets[r[3]] = true end
	for set, e in IDS do
		for k, v in e do if sets[set] and v == 0 then table.insert(out, set .. "_" .. k) end end
	end
	table.sort(out)
	return out
end
function M.look()
	local out = {}
	for _, id in { "fire_pumper", "fire_rescue" } do
		local m = missing(id)
		table.insert(out, id .. ": " .. (#m == 0 and "nothing missing" or "missing " .. table.concat(m, ", ")) .. (folder():FindFirstChild(id) and ", it is there" or ", not there yet"))
	end
	return table.concat(out, "\n")
end

-- how the uploaded model lies: its scale and its turn about the upright axis, so that every part lands on its place in the list
local function fit(rows, got)
	local n, a, b = 0, V(0, 0, 0), V(0, 0, 0)
	for _, r in rows do
		local d = got[r[1]]
		if d then n += 1 a += d.Position b += V(r[4][1], r[4][2], r[4][3]) end
	end
	a, b = a / n, b / n
	local sa, sb = 0, 0
	for _, r in rows do
		local d = got[r[1]]
		if d then sa += (d.Position - a).Magnitude ^ 2 sb += (V(r[4][1], r[4][2], r[4][3]) - b).Magnitude ^ 2 end
	end
	if sa < 1e-6 then return nil, 9, 0 end
	local k, best, bestErr = math.sqrt(sb / sa), nil, math.huge
	for _, turn in (M.turn and { M.turn } or { 0, 180 }) do
		local R, worst = CFrame.Angles(0, math.rad(turn), 0), 0
		for _, r in rows do
			local d = got[r[1]]
			if d then worst = math.max(worst, ((R * ((d.Position - a) * k)) + b - V(r[4][1], r[4][2], r[4][3])).Magnitude) end
		end
		if worst < bestErr then best, bestErr = turn, worst end
	end
	return best, bestErr, k
end

local function dress(p, r)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, true
	p.Material, p.Color, p.TextureID, p.Transparency, p.Reflectance = Enum.Material.SmoothPlastic, C(255, 255, 255), "", 0, 0
	p.RenderFidelity, p.CollisionFidelity, p.DoubleSided = Enum.RenderFidelity.Precise, Enum.CollisionFidelity.Box, false
	if r[1]:match("^Beacon_") then
		p.Color = C(96, 10, 10) -- (no picture: client/FireLights lights the part itself)
	elseif r[1]:match("^LampFx_") then
		p.Material, p.Color, p.Transparency, p.CastShadow = Enum.Material.Neon, LAMP[r[3]] or LAMP.lamp, 0.9, false
	elseif r[3] == "glass" then
		p.Color, p.Transparency, p.CastShadow = C(28, 32, 36), 0.6, false
	else
		local set = IDS[r[3]]
		local s = Instance.new("SurfaceAppearance")
		s.ColorMap, s.NormalMap = "rbxassetid://" .. set.color, "rbxassetid://" .. set.normal
		s.RoughnessMap, s.MetalnessMap = "rbxassetid://" .. set.rough, "rbxassetid://" .. set.metal
		s.AlphaMode = Enum.AlphaMode.Opaque
		s.Parent = p
	end
end

local function hinge(name, at, parent)
	local h = Instance.new("Part")
	h.Name, h.Size, h.Transparency, h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow = "Hinge", V(0.05, 0.05, 0.05), 1, true, false, false, false, false
	-- (its X axis is the pin: up on the right side, down on the left, so that + degrees opens outwards on both)
	local up = V(0, name:match("^Door_L") and -1 or 1, 0)
	h.CFrame = CFrame.fromMatrix(V(at[1], at[2], at[3]), up, up:Cross(V(0, 0, 1)) * -1, V(0, 0, 1))
	h:SetAttribute("Open", OPEN)
	h.Parent = parent
end

local function car(id)
	local miss = missing(id)
	if #miss > 0 then return id .. ": NOT built, missing " .. table.concat(miss, ", ") end
	if folder():FindFirstChild(id) or folder():FindFirstChild(id .. "@doors") then return id .. ": stands already (M.undo() first)" end
	local src = game:GetService("InsertService"):LoadAsset(GLB[id])
	local got, lost, rows = {}, {}, CARS[id].parts
	for _, d in src:GetDescendants() do if d:IsA("MeshPart") then got[d.Name] = d end end
	for _, r in rows do if not got[r[1]] then table.insert(lost, r[1]) end end
	local function no(why) src:Destroy() return id .. ": NOT built, " .. why end
	if #lost > 0 then return no("not in the model: " .. table.concat(lost, ", ")) end
	local turn, err, k = fit(rows, got)
	if not turn or err > 0.02 then return no(string.format("the parts do not lie as in the file (%.3f m off). Is it the right model?", err)) end
	local R, bad = CFrame.Angles(0, math.rad(turn), 0), {}
	local shut, open = Instance.new("Model"), Instance.new("Model")
	shut.Name, open.Name = id, id .. "@doors"
	open:SetAttribute("CarId", id)
	open:SetAttribute("Doors", true)
	local doors = Instance.new("Folder")
	doors.Name, doors.Parent = "Doors", open
	for _, mo in { shut, open } do
		mo:SetAttribute("WheelKit", 2)
		local w = Instance.new("Model")
		w.Name, w.Parent = "Wheels", mo
	end
	for name, at in CARS[id].hinges do
		local mo = Instance.new("Model")
		mo.Name, mo.Parent = name, doors
		hinge(name, at, mo)
	end
	for _, r in rows do
		local p = got[r[1]]
		for _, x in p:GetChildren() do x:Destroy() end
		local cf, size = R * p.CFrame.Rotation, p.Size * k
		-- its box must be the box of the list (a part that was squeezed or exchanged shows here)
		local a, b, c = cf.RightVector * size.X, cf.UpVector * size.Y, cf.LookVector * size.Z
		local box = V(math.abs(a.X) + math.abs(b.X) + math.abs(c.X), math.abs(a.Y) + math.abs(b.Y) + math.abs(c.Y), math.abs(a.Z) + math.abs(b.Z) + math.abs(c.Z))
		if (box - V(r[5][1], r[5][2], r[5][3])).Magnitude > 0.06 then table.insert(bad, r[1]) end
		p.Size = V(math.max(size.X, 0.001), math.max(size.Y, 0.001), math.max(size.Z, 0.001))
		p.CFrame = CFrame.new(r[4][1], r[4][2], r[4][3]) * cf
		dress(p, r)
		local copy = p:Clone()
		p.Parent = r[2] == "Wheels" and shut.Wheels or shut
		if doors:FindFirstChild(r[2]) then
			copy:SetAttribute("Door", (r[2]:gsub("^Door_", "")))
			copy.Parent = doors[r[2]]
		else
			copy.Parent = r[2] == "Wheels" and open.Wheels or open
		end
	end
	src:Destroy()
	shut.Parent, open.Parent = folder(), folder()
	for _, mo in { shut, open } do -- (they came out Default after the build: set again when they stand in the folder)
		for _, d in mo:GetDescendants() do
			if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box d.RenderFidelity = Enum.RenderFidelity.Precise end
		end
	end
	return string.format("%s: %d parts, the model came turned by %d and %.3f times as big%s", id, #rows, turn, 1 / k, #bad > 0 and ". LOOK AT THE SIZE OF " .. table.concat(bad, ", ") or "")
end
function M.build()
	return car("fire_pumper") .. "\n" .. car("fire_rescue")
end

function M.check()
	local bad, n = {}, 0
	local function must(ok, words) if not ok then table.insert(bad, words) end end
	for id, e in CARS do
		if GLB[id] == 0 then continue end
		for _, name in { id, id .. "@doors" } do
			local mo = folder():FindFirstChild(name)
			must(mo, name .. " is not there")
			if not mo then continue end
			must(mo:GetAttribute("WheelKit") == 2, name .. " WheelKit")
			local at, count = {}, 0
			for _, d in mo:GetDescendants() do
				if d:IsA("MeshPart") then
					at[d.Name] = d
					count += 1
					must(d.Anchored and not d.CanCollide, name .. " " .. d.Name .. " collides")
					must(d.RenderFidelity == Enum.RenderFidelity.Precise and d.CollisionFidelity == Enum.CollisionFidelity.Box, name .. " " .. d.Name .. " fidelity")
				end
			end
			must(count == #e.parts, name .. " has " .. count .. " of " .. #e.parts .. " parts")
			for _, r in e.parts do
				local p = at[r[1]]
				if not p then table.insert(bad, name .. " lacks " .. r[1]) continue end
				n += 1
				must((p.Position - V(r[4][1], r[4][2], r[4][3])).Magnitude < 0.003, name .. " " .. r[1] .. " is not on its place")
				local s = p:FindFirstChildOfClass("SurfaceAppearance")
				if IDS[r[3]] and not r[1]:match("^Beacon_") then
					must(s and s.AlphaMode == Enum.AlphaMode.Opaque and s.ColorMap == "rbxassetid://" .. IDS[r[3]].color, name .. " " .. r[1] .. " picture")
				else
					must(not s, name .. " " .. r[1] .. " has a picture")
				end
			end
			local w = mo:FindFirstChild("Wheels")
			for _, c in { "FL", "FR", "RL", "RR" } do
				local p = w and w:FindFirstChild(c)
				must(p and p:IsA("MeshPart") and (p.Position.X < 0) == (c:sub(2) == "L") and (p.Position.Z < 0) == (c:sub(1, 1) == "F"), name .. " wheel " .. c)
			end
			local d = mo:FindFirstChild("Doors")
			must((d ~= nil) == (name ~= id), name .. " doors")
			if d then
				must(mo:GetAttribute("CarId") == id and mo:GetAttribute("Doors") == true, name .. " attributes")
				for _, m in d:GetChildren() do
					local h, p = m:FindFirstChild("Hinge"), m:FindFirstChild((m.Name:gsub("_", "") .. "_Body"))
					local was = h and p and h.CFrame:PointToObjectSpace(p.Position)
					local now = was and (h.CFrame * CFrame.Angles(math.rad(h:GetAttribute("Open") or 0), 0, 0)):PointToWorldSpace(was)
					must(now and math.abs(now.X) > math.abs(p.Position.X) + 0.15, name .. " " .. m.Name .. " does not open outwards")
				end
			end
		end
	end
	return #bad == 0 and (n > 0 and "FINE, " .. n .. " parts looked at" or "nothing built yet") or table.concat(bad, "\n")
end

local SHOW = "FireCars36Show"
function M.hide()
	local f = workspace:FindFirstChild(SHOW)
	if f then f:Destroy() end
	return "gone"
end
function M.show()
	M.hide()
	local f, x = Instance.new("Folder"), 0
	f.Name = SHOW
	for id in CARS do
		for _, name in { id, id .. "@doors" } do
			local mo = folder():FindFirstChild(name)
			if not mo then continue end
			local c = mo:Clone()
			for _, m in (c:FindFirstChild("Doors") and c.Doors:GetChildren() or {}) do
				local h = m.Hinge.CFrame
				local go = h * CFrame.Angles(math.rad(OPEN), 0, 0) * h:Inverse()
				for _, p in m:GetChildren() do if p:IsA("BasePart") then p.CFrame = go * p.CFrame end end
			end
			for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.CFrame = CFrame.new(x, 500, 0) * p.CFrame end end
			c.Parent = f
			x += 5
		end
	end
	f.Parent = workspace
	return "at 0, 500, 0 (1 metre = 1 stud here; the game makes them three times as big)"
end
function M.undo()
	M.hide()
	for id in CARS do
		for _, name in { id, id .. "@doors" } do
			local mo = folder():FindFirstChild(name)
			if mo then mo:Destroy() end
		end
	end
	return "out: the job gives the red van"
end
function M.done()
	M.hide()
	return M.check() .. "; nothing old was kept: M.undo() is the way back"
end
return M
