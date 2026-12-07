local SES = game:GetService("ScriptEditorService")
local src = [==[-- PassSocialService (7 Dec 2026, payer-conversion; the founder's "honest tricks", Gym League study USE list)
-- Two honest social levers for the game passes:
--  1. REAL OWNER COUNTS ("1,204 lifters own VIP"): each user is counted ONCE per pass (data.ownerCounted) in a global
--     DataStore when they own it (bought, gifted or from a bundle). It starts at 0 on the day this went live, so the number
--     can only be lower than the truth, never higher. Published to ReplicatedStorage "Owners_<key>"; the client shows it
--     only from Monetization.OwnersShowAt (Monetization.Owners). Never a made-up number.
--  2. GIFTING: buy a pass for a player in your server. The buyer picks who first (action "GiftPass" { pass, to }); the
--     server checks they're here and don't own it, remembers the pick, then opens the Gift_<pass> product prompt. The
--     receipt (MonetizationService -> PassSocialService.Grant) gives the pass to them for good (MonetizationService.GrantPass,
--     saved like the owner's gifts). If they left or got it meanwhile, or the pick was lost (a crash), the buyer keeps a
--     GIFT CREDIT (data.giftCredits[key]) and the next "GiftPass" sends it without paying again. Nothing is ever lost.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")

local Monetization = require(ReplicatedStorage.Shared.Config.Monetization)
local PlayerData = require(script.Parent.PlayerData)
local ActionService = require(script.Parent.ActionService)
local Analytics = require(script.Parent.Analytics)

local Remotes = ReplicatedStorage.Remotes
local IS_STUDIO = RunService:IsStudio()
local STORE_NAME = if IS_STUDIO then "PassOwners_v1_Studio" else "PassOwners_v1"
local PUBLISH_SECONDS = 120
local PICK_SECONDS = 15 * 60 -- a gift pick is good this long (the prompt is answered long before)

local PassSocialService = {}
local store
local pending = {} -- [buyer userId] = { key, to, at }

local function event(player, kind, info)
	if player and player.Parent then Remotes.PlayerEvent:FireClient(player, kind, info or {}) end
end

------------------------------------------------------------------------
-- 1. Real owner counts
------------------------------------------------------------------------
-- the passes counted: single passes on sale (a bundle counts as its parts: their attributes are set too)
local COUNTED = {}
for _, pass in ipairs(Monetization.Passes) do
	if pass.id and not pass.bundle and pass.store ~= false and not pass.grants then table.insert(COUNTED, pass.key) end
end

local counting = {} -- [userId .. key] = true while a count runs
local function countOnce(player, key: string)
	if not store or player:GetAttribute("Pass_" .. key) ~= true then return end
	local data = PlayerData.Get(player)
	if not data then return end
	local done = type(data.ownerCounted) == "table" and data.ownerCounted or {}
	local tag = player.UserId .. key
	if done[key] or counting[tag] then return end
	counting[tag] = true
	local ok, n = pcall(function()
		return store:UpdateAsync(key, function(old) return (tonumber(old) or 0) + 1 end)
	end)
	counting[tag] = nil
	if not ok then warn("[PassSocialService] count failed: " .. tostring(n)) return end
	done = type(data.ownerCounted) == "table" and table.clone(data.ownerCounted) or {}
	done[key] = true
	PlayerData.SetTable(player, "ownerCounted", done)
	ReplicatedStorage:SetAttribute("Owners_" .. key, tonumber(n))
end

local function watchOwner(player)
	PlayerData.WaitFor(player)
	local t0 = os.clock()
	while player.Parent and player:GetAttribute("PassesChecked") ~= true and os.clock() - t0 < 30 do task.wait(0.5) end
	for _, key in ipairs(COUNTED) do
		task.spawn(countOnce, player, key)
		player:GetAttributeChangedSignal("Pass_" .. key):Connect(function() task.spawn(countOnce, player, key) end)
	end
end

local function publish()
	for _, key in ipairs(COUNTED) do
		local ok, n = pcall(function() return store:GetAsync(key) end)
		if ok and tonumber(n) then ReplicatedStorage:SetAttribute("Owners_" .. key, tonumber(n)) end
		task.wait(0.2)
	end
end

------------------------------------------------------------------------
-- 2. Gifting
------------------------------------------------------------------------
local function credits(player): { [string]: number }
	local data = PlayerData.Get(player)
	return if data and type(data.giftCredits) == "table" then data.giftCredits else {}
end
local function setCredit(player, key: string, add: number)
	local c = table.clone(credits(player))
	c[key] = math.max(0, (tonumber(c[key]) or 0) + add)
	if c[key] == 0 then c[key] = nil end
	PlayerData.SetTable(player, "giftCredits", c)
	player:SetAttribute("GiftCredit_" .. key, c[key])
end

-- may `target` get `key` as a gift now? (here, loaded, passes checked, doesn't own it)
local function canReceive(target, key: string): (boolean, string?)
	if not target or not target.Parent then return false, "gone" end
	if not PlayerData.Get(target) or target:GetAttribute("PassesChecked") ~= true then return false, "loading" end
	if target:GetAttribute("Pass_" .. key) == true then return false, "owned" end
	return true
end

-- the gift arrives: the pass for good, both told, and the server sees it (status, social proof)
local function deliver(buyer, target, key: string): boolean
	local ok = require(script.Parent.MonetizationService).GrantPass(target, key, true)
	if not ok then return false end
	pcall(PlayerData.SaveNow, target)
	local pass = Monetization.PassByKey[key]
	event(buyer, "GiftSent", { to = target.DisplayName, pass = pass.name, key = key })
	event(target, "GiftReceived", { from = buyer.DisplayName, pass = pass.name, key = key })
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= buyer and other ~= target then
			event(other, "GiftShout", { from = buyer.DisplayName, to = target.DisplayName, pass = pass.name })
		end
	end
	pcall(Analytics.Event, buyer, "Gift_Sent_" .. key)
	return true
end

-- action "GiftPass" { pass = key, to = userId }: a credit is sent at once; else the pick is kept and the prompt opens
local function giftPass(player, info)
	if type(info) ~= "table" or type(info.pass) ~= "string" then return end
	local key = info.pass
	local product = Monetization.ProductByKey["Gift_" .. key]
	if not product or not Monetization.PassByKey[key] then return end
	local target = Players:GetPlayerByUserId(tonumber(info.to) or 0)
	if target == player then event(player, "GiftFailed", { reason = "self" }) return end
	local can, why = canReceive(target, key)
	if not can then event(player, "GiftFailed", { reason = why, key = key }) return end
	if (tonumber(credits(player)[key]) or 0) > 0 then
		setCredit(player, key, -1)
		if not deliver(player, target, key) then setCredit(player, key, 1) end
		pcall(PlayerData.SaveNow, player)
		return
	end
	pending[player.UserId] = { key = key, to = target.UserId, at = os.time() }
	if product.id then
		MarketplaceService:PromptProductPurchase(player, product.id)
	else
		print("[PassSocialService] (Studio test) gift pick kept: " .. key .. " -> " .. target.Name .. "; no prompt (no id)")
	end
end

-- (MonetizationService.grantProduct, product.gift) true = handled and saved by the receipt
function PassSocialService.Grant(player, product): boolean
	local key = product.gift
	if not Monetization.PassByKey[key] or not PlayerData.Get(player) then return false end
	local pick = pending[player.UserId]
	pending[player.UserId] = nil
	if pick and pick.key == key and os.time() - pick.at <= PICK_SECONDS then
		local target = Players:GetPlayerByUserId(pick.to)
		if canReceive(target, key) and deliver(player, target, key) then return true end
	end
	-- no one to give it to right now: a credit to send later (nothing lost)
	setCredit(player, key, 1)
	event(player, "GiftCredit", { key = key, pass = Monetization.PassByKey[key].name })
	pcall(Analytics.Event, player, "Gift_Credit_" .. key)
	return true
end

function PassSocialService.Start()
	ActionService.Register("GiftPass", giftPass)
	local function onJoin(player)
		task.spawn(function()
			PlayerData.WaitFor(player)
			for key, n in pairs(credits(player)) do player:SetAttribute("GiftCredit_" .. key, n) end
		end)
		if store then task.spawn(watchOwner, player) end
	end
	local okS, s = pcall(function() return DataStoreService:GetDataStore(STORE_NAME) end)
	if okS then store = s else warn("[PassSocialService] no DataStore: owner counts off. " .. tostring(s)) end
	Players.PlayerAdded:Connect(onJoin)
	for _, player in ipairs(Players:GetPlayers()) do onJoin(player) end
	Players.PlayerRemoving:Connect(function(player) pending[player.UserId] = nil end)
	if store then
		task.spawn(function()
			while true do
				pcall(publish)
				task.wait(PUBLISH_SECONDS)
			end
		end)
	end
end

return PassSocialService
]==]
local f, err = loadstring(src)
assert(f, err)
local parent = game.ServerScriptService.Server
local m = parent:FindFirstChild("PassSocialService") or Instance.new("ModuleScript")
m.Name = "PassSocialService"
m.Parent = parent
SES:UpdateSourceAsync(m, function() return src end)
-- MonetizationService: gift products
local ms = parent.MonetizationService
local s = ms.Source
local find = "	if product.advent then return require(script.Parent.AdventService).Restore(player) end"
local a, b = string.find(s, find, 1, true)
assert(a and not string.find(s, find, b + 1, true), "ms anchor")
if not string.find(s, "PassSocialService", 1, true) then
	s = s:sub(1, b) .. "
	-- (7 Dec, honest tricks) a GIFT: the pass goes to the player the buyer picked (or a gift credit; PassSocialService)
	if product.gift then return require(script.Parent.PassSocialService).Grant(player, product) end" .. s:sub(b + 1)
end
assert(loadstring(s))
SES:UpdateSourceAsync(ms, function() return s end)
-- Main: start it
local main = game.ServerScriptService.Main
local t = main.Source
local f2 = 'table.insert(OPTIONAL_SERVICES, "LimitedService")'
local a2, b2 = string.find(t, f2, 1, true)
assert(a2, "main anchor")
if not string.find(t, '"PassSocialService"', 1, true) then
	t = t:sub(1, b2) .. '
table.insert(OPTIONAL_SERVICES, "PassSocialService") -- (7 Dec, honest tricks: real owner counts + gifting)' .. t:sub(b2 + 1)
end
assert(loadstring(t))
SES:UpdateSourceAsync(main, function() return t end)
return "ok"
