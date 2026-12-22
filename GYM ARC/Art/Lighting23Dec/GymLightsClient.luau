-- GymLightsClient (31 Oct; Config/GymLighting): each gym's lights are on only where they can be seen (inside that gym, or
-- from the street near it), and the gym you're in gives your screen its own colour grade (the Members Gym: warm).
-- Local only: the server's lights are untouched. Street lamps (tag "NightLight") are never switched here.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("GymLighting"))

local gyms = {}
local function find(path)
	local node = Workspace
	for _, name in ipairs(path) do
		node = node and node:FindFirstChild(name)
	end
	return node
end
-- (the world streams in: a gym can arrive late and its lights a few at a time, so each gym is looked up until found;
-- its lights are collected once, then each light that streams in later joins as it arrives (2 Nov: it used to re-scan
-- every gym's whole model every 5 s, ~2,600 parts for the Pro Gym alone = a hitch every 5 s); a known light keeps its state)
local function addLight(gym, d: Instance)
	if d:IsA("Light") and not gym.known[d] and not (d.Parent and CollectionService:HasTag(d.Parent, "NightLight")) then
		local entry = { light = d, enabled = d.Enabled, wrote = nil }
		gym.known[d] = entry
		table.insert(gym.lights, entry)
		if not gym.on then
			entry.wrote = false
			d.Enabled = false
		end
		-- (a light another script switches, e.g. the Plate Forge's: "external", the re-check leaves it alone)
		d:GetPropertyChangedSignal("Enabled"):Connect(function()
			if entry.wrote == nil or d.Enabled ~= entry.wrote then entry.external = true end
		end)
	end
end
local function collect(gym)
	gym.known = gym.known or {}
	if gym.hooked == gym.model then return end
	if gym.addConn then gym.addConn:Disconnect() end
	gym.hooked = gym.model
	for _, d in ipairs(gym.model:GetDescendants()) do addLight(gym, d) end
	gym.addConn = gym.model.DescendantAdded:Connect(function(d) addLight(gym, d) end)
end
-- (owner's bug, 6 Nov: "the gem mine is very dark ingame") the box was measured ONCE, when the gym was first found: the
-- world streams in, so the Gem Mine's underground Zone wasn't there yet and its box came from the few parts that were (the
-- cave mouth). You were never "inside" it: its lights stayed off and its look never came. Now a gym with a Zone takes the
-- Zone as soon as it streams in (and keeps it after), and a gym measured from its parts is measured again every
-- REMEASURE seconds while more of it streams in.
local REMEASURE = 10
local function place(gym)
	local zone = gym.def.zone and gym.model:FindFirstChild(gym.def.zone)
	if zone and zone:IsA("BasePart") then
		gym.cf, gym.half = zone.CFrame, zone.Size / 2
		gym.fromZone = true
	elseif not gym.fromZone then
		local cf, size = gym.model:GetBoundingBox()
		gym.cf, gym.half = cf, size / 2
	end
	gym.placedAt = os.clock()
end
local function setup()
	for _, def in ipairs(Config.Gyms) do
		table.insert(gyms, { def = def, model = nil, lights = {}, on = true })
	end
end
local function refresh()
	for _, gym in ipairs(gyms) do
		if not gym.model or not gym.model.Parent then
			gym.model = find(gym.def.path)
			if gym.model then place(gym) collect(gym) end
		elseif not gym.fromZone then
			-- (its Zone hasn't streamed in yet / it's measured from its parts: look again)
			local zone = gym.def.zone and gym.model:FindFirstChild(gym.def.zone)
			if zone or os.clock() - (gym.placedAt or 0) > REMEASURE then place(gym) end
		end
	end
end

-- distance from a point to a gym's box (0 inside)
local function distanceTo(gym, point: Vector3): number
	if not gym.cf then return math.huge end
	local p = gym.cf:PointToObjectSpace(point)
	local h = gym.half + Vector3.one * Config.Margin
	local dx = math.max(math.abs(p.X) - h.X, 0)
	local dy = math.max(math.abs(p.Y) - h.Y, 0)
	local dz = math.max(math.abs(p.Z) - h.Z, 0)
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- (owner's bug, 6 Nov: "the gem mine is very dark ingame": every Gem Mine light was off while inside it) a light comes
-- back to what it was when it was FIRST seen (the server's state), never to whatever it was the moment the gym went off
-- (a light another script had off just then stayed off for good)
local function setOn(gym, on: boolean, force: boolean?)
	if gym.on == on and not force then return end
	local recheck = gym.on == on -- (nothing changed: only the re-check)
	gym.on = on
	for _, entry in ipairs(gym.lights) do
		if entry.light.Parent then
			local want = on and entry.enabled
			-- (the re-check only brings back a light that should be on, and never one another script switches)
			if recheck and (not want or entry.external) then continue end
			if entry.light.Enabled ~= want then
				entry.wrote = want
				entry.light.Enabled = want
			end
		end
	end
end

-- the colour grade of the gym you're in
local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "GymLook"
grade.Parent = Lighting
local gradeFor = nil
local function setLook(look)
	if not grade.Parent then -- (something removed it: a new one)
		grade = Instance.new("ColorCorrectionEffect")
		grade.Name = "GymLook"
		grade.Parent = Lighting
		gradeFor = false
	end
	if look == gradeFor then return end
	gradeFor = look
	local goal = if look then { TintColor = look.tint or Color3.new(1, 1, 1), Brightness = look.brightness or 0, Contrast = look.contrast or 0,
		Saturation = look.saturation or 0 } else { TintColor = Color3.new(1, 1, 1), Brightness = 0, Contrast = 0, Saturation = 0 }
	TweenService:Create(grade, TweenInfo.new(0.8, Enum.EasingStyle.Sine), goal):Play()
end

task.spawn(function()
	task.wait(3) -- (the gyms stream in / are built first)
	local okSetup, errSetup = pcall(setup)
	if not okSetup then warn("[GymLightsClient] setup: " .. tostring(errSetup)) end
	local lastForce = 0
	local function step()
		pcall(refresh)
		local camera = Workspace.CurrentCamera
		local point = camera and camera.CFrame.Position
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then point = root.Position end
		if point then
			local inside = nil
			-- (28 Nov: inside the Gem Mine you were "in" the Starter Gym: its box, measured from parts, reaches ~1e6 studs down
			-- because of a part parked far below, so the mine's lights stayed off) a gym with a measured Zone wins first
			for pass = 1, 2 do
				for _, gym in ipairs(gyms) do
					if (pass == 1) == (gym.fromZone == true) and distanceTo(gym, point) <= 0 then
						local lounge = gym.def.id == "Members" or gym.def.id == "VIP"
						if lounge then inside = gym break end
						if not inside then inside = gym end
					end
				end
				if inside then break end
			end
			-- (every few seconds the lit gyms are re-applied: a light switched off by something else comes back)
			local force = os.clock() - lastForce > 3
			if force then lastForce = os.clock() end
			-- (16 Dec, owner: "the entire gym lighting never load") gyms in the same group (Config: the one Facility building)
			-- are on together while you're in any of them
			local group = inside and inside.def.group
			-- (23 Dec) the west wing (the flat benches, where new players start) is in no gym's Zone, so Pro's lamps went off there:
			-- anywhere in the one building counts as the Facility (same box as LightAreaClient)
			if not inside and point.X > -176 and point.X < 156 and point.Z > -127 and point.Z < 19 and point.Y > -14 and point.Y < 36 then group = "Facility" end
			for _, gym in ipairs(gyms) do
				local on = if inside or group then (gym == inside or (group ~= nil and gym.def.group == group)) else distanceTo(gym, point) <= Config.OutsideRange
				setOn(gym, on, force and on)
			end
			setLook(inside and inside.def.look or nil)
			-- (the gym you're in, for tests: Lighting attribute GymInside)
			local id = inside and inside.def.id or nil
			if Lighting:GetAttribute("GymInside") ~= id then Lighting:SetAttribute("GymInside", id) end
		end
	end
	while true do
		local ok, err = pcall(step)
		if not ok then warn("[GymLightsClient] " .. tostring(err)) end
		task.wait(Config.Every)
	end
end)
