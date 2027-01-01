--[[
	Offers (server; owner approved 19 Nov 2026: "make the dealership and the store easy to find")
	  * The Starter Pack card: offered at a right moment only (K04: small card, never in the
	    tutorial): the first finished race or job paycheck of a session, once the first car is
	    claimed, never once bought, never again after it was closed twice; at most once a session.
	  * The STORE's "!" (HUD SHOP button): player attribute StoreUnseen = store items this player
	    hasn't looked at yet (Config.Menu.Store, the passes in one and the Launch Edition: a new one shows it again).
	  * Measuring (24 Dec, through Track): the Shop funnel (one try per opening), the Offer funnel (one per
	    card / link shown), OfferPrompted / OfferBought per item and place: "store", "card", "paylink", "gift",
	    "short" (the "to go" card, client/ShortCash: it steps the ShortCash funnel, `slot` = the wish it was shown for),
	    "wheel" (spins), "robbery" (the line after a full bag), "roblox" (bought in Roblox's own Shop or outside the game: no window of ours).
	Saved in profile.Activities.offers = { seen = { [key] = true }, shown = n, closed = n }.
	Remote OfferCall(what, key?, where?, slot?): "seen", "prompted", "closed" (the card), "storeSeen".
	Remote OfferPush: { kind = "starter" }.
	Studio hook: server player attribute TestOfferReset = true clears the saved state and the session.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Shop = require(ReplicatedStorage.Shared:WaitForChild("Shop"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
local Track = require(script.Parent:WaitForChild("Track")) :: any

local Offers = {}

local MAX_CLOSED = 2 -- the card never comes back after it was closed this many times
local WHERE = { store = true, card = true, paylink = true, wheel = true, gift = true, short = true, crates = true, robbery = true }

local items: { [string]: boolean } = {} -- the ones that count for the "!"
local known: { [string]: boolean } = {} -- everything we sell
local byId: { [number]: string } = {}
local function sold(key: string, id: number?, new: boolean?)
	if id and id ~= 0 then
		byId[id] = key
		known[key] = true
		items[key] = new
	end
end
for _, it in Config.Menu.Store do
	sold(it.key, it.id, true)
end
sold(Shop.Bundle.key, Shop.Bundle.id, true)
sold(Shop.Launch.key, Shop.Launch.id, true)
for _, p in Shop.Cash do
	sold(p.key, p.id)
end
sold(Shop.Boost.key, Shop.Boost.id)
sold("spin", Config.Products.Spin)
for _, r in Shop.Robber do -- (1 Jan 2027)
	sold(r.key, r.id)
end
sold(Shop.Truck.key, Shop.Truck.id)
for _, p in require(ReplicatedStorage.Shared:WaitForChild("SkyfreightRules")).Packs do
	sold(p.key, p.id)
end
for pass, id in Shop.Gifts do
	sold("gift_" .. string.lower(pass), id)
end

local offeredThisSession: { [Player]: boolean } = {}
local lastWhere: { [Player]: { [string]: string } } = {} -- [key] = where the last buy window was opened ("short:<slot>")
local calls: { [Player]: { n: number, t: number } } = {}
local push: RemoteEvent

local function state(player: Player): { [string]: any }?
	local profile = PlayerData.get(player) :: any
	if not (profile and profile.Loaded and type(profile.Activities) == "table") then
		return nil
	end
	local o = profile.Activities.offers
	if type(o) ~= "table" then
		o = {}
		profile.Activities.offers = o
	end
	o.seen = if type(o.seen) == "table" then o.seen else {}
	o.shown = if type(o.shown) == "number" then o.shown else 0
	o.closed = if type(o.closed) == "number" then o.closed else 0
	return o
end

-- got to step `inShop` of this opening of the shop, or step `inOffer` of this card / link
local function reached(player: Player, key: string, where: string, inShop: number, inOffer: number)
	local slot = string.match(where, "^short:(.+)$")
	if where == "store" then
		Track.step(player, "Shop", "", inShop)
	elseif slot then
		Track.step(player, "ShortCash", slot, inShop) -- (the same places: 3 = the buy window, 4 = bought)
	else
		Track.step(player, "Offer", key, inOffer)
	end
end

-- really sold: a pass when its window says so, a product when its receipt is saved (Store.processReceipt)
function Offers.bought(player: Player, id: number)
	local key = byId[id]
	if key then
		local from = lastWhere[player]
		local where = from and from[key] or "roblox"
		if from then
			from[key] = nil
		end
		Track.event(player, "OfferBought", 1, key, string.match(where, "^%a+"), Track.band(player))
		reached(player, key, where, 4, 3)
	end
end

local function paintUnseen(player: Player)
	local o = state(player)
	if not o then
		return
	end
	local n = 0
	for key in items do
		if not o.seen[key] then
			n += 1
		end
	end
	player:SetAttribute("StoreUnseen", n)
end

-- a right moment (a finished race, a job paycheck): the Starter Pack card, if it's still wanted
function Offers.moment(player: Player)
	if offeredThisSession[player] or player:GetAttribute("StarterPack") == true or player:GetAttribute("StarterNoCar") or player:GetAttribute("Guide") or player:GetAttribute("RoundNew") then -- (24 Nov: never during the new-player guide; 27 Dec: nor before the first pay)
		return
	end
	local profile = PlayerData.get(player) :: any
	local o = state(player)
	if not (o and profile.Claimed == true) or o.closed >= MAX_CLOSED then
		return
	end
	push:FireClient(player, { kind = "starter" }) -- (once a session: from the moment it was really on the screen, "seen")
end

function Offers.init(ctx: any)
	push = ctx.remote("RemoteEvent", "OfferPush")
	local call: RemoteFunction = ctx.remote("RemoteFunction", "OfferCall")
	-- the moments: Activities notes "races", Jobs "jobtasks" = a delivery or fare just paid (Goals' note, wrapped here; "paychecks"
	-- come in the middle of a run: the card lay over a timed delivery for 2 kids of 3)
	local note = ctx.note
	ctx.note = function(player: Player, what: string, n: number, ...)
		note(player, what, n, ...)
		if what == "races" or what == "jobtasks" then
			task.delay(3, Offers.moment, player) -- (after the race result / paycheck popup)
		end
	end
	call.OnServerInvoke = function(player: Player, what: any, key: any, where: any, slot: any)
		-- (a few calls a second at most: they only count)
		local c = calls[player]
		local now = os.clock()
		if not c or now - c.t > 10 then
			c = { n = 0, t = now }
			calls[player] = c
		end
		c.n += 1
		if c.n > 30 then
			return false
		end
		local o = state(player)
		if not o then
			return false
		end
		if what == "storeSeen" then
			for k in items do
				o.seen[k] = true
			end
			paintUnseen(player)
			Track.open(player, "Shop", "", "menu", Track.band(player), Track.VERSION)
			return true
		end
		if type(key) ~= "string" or not known[key] or type(where) ~= "string" or not WHERE[where] then
			return false
		end
		local short = where == "short"
		if short and (type(slot) ~= "string" or #slot > 60) then
			return false
		end
		if what == "seen" then
			if where == "card" then
				o.shown += 1
				offeredThisSession[player] = true
			end
			if short then
				Track.step(player, "ShortCash", slot, 2)
			else
				Track.open(player, "Offer", key, key, where, Track.VERSION)
			end
		elseif what == "prompted" then
			lastWhere[player] = lastWhere[player] or {}
			local place = if short then "short:" .. slot else where
			lastWhere[player][key] = place
			Track.event(player, "OfferPrompted", 1, key, where, Track.band(player))
			reached(player, key, place, 3, 2)
		elseif what == "closed" and where == "card" then
			o.closed += 1
		else
			return false
		end
		return true
	end
	-- (closed without buying: a later sale of it is not this window's)
	local function closed(player: Player, id: number)
		local key = byId[id]
		if key and lastWhere[player] then
			lastWhere[player][key] = nil
		end
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, id: number, ok: boolean)
		-- (free trials say ok too: before switching them on, ask GetPassOwnershipAsync here and in Store)
		if ok then
			Offers.bought(player, id)
		else
			closed(player, id)
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, id: number, ok: boolean)
		local player = Players:GetPlayerByUserId(userId)
		if player and not ok then
			closed(player, id)
		end
	end)
	local function join(player: Player)
		task.spawn(function()
			local deadline = os.clock() + 60
			while player.Parent and os.clock() < deadline and not state(player) do
				task.wait(0.5)
			end
			paintUnseen(player)
		end)
		if RunService:IsStudio() then
			player:GetAttributeChangedSignal("TestOfferReset"):Connect(function()
				local profile = PlayerData.get(player) :: any
				if player:GetAttribute("TestOfferReset") == true and profile and type(profile.Activities) == "table" then
					profile.Activities.offers = nil
					offeredThisSession[player] = nil
					player:SetAttribute("TestOfferReset", nil)
					paintUnseen(player)
				end
			end)
		end
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		join(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		offeredThisSession[player] = nil
		lastWhere[player] = nil
		calls[player] = nil
	end)
end

return Offers
