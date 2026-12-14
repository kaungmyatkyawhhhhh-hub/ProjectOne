-- HallAmbienceClient (14 Dec 2026, owner: Silver's Gym "i like how the gym dont feel empty cuz of the sounds", no screaming)
-- The main hall feels busy: a murmur bed, a far treadmill, and random gym one-shots (plates, dumbbells, barbell drops,
-- cable stacks, calm spotter chatter) at real machines around the room. Config.HallAmbience; sounds Config.Sounds Amb*,
-- all through Audio (Ambience SoundGroup). Runs only while the camera is in the hall.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Audio = require(Shared:WaitForChild("Audio"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("HallAmbience"))

local rng = Random.new()
local area = Config.Area

local function inHall()
	local camera = Workspace.CurrentCamera
	if not camera then return false end
	local p = camera.CFrame.Position
	return p.X > area.min.X and p.X < area.max.X and p.Y > area.min.Y and p.Y < area.max.Y and p.Z > area.min.Z and p.Z < area.max.Z
end

local function anchor(position)
	local a = Instance.new("Attachment")
	a.Name = "HallAmbience"
	a.WorldPosition = position
	a.Parent = Workspace.Terrain
	return a
end

-- spots: every machine's position, refreshed now and then (the map can change while editing)
local spots = {}
local function refreshSpots()
	local list = {}
	for _, path in ipairs(Config.Folders) do
		local folder = Workspace
		for part in string.gmatch(path, "[^%.]+") do
			folder = folder and folder:FindFirstChild(part)
		end
		for _, m in ipairs(folder and folder:GetChildren() or {}) do
			local ok, cf = pcall(function()
				return if m:IsA("Model") then m:GetPivot() elseif m:IsA("BasePart") then m.CFrame else nil
			end)
			if ok and cf then table.insert(list, { name = string.lower(m.Name), pos = cf.Position }) end
		end
	end
	spots = list
end

local function nearAPlayer(pos)
	for _, plr in ipairs(Players:GetPlayers()) do
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - pos).Magnitude < Config.Clear then return true end
	end
	return false
end

local function pickSpot(kind)
	local candidates = {}
	for _, s in ipairs(spots) do
		for _, pattern in ipairs(kind.match) do
			if string.find(s.name, pattern, 1, true) then
				if not nearAPlayer(s.pos) then table.insert(candidates, s) end
				break
			end
		end
	end
	if #candidates == 0 then return nil end
	local s = candidates[rng:NextInteger(1, #candidates)]
	return s.pos + Vector3.new(rng:NextNumber(-2, 2), 2 + rng:NextNumber(0, 2), rng:NextNumber(-2, 2))
end

-- loops (bed + treadmill), started on entering the hall and faded out on leaving
local loops = {}
local loopAnchors = {}
for _, p in ipairs(Config.Beds) do table.insert(loopAnchors, { name = "AmbHallBed", at = anchor(p) }) end
table.insert(loopAnchors, { name = "AmbTreadmill", at = anchor(Config.Treadmill) })

local function startLoops()
	if #loops > 0 then return end
	for _, l in ipairs(loopAnchors) do
		local sound = Audio.Loop(l.name, l.at)
		if sound then
			sound.TimePosition = rng:NextNumber(0, 30) -- each loop from its own place, so two beds never phase
			local target = sound.Volume
			sound.Volume = 0
			game:GetService("TweenService"):Create(sound, TweenInfo.new(2), { Volume = target }):Play()
			table.insert(loops, sound)
		end
	end
end

local function stopLoops()
	for _, sound in ipairs(loops) do Audio.StopLoop(sound, 1.5) end
	loops = {}
end

-- one-shot timers
local nextAt = {}
for i, kind in ipairs(Config.Kinds) do nextAt[i] = os.clock() + rng:NextNumber(1, kind.gap[2]) end

refreshSpots()
local lastRefresh = os.clock()
while true do
	task.wait(0.25)
	if os.clock() - lastRefresh > 30 then
		refreshSpots()
		lastRefresh = os.clock()
	end
	if inHall() then
		startLoops()
		local now = os.clock()
		for i, kind in ipairs(Config.Kinds) do
			if now >= nextAt[i] then
				nextAt[i] = now + rng:NextNumber(kind.gap[1], kind.gap[2])
				local pos = pickSpot(kind)
				if pos then Audio.PlayAt(kind.sound, pos) end
			end
		end
	else
		stopLoops()
	end
end
