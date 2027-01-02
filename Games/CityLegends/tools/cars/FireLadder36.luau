--!nocheck
--[[ FireLadder36: the ladder truck as the game wants it (ReplicatedStorage.CarModels.fire_ladder and fire_ladder@doors). Written by make.py from
the pumper's importer and fire_ladder_parts.json. NEVER RUN IN STUDIO YET. Put src/shared/LadderPose.lua in first (show() raises the ladder with it).
Upload fire_ladder.glb as a Model and the 4 pictures of ladder/tex, fill GLB and IDS.ladder (the pumper's and the kit's are the ones
already in the game). In Studio (Edit), M = loadstring(<this file>)():
	print(M.look())    -- what misses
	print(M.build())   -- builds it when the model and the pictures are there
	print(M.check())   -- must say FINE
	print(M.show())    -- at 0, 500, 0: doors shut, doors open, ladder up; M.hide() takes them away
	print(M.undo())    -- out again (rank 5 then gets the red van: JobRules.vehicle)
	print(M.done())    -- when the look is right ]]
local M = {}
local GLB = { fire_ladder = 82930627591678 } -- fire_ladder.glb
local IDS = { -- tex/<set>_<picture>.png
	pumper = { color = 124547867689162, normal = 77489167903693, rough = 139396119562779, metal = 131138503554447 },
	ladder = { color = 122360143177623, normal = 93887615715595, rough = 72452789826202, metal = 88887260943696 }, -- ladder/tex/ladder_*.png
	kit = { color = 72550122208709, normal = 102464804882851, rough = 97808777443847, metal = 83302910148761 }, -- (every fire car)
}
M.GLB, M.IDS = GLB, IDS
-- Roblox may turn a glb half round when it makes the model. build() measures that on the model itself; M.turn = 0 or 180 says it by hand
M.turn = nil
local V, C = Vector3.new, Color3.fromRGB
local OPEN = 62 -- degrees a door opens
-- name, folder, picture set, middle, size. Metres, nose to -Z, ground at 0, between the axles; Hinge places per door
local CARS = {
	fire_ladder = {
		parts = {
			{ "Body_Cab", "", "pumper", { 0, 1.4855, -2.071 }, { 2.122, 2.112, 3.115 } },
			{ "Body_Box", "", "ladder", { 0, 1.6611, 1.8386 }, { 2.264, 2.4579, 4.5771 } },
			{ "Body_Gear", "", "kit", { 0, 1.4369, 0.3319 }, { 2.06, 2.5737, 7.7602 } },
			{ "Interior_Cabin", "", "kit", { 0, 1.7002, -1.9408 }, { 1.886, 1.518, 2.7856 } },
			{ "SteeringWheel_t42", "", "kit", { -0.483, 1.614, -2.503 }, { 0.5048, 0.3837, 0.3488 } },
			{ "Glass_Front", "", "glass", { 0, 2.0222, -3.1268 }, { 1.8998, 0.6785, 0.4817 } },
			{ "Turntable", "", "ladder", { -0.06, 2.217, 2.4165 }, { 1.84, 2.026, 1.853 } },
			{ "Ram_Body", "", "ladder", { -0.18, 2.0269, 1.8984 }, { 0.156, 1.3838, 0.4868 } },
			{ "Ram_Rod", "", "ladder", { -0.18, 2.1486, 1.9241 }, { 0.14, 1.3867, 0.4557 } },
			{ "Ladder_1", "", "ladder", { 0.0755, 3.0275, 0.744 }, { 1.091, 0.555, 5.312 } },
			{ "Ladder_2", "", "ladder", { 0.1005, 3.05, 0.469 }, { 0.971, 0.45, 5.062 } },
			{ "Ladder_3", "", "ladder", { 0.098, 3.05, 0.384 }, { 0.906, 0.39, 5.192 } },
			{ "Ladder_4", "", "ladder", { 0.1005, 3.05, 0.2375 }, { 0.831, 0.31, 5.445 } },
			{ "Jib", "", "ladder", { -0.18, 2.9099, -2.8 }, { 0.17, 0.446, 1.11 } },
			{ "Basket", "", "ladder", { 0, 3.1997, -3.8528 }, { 1.9, 1.1195, 1.2755 } },
			{ "Outrigger_FL", "", "ladder", { -0.6078, 0.84, 1.24 }, { 0.9755, 0.5, 0.23 } },
			{ "Jack_FL", "", "ladder", { -1, 0.7325, 1.24 }, { 0.31, 0.655, 0.31 } },
			{ "Outrigger_FR", "", "ladder", { 0.6078, 0.84, 1.24 }, { 0.9755, 0.5, 0.23 } },
			{ "Jack_FR", "", "ladder", { 1, 0.7325, 1.24 }, { 0.31, 0.655, 0.31 } },
			{ "Outrigger_RL", "", "ladder", { -0.6078, 0.84, 3.82 }, { 0.9755, 0.5, 0.23 } },
			{ "Jack_RL", "", "ladder", { -1, 0.7325, 3.82 }, { 0.31, 0.655, 0.31 } },
			{ "Outrigger_RR", "", "ladder", { 0.6078, 0.84, 3.82 }, { 0.9755, 0.5, 0.23 } },
			{ "Jack_RR", "", "ladder", { 1, 0.7325, 3.82 }, { 0.31, 0.655, 0.31 } },
			{ "Beacon_BarL", "", "kit", { -0.4706, 2.6605, -2.5375 }, { 0.4777, 0.1265, 0.276 } },
			{ "Beacon_BarR", "", "kit", { 0.4706, 2.6605, -2.5375 }, { 0.4777, 0.1265, 0.276 } },
			{ "Beacon_RearL", "", "kit", { -0.98, 1.314, 3.95 }, { 0.12, 0.14, 0.12 } },
			{ "Beacon_RearR", "", "kit", { 0.98, 1.314, 3.95 }, { 0.12, 0.14, 0.12 } },
			{ "LampFx_HeadGlassL", "", "lamp", { -0.7682, 0.9585, -3.4169 }, { 0.4682, 0.299, 0.1588 } },
			{ "LampFx_HeadGlassR", "", "lamp", { 0.7682, 0.9585, -3.4169 }, { 0.4682, 0.299, 0.1588 } },
			{ "LampFx_HeadCoreL", "", "lamp", { -0.6914, 0.9585, -3.4174 }, { 0.25, 0.1233, 0.0302 } },
			{ "LampFx_TurnFL", "", "amber", { -0.8986, 0.9585, -3.3669 }, { 0.0906, 0.276, 0.0651 } },
			{ "LampFx_TailL", "", "lensr", { -0.946, 0.64, 4.112 }, { 0.128, 0.09, 0 } },
			{ "LampFx_TurnRL", "", "amber", { -0.8335, 0.64, 4.112 }, { 0.081, 0.09, 0 } },
			{ "LampFx_RevL", "", "lamp", { -0.749, 0.64, 4.112 }, { 0.078, 0.09, 0 } },
			{ "LampFx_HeadCoreR", "", "lamp", { 0.6914, 0.9585, -3.4174 }, { 0.25, 0.1233, 0.0302 } },
			{ "LampFx_TurnFR", "", "amber", { 0.8986, 0.9585, -3.3669 }, { 0.0906, 0.276, 0.0651 } },
			{ "LampFx_TailR", "", "lensr", { 0.946, 0.64, 4.112 }, { 0.128, 0.09, 0 } },
			{ "LampFx_TurnRR", "", "amber", { 0.8335, 0.64, 4.112 }, { 0.081, 0.09, 0 } },
			{ "LampFx_RevR", "", "lamp", { 0.749, 0.64, 4.112 }, { 0.078, 0.09, 0 } },
			{ "FL", "Wheels", "kit", { -0.84, 0.46, -2.25 }, { 0.25, 0.915, 0.92 } },
			{ "FR", "Wheels", "kit", { 0.84, 0.46, -2.25 }, { 0.25, 0.915, 0.92 } },
			{ "RL", "Wheels", "kit", { -0.82, 0.46, 2.25 }, { 0.49, 0.915, 0.92 } },
			{ "RR", "Wheels", "kit", { 0.82, 0.46, 2.25 }, { 0.49, 0.915, 0.92 } },
			{ "DoorL_Body", "Door_L", "pumper", { -1.0953, 1.5795, -2.5162 }, { 0.449, 1.541, 1.4524 } },
			{ "Glass_DoorL", "Door_L", "glass", { -0.9599, 1.8855, -2.4596 }, { 0.0974, 0.7909, 1.1092 } },
			{ "DoorR_Body", "Door_R", "pumper", { 1.0953, 1.5795, -2.5162 }, { 0.449, 1.541, 1.4524 } },
			{ "Glass_DoorR", "Door_R", "glass", { 0.9599, 1.8855, -2.4596 }, { 0.0974, 0.7909, 1.1092 } },
			{ "DoorL2_Body", "Door_L2", "pumper", { -0.9615, 1.5795, -1.1834 }, { 0.1815, 1.541, 1.1327 } },
			{ "Glass_DoorL2", "Door_L2", "glass", { -0.9561, 1.9705, -1.192 }, { 0.0898, 0.621, 0.897 } },
			{ "DoorR2_Body", "Door_R2", "pumper", { 0.9615, 1.5795, -1.1834 }, { 0.1815, 1.541, 1.1327 } },
			{ "Glass_DoorR2", "Door_R2", "glass", { 0.9561, 1.9705, -1.192 }, { 0.0898, 0.621, 0.897 } },
		},
		hinges = { Door_L = { -1.0235, 1.5795, -3.1183 }, Door_R = { 1.0235, 1.5795, -3.1183 }, Door_L2 = { -1.0235, 1.5795, -1.7498 }, Door_R2 = { 1.0235, 1.5795, -1.7498 } },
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
	for _, id in { "fire_ladder" } do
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
	-- (the pumper's came out Default after the build: set again when they stand in the folder, and looked at by M.check)
	for _, mo in { shut, open } do
		for _, d in mo:GetDescendants() do
			if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box d.RenderFidelity = Enum.RenderFidelity.Precise end
		end
	end
	return string.format("%s: %d parts, the model came turned by %d and %.3f times as big%s", id, #rows, turn, 1 / k, #bad > 0 and ". LOOK AT THE SIZE OF " .. table.concat(bad, ", ") or "")
end
function M.build()
	return car("fire_ladder")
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

local SHOW = "FireLadder36Show"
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
	local pose = game:GetService("ReplicatedStorage"):FindFirstChild("LadderPose", true)
	local up = folder():FindFirstChild("fire_ladder")
	if pose and up then
		local c, P = up:Clone(), require(pose)
		c.Name = "raised"
		for name, move in P.moves(1, V(35, 72, 1)) do local p = c:FindFirstChild(name) p.CFrame = move * p.CFrame end
		for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.CFrame = CFrame.new(x, 500, 0) * p.CFrame end end
		c.Parent = f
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
