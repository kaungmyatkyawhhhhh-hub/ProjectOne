-- GymGoerService: the gym regulars (Workspace.NPCs, tag "GymNpc", attribute Gym = "Starter" | "Pro"; built in Studio
-- with tools/builders/NPCs.luau) actually work out. Each runs a small loop on the server:
--   pick something to do -> walk there (PathfindingService, walk/idle animations) -> do it -> pick again
--   * train: a free machine in their gym that no player is on, near, or walking toward; 2-3 sets of 6-10 reps with
--     the same rep animation players get (MachineService.NpcLift), resting between sets. Pro regulars lift heavy.
--   * drink water at the fountain, or chat with another regular (they face each other), or stand and rest.
-- A player who walks up to a machine an NPC is using gets it: the NPC finishes the rep and steps off (meanwhile the
-- machine's prompt reads OCCUPIED and can't be used, owner 15 Oct). Coach Dex: makeCoach (posed by CoachDexClient).
-- Visiting legends stand still but play an idle animation and
-- turn toward the nearest player.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Machines = require(ReplicatedStorage.Shared.Config.Machines)
local BodyService = require(script.Parent.BodyService)
local Body = require(ReplicatedStorage.Shared.Config.Body)
local GrowthSpurts = require(ReplicatedStorage.Shared.Config.GrowthSpurts)
local Muscles = require(ReplicatedStorage.Shared.Config.Muscles)
local Quests = require(ReplicatedStorage.Shared.Config.Quests)
local BodyShape = require(ReplicatedStorage.Shared.BodyShape)
local NpcService = require(script.Parent.NpcService)
local Poses = require(ReplicatedStorage.Shared.Config.Poses)
local ShowOff = require(ReplicatedStorage.Shared.Config.ShowOff)
local MachineService = require(script.Parent.MachineService)

local GymGoerService = {}

local ANIM = { -- (5 Dec animation rework: the one place, Shared.AnimIds)
	Idle = require(ReplicatedStorage.Shared.AnimIds).Idle,
	Walk = require(ReplicatedStorage.Shared.AnimIds).Walk,
}
local WALK_SPEED = 9
local PLAYER_NEAR = 9        -- studs: a machine with a player this close is not free
local PLAYER_HEADING = 22    -- studs: ...or a player this close and walking toward it
local YIELD_AFTER = 1.2      -- seconds a player has to stand by an NPC's machine before it steps off
local LOOK_RANGE = 14        -- Coach and legends turn toward players this close
local ACTIVE_RANGE = 120     -- studs (owner, 14 Oct: performance): a regular only thinks / walks with a player this close;
local PARKED_CHECK = 2       -- otherwise it is parked (anchored, idle, no pathfinding) and checks again this often

local reserved = {} -- [machine model] = npc walking to it
local states = {}   -- [npc] = its state (GymGoerService.Hold)
local rng = Random.new()

------------------------------------------------------------------------
-- Animation helpers
------------------------------------------------------------------------
local function animator(npc)
	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	if not humanoid then return nil end
	return humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
end

local function loadTracks(npc)
	local anim = animator(npc)
	local tracks = {}
	if not anim then return tracks end
	local set = require(ReplicatedStorage.Shared.AnimIds).For(npc) -- (16 Dec, R6 switch: the set that fits this NPC's rig)
	for name in pairs(ANIM) do
		local id = set[name] or ANIM[name]
		local a = Instance.new("Animation")
		a.AnimationId = id
		local ok, track = pcall(function() return anim:LoadAnimation(a) end)
		if ok and track then
			track.Looped = true
			track.Priority = name == "Walk" and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Idle
			tracks[name] = track
		end
	end
	return tracks
end

local function play(state, name)
	for key, track in pairs(state.tracks) do
		if key == name then
			if not track.IsPlaying then track:Play(0.25) end
		elseif track.IsPlaying then
			track:Stop(0.25)
		end
	end
end

------------------------------------------------------------------------
-- Where things are
------------------------------------------------------------------------
local function gymMachines(gym)
	local list = {}
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		local machine = Machines.ById[model:GetAttribute("MachineId")]
		if machine and not machine.dumbbell and model:IsA("Model") then
			local proGym = Workspace:FindFirstChild("ProGym")
			local inPro = proGym ~= nil and model:IsDescendantOf(proGym)
			local inStarter = model:IsDescendantOf(Workspace:FindFirstChild("Gym") or proGym or Workspace)
			local beachGym = Workspace:FindFirstChild("Town") and Workspace.Town:FindFirstChild("BeachGym")
			local inBeach = beachGym ~= nil and model:IsDescendantOf(beachGym)
			-- (prompt 58) the Powerlifting Gym (Workspace.PowerliftingGym)
			local plGym = Workspace:FindFirstChild("PowerliftingGym")
			local inPowerlifting = plGym ~= nil and model:IsDescendantOf(plGym)
			-- (prompt 63) the Strongman Yard's stations: only its own regulars (Gym = "Strongman") train there
			local yard = plGym and plGym:FindFirstChild("StrongmanYard")
			local inYard = yard ~= nil and model:IsDescendantOf(yard)
			-- (1 Nov) the Golden Era Gym (Town.GoldenEraGym, two floors: its regulars take the stairs)
			local geGym = Workspace:FindFirstChild("Town") and Workspace.Town:FindFirstChild("GoldenEraGym")
			local inGoldenEra = geGym ~= nil and model:IsDescendantOf(geGym)
			if (gym == "Pro" and inPro) or (gym == "Starter" and inStarter and not inPro and not inGoldenEra) or (gym == "Beach" and inBeach)
				or (gym == "Powerlifting" and inPowerlifting and not inYard) or (gym == "Strongman" and inYard) or (gym == "GoldenEra" and inGoldenEra) then
				table.insert(list, model)
			end
		end
	end
	return list
end

local function spots(kind, gym)
	local list = {}
	local beach = Workspace:FindFirstChild("Town") and Workspace.Town:FindFirstChild("BeachGym")
	local folders = {}
	local starterSpots = Workspace:FindFirstChild("Gym") and Workspace.Gym:FindFirstChild("NpcSpots")
	local beachSpots = beach and beach:FindFirstChild("NpcSpots")
	local ge = Workspace:FindFirstChild("Town") and Workspace.Town:FindFirstChild("GoldenEraGym")
	local geSpots = ge and ge:FindFirstChild("NpcSpots")
	if starterSpots then table.insert(folders, starterSpots) end
	if beachSpots then table.insert(folders, beachSpots) end
	if geSpots then table.insert(folders, geSpots) end
	for _, folder in ipairs(folders) do
		for _, spot in ipairs(folder:GetChildren()) do
			if spot:GetAttribute("Kind") == kind and spot:GetAttribute("Gym") == gym then table.insert(list, spot) end
		end
	end
	return list
end

-- Is a player on, near, or walking toward this machine?
local function playerWants(model)
	local here = model:GetPivot().Position
	if model:GetAttribute("UserId") then return true end
	for _, player in ipairs(Players:GetPlayers()) do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local offset = (here - root.Position) * Vector3.new(1, 0, 1)
			local distance = offset.Magnitude
			-- (1 Nov: two-floor gyms) a player on the other floor isn't near it
			if math.abs(here.Y - root.Position.Y) > 7 then distance = math.huge end
			if distance < PLAYER_NEAR then return true end
			local velocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
			if distance < PLAYER_HEADING and velocity.Magnitude > 4 and velocity.Unit:Dot(offset.Unit) > 0.8 then return true end
		end
	end
	return false
end

------------------------------------------------------------------------
-- Walking
------------------------------------------------------------------------
local function setWalking(npc, on)
	local root = npc:FindFirstChild("HumanoidRootPart")
	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return end
	root.Anchored = not on
	humanoid.PlatformStand = false
	humanoid.WalkSpeed = WALK_SPEED
	if on then
		-- the server owns the NPC's physics
		pcall(function() root:SetNetworkOwner(nil) end)
	end
end

local faceToward -- (below)

-- Walks to a point (pathfinding, straight line as a fallback on the same floor). Returns true when it arrived.
-- (1 Nov, owner: "golden era gym 2 floors with a staircase so u need to have a better pathfinding for the npcs")
--   * the path is planned in 3D (stairs/ramps: the Golden Era Gym's stair is one smooth ramp under the treads) with closer
--     waypoints on slopes; no straight-line walk to a point on another floor (he'd walk into the wall under it)
--   * stuck (a waypoint not reached in time, or the path blocked by a moved part): plan again from where he stands, up
--     to 2 times
--   * "arrived" checks the height too (standing under an upstairs machine is not being at it)
local function computePath(from: Vector3, target: Vector3)
	local path = PathfindingService:CreatePath({ AgentRadius = 1.4, AgentHeight = 5, AgentCanJump = false, AgentCanClimb = false, WaypointSpacing = 4 })
	local ok = pcall(function() path:ComputeAsync(from, target) end)
	if ok and path.Status == Enum.PathStatus.Success then
		local points = {}
		for _, waypoint in ipairs(path:GetWaypoints()) do table.insert(points, waypoint.Position) end
		return points, path
	end
	if math.abs(from.Y - target.Y) < 3 then return { target }, nil end
	return nil, nil
end

local function walkLeg(state, target)
	local npc, humanoid = state.npc, state.humanoid
	local root = npc:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	local points, path = computePath(root.Position, target)
	if not points then return false end
	setWalking(npc, true)
	play(state, "Walk")
	local replans = 0
	local blocked = false
	local blockedConnection = path and path.Blocked:Connect(function() blocked = true end)
	local index = 1
	while index <= #points do
		local point = points[index]
		humanoid:MoveTo(point)
		local reached = false
		local connection = humanoid.MoveToFinished:Connect(function(r) reached = r or true end)
		local started = os.clock()
		while not reached and not blocked and os.clock() - started < 4 do
			task.wait(0.1)
			if not npc.Parent then connection:Disconnect() return false end
			-- someone is talking to him (Hold): stop, face them, then walk on
			if os.clock() < (state.holdUntil or 0) then
				humanoid:MoveTo(root.Position)
				play(state, "Idle")
				if state.holdFace then faceToward(npc, state.holdFace) end
				while os.clock() < (state.holdUntil or 0) and npc.Parent do task.wait(0.2) end
				play(state, "Walk")
				humanoid:MoveTo(point)
				started = os.clock()
			end
		end
		connection:Disconnect()
		if (not reached or blocked) and replans < 2 then
			-- stuck or blocked: plan again from here
			replans += 1
			blocked = false
			if blockedConnection then blockedConnection:Disconnect() end
			local again, newPath = computePath(root.Position, target)
			if not again then break end
			points, index = again, 1
			blockedConnection = newPath and newPath.Blocked:Connect(function() blocked = true end)
		else
			index += 1
		end
	end
	if blockedConnection then blockedConnection:Disconnect() end
	play(state, "Idle")
	local arrived = ((root.Position - target) * Vector3.new(1, 0, 1)).Magnitude < 4 and math.abs(root.Position.Y - target.Y) < 5
	setWalking(npc, false)
	return arrived
end

-- (1 Nov) between floors: the stair route. A two-floor gym has a Folder tagged "StairRoute" of parts with an Order
-- attribute (1 = the foot of the stairs, then the landing, the top). Going up or down he walks to each in turn, every leg
-- planned on its own (short legs on one stretch of floor or one flight always plan; one long path across both floors
-- can fail), then on to the target. Same floor: one leg.
local function stairRoute(from: Vector3, target: Vector3)
	local best, bestDistance = nil, 150
	for _, folder in ipairs(CollectionService:GetTagged("StairRoute")) do
		local nodes = {}
		for _, node in ipairs(folder:GetChildren()) do
			if node:IsA("BasePart") and node:GetAttribute("Order") then table.insert(nodes, node) end
		end
		-- (15 Dec levels) a gym with several stairs (pit, mezzanine): only a flight that spans both heights
		local spans = true
		if #nodes > 0 then
			local lo, hi = math.huge, -math.huge
			for _, node in ipairs(nodes) do lo = math.min(lo, node.Position.Y); hi = math.max(hi, node.Position.Y) end
			spans = math.min(from.Y, target.Y) > lo - 5 and math.max(from.Y, target.Y) < hi + 6
		end
		if #nodes > 0 and spans then
			table.sort(nodes, function(a, b) return a:GetAttribute("Order") < b:GetAttribute("Order") end)
			local distance = ((nodes[1].Position - from) * Vector3.new(1, 0, 1)).Magnitude
			if distance < bestDistance then best, bestDistance = nodes, distance end
		end
	end
	if not best then return nil end
	local points = {}
	if target.Y > from.Y then
		for _, node in ipairs(best) do table.insert(points, node.Position) end
	else
		for i = #best, 1, -1 do table.insert(points, best[i].Position) end
	end
	return points
end

local function walkTo(state, target)
	local root = state.npc:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	if math.abs(root.Position.Y - target.Y) > 5 then
		local route = stairRoute(root.Position, target)
		if route then
			for _, point in ipairs(route) do
				if not walkLeg(state, point) then return false end
			end
		end
	end
	return walkLeg(state, target)
end

faceToward = function(npc, point)
	local root = npc:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local flat = Vector3.new(point.X, root.Position.Y, point.Z)
	if (flat - root.Position).Magnitude > 0.1 then npc:PivotTo(CFrame.lookAt(root.Position, flat)) end
end

------------------------------------------------------------------------
-- Activities
------------------------------------------------------------------------
local function train(state)
	local gym = state.gym
	local options = {}
	for _, model in ipairs(gymMachines(gym)) do
		if MachineService.IsFree(model) and not reserved[model] and not playerWants(model) then table.insert(options, model) end
	end
	if #options == 0 then return false end
	local model = options[rng:NextInteger(1, #options)]
	-- (14 Dec replan) a roaming boss mostly does his signature lift (Config/Story `signature` = the machine's pose)
	local bossId = state.npc:GetAttribute("BossRoam")
	if bossId and rng:NextNumber() < 0.65 then
		local boss = require(ReplicatedStorage.Shared.Config.Story).ById[bossId]
		local mine = {}
		for _, m in ipairs(options) do
			local mc = Machines.ById[m:GetAttribute("MachineId")]
			if boss and mc and mc.pose == (if boss.signature == "Bench" then "BenchPress" else boss.signature) then table.insert(mine, m) end
		end
		if #mine > 0 then model = mine[rng:NextInteger(1, #mine)]
		else
			-- (15 Dec levels) his own machine is taken: the lifting pit (the boss arena, floor ~9 studs down)
			local pit = {}
			for _, m in ipairs(options) do if m:GetPivot().Y < -4 then table.insert(pit, m) end end
			if #pit > 0 then model = pit[rng:NextInteger(1, #pit)] end
		end
	end
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	reserved[model] = state.npc
	-- walk to where players step off it
	local approach = model:GetPivot() * CFrame.new(Poses[machine.pose].exit)
	local arrived = walkTo(state, approach.Position)
	reserved[model] = nil
	if not arrived or playerWants(model) or not MachineService.IsFree(model) then return false end
	-- pro and powerlifting regulars lift heavy, starter regulars lift moderate
	local tiers = machine.plateBase or #machine.tiers -- (7 Nov part 9: never the bought PLATE TIER weights)
	local heavy = gym == "Pro" or gym == "Powerlifting" or gym == "Strongman" or gym == "GoldenEra" or state.npc:GetAttribute("BossRoam") ~= nil
	local tier = heavy and rng:NextInteger(math.max(1, tiers - 3), tiers) or rng:NextInteger(3, math.max(4, math.floor(tiers / 2)))
	play(state, nil)
	if not MachineService.NpcEnter(state.npc, model, tier) then return false end
	state.machine = model
	local yieldSince = nil
	for _ = 1, rng:NextInteger(2, 3) do
		for _ = 1, rng:NextInteger(6, 10) do
			if state.machine ~= model then return true end -- a player took it (MachineService stepped us off)
			MachineService.NpcLift(state.npc, model)
			task.wait(heavy and 1.5 or 1.3)
			-- a player standing by the machine gets it
			if playerWants(model) then
				yieldSince = yieldSince or os.clock()
				if os.clock() - yieldSince > YIELD_AFTER then break end
			else
				yieldSince = nil
			end
		end
		if yieldSince then break end
		task.wait(rng:NextNumber(4, 7)) -- rest between sets, still on the machine
		if state.machine ~= model then return true end
	end
	if state.machine == model then
		MachineService.NpcLeave(state.npc, model)
		state.machine = nil
	end
	return true
end

local function goToSpot(state, kind)
	local list = spots(kind, state.gym)
	if #list == 0 then return false end
	local spot = list[rng:NextInteger(1, #list)]
	local offset = Vector3.new(rng:NextNumber(-1.5, 1.5), 0, rng:NextNumber(-1.5, 1.5))
	if not walkTo(state, spot.Position + offset) then return false end
	faceToward(state.npc, spot.Position + Vector3.new(0, 0, -3))
	play(state, "Idle")
	task.wait(rng:NextNumber(4, 8))
	return true
end

-- Chat: two free regulars of the same gym meet at a chat spot and face each other.
local function chat(state, all)
	local partner = nil
	for _, other in ipairs(all) do
		if other ~= state and other.gym == state.gym and other.free and not other.machine then
			partner = other
			break
		end
	end
	local list = spots("Chat", state.gym)
	if not partner or #list == 0 then return false end
	local spot = list[rng:NextInteger(1, #list)].Position
	state.free, partner.free = false, false
	partner.busyUntil = os.clock() + 20
	local a, b = spot + Vector3.new(-1.6, 0, 0), spot + Vector3.new(1.6, 0, 0)
	task.spawn(function()
		walkTo(partner, b)
		faceToward(partner.npc, a)
		play(partner, "Idle")
	end)
	walkTo(state, a)
	faceToward(state.npc, b)
	play(state, "Idle")
	task.wait(rng:NextNumber(8, 12))
	partner.busyUntil = 0
	partner.free = true
	return true
end

-- A regular strikes a bodybuilding pose (PoseData; PoseController poses any character with the "Pose" attribute) for a few
-- seconds, standing still, then lets go.
local function poseNow(state)
	local list = ShowOff.NpcPoses
	local humanoid = state.humanoid
	humanoid:Move(Vector3.zero)
	-- (16 Dec, parody bosses) a boss mostly strikes his own signature pose (ZAZZ the arm-behind-head, ARNIE the double biceps)
	local own = GymGoerService.Looks and GymGoerService.Looks[state.npc.Name] -- (17 Dec fix: AESTHETIC_GIANTS is declared below this function)
	local pose = if own and own.pose and state.npc:GetAttribute("BossRoam") and rng:NextNumber() < 0.75 then own.pose else list[rng:NextInteger(1, #list)]
	state.npc:SetAttribute("Pose", pose)
	task.wait(rng:NextNumber(3.5, 6))
	state.npc:SetAttribute("Pose", "")
	task.wait(0.6) -- let the pose blend out before walking
	return true
end

-- Is any player within ACTIVE_RANGE of this NPC?
-- (15 Dec levels) a roaming boss's free time: he stands around the PR stage in the pit (NpcSpots Kind "Arena") and
-- sometimes poses there, so the pit reads as the bosses' arena
local function arenaStand(state)
	if not goToSpot(state, "Arena") then return false end
	if rng:NextNumber() < 0.5 then poseNow(state) end
	return true
end

-- (16 Dec, parody bosses) a boss hangs out in his own corner (Workspace.Gym.Facility.BossCorners, v3928: SAM's pantry,
-- ZAZZ's mirror lights, ARNIE's golden-era bench, RONNIE's heavy racks) and strikes his pose there
local CORNERS = { Benny = "SamSulky", Coral = "Zazz", Hank = "ArnieStrongegger", Onyx = "RonnieColdman" }
local function cornerAt(id): Vector3?
	local name = id and CORNERS[id]
	local gym = Workspace:FindFirstChild("Gym")
	local facility = gym and gym:FindFirstChild("Facility")
	local f = name and facility and facility:FindFirstChild("BossCorners")
	local folder = f and f:FindFirstChild(name)
	if not folder then return nil end
	local sum, n = Vector3.zero, 0
	for _, p in ipairs(folder:GetDescendants()) do
		if p:IsA("BasePart") then sum += p.Position n += 1 end
	end
	if n == 0 then return nil end
	local c = sum / n
	-- stand a few studs out from the props, toward the middle of the hall
	local out = Vector3.new(-c.X, 0, -c.Z)
	out = if out.Magnitude > 0.1 then out.Unit else Vector3.new(1, 0, 0)
	return c + out * 5
end
local function cornerStand(state)
	local at = cornerAt(state.npc:GetAttribute("BossRoam"))
	if not at then return false end
	if not walkTo(state, at) then return false end
	poseNow(state)
	return true
end

local function playerNear(npc): boolean
	local root = npc:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local other = character and character:FindFirstChild("HumanoidRootPart")
		if other and (other.Position - root.Position).Magnitude <= ACTIVE_RANGE then return true end
	end
	return false
end

-- Parked: nobody near, so no AI, no pathfinding, no physics (the root is anchored; the server keeps owning it), just the
-- idle animation (each client also freezes far NPCs' animations, NpcCullingClient).
local function park(state)
	if state.parked then return end
	state.parked = true
	local root = state.npc:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = true end
	play(state, "Idle")
end

local function loop(state, all)
	task.wait(rng:NextNumber(0.5, 4)) -- don't all start at once
	while state.npc.Parent do
		-- (storyline, 1 Nov) a bully (attribute Bully) stands by his own table, arms ready, and never wanders off
		-- (StoryService seats him for a match and puts him back)
		if state.npc:GetAttribute("Bully") and require(ReplicatedStorage.Shared.Config.Story).On() then
			state.free = false
			park(state)
			task.wait(PARKED_CHECK)
			continue
		end
		-- nobody near (and not on a machine or held): parked until someone comes within ACTIVE_RANGE
		if not state.machine and os.clock() >= (state.holdUntil or 0) and not playerNear(state.npc) then
			park(state)
			task.wait(PARKED_CHECK)
			continue
		end
		state.parked = false
		-- never stay on the floor: stand back up
		local humState = state.humanoid:GetState()
		if humState == Enum.HumanoidStateType.FallingDown or humState == Enum.HumanoidStateType.Ragdoll or humState == Enum.HumanoidStateType.Physics then
			state.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if os.clock() < math.max(state.busyUntil or 0, state.holdUntil or 0) then
			task.wait(1)
		else
			state.free = false
			local roll = rng:NextNumber()
			local done
			if roll >= 0.58 and CORNERS[state.npc:GetAttribute("BossRoam") or ""] and rng:NextNumber() < 0.5 then
				done = cornerStand(state)
			elseif roll >= 0.58 and state.npc:GetAttribute("BossRoam") and rng:NextNumber() < 0.75 and #spots("Arena", state.gym) > 0 then
				done = arenaStand(state)
			elseif roll < 0.58 then
				done = train(state)
			elseif roll < 0.72 then
				done = goToSpot(state, "Water")
			elseif roll < 0.84 then
				done = chat(state, all)
			elseif roll < 0.92 then
				done = poseNow(state)
			else
				done = goToSpot(state, "Rest")
			end
			state.free = true
			task.wait(done and rng:NextNumber(1, 3) or 2)
		end
	end
end

------------------------------------------------------------------------
-- Coach and legends: idle animation + turn toward the nearest player
------------------------------------------------------------------------
local function lookAtPlayers(npc)
	-- only the idle animation runs here; the turn toward the player is done on each client every frame (NpcLookClient),
	-- because a server-side turn only updates a few times a second and looks laggy
	local tracks = loadTracks(npc)
	if tracks.Idle then tracks.Idle:Play() end
end

-- The regulars show what to aim for: every NPC has the Robloxian 2.0 body (NpcService) and muscle blobs grown to a preset
-- (pro gym big, starter gym medium), keeping their own clothes and hair.
local NPC_GROWTH = { Starter = 0.5, Pro = 0.9, Beach = 0.6, Powerlifting = 1.0, Strongman = 1.0, GoldenEra = 1.0 }

-- One regular is the giant (owner, 9 Oct): 8'0" (owner: taller than any player can get; players cap at 6'0") with the
-- mass monster physique, built like a maxed player (every muscle at 5.5x that Growth Spurt's goal, so every muscle is at its mass monster size; the
-- monster widths: shoulders, hips, arms, legs and torso depth; the V-Taper frame, the widest shoulders; the golden ratio
-- proportions like everyone).
-- (29 Nov review: Dante is bald, so the bare head read small next to the haired bosses: headBoost on top of the head rule)
local GIANT = { name = "Dante", heightInches = 69, -- (16 Dec: was 96; bosses under 6'0")
	 spurts = #GrowthSpurts.Stages, frame = "VTaper", shorts = "Black", headBoost = 1.10 }
-- (owner, 27 Oct: "in the powerlifting gym make almost every NPC like Dante (wide shoulders, huge, tall), and in the strongman
-- yard even bigger") giant regulars: Dante's mass monster body and V-taper at their own height, in their own clothes.
-- Vera stays a normal regular ("almost every").
-- (owner, 1 Nov: "the golden era gym npcs are so small") the Golden Era Gym is the late game (after the Strongman Yard):
-- its regulars are the biggest in town, Vince the biggest of all (the storyline's last bully, 9'6")
-- (29 Nov, owner: "benny is using old muscle meshes, use the new one and use the aesthetic muscle build. also fix his
-- clothes glitching") these giants are drawn at the aesthetic full look (look <= 1: the g100 stage meshes, not the puffy
-- mass monster gmon ones) and wear a game tank top + gym shorts instead of their classic Shirt / Pants images (those
-- stretched and tore over the giant muscle meshes)
-- (owner, 29 Nov: "yes, all bosses") every story boss, each in a tank in his own theme colour
local AESTHETIC_GIANTS = {
	-- (29 Nov review r1, ChatGPT + Gemini: "recoloured copies of one NPC", "dull tank colours") each boss: a saturated
	-- arcade tank colour (`color`, painted on the torso; `top` stays the kit id) and his own hair from the game's hair set
	Benny = { top = "TankGreen", shorts = "Black", color = "#1FD655", gear = { Wraps = { color = "#1FD655", trim = "#FFFFFF" }, Belt = { color = "#1FD655", trim = "#FFFFFF", metal = "#D9DCE0" } } }, -- (r4: one more cue on the first boss)
	Coral = { top = "TankTeal", shorts = "Black", color = "#00D8F0", gear = { Wraps = { color = "#00D8F0", trim = "#FFFFFF" }, Waistband = { color = "#00D8F0" }, Sleeves = { color = "#0B2A33", trim = "#00D8F0" } } },
	Dante = { top = "TankBlack", shorts = "Black", color = "#F2F2F2", gear = { Belt = { color = "#141418", trim = "#F6C75A", metal = "#F6C75A" }, Wraps = { color = "#141418", trim = "#F6C75A" } } }, -- (the rival in white: black read as one dark blob on his skin)
	Hank = { top = "TankRed", shorts = "Black", gear = { Belt = { color = "#C8102E", trim = "#FFFFFF", metal = "#D9DCE0" }, Wraps = { color = "#C8102E", trim = "#FFFFFF" } }, color = "#FF2442", hair = "Hair-Male-001-Blonde", hairTint = "#E6D1A1", tagLift = 0.55 }, -- (r6: hair from TrainerModels.PLViktor; the old buzzcut only existed on a Hall of Fame statue)
	Magnus = { top = "TankGrey", shorts = "Black", gear = { Straps = { color = "#4F7BB0", trim = "#FFFFFF" }, Sleeves = { color = "#1B2230", trim = "#4F7BB0" }, Waistband = { color = "#4F7BB0" } }, color = "#4F7BB0", hair = "Brown LongHair" },
	Vince = { top = "TankGold", shorts = "Black", gear = { Cuffs = { color = "#F6C75A", trim = "#FFF3C4" }, Waistband = { color = "#F6C75A" } }, color = "#FFD000", hair = "BrownCharmerHair" },
	Flint = { top = "TankOrange", shorts = "Black", gear = { Sleeves = { color = "#FF6A00", trim = "#16161A" }, Wraps = { color = "#16161A", trim = "#FF6A00" }, Waistband = { color = "#FF6A00" } }, color = "#FF6A00" }, -- (29 Nov: no hair, the remodelled hard hat covers his head)
	Ruby = { top = "TankPink", shorts = "Black", gear = { Wraps = { color = "#FF2E93", trim = "#FFFFFF" }, Belt = { color = "#FF2E93", trim = "#FFFFFF", metal = "#F6C75A" } }, color = "#FF2E93", hair = "LavanderHair" },
	Onyx = { top = "TankPurple", shorts = "Black", gear = { Belt = { color = "#1A0F2E", trim = "#8B3DFF", metal = "#F6C75A" }, Cuffs = { color = "#8B3DFF", trim = "#E9D9FF", glow = true }, Sleeves = { color = "#1A0F2E", trim = "#8B3DFF" } }, color = "#8B3DFF", hair = "Hair-Male-003-Black", tagLift = 0.55 },
}
-- (16 Dec, owner: "the bosses have to be different in characteristics like silvers gym bosses") the sound-alike gym-bro
-- parody bosses (Config/Story names; ids = the old save slots), each readable from far away: his own frame and muscle mix
-- (bias: x the full level per muscle id / group / all), skin, hair, tank colour, gear, a soft personal aura and his own pose.
-- Classic clothes only (tank + shorts), never shirtless; all under 6'0" (Config/Story height).
local PARODY = {
	-- SAM SULKY: soft wide bulk, grey tank, quiet
	Benny = { top = "TankGrey", shorts = "Black", color = "#8A9099", skin = "#F1C27D", frame = "Wide", pose = "Relaxed", aura = "#F2B35A",
		bias = { all = 0.9, Core = 0.5, Traps = 1, Quads = 1, Chest = 0.95 },
		gear = { Waistband = { color = "#5A5F66" } } },
	-- ZAZZ: lean V-taper, tiny waist, neon rave tank + glowing bracelets
	Coral = { top = "TankTeal", shorts = "Black", color = "#22F0E6", skin = "#C98B5B", frame = "VTaper", pose = "AbsAndThigh", aura = "#FF2BD6",
		hair = "Brown LongHair", bias = { all = 0.7, Lats = 0.95, SideDelts = 0.95, UpperChest = 0.9, Abs = 0.95, Obliques = 0.45, Legs = 0.65, Traps = 0.6 },
		gear = { Cuffs = { color = "#FF2BD6", trim = "#FFFFFF", glow = true }, Waistband = { color = "#FF2BD6" } } },
	-- CHRIS BUMSTEED: classic physique, tiny waist, black set with gold, slick black hair
	Dante = { top = "TankBlack", shorts = "Black", color = "#1B1B21", skin = "#E8B98E", frame = "VTaper", pose = "FrontLatSpread", aura = "#F6C75A",
		hair = "Hair-Male-003-Black", bias = { all = 0.85, Chest = 1, Lats = 1, Abs = 1, Obliques = 0.5, Quads = 0.95 },
		gear = { Belt = { color = "#141418", trim = "#F6C75A", metal = "#F6C75A" }, Wraps = { color = "#141418", trim = "#F6C75A" } } },
	-- ARNIE STRONGEGGER: Golden Era chest and arms, retro orange tank, red-and-white wristbands
	Hank = { top = "TankOrange", shorts = "Black", color = "#E07B22", skin = "#C68642", frame = "VTaper", pose = "FrontDoubleBiceps", aura = "#E8A33D",
		hair = "BrownCharmerHair", tagLift = 0.55, bias = { all = 0.85, Chest = 1, Biceps = 1, Lats = 0.95, Core = 0.8 },
		gear = { Wraps = { color = "#FFFFFF", trim = "#C8102E" }, Waistband = { color = "#C8102E" } } },
	-- JAY CUTTER: mass, huge legs, blue-and-black set, knee sleeves
	Magnus = { top = "TankGrey", shorts = "Black", color = "#1F5FD6", skin = "#E0AC69", frame = "Wide", pose = "BackDoubleBiceps", aura = "#3B82F6",
		hair = "Hair-Male-001-Blonde", hairTint = "#4A3420", bias = { all = 0.85, Legs = 1, Traps = 0.95, Core = 0.7 },
		gear = { Sleeves = { color = "#0E1626", trim = "#1F5FD6" }, Belt = { color = "#0E1626", trim = "#1F5FD6", metal = "#D9DCE0" } } },
	-- RONNIE COLDMAN: the biggest everywhere, Christmas red-and-white set, Santa hat, a frosty aura
	Onyx = { top = "TankRed", shorts = "Black", color = "#D3132E", skin = "#6B3E1F", frame = "Wide", pose = "MostMuscular", aura = "#BFE9FF", snow = true,
		hair = "SantaHat", drop = { "OnyxHeadgear" }, tagLift = 0.55, bias = { all = 1 },
		gear = { Wraps = { color = "#FFFFFF", trim = "#D3132E" }, Belt = { color = "#FFFFFF", trim = "#D3132E", metal = "#D9DCE0" } } },
	-- MIKE O'HURN (Riley's spot, the daily-workout helper): the friendly titan, red-and-black set, long hair
	Riley = { top = "TankRed", shorts = "Black", color = "#9E1220", frame = "Wide", aura = "#E0475A",
		bias = { all = 0.9, Shoulders = 1, Traps = 1, Chest = 1 },
		gear = { Sleeves = { color = "#111114", trim = "#9E1220" }, Straps = { color = "#111114", trim = "#9E1220" } } },
}
for id, look in pairs(PARODY) do AESTHETIC_GIANTS[id] = look end
GymGoerService.Looks = AESTHETIC_GIANTS

-- a soft personal glow on the boss (a dim light in his colour; RONNIE a few drifting snow sparkles), readable at range
local function bossAura(npc, a)
	if not a or not a.aura then return end
	local torso = npc:FindFirstChild("UpperTorso") or npc:FindFirstChild("Torso")
	if not (torso and torso:IsA("BasePart")) then return end
	local old = torso:FindFirstChild("BossAura")
	if old then old:Destroy() end
	local light = Instance.new("PointLight")
	light.Name = "BossAura"
	light.Color = Color3.fromHex(a.aura)
	light.Range = 9
	light.Brightness = 0.7
	light.Shadows = false
	light.Parent = torso
	if a.snow then
		local e = Instance.new("ParticleEmitter")
		e.Name = "BossSnow"
		e.Texture = "rbxassetid://122841645096125"
		e.Color = ColorSequence.new(Color3.fromHex("#E8F7FF"), Color3.fromHex(a.aura))
		e.LightEmission = 0.6
		e.Rate = 4
		e.Lifetime = NumberRange.new(1.4, 2.2)
		e.Speed = NumberRange.new(0.4, 1)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, -0.6, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new(0.2, 1)
		e.Parent = torso
	end
end

local function aestheticTop(a) return if a.color then Color3.fromHex(a.color) else Body.TopColor(a.top) end
-- a hair accessory from the game's own models (trainers, NPCs, hall statues), cloned onto the boss in place of his MessyHair
local function bossHair(npc, name, tint)
	if not name then return end
	-- (the trainer and statue models load their avatars at runtime: wait for the hair, off the giant build's thread; the
	-- boss template sits in StoryBullies by then, before any client copies it)
	task.spawn(function()
		local src
		for _ = 1, 360 do -- (29 Nov: up to 3 min, the trainers' avatars can load after 30 s; StoryClient's copies follow late swaps)
			for _, where in ipairs({ game:GetService("ReplicatedStorage"):FindFirstChild("TrainerModels"), workspace:FindFirstChild("NPCs"), game:GetService("ReplicatedStorage"):FindFirstChild("XmasItems") }) do -- (16 Dec: + XmasItems, RONNIE's Santa hat) -- (r6: not HallStatues: those are players' avatars and change per server)
				for _, a in ipairs(where and where:GetDescendants() or {}) do
					if a:IsA("Accessory") and a.Name == name then src = a break end
				end
				if src then break end
			end
			if src then break end
			task.wait(0.5)
		end
		local hum = npc:FindFirstChildOfClass("Humanoid")
		if not src or not hum then warn("[GymGoer] boss hair not found:", name) return end
		for _, a in ipairs(npc:GetChildren()) do
			if a:IsA("Accessory") and a.Name:lower():find("hair") then a:Destroy() end -- (by name: the bosses' headgear is a Hair-type accessory too)
		end
		local hair = src:Clone()
		-- (29 Nov) the trainer's head is player-sized; the boss's head grew with his height
		local srcHead, head = src.Parent and src.Parent:FindFirstChild("Head"), npc:FindFirstChild("Head")
		local r = if srcHead and head and srcHead:IsA("BasePart") and head:IsA("BasePart") then head.Size.Y / srcHead.Size.Y else 1
		if math.abs(r - 1) > 0.01 then
			for _, d in ipairs(hair:GetDescendants()) do
				if d:IsA("BasePart") then d.Size *= r
				elseif d:IsA("Attachment") then d.Position *= r
				elseif d:IsA("SpecialMesh") then d.Scale *= r end
			end
			local orig = hair:FindFirstChild("OriginalSize", true)
			if orig and orig:IsA("Vector3Value") then orig.Value *= r end
		end
		if tint then -- (review r6: darker hair reads better against the sky)
			for _, d in ipairs(hair:GetDescendants()) do
				if d:IsA("SurfaceAppearance") then d.Color = Color3.fromHex(tint) elseif d:IsA("BasePart") then d.Color = Color3.fromHex(tint) end
			end
		end
		hum:AddAccessory(hair)
	end)
end
-- (review r2, ChatGPT + Gemini: "signature accessories", "distinct gear on higher tiers") each boss's gear from the
-- shop gear set (Shared/Gear: belts, wraps, cuffs, straps, knee sleeves) in his colours; later bosses wear more of it.
-- GearClient re-fits it to the muscle meshes on screen (StoryLocal copies + the intro's Benny)
local function bossGear(npc, gear)
	if not gear then return end
	local Gear = require(game:GetService("ReplicatedStorage").Shared.Gear)
	for _, old in ipairs(npc:GetChildren()) do
		if old:IsA("Model") and old:GetAttribute("GearKind") then old:Destroy() end
	end
	for kind, colors in pairs(gear) do
		local ok, built = pcall(Gear.Build, npc, kind, colors)
		-- (review r3: "a clearer final-boss read") glow = the gear's main colour pieces in Neon (Onyx's violet cuffs)
		if ok and colors.glow then
			for _, model in ipairs(built) do
				for _, p in ipairs(model:GetDescendants()) do
					if p:IsA("BasePart") and p.Color == Color3.fromHex(colors.color) then p.Material = Enum.Material.Neon end
				end
			end
		end
	end
end
-- (review r1: "basic overhead names") the boss name plate: bigger, heavy weight, a thick dark outline
local function bossNameTag(npc, lift)
	local tag = npc:FindFirstChild("NameTag", true)
	local label = tag and tag:FindFirstChildWhichIsA("TextLabel")
	if not tag or not label then return end
	tag.Size = UDim2.fromScale(6.5, 0.8)
	tag.StudsOffset = Vector3.new(0, 3.3 + (lift or 0), 0) -- (5 Dec founder shift 5: at 4.6 Benny's tag floated 3 studs over his hair and sat on the EXP pill at spawn) -- (review r2-r5: clear of the hair and headgear; `lift` for tall hair/headgear)
	label.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	label.TextColor3 = Color3.new(1, 1, 1)
	local stroke = label:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Thickness, stroke.Color, stroke.Transparency = 3, Color3.fromHex("#0B0E14"), 0
	stroke.Parent = label
end
GIANT.aesthetic = AESTHETIC_GIANTS[GIANT.name] -- (Dante: the GIANT path below, already bald in gym shorts)
local GYM_GIANTS = { Tank = 94, Hank = 96, Bruno = 104, Magnus = 108, Gunnar = 100, Vince = 114, Dolores = 106, Gina = 104, Sal = 108 }
-- (storyline, 1 Nov, owner: "the bully = the BIGGEST person in each gym") every bully at his Config/Story height: Benny
-- 6'6", Coral 6'0", Hank 8'6" (bigger than Dante); Dante stays the GIANT below
do
	local Story = require(ReplicatedStorage.Shared.Config.Story)
	for _, bully in ipairs(Story.Bullies) do
		if bully.id ~= "Dante" then GYM_GIANTS[bully.id] = bully.height end
	end
end
-- (prompt 72, owner: "the npcs in strongman yard should have alter 2+ skins and also there should be atleast 3 npcs in
-- there" / "the npcs shirt look ripped through and skin is showing") the yard's regulars are shirtless strongmen in an
-- Alter skin (Config/Alters number): Granite, Iron, Bronze
local YARD_ALTERS = { Bruno = 8, Magnus = 12, Gunnar = 11 }
-- Coach Dex (owner, 14-15 Oct: built like Dante, clearly the boss): 7'6" (about 1.2x a grown player), the same mass monster
-- physique, shirtless in black gym shorts, bald, warm brown skin, our own stern bearded face (a classic head with the
-- face image: the body's dynamic head has none). Posed leaning on his counter by CoachDexClient.
local COACH = { heightInches = 72, -- (16 Dec, owner: "make coach dex 6'0 too": 72 = a 6'0" player on the same stage body; was 88 = 7'0")
	 spurts = #GrowthSpurts.Stages, frame = "VTaper", shorts = "Black",
	skin = Color3.fromHex("#7A4A25"), face = "rbxassetid://116883309844476" }
local function giantData(spec)
	local goal = GrowthSpurts.GetGoal(spec.spurts)
	local level = math.ceil(Muscles.LevelFromXp(Muscles.Look.MonsterAt * 1.1 * Muscles.CumXp(goal)))
	if spec.aesthetic then level = math.floor(Muscles.LevelFromXp(1.95 * Muscles.CumXp(goal))) end -- (the full look ~0.997: 2x the goal = 1.0)
	local muscles = {}
	-- (16 Dec, parody bosses) each boss his own muscle mix: bias x the full level per muscle id / group / all (never above it)
	local bias = spec.aesthetic and spec.aesthetic.bias
	for _, muscle in ipairs(Muscles.List) do
		local k = if bias then (bias[muscle.id] or bias[muscle.group] or bias.all or 1) else 1
		muscles[muscle.id] = { level = math.max(1, math.floor(level * math.min(k, 1))), xp = 0 }
	end
	-- heightInches: the same width formula as players (BodyService.WidthFactors), at his own height, with no cap
	-- (29 Nov, owner: "aesthetic build dont have the same width and depth as mass monster") lookGoal: the widths read the
	-- same goal as the levels, so monsters reach Body.Widths.MassMonster and aesthetic giants stay on Maxed
	return { growthSpurts = spec.spurts, heightInches = spec.heightInches, muscles = muscles, genetics = { frame = (spec.aesthetic and spec.aesthetic.frame) or spec.frame }, lookGoal = goal }
end

-- a face image on a classic Roblox head welded over the dynamic head (like the trainers, TrainerService)
-- (2 Nov) NpcService.ClassicFace now (every NPC has one; this refits it after the giant's resize and sets his face)
local function classicFace(npc, texture: string?)
	NpcService.ClassicFace(npc, texture)
end

-- (29 Nov) the bosses' part-built headgear is welded to the head (WeldConstraint), so it doesn't follow the head when
-- it grows with height: remember each piece's size and offset from the head, then scale both by the head's growth
local function snapWeldedHeadgear(npc)
	local head = npc:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return nil end
	local snap = { head = head.Size.Y, parts = {} }
	for _, acc in ipairs(npc:GetChildren()) do
		local handle = acc:IsA("Accessory") and acc:FindFirstChild("Handle")
		-- (29 Nov) the remodelled meshes (Flint's hard hat) are a Model welded to the head, built to fit exactly: no lift
		local exact = acc:IsA("Model") and acc:GetAttribute("ExactFit") == true
		if exact or (handle and not handle:FindFirstChildWhichIsA("Attachment")) then
			for _, p in ipairs(acc:GetDescendants()) do
				if p:IsA("BasePart") then
					local mesh = p:FindFirstChildOfClass("SpecialMesh")
					table.insert(snap.parts, { part = p, size = p.Size, rel = head.CFrame:ToObjectSpace(p.CFrame), mesh = mesh, scale = mesh and mesh.Scale, exact = exact })
				end
			end
		end
	end
	return snap
end
local function refitWeldedHeadgear(npc, snap)
	local head = npc:FindFirstChild("Head")
	if not (snap and #snap.parts > 0 and head) then return end
	local r = head.Size.Y / snap.head
	-- (review: scaled in place the brim came down over the eyes on the classic face) lift by the head's growth too
	local lift = (head.Size.Y - snap.head) * 1.0 -- (review r9: 1.15 perched the hard hat)
	local welds = {}
	for _, e in ipairs(snap.parts) do
		for _, w in ipairs(e.part:GetChildren()) do
			if w:IsA("WeldConstraint") and w.Enabled then w.Enabled = false; table.insert(welds, w) end
		end
	end
	for _, e in ipairs(snap.parts) do
		e.part.Size = e.size * r
		if e.mesh then e.mesh.Scale = e.scale * r end
		e.part.CFrame = head.CFrame * (CFrame.new(e.rel.Position * r + Vector3.new(0, if e.exact then 0 else lift, 0)) * e.rel.Rotation)
	end
	for _, w in ipairs(welds) do w.Enabled = true end
end

local function makeGiant(npc, spec)
	spec = spec or GIANT
	local data = giantData(spec)
	-- (29 Nov, owner: "their head is small too, unlike players head when they get taller") the player's head rule for this height
	local gearSnap = snapWeldedHeadgear(npc)
	NpcService.ApplyBody(npc, spec.heightInches / BodyShape.BaseHeight, 1) -- (17 Dec, owner rule: the head is the same size at every stage and height)
	refitWeldedHeadgear(npc, gearSnap)
	BodyService.ApplyFrame(npc, data, true) -- (4 Nov: an NPC keeps his full mass monster legs; players' are drawn at 80%)
	-- (ApplyBody turned the NPC's automatic scaling off, so no client rebuilds him from his height scale; MuscleClient still
	-- puts the server's exact sizes back if anything does)
	local f = BodyService.WidthFactors(data, true)
	npc:SetAttribute("BodyWidths", string.format("%.3f,%.3f,%.3f,%.3f,%.3f", f.shoulders, f.hips, f.arms, f.legs, f.depth))
	local lift = BodyShape.ApplyProportions(npc, true)
	if lift ~= 0 then npc:PivotTo(npc:GetPivot() + Vector3.new(0, lift, 0)) end
	local levels = BodyService.LevelsOf(data)
	-- (29 Nov, owner: bosses "dont have muscle") LevelsOf's goal is the Alter goal at max spurts (218), which drew every
	-- giant at 0.427 instead of a mass monster: use the spurt goal the levels were made from
	npc:SetAttribute("MuscleG", BodyService.EncodeLevels(levels, GrowthSpurts.GetGoal(spec.spurts)))
	npc:SetAttribute("Giant", true)
	-- (27 Oct) the gym giants keep their own clothes and hair (only the body is Dante's)
	if spec.keepLook then
		-- (prompt 72) a yard regular: no shirt (a classic shirt image tore open on the giant body), an Alter skin
		if spec.alter then
			for _, item in ipairs(npc:GetChildren()) do
				if item:IsA("Shirt") or item:IsA("ShirtGraphic") then item:Destroy() end
			end
			local Alters = require(ReplicatedStorage.Shared.Config.Alters)
			npc:SetAttribute("Top", "TankBlack") -- (29 Oct, owner: no shirtless bodies anywhere in a kids' game)
			npc:SetAttribute("Alter", Alters.SkinName(spec.alter))
			npc:SetAttribute("AlterNumber", spec.alter)
		end
		if spec.aesthetic then
			local head = npc:FindFirstChild("Head")
			if spec.aesthetic.skin and head and head:IsA("BasePart") then head.Color = Color3.fromHex(spec.aesthetic.skin) end
			for _, name in ipairs(spec.aesthetic.drop or {}) do
				local gone = npc:FindFirstChild(name)
				if gone then gone:Destroy() end
			end
			local skin = head and head:IsA("BasePart") and head.Color or Color3.fromHex("#E0A878")
			for _, item in ipairs(npc:GetChildren()) do
				if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("BodyColors") then item:Destroy() end
			end
			local top, shorts = aestheticTop(spec.aesthetic), Body.ShortsColor(spec.aesthetic.shorts)
			for _, part in ipairs(npc:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.Color = if part.Name == "UpperTorso" or part.Name == "Torso" then top
						elseif part.Name == "LowerTorso" or part.Name:find("UpperLeg") or part.Name:find(" Leg") then shorts else skin
				end
			end
			npc:SetAttribute("SkinColor", skin)
			npc:SetAttribute("Top", spec.aesthetic.top)
			npc:SetAttribute("Shorts", spec.aesthetic.shorts)
			bossHair(npc, spec.aesthetic.hair, spec.aesthetic.hairTint)
			bossGear(npc, spec.aesthetic.gear)
			bossNameTag(npc, spec.aesthetic.tagLift)
			bossAura(npc, spec.aesthetic)
		end
		for _, item in ipairs(npc:GetChildren()) do
			local handle = item:IsA("Accessory") and item:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then handle.CanCollide, handle.CanQuery, handle.CanTouch = false, false, false end
		end
		-- (owner, 2 Nov: "one guy dont have face": the alter skin wiped the dynamic head's face) a classic head with a face
		classicFace(npc, spec.face or npc:GetAttribute("FaceTexture"))
		return
	end
	-- shirtless in the game's black gym shorts, bald (owner, 9 Oct). NPC muscles take their colors from the body parts
	-- (MuscleClient): the torso and arms in the skin color (so every muscle wears the skin texture stage: the mass monster
	-- one at his look), the hips and thighs in the shorts color, bare calves and
	-- bare feet (owner, 23 Oct: no shoes).
	for _, item in ipairs(npc:GetChildren()) do
		if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
			item:Destroy()
		elseif item:IsA("Accessory") and (item.AccessoryType == Enum.AccessoryType.Hair or string.find(item.Name, "Hair")) then
			item:Destroy()
		end
	end
	local head = npc:FindFirstChild("Head")
	if spec.skin and head and head:IsA("BasePart") then head.Color = spec.skin end
	if spec.aesthetic and spec.aesthetic.skin and head and head:IsA("BasePart") then head.Color = Color3.fromHex(spec.aesthetic.skin) end
	local skin = head and head:IsA("BasePart") and head.Color or Color3.fromHex("#8D5524")
	local shorts = Body.ShortsColor(spec.shorts)
	local paint = {
		UpperTorso = skin, RightUpperArm = skin, LeftUpperArm = skin, RightLowerArm = skin, LeftLowerArm = skin,
		RightHand = skin, LeftHand = skin, RightLowerLeg = skin, LeftLowerLeg = skin, RightFoot = skin, LeftFoot = skin,
		LowerTorso = shorts, RightUpperLeg = shorts, LeftUpperLeg = shorts,
		-- (16 Dec, R6 switch) the R6 parts: whole limbs, so the legs take the shorts colour like the thighs
		Torso = skin, ["Right Arm"] = skin, ["Left Arm"] = skin, ["Right Leg"] = shorts, ["Left Leg"] = shorts,
	}
	for name, color in pairs(paint) do
		local part = npc:FindFirstChild(name)
		if part and part:IsA("BasePart") then part.Color = color end
	end
	npc:SetAttribute("SkinColor", skin)
	if spec.aesthetic and spec.aesthetic.top then -- (29 Nov) his boss tank top over the shirtless paint
		local torso = npc:FindFirstChild("UpperTorso") or npc:FindFirstChild("Torso") -- (16 Dec) R6: Torso
		if torso and torso:IsA("BasePart") then torso.Color = aestheticTop(spec.aesthetic) end
		-- (review r1) his BodyColors repainted the torso black over the tank (the parts are painted above)
		local bc = npc:FindFirstChildOfClass("BodyColors")
		if bc then bc:Destroy() end
		bossGear(npc, spec.aesthetic.gear)
		bossNameTag(npc, spec.aesthetic.tagLift)
		bossHair(npc, spec.aesthetic.hair, spec.aesthetic.hairTint) -- (16 Dec: CHRIS BUMSTEED's slick hair)
		bossAura(npc, spec.aesthetic)
		npc:SetAttribute("Top", spec.aesthetic.top)
	end
	-- (29 Oct, playtest: kids' game, no shirtless muscle bodies; a tank top paints the torso like the players' tops)
	npc:SetAttribute("Top", spec.top or (if npc.Name == "Coach Dex" then "TankRed" else "TankBlack"))
	npc:SetAttribute("Shorts", spec.shorts)
	classicFace(npc, spec.face) -- (refit after the resize; his own face, else the one he has)
	for _, item in ipairs(npc:GetChildren()) do
		local handle = item:IsA("Accessory") and item:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") then handle.CanCollide, handle.CanQuery, handle.CanTouch = false, false, false end
	end
end

-- (owner, 23 Oct) the dialog portrait's own copy of Dex: ReplicatedStorage.CoachPortrait, plain (every client dresses it with
-- his muscle stages: Shared/UI/CoachPortrait). The portraits used to copy the live NPC, which far away shows the plain body
-- (MuscleClient LOD) or isn't streamed in. At his full size, his pivot at the origin facing -Z, anchored, no tags / prompts /
-- labels / scripts (so nothing looking for the Coach finds the copy).
local function publishPortrait(npc)
	local old = ReplicatedStorage:FindFirstChild("CoachPortrait")
	if old then old:Destroy() end
	npc.Archivable = true
	for _, d in ipairs(npc:GetDescendants()) do d.Archivable = true end
	local copy = npc:Clone()
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") or d:IsA("BillboardGui") or d:IsA("Sound") then
			d:Destroy()
		else
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			end
			for _, tag in ipairs(CollectionService:GetTags(d)) do CollectionService:RemoveTag(d, tag) end
		end
	end
	for _, tag in ipairs(CollectionService:GetTags(copy)) do CollectionService:RemoveTag(copy, tag) end
	copy.Name = "CoachPortrait"
	copy:PivotTo(CFrame.new())
	copy.Parent = ReplicatedStorage
end

-- Coach Dex: the giant's body at his own height, anchored behind his counter (Quests.CoachSpot); no animation track:
-- every client poses him (CoachDexClient: leaning, breathing, looking at you, nod, point)
local function makeCoach(npc)
	makeGiant(npc, COACH)
	local root = npc:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = true end
	local spot = Quests.CoachSpot
	npc:PivotTo(CFrame.new(spot.Position.X, npc:GetPivot().Position.Y, spot.Position.Z) * spot.Rotation)
	-- anchored, so no physics stands him up after the new body: put his soles on the floor under him (a few frames
	-- later: the parts under an anchored root only move to their new joints on the next physics steps)
	for _ = 1, 3 do RunService.Heartbeat:Wait() end
	local lowest = math.huge
	for _, name in ipairs({ "LeftFoot", "RightFoot", "Left Leg", "Right Leg" }) do -- (16 Dec) R6: the whole leg is the sole
		local foot = npc:FindFirstChild(name)
		if foot and foot:IsA("BasePart") then lowest = math.min(lowest, foot.Position.Y - foot.Size.Y / 2) end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { npc }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(spot.Position + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), params)
	local floorY = if hit then hit.Position.Y else spot.Position.Y
	if lowest < math.huge then npc:PivotTo(npc:GetPivot() + Vector3.new(0, floorY - lowest, 0)) end
	local ok, err = pcall(publishPortrait, npc)
	if not ok then warn("[GymGoerService] Coach portrait copy:", err) end
end

-- a gym giant's body (also the visiting legends, LegendService), with his soles put on the floor below
function GymGoerService.MakeGiant(npc, spec)
	-- (1 Nov, owner: "dante is in the ground": Dante stands still as a bully now, anchored, so physics never stood his
	-- grown body up; every giant, Dante too, gets his soles put on the floor below)
	local root = npc:FindFirstChild("HumanoidRootPart")
	local wasAnchored = root and root.Anchored
	if root then root.Anchored = true end
	makeGiant(npc, spec)
	-- (the body grew around the root: an anchored NPC isn't stood up by physics, so his feet sank into the floor and the
	-- first step flung him out of the world; put his soles on the floor, like Coach Dex)
	for _ = 1, 3 do RunService.Heartbeat:Wait() end
	local lowest = math.huge
	for _, name in ipairs({ "LeftFoot", "RightFoot", "Left Leg", "Right Leg" }) do -- (16 Dec) R6: the whole leg is the sole
		local foot = npc:FindFirstChild(name)
		if foot and foot:IsA("BasePart") then lowest = math.min(lowest, foot.Position.Y - foot.Size.Y / 2) end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { npc, Workspace:FindFirstChild("NPCs") }
	params.RespectCanCollide = true
	local at = npc:GetPivot().Position
	local hit = Workspace:Raycast(at + Vector3.new(0, 12, 0), Vector3.new(0, -30, 0), params)
	if hit and lowest < math.huge then npc:PivotTo(npc:GetPivot() + Vector3.new(0, hit.Position.Y - lowest, 0)) end
	if root then root.Anchored = wasAnchored end
end

local function dressNpc(npc, gym)
	local hum = npc:FindFirstChildOfClass("Humanoid")
	-- regulars never fall over or ragdoll (falling over froze them on the floor). Getting up stays ON, so one that does tip
	-- over can always stand up again.
	if hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
	end
	-- the Robloxian 2.0 body, only if the place doesn't already have it (re-applying a body knocks a standing NPC over)
	local ok, desc = false, nil
	if hum then ok, desc = pcall(hum.GetAppliedDescription, hum) end
	if not ok or not desc or desc.Torso ~= Body.Parts.Torso then NpcService.ApplyBody(npc) end
	if hum then
		for _, part in ipairs(npc:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Name ~= "UpperTorso" and part.Name ~= "LowerTorso" and part.Name ~= "Torso" then part.CanCollide = false end
		end
	end
	-- PoseController poses every character tagged "Poser" that gets the "Pose" attribute (regulars strike poses now and then)
	CollectionService:AddTag(npc, "Poser")
	local giantSpec = nil
	if npc.Name == GIANT.name and CollectionService:HasTag(npc, "GymNpc") then
		giantSpec = GIANT
	elseif GYM_GIANTS[npc.Name] and CollectionService:HasTag(npc, "GymNpc") then
		giantSpec = { name = npc.Name, heightInches = GYM_GIANTS[npc.Name], spurts = #GrowthSpurts.Stages, frame = "VTaper", keepLook = true, aesthetic = AESTHETIC_GIANTS[npc.Name],
			alter = if npc:GetAttribute("Gym") == "Strongman" then YARD_ALTERS[npc.Name] else nil }
	end
	if giantSpec then
		GymGoerService.MakeGiant(npc, if giantSpec == GIANT then nil else giantSpec)
		return
	end
	if CollectionService:HasTag(npc, "Coach") then
		makeCoach(npc)
		return
	end
	NpcService.FreezeScale(npc) -- (no automatic rescale on any client: the server's shape is the only one)
	-- (owner, 2 Nov: warped / blended / missing faces) a classic head with a real face over the dynamic head; Studio
	-- attribute "FaceTexture" (an image id) gives a regular his own face, else Roblox's classic smile
	NpcService.ClassicFace(npc, npc:GetAttribute("FaceTexture"))
	-- the clients draw the muscles from this number (muscle v7), grown to the gym's preset
	npc:SetAttribute("MuscleG", BodyService.EncodeShare(NPC_GROWTH[gym] or NPC_GROWTH.Starter))
end

-- A player talks to a regular (a rival's challenge card): he stops walking for `seconds` and faces `point` (on a machine
-- he just keeps lifting there). Doesn't stop what he's doing otherwise.
function GymGoerService.Hold(npc, seconds: number, point: Vector3?)
	local state = states[npc]
	if not state then return end
	state.holdUntil = os.clock() + seconds
	state.holdFace = point
	if not state.machine and point and npc:FindFirstChild("HumanoidRootPart") and npc.HumanoidRootPart.Anchored then
		faceToward(npc, point) -- (standing still: turn now)
	end
end

-- (16 Dec 2026, R6 switch list, map rows) while Config.Rig says "R6", every R15 gym regular and Coach Dex is rebuilt as
-- an R6 body at server start, before he is dressed: Roblox's R6 rig from his own HumanoidDescription, his clothes /
-- accessories / attributes / tags / prompts / name tags copied over, his root and soles where they were. Config.Rig
-- "R15" (or missing) = nothing changes. Once the switch is final, convert the place's NPC models in Edit and drop this.
local function rigMode(): string
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local cfg = shared and shared:FindFirstChild("Config")
	if not cfg then return "R15" end
	local m = cfg:FindFirstChild("Rig")
	if m and m:IsA("ModuleScript") then
		local ok, v = pcall(require, m)
		if ok and type(v) == "string" then return v end
		if ok and type(v) == "table" then return v.Rig or v.Type or v.Mode or "R15" end
	elseif m and m:IsA("StringValue") then
		return m.Value
	end
	return cfg:GetAttribute("Rig") or "R15"
end
local R6_KEEP_IN_PART = { ProximityPrompt = true, BillboardGui = true, Sound = true, ParticleEmitter = true }
local function toR6(npc: Model): Model
	local hum = npc:FindFirstChildOfClass("Humanoid")
	if not hum or hum.RigType == Enum.HumanoidRigType.R6 then return npc end
	local ok, desc = pcall(hum.GetAppliedDescription, hum)
	if not ok or not desc then desc = Instance.new("HumanoidDescription") end
	local new = game:GetService("Players"):CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
	for _, d in ipairs(new:GetChildren()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Accessory") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("BodyColors") then d:Destroy() end
	end
	local nh = new:FindFirstChildOfClass("Humanoid")
	for _, prop in ipairs({ "DisplayName", "DisplayDistanceType", "NameDisplayDistance", "HealthDisplayType", "WalkSpeed", "JumpPower", "AutoRotate" }) do
		pcall(function() (nh :: any)[prop] = (hum :: any)[prop] end)
	end
	for _, c in ipairs(npc:GetChildren()) do
		if c:IsA("Accessory") then
			local a = c:Clone()
			pcall(nh.AddAccessory, nh, a)
		elseif c:IsA("Clothing") or c:IsA("ShirtGraphic") or c:IsA("BodyColors") then
			c:Clone().Parent = new
		elseif not c:IsA("BasePart") and not c:IsA("Humanoid") and not c:IsA("LuaSourceContainer") then
			c:Clone().Parent = new -- folders, values, models welded on later are rebuilt by dressNpc anyway
		end
	end
	for _, name in ipairs({ "Head", "HumanoidRootPart" }) do
		local op, np = npc:FindFirstChild(name), new:FindFirstChild(name)
		if op and np then
			for _, d in ipairs(op:GetChildren()) do
				if R6_KEEP_IN_PART[d.ClassName] then d:Clone().Parent = np end
			end
		end
	end
	local headColor = npc:FindFirstChild("Head") and npc.Head.Color
	if headColor and not new:FindFirstChildOfClass("BodyColors") then
		for _, p in ipairs(new:GetChildren()) do if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Color = headColor end end
	end
	for k, v in pairs(npc:GetAttributes()) do new:SetAttribute(k, v) end
	for _, t in ipairs(CollectionService:GetTags(npc)) do CollectionService:AddTag(new, t) end
	local oldRoot, newRoot = npc:FindFirstChild("HumanoidRootPart"), new:FindFirstChild("HumanoidRootPart")
	if oldRoot and newRoot then
		new:PivotTo(oldRoot.CFrame * newRoot.CFrame:ToObjectSpace(new:GetPivot()))
		newRoot.Anchored = oldRoot.Anchored
	end
	local ocf, osz = npc:GetBoundingBox()
	local ncf, nsz = new:GetBoundingBox()
	new:PivotTo(new:GetPivot() + Vector3.new(0, (ocf.Y - osz.Y / 2) - (ncf.Y - nsz.Y / 2), 0))
	new.Name = npc.Name
	local parent = npc.Parent
	npc:Destroy()
	new.Parent = parent
	return new
end

function GymGoerService.Start()
	local npcs = Workspace:WaitForChild("NPCs", 10)
	if not npcs then return end
	local all = {}
	if rigMode() == "R6" then
		for _, tag in ipairs({ "GymNpc", "Coach" }) do
			for _, npc in ipairs(CollectionService:GetTagged(tag)) do
				if npc:IsA("Model") then
					local ok, err = pcall(toR6, npc)
					if not ok then warn("[GymGoerService] R6 rebuild", npc:GetFullName(), err) end
				end
			end
		end
	end
	for _, npc in ipairs(CollectionService:GetTagged("GymNpc")) do
		local humanoid = npc:FindFirstChildOfClass("Humanoid")
		if humanoid and npc:GetAttribute("Gym") then
			local state = { npc = npc, humanoid = humanoid, gym = npc:GetAttribute("Gym"), tracks = loadTracks(npc), free = true }
			table.insert(all, state)
			states[npc] = state
		end
	end
	MachineService.OnNpcEvicted(function(npc)
		for _, state in ipairs(all) do
			if state.npc == npc then state.machine = nil end
		end
	end)
	-- dress first (body, muscles, no falling), then start walking
	for _, state in ipairs(all) do
		task.spawn(function()
			pcall(dressNpc, state.npc, state.gym)
			loop(state, all)
		end)
	end
	for _, coach in ipairs(CollectionService:GetTagged("Coach")) do
		task.spawn(function()
			local ok, err = pcall(dressNpc, coach, "Pro")
			if not ok then warn("[GymGoerService] Coach Dex:", err) end
		end)
	end
	CollectionService:GetInstanceAddedSignal("Legend"):Connect(lookAtPlayers)
	-- (16 Dec, owner: "riley should be changed to a reference too") the daily-workout helper is MIKE O'HURN, the friendly
	-- titan: the boss build (his frame, mix, red-and-black set), standing where Riley stood
	local npcs = Workspace:FindFirstChild("NPCs")
	local helper = npcs and npcs:FindFirstChild("Riley")
	if helper then
		task.spawn(function()
			local ok, err = pcall(GymGoerService.MakeGiant, helper, { name = "Riley", heightInches = 71, spurts = #GrowthSpurts.Stages, frame = "Wide",
				keepLook = true, aesthetic = AESTHETIC_GIANTS.Riley })
			if not ok then warn("[GymGoerService] Riley/Mike:", err) end
		end)
	end
end

return GymGoerService

