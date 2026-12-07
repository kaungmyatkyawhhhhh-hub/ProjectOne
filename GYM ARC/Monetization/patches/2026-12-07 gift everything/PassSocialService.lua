-- PassSocialService (7 Dec 2026, payer-conversion; the founder's "honest tricks", Gym League study USE list)
-- Two honest social levers for the game passes:
--  1. REAL OWNER COUNTS ("1,204 lifters own VIP"): each user is counted ONCE per pass (data.ownerCounted) in a global
--     DataStore when they own it (bought, gifted or from a bundle). It starts at 0 on the day this went live, so the number
--     can only be lower than the truth, never higher. Published to ReplicatedStorage "Owners_<key>"; the client shows it
--     only from Monetization.OwnersShowAt (Monetization.Owners). Never a made-up number.
--  2. GIFTING: buy a pass for a player in your server. The buyer picks who first (action "GiftPass" { pass, to }); the
--     server checks they're here and don't own it, remembers the pick, then opens the Gift_<pass> product prompt. The
--     receipt (MonetizationService -> PassSocialService.Grant) gives the pass to them for good (MonetizationService.GrantPass,
--     saved like the owner's gifts). If they got it meanwhile, or the pick was lost (a crash), the buyer keeps a
--     GIFT CREDIT (data.giftCredits[key]) and the next "GiftPass" sends it without paying again. Nothing is ever lost.
--  3. (owner, 7 Dec: "GIFT option for every gamepass and product") GIFT ANYTHING: every product on sale too
--     (Monetization.Giftable). A product gift is the SAME product bought with a gift pick: action "GiftSend"
--     { kind = "product", key, to } keeps the pick and opens the product's prompt; MonetizationService's ProcessReceipt asks
--     PassSocialService.ProductGift first, which gives the product to the RECIPIENT (the buyer's receipt id stops a double
--     grant). A LIMITED (North Star) gift reserves one unit of the real stock for the recipient (LimitedService.Buy).
--     A recipient who LEFT before the receipt: the gift waits in the DataStore inbox "GiftInbox_v1" (by user id, one entry
--     per purchase id) and is given on their next join (data.giftsIn stops a double grant). Pass gifts use it too.
--     "GiftCheck" { kind, key } answers "GiftTargets": each player here and whether they can get it (OWNED for one-time
--     items). Rate limit: a gift action every 2 s, at most 10 gift prompts in 5 minutes. All checks are here.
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
local INBOX_NAME = if IS_STUDIO then "GiftInbox_v1_Studio" else "GiftInbox_v1"
local PUBLISH_SECONDS = 120
-- (founder, 7 Dec: a purchase must never land on a gift it wasn't made for) a gift pick is good 2 minutes: long enough for a
-- slow receipt, short enough that a later normal buy of the same product can't be sent to someone by an old pick
local PICK_SECONDS = 120
local PROMPT_OPEN_SECONDS = 30 -- one gift prompt at a time: a new one only after the last is answered (or 30 s)
local ACTION_GAP = 2 -- seconds between two gift actions of one player
local PROMPTS_MAX, PROMPTS_WINDOW = 10, 5 * 60

local PassSocialService = {}
local store, inbox
local pending = {} -- [buyer userId] = { kind = "pass" | "product", key, to, toName, at }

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

-- does `target` own this pass (or, for a bundle, the bundle or any part of it)?
local function ownsPass(target, key: string): boolean
	if target:GetAttribute("Pass_" .. key) == true then return true end
	for _, part in ipairs(Monetization.BundleParts(Monetization.PassByKey[key]) or {}) do
		if target:GetAttribute("Pass_" .. part) == true then return true end
	end
	return false
end

-- may `target` get `key` as a gift now? (here, loaded, passes checked, doesn't own it)
local function canReceive(target, key: string): (boolean, string?)
	if not target or not target.Parent then return false, "gone" end
	if not PlayerData.Get(target) or target:GetAttribute("PassesChecked") ~= true then return false, "loading" end
	if ownsPass(target, key) then return false, "owned" end
	return true
end

-- may `target` get this PRODUCT as a gift now? One-time items they already have are "owned"; a restricted player never
-- gets paid random items (Monetization.Allowed)
local function canReceiveProduct(target, product): (boolean, string?)
	if not target or not target.Parent then return false, "gone" end
	local data = PlayerData.Get(target)
	if not data then return false, "loading" end
	if not Monetization.Allowed(product.key, target) then return false, "restricted" end
	if product.key == "StarterPack" and type(data.starterPack) == "table" and data.starterPack.bought then return false, "owned" end
	if product.key == "PremiumPack" and type(data.premiumPack) == "table" and data.premiumPack.bought then return false, "owned" end
	if product.limited and target:GetAttribute("Limited_" .. product.limited) then return false, "owned" end
	if product.variant then
		local state = require(ReplicatedStorage.Shared.Config.Alters).State(data)
		if type(state.variants) == "table" and state.variants[product.variant] then return false, "owned" end
	end
	return true
end

-- the inbox: a gift for someone who left waits here until they join (one entry per purchase id: a retry adds nothing)
local function toInbox(toUserId: number, gift): boolean
	if not inbox then return false end
	local ok, err = pcall(function()
		inbox:UpdateAsync(tostring(toUserId), function(old)
			old = type(old) == "table" and old or {}
			for _, g in ipairs(old) do if g.id == gift.id then return old end end
			table.insert(old, gift)
			return old
		end)
	end)
	if not ok then warn("[PassSocialService] inbox write failed: " .. tostring(err)) end
	return ok
end

local function itemName(kind: string, key: string): string
	local item = if kind == "pass" then Monetization.PassByKey[key] else Monetization.ProductByKey[key]
	return item and item.name or key
end

-- both told, and the server sees it
local function announce(buyer, target, kind: string, key: string)
	local name = itemName(kind, key)
	event(buyer, "GiftSent", { to = target.DisplayName, pass = name, item = name, key = key })
	event(target, "GiftReceived", { from = buyer.DisplayName, pass = name, item = name, key = key })
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= buyer and other ~= target then
			event(other, "GiftShout", { from = buyer.DisplayName, to = target.DisplayName, pass = name })
		end
	end
	pcall(Analytics.Event, buyer, "Gift_Sent_" .. key)
end

-- the gift arrives: the pass for good, both told, and the server sees it (status, social proof)
local function deliver(buyer, target, key: string): boolean
	local ok = require(script.Parent.MonetizationService).GrantPass(target, key, true)
	if not ok then return false end
	pcall(PlayerData.SaveNow, target)
	announce(buyer, target, "pass", key)
	return true
end

-- the rate limit: true = this player may make a gift action now (`prompt`: it opens a purchase prompt)
local lastAction, prompts = {}, {}
local function allowed(player, prompt: boolean): boolean
	local uid = player.UserId
	local t = os.clock()
	-- (founder, 7 Dec) ONE prompt per tap: never a second gift prompt while one is still open
	local open = pending[uid]
	if prompt and open and open.openAt and t - open.openAt < PROMPT_OPEN_SECONDS then return false end
	if lastAction[uid] and t - lastAction[uid] < ACTION_GAP then return false end
	lastAction[uid] = t
	if not prompt then return true end
	local list = prompts[uid] or {}
	local kept = {}
	for _, at in ipairs(list) do if t - at < PROMPTS_WINDOW then table.insert(kept, at) end end
	if #kept >= PROMPTS_MAX then prompts[uid] = kept return false end
	table.insert(kept, t)
	prompts[uid] = kept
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
	if not allowed(player, true) then event(player, "GiftFailed", { reason = "slow", key = key }) return end
	pending[player.UserId] = { kind = "pass", key = key, to = target.UserId, toName = target.DisplayName, at = os.time(), openAt = os.clock() }
	if product.id then
		MarketplaceService:PromptProductPurchase(player, product.id)
	else
		print("[PassSocialService] (Studio test) gift pick kept: " .. key .. " -> " .. target.Name .. "; no prompt (no id)")
	end
end

-- a PRODUCT gift: the pick is kept, then the product's own prompt (a limited reserves a unit for the recipient first)
local function giftProduct(player, info)
	local key = info.key
	local product = Monetization.ProductByKey[key]
	if not Monetization.Giftable("product", key) then return end
	local target = Players:GetPlayerByUserId(tonumber(info.to) or 0)
	if target == player then event(player, "GiftFailed", { reason = "self" }) return end
	local can, why = canReceiveProduct(target, product)
	if not can then event(player, "GiftFailed", { reason = why, key = key }) return end
	if not allowed(player, true) then event(player, "GiftFailed", { reason = "slow", key = key }) return end
	pending[player.UserId] = { kind = "product", key = key, to = target.UserId, toName = target.DisplayName, at = os.time(), openAt = os.clock() }
	if product.limited then
		-- the real stock: one unit reserved for the RECIPIENT, then LimitedService opens the prompt (or says why not)
		require(script.Parent.LimitedService).Buy(player, product.limited, target)
		return
	end
	MarketplaceService:PromptProductPurchase(player, product.id)
end

-- action "GiftSend" { kind = "pass" | "product", key, to }
local function giftSend(player, info)
	if type(info) ~= "table" or type(info.key) ~= "string" then return end
	if info.kind == "pass" then
		if not allowed(player, false) then return end
		lastAction[player.UserId] = nil -- (giftPass counts its own prompt)
		giftPass(player, { pass = info.key, to = info.to })
	elseif info.kind == "product" then
		giftProduct(player, info)
	end
end

-- action "GiftCheck" { kind, key }: who here can get it ("ok") or why not ("owned" / "loading" / "restricted")
local function giftCheck(player, info)
	if type(info) ~= "table" or type(info.key) ~= "string" then return end
	if not Monetization.Giftable(info.kind, info.key) then return end
	local list = {}
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			local can, why
			if info.kind == "pass" then can, why = canReceive(other, info.key)
			else can, why = canReceiveProduct(other, Monetization.ProductByKey[info.key]) end
			list[tostring(other.UserId)] = if can then "ok" else (why or "no")
		end
	end
	event(player, "GiftTargets", { kind = info.kind, key = info.key, list = list,
		credit = if info.kind == "pass" then (tonumber(credits(player)[info.key]) or 0) else 0 })
end

-- (MonetizationService.grantProduct, product.gift) true = handled and saved by the receipt
function PassSocialService.Grant(player, product, purchaseId: string?): boolean
	local key = product.gift
	if not Monetization.PassByKey[key] or not PlayerData.Get(player) then return false end
	local pick = pending[player.UserId]
	if pick and pick.kind == "pass" and pick.key == key and os.time() - pick.at <= PICK_SECONDS then
		pending[player.UserId] = nil
		local target = Players:GetPlayerByUserId(pick.to)
		if canReceive(target, key) and deliver(player, target, key) then return true end
		-- (owner, 7 Dec) they left: it waits in their inbox and is theirs on their next join
		if not (target and target.Parent) and purchaseId and toInbox(pick.to, { id = tostring(purchaseId), kind = "pass", key = key,
			from = player.DisplayName, at = os.time() }) then
			event(player, "GiftSent", { to = pick.toName or "them", pass = Monetization.PassByKey[key].name, key = key, later = true })
			pcall(Analytics.Event, player, "Gift_Sent_" .. key)
			return true
		end
	elseif pick and pick.kind == "pass" and pick.key == key then
		pending[player.UserId] = nil
	end
	-- no one to give it to right now: a credit to send later (nothing lost)
	setCredit(player, key, 1)
	event(player, "GiftCredit", { key = key, pass = Monetization.PassByKey[key].name })
	pcall(Analytics.Event, player, "Gift_Credit_" .. key)
	return true
end

-- (MonetizationService.processReceipt, before the normal grant) a product bought as a GIFT: returns handled, granted.
-- handled = false: no gift pick for this product (the buyer gets it as usual). `grant(player, product, purchaseId)` is
-- MonetizationService's own grant, run on the recipient.
function PassSocialService.ProductGift(buyer, product, purchaseId: string, grant): (boolean, boolean)
	local pick = pending[buyer.UserId]
	if not pick or pick.kind ~= "product" or pick.key ~= product.key or os.time() - pick.at > PICK_SECONDS then return false, false end
	local target = Players:GetPlayerByUserId(pick.to)
	if pick.testAway then target = nil end -- (Studio test: as if they left)
	if target and target.Parent then
		local can, why = canReceiveProduct(target, product)
		if can then
			if not grant(target, product, purchaseId) then return true, false end -- (Roblox retries; the pick is kept)
			pending[buyer.UserId] = nil
			pcall(PlayerData.SaveNow, target)
			announce(buyer, target, "product", product.key)
			return true, true
		end
		if why == "loading" then return true, false end
		-- they got it meanwhile (a one-time item): the buyer keeps what they paid for
		pending[buyer.UserId] = nil
		event(buyer, "GiftFailed", { reason = "ownedNow", key = product.key, item = product.name })
		return false, false
	end
	-- (owner, 7 Dec) they left: the gift waits in their inbox and is theirs on their next join
	local entry = { id = tostring(purchaseId), kind = "product", key = product.key, from = buyer.DisplayName, at = os.time() }
	if product.limited then
		-- (founder, 7 Dec) a LIMITED takes its unit now, at the purchase: the serial is theirs even if it sells out before
		-- they join (their join grant finds this purchase as "again" and gives exactly that serial). Same PurchaseId = same unit.
		local outcome, serial = require(script.Parent.LimitedService).Claim(pick.to, product.limited, tostring(purchaseId))
		if not outcome then return true, false end -- (the stock record failed: Roblox retries the receipt)
		entry.serial = serial
	end
	if not toInbox(pick.to, entry) then
		return true, false
	end
	pending[buyer.UserId] = nil
	event(buyer, "GiftSent", { to = pick.toName or "them", pass = product.name, item = product.name, key = product.key, later = true })
	pcall(Analytics.Event, buyer, "Gift_Sent_" .. product.key)
	return true, true
end

-- gifts that waited in the inbox: given now (data.giftsIn = the purchase ids already given), then taken out
local function drainInbox(player)
	if not inbox then return end
	PlayerData.WaitFor(player)
	local t0 = os.clock()
	while player.Parent and player:GetAttribute("PassesChecked") ~= true and os.clock() - t0 < 30 do task.wait(0.5) end
	if not player.Parent then return end
	local ok, list = pcall(function() return inbox:GetAsync(tostring(player.UserId)) end)
	if not ok or type(list) ~= "table" or #list == 0 then return end
	local data = PlayerData.Get(player)
	if not data then return end
	local got = type(data.giftsIn) == "table" and table.clone(data.giftsIn) or {}
	local Monet = require(script.Parent.MonetizationService)
	local done, shown = {}, {}
	for _, g in ipairs(list) do
		if type(g) == "table" and g.id then
			if got[g.id] then
				done[g.id] = true
			else
				local given = false
				if g.kind == "pass" and Monetization.PassByKey[g.key] then
					given = ownsPass(player, g.key) or Monet.GrantPass(player, g.key, true)
				elseif g.kind == "product" and Monetization.ProductByKey[g.key] and Monet.GrantProduct then
					local okG, res = pcall(Monet.GrantProduct, player, Monetization.ProductByKey[g.key], g.id)
					given = okG and res == true
				end
				if given then
					got[g.id] = os.time()
					done[g.id] = true
					table.insert(shown, g)
				end
			end
		end
	end
	-- keep the newest 50 ids
	local ids = {}
	for id, at in pairs(got) do table.insert(ids, { id, tonumber(at) or 0 }) end
	table.sort(ids, function(a, b) return a[2] > b[2] end)
	for i = 51, #ids do got[ids[i][1]] = nil end
	PlayerData.SetTable(player, "giftsIn", got)
	-- they have it now (in this session's save): told at once, even if the save below has to wait for the autosave
	for i, g in ipairs(shown) do
		-- (founder, 7 Dec: "X GIFTED YOU!" within 1-2 s of the grant) 1 s, then 4 s apart; the client waits for a free
		-- moment (at most 2 s more) so it isn't lost under the join intro
		task.delay(1 + (i - 1) * 4, function()
			if not player.Parent then return end
			local name = itemName(g.kind, g.key)
			event(player, "GiftReceived", { from = tostring(g.from or "A player"), pass = name, item = name, key = g.key })
		end)
	end
	if not PlayerData.SaveNow(player) then return end -- (not taken out: the next join tries again; giftsIn stops a double)
	pcall(function()
		inbox:UpdateAsync(tostring(player.UserId), function(old)
			if type(old) ~= "table" then return nil end
			local keep = {}
			for _, g in ipairs(old) do if not (type(g) == "table" and done[g.id]) then table.insert(keep, g) end end
			return keep
		end)
	end)
end

function PassSocialService.Start()
	ActionService.Register("GiftPass", giftPass)
	ActionService.Register("GiftSend", giftSend)
	ActionService.Register("GiftCheck", giftCheck)
	local okI, i = pcall(function() return DataStoreService:GetDataStore(INBOX_NAME) end)
	if okI then inbox = i else warn("[PassSocialService] no DataStore: gift inbox off. " .. tostring(i)) end
	local function onJoin(player)
		task.spawn(function()
			PlayerData.WaitFor(player)
			for key, n in pairs(credits(player)) do player:SetAttribute("GiftCredit_" .. key, n) end
		end)
		task.spawn(drainInbox, player)
		if store then task.spawn(watchOwner, player) end
	end
	local okS, s = pcall(function() return DataStoreService:GetDataStore(STORE_NAME) end)
	if okS then store = s else warn("[PassSocialService] no DataStore: owner counts off. " .. tostring(s)) end
	Players.PlayerAdded:Connect(onJoin)
	for _, player in ipairs(Players:GetPlayers()) do onJoin(player) end
	Players.PlayerRemoving:Connect(function(player)
		pending[player.UserId] = nil
		lastAction[player.UserId] = nil
		prompts[player.UserId] = nil
	end)
	-- a cancelled prompt drops the pick (so a later normal buy of the same product isn't sent to them)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, isPurchased)
		local pick = pending[userId]
		if not pick then return end
		local id = if pick.kind == "pass" then (Monetization.ProductByKey["Gift_" .. pick.key] or {}).id else (Monetization.ProductByKey[pick.key] or {}).id
		if id ~= productId then return end
		if isPurchased then pick.openAt = nil else pending[userId] = nil end -- (bought: the receipt uses the pick; the prompt is closed)
	end)
	-- Studio only: Workspace TestGiftInbox = "<kind>:<key>" puts a gift from "Studio Test" in the first player's inbox and
	-- runs the join drain again (the left-the-server path without a second account)
	if IS_STUDIO then
		workspace:GetAttributeChangedSignal("TestGiftInbox"):Connect(function()
			local v = workspace:GetAttribute("TestGiftInbox")
			local kind, key = string.match(tostring(v or ""), "^(%a+):(.+)$")
			local p = Players:GetPlayers()[1]
			if not (kind and key and p) then return end
			local id = "test-" .. os.time() .. "-" .. math.random(1000, 9999)
			print("[PassSocialService] (Studio test) inbox " .. tostring(toInbox(p.UserId, { id = id, kind = kind, key = key, from = "Studio Test", at = os.time() })) .. " " .. kind .. ":" .. key)
			task.spawn(drainInbox, p)
		end)
		-- TestGiftPick = "<userId>:<kind>:<key>": the first player's gift pick to that user (a 2nd test client), no prompt;
		-- then TestReceipt "<productId>:<purchaseId>" finishes it through the real ProcessReceipt. "...:away" at the end = the
		-- receipt treats the recipient as gone (the inbox path, even for yourself: then TestGiftInbox drains it as a join)
		workspace:GetAttributeChangedSignal("TestGiftPick"):Connect(function()
			local raw = tostring(workspace:GetAttribute("TestGiftPick") or "")
			local away = string.sub(raw, -5) == ":away"
			if away then raw = string.sub(raw, 1, -6) end
			local to, kind, key = string.match(raw, "^(%d+):(%a+):(.+)$")
			local p = Players:GetPlayers()[1]
			if not (to and p) then return end
			local target = Players:GetPlayerByUserId(tonumber(to))
			pending[p.UserId] = { kind = kind, key = key, to = tonumber(to), toName = target and target.DisplayName or "them", at = os.time(), testAway = away or nil }
			print("[PassSocialService] (Studio test) gift pick " .. p.Name .. " -> " .. to .. " " .. kind .. ":" .. key)
		end)
	end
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
