--[[
	MapSigns (client, 1 Jan 2027, owner: "the map is so complicated rn with so many things, it should be like jailbreak map
	icons"): the signs of both maps, one look: a full-colour picture with a dark outline, no tile (client/MapIcons). A robbery:
	  full colour on a soft green light = open now; red, beating = somebody robs it; grey with a clock = closed (touch it: how long)
	  a police player sees the red ones strongest, the open ones have no light
	Two sets. MAIN (always): the robberies, the police station, the hideout, the gun store (while guns are on), your home, your job's place, the car dealer. NEAR
	(only zoomed in, or picked in the filter row): petrol, ATMs that are open, malls, showrooms, sights and the small offices.
	What can be robbed comes from ReplicatedStorage.RobStates and from nowhere else (server/RobStates.lua).

	MapSigns.list() -> { Sign }          all of them now; a sign keeps its table, so a screen can hang its picture on it
	MapSigns.make(parent, size, z)       -> a Mark; MapSigns.paint(mark, sign, goal, picked)
	MapSigns.lay(list, o)                who shows, who joins whom: no two nearer than o.gap. Plain sums, no gui (tested)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local TravelSpots = require(Shared:WaitForChild("TravelSpots"))
local IsleLayout = require(Shared:WaitForChild("IsleLayout"))
local TruckPath = require(Shared:WaitForChild("TruckPath"))
local JobPlace = require(Shared:WaitForChild("JobPlace"))
local Strings = require(Shared:WaitForChild("Strings"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local MapIcons = require(script.Parent:WaitForChild("MapIcons"))

local MapSigns = {}
local player = Players.LocalPlayer

export type Sign = {
	id: string,
	icon: string, -- one of MapIcons.CELL
	name: string,
	at: Vector3, -- where it lies
	to: Vector3, -- where a route leads
	main: boolean,
	group: string?, -- its button in the filter row
	rank: number, -- the smaller one stays when two meet
	rob: string?, -- "open" | "busy" | "closed"
	opens: number?,
	kind: string?,
	big: boolean?, -- the one big fire of the city
	hot: boolean?, -- it goes on right now and is yours to end: a red light that beats
	mine: boolean?, -- your home, your job: a gold light, like your arrow
	live: (() -> Vector3?)?, -- it drives: where it is this moment, nil = gone. Who follows it keeps this, not the place
	beside: string?, -- the sign it shares a yard with: they stand next to each other, neither hides the other
}

MapSigns.JOB_ICON = { delivery = "parcel", taxi = "cars", bus = "bus", police = "star", tea = "cup", fuel = "fuel", dealer = "key", mall = "bag", cafe = "cup", epc = "bolt", fire = "flame", janitor = "feather", valet = "bag" }
-- (the same jobs on the maps)
local JOB_PIC = { delivery = "parcel", taxi = "taxi", bus = "bus", police = "police", tea = "tea", fuel = "fuel", dealer = "key", mall = "mall", cafe = "cafe", epc = "epc", fire = "fire", janitor = "janitor", valet = "valet" }
MapSigns.GROUPS = { -- (five at most)
	{ id = "fuel", icon = "fuel", word = "mapw.fuel" },
	{ id = "atm", icon = "atm", word = "mapw.atm" },
	{ id = "mall", icon = "mall", word = "mapw.mall" },
	{ id = "cars", icon = "cars", word = "mapw.cars" },
	{ id = "sight", icon = "pagoda", word = "mapw.sight" },
}
local ROB_ICON = { bank = "bank", museum = "gem", drop = "drop", atm = "atm", truck = "truck" }
local ICON = { dealership = "cars", customs = "customs", bank = "bank", tower = "tower", hotel = "hotel", rewards = "gift", gems = "gem", realty = "realty", race = "race", delivery = "parcel", fuel = "fuel", service = "service", police = "police", taxi = "taxi", mall = "mall", base = "hideout", guns = "guns", pagoda = "pagoda", bridge = "bridge", hall = "hall", park = "park" }
local GROUP = { fuel = "fuel", mall = "mall", dealership = "cars", pagoda = "sight", bridge = "sight", hall = "sight", park = "sight", lookout = "sight" }

---------------------------------------------------------------------
-- Which signs there are
---------------------------------------------------------------------
-- the picture's box (YangonMapArt): what lies outside belongs to another map
local X0, X1, Z0, Z1 = 16273, 55554, 15108, 50948
local function onMap(p: Vector3): boolean
	return p.X > X0 and p.X < X1 and p.Z > Z0 and p.Z < Z1
end

local still: { Sign }? = nil -- (they never change)
local function fixed(): { Sign }
	local have = still
	if have then
		return have
	end
	local list: { Sign } = {}
	local robbed = { bank = true, gems = true } -- (the robberies have their own signs there)
	for _, s in TravelSpots.list() do
		local at = s.at or s.cf.Position
		if onMap(at) and not robbed[s.icon] and s.icon ~= "taxi" and s.icon ~= "delivery" then
			local hideout = s.icon == "base"
			local guns = s.icon == "guns" -- (MapPlaces lists it only while Config.Guns.On)
			local main = hideout or guns or s.icon == "police" or s.id == "dealership"
			table.insert(list, {
				id = s.id, icon = ICON[s.icon] or "pin", name = s.name, at = at, to = s.cf.Position, kind = s.icon,
				main = main, group = GROUP[s.icon], rank = if s.icon == "police" then 20 elseif hideout then 21 elseif guns then 22 elseif main then 25 elseif s.big then 40 elseif s.look then 60 else 50,
			})
		end
	end
	-- the gun store stands in the hideout's yard, 67 studs away: no zoom would take the two signs apart
	local base: Sign?, guns: Sign? = nil, nil
	for _, s in list do
		if s.kind == "base" then
			base = s
		elseif s.kind == "guns" then
			guns = s
		end
	end
	if base and guns then
		base.beside, guns.beside = guns.id, base.id
	end
	local ok, C = pcall(function()
		return require(Shared:WaitForChild("ChallengeData")) :: any
	end)
	if ok and C then
		local looks = { trap = { "camera", "map.trap" }, ramp = { "ramp", "map.ramp" }, board = { "board", "map.board" } }
		for i, pt in C.points() do
			local l = looks[pt.kind]
			if l and onMap(pt.pos) then
				table.insert(list, { id = "dare" .. i, icon = l[1], name = Strings.get(l[2]), at = pt.pos, to = pt.pos, main = false, rank = 70 })
			end
		end
	end
	still = list
	return list
end

local live: { [string]: Sign } = {}
local function own(id: string, icon: string, name: string, at: Vector3, rank: number): Sign
	local s = live[id]
	if not s then
		s = { id = id, icon = icon, name = name, at = at, to = at, main = true, rank = rank }
		live[id] = s
	end
	s.icon, s.name, s.at, s.to, s.rank = icon, name, at, at, rank
	s.mine = id == "home" or id == "job"
	return s
end

local homeOf: any, homeAt: Vector3? = nil, nil
local function home(): Vector3?
	local lot = player:GetAttribute("HouseLot")
	if lot ~= homeOf then
		homeOf, homeAt = lot, nil
		for _, l in if lot then IsleLayout.lots() else {} do
			if l.id == lot then
				homeAt = l.frame.Position
			end
		end
	end
	return homeAt
end

-- the cash truck: worked out from the clock like its model (shared/TruckPath), so the sign lies on it wherever it is. RobStates'
-- Spot is up to 2 s old: 100 studs and more behind it. Nothing to follow once its doors are open
function MapSigns.truck(): Vector3?
	if workspace:GetAttribute("TruckOpen") then
		return nil
	end
	return (TruckPath.now(workspace:GetServerTimeNow()))
end

-- the robberies now. cop: the one that is going on comes first either way; the open ones are only news for robbers
local function robs(list: { Sign })
	local folder = ReplicatedStorage:FindFirstChild("RobStates")
	if not folder then
		return
	end
	for _, c in folder:GetChildren() do
		local at, state, kind = c:GetAttribute("Spot"), c:GetAttribute("State"), c:GetAttribute("Kind")
		if kind == "truck" and state ~= "closed" then
			at = TruckPath.now(workspace:GetServerTimeNow()) or at
		end
		if typeof(at) == "Vector3" and type(state) == "string" then
			local atm = kind == "atm"
			-- (a closed ATM is nobody's business, a truck that isn't on the road has no place)
			if not (state == "closed" and (atm or kind == "truck")) then
				local key = c:GetAttribute("Name")
				local dark = c.Name == "bank" and (Config :: any).Robberies.LightsOut == true -- (the robbery in the dark: a torch)
				local s = own("rob:" .. c.Name, if dark then "lights" else ROB_ICON[kind] or "bank", if type(key) == "string" then Strings.get(key) else "", at, if state == "busy" then 1 elseif atm then 45 elseif state == "open" then 5 else 12)
				s.live = if kind == "truck" then MapSigns.truck else nil
				s.rob, s.opens, s.kind = state, c:GetAttribute("OpensAt") :: number?, kind :: any
				s.main = not atm or state == "busy"
				s.group = if atm then "atm" else nil
				table.insert(list, s)
			end
		end
	end
end

-- (2 Jan 2027, owner: "they can just see where there is fire happening rn in the map") what burns, what is dark: server/WorkCalls
-- keeps them; on the map of the crew only
local function calls(list: { Sign }, job: string?)
	local folder = ReplicatedStorage:FindFirstChild("CityCalls")
	for _, c in if folder then folder:GetChildren() else {} do
		local at = c:GetAttribute("At")
		local big = c:GetAttribute("Big") == true
		if (c:GetAttribute("Job") == job or big) and typeof(at) == "Vector3" then
			-- (the big fire is on everybody's map; it beats for the firefighters)
			local what: string = if big then "fire" else job :: string
			local s = own("call:" .. c.Name, what, Strings.get(if big then "mapw.bigFire" else "mapw." .. what), at, if big then 2 else 3)
			s.hot = what == job
			s.big = big
			table.insert(list, s)
		end
	end
end
-- a colleague called on the radio (client/CrewClient): where he was, until `untilAt` (os.clock); at = nil: gone
local crew: { [string]: { name: string, at: Vector3, untilAt: number } } = {}
function MapSigns.crew(user: number, name: string, at: Vector3?, untilAt: number)
	crew["crew:" .. user] = if at then { name = name, at = at, untilAt = untilAt } else nil
end
local function colleagues(list: { Sign })
	for id, c in crew do
		if os.clock() > c.untilAt then
			crew[id] = nil
		else
			local s = own(id, "pin", c.name, c.at, 2)
			s.hot = true
			table.insert(list, s)
		end
	end
end
function MapSigns.callAt(pos: Vector3): string?
	local folder = ReplicatedStorage:FindFirstChild("CityCalls")
	for _, c in if folder then folder:GetChildren() else {} do
		local at = c:GetAttribute("At")
		if typeof(at) == "Vector3" and math.abs(at.X - pos.X) + math.abs(at.Z - pos.Z) < 5 then
			return c.Name
		end
	end
	return nil
end

-- the job you have (client/JobsClient puts its answer here)
MapSigns.jobNow = function(): string?
	return nil
end

function MapSigns.list(): { Sign }
	local list = table.clone(fixed())
	robs(list)
	local h = home()
	if h then
		local s = own("home", "home", Strings.get("map.yourHouse"), h, 15)
		table.insert(list, s)
	end
	local job = MapSigns.jobNow()
	calls(list, job)
	colleagues(list)
	local at = if job then JobPlace.at(job) else nil
	if job and at and job ~= "police" and job ~= "fire" and job ~= "epc" then -- (the station has its sign; a flame = a fire, nothing else)
		local name = job
		for _, j in (Config :: any).Jobs.List do
			if j.id == job then
				name = j.name
			end
		end
		table.insert(list, own("job", JOB_PIC[job] or "pin", name, at, 16))
	end
	local crate = workspace:GetAttribute("GunCrate")
	if typeof(crate) == "Vector3" then
		local s = own("guncrate", "crate", Strings.get("map.crate"), crate, 48)
		s.main = false
		table.insert(list, s)
	end
	return list
end

---------------------------------------------------------------------
-- The look
---------------------------------------------------------------------
export type Mark = { box: any, sign: any, count: any, glow: any, key: string, size: number, rest: number, beat: any }

-- (1 Jan 2027, owner: "these icons are hard to understand") the word under each picture on the big map; what has none shows its own name
local WORD: { [string]: string } = {
	bank = "bank", gem = "gem", drop = "drop", atm = "atm", truck = "truck", lights = "lights", police = "police", hideout = "hideout", guns = "guns", home = "home",
	cars = "cars", fuel = "fuel", mall = "mall", customs = "customs", service = "service", hotel = "hotel", crate = "crate", pagoda = "sight",
	fire = "fire", epc = "epc", camera = "camera", ramp = "ramp", board = "board", park = "park",
}
function MapSigns.word(s: Sign): string?
	if s.big then
		return Strings.get("mapw.bigFire")
	elseif s.icon == "pin" and s.hot then
		return s.name
	end
	local w = WORD[s.icon]
	if s.id == "job" then
		return Strings.get("mapw.job")
	end
	return if w then Strings.get("mapw." .. w) else nil
end

local middle, half = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
function MapSigns.make(parent: Instance, size: number, z: number): Mark
	local box = Pack.new("Frame", { Name = "Sign", BackgroundTransparency = 1, AnchorPoint = middle, Size = UDim2.fromOffset(size, size), ZIndex = z, Visible = false, Parent = parent })
	return {
		box = box, size = size, key = "", beat = nil, count = nil, rest = 1,
		glow = Pack.new("ImageLabel", { Name = "Glow", BackgroundTransparency = 1, Image = Pack.IDS.soft, AnchorPoint = middle, Position = half, Size = UDim2.fromScale(2, 2), ZIndex = z - 1, Visible = false, Parent = box }),
		sign = Pack.new("ImageLabel", { Name = "Drawing", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), AnchorPoint = middle, Position = half, ZIndex = z + 1, Parent = box }),
	}
end

local GREEN, OPEN, RED = Color3.fromRGB(61, 255, 143), Color3.fromRGB(70, 230, 110), Color3.fromRGB(255, 44, 44)
-- o: goal = the route leads here, picked = it is the touched one, cop, more = how many lie under it, away = it is further off than the map
-- shows and only waits here: smaller and paler
function MapSigns.paint(m: Mark, s: Sign, o: { words: number?, goal: boolean?, picked: boolean?, cop: boolean?, more: number?, away: boolean? })
	local more = o.more or 0
	local key = s.icon .. "|" .. (s.rob or "") .. "|" .. tostring(o.goal) .. tostring(o.picked) .. tostring(o.cop) .. tostring(s.mine) .. tostring(o.away) .. more .. tostring(o.words)
	if m.key == key then
		return
	end
	m.key = key
	local busy = s.rob == "busy" or s.hot == true
	MapIcons.set(m.sign, s.icon, if s.rob ~= "open" then s.rob else nil)
	local z = m.sign.ZIndex
	if more > 0 and not m.count then
		local size = m.size * 0.42
		m.count = Pack.text("", size, size * 0.2, { Name = "More", AnchorPoint = middle, Position = UDim2.fromScale(0.96, 0.08), Size = UDim2.fromOffset(size * 2, size * 1.1), ZIndex = z + 2, Parent = m.box })
	end
	if m.count then
		m.count.Visible = more > 0
		m.count.Text = "+" .. more
	end
	if o.words then
		local w = m.box:FindFirstChild("Word") :: any
		if not w then
			w = Pack.text("", o.words, o.words * 0.22, { Name = "Word", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.98), Size = UDim2.fromOffset(m.size * 3, o.words * 1.3), ZIndex = z + 2, Parent = m.box })
		end
		w.Text = MapSigns.word(s) or ""
		w.Visible = not o.away
	elseif m.box:FindFirstChild("Word") then
		local old: any = m.box
		old.Word.Visible = false
	end
	-- chosen: bigger, on a strong light; else the light says what it is
	local chosen = o.goal == true or o.picked == true
	m.rest = if chosen then 1.18 elseif o.away then 0.72 else 1
	m.sign.ImageTransparency = if o.away and not chosen then 0.35 else 0
	m.sign.Size = UDim2.fromScale(m.rest, m.rest)
	local light = if o.goal then GREEN elseif o.picked then Pack.WHITE elseif busy then RED elseif s.rob == "open" and not o.cop then OPEN elseif s.mine then Pack.GOLD else nil
	m.glow.Visible = light ~= nil and (chosen or busy or not o.away)
	if light then
		m.glow.ImageColor3 = light
		m.glow.ImageTransparency = if chosen then 0.1 elseif busy then 0.25 else 0.5
		m.glow.Size = UDim2.fromScale(if chosen then 2.5 else 2, if chosen then 2.5 else 2)
	end
	-- somebody robs it: it beats
	if busy and not m.beat then
		local k = m.box:FindFirstChild("Beat") or Pack.new("UIScale", { Name = "Beat", Parent = m.box })
		k.Scale = 0.96
		m.beat = TweenService:Create(k, TweenInfo.new(if o.cop then 0.34 else 0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.14 })
		m.beat:Play()
	elseif m.beat and not busy then
		m.beat:Cancel()
		m.beat = nil
		m.box.Beat.Scale = 1
	end
end

---------------------------------------------------------------------
-- Who shows, who joins
---------------------------------------------------------------------
export type Spot = { s: Sign, x: number, y: number, under: { Sign }, away: boolean }
-- o: wait (boolean: a robbery off the pane waits at its edge), scale, cx, cz (world middle), w, h (pane), gap (px), near (boolean: the near set too), group (string?: the picked filter),
-- goal (Vector3?), taken ({ {x, y, w, h} }: buttons and cards, no sign under them)
function MapSigns.lay(list: { Sign }, o: any): { Spot }
	local seen: { Spot } = {}
	local all: { Spot } = {}
	for _, s in list do
		local on = if o.group then s.main or s.group == o.group else s.main or o.near
		if on then
			local x, y = (s.at.X - o.cx) * o.scale + o.w / 2, (s.at.Z - o.cz) * o.scale + o.h / 2
			local m = o.gap / 2
			-- (zoomed out a robbery that lies further away waits at the edge: you see all of them at once)
			local inside = x > m * 0.5 and x < o.w - m * 0.5 and y > m * 0.5 and y < o.h - m * 0.5
			if inside or s.rob and s.main and o.wait then
				table.insert(all, { s = s, x = math.clamp(x, m, o.w - m), y = math.clamp(y, m, o.h - m), under = {}, away = not inside })
			end
		end
	end
	local goal: Vector3? = o.goal
	local function rank(a: Spot): number
		if goal and math.abs(a.s.to.X - goal.X) + math.abs(a.s.to.Z - goal.Z) < 60 then
			return 0
		end
		return if o.group and a.s.group == o.group then a.s.rank - 32 else a.s.rank
	end
	table.sort(all, function(a, b)
		local ra, rb = rank(a), rank(b)
		if ra ~= rb then
			return ra < rb
		end
		return a.s.id < b.s.id
	end)
	local function free(x: number, y: number): boolean -- (no button or card there)
		for _, r in o.taken or {} do
			if x > r[1] - o.gap / 2 and x < r[1] + r[3] + o.gap / 2 and y > r[2] - o.gap / 2 and y < r[2] + r[4] + o.gap / 2 then
				return false
			end
		end
		return true
	end
	local function clear(x: number, y: number): boolean -- (no other sign there)
		for _, c in seen do
			if math.abs(c.x - x) < o.gap and math.abs(c.y - y) < o.gap then
				return false
			end
		end
		return true
	end
	-- two that share a yard: next to each other, on its own side if there is room
	local function aside(a: Spot, b: Spot)
		local m, step = o.gap / 2, o.gap + 0.5
		local west = if a.s.at.X < b.s.at.X then -step else step
		for _, d in { { west, 0 }, { -west, 0 }, { 0, step }, { 0, -step } } do
			local x, y = b.x + d[1], b.y + d[2]
			if x >= m and x <= o.w - m and y >= m and y <= o.h - m and free(x, y) and clear(x, y) then
				a.x, a.y = x, y
				return
			end
		end
	end
	-- a robbery that lies off the map or under a button waits at the nearest free place (zoomed out you see all of them),
	-- after the signs that stand where they belong
	local function out(a: Spot)
		local m, x0, y0, best = o.gap / 2, a.x, a.y, math.huge
		for i = -7, 7 do
			for j = -7, 7 do
				local x, y = math.clamp(x0 + i * m, m, o.w - m), math.clamp(y0 + j * m, m, o.h - m)
				local d = (x - x0) ^ 2 + (y - y0) ^ 2
				if d < best and free(x, y) and clear(x, y) then
					best, a.x, a.y, a.away = d, x, y, true
				end
			end
		end
	end
	local order: { Spot }, waits: { Spot } = {}, {}
	for _, a in all do
		local waiting = a.s.rob ~= nil and a.s.main and o.wait and (a.away or not free(a.x, a.y))
		table.insert(if waiting then waits else order, a)
	end
	table.move(waits, 1, #waits, #order + 1, order)
	for i, a in order do
		if i > #order - #waits then
			out(a)
		end
		if a.s.beside then
			for _, b in seen do
				if b.s.id == a.s.beside and math.abs(a.x - b.x) < o.gap and math.abs(a.y - b.y) < o.gap then
					aside(a, b)
					break
				end
			end
		end
		local host: Spot?, best = nil, math.huge
		for _, b in seen do
			local dx, dy = math.abs(a.x - b.x), math.abs(a.y - b.y)
			if dx < o.gap and dy < o.gap and dx + dy < best then
				host, best = b, dx + dy
			end
		end
		if host then
			table.insert(host.under, a.s)
		elseif free(a.x, a.y) then
			table.insert(seen, a)
		end
	end
	return seen
end

-- the scale at which the nearest of `under` comes off its host (px per stud)
function MapSigns.opensAt(a: Spot, gap: number): number
	local best = math.huge
	for _, s in a.under do
		local d = math.max(math.abs(s.at.X - a.s.at.X), math.abs(s.at.Z - a.s.at.Z))
		best = math.min(best, gap * 1.06 / math.max(d, 0.01))
	end
	return best
end

return MapSigns
