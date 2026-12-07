-- LiftFXService (7 Dec 2026, worker lift-fx). Owns which LIFT FX set a player has EQUIPPED (Config.LiftFX).
-- Player attribute "LiftFX" = equipped key ("" = default effect). Only an OWNED set can be equipped (game pass check on
-- the server; passId 0 = not on sale yet, so only Studio test owners via attribute LiftFXTestOwn_<key>).
-- One set at a time; the perk (CRITICAL chance) reads this attribute on the server (Config.LiftFX.CritFor).
-- Remote: ReplicatedStorage.Remotes.LiftFXEquip (RemoteFunction) (key) -> ok, equippedKey, reason
-- Owned list for the Store: player attributes LiftFXOwn_<key> = true (set on join and after a purchase).
-- The choice persists in DataStore "LiftFXEquip_v1" (one small key per user; failures just fall back to default).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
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
	if (set.passId or 0) <= 0 then return false end
	local ok, has = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, set.passId)
	return ok and has == true
end

local function refreshOwned(player: Player)
	for _, key in ipairs(Cfg.Order) do
		player:SetAttribute("LiftFXOwn_" .. key, owns(player, key) or nil)
	end
end

local function save(player: Player, key: string)
	if not store then return end
	task.spawn(function() pcall(store.SetAsync, store, tostring(player.UserId), key) end)
end

local function equip(player: Player, key: string?): (boolean, string, string?)
	key = key or ""
	if key ~= "" and not player:GetAttribute("LiftFXOwn_" .. key) then
		if not owns(player, key) then return false, player:GetAttribute("LiftFX") or "", "not owned" end
		player:SetAttribute("LiftFXOwn_" .. key, true)
	end
	player:SetAttribute("LiftFX", key)
	save(player, key)
	return true, key, nil
end

equipRF.OnServerInvoke = function(player, key)
	if key ~= nil and typeof(key) ~= "string" then return false, player:GetAttribute("LiftFX") or "", "bad key" end
	if key and #key > 24 then return false, player:GetAttribute("LiftFX") or "", "bad key" end
	return equip(player, key)
end

Players.PlayerAdded:Connect(function(player)
	player:SetAttribute("LiftFX", "")
	refreshOwned(player)
	local saved = nil
	if store then pcall(function() saved = store:GetAsync(tostring(player.UserId)) end) end
	if typeof(saved) == "string" and saved ~= "" and player:GetAttribute("LiftFXOwn_" .. saved) then
		player:SetAttribute("LiftFX", saved)
	end
end)

-- bought in game: own it and wear it right away
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
	if not bought then return end
	for _, key in ipairs(Cfg.Order) do
		if Cfg.Sets[key].passId == passId then
			player:SetAttribute("LiftFXOwn_" .. key, true)
			equip(player, key)
		end
	end
end)
