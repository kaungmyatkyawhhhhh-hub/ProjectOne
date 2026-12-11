-- XmasPassService (9 Dec 2026, payer-conversion; owner: "Yes, build it"): the CHRISTMAS PASS (rules in Config/XmasPass).
-- Everything is decided and paid here; the client only asks.
--   * data.xpass = { s = season, pts, premium, free = { [lvl] = true }, prem = { [lvl] = true }, q = { slot quests },
--     swapAt, day, dReps, dPresent, dDone, caneFrac }. Points come ONLY from play: quests (GameEvents), canes earned
--     (1 / 10), the daily challenge. Robux: PREMIUM (XPass_Premium) and level skips (XPass_Skip1 / 5), via
--     MonetizationService.grantProduct -> XmasPassService.Grant. Holiday Pass owners have PREMIUM.
--   * A finished quest pays its points at once and a new one takes its slot. SWAP: one free every 10 min (never paid).
--   * Claim: any level you reached, free row always, premium row with premium. Rewards are the Advent format
--     (AdventService.PayReward). Level 40: the capstones, +10% / +20% EXP forever (BoostService "XPassCap", on join too).
-- Remote "XPass": client -> server "Claim", row, level | "ClaimAll" | "Swap", slot.
--                 server -> client "Quest" (done), "Points", "Claimed", "Swapped", "Premium".
-- Studio: Workspace TestXPassPoints = n (your points), TestChristmas = true (event on), TestXPassEnd = true (after it).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage.Shared.Config
local XmasPass = require(Config.XmasPass)
local PlayerData = require(script.Parent.PlayerData)
local GameEvents = require(script.Parent.GameEvents)
local BoostService = require(script.Parent.BoostService)
local Guard = require(script.Parent.Guard)

local XmasPassService = {}
local remote: RemoteEvent
local rng = Random.new()

local function today(): string
	return os.date("!%Y-%m-%d")
end

local function hasHoliday(player: Player): boolean
	return player:GetAttribute("Pass_" .. XmasPass.HolidayPass) == true
end

local function newQuest(x, data)
	local spurts = data and tonumber(data.growthSpurts) or 0
	local taken = {}
	for _, q in ipairs(x.q or {}) do taken[q.id] = true end
	local pool, total = {}, 0
	for _, q in ipairs(XmasPass.Quests) do
		if not taken[q.id] and spurts >= (q.minSpurts or 0) then
			local w = XmasPass.Tiers[q.tier].weight
			local same = 0
			for _, o in ipairs(XmasPass.Quests) do if o.tier == q.tier then same += 1 end end
			w /= same
			table.insert(pool, { q = q, w = w })
			total += w
		end
	end
	local r = rng:NextNumber() * total
	local pick = pool[#pool].q
	for _, e in ipairs(pool) do
		r -= e.w
		if r <= 0 then pick = e.q break end
	end
	local entry = { id = pick.id, have = 0 }
	if pick.kind == "groupReps" then entry.group = XmasPass.Groups[rng:NextInteger(1, #XmasPass.Groups)] end
	if pick.kind == "groups" then entry.seen = {} end
	return entry
end

local function get(player: Player)
	local data = PlayerData.Get(player)
	if not data then return nil, nil end
	local x = data.xpass
	if type(x) ~= "table" or x.s ~= XmasPass.Season then
		x = { s = XmasPass.Season, pts = 0, premium = false, free = {}, prem = {}, q = {}, swapAt = 0, caneFrac = 0 }
	end
	x.free, x.prem, x.q = x.free or {}, x.prem or {}, x.q or {}
	while #x.q < XmasPass.Slots do table.insert(x.q, newQuest(x, data)) end
	if x.day ~= today() then x.day, x.dReps, x.dPresent, x.dDone = today(), 0, false, false end
	return x, data
end

local function save(player: Player, x)
	PlayerData.SetTable(player, "xpass", x)
end

local function premium(player: Player, x): boolean
	return x.premium == true or hasHoliday(player)
end

local function applyCap(player: Player)
	local data = PlayerData.Get(player)
	local x = data and data.xpass
	local gains = 1
	if type(x) == "table" then
		if x.free and x.free["40"] then gains += XmasPass.CapFree end
		if x.prem and x.prem["40"] then gains += XmasPass.CapPremium end
	end
	BoostService.SetPlayer(player, "XPassCap", if gains > 1 then { gains = gains } else nil)
	player:SetAttribute("XPassCap", if gains > 1 then gains - 1 else nil)
end

local function addPoints(player: Player, x, n: number, why: string)
	if n <= 0 then return end
	local before = XmasPass.LevelOf(x.pts)
	x.pts = math.min(XmasPass.MaxPoints, x.pts + n)
	local after = XmasPass.LevelOf(x.pts)
	if remote then remote:FireClient(player, "Points", { add = n, why = why, level = after, up = after > before }) end
end

-- one kind of progress for every slot (and the daily challenge's reps)
local function advance(player: Player, kind: string, amount: number, info)
	if not XmasPass.Live() then return end
	local x, data = get(player)
	if not x then return end
	local changed = false
	for i, entry in ipairs(x.q) do
		local q = XmasPass.QuestById[entry.id]
		if q and q.kind == kind then
			if kind == "groupReps" then
				if info and info.group == entry.group then entry.have += amount changed = true end
			elseif kind == "groups" then
				if info and info.group then
					entry.seen = entry.seen or {}
					if not entry.seen[info.group] then
						entry.seen[info.group] = true
						local n = 0
						for _ in pairs(entry.seen) do n += 1 end
						entry.have = n
						changed = true
					end
				end
			else
				entry.have += amount
				changed = true
			end
			if entry.have >= q.n then
				local points = XmasPass.Tiers[q.tier].points
				x.q[i] = newQuest(x, data)
				addPoints(player, x, points, q.id)
				if remote then remote:FireClient(player, "Quest", { id = q.id, points = points, slot = i }) end
			end
		end
	end
	if kind == "reps" and not x.dDone then
		x.dReps = (x.dReps or 0) + amount
		changed = true
	end
	if not x.dDone and x.dPresent and (x.dReps or 0) >= XmasPass.Daily.reps then
		x.dDone = true
		addPoints(player, x, XmasPass.Daily.points, "Daily")
		changed = true
	end
	if changed then save(player, x) end
end

local function canes(player: Player, amount: number, source: string?)
	-- canes from the pass itself, a purchase, a refund or an admin never give points
	if source == "XPass" or source == "Purchase" or source == "AdventOwned" or source == "Admin" or source == "Refund" then return end
	advance(player, "canes", amount)
	if not XmasPass.Live() then return end
	local x = get(player)
	if not x then return end
	x.caneFrac = (x.caneFrac or 0) + amount * XmasPass.CanePoints
	local whole = math.floor(x.caneFrac)
	if whole >= 1 then
		x.caneFrac -= whole
		addPoints(player, x, whole, "Canes")
	end
	save(player, x)
end

local function pay(player: Player, reward)
	if not reward then return false end
	if reward.cap then return true end -- (the capstone: applyCap)
	local okA, AdventService = pcall(require, script.Parent.AdventService)
	if okA and AdventService.PayReward then
		local copy = table.clone(reward)
		if copy.canes then
			AdventService.AddCanes(player, copy.canes, "XPass")
			copy.canes = nil
		end
		AdventService.PayReward(player, copy)
		return true
	end
	return false
end

local function claim(player: Player, row: string, level: number): boolean
	local x = get(player)
	if not x or (row ~= "free" and row ~= "prem") or type(level) ~= "number" or level % 1 ~= 0 then return false end
	if level < 1 or level > XmasPass.MaxLevel or level > XmasPass.LevelOf(x.pts) then return false end
	if row == "prem" and not premium(player, x) then return false end
	local set = if row == "free" then x.free else x.prem
	local key = tostring(level)
	if set[key] then return false end
	set[key] = true
	save(player, x)
	if not PlayerData.SaveNow(player) and PlayerData.IsPersistent(player) then
		set[key] = nil
		save(player, x)
		return false
	end
	pay(player, (if row == "free" then XmasPass.Free else XmasPass.Premium)[level])
	if level == XmasPass.MaxLevel then applyCap(player) end
	if remote then remote:FireClient(player, "Claimed", { row = row, level = level }) end
	return true
end

local function claimAll(player: Player)
	local x = get(player)
	if not x then return end
	local top = XmasPass.LevelOf(x.pts)
	for level = 1, top do
		if not x.free[tostring(level)] then claim(player, "free", level) end
		if premium(player, x) and not x.prem[tostring(level)] then claim(player, "prem", level) end
	end
end

local function swap(player: Player, slot: number)
	local x, data = get(player)
	if not x or type(slot) ~= "number" or not x.q[slot] or not XmasPass.Live() then return end
	if os.time() < (x.swapAt or 0) then return end
	x.q[slot] = newQuest(x, data)
	x.swapAt = os.time() + XmasPass.SwapSeconds
	save(player, x)
	if remote then remote:FireClient(player, "Swapped", { slot = slot }) end
end

-- ProcessReceipt (MonetizationService.grantProduct): product.xpass = "premium" | "skip" (levels = n). Saved first; a
-- failure returns false and Roblox retries (the receipt id stops a double grant).
function XmasPassService.Grant(player: Player, product): boolean
	local x = get(player)
	if not x then return false end
	if product.xpass == "premium" then
		x.premium = true
	elseif product.xpass == "skip" then
		local level = XmasPass.LevelOf(x.pts)
		local target = math.min(XmasPass.MaxLevel, level + (product.levels or 1))
		x.pts = math.max(x.pts, XmasPass.Totals[target])
	else
		return false
	end
	save(player, x)
	if not PlayerData.SaveNow(player) and PlayerData.IsPersistent(player) then return false end
	if remote then
		if product.xpass == "premium" then remote:FireClient(player, "Premium", {}) end
		remote:FireClient(player, "Points", { add = 0, why = "Skip", level = XmasPass.LevelOf(x.pts), up = product.xpass == "skip" })
	end
	return true
end

-- the advent present: GameEvents "AdventOpened" (AdventService.claimDay) counts for the daily challenge
local function present(player: Player)
	if not XmasPass.Live() then return end
	local x = get(player)
	if not x or x.dPresent then return end
	x.dPresent = true
	save(player, x)
	advance(player, "reps", 0)
end

function XmasPassService.Start()
	local existing = ReplicatedStorage.Remotes:FindFirstChild("XPass")
	remote = if existing and existing:IsA("RemoteEvent") then existing else Instance.new("RemoteEvent")
	remote.Name = "XPass"
	remote.Parent = ReplicatedStorage.Remotes
	Guard.Remote(remote, "XPass", 6, 10, function(player, action, a, b)
		if action == "Claim" then
			claim(player, a, b)
		elseif action == "ClaimAll" then
			claimAll(player)
		elseif action == "Swap" then
			swap(player, a)
		end
	end)

	GameEvents.On("Rep", function(player, amount, info)
		advance(player, "reps", amount)
		if info and info.group then
			advance(player, "groupReps", amount, info)
			advance(player, "groups", 1, info)
		end
	end)
	GameEvents.On("ArmWrestleWon", function(player, amount) advance(player, "armWins", amount) end)
	GameEvents.On("PosingEntered", function(player, amount) advance(player, "posing", amount) end)
	GameEvents.On("LiftOffPlaced", function(player, _, info)
		advance(player, "liftOff", 1)
		if info and type(info.place) == "number" and info.place <= 3 then advance(player, "liftOffTop3", 1) end
	end)
	GameEvents.On("Canes", function(player, amount, info) canes(player, amount, info and info.source) end)
	GameEvents.On("AdventOpened", function(player) present(player) end)

	local function join(player: Player)
		local x = get(player)
		if not x then return end
		save(player, x)
		applyCap(player)
	end
	PlayerData.Loaded:Connect(join)
	for _, player in ipairs(Players:GetPlayers()) do
		if PlayerData.Get(player) then join(player) end
	end
	-- a Holiday Pass bought while playing: the premium row opens (the client reads the attribute too)
	Players.PlayerAdded:Connect(function(player)
		player:GetAttributeChangedSignal("Pass_" .. XmasPass.HolidayPass):Connect(function()
			if remote then remote:FireClient(player, "Premium", {}) end
		end)
	end)
	-- a new UTC day while playing: the daily challenge resets (get() does it; saved here so the client sees it)
	task.spawn(function()
		while true do
			task.wait(30)
			for _, player in ipairs(Players:GetPlayers()) do
				local data = PlayerData.Get(player)
				if data and type(data.xpass) == "table" and data.xpass.day ~= today() then
					local x = get(player)
					if x then save(player, x) end
				end
			end
		end
	end)

	if game:GetService("RunService"):IsStudio() then
		-- (9 Dec) Studio test hooks that go through the SAME path as real play (the game's own GameEvents bus, in the game's
		-- server VM; an MCP "Server" execute_luau runs its own module copies, so firing from there never reaches this):
		--   TestXPassQuest = "Reps40" (or "Reps40:2")  puts that quest in slot 1 (or slot n), progress 0
		--   TestXPassEvent = "Rep:40:Chest" | "Canes:15:MegaLift" | "ArmWrestleWon:1" | "PosingEntered:1" |
		--                    "LiftOffPlaced:1:2" (place 2) | "AdventOpened:1"   fires GameEvents like the real service
		Workspace:GetAttributeChangedSignal("TestXPassQuest"):Connect(function()
			local v = Workspace:GetAttribute("TestXPassQuest")
			if type(v) ~= "string" then return end
			local id, slot = string.match(v, "^(%w+):?(%d*)$")
			local q = id and XmasPass.QuestById[id]
			if not q then return end
			slot = tonumber(slot) or 1
			for _, player in ipairs(Players:GetPlayers()) do
				local x = get(player)
				if x and x.q[slot] then
					local entry = { id = id, have = 0 }
					if q.kind == "groupReps" then entry.group = "Chest" end
					if q.kind == "groups" then entry.seen = {} end
					x.q[slot] = entry
					save(player, x)
				end
			end
		end)
		Workspace:GetAttributeChangedSignal("TestXPassEvent"):Connect(function()
			local v = Workspace:GetAttribute("TestXPassEvent")
			if type(v) ~= "string" then return end
			local name, n, extra = string.match(v, "^(%w+):(%d+):?(.*)$")
			n = tonumber(n)
			if not (name and n) then return end
			for _, player in ipairs(Players:GetPlayers()) do
				if name == "Rep" then
					for _ = 1, n do GameEvents.Fire("Rep", player, 1, { machineId = "Test", group = if extra ~= "" then extra else "Chest" }) end
				elseif name == "Canes" then
					local ok, AdventService = pcall(require, script.Parent.AdventService)
					if ok then AdventService.AddCanes(player, n, if extra ~= "" then extra else "MegaLift") end -- (the real cane path)
				elseif name == "LiftOffPlaced" then
					GameEvents.Fire(name, player, 1, { place = tonumber(extra) or 1 })
				else
					GameEvents.Fire(name, player, n, {})
				end
			end
		end)
		Workspace:GetAttributeChangedSignal("TestXPassPoints"):Connect(function()
			local n = tonumber(Workspace:GetAttribute("TestXPassPoints"))
			if not n then return end
			for _, player in ipairs(Players:GetPlayers()) do
				local x = get(player)
				if x then
					x.pts = math.clamp(n, 0, XmasPass.MaxPoints)
					save(player, x)
					if remote then remote:FireClient(player, "Points", { add = 0, why = "Test", level = XmasPass.LevelOf(x.pts) }) end
				end
			end
		end)
	end
end

return XmasPassService
