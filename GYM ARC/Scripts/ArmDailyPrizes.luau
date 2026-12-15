-- ArmDailyPrizes (15 Dec 2026, money v2): MOST WINS daily prizes. Every arm-wrestle win today counts on a global board
-- (one OrderedDataStore per UTC day). The day's top 10 get coins the next time they're in a server after the day ends:
-- #1 20,000, #2 12,000, #3 8,000, #4-10 4,000 (flat). Hooks on GameEvents "ArmWrestleWon" only (ArmWrestleService untouched).
-- Writes are batched (once a minute per player). Save fields: data.armDay = { day, wins } (today), data.armPrev = the
-- finished day still to be paid.
-- For a "MOST WINS TODAY" list in the arm window: ArmDailyPrizes.Top() -> { { userId, wins } } (cached, max 1 min old)
-- and ArmDailyPrizes.Prizes.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local Remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")

local ArmDailyPrizes = {}
ArmDailyPrizes.Prizes = { 20000, 12000, 8000, 4000, 4000, 4000, 4000, 4000, 4000, 4000 }
local SETTLE = 300 -- seconds after midnight UTC before a day is paid (every server's last batch has landed)

local function dayOf(t: number?): number return math.floor((t or os.time()) / 86400) end
local function store(day: number) return DataStoreService:GetOrderedDataStore("ArmWinsDay_v1_" .. day) end

local dirty = {} -- [player] = true
local topCache = {} -- [day] = { at, list }

local function fetchTop(day: number, maxAge: number)
	local c = topCache[day]
	if c and os.clock() - c.at < maxAge then return c.list end
	local ok, pages = pcall(function() return store(day):GetSortedAsync(false, #ArmDailyPrizes.Prizes) end)
	if not ok then return c and c.list or nil end
	local list = {}
	for _, entry in ipairs(pages:GetCurrentPage()) do table.insert(list, { userId = tonumber(entry.key), wins = entry.value }) end
	topCache[day] = { at = os.clock(), list = list }
	return list
end

function ArmDailyPrizes.Top() return fetchTop(dayOf(), 60) or {} end

local function write(userId: number, day: number, wins: number)
	if wins > 0 then pcall(function() store(day):SetAsync(tostring(userId), wins) end) end
end

-- today's counter, moving a finished day into armPrev (and writing its final count)
local function current(player: Player, data)
	local today = dayOf()
	local a = type(data.armDay) == "table" and data.armDay or nil
	if a and a.day ~= today then
		if (a.wins or 0) > 0 and a.day < today and not data.armPrev then
			PlayerData.SetTable(player, "armPrev", { day = a.day, wins = a.wins })
			task.spawn(write, player.UserId, a.day, a.wins)
		end
		a = nil
	end
	if not a then
		a = { day = today, wins = 0 }
		PlayerData.SetTable(player, "armDay", a)
	end
	return a
end

local paying = {}
local function payout(player: Player)
	if paying[player] then return end
	local data = PlayerData.Get(player)
	if not data then return end
	current(player, data)
	local prev = data.armPrev
	if type(prev) ~= "table" or not prev.day then return end
	if os.time() - (prev.day + 1) * 86400 < SETTLE then return end -- the day only just ended: next check
	paying[player] = true
	local list = fetchTop(prev.day, 600)
	paying[player] = nil
	if not list or not player.Parent then return end -- DataStore down: next check
	PlayerData.SetTable(player, "armPrev", false)
	for rank, entry in ipairs(list) do
		if entry.userId == player.UserId then
			local coins = ArmDailyPrizes.Prizes[rank] or 0
			if coins > 0 then
				PlayerData.AddCoins(player, coins, "Gameplay:ArmDaily")
				Remotes.PlayerEvent:FireClient(player, "Notify", { text = "MOST WINS: you were #" .. rank .. " yesterday! +" .. coins .. " coins." })
			end
			break
		end
	end
end

function ArmDailyPrizes.Start()
	GameEvents.On("ArmWrestleWon", function(player, amount, info)
		-- (arm-ladder, v3964) only FAIR wins count: opponent >= 0.7x your power, PvP not the same player within 30 min,
		-- so nobody wins the prize by farming rung 1 or one weak friend
		if type(info) == "table" and info.fair == false then return end
		local data = PlayerData.Get(player)
		if not data then return end
		local a = current(player, data)
		a.wins = (a.wins or 0) + (tonumber(amount) or 1)
		PlayerData.SetTable(player, "armDay", a)
		dirty[player] = true
	end)
	Players.PlayerRemoving:Connect(function(player)
		paying[player] = nil
		if dirty[player] then
			dirty[player] = nil
			local data = PlayerData.Get(player)
			local a = data and data.armDay
			if type(a) == "table" then task.spawn(write, player.UserId, a.day, a.wins or 0) end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(60)
			for player in pairs(dirty) do
				dirty[player] = nil
				local data = player.Parent and PlayerData.Get(player)
				local a = data and data.armDay
				if type(a) == "table" then task.spawn(write, player.UserId, a.day, a.wins or 0) end
			end
			-- prizes: checked every minute for everyone in the server (joiners, and the day turning while playing)
			for _, player in ipairs(Players:GetPlayers()) do task.spawn(payout, player) end
		end
	end)
	game:BindToClose(function()
		for player in pairs(dirty) do
			local data = PlayerData.Get(player)
			local a = data and data.armDay
			if type(a) == "table" then pcall(write, player.UserId, a.day, a.wins or 0) end
		end
	end)
end

return ArmDailyPrizes
