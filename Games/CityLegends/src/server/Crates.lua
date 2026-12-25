--[[
	Crates (server, 24 Dec 2026): the import crates. Prices, chances, pity and the 30%: shared/CrateRules (the only
	place). The roll: shared/CrateLogic. Screens: client/CrateShopUI, CrateOpening, OddsPage.
	  * open: check the cash, roll, take the cash, pay the duplicates back, put the new cars down for pick-up, move the
	    pity counters. All in one go without a pause, then one save: a save has all of it or none of it
	  * what came out is kept (Unseen) until the player has seen it. Until then no other crate opens: a second fast tap
	    costs nothing, and after a lost connection the results are shown first
	  * a new car waits at the airport (Pending) with no time limit. The map has no airport yet, so the pick-up is the
	    last bit of the road there: the north end of Kabar Aye Pagoda Road (SPOT). Getting near it is enough
	  * a car from a crate is remembered (From) and sells for the same 30% as a duplicate (server/Care asks isFrom /
	    sellShare): at the usual 60% a Premium crate would pay back 1.5 times its price, for ever
	  * Skyfreight (Robux; owner, 25 Dec: "Yes i allow crate for robux"): server/Store's receipt gives it (giveSkyfreight), shown
	    only once it is saved. Never a car the player has, and its cars can't be sold (Sky): their cash would make the crate a
	    cash pack twice as good as the real one
	  * where Roblox says paid random items are not allowed for a player, there are no crates at all (cash can come from
	    the Starter Pack, which costs Robux): the player attribute CratesOff
	Saved: profile.Crates = { Pity = { [crate] = { [tier] = n } }, Pending = { car ids }, Unseen = { crate, list },
	From = { [car id] = true }, Sky = { [car id] = true } (out of a Skyfreight, waiting ones too) }.
	Remotes: CrateCall ("state", "open" { crate, count }, "seen"), CratePush ({ kind = "pickup" / "waiting" }).
	Studio hooks (player attributes, set on the server): TestCrateRoll = "Hypercar" (every roll), TestPity = "7,19"
	(Legendary, Hypercar counters of Premium), TestNotOwned = true (cars you own count as new ones), TestAirport = true
	(pick up now), CratesOff = true (as where paid random items are not allowed; set it before opening the menu).
	Written without Luau-only grammar, so tools/market/run.py runs this very file.
]]

local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cars = require(Shared:WaitForChild("Cars"))
local CrateLogic = require(Shared:WaitForChild("CrateLogic"))
local CrateRules = require(Shared:WaitForChild("CrateRules"))
local SkyfreightRules = require(Shared:WaitForChild("SkyfreightRules"))
local PlayerData = require(script.Parent:WaitForChild("PlayerData"))

local Crates = {}

-- the northbound kerb lane, about 5,800 studs up the road from Rider Auto (map data yangon1to1, 24 Dec)
Crates.SPOT = Vector3.new(34972.8, 51.5, 16233.5)
Crates.REACH = 80
local SKY = "Skyfreight"
local MOST = 200 -- cars waiting / results kept at most (a broken save can't grow for ever)

local ctx = nil
local push = nil
local rng = Random.new()
local pools = CrateLogic.pools(Cars.List)
local paidOk = {} -- player -> true: paid random items are allowed for this player
local hold = {} -- player -> no pick-up before this time: the opening scene is on the screen
local giving = {} -- player -> how many paid crates are being saved right now: nothing of them is shown or picked up yet
local frozen = {} -- player -> the state from before those crates: the only one the client gets meanwhile (one who saw a bad car
-- could leave before the save, and Roblox would ask for the crate again)
local saving = {} -- player -> 1 a save runs, 2 one more is needed after it
local spot = Crates.SPOT

---------------------------------------------------------------------
-- The saved part, cleaned each time it is read
---------------------------------------------------------------------
local function ruleOf(crate)
	if crate == SKY then
		return SkyfreightRules
	end
	return CrateRules.Cash[crate]
end

local function carId(id)
	if type(id) ~= "string" then
		return nil
	end
	id = Cars.Swapped[id] or id
	if Cars.ById[id] then
		return id
	end
	return nil
end

local function data(profile)
	local c = profile.Crates
	if type(c) ~= "table" then
		c = {}
		profile.Crates = c
	end
	if type(c.Pity) ~= "table" then
		c.Pity = {}
	end
	local waiting, seen = {}, {}
	if type(c.Pending) == "table" then
		for _, raw in ipairs(c.Pending) do
			local id = carId(raw)
			if id and not seen[id] and #waiting < MOST then
				seen[id] = true
				table.insert(waiting, id)
			end
		end
	end
	c.Pending = waiting
	-- (a car put away for its new model is still the player's: Shelved)
	local from, shelved = {}, type(profile.Shelved) == "table" and profile.Shelved or {}
	if type(c.From) == "table" then
		for raw in pairs(c.From) do
			local id = carId(raw)
			if id and (profile.Owned[id] or shelved[id] or shelved[raw]) then
				from[id] = true
			end
		end
	end
	c.From = from
	local sky = {}
	if type(c.Sky) == "table" then
		for raw in pairs(c.Sky) do
			local id = carId(raw)
			if id and (seen[id] or profile.Owned[id] or shelved[id] or shelved[raw]) then
				sky[id] = true
			end
		end
	end
	c.Sky = sky
	local u = c.Unseen
	if u ~= nil then
		local list = {}
		if type(u) == "table" and type(u.list) == "table" and ruleOf(u.crate) then
			for _, r in ipairs(u.list) do
				local id = type(r) == "table" and carId(r.id)
				if id and CrateLogic.RANK[r.r] and #list < MOST then
					table.insert(list, { id = id, r = r.r, new = r.new == true, back = tonumber(r.back) or 0 })
				end
			end
		end
		if #list > 0 then
			c.Unseen = { crate = u.crate, list = list }
		else
			c.Unseen = nil
		end
	end
	return c
end

-- the pity counters of a crate: whole numbers, never at the limit yet
local function pityOf(c, crate)
	local rule = ruleOf(crate)
	local saved = c.Pity[crate]
	local out = {}
	for tier, limit in pairs(rule.pity or {}) do
		local n = type(saved) == "table" and saved[tier] or 0
		if type(n) ~= "number" or n ~= n then
			n = 0
		end
		out[tier] = math.max(0, math.min(limit - 1, math.floor(n)))
	end
	return out
end

-- one save at a time; whatever changed while it ran goes into one more
local function saveSoon(player)
	if saving[player] then
		saving[player] = 2
		return
	end
	saving[player] = 1
	task.spawn(function()
		while true do
			PlayerData.save(player)
			task.wait(6)
			if saving[player] ~= 2 then
				break
			end
			saving[player] = 1
		end
		saving[player] = nil
	end)
end

local function hook(player, name)
	if RunService:IsStudio() then
		return player:GetAttribute(name)
	end
	return nil
end

local function owns(player, profile, id)
	return profile.Owned[id] == true and hook(player, "TestNotOwned") ~= true
end

---------------------------------------------------------------------
-- Selling a car that came from a crate (server/Care)
---------------------------------------------------------------------
function Crates.isFrom(profile, id)
	return data(profile).From[id] == true
end

-- the share of its worth a car sells for: `normal`, or the 30% of a duplicate when it came from a crate
function Crates.sellShare(profile, id, normal)
	if Crates.isFrom(profile, id) then
		return math.min(normal, CrateRules.DupRefund)
	end
	return normal
end

-- a car out of the Robux crate stays the player's
function Crates.noSell(profile, id)
	return data(profile).Sky[id] == true
end

-- a car already won and waiting at the airport: nothing else may sell or give it a second time (server/Main BuyCar, Market,
-- Rewards, Goals, Store)
function Crates.isWaiting(profile, id)
	return table.find(data(profile).Pending, id) ~= nil
end

-- a paid crate is being saved: nothing may tell the player yet what is in it (server/Main BuyCar, ClaimStarter)
function Crates.saving(player)
	return (giving[player] or 0) > 0
end

function Crates.sold(profile, id)
	data(profile).From[id] = nil
end

---------------------------------------------------------------------
-- Opening
---------------------------------------------------------------------
-- has(id): the car is the player's, or waits at the airport
local function haver(player, profile, c)
	local pending = {}
	for _, id in ipairs(c.Pending) do
		pending[id] = true
	end
	return function(id)
		return pending[id] == true or owns(player, profile, id)
	end
end

-- rolls `count` crates and gives everything. The caller has checked it may, and saves. No pauses in here
local function deliver(player, profile, c, crate, count, cost)
	local rule = ruleOf(crate)
	local out = CrateLogic.open({
		rule = rule,
		pity = pityOf(c, crate),
		count = count,
		pools = pools,
		refund = CrateRules.DupRefund,
		force = hook(player, "TestCrateRoll"),
		have = haver(player, profile, c),
		value = function(id)
			return Cars.ById[id].Price
		end,
		rnd = function()
			return rng:NextNumber()
		end,
	})
	if cost > 0 then
		PlayerData.addCash(player, -cost, "Shop", "Crate/" .. crate)
	end
	if out.back > 0 then
		if crate == SKY then
			profile.Cash = profile.Cash + out.back -- (quiet: the player sees it once it is saved, giveSkyfreight)
		else
			PlayerData.addCash(player, out.back, "Gameplay", "Crate refund")
		end
	end
	for _, id in ipairs(out.cars) do
		table.insert(c.Pending, id)
		if crate == SKY then
			c.Sky[id] = true
		end
	end
	c.Pity[crate] = out.pity
	local list = {}
	if c.Unseen then
		list = c.Unseen.list
	end
	for _, r in ipairs(out.results) do
		table.insert(list, r)
	end
	c.Unseen = { crate = crate, list = list }
	return out
end

-- the Robux crate can be sold to this player
local function skyOpen(player)
	return SkyfreightRules.Enabled == true and SkyfreightRules.Packs[1].id ~= 0 and paidOk[player] == true and CrateLogic.canSell(SkyfreightRules, pools)
end

-- what the client may know
local function stateOf(player, profile, c)
	if frozen[player] then
		return frozen[player]
	end
	local state = {
		ok = true,
		cash = profile.Cash,
		pity = {},
		waiting = table.clone(c.Pending),
		unseen = c.Unseen,
		spot = spot,
	}
	for crate in pairs(CrateRules.Cash) do
		state.pity[crate] = pityOf(c, crate)
	end
	if skyOpen(player) then
		-- (what can still come out for this player: the ODDS page lists it)
		local sky, have = { left = {}, full = {} }, haver(player, profile, c)
		for name in pairs(SkyfreightRules.odds) do
			local left, full = CrateLogic.fresh(pools[name], have)
			sky.left[name] = left
			sky.full[name] = full
		end
		state.sky = sky
		state.pity[SKY] = pityOf(c, SKY)
	end
	return state
end

--[[ `count` paid crates, for server/Store's receipt (it saves): -> undo (the save failed: Roblox asks again later), after (saved),
or nil when it can't be given now. The results wait in Unseen, so nothing is lost when the player looks at something else ]]
function Crates.giveSkyfreight(player, count)
	local profile = PlayerData.get(player)
	if not (profile and profile.Loaded) then
		return nil
	end
	local c = data(profile)
	local pity = c.Pity[SKY]
	if (giving[player] or 0) == 0 then
		local before = stateOf(player, profile, c)
		before.unseen = nil
		frozen[player] = before
	end
	local out = deliver(player, profile, c, SKY, count, 0)
	giving[player] = (giving[player] or 0) + 1
	local function over()
		giving[player] = math.max(0, (giving[player] or 0) - 1)
		if giving[player] == 0 then
			frozen[player] = nil
		end
	end
	return function()
		over()
		local d = data(profile)
		d.Pity[SKY] = pity
		for _, r in ipairs(out.results) do
			local at = r.new and table.find(d.Pending, r.id)
			if at then
				table.remove(d.Pending, at)
				d.Sky[r.id] = nil
			end
			local list = d.Unseen and d.Unseen.list or {}
			for i = #list, 1, -1 do
				if list[i].id == r.id and list[i].new == r.new then -- (another crate's result can be the same car, as a double)
					table.remove(list, i)
					break
				end
			end
		end
		profile.Cash = math.max(0, profile.Cash - out.back)
	end, function()
		hold[player] = os.clock() + 20
		over()
		if out.back > 0 then
			-- (now it may be seen and counted)
			profile.Cash = math.max(0, profile.Cash - out.back)
			PlayerData.addCash(player, out.back, "Gameplay", "Crate refund")
		end
		player:SetAttribute("PaidCrates", (player:GetAttribute("PaidCrates") or 0) + 1) -- (the crate screen shows it)
	end
end

---------------------------------------------------------------------
-- Remote calls (CrateCall)
---------------------------------------------------------------------
-- (the Crates funnel: 1 shop opened, 2 first one paid, 3 its result seen, 4 first car collected)
local function funnel(player, step)
	if ctx.track then
		ctx.track.once(player, "Crates", step)
	end
end

local handlers = {}

handlers.state = function(player, profile, c)
	funnel(player, 1)
	return stateOf(player, profile, c)
end

handlers.open = function(player, profile, c, a)
	local rule = nil
	if type(a) == "table" and type(a.crate) == "string" then
		rule = CrateRules.Cash[a.crate]
	end
	if not rule or not table.find(CrateRules.Counts, a.count) then
		return { ok = false, key = "nm.tryAgain", state = stateOf(player, profile, c) }
	end
	if c.Unseen then
		return { ok = false, key = "nm.moment", state = stateOf(player, profile, c) }
	end
	local cost = rule.price * a.count
	if profile.Cash < cost then
		return { ok = false, key = "nm.noCash", state = stateOf(player, profile, c) }
	end
	if #c.Pending + a.count > MOST or not CrateLogic.canSell(rule, pools) then
		return { ok = false, key = "nm.tryAgain", state = stateOf(player, profile, c) }
	end
	hold[player] = os.clock() + 20
	deliver(player, profile, c, a.crate, a.count, cost)
	saveSoon(player)
	funnel(player, 2)
	return { ok = true, state = stateOf(player, profile, c) }
end

-- a.n: how many results were shown, the oldest first. (A paid crate that came in meanwhile stays: nobody has seen that one)
handlers.seen = function(player, profile, c, a)
	local n = type(a) == "table" and type(a.n) == "number" and a.n or 0
	if c.Unseen and n >= 1 then
		local rest, wait = {}, 2.5
		for i, r in ipairs(c.Unseen.list) do
			if i > n then
				table.insert(rest, r)
				wait = 20
			end
		end
		c.Unseen = { crate = c.Unseen.crate, list = rest }
		if #rest == 0 then
			c.Unseen = nil
		end
		funnel(player, 3)
		hold[player] = os.clock() + wait
	end
	return stateOf(player, profile, c)
end

---------------------------------------------------------------------
-- The pick-up
---------------------------------------------------------------------
local function isThere(player)
	if hook(player, "TestAirport") == true then
		return true
	end
	-- (driving, a player has no character: OnFoot)
	local at = nil
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		at = root.Position
	else
		local car = ctx.getCar(player)
		if car then
			at = car:GetPivot().Position
		end
	end
	return at ~= nil and (at - spot).Magnitude <= Crates.REACH
end

local function pickUp(player, profile, c)
	local cars, back = {}, 0
	for _, id in ipairs(c.Pending) do
		if owns(player, profile, id) then
			-- (bought somewhere else while it waited: the same deal as a second one from a crate)
			back = back + math.floor(Cars.ById[id].Price * CrateRules.DupRefund + 0.5)
		else
			if not profile.Owned[id] then
				profile.Owned[id] = true
				c.From[id] = true
				ctx.care.onBought(player, id)
			end
			table.insert(cars, id)
		end
	end
	c.Pending = {}
	if back > 0 then
		PlayerData.addCash(player, back, "Gameplay", "Crate refund")
	end
	if #cars > 0 then
		funnel(player, 4)
	end
	saveSoon(player)
	push:FireClient(player, { kind = "pickup", cars = cars, back = back, spot = spot })
end

local function watchPickups()
	while true do
		task.wait(1.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local profile = PlayerData.get(player)
			local c = profile and profile.Loaded and profile.Crates
			if type(c) == "table" and type(c.Pending) == "table" and #c.Pending > 0 and (giving[player] or 0) == 0 and (hold[player] or 0) < os.clock() and isThere(player) then
				c = data(profile)
				if #c.Pending > 0 then
					pickUp(player, profile, c)
				end
			end
		end
	end
end

---------------------------------------------------------------------
-- Start
---------------------------------------------------------------------
local function onJoin(player)
	-- closed until Roblox says this player may have them (no answer: asked again, and closed)
	if not RunService:IsStudio() then
		player:SetAttribute("CratesOff", true)
	end
	for try = 1, 5 do
		local ok, info = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(player)
		end)
		if not player.Parent then
			return
		end
		if ok and type(info) == "table" then
			if info.ArePaidRandomItemsRestricted == false then
				paidOk[player] = true
				if not RunService:IsStudio() then
					player:SetAttribute("CratesOff", nil)
				end
			end
			break
		end
		task.wait(try * 5)
	end
	-- a word about cars that wait, once a session, when the start is over
	task.wait(45)
	local profile = player.Parent and PlayerData.get(player)
	if profile and profile.Loaded then
		local n = #data(profile).Pending
		if n > 0 then
			push:FireClient(player, { kind = "waiting", n = n })
		end
	end
end

local function testPity(player)
	local text = player:GetAttribute("TestPity")
	local profile = PlayerData.get(player)
	local a, b = string.match(tostring(text), "^(%d+),(%d+)$")
	if a and profile then
		data(profile).Pity.Premium = { Legendary = tonumber(a), Hypercar = tonumber(b) }
	end
end

function Crates.init(c)
	ctx = c
	push = ctx.remote("RemoteEvent", "CratePush")
	local call = ctx.remote("RemoteFunction", "CrateCall")
	if not workspace:FindFirstChild("Yangon1to1") then
		-- (another map: the dealership's kerb)
		pcall(function()
			for _, place in ipairs(require(Shared:WaitForChild("WestLayout")).places()) do
				if place.id == "dealership" then
					spot = place.cf.Position
				end
			end
		end)
	end
	call.OnServerInvoke = function(player, what, a)
		local profile = PlayerData.get(player)
		local run = nil
		if type(what) == "string" then
			run = handlers[what]
		end
		if not (profile and profile.Loaded and run) or player:GetAttribute("CratesOff") == true then
			return { ok = false }
		end
		return run(player, profile, data(profile), a)
	end
	local function join(player)
		task.spawn(onJoin, player)
		if RunService:IsStudio() then
			player:GetAttributeChangedSignal("TestPity"):Connect(function()
				testPity(player)
			end)
		end
	end
	Players.PlayerAdded:Connect(join)
	for _, player in ipairs(Players:GetPlayers()) do
		join(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		paidOk[player] = nil
		hold[player] = nil
		giving[player] = nil
		frozen[player] = nil
		saving[player] = nil
	end)
	task.spawn(watchPickups)
end

return Crates
