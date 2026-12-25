-- THE FIRST MINUTE, SERVER (onboarding, 26 Dec; offline). Script, goes to ServerScriptService.FirstMinuteServer.
-- Only wires FirstMinuteCore to the game. Off for everybody while money's FirstMinute_Share is 0.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Server = script.Parent:WaitForChild("Server")
local PlayerData = require(Server.PlayerData)
local MachineService = require(Server.MachineService)
local FirstNed = require(Server.FirstNed) -- (money: counts the 8 reps, pays, marks the win)
local Analytics = require(Server.Analytics)
local Core = require(Server.FirstMinuteCore)
local Shared = ReplicatedStorage.Shared
local FirstMinute = require(Shared.Config.FirstMinute) -- (money)
local Onboarding = require(Shared.Config.Onboarding)
local Bars = require(Shared.Config.Bars)
local BUTTONS = { Store = true, Muscles = true, Inventory = true, Menu = true, Bar = true, Boosts = true }

local remote = Instance.new("RemoteEvent")
remote.Name = "FirstMinute"
remote.Parent = ReplicatedStorage:WaitForChild("Remotes")

local function stat(data, key) return type(data.stats) == "table" and tonumber(data.stats[key]) or 0 end
local function machineOf(player)
	local s = MachineService.SessionOf(player)
	return s and s.model
end
local function benches(near: Vector3)
	local all, out = {}, {}
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:IsDescendantOf(workspace) and m:GetAttribute("MachineId") == "FlatBench" then table.insert(all, m) end
	end
	for _, m in ipairs(all) do
		local at, far = m:GetPivot().Position, 1000
		for _, o in ipairs(all) do -- (Ned's: FirstRace.Reach; a gym-goer or another child may lie on it)
			if o ~= m and (o:GetPivot().Position - at).Magnitude < 30 then far = math.min(far, if o:GetAttribute("UserId") == nil and o:FindFirstChild("Occupant") == nil then 0 else 500) end
		end
		table.insert(out, { m = m, d = (at - near).Magnitude + far })
	end
	table.sort(out, function(a, b) return a.d < b.d end)
	return out
end

local d = {}
function d.save(player)
	local data = PlayerData.Get(player)
	if not data or type(data.onboarding) ~= "table" then return nil end
	return { isNew = FirstMinute.Is(data), fresh = FirstMinute.Fresh(data), spurts = tonumber(data.growthSpurts) or 0, reps = stat(data, "totalReps"),
		needReps = FirstMinute.Reps, ned = stat(data, "beatNed") >= 1, bar = Bars.Owned(data) >= 1, over = data.onboarding.firstOver == true }
end
function d.machine(player) return machineOf(player) ~= nil end
function d.bench(player)
	local m = machineOf(player)
	return m ~= nil and m:GetAttribute("MachineId") == "FlatBench"
end
function d.seat(player)
	for i, b in ipairs(benches(Onboarding.StartSpot)) do
		if i > 4 then break end
		local ok, why = MachineService.Seat(player, b.m) -- (lifting)
		if ok then return true end
		if why == "not ready" then return false end
	end
	return false
end
function d.leave(player) MachineService.LeavePlayer(player) end
function d.race(player, on)
	if not on then FirstNed.Stop(player) elseif not FirstNed.Start(player) then warn("[FirstMinuteServer] no race for " .. player.Name) end
end
function d.racing(player) return player:GetAttribute("NedReps") ~= nil end
function d.buy(player)
	local data = PlayerData.Get(player)
	if data and Bars.Owned(data) == 0 then PlayerData.BuyBar(player, Bars.List[1].id) end
end
function d.over(player) PlayerData.SetFlag(player, "firstOver", true) end
function d.show(player, step)
	player:SetAttribute("FirstStep", if step ~= "Done" then step else nil)
	player:SetAttribute("FirstMinute", if step ~= "Done" then true else nil)
	pcall(Analytics.FirstStep, player, step)
end

local states, calls = {}, {}
local function join(player, data)
	if states[player] or not player.Parent then return end
	-- before FirstMinute: the client reads it the moment the switch comes on (FirstReps is money's, set at the join too)
	player:SetAttribute("FirstButtons", if type(data.onboarding.firstButtons) == "string" then data.onboarding.firstButtons else "")
	states[player] = Core.Join(player, os.clock(), d)
	if not states[player] then player:SetAttribute("FirstButtons", nil) return end
	player.CharacterAdded:Connect(function() if states[player] then Core.Respawned(states[player]) end end)
end
-- (money's group is set in PlayerData before Loaded fires)
PlayerData.Loaded:Connect(join)
for _, player in ipairs(Players:GetPlayers()) do
	local data = PlayerData.Get(player)
	if data then task.spawn(join, player, data) end
end
Players.PlayerRemoving:Connect(function(player) states[player], calls[player] = nil, nil end)

remote.OnServerEvent:Connect(function(player, event, id)
	local s, now = states[player], os.clock()
	if not s then return end
	local c = calls[player]
	if not c or now - c.t > 1 then c = { t = now, n = 0 } calls[player] = c end
	c.n += 1
	if c.n > 10 then return end
	if event == "met" then
		local have = player:GetAttribute("FirstButtons") or ""
		if type(id) == "string" and BUTTONS[id] and not string.find("," .. have .. ",", "," .. id .. ",", 1, true) then
			have = if have == "" then id else have .. "," .. id
			player:SetAttribute("FirstButtons", have)
			PlayerData.SetFlag(player, "firstButtons", have)
		end
		return
	end
	Core.Say(player, s, event, now, d)
end)

while true do
	for player, s in pairs(states) do
		if PlayerData.Get(player) then
			local ok, err = pcall(Core.Tick, player, s, os.clock(), d)
			if not ok then -- never keep a child in a broken first minute
				warn("[FirstMinuteServer] " .. tostring(err))
				d.show(player, "Done")
				states[player] = nil
			elseif s.step == "Done" then
				states[player] = nil
			end
		end
	end
	task.wait(0.2)
end
