--[[
	Track (server, 24 Dec 2026): everything this game tells Roblox's Analytics goes through here, and nothing else calls
	AnalyticsService. What is logged where, and how to read it: build/swarm/money/funnels.md.
	  * Track.once(player, funnel, n)               a one-time funnel (Onboarding, Levels, Crates): step n reached
	  * Track.open(player, funnel, slot, a, b, c)   a new try of a funnel that repeats (Shop, Offer, ShortCash): step 1
	  * Track.step(player, funnel, slot, n)         that try got to step n (a try that was never opened: nothing)
	  * Track.event(player, name, value, a, b, c)   a custom event; a, b, c = the three custom fields (strings)
	  * Track.did(player, stat)                     one line in Goals.note: "Tried" once a visit per activity, first pay
	  * Track.level(player, from, to)               a player level went up
	  * Track.short(player, kind, item, price)      pressed BUY without the cash for it
	  * Track.cash(player, change, balance, why, item)   one line in PlayerData.addCash: cash in and out, one minute at a time
	Rules (Roblox docs, 18 Dec 2026): server only, published game only; 10 funnels, 100 event names, 3 fields; 120 + 20 a
	player requests a minute (staff, 2 Aug 2024: per server). A step that is skipped counts as done, so the steps of a
	funnel must always come in the same order. A filter looks at a try's FIRST step only: give the fields to Track.open.
	Studio: nothing is sent, every line is printed as "[Track] ...".
	The client tells what only it knows with the RemoteEvent TrackPush: "loaded" / "driving" (seconds), "prices", "short"
	(kind, item, price), "freezes" (client/FreezeCount). It can only ever count itself wrong: words from it never reach a field unless listed here.
	Requires nothing of ours, so PlayerData can require it.
]]

local AnalyticsService = game:GetService("AnalyticsService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Track = {}

local STUDIO = RunService:IsStudio()
local VERSION = "v" .. tostring(game.PlaceVersion) -- (a field on every first step: this week's update against the last one)

-- a step's number is its place in the list. After release: add at the end only, or read the funnel from that day on
local FUNNELS: { [string]: { string } } = {
	Onboarding = { "Joined", "Loaded", "Car picked", "On the road", "Drove", "First job started", "First pay", "Second pay" },
	Levels = { "Level 1", "Level 2", "Level 3", "Level 5", "Level 8", "Level 12", "Level 20", "Level 35", "Level 50" },
	Crates = { "Crate shop opened", "First crate paid", "First result seen", "First car collected" },
	Shop = { "Shop opened", "Prices seen", "Buy window opened", "Bought" },
	Offer = { "Offer shown", "Buy window opened", "Bought" },
	ShortCash = { "Short of cash", "Offer shown", "Buy window opened", "Bought" },
	Round = { "Side picked", "In the cell", "Out of the prison", "In the car", "First robbery started", "Paid" }, -- (27 Dec: server/Round; steps 2 to 6 only for the first visit)
}
local LEVELS = { 1, 2, 3, 5, 8, 12, 20, 35, 50 }
local EVENTS: { [string]: boolean } = {
	LoadTime = true, GuideSkipped = true, JobTaken = true, Tried = true, Visit = true, ShortOfCash = true,
	OfferPrompted = true, OfferBought = true, Freezes = true, Memory = true,
}

-- Goals.note's stats that say what a player is doing
local DID: { [string]: string } = {
	jobs = "Delivery", jobtasks = "Job", paychecks = "Paycheck", races = "Race", pvp = "Duel", heists = "Robbery", escapes = "Police chase",
	breakouts = "Breakout", cuts = "Cut-up", drifts = "Drift", traps = "Speed trap", jumps = "Jump", chips = "Chip", customs = "Tuning",
}
-- the ones that pay for something done (a paycheck comes by itself, so it is no "first pay")
local PAYS: { [string]: boolean } = { jobs = true, jobtasks = true, races = true, heists = true }

-- cash with no label of its own: the script that moved it -> { its name in the dashboard, the kind of transaction }
local SYSTEM: { [string]: { string } } = {
	PlayerData = { "Level up", "Gameplay" },
	Goals = { "Goal", "Gameplay" },
	Rewards = { "Rewards", "TimedReward" },
	Care = { "Fuel and service", "ContextualPurchase" },
	Parking = { "VIP parking", "ContextualPurchase" },
	Police = { "Police", "Gameplay" },
	Crime = { "Bail", "Gameplay" },
	Bank = { "Robbery", "Gameplay" },
	CarLevels = { "Part" },
	Customs = { "Paint and look" },
	PlateShop = { "Number plate" },
	Towers = { "Penthouse" },
}
local KINDS: { [string]: boolean } = { Car = true, Crate = true, House = true, Part = true, NightMarket = true, Trailer = true }

local CASH_EVERY = 60 -- seconds of cash that go out as one event per kind
local QUEUE_MAX = 400
local BURST = 30
local SHORTS = 15 -- things a player can be short of cash for, a visit

type Bucket = { source: boolean, kind: string, sku: string, detail: string?, amount: number }
type Try = { id: string, step: number }
type State = {
	joined: number, once: { [string]: number }, tries: { [string]: Try }, did: { [string]: boolean }, doing: string,
	pays: number, payAt: number, cash: { [string]: Bucket }, balance: number, cashAt: number, shorts: number, calls: number, callsAt: number, freezes: number,
}
local states: { [Player]: any } = setmetatable({}, { __mode = "k" }) :: any -- (false: left)
local queue: { { player: Player, send: () -> () } } = {}
local tokens = BURST
local dropped = 0
local warned: { [string]: boolean } = {}

local function stateOf(player: Player): State?
	local s = states[player]
	if s == nil and player.Parent == Players then
		local now = os.clock()
		s = {
			joined = now, once = {}, tries = {}, did = {}, doing = "Loading", pays = 0, payAt = -10,
			cash = {}, balance = 0, cashAt = now + CASH_EVERY, shorts = 0, calls = 0, callsAt = now, freezes = 0,
		}
		states[player] = s
	end
	return s or nil
end

local function warnOnce(text: string)
	if not warned[text] then
		warned[text] = true
		warn("[Track] " .. text)
	end
end

local KEYS = {
	Enum.AnalyticsCustomFieldKeys.CustomField01.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField02.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField03.Name,
}
local function fields(a: string?, b: string?, c: string?): { [string]: string }
	local f = {}
	if a then
		f[KEYS[1]] = a
	end
	if b then
		f[KEYS[2]] = b
	end
	if c then
		f[KEYS[3]] = c
	end
	return f
end

local function words(...: string?): string
	local t = {}
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if v then
			table.insert(t, tostring(v))
		end
	end
	return table.concat(t, " | ")
end

---------------------------------------------------------------------
-- Sending
---------------------------------------------------------------------
local function fire(e: any)
	tokens -= 1
	local ok, err = pcall(e.send)
	if not ok then
		warnOnce("not sent: " .. tostring(err))
	end
end

local function put(player: Player, text: string, send: () -> ())
	if states[player] == false then
		return
	end
	if STUDIO then
		print("[Track] " .. player.Name .. ": " .. text)
		return
	end
	if #queue >= QUEUE_MAX then
		dropped += 1
		warnOnce("the queue is full, events are being dropped")
		return
	end
	table.insert(queue, { player = player, send = send })
end

---------------------------------------------------------------------
-- Funnels
---------------------------------------------------------------------
function Track.once(player: Player, funnel: string, n: number)
	local s = stateOf(player)
	local name = FUNNELS[funnel] and FUNNELS[funnel][n]
	if not name then
		warnOnce("no step " .. tostring(n) .. " in " .. tostring(funnel))
		return
	end
	-- (Roblox counts the first time only; this just saves requests)
	if not s or n <= (s.once[funnel] or 0) then
		return
	end
	s.once[funnel] = n
	put(player, words(funnel, n, name), function()
		if funnel == "Onboarding" then
			AnalyticsService:LogOnboardingFunnelStepEvent(player, n, name, fields(VERSION))
		else
			AnalyticsService:LogFunnelStepEvent(player, funnel, tostring(player.UserId), n, name, fields(VERSION))
		end
	end)
end

local function sendTry(player: Player, funnel: string, try: Try, n: number, f: { [string]: string }?)
	try.step = n
	local id, name = try.id, FUNNELS[funnel][n]
	put(player, words(funnel, n, name, f and f[KEYS[1]], f and f[KEYS[2]], f and f[KEYS[3]]), function()
		AnalyticsService:LogFunnelStepEvent(player, funnel, id, n, name, f)
	end)
end

function Track.open(player: Player, funnel: string, slot: string, a: string?, b: string?, c: string?)
	local s = stateOf(player)
	if s then
		local try = { id = HttpService:GenerateGUID(false), step = 0 }
		s.tries[funnel .. ":" .. slot] = try
		s.doing = funnel
		sendTry(player, funnel, try, 1, fields(a, b, c))
	end
end

function Track.step(player: Player, funnel: string, slot: string, n: number)
	local s = stateOf(player)
	local try = s and s.tries[funnel .. ":" .. slot]
	if try and n > try.step and FUNNELS[funnel][n] then
		sendTry(player, funnel, try, n, nil)
	end
end

function Track.level(player: Player, from: number, to: number)
	for i = #LEVELS, 1, -1 do
		if LEVELS[i] <= to then
			if LEVELS[i] > from then
				Track.once(player, "Levels", i)
			end
			return
		end
	end
end

---------------------------------------------------------------------
-- Custom events
---------------------------------------------------------------------
function Track.event(player: Player, name: string, value: number?, a: string?, b: string?, c: string?)
	local v = value or 1
	if not EVENTS[name] or v ~= v or math.abs(v) == math.huge then
		warnOnce("bad event " .. tostring(name))
		return
	end
	put(player, words(name, tostring(v), a, b, c), function()
		AnalyticsService:LogCustomEvent(player, name, v, fields(a, b, c))
	end)
end

-- the level as a word: few enough to break any chart down by
local function band(player: Player): string
	local stats = player:FindFirstChild("leaderstats")
	local level: any = stats and stats:FindFirstChild("Level")
	local n = if level then level.Value else 1
	return if n < 5 then "Level 1-4" elseif n < 12 then "Level 5-11" elseif n < 35 then "Level 12-34" else "Level 35+"
end
Track.band = band
Track.VERSION = VERSION

function Track.did(player: Player, stat: string)
	if stat == "miles" then
		Track.once(player, "Onboarding", 5) -- (the server's own measure: the first tenth of a mile)
		return
	end
	local what = DID[stat]
	local s = what and stateOf(player)
	if not s then
		return
	end
	s.doing = what
	if not s.did[what] then
		s.did[what] = true
		Track.event(player, "Tried", 1, what, band(player))
	end
	-- (a delivery notes "jobs" and "jobtasks" at once: one pay)
	if PAYS[stat] and s.pays < 2 and os.clock() - s.payAt > 3 then
		s.pays += 1
		s.payAt = os.clock()
		Track.once(player, "Onboarding", 6 + s.pays)
	end
end

local function gap(missing: number): string
	return if missing < 10000 then "under $10k"
		elseif missing < 50000 then "$10k-50k"
		elseif missing < 250000 then "$50k-250k"
		elseif missing < 1000000 then "$250k-1M"
		else "over $1M"
end

function Track.short(player: Player, kind: string, item: string, price: number)
	local s = stateOf(player)
	local stats = player:FindFirstChild("leaderstats")
	local cash: any = stats and stats:FindFirstChild("Cash")
	if not (s and cash and KINDS[kind]) or price ~= price then
		return
	end
	local missing = math.min(price, 1e9) - cash.Value
	local slot = kind .. ":" .. item
	-- (the same thing pressed again is the same wish)
	if missing <= 0 or s.tries["ShortCash:" .. slot] or s.shorts >= SHORTS then
		return
	end
	s.shorts += 1
	Track.open(player, "ShortCash", slot, kind, gap(missing), VERSION)
	Track.event(player, "ShortOfCash", missing, kind, gap(missing), band(player))
end

---------------------------------------------------------------------
-- Cash
---------------------------------------------------------------------
-- why: a transaction type of Roblox's (IAP, TimedReward, Onboarding, Shop, Gameplay, ContextualPurchase) or nil.
-- item: "Car/toyoka_ae86" (the group / which one), a plain name, or the calling script's path
function Track.cash(player: Player, change: number, balance: number, why: string?, item: string?)
	local s = stateOf(player)
	if not s or change == 0 then
		return
	end
	local label = string.match(item or "", "[^%.]+$") or "Other"
	local system = SYSTEM[label]
	local sku, detail = string.match(label, "^([^/]+)/(.+)$")
	sku = sku or (if system then system[1] else label)
	local kind = why or (system and system[2]) or (if change > 0 then "Gameplay" else "Shop")
	-- (Robux cash only ever comes in: a purchase taken back because its save failed takes its own line down again)
	local source = change > 0 or kind == "IAP"
	local key = (if source then "+" else "-") .. kind .. "|" .. label
	local b = s.cash[key]
	if not b then
		b = { source = source, kind = kind, sku = sku, detail = detail, amount = 0 }
		s.cash[key] = b
	end
	b.amount += if source then change else -change
	s.balance = balance
end

local function flushCash(player: Player, s: State)
	s.cashAt = os.clock() + CASH_EVERY
	local all, balance, level = s.cash, s.balance, band(player)
	s.cash = {}
	for _, b in all do
		if b.amount > 0 then
			put(player, words("Cash", (if b.source then "+" else "-") .. b.amount, "now " .. balance, b.kind, b.sku, b.detail), function()
				AnalyticsService:LogEconomyEvent(
					player,
					if b.source then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink,
					"Cash",
					b.amount,
					balance,
					b.kind,
					b.sku,
					fields(b.detail or b.sku, level)
				)
			end)
		end
	end
end

---------------------------------------------------------------------
-- The clock, joining and leaving
---------------------------------------------------------------------
-- 60 + 12 a player a minute: about 60% of what Roblox takes, so there is always room
local function pump(dt: number)
	tokens = math.min(BURST, tokens + dt * (60 + 12 * #Players:GetPlayers()) / 60)
	while tokens >= 1 and #queue > 0 do
		fire(table.remove(queue, 1))
	end
	if #queue > QUEUE_MAX / 4 then
		return -- (busy: the cash waits and adds up)
	end
	for player, s in states do
		if s and os.clock() >= s.cashAt then
			flushCash(player, s)
		end
	end
end

local function join(player: Player)
	Track.once(player, "Onboarding", 1)
end

-- the last words go out at once. (A developer saw Roblox refuse events of a player who had already left: then `fire` says so)
local function leave(player: Player)
	local s = states[player]
	if not s then
		return
	end
	flushCash(player, s)
	Track.event(player, "Visit", math.floor((os.clock() - s.joined) / 6 + 0.5) / 10, s.doing, band(player))
	states[player] = false
	local rest = {}
	for _, e in queue do
		if e.player == player then
			fire(e)
		else
			table.insert(rest, e)
		end
	end
	queue = rest
end

local pushes: { [string]: (Player, any, any, any) -> () } = {}

local function loadTime(player: Player, seconds: any, which: string)
	if type(seconds) == "number" and seconds > 0 and seconds < 600 then
		Track.event(player, "LoadTime", math.floor(seconds * 10 + 0.5) / 10, which)
	end
end
pushes.loaded = function(player, seconds)
	local s = stateOf(player)
	if s and s.doing == "Loading" then
		s.doing = "Menu"
		Track.once(player, "Onboarding", 2)
		loadTime(player, seconds, "Start")
	end
end
pushes.driving = function(player, seconds)
	local s = stateOf(player)
	if s and (s.once.Onboarding or 0) < 4 then
		s.doing = "Driving"
		Track.once(player, "Onboarding", 4)
		loadTime(player, seconds, "First car")
	end
end
pushes.prices = function(player)
	Track.step(player, "Shop", "", 2)
end
pushes.short = function(player, kind, item, price)
	if type(kind) == "string" and type(item) == "string" and #item <= 40 and type(price) == "number" then
		Track.short(player, kind, item, price)
	end
end

-- (27 Dec) client/FreezeCount: freezes a minute while driving fast, by version, pictures a second and "with the map or not"
local WHY: { [string]: string } = { none = "No freezes", map = "When the map arrives", other = "Not with the map" }
pushes.freezes = function(player, perMinute, fps, why)
	local s = stateOf(player)
	local word = if type(why) == "string" then WHY[why] else nil
	if not (s and word and type(perMinute) == "number" and type(fps) == "number") then
		return
	end
	if not (perMinute >= 0 and perMinute <= 600 and fps > 0 and fps <= 1000) then
		return
	end
	s.freezes += 1
	if s.freezes <= 6 then
		local rate = if fps < 20 then "Under 20 FPS" elseif fps < 30 then "20 to 29 FPS" elseif fps < 45 then "30 to 44 FPS" else "45 FPS and more"
		Track.event(player, "Freezes", math.floor(perMinute * 10 + 0.5) / 10, VERSION, rate, word)
	end
end

-- (28 Dec) the memory the game takes on a real device, by version, picture quality and pictures a second (goal: 60)
local QUALITY: { [string]: boolean } = { Low = true, Medium = true, High = true, Ultra = true }
local memorySent: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
pushes.memory = function(player, memory, fps, level)
	if not (type(memory) == "number" and type(fps) == "number" and type(level) == "string" and QUALITY[level]) then
		return
	end
	if not (memory > 50 and memory < 64000 and fps > 0 and fps <= 1000) then
		return
	end
	local n = (memorySent[player] or 0) + 1
	memorySent[player] = n
	if n <= 6 then
		local rate = if fps < 30 then "Under 30 FPS" elseif fps < 45 then "30 to 44 FPS" elseif fps < 57 then "45 to 56 FPS" else "57 FPS and more"
		Track.event(player, "Memory", math.floor(memory + 0.5), VERSION, level, rate)
	end
end

function Track.init(ctx: any)
	local push: RemoteEvent = ctx.remote("RemoteEvent", "TrackPush")
	push.OnServerEvent:Connect(function(player: Player, what: any, a: any, b: any, c: any)
		local s = stateOf(player)
		local h = if type(what) == "string" then pushes[what] else nil
		if not (s and h) then
			return
		end
		if os.clock() - s.callsAt > 10 then
			s.calls, s.callsAt = 0, os.clock()
		end
		s.calls += 1
		if s.calls <= 20 then
			h(player, a, b, c)
		end
	end)
end

-- (connected when the first script requires this, before the city is built: "Joined" counts who leaves during that too)
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(leave)
task.spawn(function()
	while true do
		pump(task.wait(1))
	end
end)

return Track
