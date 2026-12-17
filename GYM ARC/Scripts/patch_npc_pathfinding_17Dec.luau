-- patch_npc_pathfinding_17Dec (owner: "The pathfinding sucks"): installs Server.NpcPath and points GymGoerService's
-- walking, spots, chat, machine choice and boss behaviour at it. Run in Studio Edit (execute_luau); idempotent.
local NPCPATH_SOURCE = ...
local SSS = game.ServerScriptService.Server
local log = {}

-- 1) the module
local mod = SSS:FindFirstChild("NpcPath") or Instance.new("ModuleScript")
mod.Name = "NpcPath"
mod.Source = NPCPATH_SOURCE
mod.Parent = SSS
table.insert(log, "NpcPath installed")

-- 2) GymGoerService
local gg = SSS.GymGoerService
local s = gg.Source
if s:find("NpcPath", 1, true) then return "already patched" end
local backup = gg:Clone() backup.Name = "GymGoerService_Before17DecPath" backup.Parent = game.ServerStorage
local function rep(a, b)
	local i, j = s:find(a, 1, true)
	assert(i, "not found: " .. a:sub(1, 80))
	s = s:sub(1, i - 1) .. b .. s:sub(j + 1)
end
local function cut(fromText, toText, b) -- replace from the start of fromText to the end of toText
	local i = s:find(fromText, 1, true) assert(i, "nf from: " .. fromText:sub(1, 60))
	local _, j = s:find(toText, i, true) assert(j, "nf to: " .. toText:sub(1, 60))
	s = s:sub(1, i - 1) .. b .. s:sub(j + 1)
end

-- walking -> NpcPath
cut("local function computePath(from: Vector3, target: Vector3)", [[	setWalking(npc, false)
	return arrived
end]], [[-- (17 Dec, owner: "The pathfinding sucks") all planning and walking is NpcPath now: body-sized agents, equipment boxes
-- off-limits, a cap on path computations, smooth waypoints, give way to NPCs / players, never stopping on stairs
local NpcPath = require(script.Parent.NpcPath)
local function walkLeg(state, target)
	local npc, humanoid = state.npc, state.humanoid
	if not npc:FindFirstChild("HumanoidRootPart") then return false end
	setWalking(npc, true)
	play(state, "Walk")
	local holding = false
	local arrived = NpcPath.Walk(npc, humanoid, target, { onPause = function()
		-- someone is talking to him (Hold): stand, face them, then walk on
		local on = os.clock() < (state.holdUntil or 0)
		if on and not holding then
			holding = true
			play(state, "Idle")
			if state.holdFace then faceToward(npc, state.holdFace) end
		elseif not on and holding then
			holding = false
			play(state, "Walk")
		end
		return on
	end })
	if not arrived then
		-- (never left standing on a stair flight: finish the flight)
		local root = npc:FindFirstChild("HumanoidRootPart")
		local exit = root and NpcPath.StairExit(root.Position)
		if exit then NpcPath.Walk(npc, humanoid, exit) end
	end
	play(state, "Idle")
	setWalking(npc, false)
	return arrived
end]])
-- smooth turn on the spot (was a one-frame snap)
rep([[	if (flat - root.Position).Magnitude > 0.1 then npc:PivotTo(CFrame.lookAt(root.Position, flat)) end]], [[	if (flat - root.Position).Magnitude > 0.1 then
		-- (17 Dec) a short eased turn, not a snap
		local from, to = npc:GetPivot(), CFrame.lookAt(root.Position, flat)
		local offset = root.CFrame:ToObjectSpace(from)
		local start = root.CFrame
		for i = 1, 6 do
			local a = i / 6
			a = a * a * (3 - 2 * a)
			npc:PivotTo(start:Lerp(to, a) * offset)
			task.wait(0.05)
		end
	end]])
table.insert(log, "walkLeg -> NpcPath.Walk")

-- stairs: each NPC keeps his own lane on a flight (no single-file pile-up at the top / foot)
rep([[		if route then
			for _, point in ipairs(route) do
				if not walkLeg(state, point) then return false end
			end
		end]], [[		if route then
			-- (17 Dec) his own lane: -1.4 / 0 / +1.4 studs across the flight, from his name
			local along = (route[#route] - route[1]) * Vector3.new(1, 0, 1)
			local across = if along.Magnitude > 0.1 then along.Unit:Cross(Vector3.yAxis) else Vector3.zero
			local h = 0
			for c in state.npc.Name:gmatch(".") do h += string.byte(c) end
			local lane = across * ((h % 3) - 1) * 1.4
			for _, point in ipairs(route) do
				if not walkLeg(state, point + lane) then return false end
			end
		end]])
table.insert(log, "stair lanes")

-- machines: never one another NPC is heading to / standing at; bosses only near home
rep([[local function train(state)
	local gym = state.gym
	local options = {}
	for _, model in ipairs(gymMachines(gym)) do
		if MachineService.IsFree(model) and not reserved[model] and not playerWants(model) then table.insert(options, model) end
	end]], [[local function train(state, near: Vector3?, radius: number?)
	local gym = state.gym
	local options = {}
	for _, model in ipairs(gymMachines(gym)) do
		if MachineService.IsFree(model) and not reserved[model] and not playerWants(model)
			and (not near or ((model:GetPivot().Position - near) * Vector3.new(1, 0, 1)).Magnitude < (radius or 30)) then
			table.insert(options, model)
		end
	end]])
rep([[			if #pit > 0 then model = pit[rng:NextInteger(1, #pit)] end]], [[			if #pit > 0 and not near then model = pit[rng:NextInteger(1, #pit)] end]])
rep([[	local approach = model:GetPivot() * CFrame.new(Poses[machine.pose].exit)
	local arrived = walkTo(state, approach.Position)]], [[	local approach = model:GetPivot() * CFrame.new(Poses[machine.pose].exit)
	if NpcPath.Taken(approach.Position, state.npc) then reserved[model] = nil return false end -- (17 Dec: someone stands there)
	local arrived = walkTo(state, approach.Position)]])
table.insert(log, "train: free + near home")

-- spots: a free one only (no two NPCs on one water / rest / arena spot)
rep([=[	local list = spots(kind, state.gym)
	if #list == 0 then return false end
	local spot = list[rng:NextInteger(1, #list)]]=], [=[	local list = {}
	for _, sp in ipairs(spots(kind, state.gym)) do
		if not NpcPath.Taken(sp.Position, state.npc) then table.insert(list, sp) end -- (17 Dec: free spots only)
	end
	if #list == 0 then return false end
	local spot = list[rng:NextInteger(1, #list)]]=])
rep([[	local list = spots("Chat", state.gym)
	if not partner or #list == 0 then return false end]], [[	local list = {}
	for _, sp in ipairs(spots("Chat", state.gym)) do
		if not NpcPath.Taken(sp.Position, state.npc) then table.insert(list, sp) end -- (17 Dec)
	end
	if not partner or #list == 0 then return false end]])
table.insert(log, "spots: free only")

-- bosses: JAY CUTTER takes the free BarryWheelz corner; corners snap to the floor
rep([[local CORNERS = { Benny = "SamSulky", Coral = "Zazz", Hank = "ArnieStrongegger", Onyx = "RonnieColdman" }]],
	[[local CORNERS = { Benny = "SamSulky", Coral = "Zazz", Hank = "ArnieStrongegger", Onyx = "RonnieColdman", Magnus = "BarryWheelz" } -- (17 Dec: JAY CUTTER gets the free corner)]])
rep([[	return c + out * 5
end]], [[	local at = c + out * 5
	return NpcPath.Floor(at) or at -- (17 Dec: on the floor, not at the props' middle height)
end]])

-- boss turn: stays at / near HIS corner (no gym-wide roaming)
rep([[local function playerNear(npc): boolean]], [[-- (17 Dec, owner: "The pathfinding sucks": bosses crowded the pit stairs) a boss lives at HIS corner (or, with none, where
-- he spawned): calm idle, his pose, short walks of a few studs, and his signature lift only on a machine within 30 studs
local function bossHome(state)
	if state.home then return state.home end
	local at = cornerAt(state.npc:GetAttribute("BossRoam")) or state.spawnAt
	if at then at = NpcPath.Floor(at, state.npc) or at end
	state.home = at
	return at
end
local function bossTurn(state)
	local home = bossHome(state)
	local root = state.npc:FindFirstChild("HumanoidRootPart")
	if not home or not root then return poseNow(state) end
	local off = root.Position - home
	if (off * Vector3.new(1, 0, 1)).Magnitude > 12 or math.abs(off.Y) > 5 then
		return walkTo(state, home)
	end
	NpcPath.Hold(state.npc, root.Position)
	local roll = rng:NextNumber()
	if roll < 0.4 then
		play(state, "Idle")
		local toHall = (home * Vector3.new(-1, 0, -1))
		if toHall.Magnitude > 0.1 then faceToward(state.npc, root.Position + toHall.Unit * 10) end
		task.wait(rng:NextNumber(4, 8))
		return true
	elseif roll < 0.7 then
		return poseNow(state)
	elseif roll < 0.88 then
		for _ = 1, 6 do
			local a = rng:NextNumber(0, math.pi * 2)
			local p = NpcPath.Floor(home + Vector3.new(math.cos(a), 0, math.sin(a)) * rng:NextNumber(3, 7), state.npc)
			if p and math.abs(p.Y - home.Y) < 2 and not NpcPath.Taken(p, state.npc) then
				local ok = walkTo(state, p)
				play(state, "Idle")
				task.wait(rng:NextNumber(2, 4))
				return ok
			end
		end
		return false
	end
	return train(state, home, 30)
end

local function playerNear(npc): boolean]])
rep([[			state.free = false
			local roll = rng:NextNumber()]], [[			state.free = false
			if state.npc:GetAttribute("BossRoam") then -- (17 Dec) bosses: their corner only
				local ok, doneB = pcall(bossTurn, state)
				state.free = true
				task.wait(if ok and doneB then rng:NextNumber(1, 3) else 2)
				continue
			end
			local roll = rng:NextNumber()]])
table.insert(log, "bosses: corner turn")

-- start: equipment boxes + every walker registered (give way) + where he spawned
rep([[			local state = { npc = npc, humanoid = humanoid, gym = npc:GetAttribute("Gym"), tracks = loadTracks(npc), free = true }]],
	[[			local state = { npc = npc, humanoid = humanoid, gym = npc:GetAttribute("Gym"), tracks = loadTracks(npc), free = true,
				spawnAt = npc:GetPivot().Position } -- (17 Dec: a boss with no corner stays around here)
			NpcPath.Register(npc)]])
rep([[	MachineService.OnNpcEvicted(function(npc)]], [[	pcall(NpcPath.MarkEquipment) -- (17 Dec) machines are off-limits for NPC paths
	MachineService.OnNpcEvicted(function(npc)]])
table.insert(log, "start: equipment + registry")

gg.Source = s
local f1, e1 = loadstring(mod.Source)
local f2, e2 = loadstring(gg.Source)
table.insert(log, "NpcPath " .. (f1 and "compiles" or tostring(e1)) .. " | GymGoerService " .. (f2 and "compiles" or tostring(e2)))
return table.concat(log, "\n")
