-- LiftFXService (7 Dec 2026, worker lift-fx). Which LIFT FX set a player has EQUIPPED (Config.LiftFX).
-- Ownership is the normal pass path: each set is a pass in Config.Monetization.Passes (key "LiftFX_<key>"), and
-- MonetizationService sets Player attribute "Pass_LiftFX_<key>" = true when owned (join check, purchase, owner gift).
-- Studio test: Player attribute "LiftFXTestOwn_<key>" = true counts as owned (Studio only).
-- Player attribute "LiftFX" = equipped key ("" = default effect); the server sets it only for an owned set, one at a time.
-- The perk (CRITICAL chance) reads it on the server: MachineService -> Config.LiftFX.CritFor(player:GetAttribute("LiftFX")).
-- Remote: ReplicatedStorage.Remotes.LiftFXEquip (RemoteFunction): InvokeServer(key or "") -> ok, equippedKey, reason
-- The choice persists in DataStore "LiftFXEquip_v1" (one small key per user; failures just fall back to default).
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cfg = require(ReplicatedStorage.Shared.Config.LiftFX)
local store = nil
pcall(function() store = DataStoreService:GetDataStore("LiftFXEquip_v1") end)

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage
local equipRF = remotes:FindFirstChild("LiftFXEquip")
if not equipRF then
	equipRF = Instance.new("RemoteFunction")
	equipRF.Name = "LiftFXEquip"
	equipRF.Parent = remotes
end

local function owns(player: Player, key: string): boolean
	local set = Cfg.Sets[key]
	if not set then return false end
	if RunService:IsStudio() and player:GetAttribute("LiftFXTestOwn_" .. key) then return true end
	return player:GetAttribute("Pass_" .. set.product) == true
end

local function save(player: Player, key: string)
	if not store then return end
	task.spawn(function() pcall(store.SetAsync, store, tostring(player.UserId), key) end)
end

local function equip(player: Player, key: string?): (boolean, string, string?)
	key = key or ""
	if key ~= "" and not owns(player, key) then return false, player:GetAttribute("LiftFX") or "", "not owned" end
	player:SetAttribute("LiftFX", key)
	save(player, key)
	return true, key, nil
end

equipRF.OnServerInvoke = function(player, key)
	if key ~= nil and typeof(key) ~= "string" then return false, player:GetAttribute("LiftFX") or "", "bad key" end
	if key and key ~= "" and not Cfg.Sets[key] then return false, player:GetAttribute("LiftFX") or "", "bad key" end
	return equip(player, key)
end

Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("LiftFX", "")
	local saved = nil
	if store then pcall(function() saved = store:GetAsync(tostring(player.UserId)) end) end
	if typeof(saved) ~= "string" or not Cfg.Sets[saved] then saved = nil end
	local joinedAt = os.clock()
	for _, key in ipairs(Cfg.Order) do
		local function changed()
			if not player.Parent then return end
			if not owns(player, key) then
				if player:GetAttribute("LiftFX") == key then player:SetAttribute("LiftFX", "") end -- a gift taken back
			elseif key == saved and player:GetAttribute("LiftFX") == "" then
				player:SetAttribute("LiftFX", key) -- their saved choice, once its pass check lands
			elseif os.clock() - joinedAt > 20 then
				equip(player, key) -- bought (or gifted) during play: worn at once
			end
		end
		player:GetAttributeChangedSignal("Pass_" .. Cfg.Sets[key].product):Connect(changed)
		player:GetAttributeChangedSignal("LiftFXTestOwn_" .. key):Connect(changed)
		changed()
	end
end)
