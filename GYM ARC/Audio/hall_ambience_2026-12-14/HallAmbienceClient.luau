-- HallAmbienceClient (14 Dec 2026, owner: Silver's Gym "i like how the gym dont feel empty cuz of the sounds", no screaming)
-- (v2, owner: the gym sounds "are from npcs and players that are lifting and exercising") the main hall sounds busy
-- because people in it are training: when another lifter (NPC regular or player) ends a set, their weight goes back
-- down (bar on rubber, rack + plates, dumbbells in the rack, the pin stack settling); NPC regulars near a lifter or
-- each other talk (calm spotter lines); a murmur bed swells with the number of people in the hall. Your own machine
-- keeps MachineClient's sounds. Config.HallAmbience; sounds Config.Sounds Amb*, all through Audio (Ambience group).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Audio = require(Shared:WaitForChild("Audio"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("HallAmbience"))
local Machines = require(Shared.Config:WaitForChild("Machines"))
local Sounds = require(Shared.Config:WaitForChild("Sounds"))

local me = Players.LocalPlayer
local rng = Random.new()
local area = Config.Area

local function inArea(p: Vector3): boolean
	return p.X > area.min.X and p.X < area.max.X and p.Y > area.min.Y and p.Y < area.max.Y and p.Z > area.min.Z and p.Z < area.max.Z
end
local function inHall(): boolean
	local camera = Workspace.CurrentCamera
	return camera ~= nil and inArea(camera.CFrame.Position)
end

local function anchor(position)
	local a = Instance.new("Attachment")
	a.Name = "HallAmbience"
	a.WorldPosition = position
	a.Parent = Workspace.Terrain
	return a
end

-- who is on a machine: a player (UserId) or an NPC regular (Occupant ObjectValue)
local function occupantOf(model)
	local userId = model:GetAttribute("UserId")
	if userId then
		local plr = Players:GetPlayerByUserId(userId)
		return plr and plr.Character, userId
	end
	local occ = model:FindFirstChild("Occupant")
	if occ and occ:IsA("ObjectValue") and occ.Value then return occ.Value, nil end
	return nil, nil
end

---------------------------------------------------------------- set ends
local watched = {} -- [model] = { sound, reps, last, conn }
local function watch(model)
	if watched[model] then return end
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	local sound = machine and Config.SetEnd[machine.pose]
	if not sound then return end
	local st = { sound = sound, reps = 0, last = 0 }
	st.conn = model:GetAttributeChangedSignal("Reps"):Connect(function()
		st.reps += 1
		st.last = os.clock()
	end)
	watched[model] = st
end

local function refreshMachines()
	for model, st in pairs(watched) do
		if not model.Parent or not model:IsDescendantOf(Workspace) then
			st.conn:Disconnect()
			watched[model] = nil
		end
	end
	for _, path in ipairs(Config.Folders) do
		local folder = Workspace
		for part in string.gmatch(path, "[^%.]+") do folder = folder and folder:FindFirstChild(part) end
		for _, m in ipairs(folder and folder:GetChildren() or {}) do
			if m:IsA("Model") then watch(m) end
		end
	end
end

local function setEnds(now)
	for model, st in pairs(watched) do
		if st.reps > 0 then
			local occupant, userId = occupantOf(model)
			local over = occupant == nil or now - st.last >= Config.SetGap
			if over then
				if st.reps >= Config.MinReps and userId ~= me.UserId then -- (your own machine: MachineClient's sounds)
					Audio.PlayAt(st.sound, model:GetPivot().Position + Vector3.new(0, 3, 0))
				end
				st.reps = 0
			end
		end
	end
end

---------------------------------------------------------------- NPC regulars: chatter + head count
local function regulars()
	local list = {}
	local folder = Workspace:FindFirstChild("NPCs")
	for _, npc in ipairs(folder and folder:GetChildren() or {}) do
		local head = npc:FindFirstChild("Head")
		if head and npc:GetAttribute("Gym") and inArea(head.Position) then table.insert(list, { npc = npc, head = head }) end
	end
	return list
end

local function lifters()
	local list = {}
	for model in pairs(watched) do
		local occupant = occupantOf(model)
		if occupant then table.insert(list, { model = model, who = occupant, pos = model:GetPivot().Position }) end
	end
	return list
end

local function chatter()
	local npcs = regulars()
	local lifting = lifters()
	local talkers = {}
	for _, r in ipairs(npcs) do
		local onMachine = false
		for _, l in ipairs(lifting) do if l.who == r.npc then onMachine = true break end end
		if not onMachine then
			local ok = false
			for _, l in ipairs(lifting) do
				if (l.pos - r.head.Position).Magnitude < Config.Chatter.Near then ok = true break end
			end
			if not ok then
				for _, o in ipairs(npcs) do
					if o ~= r and (o.head.Position - r.head.Position).Magnitude < Config.Chatter.Pair then ok = true break end
				end
			end
			if ok then table.insert(talkers, r) end
		end
	end
	if #talkers > 0 then Audio.PlayAt("AmbChatter", talkers[rng:NextInteger(1, #talkers)].head) end
end

local function peopleInHall(): number
	local n = #regulars()
	for _, plr in ipairs(Players:GetPlayers()) do
		local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root and inArea(root.Position) then n += 1 end
	end
	return n
end

---------------------------------------------------------------- murmur bed
local loops = {}
local bedAnchors = {}
for _, p in ipairs(Config.Beds) do table.insert(bedAnchors, anchor(p)) end
local function crowdLevel(): number
	return Sounds.AmbHallBed.volume * math.min(1, Config.Crowd.Base + Config.Crowd.PerPerson * peopleInHall())
end
local function startLoops()
	if #loops > 0 then return end
	local level = crowdLevel()
	for _, at in ipairs(bedAnchors) do
		local sound = Audio.Loop("AmbHallBed", at)
		if sound then
			sound.TimePosition = rng:NextNumber(0, 30) -- each loop from its own place, so the two never phase
			sound.Volume = 0
			TweenService:Create(sound, TweenInfo.new(2), { Volume = level }):Play()
			table.insert(loops, sound)
		end
	end
end
local function stopLoops()
	for _, sound in ipairs(loops) do Audio.StopLoop(sound, 1.5) end
	loops = {}
end

---------------------------------------------------------------- main loop
refreshMachines()
local lastRefresh, lastCrowd = os.clock(), os.clock()
local nextChat = os.clock() + rng:NextNumber(3, Config.Chatter.Gap[2])
while true do
	task.wait(0.25)
	local now = os.clock()
	if now - lastRefresh > 20 then
		refreshMachines() -- (streaming / layout edits bring new machine instances)
		lastRefresh = now
	end
	if inHall() then
		startLoops()
		setEnds(now)
		if now >= nextChat then
			nextChat = now + rng:NextNumber(Config.Chatter.Gap[1], Config.Chatter.Gap[2])
			chatter()
		end
		if now - lastCrowd > 3 then
			lastCrowd = now
			local level = crowdLevel()
			for _, sound in ipairs(loops) do TweenService:Create(sound, TweenInfo.new(2.5), { Volume = level }):Play() end
		end
	else
		for _, st in pairs(watched) do st.reps = 0 end
		stopLoops()
	end
end
