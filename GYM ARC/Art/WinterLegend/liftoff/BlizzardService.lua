-- DROPPED 10 Dec (founder/owner: Blizzard stays as it is). Not applied; kept for the record.
-- BlizzardService (6 Dec, WINTER LIFTS phase 1; study: "GYM ARC/2026-12-06 GYM ARC - Great Christmas event study"):
-- the BLIZZARD, the event's timed server moment where you already train (Grow a Garden's snow weather, Adopt Me's train).
-- (10 Dec, SERVER LIFT-OFF; study "GYM ARC/2026-12-10 Boredom + 1k CCU study" fix #1) the Blizzard is now the whole
-- server's LIFT-OFF: for Advent.Blizzard.Length s (90) every rep counts Mult toward Candy Canes (AdventService.OnRep),
-- muscle EXP is x Gains for everyone (BoostService global "Blizzard"), and every rep counts on a live TOP 3 (most reps in
-- this Lift-Off). At the end: the #1 wears a CROWN + gold glow for CrownSeconds (10 min), and everyone with MinReps+ reps
-- gets free trainer rolls (Rolls: #1 3, #2-3 2, the rest 1).
-- When: in the middle of each idle stretch of the MEGA GIFT LIFT (so every ~5 min something happens); with no gift
-- running, FirstAfter s after the server starts, then every Every s.
-- State for clients on ReplicatedStorage: BlizzardEnds (server time while on, else nil), BlizzardNext (next start),
-- LiftOffTop (JSON: { { n = display name, u = userId, r = reps }, ... } top 3, while on and 8 s after).
-- Per player: LiftOffReps (your reps this Lift-Off), LiftOffRank (your place, 1..), LiftOffCrownUntil (server time: the
-- crown shows on you while now < it). Result: PlayerEvent "LiftOffResult" { rank, reps, rolls, players }.
-- Studio: Workspace FastEvents = true -> first after 20 s, every 90 s, 30 s long.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Advent = require(ReplicatedStorage.Shared.Config.Advent)

local BlizzardService = {}

local reps = {} -- [player] = reps this Lift-Off (only while it's on)

local function now() return Workspace:GetServerTimeNow() end
local function fast(): boolean return RunService:IsStudio() and Workspace:GetAttribute("FastEvents") == true end
local function cfg()
	-- (10 Dec, founder) Advent.LiftOff = { Gains = 3, MinReps = 10, Rolls = { 3, 2, 1 }, CrownSeconds = 600, CrownGains = 2 }
	-- on top of Advent.Blizzard's timing (Length 90) and canes (Mult)
	local B = table.clone(Advent.Blizzard)
	for k, v in pairs(Advent.LiftOff or {}) do B[k] = v end
	if fast() then
		local c = B
		c.Every, c.FirstAfter, c.Length = 90, 20, 30
		return c
	end
	return B
end

function BlizzardService.On(): boolean
	local ends = ReplicatedStorage:GetAttribute("BlizzardEnds")
	return type(ends) == "number" and now() < ends
end

local function setGains(untilTime: number?)
	pcall(function()
		local BoostService = require(script.Parent.BoostService)
		BoostService.SetGlobal("Blizzard", if untilTime then { gains = cfg().Gains, untilTime = untilTime } else nil)
	end)
end

-- the board, best first (ties: who got there first keeps the place: lower userId is only the last tie-break)
local function ranked(): { { player: Player, reps: number } }
	local list = {}
	for player, n in pairs(reps) do
		if player.Parent == Players and n > 0 then table.insert(list, { player = player, reps = n }) end
	end
	table.sort(list, function(a, b)
		if a.reps ~= b.reps then return a.reps > b.reps end
		return a.player.UserId < b.player.UserId
	end)
	return list
end

local lastPublish = 0
local function publish(force: boolean?)
	if not force and os.clock() - lastPublish < 0.5 then return end
	lastPublish = os.clock()
	local list = ranked()
	local top = {}
	for i = 1, math.min(3, #list) do
		top[i] = { n = list[i].player.DisplayName, u = list[i].player.UserId, r = list[i].reps }
	end
	ReplicatedStorage:SetAttribute("LiftOffTop", HttpService:JSONEncode(top))
	for i, e in ipairs(list) do
		if e.player:GetAttribute("LiftOffRank") ~= i then e.player:SetAttribute("LiftOffRank", i) end
		if e.player:GetAttribute("LiftOffReps") ~= e.reps then e.player:SetAttribute("LiftOffReps", e.reps) end
	end
end

-- MachineService calls this on every counted rep (next to AdventService.OnRep)
function BlizzardService.OnRep(player: Player)
	if not BlizzardService.On() then return end
	reps[player] = (reps[player] or 0) + 1
	publish()
end

local function finish()
	local c = cfg()
	publish(true)
	local list = ranked()
	local okT, TrainerService = pcall(require, script.Parent.TrainerService)
	local okA, Analytics = pcall(require, script.Parent.Analytics)
	for i, e in ipairs(list) do
		local player = e.player
		local took = e.reps >= (c.MinReps or 10)
		local rolls = if not took then 0 elseif i == 1 then c.Rolls[1] elseif i <= 3 then c.Rolls[2] else c.Rolls[3]
		if rolls > 0 and okT then pcall(TrainerService.AddFreeRolls, player, rolls) end
		if i == 1 and took then
			local untilTime = now() + (c.CrownSeconds or 600)
			player:SetAttribute("LiftOffCrownUntil", untilTime)
			pcall(function() -- the crown's x2 EXP for 10 min (shows in the boost pills like any player boost)
				require(script.Parent.BoostService).SetPlayer(player, "LiftOffCrown", { gains = c.CrownGains or 2, untilTime = untilTime })
			end)
		end
		pcall(function()
			ReplicatedStorage.Remotes.PlayerEvent:FireClient(player, "LiftOffResult", { rank = i, reps = e.reps, rolls = rolls, players = #list })
		end)
		if okA then pcall(Analytics.Event, player, "LiftOff_Took", if took then 1 else 0) end
	end
	reps = {}
	-- the board stays up 8 s for the result, then clears
	task.delay(8, function()
		if not BlizzardService.On() then
			ReplicatedStorage:SetAttribute("LiftOffTop", nil)
			for _, p in ipairs(Players:GetPlayers()) do
				p:SetAttribute("LiftOffRank", nil)
				p:SetAttribute("LiftOffReps", nil)
			end
		end
	end)
end

function BlizzardService.Start()
	ReplicatedStorage:SetAttribute("BlizzardEnds", nil)
	ReplicatedStorage:SetAttribute("LiftOffTop", nil)
	ReplicatedStorage:SetAttribute("BlizzardNext", now() + cfg().FirstAfter)
	Players.PlayerRemoving:Connect(function(player) reps[player] = nil end)
	local doneRound = -1
	task.spawn(function()
		while true do
			task.wait(0.5)
			local c = cfg()
			local round = ReplicatedStorage:GetAttribute("LiftRound") or 0
			if not fast() and ReplicatedStorage:GetAttribute("LiftState") == "idle" and round > 0 and round ~= doneRound then
				local idle = Advent.Lift.Every - Advent.Lift.Join
				local at = (ReplicatedStorage:GetAttribute("LiftEnds") or 0) - idle / 2 - c.Length / 2
				if at > now() - 1 and math.abs(at - (ReplicatedStorage:GetAttribute("BlizzardNext") or 0)) > 1 then
					ReplicatedStorage:SetAttribute("BlizzardNext", at)
				end
			end
			if now() >= (ReplicatedStorage:GetAttribute("BlizzardNext") or math.huge) then
				if Advent.Active() then
					doneRound = round
					reps = {}
					local ends = now() + c.Length
					ReplicatedStorage:SetAttribute("LiftOffTop", "[]")
					ReplicatedStorage:SetAttribute("BlizzardEnds", ends)
					ReplicatedStorage:SetAttribute("BlizzardNext", now() + c.Every)
					setGains(ends)
					task.wait(c.Length)
					ReplicatedStorage:SetAttribute("BlizzardEnds", nil)
					setGains(nil)
					local ok, err = pcall(finish)
					if not ok then warn("[BlizzardService] Lift-Off finish: " .. tostring(err)) end
				else
					ReplicatedStorage:SetAttribute("BlizzardNext", now() + 30)
				end
			end
		end
	end)
end

return BlizzardService
