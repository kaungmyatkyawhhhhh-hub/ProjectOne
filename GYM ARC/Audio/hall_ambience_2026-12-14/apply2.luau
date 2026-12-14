local shared = game.ReplicatedStorage.Shared
local cfg = shared.Config:FindFirstChild("HallAmbience") or Instance.new("ModuleScript")
cfg.Name = "HallAmbience"; cfg.Source = [==[-- Config.HallAmbience (14 Dec 2026, owner: Silver's Gym "sounds making the gym feel alive", "not the screaming sounds")
-- The main hall's ambience: a murmur bed + random one-shots placed at real machines (found by name, so it follows any
-- layout change). Sounds are Config.Sounds Amb* (our own: synth foley + Kokoro voices, vault GYM ARC/Audio/hall_ambience_2026-12-14),
-- all in the Ambience SoundGroup (Audio GROUP_VOLUME, follows the effects slider). Played by HallAmbienceClient.
local HallAmbience = {}

-- The hall (Starter + Pro = one room). Ambience runs while the camera is inside Area (padded) and stops outside.
HallAmbience.Area = { min = Vector3.new(-45, -10, -95), max = Vector3.new(160, 45, 2) }
HallAmbience.Folders = { "Gym.Machines", "ProGym.ProMachines", "ProGym.Machines" } -- under workspace

-- Two murmur loops cover the room (each its own random start, so they never phase)
HallAmbience.Beds = { Vector3.new(8, 9, -55), Vector3.new(112, 9, -50) }

-- Cardio: one quiet treadmill belt that someone else is running on (the treadmills' own loop is louder when used)
HallAmbience.Treadmill = Vector3.new(75.5, 2, -13)

-- One-shots. match = machine-name patterns (lowercase) to pick a spot from; gap = seconds between plays (random);
-- the spot is skipped when any player stands within Clear studs (no phantom sounds on your own machine)
HallAmbience.Clear = 9
HallAmbience.Kinds = {
	{ sound = "AmbPlateClank", gap = { 2.5, 6 }, match = { "squatrack", "deadlift", "barbellrow", "overheadpress", "flatbench", "inclinebench", "hipthrust" } },
	{ sound = "AmbDumbbellRack", gap = { 3, 8 }, match = { "dumbbell" } },
	{ sound = "AmbBarbellDrop", gap = { 9, 20 }, match = { "deadlift", "squatrack", "barbellrow" } },
	{ sound = "AmbCableStack", gap = { 4, 9 }, match = { "tricep", "woodchop", "lateralraise", "reversefly", "bicepcurl", "legcurl", "legpress", "hacksquat", "shrugs", "calfraise", "pullup" } },
	-- spotter / floor chatter: calm, never shouted
	{ sound = "AmbChatter", gap = { 9, 20 }, match = { "" } },
}

return HallAmbience
]==]; cfg.Parent = shared.Config
local sps = game.StarterPlayer.StarterPlayerScripts
local cl = sps:FindFirstChild("HallAmbienceClient") or Instance.new("LocalScript")
cl.Name = "HallAmbienceClient"; cl.Source = [==[-- HallAmbienceClient (14 Dec 2026, owner: Silver's Gym "i like how the gym dont feel empty cuz of the sounds", no screaming)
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
]==]; cl.Parent = sps
local out = {}
for _, s in ipairs({cfg, cl, shared.Config.Sounds, shared.Audio}) do
  local f, e = loadstring(s.Source); table.insert(out, s.Name .. (f and ' ok' or (' ERR ' .. tostring(e))))
end
return table.concat(out, ', ')