-- Milestones (15 Dec 2026, money-system; ChatGPT monetization re-rate, owner approved via replan): one-time coins for a NEW
-- player's first steps, so a free player affords the first real upgrade (POWER BAR 600) in about 3-5 min with no cleaning.
-- Values: Config.Milestones. Each pays once per save (data.milestones[id] = true), not x the coin boost (fixed tuning).
-- Saves that already have a Growth Spurt when this first runs are marked done without pay (only new players get them).
--   reps10   10 reps in total
--   set      SetReps reps in a row on one machine (gap under SetGap s)
--   rank     the first lift-rank change (LiftRank attribute, after it was set)
--   growth   the first Growth Spurt (data.growthSpurts >= 1)
--   exercises ExercisesNeeded different machines
--   armwin   the first arm-wrestle win
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local Config = require(ReplicatedStorage.Shared.Config.Milestones)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Milestones = {}
local session = {} -- [player] = { reps, machine, streak, lastRep, used = { [machine] = true } }

local function state(player)
	local data = PlayerData.Get(player)
	if not data then return nil, nil end
	local m = type(data.milestones) == "table" and data.milestones or nil
	if not m then
		m = {}
		if (data.growthSpurts or 0) >= 1 then
			for id in pairs(Config.Coins) do m[id] = true end -- (an old save: nothing to pay)
		end
		PlayerData.SetTable(player, "milestones", m)
	end
	return data, m
end

local function pay(player, id: string)
	local data, m = state(player)
	if not data or m[id] then return end
	local coins = Config.Coins[id]
	if not coins then return end
	m[id] = true
	PlayerData.SetTable(player, "milestones", m)
	PlayerData.AddCoins(player, coins, "Gameplay:Milestone")
	pcall(function()
		Remotes.PlayerEvent:FireClient(player, "Notify", { text = (Config.Text[id] or "Milestone") .. "! +" .. coins .. " coins" })
	end)
end

local function onRep(player, amount, info)
	local data, m = state(player)
	if not data then return end
	local s = session[player]
	if not s then s = { reps = 0, streak = 0, lastRep = 0, used = {} } session[player] = s end
	local machine = type(info) == "table" and info.machineId or nil
	local now = os.clock()
	s.reps += amount or 1
	if machine and machine == s.machine and now - s.lastRep <= Config.SetGap then
		s.streak += amount or 1
	else
		s.streak = amount or 1
	end
	s.machine, s.lastRep = machine, now
	if machine and machine ~= "Test" then s.used[machine] = true end
	local total = (tonumber(data.stats and data.stats.reps) or 0)
	if not m.reps10 and (s.reps >= Config.Reps or total >= Config.Reps) then pay(player, "reps10") end
	if not m.set and s.streak >= Config.SetReps then pay(player, "set") end
	if not m.growth and (data.growthSpurts or 0) >= 1 then pay(player, "growth") end
	if not m.exercises then
		local n = 0
		for _ in pairs(s.used) do n += 1 end
		if n >= Config.ExercisesNeeded then pay(player, "exercises") end
	end
end

local function watchRank(player)
	local had = player:GetAttribute("LiftRank")
	player:GetAttributeChangedSignal("LiftRank"):Connect(function()
		local now = player:GetAttribute("LiftRank")
		if had ~= nil and now ~= nil and now ~= had then pay(player, "rank") end
		had = now
	end)
end

function Milestones.Start()
	GameEvents.On("Rep", onRep)
	GameEvents.On("ArmWrestleWon", function(player) pay(player, "armwin") end)
	Players.PlayerAdded:Connect(watchRank)
	for _, p in ipairs(Players:GetPlayers()) do watchRank(p) end
	Players.PlayerRemoving:Connect(function(p) session[p] = nil end)
end

return Milestones
