-- PrRewards (15 Dec 2026, money v2; owner via replan: "pay for PRs and milestones, not reps"). The server-side PR payout.
-- The lifting session's PR attempt / meter (PRAttempt) calls:
--     require(ServerScriptService.Server.PrRewards).OnPR(player, { lift = machineId or name, lb = newBest, old = oldBest })
-- AFTER it has checked on the server that the lift really was a new best. This module only pays:
--   * the FIRST PR ever: 500 coins (FirstCoins), once per save
--   * every later PR: 250 coins (Coins), at most DailyCap paid PRs a UTC day (tiny +1 lb PRs can't be farmed)
--   all x the player's coin boost; and every PR moves the "prs" daily quest (GameEvents "PR").
-- Returns the coins paid (0 if capped) so the caller can show "+N" on its own PR banner.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)

local PrRewards = {}
PrRewards.FirstCoins = 500
PrRewards.Coins = 250
PrRewards.DailyCap = 10

local function boost(player): number
	local ok, BoostService = pcall(require, script.Parent.BoostService)
	if ok and BoostService.Coins then
		local okC, m = pcall(BoostService.Coins, player)
		if okC and type(m) == "number" and m >= 1 then return m end
	end
	return 1
end

function PrRewards.OnPR(player: Player, info): number
	local data = PlayerData.Get(player)
	if not data then return 0 end
	GameEvents.Fire("PR", player, 1, info)
	local day = math.floor(os.time() / 86400)
	local pr = type(data.prRewards) == "table" and data.prRewards or {}
	if pr.day ~= day then pr.day, pr.paid = day, 0 end
	local base
	if not pr.first then
		pr.first = true
		base = PrRewards.FirstCoins
	elseif (pr.paid or 0) < PrRewards.DailyCap then
		base = PrRewards.Coins
	end
	local coins = 0
	if base then
		pr.paid = (pr.paid or 0) + 1
		coins = math.floor(base * boost(player) + 0.5)
		PlayerData.AddCoins(player, coins, "Gameplay:PR")
	end
	PlayerData.SetTable(player, "prRewards", pr)
	return coins
end

return PrRewards
