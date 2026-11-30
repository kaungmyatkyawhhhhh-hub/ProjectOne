-- LiftRankService (30 Nov 2026; Config/LiftRanks): every player's TOTAL (best squat + bench + deadlift, lb) and the rank
-- it earns, worked out on the server.
--   * on join (PlayerData.Loaded): the bests come from the save (LiftRanks.Bests: data.machines[id].best), so a player
--     from before this update has a TOTAL and a rank at once;
--   * on every rep (GameEvents "Rep": info.machineId = the machine's base or id, info.weight): a heavier weight on a
--     squat / bench / deadlift machine raises that lift's best. Nothing here ever lowers one.
--   * player attributes, set only here (every client reads them): LiftTotal, LiftRank (1..10), LiftSquat, LiftBench,
--     LiftDeadlift.
--   * the rank's buff: BoostService source "LiftRank" { gains, coins } (added with the other boosts, under the caps).
--   * a new rank: data.liftRank.seen (saved) goes up, the player gets "LiftRankUp" { from, to, total, first } (first =
--     the save had no rank yet: a returning player's reveal), and for a rank with `shout` everyone else in the server
--     gets "LiftRankShout" { userId, name, rank }.
-- Studio only: the Workspace attribute TestLiftTotal = <lb> adds that many lb to everyone's squat (to see a rank, the
-- tag and the rank-up moment without hours of lifting). Nothing is saved from it except the seen rank in Studio's save.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage.Shared.Config
local LiftRanks = require(Config.LiftRanks)
local Machines = require(Config.Machines)
local PlayerData = require(script.Parent.PlayerData)
local BoostService = require(script.Parent.BoostService)
local GameEvents = require(script.Parent.GameEvents)

local Remotes = ReplicatedStorage.Remotes
local IS_STUDIO = RunService:IsStudio()

local LiftRankService = {}

local bests = {} -- [player] = { Squat = lb, Bench = lb, Deadlift = lb }

local function testExtra(): number
	return IS_STUDIO and tonumber(Workspace:GetAttribute("TestLiftTotal")) or 0
end

local function publish(player: Player, announce: boolean)
	local mine = bests[player]
	local data = PlayerData.Get(player)
	if not mine or not data or not player.Parent then return end
	local squat = mine.Squat + testExtra()
	local total = squat + mine.Bench + mine.Deadlift
	local index, rank = LiftRanks.RankFor(total)
	player:SetAttribute("LiftSquat", squat)
	player:SetAttribute("LiftBench", mine.Bench)
	player:SetAttribute("LiftDeadlift", mine.Deadlift)
	player:SetAttribute("LiftTotal", total)
	player:SetAttribute("LiftRank", index)
	BoostService.SetPlayer(player, "LiftRank", if rank.gains > 0 or rank.coins > 0 then { gains = 1 + rank.gains, coins = 1 + rank.coins } else nil)
	local saved = type(data.liftRank) == "table" and tonumber(data.liftRank.seen) or 0
	if index > saved then
		PlayerData.SetTable(player, "liftRank", { seen = index })
		-- (rank 1 is where everyone starts: nothing to celebrate)
		if announce and index > 1 then
			Remotes.PlayerEvent:FireClient(player, "LiftRankUp", { from = math.max(saved, 1), to = index, total = total, first = saved == 0 })
			if rank.shout then
				for _, other in ipairs(Players:GetPlayers()) do
					if other ~= player then
						Remotes.PlayerEvent:FireClient(other, "LiftRankShout", { userId = player.UserId, name = player.DisplayName, rank = index })
					end
				end
			end
			player:SetAttribute("AuraBurst", Workspace:GetServerTimeNow()) -- (every client bursts this player's aura once: AuraClient)
		end
	end
end

local function load(player: Player, data)
	local saved = LiftRanks.Bests(data, Machines.List)
	local mine = bests[player]
	if mine then -- (never lower than what this session already lifted)
		for lift, weight in pairs(saved) do saved[lift] = math.max(weight, mine[lift] or 0) end
	end
	bests[player] = saved
	publish(player, true)
end

-- read the save again (AdminService after it edits machines; tests)
function LiftRankService.Refresh(player: Player)
	local data = PlayerData.Get(player)
	if data then load(player, data) end
end

function LiftRankService.TotalOf(player: Player): number
	return tonumber(player:GetAttribute("LiftTotal")) or 0
end

function LiftRankService.Start()
	PlayerData.Loaded:Connect(function(player, data) task.defer(load, player, data or PlayerData.Get(player)) end)
	for _, player in ipairs(Players:GetPlayers()) do
		local data = PlayerData.Get(player)
		if data then task.defer(load, player, data) end
	end
	Players.PlayerRemoving:Connect(function(player) bests[player] = nil end)
	GameEvents.On("Rep", function(player, _, info)
		local mine = bests[player]
		local lift = mine and type(info) == "table" and LiftRanks.Family[info.machineId]
		local weight = lift and tonumber(info.weight) or 0
		if lift and weight > mine[lift] then
			mine[lift] = weight
			publish(player, true)
		end
	end)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal("TestLiftTotal"):Connect(function()
			for _, player in ipairs(Players:GetPlayers()) do publish(player, true) end
		end)
	end
end

return LiftRankService
