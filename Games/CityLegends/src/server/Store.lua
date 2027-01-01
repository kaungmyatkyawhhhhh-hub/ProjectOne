--[[
	Store (server)
	Robux: the game passes and the developer products (owner, 18 Nov 2026; Config.Passes,
	Config.Products, the STORE tab in MainMenu).
	  * Passes: owned is checked at join (UserOwnsGamePassAsync) and on a buy mid-session
	    (PromptGamePassPurchaseFinished), cached as player attributes Cash2x / Vip / DoublePay.
	    A pass also counts when it was a gift or in the three-pass bundle (saved: Rewards.Gifted).
	    Roblox Premium, and Roblox Plus that took its place (24 Dec), are the attribute Premium.
	  * Store.earnMult(player, kind): what driving ("drive"), cut-ups ("cut") and jobs ("job") pay
	    is multiplied by: 2x Cash x2, the one-hour boost one more time the pay, Premium / Plus +10%, VIP +20%.
	    Races and duels never call it (no paid power in competitions). Double Pay is for the jobs system to read.
	  * Everything else for Robux (cash packs, the boost, the bundle, the Launch Edition, gifts): shared/Shop.lua.
	  * VIP: a VIP tag over the head (the chat tag is client side: MainMenu), free VIP bays (Parking).
	  * ProcessReceipt: the game's ONLY receipt handler. Idempotent: the PurchaseId is kept in the
	    save (profile.Rewards.Receipts, the last 50) and the grant is saved before it is confirmed;
	    a failed save undoes the grant and Roblox retries. NotProcessedYet while the save isn't loaded.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Shop = require(Shared:WaitForChild("Shop"))
local Skyfreight = require(Shared:WaitForChild("SkyfreightRules"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local Store = {}

local deps: any = {} -- Rewards, Houses, Cars, notify (set by init: no require loops)

---------------------------------------------------------------------
-- Pass ownership and the pay multipliers
---------------------------------------------------------------------
function Store.earnMult(player: Player, kind: string): number
	local m = if player:GetAttribute("Cash2x") == true then 2 else 1
	if ((player:GetAttribute("BoostLeft") :: number?) or 0) > 0 then
		-- (one more time the pay. The jobs double it once more for Double Pay: there it is worth half)
		m += if kind == "job" and player:GetAttribute("DoublePay") == true then 0.5 else 1
	end
	if player:GetAttribute("Premium") == true then
		m *= Config.PremiumBonus
	end
	if player:GetAttribute("Vip") == true then
		m *= Config.VipBonus
	end
	return m
end

local function vipTag(player: Player)
	local head = player.Character and player.Character:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("VipTag")
	if player:GetAttribute("Vip") ~= true then
		if old then
			old:Destroy()
		end
		return
	end
	if old then
		return
	end
	-- (above the Luxe card title at 2.9, never on it)
	local bb = Instance.new("BillboardGui")
	bb.Name = "VipTag"
	bb.Size = UDim2.fromScale(2.4, 0.7)
	bb.StudsOffset = Vector3.new(0, 3.9, 0)
	bb.MaxDistance = 140
	bb.PlayerToHideFrom = player -- (24 Dec: your own tags lay over the cards at the top)
	bb.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = "VIP"
	label.TextColor3 = Color3.fromRGB(255, 214, 110)
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	label.TextStrokeTransparency = 0.3
	label.Parent = bb
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(255, 236, 170), Color3.fromRGB(214, 150, 40))
	grad.Rotation = 90
	grad.Parent = label
	bb.Parent = head
end

local function member(player: Player)
	local ok, plus = pcall(function()
		return (player :: any).HasRobloxSubscription
	end)
	player:SetAttribute("Premium", player.MembershipType == Enum.MembershipType.Premium or (ok and plus == true))
end

-- every pass: the three of the shop, and the robbers' (shared/Shop.Robber; id 0 = not on Roblox yet)
local PASSES: { [string]: number } = table.clone(Config.Passes)
for _, r in Shop.Robber do
	if r.id ~= 0 then
		PASSES[r.pass] = r.id
	end
end

local function checkPasses(player: Player)
	member(player)
	for name, id in PASSES do
		for try = 1, 5 do -- (24 Dec audit) Roblox didn't answer: asked again, or somebody who paid goes without all visit
			if player:GetAttribute(name) == true or not player.Parent then
				break
			end
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
			end)
			if ok then
				if owns == true then
					player:SetAttribute(name, true)
				end
				break
			end
			task.wait(try * 2)
		end
	end
	vipTag(player)
end

---------------------------------------------------------------------
-- Receipts
---------------------------------------------------------------------
-- each grant changes the profile and returns (undo, after): undo puts it back if the save fails,
-- after runs once the purchase is saved (messages, rebuilding the house); nil = can't grant now
local grants: { [number]: (Player, any, any, string) -> ((() -> ())?, (() -> ())?) } = {}

grants[Config.Products.Spin] = function(player, _profile, d)
	d.Spins.wheel = (d.Spins.wheel or 0) + Shop.Spins
	return function()
		d.Spins.wheel -= Shop.Spins
	end, function()
		deps.Rewards.send(player, { kind = "bought", what = Shop.Spins .. " " .. Config.Rewards.Wheels.wheel.name })
		deps.Rewards.refresh(player)
	end
end

local function money(n: number): string -- "$130,000"
	return "$" .. (string.gsub(string.reverse((string.gsub(string.reverse(tostring(n)), "(%d%d%d)", "%1,"))), "^,", ""))
end

-- cash for a receipt (the money chart calls it `name`)
local function payIn(player: Player, amount: number, name: string, words: string?): (() -> (), (() -> ())?)
	PlayerData.addCash(player, amount, "IAP", name)
	return function()
		PlayerData.addCash(player, -amount, "IAP", name)
	end, if words then function()
		deps.notify(player, words)
	end else nil
end

-- (24 Dec) a product that can't be given twice, bought once more past the shop's block: worth the 49 cash pack
local AGAIN = Shop.Cash[1].cash

local function starterCarLeft(profile: any): boolean
	for _, c in Config.Menu.StarterChoices do
		local id = if deps.Cars.forSale(c.id) or not c.fallback then c.id else c.fallback
		-- (one that waits at the airport counts as his: ClaimStarter refuses it)
		if not profile.Owned[id] and not (require(script.Parent:WaitForChild("Crates")) :: any).isWaiting(profile, id) then
			return true
		end
	end
	return false
end

grants[Config.Products.StarterPack] = function(player, profile, d)
	local cash = Config.StarterPackCash
	if d.StarterPack then
		return payIn(player, AGAIN, "Starter Pack", "Starter Pack already claimed: +" .. money(AGAIN))
	end
	-- a pick waits only if one of the starter cars isn't owned yet; else more cash (the shop says so before the buy)
	local free = starterCarLeft(profile)
	local extra = if free then 0 else Config.StarterPackNoCar
	d.StarterPack = true
	d.StarterPick = free
	PlayerData.addCash(player, cash + extra, "IAP", "Starter Pack")
	return function()
		d.StarterPack = false
		d.StarterPick = false
		PlayerData.addCash(player, -(cash + extra), "IAP", "Starter Pack")
	end, function()
		player:SetAttribute("StarterPack", true)
		player:SetAttribute("StarterPick", free)
		deps.notify(player, "STARTER PACK: +" .. money(cash + extra) .. (if free then ", now pick your car" else ""))
	end
end

grants[Config.Products.GarageSpace] = function(player, profile, _d)
	local design = deps.Houses.bayRoom(player)
	if not design then
		-- (the house went away between the prompt and the receipt: cash instead)
		return payIn(player, AGAIN, "Garage Space", "No house with room for a space: +" .. money(AGAIN) .. " instead")
	end
	profile.HouseExtraBays = profile.HouseExtraBays or {}
	profile.HouseExtraBays[design] = (profile.HouseExtraBays[design] or 0) + 1
	return function()
		profile.HouseExtraBays[design] -= 1
	end, function()
		deps.Houses.rebuild(player)
		deps.notify(player, "GARAGE SPACE added")
	end
end

---------------------------------------------------------------------
-- The other things for Robux (shared/Shop.lua; owner, 24 Dec 2026). A product with id 0 is not on Roblox yet
---------------------------------------------------------------------
for _, p in Shop.Cash do
	if p.id ~= 0 then
		grants[p.id] = function(player)
			return payIn(player, p.cash, "Cash pack", "+" .. money(p.cash))
		end
	end
end

local function paintBoost(player: Player, d: any)
	player:SetAttribute("BoostLeft", d.BoostLeft)
end

if Shop.Boost.id ~= 0 then
	grants[Shop.Boost.id] = function(player, _profile, d)
		local before = d.BoostLeft
		d.BoostLeft = math.min(before + Shop.Boost.seconds, Shop.Boost.max)
		local added = d.BoostLeft - before
		return function()
			d.BoostLeft = math.max(0, d.BoostLeft - added)
			paintBoost(player, d)
		end, function()
			paintBoost(player, d)
			deps.notify(player, "2X CASH is on")
		end
	end
end

-- the cash truck for everybody here (server/CashTruck takes the call out of the save when the truck really starts)
if Shop.Truck.id ~= 0 then
	grants[Shop.Truck.id] = function(player, _profile, d)
		d.TruckCalls = (d.TruckCalls or 0) + 1
		return function()
			d.TruckCalls = math.max(0, d.TruckCalls - 1)
		end, function()
			deps.notify(player, "The cash truck is on its way")
		end
	end
end

-- the passes in `names` for good, without the pass itself (the bundle, a gift). Returns how many were new
local function give(d: any, names: { string }): { string }
	local new = {}
	for _, name in names do
		if d.Gifted[name] ~= true then
			d.Gifted[name] = true
			table.insert(new, name)
		end
	end
	return new
end

local function takeBack(d: any, names: { string })
	for _, name in names do
		d.Gifted[name] = nil
	end
end

local function paintGifted(player: Player, d: any)
	for name in Config.Passes do
		if d.Gifted[name] == true then
			player:SetAttribute(name, true)
		end
	end
	vipTag(player)
end

if Shop.Bundle.id ~= 0 then
	grants[Shop.Bundle.id] = function(player, _profile, d)
		local all = true
		for _, name in Shop.Bundle.passes do
			all = all and player:GetAttribute(name) == true
		end
		if all then
			return payIn(player, Shop.Bundle.cash, "All passes", "You had them all: +" .. money(Shop.Bundle.cash))
		end
		local new = give(d, Shop.Bundle.passes)
		return function()
			takeBack(d, new)
		end, function()
			paintGifted(player, d)
			deps.notify(player, "ALL 3 PASSES are yours")
		end
	end
end

for _, pack in Skyfreight.Packs do -- (given also while it is switched off: it is paid)
	if pack.id ~= 0 then
		grants[pack.id] = function(player)
			return (require(script.Parent:WaitForChild("Crates")) :: any).giveSkyfreight(player, pack.count)
		end
	end
end

-- the Launch Edition's look on its car, with the number once it has one
local function launchLook(profile: any, d: any)
	local L = Shop.Launch
	if type(profile.Customs) ~= "table" then
		profile.Customs = {}
	end
	local look = if type(profile.Customs[L.car]) == "table" then table.clone(profile.Customs[L.car]) else {}
	look.paint = table.clone(L.paint)
	look.finish = L.finish
	look.plate = if d.LaunchNo > 0 then Shop.launchPlate(d.LaunchNo) else nil
	profile.Customs[L.car] = look
end

-- its number, counted over every server. Asked again at the next join if Roblox's store doesn't answer
local function launchNumber(player: Player, profile: any, d: any)
	if d.Launch ~= true or d.LaunchNo > 0 then
		return
	end
	local ok, n = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore(PlayerData.storeName .. "_Launch"):IncrementAsync("sold", 1)
	end)
	if not ok or type(n) ~= "number" then
		warn("[CityLegends] no Launch Edition number yet for", player.Name, n)
		return
	end
	d.LaunchNo = n
	launchLook(profile, d)
	player:SetAttribute("LaunchNo", n)
	PlayerData.saveSoon(player)
	if player.Parent then
		deps.wear(player, Shop.Launch.car)
		deps.notify(player, "LAUNCH EDITION No. " .. n .. " is in your garage")
	end
end

if Shop.Launch.id ~= 0 then
	grants[Shop.Launch.id] = function(player, profile, d)
		local L = Shop.Launch
		if d.Launch == true then
			return payIn(player, L.cash, "Launch Edition", "You own it already: +" .. money(L.cash))
		end
		local owned = profile.Owned[L.car] == true
		local oldLook = type(profile.Customs) == "table" and profile.Customs[L.car] or nil
		d.Launch = true
		profile.Owned[L.car] = true
		launchLook(profile, d)
		if owned then
			PlayerData.addCash(player, L.cash, "IAP", "Launch Edition")
		end
		return function()
			d.Launch = false
			profile.Owned[L.car] = if owned then true else nil
			profile.Customs[L.car] = oldLook
			if owned then
				PlayerData.addCash(player, -L.cash, "IAP", "Launch Edition")
			end
		end, function()
			player:SetAttribute("Launch", true)
			launchNumber(player, profile, d)
		end
	end
end

---------------------------------------------------------------------
-- Gifts: a pass for another player in this server (a product at the same price). The buyer picks who first (GiftCall), the
-- receipt writes it to the gift store under the receiver's id, and the receiver takes it out: at once here, or at the next join
---------------------------------------------------------------------
local giftStore: any = nil
local function gifts(): any
	giftStore = giftStore or game:GetService("DataStoreService"):GetDataStore(PlayerData.storeName .. "_Gifts")
	return giftStore
end

-- what waits for this player: into the save first, out of the gift store after (a crash between: taken twice, a pass is a yes or no)
local function takeGifts(player: Player)
	local profile = PlayerData.get(player) :: any
	if not (profile and profile.Loaded) then
		return
	end
	local ok, list = pcall(function()
		return gifts():GetAsync(tostring(player.UserId))
	end)
	if not ok or type(list) ~= "table" or #list == 0 then
		return
	end
	local d = deps.Rewards.data(profile)
	local taken: { [string]: boolean } = {}
	for _, g in list do
		if type(g) == "table" and Config.Passes[g.pass] then
			give(d, { g.pass })
			taken[tostring(g.id)] = true
			paintGifted(player, d)
			deps.notify(player, tostring(g.from) .. " gave you " .. tostring(g.name))
		end
	end
	if PlayerData.save(player) then
		pcall(function()
			gifts():UpdateAsync(tostring(player.UserId), function(old: any): any
				local left = {}
				for _, g in if type(old) == "table" then old else {} do
					if type(g) == "table" and not taken[tostring(g.id)] then
						table.insert(left, g)
					end
				end
				return left
			end)
		end)
	end
end

local function passName(pass: string): string
	for _, it in Config.Menu.Store do
		if it.id == Config.Passes[pass] then
			return it.name
		end
	end
	return pass
end

-- puts one gift in the store; the same PurchaseId never twice. Yields. false: Roblox's store didn't take it
local function sendGift(from: Player, toId: number, pass: string, pid: string): boolean
	local ok = pcall(function()
		gifts():UpdateAsync(tostring(toId), function(old: any): any
			local list = if type(old) == "table" then old else {}
			for _, g in list do
				if type(g) == "table" and g.id == pid then
					return list
				end
			end
			table.insert(list, { id = pid, pass = pass, name = passName(pass), from = from.DisplayName })
			return list
		end)
	end)
	if ok then
		local to = Players:GetPlayerByUserId(toId)
		if to then
			task.spawn(takeGifts, to)
		end
	end
	return ok
end

-- who a gift of `pass` can go to now: somebody else in this server without it
local function canGet(player: Player, toId: any, pass: string): Player?
	local to = if type(toId) == "number" then Players:GetPlayerByUserId(toId) else nil
	return if to and to ~= player and to:GetAttribute(pass) ~= true then to else nil
end

-- Roblox makes prices lower in some countries (Managed Pricing): a gift never goes from a cheap country to a dearer one, or a
-- pass could be bought there for a third of its price and sold on. Yields. No answer from Roblox: the gift may go
local function fairGift(from: Player, to: Player): boolean
	local ok, list = pcall(function()
		return MarketplaceService:GetUsersPriceLevelsAsync({ from.UserId, to.UserId })
	end)
	local level: { [number]: number } = {}
	for _, p in if ok and type(list) == "table" then list else {} do
		level[p.UserId] = p.PriceLevel
	end
	return (level[from.UserId] or 1000) + 50 >= (level[to.UserId] or 0) -- (of 1000)
end

for pass, id in Shop.Gifts do
	if id ~= 0 then
		grants[id] = function(player, _profile, d, pid)
			-- first the receipt is saved with a spare gift, only then the gift goes out (it went out first: leaving at that
			-- moment sent one paid gift to a new friend at every visit)
			local to = d.GiftTo[pass]
			d.GiftTo[pass] = nil
			d.GiftCredit[pass] = (d.GiftCredit[pass] or 0) + 1
			return function()
				d.GiftTo[pass] = to
				d.GiftCredit[pass] -= 1
			end, function()
				local sent = false
				-- (nobody picked, or he got the pass meanwhile: the gift stays with the buyer to give to somebody else)
				if type(to) == "number" and (not Players:GetPlayerByUserId(to) or canGet(player, to, pass)) then
					d.GiftCredit[pass] -= 1
					sent = sendGift(player, to, pass, pid)
					if not sent then
						d.GiftCredit[pass] += 1
					end
					PlayerData.saveSoon(player)
				end
				player:SetAttribute("GiftCredit" .. pass, d.GiftCredit[pass])
				deps.notify(player, if sent then "Gift sent. Thank you!" else "Your gift is ready: pick a player")
			end
		end
	end
end

local lastGift: { [Player]: number } = {}
-- GiftCall(what, pass, userId): "choose" before the buy window, "send" a gift that is paid already. -> { ok, message? }
local function giftCall(player: Player, what: any, pass: any, toId: any): any
	local now = os.clock()
	if now - (lastGift[player] or -1) < 0.5 then
		return { ok = false, message = "One moment..." }
	end
	lastGift[player] = now
	local profile = PlayerData.get(player) :: any
	if not (profile and profile.Loaded) or type(pass) ~= "string" or (Shop.Gifts[pass] or 0) == 0 then
		return { ok = false, message = "Try again" }
	end
	local to = canGet(player, toId, pass)
	if not to then
		return { ok = false, message = "That player has it already or left" }
	end
	if what == "choose" and not fairGift(player, to) then -- (a gift that is paid already always goes)
		return { ok = false, message = "Prices differ by country: that player can't get this gift" }
	end
	local d = deps.Rewards.data(profile)
	if what == "choose" then
		d.GiftTo[pass] = to.UserId
		return { ok = true }
	elseif what == "send" and (d.GiftCredit[pass] or 0) > 0 then
		d.GiftCredit[pass] -= 1
		if not sendGift(player, to.UserId, pass, "credit" .. pass .. player.UserId .. "_" .. os.time()) then
			d.GiftCredit[pass] += 1
			return { ok = false, message = "Try again" }
		end
		player:SetAttribute("GiftCredit" .. pass, d.GiftCredit[pass])
		PlayerData.saveSoon(player)
		return { ok = true }
	end
	return { ok = false, message = "Try again" }
end

-- the receipts being saved right now: asked again meanwhile, "not yet" (it was "done", and a save that then failed kept the Robux)
local inProgress: { [string]: boolean } = {}

-- (exposed for tools/store_test.luau)
function Store.processReceipt(info: any): Enum.ProductPurchaseDecision
	-- (Roblox asks at the join too, before the save is loaded, and then not again in that visit: wait for it)
	local player: any, profile: any = nil, nil
	local deadline = os.clock() + 60
	while true do
		player = Players:GetPlayerByUserId(info.PlayerId)
		profile = player and PlayerData.get(player) :: any
		if not player or (deps.Rewards and profile and profile.Loaded) or os.clock() > deadline then
			break
		end
		task.wait(0.25)
	end
	if not (player and deps.Rewards and profile and profile.Loaded) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local d = deps.Rewards.data(profile)
	local pid = tostring(info.PurchaseId)
	if inProgress[pid] then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if table.find(d.Receipts, pid) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local grant = grants[info.ProductId]
	if not grant then
		warn("[CityLegends] receipt for an unknown product", info.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	inProgress[pid] = true
	local fine, undo, after = pcall(grant, player, profile, d, pid)
	if not fine then
		warn("[CityLegends] a grant failed:", info.ProductId, undo)
	end
	if not (fine and undo) then
		inProgress[pid] = nil
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	table.insert(d.Receipts, pid)
	while #d.Receipts > 50 do
		table.remove(d.Receipts, 1)
	end
	local saved = PlayerData.save(player)
	inProgress[pid] = nil
	if not saved then
		undo()
		table.remove(d.Receipts, table.find(d.Receipts, pid) or #d.Receipts)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if after then
		task.spawn(after)
	end
	if deps.sold then
		task.spawn(deps.sold, player, info.ProductId) -- (Offers.bought: counted here, saved, not when the window closes)
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Store.init(ctx: any, d: any)
	deps = d -- (ProcessReceipt itself is set at the top of Main.server: while it isn't, Roblox takes receipts as done)
	if game:GetService("RunService"):IsStudio() then
		-- (Studio only: a test can send the same receipt twice; ServerStorage is never on clients)
		local hook = Instance.new("BindableFunction")
		hook.Name = "StoreTestReceipt"
		hook.OnInvoke = function(info: any)
			return Store.processReceipt(info).Name
		end
		hook.Parent = game:GetService("ServerStorage")
	end
	-- (24 Dec) the window's "bought" may be faked: the pass works from Roblox's own yes (the closed window refreshes that answer,
	-- so a real buy is on within a second), asked again for some minutes in case it is slow
	local confirming: { [string]: boolean } = {}
	local function confirm(player: Player, name: string, id: number)
		for try = 1, 9 do
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
			end)
			if ok and owns then
				player:SetAttribute(name, true)
				vipTag(player)
				deps.notify(player, "Thanks! Pass active")
				return
			end
			task.wait(try * try) -- (4.7 minutes in all)
			if not player.Parent then
				return
			end
		end
		warn("[CityLegends] pass bought, says the window; not bought, says Roblox:", player.Name, name)
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, bought: boolean)
		if not bought then
			return
		end
		for name, id in PASSES do
			local key = player.UserId .. name
			if id == passId and player:GetAttribute(name) ~= true and not confirming[key] then
				confirming[key] = true
				task.spawn(function()
					confirm(player, name, id)
					confirming[key] = nil
				end)
			end
		end
	end)
	Players.PlayerMembershipChanged:Connect(member)
	local call: RemoteFunction = ctx.remote("RemoteFunction", "GiftCall")
	call.OnServerInvoke = giftCall
	Players.PlayerRemoving:Connect(function(player)
		lastGift[player] = nil
	end)
	-- the boost's clock (it runs while the player is in the game), and what the Starter Pack would give him
	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(5)
			local now = os.clock()
			local dt = now - last
			last = now
			for _, player in Players:GetPlayers() do
				local profile = PlayerData.get(player) :: any
				if profile and profile.Loaded then
					local rd = deps.Rewards.data(profile)
					if rd.BoostLeft > 0 then
						rd.BoostLeft = math.max(0, rd.BoostLeft - dt)
						paintBoost(player, rd)
					end
					local free = starterCarLeft(profile)
					player:SetAttribute("StarterNoCar", if free then nil else true)
					if rd.StarterPick and not free then
						-- (paid, and he bought all three cars before he picked: the cash in place of the car)
						rd.StarterPick = false
						player:SetAttribute("StarterPick", false)
						PlayerData.addCash(player, Config.StarterPackNoCar, "IAP", "Starter Pack")
						deps.notify(player, "STARTER PACK: +" .. money(Config.StarterPackNoCar))
						PlayerData.saveSoon(player)
					end
				end
			end
		end
	end)
	local function join(player: Player)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("Head", 10)
			vipTag(player)
		end)
		task.spawn(checkPasses, player)
		-- the saved Starter Pack state, once the save is loaded
		task.spawn(function()
			local deadline = os.clock() + 60
			while player.Parent and os.clock() < deadline do
				local profile = PlayerData.get(player) :: any
				if profile and profile.Loaded then
					local rd = deps.Rewards.data(profile)
					player:SetAttribute("StarterPack", rd.StarterPack)
					player:SetAttribute("StarterPick", rd.StarterPick)
					paintBoost(player, rd)
					paintGifted(player, rd)
					for pass, n in rd.GiftCredit do
						player:SetAttribute("GiftCredit" .. pass, n)
					end
					player:SetAttribute("Launch", rd.Launch)
					if rd.Launch then
						player:SetAttribute("LaunchNo", rd.LaunchNo)
						launchNumber(player, profile, rd)
					end
					if (Shop.Gifts.Cash2x + Shop.Gifts.DoublePay + Shop.Gifts.Vip) > 0 then
						takeGifts(player)
					end
					return
				end
				task.wait(0.5)
			end
		end)
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		join(p)
	end
end

return Store
