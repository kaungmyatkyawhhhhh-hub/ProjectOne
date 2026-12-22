-- LightAreaClient (owner, 27 Oct: "only turn on lights for the area ur in. connect area for pro gym and starter gym since
-- they're able to see each other"): every light of the world (in Gym, ProGym, PowerliftingGym, Town, Backdrops) belongs to
-- the area it hangs in (Config/Town.AreaOf, grouped by Town.AreaGroup: Starter + Pro are one). On this client only the
-- lights of the area YOU are in reach anything; the rest have their Range set to 0 (they light nothing and cost nothing).
-- (owner, 27 Oct: "all the lights are off") It used to switch Enabled, which NightLightService also switches at dusk /
-- dawn: with deferred events its own writes looked like the server's, so a light switched off out of your area stayed off
-- for good (at night: nearly every light). Enabled is never touched now: it stays the server's (night lamps, DayDim
-- lamps), and only Range (which no script sets on world lights) is changed, back to the light's own value in your area.
-- Lights that stream in later join in. Characters' and NPCs' own lights (auras, effects) are never touched. Studio check:
-- Workspace attribute LightAreaStats prints how many lights each area has and how many reach anything.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Town = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Town"))

local ROOTS = { "Gym", "ProGym", "PowerliftingGym", "Town", "Backdrops" }
local CHECK_EVERY = 0.25 -- seconds between "which area am I in?" checks
local PER_FRAME = 30 -- lights switched a frame when the area changes
local switchToken = 0

local player = Players.LocalPlayer
local lights = {} -- [light] = { area, range }
local myArea = nil

-- (23 Dec) the gym building since the 15 Dec rebuild. Town.AreaOf still has the old lots here (Powerlifting / Strongman), so at
-- the flat benches (where new players start) every lamp of the building was dead. Town.AreaOf is left alone: goals, the
-- tutorial and the NPCs read it.
local function areaAt(p: Vector3): string
	if p.X > -176 and p.X < 156 and p.Z > -127 and p.Z < 19 and p.Y > -14 and p.Y < 36 then return "Gyms" end
	return Town.AreaGroup(Town.AreaOf(p))
end

local function positionOf(light: Light): Vector3?
	local parent = light.Parent
	if parent and parent:IsA("Attachment") then return parent.WorldPosition end
	if parent and parent:IsA("BasePart") then return parent.Position end
	return nil
end

-- (31 Oct, mobile pass) on a phone / tablet / low-end device only your area's lights within NEAR_LIGHTS studs of you reach
-- anything (a gym has 60-130 lights; most are far behind you); re-checked as you walk (every 1 s, spread over frames)
local LowEnd = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LowEnd"))
local NEAR_LIGHTS = 80 -- (1 Nov night: was 55; a wider ring = fewer lights switching while you move)
local myPos = nil
local reducedLights = LowEnd.IsLowEnd()
-- (owner, 1 Nov night: "lag spiking due to the lighting unloading and loading" while skating) PC / console: lights only
-- switch when you change area (no near / far switching: every switch makes the engine re-light that spot). Phones / tablets /
-- slow devices keep the near ring, with a margin so a light at the edge doesn't flick on and off as you pass.
local NEAR_MARGIN = 30
-- (23 Dec, owner: "it only lights up the one near me") the main hall, Pro, Members and VIP see each other through glass:
-- one lit group, so no room goes black from the next one (it was: VIP dead from the hall, the hall dead from a club)
local FACILITY = { Gyms = true, MembersGym = true, VipGym = true }
local function roomVisible(info): boolean
	return myArea == nil or (FACILITY[myArea] and FACILITY[info.area]) or info.area == myArea or (myArea == "Town" and info.lounge)
end
local function apply(light: Light, info)
	local range = if roomVisible(info) then info.range else 0
	if range > 0 and not info.landmark and myPos and info.pos and reducedLights then
		local d = (info.pos - myPos).Magnitude - info.range
		local lit = (light :: any).Range > 0
		if d > NEAR_LIGHTS + (if lit then NEAR_MARGIN else 0) then range = 0 end
	end
	if (light :: any).Range ~= range then (light :: any).Range = range end
end

-- (2 Nov) streaming parks a light that leaves your area and brings the SAME light back: its own range is remembered
-- here (weak keys), so one that streamed out while set to 0 doesn't come back dark for good
local ownRange = setmetatable({}, { __mode = "k" })
local function track(item: Instance)
	if not item:IsA("Light") or lights[item] then return end
	local position = positionOf(item)
	if not position then return end
	local range = ownRange[item] or (item :: any).Range
	ownRange[item] = range
	-- The Starter Gym can see the display from spawn. Keep just its two accent lights in range.
	local landmark = item.Name == "StarGlow" and item:FindFirstAncestor("NorthStarStandV6") ~= nil
	local lounge = item:FindFirstAncestor("MembersGym") or item:FindFirstAncestor("VipGym")
	local info = { area = if lounge then lounge.Name elseif landmark then Town.AreaGroup("Starter") else areaAt(position),
		range = range, pos = position, landmark = landmark, lounge = lounge ~= nil }
	lights[item] = info
	item.Destroying:Once(function() lights[item] = nil end)
	apply(item, info)
end

local function watch(root: Instance)
	for _, item in ipairs(root:GetDescendants()) do track(item) end
	root.DescendantAdded:Connect(track)
end
for _, name in ipairs(ROOTS) do
	local root = Workspace:FindFirstChild(name)
	if root then watch(root) end
end
Workspace.ChildAdded:Connect(function(child)
	if table.find(ROOTS, child.Name) then watch(child) end
end)

local function currentArea(): string?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		local town = Workspace:FindFirstChild("Town")
		for _, name in ipairs({ "MembersGym", "VipGym" }) do
			local room = town and town:FindFirstChild(name)
			local zone = room and room:FindFirstChild("Zone")
			if zone and zone:IsA("BasePart") then
				local p = zone.CFrame:PointToObjectSpace(root.Position)
				local half = zone.Size * 0.5
				if math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z then return name end
			end
		end
		return areaAt(root.Position)
	end
	return nil -- (no character yet, e.g. the menu: every light as it is)
end

local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < CHECK_EVERY then return end
	acc = 0
	local area = currentArea()
	local reduced = LowEnd.IsLowEnd()
	if area == myArea and reduced == reducedLights then return end
	myArea, reducedLights = area, reduced
	-- (owner, 27 Oct: "going around the map laggier ... i almost crash everytime it loads") spread over frames: the new
	-- area's lights first, then the rest off, PER_FRAME at a time (all ~470 in one frame was a hitch at every area change)
	switchToken += 1
	local token = switchToken
	task.spawn(function()
		local first, rest = {}, {}
		for light, info in pairs(lights) do
			if not light.Parent then
				lights[light] = nil
			elseif info.area == myArea then
				table.insert(first, light)
			else
				table.insert(rest, light)
			end
		end
		local n = 0
		for _, group in ipairs({ first, rest }) do
			for _, light in ipairs(group) do
				if token ~= switchToken then return end -- (the area changed again: the newer switch takes over)
				local info = lights[light]
				if info and light.Parent then apply(light, info) end
				n += 1
				if n % PER_FRAME == 0 then RunService.Heartbeat:Wait() end
			end
		end
	end)
end)

-- (31 Oct, mobile pass) low end: as you walk, your area's lights near / far from you switch (30 a frame, every second)
task.spawn(function()
	while true do
		task.wait(1.5)
		if not reducedLights then
			myPos = nil
			continue
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local moved = not myPos or (root.Position - myPos).Magnitude > 20
			if moved then
				myPos = root.Position
				local n = 0
				for light, info in pairs(lights) do
					if light.Parent and roomVisible(info) then
						apply(light, info)
						n += 1
						if n % PER_FRAME == 0 then RunService.Heartbeat:Wait() end
					end
				end
			end
		end
	end
end)

if RunService:IsStudio() then
	Workspace:GetAttributeChangedSignal("LightAreaStats"):Connect(function()
		local per = {}
		for light, info in pairs(lights) do
			local row = per[info.area] or { total = 0, reach = 0, on = 0 }
			row.total += 1
			if (light :: any).Range > 0 then row.reach += 1 end
			if light.Enabled and (light :: any).Range > 0 then row.on += 1 end
			per[info.area] = row
		end
		for area, row in pairs(per) do
			print(string.format("[LightArea] %s: %d lights, %d reach, %d lit (you: %s)", area, row.total, row.reach, row.on, tostring(myArea)))
		end
	end)
end
