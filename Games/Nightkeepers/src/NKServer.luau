--!strict
-- ServerScriptService.NKServer: runs the Sim for the real game (players, positions, remotes, attributes, phases).
-- Protocol and names: ROAM.md, then CONTRACT.md. The rules of the run live in the Sim module.
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local Workspace = game:GetService("Workspace")

local NK = ReplicatedStorage:WaitForChild("NK")
local Config = require(NK:WaitForChild("Config")) :: any
local Sim = require(script:WaitForChild("Sim")) :: any
local Bots = require(script:WaitForChild("Bots")) :: any
local State = NK:WaitForChild("State")
local HuntersFolder = State:WaitForChild("Hunters")
local Act = NK:WaitForChild("Act") :: RemoteEvent
local Snap = NK:WaitForChild("Snap") :: UnreliableRemoteEvent
local Fx = NK:WaitForChild("Fx") :: RemoteEvent

local STUDIO = RunService:IsStudio()
local STEP = 1 / 20 -- sim step; a snapshot goes out every second step = 10 Hz
local SNAP_GAP = 0.09
local AGAIN_WAIT = Config.AgainWait or 10
local CALLS_PER_SECOND, CALLS_BURST = 10, 15

local ready: { [Player]: boolean } = {} -- Connected and with a character
local votes: { [Player]: boolean } = {}
local budget: { [Player]: { left: number, at: number } } = {}
local sim: any = nil
local bot: any = nil
local runId, againAt = 0, 0
local night = 1 -- shared by the server: a win opens the next one, a loss repeats it
local losses = 0 -- in a row on this night; Config.forNight turns them into quiet help
local scale = 1
local spare, sinceSnap, lastSnap = 0, 0, 0
local emptySnaps = 0 -- the "all gone" snapshot is sent three times because the remote may drop one
local huntersSeen = -1
local phaseSeen = ""

-- ATTRIBUTES ------------------------------------------------------------------

local function set(inst: Instance, name: string, value: any)
	if inst:GetAttribute(name) ~= value then
		inst:SetAttribute(name, value)
	end
end

-- sim time -> server time; written only when the sim value (or the test speed) changed
local timesSeen: { [Instance]: { [string]: number } } = {}
local function setTime(inst: Instance, name: string, simTime: number)
	local seen = timesSeen[inst]
	if not seen then
		seen = {}
		timesSeen[inst] = seen
	end
	if seen[name] ~= simTime then
		seen[name] = simTime
		inst:SetAttribute(name, if simTime == 0 then 0 else Workspace:GetServerTimeNow() + (simTime - sim.clock) / scale)
	end
end

local function publishHunters()
	if huntersSeen == sim.huntersVersion then
		return
	end
	huntersSeen = sim.huntersVersion
	for _, c in HuntersFolder:GetChildren() do
		if not sim.hunters[tonumber(c.Name)] then
			c:Destroy()
		end
	end
	for id, h in sim.hunters do
		local c = HuntersFolder:FindFirstChild(tostring(id))
		local item = c or Instance.new("Configuration")
		set(item, "Pos", h.pos)
		set(item, "Kind", h.kind)
		set(item, "Level", h.level)
		set(item, "OwnerId", h.owner)
		set(item, "Spent", h.spent)
		if not c then
			item.Name = tostring(id)
			item.Parent = HuntersFolder
		end
	end
end

-- Phase goes last, so a client that reacts to Phase already sees the rest
local function publish()
	for player in ready do
		local p = sim.players[player.UserId]
		if p then
			set(player, "Coins", p.coins)
			set(player, "FreeScout", p.freeScout)
			setTime(player, "FlareReadyAt", p.flareReadyAt)
		end
	end
	publishHunters()
	set(State, "Night", night)
	set(State, "RunId", runId)
	set(State, "Wave", sim.wave)
	set(State, "BaseMax", sim.baseMax)
	set(State, "BaseHP", sim.baseHP)
	-- the monsters in the bushes right now, so a late joiner sees them too
	for slot = 1, 2 do
		local sneak = sim.sneaks[slot]
		set(State, "SneakId" .. slot, if sneak then sneak.enemy.id else 0)
		setTime(State, "SneakUntil" .. slot, if sneak then sneak.till else 0)
		set(State, "Sneak" .. slot, if sneak then sneak.bush else 0)
	end
	set(State, "BossMax", if sim.boss then sim.boss.max else 0)
	set(State, "BossHP", if sim.boss then sim.boss.hp else 0)
	set(State, "Visit", sim.visitor ~= nil) -- a visit is not the boss fight: BossMax stays 0
	set(State, "HintTree", sim.tree)
	setTime(State, "HideUntil", sim.hideUntil)
	set(State, "Hiding", sim.hiding)
	setTime(State, "FlareUntil", sim.flareUntil)
	set(State, "Stars", sim.stars)
	set(State, "Tip", sim.tip)
	set(State, "Result", sim.result)
	if sim.phase ~= "Result" then
		setTime(State, "PhaseEnds", sim.phaseEnds)
		set(State, "AgainVotes", 0)
	end
	set(State, "Phase", sim.phase)
end

-- ANALYTICS -------------------------------------------------------------------

local function log(player: Player, name: string, value: number, info: string?)
	local fields = if info then { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = info } else nil
	task.spawn(pcall, function()
		AnalyticsService:LogCustomEvent(player, name, value, fields)
	end)
end

-- RUN -------------------------------------------------------------------------

local function readyPlayers(): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if ready[player] then
			table.insert(list, player)
		end
	end
	return list
end

-- only when a run starts: between waves everybody stays where they are
local function sendAllHome()
	for i, player in readyPlayers() do
		local character = player.Character
		if character and character.Parent then
			local spot = Config.Spawn + Vector3.new((i - 1) % 3 * 3, 0, (i - 1) // 3 * 3)
			character:PivotTo(CFrame.lookAt(spot, spot - Vector3.xAxis)) -- looking at the monsters' gate
		end
	end
end

local function setSpeed(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.WalkSpeed = Config.WalkSpeed
	end
end

-- the Sim checks every touch against these; a client never sends its own position
local function readPositions()
	for player in ready do
		if not (bot and bot.id == player.UserId) then -- a test bot walks by itself
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			sim:setPos(player.UserId, if root and humanoid and humanoid.Health > 0 then root.Position else nil)
		end
	end
end

local function resetBoard()
	HuntersFolder:ClearAllChildren()
	huntersSeen, phaseSeen = -1, ""
	table.clear(votes)
	table.clear(timesSeen)
	againAt, spare, sinceSnap = 0, 0, 0
	bot = nil
end

local function toWaiting()
	resetBoard()
	night, losses = 1, 0
	sim = Sim.new(Config)
	publish()
	sim = nil
end

local function startRun()
	resetBoard()
	runId += 1
	if sim and sim.result == "Win" then
		night += 1
		losses = 0
	elseif sim and sim.result == "Lose" then
		losses += 1
	end
	local test = STUDIO and Workspace:GetAttribute("NK_Night")
	if type(test) == "number" and test >= 1 and test % 1 == 0 then
		if night ~= test then
			losses = 0
		end
		night = test
	end
	sim = Sim.new(Config.forNight(night, losses))
	for _, player in readyPlayers() do
		sim:addPlayer(player.UserId)
	end
	sim:start()
	publish()
	sendAllHome()
end

local function checkAgain()
	if not sim or sim.phase ~= "Result" then
		return
	end
	local present, count = readyPlayers(), 0
	for _, player in present do
		if votes[player] then
			count += 1
		end
	end
	set(State, "AgainVotes", count)
	if #present > 0 and (count == #present or (againAt > 0 and os.clock() >= againAt)) then
		startRun()
	end
end

local function voteAgain(player: Player)
	if not sim or sim.phase ~= "Result" or votes[player] then
		return
	end
	votes[player] = true
	log(player, "play_again", runId)
	if againAt == 0 then
		againAt = os.clock() + AGAIN_WAIT
		State:SetAttribute("PhaseEnds", Workspace:GetServerTimeNow() + AGAIN_WAIT)
	end
	checkAgain()
end

local function onPhase(phase: string)
	if phase == "Result" then
		State:SetAttribute("PhaseEnds", 0)
		if STUDIO then
			local s = sim.stats
			print(string.format("[NK RUN] night=%d tip=%s result=%s seconds=%d wave=%d hearts=%d/%d firstKill=%s flares=%d trees=%d/%d visits=%d/%d boos=%d/%d most=%d stars=%d",
				night, sim.tip, sim.result, sim.clock, sim.wave, sim.baseHP, sim.baseMax,
				if s.firstKill then string.format("%.1f", s.firstKill) else "none",
				s.flares, s.treesRight, s.treesMissed, s.visitsFound, s.visitsMissed, s.boos, s.sneaks, s.most, sim.stars))
		end
	end
	phaseSeen = phase
end

-- sends what the sim did since the last flush
local function flush()
	if sim.phase ~= phaseSeen then
		onPhase(sim.phase)
	end
	publish()
	if #sim.events > 0 then
		Fx:FireAllClients(sim.events)
		sim.events = {}
	end
	if #sim.notes > 0 then
		for _, note in sim.notes do
			local player = Players:GetPlayerByUserId(note.id)
			if player then
				log(player, note.name, note.value, note.info)
			end
		end
		sim.notes = {}
	end
end

local function sendSnap()
	if #sim.enemies > 0 then
		emptySnaps = 3
	elseif emptySnaps > 0 then
		emptySnaps -= 1
	else
		return
	end
	Snap:FireAllClients(sim:snapshot())
end

local function runBot()
	if not STUDIO then
		return
	end
	local want = Workspace:GetAttribute("NK_Bot")
	if type(want) ~= "string" or not Bots.Profiles[want] then
		bot = nil
		return
	end
	local first = readyPlayers()[1]
	if not first then
		return
	end
	if not bot or bot.want ~= want or bot.id ~= first.UserId then
		bot = Bots.new(sim, first.UserId, want)
		bot.want = want
	end
	bot:step()
end

RunService.Heartbeat:Connect(function(dt)
	if not sim then
		return
	end
	if STUDIO then
		local s = Workspace:GetAttribute("NK_TimeScale")
		local new = if type(s) == "number" and s == s and s > 0 then math.clamp(s, 0.1, 50) else 1
		if new ~= scale then
			scale = new
			table.clear(timesSeen)
		end
	end
	if sim.phase == "Result" then
		if emptySnaps > 0 and os.clock() - lastSnap >= SNAP_GAP then
			lastSnap = os.clock()
			sendSnap()
		end
		checkAgain()
		return
	end
	readPositions()
	spare += math.min(dt, 0.25) * scale
	local stepped = false
	while spare >= STEP and sim.phase ~= "Result" do
		spare -= STEP
		sinceSnap += 1
		stepped = true
		runBot()
		sim:step(STEP)
	end
	if stepped then
		flush()
		if sinceSnap >= 2 and os.clock() - lastSnap >= SNAP_GAP then
			sinceSnap = 0
			lastSnap = os.clock()
			sendSnap()
		end
	end
end)

-- REMOTE ----------------------------------------------------------------------

Act.OnServerEvent:Connect(function(player: Player, what: any, a: any, b: any)
	local now = os.clock()
	local calls = budget[player]
	if not calls then
		calls = { left = CALLS_BURST, at = now }
		budget[player] = calls
	end
	calls.left = math.min(CALLS_BURST, calls.left + (now - calls.at) * CALLS_PER_SECOND)
	calls.at = now
	if calls.left < 1 then
		return
	end
	calls.left -= 1
	if not sim or not ready[player] or type(what) ~= "string" then
		return
	end
	if what == "Again" then
		voteAgain(player)
		return
	end
	readPositions()
	local ok, why = sim:act(player.UserId, what, a, b)
	if ok then
		publish()
	elseif why then
		Fx:FireClient(player, { { t = "deny", why = why } })
	end
end)

-- PLAYERS ---------------------------------------------------------------------

local function waitUntilReady(player: Player)
	while player.Parent and player.Presence ~= Enum.PlayerPresence.Connected do
		player:GetPropertyChangedSignal("Presence"):Wait()
	end
	while player.Parent and not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) do
		task.wait(0.1)
	end
	if not player.Parent or ready[player] then
		return
	end
	ready[player] = true
	if not sim then
		startRun()
	elseif sim.phase == "Result" then
		checkAgain()
	else
		sim:addPlayer(player.UserId)
		publish()
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(setSpeed)
	if player.Character then
		task.spawn(setSpeed, player.Character)
	end
	waitUntilReady(player)
end

Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(player)
	ready[player] = nil
	votes[player] = nil
	budget[player] = nil
	timesSeen[player] = nil
	if not sim then
		return
	end
	if next(ready) == nil then
		toWaiting()
		return
	end
	sim:removePlayer(player.UserId)
	checkAgain()
end)

StarterPlayer.CharacterWalkSpeed = Config.WalkSpeed
toWaiting()
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end
