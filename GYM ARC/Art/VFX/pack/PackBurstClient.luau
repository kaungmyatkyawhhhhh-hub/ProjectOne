-- PackBurstClient (25 Dec 2026): WHEN the pack bursts play (what they look like: Shared.VFX.PackBursts). It only listens
-- to signals the game already sends; nothing here asks the server or saves anything.
--   a new record                          -> ElectricShock, unless the big lift (HeavyLift) is playing: that one is enough
--   a muscle / stamina / lifter rank up   -> Upgrade, at most every 30 s for muscles (they go up almost every rep)
--   a present, gift or day reward claimed -> Collect
--   25+ coins at once, off a machine      -> MoneyCollect (never from reps, records or sets)
--   a Growth Spurt                        -> Rebirth, called by GrowthFX itself
-- One burst at a time: what comes within 0.25 s is one moment, the most important wins. Rewards claimed in a window wait
-- (up to 8 s) until it closes, so they are seen; a record or a level is dropped when something else has the screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local UIBus = require(Shared:WaitForChild("UI"):WaitForChild("UIBus"))
local ClientData = require(Shared:WaitForChild("ClientData"))
local PackBursts = require(Shared:WaitForChild("VFX"):WaitForChild("PackBursts"))
local player = Players.LocalPlayer

local RANK = { Upgrade = 1, MoneyCollect = 2, Collect = 3, ElectricShock = 4 }
local WAIT = { MoneyCollect = 8, Collect = 8, Upgrade = 0, ElectricShock = 0 }
local GAP, LEVEL_EVERY, RECORD_EVERY, MIN_COINS = 1.6, 30, 20, 25

local want: string? = nil
local busy, lastAt = false, -math.huge
local function ask(name: string)
	if UIBus.MenuOpen then return end
	if want and RANK[want] >= RANK[name] then return end
	want = name
	if busy then return end
	busy = true
	task.delay(0.25, function()
		local since = os.clock()
		while want and (UIBus.MomentOn(true) or os.clock() - lastAt < GAP) do
			if os.clock() - since >= WAIT[want] then want = nil break end
			task.wait(0.1)
		end
		local now = want
		want, busy = nil, false
		if now and PackBursts.Play(now, player.Character) then lastAt = os.clock() end
	end)
end

local levelAt, recordAt = -math.huge, -math.huge
Remotes:WaitForChild("RepResult").OnClientEvent:Connect(function(result)
	if type(result) ~= "table" or result.failed == true then return end
	if result.pr and not UIBus.TutorialRunning() and os.clock() - recordAt >= RECORD_EVERY then
		recordAt = os.clock()
		ask("ElectricShock")
	end
	if (type(result.staminaUp) == "number" or (type(result.levels) == "table" and next(result.levels) ~= nil)) and os.clock() - levelAt >= LEVEL_EVERY then
		levelAt = os.clock()
		ask("Upgrade")
	end
end)

local GIFTS = { GiftReceived = true, VipGift = true, ComeBackGift = true, LaunchReward = true }
Remotes:WaitForChild("PlayerEvent").OnClientEvent:Connect(function(kind)
	if GIFTS[kind] then ask("Collect") elseif kind == "LiftRankUp" then ask("Upgrade") end
end)
local function claims(remoteName: string, kinds)
	task.spawn(function()
		local remote = Remotes:WaitForChild(remoteName, 60)
		if remote then remote.OnClientEvent:Connect(function(kind) if kinds[kind] then ask("Collect") end end) end
	end)
end
claims("Advent", { Claimed = true, ClaimedAll = true, Present = true, FreeGift = true })
claims("Daily", { LoginClaimed = true })
claims("XPass", { Claimed = true })

task.spawn(function()
	local coins = tonumber(ClientData.Get().coins) or 0
	ClientData.Changed:Connect(function(path, value)
		if path[1] ~= "coins" or #path ~= 1 or type(value) ~= "number" then return end
		local gain = value - coins
		coins = value
		if gain >= MIN_COINS and not UIBus.Training then ask("MoneyCollect") end
	end)
	-- the pictures, once the player is really playing
	UIBus.WaitForGameplay(10)
	local list = {}
	for _, id in ipairs(PackBursts.Images()) do
		local d = Instance.new("Decal")
		d.Texture = id
		table.insert(list, d)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
end)
